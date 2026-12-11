#include "stdafx.h"
#include "config.hpp"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "show_hud.hpp"
#include "pathtracing/pathtracing.hpp"

#include <span>

// Hide the HUD at draw time so it stays on the page stack and other systems treat it as stock.
// The stock DisableHud command rebuilds the stack and replays the briefing, so it toggles this setting instead.

static Config::Value bShowHUD("HUD", "ShowHUD", true);
static Config::Value bShowGoggleBorder("HUD", "ShowGoggleBorder", true);

// coop_loading_ready.cpp: solo's loading hold keeps the loading page as the stack drew it
void CoopLoadingReady_DrawPage();

namespace
{
    constexpr ptrdiff_t Stack_Begin     = 0x04;   // { page*, ? } pairs
    constexpr ptrdiff_t Stack_End       = 0x08;
    constexpr ptrdiff_t Stack_First     = 0x10;   // the first entry drawn
    constexpr size_t    Stack_Entry     = 8;
    constexpr ptrdiff_t Container_Children = 0x08;   // element* vector of a page or area, begin and end
    constexpr ptrdiff_t AreaInst_Area   = 0x1C;   // on an area instance's type object: the area it draws
    constexpr ptrdiff_t Page_Id         = 0x14;
    constexpr ptrdiff_t Element_Id      = 0x04;
    constexpr ptrdiff_t Element_Type    = 0x08;   // per-type object, a list keeps its items there
    constexpr ptrdiff_t Element_Visible = 0x18;   // bit 0
    constexpr ptrdiff_t List_Items      = 0x6C;   // on the type object: item vector, begin and end
    constexpr size_t    List_Item       = 0x3C;
    constexpr ptrdiff_t Engine_Client   = 0x44;
    constexpr ptrdiff_t Client_Viewports = 0x2C;
    constexpr ptrdiff_t Viewport_Actor  = 0x30;
    constexpr ptrdiff_t Controller_GUIType = 0x4AD;   // EPlayerController.eCurrentGUIType

    constexpr uint32_t Event_DisableHud = 36;     // EMenuEvent eMenuEvent_DisableHud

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

    static_assert(Crc32("P_hud") == 856462664);
    constexpr uint32_t P_hud               = Crc32("P_hud");
    constexpr uint32_t P_hudCoop           = Crc32("P_hudCoop");

    // Exclude the fade to black, night and thermal vision vignette, and co-op chat from HUD hiding
    constexpr uint32_t AlwaysShown[] = { Crc32("AInst_FadeToBlack"), Crc32("A_Goggles"), Crc32("A_Chat") };
    constexpr uint32_t A_Goggles = Crc32("A_Goggles");

    // With two or more interactions the player has to see which one is selected
    constexpr uint32_t InteractBox[] = { Crc32("A_Interact"), Crc32("B_interact"), Crc32("List_interaction") };
    constexpr uint32_t List_interaction = Crc32("List_interaction");
    constexpr size_t   InteractBoxItems = 2;

    // Hide only the goggle borders, not the background dimming layer used by the OPSAT and computers.
    constexpr uint32_t GoggleInstances[] = { Crc32("A_Goggles"), Crc32("A_goggles"), Crc32("A_goggles1") };
    constexpr uint32_t GoggleLens[] =
    {
        Crc32("Goggles_border1"),  Crc32("Goggles_border2"),  Crc32("Goggles_border3"),  Crc32("Goggles_border4"),
        Crc32("Goggles_border01"), Crc32("Goggles_border02"), Crc32("Goggles_border03"), Crc32("Goggles_border04"),
        Crc32("A_border_white"),   Crc32("check_left"),       Crc32("check_right"),
    };

    uintptr_t g_areaInstVTable = 0;

    using Localize_t = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                const wchar_t* language, int unknown, int optional);
    using AddKeyRow_t = void(__thiscall*)(void* page, const wchar_t* label, const wchar_t* command, bool localize);

    // The keyboard page keeps this pointer as the row's command, so it has to outlive the page
    constexpr const wchar_t* ToggleCommand = L"DisableHud";

    SafetyHookInline g_drawStack{};
    SafetyHookInline g_menuEvent{};
    SafetyHookInline g_keyboardRows{};
    AddKeyRow_t g_addKeyRow = nullptr;
    Localize_t  g_localize  = nullptr;
    size_t g_loggedItems = SIZE_MAX;

    template <typename T>
    T& At(void* base, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(static_cast<uint8_t*>(base) + offset);
    }

    template <size_t N>
    bool Contains(const uint32_t (&ids)[N], uint32_t id)
    {
        return std::find(std::begin(ids), std::end(ids), id) != std::end(ids);
    }

    std::span<uint8_t*> Children(uint8_t* page)
    {
        auto begin = At<uint8_t**>(page, Container_Children);
        auto end   = At<uint8_t**>(page, Container_Children + 4);
        if (!begin || end < begin || !scct::IsReadable(begin, (end - begin) * sizeof(void*)))
            return {};
        return { begin, end };
    }

    size_t InteractionCount(uint8_t* page)
    {
        for (auto child : Children(page))
        {
            if (!child || At<uint32_t>(child, Element_Id) != List_interaction)
                continue;

            auto list = At<uint8_t*>(child, Element_Type);
            if (!list || !scct::IsReadable(list + List_Items, 2 * sizeof(void*)))
                return 0;

            auto begin = At<uintptr_t>(list, List_Items);
            auto end   = At<uintptr_t>(list, List_Items + 4);
            size_t items = begin && end > begin ? (end - begin) / List_Item : 0;
            if (items != g_loggedItems)
            {
                spdlog::info("ShowHUD: interaction list holds {} ({:08X}..{:08X})", items, begin, end);
                g_loggedItems = items;
            }
            return items;
        }
        return 0;
    }

    void Hide(uint8_t* element, std::vector<uint8_t*>& hidden)
    {
        if (!(At<uint8_t>(element, Element_Visible) & 1))
            return;

        At<uint8_t>(element, Element_Visible) &= ~1;
        hidden.push_back(element);
    }

    void HideGoggleLens(uint8_t* page, std::vector<uint8_t*>& hidden)
    {
        for (auto child : Children(page))
        {
            if (!child || !Contains(GoggleInstances, At<uint32_t>(child, Element_Id)))
                continue;

            auto type = At<uint8_t*>(child, Element_Type);
            if (!type || scct::VTableOf(type) != g_areaInstVTable)
                continue;

            auto area = At<uint8_t*>(type, AreaInst_Area);
            if (!area || !scct::IsReadable(area + Container_Children, 2 * sizeof(void*)))
                continue;

            for (auto part : Children(area))
                if (part && Contains(GoggleLens, At<uint32_t>(part, Element_Id)))
                    Hide(part, hidden);
        }
    }

    // Xbox hides the HUD under its toplevel panel page while any pop object (lockpick, keypad, etc) is up.
    // PC dropped that push, so the lockpick, which has no page of its own, kept the HUD
    bool InPopObjectView()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto client = engine ? At<uint8_t*>(engine, Engine_Client) : nullptr;
        auto viewports = client ? At<uint8_t**>(client, Client_Viewports) : nullptr;
        auto viewport = viewports ? viewports[0] : nullptr;
        auto controller = viewport ? At<uint8_t*>(viewport, Viewport_Actor) : nullptr;
        return controller && scct::IsReadable(controller + Controller_GUIType, 1)
            && At<uint8_t>(controller, Controller_GUIType) != 0;
    }

    void __fastcall DrawStack_Hook(uint8_t* stack)
    {
        // The frame before the HUD and menus draw on it, which the HDR output keeps them out of
        PathTracing_HdrBeforeUi();
        const bool popObject = InPopObjectView();
        const bool showHUD = bShowHUD && !popObject;
        if (showHUD && bShowGoggleBorder)
        {
            g_drawStack.fastcall<void>(stack);
            CoopLoadingReady_DrawPage();
            return;
        }

        auto begin = At<uint8_t*>(stack, Stack_Begin);
        auto end   = At<uint8_t*>(stack, Stack_End);
        size_t first = At<uint32_t>(stack, Stack_First);
        size_t count = begin && end > begin ? (end - begin) / Stack_Entry : 0;

        std::vector<uint8_t*> hidden;
        for (size_t i = first; i < count; ++i)
        {
            auto page = *reinterpret_cast<uint8_t**>(begin + i * Stack_Entry);
            if (!page)
                continue;

            if (!bShowGoggleBorder)
                HideGoggleLens(page, hidden);

            if (showHUD || (At<uint32_t>(page, Page_Id) != P_hud && At<uint32_t>(page, Page_Id) != P_hudCoop))
                continue;

            bool interactions = InteractionCount(page) >= InteractBoxItems;
            for (auto child : Children(page))
            {
                if (!child)
                    continue;

                uint32_t id = At<uint32_t>(child, Element_Id);
                bool shown = Contains(AlwaysShown, id) && !(popObject && id == A_Goggles);
                if (!shown && !(interactions && Contains(InteractBox, id)))
                    Hide(child, hidden);
            }
        }

        g_drawStack.fastcall<void>(stack);
        CoopLoadingReady_DrawPage();

        for (auto child : hidden)
            At<uint8_t>(child, Element_Visible) |= 1;
    }

    bool __fastcall MenuEvent_Hook(void* menus, void*, uint32_t event, int32_t param1, int32_t param2)
    {
        if (event == Event_DisableHud)
        {
            ShowHUD_Set(!bShowHUD);
            return true;
        }

        return g_menuEvent.thiscall<bool>(menus, event, param1, param2);
    }

    // Quick Load is the last row of the keyboard page's System section
    void __fastcall KeyboardRows_Hook(void* page)
    {
        g_keyboardRows.fastcall<void>(page);
        g_addKeyRow(page, g_localize(L"ToggleHUD", L"Label", L"Localization\\Enhanced", nullptr, 0, 1), ToggleCommand, false);
    }
}

bool ShowHUD_Enabled()
{
    return bShowHUD;
}

void ShowHUD_Set(bool show)
{
    bShowHUD.value = show ? 1.0f : 0.0f;
    Config::Write(bShowHUD);
    spdlog::info("ShowHUD: {}", show ? "on" : "off");
}

bool ShowGoggleBorder_Enabled()
{
    return bShowGoggleBorder;
}

void ShowGoggleBorder_Set(bool show)
{
    bShowGoggleBorder.value = show ? 1.0f : 0.0f;
    Config::Write(bShowGoggleBorder);
    spdlog::info("ShowHUD: goggle border {}", show ? "on" : "off");
}

FEATURE(PreInit, ShowHUD)
{
    auto drawStack = hook::pattern("A1 ? ? ? ? 56 8B F1 B9 00 00 80 3F 89 88 80 01 00 00 89 88 84 01 00 00");
    auto menuEvent = hook::pattern("81 EC 48 01 00 00 8B 84 24 4C 01 00 00 83 F8 28 55 56 57 8B F1");
    auto keyboardRows = hook::pattern("56 8B F1 8B 4E 7C E8 ? ? ? ? 8B 8E 80 00 00 00 E8 ? ? ? ? 8B 8E 84 00 00 00 E8 ? ? ? ? 8B 8E 88 00 00 00 E8 ? ? ? ? 8B 8E 8C 00 00 00 E8 ? ? ? ? 6A 00 6A 01 6A 00 C7 46 4C 00 00 00 00");
    auto addKeyRow = hook::pattern("83 EC 18 53 56 57 33 DB 8B F1 8B 4E 7C 53 68 ? ? ? ? E8 ? ? ? ? 8B 4E 7C 53 68 ? ? ? ? E8 ? ? ? ? 38 5C 24 30 8B 7C 24 2C 57 74");
    auto localize  = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    auto areaInstCtor = hook::pattern("C7 06 ? ? ? ? 74 35 8B 47 04 3B C3 74 1C");
    if (drawStack.size() != 1 || menuEvent.size() != 1 || areaInstCtor.size() != 1)
    {
        spdlog::error("ShowHUD: pattern not found, not installed");
        return;
    }

    g_areaInstVTable = *areaInstCtor.get_first<uintptr_t>(2);

    g_drawStack = safetyhook::create_inline(drawStack.get_first(0), reinterpret_cast<void*>(DrawStack_Hook));
    g_menuEvent = safetyhook::create_inline(menuEvent.get_first(0), reinterpret_cast<void*>(MenuEvent_Hook));
    if (!g_drawStack || !g_menuEvent)
    {
        spdlog::error("ShowHUD: hooks FAILED");
        return;
    }

    spdlog::info("ShowHUD: installed, HUD {}, goggle border {}", bShowHUD ? "shown" : "hidden",
        bShowGoggleBorder ? "shown" : "hidden");

    if (keyboardRows.size() != 1 || addKeyRow.size() != 1 || localize.size() != 1)
    {
        spdlog::error("ShowHUD: keyboard page pattern not found, no Toggle HUD row");
        return;
    }

    g_addKeyRow = reinterpret_cast<AddKeyRow_t>(addKeyRow.get_first(0));
    g_localize  = reinterpret_cast<Localize_t>(localize.get_first(0));
    g_keyboardRows = safetyhook::create_inline(keyboardRows.get_first(0), reinterpret_cast<void*>(KeyboardRows_Hook));
    if (!g_keyboardRows)
        spdlog::error("ShowHUD: keyboard page hook FAILED, no Toggle HUD row");
}
