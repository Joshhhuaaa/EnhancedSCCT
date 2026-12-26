#include "stdafx.h"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "display_mode.hpp"
#include "fps_limit.hpp"

// Display Mode and FPS Limit use the same dropdown pattern as Resolution.
// Borderless uses the monitor's native size, so the Resolution button is disabled.
// Display Mode and FPS Limit changes are applied when the page is saved.

namespace
{

    constexpr size_t Slot_OnEvent    = 3;
    constexpr size_t Slot_Initialize = 13;
    constexpr size_t Slot_Localize   = 18;
    constexpr size_t Slot_Apply      = 20;
    constexpr size_t Slot_Refresh    = 21;
    constexpr size_t Slot_Defaults   = 22;
    constexpr size_t DisplaySlots    = 24;

    // Display settings handler
    constexpr ptrdiff_t Handler_Menus       = 0x14;
    constexpr ptrdiff_t Handler_Page        = 0x38;
    constexpr ptrdiff_t Handler_Initialized = 0x3C;   // bool
    constexpr ptrdiff_t Handler_Modified    = 0x40;   // bool
    constexpr ptrdiff_t Handler_PendingX    = 0x44;   // resolution picked in the list
    constexpr ptrdiff_t Handler_PendingY    = 0x48;
    constexpr ptrdiff_t Handler_ResList     = 0x5C;   // Lst_Resolutions child
    constexpr ptrdiff_t Handler_ResButton   = 0x64;   // B_Resolution child
    constexpr ptrdiff_t Handler_ResElement  = 0x68;   // B_Resolution element
    constexpr ptrdiff_t Handler_CatchAll    = 0x6C;   // B_EmptyCatchAllButton child
    constexpr ptrdiff_t Handler_ResSlider   = 0x70;   // Slider_resolution child

    constexpr ptrdiff_t Menus_EventHandled = 0x14;    // bool
    constexpr ptrdiff_t Event_Id           = 0x04;
    constexpr ptrdiff_t Child_Element      = 0x08;
    constexpr ptrdiff_t Child_Flags        = 0x18;    // bit 0 visible
    constexpr ptrdiff_t Child_State        = 0x4C;    // bit 1 enabled
    constexpr ptrdiff_t Button_Label       = 0x28;    // wstring
    constexpr ptrdiff_t List_ItemsBegin    = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd      = 0x70;
    constexpr size_t    List_ItemSize      = 0x3C;
    constexpr ptrdiff_t List_Selected      = 0xA8;    // short
    constexpr ptrdiff_t List_B6            = 0xB6;    // the handler sets it on Lst_Resolutions; set alike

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

    constexpr uint32_t L_DisplayMode         = Crc32("L_DisplayMode");
    constexpr uint32_t B_DisplayMode         = Crc32("B_DisplayMode");
    constexpr uint32_t Lst_DisplayModes      = Crc32("Lst_DisplayModes");
    constexpr uint32_t B_Resolution          = Crc32("B_Resolution");
    constexpr uint32_t B_EmptyCatchAllButton = Crc32("B_EmptyCatchAllButton");
    constexpr uint32_t L_FPSLimit            = Crc32("L_FPSLimit");
    constexpr uint32_t B_FPSLimit            = Crc32("B_FPSLimit");
    constexpr uint32_t Lst_FPSLimit          = Crc32("Lst_FPSLimit");
    constexpr uint32_t Slider_FPSLimit       = Crc32("Slider_FPSLimit");
    static_assert(B_Resolution == 0x1DCFA2CE && Lst_DisplayModes == 0x8108D04D);

    constexpr const wchar_t* Package = L"Localization\\Enhanced";
    constexpr const wchar_t* Section = L"DisplayMode";
    struct Mode
    {
        int32_t        value;   // as DisplayMode in the ini
        const wchar_t* key;
    };

    constexpr int32_t Borderless = 1;
    constexpr Mode Modes[] = { { 0, L"Fullscreen" }, { 2, L"Windowed" }, { Borderless, L"Borderless" } };

    constexpr const wchar_t* FpsSection = L"FPSLimit";
    constexpr int32_t FpsLimits[] = { 30, 40, 50, 60, 75, 90, 100, 120, 144, 165, 180, 200, 240, 300, 360, -1, 0 };   // -1 = refresh rate, 0 = none
    constexpr int32_t DefaultFps  = 60;   // default in EnhancedSCCT.ini

    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Initialize_t   = bool(__thiscall*)(void* self, void* package);
    using Action_t       = void(__thiscall*)(void* self);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetFocus_t     = void(__thiscall*)(void* page, void* child);
    using ListAddItem_t  = void(__thiscall*)(void* list, const wchar_t* text, int unknown);
    using ListSelect_t   = bool(__thiscall*)(void* list, int index, int unknown1, int unknown2);
    using Assign_t       = void*(__thiscall*)(void* string, const wchar_t* text, size_t length);
    using SetEnabled_t   = void(__thiscall*)(void* child, bool enabled);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);

    uintptr_t g_original[DisplaySlots]{};
    int32_t   g_pending = 0;   // shown on the page
    int32_t   g_fps     = DefaultFps;

    FindChild_t    g_findChild = nullptr;
    SetLocalized_t g_setLocalized = nullptr;
    Localize_t     g_localize = nullptr;
    SetFocus_t     g_setFocus = nullptr;
    ListSelect_t   g_listSelect = nullptr;
    ListAddItem_t  g_listAddItem = nullptr;
    SetEnabled_t   g_setEnabled = nullptr;
    Assign_t       g_assign = nullptr;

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

    const wchar_t* Text(const wchar_t* key)
    {
        return g_localize(Section, key, Package, nullptr, 0, 1);
    }

    size_t IndexOf(int32_t value)
    {
        for (size_t i = 0; i < std::size(Modes); ++i)
            if (Modes[i].value == value)
                return i;
        return 0;
    }

    // Borderless shows the monitor's size, unlocking restores the page's resolution
    void ShowResolution(uint8_t* handler)
    {
        auto child  = Field<uint8_t*>(handler, Handler_ResButton);
        auto button = Field<uint8_t*>(handler, Handler_ResElement);
        if (!child || !button)
            return;

        int32_t width  = Field<int32_t>(handler, Handler_PendingX);
        int32_t height = Field<int32_t>(handler, Handler_PendingY);
        const bool locked = g_pending == Borderless && DisplayMode_NativeSize(width, height);
        const bool wasLocked = !(Field<uint8_t>(child, Child_State) & 2);
        if (!locked && !wasLocked)
            return;

        const std::wstring text = std::format(L"{} X {}", width, height);
        g_assign(button + Button_Label, text.c_str(), text.size());
        g_setEnabled(child, !locked);
    }

    void ShowPending(uint8_t* handler)
    {
        const size_t index = IndexOf(g_pending);

        if (auto list = Element(FindChild(handler, Lst_DisplayModes)))
            g_listSelect(list, static_cast<int>(index), 0, 0);

        if (auto button = Element(FindChild(handler, B_DisplayMode)))
        {
            auto text = Text(Modes[index].key);
            g_assign(button + Button_Label, text, wcslen(text));
        }

        ShowResolution(handler);
    }

    std::wstring FpsText(int32_t fps)
    {
        if (fps > 0)
            return std::format(L"{} FPS", fps);
        return g_localize(FpsSection, fps ? L"RefreshRate" : L"Unlimited", Package, nullptr, 0, 1);
    }

    void ShowFps(uint8_t* handler)
    {
        auto button = Element(FindChild(handler, B_FPSLimit));
        if (!button)
            return;

        const auto text = FpsText(g_fps);
        g_assign(button + Button_Label, text.c_str(), text.size());

        auto found = std::find(std::begin(FpsLimits), std::end(FpsLimits), g_fps < 0 ? -1 : g_fps);
        if (auto list = Element(FindChild(handler, Lst_FPSLimit)); list && found != std::end(FpsLimits))
            g_listSelect(list, static_cast<int>(found - std::begin(FpsLimits)), 0, 0);
    }

    void ShowFpsList(uint8_t* handler, bool visible)
    {
        Show(FindChild(handler, Lst_FPSLimit), visible);
        Show(FindChild(handler, Slider_FPSLimit), visible);
    }

    void EventHandled(uint8_t* handler, bool handled)
    {
        Field<bool>(Field<uint8_t*>(handler, Handler_Menus), Menus_EventHandled) = handled;
    }

    bool __fastcall OnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);
        auto listChild = FindChild(self, Lst_DisplayModes);
        auto fpsList = FindChild(self, Lst_FPSLimit);
        auto catchAll = Field<uint8_t*>(self, Handler_CatchAll);

        if (fpsList && id == B_FPSLimit)
        {
            const bool open = !Shown(fpsList);
            Show(Field<uint8_t*>(self, Handler_ResList), false);
            Show(Field<uint8_t*>(self, Handler_ResSlider), false);
            Show(listChild, false);
            Show(catchAll, open);
            ShowFpsList(self, open);
            Focus(self, open ? fpsList : FindChild(self, B_FPSLimit));
            EventHandled(self, false);
            return false;
        }

        if (fpsList && id == Lst_FPSLimit)
        {
            ShowFpsList(self, false);
            Show(catchAll, false);
            Focus(self, FindChild(self, B_FPSLimit));

            const short index = Field<short>(Element(fpsList), List_Selected);
            if (index >= 0 && static_cast<size_t>(index) < std::size(FpsLimits))
            {
                g_fps = FpsLimits[index];
                ShowFps(self);
                if (g_fps != FPSLimit_Current())
                    Field<bool>(self, Handler_Modified) = true;
            }
            EventHandled(self, false);
            return false;
        }

        if (listChild && id == B_DisplayMode)
        {
            const bool open = !Shown(listChild);
            Show(Field<uint8_t*>(self, Handler_ResList), false);
            Show(Field<uint8_t*>(self, Handler_ResSlider), false);
            ShowFpsList(self, false);
            Show(catchAll, open);
            Show(listChild, open);
            Focus(self, open ? listChild : FindChild(self, B_DisplayMode));
            EventHandled(self, false);
            return false;
        }

        if (listChild && id == Lst_DisplayModes)
        {
            Show(listChild, false);
            Show(catchAll, false);
            Focus(self, FindChild(self, B_DisplayMode));

            const short index = Field<short>(Element(listChild), List_Selected);
            if (index >= 0 && static_cast<size_t>(index) < std::size(Modes))
            {
                g_pending = Modes[index].value;
                ShowPending(self);
                if (g_pending != DisplayMode_Current())
                    Field<bool>(self, Handler_Modified) = true;
            }
            EventHandled(self, false);
            return false;
        }

        if (listChild && id == B_Resolution && g_pending == Borderless)
        {
            EventHandled(self, false);
            return false;
        }

        // The stock handler toggles the catch-all along with its own list, so ours hand it back hidden
        if ((Shown(listChild) || Shown(fpsList)) && (id == B_Resolution || id == B_EmptyCatchAllButton))
        {
            Show(listChild, false);
            ShowFpsList(self, false);
            Show(catchAll, false);
        }

        return Original<OnEvent_t>(Slot_OnEvent)(self, event);
    }

    bool __fastcall Initialize(uint8_t* self, void*, void* package)
    {
        const bool wasInitialized = Field<bool>(self, Handler_Initialized);
        const bool ok = Original<Initialize_t>(Slot_Initialize)(self, package);
        if (!ok || wasInitialized)
            return ok;

        if (auto fpsList = Element(FindChild(self, Lst_FPSLimit)))
        {
            ShowFpsList(self, false);
            Field<uint8_t>(fpsList, List_B6) = 1;
            if (Field<uint8_t*>(fpsList, List_ItemsBegin) == Field<uint8_t*>(fpsList, List_ItemsEnd))
            {
                for (int32_t fps : FpsLimits)
                    g_listAddItem(fpsList, FpsText(fps).c_str(), 0);
            }

            g_fps = FPSLimit_Current();
            ShowFps(self);
        }

        auto listChild = FindChild(self, Lst_DisplayModes);
        auto list = Element(listChild);
        if (!list || !Element(FindChild(self, B_DisplayMode)))
        {
            spdlog::info("DisplayPage: the Display page has no Display Mode row, stock options_PC in use");
            return ok;
        }

        Show(listChild, false);
        Field<uint8_t>(list, List_B6) = 1;

        if (Field<uint8_t*>(list, List_ItemsBegin) == Field<uint8_t*>(list, List_ItemsEnd))
        {
            for (const auto& mode : Modes)
                g_listAddItem(list, Text(mode.key), 0);
        }

        g_pending = DisplayMode_Current();
        ShowPending(self);
        spdlog::info("DisplayPage: Display Mode row ready, {} items, showing {}",
            (Field<uint8_t*>(list, List_ItemsEnd) - Field<uint8_t*>(list, List_ItemsBegin)) / List_ItemSize, g_pending);
        return ok;
    }

    void __fastcall Localize(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Localize)(self);

        if (auto page = Field<void*>(self, Handler_Page))
        {
            g_setLocalized(page, L_DisplayMode, Section, L"Label", Package, true);
            g_setLocalized(page, L_FPSLimit, FpsSection, L"Label", Package, true);
        }
    }

    void __fastcall Apply(uint8_t* self, void*)
    {
        if (FindChild(self, B_FPSLimit) && g_fps != FPSLimit_Current() && !FPSLimit_Set(g_fps))
        {
            g_fps = FPSLimit_Current();
            ShowFps(self);
        }

        if (FindChild(self, Lst_DisplayModes))
        {
            // Borderless saves the monitor's size as the page's resolution, so the stock SETRES matches it
            int32_t width = 0, height = 0;
            if (g_pending == Borderless && DisplayMode_NativeSize(width, height))
            {
                Field<int32_t>(self, Handler_PendingX) = width;
                Field<int32_t>(self, Handler_PendingY) = height;
            }

            if (g_pending != DisplayMode_Current() &&
                !DisplayMode_Change(g_pending, Field<int32_t>(self, Handler_PendingX), Field<int32_t>(self, Handler_PendingY)))
            {
                g_pending = DisplayMode_Current();
                ShowPending(self);
            }

            // Before the stock Apply, whose SETRES ends in the SaveConfig that stores it
            DisplayMode_KeepResolution(Field<int32_t>(self, Handler_PendingX), Field<int32_t>(self, Handler_PendingY));
        }

        Original<Action_t>(Slot_Apply)(self);
    }

    void __fastcall Refresh(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Refresh)(self);
        g_pending = DisplayMode_Current();
        ShowPending(self);
        g_fps = FPSLimit_Current();
        ShowFps(self);
    }

    void __fastcall Defaults(uint8_t* self, void*)
    {
        Original<Action_t>(Slot_Defaults)(self);
        g_pending = Modes[0].value;
        ShowPending(self);
        g_fps = DefaultFps;
        ShowFps(self);
    }
}

FEATURE(PreInit, DisplayPage)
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

    auto displayDtor  = hook::pattern("C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? 74 35 E8 ? ? ? ? 53 8D 4E 74 89 5E 44 89 5E 48");
    auto findChild    = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto setLocalized = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize     = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    auto setFocus     = hook::pattern("56 57 8B F9 8B 4F 24 85 C9 74 05 8B 01");
    auto listSelect   = hook::pattern("51 53 55 56 8B F1 8B 46 6C 57 66 8B BE A8 00 00 00");
    auto listAddItem  = hook::pattern("8B 44 24 08 83 EC 3C 55 8B 6C 24 44");
    auto setEnabled   = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB");
    auto assignCall   = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 28 E8 ? ? ? ? 5F 5E C2 04 00");
    if (displayDtor.size() != 1 || findChild.size() != 1 || setLocalized.size() != 1 || localize.size() != 1 ||
        setFocus.size() != 1 || listSelect.size() != 1 || listAddItem.size() != 1 || setEnabled.size() != 1 ||
        assignCall.size() != 1)
    {
        spdlog::error("DisplayPage: pattern not found, not installed");
        return;
    }

    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_setFocus     = reinterpret_cast<SetFocus_t>(setFocus.get_first(0));
    g_listSelect   = reinterpret_cast<ListSelect_t>(listSelect.get_first(0));
    g_listAddItem  = reinterpret_cast<ListAddItem_t>(listAddItem.get_first(0));
    g_setEnabled   = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));
    g_assign       = reinterpret_cast<Assign_t>(injector::GetBranchDestination(assignCall.get_first(0x16)).as_int());

    // The Display handler's destructor puts its vtable back
    auto vtable = *displayDtor.get_first<uintptr_t*>(2);

    for (const auto& patch : patches)
    {
        if (!scct::IsExeCode(vtable[patch.slot]))
        {
            spdlog::error("DisplayPage: Display vtable slot {} is {:08X}, not the exe's code; not installed",
                patch.slot, vtable[patch.slot]);
            return;
        }
    }

    DWORD previous = 0;
    if (!VirtualProtect(vtable, DisplaySlots * sizeof(uintptr_t), PAGE_READWRITE, &previous))
    {
        spdlog::error("DisplayPage: VirtualProtect on the Display vtable failed ({})", GetLastError());
        return;
    }

    std::copy_n(vtable, DisplaySlots, g_original);
    for (const auto& patch : patches)
        vtable[patch.slot] = reinterpret_cast<uintptr_t>(patch.replacement);

    VirtualProtect(vtable, DisplaySlots * sizeof(uintptr_t), previous, &previous);

    spdlog::info("DisplayPage: Display handler slots patched");
}
