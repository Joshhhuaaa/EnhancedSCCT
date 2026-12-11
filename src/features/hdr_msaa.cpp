#include "stdafx.h"
#include "feature.hpp"
#include "pathtracing/pathtracing.hpp"
#include "scct_addrs.h"

#include <d3d9.h>
#include <intrin.h>

// With HDR, the scene uses a single-sample FP16 target, so back-buffer AA would only affect post-process and HUD.
// A multisampled scene target is resolved before post-process. StretchRect passes still use the engine's single-sample target.
// The sample count follows the game's Antialiasing setting, unlocked for SM3.0 with HDR.
// The glow pass uses +4B98 with the scene depth, so its multisampled target is resolved into +4B98 before the pass copies it.

namespace
{
    // FD3DRenderInterface virtuals
    constexpr size_t Slot_GrabScene   = 75;    // current target -> +4B98
    constexpr size_t Slot_CopyBack    = 77;    // +4B98 -> current target
    constexpr size_t Slot_StretchPass = 94;    // current target -> 640x480 +4C44, draw, and back
    constexpr size_t Slot_Glow        = 110;

    // The Advanced page's Antialiasing lock: CMP EAX,3 (SM3.0) then HDR on -> DISABLED. The 3 becomes 2,
    // so only SM2.0 locks.
    constexpr ptrdiff_t AntialiasingLock = 5;   // the CMP EAX,3 in the pattern

    // FD3DRenderInterface
    constexpr ptrdiff_t RenderDevice = 0x1A4;

    // UD3DRenderDevice
    constexpr ptrdiff_t Adapter            = 0x46AC;
    constexpr ptrdiff_t CurrentColor       = 0x4B8C;
    constexpr ptrdiff_t GlowSurface        = 0x4B98;   // level 0 of GlowTexture, RGBA8 at the scene size
    constexpr ptrdiff_t GlowTexture        = 0x4BA4;
    constexpr ptrdiff_t SceneTexture       = 0x4BF0;
    constexpr ptrdiff_t SceneColor         = 0x4BF4;
    constexpr ptrdiff_t SceneDepth         = 0x4BF8;
    constexpr ptrdiff_t HdrCapable         = 0x4C5E;   // bytes
    constexpr ptrdiff_t SeparateAlphaBlend = 0x4C61;
    constexpr ptrdiff_t Windowed           = 0x4D1C;   // D3DPRESENT_PARAMETERS at +4CFC
    constexpr ptrdiff_t Direct3DDevice     = 0x4D3C;
    constexpr ptrdiff_t Direct3D           = 0x4D40;
    constexpr ptrdiff_t ShaderTier         = 0x4D48;   // 4 = Shader Model 3.0
    constexpr ptrdiff_t HdrEnabled         = 0x4D4C;   // byte

    // ps_2_0: texld r0, t0, s0; mov oC0, r0. Fixed-function output would clamp the HDR values to 1.
    constexpr DWORD kCopyShader[] =
    {
        0xFFFF0200,
        0x0200001F, 0x80000000, 0xB0030000,
        0x0200001F, 0x90000000, 0xA00F0800,
        0x03000042, 0x800F0000, 0xB0E40000, 0xA0E40800,
        0x02000001, 0x800F0800, 0x80E40000,
        0x0000FFFF,
    };

    SafetyHookInline shCreate{};
    SafetyHookInline shBind{};
    SafetyHookInline shGrab{};
    SafetyHookInline shCopyBack{};
    SafetyHookInline shStretchPass{};
    SafetyHookInline shGlow{};
    SafetyHookMid    mhRelease{};
    SafetyHookMid    mhPickMultisample{};
    SafetyHookMid    mhPostProcessA{};
    SafetyHookMid    mhPostProcessB{};
    SafetyHookMid    mhGlowCopyOut{};

    D3DMULTISAMPLE_TYPE samples = D3DMULTISAMPLE_NONE;

    IDirect3DSurface9*     msaaColor   = nullptr;   // ours
    IDirect3DSurface9*     msaaDepth   = nullptr;   // ours
    IDirect3DSurface9*     engineColor = nullptr;   // the engine's, level 0 of +4BF0
    IDirect3DSurface9*     engineDepth = nullptr;   // the engine's
    IDirect3DSurface9*     msaaGlow    = nullptr;   // ours, in place of +4B98 while the glow pass draws
    IDirect3DSurface9*     glowTarget  = nullptr;   // +4B98 while msaaGlow stands in for it
    bool                   inGlow      = false;
    bool                   glowLogged  = false;
    IDirect3DStateBlock9*  stateBlock  = nullptr;
    IDirect3DPixelShader9* copyShader  = nullptr;
    UINT sceneWidth = 0, sceneHeight = 0;

    bool resolveFailed = false;
    uintptr_t substitutedCallers[16] = {};
    const char* copiedBack[8] = {};

    bool BytesAre(uintptr_t at, std::initializer_list<uint8_t> expected)
    {
        return std::equal(expected.begin(), expected.end(), reinterpret_cast<const uint8_t*>(at));
    }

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

    uint8_t* RenderDeviceOf(uint8_t* renderInterface)
    {
        return Field<uint8_t*>(renderInterface, RenderDevice);
    }

    IDirect3DDevice9* DeviceOf(uint8_t* renderDevice)
    {
        return Field<IDirect3DDevice9*>(renderDevice, Direct3DDevice);
    }

    bool Supports(uint8_t* renderDevice, D3DFORMAT format, BOOL windowed)
    {
        auto d3d = Field<IDirect3D9*>(renderDevice, Direct3D);
        return d3d && SUCCEEDED(d3d->CheckDeviceMultiSampleType(Field<UINT>(renderDevice, Adapter),
            D3DDEVTYPE_HAL, format, windowed, samples, nullptr));
    }

    void ReleaseOurs(uint8_t* renderDevice)
    {
        if (msaaColor && Field<IDirect3DSurface9*>(renderDevice, SceneColor) == msaaColor)
            Field<IDirect3DSurface9*>(renderDevice, SceneColor) = engineColor;
        if (msaaDepth && Field<IDirect3DSurface9*>(renderDevice, SceneDepth) == msaaDepth)
            Field<IDirect3DSurface9*>(renderDevice, SceneDepth) = engineDepth;

        Drop(msaaColor);
        Drop(msaaDepth);
        Drop(msaaGlow);
        Drop(stateBlock);
        Drop(copyShader);
        glowTarget = nullptr;
        engineColor = nullptr;
        engineDepth = nullptr;
    }

    void Resolve(IDirect3DDevice9* device)
    {
        HRESULT hr = device->StretchRect(msaaColor, nullptr, engineColor, nullptr, D3DTEXF_NONE);
        if (FAILED(hr) && !resolveFailed)
        {
            spdlog::error("HdrMsaa: resolve failed ({:08X}); the post-process will show the last frame that resolved", static_cast<uint32_t>(hr));
            resolveFailed = true;
        }
    }

    // Draws a texture over the whole of a target of the same size, 1:1. Binds the target without depth
    // and sets the states it needs; the caller restores.
    HRESULT DrawTexture(IDirect3DDevice9* device, IDirect3DSurface9* target, IDirect3DTexture9* source, UINT width, UINT height)
    {
        device->SetRenderTarget(0, target);
        device->SetDepthStencilSurface(nullptr);

        device->SetRenderState(D3DRS_ZENABLE, D3DZB_FALSE);
        device->SetRenderState(D3DRS_ZWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_ALPHABLENDENABLE, FALSE);
        device->SetRenderState(D3DRS_ALPHATESTENABLE, FALSE);
        device->SetRenderState(D3DRS_STENCILENABLE, FALSE);
        device->SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
        device->SetRenderState(D3DRS_FILLMODE, D3DFILL_SOLID);
        device->SetRenderState(D3DRS_COLORWRITEENABLE, 0x0000000F);
        device->SetRenderState(D3DRS_FOGENABLE, FALSE);
        device->SetRenderState(D3DRS_LIGHTING, FALSE);
        device->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);
        device->SetRenderState(D3DRS_CLIPPLANEENABLE, 0);
        device->SetRenderState(D3DRS_SRGBWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_MULTISAMPLEMASK, 0xFFFFFFFF);
        device->SetRenderState(D3DRS_WRAP0, 0);

        device->SetVertexShader(nullptr);
        device->SetPixelShader(copyShader);
        device->SetFVF(D3DFVF_XYZRHW | D3DFVF_TEX1);
        device->SetTexture(0, source);
        device->SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_SELECTARG1);
        device->SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_TEXTURE);
        device->SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_SELECTARG1);
        device->SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_TEXTURE);
        device->SetTextureStageState(0, D3DTSS_TEXCOORDINDEX, 0);
        device->SetTextureStageState(0, D3DTSS_TEXTURETRANSFORMFLAGS, D3DTTFF_DISABLE);
        device->SetTextureStageState(1, D3DTSS_COLOROP, D3DTOP_DISABLE);
        device->SetTextureStageState(1, D3DTSS_ALPHAOP, D3DTOP_DISABLE);
        device->SetSamplerState(0, D3DSAMP_MINFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MAGFILTER, D3DTEXF_POINT);
        device->SetSamplerState(0, D3DSAMP_MIPFILTER, D3DTEXF_NONE);
        device->SetSamplerState(0, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
        device->SetSamplerState(0, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
        device->SetSamplerState(0, D3DSAMP_SRGBTEXTURE, 0);
        device->SetSamplerState(0, D3DSAMP_MAXMIPLEVEL, 0);

        // Pretransformed, with the D3D9 half-pixel offset so texels map 1:1
        struct Vertex { float x, y, z, rhw, u, v; };
        const float w = static_cast<float>(width) - 0.5f;
        const float h = static_cast<float>(height) - 0.5f;
        const Vertex quad[4] =
        {
            { -0.5f, -0.5f, 0.0f, 1.0f, 0.0f, 0.0f },
            {  w,    -0.5f, 0.0f, 1.0f, 1.0f, 0.0f },
            { -0.5f,  h,    0.0f, 1.0f, 0.0f, 1.0f },
            {  w,     h,    0.0f, 1.0f, 1.0f, 1.0f },
        };

        // These passes normally run inside the engine's scene, where a second BeginScene fails
        // without side effects
        const bool ownScene = SUCCEEDED(device->BeginScene());
        HRESULT hr = device->DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, quad, sizeof(Vertex));
        if (ownScene)
            device->EndScene();
        return hr;
    }

    // Draws the engine's scene texture over the whole multisampled surface. Leaves the device bound
    // as it found it, except that the engine's single-sample scene pair goes back to ours.
    void CopyIntoMultisampled(IDirect3DDevice9* device, IDirect3DTexture9* source, const char* pass)
    {
        IDirect3DSurface9* savedColor = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        device->GetRenderTarget(0, &savedColor);
        device->GetDepthStencilSurface(&savedDepth);
        stateBlock->Capture();

        const HRESULT hr = DrawTexture(device, msaaColor, source, sceneWidth, sceneHeight);

        IDirect3DSurface9* color = savedColor;
        IDirect3DSurface9* depth = savedDepth;
        if (color == engineColor)
        {
            color = msaaColor;
            if (depth == engineDepth)
                depth = msaaDepth;
        }

        // Render target first, then the block: SetRenderTarget resets the viewport
        device->SetRenderTarget(0, color ? color : msaaColor);
        device->SetDepthStencilSurface(depth);
        stateBlock->Apply();

        Drop(savedColor);
        Drop(savedDepth);

        for (auto& seen : copiedBack)
        {
            if (seen == pass)
                break;
            if (seen == nullptr)
            {
                seen = pass;
                if (FAILED(hr))
                    spdlog::error("HdrMsaa: {} copy-back draw failed ({:08X})", pass, static_cast<uint32_t>(hr));
                else
                    spdlog::info("HdrMsaa: {} ran on the multisampled scene and was copied back", pass);
                break;
            }
        }
    }

    // Runs a pass that reads the current target, and optionally writes it, against the engine's
    // single-sample scene surface while ours is current.
    template <typename Call>
    void RunSingleSample(uint8_t* renderInterface, const char* pass, bool writes, Call&& call)
    {
        auto renderDevice = RenderDeviceOf(renderInterface);
        auto& current = Field<IDirect3DSurface9*>(renderDevice, CurrentColor);

        if (msaaColor == nullptr || current != msaaColor)
        {
            call();
            return;
        }

        auto device = DeviceOf(renderDevice);
        Resolve(device);

        current = engineColor;
        call();
        current = msaaColor;

        if (writes)
            CopyIntoMultisampled(device, Field<IDirect3DTexture9*>(renderDevice, SceneTexture), pass);
    }

    void ClearEngineDepth(IDirect3DDevice9* device)
    {
        // Nothing writes this surface any more, but it is what gets bound where the scene depth
        // meets a single-sample target, so it gets defined contents rather than whatever was there
        IDirect3DSurface9* savedColor = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        device->GetRenderTarget(0, &savedColor);
        device->GetDepthStencilSurface(&savedDepth);

        device->SetRenderTarget(0, engineColor);
        device->SetDepthStencilSurface(engineDepth);
        device->Clear(0, nullptr, D3DCLEAR_ZBUFFER | D3DCLEAR_STENCIL, 0, 1.0f, 0);

        if (savedColor)
            device->SetRenderTarget(0, savedColor);
        device->SetDepthStencilSurface(savedDepth);
        Drop(savedColor);
        Drop(savedDepth);
    }

    void Build(uint8_t* renderDevice)
    {
        if (samples == D3DMULTISAMPLE_NONE)
            return;

        auto device = DeviceOf(renderDevice);
        auto color  = Field<IDirect3DSurface9*>(renderDevice, SceneColor);
        auto depth  = Field<IDirect3DSurface9*>(renderDevice, SceneDepth);
        if (!device || !Field<IDirect3DTexture9*>(renderDevice, SceneTexture) || !color || !depth)
        {
            spdlog::info("HdrMsaa: scene targets created without the HDR texture, nothing to multisample");
            return;
        }

        D3DSURFACE_DESC desc{};
        color->GetDesc(&desc);

        const BOOL windowed = Field<BOOL>(renderDevice, Windowed);
        if (!Supports(renderDevice, desc.Format, windowed) || !Supports(renderDevice, D3DFMT_D24S8, windowed))
        {
            spdlog::warn("HdrMsaa: the device cannot multisample format {} or D24S8 at {}x, scene left single-sample",
                static_cast<int>(desc.Format), static_cast<int>(samples));
            return;
        }

        HRESULT hr = device->CreateRenderTarget(desc.Width, desc.Height, desc.Format, samples, 0, FALSE, &msaaColor, nullptr);
        if (SUCCEEDED(hr))
            hr = device->CreateDepthStencilSurface(desc.Width, desc.Height, D3DFMT_D24S8, samples, 0, FALSE, &msaaDepth, nullptr);
        if (SUCCEEDED(hr))
            hr = device->StretchRect(msaaColor, nullptr, color, nullptr, D3DTEXF_NONE);
        if (SUCCEEDED(hr))
            hr = device->CreateStateBlock(D3DSBT_ALL, &stateBlock);

        if (FAILED(hr))
        {
            spdlog::error("HdrMsaa: could not set up the multisampled scene ({:08X}), left single-sample", static_cast<uint32_t>(hr));
            Drop(msaaColor);
            Drop(msaaDepth);
            Drop(stateBlock);
            return;
        }

        if (FAILED(device->CreatePixelShader(kCopyShader, &copyShader)))
            spdlog::warn("HdrMsaa: copy shader rejected, copying back with fixed function (clamps HDR values above 1)");

        D3DSURFACE_DESC glowDesc{};
        auto glow = Field<IDirect3DSurface9*>(renderDevice, GlowSurface);
        if (glow && SUCCEEDED(glow->GetDesc(&glowDesc)) && glowDesc.Width <= desc.Width && glowDesc.Height <= desc.Height &&
            Supports(renderDevice, glowDesc.Format, windowed) &&
            SUCCEEDED(device->CreateRenderTarget(glowDesc.Width, glowDesc.Height, glowDesc.Format, samples, 0, FALSE, &msaaGlow, nullptr)))
            spdlog::info("HdrMsaa: blur pass target {}x{} at {}x", glowDesc.Width, glowDesc.Height, static_cast<int>(samples));
        else
            spdlog::warn("HdrMsaa: no multisampled blur target; the blur behind the computers covers near objects too");

        engineColor = color;
        engineDepth = depth;
        sceneWidth  = desc.Width;
        sceneHeight = desc.Height;
        resolveFailed = false;

        ClearEngineDepth(device);

        Field<IDirect3DSurface9*>(renderDevice, SceneColor) = msaaColor;
        Field<IDirect3DSurface9*>(renderDevice, SceneDepth) = msaaDepth;

        spdlog::info("HdrMsaa: HDR scene {}x{} at {}x", desc.Width, desc.Height, static_cast<int>(samples));
    }

    void __fastcall CreateTargets(uint8_t* renderDevice, void*, int width, int height)
    {
        // The original zeroes the scene fields before it creates new ones
        ReleaseOurs(renderDevice);
        shCreate.thiscall<void>(renderDevice, width, height);

        if (!scct::GIsEditor)
            Build(renderDevice);
    }

    void ReleaseTargets(SafetyHookContext& ctx)
    {
        ReleaseOurs(reinterpret_cast<uint8_t*>(ctx.ecx));
    }

    // EAX / ECX become PP.MultiSampleType / Quality, the game's Antialiasing setting. A viewport that skips
    // HDR draws straight into the back buffer, which is then the game's own AA path.
    void PickMultisample(SafetyHookContext& ctx)
    {
        auto renderDevice = reinterpret_cast<uint8_t*>(ctx.esi);
        samples = D3DMULTISAMPLE_NONE;

        const bool hdrPath = Field<int32_t>(renderDevice, ShaderTier) >= 4 && Field<uint8_t>(renderDevice, HdrEnabled) &&
            Field<uint8_t>(renderDevice, HdrCapable) && Field<uint8_t>(renderDevice, SeparateAlphaBlend);
        if (!hdrPath)
        {
            spdlog::info("HdrMsaa: HDR path not selected (tier {}, HDR {}, caps {}/{}), back buffer left at the game's {}x",
                Field<int32_t>(renderDevice, ShaderTier), Field<uint8_t>(renderDevice, HdrEnabled),
                Field<uint8_t>(renderDevice, HdrCapable), Field<uint8_t>(renderDevice, SeparateAlphaBlend), ctx.eax);
            return;
        }

        if (PathTracing_Setting() && PathTracing_ForcesGameSettings())
        {
            ctx.eax = D3DMULTISAMPLE_NONE;
            ctx.ecx = 0;
            spdlog::info("HdrMsaa: bypassed while PathTracing is enabled (FSR/DLSS handles AA)");
            return;
        }

        if (ctx.eax == static_cast<uintptr_t>(D3DMULTISAMPLE_NONE))
        {
            spdlog::info("HdrMsaa: HDR path with anti-aliasing off");
            return;
        }

        // Same checks as Build, so a multisampled back buffer never meets a single-sample scene depth. If the
        // HDR scene cannot take the count, the back buffer goes without, as the menu's lock used to make it
        samples = static_cast<D3DMULTISAMPLE_TYPE>(ctx.eax);
        const BOOL windowed = Field<BOOL>(renderDevice, Windowed);
        if (!Supports(renderDevice, D3DFMT_A8R8G8B8, windowed) || !Supports(renderDevice, D3DFMT_D24S8, windowed) ||
            !Supports(renderDevice, D3DFMT_A16B16G16R16F, windowed))
        {
            spdlog::warn("HdrMsaa: the HDR scene cannot take {}x, anti-aliasing off for it", static_cast<int>(samples));
            samples = D3DMULTISAMPLE_NONE;
            ctx.eax = D3DMULTISAMPLE_NONE;
            ctx.ecx = 0;
            return;
        }

        ctx.ecx = 0;
        spdlog::info("HdrMsaa: back buffer at {}x for the HDR path", static_cast<int>(samples));
    }

    // The glow pass pairs +4B98 with the scene depth: it gets msaaGlow, holding what +4B98 holds, instead
    bool BindGlow(uint8_t* renderInterface, IDirect3DSurface9*& color, IDirect3DSurface9* depth)
    {
        auto renderDevice = RenderDeviceOf(renderInterface);
        auto glowTexture = Field<IDirect3DTexture9*>(renderDevice, GlowTexture);
        if (!inGlow || !msaaGlow || !msaaDepth || depth != msaaDepth || !color ||
            color != Field<IDirect3DSurface9*>(renderDevice, GlowSurface) || !glowTexture)
            return false;

        auto device = DeviceOf(renderDevice);
        D3DSURFACE_DESC desc{};
        msaaGlow->GetDesc(&desc);

        IDirect3DSurface9* savedColor = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        device->GetRenderTarget(0, &savedColor);
        device->GetDepthStencilSurface(&savedDepth);
        stateBlock->Capture();
        const HRESULT hr = DrawTexture(device, msaaGlow, glowTexture, desc.Width, desc.Height);
        device->SetRenderTarget(0, savedColor);
        device->SetDepthStencilSurface(savedDepth);
        stateBlock->Apply();
        Drop(savedColor);
        Drop(savedDepth);

        if (FAILED(hr))
        {
            spdlog::error("HdrMsaa: filling the multisampled blur target failed ({:08X})", static_cast<uint32_t>(hr));
            return false;
        }

        glowTarget = color;
        color = msaaGlow;
        if (!glowLogged)
        {
            glowLogged = true;
            spdlog::info("HdrMsaa: the blur pass draws on the multisampled scene depth");
        }
        return true;
    }

    // Just before the glow pass copies +4B98 out, what it drew there goes into +4B98
    void GlowCopyOut(SafetyHookContext&)
    {
        if (!inGlow || !glowTarget || !msaaGlow)
            return;

        IDirect3DDevice9* device = nullptr;
        if (SUCCEEDED(msaaGlow->GetDevice(&device)))
        {
            device->StretchRect(msaaGlow, nullptr, glowTarget, nullptr, D3DTEXF_NONE);
            device->Release();
        }
        glowTarget = nullptr;
    }

    void __fastcall BindTargets(uint8_t* renderInterface, void*, IDirect3DSurface9* color, IDirect3DSurface9* depth)
    {
        if (BindGlow(renderInterface, color, depth))
        {
            shBind.thiscall<void>(renderInterface, color, depth);
            return;
        }

        if (msaaDepth && depth == msaaDepth && color != msaaColor)
        {
            D3DSURFACE_DESC desc{};
            if (color == nullptr || FAILED(color->GetDesc(&desc)) || desc.MultiSampleType != samples)
            {
                depth = engineDepth;

                const auto caller = reinterpret_cast<uintptr_t>(_ReturnAddress());
                for (auto& seen : substitutedCallers)
                {
                    if (seen == caller)
                        break;
                    if (seen == 0)
                    {
                        seen = caller;
                        spdlog::info("HdrMsaa: {:08X} pairs a single-sample target with the scene depth, bound the single-sample depth instead", caller);
                        break;
                    }
                }
            }
        }

        shBind.thiscall<void>(renderInterface, color, depth);
    }

    void PostProcess(SafetyHookContext& ctx)
    {
        auto renderDevice = RenderDeviceOf(reinterpret_cast<uint8_t*>(ctx.ecx));
        if (msaaColor && Field<IDirect3DSurface9*>(renderDevice, CurrentColor) == msaaColor)
            Resolve(DeviceOf(renderDevice));
    }

    void __fastcall GrabScene(uint8_t* renderInterface, void*, int width, int height)
    {
        RunSingleSample(renderInterface, "GrabScene", false, [&] { shGrab.thiscall<void>(renderInterface, width, height); });
    }

    void __fastcall CopyBack(uint8_t* renderInterface, void*, int width, int height)
    {
        RunSingleSample(renderInterface, "CopyBack", true, [&] { shCopyBack.thiscall<void>(renderInterface, width, height); });
    }

    void __fastcall StretchPass(uint8_t* renderInterface, void*, uint32_t a, uint32_t b, uint32_t c)
    {
        RunSingleSample(renderInterface, "StretchPass", true, [&] { shStretchPass.thiscall<void>(renderInterface, a, b, c); });
    }

    void __fastcall Glow(uint8_t* renderInterface, void*)
    {
        inGlow = true;
        RunSingleSample(renderInterface, "Glow", true, [&] { shGlow.thiscall<void>(renderInterface); });
        inGlow = false;
        glowTarget = nullptr;
    }
}

bool EditorLaunchRequested();

FEATURE(PreInit, HdrMsaa)
{
    // Never under the editor, whose pixels are the engine's own.
    if (EditorLaunchRequested())
    {
        spdlog::info("HdrMsaa: off under the editor");
        return;
    }

    auto createTargets   = hook::pattern("83 EC 08 53 55 56 8B F1 83 BE EC 40 00 00 01");
    auto releaseTargets  = hook::pattern("53 56 8B F1 8B 9E 94 4C 00 00 57 33 FF");
    auto pickMultisample = hook::pattern("89 86 0C 4D 00 00 89 8E 10 4D 00 00");
    auto bindTargets     = hook::pattern("56 8B F1 8A 86 B0 04 00 00 84 C0 57");
    auto postProcessA    = hook::pattern("81 EC 94 02 00 00 53 56 8B F1 8B 86 A4 01 00 00");
    auto postProcessB    = hook::pattern("81 EC D8 02 00 00 55 56 8B F1 8B 86 A4 01 00 00");
    auto glowCopyOut     = hook::pattern("FF 92 88 00 00 00 8B 86 A8 01 00 00");
    auto renderInterface = hook::pattern("C7 06 ? ? ? ? 33 DB 8D 8E B8 01 00 00");
    auto antialiasing    = hook::pattern("83 F8 02 74 09 83 F8 03 0F 85 ? ? ? ? 8B 4F 48 E8 ? ? ? ? 85 C0 0F 84 ? ? ? ? 8B 15 ? ? ? ? 8B 9F D8 00 00 00 6A 01");
    if (createTargets.size() != 1 || releaseTargets.size() != 1 || pickMultisample.size() != 1 || bindTargets.size() != 1 ||
        postProcessA.size() != 1 || postProcessB.size() != 1 || glowCopyOut.size() != 1 || renderInterface.size() != 1 ||
        antialiasing.size() != 1)
    {
        spdlog::error("HdrMsaa: pattern not found, not installed");
        return;
    }

    auto vtable      = *renderInterface.get_first<const uintptr_t*>(2);
    auto grabScene   = vtable[Slot_GrabScene];
    auto copyBack    = vtable[Slot_CopyBack];
    auto stretchPass = vtable[Slot_StretchPass];
    auto glow        = vtable[Slot_Glow];

    if (!BytesAre(grabScene,        { 0x83, 0xEC, 0x20, 0xA1 }) ||
        !BytesAre(grabScene + 0x51, { 0x8B, 0xB0, 0x98, 0x4B, 0x00, 0x00, 0x8B, 0x80, 0x8C, 0x4B, 0x00, 0x00 }) ||
        !BytesAre(copyBack,         { 0x83, 0xEC, 0x20, 0xA1 }) ||
        !BytesAre(copyBack + 0x51,  { 0x8B, 0xB0, 0x8C, 0x4B, 0x00, 0x00, 0x8B, 0x80, 0x98, 0x4B, 0x00, 0x00 }) ||
        !BytesAre(stretchPass,      { 0x83, 0xEC, 0x24, 0x56, 0x8B, 0xF1 }) ||
        !BytesAre(glow,             { 0x83, 0xEC, 0x60, 0x56, 0x8B, 0xF1 }))
    {
        spdlog::error("HdrMsaa: unexpected bytes in the render interface's vtable {:08X}, not installed", reinterpret_cast<uintptr_t>(vtable));
        return;
    }

    auto antialiasingLock = antialiasing.get_first<uint8_t>(AntialiasingLock);

    shCreate      = safetyhook::create_inline(createTargets.get_first(0), CreateTargets);
    shBind        = safetyhook::create_inline(bindTargets.get_first(0), BindTargets);
    shGrab        = safetyhook::create_inline(reinterpret_cast<void*>(grabScene), GrabScene);
    shCopyBack    = safetyhook::create_inline(reinterpret_cast<void*>(copyBack), CopyBack);
    shStretchPass = safetyhook::create_inline(reinterpret_cast<void*>(stretchPass), StretchPass);
    shGlow        = safetyhook::create_inline(reinterpret_cast<void*>(glow), Glow);
    mhRelease         = safetyhook::create_mid(releaseTargets.get_first(0), ReleaseTargets);
    mhPickMultisample = safetyhook::create_mid(pickMultisample.get_first(0), PickMultisample);
    mhPostProcessA    = safetyhook::create_mid(postProcessA.get_first(0), PostProcess);
    mhPostProcessB    = safetyhook::create_mid(postProcessB.get_first(0), PostProcess);
    mhGlowCopyOut     = safetyhook::create_mid(glowCopyOut.get_first(0), GlowCopyOut);

    if (!shCreate || !shBind || !shGrab || !shCopyBack || !shStretchPass || !shGlow ||
        !mhRelease || !mhPickMultisample || !mhPostProcessA || !mhPostProcessB || !mhGlowCopyOut)
    {
        spdlog::error("HdrMsaa: a hook failed to install, none installed");
        shCreate = {}; shBind = {}; shGrab = {}; shCopyBack = {}; shStretchPass = {}; shGlow = {};
        mhRelease = {}; mhPickMultisample = {}; mhPostProcessA = {}; mhPostProcessB = {}; mhGlowCopyOut = {};
        return;
    }

    // Unlock only after the scene can be multisampled
    constexpr uint8_t Sm20Only = 0x02;
    injector::WriteMemory<uint8_t>(antialiasingLock + 2, Sm20Only, true);
    if (antialiasingLock[2] != Sm20Only)
    {
        spdlog::error("HdrMsaa: could not unlock the Antialiasing setting; HDR keeps it DISABLED");
        return;
    }

    spdlog::info("HdrMsaa: enabled; the Antialiasing setting multisamples the Shader Model 3.0 HDR scene");
}
