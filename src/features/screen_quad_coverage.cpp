#include "stdafx.h"
#include "feature.hpp"

#include <cstring>

// Full-screen passes use a clip-space quad that leaves the top row and column only partially
// covered under MSAA, leaving stale samples visible as a junk line in night vision. The vertex
// shader draws the quad three times larger with the same texture coordinates, letting the
// viewport clip it back to the screen.

constexpr bool bScreenQuadCoverage = true;

namespace
{
    // vs_1_1, as the stock shader but with the position scaled about the center and v0 rebuilt from it:
    //   def c95, 3, 3, 0, 0
    //   dcl_position v0
    //   mad r0.xy, v0, c0.w, -c0.z         (the stock position)
    //   mul r0.xy, r0, c95
    //   mov oPos.xy, r0
    //   mov oPos.zw, c0.z
    //   rcp r1.x, c0.w
    //   add r0.xy, r0, c0.z
    //   mul r0.xy, r0, r1.x                (v0 of the scaled position)
    //   mad oTn.xy, r0, c(20+n).xy, c(20+n).zw   n = 0..3
    constexpr DWORD kScreenQuadShader[] =
    {
        0xFFFE0101,
        0x00000051, 0xA00F005F, 0x40400000, 0x40400000, 0x00000000, 0x00000000,
        0x0000001F, 0x80000000, 0x900F0000,
        0x00000004, 0x80030000, 0x90540000, 0xA0FF0000, 0xA1AA0000,
        0x00000005, 0x80030000, 0x80540000, 0xA054005F,
        0x00000001, 0xC0030000, 0x80540000,
        0x00000001, 0xC00C0000, 0xA0AA0000,
        0x00000006, 0x80010001, 0xA0FF0000,
        0x00000002, 0x80030000, 0x80540000, 0xA0AA0000,
        0x00000005, 0x80030000, 0x80540000, 0x80000001,
        0x00000004, 0xE0030000, 0x80540000, 0xA0540014, 0xA0FE0014,
        0x00000004, 0xE0030001, 0x80540000, 0xA0540015, 0xA0FE0015,
        0x00000004, 0xE0030002, 0x80540000, 0xA0540016, 0xA0FE0016,
        0x00000004, 0xE0030003, 0x80540000, 0xA0540017, 0xA0FE0017,
        0x0000FFFF,
    };

    // The stock shader, to confirm the table entry before replacing it
    constexpr DWORD kStockShader[] =
    {
        0xFFFE0101,
        0x0000001F, 0x80000000, 0x900F0000,
        0x00000004, 0xC0030000, 0x90540000, 0xA0FF0000, 0xA1AA0000,
        0x00000001, 0xC00C0000, 0xA0AA0000,
        0x00000004, 0xE0030000, 0x90E40000, 0xA0540014, 0xA0FE0014,
        0x00000004, 0xE0030001, 0x90E40000, 0xA0540015, 0xA0FE0015,
        0x00000004, 0xE0030002, 0x90E40000, 0xA0540016, 0xA0FE0016,
        0x00000004, 0xE0030003, 0x90E40000, 0xA0540017, 0xA0FE0017,
        0x0000FFFF,
    };

    // UD3DRenderDevice +0x6094 is created from entry 47 of the vertex shader table
    constexpr size_t ScreenQuadIndex = 47;
}

FEATURE(PreInit, ScreenQuadCoverage)
{
    if (!bScreenQuadCoverage)
        return;

    // A run of shader table getters, mov eax,[esp+4] / mov eax,[eax*4+table] / ret; the second reads the vertex shaders
    auto getters = hook::pattern("56 8B F1 E8 ? ? ? ? 8B 46 14 50 E8 ? ? ? ? 83 C4 04 5E C3 CC CC CC CC CC CC CC CC CC CC 8B 44 24 04 8B 04 85 ? ? ? ? C3 CC CC CC CC 8B 44 24 04 8B 04 85 ? ? ? ? C3");
    if (getters.size() != 1)
    {
        spdlog::error("ScreenQuadCoverage: pattern not found, not installed");
        return;
    }

    auto table = *getters.get_first<const DWORD**>(0x37);
    const DWORD** entry = table + ScreenQuadIndex;
    if (std::memcmp(*entry, kStockShader, sizeof(kStockShader)) != 0)
    {
        spdlog::error("ScreenQuadCoverage: shader table entry {} is not the stock quad shader, not installed", ScreenQuadIndex);
        return;
    }

    injector::WriteMemory<const DWORD*>(entry, kScreenQuadShader, true);
    spdlog::info("ScreenQuadCoverage: full-screen passes cover every sample of the edge pixels");
}
