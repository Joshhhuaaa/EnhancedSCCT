#include "stdafx.h"
#include "ue_reflect.hpp"
#include "scct_globals.hpp"

#include <bit>
#include <chrono>
#include <set>
#include <unordered_map>
#include <unordered_set>

namespace
{
    using namespace ue;
    using Clock = std::chrono::steady_clock;

    // UObject construction (10CD7950) and the field iterator (10CE6E70).
    struct Header
    {
        uintptr_t vtable;
        int index;
        uint32_t internal[4];
        const void* outer;
        uint32_t flags;
        int name;
        const UClass* type;
    };
    static_assert(sizeof(Header) == 0x28 && offsetof(Header, name) == 0x20);

    constexpr int Super = 0x28, Next = 0x2c, Children = 0x48, PropertiesSize = 0x4c;
    // UBoolProperty::Link (10CED7C0), UStructProperty::Link (10CEACF0).
    constexpr int ArrayDim = 0x34, ElementSize = 0x36, Offset = 0x44, TypeData = 0x54;
    constexpr uint32_t DeadFlags = 0x00800002; // RF_Destroyed | RF_Unreachable

    void WarnOnce(std::string problem)
    {
        static std::set<std::string> seen;
        if (seen.insert(problem).second)
            spdlog::warn("PathTracing: {}", problem);
    }

    bool Readable(const void* ptr, size_t size)
    {
        return size <= UINTPTR_MAX - reinterpret_cast<uintptr_t>(ptr) && scct::IsReadable(ptr, size);
    }

    template<class T>
    T Load(const void* base, size_t offset)
    {
        const auto address = reinterpret_cast<uintptr_t>(base);
        if (!base || offset > UINTPTR_MAX - address)
            return {};
        const auto* at = reinterpret_cast<const void*>(address + offset);
        T value{};
        if (Readable(at, sizeof(T)))
            std::memcpy(&value, at, sizeof(T));
        return value;
    }

    bool ValidArray(const scct::ScctTArray& array)
    {
        return Readable(&array, sizeof(array)) && array.Data && array.ArrayNum > 0 && array.ArrayNum <= array.ArrayMax &&
            array.ArrayMax <= (1 << 24) && size_t(array.ArrayNum) * sizeof(void*) <=
            UINTPTR_MAX - reinterpret_cast<uintptr_t>(array.Data);
    }

    std::string_view Name(int index)
    {
        if (!ValidArray(scct::FNameNames) || index < 0 || index >= scct::FNameNames.ArrayNum)
            return {};
        const auto entry = Load<uintptr_t>(scct::FNameNames.Data, size_t(index) * sizeof(void*));
        if (!entry || entry > UINTPTR_MAX - scct::FNameEntry_AnsiName - 1024)
            return {};
        const auto* name = scct::NameAnsi(index);
        if (!name)
            return {};
        // FNameEntry strings can end immediately before an unreadable page.
        for (size_t length = 0; length < 1024;)
        {
            const size_t chunk = std::min<size_t>(64, 4096 - ((uintptr_t(name) + length) & 4095));
            if (!Readable(name + length, chunk))
                break;
            if (const auto* end = static_cast<const char*>(std::memchr(name + length, 0, chunk)))
                return { name, size_t(end - name) };
            length += chunk;
        }
        return {};
    }

    struct NameLess
    {
        using is_transparent = void;
        bool operator()(std::string_view a, std::string_view b) const
        {
            const size_t n = std::min(a.size(), b.size());
            const int order = n ? _strnicmp(a.data(), b.data(), n) : 0;
            return order ? order < 0 : a.size() < b.size();
        }
    };

    bool Named(std::string_view a, std::string_view b)
    {
        return a.size() == b.size() && (a.empty() || _strnicmp(a.data(), b.data(), a.size()) == 0);
    }

    bool Live(const Header& h)
    {
        return h.vtable && h.type && h.index >= 0 && !(h.flags & DeadFlags);
    }

    bool InSlot(const ObjectRef& ref)
    {
        const auto& objects = scct::GObjObjects;
        return ref.address && ValidArray(objects) && ref.index >= 0 && ref.index < objects.ArrayNum &&
            Load<const void*>(objects.Data, size_t(ref.index) * sizeof(void*)) == ref.address;
    }

    bool Matches(const ObjectRef& ref, const Header& h)
    {
        return Live(h) && h.index == ref.index && h.name == ref.name && h.type == ref.type;
    }

    ObjectRef MakeRef(const void* address, const Header& h)
    {
        return { address, h.type, h.index, h.name, Load<int>(h.type, PropertiesSize) };
    }

    // Page checks are shared only within one synchronous walk of GObjObjects.
    template<class F>
    void Scan(F visit)
    {
        const auto& objects = scct::GObjObjects;
        if (!ValidArray(objects) || !Readable(objects.Data, size_t(objects.ArrayNum) * sizeof(void*)))
        {
            WarnOnce("object registry unavailable");
            return;
        }
        std::unordered_set<uintptr_t> pages;
        auto slots = static_cast<const Header* const*>(objects.Data);
        for (int i = 0; i < objects.ArrayNum; ++i)
        {
            const Header* h = slots[i];
            if (!h)
                continue;
            const auto address = reinterpret_cast<uintptr_t>(h);
            const auto page = address & ~uintptr_t(4095);
            if (address % alignof(Header))
                continue;
            if (address - page > 4096 - sizeof(Header))
            {
                if (!Readable(h, sizeof(Header)))
                    continue;
            }
            else if (!pages.contains(page))
            {
                if (!Readable(reinterpret_cast<const void*>(page), 4096))
                    continue;
                pages.insert(page);
            }
            if (h->index == i && Live(*h))
                visit(h);
        }
    }

    const UClass* LookupClass(std::string_view name)
    {
        static std::map<std::string, ObjectRef, NameLess> classes;
        static Clock::time_point nextScan;
        auto cached = classes.find(name);
        if (cached != classes.end() && !cached->second.Open().empty())
            return static_cast<const UClass*>(cached->second.address);
        if (Clock::now() < nextScan)
            return nullptr;

        nextScan = Clock::now() + std::chrono::milliseconds(500);
        classes.clear();
        // UClass is its own metaclass.
        const UClass* meta = nullptr;
        Scan([&](const Header* h) {
            if (static_cast<const void*>(h) == h->type && Named(Name(h->name), "Class"))
                meta = reinterpret_cast<const UClass*>(h);
        });
        if (!meta)
            return nullptr;
        Scan([&](const Header* h) {
            if (h->type != meta)
                return;
            auto shortName = Name(h->name);
            auto outer = Load<Header>(h->outer, 0);
            if (!Live(outer))
                return;
            auto package = Name(outer.name);
            if (shortName.empty() || package.empty())
                return;
            auto ref = MakeRef(h, *h);
            classes.try_emplace(std::string(shortName), ref);
            classes.emplace(std::format("{}.{}", package, shortName), ref);
        });
        cached = classes.find(name);
        return cached != classes.end() && !cached->second.Open().empty() ?
            static_cast<const UClass*>(cached->second.address) : nullptr;
    }

    bool Derived(const void* actual, const void* base)
    {
        for (int depth = 0; actual && depth < 128; ++depth)
        {
            if (actual == base)
                return true;
            actual = Load<const void*>(actual, Super);
        }
        return false;
    }

    Property Describe(const void* field, int ownerSize, const UClass* type)
    {
        Property result;
        if (!Readable(field, Offset + sizeof(uint16_t)))
            return {};
        result.offset = Load<uint16_t>(field, Offset);
        result.arrayDim = Load<uint16_t>(field, ArrayDim);
        result.elementSize = Load<uint16_t>(field, ElementSize);
        if (!result.arrayDim || !result.elementSize || ownerSize <= 0 ||
            uint64_t(result.offset) + uint64_t(result.arrayDim) * result.elementSize > uint32_t(ownerSize))
            return {};
        if (type == LookupClass("Core.BoolProperty"))
        {
            result.mask = Load<uint32_t>(field, TypeData);
            if (result.elementSize != sizeof(uint32_t) || !std::has_single_bit(result.mask))
                return {};
        }
        if (type == LookupClass("Core.StructProperty"))
        {
            result.structure = Load<const UStruct*>(field, TypeData);
            if (!result.structure || Load<int>(result.structure, PropertiesSize) != result.elementSize)
                return {};
        }
        return result;
    }

    Property LookupProperty(const void* owner, const char* name, const char* propertyClass)
    {
        if (!owner || !name)
            return {};
        const auto* base = LookupClass("Core.Property");
        const auto* property = propertyClass ? LookupClass(propertyClass) : base;
        if (!base || !Derived(property, base))
            return {};
        // Link can update a registered property in place during package loading.
        using Key = std::tuple<const void*, std::string, const UClass*>;
        static std::map<Key, ObjectRef> cache;
        Key key{ owner, name, property };
        auto it = cache.find(key);
        if (it != cache.end() && !it->second.Open().empty())
        {
            auto declaring = Load<Header>(it->second.address, 0).outer;
            if (declaring && Derived(owner, declaring))
                return Describe(it->second.address, Load<int>(declaring, PropertiesSize), it->second.type);
        }

        for (int depth = 0; owner && depth < 128; ++depth, owner = Load<const void*>(owner, Super))
        {
            auto field = Load<const void*>(owner, Children);
            for (int n = 0; field && n < 8192; ++n, field = Load<const void*>(field, Next))
            {
                const auto h = Load<Header>(field, 0);
                if (!Live(h) || h.outer != owner)
                    return {};
                if (!Named(Name(h.name), name) || !Derived(h.type, property))
                    continue;
                auto result = Describe(field, Load<int>(owner, PropertiesSize), h.type);
                if (result.offset >= 0)
                    cache.insert_or_assign(std::move(key), MakeRef(field, h));
                return result;
            }
        }
        return {};
    }

    bool IsTemplate(const Header& h, const UClass* meta)
    {
        auto name = Name(h.name);
        if (name.empty() || Named(name.substr(0, 9), "Default__"))
            return true;
        auto outer = h.outer;
        for (int i = 0; outer && i < 64; ++i)
        {
            const auto parent = Load<Header>(outer, 0);
            auto parentName = Name(parent.name);
            if (!Live(parent) || parent.type == meta || parentName.empty() || Named(parentName.substr(0, 9), "Default__"))
                return true;
            outer = parent.outer;
        }
        return outer != nullptr;
    }
}

ue::View ue::ObjectRef::Open() const
{
    if (size < int(sizeof(Header)) || size > (1 << 20) || !InSlot(*this) || !Readable(address, size))
        return {};
    Header h;
    std::memcpy(&h, address, sizeof(h));
    return Matches(*this, h) ? View(static_cast<const std::byte*>(address), size_t(size)) : View{};
}

ue::ObjectRef ue::Reference(const void* object)
{
    const auto h = Load<Header>(object, 0);
    if (!Live(h))
        return {};
    auto ref = MakeRef(object, h);
    return InSlot(ref) ? ref : ObjectRef{};
}

bool ue::Validate()
{
    static bool valid = false;
    if (!valid)
    {
        auto object = LookupClass("Core.Object");
        auto actor = LookupClass("Engine.Actor");
        auto location = LookupProperty(actor, "Location", "Core.StructProperty");
        valid = location.offset >= int(sizeof(Header)) && location.elementSize == 12 && location.arrayDim == 1 &&
            Named(Name(Load<Header>(location.structure, 0).name), "Vector") &&
            Derived(actor, object) &&
            LookupProperty(object, "Outer", "Core.ObjectProperty").offset == offsetof(Header, outer) &&
            LookupProperty(object, "ObjectFlags", "Core.IntProperty").offset == offsetof(Header, flags) &&
            LookupProperty(object, "Name", "Core.NameProperty").offset == offsetof(Header, name) &&
            LookupProperty(object, "Class", "Core.ClassProperty").offset == offsetof(Header, type);
        if (valid)
            spdlog::info("PathTracing: validated UObject reflection, Actor.Location at {:#x}", location.offset);
        else
            WarnOnce("could not validate the UObject header and Engine.Actor.Location");
    }
    return valid;
}

const ue::UClass* ue::FindClass(const char* name)
{
    if (!name || !Validate())
        return nullptr;
    auto type = LookupClass(name);
    if (!type)
        WarnOnce(std::format("class {} unavailable", name));
    return type;
}

bool ue::IsA(const void* object, const UClass* type)
{
    auto h = Load<Header>(object, 0);
    return type && Live(h) && InSlot(MakeRef(object, h)) && Derived(h.type, type);
}


ue::Property ue::FindProperty(const UClass* type, const char* name, const char* propertyClass)
{
    if (!Validate() || !type || !name)
        return {};
    auto field = LookupProperty(type, name, propertyClass);
    if (field.offset < 0)
        WarnOnce(std::format("property {}.{} unavailable", Name(Load<Header>(type, 0).name), name));
    return field;
}

int ue::FindPropertyOffset(const UClass* type, const char* name)
{
    return FindProperty(type, name, nullptr).offset;
}

ue::Property ue::FindMember(Property parent, const char* name, const char* propertyClass)
{
    if (!parent.structure || !name || parent.arrayDim != 1)
        return {};
    auto member = LookupProperty(parent.structure, name, propertyClass);
    if (member.offset < 0)
    {
        WarnOnce(std::format("struct member {} unavailable", name));
        return {};
    }
    member.offset += parent.offset;
    return member;
}

void ue::ForEachObjectOfClass(const UClass* type, const std::function<void(ObjectRef)>& visit)
{
    ForEachObjectOfClass(std::span(&type, 1), visit);
}

void ue::ForEachObjectOfClass(std::span<const UClass* const> types, const std::function<void(ObjectRef)>& visit)
{
    if (types.empty() || !visit || !Validate())
        return;
    auto meta = LookupClass("Core.Class");
    if (!meta)
        return;
    std::vector<ObjectRef> matches;
    std::unordered_map<const UClass*, bool> accepted;
    Scan([&](const Header* h) {
        auto [it, fresh] = accepted.try_emplace(h->type);
        if (fresh)
            it->second = std::any_of(types.begin(), types.end(), [&](auto type) { return type && Derived(h->type, type); });
        if (it->second && !IsTemplate(*h, meta))
            matches.push_back(MakeRef(h, *h));
    });
    for (const auto& ref : matches)
    {
        if (!ref.Open().empty())
            visit(ref);
    }
}

std::optional<bool> ue::ReadBool(View object, Property field)
{
    auto mask = field.mask;
    field.mask = 0;
    auto word = Read<uint32_t>(object, field);
    if (!mask || !word)
        return {};
    return (*word & mask) != 0;
}

void ue::ForEachProperty(const void* object,
    const std::function<void(std::string_view name, std::string_view propertyClass, Property field)>& visit)
{
    if (!object || !visit || !Validate())
        return;
    const auto h = Load<Header>(object, 0);
    const auto* base = LookupClass("Core.Property");
    if (!Live(h) || !base)
        return;
    int depth = 0;
    for (const void* owner = h.type; owner && depth < 128; owner = Load<const void*>(owner, Super), ++depth)
    {
        const void* field = Load<const void*>(owner, Children);
        for (int n = 0; field && n < 8192; ++n, field = Load<const void*>(field, Next))
        {
            const auto f = Load<Header>(field, 0);
            if (!Live(f) || f.outer != owner)
                break;
            if (!Derived(f.type, base))
                continue;
            const auto property = Describe(field, Load<int>(owner, PropertiesSize), f.type);
            if (property.offset >= 0)
                visit(Name(f.name), Name(Load<Header>(f.type, 0).name), property);
        }
    }
}


std::vector<std::string> ue::EnumNames(const UClass* owner, const char* property)
{
    std::vector<std::string> names;
    if (!owner || !property || !Validate())
        return names;
    const auto* byteProperty = LookupClass("Core.ByteProperty");
    for (const void* type = owner; type; type = Load<const void*>(type, Super))
        for (const void* field = Load<const void*>(type, Children); field; field = Load<const void*>(field, Next))
        {
            const auto f = Load<Header>(field, 0);
            if (!Live(f) || f.outer != type)
                break;
            if (f.type != byteProperty || !Named(Name(f.name), property))
                continue;
            // UByteProperty::Enum; UEnum::Names, a TArray<FName> at +0x34 (ESurfaceType: 30)
            const void* e = Load<const void*>(field, TypeData);
            const auto data = Load<const int*>(e, 0x34);
            const int count = Load<int>(e, 0x38);
            for (int i = 0; data && i < count && i < 256; ++i)
                names.emplace_back(Name(Load<int>(data, size_t(i) * sizeof(int))));   // an FName is its index
            return names;
        }
    return names;
}
