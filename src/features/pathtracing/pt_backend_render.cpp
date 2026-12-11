#include "stdafx.h"
#include "config.hpp"
#include "pt_backend_internal.hpp"
#include "pt_level_settings.hpp"
#include "pt_light_level.hpp"
#include "pt_raster.hpp"
#include "pt_volume_fog.hpp"
#include "pt_water.hpp"

#include "pt_shaders.h"

// Screen-space side of the backend: 3-pass PBR path tracer (primary G-buffer, direct RIS + soft shadows,
// decoupled multi-bounce indirect diffuse GI + GGX VNDF reflections), 64-bit FSR Ray Regeneration + FSR 4 /
// DLSS-RR + DLSS reconstruction bridge, and final HDR/vision-mode composite into SCCT's scene colour target.

namespace
{
    using namespace pt;
    using namespace pt::bk;

    // Matches FrameConstants in common.hlsli
    struct FrameConstants
    {
        Float4x4 viewToWorld;
        Float4x4 worldToView;
        Float4x4 viewToClip;
        Float4x4 prevWorldToView;
        Float4x4 prevViewToClip;
        float    proj[4];
        float    cameraPos[3];
        uint32_t frameIndex;
        uint32_t renderSize[2];
        uint32_t displaySize[2];
        float    jitter[2];
        uint32_t lightCount;
        uint32_t bounces;
        uint32_t samples;
        uint32_t debugView;
        uint32_t historyValid;
        float    pixelSpread;
        float    ambient[3];
        float    exposure;
        float    skyZenith[3];
        uint32_t interiorZone;
        float    skyHorizon[3];
        float    fogDensity;
        float    fogColor[3];
        float    fogStart;
        Float3   lightGridOrigin;
        float    fogEnd;
        Float3   lightGridScale;
        uint32_t lightGridSide;
        float    skyOrigin[3];       // the sky zone's camera (Camera::sky); skyValid 0 without one
        uint32_t skyValid;
        float    skyDirX[4], skyDirY[4], skyDirZ[4];   // a direction of the main view to the sky camera's: dot with each
        uint32_t roomTextures[4];    // SceneBindings::roomTextures
        float    fogPlane[4];        // unused
        float    fogScale;
        float    fogBias;
        uint32_t fogMode;
        uint32_t fogPad;
        uint32_t skyMode;            // 1: the physical sky (pt_sky.hlsli), Graphics.PathTracingSky; | 2: a painted moon glow
        float    skyTime;            // seconds, the clouds' drift
        float    skyLight;           // how much of the sky's light a diffuse bounce gathers, the level's SkyLight
        float    skyPad;
        float    skyFogShape[4];     // SkyCamera::fog: distance's weight, u at the sky camera, scale, bias
        float    skyFogColour[4];    // its colour (gamma), w = 1 with fog
        // The volumetric fog (pt_fog.hlsl), pt::VolumeFog::Values
        float    volumeShape[4];     // extinction per unit, height falloff per unit, base height, anisotropy
        float    volumeLight[4];     // the light reaching the fog from everywhere (linear), the lights' scale
        float    volumeRange[4];     // nearest and farthest view depth of the cells, log(far / near), one light's light at most
        uint32_t volumeSize[4];      // cells across, down, in depth; w bit 0: last frame's cells are valid
        float    volumeNoise[4];     // the density's variation: amount, 1 / patch size, drift (units a second); the lights' falloff distance
        // The tracer's own water (pt_water.hlsli), pt::Water::Values
        float    waterWave[4];       // the waves' height, longest wavelength, wind angle (radians), seconds
        float    waterGrid[4];       // the ripples' grid: a cell's size, cells across, the ripples' speed, damping
        int32_t  waterOrigin[4];     // the grid's first cell, this frame's and last frame's
        float    waterBody[4];       // the hue deep water keeps (r < 0: its base texture's), the depth for it
        uint32_t waterInfo[4];       // WATER_* bits, the ripples' texture slot, splashes, steps
        float    waterSim[4];        // a step's seconds, the push of a thing moving in, the ripples' largest height, caustics
        float    waterSplash[8][4];  // the game's splashes: world position, strength
        float    waterAbsorb[4];     // what the water absorbs per unit, given (1) or from its colour and depth (0)
        float    waterVolume[4];     // what it scatters per unit, its particles' chance in a cell, radius, cell side
        float    waterPrev[4];       // last frame's surface: the seconds since, the ripples' kept (1); the reflected light's scale
        // The emissive lighting (pt_emitters.hlsli)
        float    emitGrid[4];        // the emitters' grid: its first corner (world), a cell's side
        uint32_t emitInfo[4];        // the glowing meshes, their triangles, the clusters, EMIT_ON bits
        float    emitLight[4];       // the level's EmissiveScale, unused
    };
    static_assert(sizeof(FrameConstants) == 1056);
    constexpr uint64_t ConstantsStride = 1280;

    constexpr uint32_t LocalScreenCount = 3; // S_HitPos, S_FaceNorm, S_F0
    constexpr DXGI_FORMAT LocalScreenFormats[LocalScreenCount] =
    {
        DXGI_FORMAT_R32G32B32A32_FLOAT,   // S_HitPos
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // S_FaceNorm
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // S_F0
    };

    // The composite's use of the game's depth: Test it (less-equal, not written); None: the physical sky's pass
    // (TransferPhysicalSky), over the sky zone, whose depth would hide the sky; Write it, not tested (TransferReliefDepth);
    // WriteSky: that and the stencil cleared, as where the game drew nothing (its sky zone draws only where the world left
    // stencil bits 0 and 2 clear)
    enum class CompositeDepth { Test, None, Write, WriteSky };

    struct GraphicsPipeline
    {
        DXGI_FORMAT          format;
        DXGI_FORMAT          depthFormat;
        DXGI_SAMPLE_DESC     samples;
        bool                 modulateSensor;
        CompositeDepth       depthMode;
        ID3D12PipelineState* pso;
    };

    ID3D12RootSignature* gatherRS = nullptr;
    ID3D12RootSignature* ptRS = nullptr;
    ID3D12RootSignature* compositeRS = nullptr;
    ID3D12RootSignature* fogRS = nullptr;
    ID3D12PipelineState* fogPSO = nullptr;
    // pt_sky.hlsl, with the fog's root signature: the game's sky measured, the sky map for rays, the camera's view of it
    ID3D12PipelineState* skyGameMapPSO = nullptr;
    ID3D12PipelineState* skyStatsPSO = nullptr;
    ID3D12PipelineState* skyMapPSO = nullptr;
    ID3D12PipelineState* skyViewPSO = nullptr;
    // pt_emitters.hlsl: the emissive lighting's lights, built each frame (TrianglesCS, ScanCS, WriteCS, ClustersCS, GridCS),
    // and their header read back for the log
    ID3D12RootSignature* emitRS = nullptr;
    ID3D12PipelineState* emitPSO[5]{};
    Buffer emitGpu, emitReadback[FramesInFlight];
    bool emitReadbackValid[FramesInFlight]{};
    struct EmitGpuLogged
    {
        uint32_t emitters = 0, clusters = 0, left = 0, run = 0;
        std::chrono::steady_clock::time_point when{};
        bool     any = false;
    } emitGpuLogged;
    bool skyActive = false;   // this frame's: the physical sky replaces the game's (skyMode), the composite shows S_SkyView
    LARGE_INTEGER skyEpoch{};
    ID3D12PipelineState* gatherPSO = nullptr;
    // displace.hlsl (Graphics.PathTracingDisplacement): its passes in DisplacePass order
    ID3D12RootSignature* displaceRS = nullptr;
    ID3D12PipelineState* displacePSO[static_cast<size_t>(pt::bk::DisplacePass::Count)]{};
    // vg.hlsl (Graphics.PathTracingVirtualGeometry): its vertex and triangle passes
    ID3D12RootSignature* vgRS = nullptr;
    ID3D12PipelineState* vgVerticesPSO = nullptr;
    ID3D12PipelineState* vgTrianglesPSO = nullptr;
    ID3D12PipelineState* primaryPSO = nullptr;
    ID3D12PipelineState* directPSO = nullptr;
    ID3D12PipelineState* directCausticPSO = nullptr;   // own water's caustics on the direct light (pt_direct.hlsl CausticCS)
    // The emissive lighting's point on the glowing surfaces per pixel, before the direct pass (pt_direct.hlsl EmitPickCS),
    // run where the constants say the emitters light the scene (EMIT_LIGHTING and EMIT_ON: emitPickRun, WriteConstants)
    ID3D12PipelineState* directEmitPickPSO = nullptr;
    bool emitPickRun = false;
    // The direct pass for the emissive lighting alone (pt_direct.hlsl PT_EMIT_LIGHTING): its shadow rays search only the
    // relief of the surface they leave, any other met flat (pt_shared.hlsli Visible). Where it is missing, the direct
    // pass searches all of it
    ID3D12PipelineState* directEmitPSO = nullptr;
    // Their variants without the boxes' search (PT_NO_BOX_RELIEF): virtual geometry with no relief in its boxes
    ID3D12PipelineState* primaryNoBoxPSO = nullptr;
    ID3D12PipelineState* directNoBoxPSO = nullptr;
    ID3D12PipelineState* directCausticNoBoxPSO = nullptr;
    ID3D12PipelineState* indirectDiffPSO = nullptr;
    ID3D12PipelineState* indirectSpecPSO = nullptr;
    std::vector<GraphicsPipeline> compositePSOs;
    ID3D12DescriptorHeap* rtvHeap = nullptr;
    ID3D12DescriptorHeap* dsvHeap = nullptr;

    ID3D12Resource* sharedScreen[S_FogScreen + 1]{};   // pt::ipc::SharedTexture order
    ID3D12Resource* localScreen[LocalScreenCount]{};
    // pt_fog.hlsl's volumes, cells of 8 x 8 render pixels by FogSlices of depth: the summed fog (S_Fog) and the cells,
    // alternate frames writing one (S_FogHistoryA, S_FogHistoryB); then pt_sky.hlsl's view (S_SkyView), render size
    constexpr uint32_t FogScreenCount = 4, FogVolumes = 3, FogTile = 8, FogSlices = 128;   // FogTile: FOG_TILE in pt_fog.hlsl and composite.hlsl
    ID3D12Resource* fogScreen[FogScreenCount]{};
    uint32_t fogCells[3]{};   // the volumes' size
    bool fogRan = false;   // the fog pass ran last frame: its cells hold that frame
    bool fogActive = false;   // this frame's: the fog pass runs and the composite fogs the image with it
    float fogRange[2]{};      // the cells' nearest view depth, log(farthest / nearest)
    ID3D12PipelineState* fogIntegratePSO = nullptr;
    ID3D12PipelineState* fogScreenPSO = nullptr;
    // pt_water.hlsl: the ripples of the tracer's own water, on a grid of WaterCells x WaterCells cells that follows the
    // camera. Its heights (two, alternate steps writing one), the mask of what stands in the water, the surface the
    // tracing passes read (a texture in WaterSurfaceSlot, NON_PIXEL_SHADER_RESOURCE while they run)
    // A cell is a unit (some 2 cm): rings as short as a few cells are steep enough to show and to gather light (the
    // caustics grow with their curvature); the window still reaches 512 units around the camera.
    constexpr uint32_t WaterCells = 1024;           // WATER_CELLS in pt_water.hlsl
    constexpr float    WaterCellSize = 1.0f;        // units
    constexpr double   WaterStep = 1.0 / 240.0;     // seconds a step of the ripples: speed * step / cell below 0.67
    constexpr uint32_t WaterMaxSteps = 8;           // a frame's at most; a longer one drops the rest
    constexpr float    WaterParticleCell = 3.0f;    // units: the side of the cells the water's particles are hashed in
    ID3D12RootSignature* waterRS = nullptr;
    ID3D12PipelineState* waterPlanePSO = nullptr;
    ID3D12PipelineState* waterMaskPSO = nullptr;
    ID3D12PipelineState* waterSimPSO = nullptr;
    ID3D12PipelineState* waterSurfacePSO = nullptr;
    ID3D12PipelineState* waterFlowPSO = nullptr;
    ID3D12Resource* waterTextures[6]{};             // S_WaterHeightA.. S_WaterSurfacePrev
    D3D12_RESOURCE_STATES waterSurfaceState = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
    bool     waterSurfaceValid = false;   // the surface holds the ripples of a step
    bool     waterActive = false;         // this frame's: the scene has own water, the grid steps
    uint32_t waterSteps = 0;              // this frame's steps
    uint32_t waterRead = 0;               // the heights the next step reads (the last one written)
    int32_t  waterOrigin[2]{};            // the grid's first cell, as of the last step
    bool     waterOriginValid = false;
    double   waterClock = 0.0;            // seconds not yet stepped
    LARGE_INTEGER waterLast{};
    std::vector<Water::Splash> waterSplashes;   // waiting for a frame with a step
    ID3D12Resource* sceneColorCopy = nullptr;
    bool rasterLogged = false;
    uint32_t sceneCopyW = 0, sceneCopyH = 0;
    DXGI_FORMAT sceneCopyFormat = DXGI_FORMAT_UNKNOWN;
    uint32_t renderWidth = 0, renderHeight = 0;
    uint32_t displayWidth = 0, displayHeight = 0;
    Buffer constants;
    Buffer pickGpu, pickReadback[FramesInFlight];
    Buffer vgSeenReadback[FramesInFlight];     // the pick buffer's VG_SEEN words, a frame each
    uint64_t vgSeenFrame[FramesInFlight]{};
    bool vgSeenValid[FramesInFlight]{};
    bool   pickValid[FramesInFlight]{};
    Buffer lightProbeReadback[FramesInFlight];   // pt_light_level.cpp: the box Sam covers, a frame each
    pt::LightLevel::Probe lightProbe[FramesInFlight]{};
    bool   lightProbeValid[FramesInFlight]{};

    Float4x4 prevWorldToView{};
    Float4x4 prevViewToClip{};
    Float3   prevCameraPos{};
    bool     historyValid = false;
    bool     lastDenoise = true;
    uint32_t lastDebugView = 0;
    VisionMode lastVision = VisionMode::Normal;
    uint32_t jitterIndex = 0;

    LARGE_INTEGER qpcFreq{};
    LARGE_INTEGER qpcPrev{};
    bool compositeLogged = false;
    bool cameraLogged = false;

    ReconstructFrameParams pendingReconstruct{};
    Float4x4 pendingWorldToView{};
    Float4x4 pendingViewToClip{};
    Float3   pendingCameraPos{};
    bool     pendingValid = false;

    float Halton(uint32_t index, uint32_t base)
    {
        float f = 1.0f;
        float r = 0.0f;
        while (index > 0)
        {
            f /= static_cast<float>(base);
            r += f * static_cast<float>(index % base);
            index /= base;
        }
        return r;
    }

    template <size_t N>
    ID3D12RootSignature* RootSignature(const unsigned char (&code)[N], const char* name)
    {
        ID3D12RootSignature* rs = nullptr;
        if (Fail(Dev()->CreateRootSignature(0, code, N, __uuidof(ID3D12RootSignature), reinterpret_cast<void**>(&rs)), name))
            return nullptr;
        return rs;
    }

    template <size_t N>
    ID3D12PipelineState* ComputePipeline(ID3D12RootSignature* rs, const unsigned char (&code)[N], const char* name)
    {
        D3D12_COMPUTE_PIPELINE_STATE_DESC desc{};
        desc.pRootSignature = rs;
        desc.CS = { code, N };
        ID3D12PipelineState* pso = nullptr;
        const HRESULT hr = Dev()->CreateComputePipelineState(&desc, __uuidof(ID3D12PipelineState), reinterpret_cast<void**>(&pso));
        if (FAILED(hr))
        {
            MEMORYSTATUSEX ms{ sizeof(ms) };
            GlobalMemoryStatusEx(&ms);
            spdlog::error("PathTracing: {} failed ({:08X}), availVA={}MB", name, static_cast<uint32_t>(hr),
                ms.ullAvailVirtual >> 20);
            LogAddressSpace("at the failure");
            Fail(hr, name);
            return nullptr;
        }
        return pso;
    }

    DXGI_FORMAT DepthFormat(DXGI_FORMAT format)
    {
        switch (format)
        {
        case DXGI_FORMAT_R16_TYPELESS:
        case DXGI_FORMAT_D16_UNORM: return DXGI_FORMAT_D16_UNORM;
        case DXGI_FORMAT_R32_TYPELESS:
        case DXGI_FORMAT_D32_FLOAT: return DXGI_FORMAT_D32_FLOAT;
        case DXGI_FORMAT_R24G8_TYPELESS:
        case DXGI_FORMAT_D24_UNORM_S8_UINT: return DXGI_FORMAT_D24_UNORM_S8_UINT;
        case DXGI_FORMAT_R32G8X24_TYPELESS:
        case DXGI_FORMAT_D32_FLOAT_S8X24_UINT: return DXGI_FORMAT_D32_FLOAT_S8X24_UINT;
        default: return DXGI_FORMAT_UNKNOWN;
        }
    }

    ID3D12PipelineState* CompositePipeline(DXGI_FORMAT format, DXGI_FORMAT depthFormat, DXGI_SAMPLE_DESC samples, bool modulateSensor,
        CompositeDepth depthMode = CompositeDepth::Test)
    {
        for (auto& p : compositePSOs)
            if (p.format == format && p.depthFormat == depthFormat && p.samples.Count == samples.Count &&
                p.samples.Quality == samples.Quality && p.modulateSensor == modulateSensor && p.depthMode == depthMode)
                return p.pso;

        D3D12_GRAPHICS_PIPELINE_STATE_DESC desc{};
        desc.pRootSignature = compositeRS;
        desc.VS = { PtCompositeVS, sizeof(PtCompositeVS) };
        desc.PS = { PtCompositePS, sizeof(PtCompositePS) };
        auto& blend = desc.BlendState.RenderTarget[0];
        blend.BlendEnable = TRUE;
        blend.SrcBlend = modulateSensor ? D3D12_BLEND_ZERO : D3D12_BLEND_SRC_ALPHA;
        blend.DestBlend = modulateSensor ? D3D12_BLEND_SRC_COLOR : D3D12_BLEND_INV_SRC_ALPHA;
        blend.BlendOp = D3D12_BLEND_OP_ADD;
        blend.SrcBlendAlpha = D3D12_BLEND_ONE;
        blend.DestBlendAlpha = D3D12_BLEND_ZERO;
        blend.BlendOpAlpha = D3D12_BLEND_OP_ADD;
        blend.LogicOp = D3D12_LOGIC_OP_NOOP;
        blend.RenderTargetWriteMask = D3D12_COLOR_WRITE_ENABLE_RED | D3D12_COLOR_WRITE_ENABLE_GREEN | D3D12_COLOR_WRITE_ENABLE_BLUE;
        desc.SampleMask = UINT_MAX;
        desc.RasterizerState.FillMode = D3D12_FILL_MODE_SOLID;
        desc.RasterizerState.CullMode = D3D12_CULL_MODE_NONE;
        desc.RasterizerState.DepthClipEnable = TRUE;
        desc.PrimitiveTopologyType = D3D12_PRIMITIVE_TOPOLOGY_TYPE_TRIANGLE;
        desc.NumRenderTargets = 1;
        desc.RTVFormats[0] = format;
        desc.SampleDesc = samples;
        desc.DSVFormat = depthFormat;
        const bool write = depthMode == CompositeDepth::Write || depthMode == CompositeDepth::WriteSky;
        desc.DepthStencilState.DepthEnable = depthFormat != DXGI_FORMAT_UNKNOWN && depthMode != CompositeDepth::None;
        desc.DepthStencilState.DepthFunc = write ? D3D12_COMPARISON_FUNC_ALWAYS : D3D12_COMPARISON_FUNC_LESS_EQUAL;
        desc.DepthStencilState.DepthWriteMask = write ? D3D12_DEPTH_WRITE_MASK_ALL : D3D12_DEPTH_WRITE_MASK_ZERO;
        if (depthMode == CompositeDepth::WriteSky &&
            (depthFormat == DXGI_FORMAT_D24_UNORM_S8_UINT || depthFormat == DXGI_FORMAT_D32_FLOAT_S8X24_UINT))
        {
            auto& stencil = desc.DepthStencilState;
            stencil.StencilEnable = TRUE;
            stencil.StencilReadMask = 0xFF;
            stencil.StencilWriteMask = 0xFF;
            stencil.FrontFace = { D3D12_STENCIL_OP_KEEP, D3D12_STENCIL_OP_KEEP, D3D12_STENCIL_OP_ZERO, D3D12_COMPARISON_FUNC_ALWAYS };
            stencil.BackFace = stencil.FrontFace;
        }

        ID3D12PipelineState* pso = nullptr;
        const HRESULT hr = Dev()->CreateGraphicsPipelineState(&desc, __uuidof(ID3D12PipelineState), reinterpret_cast<void**>(&pso));
        if (FAILED(hr))
        {
            spdlog::error("PathTracing: composite pipeline for DXGI format {} x{} failed ({:08X})", static_cast<int>(format), samples.Count,
                static_cast<uint32_t>(hr));
            pso = nullptr;
        }
        compositePSOs.push_back({ format, depthFormat, samples, modulateSensor, depthMode, pso });
        return pso;
    }

    bool EnsureLocalScreen(uint32_t rw, uint32_t rh)
    {
        if (localScreen[0] && rw == renderWidth && rh == renderHeight)
            return true;

        if (localScreen[0] && !WaitForSubmissions())
            return false;
        for (auto& tex : localScreen)
        {
            DeferRelease(tex);
            tex = nullptr;
        }
        for (auto& tex : fogScreen)
        {
            DeferRelease(tex);
            tex = nullptr;
        }
        fogRan = false;

        D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
        for (uint32_t i = 0; i < LocalScreenCount; ++i)
        {
            D3D12_RESOURCE_DESC desc{};
            desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
            desc.Width = rw;
            desc.Height = rh;
            desc.DepthOrArraySize = 1;
            desc.MipLevels = 1;
            desc.Format = LocalScreenFormats[i];
            desc.SampleDesc.Count = 1;
            desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
            if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, nullptr,
                    __uuidof(ID3D12Resource), reinterpret_cast<void**>(&localScreen[i])), "local G-buffer target"))
                return false;

            D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
            uav.Format = LocalScreenFormats[i];
            uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
            Dev()->CreateUnorderedAccessView(localScreen[i], nullptr, &uav, CpuHandle(S_HitPos + i));
        }
        fogCells[0] = (rw + FogTile - 1) / FogTile;
        fogCells[1] = (rh + FogTile - 1) / FogTile;
        fogCells[2] = FogSlices;
        for (uint32_t i = 0; i < FogScreenCount; ++i)
        {
            const bool volume = i < FogVolumes;
            D3D12_RESOURCE_DESC desc{};
            desc.Dimension = volume ? D3D12_RESOURCE_DIMENSION_TEXTURE3D : D3D12_RESOURCE_DIMENSION_TEXTURE2D;
            desc.Width = volume ? fogCells[0] : rw;
            desc.Height = volume ? fogCells[1] : rh;
            desc.DepthOrArraySize = static_cast<UINT16>(volume ? fogCells[2] : 1);
            desc.MipLevels = 1;
            desc.Format = DXGI_FORMAT_R16G16B16A16_FLOAT;
            desc.SampleDesc.Count = 1;
            desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
            if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, nullptr,
                    __uuidof(ID3D12Resource), reinterpret_cast<void**>(&fogScreen[i])), "fog target"))
                return false;
            D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
            uav.Format = desc.Format;
            if (volume)
            {
                uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE3D;
                uav.Texture3D.WSize = fogCells[2];
            }
            else
                uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
            Dev()->CreateUnorderedAccessView(fogScreen[i], nullptr, &uav, CpuHandle(S_Fog + i));
        }
        renderWidth = rw;
        renderHeight = rh;
        return true;
    }

    bool EnsureSceneColorCopy(uint32_t w, uint32_t h, DXGI_FORMAT format)
    {
        if (sceneColorCopy && w == sceneCopyW && h == sceneCopyH && format == sceneCopyFormat)
            return true;
        if (sceneColorCopy)
        {
            DeferRelease(sceneColorCopy);
            sceneColorCopy = nullptr;
        }
        D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = w;
        desc.Height = h;
        desc.DepthOrArraySize = 1;
        desc.MipLevels = 1;
        desc.Format = format;
        desc.SampleDesc.Count = 1;
        desc.Flags = D3D12_RESOURCE_FLAG_NONE;
        if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE,
                nullptr, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&sceneColorCopy)), "scene color copy"))
            return false;

        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = format;
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = 1;
        Dev()->CreateShaderResourceView(sceneColorCopy, &srv, CpuHandle(S_SceneColorCopy));
        sceneCopyW = w;
        sceneCopyH = h;
        sceneCopyFormat = format;
        return true;
    }

    // The water's grid (pt_water.hlsl), once: its textures start as still water (committed resources are zeroed)
    bool EnsureWater()
    {
        if (waterTextures[0])
            return true;
        constexpr DXGI_FORMAT formats[6]{ DXGI_FORMAT_R32G32_FLOAT, DXGI_FORMAT_R32G32_FLOAT, DXGI_FORMAT_R8G8_UNORM,
                                          DXGI_FORMAT_R16G16B16A16_FLOAT, DXGI_FORMAT_R16G16B16A16_FLOAT,
                                          DXGI_FORMAT_R16G16_FLOAT };
        D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
        for (uint32_t i = 0; i < 6; ++i)
        {
            D3D12_RESOURCE_DESC desc{};
            desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
            desc.Width = WaterCells;
            desc.Height = WaterCells;
            desc.DepthOrArraySize = 1;
            desc.MipLevels = 1;
            desc.Format = formats[i];
            desc.SampleDesc.Count = 1;
            desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
            if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, nullptr,
                    __uuidof(ID3D12Resource), reinterpret_cast<void**>(&waterTextures[i])), "water grid"))
                return false;
            D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
            uav.Format = formats[i];
            uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
            Dev()->CreateUnorderedAccessView(waterTextures[i], nullptr, &uav, CpuHandle(S_WaterHeightA + i));
        }
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = formats[3];
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = 1;
        Dev()->CreateShaderResourceView(waterTextures[3], &srv, CpuHandle(TextureBase + WaterSurfaceSlot));
        srv.Format = formats[4];
        Dev()->CreateShaderResourceView(waterTextures[4], &srv, CpuHandle(TextureBase + WaterFlowSlot));
        srv.Format = formats[5];
        Dev()->CreateShaderResourceView(waterTextures[5], &srv, CpuHandle(TextureBase + WaterPrevSlot));
        waterSurfaceState = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
        waterSurfaceValid = false;
        spdlog::info("PathTracing: the water's ripples: a grid of {} x {} cells of {} units", WaterCells, WaterCells, WaterCellSize);
        return true;
    }

    // This frame's water: whether the grid steps and how often, where it lies, the level's values and the splashes
    void WriteWaterConstants(FrameConstants& c, const SceneBindings& scene, const Settings& settings)
    {
        LARGE_INTEGER now{};
        QueryPerformanceCounter(&now);
        const double elapsed = waterLast.QuadPart && qpcFreq.QuadPart > 0
            ? static_cast<double>(now.QuadPart - waterLast.QuadPart) / static_cast<double>(qpcFreq.QuadPart) : 0.0;
        waterLast = now;
        waterActive = Water::On() && scene.ownWater && waterRS && settings.debugView != Debug_Material && EnsureWater();
        waterSteps = 0;
        if (waterActive)
        {
            waterClock = std::min(waterClock + std::clamp(elapsed, 0.0, 0.25), WaterStep * WaterMaxSteps);
            waterSteps = static_cast<uint32_t>(waterClock / WaterStep);
            waterClock -= waterSteps * WaterStep;
        }
        else
            waterClock = 0.0;
        // The grid's window around the camera, moved at a step (the surface the tracing passes read is the last step's)
        int32_t previous[2]{ waterOrigin[0], waterOrigin[1] };
        if (waterSteps > 0)
        {
            waterOrigin[0] = static_cast<int32_t>(std::floor(c.cameraPos[0] / WaterCellSize)) - static_cast<int32_t>(WaterCells / 2);
            waterOrigin[1] = static_cast<int32_t>(std::floor(c.cameraPos[1] / WaterCellSize)) - static_cast<int32_t>(WaterCells / 2);
            if (!waterOriginValid)
            {
                previous[0] = waterOrigin[0] + static_cast<int32_t>(WaterCells) * 4;   // all of it new
                previous[1] = waterOrigin[1];
            }
            waterOriginValid = true;
        }
        const Water::Values& level = Water::Level();
        static LARGE_INTEGER epoch = now;
        const double seconds = qpcFreq.QuadPart > 0 ? static_cast<double>(now.QuadPart - epoch.QuadPart) / static_cast<double>(qpcFreq.QuadPart) : 0.0;
        const float wave[4]{ level.waveHeight, level.waveLength, level.wind * 3.14159265f / 180.0f, static_cast<float>(std::fmod(seconds, 3600.0)) };
        const float grid[4]{ WaterCellSize, static_cast<float>(WaterCells), level.rippleSpeed, level.rippleDamping };
        const float body[4]{ level.colourGiven ? level.colour.x : -1.0f, level.colour.y, level.colour.z, level.depth };
        const float sim[4]{ static_cast<float>(WaterStep), level.ripplePush, level.rippleMax, level.caustics };
        std::memcpy(c.waterWave, wave, sizeof(wave));
        std::memcpy(c.waterGrid, grid, sizeof(grid));
        std::memcpy(c.waterBody, body, sizeof(body));
        std::memcpy(c.waterSim, sim, sizeof(sim));
        // The volume under the surface (pt_primary.hlsl WaterVolume): the level's values are per 100 units, particles
        // per 1000 cubic units; one particle at most in a cell of WaterParticleCell units
        const float cell = WaterParticleCell;
        const float absorb[4]{ level.absorption.x * 0.01f, level.absorption.y * 0.01f, level.absorption.z * 0.01f,
                               level.absorptionGiven ? 1.0f : 0.0f };
        const float volume[4]{ level.turbidity * 0.01f, std::min(level.particles * cell * cell * cell * 0.001f, 1.0f),
                               level.particleSize, cell };
        std::memcpy(c.waterAbsorb, absorb, sizeof(absorb));
        std::memcpy(c.waterVolume, volume, sizeof(volume));
        // Last frame's surface, for the motion of what is seen through it (pt_primary.hlsl): the waves at the time then,
        // the ripples' slope SurfaceCS kept (there is one once it has run). z: the light the water reflects onto what stands
        // over it, times (pt_direct.hlsl ReflectedCaustic; 0, none, unless Graphics.PathTracingWaterReflection)
        const float prev[4]{ static_cast<float>(std::clamp(elapsed, 0.0, 0.25)), waterActive && waterSurfaceValid ? 1.0f : 0.0f,
                             Water::ReflectionOn() ? level.reflection : 0.0f, 0.0f };
        std::memcpy(c.waterPrev, prev, sizeof(prev));
        c.waterOrigin[0] = waterOrigin[0];
        c.waterOrigin[1] = waterOrigin[1];
        c.waterOrigin[2] = previous[0];
        c.waterOrigin[3] = previous[1];
        // The game's splashes since the last step (a frame without one keeps them for the next)
        auto fresh = Water::TakeSplashes();
        if (waterActive)
            waterSplashes.insert(waterSplashes.end(), fresh.begin(), fresh.end());
        uint32_t splashes = 0;
        if (waterSteps > 0)
        {
            for (const auto& splash : waterSplashes)
            {
                if (splashes == std::size(c.waterSplash))
                    break;
                const float row[4]{ splash.position.x, splash.position.y, splash.position.z, splash.strength * level.splash };
                std::memcpy(c.waterSplash[splashes++], row, sizeof(row));
            }
            waterSplashes.clear();
        }
        if (!waterActive)
            waterSplashes.clear();
        // WATER_OWN, WATER_CAUSTICS, WATER_RIPPLES (pt_water.hlsli)
        const bool ripples = waterActive && (waterSurfaceValid || waterSteps > 0);
        c.waterInfo[0] = (Water::On() ? 1u : 0u) | (Water::CausticsOn() ? 2u : 0u) | (ripples ? 4u : 0u);
        c.waterInfo[1] = WaterSurfaceSlot;
        c.waterInfo[2] = splashes;
        c.waterInfo[3] = waterSteps;
        static int logged = -1;
        if (std::exchange(logged, waterActive ? 1 : 0) != (waterActive ? 1 : 0))
            spdlog::info("PathTracing: own water {} (setting {}, in the scene {})", waterActive ? "on" : "off", Water::On(), scene.ownWater);
    }

    bool EnsureTargets(uint32_t dw, uint32_t dh, const Settings& settings)
    {
        uint32_t rw = dw, rh = dh;
        if (!ReconstructEnsure(dw, dh, settings, rw, rh, sharedScreen))
            return false;
        const bool resized = (rw != renderWidth || rh != renderHeight || dw != displayWidth || dh != displayHeight);
        if (!EnsureLocalScreen(rw, rh))
            return false;
        displayWidth = dw;
        displayHeight = dh;
        if (resized)
        {
            historyValid = false;
            jitterIndex = 0;
        }
        return true;
    }

    Float4x4 Inverse(const Float4x4& matrix)
    {
        float m[16];
        memcpy(m, matrix.m, sizeof(m));
        float inv[16];
        inv[0]  =  m[5] * m[10] * m[15] - m[5] * m[11] * m[14] - m[9] * m[6] * m[15] + m[9] * m[7] * m[14] + m[13] * m[6] * m[11] - m[13] * m[7] * m[10];
        inv[4]  = -m[4] * m[10] * m[15] + m[4] * m[11] * m[14] + m[8] * m[6] * m[15] - m[8] * m[7] * m[14] - m[12] * m[6] * m[11] + m[12] * m[7] * m[10];
        inv[8]  =  m[4] * m[9]  * m[15] - m[4] * m[11] * m[13] - m[8] * m[5] * m[15] + m[8] * m[7] * m[13] + m[12] * m[5] * m[11] - m[12] * m[7] * m[9];
        inv[12] = -m[4] * m[9]  * m[14] + m[4] * m[10] * m[13] + m[8] * m[5] * m[14] - m[8] * m[6] * m[13] - m[12] * m[5] * m[10] + m[12] * m[6] * m[9];
        inv[1]  = -m[1] * m[10] * m[15] + m[1] * m[11] * m[14] + m[9] * m[2] * m[15] - m[9] * m[3] * m[14] - m[13] * m[2] * m[11] + m[13] * m[3] * m[10];
        inv[5]  =  m[0] * m[10] * m[15] - m[0] * m[11] * m[14] - m[8] * m[2] * m[15] + m[8] * m[3] * m[14] + m[12] * m[2] * m[11] - m[12] * m[3] * m[10];
        inv[9]  = -m[0] * m[9]  * m[15] + m[0] * m[11] * m[13] + m[8] * m[1] * m[15] - m[8] * m[3] * m[13] - m[12] * m[1] * m[11] + m[12] * m[3] * m[9];
        inv[13] =  m[0] * m[9]  * m[14] - m[0] * m[10] * m[13] - m[8] * m[1] * m[14] + m[8] * m[2] * m[13] + m[12] * m[1] * m[10] - m[12] * m[2] * m[9];
        inv[2]  =  m[1] * m[6]  * m[15] - m[1] * m[7]  * m[14] - m[5] * m[2] * m[15] + m[5] * m[3] * m[14] + m[13] * m[2] * m[7]  - m[13] * m[3] * m[6];
        inv[6]  = -m[0] * m[6]  * m[15] + m[0] * m[7]  * m[14] + m[4] * m[2] * m[15] - m[4] * m[3] * m[14] - m[12] * m[2] * m[7]  + m[12] * m[3] * m[6];
        inv[10] =  m[0] * m[5]  * m[15] - m[0] * m[7]  * m[13] - m[4] * m[1] * m[15] + m[4] * m[3] * m[13] + m[12] * m[1] * m[7]  - m[12] * m[3] * m[5];
        inv[14] = -m[0] * m[5]  * m[14] + m[0] * m[6]  * m[13] + m[4] * m[1] * m[14] - m[4] * m[2] * m[13] - m[12] * m[1] * m[6]  + m[12] * m[2] * m[5];
        inv[3]  = -m[1] * m[6]  * m[11] + m[1] * m[7]  * m[10] + m[5] * m[2] * m[11] - m[5] * m[3] * m[10] - m[9]  * m[2] * m[7]  + m[9]  * m[3] * m[6];
        inv[7]  =  m[0] * m[6]  * m[11] - m[0] * m[7]  * m[10] - m[4] * m[2] * m[11] + m[4] * m[3] * m[10] + m[8]  * m[2] * m[7]  - m[8]  * m[3] * m[6];
        inv[11] = -m[0] * m[5]  * m[11] + m[0] * m[7]  * m[9]  + m[4] * m[1] * m[11] - m[4] * m[3] * m[9]  - m[8]  * m[1] * m[7]  + m[8]  * m[3] * m[5];
        inv[15] =  m[0] * m[5]  * m[10] - m[0] * m[6]  * m[9]  - m[4] * m[1] * m[10] + m[4] * m[2] * m[9]  + m[8]  * m[1] * m[6]  - m[8]  * m[2] * m[5];

        Float4x4 r{};
        const float det = m[0] * inv[0] + m[1] * inv[4] + m[2] * inv[8] + m[3] * inv[12];
        if (std::fabs(det) < 1e-20f)
        {
            for (int i = 0; i < 4; i++)
                r.m[i][i] = 1.0f;
            return r;
        }
        for (int i = 0; i < 16; i++)
            r.m[i / 4][i % 4] = inv[i] / det;
        return r;
    }

    Float3 Normalize3(Float3 v, Float3 fallback)
    {
        const float len = std::sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
        return len > 1e-6f ? Float3{ v.x / len, v.y / len, v.z / len } : fallback;
    }

    void TransitionShared(List* list, uint32_t begin, uint32_t end, D3D12_RESOURCE_STATES before, D3D12_RESOURCE_STATES after)
    {
        if (before == after)
            return;
        D3D12_RESOURCE_BARRIER barriers[std::size(sharedScreen)]{};
        uint32_t count = 0;
        for (uint32_t i = begin; i < end; ++i)
        {
            if (!sharedScreen[i])
                continue;
            auto& b = barriers[count++];
            b.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
            b.Transition.pResource = sharedScreen[i];
            b.Transition.Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES;
            b.Transition.StateBefore = before;
            b.Transition.StateAfter = after;
        }
        if (count > 0)
            list->ResourceBarrier(count, barriers);
    }

    // Bits above the light grid side in FrameConstants.lightGridSide (matches pt_shared.hlsli)
    constexpr uint32_t FlagRasterAlbedo     = 1u << 17;
    constexpr uint32_t FlagRasterReflection = 1u << 18;
    constexpr uint32_t FlagGameTranslucency = 1u << 19;
    constexpr uint32_t FlagRasterSurface    = 1u << 20;
    constexpr uint32_t FlagRasterAmbient    = 1u << 21;
    constexpr uint32_t FlagParity           = 1u << 22;
    constexpr uint32_t FlagRasterReceiver   = 1u << 23;
    constexpr uint32_t FlagNoAmbient        = 1u << 24;
    constexpr uint32_t FlagRelief           = 1u << 25;
    constexpr uint32_t FlagReliefSeamFade   = 1u << 26;
    constexpr uint32_t FlagReliefCarve      = 1u << 27;
    constexpr uint32_t FlagGlassShadows     = 1u << 28;
    constexpr uint32_t FlagVirtualGeometry  = 1u << 29;
    // PathTracingVirtualGeometryProbe bits 1 and 8 (relief.hlsli): no ReliefPassed ray, no seen-section marks
    // Virtual geometry with no relief traced in its boxes: the camera pass skips ReliefCrossing (relief.hlsli)
    constexpr uint32_t FlagNoBoxRelief      = 1u << 16;
    constexpr uint32_t FlagVgProbeNoPassed  = 1u << 30;
    constexpr uint32_t FlagVgProbeNoSeen    = 1u << 31;

    // Test setting: direct light only (no bounces), for comparing the traced image with the
    // native one pixel by pixel
    Config::Value bPtParity("Graphics", "PathTracingParity", 0);

    // transferMode bits of composite.hlsl above the transfer function
    constexpr uint32_t TransferEffects = 0x200u;
    constexpr uint32_t TransferUnlit   = 0x400u;
    constexpr uint32_t TransferGlassOverSky = 0x800u;
    // With TransferGlassOverSky: the physical sky (S_SkyView) in place of the game's
    constexpr uint32_t TransferPhysicalSky = 0x1000u;
    // The pass before the composite where the trace went past a relief's flat surface: the traced depth into the game's
    // (CompositeDepth::Write); with TransferReliefSky its draw for where the trace sees the sky (CompositeDepth::WriteSky)
    constexpr uint32_t TransferReliefDepth = 0x2000u;
    constexpr uint32_t TransferReliefSky   = 0x4000u;

    void WriteNullRasterViews()
    {
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        srv.Format = DXGI_FORMAT_R16G16B16A16_FLOAT;
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = 1;
        for (uint32_t slot : { S_RasterAlbedo, S_RasterReflection, S_RasterEffects, S_RasterUnlit, S_RasterNormal, S_RasterSpecular, S_RasterAmbient, S_RasterReceiver, S_RasterVertexNormal, S_RasterOmniFalloff, S_RasterGameSpecular, S_RasterRainNormal, S_RasterReflectionNormal })
            Dev()->CreateShaderResourceView(nullptr, &srv, CpuHandle(slot));
    }

    // Rewritten every frame: the D3D9 target behind it can be recreated at any time
    bool BindRasterView(ID3D12Resource* layer, uint32_t slot)
    {
        if (!layer)
            return false;
        const D3D12_RESOURCE_DESC desc = layer->GetDesc();
        D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
        switch (desc.Format)
        {
        case DXGI_FORMAT_R16G16B16A16_TYPELESS: srv.Format = DXGI_FORMAT_R16G16B16A16_FLOAT; break;
        case DXGI_FORMAT_B8G8R8A8_TYPELESS:     srv.Format = DXGI_FORMAT_B8G8R8A8_UNORM; break;
        case DXGI_FORMAT_R8G8B8A8_TYPELESS:     srv.Format = DXGI_FORMAT_R8G8B8A8_UNORM; break;
        case DXGI_FORMAT_R10G10B10A2_TYPELESS:  srv.Format = DXGI_FORMAT_R10G10B10A2_UNORM; break;
        default:                                srv.Format = desc.Format; break;
        }
        srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        srv.Texture2D.MipLevels = 1;
        Dev()->CreateShaderResourceView(layer, &srv, CpuHandle(slot));
        if (!rasterLogged)
            spdlog::info("PathTracing: raster layers bound, {}x{} DXGI format {}", desc.Width, desc.Height, static_cast<int>(srv.Format));
        rasterLogged = true;
        return true;
    }

    D3D12_GPU_VIRTUAL_ADDRESS WriteConstants(const Frame& frame, const SceneBindings& scene, const Settings& settings,
        const Float4x4& viewToWorld, const float (&jitter)[2], uint32_t rasterFlags)
    {
        const Camera& camera = frame.camera;
        FrameConstants c{};
        c.viewToWorld = viewToWorld;
        c.worldToView = camera.worldToView;
        c.viewToClip = camera.viewToClip;
        c.prevWorldToView = historyValid ? prevWorldToView : camera.worldToView;
        c.prevViewToClip = historyValid ? prevViewToClip : camera.viewToClip;
        c.proj[0] = camera.viewToClip.m[0][0];
        c.proj[1] = camera.viewToClip.m[1][1];
        c.proj[2] = camera.viewToClip.m[2][0];
        c.proj[3] = camera.viewToClip.m[2][1];
        if (c.proj[0] == 0.0f || c.proj[1] == 0.0f)
            c.proj[0] = c.proj[1] = 1.0f;

        c.cameraPos[0] = viewToWorld.m[3][0];
        c.cameraPos[1] = viewToWorld.m[3][1];
        c.cameraPos[2] = viewToWorld.m[3][2];
        if (!cameraLogged && camera.valid)
        {
            const auto& v = camera.viewToClip.m;
            spdlog::info("PathTracing: camera origin {:.0f},{:.0f},{:.0f}; proj diag {:.3f} {:.3f} {:.4f} {:.3f}",
                c.cameraPos[0], c.cameraPos[1], c.cameraPos[2], v[0][0], v[1][1], v[2][2], v[3][2]);
            cameraLogged = true;
        }

        c.frameIndex = static_cast<uint32_t>(frame.index);
        c.renderSize[0] = renderWidth;
        c.renderSize[1] = renderHeight;
        c.displaySize[0] = displayWidth;
        c.displaySize[1] = displayHeight;
        c.jitter[0] = jitter[0];
        c.jitter[1] = jitter[1];
        c.lightCount = scene.lightCount;
        c.bounces = settings.bounces;
        c.samples = settings.samples;
        c.debugView = settings.debugView;
        c.historyValid = historyValid ? 1u : 0u;
        c.pixelSpread = 2.0f / (std::fabs(c.proj[1]) * static_cast<float>(renderHeight));

        // The emissive lighting has none of the game's ambient (EMIT_LIGHTING)
        const Float3 amb = scene.emitLighting ? Float3{}
            : (frame.env.ambient.x > 0 || frame.env.ambient.y > 0 || frame.env.ambient.z > 0) ? frame.env.ambient : frame.ambient;
        c.ambient[0] = amb.x;
        c.ambient[1] = amb.y;
        c.ambient[2] = amb.z;
        c.exposure = settings.exposure;
        // An interior zone's sky is its ambient (pt_lights.cpp), so it goes with the ambient
        const bool noSky = (rasterFlags & FlagNoAmbient) != 0 && frame.env.interiorZone;
        const Float3 zenith = noSky ? Float3{} : frame.env.skyZenith;
        const Float3 horizon = noSky ? Float3{} : frame.env.skyHorizon;
        c.skyZenith[0] = zenith.x;
        c.skyZenith[1] = zenith.y;
        c.skyZenith[2] = zenith.z;
        c.interiorZone = frame.env.interiorZone ? 1u : 0u;
        c.skyHorizon[0] = horizon.x;
        c.skyHorizon[1] = horizon.y;
        c.skyHorizon[2] = horizon.z;
        c.fogDensity = frame.env.fogDensity;
        c.fogColor[0] = frame.env.fogColor.x;
        c.fogColor[1] = frame.env.fogColor.y;
        c.fogColor[2] = frame.env.fogColor.z;
        c.fogStart = frame.env.fogStart;
        c.lightGridOrigin = scene.lightGridOrigin;
        c.fogEnd = frame.env.fogEnd;
        c.lightGridScale = scene.lightGridScale;
        c.lightGridSide = 12u | rasterFlags |
            (Capture::GameDrawsTranslucency() ? FlagGameTranslucency : 0u) | (DisplacementEnabled() ? FlagRelief : 0u) |
            (ReliefSeamFade() ? FlagReliefSeamFade : 0u) | (ReliefCarve() ? FlagReliefCarve : 0u) |
            (GlassShadows() ? FlagGlassShadows : 0u) | (VirtualGeometryEnabled() ? FlagVirtualGeometry : 0u) |
            (VirtualGeometryEnabled() && VirtualGeometrySkipCrossing() && !scene.boxRelief ? FlagNoBoxRelief : 0u) |
            ((VirtualGeometryProbe() & 1u) ? FlagVgProbeNoPassed : 0u) | ((VirtualGeometryProbe() & 8u) ? FlagVgProbeNoSeen : 0u);
        if (camera.sky.valid)
        {
            c.skyValid = 1;
            c.skyOrigin[0] = camera.sky.origin.x;
            c.skyOrigin[1] = camera.sky.origin.y;
            c.skyOrigin[2] = camera.sky.origin.z;
            if (camera.sky.fog)
            {
                std::memcpy(c.skyFogShape, camera.sky.fogShape, sizeof(c.skyFogShape));
                std::memcpy(c.skyFogColour, camera.sky.fogColour, sizeof(camera.sky.fogColour));
                c.skyFogColour[3] = 1.0f;
            }
            for (int i = 0; i < 3; ++i)
            {
                c.skyDirX[i] = camera.sky.fromMain.m[i][0];
                c.skyDirY[i] = camera.sky.fromMain.m[i][1];
                c.skyDirZ[i] = camera.sky.fromMain.m[i][2];
            }
        }

        std::memcpy(c.roomTextures, scene.roomTextures, sizeof(c.roomTextures));

        // The physical sky, where there is a sky zone to measure (pt_sky.hlsl StatsCS) and the final image shows it
        // With traced glass: the pass that lays it over the game's sky runs only then (CompositeGlassOverSky)
        skyActive = settings.sky && camera.sky.valid && fogScreen[3] && !Capture::GameDrawsTranslucency() &&
            (settings.debugView == Debug_Final || settings.debugView == Debug_Split);
        c.skyMode = skyActive ? (scene.skyGlow ? 3u : 1u) : 0u;
        {
            static int loggedSky = -1;
            if (loggedSky != static_cast<int>(skyActive))
                spdlog::info("PathTracing: physical sky {} (setting {}, sky zone {}, view {}, debug view {}, game translucency {})",
                    skyActive ? "on" : "off", settings.sky, camera.sky.valid, fogScreen[3] != nullptr, settings.debugView,
                    Capture::GameDrawsTranslucency());
            loggedSky = static_cast<int>(skyActive);
        }
        {
            LARGE_INTEGER now{};
            QueryPerformanceCounter(&now);
            const double seconds = qpcFreq.QuadPart > 0 ? static_cast<double>(now.QuadPart - skyEpoch.QuadPart) / static_cast<double>(qpcFreq.QuadPart) : 0.0;
            c.skyTime = static_cast<float>(std::fmod(seconds, 20000.0));
        }
        LevelSettings::Poll();
        c.skyLight = LevelSettings::SkyLight();

        // The volumetric fog: the level's values, the game's fog as its world shaders drew it this frame where they give none
        const VolumeFog::Values fog = VolumeFog::Resolve(Raster::CurrentFog(), frame.env,
            { c.cameraPos[0], c.cameraPos[1], c.cameraPos[2] });
        fogActive = fog.on && fogScreen[0];
        static const bool fogDiag = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG", b, sizeof(b)) > 0 && b[0] == '1'; }();
        if (fogDiag)
        {   // TEMP diagnostic: FOGDIAG, the fog's values per frame
            const auto& gf = Raster::CurrentFog();
            spdlog::info("FOGDIAG on={} density={:.7f} light={:.4f},{:.4f},{:.4f} game valid={} colour={:.3f},{:.3f},{:.3f} scale={:.5f} bias={:.4f} env={:.3f}/{:.0f}-{:.0f}",
                fog.on, fog.density, fog.light.x, fog.light.y, fog.light.z, gf.valid, gf.colour[0], gf.colour[1], gf.colour[2], gf.scale, gf.bias,
                frame.env.fogDensity, frame.env.fogStart, frame.env.fogEnd);
        }
        if (fogActive)
        {
            const float logRange = std::log(std::max(fog.farDepth / fog.nearDepth, 1.01f));
            const float shape[4]{ fog.density, fog.heightFalloff, fog.baseHeight, fog.anisotropy };
            const float light[4]{ fog.light.x, fog.light.y, fog.light.z, fog.lightScale };
            const float range[4]{ fog.nearDepth, fog.farDepth, logRange, fog.lightMax };
            std::memcpy(c.volumeShape, shape, sizeof(shape));
            std::memcpy(c.volumeLight, light, sizeof(light));
            std::memcpy(c.volumeRange, range, sizeof(range));
            const float noise[4]{ fog.noiseAmount, 1.0f / std::max(fog.noiseSize, 10.0f), fog.noiseSpeed, fog.lightFalloff };
            std::memcpy(c.volumeNoise, noise, sizeof(noise));
            // Last frame's cells are kept where the view went on, at the same depths
            const bool keep = fogRan && historyValid && fogRange[0] == fog.nearDepth && fogRange[1] == logRange;
            c.volumeSize[0] = fogCells[0];
            c.volumeSize[1] = fogCells[1];
            c.volumeSize[2] = fogCells[2];
            c.volumeSize[3] = keep ? 1u : 0u;
            fogRange[0] = fog.nearDepth;
            fogRange[1] = logRange;
        }
        {
            static int logged = -1;
            if (std::exchange(logged, fogActive ? 1 : 0) != (fogActive ? 1 : 0))
                spdlog::info("PathTracing: volumetric fog {} (map {}, density {:.6f}/unit, light {:.4f} {:.4f} {:.4f}, lights x{}, depth {}..{}, camera height {:.0f})",
                    fogActive ? "on" : "off", LevelSettings::Map(), fog.density, fog.light.x, fog.light.y, fog.light.z,
                    fog.lightScale, fog.nearDepth, fog.farDepth, c.cameraPos[2]);
        }

        WriteWaterConstants(c, scene, settings);

        // The emitters' grid around the camera, on whole cells: a cell keeps its place while the camera moves within one
        for (int i = 0; i < 3; ++i)
            c.emitGrid[i] = (std::floor(c.cameraPos[i] / EmitCellSize) - 0.5f * EmitGridSide) * EmitCellSize;
        c.emitGrid[3] = EmitCellSize;
        c.emitInfo[0] = scene.emitMeshes;
        c.emitInfo[1] = scene.emitTriangles;
        c.emitInfo[2] = 0;
        // EMIT_ON with the pass that picks from them: the direct pass reads its picks then
        const bool emitOn = scene.emitTriangles > 0 && emitGpu.resource && directEmitPickPSO;
        c.emitInfo[3] = (emitOn ? 1u : 0u) |                 // EMIT_ON
                        (scene.emitLighting ? 2u : 0u);      // EMIT_LIGHTING
        emitPickRun = emitOn && scene.emitLighting;
        c.emitLight[0] = scene.emitTriangles > 0 ? LevelSettings::EmissiveScale() : 0.0f;

        const uint64_t offset = Slot() * ConstantsStride;
        memcpy(constants.mapped + offset, &c, sizeof(c));
        return constants.Va() + offset;
    }
}

bool pt::bk::RenderInit()
{
    QueryPerformanceFrequency(&qpcFreq);
    QueryPerformanceCounter(&qpcPrev);
    skyEpoch = qpcPrev;

    gatherRS = RootSignature(PtGatherCS, "gather root signature");
    ptRS = RootSignature(PtPrimaryCS, "path trace root signature");
    compositeRS = RootSignature(PtCompositeVS, "composite root signature");
    fogRS = RootSignature(PtFogInjectCS, "fog root signature");
    displaceRS = RootSignature(PtDisplaceClearCS, "displace root signature");
    waterRS = RootSignature(PtWaterPlaneCS, "water root signature");
    if (!gatherRS || !ptRS || !compositeRS || !fogRS || !displaceRS || !waterRS)
        return false;
    waterPlanePSO = ComputePipeline(waterRS, PtWaterPlaneCS, "water plane pipeline");
    waterMaskPSO = ComputePipeline(waterRS, PtWaterMaskCS, "water mask pipeline");
    waterSimPSO = ComputePipeline(waterRS, PtWaterSimCS, "water ripples pipeline");
    waterSurfacePSO = ComputePipeline(waterRS, PtWaterSurfaceCS, "water surface pipeline");
    waterFlowPSO = ComputePipeline(waterRS, PtWaterFlowCS, "water flow pipeline");
    if (!waterPlanePSO || !waterMaskPSO || !waterSimPSO || !waterSurfacePSO || !waterFlowPSO)
        return false;
    displacePSO[0] = ComputePipeline(displaceRS, PtDisplaceClearCS, "displace clear pipeline");
    displacePSO[1] = ComputePipeline(displaceRS, PtDisplaceInsertCS, "displace edge insert pipeline");
    displacePSO[2] = ComputePipeline(displaceRS, PtDisplaceClassifyCS, "displace edge classify pipeline");
    displacePSO[3] = ComputePipeline(displaceRS, PtDisplaceCornersCS, "displace corners pipeline");
    displacePSO[4] = ComputePipeline(displaceRS, PtDisplaceScaleCS, "displace scale pipeline");
    displacePSO[5] = ComputePipeline(displaceRS, PtDisplaceBoundsCS, "displace bounds pipeline");
    displacePSO[6] = ComputePipeline(displaceRS, PtDisplaceLinkCS, "displace link pipeline");
    displacePSO[7] = ComputePipeline(displaceRS, PtDisplaceLinkClearCS, "displace link clear pipeline");
    for (auto* pso : displacePSO)
        if (!pso)
            return false;
    vgRS = RootSignature(PtVgVerticesCS, "virtual geometry root signature");
    vgVerticesPSO = vgRS ? ComputePipeline(vgRS, PtVgVerticesCS, "virtual geometry vertices pipeline") : nullptr;
    vgTrianglesPSO = vgRS ? ComputePipeline(vgRS, PtVgTrianglesCS, "virtual geometry triangles pipeline") : nullptr;
    if (!vgVerticesPSO || !vgTrianglesPSO)
        return false;

    gatherPSO = ComputePipeline(gatherRS, PtGatherCS, "gather pipeline");
    primaryPSO = ComputePipeline(ptRS, PtPrimaryCS, "primary ray pipeline");
    directPSO = ComputePipeline(ptRS, PtDirectCS, "direct lighting pipeline");
    directCausticPSO = ComputePipeline(ptRS, PtDirectCausticCS, "water caustics pipeline");
    directEmitPickPSO = ComputePipeline(ptRS, PtDirectEmitPickCS, "emissive lighting pick pipeline");
    directEmitPSO = ComputePipeline(ptRS, PtDirectEmitCS, "emissive lighting direct pipeline");
    primaryNoBoxPSO = ComputePipeline(ptRS, PtPrimaryNoBoxCS, "primary ray pipeline without box relief");
    directNoBoxPSO = ComputePipeline(ptRS, PtDirectNoBoxCS, "direct lighting pipeline without box relief");
    directCausticNoBoxPSO = ComputePipeline(ptRS, PtDirectCausticNoBoxCS, "water caustics pipeline without box relief");
    indirectDiffPSO = ComputePipeline(ptRS, PtIndirectDiffuseCS, "indirect diffuse GI pipeline");
    indirectSpecPSO = ComputePipeline(ptRS, PtIndirectSpecularCS, "indirect specular reflection pipeline");
    fogPSO = ComputePipeline(fogRS, PtFogInjectCS, "fog inject pipeline");
    fogIntegratePSO = ComputePipeline(fogRS, PtFogIntegrateCS, "fog integrate pipeline");
    fogScreenPSO = ComputePipeline(fogRS, PtFogScreenCS, "fog screen pipeline");
    skyGameMapPSO = ComputePipeline(fogRS, PtSkyGameMapCS, "game sky map pipeline");
    skyStatsPSO = ComputePipeline(fogRS, PtSkyStatsCS, "sky stats pipeline");
    skyMapPSO = ComputePipeline(fogRS, PtSkyMapCS, "sky map pipeline");
    skyViewPSO = ComputePipeline(fogRS, PtSkyViewCS, "sky view pipeline");
    if (!gatherPSO || !primaryPSO || !directPSO || !directCausticPSO || !indirectDiffPSO || !indirectSpecPSO || !fogPSO || !fogIntegratePSO || !fogScreenPSO || !skyGameMapPSO || !skyStatsPSO || !skyMapPSO ||
        !skyViewPSO)
        return false;
    emitRS = RootSignature(PtEmitTrianglesCS, "emitters root signature");
    if (!emitRS)
        return false;
    emitPSO[0] = ComputePipeline(emitRS, PtEmitTrianglesCS, "emitter triangles pipeline");
    emitPSO[1] = ComputePipeline(emitRS, PtEmitScanCS, "emitter scan pipeline");
    emitPSO[2] = ComputePipeline(emitRS, PtEmitWriteCS, "emitter write pipeline");
    emitPSO[3] = ComputePipeline(emitRS, PtEmitClustersCS, "emitter clusters pipeline");
    emitPSO[4] = ComputePipeline(emitRS, PtEmitGridCS, "emitter grid pipeline");
    for (auto* pso : emitPSO)
        if (!pso)
            return false;

    D3D12_DESCRIPTOR_HEAP_DESC rtv{};
    rtv.Type = D3D12_DESCRIPTOR_HEAP_TYPE_RTV;
    rtv.NumDescriptors = 1;
    if (Fail(Dev()->CreateDescriptorHeap(&rtv, __uuidof(ID3D12DescriptorHeap), reinterpret_cast<void**>(&rtvHeap)), "RTV heap"))
        return false;
    D3D12_DESCRIPTOR_HEAP_DESC dsv = rtv;
    dsv.Type = D3D12_DESCRIPTOR_HEAP_TYPE_DSV;
    if (Fail(Dev()->CreateDescriptorHeap(&dsv, __uuidof(ID3D12DescriptorHeap), reinterpret_cast<void**>(&dsvHeap)), "DSV heap"))
        return false;

    if (!CreateBuffer(constants, ConstantsStride * FramesInFlight, D3D12_HEAP_TYPE_UPLOAD, D3D12_RESOURCE_FLAG_NONE, "constants"))
        return false;
    WriteNullRasterViews();
    // The picker's result (16 bytes), then the physical sky's measure of the game's sky, its map and the game's sky's
    // (pt_sky.hlsli SKY_STATS, SKY_MAP: 128 x 64 float4, SKY_GAME: 32 x 16 float4)
    // (pt_sky.hlsli SKY_STATS, SKY_MAP: 128 x 64 float4, SKY_GAME: 32 x 16 float4), then the sections the camera saw
    // (VgSeenOffset)
    if (!CreateBuffer(pickGpu, VgSeenOffset + VgSeenWords * 4, D3D12_HEAP_TYPE_DEFAULT,
            D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, "material pick UAV", D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
        return false;
    for (uint32_t i = 0; i < FramesInFlight; ++i)
    {
        if (!CreateBuffer(pickReadback[i], 64, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_FLAG_NONE, "material pick readback"))
            return false;
        pickValid[i] = false;
        vgSeenValid[i] = false;
        if (VirtualGeometryEnabled() && !CreateBuffer(vgSeenReadback[i], VgSeenWords * 4, D3D12_HEAP_TYPE_READBACK,
                D3D12_RESOURCE_FLAG_NONE, "virtual geometry seen readback"))
            return false;
        lightProbeValid[i] = false;
        emitReadbackValid[i] = false;
        if (!CreateBuffer(emitReadback[i], 64, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_FLAG_NONE, "emitters readback"))
            return false;
        if (pt::LightLevel::Enabled() && !CreateBuffer(lightProbeReadback[i], pt::LightLevel::ReadbackSize, D3D12_HEAP_TYPE_READBACK,
                D3D12_RESOURCE_FLAG_NONE, "light level readback"))
            return false;
    }

    // Launch the 64-bit reconstructor helper now so FSR/DLSS libraries are warm before the first frame
    if (!ReconstructInit())
        return false;

    return true;
}

bool pt::bk::RenderTrace(List* list, const Frame& frame, const SceneBindings& scene, const Settings& settings, const Rect& rect,
    bool historyReset, const RasterSurface& raster)
{
    if (!EnsureTargets(rect.width, rect.height, settings))
        return false;

    const Float4x4 viewToWorld = Inverse(frame.camera.worldToView);
    const Float3 camPos{ viewToWorld.m[3][0], viewToWorld.m[3][1], viewToWorld.m[3][2] };

    const bool reset = historyReset || settings.denoise != lastDenoise || settings.debugView != lastDebugView ||
        frame.camera.vision != lastVision || !frame.camera.valid || !historyValid;
    if (reset)
    {
        historyValid = false;
        jitterIndex = 0;
    }
    lastDenoise = settings.denoise;
    lastDebugView = settings.debugView;
    lastVision = frame.camera.vision;

    // Halton(2, 3) subpixel jitter phase count per AMD FSR recommendation: ceil(8 * scale^2)
    float jx = 0.0f, jy = 0.0f;
    const bool applyJitter = (settings.debugView == Debug_Final || settings.debugView == Debug_Split);
    if (applyJitter)
    {
        const float scale = static_cast<float>(displayWidth) / std::max(1.0f, static_cast<float>(renderWidth));
        const uint32_t phaseCount = std::max(16u, static_cast<uint32_t>(std::ceil(8.0f * scale * scale)));
        const uint32_t idx = (jitterIndex++ % phaseCount) + 1u;
        jx = Halton(idx, 2) - 0.5f;
        jy = Halton(idx, 3) - 0.5f;
    }

    uint32_t rasterFlags = 0;
    if (BindRasterView(raster.albedo, S_RasterAlbedo))
    {
        rasterFlags |= FlagRasterAlbedo | (BindRasterView(raster.reflection, S_RasterReflection) ? FlagRasterReflection : 0u);
        if (BindRasterView(raster.normal, S_RasterNormal) && BindRasterView(raster.specular, S_RasterSpecular) &&
            BindRasterView(raster.vertexNormal, S_RasterVertexNormal) && BindRasterView(raster.rainNormal, S_RasterRainNormal) &&
            BindRasterView(raster.reflectionNormal, S_RasterReflectionNormal))
            rasterFlags |= FlagRasterSurface;
        if (BindRasterView(raster.ambient, S_RasterAmbient) && BindRasterView(raster.gameSpecular, S_RasterGameSpecular))
            rasterFlags |= FlagRasterAmbient;
        // The game's per-object light lists, only when asked for (PathTracingGameLightLists): the tracer decides which
        // lights reach a surface. None in the emissive lighting: it has no placed lights.
        if (!scene.emitLighting && GameLightLists() && BindRasterView(raster.receiver, S_RasterReceiver) &&
            BindRasterView(raster.omniFalloff, S_RasterOmniFalloff))
            rasterFlags |= FlagRasterReceiver;
    }
    if (bPtParity != 0)
        rasterFlags |= FlagParity;
    // Night vision amplifies what little light there is; without the ambient it has nothing to amplify. The emissive
    // lighting leaves the game's ambient out in every view: the bounces are its light.
    if (scene.emitLighting || (MaterialOverrides::AmbientOff() && frame.camera.vision != VisionMode::Night))
        rasterFlags |= FlagNoAmbient;
    const D3D12_GPU_VIRTUAL_ADDRESS cb = WriteConstants(frame, scene, settings, viewToWorld, { jx, jy }, rasterFlags);

    // Transition shared G-buffer & noisy signal textures (0..11) from COMMON -> UNORDERED_ACCESS
    TransitionShared(list, 0, S_OutputHdr, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    TransitionShared(list, S_FogScreen, S_FogScreen + 1, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

    const uint32_t gx = (renderWidth + 7) / 8;
    const uint32_t gy = (renderHeight + 7) / 8;

    // Read back previous completed slot's center-pixel pick result (zero GPU stall) when F8 picker is active
    const uint32_t curSlot = Slot();
    if (MaterialOverrides::PickerActive() && pickValid[curSlot] && pickReadback[curSlot].resource)
    {
        void* mapped = nullptr;
        D3D12_RANGE range{ 0, 32 };
        if (SUCCEEDED(pickReadback[curSlot].resource->Map(0, &range, &mapped)) && mapped)
        {
            uint32_t words[8]{};
            std::memcpy(words, mapped, sizeof(words));
            D3D12_RANGE empty{ 0, 0 };
            pickReadback[curSlot].resource->Unmap(0, &empty);
            PickedSurface surf{};
            if (words[0] != 0xFFFFFFFFu && SceneDescribeInstance(words[0], surf))
            {
                std::memcpy(&surf.liveRoughness, &words[1], sizeof(float));
                std::memcpy(&surf.liveMetallic, &words[2], sizeof(float));
                std::memcpy(&surf.liveEnvRefl, &words[3], sizeof(float));
                surf.livePbrFlags = words[4];
                surf.liveBaseColour = words[5];
                std::memcpy(&surf.liveSpecMask, &words[6], sizeof(float));
                std::memcpy(&surf.liveSpecExponent, &words[7], sizeof(float));
                MaterialOverrides::UpdatePicked(surf);
            }
            else
            {
                MaterialOverrides::UpdatePicked({});
            }
        }
    }

    // The sections the camera saw a ring of frames ago, to the virtual geometry's level of detail
    if (vgSeenValid[curSlot] && vgSeenReadback[curSlot].resource)
    {
        void* mapped = nullptr;
        D3D12_RANGE range{ 0, VgSeenWords * 4 };
        if (SUCCEEDED(vgSeenReadback[curSlot].resource->Map(0, &range, &mapped)) && mapped)
        {
            VgSeen(static_cast<const uint32_t*>(mapped), vgSeenFrame[curSlot]);
            D3D12_RANGE empty{ 0, 0 };
            vgSeenReadback[curSlot].resource->Unmap(0, &empty);
        }
        vgSeenValid[curSlot] = false;
    }

    // The box Sam covered a ring of frames ago, to the player's light level
    if (lightProbeValid[curSlot] && lightProbeReadback[curSlot].resource)
    {
        void* mapped = nullptr;
        D3D12_RANGE range{ 0, size_t(pt::LightLevel::ReadbackSize) };
        if (SUCCEEDED(lightProbeReadback[curSlot].resource->Map(0, &range, &mapped)) && mapped)
        {
            pt::LightLevel::Measured(lightProbe[curSlot], static_cast<const uint8_t*>(mapped));
            D3D12_RANGE empty{ 0, 0 };
            lightProbeReadback[curSlot].resource->Unmap(0, &empty);
        }
        lightProbeValid[curSlot] = false;
    }

    // The emissive lighting's lights (pt_emitters.hlsl), built for this frame, before every pass that is lit by them. Their
    // buffer is made at the first frame with any (13 MB); their header of a ring of frames ago goes to the log.
    if (emitReadbackValid[curSlot] && emitReadback[curSlot].resource)
    {
        void* mapped = nullptr;
        D3D12_RANGE range{ 0, 28 };
        if (SUCCEEDED(emitReadback[curSlot].resource->Map(0, &range, &mapped)) && mapped)
        {
            uint32_t h[7]{};
            std::memcpy(h, mapped, sizeof(h));
            D3D12_RANGE empty{ 0, 0 };
            emitReadback[curSlot].resource->Unmap(0, &empty);
            float power = 0.0f;
            std::memcpy(&power, &h[3], sizeof(power));
            const bool changed = h[0] != emitGpuLogged.emitters || h[4] != emitGpuLogged.clusters || h[2] != emitGpuLogged.left ||
                h[6] != emitGpuLogged.run;
            const auto now = std::chrono::steady_clock::now();
            if (!emitGpuLogged.any || (changed && now - emitGpuLogged.when >= std::chrono::seconds(5)))
            {
                spdlog::info("PathTracing: emissive lighting: {} emitters from {} triangles that glow, in {} clusters of {} at most "
                    "({} send light), light {:.4g} x{}{}", h[0], h[1], h[4], h[6], h[5], power, LevelSettings::EmissiveScale(),
                    h[2] ? fmt::format(" ({} emitters left out past {})", h[2], MaxEmitters) : std::string());
                emitGpuLogged = { h[0], h[4], h[2], h[6], now, true };
            }
        }
        emitReadbackValid[curSlot] = false;
    }
    if (scene.emitTriangles > 0 && !emitGpu.resource)
    {
        if (CreateBuffer(emitGpu, EmitBytes, D3D12_HEAP_TYPE_DEFAULT, D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS, "emitters",
                D3D12_RESOURCE_STATE_UNORDERED_ACCESS))
            spdlog::info("PathTracing: emissive lighting: emitters' buffer {:.1f} MB", EmitBytes / 1048576.0);
    }
    if (scene.emitTriangles > 0 && emitGpu.resource)
    {
        list->SetComputeRootSignature(emitRS);
        list->SetComputeRootConstantBufferView(0, cb);
        list->SetComputeRootShaderResourceView(1, scene.tlas);
        list->SetComputeRootShaderResourceView(2, scene.vertices);
        list->SetComputeRootShaderResourceView(3, scene.indices);
        list->SetComputeRootShaderResourceView(4, scene.instances);
        list->SetComputeRootShaderResourceView(5, scene.lights);
        list->SetComputeRootShaderResourceView(6, scene.lightGrid);
        list->SetComputeRootDescriptorTable(7, GpuHandle(0));
        list->SetComputeRootDescriptorTable(8, GpuHandle(TextureBase));
        list->SetComputeRootUnorderedAccessView(9, pickGpu.Va());
        list->SetComputeRootDescriptorTable(10, GpuHandle(S_RasterAlbedo));
        list->SetComputeRootShaderResourceView(11, scene.emitTable);
        list->SetComputeRootUnorderedAccessView(12, emitGpu.Va());
        const uint32_t triangleGroups = (scene.emitTriangles + 63) / 64;
        list->SetPipelineState(emitPSO[0]);
        list->Dispatch(triangleGroups, 1, 1);
        UavBarrier(list);
        list->SetPipelineState(emitPSO[1]);
        list->Dispatch(1, 1, 1);
        UavBarrier(list);
        list->SetPipelineState(emitPSO[2]);
        list->Dispatch(triangleGroups, 1, 1);
        UavBarrier(list);
        list->SetPipelineState(emitPSO[3]);
        list->Dispatch(MaxEmitClusters, 1, 1);   // the clusters ScanCS made; the rest return at once
        UavBarrier(list);
        list->SetPipelineState(emitPSO[4]);
        list->Dispatch(EmitGridCells, 1, 1);
        UavBarrier(list);
        if (emitReadback[curSlot].resource)
        {
            Transition(list, emitGpu, D3D12_RESOURCE_STATE_COPY_SOURCE);
            list->CopyBufferRegion(emitReadback[curSlot].resource, 0, emitGpu.resource, 0, 64);
            Transition(list, emitGpu, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            emitReadbackValid[curSlot] = true;
        }
    }
    TimeStamp(list, Stamp_Emitters);

    // The passes with the fog's root signature: the tracer's, and the fog's own screens and the sky's view (S_Fog..S_SkyView)
    const auto bindFogSignature = [&]
    {
        list->SetComputeRootSignature(fogRS);
        list->SetComputeRootConstantBufferView(0, cb);
        list->SetComputeRootShaderResourceView(1, scene.tlas);
        list->SetComputeRootShaderResourceView(2, scene.vertices);
        list->SetComputeRootShaderResourceView(3, scene.indices);
        list->SetComputeRootShaderResourceView(4, scene.instances);
        list->SetComputeRootShaderResourceView(5, scene.lights);
        list->SetComputeRootShaderResourceView(6, scene.lightGrid);
        list->SetComputeRootDescriptorTable(7, GpuHandle(0));
        list->SetComputeRootDescriptorTable(8, GpuHandle(TextureBase));
        list->SetComputeRootUnorderedAccessView(9, pickGpu.Va());
        list->SetComputeRootDescriptorTable(10, GpuHandle(S_RasterAlbedo));
        list->SetComputeRootDescriptorTable(11, GpuHandle(S_Fog));
    };

    // Pass 0: the physical sky: the game's sky measured (its light, the moon's direction, its clouds), then the map of the
    // physical sky every ray that leaves the world reads (pt_sky.hlsl)
    if (skyActive)
    {
        bindFogSignature();
        list->SetPipelineState(skyGameMapPSO);
        list->Dispatch(32 / 8, 16 / 8, 1);
        UavBarrier(list);
        list->SetPipelineState(skyStatsPSO);
        list->Dispatch(1, 1, 1);
        UavBarrier(list);
        list->SetPipelineState(skyMapPSO);
        list->Dispatch(128 / 8, 64 / 8, 1);
        UavBarrier(list);
    }

    // Pass 0b: the water's ripples (pt_water.hlsl): its plane, what stands in it, its steps, its surface for the tracing passes
    if (waterActive && waterSteps > 0)
    {
        list->SetComputeRootSignature(waterRS);
        list->SetComputeRootConstantBufferView(0, cb);
        list->SetComputeRootShaderResourceView(1, scene.tlas);
        list->SetComputeRootShaderResourceView(2, scene.vertices);
        list->SetComputeRootShaderResourceView(3, scene.indices);
        list->SetComputeRootShaderResourceView(4, scene.instances);
        list->SetComputeRootShaderResourceView(5, scene.lights);
        list->SetComputeRootShaderResourceView(6, scene.lightGrid);
        list->SetComputeRootDescriptorTable(7, GpuHandle(0));
        list->SetComputeRootDescriptorTable(8, GpuHandle(TextureBase));
        list->SetComputeRootUnorderedAccessView(9, pickGpu.Va());
        list->SetComputeRootDescriptorTable(10, GpuHandle(S_RasterAlbedo));
        list->SetComputeRootDescriptorTable(11, GpuHandle(S_WaterHeightA));
        const auto step = [&](uint32_t read, uint32_t first)
        {
            const uint32_t values[2]{ read, first };
            list->SetComputeRoot32BitConstants(12, 2, values, 0);
        };
        const uint32_t groups = WaterCells / 8;
        step(waterRead, 1);
        list->SetPipelineState(waterPlanePSO);
        list->Dispatch(1, 1, 1);
        UavBarrier(list);
        if (waterSurfaceState != D3D12_RESOURCE_STATE_UNORDERED_ACCESS)
        {
            Transition(list, waterTextures[3], waterSurfaceState, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            Transition(list, waterTextures[4], waterSurfaceState, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            Transition(list, waterTextures[5], waterSurfaceState, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            waterSurfaceState = D3D12_RESOURCE_STATE_UNORDERED_ACCESS;
        }
        list->SetPipelineState(waterMaskPSO);
        list->Dispatch(groups, groups, 1);
        UavBarrier(list);
        list->SetPipelineState(waterSimPSO);
        for (uint32_t i = 0; i < waterSteps; ++i)
        {
            step(waterRead, i == 0 ? 1u : 0u);
            list->Dispatch(groups, groups, 1);
            UavBarrier(list);
            waterRead ^= 1u;
        }
        // The water's flow over the frame (the window may have moved since the last: as a first step)
        step(waterRead, 1);
        list->SetPipelineState(waterFlowPSO);
        list->Dispatch(groups, groups, 1);
        step(waterRead, 0);
        list->SetPipelineState(waterSurfacePSO);
        list->Dispatch(groups, groups, 1);
        UavBarrier(list);
        Transition(list, waterTextures[3], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        Transition(list, waterTextures[4], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        Transition(list, waterTextures[5], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        waterSurfaceState = D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        waterSurfaceValid = true;
    }
    TimeStamp(list, Stamp_Water);

    list->SetComputeRootSignature(ptRS);
    list->SetComputeRootConstantBufferView(0, cb);
    list->SetComputeRootShaderResourceView(1, scene.tlas);
    // The flat markers of relief (pt_primary.hlsl ReliefPassed): their own structure, or the scene's
    list->SetComputeRootShaderResourceView(11, scene.markerTlas ? scene.markerTlas : scene.tlas);
    list->SetComputeRootShaderResourceView(2, scene.vertices);
    list->SetComputeRootShaderResourceView(3, scene.indices);
    list->SetComputeRootShaderResourceView(4, scene.instances);
    list->SetComputeRootShaderResourceView(5, scene.lights);
    list->SetComputeRootShaderResourceView(6, scene.lightGrid);
    list->SetComputeRootDescriptorTable(7, GpuHandle(0));
    list->SetComputeRootDescriptorTable(8, GpuHandle(TextureBase));
    list->SetComputeRootUnorderedAccessView(9, pickGpu.Va());
    list->SetComputeRootDescriptorTable(10, GpuHandle(S_RasterAlbedo));
    // The emissive lighting's lights (pt_emitters.hlsli), or a stand-in no pass reads without them (EMIT_ON)
    list->SetComputeRootUnorderedAccessView(12, emitGpu.resource ? emitGpu.Va() : pickGpu.Va());

    // Pass 1: Primary G-buffer
    // Virtual geometry with no relief in its boxes: the variants without the boxes' search (fewer registers)
    const bool noBox = VirtualGeometryEnabled() && VirtualGeometryNoBoxPasses() && !scene.boxRelief &&
        primaryNoBoxPSO && directNoBoxPSO && directCausticNoBoxPSO;
    list->SetPipelineState(noBox ? primaryNoBoxPSO : primaryPSO);
    list->Dispatch(gx, gy, 1);
    UavBarrier(list);
    TimeStamp(list, Stamp_Primary);

    const bool pickCopy = MaterialOverrides::PickerActive() && pickGpu.resource && pickReadback[curSlot].resource;
    const bool vgSeenCopy = pickGpu.resource && vgSeenReadback[curSlot].resource;
    if (pickCopy || vgSeenCopy)
    {
        Transition(list, pickGpu, D3D12_RESOURCE_STATE_COPY_SOURCE);
        if (pickCopy)
            list->CopyBufferRegion(pickReadback[curSlot].resource, 0, pickGpu.resource, 0, 32);
        if (vgSeenCopy)
            list->CopyBufferRegion(vgSeenReadback[curSlot].resource, 0, pickGpu.resource, VgSeenOffset, VgSeenWords * 4);
        Transition(list, pickGpu, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    }
    pickValid[curSlot] = pickCopy;
    vgSeenValid[curSlot] = vgSeenCopy;
    vgSeenFrame[curSlot] = frame.index;

    // Pass 2: Direct lighting. The emissive lighting's points on the glowing surfaces first, in the direct pass's outputs
    if (emitPickRun)
    {
        list->SetPipelineState(directEmitPickPSO);
        list->Dispatch(gx, gy, 1);
        UavBarrier(list);
    }
    // The EMIT_LIGHTING bit is scene.emitLighting's (WriteConstants)
    list->SetPipelineState(noBox ? directNoBoxPSO : scene.emitLighting && directEmitPSO ? directEmitPSO : directPSO);
    list->Dispatch(gx, gy, 1);
    UavBarrier(list);
    TimeStamp(list, Stamp_Direct);
    // Own water's caustics on the strongest light, as a factor in the direct diffuse light's alpha (1 where the direct
    // pass left none to lay)
    if (Water::CausticsOn())
    {
        list->SetPipelineState(noBox ? directCausticNoBoxPSO : directCausticPSO);
        list->Dispatch(gx, gy, 1);
        UavBarrier(list);
    }
    TimeStamp(list, Stamp_Caustics);

    // Diagnostics, set in the environment: PT_DIAG_NOINDDIFF=1 / PT_DIAG_NOINDSPEC=1 skip the indirect diffuse / specular
    // pass (its buffer keeps what it held, zero from the start)
    static const bool noIndDiff = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG_NOINDDIFF", b, sizeof(b)) > 0 && b[0] == '1'; }();
    static const bool noIndSpec = [] { char b[4]{}; return GetEnvironmentVariableA("PT_DIAG_NOINDSPEC", b, sizeof(b)) > 0 && b[0] == '1'; }();

    // Pass 3a: Multi-bounce Indirect Diffuse GI
    if (!noIndDiff)
    {
        list->SetPipelineState(indirectDiffPSO);
        list->Dispatch(gx, gy, 1);
        UavBarrier(list);
    }
    TimeStamp(list, Stamp_IndirectDiffuse);

    // Pass 3b: Multi-bounce GGX VNDF Specular Reflections
    if (!noIndSpec)
    {
        list->SetPipelineState(indirectSpecPSO);
        list->Dispatch(gx, gy, 1);
        UavBarrier(list);
    }
    TimeStamp(list, Stamp_IndirectSpecular);

    // Pass 4: the volumetric fog: its cells lit, then summed front to back (pt_fog.hlsl)
    fogActive = fogActive && settings.debugView == Debug_Final;
    if (fogActive)
    {
        bindFogSignature();
        list->SetPipelineState(fogPSO);
        list->Dispatch((fogCells[0] + 3) / 4, (fogCells[1] + 3) / 4, (fogCells[2] + 3) / 4);
        UavBarrier(list);
        list->SetPipelineState(fogIntegratePSO);
        list->Dispatch((fogCells[0] + 7) / 8, (fogCells[1] + 7) / 8, 1);
        UavBarrier(list);
        // Each render pixel's fog at its own depth: the reconstructor lays it over the image before upscaling
        list->SetPipelineState(fogScreenPSO);
        list->Dispatch(gx, gy, 1);
        UavBarrier(list);
    }
    fogRan = fogActive;
    // The physical sky where the camera sees it, in full (pt_sky.hlsl ViewCS): the composite lays it over the game's sky
    if (skyActive)
    {
        if (!fogActive)
            bindFogSignature();
        list->SetPipelineState(skyViewPSO);
        list->Dispatch((renderWidth / 2 + 8) / 8, (renderHeight / 2 + 8) / 8, 1);
        UavBarrier(list);
    }
    TimeStamp(list, Stamp_Fog);

    // The player's light level (pt_light_level.cpp): the box Sam covers, out of the diffuse lighting and the depth
    {
        pt::LightLevel::Probe probe;
        ID3D12Resource* sources[3] = { sharedScreen[S_NoisyDirectDiffuse], sharedScreen[S_NoisyIndirectDiffuse],
            sharedScreen[S_LinearDepth] };
        const bool copy = lightProbeReadback[curSlot].resource && sources[0] && sources[1] && sources[2] &&
            pt::LightLevel::PlanProbe(frame.camera, frame.index, renderWidth, renderHeight, probe);
        if (copy)
        {
            for (auto* s : sources)
                Transition(list, s, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COPY_SOURCE);
            const D3D12_BOX box{ probe.x, probe.y, 0, probe.x + probe.width, probe.y + probe.height, 1 };
            const DXGI_FORMAT formats[3] = { DXGI_FORMAT_R16G16B16A16_FLOAT, DXGI_FORMAT_R16G16B16A16_FLOAT, DXGI_FORMAT_R32_FLOAT };
            const uint64_t offsets[3] = { pt::LightLevel::DirectOffset, pt::LightLevel::IndirectOffset, pt::LightLevel::DepthOffset };
            const uint32_t pitches[3] = { pt::LightLevel::LightPitch, pt::LightLevel::LightPitch, pt::LightLevel::DepthPitch };
            for (int i = 0; i < 3; ++i)
            {
                D3D12_TEXTURE_COPY_LOCATION dst{};
                dst.pResource = lightProbeReadback[curSlot].resource;
                dst.Type = D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT;
                dst.PlacedFootprint.Offset = offsets[i];
                dst.PlacedFootprint.Footprint = { formats[i], probe.width, probe.height, 1, pitches[i] };
                D3D12_TEXTURE_COPY_LOCATION src{};
                src.pResource = sources[i];
                src.Type = D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX;
                src.SubresourceIndex = 0;
                list->CopyTextureRegion(&dst, 0, 0, 0, &src, &box);
            }
            for (auto* s : sources)
                Transition(list, s, D3D12_RESOURCE_STATE_COPY_SOURCE, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
        }
        lightProbeValid[curSlot] = copy;
        lightProbe[curSlot] = probe;
    }

    // Transition shared inputs (all but S_OutputHdr) back to COMMON for zero-copy handoff to 64-bit reconstructor
    TransitionShared(list, 0, S_OutputHdr, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COMMON);
    TransitionShared(list, S_FogScreen, S_FogScreen + 1, D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COMMON);

    // Compute real frame time delta
    LARGE_INTEGER now{};
    QueryPerformanceCounter(&now);
    const float frameMs = qpcFreq.QuadPart > 0
        ? std::clamp(static_cast<float>(now.QuadPart - qpcPrev.QuadPart) * 1000.0f / static_cast<float>(qpcFreq.QuadPart), 1.0f, 100.0f)
        : 16.67f;
    qpcPrev = now;

    // Extract camera near, far, FOV, and world basis from projection & viewToWorld
    const auto& p = frame.camera.viewToClip.m;
    const float p11 = std::fabs(p[1][1]) > 1e-4f ? std::fabs(p[1][1]) : 1.0f;
    const float fovY = 2.0f * std::atan(1.0f / p11);
    float camNear = 1.0f;
    float camFar = 50000.0f;
    if (std::fabs(p[2][2]) > 1e-5f && std::fabs(p[3][2]) > 1e-5f)
    {
        camNear = std::clamp(-p[3][2] / p[2][2], 0.1f, 100.0f);
        const float denom = std::max(std::fabs(p[2][2] - 1.0f), 1e-5f);
        camFar = std::clamp(camNear * p[2][2] / denom, camNear + 100.0f, 100000.0f);
    }

    pendingReconstruct = {};
    pendingReconstruct.frameIndex = static_cast<uint32_t>(frame.index);
    pendingReconstruct.resetHistory = reset;
    pendingReconstruct.debugView = settings.debugView;
    pendingReconstruct.fogBaked = fogActive;
    pendingReconstruct.linearLight = scene.emitLighting;
    pendingReconstruct.worldToView = frame.camera.worldToView;
    pendingReconstruct.viewToClip = frame.camera.viewToClip;
    pendingReconstruct.prevWorldToView = historyValid ? prevWorldToView : frame.camera.worldToView;
    pendingReconstruct.prevViewToClip = historyValid ? prevViewToClip : frame.camera.viewToClip;
    pendingReconstruct.cameraPos = camPos;
    pendingReconstruct.cameraPosDelta = historyValid
        ? Float3{ prevCameraPos.x - camPos.x, prevCameraPos.y - camPos.y, prevCameraPos.z - camPos.z }
        : Float3{ 0, 0, 0 };
    pendingReconstruct.cameraRight = Normalize3({ viewToWorld.m[0][0], viewToWorld.m[0][1], viewToWorld.m[0][2] }, { 1, 0, 0 });
    pendingReconstruct.cameraUp    = Normalize3({ viewToWorld.m[1][0], viewToWorld.m[1][1], viewToWorld.m[1][2] }, { 0, 0, 1 });
    pendingReconstruct.cameraFwd   = Normalize3({ viewToWorld.m[2][0], viewToWorld.m[2][1], viewToWorld.m[2][2] }, { 0, 1, 0 });
    pendingReconstruct.cameraNear = camNear;
    pendingReconstruct.cameraFar = camFar;
    pendingReconstruct.cameraFovY = fovY;
    pendingReconstruct.frameTimeMs = frameMs;
    pendingReconstruct.exposure = settings.exposure;
    pendingReconstruct.jitterX = jx;
    pendingReconstruct.jitterY = jy;
    pendingReconstruct.sharpness = settings.sharpness;

    pendingWorldToView = frame.camera.worldToView;
    pendingViewToClip = frame.camera.viewToClip;
    pendingCameraPos = camPos;
    pendingValid = frame.camera.valid;
    return true;
}

bool pt::bk::RenderReconstruct(ID3D12CommandQueue* queue)
{
    if (!ReconstructDispatch(queue, pendingReconstruct))
        return false;

    prevWorldToView = pendingWorldToView;
    prevViewToClip = pendingViewToClip;
    prevCameraPos = pendingCameraPos;
    historyValid = pendingValid;
    return true;
}

bool pt::bk::Composite(List* list, ID3D12Resource* target, DXGI_FORMAT format, const Rect& rect, const Settings& settings,
    const CompositeSources& sources, const Frame& frame, bool glassOverSky)
{
    ID3D12Resource* depth = sources.depth;
    const Float4& depthProjection = sources.depthProjection;
    const D3D12_RESOURCE_DESC desc = target->GetDesc();
    DXGI_FORMAT depthFormat = DXGI_FORMAT_UNKNOWN;
    const auto depthHandle = dsvHeap->GetCPUDescriptorHandleForHeapStart();
    D3D12_DEPTH_STENCIL_VIEW_DESC dsv{};
    if (depth)
    {
        const auto d = depth->GetDesc();
        depthFormat = DepthFormat(d.Format);
        if (!(d.Flags & D3D12_RESOURCE_FLAG_ALLOW_DEPTH_STENCIL) || depthFormat == DXGI_FORMAT_UNKNOWN ||
            d.SampleDesc.Count != desc.SampleDesc.Count || d.SampleDesc.Quality != desc.SampleDesc.Quality ||
            d.Width != desc.Width || d.Height != desc.Height)
            return false;
        dsv.Format = depthFormat;
        dsv.ViewDimension = d.SampleDesc.Count > 1 ? D3D12_DSV_DIMENSION_TEXTURE2DMS : D3D12_DSV_DIMENSION_TEXTURE2D;
        dsv.Flags = D3D12_DSV_FLAG_READ_ONLY_DEPTH;
        if (depthFormat == DXGI_FORMAT_D24_UNORM_S8_UINT || depthFormat == DXGI_FORMAT_D32_FLOAT_S8X24_UINT)
            dsv.Flags |= D3D12_DSV_FLAG_READ_ONLY_STENCIL;
        Dev()->CreateDepthStencilView(depth, &dsv, depthHandle);
    }

    // Always ensure sceneColorCopy exists so composite.hlsl's t0 descriptor is valid even in Full PT mode
    if (!EnsureSceneColorCopy(static_cast<uint32_t>(desc.Width), desc.Height, format))
        return false;

    const VisionMode vision = frame.camera.vision;
    const bool finalLighting = settings.debugView == Debug_Final || settings.debugView == Debug_Split;
    const bool modulateSensor = UsesSensorMaterials(vision) && finalLighting;
    const UINT visionResponse = modulateSensor ? 1u : (vision == VisionMode::Night && finalLighting ? 2u : 0u);

    // The glass pass blends over the target as the game left it (its sky): a copy of it to read
    if (glassOverSky)
    {
        if (desc.SampleDesc.Count > 1)
        {
            Transition(list, target, D3D12_RESOURCE_STATE_RENDER_TARGET, D3D12_RESOURCE_STATE_RESOLVE_SOURCE);
            Transition(list, sceneColorCopy, D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE, D3D12_RESOURCE_STATE_RESOLVE_DEST);
            list->ResolveSubresource(sceneColorCopy, 0, target, 0, format);
            Transition(list, target, D3D12_RESOURCE_STATE_RESOLVE_SOURCE, D3D12_RESOURCE_STATE_RENDER_TARGET);
            Transition(list, sceneColorCopy, D3D12_RESOURCE_STATE_RESOLVE_DEST, D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE);
        }
        else
        {
            Transition(list, target, D3D12_RESOURCE_STATE_RENDER_TARGET, D3D12_RESOURCE_STATE_COPY_SOURCE);
            Transition(list, sceneColorCopy, D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE, D3D12_RESOURCE_STATE_COPY_DEST);
            list->CopyResource(sceneColorCopy, target);
            Transition(list, target, D3D12_RESOURCE_STATE_COPY_SOURCE, D3D12_RESOURCE_STATE_RENDER_TARGET);
            Transition(list, sceneColorCopy, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE);
        }
    }


    const bool physicalSky = glassOverSky && skyActive && finalLighting && visionResponse == 0u;
    // Over the sky zone, whose depths are its own camera's, the physical sky draws without the depth test (the fog's
    // sky passes it at depth 0: composite.hlsl)
    ID3D12PipelineState* pso = CompositePipeline(format, depthFormat, desc.SampleDesc, modulateSensor,
        physicalSky ? CompositeDepth::None : CompositeDepth::Test);
    if (!pso)
        return false;

    // Transition reconstructed OutputHdr, LinearDepth, and SpecularAlbedo from COMMON -> UNORDERED_ACCESS for composite read
    Transition(list, sharedScreen[S_OutputHdr], D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    Transition(list, sharedScreen[S_LinearDepth], D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
    Transition(list, sharedScreen[S_SpecularAlbedo], D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

    D3D12_RENDER_TARGET_VIEW_DESC rtv{};
    rtv.Format = format;
    rtv.ViewDimension = desc.SampleDesc.Count > 1 ? D3D12_RTV_DIMENSION_TEXTURE2DMS : D3D12_RTV_DIMENSION_TEXTURE2D;
    const D3D12_CPU_DESCRIPTOR_HANDLE handle = rtvHeap->GetCPUDescriptorHandleForHeapStart();
    Dev()->CreateRenderTargetView(target, &rtv, handle);

    D3D12_VIEWPORT viewport{ static_cast<float>(rect.x), static_cast<float>(rect.y), static_cast<float>(rect.width),
        static_cast<float>(rect.height), 0.0f, 1.0f };
    D3D12_RECT scissor{ static_cast<LONG>(rect.x), static_cast<LONG>(rect.y), static_cast<LONG>(rect.x + rect.width),
        static_cast<LONG>(rect.y + rect.height) };
    // Split view: native raster on the left, path traced on the right
    if (settings.debugView == Debug_Split)
        scissor.left += static_cast<LONG>(rect.width / 2);

    UINT transferMode = 0u;
    if (settings.debugView != Debug_Normals && settings.debugView != Debug_Material && visionResponse == 0u)
        transferMode = (format == DXGI_FORMAT_R16G16B16A16_FLOAT) ? 1u : 2u;
    if (glassOverSky)
        transferMode |= TransferGlassOverSky | (physicalSky ? TransferPhysicalSky : 0u);
    // What the opaque pass drew that the traced image must not replace: unlit surfaces and effects
    else if (finalLighting && !modulateSensor)
    {
        if (BindRasterView(sources.albedo, S_RasterAlbedo) && BindRasterView(sources.unlit, S_RasterUnlit))
            transferMode |= TransferUnlit;
        if (BindRasterView(sources.effects, S_RasterEffects))
            transferMode |= TransferEffects;
    }

    struct CompositeParams
    {
        int32_t  origin[2];
        uint32_t displaySize[2];
        float    depthProjection[4];
        uint32_t renderSize[2];
        uint32_t visionResponse;
        uint32_t transferMode;
        float    fogPad0[3];
        uint32_t fogOn;              // fog the image with the volumetric fog (S_Fog); | 2: its surfaces are fogged already
        float    fogRange[2];        // the cells' nearest view depth, log(farthest / nearest)
        float    fogPad[2];
    };
    static_assert(sizeof(CompositeParams) == 80);

    CompositeParams cp{};
    cp.origin[0] = static_cast<int32_t>(rect.x);
    cp.origin[1] = static_cast<int32_t>(rect.y);
    cp.displaySize[0] = rect.width;
    cp.displaySize[1] = rect.height;
    cp.depthProjection[0] = depthProjection.x;
    cp.depthProjection[1] = depthProjection.y;
    cp.depthProjection[2] = depthProjection.z;
    cp.depthProjection[3] = depthProjection.w;
    cp.renderSize[0] = renderWidth;
    cp.renderSize[1] = renderHeight;
    cp.visionResponse = visionResponse;
    cp.transferMode = transferMode;
    // The reconstructor fogged the traced surfaces before upscaling (S_FogScreen): the sky is left to fog here
    cp.fogOn = fogActive && finalLighting ? 3u : 0u;
    cp.fogRange[0] = fogRange[0];
    cp.fogRange[1] = fogRange[1];

    list->RSSetViewports(1, &viewport);
    list->RSSetScissorRects(1, &scissor);
    list->SetGraphicsRootSignature(compositeRS);
    list->SetGraphicsRootDescriptorTable(1, GpuHandle(S_OutputHdr));
    list->SetGraphicsRootDescriptorTable(2, GpuHandle(S_LinearDepth));
    list->SetGraphicsRootDescriptorTable(3, GpuHandle(S_SpecularAlbedo));
    list->SetGraphicsRootDescriptorTable(4, GpuHandle(S_SceneColorCopy));
    list->SetGraphicsRootDescriptorTable(5, GpuHandle(S_RasterAlbedo));
    list->SetGraphicsRootDescriptorTable(6, GpuHandle(S_Fog));
    list->SetGraphicsRootDescriptorTable(7, GpuHandle(S_F0));
    list->IASetPrimitiveTopology(D3D_PRIMITIVE_TOPOLOGY_TRIANGLELIST);

    // Where the trace went past a relief's flat surface (a silhouette the relief cuts into: pt_primary.hlsl ReliefPassed),
    // the game's depth and stencil hold that surface, and what the game draws after the composite (its sky zone, rain,
    // glass) would stop at it there. Before the composite, the traced depth goes in its place (composite.hlsl
    // TransferReliefDepth); where the trace sees the sky, the far plane and a clear stencil, as where the game drew
    // nothing. Not over the sky zone: that pass comes after those draws.
    ID3D12PipelineState* reliefPso = nullptr;
    ID3D12PipelineState* reliefSkyPso = nullptr;
    if (depth && !glassOverSky && !modulateSensor && DisplacementEnabled())
    {
        reliefPso = CompositePipeline(format, depthFormat, desc.SampleDesc, false, CompositeDepth::Write);
        reliefSkyPso = CompositePipeline(format, depthFormat, desc.SampleDesc, false, CompositeDepth::WriteSky);
    }
    if (reliefPso && reliefSkyPso)
    {
        Transition(list, depth, D3D12_RESOURCE_STATE_DEPTH_READ, D3D12_RESOURCE_STATE_DEPTH_WRITE);
        D3D12_DEPTH_STENCIL_VIEW_DESC write = dsv;
        write.Flags = D3D12_DSV_FLAG_NONE;
        Dev()->CreateDepthStencilView(depth, &write, depthHandle);
        list->OMSetRenderTargets(1, &handle, FALSE, &depthHandle);
        for (const bool sky : { false, true })
        {
            list->SetPipelineState(sky ? reliefSkyPso : reliefPso);
            CompositeParams rp = cp;
            rp.transferMode |= TransferReliefDepth | (sky ? TransferReliefSky : 0u);
            list->SetGraphicsRoot32BitConstants(0, sizeof(CompositeParams) / 4, &rp, 0);
            list->DrawInstanced(3, 1, 0, 0);
        }
        Transition(list, depth, D3D12_RESOURCE_STATE_DEPTH_WRITE, D3D12_RESOURCE_STATE_DEPTH_READ);
        Dev()->CreateDepthStencilView(depth, &dsv, depthHandle);   // read-only again (the descriptor was read when set)
    }

    list->OMSetRenderTargets(1, &handle, FALSE, depth ? &depthHandle : nullptr);
    list->SetPipelineState(pso);
    list->SetGraphicsRoot32BitConstants(0, sizeof(CompositeParams) / 4, &cp, 0);
    list->DrawInstanced(3, 1, 0, 0);

    // Transition shared textures back to COMMON
    Transition(list, sharedScreen[S_OutputHdr], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COMMON);
    Transition(list, sharedScreen[S_LinearDepth], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COMMON);
    Transition(list, sharedScreen[S_SpecularAlbedo], D3D12_RESOURCE_STATE_UNORDERED_ACCESS, D3D12_RESOURCE_STATE_COMMON);

    if (!compositeLogged)
        spdlog::info("PathTracing: first composite, DXGI format {} x{}, scene depth format {}, transfer {}",
            static_cast<int>(format), desc.SampleDesc.Count, static_cast<int>(depthFormat), transferMode);
    compositeLogged = true;
    return true;
}

bool pt::bk::FogActive()
{
    return fogActive;
}

void pt::bk::RenderReleaseScreen()
{
    for (auto& texture : localScreen)
    {
        DeferRelease(texture);
        texture = nullptr;
    }
    for (auto& texture : fogScreen)
    {
        DeferRelease(texture);
        texture = nullptr;
    }
    fogRan = false;
    for (auto& texture : waterTextures)
    {
        DeferRelease(texture);
        texture = nullptr;
    }
    waterSurfaceValid = false;
    waterOriginValid = false;
    DeferRelease(sceneColorCopy);
    sceneColorCopy = nullptr;
    sceneCopyW = sceneCopyH = 0;
    WriteNullRasterViews();
    sceneCopyFormat = DXGI_FORMAT_UNKNOWN;
    ReconstructReleaseResources();
    for (auto& s : sharedScreen)
        s = nullptr;
    renderWidth = renderHeight = displayWidth = displayHeight = 0;
    historyValid = false;
    jitterIndex = 0;
}

void pt::bk::RenderShutdown()
{
    RenderReleaseScreen();
    ReconstructShutdown();
    TimingShutdown();
}

ID3D12PipelineState* pt::bk::GatherPipeline()
{
    return gatherPSO;
}

ID3D12RootSignature* pt::bk::GatherRootSignature()
{
    return gatherRS;
}

ID3D12PipelineState* pt::bk::DisplacePipeline(DisplacePass pass)
{
    return displacePSO[static_cast<size_t>(pass)];
}

ID3D12RootSignature* pt::bk::DisplaceRootSignature()
{
    return displaceRS;
}

ID3D12PipelineState* pt::bk::VgPipeline(bool triangles)
{
    return triangles ? vgTrianglesPSO : vgVerticesPSO;
}

ID3D12RootSignature* pt::bk::VgRootSignature()
{
    return vgRS;
}

uint32_t pt::bk::RenderHeight()
{
    return renderHeight;
}
