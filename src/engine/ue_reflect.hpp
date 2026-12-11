#pragma once

#include <cstddef>
#include <cstdint>
#include <cstring>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>
#include <type_traits>

// The engine owns these objects. Use reflection on the game/render thread.
namespace ue
{
    struct UStruct;
    struct UClass;
    struct Property
    {
        int offset = -1;
        uint16_t elementSize = 0;
        uint16_t arrayDim = 0;
        uint32_t mask = 0;
        const UStruct* structure = nullptr;
    };

    using View = std::span<const std::byte>;

    struct ObjectRef
    {
        const void* address = nullptr;
        const UClass* type = nullptr;
        int index = -1;
        int name = -1;
        int size = 0;

        View Open() const;
        bool operator==(const ObjectRef&) const = default;
    };

    bool Validate();
    const UClass* FindClass(const char* name);
    bool IsA(const void* object, const UClass* type);
    Property FindProperty(const UClass* type, const char* name, const char* propertyClass);
    int FindPropertyOffset(const UClass* type, const char* name);
    Property FindMember(Property parent, const char* name, const char* propertyClass);
    ObjectRef Reference(const void* object);
    void ForEachObjectOfClass(const UClass* type, const std::function<void(ObjectRef)>& visit);
    void ForEachObjectOfClass(std::span<const UClass* const> types, const std::function<void(ObjectRef)>& visit);

    template<class T>
    std::optional<T> Read(View object, Property field, unsigned element = 0)
    {
        static_assert(std::is_trivially_copyable_v<T>);
        if (field.offset < 0 || element >= field.arrayDim || field.mask || sizeof(T) != field.elementSize)
            return {};
        const uint64_t offset = uint64_t(field.offset) + uint64_t(element) * field.elementSize;
        if (offset > object.size() || sizeof(T) > object.size() - offset)
            return {};
        T value;
        std::memcpy(&value, object.data() + size_t(offset), sizeof(value));
        return value;
    }

    std::optional<bool> ReadBool(View object, Property field);

    // Every property of an object's class and its parents (diagnostics): its name, its property class's name
    // (ByteProperty, ObjectProperty...) and where it lies
    void ForEachProperty(const void* object,
        const std::function<void(std::string_view name, std::string_view propertyClass, Property field)>& visit);
    // The value names of the enum a byte property of a class (or its parents) takes (diagnostics)
    std::vector<std::string> EnumNames(const UClass* owner, const char* property);
}
