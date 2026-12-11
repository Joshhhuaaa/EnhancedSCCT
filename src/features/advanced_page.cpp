#include "stdafx.h"
#include "feature.hpp"
#include "advanced_page.hpp"
#include "pathtracing/pathtracing.hpp"
#include "scct_globals.hpp"

// The Advanced page's Shadow Resolution list gets VERY HIGH / ULTRA / MAXIMUM after the game's LOW / MEDIUM /
// HIGH, as levels 3-5 (shadow_resolution.cpp sizes them). The page's own handler reads names and values from a
// three-row table, so a pick past HIGH is handed to it as HIGH and the level and label are put right after;
// the same goes for the label it shows for a saved level it has no row for.
// With path tracing saved on, the rows it sets at the start of the game (pathtracing.cpp ForcedSettings) are greyed
// here and on the Shader Options page. Path tracing's own rows, SMAA and Shadow Distance are on the Enhanced tab's
// Graphics page (enhanced_graphics.cpp).

namespace
{
    constexpr size_t Slot_OnEvent    = 3;    // thiscall(event) -> bool, RET 4
    constexpr size_t Slot_Initialise = 13;   // thiscall(package) -> bool, RET 4
    constexpr size_t Slot_Refresh    = 21;   // thiscall()
    constexpr size_t AdvancedSlots   = 24;

    // Advanced settings handler
    constexpr ptrdiff_t Handler_Page         = 0x38;
    constexpr ptrdiff_t Handler_Initialised  = 0x3C;   // bool
    constexpr ptrdiff_t Handler_ShadowList   = 0xAC;   // Lst_Shadow child
    constexpr ptrdiff_t Handler_ShadowItems  = 0xB4;   // Lst_Shadow element
    constexpr ptrdiff_t Handler_ShadowButton = 0xB8;   // B_ShadowResolution element

    constexpr ptrdiff_t Engine_Client      = 0x44;
    constexpr ptrdiff_t Client_ShadowLevel = 0xB4;     // saved Shadow Resolution level
    constexpr ptrdiff_t Event_Id           = 0x04;
    constexpr ptrdiff_t Child_Id           = 0x04;
    constexpr ptrdiff_t Button_Label       = 0x28;     // wstring
    constexpr ptrdiff_t List_ItemsBegin    = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd      = 0x70;
    constexpr size_t    List_ItemSize      = 0x3C;
    constexpr ptrdiff_t List_Rows          = 0xA6;     // byte, rows shown; the page sets it to the item count
    constexpr ptrdiff_t List_Selected      = 0xA8;     // short

    constexpr int16_t HighLevel = 2;
    constexpr const wchar_t* Package = L"Localization\\Enhanced";
    constexpr const wchar_t* Section = L"ShadowResolution";
    constexpr const wchar_t* Levels[] = { L"VeryHigh", L"Ultra", L"Maximum" };   // 3, 4, 5

    // Magma names every element by the CRC-32 of its name in the .mgm
    constexpr uint32_t Crc32(std::string_view text)
    {
        uint32_t crc = 0xFFFFFFFF;
        for (char c : text)
        {
            crc ^= static_cast<uint8_t>(c);
            for (int bit = 0; bit < 8; ++bit)
                crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1)));
        }
        return ~crc;
    }

    // The game's rows path tracing sets (pathtracing.cpp ForcedSettings), locked while it is saved on
    constexpr uint32_t AdvancedLocked[] = { Crc32("B_Shader"), Crc32("B_Antialiasing"), Crc32("B_ShadowResolution"),
        Crc32("B_Trilinear"), Crc32("B_Specular"), Crc32("B_TextureHighRes"), Crc32("B_ShadowMapping") };
    constexpr uint32_t ShaderLocked[] = { Crc32("B_HDR_Rendering"), Crc32("B_Tone_Mapping"), Crc32("B_Parallax_Mapping"),
        Crc32("B_High_Q_Shadows") };

    using OnEvent_t     = bool(__thiscall*)(void* self, void* event);
    using Initialise_t  = bool(__thiscall*)(void* self, void* package);
    using Action_t      = void(__thiscall*)(void* self);
    using ListAddItem_t = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using ListLayout_t  = void(__thiscall*)(void* list);
    using Assign_t      = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetEnabled_t   = void(__thiscall*)(void* child, bool enabled);
    using Localize_t    = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                   const wchar_t* language, int unknown, int optional);

    uintptr_t g_original[AdvancedSlots]{};
    int32_t*  g_pendingLevel = nullptr;   // the page's unsaved Shadow Resolution, -1 = none
    bool      g_locked[std::size(AdvancedLocked)]{};   // rows greyed out by us, while path tracing is saved on

    FindChild_t    g_findChild = nullptr;      // thiscall(page, id), RET 4
    SetEnabled_t   g_setEnabled = nullptr;     // thiscall(child, enabled), RET 4; a disabled child is drawn grey
    Localize_t     g_localize = nullptr;       // cdecl(section, key, package, 0, 0, 1)
    ListAddItem_t  g_listAddItem = nullptr;    // thiscall(list, text, 0), RET 8
    ListLayout_t   g_listLayout = nullptr;     // thiscall(list)
    Assign_t       g_assign = nullptr;         // thiscall(wstring, text, length), RET 8

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    template <typename T>
    T Original(size_t slot)
    {
        return reinterpret_cast<T>(g_original[slot]);
    }

    size_t ItemCount(uint8_t* list)
    {
        return (Field<uint8_t*>(list, List_ItemsEnd) - Field<uint8_t*>(list, List_ItemsBegin)) / List_ItemSize;
    }

    bool IsExtra(int32_t level)
    {
        return level > HighLevel && level <= HighLevel + static_cast<int32_t>(std::size(Levels));
    }

    const wchar_t* Text(int32_t level)
    {
        return g_localize(Section, Levels[level - HighLevel - 1], Package, nullptr, 0, 1);
    }

    void ShowLevel(uint8_t* handler, int32_t level)
    {
        auto button = Field<uint8_t*>(handler, Handler_ShadowButton);
        if (!button || !IsExtra(level))
            return;

        auto text = Text(level);
        g_assign(button + Button_Label, text, wcslen(text));
    }

    uint8_t* FindChild(uint8_t* handler, uint32_t id)
    {
        auto page = Field<void*>(handler, Handler_Page);
        return page ? g_findChild(page, id) : nullptr;
    }

    // Path tracing sets these rows at the start of the game: they are locked while it is saved on. Only a lock of
    // ours is lifted, so the page's own greying stays.
    void ShowLocks(uint8_t* handler)
    {
        const bool on = PathTracing_Setting() && PathTracing_ForcesGameSettings();
        for (size_t i = 0; i < std::size(AdvancedLocked); ++i)
        {
            auto row = FindChild(handler, AdvancedLocked[i]);
            if (!row)
                continue;
            if (on)
            {
                g_setEnabled(row, false);
                g_locked[i] = true;
            }
            else if (std::exchange(g_locked[i], false))
                g_setEnabled(row, true);
        }
    }

    bool __fastcall OnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);

        auto listChild = Field<uint8_t*>(self, Handler_ShadowList);
        auto list      = Field<uint8_t*>(self, Handler_ShadowItems);

        if (!listChild || !list || Field<uint32_t>(event, Event_Id) != Field<uint32_t>(listChild, Child_Id))
            return Original<OnEvent_t>(Slot_OnEvent)(self, event);

        const int16_t picked = Field<int16_t>(list, List_Selected);
        if (!IsExtra(picked))
            return Original<OnEvent_t>(Slot_OnEvent)(self, event);

        Field<int16_t>(list, List_Selected) = HighLevel;
        const bool result = Original<OnEvent_t>(Slot_OnEvent)(self, event);
        Field<int16_t>(list, List_Selected) = picked;

        *g_pendingLevel = picked;
        ShowLevel(self, picked);
        return result;
    }

    bool __fastcall Initialise(uint8_t* self, void*, void* package)
    {
        const bool wasInitialised = Field<bool>(self, Handler_Initialised);
        const bool ok = Original<Initialise_t>(Slot_Initialise)(self, package);
        if (!ok || wasInitialised)
            return ok;

        ShowLocks(self);

        auto list = Field<uint8_t*>(self, Handler_ShadowItems);
        if (!list)
            return ok;

        // Without HIGH (the device test the page makes) the extra levels are not offered either
        if (ItemCount(list) != HighLevel + 1)
        {
            spdlog::info("AdvancedPage: the shadow menu offers {} levels, none added", ItemCount(list));
            return ok;
        }

        for (int32_t level = HighLevel + 1; IsExtra(level); ++level)
            g_listAddItem(list, Text(level), 0);

        // As the page does after filling a list: every item shown, no scrolling
        Field<uint8_t>(list, List_Rows) = static_cast<uint8_t>(ItemCount(list));
        g_listLayout(list);

        spdlog::info("AdvancedPage: shadow levels 3-5 added, {} in the list", ItemCount(list));
        return ok;
    }

    void __fastcall Refresh(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Refresh)(self);

        auto engine = scct::GEngine;
        auto client = engine ? Field<uint8_t*>(static_cast<uint8_t*>(engine), Engine_Client) : nullptr;
        if (client)
            ShowLevel(self, Field<int32_t>(client, Client_ShadowLevel));

        ShowLocks(self);
    }
}

void AdvancedPage_ShaderOptionsShown(uint8_t* page)
{
    // The page has no handler of ours: it is greyed each tick it is on top, a no-op once it is (SetEnabled returns
    // early on no change)
    if (!page || !g_findChild || !g_setEnabled || !PathTracing_Setting() || !PathTracing_ForcesGameSettings())
        return;
    for (uint32_t id : ShaderLocked)
        if (auto row = g_findChild(page, id))
            g_setEnabled(row, false);
}

FEATURE(PreInit, AdvancedPage)
{
    struct Patch
    {
        size_t slot;
        void*  replacement;
    };

    const Patch patches[] = {
        { Slot_OnEvent,    reinterpret_cast<void*>(&OnEvent) },
        { Slot_Initialise, reinterpret_cast<void*>(&Initialise) },
        { Slot_Refresh,    reinterpret_cast<void*>(&Refresh) },
    };

    auto advancedDtor = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 74 3A E8 ? ? ? ? 8B 4E 48 8B 01 FF 50 38");
    auto pendingRead  = hook::pattern("A1 ? ? ? ? 83 F8 FF 75 06 8B 87 B4 00 00 00");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto setEnabled   = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB 80 E3 01 3A D8 5B 74 22");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
    auto listLayout   = hook::pattern("83 EC 0C 55 56 57 8B F1 8B 4E 04 33 FF");
    auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
    if (advancedDtor.size() != 1 || pendingRead.size() != 1 || findChild.size() != 1 || setEnabled.size() != 1 ||
        localize.size() != 1 || listAddItem.size() != 1 || listLayout.size() != 1 || assignCall.size() != 1)
    {
        spdlog::error("AdvancedPage: pattern not found, not installed");
        return;
    }

    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_setEnabled   = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_listAddItem  = reinterpret_cast<ListAddItem_t>(listAddItem.get_first(0));
    g_listLayout   = reinterpret_cast<ListLayout_t>(listLayout.get_first(0));
    g_assign       = reinterpret_cast<Assign_t>(injector::GetBranchDestination(assignCall.get_first(0x16)).as_int());
    g_pendingLevel = *pendingRead.get_first<int32_t*>(1);

    // The Advanced handler's destructor puts its vtable back
    auto vtable = *advancedDtor.get_first<uintptr_t*>(2);

    for (const auto& patch : patches)
    {
        if (!scct::IsExeCode(vtable[patch.slot]))
        {
            spdlog::error("AdvancedPage: Advanced vtable slot {} is {:08X}, not the exe's code; not installed",
                patch.slot, vtable[patch.slot]);
            return;
        }
    }

    DWORD previous = 0;
    if (!VirtualProtect(vtable, AdvancedSlots * sizeof(uintptr_t), PAGE_READWRITE, &previous))
    {
        spdlog::error("AdvancedPage: VirtualProtect on the Advanced vtable failed ({})", GetLastError());
        return;
    }

    std::copy_n(vtable, AdvancedSlots, g_original);
    for (const auto& patch : patches)
        vtable[patch.slot] = reinterpret_cast<uintptr_t>(patch.replacement);

    VirtualProtect(vtable, AdvancedSlots * sizeof(uintptr_t), previous, &previous);
    spdlog::info("AdvancedPage: Advanced handler slots patched");
}
