#include "stdafx.h"
#include "feature.hpp"

#include <bit>
#include <d3d9.h>
#include <utility>

// Adds 4096, 8192 and 16384 shadow resolutions above High, capped by the device's maximum texture size.
// The SM3 soft-shadow target grows to 1/8 of that (max 2048) but keeps the stock blur width: it is smoothed to the
// stock 256 footprint so the blur's 8 taps don't land on a sharper grid. With HDR the blur skipped pixels outside a
// coarse 128x128 edge map, which showed as boxes; the map is filled so every pixel is blurred.

namespace
{
    constexpr int32_t HighLevel = 2;
    constexpr int32_t MaxLevel  = 5;
    constexpr int32_t HighSize  = 2048;
    constexpr int32_t LowSize   = 512;    // level 0; each level doubles it

    struct SoftSizePair { const char* pattern; ptrdiff_t first; ptrdiff_t second; };
    constexpr SoftSizePair SoftSizePairs[] = {
        { "8B 10 6A 01 6A 01 68 00 01 00 00 68 00 01 00 00", 0x06, 0x0B },
        { "89 44 24 28 FF 92 2C 01 00 00 8B 44 24 24 8B 4C 24 2C 8B 54 24 20 50 51 68 00 01 00 00 68 00 01 00 00", 0x18, 0x1D },
        { "68 00 01 00 00 8D 84 24 A0 00 00 00 68 00 01 00 00", 0x00, 0x0C },
        { "8B 88 8C 00 00 00 68 00 01 00 00 68 00 01 00 00", 0x06, 0x0B },
        { "8B CE FF 92 2C 01 00 00 8B 44 24 24 8B 4C 24 2C 8B 54 24 20 50 51 68 00 01 00 00 68 00 01 00 00", 0x16, 0x1B },
        { "68 00 01 00 00 8D 84 24 9C 00 00 00 68 00 01 00 00", 0x00, 0x0C },
    };

    // SM3 without HDR half-texel offset uses 0.5/256 and 1 + 0.5/256
    constexpr const char* SoftHalfTexel = "C7 44 24 74 00 00 00 3B C7 44 24 78 00 40 80 3F";

    // Engine.LevelInfo.SM3S_DiskRadius multiplied by 1/256, below SM3 only: that path packs depth into two channels,
    // so its target cannot be smoothed and the disk follows the target instead
    constexpr const char* SoftDisk[] = {
        "D8 0D ? ? ? ? 8B 87 C0 07 00 00 D9 05 ? ? ? ? 6A 04 89 54 24 24 D8 C9",
    };

    // ps_2_0: the mean of four taps, at full precision since the target holds depth beyond 1
    constexpr DWORD kMeanOfFour[] =
    {
        0xFFFF0200,
        0x05000051, 0xA00F0000, 0x3E800000, 0x3E800000, 0x3E800000, 0x3E800000,
        0x0200001F, 0x80000000, 0xB0030000,
        0x0200001F, 0x80000000, 0xB0030001,
        0x0200001F, 0x80000000, 0xB0030002,
        0x0200001F, 0x80000000, 0xB0030003,
        0x0200001F, 0x90000000, 0xA00F0800,
        0x03000042, 0x800F0000, 0xB0E40000, 0xA0E40800,
        0x03000042, 0x800F0001, 0xB0E40001, 0xA0E40800,
        0x03000042, 0x800F0002, 0xB0E40002, 0xA0E40800,
        0x03000042, 0x800F0003, 0xB0E40003, 0xA0E40800,
        0x03000002, 0x800F0000, 0x80E40000, 0x80E40001,
        0x03000002, 0x800F0000, 0x80E40000, 0x80E40002,
        0x03000002, 0x800F0000, 0x80E40000, 0x80E40003,
        0x03000005, 0x800F0000, 0x80E40000, 0xA0E40000,
        0x02000001, 0x800F0800, 0x80E40000,
        0x0000FFFF,
    };

    constexpr int32_t StockSoftSize = 256;
    constexpr int32_t MaxSoftSize   = 2048;

    // FD3DRenderInterface
    constexpr ptrdiff_t RenderDevice   = 0x1A4;

    // UD3DRenderDevice
    constexpr ptrdiff_t ShadowColor    = 0x4C78;
    constexpr ptrdiff_t SoftTarget     = 0x4C04;
    constexpr ptrdiff_t EdgeMapSurface = 0x4BE4;   // 128x128, read by the HDR blur at stage 2
    constexpr ptrdiff_t ShadowWidth    = 0x4CBC;
    constexpr ptrdiff_t ShadowHeight   = 0x4CC0;
    constexpr ptrdiff_t Direct3DDevice = 0x4D3C;

    SafetyHookInline shSetSize{};
    SafetyHookInline shCreate{};
    SafetyHookInline shApplyLevel{};
    SafetyHookInline shDownsample{};
    SafetyHookMid    mhReleaseSoft{};
    SafetyHookInline shEdgeMap{};

    IDirect3DTexture9*     spare      = nullptr;   // ping-pong partner of the soft-shadow target
    IDirect3DPixelShader9* meanShader = nullptr;
    IDirect3DStateBlock9*  stateBlock = nullptr;

    int32_t pendingLevel = -1;   // while the menu's level function runs
    int32_t requested    = 0;
    int32_t softSize     = StockSoftSize;
    bool    bSoftSites   = false;
    UINT    logged       = 0;
    float   softTexel    = 1.0f / StockSoftSize;

    uintptr_t softSizeAt[std::size(SoftSizePairs) * 2]{};
    uintptr_t softDiskAt[std::size(SoftDisk)]{};
    uintptr_t softHalfTexelAt = 0;

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    bool WriteDword(uintptr_t at, uint32_t value)
    {
        auto target = reinterpret_cast<void*>(at);

        DWORD previous = 0;
        if (!VirtualProtect(target, sizeof(value), PAGE_EXECUTE_READWRITE, &previous))
            return false;

        *reinterpret_cast<uint32_t*>(at) = value;

        VirtualProtect(target, sizeof(value), previous, &previous);
        FlushInstructionCache(GetCurrentProcess(), target, sizeof(value));
        return true;
    }

    uint32_t Bits(float value)
    {
        return std::bit_cast<uint32_t>(value);
    }

    bool FindSoftShadowSites()
    {
        for (size_t i = 0; i < std::size(SoftSizePairs); ++i)
        {
            auto pattern = hook::pattern(SoftSizePairs[i].pattern);
            if (pattern.size() != 1)
                return false;
            softSizeAt[i * 2]     = reinterpret_cast<uintptr_t>(pattern.get_first(SoftSizePairs[i].first));
            softSizeAt[i * 2 + 1] = reinterpret_cast<uintptr_t>(pattern.get_first(SoftSizePairs[i].second));
        }

        for (size_t i = 0; i < std::size(SoftDisk); ++i)
        {
            auto pattern = hook::pattern(SoftDisk[i]);
            if (pattern.size() != 1 || **pattern.get_first<const float*>(2) != 1.0f / StockSoftSize)
                return false;
            softDiskAt[i] = reinterpret_cast<uintptr_t>(pattern.get_first(0));
        }

        auto halfTexel = hook::pattern(SoftHalfTexel);
        if (halfTexel.size() != 1)
            return false;
        softHalfTexelAt = reinterpret_cast<uintptr_t>(halfTexel.get_first(0));
        return true;
    }

    bool PatchSoftShadowSize(int32_t softSize)
    {
        softTexel = 1.0f / static_cast<float>(softSize);

        bool written = true;
        for (auto at : softSizeAt)
            written = written && WriteDword(at + 1, static_cast<uint32_t>(softSize));
        for (auto at : softDiskAt)
            written = written && WriteDword(at + 2, reinterpret_cast<uintptr_t>(&softTexel));
        written = written &&
            WriteDword(softHalfTexelAt + 4, Bits(0.5f * softTexel)) &&
            WriteDword(softHalfTexelAt + 8 + 4, Bits(1.0f + 0.5f * softTexel));
        return written;
    }

    void SetSoftShadowSize(int32_t wanted)
    {
        if (wanted == softSize)
            return;

        if (!bSoftSites)
        {
            spdlog::error("ShadowResolution: unexpected bytes at the soft-shadow target's sites, left at 256");
            return;
        }

        if (!PatchSoftShadowSize(wanted))
        {
            spdlog::error("ShadowResolution: could not write the soft-shadow target's size; it may be half applied");
            return;
        }

        softSize = wanted;
        spdlog::info("ShadowResolution: Shader Model 3.0 soft-shadow target {}x{}", softSize, softSize);
    }

    template <typename T>
    void Drop(T*& object)
    {
        if (object)
            object->Release();
        object = nullptr;
    }

    void ReleaseSoftResources()
    {
        Drop(spare);
        Drop(meanShader);
        Drop(stateBlock);
    }

    bool EnsureSoftResources(IDirect3DDevice9* device, const D3DSURFACE_DESC& target)
    {
        D3DSURFACE_DESC have{};
        if (spare && SUCCEEDED(spare->GetLevelDesc(0, &have)) && have.Width == target.Width && have.Format == target.Format)
            return true;

        ReleaseSoftResources();
        bool ok = SUCCEEDED(device->CreateTexture(target.Width, target.Height, 1, D3DUSAGE_RENDERTARGET, target.Format,
            D3DPOOL_DEFAULT, &spare, nullptr));
        ok = ok && SUCCEEDED(device->CreatePixelShader(kMeanOfFour, &meanShader));
        ok = ok && SUCCEEDED(device->CreateStateBlock(D3DSBT_ALL, &stateBlock));
        if (!ok)
            ReleaseSoftResources();
        return ok;
    }

    struct TapVertex
    {
        float x, y, z, rhw;
        float uv[4][2];
    };

    // The mean of the four diagonal neighbors step texels away, into target
    void MeanOfFour(IDirect3DDevice9* device, IDirect3DTexture9* target, IDirect3DTexture9* source, UINT size, float step)
    {
        IDirect3DSurface9* surface = nullptr;
        if (FAILED(target->GetSurfaceLevel(0, &surface)))
            return;
        device->SetRenderTarget(0, surface);
        surface->Release();
        device->SetTexture(0, source);

        const float s = static_cast<float>(size);
        const float d = step / s;
        const float taps[4][2] = { { d, d }, { d, -d }, { -d, d }, { -d, -d } };
        const float corner[4][4] = { { -0.5f, -0.5f, 0, 0 }, { s - 0.5f, -0.5f, 1, 0 }, { -0.5f, s - 0.5f, 0, 1 }, { s - 0.5f, s - 0.5f, 1, 1 } };

        TapVertex quad[4]{};
        for (int c = 0; c < 4; c++)
        {
            quad[c].x = corner[c][0];
            quad[c].y = corner[c][1];
            quad[c].rhw = 1.0f;
            for (int t = 0; t < 4; t++)
            {
                quad[c].uv[t][0] = corner[c][2] + taps[t][0];
                quad[c].uv[t][1] = corner[c][3] + taps[t][1];
            }
        }
        device->DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, quad, sizeof(TapVertex));
    }

    // Same-size passes at 1, 2, ... k/2 texels widen each texel to the area one stock 256 texel covers, k times as many
    // texels on the larger target
    void SmoothSoftTarget(uint8_t* renderDevice)
    {
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto target = Field<IDirect3DTexture9*>(renderDevice, SoftTarget);
        D3DSURFACE_DESC desc{};
        if (!device || !target || FAILED(target->GetLevelDesc(0, &desc)) || desc.Width <= StockSoftSize ||
            device->TestCooperativeLevel() != D3D_OK || !EnsureSoftResources(device, desc))
            return;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
            return;
        device->GetDepthStencilSurface(&savedDepth);
        stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        device->SetRenderState(D3DRS_ALPHABLENDENABLE, FALSE);
        device->SetRenderState(D3DRS_ALPHATESTENABLE, FALSE);
        device->SetRenderState(D3DRS_ZENABLE, D3DZB_FALSE);
        device->SetRenderState(D3DRS_ZWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_STENCILENABLE, FALSE);
        device->SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
        device->SetRenderState(D3DRS_FILLMODE, D3DFILL_SOLID);
        device->SetRenderState(D3DRS_COLORWRITEENABLE, 0x0000000F);
        device->SetRenderState(D3DRS_FOGENABLE, FALSE);
        device->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);
        device->SetRenderState(D3DRS_CLIPPLANEENABLE, 0);
        device->SetRenderState(D3DRS_SRGBWRITEENABLE, 0);
        device->SetRenderState(D3DRS_WRAP0, 0);
        device->SetSamplerState(0, D3DSAMP_MINFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MAGFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MIPFILTER, D3DTEXF_NONE);
        device->SetSamplerState(0, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
        device->SetSamplerState(0, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
        device->SetSamplerState(0, D3DSAMP_SRGBTEXTURE, 0);
        device->SetVertexShader(nullptr);
        device->SetFVF(D3DFVF_XYZRHW | D3DFVF_TEX4);
        device->SetPixelShader(meanShader);

        IDirect3DTexture9* from = target;
        IDirect3DTexture9* to = spare;
        for (UINT d = 1; d < desc.Width / StockSoftSize; d *= 2)
        {
            MeanOfFour(device, to, from, desc.Width, static_cast<float>(d));
            std::swap(from, to);
        }

        // An odd number of passes leaves the result in the spare
        if (from == spare)
        {
            IDirect3DSurface9* src = nullptr;
            IDirect3DSurface9* dst = nullptr;
            if (SUCCEEDED(spare->GetSurfaceLevel(0, &src)) && SUCCEEDED(target->GetSurfaceLevel(0, &dst)))
                device->StretchRect(src, nullptr, dst, nullptr, D3DTEXF_NONE);
            Drop(src);
            Drop(dst);
        }

        // Render target first, since it resets the viewport
        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
    }

    // Both SM3 soft-shadow paths fill the target here, before the glow and the blur read it
    void __fastcall Downsample(uint8_t* renderInterface, void*, int a, int b, int c, int d, int w, int h, int e, int f)
    {
        shDownsample.thiscall<void>(renderInterface, a, b, c, d, w, h, e, f);
        SmoothSoftTarget(Field<uint8_t*>(renderInterface, RenderDevice));
    }

    void __fastcall EdgeMap(uint8_t* renderInterface, void*, int size, int unused)
    {
        shEdgeMap.thiscall<void>(renderInterface, size, unused);

        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto surface = Field<IDirect3DSurface9*>(renderDevice, EdgeMapSurface);
        if (device && surface)
            device->ColorFill(surface, nullptr, D3DCOLOR_ARGB(255, 255, 255, 255));
    }

    // The target is released before a device reset; the spare goes with it
    void ReleaseSoftTarget(SafetyHookContext&)
    {
        ReleaseSoftResources();
    }

    void __fastcall ApplyShadowLevel(void* handler, void*, int level)
    {
        pendingLevel = level;
        shApplyLevel.thiscall<void>(handler, level > HighLevel && level <= MaxLevel ? HighLevel : level);
        pendingLevel = -1;
    }

    void __fastcall SetShadowBufferSize(uint8_t* renderDevice, void*, int width, int)
    {
        int32_t size = width;
        if (pendingLevel > HighLevel && pendingLevel <= MaxLevel && width == HighSize)
            size = LowSize << pendingLevel;
        requested = size;

        D3DCAPS9 caps{};
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        if (device && SUCCEEDED(device->GetDeviceCaps(&caps)))
            size = std::min({ size, static_cast<int32_t>(caps.MaxTextureWidth), static_cast<int32_t>(caps.MaxTextureHeight) });

        SetSoftShadowSize(std::clamp(size / 8, StockSoftSize, MaxSoftSize));
        shSetSize.thiscall<void>(renderDevice, size, size);
    }

    void __fastcall CreateShadowBuffer(uint8_t* renderDevice, void*)
    {
        shCreate.thiscall<void>(renderDevice);

        D3DSURFACE_DESC desc{};
        auto color = Field<IDirect3DTexture9*>(renderDevice, ShadowColor);
        if (!color || FAILED(color->GetLevelDesc(0, &desc)))
        {
            spdlog::error("ShadowResolution: no shadow buffer after creating it at {}x{}",
                Field<int32_t>(renderDevice, ShadowWidth), Field<int32_t>(renderDevice, ShadowHeight));
            return;
        }

        if (desc.Width != logged)
        {
            logged = desc.Width;
            spdlog::info("ShadowResolution: shadow buffer {}x{} (asked {})", desc.Width, desc.Height, requested);
        }
    }
}

FEATURE(PreInit, ShadowResolution)
{
    auto setSize    = hook::pattern("8B 44 24 04 8B 54 24 08 89 81 BC 4C 00 00 89 91 C0 4C 00 00");
    auto create     = hook::pattern("56 8B F1 8A 86 62 4C 00 00 84 C0 8B 86 3C 4D 00 00");
    auto applyLevel = hook::pattern("53 8B D9 8B 43 14 8B 48 04 85 C9 56");
    if (setSize.size() != 1 || create.size() != 1 || applyLevel.size() != 1)
    {
        spdlog::error("ShadowResolution: pattern not found, not installed");
        return;
    }

    bSoftSites = FindSoftShadowSites();

    shSetSize    = safetyhook::create_inline(setSize.get_first(0), SetShadowBufferSize);
    shCreate     = safetyhook::create_inline(create.get_first(0), CreateShadowBuffer);
    shApplyLevel = safetyhook::create_inline(applyLevel.get_first(0), ApplyShadowLevel);

    if (!shSetSize || !shCreate || !shApplyLevel)
    {
        spdlog::error("ShadowResolution: a hook failed to install, none installed");
        shSetSize    = {};
        shCreate     = {};
        shApplyLevel = {};
        return;
    }

    auto downsample  = hook::pattern("83 EC 50 56 8B F1 8B 8E A4 01 00 00 E8 ? ? ? ? 8B 86 A4 01 00 00 8B 88 A0 70 00 00 89 88 E0 56 00 00 8B 90 1C 76 00 00 89 90 E8 56 00 00 8B 86 A4 01 00 00 8B 88 A8 75 00 00");
    auto releaseSoft = hook::pattern("8B 86 04 4C 00 00 3B C7 74 0C 8B 08 50 FF 51 08 89 BE 04 4C 00 00");
    if (bSoftSites && downsample.size() == 1 && releaseSoft.size() == 1)
    {
        mhReleaseSoft = safetyhook::create_mid(releaseSoft.get_first(0), ReleaseSoftTarget);
        if (mhReleaseSoft)
            shDownsample = safetyhook::create_inline(downsample.get_first(0), Downsample);
    }
    if (bSoftSites && !shDownsample)
    {
        spdlog::error("ShadowResolution: soft-shadow smoothing not installed, target stays 256");
        mhReleaseSoft = {};
        bSoftSites = false;
    }

    auto edgeMap = hook::pattern("81 EC 8C 00 00 00 55 57 8B F9 8B 8F A4 01 00 00 E8 ? ? ? ? 8B 87 A4 01 00 00 8B 88 A0 70 00 00");
    if (edgeMap.size() == 1)
        shEdgeMap = safetyhook::create_inline(edgeMap.get_first(0), EdgeMap);
    if (!shEdgeMap)
        spdlog::error("ShadowResolution: soft-shadow edge map not filled, the HDR blur keeps its boxes");

    spdlog::info("ShadowResolution: video menu levels 3-5 = 4096 / 8192 / 16384{}",
        bSoftSites ? "" : "; soft-shadow sites not as expected, target stays 256");
}
