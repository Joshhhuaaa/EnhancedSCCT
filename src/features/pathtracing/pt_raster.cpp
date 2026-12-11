#include "stdafx.h"
#include "config.hpp"
#include "pt_raster.hpp"
#include "pt_raster_shaders.h"
#include "pt_scene.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

// Register layout of the retail SM3 shaders (build/validation-dxr/retail-ps3.asm, retail-vs3.asm).
// World shaders:
//   PS b0..b6   per-light terms (omni lights 0-3, projected spots 0-2), b8..b11 per-light specular
//   PS b7       specular-only pass (surface colour 0, mask from s2.w), b12 specular, b13 fog, b14 Fresnel, b15 parallax
//   PS c3.xy    oC0.w = HDR glow mask (s11.z) * c3.x + c3.y
// With every light off they reduce to oC0.rgb = s0 * ambient, where the ambient term is
//   vertex-ambient variant  v9 from the vertex shader: v2 (vertex colour) * c123 + c125, or c125 alone
//   character variant       c15 (pixel shader), with the skinned vertex shader (retail-vs3.asm 0x11123898)
//   lightmap variant        2 * s9 (lightmap) + c15, plus r1 * c1.z
// so forcing the ambient term to white leaves the surface colour.
// The character variant (retail-ps3.asm 0x1112d628) lights with groups of four lights the vertex shader blends into
// one per vertex instead of omni lights: b0 diffuse (VS c20..c28, plus the s12 ramp when b1), b2 specular (VS
// c126..c133). Its projected spots b4..b6 are those of the world shaders.
// Environment cubemap passes (normal-mapped and smooth variants), drawn additively over the lit surface:
//   oC0.rgb = s3[reflected view] * v8 * mask, mask = s2 channel scaled by c1.xy or v6.xy, times Fresnel when b2,
//   faded out by fog when b3; b0 parallax, b1 picks the mask channel. With a white cubemap and b2, b3 off the
//   output is the reflection's strength and tint.

static Config::Value bPtRasterAlbedo("Graphics", "PathTracingRasterAlbedo", true);
// The game computes a surface's specular only in some frames (PS b12): it turns it off per object and per frame as the
// camera moves, with the same lights and the same material constants (c2) bound. The material's specular mask does not
// change: on (1) the surface layers take it in every frame. 0 follows the game's switch, and a surface whose specular
// the game skips in a frame loses its specular and its traced reflection there (the bank's courtyard floor turned
// dark and bright, a mesh at a time, as the camera turned).
static Config::Value bPtMaterialSpecular("Graphics", "PathTracingMaterialSpecular", true);

namespace
{
    enum class Kind : uint8_t { Other, VertexAmbient, Character, Lightmap, Environment };

    constexpr DWORD PsVersion30 = 0xFFFF0300;
    constexpr DWORD AlbedoSampler = 0, LightmapSampler = 9, EnvironmentSampler = 3;
    constexpr UINT  PsAmbient = 15, PsGlow = 3, PsLightmapExtra = 1;
    constexpr UINT  VsAmbientScale = 123, VsAmbientBias = 125;
    constexpr UINT  EnvFresnel = 2, EnvFog = 3;
    constexpr UINT  VsEnvironmentFrame = 28;   // c28..c30: the environment pass's tangent frame into cubemap space
    // World vertex shaders: projected spot lights b4..b6 at c103, c108, c113 (object space), light vector scale c7.w
    constexpr UINT  VsSpotFlags = 4, VsSpotRegisters[3]{ 103, 108, 113 }, VsCamera = 7;
    // World shaders' lights: omni k (PS b0 + k) at VS c102 + k, colour PS c6 + 2k, specular c7 + 2k when b8 + k;
    // projected spot k (PS b4 + k) colour c8 + 2k, specular c9 + 2k when b9 + k
    constexpr UINT  OmniLights = 4, SpotLights = 3, VsOmniPosition = 102, VsSpotRampOffset = 3;
    constexpr UINT  CharacterDiffuse = 0, CharacterRamp = 1, CharacterSpecular = 2, Parallax = 15;
    constexpr UINT  PsSpecular = 12, PsFresnel = 14;
    // Fog (world shaders, PS b13): VS c118 the fog coordinate's plane, PS c1.xy its scale and bias, c14 the colour
    constexpr UINT  PsFog = 13, VsFogPlane = 118, PsFogFactor = 1, PsFogColour = 14;
    constexpr UINT  PsOmniColour = 6, PsSpotColour = 8, PsOmniSpecular = 8, PsSpotSpecular = 9, PsSpecularMaskPass = 7;

    // An offscreen copy of the scene colour surface
    struct Target
    {
        IDirect3DTexture9* texture = nullptr;   // single-sampled, read by the path tracer
        IDirect3DSurface9* surface = nullptr;   // drawn to: level 0 of texture, or a multisampled surface
        bool               drawn = false;

        HRESULT Create(IDirect3DDevice9* device, const D3DSURFACE_DESC& scene)
        {
            HRESULT hr = device->CreateTexture(scene.Width, scene.Height, 1, D3DUSAGE_RENDERTARGET, scene.Format,
                D3DPOOL_DEFAULT, &texture, nullptr);
            if (SUCCEEDED(hr) && scene.MultiSampleType != D3DMULTISAMPLE_NONE)
                hr = device->CreateRenderTarget(scene.Width, scene.Height, scene.Format, scene.MultiSampleType,
                    scene.MultiSampleQuality, FALSE, &surface, nullptr);
            else if (SUCCEEDED(hr))
                hr = texture->GetSurfaceLevel(0, &surface);
            return hr;
        }

        void Clear(IDirect3DDevice9* device, D3DCOLOR colour)
        {
            device->SetRenderTarget(0, surface);
            device->Clear(0, nullptr, D3DCLEAR_TARGET, colour, 0.0f, 0);
            drawn = false;
        }

        IDirect3DTexture9* Resolve(IDirect3DDevice9* device) const
        {
            if (!texture || !surface)
                return nullptr;
            D3DSURFACE_DESC desc{};
            if (FAILED(surface->GetDesc(&desc)))
                return nullptr;
            if (desc.MultiSampleType == D3DMULTISAMPLE_NONE)
                return texture;
            IDirect3DSurface9* level = nullptr;
            if (FAILED(texture->GetSurfaceLevel(0, &level)) || !level)
                return nullptr;
            const HRESULT hr = device->StretchRect(surface, nullptr, level, nullptr, D3DTEXF_NONE);
            level->Release();
            return SUCCEEDED(hr) ? texture : nullptr;
        }

        void Release()
        {
            if (surface)
                surface->Release();
            if (texture)
                texture->Release();
            surface = nullptr;
            texture = nullptr;
            drawn = false;
        }
    };

    enum Layer { L_Albedo, L_Reflection, L_Effects, L_Unlit, L_Normal, L_Specular, L_Ambient, L_Receiver, L_VertexNormal, L_OmniFalloff, L_GameSpecular, L_RainNormal, L_ReflectionNormal, LayerCount };

    struct
    {
        Target             layers[LayerCount];
        IDirect3DSurface9* depth = nullptr;      // the layers' own: the game's depth draws repeated
        IDirect3DTexture9* black = nullptr;
        IDirect3DTexture9* whiteFlat = nullptr;
        IDirect3DCubeTexture9* white = nullptr;
        IDirect3DPixelShader9* surfaceShader = nullptr;
        IDirect3DPixelShader9* falloffShader = nullptr;
        IDirect3DPixelShader9* reflectionShader = nullptr;   // raster_reflection.hlsl
        IDirect3DSurface9* sceneTarget = nullptr; // not referenced; identifies the main view's draws
        D3DSURFACE_DESC    desc{};
        bool               active = false;
        bool               failed = false;
        std::unordered_map<IDirect3DPixelShader9*, Kind> pixelShaders;
        std::unordered_map<IDirect3DPixelShader9*, bool> unlitShaders;
        std::unordered_map<IDirect3DPixelShader9*, bool> normalMappedEnvironment;   // environment passes that sample s0
        std::unordered_set<IDirect3DPixelShader9*> loggedEffectShaders;
        std::unordered_set<uint64_t> surfaces;   // geometry keys of this frame's albedo surface draws
        std::unordered_map<uint64_t, uint32_t> receivers;   // geometry key to receiver id, this frame
        std::unordered_set<uint64_t> falloffs;   // geometry keys whose omni range terms are in L_OmniFalloff
        std::vector<pt::Raster::ReceiverLight> receiverLights;
        uint64_t           frames = 0;
        uint64_t           albedoDraws[4]{};
        uint64_t           lightPassDraws = 0, reflectionDraws = 0, unlitDraws = 0, surfaceDraws = 0, ambientDraws = 0;
        uint64_t           additiveDraws = 0, blendedDraws = 0, skippedEffects = 0;
        pt::Raster::Fog    frameFog;   // the fog of this frame's first fogged world draw
        pt::Raster::Fog    fog;        // the last frame's that had one
        uint32_t           fogAge = 0; // frames since
        // The draw being repeated: traced as real relief (pt::Raster::HasRelief), and the pixel shader's parallax bool,
        // switched off for it (16: none)
        bool               reliefOn = false;
        UINT               parallaxBool = 16;
        uint64_t           reliefDraws = 0, depthDraws = 0;
    } g;

    template <typename Shader>
    std::vector<DWORD> Bytecode(Shader* shader)
    {
        UINT bytes = 0;
        if (!shader || FAILED(shader->GetFunction(nullptr, &bytes)) || bytes % sizeof(DWORD) || bytes < 8 || bytes > 65536)
            return {};
        std::vector<DWORD> words(bytes / sizeof(DWORD));
        if (FAILED(shader->GetFunction(words.data(), &bytes)))
            return {};
        return words;
    }

    DWORD RegisterType(DWORD param)
    {
        return ((param & D3DSP_REGTYPE_MASK) >> D3DSP_REGTYPE_SHIFT) | ((param & D3DSP_REGTYPE_MASK2) >> D3DSP_REGTYPE_SHIFT2);
    }

    // Calls visit(opcode, words + i) for every instruction token of a SM3 shader
    template <typename Visit>
    void ForEachInstruction(const std::vector<DWORD>& words, Visit&& visit)
    {
        size_t i = 1;
        while (i < words.size())
        {
            const DWORD token = words[i];
            const DWORD opcode = token & D3DSI_OPCODE_MASK;
            if (opcode == D3DSIO_END)
                break;
            if (opcode == D3DSIO_COMMENT)
            {
                i += 1 + ((token & D3DSI_COMMENTSIZE_MASK) >> D3DSI_COMMENTSIZE_SHIFT);
                continue;
            }
            const size_t length = (token & D3DSI_INSTLENGTH_MASK) >> D3DSI_INSTLENGTH_SHIFT;
            if (i + length >= words.size())
                break;
            visit(opcode, &words[i]);
            i += 1 + length;
        }
    }

    struct ShaderShape
    {
        uint32_t samplers = 0, cubes = 0, instructions = 0;
    };

    ShaderShape Shape(const std::vector<DWORD>& words)
    {
        ShaderShape shape;
        ForEachInstruction(words, [&](DWORD opcode, const DWORD* inst)
        {
            if (opcode == D3DSIO_DCL)
            {
                if (RegisterType(inst[2]) != D3DSPR_SAMPLER)
                    return;
                const DWORD bit = 1u << ((inst[2] & D3DSP_REGNUM_MASK) & 31);
                shape.samplers |= bit;
                if ((inst[1] & D3DSP_TEXTURETYPE_MASK) == D3DSTT_CUBE)
                    shape.cubes |= bit;
            }
            else if (opcode != D3DSIO_DEF && opcode != D3DSIO_DEFB && opcode != D3DSIO_DEFI)
            {
                ++shape.instructions;
            }
        });
        return shape;
    }

    // The three world shaders are the only ps_3_0 shaders sampling base (s0), normal (s1), specular mask (s2),
    // the light cube (s3), falloff (s4), rain normal (s8) and glow mask (s11) together. s12 marks the
    // character variant, s9 the lightmapped one. The environment passes sample only the cubemap (s3) and
    // mask (s2), plus normal (s0) and height (s4) maps in the normal-mapped variant.
    Kind KindOf(const ShaderShape& shape)
    {
        constexpr uint32_t s0 = 1u << 0, s2 = 1u << 2, s3 = 1u << 3, s4 = 1u << 4;
        constexpr uint32_t world = s0 | (1u << 1) | s2 | s3 | s4 | (1u << 8) | (1u << 11);
        if (shape.cubes != s3)
            return Kind::Other;
        if ((shape.samplers & world) == world && shape.instructions >= 120)
        {
            if (shape.samplers & (1u << 12))
                return Kind::Character;
            return (shape.samplers & (1u << LightmapSampler)) ? Kind::Lightmap : Kind::VertexAmbient;
        }
        const bool environment = (shape.samplers & (s2 | s3)) == (s2 | s3) && !(shape.samplers & ~(s0 | s2 | s3 | s4));
        return environment && shape.instructions < 120 ? Kind::Environment : Kind::Other;
    }

    Kind Classify(IDirect3DPixelShader9* ps)
    {
        auto [it, added] = g.pixelShaders.try_emplace(ps, Kind::Other);
        if (!added)
            return it->second;
        const auto words = Bytecode(ps);
        if (words.empty() || words[0] != PsVersion30)
            return Kind::Other;
        const ShaderShape shape = Shape(words);
        it->second = KindOf(shape);
        static constexpr const char* Names[] = { "other", "vertex-ambient world", "character", "lightmapped world",
            "environment cubemap" };
        if (it->second != Kind::Other)
            spdlog::info("PathTracing: raster layers recognised {} pixel shader ({} instructions, samplers {:04X})",
                Names[static_cast<int>(it->second)], shape.instructions, shape.samplers);
        return it->second;
    }

    bool CreateConstantTextures(IDirect3DDevice9* device)
    {
        if (!g.black && FAILED(device->CreateTexture(1, 1, 1, D3DUSAGE_DYNAMIC, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &g.black, nullptr)))
            return false;
        if (!g.whiteFlat && FAILED(device->CreateTexture(1, 1, 1, D3DUSAGE_DYNAMIC, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &g.whiteFlat, nullptr)))
            return false;
        if (!g.white && FAILED(device->CreateCubeTexture(1, 1, D3DUSAGE_DYNAMIC, D3DFMT_A8R8G8B8, D3DPOOL_DEFAULT, &g.white, nullptr)))
            return false;
        D3DLOCKED_RECT lr{};
        if (SUCCEEDED(g.black->LockRect(0, &lr, nullptr, D3DLOCK_DISCARD)))
        {
            *static_cast<uint32_t*>(lr.pBits) = 0;
            g.black->UnlockRect(0);
        }
        if (SUCCEEDED(g.whiteFlat->LockRect(0, &lr, nullptr, D3DLOCK_DISCARD)))
        {
            *static_cast<uint32_t*>(lr.pBits) = 0xFFFFFFFF;
            g.whiteFlat->UnlockRect(0);
        }
        // No discard: on D3D9On12 a discarding lock of one face renames the whole cube, losing the faces before it
        for (int face = D3DCUBEMAP_FACE_POSITIVE_X; face <= D3DCUBEMAP_FACE_NEGATIVE_Z; ++face)
        {
            const auto f = static_cast<D3DCUBEMAP_FACES>(face);
            if (SUCCEEDED(g.white->LockRect(f, 0, &lr, nullptr, 0)))
            {
                *static_cast<uint32_t*>(lr.pBits) = 0xFFFFFFFF;
                g.white->UnlockRect(f, 0);
            }
        }
        return true;
    }

    bool EnsureTargets(IDirect3DDevice9* device, const D3DSURFACE_DESC& scene)
    {
        if (g.layers[L_Albedo].surface && g.desc.Width == scene.Width && g.desc.Height == scene.Height &&
            g.desc.Format == scene.Format && g.desc.MultiSampleType == scene.MultiSampleType &&
            g.desc.MultiSampleQuality == scene.MultiSampleQuality)
            return true;
        pt::Raster::Release();
        if (g.failed)
            return false;

        HRESULT hr = S_OK;
        for (auto& layer : g.layers)
            if (SUCCEEDED(hr))
                hr = layer.Create(device, scene);
        if (SUCCEEDED(hr))
            hr = device->CreateDepthStencilSurface(scene.Width, scene.Height, D3DFMT_D24S8, scene.MultiSampleType,
                scene.MultiSampleQuality, FALSE, &g.depth, nullptr);
        if (SUCCEEDED(hr))
            hr = device->CreatePixelShader(reinterpret_cast<const DWORD*>(RasterSurfacePS), &g.surfaceShader);
        if (SUCCEEDED(hr))
            hr = device->CreatePixelShader(reinterpret_cast<const DWORD*>(RasterFalloffPS), &g.falloffShader);
        if (SUCCEEDED(hr))
            hr = device->CreatePixelShader(reinterpret_cast<const DWORD*>(RasterReflectionPS), &g.reflectionShader);
        if (FAILED(hr) || !CreateConstantTextures(device))
        {
            spdlog::error("PathTracing: raster layer targets {}x{} format {} failed ({:08X}), using traced surfaces",
                scene.Width, scene.Height, static_cast<int>(scene.Format), static_cast<uint32_t>(hr));
            pt::Raster::Release();
            g.failed = true;
            return false;
        }
        g.desc = scene;
        spdlog::info("PathTracing: raster layer targets {}x{} format {} samples {}", scene.Width, scene.Height,
            static_cast<int>(scene.Format), static_cast<int>(scene.MultiSampleType));
        return true;
    }

    // Saves and restores everything a redraw changes
    class StateScope
    {
    public:
        explicit StateScope(IDirect3DDevice9* device) : device(device)
        {
            device->GetRenderTarget(0, &target);
            device->GetViewport(&viewport);
            device->GetScissorRect(&scissor);
            device->GetPixelShaderConstantB(0, bools, 16);
            device->GetVertexShaderConstantB(0, vsBools, 16);
            device->GetPixelShader(&pixelShader);
            device->GetRenderTarget(1, &target1);
            device->GetRenderTarget(2, &target2);
            device->GetRenderTarget(3, &target3);
            device->GetDepthStencilSurface(&depth);
        }

        ~StateScope()
        {
            device->SetRenderTarget(0, target);
            device->SetRenderTarget(1, target1);
            device->SetRenderTarget(2, target2);
            device->SetRenderTarget(3, target3);
            device->SetDepthStencilSurface(depth);
            if (depth)
                depth->Release();
            device->SetPixelShader(pixelShader);
            device->SetVertexShaderConstantB(0, vsBools, 16);
            device->SetViewport(&viewport);
            device->SetScissorRect(&scissor);
            device->SetPixelShaderConstantB(0, bools, 16);
            for (auto it = states.rbegin(); it != states.rend(); ++it)
                device->SetRenderState(it->first, it->second);
            for (const auto& c : psConstants)
                device->SetPixelShaderConstantF(c.reg, c.value, 1);
            for (const auto& c : vsConstants)
                device->SetVertexShaderConstantF(c.reg, c.value, 1);
            for (auto it = textures.rbegin(); it != textures.rend(); ++it)
            {
                device->SetTexture(it->first, it->second);
                if (it->second)
                    it->second->Release();
            }
            if (target)
                target->Release();
            if (target1)
                target1->Release();
            if (target2)
                target2->Release();
            if (target3)
                target3->Release();
            if (pixelShader)
                pixelShader->Release();
        }

        StateScope(const StateScope&) = delete;
        StateScope& operator=(const StateScope&) = delete;

        DWORD Get(D3DRENDERSTATETYPE state) const
        {
            DWORD value = 0;
            device->GetRenderState(state, &value);
            return value;
        }

        void Set(D3DRENDERSTATETYPE state, DWORD value)
        {
            states.emplace_back(state, Get(state));
            device->SetRenderState(state, value);
        }

        void SetPs(UINT reg, const float (&value)[4])
        {
            Constant c{ reg };
            device->GetPixelShaderConstantF(reg, c.value, 1);
            psConstants.push_back(c);
            device->SetPixelShaderConstantF(reg, value, 1);
        }

        void SetVs(UINT reg, const float (&value)[4])
        {
            Constant c{ reg };
            device->GetVertexShaderConstantF(reg, c.value, 1);
            vsConstants.push_back(c);
            device->SetVertexShaderConstantF(reg, value, 1);
        }

        // Puts back the constants and textures changed so far (render states and bools stay)
        void RestoreConstants()
        {
            for (const auto& c : psConstants)
                device->SetPixelShaderConstantF(c.reg, c.value, 1);
            for (const auto& c : vsConstants)
                device->SetVertexShaderConstantF(c.reg, c.value, 1);
            for (auto it = textures.rbegin(); it != textures.rend(); ++it)
                device->SetTexture(it->first, it->second);
        }

        // Current value of a constant, for changing some of its components
        void GetPs(UINT reg, float (&value)[4]) const { device->GetPixelShaderConstantF(reg, value, 1); }
        void GetVs(UINT reg, float (&value)[4]) const { device->GetVertexShaderConstantF(reg, value, 1); }

        void SetTexture(DWORD stage, IDirect3DBaseTexture9* texture)
        {
            IDirect3DBaseTexture9* previous = nullptr;
            device->GetTexture(stage, &previous);
            textures.emplace_back(stage, previous);
            device->SetTexture(stage, texture);
        }

        IDirect3DSurface9* target = nullptr;
        IDirect3DSurface9* target1 = nullptr;
        IDirect3DSurface9* target2 = nullptr;
        IDirect3DSurface9* target3 = nullptr;
        IDirect3DSurface9* depth = nullptr;
        IDirect3DPixelShader9* pixelShader = nullptr;
        D3DVIEWPORT9 viewport{};
        RECT scissor{};
        BOOL bools[16]{};
        BOOL vsBools[16]{};

    private:
        struct Constant
        {
            UINT  reg;
            float value[4];
        };
        IDirect3DDevice9* device;
        std::vector<std::pair<D3DRENDERSTATETYPE, DWORD>> states;
        std::vector<Constant> psConstants, vsConstants;
        std::vector<std::pair<DWORD, IDirect3DBaseTexture9*>> textures;
    };

    // The draw's geometry; on a surface traced as real relief without the game's parallax: the tracer reads the layers
    // at the relief's flat point, where the texture lies unshifted
    HRESULT DrawGeometry(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        BOOL bools[16]{}, parallax = FALSE;
        const bool flat = g.reliefOn && g.parallaxBool < 16 && SUCCEEDED(device->GetPixelShaderConstantB(0, bools, 16));
        if (flat)
        {
            parallax = std::exchange(bools[g.parallaxBool], FALSE);
            device->SetPixelShaderConstantB(g.parallaxBool, &bools[g.parallaxBool], 1);
            ++g.reliefDraws;
        }
        const HRESULT hr = draw.indexed
            ? device->DrawIndexedPrimitive(draw.primitive, draw.baseVertex, draw.minIndex, draw.numVertices, draw.start, draw.count)
            : device->DrawPrimitive(draw.primitive, draw.start, draw.count);
        if (flat)
            device->SetPixelShaderConstantB(g.parallaxBool, &parallax, 1);
        return hr;
    }

    // Draws the game's draw again into layers (render targets 0..3; LayerCount for none) as a pure colour pass matching
    // the depth the game's draw wrote, in the layers' own depth buffer (RedrawDepth)
    void RedrawTargets(IDirect3DDevice9* device, StateScope& state, const Layer (&targets)[4], const pt::Raster::Draw& draw,
                       DWORD colourWrite)
    {
        for (DWORD i = 0; i < 4; ++i)
            device->SetRenderTarget(i, targets[i] == LayerCount ? nullptr : g.layers[targets[i]].surface);
        device->SetDepthStencilSurface(g.depth);
        device->SetViewport(&state.viewport);
        device->SetScissorRect(&state.scissor);
        state.Set(D3DRS_COLORWRITEENABLE, colourWrite);
        state.Set(D3DRS_ZWRITEENABLE, FALSE);
        state.Set(D3DRS_STENCILWRITEMASK, 0);
        const DWORD depthFunc = state.Get(D3DRS_ZFUNC);
        if (depthFunc == D3DCMP_LESS)
            state.Set(D3DRS_ZFUNC, D3DCMP_LESSEQUAL);
        else if (depthFunc == D3DCMP_GREATER)
            state.Set(D3DRS_ZFUNC, D3DCMP_GREATEREQUAL);

        const HRESULT hr = DrawGeometry(device, draw);
        if (SUCCEEDED(hr))
            for (Layer target : targets)
                if (target != LayerCount)
                    g.layers[target].drawn = true;
    }

    void Redraw(IDirect3DDevice9* device, StateScope& state, Layer layer, const pt::Raster::Draw& draw, DWORD colourWrite)
    {
        RedrawTargets(device, state, { layer, LayerCount, LayerCount, LayerCount }, draw, colourWrite);
    }

    // A draw that writes the game's depth (its depth prepass, and any other) writes the layers' own too, with the game's
    // states: that depth is the game's
    void RedrawDepth(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        StateScope state(device);
        device->SetRenderTarget(0, g.layers[L_Albedo].surface);
        device->SetRenderTarget(1, nullptr);
        device->SetRenderTarget(2, nullptr);
        device->SetRenderTarget(3, nullptr);
        device->SetDepthStencilSurface(g.depth);
        device->SetViewport(&state.viewport);
        device->SetScissorRect(&state.scissor);
        state.Set(D3DRS_COLORWRITEENABLE, 0);
        DrawGeometry(device, draw);
        ++g.depthDraws;
    }

    // Overlays blend over the surface below them: alpha-blended and multiplicative decals
    bool IsOverlay(const pt::Raster::Draw& draw)
    {
        const DWORD src = draw.srcBlend, dst = draw.destBlend;
        return draw.alphaBlend && ((src == D3DBLEND_SRCALPHA && dst == D3DBLEND_INVSRCALPHA) ||
            (src == D3DBLEND_DESTCOLOR && dst == D3DBLEND_ZERO) || (src == D3DBLEND_ZERO && dst == D3DBLEND_SRCCOLOR));
    }

    // An additional light pass of an object, added over its base pass. Shadowed lights (SCCT's projected spots) are
    // weighted by the destination alpha, where an earlier pass wrote the light's shadow buffer test.
    bool IsLightPass(const pt::Raster::Draw& draw)
    {
        return draw.alphaBlend && (draw.srcBlend == D3DBLEND_ONE || draw.srcBlend == D3DBLEND_DESTALPHA) &&
            draw.destBlend == D3DBLEND_ONE;
    }

    bool IsBasePass(const pt::Raster::Draw& draw)
    {
        return !draw.alphaBlend || (draw.srcBlend == D3DBLEND_ONE && draw.destBlend == D3DBLEND_ZERO);
    }

    // The specular-mask pass of a world shader writes the mask to alpha for a later pass, and lights nothing
    bool IsSpecularMaskPass(IDirect3DDevice9* device)
    {
        BOOL on = FALSE;
        return FAILED(device->GetPixelShaderConstantB(PsSpecularMaskPass, &on, 1)) || on;
    }

    // The object's id in the receiver layer; 0 once this frame has used them all
    uint32_t ReceiverId(uint64_t geometryKey)
    {
        const auto next = static_cast<uint32_t>(g.receivers.size() + 1);
        if (next >= pt::Raster::MaxReceivers)
        {
            const auto known = g.receivers.find(geometryKey);
            return known == g.receivers.end() ? 0 : known->second;
        }
        return g.receivers.try_emplace(geometryKey, next).first->second;
    }

    // The lights the game lights this pass of an object with (b0..b6), in world space, with the pass's colours
    // The character shader's b0..b3 are its blended vertex lights, part of the ambient layer (RedrawAmbient)
    void RecordReceiverLights(IDirect3DDevice9* device, const pt::Raster::Draw& draw, Kind kind)
    {
        if (IsOverlay(draw) || !(IsBasePass(draw) || IsLightPass(draw)) || IsSpecularMaskPass(device))
            return;
        // A base pass replaces what the object's earlier passes drew (some objects are drawn twice), so their lights too
        if (IsBasePass(draw))
        {
            const uint32_t drawn = ReceiverId(draw.geometryKey);
            std::erase_if(g.receiverLights, [drawn](const pt::Raster::ReceiverLight& l) { return l.receiver == drawn; });
            g.falloffs.erase(draw.geometryKey);
        }
        BOOL on[16]{};
        if (FAILED(device->GetPixelShaderConstantB(0, on, 16)))
            return;
        if (kind == Kind::Character)
            std::fill_n(on, OmniLights, FALSE);
        if (std::none_of(on, on + OmniLights + SpotLights, [](BOOL b) { return b; }))
            return;
        const uint32_t id = ReceiverId(draw.geometryKey);
        pt::Float4x4 toWorld, toObject;
        std::memcpy(toWorld.m, draw.localToWorld, sizeof(toWorld.m));
        if (id == 0 || !pt::InverseAffine(toWorld, toObject))
            return;
        const auto& m = draw.localToWorld;
        // The omnis' range terms as the game interpolates them over the surface, from the object's first pass with omnis
        // since its base pass
        const bool omnis = std::any_of(on, on + OmniLights, [](BOOL b) { return b; });
        const bool falloff = omnis && g.falloffShader && !draw.alphaTest && g.falloffs.insert(draw.geometryKey).second;
        if (falloff)
        {
            StateScope state(device);
            device->SetPixelShader(g.falloffShader);
            state.Set(D3DRS_ALPHABLENDENABLE, FALSE);
            Redraw(device, state, L_OmniFalloff, draw, 0xF);
        }
        for (UINT k = 0; k < OmniLights + SpotLights; ++k)
        {
            if (!on[k])
                continue;
            const bool spot = k >= OmniLights;
            const UINT slot = spot ? k - OmniLights : k;
            const UINT colour = (spot ? PsSpotColour : PsOmniColour) + 2 * slot;
            float p[4]{};
            pt::Raster::ReceiverLight light{ id };
            if (FAILED(device->GetVertexShaderConstantF(spot ? VsSpotRegisters[slot] : VsOmniPosition + slot, p, 1)) ||
                FAILED(device->GetPixelShaderConstantF(colour, light.diffuse, 1)))
                continue;
            if (on[(spot ? PsSpotSpecular : PsOmniSpecular) + slot])
                device->GetPixelShaderConstantF(colour + 1, light.specular, 1);
            float plane[4]{};
            if (spot && SUCCEEDED(device->GetVertexShaderConstantF(VsSpotRegisters[slot] + VsSpotRampOffset, plane, 1)))
                for (int j = 0; j < 4; ++j)   // u = plane . object position = (world position * toObject) . plane
                    light.ramp[j] = toObject.m[j][0] * plane[0] + toObject.m[j][1] * plane[1] + toObject.m[j][2] * plane[2] +
                        toObject.m[j][3] * plane[3];
            for (int j = 0; j < 3; ++j)
                light.position[j] = p[0] * m[0][j] + p[1] * m[1][j] + p[2] * m[2][j] + m[3][j];
            if (!spot && falloff)
                light.ramp[0] = static_cast<float>(slot + 1);
            // The same light pass repeated (objects drawn twice) lights the object once in the game
            const bool repeated = std::any_of(g.receiverLights.begin(), g.receiverLights.end(), [&light](const pt::Raster::ReceiverLight& l)
            {
                return l.receiver == light.receiver && std::memcmp(l.position, light.position, sizeof(l.position)) == 0 &&
                    std::memcmp(l.diffuse, light.diffuse, sizeof(l.diffuse)) == 0;
            });
            if (repeated)
                continue;
            g.receiverLights.push_back(light);
        }
    }

    void ForceWhiteAmbient(IDirect3DDevice9* device, StateScope& state, Kind kind)
    {
        float value[4];
        // The vertex colour is part of the ambient term (v2 * c123 + c125), which the game adds the lights to: the surface
        // colour leaves it out
        if (kind == Kind::VertexAmbient)
        {
            state.GetVs(VsAmbientScale, value);
            value[0] = value[1] = value[2] = 0.0f;
            state.SetVs(VsAmbientScale, value);
            state.GetVs(VsAmbientBias, value);
            value[0] = value[1] = value[2] = 1.0f;
            state.SetVs(VsAmbientBias, value);
            return;
        }
        if (kind == Kind::Lightmap)
        {
            state.SetTexture(LightmapSampler, g.black);
            state.GetPs(PsLightmapExtra, value);
            value[2] = 0.0f;
            state.SetPs(PsLightmapExtra, value);
        }
        state.GetPs(PsAmbient, value);
        value[0] = value[1] = value[2] = 1.0f;
        state.SetPs(PsAmbient, value);
    }

    // The object's receiver id, as the albedo redraw's colour with the ambient term set to the id's encoding (the
    // surface colour is white and everything else off). Called with the albedo redraw's state in place.
    void RedrawReceiver(IDirect3DDevice9* device, Kind kind, const pt::Raster::Draw& draw)
    {
        const uint32_t id = ReceiverId(draw.geometryKey);
        if (id == 0)
            return;
        StateScope state(device);
        state.SetTexture(AlbedoSampler, g.whiteFlat);
        state.Set(D3DRS_SRGBWRITEENABLE, FALSE);
        float value[4];
        auto encode = [id](float (&v)[4])
        {
            v[0] = static_cast<float>(id & 255u) / 255.0f;
            v[1] = static_cast<float>(id >> 8) / 255.0f;
            v[2] = static_cast<float>(pt::Raster::ReceiverCheck(id)) / 255.0f;
        };
        if (kind == Kind::VertexAmbient)
        {
            state.GetVs(VsAmbientScale, value);
            value[0] = value[1] = value[2] = 0.0f;
            state.SetVs(VsAmbientScale, value);
            state.GetVs(VsAmbientBias, value);
            encode(value);
            state.SetVs(VsAmbientBias, value);
        }
        else
        {
            state.GetPs(PsAmbient, value);
            encode(value);
            state.SetPs(PsAmbient, value);
        }
        Redraw(device, state, L_Receiver, draw, 0x7);
    }

    // The ambient term the game multiplies the surface colour by (vertex colour, lightmap or constant: everything but
    // the per-pixel lights b0..b6), from a base pass with a white surface colour. Called with the albedo redraw's
    // state in place (lights, specular and fog off), whose ambient override it undoes. A character's blended vertex
    // lights (b0, b1) stay on: the game lights characters with them unshadowed, as it does with the ambient term.
    void RedrawAmbient(IDirect3DDevice9* device, StateScope& albedoState, const pt::Raster::Draw& draw, Kind kind)
    {
        StateScope state(device);
        albedoState.RestoreConstants();
        if (kind == Kind::Character)
        {
            BOOL bools[16]{};
            bools[CharacterDiffuse] = albedoState.bools[CharacterDiffuse];
            bools[CharacterRamp] = albedoState.bools[CharacterRamp];
            bools[Parallax] = albedoState.bools[Parallax];
            device->SetPixelShaderConstantB(0, bools, 16);
        }
        state.SetTexture(AlbedoSampler, g.whiteFlat);
        Redraw(device, state, L_Ambient, draw, 0x7);
        ++g.ambientDraws;
    }

    // The specular of a character's blended vertex lights (b2: VS c126..c133 into v5, v6), unshadowed as in the game:
    // its base pass with that alone on and a black surface colour, so the shader's output is mask * that specular.
    // Called with the albedo redraw's state in place, like RedrawAmbient.
    void RedrawCharacterSpecular(IDirect3DDevice9* device, StateScope& albedoState, const pt::Raster::Draw& draw)
    {
        if (!albedoState.bools[CharacterSpecular] || !albedoState.bools[PsSpecular])
            return;
        StateScope state(device);
        albedoState.RestoreConstants();
        BOOL bools[16]{};
        for (UINT b : { CharacterSpecular, PsSpecular, PsFresnel, Parallax })
            bools[b] = albedoState.bools[b];
        device->SetPixelShaderConstantB(0, bools, 16);
        state.SetTexture(AlbedoSampler, g.black);
        Redraw(device, state, L_GameSpecular, draw, 0x7);
    }

    // Base passes, and decals that blend over the surfaces below them as in the game. An object whose base pass is not
    // a world shader (a flat ambient colour) gets its surface from its first additive light pass instead.
    // Returns whether the draw is the object's surface rather than a decal over it
    bool RedrawAlbedo(IDirect3DDevice9* device, const pt::Raster::Draw& draw, Kind kind)
    {
        const bool overlay = IsOverlay(draw);
        const bool lightPass = IsLightPass(draw);
        const bool base = IsBasePass(draw);
        if ((draw.colourWrite & 7) != 7 || !(overlay || lightPass || base))
            return false;
        if (!overlay && !g.surfaces.insert(draw.geometryKey).second && lightPass)
            return false;
        if (IsSpecularMaskPass(device))
            return false;

        StateScope state(device);
        // A surface replaces what is below it, alpha included (the game's base passes can keep the target's alpha)
        if (!overlay)
            state.Set(D3DRS_ALPHABLENDENABLE, FALSE);
        g.lightPassDraws += lightPass;
        BOOL unlit[16]{};
        unlit[Parallax] = state.bools[Parallax];   // parallax offsets the UVs
        device->SetPixelShaderConstantB(0, unlit, 16);
        ForceWhiteAmbient(device, state, kind);

        // Opaque surfaces write alpha 1 as coverage. Alpha-tested ones keep the glow-mask alpha the test reads, which
        // passed the test and so is non-zero. Decals leave the alpha of the surface below.
        if (!overlay && !draw.alphaTest)
        {
            float glow[4];
            state.GetPs(PsGlow, glow);
            glow[0] = 0.0f;
            glow[1] = 1.0f;
            state.SetPs(PsGlow, glow);
        }
        Redraw(device, state, L_Albedo, draw, overlay ? 0x7 : 0xF);
        ++g.albedoDraws[static_cast<int>(kind)];
        if (!overlay)
            RedrawReceiver(device, kind, draw);
        if (base)
            RedrawAmbient(device, state, draw, kind);
        if (base && kind == Kind::Character)
            RedrawCharacterSpecular(device, state, draw);
        return !overlay;
    }

    // Diagnostics (PT_DIAG=1): SPECDIAG, an object's surface pass whose specular (b12) turns on or off, with the pass's
    // bools b0..b15 (b0..b6 its lights: four omnis, three spots) and the material's specular constants (c2)
    void DiagSurfaceSpecular(IDirect3DDevice9* device, const pt::Raster::Draw& draw, const BOOL (&bools)[16])
    {
        static const bool on = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
        if (!on)
            return;
        // Each object's last pass: its specular and its description, printed with the pass that turns it on or off
        struct Last
        {
            bool specular;
            std::string text;
        };
        static std::unordered_map<uint64_t, Last> last;
        const bool specular = bools[PsSpecular] != 0;
        char all[17]{};
        for (UINT k = 0; k < 16; ++k)
            all[k] = bools[k] ? '1' : '0';
        float c2[4]{};
        device->GetPixelShaderConstantF(2, c2, 1);
        // Each omni on: its position (VS c102 + slot, object space) and the PS colour pair c6 + 2 slot, c7 + 2 slot
        std::string omnis;
        for (UINT k = 0; k < OmniLights; ++k)
        {
            if (!bools[k])
                continue;
            float p[4]{}, a[4]{}, b[4]{};
            device->GetVertexShaderConstantF(VsOmniPosition + k, p, 1);
            device->GetPixelShaderConstantF(6 + 2 * k, a, 1);
            device->GetPixelShaderConstantF(7 + 2 * k, b, 1);
            omnis += fmt::format(" omni{} @{:.0f},{:.0f},{:.0f} c{} {:.3f} {:.3f} {:.3f} c{} {:.3f} {:.3f} {:.3f};", k, p[0], p[1], p[2],
                6 + 2 * k, a[0], a[1], a[2], 7 + 2 * k, b[0], b[1], b[2]);
        }
        IDirect3DBaseTexture9* mask = nullptr;
        device->GetTexture(2, &mask);
        if (mask)
            mask->Release();
        std::string text = fmt::format("specular {}, bools b0..b15 {}, c2 {:.3f} {:.3f} {:.3f} {:.3f}, s2 {};{}", specular ? "on" : "off", all,
            c2[0], c2[1], c2[2], c2[3], static_cast<const void*>(mask), omnis);
        auto [it, added] = last.try_emplace(draw.geometryKey, Last{ specular, text });
        if (!added && it->second.specular != specular)
            spdlog::info("SPECDIAG geometry {:016X} at {:.0f},{:.0f},{:.0f}, {} primitives\n    was: {}\n    now: {}", draw.geometryKey,
                draw.localToWorld[3][0], draw.localToWorld[3][1], draw.localToWorld[3][2], draw.count, it->second.text, text);
        it->second = Last{ specular, std::move(text) };
    }

    // Diagnostics (PT_DIAG_LIGHT=x,y,z): once per object, a pass of the game's that lights it with an omni standing within
    // 60 units of that point (world), with the pass's omnis: their place (world) and colour pairs c6 + 2 slot, c7 + 2 slot
    // (w: the range bias), 200 objects at most (LIGHTDIAG)
    void DiagLightAt(IDirect3DDevice9* device, const pt::Raster::Draw& draw, const BOOL (&bools)[16])
    {
        static const std::optional<pt::Float3> at = []() -> std::optional<pt::Float3> {
            char b[96]{};
            const DWORD n = GetEnvironmentVariableA("PT_DIAG_LIGHT", b, sizeof(b));
            pt::Float3 p{};
            if (n == 0 || n >= sizeof(b) || std::sscanf(b, "%f,%f,%f", &p.x, &p.y, &p.z) != 3)
                return std::nullopt;
            return p;
        }();
        static std::unordered_set<uint64_t> logged;
        if (!at || logged.size() >= 200 || logged.count(draw.geometryKey))
            return;
        const auto& m = draw.localToWorld;
        bool close = false;
        std::string omnis;
        for (UINT k = 0; k < OmniLights; ++k)
        {
            if (!bools[k])
                continue;
            float p[4]{}, a[4]{}, b[4]{};
            device->GetVertexShaderConstantF(VsOmniPosition + k, p, 1);
            device->GetPixelShaderConstantF(6 + 2 * k, a, 1);
            device->GetPixelShaderConstantF(7 + 2 * k, b, 1);
            const float w[3]{ p[0] * m[0][0] + p[1] * m[1][0] + p[2] * m[2][0] + m[3][0], p[0] * m[0][1] + p[1] * m[1][1] + p[2] * m[2][1] + m[3][1],
                              p[0] * m[0][2] + p[1] * m[1][2] + p[2] * m[2][2] + m[3][2] };
            const float dx = w[0] - at->x, dy = w[1] - at->y, dz = w[2] - at->z;
            close = close || dx * dx + dy * dy + dz * dz < 60.0f * 60.0f;
            omnis += fmt::format(" omni{} @{:.0f},{:.0f},{:.0f} c{} {:.3f} {:.3f} {:.3f} w {:.3f} c{} {:.3f} {:.3f} {:.3f} w {:.3f};", k, w[0], w[1], w[2],
                6 + 2 * k, a[0], a[1], a[2], a[3], 7 + 2 * k, b[0], b[1], b[2], b[3]);
        }
        if (!close)
            return;
        logged.insert(draw.geometryKey);
        float vc[4][4]{};
        for (int i = 0; i < 4; ++i)
            device->GetVertexShaderConstantF(std::array{ 1, 3, 5, 7 }[i], vc[i], 1);
        spdlog::info("LIGHTDIAG geometry {:016X} at {:.0f},{:.0f},{:.0f}, {} primitives, VS c1 {:.3f} {:.3f} {:.3f} {:.3f} c3 {:.3f} {:.3f} {:.3f} {:.3f} "
            "c5 {:.3f} {:.3f} {:.3f} {:.3f} c7.w {:.4f}:{}", draw.geometryKey, m[3][0], m[3][1], m[3][2], draw.count, vc[0][0], vc[0][1], vc[0][2],
            vc[0][3], vc[1][0], vc[1][1], vc[1][2], vc[1][3], vc[2][0], vc[2][1], vc[2][2], vc[2][3], vc[3][3], omnis);
    }

    // The shading normal and specular terms of a surface (raster_surface.hlsl). The vertex shader's spot lights b4..b6
    // are put far out along the world axes, given in object space by the rows of the inverse object transform.
    void RedrawSurface(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        pt::Float4x4 toWorld, toObject;
        std::memcpy(toWorld.m, draw.localToWorld, sizeof(toWorld.m));
        if (!g.surfaceShader || !pt::InverseAffine(toWorld, toObject))
            return;
        float longest = 0.0f;
        for (int k = 0; k < 3; ++k)
            for (int j = 0; j < 3; ++j)
                longest = std::max(longest, std::abs(toObject.m[k][j]));
        if (longest <= 0.0f)
            return;
        // Far enough that the vertex position is lost in the light vector's direction, near enough for float precision
        const float distance = 1.0e7f / longest;

        StateScope state(device);
        DiagSurfaceSpecular(device, draw, state.bools);
        DiagLightAt(device, draw, state.bools);
        // The material's specular mask in every frame, whether or not the game computes its specular in this one
        // (bPtMaterialSpecular); the scope puts the game's bools back
        if (bPtMaterialSpecular != 0 && !state.bools[PsSpecular])
        {
            BOOL psBools[16];
            std::memcpy(psBools, state.bools, sizeof(psBools));
            psBools[PsSpecular] = TRUE;
            device->SetPixelShaderConstantB(0, psBools, 16);
        }
        for (int k = 0; k < 3; ++k)
        {
            float axis[4]{ toObject.m[k][0] * distance, toObject.m[k][1] * distance, toObject.m[k][2] * distance, 0.0f };
            state.SetVs(VsSpotRegisters[k], axis);
        }
        float camera[4];
        state.GetVs(VsCamera, camera);
        camera[3] = 1.0f;
        state.SetVs(VsCamera, camera);
        BOOL vsBools[16];
        std::memcpy(vsBools, state.vsBools, sizeof(vsBools));
        for (UINT b = 0; b < VsSpotFlags + 3; ++b)
            vsBools[b] = b >= VsSpotFlags;
        device->SetVertexShaderConstantB(0, vsBools, 16);
        device->SetPixelShader(g.surfaceShader);
        state.Set(D3DRS_ALPHABLENDENABLE, FALSE);
        state.Set(D3DRS_COLORWRITEENABLE1, 0xF);
        state.Set(D3DRS_COLORWRITEENABLE2, 0xF);
        state.Set(D3DRS_COLORWRITEENABLE3, 0xF);
        if (!draw.alphaTest)
        {
            float glow[4];
            state.GetPs(PsGlow, glow);
            glow[0] = 0.0f;
            glow[1] = 1.0f;
            state.SetPs(PsGlow, glow);
        }
        RedrawTargets(device, state, { L_Normal, L_Specular, L_VertexNormal, L_RainNormal }, draw, 0xF);
        ++g.surfaceDraws;
    }

    void RedrawReflection(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        StateScope state(device);
        BOOL bools[16];
        std::memcpy(bools, state.bools, sizeof(bools));
        bools[EnvFresnel] = FALSE;   // the path tracer applies its own Fresnel
        bools[EnvFog] = FALSE;
        device->SetPixelShaderConstantB(0, bools, 16);
        state.SetTexture(EnvironmentSampler, g.white);
        state.Set(D3DRS_ALPHABLENDENABLE, TRUE);
        state.Set(D3DRS_SRCBLEND, D3DBLEND_ONE);
        state.Set(D3DRS_DESTBLEND, D3DBLEND_ONE);
        state.Set(D3DRS_BLENDOP, D3DBLENDOP_ADD);
        state.Set(D3DRS_ALPHATESTENABLE, FALSE);
        Redraw(device, state, L_Reflection, draw, 0x7);
        ++g.reflectionDraws;
    }

    // Whether an environment pass is the normal-mapped variant (retail-ps3.asm 0x1112d158: it samples s0)
    bool NormalMappedEnvironment(IDirect3DPixelShader9* ps)
    {
        auto [it, added] = g.normalMappedEnvironment.try_emplace(ps, false);
        if (added)
            it->second = (Shape(Bytecode(ps)).samplers & 1u) != 0;
        return it->second;
    }

    // The normal a normal-mapped environment pass reflects about, weighted by its strength (raster_reflection.hlsl). Its
    // vertex shaders (retail-vs3.asm 0x11120588, 0x11121680, 0x111249c8) give the tangent frame through c28..c30, here
    // the rows of the inverse object transform, so the normal comes out in world space.
    void RedrawReflectionNormal(IDirect3DDevice9* device, IDirect3DPixelShader9* ps, const pt::Raster::Draw& draw)
    {
        if (!g.reflectionShader || !NormalMappedEnvironment(ps))
            return;
        pt::Float4x4 toWorld, toObject;
        std::memcpy(toWorld.m, draw.localToWorld, sizeof(toWorld.m));
        if (!pt::InverseAffine(toWorld, toObject))
            return;
        StateScope state(device);
        // A normal goes into the world by the inverse transpose (meshes are scaled unevenly: terrain), so a world axis is
        // a row of the inverse object transform, as for RedrawSurface's spot lights
        for (int k = 0; k < 3; ++k)
        {
            float row[4]{ toObject.m[k][0], toObject.m[k][1], toObject.m[k][2], 0.0f };
            state.SetVs(VsEnvironmentFrame + k, row);
        }
        device->SetPixelShader(g.reflectionShader);
        state.Set(D3DRS_ALPHABLENDENABLE, TRUE);
        state.Set(D3DRS_SRCBLEND, D3DBLEND_ONE);
        state.Set(D3DRS_DESTBLEND, D3DBLEND_ONE);
        state.Set(D3DRS_BLENDOP, D3DBLENDOP_ADD);
        state.Set(D3DRS_SEPARATEALPHABLENDENABLE, FALSE);
        state.Set(D3DRS_ALPHATESTENABLE, FALSE);
        Redraw(device, state, L_ReflectionNormal, draw, 0xF);
    }

    // Opaque surfaces drawn by other shaders do not take the game's lights. They keep the game's own colour unless a world
    // pass of the same object draws over them later: the unlit layer holds the colour (alpha 0 where drawn, cleared to
    // 1), and the albedo layer's alpha is cleared to 0 so that only a later world pass marks the pixel as lit.
    void RedrawUnlit(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        StateScope state(device);
        state.Set(D3DRS_ALPHABLENDENABLE, TRUE);
        state.Set(D3DRS_SRCBLEND, D3DBLEND_ONE);
        state.Set(D3DRS_DESTBLEND, D3DBLEND_ZERO);
        state.Set(D3DRS_BLENDOP, D3DBLENDOP_ADD);
        state.Set(D3DRS_SEPARATEALPHABLENDENABLE, TRUE);
        state.Set(D3DRS_SRCBLENDALPHA, D3DBLEND_ZERO);
        state.Set(D3DRS_DESTBLENDALPHA, D3DBLEND_ZERO);
        state.Set(D3DRS_BLENDOPALPHA, D3DBLENDOP_ADD);
        Redraw(device, state, L_Unlit, draw, 0xF);
        Redraw(device, state, L_Albedo, draw, 0x8);
        ++g.unlitDraws;
    }

    void LogEffectShader(IDirect3DPixelShader9* ps, const pt::Raster::Draw& draw, const char* use)
    {
        if (g.loggedEffectShaders.size() >= 24 || !g.loggedEffectShaders.insert(ps).second)
            return;
        const ShaderShape shape = ps ? Shape(Bytecode(ps)) : ShaderShape{};
        spdlog::info("PathTracing: raster effects {} pixel shader {} ({} instructions, samplers {:04X}), blend {}/{}",
            use, static_cast<const void*>(ps), shape.instructions, shape.samplers, draw.srcBlend, draw.destBlend);
    }

    // Effects keep the game's states. Alpha tracks how much of the surface below remains: additive draws leave it,
    // alpha-blended ones scale it by 1 - source alpha.
    void RedrawEffect(IDirect3DDevice9* device, const pt::Raster::Draw& draw, IDirect3DPixelShader9* ps)
    {
        const bool additive = draw.destBlend == D3DBLEND_ONE;
        const bool blended = draw.srcBlend == D3DBLEND_SRCALPHA && draw.destBlend == D3DBLEND_INVSRCALPHA;
        if (!draw.alphaBlend || (!additive && !blended))
        {
            g.skippedEffects += draw.alphaBlend;
            return;
        }
        LogEffectShader(ps, draw, "drawn");
        StateScope state(device);
        state.Set(D3DRS_SEPARATEALPHABLENDENABLE, TRUE);
        state.Set(D3DRS_SRCBLENDALPHA, D3DBLEND_ZERO);
        state.Set(D3DRS_DESTBLENDALPHA, additive ? D3DBLEND_ONE : D3DBLEND_INVSRCALPHA);
        state.Set(D3DRS_BLENDOPALPHA, D3DBLENDOP_ADD);
        Redraw(device, state, L_Effects, draw, (draw.colourWrite & 7) | 8);
        ++(additive ? g.additiveDraws : g.blendedDraws);
    }

    void LogStats()
    {
        spdlog::info("PathTracing: raster layers after 600 frames: albedo {} vertex-ambient, {} character, {} lightmapped "
            "({} from light passes); {} surface draws; {} ambient draws; {} reflection draws; {} unlit draws; effects {} additive, {} alpha-blended, {} other blends skipped; "
            "{} depth draws; {} draws without parallax for real relief",
            g.albedoDraws[static_cast<int>(Kind::VertexAmbient)], g.albedoDraws[static_cast<int>(Kind::Character)],
            g.albedoDraws[static_cast<int>(Kind::Lightmap)], g.lightPassDraws, g.surfaceDraws, g.ambientDraws, g.reflectionDraws, g.unlitDraws, g.additiveDraws,
            g.blendedDraws, g.skippedEffects, g.depthDraws, g.reliefDraws);
    }
}

bool pt::Raster::LitWorldShader(IDirect3DPixelShader9* ps)
{
    const Kind kind = ps ? Classify(ps) : Kind::Other;
    return kind == Kind::VertexAmbient || kind == Kind::Character || kind == Kind::Lightmap;
}

// The shader SCCT draws its unlit surfaces with (light tubes, bulbs, the goggles' lamps): ps_1_1 "tex t0; mul r0, t0, c0"
bool pt::Raster::UnlitShader(IDirect3DPixelShader9* ps)
{
    if (!ps)
        return false;
    auto [it, added] = g.unlitShaders.try_emplace(ps, false);
    if (added)
    {
        static constexpr DWORD Unlit[] = { 0xFFFF0101, 0x00000042, 0xB00F0000, 0x00000005, 0x800F0000, 0xB0E40000, 0xA0E40000, 0x0000FFFF };
        const auto words = Bytecode(ps);
        it->second = words.size() == std::size(Unlit) && std::equal(words.begin(), words.end(), Unlit);
    }
    return it->second;
}

bool pt::Raster::EnvironmentShader(IDirect3DPixelShader9* ps)
{
    return ps && Classify(ps) == Kind::Environment;
}

bool pt::Raster::Enabled()
{
    return bPtRasterAlbedo != 0 && !g.failed;
}

namespace
{
    // The fog of a lit world draw (PS b13): the vertex shader's fog coordinate o2.w = (object position, 1) . c118, the
    // pixel shader's factor sat(sat(o2.w) * c1.x + c1.y) and its colour c14; the plane is taken to world space
    void CaptureFog(IDirect3DDevice9* device, const pt::Raster::Draw& draw)
    {
        if (g.frameFog.valid)
            return;
        BOOL on = FALSE;
        if (FAILED(device->GetPixelShaderConstantB(PsFog, &on, 1)) || !on)
            return;
        float plane[4]{}, factor[4]{}, colour[4]{};
        if (FAILED(device->GetVertexShaderConstantF(VsFogPlane, plane, 1)) || FAILED(device->GetPixelShaderConstantF(PsFogFactor, factor, 1)) ||
            FAILED(device->GetPixelShaderConstantF(PsFogColour, colour, 1)))
            return;
        pt::Float4x4 toWorld, toObject;
        std::memcpy(toWorld.m, draw.localToWorld, sizeof(toWorld.m));
        if (!pt::InverseAffine(toWorld, toObject))
            return;
        // P_object = P_world * toObject (row vectors): the plane's world coefficients are toObject times it
        pt::Raster::Fog fog;
        for (int i = 0; i < 4; ++i)
            fog.plane[i] = toObject.m[i][0] * plane[0] + toObject.m[i][1] * plane[1] + toObject.m[i][2] * plane[2] + toObject.m[i][3] * plane[3];
        fog.scale = factor[0];
        fog.bias = factor[1];
        for (int i = 0; i < 3; ++i)
            fog.colour[i] = colour[i];
        fog.valid = std::isfinite(fog.plane[0] + fog.plane[1] + fog.plane[2] + fog.plane[3] + fog.scale + fog.bias);
        g.frameFog = fog;
    }
}

pt::Raster::Fog pt::Raster::CurrentFog()
{
    return g.fog;
}

void pt::Raster::BeginFrame(IDirect3DDevice9* device, IDirect3DSurface9* sceneTarget)
{
    g.active = false;
    g.sceneTarget = sceneTarget;
    D3DSURFACE_DESC desc{};
    if (!Enabled() || !device || !sceneTarget || FAILED(sceneTarget->GetDesc(&desc)) || !EnsureTargets(device, desc))
        return;

    StateScope state(device);
    state.Set(D3DRS_SCISSORTESTENABLE, FALSE);
    state.Set(D3DRS_COLORWRITEENABLE, 0xF);
    g.layers[L_Albedo].Clear(device, 0);
    g.layers[L_Reflection].Clear(device, 0);
    g.layers[L_Effects].Clear(device, D3DCOLOR_ARGB(255, 0, 0, 0));
    g.layers[L_Unlit].Clear(device, D3DCOLOR_ARGB(255, 0, 0, 0));
    g.layers[L_Normal].Clear(device, 0);
    g.layers[L_Specular].Clear(device, 0);
    g.layers[L_VertexNormal].Clear(device, 0);
    g.layers[L_Ambient].Clear(device, 0);
    g.layers[L_Receiver].Clear(device, 0);
    g.layers[L_OmniFalloff].Clear(device, 0);
    g.layers[L_GameSpecular].Clear(device, 0);
    g.layers[L_RainNormal].Clear(device, 0);
    g.layers[L_ReflectionNormal].Clear(device, 0);
    device->SetDepthStencilSurface(g.depth);
    device->Clear(0, nullptr, D3DCLEAR_ZBUFFER | D3DCLEAR_STENCIL, 0, 1.0f, 0);
    g.surfaces.clear();
    g.receivers.clear();
    g.falloffs.clear();
    g.receiverLights.clear();
    g.frameFog = {};
    g.active = true;

    if (++g.frames == 600)
        LogStats();
}

void pt::Raster::OnDraw(IDirect3DDevice9* device, const Draw& draw)
{
    if (!g.active || !device || ((draw.colourWrite & 7) == 0 && !draw.depthWrite))
        return;
    // Only the main view's scene colour draws
    IDirect3DSurface9* target = nullptr;
    if (FAILED(device->GetRenderTarget(0, &target)) || !target)
        return;
    target->Release();
    if (target != g.sceneTarget)
        return;

    IDirect3DPixelShader9* ps = nullptr;
    device->GetPixelShader(&ps);
    const Kind kind = ps ? Classify(ps) : Kind::Other;
    // Every repeat of a draw traced as relief is flat, without the parallax that stood in for the relief
    g.reliefOn = HasRelief(draw.instanceKey);
    g.parallaxBool = kind == Kind::Environment ? 0 : kind != Kind::Other ? Parallax : 16;
    if (draw.depthWrite)
        RedrawDepth(device, draw);
    if ((draw.colourWrite & 7) == 0)
    {
        g.reliefOn = false;
        if (ps)
            ps->Release();
        return;
    }
    const bool opaque = !draw.alphaBlend || (draw.srcBlend == D3DBLEND_ONE && draw.destBlend == D3DBLEND_ZERO);
    if (kind != Kind::Other && kind != Kind::Environment)
        RecordReceiverLights(device, draw, kind);
    if (kind == Kind::VertexAmbient || kind == Kind::Lightmap)
        CaptureFog(device, draw);
    // The world shaders' passes are lighting the path tracer does itself, never effects over it
    if (kind == Kind::Environment)
    {
        RedrawReflection(device, draw);
        RedrawReflectionNormal(device, ps, draw);
    }
    else if (kind != Kind::Other)
    {
        if (RedrawAlbedo(device, draw, kind))
            RedrawSurface(device, draw);
    }
    else if (opaque && draw.depthWrite && (draw.colourWrite & 7) == 7)
        RedrawUnlit(device, draw);
    else
        RedrawEffect(device, draw, ps);
    g.reliefOn = false;
    if (ps)
        ps->Release();
}

pt::Raster::Layers pt::Raster::Resolve(IDirect3DDevice9* device)
{
    Layers out;
    const bool active = std::exchange(g.active, false);
    // A frame without a fogged draw (looking at the sky) keeps the fog a while; a zone without fog ends it
    if (active)
    {
        if (g.frameFog.valid)
        {
            const pt::Raster::Fog& f = g.frameFog;
            if (!g.fog.valid || std::fabs(f.scale - g.fog.scale) > 1e-3f || std::fabs(f.bias - g.fog.bias) > 1e-3f ||
                std::fabs(f.colour[0] - g.fog.colour[0]) + std::fabs(f.colour[1] - g.fog.colour[1]) + std::fabs(f.colour[2] - g.fog.colour[2]) > 1e-3f)
            {
                const float n = std::sqrt(f.plane[0] * f.plane[0] + f.plane[1] * f.plane[1] + f.plane[2] * f.plane[2]);
                spdlog::info("PtRaster: the game's fog: coordinate 1 per {:.0f} units, factor sat(u) * {:.3f} + {:.3f}, colour ({:.3f}, {:.3f}, {:.3f})",
                    n > 0.0f ? 1.0f / n : 0.0f, f.scale, f.bias, f.colour[0], f.colour[1], f.colour[2]);
            }
            g.fog = g.frameFog;
            g.fogAge = 0;
        }
        else if (++g.fogAge > 30)
            g.fog = {};
    }
    if (!active || !device || !g.layers[L_Albedo].drawn)
        return out;
    out.albedo = g.layers[L_Albedo].Resolve(device);
    out.reflection = out.albedo ? g.layers[L_Reflection].Resolve(device) : nullptr;
    out.effects = g.layers[L_Effects].drawn ? g.layers[L_Effects].Resolve(device) : nullptr;
    out.unlit = g.layers[L_Unlit].drawn ? g.layers[L_Unlit].Resolve(device) : nullptr;
    if (out.albedo)
    {
        out.normal = g.layers[L_Normal].Resolve(device);
        out.specular = g.layers[L_Specular].Resolve(device);
        out.vertexNormal = g.layers[L_VertexNormal].Resolve(device);
        out.rainNormal = g.layers[L_RainNormal].Resolve(device);
        out.reflectionNormal = g.layers[L_ReflectionNormal].Resolve(device);
        out.ambient = g.layers[L_Ambient].Resolve(device);
        out.receiver = g.layers[L_Receiver].Resolve(device);
        out.omniFalloff = g.layers[L_OmniFalloff].Resolve(device);
        out.gameSpecular = g.layers[L_GameSpecular].Resolve(device);
        out.receiverLights = &g.receiverLights;
    }
    return out;
}

void pt::Raster::Release()
{
    for (auto& layer : g.layers)
        layer.Release();
    if (g.depth)
        g.depth->Release();
    g.depth = nullptr;
    if (g.black)
        g.black->Release();
    if (g.white)
        g.white->Release();
    if (g.whiteFlat)
        g.whiteFlat->Release();
    if (g.surfaceShader)
        g.surfaceShader->Release();
    if (g.falloffShader)
        g.falloffShader->Release();
    g.falloffShader = nullptr;
    if (g.reflectionShader)
        g.reflectionShader->Release();
    g.reflectionShader = nullptr;
    g.black = nullptr;
    g.white = nullptr;
    g.whiteFlat = nullptr;
    g.surfaceShader = nullptr;
    g.desc = {};
    g.active = false;
    g.pixelShaders.clear();
    g.unlitShaders.clear();
    g.normalMappedEnvironment.clear();
    g.loggedEffectShaders.clear();
    g.surfaces.clear();
    g.receivers.clear();
    g.receiverLights.clear();
}
