#include "stdafx.h"
#include "feature.hpp"
#include "scct_addrs.h"
#include "pathtracing/pt_device.hpp"
#include <d3d9.h>

// Reset the device in place so overlays can survive. If Reset fails,
// fall back to releasing and recreating the device.
//
// Reset changes FPU precision, so restore it to keep the game clock accurate.
//
// When the GPU removed the device, recreating it fails too, and SetRes would then crash setting the render states of
// no device: the game says so and closes instead.

constexpr bool bDeviceReset = true;

namespace
{
    constexpr ptrdiff_t RenDev_Direct3D = 0x4D3C;
    constexpr ptrdiff_t Gate_SetStates  = 0x52;   // SetRes setting render states, which reads the device unchecked
    constexpr ptrdiff_t Result_Hook     = 0x03;

    SafetyHookMid g_resetResult{};
    SafetyHookMid g_setStates{};

    bool BytesAre(const uint8_t* at, std::initializer_list<uint8_t> expected)
    {
        return std::equal(expected.begin(), expected.end(), at);
    }

    IDirect3DDevice9* DeviceOf(SafetyHookContext& ctx)
    {
        return *reinterpret_cast<IDirect3DDevice9**>(ctx.esi + RenDev_Direct3D);
    }

    // After Reset (EAX = its HRESULT, ESI = render device). A failure releases the device for SetRes to recreate.
    void ResetResult(SafetyHookContext& ctx)
    {
        if (FAILED(static_cast<HRESULT>(ctx.eax)))
        {
            auto device = DeviceOf(ctx);
            spdlog::error("DeviceReset: Reset failed {:08X}, cooperative level {:08X}; the device is released and recreated",
                          static_cast<uint32_t>(ctx.eax), device ? static_cast<uint32_t>(device->TestCooperativeLevel()) : 0u);
            pt::Device::ReportRemoval("the game's device reset");
        }
    }

    void SetStates(SafetyHookContext& ctx)
    {
        if (!DeviceOf(ctx))
        {
            // The game's thread: its cursor is hidden
            while (ShowCursor(TRUE) < 0)
            {
            }
            pt::Device::CloseLostDevice("SetRes, which has no device after recreating it");
        }
    }
}

FEATURE(PreInit, DeviceReset)
{
    if (!bDeviceReset)
        return;

    auto gate = hook::pattern("39 1D ? ? ? ? 8B CE 74 0E 8D 86 FC 4C 00 00 50 E8 ? ? ? ? EB 05 E8 ? ? ? ? 39 9E 3C 4D 00 00 75 2D");
    if (gate.size() != 1 || *gate.get_first<int*>(2) != &scct::GIsEditor)
    {
        spdlog::error("DeviceReset: pattern not found, not installed");
        return;
    }

    if (!BytesAre(gate.get_first<uint8_t>(0x40), { 0x68, 0x00, 0x00, 0x03, 0x00, 0x68, 0x00, 0x00, 0x01, 0x00 }))
    {
        spdlog::error("DeviceReset: FPU precision restore not found after the Reset arm, not installed");
        return;
    }

    // The GIsEditor test in front of the Reset arm
    injector::MakeNOP(gate.get_first(8), 2, true);

    // Restore FPU precision after Reset.
    injector::WriteMemory<uint8_t>(gate.get_first(0x24), 0x1B, true);

    spdlog::info("DeviceReset: SetRes resets the device in place instead of recreating it");

    auto resetResult = hook::pattern("FF 51 40 85 C0 74 1A 8B 86 3C 4D 00 00 85 C0 74 10 8B 08 50 FF 51 08 C7 86 3C 4D 00 00 00 00 00 00");
    if (resetResult.size() != 1 || !BytesAre(gate.get_first<uint8_t>(Gate_SetStates), { 0x8B, 0xCE, 0xE8 }))
    {
        spdlog::error("DeviceReset: failure logging not installed");
        return;
    }
    g_resetResult = safetyhook::create_mid(resetResult.get_first(Result_Hook), ResetResult);
    g_setStates = safetyhook::create_mid(gate.get_first(Gate_SetStates), SetStates);
    spdlog::info("DeviceReset: failure logging {}", g_resetResult && g_setStates ? "installed" : "FAILED");
}
