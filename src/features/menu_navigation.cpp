#include "stdafx.h"
#include "feature.hpp"
#include "menu_navigation.hpp"
#include "button_prompts.hpp"
#include "virtual_keyboard.hpp"
#include "coop_netsync.hpp"


// Add D-pad navigation, A as Enter, and map B/Back and the right mouse button to Escape in menus. On the pause menu's own page
// they close it, as Escape does, instead of playing the page's back sound.
constexpr bool bMenuNavigation = true;

namespace
{
    constexpr int IK_LeftMouse  = 0x01;
    constexpr int IK_RightMouse = 0x02;
    constexpr int IK_Escape     = 0x1B;
    constexpr int IK_DPadUp     = 0x97;
    constexpr int IK_DPadDown   = 0x98;
    constexpr int IK_DPadLeft   = 0x99;
    constexpr int IK_DPadRight  = 0x9A;
    constexpr int IK_AnalogUp   = 0xC4;
    constexpr int IK_AnalogRight = 0xC7;
    constexpr int IK_Joy1       = 0xC8;   // A
    constexpr int IK_Joy2       = 0xC9;   // B
    constexpr int IK_Joy8       = 0xCF;   // Back
    constexpr int IK_MouseX     = 0xE4;
    constexpr int IK_MouseY     = 0xE5;

    constexpr ptrdiff_t Interaction_Menus   = 0x40;
    constexpr ptrdiff_t Page_Id             = 0x14;
    constexpr ptrdiff_t Page_Focus          = 0x24;
    constexpr ptrdiff_t Context_PagesBegin  = 0x04;   // 8-byte entries, the page first
    constexpr ptrdiff_t Context_PagesEnd    = 0x08;
    constexpr size_t    ThrowMenuEventSlot  = 37;   // thiscall(interaction, EMenuEvent, int, int)
    constexpr int       eMenuEvent_Pause    = 6;

    // Magma names every page by the CRC-32 of its name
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

    constexpr uint32_t P_Pause = Crc32("P_Pause");
    constexpr uint32_t P_Opsat = Crc32("P_Opsat");
    constexpr uint32_t P_hud     = Crc32("P_hud");
    constexpr uint32_t P_hudCoop = Crc32("P_hudCoop");

    struct MenuKey { int key; int menuKey; };
    constexpr MenuKey kAdded[] = {
        { IK_DPadUp,    VK_UP     },
        { IK_DPadDown,  VK_DOWN   },
        { IK_DPadLeft,  VK_LEFT   },
        { IK_DPadRight, VK_RIGHT  },
        // A page that translates keys through their bindings (translateMagmaKeys) gets A as Interaction's Enter
        // before this table is read; one shown over gameplay, as Alt+F4's quit box, does not
        { IK_Joy1,      VK_RETURN },
        { IK_Joy2,      VK_ESCAPE },
        { IK_Joy8,      VK_ESCAPE },
    };

    SafetyHookInline g_fillMenuKeys{};
    SafetyHookInline g_pressState{};
    SafetyHookInline g_releaseState{};
    SafetyHookInline g_holdState{};
    SafetyHookInline g_axis{};
    SafetyHookInline g_mouseMove{};
    bool s_hudMouseMove = false;
    int* g_menuKeys = nullptr;

    using Context_t   = void*(__thiscall*)(void* menus);
    using TopPage_t   = uint8_t*(__thiscall*)(void* context, char withFocus);
    using ThrowMenu_t = void(__thiscall*)(void* interaction, int menuEvent, int param1, int param2);

    Context_t g_context = nullptr;
    TopPage_t g_topPage = nullptr;

    uint8_t* s_pressPage[256]{};
    bool     s_swallowRelease[256]{};
    bool     s_rightClickStock = false;
    float    s_heldFor[256]{};          // co-op: replayed time a direction has been held, and its next repeat
    float    s_nextRepeat[256]{};
    bool     s_repeating = false;
    bool     s_loggedNetHold = false;

    bool BytesAre(uintptr_t at, std::initializer_list<uint8_t> expected)
    {
        return std::equal(expected.begin(), expected.end(), reinterpret_cast<const uint8_t*>(at));
    }

    bool IsBackKey(int key)
    {
        return key == IK_RightMouse || key == IK_Joy2 || key == IK_Joy8 || key == IK_Escape;
    }

    uint8_t* Context(void* interaction)
    {
        auto menus = *reinterpret_cast<void**>(static_cast<uint8_t*>(interaction) + Interaction_Menus);
        return menus ? static_cast<uint8_t*>(g_context(menus)) : nullptr;
    }

    uint8_t* TopPage(void* interaction)
    {
        auto context = Context(interaction);
        return context ? g_topPage(context, 0) : nullptr;
    }

    // The OPSAT map pans on a right-button drag, and its pages and popups all sit above P_Opsat
    bool OpsatOpen(void* interaction)
    {
        auto context = Context(interaction);
        if (!context)
            return false;

        auto begin = *reinterpret_cast<uint8_t**>(context + Context_PagesBegin);
        auto end   = *reinterpret_cast<uint8_t**>(context + Context_PagesEnd);
        for (auto entry = begin; begin && entry < end; entry += 8)
        {
            auto page = *reinterpret_cast<uint8_t**>(entry);
            if (page && *reinterpret_cast<uint32_t*>(page + Page_Id) == P_Opsat)
                return true;
        }
        return false;
    }

    bool HudOnTop(void* interaction)
    {
        auto page = TopPage(interaction);
        auto id   = page ? *reinterpret_cast<uint32_t*>(page + Page_Id) : 0;
        return id == P_hud || id == P_hudCoop;
    }

    // The HUD has no cursor, but a left click still hit-tests wherever the hidden one was last left, which can
    // pick an item from the interaction list
    bool IsHudClick(void* interaction, int key)
    {
        return key == IK_LeftMouse && HudOnTop(interaction);
    }

    // Mouse movement also moves the hidden cursor over the HUD, and hovering an interaction highlights it. The
    // axis handler also feeds the camera, so only its last step, which stores the cursor and hit-tests, is skipped.
    int __fastcall Axis_Hook(void* self, void*, int key, float delta)
    {
        s_hudMouseMove = (key == IK_MouseX || key == IK_MouseY) && HudOnTop(self);
        int result = g_axis.thiscall<int>(self, key, delta);
        s_hudMouseMove = false;
        return result;
    }

    char __fastcall MouseMove_Hook(void* self, void*, void* event)
    {
        if (s_hudMouseMove)
            return 0;

        return g_mouseMove.thiscall<char>(self, event);
    }

    // The menus take mouse buttons as clicks on whatever is under the cursor, never through the key table
    int RightClickAsEscape(int key)
    {
        return key == IK_RightMouse ? IK_Escape : key;
    }

    void TraceMenuClick(void* interaction, uint8_t* page)
    {
        static const bool enabled = [] {
            wchar_t value[2]{};
            return GetEnvironmentVariableW(L"ENHANCEDSCCT_TRACE_MENU_CLICKS", value, 2) == 1 && value[0] == L'1';
        }();
        if (!enabled || !page)
            return;

        const auto id = *reinterpret_cast<uint32_t*>(page + Page_Id);
        if (id != Crc32("P_Briefing") && id != Crc32("P_LoadOut"))
            return;

        const auto context = Context(interaction);
        if (!context)
            return;

        // The Magma press handler reads this packed cursor from its input context before dispatching the click.
        int16_t position[2]{};
        std::memcpy(position, context + 0x16, sizeof(position));
        const auto hovered = *reinterpret_cast<uint8_t**>(page + 0x28);
        const auto child = hovered ? *reinterpret_cast<uint32_t*>(hovered + 0x04) : 0u;
        spdlog::info("MenuClick: {} left at ({}, {}), hovered {:08X}", id == Crc32("P_Briefing") ? "P_Briefing" : "P_LoadOut",
            position[0], position[1], child);
    }

    int __fastcall PressState_Hook(void* self, void*, int key, float delta)
    {
        if (IsHudClick(self, key))
            return 0;

        if (!s_repeating && key >= 0 && key < 256)
            s_heldFor[key] = s_nextRepeat[key] = 0.0f;

        auto top = TopPage(self);
        if (key == IK_LeftMouse)
            TraceMenuClick(self, top);
        if (VirtualKeyboard_Key(self, top, key))
        {
            s_swallowRelease[key] = true;
            return 1;
        }

        if (ButtonPrompts_IgnoresKey(top, key))
            return 1;

        if (ButtonPrompts_PadKey(top, key))
        {
            s_swallowRelease[key] = true;
            return 1;
        }

        // A button acts on the key's release. It is sent at once, before the menus' tick can move the focus off the
        // button, and only while the press left the page on top
        if (int menuKey = ButtonPrompts_MenuKey(top, key))
        {
            s_swallowRelease[key] = true;
            const int result = g_pressState.thiscall<int>(self, menuKey, delta);
            if (TopPage(self) == top)
            {
                g_releaseState.thiscall<int>(self, menuKey, delta);
                ButtonPrompts_AfterMenuKey(top);
            }
            return result;
        }

        if (!IsBackKey(key))
        {
            auto focus = top ? *reinterpret_cast<uint8_t**>(top + Page_Focus) : nullptr;
            const int result = g_pressState.thiscall<int>(self, key, delta);
            if (TopPage(self) == top)
                ButtonPrompts_AfterDirection(top, focus, key);
            return result;
        }

        auto page = TopPage(self);
        s_pressPage[key] = page;

        if (key == IK_RightMouse && OpsatOpen(self))
        {
            s_rightClickStock = true;
            return g_pressState.thiscall<int>(self, key, delta);
        }
        if (key == IK_RightMouse)
            s_rightClickStock = false;

        if (key != IK_Escape && page && *reinterpret_cast<uint32_t*>(page + Page_Id) == P_Pause)
        {
            auto throwMenuEvent = (*reinterpret_cast<ThrowMenu_t**>(self))[ThrowMenuEventSlot];
            throwMenuEvent(self, eMenuEvent_Pause, 0, 0);
            s_swallowRelease[key] = true;
            return 1;
        }

        return g_pressState.thiscall<int>(self, RightClickAsEscape(key), delta);
    }

    // The release goes to the menus only if the page it was pressed on is still on top: a press can open a menu
    // (Back opens the OPSAT) or leave one, and the new page would take the release as Escape
    int __fastcall ReleaseState_Hook(void* self, void*, int key, float delta)
    {
        if (IsHudClick(self, key))
            return 0;

        if (s_swallowRelease[key])
        {
            s_swallowRelease[key] = false;
            return 1;
        }

        if (ButtonPrompts_IgnoresKey(TopPage(self), key))
            return 1;

        if (!IsBackKey(key))
            return g_releaseState.thiscall<int>(self, key, delta);

        if (key == IK_RightMouse && s_rightClickStock)
        {
            s_rightClickStock = false;
            return g_releaseState.thiscall<int>(self, key, delta);
        }

        if (TopPage(self) != s_pressPage[key])
            return 0;

        return g_releaseState.thiscall<int>(self, RightClickAsEscape(key), delta);
    }

    // A net session's replay sends a hold every tick instead, its delta the ticks (1), so there the repeat counts
    // ticks at the session's rate, which both machines share
    bool NetRepeatDue(int key, float delta)
    {
        constexpr float FirstRepeatDelay = 0.5f, RepeatDelay = 0.1f;

        const int32_t rate = CoopNetSync_SessionTickRate();
        if (!s_loggedNetHold)
        {
            s_loggedNetHold = true;
            spdlog::info("MenuNavigation: net session holds repeat at {} Hz ticks, delta {:.4f}", rate, delta);
        }
        float& next = s_nextRepeat[key];
        if (next == 0.0f)
            next = FirstRepeatDelay;
        s_heldFor[key] += rate > 0 ? delta / rate : 0.0f;
        if (s_heldFor[key] < next)
            return false;
        next += RepeatDelay;
        return true;
    }

    // The engine repeats a held pad key as a hold (after FirstRepeatDelay, then every RepeatDelay),
    // and the menus do nothing with a hold. A held direction moves again, similar to Xbox.
    int __fastcall HoldState_Hook(void* self, void*, int key, float delta)
    {
        const bool direction = (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_AnalogRight);
        if (direction && !HudOnTop(self) && (!ButtonPrompts_InNetSession() || NetRepeatDue(key, delta)))
        {
            s_repeating = true;
            PressState_Hook(self, nullptr, key, delta);
            ReleaseState_Hook(self, nullptr, key, delta);
            s_repeating = false;
        }
        return g_holdState.thiscall<int>(self, key, delta);
    }

    void FillMenuKeys_Hook()
    {
        g_fillMenuKeys.ccall<void>();

        auto table = g_menuKeys;
        for (const auto& m : kAdded)
        {
            if (table[m.key] == -1)
                table[m.key] = m.menuKey;
            else
                spdlog::error("MenuNavigation: key {:02X} already maps to {:02X}, left alone", m.key, table[m.key]);
        }

        spdlog::info("MenuNavigation: D-pad, A, B and Back added to the menu keys");
    }
}

uint8_t* MenuNavigation_TopPage(void* interaction)
{
    return g_context && g_topPage ? TopPage(interaction) : nullptr;
}

bool MenuNavigation_InMission(void* interaction)
{
    auto context = g_context ? Context(interaction) : nullptr;
    if (!context)
        return false;

    auto begin = *reinterpret_cast<uint8_t**>(context + Context_PagesBegin);
    auto end   = *reinterpret_cast<uint8_t**>(context + Context_PagesEnd);
    for (auto entry = begin; begin && entry < end; entry += 8)
    {
        auto page = *reinterpret_cast<uint8_t**>(entry);
        const uint32_t id = page ? *reinterpret_cast<uint32_t*>(page + Page_Id) : 0;
        if (id == P_hud || id == P_hudCoop)
            return true;
    }
    return false;
}

bool MenuNavigation_InStack(void* interaction, const uint8_t* page)
{
    auto context = g_context && page ? Context(interaction) : nullptr;
    if (!context)
        return false;

    auto begin = *reinterpret_cast<uint8_t**>(context + Context_PagesBegin);
    auto end   = *reinterpret_cast<uint8_t**>(context + Context_PagesEnd);
    for (auto entry = begin; begin && entry < end; entry += 8)
        if (*reinterpret_cast<uint8_t**>(entry) == page)
            return true;
    return false;
}

FEATURE(PreInit, MenuNavigation)
{
    if (!bMenuNavigation)
        return;

    auto fillMenuKeys = hook::pattern("68 00 04 00 00 6A FF 68 ? ? ? ? E8 ? ? ? ? BA 26 00 00 00 B9 27 00 00 00");
    if (fillMenuKeys.size() != 1)
    {
        spdlog::error("MenuNavigation: pattern not found, menu keys unchanged");
        return;
    }

    g_menuKeys = *fillMenuKeys.get_first<int*>(8);
    g_fillMenuKeys = safetyhook::create_inline(fillMenuKeys.get_first(0), reinterpret_cast<void*>(FillMenuKeys_Hook));
    spdlog::info("MenuNavigation: hook at {:08X} {}", reinterpret_cast<uintptr_t>(fillMenuKeys.get_first(0)),
        g_fillMenuKeys ? "installed" : "FAILED");

    auto pressState   = hook::pattern("83 EC 20 55 56 8B F1 8B 6E 40 85 ED 75 0A 5E 33 C0 5D 83 C4 20 C2 08 00 53 8B CD E8 ? ? ? ? 8B D8 85 DB 0F 84 ? ? ? ? 6A 00 8B CB E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 8B 46 2C 85 C0 74 04 8B C8");
    auto releaseState = hook::pattern("83 EC 18 53 56 8B F1 8B 5E 40 85 DB 75 0A 5E 33 C0 5B 83 C4 18 C2 08 00");
    if (pressState.size() != 1 || releaseState.size() != 1)
    {
        spdlog::error("MenuNavigation: pattern not found, right-click is not Escape in menus and B/Back do not close the pause menu");
        return;
    }

    // The press handler's own first calls: the menus' input context, then its top page
    g_context = reinterpret_cast<Context_t>(injector::GetBranchDestination(pressState.get_first(0x1B)).as_int());
    g_topPage = reinterpret_cast<TopPage_t>(injector::GetBranchDestination(pressState.get_first(0x2E)).as_int());

    g_pressState   = safetyhook::create_inline(pressState.get_first(0),   reinterpret_cast<void*>(PressState_Hook));
    g_releaseState = safetyhook::create_inline(releaseState.get_first(0), reinterpret_cast<void*>(ReleaseState_Hook));
    spdlog::info("MenuNavigation: back-key hooks at {:08X} / {:08X} {}", reinterpret_cast<uintptr_t>(pressState.get_first(0)),
        reinterpret_cast<uintptr_t>(releaseState.get_first(0)), g_pressState && g_releaseState ? "installed" : "FAILED");

    auto holdState = hook::pattern("56 8B 71 40 85 F6 74 20 8B CE E8 ? ? ? ? 85 C0 74 15 6A 00 8B C8 E8 ? ? ? ? 85 C0 74 08 0F B6 46 14 5E C2 08 00");
    if (holdState.size() == 1)
        g_holdState = safetyhook::create_inline(holdState.get_first(0), reinterpret_cast<void*>(HoldState_Hook));
    spdlog::info("MenuNavigation: hold hook {}", g_holdState ? "installed, held directions repeat" : "FAILED, held directions do not repeat");

    auto axis = hook::pattern("83 EC 2C 55 57 8B F9 8B 6F 40 85 ED 0F 84 35 02 00 00 56 8B CD E8 ? ? ? ? 8B F0 85 F6 89 74 24 18 0F 84 1E 02 00 00");
    if (axis.size() != 1)
    {
        spdlog::error("MenuNavigation: axis pattern not found, the mouse still moves the hidden cursor over the HUD");
        return;
    }

    // Byte-identical to the menus' click functions beside it, so it is taken from the axis handler's own call
    auto mouseMove = injector::GetBranchDestination(axis.get_first(0x240)).as_int();
    if (!BytesAre(mouseMove, { 0x8B, 0x51, 0x04, 0x85, 0xD2, 0x56, 0x8B, 0x74, 0x24, 0x08, 0x8B, 0x46, 0x04, 0x89, 0x41, 0x16 }))
    {
        spdlog::error("MenuNavigation: mouse move at {:08X} is not the expected code, the hidden cursor still moves over the HUD", mouseMove);
        return;
    }

    g_axis      = safetyhook::create_inline(axis.get_first(0), reinterpret_cast<void*>(Axis_Hook));
    g_mouseMove = safetyhook::create_inline(reinterpret_cast<void*>(mouseMove), reinterpret_cast<void*>(MouseMove_Hook));
    spdlog::info("MenuNavigation: axis hooks at {:08X} / {:08X} {}", reinterpret_cast<uintptr_t>(axis.get_first(0)), mouseMove,
        g_axis && g_mouseMove ? "installed" : "FAILED");
}
