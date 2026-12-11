#include "stdafx.h"
#include "pt_material_overrides.hpp"
#include "common.hpp"
#include "pt_scene.hpp"
#include "pt_timing.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <unordered_map>
#include <vector>

namespace
{
    using namespace pt;

    std::unordered_map<uint64_t, MaterialOverride> g_overrides;
    PickedSurface g_picked{};
    PickedSurface g_locked{};
    bool g_loaded = false;
    bool g_pickerOpen = false;
    bool g_lockedMode = false;
    bool g_rendererBypassed = false;
    bool g_splitView = false;
    bool g_pendingReset = false;
    bool g_dumpRequested = false;
    bool g_ambientOff = true;   // the game's ambient stands in for the bounce light the tracer computes
    int  g_selectedRow = 0;
    std::string g_statusMsg;
    uint32_t g_statusFrames = 0;
    std::string g_toastMsg;
    uint32_t g_toastFrames = 0;

    // Key edge tracking (F6, F10, F7/Ins, U/Num5, I/Num8, K/Num2, J/Num4, L/Num6, H/Num+, Del/Num0, F11, Home)
    bool g_prevKey[13]{};
    bool g_glassSwapped = false;   // End: the other glass and water than PathTracingNativeWaterGlass picks

    IDirect3DTexture9* g_fontTex = nullptr;
    IDirect3DDevice9*  g_fontDevice = nullptr;
    IDirect3DStateBlock9* g_stateBlock = nullptr;

    constexpr int RowCount = 8;

    // Compact 5x7 uppercase/ASCII bitmap font for characters 32..95 (96 glyphs packed in 16x6 grid of 8x8 cells)
    static const uint8_t kFont5x7[64][7] = {
        {0x00,0x00,0x00,0x00,0x00,0x00,0x00}, // ' ' 32
        {0x04,0x04,0x04,0x04,0x04,0x00,0x04}, // '!'
        {0x0A,0x0A,0x00,0x00,0x00,0x00,0x00}, // '"'
        {0x0A,0x1F,0x0A,0x0A,0x1F,0x0A,0x00}, // '#'
        {0x04,0x0F,0x14,0x0E,0x05,0x1E,0x04}, // '$'
        {0x18,0x19,0x02,0x04,0x08,0x13,0x03}, // '%'
        {0x08,0x14,0x14,0x08,0x15,0x12,0x0D}, // '&'
        {0x04,0x04,0x00,0x00,0x00,0x00,0x00}, // '''
        {0x02,0x04,0x08,0x08,0x08,0x04,0x02}, // '('
        {0x08,0x04,0x02,0x02,0x02,0x04,0x08}, // ')'
        {0x00,0x04,0x15,0x0E,0x15,0x04,0x00}, // '*'
        {0x00,0x04,0x04,0x1F,0x04,0x04,0x00}, // '+'
        {0x00,0x00,0x00,0x00,0x00,0x04,0x08}, // ','
        {0x00,0x00,0x00,0x1F,0x00,0x00,0x00}, // '-'
        {0x00,0x00,0x00,0x00,0x00,0x06,0x06}, // '.'
        {0x01,0x02,0x02,0x04,0x08,0x08,0x10}, // '/'
        {0x0E,0x11,0x13,0x15,0x19,0x11,0x0E}, // '0'
        {0x04,0x0C,0x04,0x04,0x04,0x04,0x0E}, // '1'
        {0x0E,0x11,0x01,0x02,0x04,0x08,0x1F}, // '2'
        {0x1F,0x02,0x04,0x02,0x01,0x11,0x0E}, // '3'
        {0x02,0x06,0x0A,0x12,0x1F,0x02,0x02}, // '4'
        {0x1F,0x10,0x1E,0x01,0x01,0x11,0x0E}, // '5'
        {0x06,0x08,0x10,0x1E,0x11,0x11,0x0E}, // '6'
        {0x1F,0x01,0x02,0x04,0x08,0x08,0x08}, // '7'
        {0x0E,0x11,0x11,0x0E,0x11,0x11,0x0E}, // '8'
        {0x0E,0x11,0x11,0x0F,0x01,0x02,0x0C}, // '9'
        {0x00,0x06,0x06,0x00,0x06,0x06,0x00}, // ':'
        {0x00,0x06,0x06,0x00,0x06,0x04,0x08}, // ';'
        {0x02,0x04,0x08,0x10,0x08,0x04,0x02}, // '<'
        {0x00,0x00,0x1F,0x00,0x1F,0x00,0x00}, // '='
        {0x08,0x04,0x02,0x01,0x02,0x04,0x08}, // '>'
        {0x0E,0x11,0x01,0x02,0x04,0x00,0x04}, // '?'
        {0x0E,0x11,0x17,0x15,0x17,0x10,0x0E}, // '@'
        {0x0E,0x11,0x11,0x1F,0x11,0x11,0x11}, // 'A'
        {0x1E,0x11,0x11,0x1E,0x11,0x11,0x1E}, // 'B'
        {0x0E,0x11,0x10,0x10,0x10,0x11,0x0E}, // 'C'
        {0x1C,0x12,0x11,0x11,0x11,0x12,0x1C}, // 'D'
        {0x1F,0x10,0x10,0x1E,0x10,0x10,0x1F}, // 'E'
        {0x1F,0x10,0x10,0x1E,0x10,0x10,0x10}, // 'F'
        {0x0E,0x11,0x10,0x17,0x11,0x11,0x0F}, // 'G'
        {0x11,0x11,0x11,0x1F,0x11,0x11,0x11}, // 'H'
        {0x0E,0x04,0x04,0x04,0x04,0x04,0x0E}, // 'I'
        {0x07,0x02,0x02,0x02,0x02,0x12,0x0C}, // 'J'
        {0x11,0x12,0x14,0x18,0x14,0x12,0x11}, // 'K'
        {0x10,0x10,0x10,0x10,0x10,0x10,0x1F}, // 'L'
        {0x11,0x1B,0x15,0x15,0x11,0x11,0x11}, // 'M'
        {0x11,0x11,0x19,0x15,0x13,0x11,0x11}, // 'N'
        {0x0E,0x11,0x11,0x11,0x11,0x11,0x0E}, // 'O'
        {0x1E,0x11,0x11,0x1E,0x10,0x10,0x10}, // 'P'
        {0x0E,0x11,0x11,0x11,0x15,0x12,0x0D}, // 'Q'
        {0x1E,0x11,0x11,0x1E,0x14,0x12,0x11}, // 'R'
        {0x0F,0x10,0x10,0x0E,0x01,0x01,0x1E}, // 'S'
        {0x1F,0x04,0x04,0x04,0x04,0x04,0x04}, // 'T'
        {0x11,0x11,0x11,0x11,0x11,0x11,0x0E}, // 'U'
        {0x11,0x11,0x11,0x11,0x11,0x0A,0x04}, // 'V'
        {0x11,0x11,0x11,0x15,0x15,0x1B,0x11}, // 'W'
        {0x11,0x11,0x0A,0x04,0x0A,0x11,0x11}, // 'X'
        {0x11,0x11,0x0A,0x04,0x04,0x04,0x04}, // 'Y'
        {0x1F,0x01,0x02,0x04,0x08,0x10,0x1F}, // 'Z'
        {0x0E,0x08,0x08,0x08,0x08,0x08,0x0E}, // '['
        {0x10,0x08,0x08,0x04,0x02,0x02,0x01}, // '\'
        {0x0E,0x02,0x02,0x02,0x02,0x02,0x0E}, // ']'
        {0x04,0x0A,0x11,0x00,0x00,0x00,0x00}, // '^'
        {0x00,0x00,0x00,0x00,0x00,0x00,0x1F}, // '_'
    };

    struct OverlayVert
    {
        float x, y, z, rhw;
        D3DCOLOR color;
        float u, v;
    };
    constexpr DWORD OverlayFvf = D3DFVF_XYZRHW | D3DFVF_DIFFUSE | D3DFVF_TEX1;

    std::filesystem::path IniPath()
    {
        return sAsiPath / "pt_materials.ini";
    }

    const PickedSurface& ActiveSurface()
    {
        return g_lockedMode && g_locked.valid ? g_locked : g_picked;
    }

    MaterialOverride& GetOrCreateOverride(const PickedSurface& surf)
    {
        auto [it, added] = g_overrides.try_emplace(surf.materialHash);
        if (added || it->second.name.empty())
            it->second.name = surf.materialName;
        return it->second;
    }

    bool KeyPressed(int idx, int vk1, int vk2 = 0)
    {
        const bool down = ((GetAsyncKeyState(vk1) & 0x8000) != 0) ||
                          (vk2 != 0 && (GetAsyncKeyState(vk2) & 0x8000) != 0);
        const bool edge = down && !g_prevKey[idx];
        g_prevKey[idx] = down;
        return edge;
    }

    bool EnsureFontTexture(IDirect3DDevice9* device)
    {
        if (g_fontTex && g_fontDevice == device)
            return true;
        pt::MaterialOverrides::OnDeviceLost();

        // 128x64 dynamic default-pool texture (works on both D3D9 and D3D9Ex / 9On12Ex):
        // 16x8 grid of 8x8 glyphs, plus solid white 8x8 cell at (15, 7) for UI rectangles
        if (FAILED(device->CreateTexture(128, 64, 1, D3DUSAGE_DYNAMIC, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &g_fontTex, nullptr)) || !g_fontTex)
            return false;

        D3DLOCKED_RECT lr{};
        if (FAILED(g_fontTex->LockRect(0, &lr, nullptr, D3DLOCK_DISCARD)))
        {
            g_fontTex->Release();
            g_fontTex = nullptr;
            return false;
        }
        std::memset(lr.pBits, 0, static_cast<size_t>(lr.Pitch) * 64);
        auto setPx = [&](int x, int y, uint32_t argb)
        {
            reinterpret_cast<uint32_t*>(static_cast<uint8_t*>(lr.pBits) + y * lr.Pitch)[x] = argb;
        };

        for (int g = 0; g < 64; ++g)
        {
            const int gx = (g % 16) * 8;
            const int gy = (g / 16) * 8;
            for (int row = 0; row < 7; ++row)
            {
                const uint8_t bits = kFont5x7[g][row];
                for (int col = 0; col < 5; ++col)
                    if (bits & (1u << (4 - col)))
                        setPx(gx + col + 1, gy + row, 0xFFFFFFFFu);
            }
        }
        // Solid white cell at (120..127, 56..63) for panels and borders
        for (int y = 56; y < 64; ++y)
            for (int x = 120; x < 128; ++x)
                setPx(x, y, 0xFFFFFFFFu);

        g_fontTex->UnlockRect(0);
        device->CreateStateBlock(D3DSBT_ALL, &g_stateBlock);
        g_fontDevice = device;
        return true;
    }

    void PushQuad(std::vector<OverlayVert>& verts, float x, float y, float w, float h, D3DCOLOR col,
        float u0, float v0, float u1, float v1)
    {
        const float x0 = x - 0.5f, y0 = y - 0.5f, x1 = x + w - 0.5f, y1 = y + h - 0.5f;
        verts.push_back({ x0, y0, 0.0f, 1.0f, col, u0, v0 });
        verts.push_back({ x1, y0, 0.0f, 1.0f, col, u1, v0 });
        verts.push_back({ x1, y1, 0.0f, 1.0f, col, u1, v1 });
        verts.push_back({ x0, y0, 0.0f, 1.0f, col, u0, v0 });
        verts.push_back({ x1, y1, 0.0f, 1.0f, col, u1, v1 });
        verts.push_back({ x0, y1, 0.0f, 1.0f, col, u0, v1 });
    }

    void PushRect(std::vector<OverlayVert>& verts, float x, float y, float w, float h, D3DCOLOR col)
    {
        PushQuad(verts, x, y, w, h, col, 122.0f / 128.0f, 58.0f / 64.0f, 126.0f / 128.0f, 62.0f / 64.0f);
    }

    void PushText(std::vector<OverlayVert>& verts, float x, float y, float scale, D3DCOLOR col, std::string_view text)
    {
        float cx = x;
        for (char raw : text)
        {
            unsigned char c = static_cast<unsigned char>(raw);
            if (c >= 'a' && c <= 'z')
                c = static_cast<unsigned char>(c - 'a' + 'A');
            if (c < 32 || c > 95)
                c = '?';
            const int g = c - 32;
            const float u0 = static_cast<float>((g % 16) * 8) / 128.0f;
            const float v0 = static_cast<float>((g / 16) * 8) / 64.0f;
            const float u1 = u0 + 8.0f / 128.0f;
            const float v1 = v0 + 8.0f / 64.0f;
            PushQuad(verts, cx, y, 8.0f * scale, 8.0f * scale, col, u0, v0, u1, v1);
            cx += 7.0f * scale;
        }
    }

    void AdjustRow(MaterialOverride& o, int row, int dir)
    {
        auto stepFloat = [&](float& val, float autoVal, float lo, float hi, float step)
        {
            if (val < 0.0f)
                val = std::clamp(autoVal + dir * step, lo, hi);
            else
            {
                const float next = val + dir * step;
                if ((dir < 0 && val <= lo + 1e-4f) || (dir > 0 && val >= hi - 1e-4f))
                    val = -1.0f; // wrap back to AUTO at extremes
                else
                    val = std::clamp(next, lo, hi);
            }
        };

        const auto& s = ActiveSurface();
        switch (row)
        {
        case 0: o.reflectMode = (o.reflectMode + dir + 4) % 4; break;
        case 1: stepFloat(o.roughness, s.liveRoughness, 0.01f, 1.0f, 0.04f); break;
        case 2: stepFloat(o.metallic, s.liveMetallic, 0.0f, 1.0f, 0.10f); break;
        case 3: stepFloat(o.envReflectivity, s.liveEnvRefl, 0.0f, 1.0f, 0.10f); break;
        case 4: o.normalStrength = std::clamp(o.normalStrength + dir * 0.15f, 0.0f, 2.5f); break;
        case 5: stepFloat(o.heightScale, s.liveHeightScale > 0.0f ? s.liveHeightScale : 0.04f, 0.0f, 0.12f, 0.01f); break;
        case 6: o.emissiveBoost = std::clamp(o.emissiveBoost + dir * 0.25f, 0.0f, 5.0f); break;
        case 7: o.alphaMode = (o.alphaMode + dir + 3) % 3; break;
        }
    }
}

void pt::MaterialOverrides::Load()
{
    if (g_loaded)
        return;
    g_loaded = true;
    g_overrides.clear();

    std::ifstream in(IniPath());
    if (!in)
        return;

    uint64_t currentHash = 0;
    MaterialOverride current{};
    auto flush = [&]()
    {
        if (currentHash != 0)
            g_overrides[currentHash] = current;
    };

    std::string line;
    while (std::getline(in, line))
    {
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ' || line.back() == '\t'))
            line.pop_back();
        if (line.empty() || line[0] == ';' || line[0] == '#')
            continue;
        if (line.front() == '[' && line.back() == ']')
        {
            flush();
            currentHash = 0;
            current = {};
            const std::string hex = line.substr(1, line.size() - 2);
            try { currentHash = std::stoull(hex, nullptr, 16); } catch (...) { currentHash = 0; }
            continue;
        }
        const auto eq = line.find('=');
        if (eq == std::string::npos || currentHash == 0)
            continue;
        const std::string key = line.substr(0, eq);
        const std::string val = line.substr(eq + 1);
        try
        {
            if (key == "Name") current.name = val;
            else if (key == "ReflectMode") current.reflectMode = std::stoi(val);
            else if (key == "Roughness") current.roughness = std::stof(val);
            else if (key == "Metallic") current.metallic = std::stof(val);
            else if (key == "EnvReflectivity") current.envReflectivity = std::stof(val);
            else if (key == "NormalStrength") current.normalStrength = std::stof(val);
            else if (key == "HeightScale") current.heightScale = std::stof(val);
            else if (key == "EmissiveBoost") current.emissiveBoost = std::stof(val);
            else if (key == "AlphaMode") current.alphaMode = std::stoi(val);
        }
        catch (const std::exception&)
        {
            spdlog::warn("PathTracing: material override {} = {} is not a number, ignored", key, val);
        }
    }
    flush();
    if (!g_overrides.empty())
        spdlog::info("PathTracing: loaded {} material overrides from {}", g_overrides.size(), IniPath().string());
}

bool pt::MaterialOverrides::Save()
{
    std::ofstream out(IniPath(), std::ios::trunc);
    if (!out)
        return false;
    out << "; EnhancedSCCT Path Tracing Material Overrides (created by F7/Insert Material Picker)\n\n";
    for (const auto& [hash, o] : g_overrides)
    {
        char hdr[32];
        std::snprintf(hdr, sizeof(hdr), "[%016llX]\n", static_cast<unsigned long long>(hash));
        out << hdr;
        if (!o.name.empty())
            out << "Name=" << o.name << "\n";
        out << "ReflectMode=" << o.reflectMode << "\n";
        out << "Roughness=" << o.roughness << "\n";
        out << "Metallic=" << o.metallic << "\n";
        out << "EnvReflectivity=" << o.envReflectivity << "\n";
        out << "NormalStrength=" << o.normalStrength << "\n";
        out << "HeightScale=" << o.heightScale << "\n";
        out << "EmissiveBoost=" << o.emissiveBoost << "\n";
        out << "AlphaMode=" << o.alphaMode << "\n\n";
    }
    spdlog::info("PathTracing: saved {} material overrides to {}", g_overrides.size(), IniPath().string());
    return true;
}

const pt::MaterialOverride* pt::MaterialOverrides::Find(uint64_t materialHash)
{
    if (!g_loaded)
        Load();
    if (materialHash == 0)
        return nullptr;
    const auto it = g_overrides.find(materialHash);
    return it != g_overrides.end() ? &it->second : nullptr;
}

bool pt::MaterialOverrides::PickerActive()
{
    return g_pickerOpen;
}

bool pt::MaterialOverrides::PickerLocked()
{
    return g_lockedMode;
}

bool pt::MaterialOverrides::RendererBypassed()
{
    return g_rendererBypassed;
}

bool pt::MaterialOverrides::SplitViewActive()
{
    return g_splitView;
}

bool pt::MaterialOverrides::ConsumeHistoryReset()
{
    const bool r = g_pendingReset;
    g_pendingReset = false;
    return r;
}

bool pt::MaterialOverrides::ConsumeDumpRequest()
{
    const bool r = g_dumpRequested;
    g_dumpRequested = false;
    return r;
}

bool pt::MaterialOverrides::GlassSwapped()
{
    return g_glassSwapped;
}

bool pt::MaterialOverrides::AmbientOff()
{
    return g_ambientOff && !g_rendererBypassed;
}

void pt::MaterialOverrides::UpdatePicked(const PickedSurface& surface)
{
    g_picked = surface;
    if (g_lockedMode && g_locked.valid && surface.valid && surface.materialHash == g_locked.materialHash)
        g_locked = surface;
}

void pt::MaterialOverrides::PollInput()
{
    if (!g_loaded)
        Load();
    if (g_statusFrames > 0)
        --g_statusFrames;
    if (g_toastFrames > 0)
        --g_toastFrames;

    // F6: Instant live toggle between Path Tracing and Original SCCT renderer (unbound in SCCT)
    if (KeyPressed(0, VK_F6))
    {
        g_rendererBypassed = !g_rendererBypassed;
        if (!g_rendererBypassed)
            g_pendingReset = true;
        g_toastMsg = g_rendererBypassed ? "RENDERER: ORIGINAL SCCT [F6]" : "RENDERER: PATH TRACING [F6]";
        g_toastFrames = 160;
        spdlog::info("PathTracing: live toggle -> {}", g_rendererBypassed ? "Original SCCT" : "Path Tracing");
    }

    // F10: Instant split-screen comparison (Original left | Path Traced right, unbound in SCCT)
    if (KeyPressed(1, VK_F10))
    {
        if (g_rendererBypassed)
        {
            g_rendererBypassed = false;
            g_splitView = true;
        }
        else
        {
            g_splitView = !g_splitView;
        }
        g_pendingReset = true;
        g_toastMsg = g_splitView ? "VIEW: SPLIT COMPARISON [F10]" : "VIEW: FULL PATH TRACING [F10]";
        g_toastFrames = 160;
    }

    // F11: write the game's frame, the raster albedo and the traced frame to plugins\pt_dump_*.bmp (unbound in SCCT)
    if (KeyPressed(10, VK_F11) && !g_rendererBypassed)
    {
        g_dumpRequested = true;
        g_toastMsg = "DUMPED PT_DUMP_*.BMP [F11]";
        g_toastFrames = 160;
    }

    // Pause (unbound in SCCT): the game's ambient (baked) lighting, off by default: the traced lights and bounces light alone
    if (KeyPressed(11, VK_PAUSE) && !g_rendererBypassed)
    {
        g_ambientOff = !g_ambientOff;
        g_pendingReset = true;
        g_toastMsg = g_ambientOff ? "AMBIENT / BAKED LIGHT: OFF [PAUSE]" : "AMBIENT / BAKED LIGHT: ON [PAUSE]";
        g_toastFrames = 160;
    }

    // End (unbound in SCCT): the game's glass and water, or the traced ones
    if (KeyPressed(12, VK_END) && !g_rendererBypassed)
    {
        g_glassSwapped = !g_glassSwapped;
        g_pendingReset = true;
        g_toastMsg = pt::Capture::GameDrawsTranslucency() ? "GLASS / WATER: GAME [END]" : "GLASS / WATER: TRACED [END]";
        g_toastFrames = 160;
        spdlog::info("PathTracing: glass and water -> {}", pt::Capture::GameDrawsTranslucency() ? "game" : "traced");
    }

    // F7 or Insert: Toggle Material Picker (unbound in SCCT; avoids F8 QuickLoad)
    if (KeyPressed(2, VK_F7, VK_INSERT))
    {
        g_pickerOpen = !g_pickerOpen;
        if (!g_pickerOpen)
            g_lockedMode = false;
    }
    if (!g_pickerOpen || g_rendererBypassed)
        return;

    // U or Numpad 5: Lock / Unlock target surface
    if (KeyPressed(3, 'U', VK_NUMPAD5))
    {
        if (!g_lockedMode && g_picked.valid)
        {
            g_locked = g_picked;
            g_lockedMode = true;
        }
        else
        {
            g_lockedMode = false;
        }
    }
    // I/K or Numpad 8/2: Select property (avoids WASD & Arrow movement)
    if (KeyPressed(4, 'I', VK_NUMPAD8))
        g_selectedRow = (g_selectedRow + RowCount - 1) % RowCount;
    if (KeyPressed(5, 'K', VK_NUMPAD2))
        g_selectedRow = (g_selectedRow + 1) % RowCount;

    const auto& surf = ActiveSurface();
    if (!surf.valid || surf.materialHash == 0)
        return;

    // J/L or Numpad 4/6: Adjust value
    if (KeyPressed(6, 'J', VK_NUMPAD4))
    {
        auto& o = GetOrCreateOverride(surf);
        AdjustRow(o, g_selectedRow, -1);
    }
    if (KeyPressed(7, 'L', VK_NUMPAD6))
    {
        auto& o = GetOrCreateOverride(surf);
        AdjustRow(o, g_selectedRow, +1);
    }
    // H or Numpad +: Save (avoids Enter Interaction)
    if (KeyPressed(8, 'H', VK_ADD))
    {
        g_statusMsg = Save() ? "SAVED TO PT_MATERIALS.INI" : "SAVE FAILED";
        g_statusFrames = 180;
    }
    // Delete or Numpad 0: Reset to Auto (unbound in SCCT)
    if (KeyPressed(9, VK_DELETE, VK_NUMPAD0))
    {
        g_overrides.erase(surf.materialHash);
        g_statusMsg = "MATERIAL RESET TO AUTO";
        g_statusFrames = 180;
    }
}

namespace
{
    // The overlay's quads, drawn over what the device's target holds, its state kept
    void SubmitOverlay(IDirect3DDevice9* device, const std::vector<OverlayVert>& verts)
    {
        if (g_stateBlock)
            g_stateBlock->Capture();

        device->SetVertexShader(nullptr);
        device->SetPixelShader(nullptr);
        device->SetFVF(OverlayFvf);
        device->SetTexture(0, g_fontTex);
        device->SetRenderState(D3DRS_ZENABLE, FALSE);
        device->SetRenderState(D3DRS_ZWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_STENCILENABLE, FALSE);
        device->SetRenderState(D3DRS_FOGENABLE, FALSE);
        device->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);
        device->SetRenderState(D3DRS_COLORWRITEENABLE, 0x0Fu);
        device->SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
        device->SetRenderState(D3DRS_LIGHTING, FALSE);
        device->SetRenderState(D3DRS_ALPHATESTENABLE, FALSE);
        device->SetRenderState(D3DRS_ALPHABLENDENABLE, TRUE);
        device->SetRenderState(D3DRS_SRCBLEND, D3DBLEND_SRCALPHA);
        device->SetRenderState(D3DRS_DESTBLEND, D3DBLEND_INVSRCALPHA);
        device->SetRenderState(D3DRS_SRGBWRITEENABLE, FALSE);
        device->SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_MODULATE);
        device->SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_TEXTURE);
        device->SetTextureStageState(0, D3DTSS_COLORARG2, D3DTA_DIFFUSE);
        device->SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_MODULATE);
        device->SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_TEXTURE);
        device->SetTextureStageState(0, D3DTSS_ALPHAARG2, D3DTA_DIFFUSE);
        device->SetTextureStageState(1, D3DTSS_COLOROP, D3DTOP_DISABLE);
        device->SetTextureStageState(1, D3DTSS_ALPHAOP, D3DTOP_DISABLE);
        device->SetSamplerState(0, D3DSAMP_MINFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MAGFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MIPFILTER, D3DTEXF_NONE);

        device->DrawPrimitiveUP(D3DPT_TRIANGLELIST, static_cast<UINT>(verts.size() / 3), verts.data(), sizeof(OverlayVert));

        if (g_stateBlock)
            g_stateBlock->Apply();
    }
}

void pt::MaterialOverrides::DrawOverlay(IDirect3DDevice9* device)
{
    const bool showPicker = g_pickerOpen && !g_rendererBypassed;
    const bool showToast = g_toastFrames > 0 && !g_toastMsg.empty();
    // PathTracingTiming = 2: the passes' times (pt_backend_timing.cpp), while the frames are traced
    Timing::OverlayData timing;
    const bool showTiming = !g_rendererBypassed && Timing::Overlay(timing);
    if ((!showPicker && !showToast && !showTiming) || !device || !EnsureFontTexture(device))
        return;

    D3DVIEWPORT9 vp{};
    if (FAILED(device->GetViewport(&vp)) || vp.Width < 320 || vp.Height < 200)
        return;

    const float scale = std::clamp(static_cast<float>(vp.Height) / 720.0f, 1.0f, 2.5f);
    const float lineH = 11.0f * scale;
    const float panelX = 18.0f * scale;
    const float panelY = 18.0f * scale;
    const float panelW = 395.0f * scale;
    const float panelH = 218.0f * scale;   // two lines more for a loose set and the shading (PBR inputs)

    std::vector<OverlayVert> verts;
    verts.reserve(6000);

    const D3DCOLOR bgCol = 0xCC0A120Au;
    const D3DCOLOR borderCol = 0xEE72D66Cu;
    const D3DCOLOR titleCol = 0xFFC8F7B8u;
    const D3DCOLOR dimCol = 0xFF8BB882u;
    const D3DCOLOR selBg = 0x88326830u;
    const D3DCOLOR selTxt = 0xFFFFFFFFu;

    if (showToast && !showPicker)
    {
        const float tw = (static_cast<float>(g_toastMsg.size()) * 7.0f + 22.0f) * scale;
        const float th = 22.0f * scale;
        PushRect(verts, panelX, panelY, tw, th, bgCol);
        PushRect(verts, panelX, panelY, tw, 1.5f * scale, borderCol);
        PushRect(verts, panelX, panelY + th - 1.5f * scale, tw, 1.5f * scale, borderCol);
        PushRect(verts, panelX, panelY, 1.5f * scale, th, borderCol);
        PushRect(verts, panelX + tw - 1.5f * scale, panelY, 1.5f * scale, th, borderCol);
        PushText(verts, panelX + 10.0f * scale, panelY + 7.0f * scale, scale, 0xFFFFE066u, g_toastMsg);
    }

    if (showPicker)
    {
        // Center crosshair target
        const float cx = vp.Width * 0.5f;
        const float cy = vp.Height * 0.5f;
        const float arm = 6.0f * scale;
        const float thick = std::max(1.0f, 1.2f * scale);
        const D3DCOLOR crossCol = g_lockedMode ? 0xFFFFD040u : 0xFF8CFF78u;
        PushRect(verts, cx - arm, cy - thick * 0.5f, arm * 2.0f, thick, crossCol);
        PushRect(verts, cx - thick * 0.5f, cy - arm, thick, arm * 2.0f, crossCol);

        PushRect(verts, panelX, panelY, panelW, panelH, bgCol);
        PushRect(verts, panelX, panelY, panelW, 1.5f * scale, borderCol);
        PushRect(verts, panelX, panelY + panelH - 1.5f * scale, panelW, 1.5f * scale, borderCol);
        PushRect(verts, panelX, panelY, 1.5f * scale, panelH, borderCol);
        PushRect(verts, panelX + panelW - 1.5f * scale, panelY, 1.5f * scale, panelH, borderCol);

        float y = panelY + 8.0f * scale;
        const float tx = panelX + 10.0f * scale;
        PushText(verts, tx, y, scale, titleCol, g_lockedMode ? "PT MATERIAL PICKER [LOCKED]" : "PT MATERIAL PICKER [LIVE]");
        y += lineH * 1.15f;

        const auto& surf = ActiveSurface();
        if (!surf.valid)
        {
            PushText(verts, tx, y, scale, dimCol, "AIM AT ANY SURFACE...");
        }
        else
        {
            char buf[128];
            std::snprintf(buf, sizeof(buf), "MAT: %.32s (%08llX)",
                surf.materialName.empty() ? "UNNAMED" : surf.materialName.c_str(),
                static_cast<unsigned long long>(surf.materialHash & 0xFFFFFFFFull));
            PushText(verts, tx, y, scale, titleCol, buf);
            y += lineH;

            std::string flags = "MAPS:";
            if (surf.hasNormal)   flags += " [NORM]";
            if (surf.hasHeight)   flags += " [HEIGHT]";
            if (surf.hasSpecMask) flags += " [SPEC]";
            if (surf.hasCubemap)  flags += " [CUBE]";
            if (surf.isMasked)    flags += " [ALPHA]";
            PushText(verts, tx, y, scale, dimCol, flags);
            y += lineH;
            // A loose PBR set: its name and maps, and how the pixel is shaded (PBR, or the game's lighting with the set's
            // maps), its base colour and the SCX specular mask and exponent a roughness without a map is derived from
            if (!surf.looseSet.empty())
            {
                std::snprintf(buf, sizeof(buf), "SET: %.36s [%s]", surf.looseSet.c_str(), surf.looseMaps.c_str());
                PushText(verts, tx, y, scale, dimCol, buf);
                y += lineH;
            }
            std::snprintf(buf, sizeof(buf), "SHADING: %s  RGB %u %u %u  MASK %.2f EXP %.0f",
                (surf.livePbrFlags & 1u) ? "PBR" : (surf.livePbrFlags & 2u) ? "GAME+SET" : (surf.livePbrFlags & 4u) ? "GAME" : "TRACED",
                surf.liveBaseColour & 0xFFu, (surf.liveBaseColour >> 8) & 0xFFu, (surf.liveBaseColour >> 16) & 0xFFu,
                surf.liveSpecMask, surf.liveSpecExponent);
            PushText(verts, tx, y, scale, dimCol, buf);
            y += lineH * 1.15f;

            const MaterialOverride* existing = Find(surf.materialHash);
            const MaterialOverride o = existing ? *existing : MaterialOverride{};
            static constexpr const char* ReflectNames[] = { "AUTO", "REFLECTIVE", "MIRROR/CHROME", "MATTE" };
            static constexpr const char* AlphaNames[]   = { "AUTO", "FORCE MASKED", "FORCE OPAQUE" };

            auto fmtFloat = [](float v, float live, const char* fmt) -> std::string
            {
                char tmp[48];
                if (v < 0.0f)
                    std::snprintf(tmp, sizeof(tmp), "AUTO (%.2f)", live);
                else
                    std::snprintf(tmp, sizeof(tmp), fmt, v);
                return tmp;
            };

            const std::array<std::string, RowCount> rows = {
                std::string("REFLECT MODE   : ") + ReflectNames[std::clamp(o.reflectMode, 0, 3)],
                std::string("ROUGHNESS      : ") + fmtFloat(o.roughness, surf.liveRoughness, "%.2f"),
                std::string("METALLIC       : ") + fmtFloat(o.metallic, surf.liveMetallic, "%.2f"),
                std::string("ENV REFLECT    : ") + fmtFloat(o.envReflectivity, surf.liveEnvRefl, "%.2f"),
                [&]() { char t[48]; std::snprintf(t, sizeof(t), "NORMAL STRENGTH: %.2f", o.normalStrength); return std::string(t); }(),
                std::string("PARALLAX HEIGHT: ") + fmtFloat(o.heightScale, surf.liveHeightScale, "%.3f"),
                [&]() { char t[48]; std::snprintf(t, sizeof(t), "EMISSIVE BOOST : %.2f", o.emissiveBoost); return std::string(t); }(),
                std::string("ALPHA CUTOUT   : ") + AlphaNames[std::clamp(o.alphaMode, 0, 2)],
            };

            for (int i = 0; i < RowCount; ++i)
            {
                if (i == g_selectedRow)
                    PushRect(verts, panelX + 4.0f * scale, y - 1.5f * scale, panelW - 8.0f * scale, lineH, selBg);
                PushText(verts, tx, y, scale, i == g_selectedRow ? selTxt : titleCol, rows[i]);
                y += lineH;
            }
        }

        y = panelY + panelH - lineH * 2.9f;
        if (g_statusFrames > 0 && !g_statusMsg.empty())
            PushText(verts, tx, y, scale, 0xFFFFE066u, g_statusMsg);
        else if (showToast)
            PushText(verts, tx, y, scale, 0xFFFFE066u, g_toastMsg);
        y += lineH;
        PushText(verts, tx, y, scale * 0.82f, dimCol, "F7/INS:HIDE  U/NUM5:LOCK  IJKL/NUM:EDIT");
        y += lineH * 0.90f;
        PushText(verts, tx, y, scale * 0.82f, dimCol, "H/NUM+:SAVE  DEL/NUM0:RESET  F6:PT/ORIG  F10:SPLIT");
    }

    // The timing panel: under the picker or the toast where they show. Per line its average ms over the last half second
    // and a bar for its share of the GPU total (GPU lines) or of the frame (CPU lines); the costliest pass highlighted
    if (showTiming)
    {
        const float ts = scale * 0.8f;
        const float th = 11.0f * ts;
        const float tx = panelX + 10.0f * ts;
        const float barX = tx + 30.0f * 7.0f * ts;
        const float barW = 110.0f * ts;
        float w = barX - panelX + barW + 10.0f * ts;
        for (uint32_t i = 0; i < timing.noteCount; ++i)
            w = std::max(w, tx - panelX + static_cast<float>(std::strlen(timing.notes[i])) * 7.0f * ts + 10.0f * ts);
        const uint32_t gpuLines = static_cast<uint32_t>(std::count_if(timing.lines, timing.lines + timing.count,
            [](const Timing::OverlayLine& l) { return l.gpu; }));
        const float h = (static_cast<float>(timing.count + timing.noteCount) + (gpuLines > 0 ? 4.6f : 3.4f) +
            (timing.noteCount > 0 ? 0.2f : 0.0f)) * th;
        const float y0 = showPicker ? panelY + panelH + 8.0f * scale : showToast ? panelY + 30.0f * scale : panelY;

        // The costliest pass of the GPU's own (not the total, not a part)
        int top = -1;
        for (uint32_t i = 0; i + 1 < gpuLines; ++i)
            if (timing.lines[i].depth == 0 && (top < 0 || timing.lines[i].ms > timing.lines[top].ms))
                top = static_cast<int>(i);

        PushRect(verts, panelX, y0, w, h, bgCol);
        PushRect(verts, panelX, y0, w, 1.5f * ts, borderCol);
        PushRect(verts, panelX, y0 + h - 1.5f * ts, w, 1.5f * ts, borderCol);
        PushRect(verts, panelX, y0, 1.5f * ts, h, borderCol);
        PushRect(verts, panelX + w - 1.5f * ts, y0, 1.5f * ts, h, borderCol);

        char buf[96];
        float y = y0 + 7.0f * ts;
        std::snprintf(buf, sizeof(buf), "PT FRAME %.2f MS (%.0f FPS)", timing.frameMs, timing.frameMs > 0.0f ? 1000.0f / timing.frameMs : 0.0f);
        PushText(verts, tx, y, ts, titleCol, buf);
        y += th * 1.2f;
        for (uint32_t i = 0; i < timing.count; ++i)
        {
            const Timing::OverlayLine& l = timing.lines[i];
            if (i == 0 || l.gpu != timing.lines[i - 1].gpu)
            {
                if (i > 0)
                    y += th * 0.2f;
                PushText(verts, tx, y, ts, dimCol, l.gpu ? "GPU                     MS" : "CPU                     MS");
                y += th;
            }
            const bool total = l.gpu && i + 1 == gpuLines;
            std::snprintf(buf, sizeof(buf), "%*s%-*s%7.2f", static_cast<int>(l.depth * 2), "", static_cast<int>(22 - l.depth * 2), l.name, l.ms);
            const D3DCOLOR col = static_cast<int>(i) == top ? 0xFFFFE066u : l.depth > 0 ? dimCol : total ? selTxt : titleCol;
            PushText(verts, tx, y, ts, col, buf);
            if (!total)
            {
                PushRect(verts, barX, y + 1.0f * ts, barW, 6.0f * ts, 0x40FFFFFFu);
                PushRect(verts, barX, y + 1.0f * ts, barW * l.share, 6.0f * ts, l.gpu ? 0xDD72D66Cu : 0xDD6CA8D6u);
            }
            y += th;
        }
        // The worst frame of the half second, virtual geometry's triangles
        if (timing.noteCount > 0)
            y += th * 0.2f;
        for (uint32_t i = 0; i < timing.noteCount; ++i)
        {
            PushText(verts, tx, y, ts, i == 0 ? 0xFFFFE066u : dimCol, timing.notes[i]);
            y += th;
        }
    }

    if (verts.empty())
        return;

    SubmitOverlay(device, verts);
}

// A progress screen: the title, a bar and a status line in the middle of a black target (the virtual geometry's bake,
// pt_capture.cpp)
void pt::MaterialOverrides::DrawProgress(IDirect3DDevice9* device, std::string_view title, float fraction, std::string_view status)
{
    if (!device || !EnsureFontTexture(device))
        return;
    D3DVIEWPORT9 vp{};
    if (FAILED(device->GetViewport(&vp)) || vp.Width < 320 || vp.Height < 200)
        return;
    const float scale = std::clamp(static_cast<float>(vp.Height) / 540.0f, 1.0f, 4.0f);
    const float w = static_cast<float>(vp.Width), h = static_cast<float>(vp.Height);
    const float barW = std::min(w * 0.5f, 640.0f * scale), barH = 10.0f * scale;
    const float barX = (w - barW) * 0.5f, barY = h * 0.5f;
    const auto centred = [&](std::string_view text, float textScale) { return (w - 8.0f * textScale * static_cast<float>(text.size())) * 0.5f; };
    std::vector<OverlayVert> verts;
    verts.reserve(2048);
    PushText(verts, centred(title, scale * 1.5f), barY - 30.0f * scale, scale * 1.5f, 0xFFFFFFFFu, title);
    PushRect(verts, barX, barY, barW, barH, 0x50FFFFFFu);
    PushRect(verts, barX, barY, barW * std::clamp(fraction, 0.0f, 1.0f), barH, 0xFFE0E0E0u);
    std::string line(status.substr(0, 72));
    PushText(verts, centred(line, scale), barY + barH + 12.0f * scale, scale, 0xFFA0A0A0u, line);
    SubmitOverlay(device, verts);
}

void pt::MaterialOverrides::DrawTextLine(IDirect3DDevice9* device, float x, float y, float scale, uint32_t color, std::string_view text)
{
    if (!device || text.empty() || !EnsureFontTexture(device))
        return;
    std::vector<OverlayVert> verts;
    verts.reserve(text.size() * 6);
    PushText(verts, x, y, scale, color, text);
    if (!verts.empty())
        SubmitOverlay(device, verts);
}

void pt::MaterialOverrides::OnDeviceLost()
{
    if (g_stateBlock)
    {
        g_stateBlock->Release();
        g_stateBlock = nullptr;
    }
    if (g_fontTex)
    {
        g_fontTex->Release();
        g_fontTex = nullptr;
    }
    g_fontDevice = nullptr;
}
