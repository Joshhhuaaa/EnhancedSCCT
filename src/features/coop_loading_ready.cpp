#include "stdafx.h"
#include "config.hpp"
#include "feature.hpp"
#include "pathtracing/pathtracing.hpp"
#include "scct_addrs.h"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <cctype>
#include <cmath>
#include <d3d9.h>
#include <string>

// Stock co-op drops the loading screen as soon as the map loads, letting the first player start immediately.
// When enabled, the world stays paused until both players press a key. Each press is sent through the co-op message
// stream using a value stock never sends. Both machines resume once they receive both presses in the same
// order, applying the pause to every player controller just as the co-op pause menu does, keeping both
// simulations synchronized.

constexpr bool bCoopLoadingReady = true;

// With path tracing, at the end of a level load the loading screen is held (the level paused and silent, drawn behind
// the page) while the tracer prepares the level: its survey, relief maps, loose materials, the virtual geometry's bake
// and the sections in view (PathTracing_LevelPreparing). Solo: the bar shows that work's progress and the page's own
// "loading" line, in its font, what it is; then the game's "done" and "press a key" follow. Co-op: the level starts once
// both players and the tracer are.
static Config::Value bPtLoadingHold("Graphics", "PathTracingLoadingHold", 1);

namespace
{
    constexpr ptrdiff_t Engine_bOnline      = 0xA4;
    constexpr ptrdiff_t Engine_bMultiplayer = 0xA8;
    constexpr ptrdiff_t Engine_Client       = 0x44;
    constexpr ptrdiff_t Client_Viewports    = 0x2C;
    constexpr ptrdiff_t Viewport_Actor      = 0x30;
    constexpr ptrdiff_t Actor_Level         = 0x78;
    constexpr ptrdiff_t Level_bIsStartMenu  = 0x758;
    constexpr ptrdiff_t Level_Game          = 0x5D0;
    constexpr ptrdiff_t Game_PlayerList     = 0x2E0;   // TArray<PlayerController>
    constexpr size_t    Object_ProcessEvent = 4;       // vtable slot
    constexpr size_t    Interaction_SavingScreen = 0xA0 / 4;
    constexpr size_t    Device_DrawTile     = 0x124 / 4;
    constexpr size_t    Audio_Update        = 0x6C / 4;
    constexpr uint8_t   StartMenuMask       = 0x08;

    constexpr ptrdiff_t Screen_Page      = 0x04;
    constexpr ptrdiff_t Screen_Events    = 0x08;   // the page's event handler interface
    constexpr ptrdiff_t Screen_KeyArmed  = 0x5D;
    constexpr ptrdiff_t Screen_PressKey  = 0x4C;   // T_PressKey's instance
    constexpr ptrdiff_t Instance_Element = 0x08;
    constexpr ptrdiff_t Event_Element    = 0x04;
    constexpr size_t    Screen_Show      = 6;
    constexpr size_t    Screen_Done      = 7;
    constexpr size_t    Screen_Visible   = 3;
    constexpr size_t    RenDev_Present   = 60;
    constexpr ptrdiff_t RenDev_Direct3D  = 0x4D3C;
    constexpr size_t    Device_Present   = 17;      // IDirect3DDevice9 vtable slot
    constexpr ptrdiff_t RenDev_SizeX     = 0x46C0;
    constexpr ptrdiff_t RenDev_SizeY     = 0x46C4;

    // The load bar as the load draws it, full, in 640x480 page units
    constexpr float     BarLeft = 56.0f, BarTop = 355.0f, BarWidth = 259.0f, BarHeight = 4.0f;
    constexpr D3DCOLOR  BarColor = D3DCOLOR_COLORVALUE(0.8157f, 0.8902f, 0.6863f, 1.0f);

    constexpr size_t    Events_Slots[]   = { 6, 8 };


    constexpr int       Msg_Pause   = 3;
    constexpr int       MenuEvent_QueryQuit = 0x28;
    constexpr int32_t   ReadyValue  = 2;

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

    constexpr uint32_t T_PressKey = Crc32("T_PressKey");
    constexpr size_t   MaxPlayers = 4;

    constexpr float    SilentDb   = -96.0f;   // the game's own fade-out level
    // Keys pressed in the first frames after a co-op load never come back through the lockstep, so the prompt
    // waits until a press would count
    constexpr int      ArmFrames  = 60;
    // As the co-op training box: once one player is ready, the other is made ready when this runs out
    constexpr float    WaitSeconds = 30.0f;
    // The tracer's preparation: done once it has had nothing left for this many presents; never held longer than this
    constexpr int      PrepQuietFrames = 30;
    constexpr ULONGLONG PrepMaxMs = 180000;

    struct PauseGameParms { int32_t bPause, bPauseAllSounds, result; };

    using Show_t      = void(__thiscall*)(uint8_t* screen, bool show, bool waitKey);
    using Done_t      = void(__thiscall*)(uint8_t* screen, bool done);
    using Event_t     = bool(__thiscall*)(uint8_t* events, const uint8_t* event, int arg);
    using FindFunction_t = void*(__thiscall*)(uint8_t* object, int32_t name, int global);
    using ProcessEvent_t = void(__thiscall*)(uint8_t* object, void* function, void* parms, void* result);
    using StopInput_t    = void(__thiscall*)(uint8_t* controller);
    using SavingScreen_t = void(__thiscall*)(void* interaction, int show, void* message, int arg);
    using AudioUpdate_t  = void(__thiscall*)(void* audio, void* viewport);
    using Present_t      = void(__thiscall*)(uint8_t* renDev, uint8_t* viewport, int force);
    using Visible_t      = bool(__thiscall*)(void* screen);
    using DrawTile_t     = void(__thiscall*)(void* device, int a1, int a2, float a3, float a4, int a5, int a6,
                                             float a7, float a8, float a9, float a10, float a11);
    using MasterLevel_t  = void(__cdecl*)(float db, float fadeSeconds, int unknown);
    using SendPause_t = int(__cdecl*)(int value);
    using SyncEvent_t = void(__thiscall*)(void* hud, int subtype, const uint8_t* message);
    using SetText_t   = void(__cdecl*)(void* page, uint32_t element, const wchar_t* section, const wchar_t* key, const wchar_t* package, int flag);
    using RawText_t   = void(__thiscall*)(void* element, const wchar_t* text);
    using FindElement_t = uint8_t*(__thiscall*)(void* page, uint32_t element);   // the element's instance in the page
    using Localize_t  = const wchar_t*(__cdecl*)(const wchar_t* section, const wchar_t* key, const wchar_t* package,
                                                 const wchar_t* language, int unknown, int optional);

    enum class State { Idle, Loading, Holding };

    Show_t      g_show = nullptr;
    Done_t      g_done = nullptr;
    Event_t     g_event[std::size(Events_Slots)]{};
    FindFunction_t g_findFunction  = nullptr;
    const int32_t* g_pauseGameName = nullptr;
    StopInput_t    g_stopInputPush = nullptr;
    StopInput_t    g_stopInputPop  = nullptr;
    AudioUpdate_t  g_audioUpdate   = nullptr;
    Present_t      g_present       = nullptr;
    uintptr_t*     g_presentSlot   = nullptr;
    SafetyHookInline g_notifyMenu{};
    bool           g_savingHidden  = false;   // the warm-up's show was skipped, so its hide is too
    MasterLevel_t  g_masterLevel   = nullptr;
    SendPause_t g_sendPause = nullptr;
    SetText_t   g_setText   = nullptr;
    RawText_t   g_rawText   = nullptr;
    FindElement_t g_findElement = nullptr;
    const uint32_t* g_loadingElement = nullptr;   // the page's "loading" / "done" line (LoadingDone sets it)
    Localize_t  g_localize  = nullptr;
    const uint32_t* g_eventsCatcher = nullptr;   // the page's catch-all button
    SyncEvent_t g_syncEvent = nullptr;

    State    g_state  = State::Idle;
    uint8_t* g_screen = nullptr;
    uint8_t  g_ready  = 0;      // bit per co-op role, 1 host and 2 joiner
    bool     g_sent   = false;
    uint8_t* g_stopped[MaxPlayers]{};   // the controllers whose input the hold stopped
    int      g_holdFrames = 0;
    bool      g_solo = false;        // the hold is solo's, for the tracer's preparation (no players to wait for)
    bool      g_prepDone = false;    // solo: the tracer is done, the page waits for the game's key
    // Solo's wait for the key keeps the controller's bStopRenderWorld set: the world is not drawn, and the page the load
    // left on the screen stays. The hold draws the world for the tracer; the page stack still draws the loading page, with
    // the tracer's status in its "loading" line, but the frame reaches its present black. The page's picture is kept as
    // the stack leaves it (CoopLoadingReady_DrawPage) and laid over the frame at the device's Present, with the tracer's
    // bar; until the stack has drawn in the hold, the picture is the load's last frame.
    ue::Property g_stopRender;
    bool g_stopLooked = false;
    bool g_takePicture = false;                 // the frame being presented is the load's last: the page
    IDirect3DSurface9* g_pagePicture = nullptr;
    bool      g_bothReady = false;   // co-op: both players are ready, the tracer's preparation is not yet
    int       g_prepQuiet = 0;       // presents in a row the tracer has had nothing left
    ULONGLONG g_prepStart = 0;
    float     g_prepProgress = 0.0f;
    std::wstring g_prepText, g_prepShown;   // the page's "loading" line: the tracer's status, and as it was last set
    float     g_waitLeft  = -1.0f;   // seconds, counting once either player is ready
    int       g_waitShown = -1;
    ULONGLONG g_waitTick  = 0;

    template <typename T>
    T Field(const void* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<const T*>(static_cast<const uint8_t*>(object) + offset);
    }

    bool IsNetSession()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        return engine && Field<int>(engine, Engine_bMultiplayer) && Field<int>(engine, Engine_bOnline);
    }

    uint8_t* LocalController()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto client = engine ? Field<uint8_t*>(engine, Engine_Client) : nullptr;
        auto viewports = client ? Field<uint8_t**>(client, Client_Viewports) : nullptr;
        auto viewport = viewports ? viewports[0] : nullptr;
        return viewport ? Field<uint8_t*>(viewport, Viewport_Actor) : nullptr;
    }

    // The controller's bStopRenderWorld, as the hold wants it for the next frame
    void StopRenderWorld(bool stop)
    {
        if (!g_stopLooked)
        {
            g_stopLooked = true;
            g_stopRender = ue::FindProperty(ue::FindClass("Engine.PlayerController"), "bStopRenderWorld", "BoolProperty");
            if (g_stopRender.offset < 0 || !g_stopRender.mask)
                spdlog::warn("CoopLoadingReady: PlayerController.bStopRenderWorld not found, the held level is not drawn");
        }
        auto controller = LocalController();
        if (!controller || g_stopRender.offset < 0 || !g_stopRender.mask)
            return;
        auto& word = *reinterpret_cast<uint32_t*>(controller + g_stopRender.offset);
        word = stop ? word | g_stopRender.mask : word & ~g_stopRender.mask;
    }

    void ReleasePagePicture()
    {
        if (g_pagePicture)
            g_pagePicture->Release();
        g_pagePicture = nullptr;
    }

    // The page's picture: taken from the load's last frame, then from each held frame as the page stack leaves it (the
    // frame is not presented as drawn), and laid over the frame at its present. Default pool: released before the device
    // is reset (CoopLoadingReady_OnDeviceReset)
    void PagePicture(IDirect3DDevice9* device, bool take)
    {
        IDirect3DSurface9* backBuffer = nullptr;
        if (device->TestCooperativeLevel() != D3D_OK)
        {
            ReleasePagePicture();
            return;
        }
        if (FAILED(device->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)))
            return;
        D3DSURFACE_DESC desc{}, kept{};
        backBuffer->GetDesc(&desc);
        if (g_pagePicture)
            g_pagePicture->GetDesc(&kept);
        const bool fits = g_pagePicture && kept.Width == desc.Width && kept.Height == desc.Height && kept.Format == desc.Format;
        if (take)
        {
            if (!fits)
            {
                ReleasePagePicture();
                device->CreateRenderTarget(desc.Width, desc.Height, desc.Format, D3DMULTISAMPLE_NONE, 0, FALSE, &g_pagePicture, nullptr);
            }
            if (g_pagePicture && FAILED(device->StretchRect(backBuffer, nullptr, g_pagePicture, nullptr, D3DTEXF_NONE)))
                ReleasePagePicture();
            if (!g_pagePicture)
                spdlog::warn("CoopLoadingReady: the loading page's picture could not be kept, the held level shows");
        }
        else if (fits)
            device->StretchRect(g_pagePicture, nullptr, backBuffer, nullptr, D3DTEXF_NONE);
        backBuffer->Release();
    }

    void SetPrompt(uint8_t* screen, const wchar_t* key)
    {
        g_setText(Field<void*>(screen, Screen_Page), T_PressKey, L"Loading", key, L"Localization\\PreGame_PC", 1);
    }

    void StartWait()
    {
        if (g_waitLeft >= 0.0f)
            return;
        g_waitLeft  = WaitSeconds;
        g_waitShown = -1;
        g_waitTick  = GetTickCount64();
    }

    void SendReady()
    {
        if (g_sent)
            return;
        g_sent = true;
        g_sendPause(ReadyValue);
        StartWait();
        spdlog::info("CoopLoadingReady: local player ready");
    }

    // The ready player sees the seconds left, as the training box shows them
    void WaitTick(uint8_t* screen)
    {
        if (g_waitLeft < 0.0f)
            return;
        const ULONGLONG now = GetTickCount64();
        g_waitLeft = std::max(0.0f, g_waitLeft - (now - g_waitTick) / 1000.0f);
        g_waitTick = now;
        if (g_waitLeft <= 0.0f && !g_sent)
        {
            spdlog::info("CoopLoadingReady: the teammate is ready and {} s passed", WaitSeconds);
            SendReady();
        }

        auto instance = Field<uint8_t*>(screen, Screen_PressKey);
        auto element  = instance ? Field<void*>(instance, Instance_Element) : nullptr;
        const int seconds = static_cast<int>(g_waitLeft);
        if (!g_sent || !element || seconds == g_waitShown)
            return;
        g_waitShown = seconds;
        const wchar_t* waiting = g_localize(L"Loading", L"CoopWaiting", L"Localization\\PreGame_PC", nullptr, 0, 1);
        wchar_t text[128];
        swprintf_s(text, L"%s ( %i )", waiting ? waiting : L"", seconds);
        g_rawText(element, text);
    }

    // The event wrapper the pause menu uses leaves bPauseAllSounds false, which keeps the level's ambience playing
    void PauseGame(uint8_t* controller, bool pause)
    {
        PauseGameParms parms{ pause, true, 0 };
        auto function = g_findFunction(controller, *g_pauseGameName, 0);
        auto vtable = reinterpret_cast<const uintptr_t*>(scct::VTableOf(controller));
        reinterpret_cast<ProcessEvent_t>(vtable[Object_ProcessEvent])(controller, function, &parms, nullptr);
    }

    // The load draws its bar straight into the frame, and solo's held screen keeps it because the world is not
    // drawn under the page. The world is drawn during this hold, so the bar is redrawn full at every present.
    
    // The device's size is used rather than the viewport's, since in co-op these values switch to the partner's 
    // screen while their player is being processed.
    void DrawBar(IDirect3DDevice9* device, const uint8_t* renDev, float fraction = 1.0f)
    {
        auto viewW = static_cast<float>(Field<int32_t>(renDev, RenDev_SizeX));
        auto viewH = static_cast<float>(Field<int32_t>(renDev, RenDev_SizeY));
        IDirect3DSurface9* backBuffer = nullptr;
        if (viewW <= 0 || viewH <= 0 || device->TestCooperativeLevel() != D3D_OK ||
            FAILED(device->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)))
            return;

        // The page is kept 4:3 and centered on a wider screen, and stretched to fill a narrower one
        float scaleX = viewW / 640.0f, scaleY = viewH / 480.0f, left = 0.0f;
        if (viewW * 480.0f > viewH * 640.0f)
        {
            scaleX = scaleY;
            left   = (viewW - 640.0f * scaleY) * 0.5f;
        }
        fraction = std::clamp(fraction, 0.0f, 1.0f);
        const D3DRECT track = { std::lround(left + BarLeft * scaleX), std::lround(BarTop * scaleY),
                                std::lround(left + (BarLeft + BarWidth) * scaleX), std::lround((BarTop + BarHeight) * scaleY) };
        const D3DRECT bar = { track.x1, track.y1, std::max(track.x1 + 1, std::lround(left + (BarLeft + BarWidth * fraction) * scaleX)),
                              track.y2 };

        IDirect3DSurface9* savedRT = nullptr;
        D3DVIEWPORT9 savedViewport{};
        device->GetRenderTarget(0, &savedRT);
        device->GetViewport(&savedViewport);
        device->SetRenderTarget(0, backBuffer);
        // The part still to come dimmer, as the load draws it before it fills
        if (fraction < 1.0f)
            device->Clear(1, &track, D3DCLEAR_TARGET, D3DCOLOR_COLORVALUE(0.8157f * 0.3f, 0.8902f * 0.3f, 0.6863f * 0.3f, 1.0f), 1.0f, 0);
        device->Clear(1, &bar, D3DCLEAR_TARGET, BarColor, 1.0f, 0);
        device->SetRenderTarget(0, savedRT ? savedRT : backBuffer);
        device->SetViewport(&savedViewport);
        if (savedRT)
            savedRT->Release();
        backBuffer->Release();
    }

    // Solo's status: the tracer's work, in the page's "loading" line (its font is uppercase). The line holds about 36 of
    // the font's letters before it leaves the page: a bake names its mesh, which is left out, and a longer status is cut.
    void PrepText(std::string status, float progress)
    {
        constexpr size_t LineLetters = 36;
        if (status.rfind("Baking ", 0) == 0)
            status = "Baking detailed geometry";
        const std::string percent = "  " + std::to_string(static_cast<int>(progress * 100.0f)) + "%";
        if (status.size() + percent.size() > LineLetters)
            status.resize(LineLetters - percent.size());
        const std::string text = status + percent;
        g_prepText.clear();
        for (char c : text)
            g_prepText += static_cast<wchar_t>(std::toupper(static_cast<unsigned char>(c)));
    }

    // Writes the page's "loading" line, as LoadingDone writes "done" in it (the next load's Show writes "loading" again)
    void SetLoadingText(uint8_t* screen, const std::wstring& text)
    {
        auto instance = g_findElement(Field<void*>(screen, Screen_Page), *g_loadingElement);
        auto element  = instance ? Field<void*>(instance, Instance_Element) : nullptr;
        if (element)
            g_rawText(element, text.c_str());
    }

    // The tracer has prepared the level: nothing left for PrepQuietFrames presents in a row (its readbacks and bakes start
    // a few frames after what they wait for), or the hold has run PrepMaxMs
    bool PrepDone(uint8_t* textScreen)
    {
        float progress = 1.0f;
        std::string status;
        const bool preparing = PathTracing_LevelPreparing(progress, status);
        g_prepQuiet = preparing ? 0 : g_prepQuiet + 1;
        if (preparing)
        {
            g_prepProgress = std::max(g_prepProgress, progress);
            if (textScreen)
                PrepText(status, g_prepProgress);
        }
        if (g_prepQuiet >= PrepQuietFrames)
            return true;
        if (GetTickCount64() - g_prepStart > PrepMaxMs)
        {
            spdlog::warn("CoopLoadingReady: the path tracer's preparation is still not done after {} s ({}), the level starts",
                PrepMaxMs / 1000, status);
            return true;
        }
        return false;
    }

    void Release();
    void ReleaseSolo();

    // Solo's hold lays the tracer's bar (and, without the page drawn, the page's picture) at the device's Present, the
    // last point before the frame is shown (the render device's Present still writes the frame after it starts)
    using DevicePresent_t = HRESULT(__stdcall*)(IDirect3DDevice9*, const RECT*, const RECT*, HWND, const RGNDATA*);
    DevicePresent_t g_devicePresent = nullptr;
    const uint8_t*  g_holdRenDev    = nullptr;
    IDirect3DDevice9* g_holdDevice  = nullptr;
    float           g_holdFraction  = 0.0f;
    HRESULT __stdcall DevicePresent_Hook(IDirect3DDevice9* device, const RECT* source, const RECT* dest, HWND window, const RGNDATA* dirty)
    {
        if (g_state == State::Holding && g_solo && g_holdRenDev)
        {
            if (std::exchange(g_takePicture, false))
                PagePicture(device, true);
            PagePicture(device, false);
            DrawBar(device, g_holdRenDev, g_holdFraction);
        }
        return g_devicePresent(device, source, dest, window, dirty);
    }

    void __fastcall Present_Hook(uint8_t* renDev, void*, uint8_t* viewport, int force)
    {
        bool release = false;
        if (g_state == State::Holding && g_screen && viewport)
        {
            ++g_holdFrames;
            float fraction = 1.0f;
            if (!g_solo)
            {
                if (g_holdFrames == ArmFrames)
                    g_done(g_screen, true);
                WaitTick(g_screen);
                release = g_bothReady && PrepDone(nullptr);
            }
            else if (!g_prepDone && PrepDone(g_screen))
            {
                // The game's own end of the load arms its key, which then starts the level (Event_Hook)
                g_prepDone = true;
                g_done(g_screen, true);   // the page's line reads "done", and its "press a key" shows
                spdlog::info("CoopLoadingReady: the path tracer prepared the level in {:.1f} s ({} frames), the game's key follows",
                    (GetTickCount64() - g_prepStart) / 1000.0, g_holdFrames);
            }
            else if (!g_prepDone)
            {
                fraction = g_prepProgress;
                if (g_prepText != g_prepShown)
                {
                    g_prepShown = g_prepText;
                    SetLoadingText(g_screen, g_prepText);
                }
            }

            auto vtable = reinterpret_cast<const uintptr_t*>(scct::VTableOf(g_screen));
            auto device = Field<IDirect3DDevice9*>(renDev, RenDev_Direct3D);
            const bool visible = device && reinterpret_cast<Visible_t>(vtable[Screen_Visible])(g_screen);
            if (g_solo)
            {
                if (device && !g_devicePresent)
                {
                    auto slot = *reinterpret_cast<uintptr_t**>(device) + Device_Present;
                    g_devicePresent = reinterpret_cast<DevicePresent_t>(*slot);
                    injector::WriteMemory<uintptr_t>(slot, reinterpret_cast<uintptr_t>(&DevicePresent_Hook), true);
                }
                g_holdRenDev   = visible ? renDev : nullptr;
                g_holdDevice   = device;
                g_holdFraction = fraction;
                StopRenderWorld(false);   // the next frame draws the level for the tracer
            }
            else if (visible)
                DrawBar(device, renDev, fraction);
        }
        g_present(renDev, viewport, force);
        if (release && g_state == State::Holding)
            Release();
    }

    // The player list is in the same order on both machines, so its first controller is the pauser on both
    void Hold(uint8_t* level)
    {
        auto game  = Field<uint8_t*>(level, Level_Game);
        auto list  = game ? Field<uint8_t**>(game, Game_PlayerList) : nullptr;
        auto count = game ? Field<int32_t>(game, Game_PlayerList + 4) : 0;
        size_t stopped = 0;
        for (int32_t i = 0; list && i < count && stopped < MaxPlayers; ++i)
        {
            if (!list[i])
                continue;
            g_stopInputPush(list[i]);
            g_stopped[stopped++] = list[i];
        }
        if (stopped)
            PauseGame(g_stopped[0], true);
        if (!g_present)
        {
            g_present = reinterpret_cast<Present_t>(*g_presentSlot);
            injector::WriteMemory<uintptr_t>(g_presentSlot, reinterpret_cast<uintptr_t>(&Present_Hook), true);
        }
        // Pausing only holds the sounds already playing; the master level also covers those started after
        g_masterLevel(SilentDb, 0.0f, 0);
        g_holdFrames = 0;
    }

    void Release()
    {
        auto screen = g_screen;
        g_state  = State::Idle;
        g_screen = nullptr;
        g_bothReady = false;
        PathTracing_SetLoadingHold(false);
        g_masterLevel(0.0f, 0.0f, 0);
        if (g_stopped[0])
            PauseGame(g_stopped[0], false);
        for (auto& controller : g_stopped)
        {
            if (controller)
                g_stopInputPop(controller);
            controller = nullptr;
        }
        SetPrompt(screen, L"PressKey");
        g_show(screen, false, false);
        spdlog::info("CoopLoadingReady: both players ready, the level starts");
    }

    // Solo, at the game's key: the level goes on, and the game's own key handler starts it (Event_Hook)
    void ReleaseSolo()
    {
        g_state  = State::Idle;
        g_screen = nullptr;
        g_solo   = false;
        g_prepDone = false;
        g_masterLevel(0.0f, 0.0f, 0);
        if (g_stopped[0])
            PauseGame(g_stopped[0], false);
        for (auto& controller : g_stopped)
        {
            if (controller)
                g_stopInputPop(controller);
            controller = nullptr;
        }
        PathTracing_SetLoadingHold(false);
        g_holdRenDev   = nullptr;
        g_holdDevice   = nullptr;
        ReleasePagePicture();
        spdlog::info("CoopLoadingReady: key pressed, the level starts");
    }

    // Solo's load ends with LoadingDone(true), which shows "done" and arms the key; until that key the level is not drawn
    // (the controller's bStopRenderWorld). With the tracer on, LoadingDone waits: the level is drawn, held paused and
    // silent behind the page's picture while the tracer prepares it (Present_Hook), then LoadingDone and the key follow.
    void __fastcall Done_Hook(uint8_t* screen, void*, bool done)
    {
        if (done && g_state == State::Loading && !IsNetSession() && bPtLoadingHold && PathTracing_Enabled())
        {
            auto controller = LocalController();
            auto level = controller ? Field<uint8_t*>(controller, Actor_Level) : nullptr;
            if (level && !(Field<uint8_t>(level, Level_bIsStartMenu) & StartMenuMask))
            {
                g_state  = State::Holding;
                g_screen = screen;
                g_solo   = true;
                g_prepDone = false;
                g_prepQuiet = 0;
                g_prepProgress = 0.0f;
                g_prepText.clear();
                g_prepShown.clear();
                g_prepStart = GetTickCount64();
                PathTracing_SetLoadingHold(true);
                Hold(level);
                g_takePicture = true;   // the load's last frame, presented next: the page
                spdlog::info("CoopLoadingReady: map loaded, holding the loading screen while the path tracer prepares the level");
                return;
            }
        }
        g_done(screen, done);
    }

    void __fastcall Show_Hook(uint8_t* screen, void*, bool show, bool waitKey)
    {
        if (show)
        {
            g_state = State::Loading;
            g_ready = 0;
            g_sent  = false;
            g_waitLeft = -1.0f;
            g_solo = false;
            g_bothReady = false;
            std::fill(std::begin(g_stopped), std::end(g_stopped), nullptr);
        }
        else if (g_state == State::Loading && !waitKey && IsNetSession())
        {
            g_state = State::Idle;
            auto controller = LocalController();
            auto level = controller ? Field<uint8_t*>(controller, Actor_Level) : nullptr;
            if (level && !(Field<uint8_t>(level, Level_bIsStartMenu) & StartMenuMask))
            {
                g_state  = State::Holding;
                g_screen = screen;
                g_prepQuiet = 0;
                g_prepStart = GetTickCount64();
                PathTracing_SetLoadingHold(bPtLoadingHold && PathTracing_Enabled());
                Hold(level);
                spdlog::info("CoopLoadingReady: map loaded, holding the loading screen until both players are ready");
                return;
            }
        }
        else if (g_state == State::Holding)
        {
            // Anything else closing the screen (a session ending) ends the hold with the level it held
            g_state  = State::Idle;
            g_screen = nullptr;
            g_solo   = false;
            g_prepDone = false;
            g_bothReady = false;
            ReleasePagePicture();
            PathTracing_SetLoadingHold(false);
            std::fill(std::begin(g_stopped), std::end(g_stopped), nullptr);
            g_masterLevel(0.0f, 0.0f, 0);
            SetPrompt(screen, L"PressKey");
        }
        g_show(screen, show, waitKey);
    }

    // The co-op shader cache runs over the first rendered frames, which the hold keeps behind the loading page,
    // so its caching screen and progress bar are not drawn over the page
    void __fastcall SavingScreen_Hook(void* interaction, void*, int show, void* message, int arg)
    {
        if (show ? g_state == State::Holding : g_savingHidden)
        {
            g_savingHidden = show != 0;
            return;
        }
        auto vtable = reinterpret_cast<const uintptr_t*>(scct::VTableOf(interaction));
        reinterpret_cast<SavingScreen_t>(vtable[Interaction_SavingScreen])(interaction, show, message, arg);
    }

    void __fastcall WarmUpBar_Hook(void* device, void*, int a1, int a2, float a3, float a4, int a5, int a6,
                                   float a7, float a8, float a9, float a10, float a11)
    {
        if (g_state == State::Holding)
            return;
        auto vtable = reinterpret_cast<const uintptr_t*>(scct::VTableOf(device));
        reinterpret_cast<DrawTile_t>(vtable[Device_DrawTile])(device, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11);
    }

    // The engine skips the audio update on its own hidden frames; skipping it for the hold keeps sounds that
    // triggers start during the hold from being heard
    void __fastcall AudioUpdate_Hook(void* audio, void*, void* viewport)
    {
        if (g_state != State::Holding)
            g_audioUpdate(audio, viewport);
    }

    // Solo's loading screen ignores Alt+F4 because the game flow is not yet in play; co-op's flow already is, so
    // the quit box would open over the held screen
    bool __fastcall NotifyMenu_Hook(uint8_t* controller, void*, int event, int arg1, int arg2)
    {
        if (event == MenuEvent_QueryQuit && g_state == State::Holding)
            return false;
        return g_notifyMenu.thiscall<bool>(controller, event, arg1, arg2);
    }

    template <size_t Index>
    bool __fastcall Event_Hook(uint8_t* events, void*, const uint8_t* event, int arg)
    {
        auto screen = events - Screen_Events;
        if (g_state != State::Holding || screen != g_screen || Field<uint32_t>(event, Event_Element) != *g_eventsCatcher ||
            !Field<uint8_t>(screen, Screen_KeyArmed))
            return g_event[Index](events, event, arg);

        if (!g_solo)
        {
            SendReady();
            return true;
        }
        ReleaseSolo();
        return g_event[Index](events, event, arg);
    }

    // The co-op pause message reaches the HUD as menu sync event 3, { role, value }
    void __fastcall SyncEvent_Hook(void* hud, void*, int subtype, const uint8_t* message)
    {
        if (subtype != Msg_Pause || !message || (g_state != State::Holding && Field<int32_t>(message, 4) != ReadyValue))
            return g_syncEvent(hud, subtype, message);

        const auto role  = Field<uint16_t>(message, 0);
        const auto value = Field<int32_t>(message, 4);
        if (g_state != State::Holding || value != ReadyValue || role < 1 || role > 2)
            return;

        g_ready |= 1 << role;
        StartWait();
        if (g_ready == ((1 << 1) | (1 << 2)))
        {
            // The tracer's preparation too, at the next presents (Present_Hook)
            if (bPtLoadingHold && PathTracing_Enabled())
                g_bothReady = true;
            else
                Release();
        }
    }
}

FEATURE(PreInit, CoopLoadingReady)
{
    if (!bCoopLoadingReady)
        return;

    auto screenCtor = hook::pattern("C7 06 ? ? ? ? C7 07 ? ? ? ? C7 46 10 ? ? ? ? 89 5E 50 89 5E 54 89 5E 58");
    auto pauseShow  = hook::pattern("8B CF E8 ? ? ? ? 6A 01 8B CF E8 ? ? ? ? 6A 01 8B CF E8 ? ? ? ? 8B 46 C0 8B 48 04 8B 4C 31 D4");
    auto pauseSend  = hook::pattern("E8 ? ? ? ? 85 C0 75 49 6A 01 E8 ? ? ? ? 83 C4 04 5E C2 08 00 85 C0 75 37");
    auto syncEvent  = hook::pattern("8D 8E 2C 0A 00 00 E8 ? ? ? ? 5F 5E B0 01 5D 81 C4 48 01 00 00 C2 0C 00 8B 84 24 60 01 00 00 8B 8C 24 5C 01 00 00 50 51 8B CE E8");
    auto master     = hook::pattern("56 6A 00 8B F1 6A 00 6A 00 C6 86 6C 01 00 00 00 C7 86 F8 00 00 00 00 00 00 00 E8 ? ? ? ? 8B 86 58 01 00 00 6A 00 50 E8");
    auto warmShow   = hook::pattern("8B 95 78 48 00 00 8B 4A 6C 8B 01 57 8D 54 24 18 52 6A 01 FF 90 A0 00 00 00 8D 4C 24 14 E8 ? ? ? ? FF 85 CC 4C 00 00 89 BD D0 4C 00 00");
    auto warmHide   = hook::pattern("8B 8D 78 48 00 00 8B 49 6C 8B 11 53 8D 44 24 18 50 53 FF 92 A0 00 00 00 8B 0D");
    auto warmBar    = hook::pattern("6A 00 6A 00 83 EC 08 D9 5C 24 04 D9 44 24 58 D8 4C 24 64 D8 44 24 4C D9 1C 24 51 52 8B CD FF 90 24 01 00 00 8B 85 3C 4D 00 00");
    auto renDevCtor = hook::pattern("C7 06 ? ? ? ? C7 46 28 ? ? ? ? C7 86 EC 40 00 00 01 00 00 00");
    auto notifyMenu = hook::pattern("8B 81 94 03 00 00 85 C0 74 2A 8B 50 6C 85 D2 74 23 56 8B 74 24 10 56");
    auto audioCtor  = hook::pattern("C7 46 28 ? ? ? ? 33 C0 C7 06 ? ? ? ? C7 46 28 ? ? ? ? 89 46 2C 89 46 30 89 46 34 89 46 38");
    auto rawText    = hook::pattern("56 57 8B 7C 24 0C 57 8B F1 E8 ? ? ? ? 83 C4 04 50 57 8D 4E 38");
    if (screenCtor.size() != 1 || pauseShow.size() != 1 || pauseSend.size() != 1 || syncEvent.size() != 1 ||
        master.size() != 1 || warmShow.size() != 1 || warmHide.size() != 1 || warmBar.size() != 1 ||
        audioCtor.size() != 1 || notifyMenu.size() != 1 || renDevCtor.size() != 1 || rawText.size() != 1)
    {
        spdlog::error("CoopLoadingReady: pattern not found ({} / {} / {} / {} / {} / {} / {} / {} / {} / {} / {} / {}), not installed",
            screenCtor.size(), pauseShow.size(), pauseSend.size(), syncEvent.size(), master.size(),
            warmShow.size(), warmHide.size(), warmBar.size(), audioCtor.size(), notifyMenu.size(), renDevCtor.size(),
            rawText.size());
        return;
    }

    auto screenVTable = *screenCtor.get_first<uintptr_t*>(2);
    auto eventsVTable = *screenCtor.get_first<uintptr_t*>(8);
    auto show = screenVTable[Screen_Show];
    auto done = screenVTable[Screen_Done];
    auto bytesAre = [](uintptr_t at, std::initializer_list<uint8_t> expected)
        { return std::equal(expected.begin(), expected.end(), reinterpret_cast<const uint8_t*>(at)); };

    // The text call inside LoadingDone is the setter used here; both key handlers test the catch-all button first
    bool handlersOk = true;
    for (auto slot : Events_Slots)
        handlersOk &= bytesAre(eventsVTable[slot], { 0x8B, 0x44, 0x24, 0x04, 0x8B, 0x40, 0x04, 0x56, 0x8B, 0xF1, 0x3B, 0x05 });
    if (!bytesAre(show, { 0x8A, 0x44, 0x24, 0x04, 0x84, 0xC0, 0x56, 0x8B, 0xF1 }) ||
        !bytesAre(done, { 0x53, 0x8A, 0x5C, 0x24, 0x08, 0x84, 0xDB }) || !bytesAre(done + 0x3E, { 0xE8 }) || !handlersOk)
    {
        spdlog::error("CoopLoadingReady: unexpected loading screen slots {:08X} / {:08X} / {:08X} / {:08X}, not installed",
            show, done, eventsVTable[Events_Slots[0]], eventsVTable[Events_Slots[1]]);
        return;
    }

    g_show          = reinterpret_cast<Show_t>(show);
    g_done          = reinterpret_cast<Done_t>(done);
    g_setText       = reinterpret_cast<SetText_t>(injector::GetBranchDestination(done + 0x3E).as_int());
    g_rawText       = reinterpret_cast<RawText_t>(rawText.get_first(0));
    // The localized setter looks its text up with the engine's Localize
    if (!bytesAre(reinterpret_cast<uintptr_t>(g_setText) + 0x5A, { 0xE8 }))
    {
        spdlog::error("CoopLoadingReady: unexpected text setter {:08X}, not installed", reinterpret_cast<uintptr_t>(g_setText));
        return;
    }
    g_localize      = reinterpret_cast<Localize_t>(injector::GetBranchDestination(reinterpret_cast<uintptr_t>(g_setText) + 0x5A).as_int());
    // LoadingDone's line: `mov eax, [element]` before its setter call; the setter finds the element's instance first
    if (!bytesAre(done + 0x13, { 0xA1 }) || !bytesAre(reinterpret_cast<uintptr_t>(g_setText) + 0x14, { 0xE8 }))
    {
        spdlog::error("CoopLoadingReady: unexpected loading line in {:08X} / {:08X}, not installed", done, reinterpret_cast<uintptr_t>(g_setText));
        return;
    }
    g_loadingElement = *reinterpret_cast<const uint32_t**>(done + 0x14);
    g_findElement   = reinterpret_cast<FindElement_t>(injector::GetBranchDestination(reinterpret_cast<uintptr_t>(g_setText) + 0x14).as_int());
    auto stopInput = injector::GetBranchDestination(pauseShow.get_first(0x02)).as_int();
    auto pauseGame = injector::GetBranchDestination(pauseShow.get_first(0x0B)).as_int();
    if (!bytesAre(stopInput, { 0x8B, 0x91, 0xB4, 0x05, 0x00, 0x00 }) || !bytesAre(stopInput + 0x30, { 0x8B, 0x81, 0xB4, 0x05, 0x00, 0x00 }) ||
        !bytesAre(pauseGame + 0x1E, { 0xA1 }) || !bytesAre(pauseGame + 0x2A, { 0xE8 }))
    {
        spdlog::error("CoopLoadingReady: unexpected stop-input or PauseGame wrapper {:08X} / {:08X}, not installed", stopInput, pauseGame);
        return;
    }
    g_stopInputPush = reinterpret_cast<StopInput_t>(stopInput);
    g_stopInputPop  = reinterpret_cast<StopInput_t>(stopInput + 0x30);
    g_masterLevel   = reinterpret_cast<MasterLevel_t>(injector::GetBranchDestination(master.get_first(0x1A)).as_int());
    g_pauseGameName = *reinterpret_cast<const int32_t**>(pauseGame + 0x1F);
    g_findFunction  = reinterpret_cast<FindFunction_t>(injector::GetBranchDestination(pauseGame + 0x2A).as_int());
    g_sendPause     = reinterpret_cast<SendPause_t>(injector::GetBranchDestination(pauseSend.get_first(0x0B)).as_int());
    g_eventsCatcher = *reinterpret_cast<const uint32_t**>(eventsVTable[Events_Slots[0]] + 0x0C);
    g_event[0]      = reinterpret_cast<Event_t>(eventsVTable[Events_Slots[0]]);
    g_event[1]      = reinterpret_cast<Event_t>(eventsVTable[Events_Slots[1]]);

    // The call site, not the handler, since coop_saves hooks the handler's entry
    g_syncEvent     = reinterpret_cast<SyncEvent_t>(injector::GetBranchDestination(syncEvent.get_first(0x2B)).as_int());
    injector::MakeCALL(syncEvent.get_first(0x2B), SyncEvent_Hook, true);
    // Each site is a 6-byte indirect call, replaced by a direct call and a NOP
    injector::MakeCALL(warmShow.get_first(0x13), SavingScreen_Hook, true);
    injector::MakeNOP(warmShow.get_first(0x18), 1, true);
    injector::MakeCALL(warmHide.get_first(0x12), SavingScreen_Hook, true);
    injector::MakeNOP(warmHide.get_first(0x17), 1, true);
    injector::MakeCALL(warmBar.get_first(0x1E), WarmUpBar_Hook, true);
    injector::MakeNOP(warmBar.get_first(0x23), 1, true);
    g_notifyMenu = safetyhook::create_inline(notifyMenu.get_first(0), NotifyMenu_Hook);
    if (!g_notifyMenu)
    {
        spdlog::error("CoopLoadingReady: NotifyMenu hook FAILED, not installed");
        return;
    }

    g_presentSlot = *renDevCtor.get_first<uintptr_t*>(2) + RenDev_Present;

    auto audioVTable = *audioCtor.get_first<uintptr_t*>(0x0B);
    g_audioUpdate = reinterpret_cast<AudioUpdate_t>(audioVTable[Audio_Update]);
    injector::WriteMemory<uintptr_t>(&audioVTable[Audio_Update], reinterpret_cast<uintptr_t>(&AudioUpdate_Hook), true);
    injector::WriteMemory<uintptr_t>(&screenVTable[Screen_Show], reinterpret_cast<uintptr_t>(&Show_Hook), true);
    injector::WriteMemory<uintptr_t>(&screenVTable[Screen_Done], reinterpret_cast<uintptr_t>(&Done_Hook), true);
    injector::WriteMemory<uintptr_t>(&eventsVTable[Events_Slots[0]], reinterpret_cast<uintptr_t>(&Event_Hook<0>), true);
    injector::WriteMemory<uintptr_t>(&eventsVTable[Events_Slots[1]], reinterpret_cast<uintptr_t>(&Event_Hook<1>), true);
    spdlog::info("CoopLoadingReady: installed");
}

// show_hud.cpp, after the page stack drew its pages: solo's held loading page is kept as drawn, for the frame's present
void CoopLoadingReady_DrawPage()
{
    if (g_state == State::Holding && g_solo && g_screen && g_holdRenDev && g_holdDevice)
        PagePicture(g_holdDevice, true);
}

// smaa.cpp's device reset and release: the default-pool picture goes first
void CoopLoadingReady_OnDeviceReset()
{
    ReleasePagePicture();
}
