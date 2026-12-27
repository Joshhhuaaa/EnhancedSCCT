#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "scct_globals.hpp"
#include "sdl_controller.hpp"
#include "menu_cursor.hpp"
#include "button_prompts.hpp"

#include <cmath>

#include <SDL3/SDL.h>
#pragma comment(lib, "SDL3-static.lib")

// Allow controller input while the window is in the background
static Config::Value bBackgroundInput("Controller", "BackgroundInput", false);
static Config::Float fLeftStickDeadzone("Controller", "LeftStickDeadzone", 0.3f);
static Config::Float fRightStickDeadzone("Controller", "RightStickDeadzone", 0.3f);

constexpr bool  bEnableSDLController = true;
constexpr bool  bInvertLookY         = false;
constexpr bool  bInvertMoveY         = true;
constexpr float fTriggerThreshold    = 0.25f;

namespace
{
    constexpr uint32_t  B_Joystick       = 0xB43952A3;   // CRC-32 of "B_Joystick"
    constexpr size_t    PageShownSlot    = 1;

    uintptr_t g_joyButton       = 0;
    uintptr_t g_analogAsPad     = 0;
    uintptr_t g_analogAngle     = 0;
    uintptr_t g_viewportVtable  = 0;   // UWindowsViewport
    uintptr_t g_joyEnumerate    = 0;   // thiscall(joystick mgr, coop flags), RET 4
    uintptr_t g_joyAcquireAll   = 0;   // thiscall(joystick mgr)
    uintptr_t g_directInput     = 0;   // IDirectInput8*
    uintptr_t g_findChild       = 0;   // thiscall(page, id), RET 4
    uintptr_t g_setEnabled      = 0;   // thiscall(child, enabled), RET 4
    uintptr_t g_joystickRefresh = 0;   // thiscall(handler)

    using JoyButtonFn   = void(__thiscall*)(void* viewport, int key, int down, uint8_t* processed, double time);
    // Stick to AnalogUp/Down/Left/Right
    using AnalogAsPadFn = void(__thiscall*)(void* viewport, float y, float x, uint8_t* processed, double time);
    // Stick angle for the menus (UseAnalogAsPad=false)
    using AnalogAngleFn = int(__thiscall*)(void* viewport, float y, float x);
    using DirectAxisFn  = void(__thiscall*)(void* input, int key, float value, float delta);

    constexpr ptrdiff_t Viewport_Client        = 0x18;
    constexpr ptrdiff_t Viewport_Actor         = 0x30;    // UPlayer::Actor, the local player's controller
    constexpr ptrdiff_t Viewport_Input         = 0x5C;
    constexpr size_t    Viewport_ApplyJoystickBindings = 62;   // vtable slot, thiscall(viewport): Joysticks.ini -> input
    constexpr ptrdiff_t Viewport_LastTime      = 0x80;    // double
    constexpr ptrdiff_t Viewport_CurrentTime   = 0x178;   // double
    constexpr ptrdiff_t Viewport_Window        = 0x1F0;   // UWindowsViewport::GetWindow returns [+0x1F0]->+4
    constexpr ptrdiff_t Window_hWnd            = 0x4;
    constexpr ptrdiff_t Client_Engine          = 0x28;
    constexpr ptrdiff_t Client_JoystickMgr     = 0xD4;
    constexpr ptrdiff_t JoyMgr_UseJoystick     = 0x28;
    constexpr ptrdiff_t JoyMgr_Count           = 0x40;    // DirectInput devices found
    constexpr ptrdiff_t Engine_ClientPtr       = 0x44;
    constexpr ptrdiff_t Handler_Page           = 0x38;    // settings handler, from its +8 interface
    constexpr ptrdiff_t Area_Id                = 0x14;
    constexpr ptrdiff_t Joystick_List          = 0x78;    // Lst_joysticks element
    constexpr ptrdiff_t List_ItemsBegin        = 0x6C;
    constexpr ptrdiff_t List_ItemsEnd          = 0x70;
    constexpr ptrdiff_t List_ItemSize          = 0x3C;
    constexpr ptrdiff_t Viewport_BlitFlags     = 0x204;   // bit 0 fullscreen
    constexpr ptrdiff_t Engine_bOnline         = 0xA4;
    constexpr ptrdiff_t Engine_bMultiplayer    = 0xA8;
    constexpr ptrdiff_t Engine_bRecordReplay   = 0xB8;
    constexpr ptrdiff_t Input_RecordingEvent   = 0xEC8;   // raised only inside CauseInputEvent
    constexpr ptrdiff_t Input_UseAnalogAsPad   = 0xEBC;
    constexpr ptrdiff_t Input_RepeatKey        = 0xEA4;   // a pad key held in solo, sent again as IST_Hold from +0xEA8 on
    constexpr ptrdiff_t Input_RepeatTime       = 0xEA8;   // double
    constexpr ptrdiff_t Input_KeyDownTable     = 0xF7C;   // BYTE[255] of the flags below
    constexpr ptrdiff_t Input_Bindings         = 0x2AC;   // FString[255], each key's binding
    constexpr ptrdiff_t FString_Size           = 0x0C;
    constexpr ptrdiff_t Object_StateFrame      = 0x0C;
    constexpr ptrdiff_t StateFrame_StateNode   = 0x1C;
    constexpr ptrdiff_t Object_Name            = 0x20;
    constexpr ptrdiff_t EPC_MapFlags           = 0x47C;   // E3DMapSystem::Show sets bit 1 on the controller it shows the map to
    constexpr uint32_t  EPC_OnMap              = 0x02;
    constexpr size_t    Input_DirectAxis       = 29;      // vtable slot, RET 0xC

    constexpr uint8_t KeyFlag_Down   = 0x01;
    constexpr uint8_t KeyFlag_PadNet = 0x08;   // co-op sends the key over the pad bitmask channel
    constexpr uint8_t KeyFlag_Queued = 0x80;   // co-op press waiting for the network to play it back

    constexpr int IST_Press    = 1;

    constexpr int IK_A         = 0x41;
    constexpr int IK_Z         = 0x5A;
    constexpr int IK_DPadUp    = 0x97;
    constexpr int IK_DPadDown  = 0x98;
    constexpr int IK_DPadLeft  = 0x99;
    constexpr int IK_DPadRight = 0x9A;

    constexpr int IK_AnalogUp  = 0xC4;   // AnalogUp..AnalogRight == 0xC4..0xC7
    constexpr int IK_Joy1      = 0xC8;   // Joy1..Joy16 == 0xC8..0xD7
    constexpr int IK_Joy16     = 0xD7;
    constexpr int IK_JoyX      = 0xE0;   // left stick X  -> aStrafe
    constexpr int IK_JoyY      = 0xE1;   // left stick Y  -> aForward
    constexpr int IK_JoyZ      = 0xE2;   // right stick X -> aTurn
    constexpr int IK_JoyV      = 0xE9;   // right stick Y -> aLookUp

    constexpr int JoyKey(int n) { return IK_Joy1 + (n - 1); }

    SDL_Gamepad* s_pad = nullptr;
    bool         s_canRegister = false;
    int          s_registerTries = 0;
    uint64_t     s_registerNext = 0;
    uint64_t     s_lastPadInput = 0;   // GetTickCount64
    bool         s_padInUse = false;
    bool         s_sdlReady = false;
    bool         s_sdlInitFailed = false;
    uint8_t      s_keyHeld[256] = {};
    uint8_t      s_processed[256] = {};
    bool         s_feedingMapKey = false;   // a keyboard key pressed for the pad, which keeps the pad in use

    using KeyStateFn = SHORT(WINAPI*)(int);
    KeyStateFn s_origGetKeyState = nullptr;

    // Match the stock Xbox/XID button order used by Joystick10 in Joysticks.ini.
    struct BtnMap { SDL_GamepadButton sdl; int key; };
    constexpr BtnMap kButtons[] = {
        { SDL_GAMEPAD_BUTTON_SOUTH,          JoyKey(1)    },
        { SDL_GAMEPAD_BUTTON_EAST,           JoyKey(2)    },
        { SDL_GAMEPAD_BUTTON_WEST,           JoyKey(3)    },
        { SDL_GAMEPAD_BUTTON_NORTH,          JoyKey(4)    },
        { SDL_GAMEPAD_BUTTON_LEFT_SHOULDER,  JoyKey(5)    },
        { SDL_GAMEPAD_BUTTON_RIGHT_SHOULDER, JoyKey(6)    },
        { SDL_GAMEPAD_BUTTON_START,          JoyKey(7)    },
        { SDL_GAMEPAD_BUTTON_BACK,           JoyKey(8)    },
        { SDL_GAMEPAD_BUTTON_LEFT_STICK,     JoyKey(9)    },
        { SDL_GAMEPAD_BUTTON_RIGHT_STICK,    JoyKey(10)   },
        { SDL_GAMEPAD_BUTTON_DPAD_UP,        IK_DPadUp    },
        { SDL_GAMEPAD_BUTTON_DPAD_DOWN,      IK_DPadDown  },
        { SDL_GAMEPAD_BUTTON_DPAD_LEFT,      IK_DPadLeft  },
        { SDL_GAMEPAD_BUTTON_DPAD_RIGHT,     IK_DPadRight },
    };
    constexpr int kTriggerRightJoy = 15;
    constexpr int kTriggerLeftJoy  = 16;

    template <typename T>
    T& At(void* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(static_cast<uint8_t*>(object) + offset);
    }

    HWND s_gameWindow = nullptr;

    void TrackGameWindow(void* vp)
    {
        if (!vp || At<uintptr_t>(vp, 0) != g_viewportVtable)
            return;

        auto window = At<void*>(vp, Viewport_Window);
        if (auto hWnd = window ? At<HWND>(window, Window_hWnd) : nullptr)
            s_gameWindow = GetAncestor(hWnd, GA_ROOT);
    }

    // Only the viewport's window: the log console and property windows belong to this process too.
    bool GameHasFocus()
    {
        if (bBackgroundInput)
            return true;

        HWND foreground = GetForegroundWindow();
        if (s_gameWindow)
            return foreground == s_gameWindow;

        DWORD pid = 0;
        return foreground && GetWindowThreadProcessId(foreground, &pid) && pid == GetCurrentProcessId();
    }

    bool JoystickEnabled(void* vp)
    {
        if (!vp || At<uintptr_t>(vp, 0) != g_viewportVtable)
            return true;

        auto client = At<void*>(vp, Viewport_Client);
        auto mgr = client ? At<void*>(client, Client_JoystickMgr) : nullptr;
        return !mgr || At<int>(mgr, JoyMgr_UseJoystick) != 0;
    }

    bool s_joystickEnabled = true;

    SHORT WINAPI GetKeyState_Hook(int vKey)
    {
        if (static_cast<unsigned>(vKey) < 256 && s_keyHeld[vKey])
            return static_cast<SHORT>(0x8000);
        return s_origGetKeyState ? s_origGetKeyState(vKey) : 0;
    }

    double CurrentTime(void* vp)
    {
        return At<double>(vp, Viewport_CurrentTime);
    }

    void FeedDigital(void* vp, int key, bool down)
    {
        reinterpret_cast<JoyButtonFn>(g_joyButton)(vp, key, down, s_processed, CurrentTime(vp));
    }

    // DirectAxis reaches the co-op session only inside CauseInputEvent, which raises RecordingEvent;
    // called directly, the replay overwrites the value every frame.
    bool IsNetSession(void* vp)
    {
        auto client = At<void*>(vp, Viewport_Client);
        auto engine = client ? At<void*>(client, Client_Engine) : nullptr;
        if (!engine)
            return false;

        return (At<int>(engine, Engine_bMultiplayer) && At<int>(engine, Engine_bOnline)) || At<int>(engine, Engine_bRecordReplay);
    }

    void FeedAxis(void* vp, int key, float value)
    {
        auto input = At<void*>(vp, Viewport_Input);
        if (!input)
            return;

        float delta = static_cast<float>(std::clamp(CurrentTime(vp) - At<double>(vp, Viewport_LastTime), 0.0, 1.0));
        auto directAxis = reinterpret_cast<DirectAxisFn>((*static_cast<void***>(input))[Input_DirectAxis]);

        if (!IsNetSession(vp))
        {
            directAxis(input, key, value, delta);
            return;
        }

        At<int>(input, Input_RecordingEvent) = 1;
        directAxis(input, key, value, delta);
        At<int>(input, Input_RecordingEvent) = 0;
    }

    // The Axis command rescales past its binding's DeadZone, so start there and only our deadzone is left.
    // Not patched in the command itself: co-op replays the axes through it on both machines.
    float PastBindingDeadzone(void* vp, int key, float value)
    {
        constexpr std::wstring_view DeadZone = L"DeadZone=";

        auto input = At<void*>(vp, Viewport_Input);
        auto binding = input ? At<const wchar_t*>(input, Input_Bindings + key * FString_Size) : nullptr;
        if (!binding || value == 0.0f)
            return value;

        while (*binding && _wcsnicmp(binding, DeadZone.data(), DeadZone.size()) != 0)
            ++binding;
        if (!*binding)
            return value;

        const float dz = std::clamp(static_cast<float>(_wtof(binding + DeadZone.size())), 0.0f, 1.0f);
        return std::copysign(dz + (1.0f - dz) * std::abs(value), value);
    }

    // The lockpick reads the stick's diagonals, so while the local player picks, the move keys are the stick: one quadrant
    // per key, as on PC. Once let go it rests short of full in that quadrant, so a press and a release are each a tilt
    // and the pin is not dropped. Co-op replays the stick like a pad's, so both machines see the same quadrant.
    constexpr const wchar_t* kMoveBindings[] = { L"MoveForward", L"MoveBackward", L"StrafeLeft", L"StrafeRight" };
    constexpr float kPickStick[4][2] = { { -1.0f, 1.0f }, { 1.0f, -1.0f }, { -1.0f, -1.0f }, { 1.0f, 1.0f } };   // x, y
    constexpr float kPickRest = 0.6f;

    bool    s_picking   = false;
    int     s_pickKey   = -1;      // the move key pressed last while picking
    uint8_t s_pickHeld  = 0;       // move keys held last frame, one bit each
    bool    s_pickStick = false;   // the move keys drive the stick this frame
    float   s_pickX     = 0.0f;
    float   s_pickY     = 0.0f;
    bool    s_pickFed   = false;   // JoyX/JoyY hold the keys' stick, to be centered when the pick ends

    bool LocalPlayerPicking(void* vp)
    {
        auto actor = At<uintptr_t>(vp, 0) == g_viewportVtable ? At<void*>(vp, Viewport_Actor) : nullptr;
        auto frame = actor ? At<void*>(actor, Object_StateFrame) : nullptr;
        auto node = frame ? At<void*>(frame, StateFrame_StateNode) : nullptr;
        const char* state = node ? scct::NameAnsi(At<int32_t>(node, Object_Name)) : nullptr;
        return state && (_stricmp(state, "s_PickLock") == 0 || _stricmp(state, "s_HandCuffed") == 0);
    }

    uint8_t HeldMoveKeys(void* vp)
    {
        auto input = At<uint8_t*>(vp, Viewport_Input);
        if (!input)
            return 0;

        uint8_t held = 0;
        for (int key = 0; key < 0xFF; ++key)
        {
            if (!(input[Input_KeyDownTable + key] & (KeyFlag_Down | KeyFlag_Queued)))
                continue;

            auto binding = At<const wchar_t*>(input, Input_Bindings + key * FString_Size);
            for (int i = 0; binding && i < 4; ++i)
                if (_wcsicmp(binding, kMoveBindings[i]) == 0)
                    held |= 1 << i;
        }
        return held;
    }

    void UpdatePickStick(void* vp)
    {
        const bool picking = LocalPlayerPicking(vp);
        if (picking != s_picking)
        {
            s_picking  = picking;
            s_pickKey  = -1;
            s_pickHeld = 0;
        }

        s_pickStick = false;
        if (!picking)
            return;

        const uint8_t held = HeldMoveKeys(vp);
        const uint8_t pressed = held & ~s_pickHeld;
        s_pickHeld = held;

        for (int i = 0; i < 4; ++i)
            if (pressed & (1 << i))
                s_pickKey = i;
        if (s_pickKey < 0 || !(held & (1 << s_pickKey)))
            for (int i = 0; i < 4; ++i)
                if (held & (1 << i))
                {
                    s_pickKey = i;
                    break;
                }
        if (s_pickKey < 0)
            return;

        const float length = (held & (1 << s_pickKey)) ? 1.0f : kPickRest;
        s_pickX = kPickStick[s_pickKey][0] * length;
        s_pickY = kPickStick[s_pickKey][1] * length;
        s_pickStick = true;
    }

    // After UpdateInput, so a DirectInput device the game reads itself does not overwrite the keys' stick
    void FeedPickStick(void* vp)
    {
        if (s_pickStick)
        {
            FeedAxis(vp, IK_JoyX, s_pickX);
            FeedAxis(vp, IK_JoyY, s_pickY);
            s_pickFed = true;
        }
        else if (s_pickFed)
        {
            FeedAxis(vp, IK_JoyX, 0.0f);
            FeedAxis(vp, IK_JoyY, 0.0f);
            s_pickFed = false;
        }
    }

    bool LocalPlayerOnMap(void* vp)
    {
        auto actor = At<uintptr_t>(vp, 0) == g_viewportVtable ? At<void*>(vp, Viewport_Actor) : nullptr;
        return actor && (At<uint32_t>(actor, EPC_MapFlags) & EPC_OnMap) != 0;
    }

    bool IsPadKey(int key)
    {
        return (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_Joy16);
    }

    // Prefer a letter binding, arrow keys also move menu focus
    int BoundKey(void* vp, const wchar_t* alias)
    {
        auto input = At<uint8_t*>(vp, Viewport_Input);
        if (!input)
            return 0;

        int found = 0;
        for (int key = 1; key < 0xFF; ++key)
        {
            auto binding = At<const wchar_t*>(input, Input_Bindings + key * FString_Size);
            if (IsPadKey(key) || !binding || _wcsicmp(binding, alias) != 0)
                continue;
            if (key >= IK_A && key <= IK_Z)
                return key;
            if (!found)
                found = key;
        }
        return found;
    }

    struct MapKey
    {
        const wchar_t* alias;
        int            held = 0;        // the key pressed for the pad, 0 when none
    };
    MapKey s_mapPrevious{ L"StrafeRight" };
    MapKey s_mapNext{ L"StrafeLeft" };

    // A pad key held in solo is sent again as a hold after a delay (the menus' auto-repeat, Input +0xEA4 / +0xEA8, armed
    // by JoyButton). On the OPSAT map that would step zones again and play the menu's move sound.
    void ClearRepeat(void* vp, int key)
    {
        auto input = At<uint8_t*>(vp, Viewport_Input);
        if (input && At<int>(input, Input_RepeatKey) == key)
        {
            At<int>(input, Input_RepeatKey) = 0;
            At<double>(input, Input_RepeatTime) = 0.0;
        }
    }

    void FeedMapKey(void* vp, MapKey& mapKey, bool down)
    {
        if (down == (mapKey.held != 0))
            return;

        const int key = down ? BoundKey(vp, mapKey.alias) : mapKey.held;
        if (!key)
            return;

        // Held for the GetKeyState sweep too, which otherwise releases a keyboard key Windows does not see down in the
        // same frame, before the map reads its button
        s_keyHeld[key] = down;
        s_feedingMapKey = true;
        FeedDigital(vp, key, down);
        s_feedingMapKey = false;

        if (down)
            ClearRepeat(vp, key);
        mapKey.held = down ? key : 0;
    }

    void FeedAnalogDirections(void* vp, float y, float x)
    {
        auto input = At<void*>(vp, Viewport_Input);
        if (!input)
            return;

        if (At<int>(input, Input_UseAnalogAsPad))
            reinterpret_cast<AnalogAsPadFn>(g_analogAsPad)(vp, y, x, s_processed, CurrentTime(vp));
        else
            reinterpret_cast<AnalogAngleFn>(g_analogAngle)(vp, y, x);
    }

    // The sweep asks about keys the engine holds, so answer from its table. Queued co-op presses count as held.
    void SyncHeldKeys(void* vp)
    {
        auto input = At<uint8_t*>(vp, Viewport_Input);
        constexpr uint8_t held = KeyFlag_Down | KeyFlag_Queued;

        for (int key : { IK_DPadUp, IK_DPadDown, IK_DPadLeft, IK_DPadRight })
            s_keyHeld[key] = input ? ((input[Input_KeyDownTable + key] & held) != 0) : 0;
        for (int key = IK_AnalogUp; key <= IK_Joy16; ++key)
            s_keyHeld[key] = input ? ((input[Input_KeyDownTable + key] & held) != 0) : 0;
    }

    // In co-op, KeyFlag_PadNet sends a key to a pad bitmask the PC game never plays back.
    void RoutePadKeysAsKeyEvents(void* vp)
    {
        auto input = At<uint8_t*>(vp, Viewport_Input);
        if (!input)
            return;

        for (int key : { IK_DPadUp, IK_DPadDown, IK_DPadLeft, IK_DPadRight })
            input[Input_KeyDownTable + key] &= ~KeyFlag_PadNet;
        for (int key = IK_AnalogUp; key <= IK_Joy16; ++key)
            input[Input_KeyDownTable + key] &= ~KeyFlag_PadNet;
    }

    void ReleaseAllKeys(void* vp)
    {
        for (const auto& b : kButtons)
            FeedDigital(vp, b.key, false);
        FeedDigital(vp, JoyKey(kTriggerRightJoy), false);
        FeedDigital(vp, JoyKey(kTriggerLeftJoy),  false);
        FeedMapKey(vp, s_mapPrevious, false);
        FeedMapKey(vp, s_mapNext, false);
        FeedAnalogDirections(vp, 0.0f, 0.0f);
        SyncHeldKeys(vp);
    }

    // Apply a radial deadzone with a linear ramp to full deflection
    // Clamp before re-projecting so a full diagonal stays full
    void ApplyStick(float& x, float& y, float dz)
    {
        float mag = std::sqrt(x * x + y * y);
        if (mag <= dz || mag <= 0.0f || dz >= 1.0f)
        {
            x = y = 0.0f;
            return;
        }

        if (mag > 1.0f)
            mag = 1.0f;

        float scale = (mag - dz) / (1.0f - dz) / mag;
        x *= scale;
        y *= scale;
    }

    SafetyHookMid g_useJoystickTest{};

    void UseJoystickTest_Hook(SafetyHookContext& ctx)
    {
        if (s_pad)
            ctx.eax = 0;
    }

    void OpenFirstGamepad()
    {
        if (s_pad)
            return;

        int count = 0;
        SDL_JoystickID* ids = SDL_GetGamepads(&count);
        if (!ids)
            return;

        for (int i = 0; i < count && !s_pad; ++i)
        {
            s_pad = SDL_OpenGamepad(ids[i]);
            if (s_pad)
            {
                const char* name = SDL_GetGamepadName(s_pad);
                bool rumble = SDL_GetBooleanProperty(SDL_GetGamepadProperties(s_pad),
                                                     SDL_PROP_GAMEPAD_CAP_RUMBLE_BOOLEAN, false);
                spdlog::info("SDLController: opened {} (rumble={})", name ? name : "unknown", rumble);
                s_registerTries = 0;
                s_registerNext = 0;
            }
            else
            {
                spdlog::error("SDLController: SDL_OpenGamepad({}) failed: {}", i, SDL_GetError());
            }
        }

        SDL_free(ids);
    }

    void DrainEvents(void* vp)
    {
        SDL_Event ev;
        while (SDL_PollEvent(&ev))
        {
            if (ev.type == SDL_EVENT_GAMEPAD_REMOVED && s_pad &&
                ev.gdevice.which == SDL_GetGamepadID(s_pad))
            {
                ReleaseAllKeys(vp);
                SDL_CloseGamepad(s_pad);
                s_pad = nullptr;
                spdlog::info("SDLController: gamepad removed");
            }
            else if (ev.type == SDL_EVENT_GAMEPAD_ADDED && !s_pad)
            {
                OpenFirstGamepad();
            }
        }
    }

    bool EnsureSdlInit()
    {
        if (s_sdlReady)
            return true;
        if (s_sdlInitFailed)
            return false;

        SDL_SetHint(SDL_HINT_JOYSTICK_THREAD, "1");
        SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");

        // The game already uses DirectInput, and RawInput/XInput can claim Xbox pads before WGI.
        // Prefer WGI for SDL and leave HIDAPI enabled so PlayStation controllers still work.
        SDL_SetHint(SDL_HINT_JOYSTICK_WGI,         "1");
        SDL_SetHint(SDL_HINT_JOYSTICK_RAWINPUT,    "0");
        SDL_SetHint(SDL_HINT_XINPUT_ENABLED,       "0");
        SDL_SetHint(SDL_HINT_JOYSTICK_DIRECTINPUT, "0");

        if (!SDL_Init(SDL_INIT_GAMEPAD))
        {
            spdlog::error("SDLController: SDL_Init failed: {}", SDL_GetError());
            s_sdlInitFailed = true;
            return false;
        }

        s_sdlReady = true;

        int joysticks = 0;
        int gamepads = 0;
        if (SDL_JoystickID* js = SDL_GetJoysticks(&joysticks)) SDL_free(js);
        if (SDL_JoystickID* gp = SDL_GetGamepads(&gamepads))   SDL_free(gp);
        spdlog::info("SDLController: init on the game thread: joysticks={} gamepads={}", joysticks, gamepads);

        OpenFirstGamepad();
        return true;
    }

    void PollAndFeed(void* vp)
    {
        float lx = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_LEFTX)  / 32767.0f;
        float ly = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_LEFTY)  / 32767.0f;
        float rx = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_RIGHTX) / 32767.0f;
        float ry = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_RIGHTY) / 32767.0f;

        ApplyStick(lx, ly, fLeftStickDeadzone);
        ApplyStick(rx, ry, fRightStickDeadzone);

        // SDL Y axes are up-negative, while the engine expects JoyY to be positive up
        if (bInvertMoveY) ly = -ly;
        if (bInvertLookY) ry = -ry;

        // Moving the stick takes the lockpick back from the keys
        float sx = PastBindingDeadzone(vp, IK_JoyX, lx), sy = PastBindingDeadzone(vp, IK_JoyY, ly);
        if (s_pickStick && (lx != 0.0f || ly != 0.0f))
            s_pickKey = -1, s_pickStick = false;
        else if (s_pickStick)
            sx = s_pickX, sy = s_pickY;
        s_pickFed = false;

        FeedAxis(vp, IK_JoyX, sx);
        FeedAxis(vp, IK_JoyY, sy);
        FeedAxis(vp, IK_JoyZ, PastBindingDeadzone(vp, IK_JoyZ, rx));
        FeedAxis(vp, IK_JoyV, PastBindingDeadzone(vp, IK_JoyV, ry));

        const bool onMap = LocalPlayerOnMap(vp);
        const bool onCamera = ButtonPrompts_OnStickyCamera();

        // OPSAT Map: no menu directions from the stick (the menu has nothing to move to, and thuds)
        FeedAnalogDirections(vp, onMap ? 0.0f : ly, onMap ? 0.0f : lx);

        for (const auto& b : kButtons)
        {
            bool down = SDL_GetGamepadButton(s_pad, b.sdl);

            // PlayStation pads: BACK is Share/Create; the touchpad click counts as Back too
            if (b.sdl == SDL_GAMEPAD_BUTTON_BACK)
                down = down || SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_TOUCHPAD);

            // OPSAT Map: A is Scope's Joy3 (hide / show), X does nothing, and the D-pad neither switches vision nor
            // moves the menu, as on Xbox
            if (onMap && (b.sdl == SDL_GAMEPAD_BUTTON_SOUTH || (b.key >= IK_DPadUp && b.key <= IK_DPadRight)))
                down = false;
            else if (onMap && b.sdl == SDL_GAMEPAD_BUTTON_WEST)
                down = SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_SOUTH);
            else if (onCamera && (b.sdl == SDL_GAMEPAD_BUTTON_NORTH || b.sdl == SDL_GAMEPAD_BUTTON_WEST))
                down = false;

            FeedDigital(vp, b.key, down);
        }

        float lt = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_LEFT_TRIGGER)  / 32767.0f;
        float rt = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_RIGHT_TRIGGER) / 32767.0f;
        const bool ltDown = lt >= fTriggerThreshold;
        const bool rtDown = rt >= fTriggerThreshold;

        // OPSAT Map: LT / RT hold the zone keys (back / forward), and the right stick holds AltFire's Joy16
        // (bRightButtonDown) while it turns; a trigger nudges the stick, so that gate is never repeated
        // Sticky camera: Y releases the gas and X makes the noise, as on Xbox, through Fire's Joy15 and AltFire's Joy16
        const bool fire    = onCamera ? SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_NORTH) : rtDown && !onMap;
        const bool altFire = onCamera ? SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_WEST) : ltDown;
        FeedDigital(vp, JoyKey(kTriggerRightJoy), fire);
        FeedDigital(vp, JoyKey(kTriggerLeftJoy),  onMap ? (rx != 0.0f || ry != 0.0f) : altFire);
        if (onMap)
            ClearRepeat(vp, JoyKey(kTriggerLeftJoy));
        // Sticky camera: LT / RT are the previous / next camera, which the camera reads the other way round from the map
        FeedMapKey(vp, s_mapPrevious, (onMap && ltDown) || (onCamera && rtDown));
        FeedMapKey(vp, s_mapNext, (onMap && rtDown) || (onCamera && ltDown));

        bool used = lx != 0.0f || ly != 0.0f || rx != 0.0f || ry != 0.0f || rt >= fTriggerThreshold || lt >= fTriggerThreshold;
        for (const auto& b : kButtons)
            used = used || SDL_GetGamepadButton(s_pad, b.sdl);
        if (used)
        {
            s_lastPadInput = GetTickCount64();
            s_padInUse = true;
        }

        SyncHeldKeys(vp);
    }

    // DirectInput devices are listed once, when the window opens. A pad plugged in later is listed by
    // rerunning that enumeration, with the window's cooperative level, while the list is empty.
    void RegisterPadWithGame(void* vp)
    {
        constexpr int      Tries  = 10;     // DirectInput can see the pad a little after SDL does
        constexpr uint64_t PeriodMs = 1000;

        if (!s_canRegister || !s_pad || s_registerTries >= Tries || At<uintptr_t>(vp, 0) != g_viewportVtable)
            return;

        auto client = At<void*>(vp, Viewport_Client);
        auto mgr = client ? At<void*>(client, Client_JoystickMgr) : nullptr;
        if (!mgr || At<int>(mgr, JoyMgr_Count) > 0 || !*reinterpret_cast<void**>(g_directInput))
            return;

        const uint64_t now = GetTickCount64();
        if (now < s_registerNext)
            return;
        s_registerNext = now + PeriodMs;
        ++s_registerTries;

        const int flags = (At<uint8_t>(vp, Viewport_BlitFlags) & 1) ? 5 : 6;   // DISCL_FOREGROUND | EXCLUSIVE or NONEXCLUSIVE
        reinterpret_cast<void(__thiscall*)(void*, int)>(g_joyEnumerate)(mgr, flags);
        reinterpret_cast<void(__thiscall*)(void*)>(g_joyAcquireAll)(mgr);

        const int count = At<int>(mgr, JoyMgr_Count);
        if (count > 0)
        {
            s_registerTries = Tries;
            spdlog::info("SDLController: the game now lists {} joystick(s); CONTROLS > JOYSTICK opens from the next time the page is shown", count);

            (*reinterpret_cast<void(__thiscall***)(void*)>(vp))[Viewport_ApplyJoystickBindings](vp);
            spdlog::info("SDLController: the joystick's bindings applied");
        }
        else if (s_registerTries == Tries)
            spdlog::warn("SDLController: DirectInput still lists no joystick after {} tries; the Joystick tab stays grayed", Tries);
    }

    // The Controls page enables JOYSTICK only on first load; redone on each show so a later pad counts.
    using PageShown_t = uint32_t(__thiscall*)(void* self, uint8_t* page);
    PageShown_t g_controlsShown = nullptr;

    uint32_t __fastcall ControlsShown_Hook(uint8_t* self, void*, uint8_t* page)
    {
        const uint32_t result = g_controlsShown(self, page);

        auto handler = self - 8;
        auto ownPage = At<uint8_t*>(handler, Handler_Page);
        auto engine = scct::GEngine;
        auto client = engine ? At<void*>(engine, Engine_ClientPtr) : nullptr;
        auto mgr = client ? At<void*>(client, Client_JoystickMgr) : nullptr;
        if (page && ownPage && At<uint32_t>(page, Area_Id) == At<uint32_t>(ownPage, Area_Id) && mgr)
        {
            if (auto button = reinterpret_cast<void*(__thiscall*)(void*, uint32_t)>(g_findChild)(ownPage, B_Joystick))
                reinterpret_cast<void(__thiscall*)(void*, bool)>(g_setEnabled)(button, At<int>(mgr, JoyMgr_Count) > 0);
        }
        return result;
    }

    int ListedJoysticks()
    {
        auto engine = scct::GEngine;
        auto client = engine ? At<void*>(engine, Engine_ClientPtr) : nullptr;
        auto mgr = client ? At<void*>(client, Client_JoystickMgr) : nullptr;
        return mgr ? At<int>(mgr, JoyMgr_Count) : -1;
    }

    // The Joystick page fills its list in Refresh on entering settings; redone on show if a pad was listed since.
    PageShown_t g_joystickShown = nullptr;

    uint32_t __fastcall JoystickShown_Hook(uint8_t* self, void*, uint8_t* page)
    {
        const uint32_t result = g_joystickShown(self, page);

        auto handler = self - 8;
        auto ownPage = At<uint8_t*>(handler, Handler_Page);
        auto list = At<uint8_t*>(handler, Joystick_List);
        const int listed = ListedJoysticks();
        if (page && ownPage && list && listed >= 0 && At<uint32_t>(page, Area_Id) == At<uint32_t>(ownPage, Area_Id))
        {
            auto begin = At<uint8_t*>(list, List_ItemsBegin);
            auto end = At<uint8_t*>(list, List_ItemsEnd);
            const int shown = begin ? static_cast<int>((end - begin) / List_ItemSize) : 0;
            if (shown != listed)
            {
                reinterpret_cast<void(__thiscall*)(void*)>(g_joystickRefresh)(handler);
                spdlog::info("SDLController: Joystick page listed {} joystick(s), now {}", shown, listed);
            }
        }
        return result;
    }

    // Every local key, mouse button and wheel event, the pad's own presses included, comes through here
    SafetyHookInline g_causeInputEvent{};

    int __fastcall CauseInputEvent_Hook(void* self, void* edx, int key, int action, float delta)
    {
        const bool padKey = (key >= IK_DPadUp && key <= IK_DPadRight) || (key >= IK_AnalogUp && key <= IK_Joy16);
        // Set before the game acts on the press, which may be the press that opens a menu
        if (action == IST_Press && padKey)
            s_padInUse = true;
        else if (action == IST_Press && !s_feedingMapKey)
            s_padInUse = false;

        return g_causeInputEvent.thiscall<int>(self, key, action, delta);
    }

    SafetyHookInline g_updateInput{};
    bool s_active = true;

    void __fastcall UpdateInput_Hook(void* self, void* edx, int reset)
    {
        UpdatePickStick(self);

        bool padFed = false;
        if (EnsureSdlInit())
        {
            SDL_UpdateGamepads();
            DrainEvents(self);
            RegisterPadWithGame(self);

            TrackGameWindow(self);
            if (s_pad)
                RoutePadKeysAsKeyEvents(self);

            s_joystickEnabled = JoystickEnabled(self);
            bool active = s_joystickEnabled && GameHasFocus();
            if (s_pad && active)
            {
                PollAndFeed(self);
                padFed = true;
            }
            else if (s_pad && s_active)
                ReleaseAllKeys(self);
            s_active = active;
        }

        MenuCursor_Update(SDLController_InUse() ? s_lastPadInput : 0);   // a key or click hands back to the mouse
        ButtonPrompts_Update(At<uintptr_t>(self, 0) == g_viewportVtable ? At<void*>(self, Viewport_Actor) : nullptr);

        // Feed before the original so its trailing GetKeyState sweep sees our held keys
        g_updateInput.fastcall<void>(self, edx, reset);

        if (!padFed)
            FeedPickStick(self);
    }
}

FEATURE(PreInit, SDLController)
{
    if (!bEnableSDLController)
        return;

    auto updateInput     = hook::pattern("55 8B EC 83 E4 F8 81 EC 44 02 00 00 A1 ? ? ? ? 53 56 8B F1 89 84 24 48 02 00 00");
    auto useJoystickTest = hook::pattern("85 C0 0F 84 ? ? ? ? E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? DD 05 ? ? ? ? 83 EC 18 DD 5C 24 10 DD 05 ? ? ? ? DD 5C 24 08 DD 86 78 01 00 00");
    auto joyButton       = hook::pattern("55 56 57 8B F9 8B 47 18 8B 40 28 8B 88 A8 00 00 00 85 C9 74 0A 8B 88 A4 00 00 00 85 C9 75 0E 8B 88 B8 00 00 00 85 C9 75 04 33 ED EB 05 BD 01 00 00 00 8B 74 24 10");
    auto analogAsPad     = hook::pattern("53 55 56 57 8B F9 8B 47 18 8B 40 28");
    auto analogAngle     = hook::pattern("D9 44 24 04 56 D9 E1 8B F1 8B 4E 5C");
    auto getWindow       = hook::pattern("8B 81 F0 01 00 00 8B 40 04 C3");
    auto viewportCtor    = hook::pattern("C7 06 ? ? ? ? C7 46 28 ? ? ? ? C7 46 2C ? ? ? ? 89 9E F4 01 00 00 88 9E 84 02 00 00");

    for (auto [what, pattern] : { std::pair{ "UpdateInput", &updateInput }, std::pair{ "UseJoystickTest", &useJoystickTest },
                                  std::pair{ "JoyButton", &joyButton }, std::pair{ "AnalogAsPad", &analogAsPad },
                                  std::pair{ "AnalogAngle", &analogAngle }, std::pair{ "GetWindow", &getWindow },
                                  std::pair{ "viewport constructor", &viewportCtor } })
    {
        if (pattern->size() != 1)
        {
            spdlog::error("SDLController: {} not found, controller input not installed", what);
            return;
        }
    }

    g_joyButton      = reinterpret_cast<uintptr_t>(joyButton.get_first(0));
    g_analogAsPad    = reinterpret_cast<uintptr_t>(analogAsPad.get_first(0));
    g_analogAngle    = reinterpret_cast<uintptr_t>(analogAngle.get_first(0));
    g_viewportVtable = *viewportCtor.get_first<uintptr_t>(2);

    auto useJoystickTestAt = reinterpret_cast<uintptr_t>(useJoystickTest.get_first(0));
    g_useJoystickTest = safetyhook::create_mid(reinterpret_cast<void*>(useJoystickTestAt), UseJoystickTest_Hook);
    if (!g_useJoystickTest)
    {
        spdlog::error("SDLController: UseJoystick test at {:08X} not hooked, controller input not installed", useJoystickTestAt);
        return;
    }

    auto exe = GetModuleHandleW(nullptr);
    s_origGetKeyState = reinterpret_cast<KeyStateFn>(Memory::ReadIAT(exe, "USER32.dll", "GetKeyState"));
    if (!s_origGetKeyState || !Memory::WriteIAT(exe, "USER32.dll", "GetKeyState", &GetKeyState_Hook))
    {
        spdlog::error("SDLController: GetKeyState import not hooked, controller input not installed");
        return;
    }

    auto controlsIface = hook::pattern("C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? C7 46 44 ? ? ? ? E8 ? ? ? ? 8B 46 70 8D 7E 6C 50 33 DB");
    auto findChild     = hook::pattern("8B 41 08 8B 49 0C 3B C1 56 74 13 8B 54 24 08 90 8B 30 39 56 04");
    auto setEnabled    = hook::pattern("8A 51 4C 8A 44 24 04 53 8A DA D0 EB");
    auto controlsShown = controlsIface.size() == 1 ? *controlsIface.get_first<uintptr_t*>(3) + PageShownSlot : nullptr;
    if (controlsShown && scct::IsExeCode(*controlsShown) && findChild.size() == 1 && setEnabled.size() == 1)
    {
        g_findChild  = reinterpret_cast<uintptr_t>(findChild.get_first(0));
        g_setEnabled = reinterpret_cast<uintptr_t>(setEnabled.get_first(0));
        g_controlsShown = reinterpret_cast<PageShown_t>(*controlsShown);
        injector::WriteMemory<uintptr_t>(controlsShown, reinterpret_cast<uintptr_t>(&ControlsShown_Hook), true);
    }
    else
        spdlog::error("SDLController: Controls page slot not as expected, its JOYSTICK button keeps its startup state");

    auto joystickIface   = hook::pattern("C7 46 08 ? ? ? ? C7 46 10 ? ? ? ? C7 46 44 ? ? ? ? 74 23 E8 ? ? ? ? 88 5E 3C 89 5E 74 89 5E 78");
    auto joystickRefresh = hook::pattern("83 EC 0C 55 56 8B F1 8B 46 14 8B 48 04");
    auto joystickShown   = joystickIface.size() == 1 ? *joystickIface.get_first<uintptr_t*>(3) + PageShownSlot : nullptr;
    if (joystickShown && scct::IsExeCode(*joystickShown) && joystickRefresh.size() == 1)
    {
        g_joystickRefresh = reinterpret_cast<uintptr_t>(joystickRefresh.get_first(0));
        g_joystickShown = reinterpret_cast<PageShown_t>(*joystickShown);
        injector::WriteMemory<uintptr_t>(joystickShown, reinterpret_cast<uintptr_t>(&JoystickShown_Hook), true);
    }
    else
        spdlog::error("SDLController: Joystick page slot not as expected, a pad plugged in later shows once the settings are reopened");

    auto joyEnumerate  = hook::pattern("A1 ? ? ? ? 53 55 56 57 6A 01 8B F1");
    auto joyAcquireAll = hook::pattern("53 56 8B F1 8B 46 40 33 DB 85 C0 7E 2C 57 33 FF 8B 46 3C C7 84 38 98 00 00 00 01 00 00 00");
    s_canRegister = joyEnumerate.size() == 1 && joyAcquireAll.size() == 1;
    if (s_canRegister)
    {
        g_joyEnumerate  = reinterpret_cast<uintptr_t>(joyEnumerate.get_first(0));
        g_joyAcquireAll = reinterpret_cast<uintptr_t>(joyAcquireAll.get_first(0));
        g_directInput   = *joyEnumerate.get_first<uintptr_t>(1);
    }
    else
        spdlog::error("SDLController: joystick enumeration not found, a pad plugged in later is not listed in the controls menu");

    auto causeInputEvent = hook::pattern("56 8B F1 8B 46 18 8B 48 28 8B 81 A8 00 00 00 85 C0 74 0A");
    if (causeInputEvent.size() == 1)
        g_causeInputEvent = safetyhook::create_inline(causeInputEvent.get_first(0), reinterpret_cast<void*>(CauseInputEvent_Hook));
    if (!g_causeInputEvent)
        spdlog::error("SDLController: CauseInputEvent not hooked, the pad stays in use once pressed");

    auto updateInputAt = reinterpret_cast<uintptr_t>(updateInput.get_first(0));
    g_updateInput = safetyhook::create_inline(reinterpret_cast<void*>(updateInputAt), reinterpret_cast<void*>(UpdateInput_Hook));
    spdlog::info("SDLController: UpdateInput hook at {:08X} {}", updateInputAt, g_updateInput ? "installed" : "FAILED");
}

int SDLController_BoundKey(void* viewport, const wchar_t* alias)
{
    return viewport ? BoundKey(viewport, alias) : 0;
}

bool SDLController_InUse()
{
    return s_pad && s_joystickEnabled && s_padInUse;
}

bool SDLController_LeftStick(float& x, float& y)
{
    if (!s_pad)
        return false;

    x = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_LEFTX) / 32767.0f;
    y = SDL_GetGamepadAxis(s_pad, SDL_GAMEPAD_AXIS_LEFTY) / 32767.0f;
    return true;
}

bool SDLController_SkipButtonDown(void* viewport)
{
    TrackGameWindow(viewport);

    // The video loop can run before UpdateInput ever has, so initialize SDL here if needed
    if (!bEnableSDLController || !JoystickEnabled(viewport) || !GameHasFocus() || !EnsureSdlInit())
        return false;

    static Uint64 lastPump = 0;
    Uint64 now = SDL_GetTicks();
    if (now - lastPump >= 8)
    {
        lastPump = now;
        SDL_UpdateGamepads();

        if (!s_pad)
            OpenFirstGamepad();
    }

    if (!s_pad)
        return false;

    return SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_SOUTH) ||
           SDL_GetGamepadButton(s_pad, SDL_GAMEPAD_BUTTON_START);
}

void SDLController_Rumble(float lowFreq, float highFreq)
{
    if (!s_pad)
        return;

    if (!SDLController_InUse() || !GameHasFocus())
        lowFreq = highFreq = 0.0f;

    constexpr Uint32 kDurationMs = 250;
    constexpr Uint64 kReissueMs  = 150;

    auto low  = static_cast<Uint16>(std::clamp(lowFreq,  0.0f, 1.0f) * 65535.0f);
    auto high = static_cast<Uint16>(std::clamp(highFreq, 0.0f, 1.0f) * 65535.0f);

    static Uint16 lastLow = 0;
    static Uint16 lastHigh = 0;
    static Uint64 nextReissue = 0;

    bool changed = (low != lastLow || high != lastHigh);
    Uint64 now = SDL_GetTicks();

    if (!changed && (!low && !high))
        return;
    if (!changed && now < nextReissue)
        return;

    SDL_RumbleGamepad(s_pad, low, high, kDurationMs);

    lastLow = low;
    lastHigh = high;
    nextReissue = now + kReissueMs;
}
