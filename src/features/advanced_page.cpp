#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "smaa.hpp"
#include "turn_off_distance.hpp"

// The Advanced page's Shadow Resolution list gets VERY HIGH / ULTRA / MAXIMUM after the game's LOW / MEDIUM /
// HIGH, as levels 3-5 (shadow_resolution.cpp sizes them). The page's own handler reads names and values from a
// three-row table, so a pick past HIGH is handed to it as HIGH and the level and label are put right after;
// the same goes for the label it shows for a saved level it has no row for.
// Shadow Distance, beside it, is a dropdown of our own (TurnOffDistanceScale) built like the page's: its button
// opens its list over the page with the page's catch-all behind it, and the catch-all closes it. SMAA, beside
// Antialiasing, is a checkbox like the page's own rows.

namespace
{
    constexpr size_t Slot_OnEvent    = 3;    // thiscall(event) -> bool, RET 4
    constexpr size_t Slot_Initialize = 13;   // thiscall(package) -> bool, RET 4
    constexpr size_t Slot_Localize   = 18;   // thiscall()
    constexpr size_t Slot_Apply      = 20;   // thiscall()
    constexpr size_t Slot_Refresh    = 21;   // thiscall()
    constexpr size_t Slot_Defaults   = 22;   // thiscall()
    constexpr size_t AdvancedSlots   = 24;

    // Advanced settings handler
    constexpr ptrdiff_t Handler_Menus        = 0x14;
    constexpr ptrdiff_t Handler_Page         = 0x38;
    constexpr ptrdiff_t Handler_Initialized  = 0x3C;   // bool
    constexpr ptrdiff_t Handler_Modified     = 0x40;   // bool
    constexpr ptrdiff_t Handler_CatchAll     = 0x64;   // B_EmptyCatchAllButton child
    constexpr ptrdiff_t Handler_Refocus      = 0x6C;   // button child the catch-all gives focus back to
    constexpr ptrdiff_t Handler_Groups[]     = { 0x70, 0x84, 0x98, 0xAC };   // the four dropdowns
    constexpr ptrdiff_t Group_Open           = 0x10;   // byte; the list child is at +0
    constexpr ptrdiff_t Handler_ShadowList   = 0xAC;   // Lst_Shadow child
    constexpr ptrdiff_t Handler_ShadowItems  = 0xB4;   // Lst_Shadow element
    constexpr ptrdiff_t Handler_ShadowButton = 0xB8;   // B_ShadowResolution element

    constexpr ptrdiff_t Engine_Client      = 0x44;
    constexpr ptrdiff_t Client_ShadowLevel = 0xB4;     // saved Shadow Resolution level
    constexpr ptrdiff_t Menus_EventHandled = 0x14;     // bool
    constexpr ptrdiff_t Event_Id           = 0x04;
    constexpr ptrdiff_t Child_Element      = 0x08;
    constexpr ptrdiff_t Child_Flags        = 0x18;     // bit 0 visible
    constexpr ptrdiff_t Check_Checked      = 0x50;     // byte, a checkbox child's state after the click
    constexpr size_t    Check_SetChecked   = 0x1C / sizeof(void*);   // checkbox child vtable, thiscall(bool)
    constexpr ptrdiff_t Child_Id           = 0x04;
    constexpr ptrdiff_t Button_Label       = 0x28;     // wstring
    constexpr ptrdiff_t List_ItemsBegin    = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd      = 0x70;
    constexpr size_t    List_ItemSize      = 0x3C;
    constexpr ptrdiff_t List_Rows          = 0xA6;     // byte, rows shown; the page sets it to the item count
    constexpr ptrdiff_t List_Selected      = 0xA8;     // short
    constexpr ptrdiff_t List_B6            = 0xB6;     // Bind sets it on the page's lists; set alike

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

    constexpr uint32_t L_ShadowDistance   = Crc32("L_ShadowDistance");
    constexpr uint32_t B_ShadowDistance   = Crc32("B_ShadowDistance");
    constexpr uint32_t Lst_ShadowDistance = Crc32("Lst_ShadowDistance");
    constexpr uint32_t L_SMAA             = Crc32("L_SMAA");
    constexpr uint32_t B_SMAA             = Crc32("B_SMAA");
    constexpr uint32_t L_SMAAValue        = Crc32("L_SMAAValue");

    // The checkbox's ON / OFF are the game's own strings
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* GameSection = L"MenuSettings";

    constexpr const wchar_t* DistanceSection = L"ShadowDistance";
    constexpr float Distances[] = { 1.0f, 2.0f, 4.0f, 8.0f };   // TurnOffDistanceScale

    using OnEvent_t     = bool(__thiscall*)(void* self, void* event);
    using Initialize_t  = bool(__thiscall*)(void* self, void* package);
    using Action_t      = void(__thiscall*)(void* self);
    using ListAddItem_t = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using ListLayout_t  = void(__thiscall*)(void* list);
    using Assign_t      = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetFocus_t     = void(__thiscall*)(void* page, void* child);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using SetChecked_t   = void(__thiscall*)(void* child, bool checked);
    using SetText_t      = void(__thiscall*)(void* element, const wchar_t* text);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t    = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                   const wchar_t* language, int unknown, int optional);

    uintptr_t g_original[AdvancedSlots]{};
    int32_t*  g_pendingLevel = nullptr;   // the page's unsaved Shadow Resolution, -1 = none
    float     g_distance = 1.0f;   // shown on the page
    bool      g_smaa     = false;

    FindChild_t    g_findChild = nullptr;      // thiscall(page, id), RET 4
    SetText_t      g_setText = nullptr;        // thiscall(text element, text), RET 4
    SetLocalized_t g_setLocalized = nullptr;   // cdecl(page, id, section, key, package, caps)
    Localize_t     g_localize = nullptr;       // cdecl(section, key, package, 0, 0, 1)
    SetFocus_t     g_setFocus = nullptr;       // thiscall(page, child), RET 4
    ListSelect_t   g_listSelect = nullptr;     // thiscall(list, index, 0, 0), RET 0C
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

    uint8_t* Element(uint8_t* child)
    {
        return child ? Field<uint8_t*>(child, Child_Element) : nullptr;
    }

    bool Shown(uint8_t* child)
    {
        return child && (Field<uint8_t>(child, Child_Flags) & 1);
    }

    void Show(uint8_t* child, bool visible)
    {
        if (child)
            Field<uint8_t>(child, Child_Flags) = static_cast<uint8_t>((Field<uint8_t>(child, Child_Flags) & ~1) | (visible ? 1 : 0));
    }

    void Focus(uint8_t* handler, uint8_t* child)
    {
        if (child)
            g_setFocus(Field<void*>(handler, Handler_Page), child);
    }

    std::wstring DistanceText(float scale)
    {
        return std::format(L"{}X", scale);
    }

    void ShowDistance(uint8_t* handler)
    {
        auto button = Element(FindChild(handler, B_ShadowDistance));
        if (!button)
            return;

        const auto text = DistanceText(g_distance);
        g_assign(button + Button_Label, text.c_str(), text.size());

        auto found = std::find(std::begin(Distances), std::end(Distances), g_distance);
        if (auto list = Element(FindChild(handler, Lst_ShadowDistance)); list && found != std::end(Distances))
            g_listSelect(list, static_cast<int>(found - std::begin(Distances)), 0, 0);
    }

    void ShowSmaa(uint8_t* handler)
    {
        auto check = FindChild(handler, B_SMAA);
        if (!check)
            return;

        if ((Field<uint8_t>(check, Check_Checked) != 0) != g_smaa)
            reinterpret_cast<SetChecked_t>((*reinterpret_cast<uintptr_t**>(check))[Check_SetChecked])(check, g_smaa);

        if (auto value = Element(FindChild(handler, L_SMAAValue)))
            g_setText(value, g_localize(GameSection,
                g_smaa ? L"ON" : L"OFF", GamePackage, nullptr, 0, 1));
    }

    void Handled(uint8_t* handler)
    {
        Field<bool>(Field<uint8_t*>(handler, Handler_Menus), Menus_EventHandled) = true;
    }

    // Returns true when the event was the Shadow Distance row's own
    bool DistanceEvent(uint8_t* self, uint32_t id)
    {
        auto listChild = FindChild(self, Lst_ShadowDistance);
        if (!listChild)
            return false;

        auto catchAll = Field<uint8_t*>(self, Handler_CatchAll);

        if (id == B_ShadowDistance)
        {
            for (auto group : Handler_Groups)
            {
                Show(Field<uint8_t*>(self, group), false);
                Field<uint8_t>(self, group + Group_Open) = 0;
            }

            const bool open = !Shown(listChild);
            auto button = FindChild(self, B_ShadowDistance);
            Show(catchAll, open);
            Show(listChild, open);
            Field<uint8_t*>(self, Handler_Refocus) = open ? button : nullptr;
            Focus(self, open ? listChild : button);
            Handled(self);
            return true;
        }

        if (id == Lst_ShadowDistance)
        {
            Show(listChild, false);
            Show(catchAll, false);
            Field<uint8_t*>(self, Handler_Refocus) = nullptr;
            Focus(self, FindChild(self, B_ShadowDistance));

            const short index = Field<short>(Element(listChild), List_Selected);
            if (index >= 0 && static_cast<size_t>(index) < std::size(Distances))
            {
                g_distance = Distances[index];
                ShowDistance(self);
                if (g_distance != TurnOffDistance_Scale())
                    Field<bool>(self, Handler_Modified) = true;
            }
            Handled(self);
            return true;
        }

        // The catch-all, or anything else, closes it; the page's own code then hides the catch-all
        Show(listChild, false);
        return false;
    }

    bool __fastcall OnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);

        if (id == B_SMAA)
        {
            if (auto check = FindChild(self, B_SMAA))
            {
                g_smaa = Field<uint8_t>(check, Check_Checked) != 0;
                ShowSmaa(self);
                Field<bool>(self, Handler_Modified) = true;
            }
            Handled(self);
            return true;
        }

        if (DistanceEvent(self, id))
            return true;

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

    bool __fastcall Initialize(uint8_t* self, void*, void* package)
    {
        const bool wasInitialized = Field<bool>(self, Handler_Initialized);
        const bool ok = Original<Initialize_t>(Slot_Initialize)(self, package);
        if (!ok || wasInitialized)
            return ok;

        auto distanceChild = FindChild(self, Lst_ShadowDistance);
        if (auto distances = Element(distanceChild))
        {
            Show(distanceChild, false);
            Field<uint8_t>(distances, List_B6) = 1;
            if (ItemCount(distances) == 0)
            {
                for (float scale : Distances)
                    g_listAddItem(distances, DistanceText(scale).c_str(), 0);
                Field<uint8_t>(distances, List_Rows) = static_cast<uint8_t>(ItemCount(distances));
                g_listLayout(distances);
            }

            g_distance = TurnOffDistance_Scale();
            ShowDistance(self);
            spdlog::info("AdvancedPage: Shadow Distance row ready, {} items, showing {}", ItemCount(distances), g_distance);
        }
        else
        {
            spdlog::info("AdvancedPage: the Advanced page has no Shadow Distance row, stock options_PC in use");
        }

        g_smaa = Smaa_Enabled();
        ShowSmaa(self);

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

        g_distance = TurnOffDistance_Scale();
        ShowDistance(self);
        g_smaa = Smaa_Enabled();
        ShowSmaa(self);
    }

    void __fastcall Localize(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Localize)(self);

        if (auto page = Field<void*>(self, Handler_Page))
        {
            g_setLocalized(page, L_ShadowDistance, DistanceSection, L"Label", Package, true);
            g_setLocalized(page, L_SMAA, L"SMAA", L"Label", Package, true);
        }
    }

    void __fastcall Apply(uint8_t* self, void*)
    {
        if (FindChild(self, B_ShadowDistance) && g_distance != TurnOffDistance_Scale() && !TurnOffDistance_Set(g_distance))
        {
            g_distance = TurnOffDistance_Scale();
            ShowDistance(self);
        }

        if (FindChild(self, B_SMAA) && g_smaa != Smaa_Enabled() && !Smaa_Set(g_smaa))
        {
            g_smaa = Smaa_Enabled();
            ShowSmaa(self);
        }

        Original<Action_t>(Slot_Apply)(self);
    }

    void __fastcall Defaults(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Defaults)(self);

        if (FindChild(self, B_SMAA))
        {
            g_smaa = false;   // default in EnhancedSCCT.ini
            ShowSmaa(self);
            if (g_smaa != Smaa_Enabled())
                Field<bool>(self, Handler_Modified) = true;
        }

        if (!FindChild(self, B_ShadowDistance))
            return;

        g_distance = Distances[0];
        ShowDistance(self);
        if (g_distance != TurnOffDistance_Scale())
            Field<bool>(self, Handler_Modified) = true;
    }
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
        { Slot_Initialize, reinterpret_cast<void*>(&Initialize) },
        { Slot_Localize,   reinterpret_cast<void*>(&Localize) },
        { Slot_Apply,      reinterpret_cast<void*>(&Apply) },
        { Slot_Refresh,    reinterpret_cast<void*>(&Refresh) },
        { Slot_Defaults,   reinterpret_cast<void*>(&Defaults) },
    };

    auto advancedDtor = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 74 3A E8 ? ? ? ? 8B 4E 48 8B 01 FF 50 38");
    auto pendingRead  = hook::pattern("A1 ? ? ? ? 83 F8 FF 75 06 8B 87 B4 00 00 00");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto setText      = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
    auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    auto setFocus     = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
    auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
    auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
    auto listLayout   = hook::pattern("83 EC 0C 55 56 57 8B F1 8B 4E 04 33 FF");
    auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
    if (advancedDtor.size() != 1 || pendingRead.size() != 1 || findChild.size() != 1 || setText.size() != 1 ||
        setLocalized.size() != 1 || localize.size() != 1 || setFocus.size() != 1 || listSelect.size() != 1 ||
        listAddItem.size() != 1 || listLayout.size() != 1 || assignCall.size() != 1)
    {
        spdlog::error("AdvancedPage: pattern not found, not installed");
        return;
    }

    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_setText      = reinterpret_cast<SetText_t>(setText.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_setFocus     = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
    g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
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
