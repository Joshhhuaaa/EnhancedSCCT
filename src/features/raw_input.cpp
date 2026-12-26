#include "stdafx.h"
#include "config.hpp"
#include "feature.hpp"
#include "scct_globals.hpp"

#include <atomic>
#include <hidusage.h>

static constexpr bool bRawInput = true;

static Config::Float fLookSensitivity("Input", "LookSensitivity", 1.0f);

namespace
{
    constexpr size_t    UpdateInputSlot     = 43;   // UWindowsViewport
    constexpr size_t    CauseInputEventSlot = 30;

    constexpr ptrdiff_t Viewport_Window      = 0x1F0;   // WWindow*
    constexpr ptrdiff_t Viewport_BlitFlags   = 0x204;
    constexpr ptrdiff_t Viewport_UseDIMouse  = 0x214;
    constexpr ptrdiff_t Viewport_SavedCursor = 0x218;   // POINT, X = -1 when not captured
    constexpr ptrdiff_t Window_hWnd          = 0x4;
    constexpr uint32_t  BLIT_Fullscreen      = 0x1;

    constexpr int IK_MouseX         = 0xE4;
    constexpr int IK_MouseY         = 0xE5;
    constexpr int IK_MouseW         = 0xE7;
    constexpr int IK_MouseWheelUp   = 0xEC;
    constexpr int IK_MouseWheelDown = 0xED;

    constexpr int IST_Press   = 1;
    constexpr int IST_Release = 3;
    constexpr int IST_Axis    = 4;

    // The IK codes are the window proc's own, which are also the buttons' VKs
    constexpr struct { USHORT Down, Up; int Key; } MouseButtons[] =
    {
        { RI_MOUSE_LEFT_BUTTON_DOWN,   RI_MOUSE_LEFT_BUTTON_UP,   VK_LBUTTON  },
        { RI_MOUSE_RIGHT_BUTTON_DOWN,  RI_MOUSE_RIGHT_BUTTON_UP,  VK_RBUTTON  },
        { RI_MOUSE_MIDDLE_BUTTON_DOWN, RI_MOUSE_MIDDLE_BUTTON_UP, VK_MBUTTON  },
        { RI_MOUSE_BUTTON_4_DOWN,      RI_MOUSE_BUTTON_4_UP,      VK_XBUTTON1 },
        { RI_MOUSE_BUTTON_5_DOWN,      RI_MOUSE_BUTTON_5_UP,      VK_XBUTTON2 },
    };

    using UpdateInputFn     = void(__thiscall*)(void* viewport, int reset);
    using CauseInputEventFn = int(__thiscall*)(void* viewport, int key, int action, float delta);

    UpdateInputFn UpdateInput = nullptr;

    WNDPROC gameWndProc = nullptr;
    HWND    hGameWindow = nullptr;
    void*   gViewport   = nullptr;

    std::atomic<HWND>    hInputWindow = nullptr;
    std::atomic<bool>    bLegacyOff   = false;
    std::atomic<int32_t> deltaX       = 0;
    std::atomic<int32_t> deltaY       = 0;

    constexpr UINT WM_REREGISTER = WM_APP + 1;

    // Buttons and the wheel arrive on the input thread, CauseInputEvent has to run on the game thread
    struct PendingEvent { int Key; int Action; float Delta; bool bButton; };
    std::mutex                pendingLock;
    std::vector<PendingEvent> pendingEvents;

    template <typename T>
    T& At(void* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(static_cast<uint8_t*>(object) + offset);
    }

    void CauseInputEvent(void* viewport, int key, int action, float delta)
    {
        (*reinterpret_cast<CauseInputEventFn**>(viewport))[CauseInputEventSlot](viewport, key, action, delta);
    }

    // Keep side-button VK state in sync because legacy mouse messages are disabled
    void SetButtonState(int vk, bool bDown)
    {
        BYTE keys[256];
        if (GetKeyboardState(keys))
        {
            keys[vk] = bDown ? 0x80 : 0;
            SetKeyboardState(keys);
        }
    }

    // Runs on the input thread, which owns the target window
    void RegisterRawInput(HWND hWnd, bool bNoLegacy)
    {
        RAWINPUTDEVICE rid{};
        rid.usUsagePage = HID_USAGE_PAGE_GENERIC;
        rid.usUsage     = HID_USAGE_GENERIC_MOUSE;
        rid.dwFlags     = RIDEV_INPUTSINK | (bNoLegacy ? RIDEV_NOLEGACY : 0);
        rid.hwndTarget  = hWnd;

        if (!RegisterRawInputDevices(&rid, 1, sizeof(rid)))
            spdlog::error("RawInput: RegisterRawInputDevices failed, GetLastError {}", GetLastError());
    }

    void RequestRegister()
    {
        if (HWND hWnd = hInputWindow)
            PostMessageW(hWnd, WM_REREGISTER, 0, 0);
    }

    void SetRawMode(bool bRaw)
    {
        bLegacyOff = bRaw;
        deltaX = deltaY = 0;
        RequestRegister();
        spdlog::info("RawInput: {}", bRaw ? "raw mouse on, legacy messages off" : "raw mouse off, the game's own mouse path");
    }

    void Queue(int key, int action, float delta, bool bButton)
    {
        std::lock_guard<std::mutex> lock(pendingLock);
        pendingEvents.push_back({ key, action, delta, bButton });
    }

    LRESULT CALLBACK RawInputSinkProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam)
    {
        // RIM_INPUTSINK is input that went to another window, before the next frame turns raw mode off
        if (msg == WM_INPUT && GET_RAWINPUT_CODE_WPARAM(wParam) == RIM_INPUT && bLegacyOff)
        {
            RAWINPUT raw{};
            UINT size = sizeof(raw);

            if (GetRawInputData(reinterpret_cast<HRAWINPUT>(lParam), RID_INPUT, &raw, &size, sizeof(RAWINPUTHEADER)) != UINT(-1) &&
                raw.header.dwType == RIM_TYPEMOUSE)
            {
                if (!(raw.data.mouse.usFlags & MOUSE_MOVE_ABSOLUTE))
                {
                    deltaX += raw.data.mouse.lLastX;
                    deltaY += raw.data.mouse.lLastY;
                }

                auto flags = raw.data.mouse.usButtonFlags;

                for (auto& button : MouseButtons)
                {
                    if (flags & (button.Down | button.Up))
                        Queue(button.Key, (flags & button.Down) ? IST_Press : IST_Release, 1.0f, true);
                }

                auto wheel = static_cast<SHORT>(raw.data.mouse.usButtonData);
                if ((flags & RI_MOUSE_WHEEL) && wheel)
                {
                    int key = wheel > 0 ? IK_MouseWheelUp : IK_MouseWheelDown;
                    Queue(IK_MouseW, IST_Axis, static_cast<float>(wheel), false);
                    Queue(key, IST_Press, 1.0f, false);
                    Queue(key, IST_Release, 1.0f, false);
                }
            }
        }
        else if (msg == WM_REREGISTER)
        {
            RegisterRawInput(hWnd, bLegacyOff);
        }
        return DefWindowProcW(hWnd, msg, wParam, lParam);
    }

    // Every mouse report is its own WM_INPUT; at 8000 Hz dispatching them on the game thread costs frames
    DWORD WINAPI RawInputThread(LPVOID)
    {
        WNDCLASSEXW wc{ sizeof(wc) };
        wc.lpfnWndProc   = &RawInputSinkProc;
        wc.hInstance     = GetModuleHandleW(nullptr);
        wc.lpszClassName = L"EnhancedSCCTRawInput";
        HWND hWnd = RegisterClassExW(&wc)
            ? CreateWindowExW(0, wc.lpszClassName, nullptr, 0, 0, 0, 0, 0, HWND_MESSAGE, nullptr, wc.hInstance, nullptr)
            : nullptr;
        if (!hWnd)
        {
            spdlog::error("RawInput: input window creation failed, GetLastError {}", GetLastError());
            return 0;
        }

        hInputWindow = hWnd;
        RegisterRawInput(hWnd, bLegacyOff);
        spdlog::info("RawInput: input thread running");

        MSG m;
        while (GetMessageW(&m, nullptr, 0, 0) > 0)
            DispatchMessageW(&m);
        return 0;
    }

    LRESULT CALLBACK RawInputWndProc(HWND hWnd, UINT msg, WPARAM wParam, LPARAM lParam)
    {
        // A system menu runs its own modal loop, so UpdateInput cannot hand the mouse back to it
        if (msg == WM_ENTERMENULOOP && bLegacyOff)
        {
            SetRawMode(false);
        }
        else if (msg == WM_DESTROY && hWnd == hGameWindow)
        {
            bLegacyOff  = false;
            hGameWindow = nullptr;
            gViewport   = nullptr;
        }

        return CallWindowProcW(gameWndProc, hWnd, msg, wParam, lParam);
    }

    void Attach(HWND hWnd)
    {
        hGameWindow = hWnd;
        gameWndProc = reinterpret_cast<WNDPROC>(SetWindowLongPtrW(hWnd, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(RawInputWndProc)));

        bLegacyOff = false;
        static bool bThreadStarted = false;
        if (!std::exchange(bThreadStarted, true))
        {
            HANDLE thread = CreateThread(nullptr, 0, RawInputThread, nullptr, 0, nullptr);
            if (thread)
                CloseHandle(thread);
            else
                spdlog::error("RawInput: input thread failed to start, GetLastError {}", GetLastError());
        }
        else
        {
            RequestRegister();
        }
        spdlog::info("RawInput: attached to hwnd {:#x}", reinterpret_cast<uintptr_t>(hWnd));
    }

    void __fastcall UpdateInput_Hook(void* self, void* edx, int reset)
    {
        auto window = At<uint8_t*>(self, Viewport_Window);
        auto hWnd   = window ? *reinterpret_cast<HWND*>(window + Window_hWnd) : nullptr;

        if (scct::GIsEditor || !hWnd)
            return UpdateInput(self, reset);

        // With UseDIMouse the window proc ignores the mouse and DirectInput reads it every frame, so
        // raw input would duplicate movement
        if (At<int32_t>(self, Viewport_UseDIMouse))
        {
            static bool bLogged = false;
            if (!bLogged)
                spdlog::info("RawInput: UseDIMouse is True, leaving the mouse to DirectInput");
            bLogged = true;
            return UpdateInput(self, reset);
        }

        gViewport = self;

        if (hWnd != hGameWindow)
            Attach(hWnd);

        // The stock arm's own test for whether moves are look input or cursor position
        bool bCaptured = (At<uint32_t>(self, Viewport_BlitFlags) & BLIT_Fullscreen) || At<int32_t>(self, Viewport_SavedCursor) != -1;
        bool bRaw      = bCaptured && GetForegroundWindow() == hWnd;

        if (bRaw != bLegacyOff)
            SetRawMode(bRaw);

        std::vector<PendingEvent> events;
        {
            std::lock_guard<std::mutex> lock(pendingLock);
            events.swap(pendingEvents);
        }
        for (auto& event : events)
        {
            CauseInputEvent(self, event.Key, event.Action, event.Delta);
            if (event.bButton)
                SetButtonState(event.Key, event.Action == IST_Press);
        }

        UpdateInput(self, reset);

        if (!bLegacyOff)
            return;

        // Keep the cursor centered on the game's monitor
        RECT client{};
        GetClientRect(hWnd, &client);
        POINT center{ (client.left + client.right) / 2, (client.top + client.bottom) / 2 };
        ClientToScreen(hWnd, &center);
        SetCursorPos(center.x, center.y);

        int32_t dx = deltaX.exchange(0);
        int32_t dy = deltaY.exchange(0);
        if (!reset)
        {
            float sensitivity = fLookSensitivity;

            // Match the game's mouse-axis direction
            if (dx)
                CauseInputEvent(self, IK_MouseX, IST_Axis, static_cast<float>(dx) * sensitivity);

            if (dy)
                CauseInputEvent(self, IK_MouseY, IST_Axis, static_cast<float>(dy) * sensitivity);
        }
    }
}

FEATURE(PreInit, RawInput)
{
    if (!bRawInput)
        return;

    auto viewportCtor    = hook::pattern("C7 06 ? ? ? ? C7 46 28 ? ? ? ? C7 46 2C ? ? ? ? 89 9E F4 01 00 00 88 9E 84 02 00 00");
    auto updateInput     = hook::pattern("55 8B EC 83 E4 F8 81 EC 44 02 00 00 A1 ? ? ? ? 53 56 8B F1 89 84 24 48 02 00 00");
    auto causeInputEvent = hook::pattern("56 8B F1 8B 46 18 8B 48 28 8B 81 A8 00 00 00 85 C0 74 0A");
    if (viewportCtor.size() != 1 || updateInput.size() != 1 || causeInputEvent.size() != 1)
    {
        spdlog::error("RawInput: pattern not found, raw input not installed");
        return;
    }

    auto vtable = *viewportCtor.get_first<uintptr_t*>(2);
    if (vtable[UpdateInputSlot] != reinterpret_cast<uintptr_t>(updateInput.get_first(0)) ||
        vtable[CauseInputEventSlot] != reinterpret_cast<uintptr_t>(causeInputEvent.get_first(0)))
    {
        spdlog::error("RawInput: unexpected viewport vtable {:08X}, raw input not installed", reinterpret_cast<uintptr_t>(vtable));
        return;
    }

    UpdateInput = reinterpret_cast<UpdateInputFn>(vtable[UpdateInputSlot]);
    injector::WriteMemory<uintptr_t>(vtable + UpdateInputSlot, reinterpret_cast<uintptr_t>(&UpdateInput_Hook), true);
    spdlog::info("RawInput: mouse look taken from raw input while captured, one delta per frame, x{}",
        static_cast<float>(fLookSensitivity));
}
