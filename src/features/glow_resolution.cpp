#include "stdafx.h"
#include "feature.hpp"
#include "pathtracing/pathtracing.hpp"

#include <cstring>
#include <d3d9.h>

// The stock glow chains start at 256, which looks blocky at high resolutions. These start at the power of two
// at or above 0.4x the screen width (256..2048), with extra same-size passes so each level keeps the stock blur.

constexpr bool bGlowResolution = true;

namespace
{
    constexpr UINT StockSize = 256;
    constexpr UINT MaxSize   = 2048;
    constexpr float StockWidthRatio = 256.0f / 640.0f;
    constexpr int Levels = 4;

    // Stock weights of the 256 / 128 / 64 / 32 levels in the sum
    constexpr float Weights[Levels][4] =
    {
        { 0.10f, 0.10f, 0.10f, 0.10f },
        { 0.40f, 0.40f, 0.40f, 0.40f },
        { 0.35f, 0.35f, 0.35f, 0.35f },
        { 0.15f, 0.15f, 0.15f, 0.15f },
    };

    // The chain builder's five levels, 256 to 16
    constexpr int ChainLevels = 5;

    // Stock weights of the scene glow's 256 / 128 / 64 / 32 levels, added over the scene
    constexpr float SceneGlowWeights[Levels][4] =
    {
        { 1.0f, 1.0f, 1.0f, 1.0f },
        { 1.0f, 1.0f, 1.0f, 1.0f },
        { 1.0f, 1.0f, 1.0f, 1.0f },
        { 0.5f, 0.5f, 0.5f, 0.5f },
    };

    // FD3DRenderInterface
    constexpr ptrdiff_t RenderDevice = 0x1A4;
    constexpr ptrdiff_t ViewportX    = 0x1C0;   // as last set, x y w h
    constexpr ptrdiff_t ViewportY    = 0x1C4;
    constexpr ptrdiff_t ViewportW    = 0x1C8;
    constexpr ptrdiff_t ViewportH    = 0x1CC;

    // UD3DRenderDevice
    constexpr ptrdiff_t GlowWidth      = 0x4B9C;   // GlowTexture is the scene size, its viewport part is the glow
    constexpr ptrdiff_t GlowHeight     = 0x4BA0;
    constexpr ptrdiff_t GlowTexture    = 0x4BA4;
    constexpr ptrdiff_t Direct3DDevice = 0x4D3C;
    constexpr ptrdiff_t AverageShader  = 0x7298;   // ps_1_1, the mean of four taps
    constexpr ptrdiff_t SumShader      = 0x7334;   // ps_1_1, four levels weighted by c0..c3
    constexpr ptrdiff_t PixelShaders   = 0x7294;   // PS[i] at +4i
    constexpr ptrdiff_t TextureBindings = 0x5690;  // the engine's record of the stage textures
    constexpr ptrdiff_t ToneMapping    = 0x4D4D;   // byte

    // Stock taps of the HDR bloom's level 0: across into a strip, then down it (uv)
    constexpr float HdrAcross[4][2] = { { -0.00125f, 0.0f }, { -0.000625f, 0.0f }, { 0.000625f, 0.0f }, { 0.00125f, 0.0f } };
    constexpr float HdrDown[4][2]   = { { 0.0f, -1.0f / 300.0f }, { 0.0f, -1.0f / 600.0f }, { 0.0f, 1.0f / 600.0f }, { 0.0f, 1.0f / 300.0f } };

    // Its sum's taps, this many stock texels out, and four times the stock per-tap weights since each tap texture
    // holds the mean of four
    constexpr float HdrSpread[Levels] = { 0.35f, 0.4f, 0.8f, 1.0f };
    constexpr float HdrWeights[Levels][4] =
    {
        { 0.8f, 0.8f, 0.8f, 0.8f },
        { 1.2f, 1.2f, 1.2f, 1.2f },
        { 1.2f, 1.2f, 1.2f, 1.2f },
        { 1.2f, 1.2f, 1.2f, 1.2f },
    };

    // ps_2_0: the four stages weighted by c0..c3. The stock sum is ps_3_0 and weights above 1 do not fit ps_1_x.
    constexpr DWORD kWeightedSum[] =
    {
        0xFFFF0200,
        0x0200001F, 0x80000000, 0xB0030000,
        0x0200001F, 0x90000000, 0xA00F0800,
        0x0200001F, 0x90000000, 0xA00F0801,
        0x0200001F, 0x90000000, 0xA00F0802,
        0x0200001F, 0x90000000, 0xA00F0803,
        0x03000042, 0x800F0000, 0xB0E40000, 0xA0E40800,
        0x03000042, 0x800F0001, 0xB0E40000, 0xA0E40801,
        0x03000042, 0x800F0002, 0xB0E40000, 0xA0E40802,
        0x03000042, 0x800F0003, 0xB0E40000, 0xA0E40803,
        0x03000005, 0x800F0000, 0x80E40000, 0xA0E40000,
        0x04000004, 0x800F0000, 0x80E40001, 0xA0E40001, 0x80E40000,
        0x04000004, 0x800F0000, 0x80E40002, 0xA0E40002, 0x80E40000,
        0x04000004, 0x800F0000, 0x80E40003, 0xA0E40003, 0x80E40000,
        0x02000001, 0x800F0800, 0x80E40000,
        0x0000FFFF,
    };

    // The same sum times the exposure in stage 5, as the stock sum does with tone mapping on
    constexpr DWORD kExposedSum[] =
    {
        0xFFFF0200,
        0x0200001F, 0x80000000, 0xB0030000,
        0x0200001F, 0x90000000, 0xA00F0800,
        0x0200001F, 0x90000000, 0xA00F0801,
        0x0200001F, 0x90000000, 0xA00F0802,
        0x0200001F, 0x90000000, 0xA00F0803,
        0x0200001F, 0x90000000, 0xA00F0805,
        0x03000042, 0x800F0000, 0xB0E40000, 0xA0E40800,
        0x03000042, 0x800F0001, 0xB0E40000, 0xA0E40801,
        0x03000042, 0x800F0002, 0xB0E40000, 0xA0E40802,
        0x03000042, 0x800F0003, 0xB0E40000, 0xA0E40803,
        0x03000005, 0x800F0000, 0x80E40000, 0xA0E40000,
        0x04000004, 0x800F0000, 0x80E40001, 0xA0E40001, 0x80E40000,
        0x04000004, 0x800F0000, 0x80E40002, 0xA0E40002, 0x80E40000,
        0x04000004, 0x800F0000, 0x80E40003, 0xA0E40003, 0x80E40000,
        0x03000042, 0x800F0001, 0xB0E40000, 0xA0E40805,
        0x03000005, 0x800F0000, 0x80E40000, 0x80000001,
        0x02000001, 0x800F0800, 0x80E40000,
        0x0000FFFF,
    };

    using CompositeFn = void(__fastcall*)(uint8_t* renderInterface, void*);
    CompositeFn   g_composite = nullptr;
    SafetyHookMid g_releaseTargets{};

    // Level 0 at the chain size; each smaller level has a second texture to blur back and forth
    IDirect3DTexture9*    g_level0 = nullptr;
    IDirect3DTexture9*    g_ping[Levels - 1] = {};
    IDirect3DTexture9*    g_pong[Levels - 1] = {};
    IDirect3DStateBlock9* g_stateBlock = nullptr;
    UINT g_size = 0;
    UINT g_maxSize = 0;
    UINT g_loggedSize = 0;

    // The stock chain builder's output on the finer grid
    struct FineChain
    {
        const char* name;
        IDirect3DTexture9* targets[ChainLevels][2] = {};
        IDirect3DTexture9* result[ChainLevels] = {};
        IDirect3DTexture9* copy = nullptr;   // level 3 is read after the add-back changes it
        IDirect3DStateBlock9* stateBlock = nullptr;
        UINT size = 0;
        UINT loggedSize = 0;
        bool ready = false;
    };

    using ChainFn = void(__fastcall*)(uint8_t* renderInterface, void*, int w, int h, int first, int rest,
        const float* constants, int count, int addBack);
    using CombineFn = void(__fastcall*)(uint8_t* renderInterface, void*, IDirect3DBaseTexture9** textures, const float* constants);

    SafetyHookInline g_sceneChain{};
    FineChain g_sceneGlow{ "scene glow" };

    ChainFn   g_chain = nullptr;
    CombineFn g_combine = nullptr;
    FineChain g_night{ "night vision" };

    FineChain g_hdr{ "HDR bloom" };
    SafetyHookMid          g_hdrFinal{};
    IDirect3DTexture9*     g_hdrStrip = nullptr;            // level 0's first pass, chain size wide and scene high
    IDirect3DTexture9*     g_hdrTaps[Levels] = {};          // each level's four taps, at the chain size
    IDirect3DTexture9*     g_hdrBloom = nullptr;            // their weighted sum, in place of the stock 256 one
    IDirect3DPixelShader9* g_hdrSumShader = nullptr;
    IDirect3DPixelShader9* g_hdrExposedShader = nullptr;
    UINT g_hdrStripHeight = 0;

    template <typename T>
    T& Field(uint8_t* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<T*>(object + offset);
    }

    template <typename T>
    void Drop(T*& object)
    {
        if (object)
            object->Release();
        object = nullptr;
    }

    void ReleaseAll()
    {
        Drop(g_level0);
        for (auto& texture : g_ping) Drop(texture);
        for (auto& texture : g_pong) Drop(texture);
        Drop(g_stateBlock);
        g_size = 0;
    }

    void Release(FineChain& chain)
    {
        for (auto& pair : chain.targets)
            for (auto& texture : pair)
                Drop(texture);
        for (auto& texture : chain.result)
            texture = nullptr;
        Drop(chain.copy);
        Drop(chain.stateBlock);
        chain.size = 0;
        chain.ready = false;
    }

    void ReleaseHdr()
    {
        Release(g_hdr);
        Drop(g_hdrStrip);
        for (auto& texture : g_hdrTaps)
            Drop(texture);
        Drop(g_hdrBloom);
        Drop(g_hdrSumShader);
        Drop(g_hdrExposedShader);
        g_hdrStripHeight = 0;
    }

    UINT ChainSize(IDirect3DDevice9* device, int width)
    {
        if (g_maxSize == 0)
        {
            D3DCAPS9 caps{};
            g_maxSize = SUCCEEDED(device->GetDeviceCaps(&caps)) ? std::min<UINT>({ MaxSize, caps.MaxTextureWidth, caps.MaxTextureHeight }) : StockSize;
        }

        UINT size = StockSize;
        while (size < width * StockWidthRatio && size * 2 <= g_maxSize)
            size *= 2;
        return size;
    }

    bool CreateTarget(IDirect3DDevice9* device, UINT size, IDirect3DTexture9*& texture)
    {
        return SUCCEEDED(device->CreateTexture(size, size, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &texture, nullptr));
    }

    bool EnsureResources(IDirect3DDevice9* device, UINT size)
    {
        if (g_size == size)
            return true;

        ReleaseAll();
        bool ok = CreateTarget(device, size, g_level0);
        for (int i = 0; ok && i < Levels - 1; i++)
            ok = CreateTarget(device, size >> (i + 1), g_ping[i]) && CreateTarget(device, size >> (i + 1), g_pong[i]);
        ok = ok && SUCCEEDED(device->CreateStateBlock(D3DSBT_ALL, &g_stateBlock));
        if (!ok)
        {
            ReleaseAll();
            return false;
        }

        g_size = size;
        if (g_loggedSize != size)
        {
            spdlog::info("GlowResolution: glow chain {} -> {} (stock 256 -> 32)", size, size >> (Levels - 1));
            g_loggedSize = size;
        }
        return true;
    }

    bool Ensure(FineChain& chain, IDirect3DDevice9* device, UINT size)
    {
        if (chain.size == size)
            return true;

        Release(chain);
        bool ok = CreateTarget(device, size, chain.targets[0][0]);
        for (int i = 1; ok && i < ChainLevels; i++)
            ok = CreateTarget(device, size >> i, chain.targets[i][0]) && CreateTarget(device, size >> i, chain.targets[i][1]);
        ok = ok && CreateTarget(device, size >> 3, chain.copy);
        ok = ok && SUCCEEDED(device->CreateStateBlock(D3DSBT_ALL, &chain.stateBlock));
        if (!ok)
        {
            Release(chain);
            return false;
        }

        chain.size = size;
        if (chain.loggedSize != size)
        {
            spdlog::info("GlowResolution: {} chain {} -> {} (stock 256 -> 16)", chain.name, size, size >> (ChainLevels - 1));
            chain.loggedSize = size;
        }
        return true;
    }

    bool EnsureHdr(IDirect3DDevice9* device, UINT size, UINT height)
    {
        if (g_hdr.size == size && g_hdrStripHeight == height && g_hdrBloom)
            return true;

        ReleaseHdr();
        bool ok = Ensure(g_hdr, device, size);
        ok = ok && SUCCEEDED(device->CreateTexture(size, height, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &g_hdrStrip, nullptr));
        for (int i = 0; ok && i < Levels; i++)
            ok = CreateTarget(device, size, g_hdrTaps[i]);
        ok = ok && CreateTarget(device, size, g_hdrBloom);
        ok = ok && SUCCEEDED(device->CreatePixelShader(kWeightedSum, &g_hdrSumShader));
        ok = ok && SUCCEEDED(device->CreatePixelShader(kExposedSum, &g_hdrExposedShader));
        if (!ok)
        {
            ReleaseHdr();
            return false;
        }

        g_hdrStripHeight = height;
        return true;
    }

    void SetInvariantState(IDirect3DDevice9* device)
    {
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

        for (DWORD s = 0; s < 4; s++)
        {
            device->SetRenderState(static_cast<D3DRENDERSTATETYPE>(D3DRS_WRAP0 + s), 0);
            device->SetSamplerState(s, D3DSAMP_MINFILTER, D3DTEXF_LINEAR);
            device->SetSamplerState(s, D3DSAMP_MAGFILTER, D3DTEXF_LINEAR);
            device->SetSamplerState(s, D3DSAMP_MIPFILTER, D3DTEXF_NONE);
            device->SetSamplerState(s, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
            device->SetSamplerState(s, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
            device->SetSamplerState(s, D3DSAMP_SRGBTEXTURE, 0);
        }

        device->SetVertexShader(nullptr);
        device->SetFVF(D3DFVF_XYZRHW | D3DFVF_TEX4);
    }

    struct Vertex
    {
        float x, y, z, rhw;
        float uv[4][2];
    };

    // Pre-transformed quad; pixel centres sample the matching uv point, each set moved by its tap offset
    void DrawQuad(IDirect3DDevice9* device, float x, float y, float w, float h,
        float u0, float v0, float u1, float v1, const float (&taps)[4][2])
    {
        const float corner[4][4] =
        {
            { x - 0.5f,     y - 0.5f,     u0, v0 },
            { x + w - 0.5f, y - 0.5f,     u1, v0 },
            { x - 0.5f,     y + h - 0.5f, u0, v1 },
            { x + w - 0.5f, y + h - 0.5f, u1, v1 },
        };

        Vertex quad[4]{};
        for (int c = 0; c < 4; c++)
        {
            quad[c] = { corner[c][0], corner[c][1], 0.0f, 1.0f };
            for (int t = 0; t < 4; t++)
            {
                quad[c].uv[t][0] = corner[c][2] + taps[t][0];
                quad[c].uv[t][1] = corner[c][3] + taps[t][1];
            }
        }
        device->DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, quad, sizeof(Vertex));
    }

    // The mean of four diagonal taps dx, dy apart from each pixel's point in the source
    void Average(IDirect3DDevice9* device, IDirect3DTexture9* target, UINT size, IDirect3DTexture9* source,
        float u0, float v0, float u1, float v1, float dx, float dy)
    {
        IDirect3DSurface9* surface = nullptr;
        if (FAILED(target->GetSurfaceLevel(0, &surface)))
            return;
        device->SetRenderTarget(0, surface);
        surface->Release();

        for (DWORD s = 0; s < 4; s++)
            device->SetTexture(s, source);

        const float taps[4][2] = { { -dx, -dy }, { dx, -dy }, { -dx, dy }, { dx, dy } };
        DrawQuad(device, 0.0f, 0.0f, static_cast<float>(size), static_cast<float>(size), u0, v0, u1, v1, taps);
    }

    void SetAdditive(IDirect3DDevice9* device, BOOL enable)
    {
        device->SetRenderState(D3DRS_ALPHABLENDENABLE, enable);
        device->SetRenderState(D3DRS_SRCBLEND, D3DBLEND_ONE);
        device->SetRenderState(D3DRS_DESTBLEND, D3DBLEND_ONE);
        device->SetRenderState(D3DRS_BLENDOP, D3DBLENDOP_ADD);
        device->SetRenderState(D3DRS_SEPARATEALPHABLENDENABLE, FALSE);
    }

    // Same-size passes that make a level's blur reach k times as many texels, the stock reach on a k times finer grid.
    // The first pass reads source; the rest alternate between a and b, so source survives unless it is b.
    IDirect3DTexture9* Widen(IDirect3DDevice9* device, IDirect3DTexture9* source, IDirect3DTexture9* a, IDirect3DTexture9* b,
        UINT level, UINT scale)
    {
        IDirect3DTexture9* from = source;
        for (UINT d = 1; d < scale; d *= 2)
        {
            const float step = static_cast<float>(d) / level;
            Average(device, a, level, from, 0.0f, 0.0f, 1.0f, 1.0f, step, step);
            from = a;
            std::swap(a, b);
        }
        return from;
    }

    // The glow pass's chain and sum on the finer grid
    bool Run(uint8_t* renderInterface)
    {
        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto glow = Field<IDirect3DTexture9*>(renderDevice, GlowTexture);
        auto average = Field<IDirect3DPixelShader9*>(renderDevice, AverageShader);
        auto sum = Field<IDirect3DPixelShader9*>(renderDevice, SumShader);
        const int glowWidth = Field<int>(renderDevice, GlowWidth);
        const int glowHeight = Field<int>(renderDevice, GlowHeight);
        const int x = Field<int>(renderInterface, ViewportX);
        const int y = Field<int>(renderInterface, ViewportY);
        const int w = Field<int>(renderInterface, ViewportW);
        const int h = Field<int>(renderInterface, ViewportH);

        if (!device || !glow || !average || !sum || glowWidth <= 0 || glowHeight <= 0 || w <= 0 || h <= 0)
            return false;

        const UINT size = ChainSize(device, w);
        if (size <= StockSize || device->TestCooperativeLevel() != D3D_OK || !EnsureResources(device, size))
            return false;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
            return false;
        device->GetDepthStencilSurface(&savedDepth);
        g_stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        SetInvariantState(device);
        device->SetPixelShader(average);

        Average(device, g_level0, size, glow,
            static_cast<float>(x) / glowWidth, static_cast<float>(y) / glowHeight,
            static_cast<float>(x + w) / glowWidth, static_cast<float>(y + h) / glowHeight,
            1.0f / glowWidth, 1.0f / glowHeight);

        IDirect3DTexture9* levels[Levels] = { g_level0 };
        const UINT scale = size / StockSize;
        for (int i = 1; i < Levels; i++)
        {
            const UINT above = size >> (i - 1);
            const UINT level = size >> i;
            IDirect3DTexture9* current = g_ping[i - 1];
            IDirect3DTexture9* spare = g_pong[i - 1];

            Average(device, current, level, levels[i - 1], 0.0f, 0.0f, 1.0f, 1.0f, 1.0f / above, 1.0f / above);
            for (UINT d = 1; d < scale; d *= 2)
            {
                const float step = static_cast<float>(d) / level;
                Average(device, spare, level, current, 0.0f, 0.0f, 1.0f, 1.0f, step, step);
                std::swap(current, spare);
            }
            levels[i] = current;
        }

        device->SetRenderTarget(0, savedTarget);
        device->SetPixelShader(sum);
        device->SetPixelShaderConstantF(0, &Weights[0][0], Levels);
        for (DWORD s = 0; s < Levels; s++)
            device->SetTexture(s, levels[s]);
        const float none[4][2] = {};
        DrawQuad(device, static_cast<float>(x), static_cast<float>(y), static_cast<float>(w), static_cast<float>(h),
            0.0f, 0.0f, 1.0f, 1.0f, none);

        // Render target first, since it resets the viewport, then the game's remaining state
        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        g_stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        return true;
    }

    // Levels 1-4, each widened to the stock reach, then the stock add-back
    void BuildHalvings(FineChain& chain, IDirect3DDevice9* device, IDirect3DPixelShader9* average, IDirect3DPixelShader9* restShader,
        UINT size, bool addBack)
    {
        const UINT scale = size / StockSize;
        for (int i = 1; i < ChainLevels; i++)
        {
            const UINT above = size >> (i - 1);
            const UINT level = size >> i;
            device->SetPixelShader(restShader);
            Average(device, chain.targets[i][0], level, chain.result[i - 1], 0.0f, 0.0f, 1.0f, 1.0f, 1.0f / above, 1.0f / above);
            device->SetPixelShader(average);
            chain.result[i] = Widen(device, chain.targets[i][0], chain.targets[i][1], chain.targets[i][0], level, scale);
        }

        // The stock taps are bilinear on the coarse level, so on the finer grid the level is blurred first to the same reach
        for (int i = ChainLevels - 1; addBack && i >= 3; i--)
        {
            const UINT level = size >> i;
            IDirect3DTexture9* spare = chain.result[i] == chain.targets[i][0] ? chain.targets[i][1] : chain.targets[i][0];
            IDirect3DTexture9* last = i == 3 ? chain.copy : chain.result[i];

            device->SetPixelShader(average);
            IDirect3DTexture9* blurred = Widen(device, chain.result[i], spare, last, level, scale);

            const float half = 0.5f * scale / level;
            device->SetPixelShader(restShader);
            SetAdditive(device, TRUE);
            Average(device, chain.result[i - 1], level * 2, blurred, 0.0f, 0.0f, 1.0f, 1.0f, half, half);
            SetAdditive(device, FALSE);
        }
    }

    // The stock chain builder on the finer grid, from the viewport part of the glow texture
    bool BuildChain(FineChain& chain, uint8_t* renderInterface, int x, int y, int w, int h, int first, int rest,
        const float* constants, int count, bool addBack)
    {
        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto glow = Field<IDirect3DTexture9*>(renderDevice, GlowTexture);
        auto average = Field<IDirect3DPixelShader9*>(renderDevice, AverageShader);
        const int glowWidth = Field<int>(renderDevice, GlowWidth);
        const int glowHeight = Field<int>(renderDevice, GlowHeight);

        if (first < 0 || first >= 64 || rest < 0 || rest >= 64 || count < 0 || count > 8 || (count > 0 && !constants))
            return false;
        auto firstShader = Field<IDirect3DPixelShader9*>(renderDevice, PixelShaders + 4 * first);
        auto restShader = Field<IDirect3DPixelShader9*>(renderDevice, PixelShaders + 4 * rest);

        if (!device || !glow || !average || !firstShader || !restShader || glowWidth <= 0 || glowHeight <= 0 || w <= 0 || h <= 0)
            return false;

        const UINT size = ChainSize(device, w);
        if (size <= StockSize || device->TestCooperativeLevel() != D3D_OK || !Ensure(chain, device, size))
            return false;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
            return false;
        device->GetDepthStencilSurface(&savedDepth);
        chain.stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        SetInvariantState(device);

        if (count > 0)
            device->SetPixelShaderConstantF(0, constants, count);
        device->SetPixelShader(firstShader);
        Average(device, chain.targets[0][0], size, glow,
            static_cast<float>(x) / glowWidth, static_cast<float>(y) / glowHeight,
            static_cast<float>(x + w) / glowWidth, static_cast<float>(y + h) / glowHeight,
            1.0f / glowWidth, 1.0f / glowHeight);
        chain.result[0] = chain.targets[0][0];

        BuildHalvings(chain, device, average, restShader, size, addBack);

        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        chain.stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        return true;
    }

    void DrawTaps(IDirect3DDevice9* device, IDirect3DTexture9* target, UINT width, UINT height, IDirect3DTexture9* source,
        const float (&taps)[4][2])
    {
        IDirect3DSurface9* surface = nullptr;
        if (FAILED(target->GetSurfaceLevel(0, &surface)))
            return;
        device->SetRenderTarget(0, surface);
        surface->Release();

        for (DWORD s = 0; s < 4; s++)
            device->SetTexture(s, source);
        DrawQuad(device, 0.0f, 0.0f, static_cast<float>(width), static_cast<float>(height), 0.0f, 0.0f, 1.0f, 1.0f, taps);
    }

    // The HDR bloom's levels and per-level taps on the finer grid. Tone mapping changes only level 0's alpha, which
    // feeds the exposure through the stock chain, so nothing here depends on it.
    bool BuildHdrBloom(uint8_t* renderInterface)
    {
        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto glow = Field<IDirect3DTexture9*>(renderDevice, GlowTexture);
        auto average = Field<IDirect3DPixelShader9*>(renderDevice, AverageShader);
        auto subtract = Field<IDirect3DPixelShader9*>(renderDevice, PixelShaders + 4 * 2);
        const int glowWidth = Field<int>(renderDevice, GlowWidth);
        const int glowHeight = Field<int>(renderDevice, GlowHeight);

        if (!device || !glow || !average || !subtract || glowWidth <= 0 || glowHeight <= 0)
            return false;

        const UINT size = ChainSize(device, glowWidth);
        if (size <= StockSize || device->TestCooperativeLevel() != D3D_OK || !EnsureHdr(device, size, glowHeight))
            return false;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
            return false;
        device->GetDepthStencilSurface(&savedDepth);
        g_hdr.stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        SetInvariantState(device);

        device->SetPixelShader(average);
        DrawTaps(device, g_hdrStrip, size, glowHeight, glow, HdrAcross);
        DrawTaps(device, g_hdr.targets[0][0], size, size, g_hdrStrip, HdrDown);
        g_hdr.result[0] = g_hdr.targets[0][0];

        BuildHalvings(g_hdr, device, average, subtract, size, true);

        device->SetPixelShader(average);
        for (int i = 0; i < Levels; i++)
        {
            const float a = HdrSpread[i] / (StockSize >> i);
            const float diagonal[4][2] = { { a, a }, { a, -a }, { -a, a }, { -a, -a } };
            const float across[4][2] = { { 0.0f, a }, { a, 0.0f }, { -a, 0.0f }, { 0.0f, -a } };
            DrawTaps(device, g_hdrTaps[i], size, size, g_hdr.result[i], i % 2 ? across : diagonal);
        }

        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        g_hdr.stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        return true;
    }

    // Done at the final draw because the exposure is adapted after the chain call
    bool SumHdrBloom(IDirect3DDevice9* device, IDirect3DBaseTexture9* exposure)
    {
        IDirect3DSurface9* bloom = nullptr;
        if (FAILED(g_hdrBloom->GetSurfaceLevel(0, &bloom)))
            return false;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
        {
            bloom->Release();
            return false;
        }
        device->GetDepthStencilSurface(&savedDepth);
        g_hdr.stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        SetInvariantState(device);
        device->SetRenderTarget(0, bloom);
        bloom->Release();
        device->SetPixelShader(exposure ? g_hdrExposedShader : g_hdrSumShader);
        device->SetPixelShaderConstantF(0, &HdrWeights[0][0], Levels);
        for (DWORD s = 0; s < Levels; s++)
            device->SetTexture(s, g_hdrTaps[s]);
        if (exposure)
            device->SetTexture(5, exposure);   // with the engine's sampler state for it, as the stock sum reads it
        const float size = static_cast<float>(g_hdr.size);
        const float none[4][2] = {};
        DrawQuad(device, 0.0f, 0.0f, size, size, 0.0f, 0.0f, 1.0f, 1.0f, none);

        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        g_hdr.stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        return true;
    }

    // Adds the scene glow chain over the current render target and viewport with the stock weights
    bool RunSceneSum(uint8_t* renderInterface)
    {
        if (!g_sceneGlow.ready)
            return false;
        g_sceneGlow.ready = false;

        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        auto sum = Field<IDirect3DPixelShader9*>(renderDevice, SumShader);
        const int x = Field<int>(renderInterface, ViewportX);
        const int y = Field<int>(renderInterface, ViewportY);
        const int w = Field<int>(renderInterface, ViewportW);
        const int h = Field<int>(renderInterface, ViewportH);

        if (!device || !sum || w <= 0 || h <= 0 || g_sceneGlow.size == 0 || ChainSize(device, w) != g_sceneGlow.size ||
            device->TestCooperativeLevel() != D3D_OK)
            return false;

        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        if (FAILED(device->GetRenderTarget(0, &savedTarget)) || !savedTarget)
            return false;
        device->GetDepthStencilSurface(&savedDepth);
        g_sceneGlow.stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        SetInvariantState(device);
        SetAdditive(device, TRUE);

        device->SetRenderTarget(0, savedTarget);
        device->SetPixelShader(sum);
        device->SetPixelShaderConstantF(0, &SceneGlowWeights[0][0], Levels);
        for (DWORD s = 0; s < Levels; s++)
            device->SetTexture(s, g_sceneGlow.result[s]);
        const float none[4][2] = {};
        DrawQuad(device, static_cast<float>(x), static_cast<float>(y), static_cast<float>(w), static_cast<float>(h),
            0.0f, 0.0f, 1.0f, 1.0f, none);

        device->SetRenderTarget(0, savedTarget);
        device->SetDepthStencilSurface(savedDepth);
        g_sceneGlow.stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        return true;
    }

    // In place of the glow pass's call to the chain sum
    void __fastcall Composite_Hook(uint8_t* renderInterface, void* edx)
    {
        if (!Run(renderInterface))
            g_composite(renderInterface, edx);
    }

    // Slot 74: grabs the scene into the glow texture and builds the scene glow's chain
    void __fastcall SceneChain_Hook(uint8_t* renderInterface, void*, int w, int h)
    {
        g_sceneGlow.ready = false;
        g_sceneChain.thiscall<void>(renderInterface, w, h);

        // Stock shaders and add-back; the viewport is the scene again by now
        g_sceneGlow.ready = BuildChain(g_sceneGlow, renderInterface, Field<int>(renderInterface, ViewportX), Field<int>(renderInterface, ViewportY),
            Field<int>(renderInterface, ViewportW), Field<int>(renderInterface, ViewportH), 2, 2, nullptr, 0, true);
    }

    // In place of the scene glow's call to the chain sum. The glow texture may hold another grab by now, so the chain
    // was built with the stock one.
    void __fastcall SceneComposite_Hook(uint8_t* renderInterface, void* edx)
    {
        if (!RunSceneSum(renderInterface))
            g_composite(renderInterface, edx);
    }

    // Built here, before night vision draws its noise into the grab
    void __fastcall NightChain_Hook(uint8_t* renderInterface, void* edx, int w, int h, int first, int rest, const float* constants,
        int count, int addBack)
    {
        g_night.ready = false;
        const int x = Field<int>(renderInterface, ViewportX);
        const int y = Field<int>(renderInterface, ViewportY);
        const bool viewport = Field<int>(renderInterface, ViewportW) == w && Field<int>(renderInterface, ViewportH) == h;

        g_chain(renderInterface, edx, w, h, first, rest, constants, count, addBack);
        if (viewport)
            g_night.ready = BuildChain(g_night, renderInterface, x, y, w, h, first, rest, constants, count, addBack != 0);
    }

    // The stock uv offsets undo the stock chain's drift; ours has none, so only the half pixel remains
    void __fastcall NightCombine_Hook(uint8_t* renderInterface, void* edx, IDirect3DBaseTexture9** textures, const float* constants)
    {
        const int w = Field<int>(renderInterface, ViewportW);
        const int h = Field<int>(renderInterface, ViewportH);
        if (!g_night.ready || !g_night.result[2] || w <= 0 || h <= 0)
        {
            g_combine(renderInterface, edx, textures, constants);
            return;
        }
        g_night.ready = false;

        IDirect3DBaseTexture9* ours[4] = { g_night.result[0], g_night.result[1], g_night.result[2], textures[3] };
        float transforms[4][4];
        std::memcpy(transforms, constants, sizeof(transforms));
        for (int i = 0; i < 3; i++)
        {
            transforms[i][2] = 0.5f / w;
            transforms[i][3] = 1.0f + 0.5f / h;
        }
        g_combine(renderInterface, edx, ours, &transforms[0][0]);

        // Unbound so a device reset finds them released
        uint8_t* renderDevice = Field<uint8_t*>(renderInterface, RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        for (DWORD s = 0; s < 3; s++)
        {
            device->SetTexture(s, nullptr);
            Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings + 4 * s) = nullptr;
        }
    }

    // Built here while the glow texture still holds the bright copy of the scene
    void __fastcall HdrChain_Hook(uint8_t* renderInterface, void* edx, int w, int h, int first, int rest, const float* constants,
        int count, int addBack)
    {
        g_hdr.ready = false;
        g_chain(renderInterface, edx, w, h, first, rest, constants, count, addBack);
        g_hdr.ready = BuildHdrBloom(renderInterface);
    }

    // Before the final draw: our bloom in place of the stock one, with only the half-pixel offset since it has no drift.
    // With tone mapping, stage 5 holds this frame's exposure.
    void ReplaceHdrBloom(SafetyHookContext& ctx)
    {
        if (!g_hdr.ready)
            return;
        g_hdr.ready = false;

        uint8_t* renderDevice = Field<uint8_t*>(reinterpret_cast<uint8_t*>(ctx.esi), RenderDevice);
        auto device = Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
        const int w = *reinterpret_cast<int*>(ctx.esp + 0x108);   // the scene size it passed for c102
        const int h = *reinterpret_cast<int*>(ctx.esp + 0x10C);
        if (!device || !g_hdrBloom || w <= 0 || h <= 0)
            return;

        IDirect3DBaseTexture9* exposure = nullptr;
        if (Field<uint8_t>(renderDevice, ToneMapping))
        {
            exposure = Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings + 4 * 5);
            if (!exposure)
                return;
        }
        if (!SumHdrBloom(device, exposure))
            return;

        device->SetTexture(1, g_hdrBloom);
        Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings + 4) = g_hdrBloom;
        const float transform[4] = { 1.0f, -1.0f, 0.5f / w, 1.0f + 0.5f / h };
        device->SetVertexShaderConstantF(103, transform, 1);
    }

    // The final draw makes the frame as the scene times the exposure (stage 5, with tone mapping) plus the bloom (stage
    // 1); the HDR output rebuilds what the back buffer clips of it
    void HdrFinal_Hook(SafetyHookContext& ctx)
    {
        ReplaceHdrBloom(ctx);
        uint8_t* renderDevice = Field<uint8_t*>(reinterpret_cast<uint8_t*>(ctx.esi), RenderDevice);
        if (!renderDevice)
            return;
        IDirect3DBaseTexture9* exposure = Field<uint8_t>(renderDevice, ToneMapping)
            ? Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings + 4 * 5) : nullptr;
        PathTracing_HdrFinalInputs(exposure, Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings + 4),
            Field<IDirect3DBaseTexture9*>(renderDevice, TextureBindings));
    }

    uint8_t* BranchTarget(uint8_t* call)
    {
        return call + 5 + *reinterpret_cast<int32_t*>(call + 1);
    }

    // The device is reset or released after its render targets, ours go with them
    void ReleaseTargets_Hook(SafetyHookContext&)
    {
        ReleaseAll();
        Release(g_sceneGlow);
        Release(g_night);
        ReleaseHdr();
    }
}

bool EditorLaunchRequested();

FEATURE(PreInit, GlowResolution)
{
    if (!bGlowResolution)
        return;

    if (EditorLaunchRequested())
    {
        spdlog::info("GlowResolution: off under the editor");
        return;
    }

    // Only the glow pass's call to the chain sum is redirected; its other callers use other chains and targets
    auto glowPass = hook::pattern("8B CE E8 ? ? ? ? 8B B6 A4 01 00 00 8B 8E 1C 4E 00 00 85 C9");
    auto composite = hook::pattern("83 EC 50 8B 81 A4 01 00 00 8B 90 A8 4B 00 00 89 14 24 8B 90 AC 4B 00 00");
    auto releaseTargets = hook::pattern("8B 86 A4 4B 00 00 3B C7 89 BE 94 4C 00 00 74 0C");
    if (glowPass.size() != 1 || composite.size() != 1 || releaseTargets.size() != 1)
    {
        spdlog::error("GlowResolution: pattern not found, not installed");
        return;
    }

    uint8_t* call = glowPass.get_first<uint8_t>(2);
    if (call + 5 + *reinterpret_cast<int32_t*>(call + 1) != composite.get_first<uint8_t>())
    {
        spdlog::error("GlowResolution: the glow pass does not call the chain sum, not installed");
        return;
    }

    g_releaseTargets = safetyhook::create_mid(releaseTargets.get_first(0), ReleaseTargets_Hook);
    if (!g_releaseTargets)
    {
        spdlog::error("GlowResolution: hook failed to install");
        return;
    }
    g_composite = reinterpret_cast<CompositeFn>(composite.get_first(0));
    injector::MakeCALL(call, reinterpret_cast<void*>(&Composite_Hook), true);

    spdlog::info("GlowResolution: the glow chain follows the screen width");

    // The scene glow (HDR off)
    auto sceneChain = hook::pattern("53 8B 5C 24 08 56 57 8B 7C 24 14 8B F1 8B 06 57 53 FF 90 2C 01 00 00 6A 01 6A 00 6A 00 6A 02 6A 02");
    auto sceneSum   = hook::pattern("FF 91 B4 01 00 00 8B CE E8 ? ? ? ? 8B 8E A4 01 00 00 8B 91 1C 4E 00 00 85 D2");
    if (sceneChain.size() != 1 || sceneSum.size() != 1)
    {
        spdlog::error("GlowResolution: scene glow pattern not found, scene glow not installed");
    }
    else if (BranchTarget(sceneSum.get_first<uint8_t>(8)) != composite.get_first<uint8_t>())
    {
        spdlog::error("GlowResolution: the scene glow does not call the chain sum, scene glow not installed");
    }
    else
    {
        g_sceneChain = safetyhook::create_inline(sceneChain.get_first(0), SceneChain_Hook);
        if (!g_sceneChain)
        {
            spdlog::error("GlowResolution: scene glow hook failed to install");
        }
        else
        {
            injector::MakeCALL(sceneSum.get_first(8), reinterpret_cast<void*>(&SceneComposite_Hook), true);
            spdlog::info("GlowResolution: the scene glow chain follows the screen width");
        }
    }

    // Night vision
    auto nightChain   = hook::pattern("6A 1F 52 50 8B CE E8 ? ? ? ? 8B 8E A4 01 00 00 8B 91 94 4D 00 00");
    auto nightCombine = hook::pattern("50 8B CE E8 ? ? ? ? 8B 86 A4 01 00 00 6A 02 8D 54 24 68 52");
    if (nightChain.size() != 1 || nightCombine.size() != 1 || sceneChain.size() != 1)
    {
        spdlog::error("GlowResolution: night vision pattern not found, night vision not installed");
        return;
    }

    uint8_t* chainCall   = nightChain.get_first<uint8_t>(6);
    uint8_t* combineCall = nightCombine.get_first<uint8_t>(3);
    uint8_t* stockChain   = sceneChain.get_first<uint8_t>(0x25);   // slot 74's call to the chain builder
    uint8_t* stockCombine = composite.get_first<uint8_t>(0xBA);   // the chain sum's call to the combine
    if (*stockChain != 0xE8 || *stockCombine != 0xE8 ||
        BranchTarget(chainCall) != BranchTarget(stockChain) || BranchTarget(combineCall) != BranchTarget(stockCombine))
    {
        spdlog::error("GlowResolution: night vision does not call the chain builder and the combine, night vision not installed");
        return;
    }

    g_chain = reinterpret_cast<ChainFn>(BranchTarget(chainCall));
    g_combine = reinterpret_cast<CombineFn>(BranchTarget(combineCall));
    injector::MakeCALL(chainCall, reinterpret_cast<void*>(&NightChain_Hook), true);
    injector::MakeCALL(combineCall, reinterpret_cast<void*>(&NightCombine_Hook), true);
    spdlog::info("GlowResolution: the night vision chain follows the screen width");

    // The Shader Model 3.0 HDR bloom
    auto hdrChain = hook::pattern("BF 01 00 00 00 57 55 55 6A 02 6A 02 55 55 8B CE E8 ? ? ? ? 8B 86 A4 01 00 00 8A 88 4D 4D 00 00 84 C9");
    auto hdrFinal = hook::pattern("8B 86 A4 01 00 00 8B 88 DC 75 00 00 3B 88 F0 56 00 00");
    if (hdrChain.size() != 1 || hdrFinal.size() != 1)
    {
        spdlog::error("GlowResolution: HDR pattern not found, HDR bloom not installed");
        return;
    }

    uint8_t* hdrCall = hdrChain.get_first<uint8_t>(16);
    if (BranchTarget(hdrCall) != BranchTarget(stockChain))
    {
        spdlog::error("GlowResolution: the HDR post-process does not call the chain builder, HDR bloom not installed");
        return;
    }

    g_hdrFinal = safetyhook::create_mid(hdrFinal.get_first(0), HdrFinal_Hook);
    if (!g_hdrFinal)
    {
        spdlog::error("GlowResolution: HDR hook failed to install");
        return;
    }
    injector::MakeCALL(hdrCall, reinterpret_cast<void*>(&HdrChain_Hook), true);
    spdlog::info("GlowResolution: the HDR bloom follows the screen width");
}
