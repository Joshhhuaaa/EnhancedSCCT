#include "stdafx.h"
#include "feature.hpp"
#include "scct_addrs.h"
#include "skip_intro.hpp"
#include "unlock_all_missions.hpp"
#include "randomize_lockpick.hpp"
#include "show_hud.hpp"
#include "widescreen_bink.hpp"
#include "loading_video.hpp"
#include "sdl_controller.hpp"
#include "enhanced_graphics.hpp"
#include "enhanced_hdr.hpp"

// P_EnhancedSettings in options_PC.mgm follows the stock settings page lifecycle and uses the same shared controls.
// Its rows take effect on SAVE, as the stock pages' do: the controller's refresh, save and modified checks are
// extended to it.
// With the pad in use, the Controls tab opens the Joystick page; the Joystick page's own Controls tab still leads to
// the keyboard page.
// The tab has a second page, P_EnhancedGraphics (enhanced_graphics.cpp), reached by the GRAPHICS button at the
// bottom, and a third, P_EnhancedHdr (enhanced_hdr.cpp), reached from the second; their handlers are made from the same
// class and go through the same refresh, save and modified checks.
constexpr bool bEnhancedSettings = true;

namespace
{
    constexpr size_t HandlerSize = 0x80;

    constexpr ptrdiff_t Handler_Package     = 0x34;
    constexpr ptrdiff_t Handler_Page        = 0x38;
    constexpr ptrdiff_t Handler_Initialised = 0x3C;    // bool
    constexpr ptrdiff_t Handler_Modified    = 0x40;    // bool

    constexpr size_t SettingsSlots    = 24;
    constexpr size_t Slot_OnEvent      = 3;
    constexpr size_t Slot_Initialise   = 13;
    constexpr size_t Slot_Uninitialise = 14;
    constexpr size_t Slot_Bind         = 17;
    constexpr size_t Slot_Localize     = 18;
    constexpr size_t Slot_Apply        = 20;
    constexpr size_t Slot_Refresh      = 21;
    constexpr size_t Slot_Defaults     = 22;

    constexpr ptrdiff_t Controller_Menus  = 0x00;
    constexpr ptrdiff_t Controller_Controls = 0x0C;    // keyboard controls handler
    constexpr ptrdiff_t Controller_Joystick = 0x14;    // joystick controls handler
    constexpr ptrdiff_t Controller_Loaded = 0x18;      // bool
    constexpr ptrdiff_t Menus_GetPackage  = 0x34;
    constexpr ptrdiff_t Context_PagesBegin = 0x04;     // 8-byte entries, the page first
    constexpr ptrdiff_t Context_PagesEnd   = 0x08;
    constexpr ptrdiff_t PushPage_Page      = 0x0C;
    constexpr ptrdiff_t PopPageAction      = 0x60;     // from the PushPage action
    constexpr ptrdiff_t PopPage_Magma      = 0x60;     // calls in the PopPage action
    constexpr ptrdiff_t PopPage_Context    = 0x67;

    constexpr uint32_t P_EnhancedSettings = 0xAF2E859E;   // CRC-32 of the page's name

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

    static_assert(Crc32("P_EnhancedSettings") == P_EnhancedSettings);
    constexpr uint32_t B_Display        = Crc32("B_Display");
    constexpr uint32_t L_SkipIntro      = Crc32("L_SkipIntro");
    constexpr uint32_t B_SkipIntro      = Crc32("B_SkipIntro");
    constexpr uint32_t L_SkipIntroValue = Crc32("L_SkipIntroValue");
    constexpr uint32_t L_WidescreenBink      = Crc32("L_WidescreenBink");
    constexpr uint32_t B_WidescreenBink      = Crc32("B_WidescreenBink");
    constexpr uint32_t L_WidescreenBinkValue = Crc32("L_WidescreenBinkValue");
    constexpr uint32_t L_LoadingVideos      = Crc32("L_LoadingVideos");
    constexpr uint32_t B_LoadingVideos      = Crc32("B_LoadingVideos");
    constexpr uint32_t L_LoadingVideosValue = Crc32("L_LoadingVideosValue");
    constexpr uint32_t L_UnlockAllMissions      = Crc32("L_UnlockAllMissions");
    constexpr uint32_t B_UnlockAllMissions      = Crc32("B_UnlockAllMissions");
    constexpr uint32_t L_UnlockAllMissionsValue = Crc32("L_UnlockAllMissionsValue");
    constexpr uint32_t L_RandomizeLockpick      = Crc32("L_RandomizeLockpick");
    constexpr uint32_t B_RandomizeLockpick      = Crc32("B_RandomizeLockpick");
    constexpr uint32_t L_RandomizeLockpickValue = Crc32("L_RandomizeLockpickValue");
    constexpr uint32_t L_ShowHUD      = Crc32("L_ShowHUD");
    constexpr uint32_t B_ShowHUD      = Crc32("B_ShowHUD");
    constexpr uint32_t L_ShowHUDValue = Crc32("L_ShowHUDValue");
    constexpr uint32_t L_ShowGoggleBorder      = Crc32("L_ShowGoggleBorder");
    constexpr uint32_t B_ShowGoggleBorder      = Crc32("B_ShowGoggleBorder");
    constexpr uint32_t L_ShowGoggleBorderValue = Crc32("L_ShowGoggleBorderValue");
    constexpr uint32_t B_EnhancedGraphics      = Crc32("B_EnhancedGraphics");

    constexpr ptrdiff_t Event_Id         = 0x04;
    constexpr ptrdiff_t Handler_Menus    = 0x14;
    constexpr ptrdiff_t Menus_Handled    = 0x14;   // bool
    constexpr ptrdiff_t Child_Element    = 0x08;
    constexpr ptrdiff_t Child_Flags      = 0x4C;   // bit 1: enabled
    constexpr ptrdiff_t Check_Checked    = 0x50;   // byte, checkbox state after the click
    constexpr size_t    Check_SetChecked = 0x1C / sizeof(void*);

    constexpr const wchar_t* Package     = L"Localization\\Enhanced";
    constexpr const wchar_t* GamePackage = L"Localization\\PreGame_PC";
    constexpr const wchar_t* GameSection = L"MenuSettings";

    using Controller_t   = bool(__thiscall*)(void* controller);
    using Magma_t        = void*(__cdecl*)();
    using Context_t      = uint8_t*(__thiscall*)(void* magma);
    using GetPackage_t   = void*(__thiscall*)(void* menus, const char* name);
    using FindArea_t     = void*(__thiscall*)(void* package, uint32_t id);
    using SettingsCtor_t = void*(__thiscall*)(void* self, void* menus);
    using Initialise_t   = bool(__thiscall*)(void* self, void* package);
    using Uninitialise_t = bool(__thiscall*)(void* self);
    using Malloc_t       = void*(__thiscall*)(void* malloc, uint32_t size, const wchar_t* tag);
    using OnEvent_t      = bool(__thiscall*)(void* self, void* event);
    using Action_t       = void(__thiscall*)(void* self);
    using FindChild_t    = uint8_t*(__thiscall*)(void* page, uint32_t id);
    using SetChecked_t   = void(__thiscall*)(void* child, bool checked);
    using SetEnabled_t   = void(__thiscall*)(void* child, bool enabled);
    using SetText_t      = void(__thiscall*)(void* element, const wchar_t* text);
    using SetLocalized_t = bool(__cdecl*)(void* page, uint32_t id, const wchar_t* section, const wchar_t* key,
                                          const wchar_t* package, bool caps);
    using Localize_t     = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                    const wchar_t* language, int unknown, int optional);

    struct Handler
    {
        void*    menus;
        uint8_t* object;
        uint8_t* graphics;
        uint8_t* hdr;
    };

    SafetyHookInline g_loadOptions{};
    SafetyHookInline g_unloadOptions{};
    SafetyHookInline g_showOptions{};
    SafetyHookInline g_refreshAll{};
    SafetyHookInline g_saveAll{};
    SafetyHookInline g_anyModified{};
    SafetyHookInline g_pushPageAction{};
    SafetyHookInline g_popPageAction{};
    Magma_t   g_magma = nullptr;
    Context_t g_context = nullptr;
    std::map<uint8_t*, uint8_t*> g_joystickPages;   // keyboard controls page -> joystick page, per loaded options
    const uint8_t* g_poppedPage = nullptr;          // compared only
    uintptr_t g_vtable[SettingsSlots]{};
    uintptr_t g_graphicsVTable[SettingsSlots]{};
    bool      g_graphicsReady = false;
    uintptr_t g_hdrVTable[SettingsSlots]{};
    bool      g_hdrReady = false;
    std::map<void*, Handler> g_handlers;   // per options controller
    bool g_skipIntro = false;              // shown on the page
    bool g_widescreenBink = false;
    bool g_loadingVideos = true;
    bool g_unlockAllMissions = false;
    bool g_randomizeLockpick = false;
    bool g_showHUD = true;
    bool g_showGoggleBorder = true;

    SettingsCtor_t   g_settingsCtor = nullptr;
    const uintptr_t* g_settingsVTbl = nullptr;
    FindArea_t       g_findArea = nullptr;
    FindChild_t      g_findChild = nullptr;
    SetText_t        g_setText = nullptr;
    SetEnabled_t     g_setEnabled = nullptr;
    SetLocalized_t   g_setLocalized = nullptr;
    Localize_t       g_localize = nullptr;

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    uintptr_t BaseSlot(size_t slot)
    {
        return g_settingsVTbl[slot];
    }

    void* FindPage(void* package)
    {
        return package ? g_findArea(package, P_EnhancedSettings) : nullptr;
    }

    uint8_t* FindChild(uint8_t* handler, uint32_t id)
    {
        auto page = Field<void*>(handler, Handler_Page);
        return page ? g_findChild(page, id) : nullptr;
    }

    void ShowCheck(uint8_t* handler, uint32_t checkId, uint32_t valueId, bool on)
    {
        auto check = FindChild(handler, checkId);
        if (!check)
            return;

        if ((Field<uint8_t>(check, Check_Checked) != 0) != on)
            reinterpret_cast<SetChecked_t>((*reinterpret_cast<uintptr_t**>(check))[Check_SetChecked])(check, on);

        if (auto value = FindChild(handler, valueId); value && Field<void*>(value, Child_Element))
            g_setText(Field<void*>(value, Child_Element), g_localize(
                GameSection, on ? L"ON" : L"OFF", GamePackage, nullptr, 0, 1));
    }

    void ShowAll(uint8_t* handler)
    {
        ShowCheck(handler, B_SkipIntro, L_SkipIntroValue, g_skipIntro);
        ShowCheck(handler, B_WidescreenBink, L_WidescreenBinkValue, g_widescreenBink);
        ShowCheck(handler, B_LoadingVideos, L_LoadingVideosValue, g_loadingVideos);
        ShowCheck(handler, B_UnlockAllMissions, L_UnlockAllMissionsValue, g_unlockAllMissions);
        ShowCheck(handler, B_RandomizeLockpick, L_RandomizeLockpickValue, g_randomizeLockpick);
        ShowCheck(handler, B_ShowHUD, L_ShowHUDValue, g_showHUD);
        ShowCheck(handler, B_ShowGoggleBorder, L_ShowGoggleBorderValue, g_showGoggleBorder);
    }

    bool __fastcall Bind(uint8_t* self, void*)
    {
        Field<void*>(self, Handler_Page) = FindPage(Field<void*>(self, Handler_Package));
        return Field<void*>(self, Handler_Page) != nullptr;
    }

    bool __fastcall Uninitialise(uint8_t* self, void*)
    {
        reinterpret_cast<Uninitialise_t>(BaseSlot(Slot_Uninitialise))(self);
        Field<bool>(self, Handler_Initialised) = false;
        return true;
    }

    void StoreSkipIntro(uint8_t* handler, bool skip)
    {
        g_skipIntro = skip;
        ShowCheck(handler, B_SkipIntro, L_SkipIntroValue, g_skipIntro);
    }

    void StoreWidescreenBink(uint8_t* handler, bool enabled)
    {
        g_widescreenBink = enabled;
        ShowCheck(handler, B_WidescreenBink, L_WidescreenBinkValue, g_widescreenBink);
    }

    void StoreLoadingVideos(uint8_t* handler, bool enabled)
    {
        g_loadingVideos = enabled;
        ShowCheck(handler, B_LoadingVideos, L_LoadingVideosValue, g_loadingVideos);
    }

    void StoreUnlockAllMissions(uint8_t* handler, bool unlock)
    {
        g_unlockAllMissions = unlock;
        ShowCheck(handler, B_UnlockAllMissions, L_UnlockAllMissionsValue, g_unlockAllMissions);
    }

    void StoreRandomizeLockpick(uint8_t* handler, bool randomize)
    {
        g_randomizeLockpick = randomize;
        ShowCheck(handler, B_RandomizeLockpick, L_RandomizeLockpickValue, g_randomizeLockpick);
    }

    void StoreShowHUD(uint8_t* handler, bool show)
    {
        g_showHUD = show;
        ShowCheck(handler, B_ShowHUD, L_ShowHUDValue, g_showHUD);
    }

    void StoreShowGoggleBorder(uint8_t* handler, bool show)
    {
        g_showGoggleBorder = show;
        ShowCheck(handler, B_ShowGoggleBorder, L_ShowGoggleBorderValue, g_showGoggleBorder);
    }

    // The page's rows differ from what is in effect; this is what makes leaving the options ask to save
    bool Pending()
    {
        return g_skipIntro != SkipIntro_Enabled() || g_widescreenBink != WidescreenBink_Enabled() ||
            g_loadingVideos != LoadingVideos_Enabled() ||
            g_unlockAllMissions != UnlockAllMissions_Enabled() || g_randomizeLockpick != RandomizeLockpick_Enabled() ||
            g_showHUD != ShowHUD_Enabled() || g_showGoggleBorder != ShowGoggleBorder_Enabled();
    }

    void __fastcall Apply(uint8_t* self, void*)
    {
        if (g_skipIntro != SkipIntro_Enabled())
            SkipIntro_Set(g_skipIntro);
        if (g_widescreenBink != WidescreenBink_Enabled())
            WidescreenBink_Set(g_widescreenBink);
        if (g_loadingVideos != LoadingVideos_Enabled())
            LoadingVideos_Set(g_loadingVideos);
        if (g_unlockAllMissions != UnlockAllMissions_Enabled())
            UnlockAllMissions_Set(g_unlockAllMissions);
        if (g_randomizeLockpick != RandomizeLockpick_Enabled())
            RandomizeLockpick_Set(g_randomizeLockpick);
        if (g_showHUD != ShowHUD_Enabled())
            ShowHUD_Set(g_showHUD);
        if (g_showGoggleBorder != ShowGoggleBorder_Enabled())
            ShowGoggleBorder_Set(g_showGoggleBorder);
        Field<bool>(self, Handler_Modified) = false;
    }

    void __fastcall Refresh(uint8_t* self, void*)
    {
        g_skipIntro = SkipIntro_Enabled();
        g_widescreenBink = WidescreenBink_Enabled();
        g_loadingVideos = LoadingVideos_Enabled();
        g_unlockAllMissions = UnlockAllMissions_Enabled();
        g_randomizeLockpick = RandomizeLockpick_Enabled();
        g_showHUD = ShowHUD_Enabled();
        g_showGoggleBorder = ShowGoggleBorder_Enabled();
        ShowAll(self);
        Field<bool>(self, Handler_Modified) = false;
    }

    void __fastcall Defaults(uint8_t* self, void*)
    {
        StoreSkipIntro(self, false);   // defaults in EnhancedSCCT.ini
        StoreWidescreenBink(self, false);
        StoreLoadingVideos(self, true);
        StoreUnlockAllMissions(self, false);
        StoreRandomizeLockpick(self, true);
        StoreShowHUD(self, true);
        StoreShowGoggleBorder(self, true);
        Field<bool>(self, Handler_Modified) = Pending();
    }

    void __fastcall Localize(uint8_t* self, void*)
    {
        reinterpret_cast<Action_t>(BaseSlot(Slot_Localize))(self);

        if (auto page = Field<void*>(self, Handler_Page))
        {
            g_setLocalized(page, L_SkipIntro, L"SkipIntro", L"Label", Package, true);
            g_setLocalized(page, L_WidescreenBink, L"WidescreenBink", L"Label", Package, true);
            g_setLocalized(page, L_LoadingVideos, L"LoadingVideos", L"Label", Package, true);
            g_setLocalized(page, L_UnlockAllMissions, L"UnlockAllMissions", L"Label", Package, true);
            g_setLocalized(page, L_RandomizeLockpick, L"RandomizeLockpick", L"Label", Package, true);
            g_setLocalized(page, L_ShowHUD, L"ShowHUD", L"Label", Package, true);
            g_setLocalized(page, L_ShowGoggleBorder, L"ShowGoggleBorder", L"Label", Package, true);
            g_setLocalized(page, B_EnhancedGraphics, L"EnhancedPages", L"Graphics", Package, true);
        }
    }

    bool __fastcall OnEvent(uint8_t* self, void*, uint8_t* event)
    {
        const uint32_t id = Field<uint32_t>(event, Event_Id);

        if (id == B_SkipIntro || id == B_WidescreenBink || id == B_LoadingVideos || id == B_UnlockAllMissions ||
            id == B_RandomizeLockpick || id == B_ShowHUD || id == B_ShowGoggleBorder)
        {
            if (auto check = FindChild(self, id))
            {
                const bool on = Field<uint8_t>(check, Check_Checked) != 0;
                if (id == B_SkipIntro)
                    StoreSkipIntro(self, on);
                else if (id == B_WidescreenBink)
                    StoreWidescreenBink(self, on);
                else if (id == B_LoadingVideos)
                    StoreLoadingVideos(self, on);
                else if (id == B_UnlockAllMissions)
                    StoreUnlockAllMissions(self, on);
                else if (id == B_RandomizeLockpick)
                    StoreRandomizeLockpick(self, on);
                else if (id == B_ShowHUD)
                    StoreShowHUD(self, on);
                else
                    StoreShowGoggleBorder(self, on);
                Field<bool>(self, Handler_Modified) = Pending();
            }
            Field<bool>(Field<uint8_t*>(self, Handler_Menus), Menus_Handled) = true;
            return true;
        }

        return reinterpret_cast<OnEvent_t>(BaseSlot(Slot_OnEvent))(self, event);
    }

    uint8_t* CreateHandler(void* menus, uintptr_t* vtable)
    {
        auto malloc = scct::GMalloc;
        auto memory = (*reinterpret_cast<Malloc_t**>(malloc))[0](malloc, HandlerSize, L"Menus");
        if (!memory)
            return nullptr;

        std::fill_n(static_cast<uint8_t*>(memory), HandlerSize, uint8_t{ 0 });
        g_settingsCtor(memory, menus);
        *reinterpret_cast<uintptr_t**>(memory) = vtable;
        return static_cast<uint8_t*>(memory);
    }

    void Initialise(uint8_t* controller)
    {
        auto menus = Field<void*>(controller, Controller_Menus);
        if (!menus)
            return;

        auto getPackage = (*reinterpret_cast<GetPackage_t**>(menus))[Menus_GetPackage / sizeof(void*)];
        auto package = getPackage(menus, "options_PC");
        if (!FindPage(package))
        {
            spdlog::info("EnhancedSettings: options_PC has no P_EnhancedSettings (package {}), stock menus in use", package);
            return;
        }

        auto& handler = g_handlers[controller];
        if (handler.menus != menus || !handler.object)
            handler = { menus, CreateHandler(menus, g_vtable), nullptr, nullptr };
        if (!handler.object)
        {
            spdlog::error("EnhancedSettings: could not allocate the page handler");
            return;
        }

        auto initialise = reinterpret_cast<Initialise_t>(g_vtable[Slot_Initialise]);
        const bool ok = initialise(handler.object, package);
        Field<bool>(handler.object, Handler_Initialised) = ok;
        if (ok)
            Refresh(handler.object, nullptr);
        spdlog::info("EnhancedSettings: page handler {} for P_EnhancedSettings {} {}", static_cast<void*>(handler.object),
            Field<void*>(handler.object, Handler_Page), ok ? "initialised" : "FAILED to initialise");

        if (!g_graphicsReady || !g_findArea(package, EnhancedGraphics_PageId()))
        {
            spdlog::info("EnhancedSettings: no Graphics page handler (functions {}, page in options_PC: {})", g_graphicsReady,
                g_graphicsReady && g_findArea(package, EnhancedGraphics_PageId()) != nullptr);
            return;
        }
        if (!handler.graphics)
            handler.graphics = CreateHandler(menus, g_graphicsVTable);
        if (!handler.graphics)
            return;
        const bool graphicsOk = reinterpret_cast<Initialise_t>(g_graphicsVTable[Slot_Initialise])(handler.graphics, package);
        Field<bool>(handler.graphics, Handler_Initialised) = graphicsOk;
        if (graphicsOk)
            reinterpret_cast<Action_t>(g_graphicsVTable[Slot_Refresh])(handler.graphics);
        spdlog::info("EnhancedSettings: page handler {} for P_EnhancedGraphics {} {}", static_cast<void*>(handler.graphics),
            Field<void*>(handler.graphics, Handler_Page), graphicsOk ? "initialised" : "FAILED to initialise");

        if (!g_hdrReady || !g_findArea(package, EnhancedHdr_PageId()))
        {
            spdlog::info("EnhancedSettings: no HDR page handler (functions {}, page in options_PC: {})", g_hdrReady,
                g_hdrReady && g_findArea(package, EnhancedHdr_PageId()) != nullptr);
            return;
        }
        if (!handler.hdr)
            handler.hdr = CreateHandler(menus, g_hdrVTable);
        if (!handler.hdr)
            return;
        const bool hdrOk = reinterpret_cast<Initialise_t>(g_hdrVTable[Slot_Initialise])(handler.hdr, package);
        Field<bool>(handler.hdr, Handler_Initialised) = hdrOk;
        if (hdrOk)
            reinterpret_cast<Action_t>(g_hdrVTable[Slot_Refresh])(handler.hdr);
        spdlog::info("EnhancedSettings: page handler {} for P_EnhancedHdr {} {}", static_cast<void*>(handler.hdr),
            Field<void*>(handler.hdr, Handler_Page), hdrOk ? "initialised" : "FAILED to initialise");
    }

    uint8_t* ControlsPage(uint8_t* controller, ptrdiff_t handler)
    {
        auto object = Field<uint8_t*>(controller, handler);
        return object ? Field<uint8_t*>(object, Handler_Page) : nullptr;
    }

    bool IsNetSession()
    {
        constexpr ptrdiff_t Engine_bOnline = 0xA4, Engine_bMultiplayer = 0xA8, Engine_bRecordReplay = 0xB8;

        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto flag = [engine](ptrdiff_t offset) { return Field<int>(engine, offset) != 0; };
        return engine && ((flag(Engine_bMultiplayer) && flag(Engine_bOnline)) || flag(Engine_bRecordReplay));
    }

    // A tab's Activate pops the page it is on, then pushes the next
    void __fastcall PopPageAction_Hook(uint8_t* action, void*)
    {
        auto magma = g_magma();
        auto context = magma ? g_context(magma) : nullptr;
        auto begin = context ? Field<uint8_t*>(context, Context_PagesBegin) : nullptr;
        auto end = context ? Field<uint8_t*>(context, Context_PagesEnd) : nullptr;
        g_poppedPage = begin && end != begin ? *reinterpret_cast<uint8_t**>(end - 8) : nullptr;
        g_popPageAction.thiscall(action);
    }

    // Net sessions replay menu keys on both machines, where this machine's pad would steer the other player's menus
    void __fastcall PushPageAction_Hook(uint8_t* action, void*)
    {
        auto& page = Field<uint8_t*>(action, PushPage_Page);
        auto joystick = g_joystickPages.find(page);
        if (joystick == g_joystickPages.end() || !joystick->second || g_poppedPage == joystick->second ||
            !SDLController_InUse() || IsNetSession())
        {
            g_pushPageAction.thiscall(action);
            return;
        }

        spdlog::info("EnhancedSettings: pad in use, Controls opens the Joystick page");
        auto keyboard = page;
        page = joystick->second;
        g_pushPageAction.thiscall(action);
        page = keyboard;
    }

    bool __fastcall LoadOptions_Hook(uint8_t* controller, void*)
    {
        const bool wasLoaded = Field<bool>(controller, Controller_Loaded);
        const bool loaded = g_loadOptions.thiscall<bool>(controller);

        if (loaded && !wasLoaded)
        {
            Initialise(controller);
            if (auto keyboard = ControlsPage(controller, Controller_Controls))
                g_joystickPages[keyboard] = ControlsPage(controller, Controller_Joystick);
        }

        return loaded;
    }

    // Disable the Display tab in co-op sessions, matching the stock behavior of the Controls/Sounds tabs
    void __fastcall ShowOptions_Hook(uint8_t* controller, void*)
    {
        g_showOptions.thiscall(controller);

        auto it = g_handlers.find(controller);
        auto controls = Field<uint8_t*>(controller, Controller_Controls);
        if (it == g_handlers.end() || !it->second.object || !controls)
            return;

        auto stock = FindChild(controls, B_Display);
        for (auto page : { it->second.object, it->second.graphics, it->second.hdr })
        {
            auto ours = page ? FindChild(page, B_Display) : nullptr;
            if (stock && ours)
                g_setEnabled(ours, (Field<uint8_t>(stock, Child_Flags) & 2) != 0);
        }
    }

    // The controller's refresh, save and modified checks walk its five stock handlers only
    uint8_t* OurHandler(uint8_t* controller)
    {
        auto it = g_handlers.find(controller);
        if (it == g_handlers.end() || !it->second.object || !Field<bool>(it->second.object, Handler_Initialised))
            return nullptr;
        return it->second.object;
    }

    uint8_t* OurGraphics(uint8_t* controller)
    {
        auto it = g_handlers.find(controller);
        if (it == g_handlers.end() || !it->second.graphics || !Field<bool>(it->second.graphics, Handler_Initialised))
            return nullptr;
        return it->second.graphics;
    }

    uint8_t* OurHdr(uint8_t* controller)
    {
        auto it = g_handlers.find(controller);
        if (it == g_handlers.end() || !it->second.hdr || !Field<bool>(it->second.hdr, Handler_Initialised))
            return nullptr;
        return it->second.hdr;
    }

    void __fastcall RefreshAll_Hook(uint8_t* controller, void*)
    {
        g_refreshAll.thiscall(controller);
        if (auto ours = OurHandler(controller))
            Refresh(ours, nullptr);
        if (auto graphics = OurGraphics(controller))
            reinterpret_cast<Action_t>(g_graphicsVTable[Slot_Refresh])(graphics);
        if (auto hdr = OurHdr(controller))
            reinterpret_cast<Action_t>(g_hdrVTable[Slot_Refresh])(hdr);
    }

    void __fastcall SaveAll_Hook(uint8_t* controller, void*)
    {
        g_saveAll.thiscall(controller);
        auto ours = OurHandler(controller);
        if (ours && Field<bool>(ours, Handler_Modified))
            Apply(ours, nullptr);
        auto graphics = OurGraphics(controller);
        if (graphics && Field<bool>(graphics, Handler_Modified))
            reinterpret_cast<Action_t>(g_graphicsVTable[Slot_Apply])(graphics);
        auto hdr = OurHdr(controller);
        if (hdr && Field<bool>(hdr, Handler_Modified))
            reinterpret_cast<Action_t>(g_hdrVTable[Slot_Apply])(hdr);

        // A new resolution or setting may change which file the looping menu movie should be playing
        if (ours)
            WidescreenBink_Recheck(Field<void*>(ours, Handler_Menus), Field<void*>(ours, Handler_Page));
    }

    bool __fastcall AnyModified_Hook(uint8_t* controller, void*)
    {
        if (g_anyModified.thiscall<bool>(controller))
            return true;
        auto ours = OurHandler(controller);
        auto graphics = OurGraphics(controller);
        auto hdr = OurHdr(controller);
        return (ours && Field<bool>(ours, Handler_Modified)) || (graphics && Field<bool>(graphics, Handler_Modified)) ||
            (hdr && Field<bool>(hdr, Handler_Modified));
    }

    bool __fastcall UnloadOptions_Hook(uint8_t* controller, void*)
    {
        auto it = g_handlers.find(controller);
        if (it != g_handlers.end() && it->second.object && Field<bool>(it->second.object, Handler_Initialised))
            Uninitialise(it->second.object, nullptr);
        if (it != g_handlers.end() && it->second.graphics && Field<bool>(it->second.graphics, Handler_Initialised))
            Uninitialise(it->second.graphics, nullptr);
        if (it != g_handlers.end() && it->second.hdr && Field<bool>(it->second.hdr, Handler_Initialised))
            Uninitialise(it->second.hdr, nullptr);
        g_joystickPages.erase(ControlsPage(controller, Controller_Controls));

        return g_unloadOptions.thiscall<bool>(controller);
    }
}

FEATURE(PreInit, EnhancedSettings)
{
    if (!bEnhancedSettings)
        return;

    auto loadOptions   = hook::pattern("56 8B F1 8A 46 18 84 C0 74 04 B0 01");
    auto unloadOptions = hook::pattern("56 8B F1 8A 46 18 84 C0 74 24 8B 4E 04");
    auto settingsCtor  = hook::pattern("8B 44 24 04 56 50 8B F1 E8 ? ? ? ? C7 06 ? ? ? ? C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? C6 46 40 00 8B C6 5E C2 04 00");
    auto showOptions   = hook::pattern("51 57 8B F9 8B 07 8B 48 04 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00 85 C9 74 0A");
    auto setEnabled    = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB 80 E3 01 3A D8 5B 74 22");
    auto pureCall      = hook::pattern("A1 ? ? ? ? 85 C0 74 02 FF D0 6A 19");
    auto findArea      = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 14");
    auto findChild     = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto setText       = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
    auto setLocalized  = hook::pattern("8B 4C 24 04 83 EC 48 85 C9 0F 84 ? ? ? ? 8B 44 24 50 50 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 56 8B 70 08 85 F6 0F 84 ? ? ? ? 8B 4C 24 60 8B 54 24 5C");
    auto localize      = hook::pattern("81 EC 04 02 00 00 A1 ? ? ? ? 89 84 24 00 02 00 00 A1 ? ? ? ? 56 8B F0 81 E6 FF 00 00 00");
    if (loadOptions.size() != 1 || unloadOptions.size() != 1 || settingsCtor.size() != 1 || pureCall.size() != 1 ||
        findArea.size() != 1 || findChild.size() != 1 || setText.size() != 1 || setLocalized.size() != 1 || localize.size() != 1)
    {
        spdlog::error("EnhancedSettings: pattern not found, the Enhanced page gets no handler");
        return;
    }

    g_settingsCtor = reinterpret_cast<SettingsCtor_t>(settingsCtor.get_first(0));
    g_settingsVTbl = *settingsCtor.get_first<const uintptr_t*>(15);
    g_findArea     = reinterpret_cast<FindArea_t>(findArea.get_first(0));
    g_findChild    = reinterpret_cast<FindChild_t>(findChild.get_first(0));
    g_setText      = reinterpret_cast<SetText_t>(setText.get_first(0));
    g_setLocalized = reinterpret_cast<SetLocalized_t>(setLocalized.get_first(0));
    g_localize     = reinterpret_cast<Localize_t>(localize.get_first(0));

    if (showOptions.size() == 1 && setEnabled.size() == 1)
    {
        g_setEnabled  = reinterpret_cast<SetEnabled_t>(setEnabled.get_first(0));
        g_showOptions = safetyhook::create_inline(showOptions.get_first(0), reinterpret_cast<void*>(ShowOptions_Hook));
    }
    if (!g_showOptions)
        spdlog::error("EnhancedSettings: show options {} / enable button {} not hooked, Display tab stays open from the Enhanced page in co-op",
            showOptions.size(), setEnabled.size());

    std::copy_n(g_settingsVTbl, SettingsSlots, g_vtable);
    for (size_t slot : { Slot_Bind, Slot_Apply, Slot_Refresh, Slot_Defaults })
    {
        if (g_vtable[slot] != reinterpret_cast<uintptr_t>(pureCall.get_first(0)))
        {
            spdlog::error("EnhancedSettings: settings vtable slot {} is {:08X}, not _purecall; no handler", slot, g_vtable[slot]);
            return;
        }
    }
    g_vtable[Slot_OnEvent]      = reinterpret_cast<uintptr_t>(&OnEvent);
    g_vtable[Slot_Localize]     = reinterpret_cast<uintptr_t>(&Localize);
    g_vtable[Slot_Uninitialise] = reinterpret_cast<uintptr_t>(&Uninitialise);
    g_vtable[Slot_Bind]         = reinterpret_cast<uintptr_t>(&Bind);
    g_vtable[Slot_Apply]        = reinterpret_cast<uintptr_t>(&Apply);
    g_vtable[Slot_Refresh]      = reinterpret_cast<uintptr_t>(&Refresh);
    g_vtable[Slot_Defaults]     = reinterpret_cast<uintptr_t>(&Defaults);

    std::copy_n(g_settingsVTbl, SettingsSlots, g_graphicsVTable);
    g_graphicsVTable[Slot_Uninitialise] = reinterpret_cast<uintptr_t>(&Uninitialise);
    g_graphicsReady = EnhancedGraphics_FillVTable(g_graphicsVTable);

    std::copy_n(g_settingsVTbl, SettingsSlots, g_hdrVTable);
    g_hdrVTable[Slot_Uninitialise] = reinterpret_cast<uintptr_t>(&Uninitialise);
    g_hdrReady = EnhancedHdr_FillVTable(g_hdrVTable);

    auto load   = reinterpret_cast<uintptr_t>(loadOptions.get_first(0));
    auto unload = reinterpret_cast<uintptr_t>(unloadOptions.get_first(0));
    g_loadOptions   = safetyhook::create_inline(reinterpret_cast<void*>(load), reinterpret_cast<void*>(LoadOptions_Hook));
    g_unloadOptions = safetyhook::create_inline(reinterpret_cast<void*>(unload), reinterpret_cast<void*>(UnloadOptions_Hook));
    if (g_loadOptions && g_unloadOptions)
        spdlog::info("EnhancedSettings: options load / unload hooks at {:08X} / {:08X} installed", load, unload);
    else
        spdlog::error("EnhancedSettings: options load / unload hooks FAILED");

    auto refreshAll  = hook::pattern("56 8B F1 8B 06 8B 48 04 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00 85 C9 74 0A 8B 88 A4 00 00 00 85 C9 75 10");
    auto saveAll     = hook::pattern("51 53 56 8B F1 8B 06 8B 48 04 32 DB 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00");
    auto anyModified = hook::pattern("56 8B F1 8B 06 8B 48 04 85 C9 74 07 E8 ? ? ? ? EB 02 33 C0 8B 88 A8 00 00 00 85 C9 74 2C");
    if (refreshAll.size() == 1 && saveAll.size() == 1 && anyModified.size() == 1)
    {
        g_refreshAll  = safetyhook::create_inline(refreshAll.get_first(0), reinterpret_cast<void*>(RefreshAll_Hook));
        g_saveAll     = safetyhook::create_inline(saveAll.get_first(0), reinterpret_cast<void*>(SaveAll_Hook));
        g_anyModified = safetyhook::create_inline(anyModified.get_first(0), reinterpret_cast<void*>(AnyModified_Hook));
    }
    if (!g_refreshAll || !g_saveAll || !g_anyModified)
        spdlog::error("EnhancedSettings: refresh {} / save {} / modified {} not hooked, Enhanced rows are not saved",
            refreshAll.size(), saveAll.size(), anyModified.size());

    auto pageActions = hook::pattern("51 56 8B F1 57 8B 7E 0C 85 FF 74 4A 6A 00 E8 ? ? ? ? 8B C8 E8 ? ? ? ? 8B C8 E8 ? ? ? ? 3B C7 74 25 8A 46 18 88 44 24 08 8B 4C 24 08 8B 46 0C 6A 00 51 50 E8 ? ? ? ? 8B C8 E8 ? ? ? ? 8B C8 E8 ? ? ? ? 8B 56 0C 52 E8 ? ? ? ? 83 C4 04 5F 5E 59 C3 CC CC CC CC CC CC E8 ? ? ? ? 8B C8 E8 ? ? ? ? 85 C0 74 17 6A 00 6A 00 E8 ? ? ? ? 8B C8 E8 ? ? ? ? 8B C8 E8 ? ? ? ? C3 CC CC CC CC CC CC CC CC C7 01 ? ? ? ? C3 CC CC CC CC CC CC CC CC CC");
    if (pageActions.size() == 1)
    {
        g_magma   = reinterpret_cast<Magma_t>(injector::GetBranchDestination(pageActions.get_first(PopPage_Magma)).as_int());
        g_context = reinterpret_cast<Context_t>(injector::GetBranchDestination(pageActions.get_first(PopPage_Context)).as_int());
        g_pushPageAction = safetyhook::create_inline(pageActions.get_first(0), reinterpret_cast<void*>(PushPageAction_Hook));
        g_popPageAction  = safetyhook::create_inline(pageActions.get_first(PopPageAction), reinterpret_cast<void*>(PopPageAction_Hook));
    }
    if (g_pushPageAction && g_popPageAction)
        spdlog::info("EnhancedSettings: page actions at {:08X} hooked, the Controls tab opens the Joystick page with the pad",
            reinterpret_cast<uintptr_t>(pageActions.get_first(0)));
    else
        spdlog::error("EnhancedSettings: page actions ({} found) not hooked, the Controls tab always opens the keyboard page",
            pageActions.size());
}
