#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "pathtracing.hpp"
#include "pt_backend_internal.hpp"
#include "pt_device.hpp"
#include "pt_reconstruct_ipc.hpp"
#include "pt_timing.hpp"

// D3D12 side of the path tracer. Everything runs on the game's render thread. The D3D9 device runs on our queue
// (9On12), so work recorded here is ordered with the game's: Unwrap flushes the D3D9 work that touches a
// resource and Return makes D3D9 wait for our fence before using it again.

static Config::Value  bPtBounces("Graphics", "PathTracingBounces", 2);
static Config::Value  bPtSamples("Graphics", "PathTracingSamples", 1);
static Config::Value  bPtDenoiser("Graphics", "PathTracingDenoiser", true);
static Config::Value  bPtDebugView("Graphics", "PathTracingDebugView", 0);
// The physical sky (pt_sky.hlsl): the moon as a light, clouds, the sky's light, in place of the game's sky dome. It changes
// the game's look on purpose, so it is off unless asked for.
static Config::Value  bPtSky("Graphics", "PathTracingSky", 0);
// Real relief (relief.hlsli, pt_relief_map.cpp): static surfaces whose materials have a height map are traced as that
// relief, the height map fitted to the normal map, in place of the parallax the primary rays fake it with. It changes what rays meet, so it is off unless asked for.
static Config::Value  bPtDisplacement("Graphics", "PathTracingDisplacement", 0);
// How fine the relief is: a lattice cell every this many pixels of the traced image, never finer than a texel of its
// relief map. Farther surfaces get coarser cells.
static Config::Float  fPtDisplacementPixels("Graphics", "PathTracingDisplacementPixels", 1.0f);
// The relief faded to the flat surface near a seam (an edge no neighbour in the same mesh shares smoothly), as it was
// before 2026-12-09. Off: the relief as its height map gives it, up to every edge; a seam between two draws of one
// surface left a raised strip, and an edge seen along shows its heights.
static Config::Value  bPtReliefSeamFade("Graphics", "PathTracingReliefSeamFade", 0);
// Faces without relief that hang from a relief's edge are carved away above its surface (pt_shared.hlsli ReliefCarved)
static Config::Value  bPtReliefCarve("Graphics", "PathTracingReliefCarve", 0);
// Relief traced as triangles diced as fine as their distance asks (pt_vg.hpp), in place of its boxes: with
// PathTracingDisplacement, read once. Pixels: how wide a diced triangle is on screen at most; Smooth: smooth meshes
// bulge as their normals say (PN triangles); Triangles: millions of diced triangles the scene holds at most
static Config::Value  bPtVirtualGeometry("Graphics", "PathTracingVirtualGeometry", 0);
static Config::Float  fPtVgPixels("Graphics", "PathTracingVirtualGeometryPixels", 2.0f);
static Config::Value  bPtVgSmooth("Graphics", "PathTracingVirtualGeometrySmooth", 0);   // off: it rounds walls whose normals are averaged (lighthouse stones)
// Outside corners: each face taken back where it stands out of the other's relief, so the corner's outline shows it
static Config::Value  bPtVgCorners("Graphics", "PathTracingVirtualGeometryCorners", 1);
static Config::Value  bPtVgJoin("Graphics", "PathTracingVirtualGeometryJoin", 1);
// Off: the tracer lights every surface with the light grid's lights, not the lists the game lit each object with
static Config::Value  bPtGameLightLists("Graphics", "PathTracingGameLightLists", 0);
static Config::Value  iPtVgTriangles("Graphics", "PathTracingVirtualGeometryTriangles", 8);
// Patches a section (an acceleration structure of its own) holds: fewer, larger sections overlap less in the scene's
static Config::Value  iPtVgSectionPatches("Graphics", "PathTracingVirtualGeometrySectionPatches", 64);
// Test switch for measuring what virtual geometry costs the tracer (bits, 0 = off): 1 no ReliefPassed ray, 2 no flat
// markers in the acceleration structure, 4 no curtains, 8 no seen-section marks (everything diced as hidden)
static Config::Value  iPtVgProbe("Graphics", "PathTracingVirtualGeometryProbe", 0);
// The camera pass skips ReliefCrossing (pt_primary.hlsl) while no relief is traced in its boxes: virtual geometry's flat
// markers never count for it, yet each one along the ray stops it (about 0.6 ms at the lighthouse). 0: always traced
static Config::Value  bPtVgSkipCrossing("Graphics", "PathTracingVirtualGeometrySkipCrossing", 1);
// Virtual geometry's flat markers in an acceleration structure of their own, which only the camera pass's ReliefPassed
// traces: in the scene's, every ray steps past them (0.36 ms at the lighthouse, balanced). Read once. 0: in the scene's
static Config::Value  bPtVgOwnMarkers("Graphics", "PathTracingVirtualGeometryOwnMarkers", 1);
// The camera, direct light and caustics passes in their variant without the boxes' search (pt_shared.hlsli
// PT_NO_BOX_RELIEF) while no relief is traced in its boxes: 64 registers fewer in the direct pass (256 to 192),
// 1.06 ms at the lighthouse, balanced
static Config::Value  bPtVgNoBoxPasses("Graphics", "PathTracingVirtualGeometryNoBoxPasses", 1);
// A seen section's patches out of the view's cone (only bounces, shadows and reflections meet them) diced coarser
// (pt_backend_scene.cpp VgOutPatch). Off: they keep full detail; it gained nothing measurable at the lighthouse
static Config::Value  bPtVgOutCoarse("Graphics", "PathTracingVirtualGeometryOutOfViewCoarse", 0);
// Light through glass and water: shadow rays let it through as the panes' alpha and colour pass it (pt_shared.hlsli
// GlassTransmit), so a pane's texture (the wires in wired glass) shadows and its colour tints
static Config::Value  bPtGlassShadows("Graphics", "PathTracingGlassShadows", 1);
static Config::Float  fPtExposure("Graphics", "PathTracingExposure", 1.0f);
static Config::String sPtUpscaler("Graphics", "PathTracingUpscaler", "auto");
static Config::String sPtQuality("Graphics", "PathTracingUpscaleQuality", "quality");
static Config::Float  fPtSharpness("Graphics", "PathTracingSharpness", 0.25f);
// Debug: at the Nth composite writes plugins\pt_frame.bmp (composited target), pt_frame_orig.bmp (the game's own
// opaque image it replaces; the game draws it only with Graphics.PathTracingGameImage = 1, pt_capture.cpp), the raster
// layers pt_frame_albedo.bmp, _reflection.bmp, _effects.bmp, _unlit.bmp, _normal.bmp (negative components clip to 0),
// _specular.bmp (r mask, g exponent), and
// pt_frame_final.bmp, the main view once the game has drawn its translucent surfaces over the traced image.
// F11 writes the same set as pt_dump_*.bmp.
static Config::Value  bPtDumpFrame("Graphics", "PathTracingDumpFrame", 0);

namespace
{
    struct Cmd
    {
        ID3D12CommandAllocator*     allocator = nullptr;
        ID3D12GraphicsCommandList4* list = nullptr;
        uint64_t                    fence = 0;
    };

    struct Deferred
    {
        uint64_t  fence;
        IUnknown* object;
        uint32_t  textureSlot;
    };

    constexpr size_t MaxCommandLists = 64;

    bool initialized = false;
    bool disabled = false;
    uint32_t addressLogIn = 300;   // frames until the address space is logged, a level in (OnLevelChanged)

    ID3D12Device5*        device = nullptr;
    ID3D12CommandQueue*   queue = nullptr;
    ID3D12Fence*          fence = nullptr;
    HANDLE                fenceEvent = nullptr;
    uint64_t              fenceValue = 0;   // last value signaled
    ID3D12DescriptorHeap* heap = nullptr;
    uint32_t              increment = 0;

    std::vector<Cmd> commands;
    Cmd* open = nullptr;

    uint32_t slot = 0;
    bool     slotOpen = false;
    uint64_t slotFence[pt::bk::FramesInFlight] = {};
    std::vector<Deferred> deferred;

    IDirect3DDevice9*     on12Device = nullptr;
    IDirect3DDevice9On12* on12 = nullptr;

    uint32_t composites = 0;
    uint32_t unwrapLogged = 0;   // bit per D3DRESOURCETYPE
    bool     finalShotPending = false;   // this frame's composite was dumped; the finished view follows
    bool     finalShotHotkey = false;
    bool     targetLogged = false;

    enum Shot { Shot_Traced, Shot_Original, Shot_Albedo, Shot_Reflection, Shot_Effects, Shot_Unlit, Shot_Normal, Shot_Specular,
                Shot_Final, ShotCount };
    struct Readback
    {
        pt::bk::Buffer                     buffer;
        D3D12_PLACED_SUBRESOURCE_FOOTPRINT footprint{};
        DXGI_FORMAT                        format = DXGI_FORMAT_UNKNOWN;
        bool                               recorded = false;
    };
    Readback shots[ShotCount];

    bool WaitFence(uint64_t value)
    {
        if (fence->GetCompletedValue() >= value)
            return true;
        if (pt::bk::Fail(fence->SetEventOnCompletion(value, fenceEvent), "SetEventOnCompletion"))
            return false;
        if (WaitForSingleObject(fenceEvent, 10000) != WAIT_OBJECT_0)
        {
            pt::bk::Fail(E_FAIL, "GPU wait timed out");
            return false;
        }
        return true;
    }

    void ProcessDeferred(bool all)
    {
        const uint64_t completed = fence->GetCompletedValue();
        std::erase_if(deferred, [&](const Deferred& d)
        {
            if (!all && d.fence > completed)
                return false;
            if (d.object)
                d.object->Release();
            if (d.textureSlot != pt::bk::NoTexture)
                pt::bk::SceneFreeTextureSlot(d.textureSlot);
            return true;
        });
    }

    bool BeginSlot()
    {
        if (slotOpen)
            return true;
        {
            const pt::Timing::Span span(pt::Timing::Cpu_SlotWait);
            if (!WaitFence(slotFence[slot]))
                return false;
        }
        ProcessDeferred(false);
        pt::bk::TimingCollect();
        pt::bk::SceneBeginSlot();
        slotOpen = true;
        return true;
    }

    void EndSlot(uint64_t value)
    {
        slotFence[slot] = value;
        slot = (slot + 1) % pt::bk::FramesInFlight;
        slotOpen = false;
    }

    pt::bk::List* BeginList()
    {
        const uint64_t completed = fence->GetCompletedValue();
        Cmd* cmd = nullptr;
        for (auto& c : commands)
            if (c.fence <= completed && (!cmd || c.fence < cmd->fence))
                cmd = &c;

        if (!cmd && commands.size() < MaxCommandLists)
        {
            Cmd c;
            if (pt::bk::Fail(device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, __uuidof(ID3D12CommandAllocator),
                    reinterpret_cast<void**>(&c.allocator)), "CreateCommandAllocator") ||
                pt::bk::Fail(device->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, c.allocator, nullptr,
                    __uuidof(ID3D12GraphicsCommandList4), reinterpret_cast<void**>(&c.list)), "CreateCommandList"))
            {
                pt::bk::Drop(c.allocator);
                return nullptr;
            }
            c.list->SetName(L"EnhancedSCCT path tracer");   // for DRED (pt::Device::ReportRemoval)
            c.list->Close();
            commands.push_back(c);
            cmd = &commands.back();
        }
        if (!cmd)
        {
            auto oldest = std::min_element(commands.begin(), commands.end(), [](const Cmd& a, const Cmd& b) { return a.fence < b.fence; });
            if (!WaitFence(oldest->fence))
                return nullptr;
            cmd = &*oldest;
        }

        if (pt::bk::Fail(cmd->allocator->Reset(), "CommandAllocator::Reset") ||
            pt::bk::Fail(cmd->list->Reset(cmd->allocator, nullptr), "CommandList::Reset"))
            return nullptr;

        open = cmd;
        ID3D12DescriptorHeap* heaps[] = { heap };
        cmd->list->SetDescriptorHeaps(1, heaps);
        // Lists of separate submissions share the arenas, scratch and TLAS
        pt::bk::UavBarrier(cmd->list);
        return cmd->list;
    }

    // 0 on failure
    uint64_t Submit()
    {
        Cmd* cmd = open;
        open = nullptr;
        if (!cmd || pt::bk::Fail(cmd->list->Close(), "CommandList::Close"))
            return 0;

        ID3D12CommandList* lists[] = { cmd->list };
        queue->ExecuteCommandLists(1, lists);
        if (pt::bk::Fail(queue->Signal(fence, fenceValue + 1), "Signal"))
            return 0;
        cmd->fence = ++fenceValue;
        return fenceValue;
    }

    IDirect3DDevice9On12* On12(IDirect3DDevice9* d3d9)
    {
        if (d3d9 == on12Device)
            return on12;

        IDirect3DDevice9On12* found = nullptr;
        if (FAILED(d3d9->QueryInterface(__uuidof(IDirect3DDevice9On12), reinterpret_cast<void**>(&found))) || !found)
            return nullptr;
        // The interface is a separate object that dies with its last reference; held until OnDeviceRelease
        pt::bk::Drop(on12);
        on12Device = d3d9;
        on12 = found;
        return on12;
    }

    uint32_t ParseUpscalerMode(const std::string& text)
    {
        if (_stricmp(text.c_str(), "fsr") == 0)
            return pt::ipc::Upscaler_FSR;
        if (_stricmp(text.c_str(), "dlss") == 0)
            return pt::ipc::Upscaler_DLSS;
        return pt::ipc::Upscaler_Auto;
    }

    uint32_t ParseQualityMode(const std::string& text)
    {
        if (_stricmp(text.c_str(), "native") == 0 || _stricmp(text.c_str(), "nativeaa") == 0 || _stricmp(text.c_str(), "dlaa") == 0)
            return pt::ipc::Quality_NativeAA;
        if (_stricmp(text.c_str(), "balanced") == 0)
            return pt::ipc::Quality_Balanced;
        if (_stricmp(text.c_str(), "performance") == 0)
            return pt::ipc::Quality_Performance;
        if (_stricmp(text.c_str(), "ultra_performance") == 0 || _stricmp(text.c_str(), "ultraperformance") == 0)
            return pt::ipc::Quality_UltraPerformance;
        return pt::ipc::Quality_Quality;
    }

    pt::bk::Settings ReadSettings()
    {
        pt::bk::Settings s;
        s.bounces        = static_cast<uint32_t>(std::clamp<int32_t>(bPtBounces, 1, 4));
        s.samples        = static_cast<uint32_t>(std::clamp<int32_t>(bPtSamples, 1, 8));
        s.denoise        = bPtDenoiser != 0;
        s.debugView      = static_cast<uint32_t>(std::clamp<int32_t>(bPtDebugView, 0, pt::bk::Debug_Caustics));
        if (pt::MaterialOverrides::SplitViewActive() && s.debugView == pt::bk::Debug_Final)
            s.debugView = pt::bk::Debug_Split;
        s.exposure       = std::clamp(static_cast<float>(fPtExposure), 0.0f, 64.0f);
        s.upscalerMode   = ParseUpscalerMode(sPtUpscaler);
        s.upscaleQuality = ParseQualityMode(sPtQuality);
        s.sharpness      = std::clamp(static_cast<float>(fPtSharpness), 0.0f, 1.0f);
        s.sky            = bPtSky != 0;
        return s;
    }

    bool Init()
    {
        device = pt::Device::D3D12();
        queue = pt::Device::Queue();
        if (!device || !queue)
            return false;

        D3D12_DESCRIPTOR_HEAP_DESC heapDesc{};
        heapDesc.Type = D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV;
        heapDesc.NumDescriptors = pt::bk::HeapSize;
        heapDesc.Flags = D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE;
        if (pt::bk::Fail(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, __uuidof(ID3D12Fence), reinterpret_cast<void**>(&fence)), "CreateFence") ||
            pt::bk::Fail(device->CreateDescriptorHeap(&heapDesc, __uuidof(ID3D12DescriptorHeap), reinterpret_cast<void**>(&heap)), "CreateDescriptorHeap"))
            return false;
        fenceEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);
        increment = device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);

        // Unused texture slots read as zero instead of being undefined
        D3D12_SHADER_RESOURCE_VIEW_DESC nullSrv{};
        nullSrv.Format = DXGI_FORMAT_R8G8B8A8_UNORM;
        nullSrv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
        nullSrv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
        nullSrv.Texture2D.MipLevels = 1;
        for (uint32_t i = 0; i < pt::bk::MaxTextures; i++)
            device->CreateShaderResourceView(nullptr, &nullSrv, pt::bk::CpuHandle(pt::bk::TextureBase + i));

        pt::bk::LogAddressSpace("before the path tracer");
        if (!pt::bk::RenderInit())
            return false;
        pt::bk::LogAddressSpace("with its pipelines");
        if (!pt::bk::SceneInit())
            return false;
        pt::bk::LogAddressSpace("with its scene buffers");

        spdlog::info("PathTracing: backend ready");
        return true;
    }

    // The texture the scene colour surface is level 0 of, or the surface itself when it stands alone. 9On12
    // crashes when asked to unwrap the level surface of a texture.
    ID3D12Resource* UnwrapSurface(pt::bk::List* list, pt::bk::Unwrapper& unwrapper, IDirect3DSurface9* target,
        IDirect3DTexture9*& container, D3D12_RESOURCE_STATES state)
    {
        if (SUCCEEDED(target->GetContainer(__uuidof(IDirect3DTexture9), reinterpret_cast<void**>(&container))) && container)
            return unwrapper.Get(list, container, state);
        container = nullptr;
        return unwrapper.Get(list, target, state);
    }

    DXGI_FORMAT RenderTargetFormat(DXGI_FORMAT format)
    {
        switch (format)
        {
        case DXGI_FORMAT_B8G8R8A8_TYPELESS:
        case DXGI_FORMAT_B8G8R8A8_UNORM_SRGB:    return DXGI_FORMAT_B8G8R8A8_UNORM;
        case DXGI_FORMAT_B8G8R8X8_TYPELESS:
        case DXGI_FORMAT_B8G8R8X8_UNORM_SRGB:    return DXGI_FORMAT_B8G8R8X8_UNORM;
        case DXGI_FORMAT_R8G8B8A8_TYPELESS:
        case DXGI_FORMAT_R8G8B8A8_UNORM_SRGB:    return DXGI_FORMAT_R8G8B8A8_UNORM;
        case DXGI_FORMAT_R16G16B16A16_TYPELESS:  return DXGI_FORMAT_R16G16B16A16_FLOAT;
        case DXGI_FORMAT_R10G10B10A2_TYPELESS:   return DXGI_FORMAT_R10G10B10A2_UNORM;
        default:                                 return format;
        }
    }

    float HalfToFloat(uint16_t h)
    {
        const uint32_t sign = (h >> 15) & 1;
        const uint32_t exponent = (h >> 10) & 0x1F;
        const uint32_t mantissa = h & 0x3FF;
        float value;
        if (exponent == 0)
            value = std::ldexp(static_cast<float>(mantissa), -24);
        else if (exponent == 31)
            value = mantissa ? 0.0f : 65504.0f;
        else
            value = std::ldexp(static_cast<float>(mantissa | 0x400), static_cast<int>(exponent) - 25);
        return sign ? -value : value;
    }

    uint8_t ToByte(float v)
    {
        return static_cast<uint8_t>(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f);
    }

    // One pixel of the readback as B, G, R
    void PixelBgr(const uint8_t* p, DXGI_FORMAT format, uint8_t* out)
    {
        switch (format)
        {
        case DXGI_FORMAT_R8G8B8A8_UNORM:
            out[0] = p[2]; out[1] = p[1]; out[2] = p[0];
            break;
        case DXGI_FORMAT_R16G16B16A16_FLOAT:
        {
            uint16_t h[3];
            memcpy(h, p, sizeof(h));
            out[0] = ToByte(HalfToFloat(h[2])); out[1] = ToByte(HalfToFloat(h[1])); out[2] = ToByte(HalfToFloat(h[0]));
            break;
        }
        case DXGI_FORMAT_R10G10B10A2_UNORM:
        {
            uint32_t v;
            memcpy(&v, p, 4);
            out[0] = static_cast<uint8_t>(((v >> 20) & 0x3FF) >> 2);
            out[1] = static_cast<uint8_t>(((v >> 10) & 0x3FF) >> 2);
            out[2] = static_cast<uint8_t>((v & 0x3FF) >> 2);
            break;
        }
        default:   // B8G8R8A8 / B8G8R8X8
            out[0] = p[0]; out[1] = p[1]; out[2] = p[2];
            break;
        }
    }

    void WriteBmp(const Readback& shot, const std::filesystem::path& path)
    {
        const auto& footprint = shot.footprint;
        const DXGI_FORMAT format = shot.format;
        void* data = nullptr;
        if (FAILED(shot.buffer.resource->Map(0, nullptr, &data)))
            return;

        const uint32_t w = footprint.Footprint.Width;
        const uint32_t h = footprint.Footprint.Height;
        const uint32_t bpp = format == DXGI_FORMAT_R16G16B16A16_FLOAT ? 8 : 4;
        const uint32_t rowBytes = (w * 3 + 3) & ~3u;
        std::vector<uint8_t> pixels(static_cast<size_t>(rowBytes) * h);
        for (uint32_t y = 0; y < h; y++)
        {
            const uint8_t* src = static_cast<uint8_t*>(data) + footprint.Offset + static_cast<size_t>(y) * footprint.Footprint.RowPitch;
            uint8_t* dst = pixels.data() + static_cast<size_t>(h - 1 - y) * rowBytes;
            for (uint32_t x = 0; x < w; x++)
                PixelBgr(src + x * bpp, format, dst + x * 3);
        }
        shot.buffer.resource->Unmap(0, nullptr);

        BITMAPFILEHEADER file{};
        BITMAPINFOHEADER info{};
        file.bfType = 0x4D42;
        file.bfOffBits = sizeof(file) + sizeof(info);
        file.bfSize = file.bfOffBits + static_cast<DWORD>(pixels.size());
        info.biSize = sizeof(info);
        info.biWidth = static_cast<LONG>(w);
        info.biHeight = static_cast<LONG>(h);
        info.biPlanes = 1;
        info.biBitCount = 24;
        info.biCompression = BI_RGB;

        std::ofstream out(path, std::ios::binary);
        out.write(reinterpret_cast<const char*>(&file), sizeof(file));
        out.write(reinterpret_cast<const char*>(&info), sizeof(info));
        out.write(reinterpret_cast<const char*>(pixels.data()), static_cast<std::streamsize>(pixels.size()));
        spdlog::info("PathTracing: wrote {} ({}x{}, DXGI format {})", path.string(), w, h, static_cast<int>(format));
    }

    // Records a copy of the target into the shot's readback buffer; false when the target cannot be read back. The
    // source is left in COPY_SOURCE (or RESOLVE_SOURCE) state in the unwrapper.
    bool RecordDump(pt::bk::List* list, pt::bk::Unwrapper& unwrapper, IDirect3DResource9* source, ID3D12Resource* target,
        DXGI_FORMAT format, Readback& shot)
    {
        shot.recorded = false;
        shot.format = format;
        auto& footprint = shot.footprint;
        D3D12_RESOURCE_DESC desc = target->GetDesc();
        desc.MipLevels = 1;
        desc.Format = format;
        ID3D12Resource* copySource = target;

        // A multisampled target is resolved into a temporary texture first
        if (desc.SampleDesc.Count > 1)
        {
            desc.SampleDesc = { 1, 0 };
            desc.Flags = D3D12_RESOURCE_FLAG_NONE;
            desc.Alignment = 0;
            desc.Layout = D3D12_TEXTURE_LAYOUT_UNKNOWN;
            D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
            ID3D12Resource* resolved = nullptr;
            if (FAILED(device->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_RESOLVE_DEST, nullptr,
                    __uuidof(ID3D12Resource), reinterpret_cast<void**>(&resolved))))
                return false;
            unwrapper.Get(list, source, D3D12_RESOURCE_STATE_RESOLVE_SOURCE);
            list->ResolveSubresource(resolved, 0, target, 0, format);
            pt::bk::Transition(list, resolved, D3D12_RESOURCE_STATE_RESOLVE_DEST, D3D12_RESOURCE_STATE_COPY_SOURCE);
            pt::bk::DeferRelease(resolved);
            copySource = resolved;
        }
        else
        {
            unwrapper.Get(list, source, D3D12_RESOURCE_STATE_COPY_SOURCE);
        }

        uint64_t total = 0;
        device->GetCopyableFootprints(&desc, 0, 1, 0, &footprint, nullptr, nullptr, &total);
        pt::bk::Release(shot.buffer);
        if (!pt::bk::CreateBuffer(shot.buffer, total, D3D12_HEAP_TYPE_READBACK, D3D12_RESOURCE_FLAG_NONE, "readback"))
            return false;

        D3D12_TEXTURE_COPY_LOCATION dst{ shot.buffer.resource, D3D12_TEXTURE_COPY_TYPE_PLACED_FOOTPRINT };
        dst.PlacedFootprint = footprint;
        D3D12_TEXTURE_COPY_LOCATION src{ copySource, D3D12_TEXTURE_COPY_TYPE_SUBRESOURCE_INDEX };
        src.SubresourceIndex = 0;
        list->CopyTextureRegion(&dst, 0, 0, 0, &src, nullptr);
        shot.recorded = true;
        return true;
    }

    void WriteShots(bool hotkey)
    {
        static constexpr const char* FrameNames[ShotCount] = { "pt_frame.bmp", "pt_frame_orig.bmp", "pt_frame_albedo.bmp",
            "pt_frame_reflection.bmp", "pt_frame_effects.bmp", "pt_frame_unlit.bmp", "pt_frame_normal.bmp", "pt_frame_specular.bmp",
            "pt_frame_final.bmp" };
        static constexpr const char* HotkeyNames[ShotCount] = { "pt_dump_pt.bmp", "pt_dump_orig.bmp", "pt_dump_albedo.bmp",
            "pt_dump_reflection.bmp", "pt_dump_effects.bmp", "pt_dump_unlit.bmp", "pt_dump_normal.bmp", "pt_dump_specular.bmp",
            "pt_dump_final.bmp" };
        for (uint32_t i = 0; i < ShotCount; ++i)
        {
            if (shots[i].recorded)
                WriteBmp(shots[i], sAsiPath / (hotkey ? HotkeyNames[i] : FrameNames[i]));
            shots[i].recorded = false;
            // A readback buffer takes about 30 MB of the 32-bit address space: none is kept between screenshots
            if (shots[i].buffer.resource)
                pt::bk::Release(shots[i].buffer);
        }
        pt::bk::LogAddressSpace("after screenshots");
    }

    bool TargetRect(const pt::Frame& frame, IDirect3DSurface9* target, pt::bk::Rect& rect)
    {
        D3DSURFACE_DESC desc{};
        if (FAILED(target->GetDesc(&desc)))
            return false;

        const auto& camera = frame.camera;
        if (camera.valid && camera.width > 0 && camera.height > 0)
        {
            rect.x = std::min(camera.x, desc.Width);
            rect.y = std::min(camera.y, desc.Height);
            rect.width = std::min(camera.width, desc.Width - rect.x);
            rect.height = std::min(camera.height, desc.Height - rect.y);
            return rect.width > 0 && rect.height > 0;
        }
        return false;
    }
}

// The 32-bit process's address space: what is free (and its largest piece, which a big allocation needs whole), what is
// in use by kind, and the largest allocations. The game, D3D9On12, the driver and the backend share it.
void pt::bk::LogAddressSpace(const char* when)
{
    struct Allocation { uintptr_t base; size_t size; DWORD type; bool reserved; };
    std::vector<Allocation> allocations;
    size_t freeTotal = 0, largestFree = 0, bigFree = 0, image = 0, mapped = 0, committed = 0, reserved = 0;
    SYSTEM_INFO si{};
    GetSystemInfo(&si);
    auto at = reinterpret_cast<uintptr_t>(si.lpMinimumApplicationAddress);
    const auto end = reinterpret_cast<uintptr_t>(si.lpMaximumApplicationAddress);
    MEMORY_BASIC_INFORMATION info{};
    while (at < end && VirtualQuery(reinterpret_cast<const void*>(at), &info, sizeof(info)) && info.RegionSize)
    {
        const size_t size = info.RegionSize;
        if (info.State == MEM_FREE)
        {
            freeTotal += size;
            largestFree = std::max(largestFree, size);
            bigFree += size >= (64u << 20) ? 1 : 0;
        }
        else
        {
            if (info.State == MEM_RESERVE)
                reserved += size;
            else if (info.Type == MEM_IMAGE)
                image += size;
            else if (info.Type == MEM_MAPPED)
                mapped += size;
            else
                committed += size;
            const auto base = reinterpret_cast<uintptr_t>(info.AllocationBase);
            if (!allocations.empty() && allocations.back().base == base)
            {
                allocations.back().size += size;
                allocations.back().reserved |= info.State == MEM_RESERVE;
            }
            else
                allocations.push_back({ base, size, info.Type, info.State == MEM_RESERVE });
        }
        at += size;
    }
    std::sort(allocations.begin(), allocations.end(), [](const Allocation& a, const Allocation& b) { return a.size > b.size; });
    std::string largest;
    for (size_t i = 0; i < std::min<size_t>(allocations.size(), 12); ++i)
    {
        const auto& a = allocations[i];
        largest += fmt::format(" {:x}:{}MB{}", a.base, a.size >> 20,
            a.type == MEM_IMAGE ? "i" : a.type == MEM_MAPPED ? "m" : a.reserved ? "r" : "p");
    }
    spdlog::info("PathTracing: address space {}: free {}MB (largest {}MB, {} pieces of 64MB+), images {}MB, mapped {}MB, "
        "private {}MB, reserved {}MB; largest allocations (i image, m mapped, p private, r with reserved):{}", when,
        freeTotal >> 20, largestFree >> 20, bigFree, image >> 20, mapped >> 20, committed >> 20, reserved >> 20, largest);
}

ID3D12Device5* pt::bk::Dev()
{
    return device;
}

uint32_t pt::bk::Slot()
{
    return slot;
}

bool pt::bk::Fail(HRESULT hr, const char* what)
{
    if (SUCCEEDED(hr))
        return false;

    if (!disabled)
    {
        const HRESULT removed = device ? device->GetDeviceRemovedReason() : S_OK;
        spdlog::error("PathTracing: {} failed ({:08X}, device removed reason {:08X}); path tracing off for this session",
            what, static_cast<uint32_t>(hr), static_cast<uint32_t>(removed));
        pt::Device::ReportRemoval(what);
    }
    disabled = true;
    return true;
}

bool pt::bk::CreateBuffer(Buffer& buffer, uint64_t size, D3D12_HEAP_TYPE heapType, D3D12_RESOURCE_FLAGS flags, const char* name,
    D3D12_RESOURCE_STATES initial)
{
    D3D12_HEAP_PROPERTIES props{ heapType };
    D3D12_RESOURCE_DESC desc{};
    desc.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
    desc.Width = (std::max<uint64_t>(size, 1) + 255) & ~255ull;
    desc.Height = 1;
    desc.DepthOrArraySize = 1;
    desc.MipLevels = 1;
    desc.SampleDesc.Count = 1;
    desc.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
    desc.Flags = flags;

    D3D12_RESOURCE_STATES state = initial;
    if (heapType == D3D12_HEAP_TYPE_UPLOAD)
        state = D3D12_RESOURCE_STATE_GENERIC_READ;
    else if (heapType == D3D12_HEAP_TYPE_READBACK)
        state = D3D12_RESOURCE_STATE_COPY_DEST;

    const HRESULT hr = device->CreateCommittedResource(&props, D3D12_HEAP_FLAG_NONE, &desc, state, nullptr,
        __uuidof(ID3D12Resource), reinterpret_cast<void**>(&buffer.resource));
    if (FAILED(hr))
    {
        spdlog::error("PathTracing: {} buffer of {} bytes failed ({:08X})", name, size, static_cast<uint32_t>(hr));
        LogAddressSpace("at the failure");
        Fail(hr, "CreateCommittedResource");
        return false;
    }

    // Its name for DRED's page fault report (pt::Device::ReportRemoval)
    if (name)
    {
        wchar_t wide[96] = {};
        MultiByteToWideChar(CP_UTF8, 0, name, -1, wide, static_cast<int>(std::size(wide)) - 1);
        buffer.resource->SetName(wide);
    }
    buffer.size = desc.Width;
    buffer.state = state;
    buffer.mapped = nullptr;
    if (heapType == D3D12_HEAP_TYPE_UPLOAD)
    {
        void* mapped = nullptr;
        if (Fail(buffer.resource->Map(0, nullptr, &mapped), "Map"))
            return false;
        buffer.mapped = static_cast<uint8_t*>(mapped);
    }
    return true;
}

void pt::bk::DeferRelease(IUnknown* object, uint32_t freedTextureSlot)
{
    if (!object && freedTextureSlot == NoTexture)
        return;
    // Anything recorded so far completes by the next signal
    deferred.push_back({ fenceValue + 1, object, freedTextureSlot });
}

void pt::bk::Release(Buffer& buffer)
{
    DeferRelease(buffer.resource);
    buffer = {};
}

void pt::bk::Transition(List* list, ID3D12Resource* resource, D3D12_RESOURCE_STATES before, D3D12_RESOURCE_STATES after)
{
    if (before == after)
        return;
    D3D12_RESOURCE_BARRIER barrier{};
    barrier.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
    barrier.Transition.pResource = resource;
    barrier.Transition.Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES;
    barrier.Transition.StateBefore = before;
    barrier.Transition.StateAfter = after;
    list->ResourceBarrier(1, &barrier);
}

void pt::bk::Transition(List* list, Buffer& buffer, D3D12_RESOURCE_STATES after)
{
    Transition(list, buffer.resource, buffer.state, after);
    buffer.state = after;
}

void pt::bk::UavBarrier(List* list)
{
    D3D12_RESOURCE_BARRIER barrier{};
    barrier.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
    list->ResourceBarrier(1, &barrier);
}

D3D12_CPU_DESCRIPTOR_HANDLE pt::bk::CpuHandle(uint32_t index)
{
    D3D12_CPU_DESCRIPTOR_HANDLE handle = heap->GetCPUDescriptorHandleForHeapStart();
    handle.ptr += static_cast<SIZE_T>(index) * increment;
    return handle;
}

D3D12_GPU_DESCRIPTOR_HANDLE pt::bk::GpuHandle(uint32_t index)
{
    D3D12_GPU_DESCRIPTOR_HANDLE handle = heap->GetGPUDescriptorHandleForHeapStart();
    handle.ptr += static_cast<UINT64>(index) * increment;
    return handle;
}

ID3D12DescriptorHeap* pt::bk::Heap()
{
    return heap;
}

bool pt::bk::WaitForSubmissions()
{
    return WaitFence(fenceValue);
}

void pt::bk::WaitIdle()
{
    if (!fence || !queue)
        return;
    if (SUCCEEDED(queue->Signal(fence, fenceValue + 1)))
        WaitFence(++fenceValue);
    ProcessDeferred(true);
}

pt::bk::Unwrapper::~Unwrapper()
{
    Return(0);
}

ID3D12Resource* pt::bk::Unwrapper::Get(List* list, IDirect3DResource9* resource, D3D12_RESOURCE_STATES state)
{
    if (!resource)
        return nullptr;

    auto it = std::find_if(items.begin(), items.end(), [&](const Item& item) { return item.d3d9 == resource; });
    if (it == items.end())
    {
        ID3D12Resource* d3d12 = nullptr;
        const HRESULT hr = on12->UnwrapUnderlyingResource(resource, queue, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&d3d12));
        if (FAILED(hr) || !d3d12)
        {
            const uint32_t bit = 1u << (static_cast<uint32_t>(resource->GetType()) & 31);
            if (!(unwrapLogged & bit))
                spdlog::info("PathTracing: UnwrapUnderlyingResource refused a resource of type {} ({:08X})",
                    static_cast<int>(resource->GetType()), static_cast<uint32_t>(hr));
            unwrapLogged |= bit;
            return nullptr;
        }

        D3D12_HEAP_PROPERTIES props{};
        D3D12_HEAP_FLAGS flags{};
        const bool upload = SUCCEEDED(d3d12->GetHeapProperties(&props, &flags)) &&
            (props.Type == D3D12_HEAP_TYPE_UPLOAD || props.Type == D3D12_HEAP_TYPE_READBACK);
        items.push_back({ resource, d3d12, D3D12_RESOURCE_STATE_COMMON, upload });
        it = items.end() - 1;
    }

    if (!it->upload && it->state != state)
    {
        Transition(list, it->d3d12, it->state, state);
        it->state = state;
    }
    return it->d3d12;
}

void pt::bk::Unwrapper::Restore(List* list)
{
    for (auto& item : items)
    {
        if (!item.upload && item.state != D3D12_RESOURCE_STATE_COMMON)
        {
            Transition(list, item.d3d12, item.state, D3D12_RESOURCE_STATE_COMMON);
            item.state = D3D12_RESOURCE_STATE_COMMON;
        }
    }
}

void pt::bk::Unwrapper::Return(uint64_t value)
{
    for (auto& item : items)
    {
        if (value)
            on12->ReturnUnderlyingResource(item.d3d9, 1, &value, &fence);
        else
            on12->ReturnUnderlyingResource(item.d3d9, 0, nullptr, nullptr);
        item.d3d12->Release();
    }
    items.clear();
}

bool pt::Backend::Ready()
{
    if (disabled)
        return false;
    if (!initialized)
    {
        if (!pt::Device::Active())
            return false;
        initialized = true;
        if (!Init())
        {
            spdlog::error("PathTracing: backend initialisation failed, path tracing off");
            disabled = true;
            return false;
        }
    }
    return true;
}

void pt::Backend::OnDynamicDraw(IDirect3DDevice9* d3d9, const DrawPacket& draw, uint32_t drawIndex, uint64_t frameIndexOverride)
{
    if (!draw.dynamic || !(draw.blend == Blend::Opaque || draw.blend == Blend::Masked || draw.blend == Blend::Translucent ||
            draw.blend == Blend::Decal) || !d3d9 || !Ready())
        return;
    const Timing::Span span(Timing::Cpu_Dynamic);
    auto on12Device = On12(d3d9);
    if (!on12Device)
        return;

    if (!BeginSlot())
        return;
    bk::List* list = BeginList();
    if (!list)
        return;

    const uint64_t targetFrame = (frameIndexOverride != UINT64_MAX) ? frameIndexOverride : Capture::Current().index;
    bk::Unwrapper unwrapper(on12Device);
    bk::SceneDynamicDraw(list, unwrapper, draw, drawIndex, targetFrame);
    unwrapper.Restore(list);
    unwrapper.Return(Submit());
}

bool pt::Backend::RenderAndComposite(IDirect3DDevice9* d3d9, const Frame& frame, IDirect3DSurface9* target, bool useSceneDepth,
    const Raster::Layers& raster)
{
    const Timing::Span span(Timing::Cpu_Render);
    if (!d3d9 || !target || !Ready())
        return false;
    if (addressLogIn && --addressLogIn == 0)
        bk::LogAddressSpace("a level in");

    const bk::Settings settings = ReadSettings();
    bk::Rect rect{};
    auto on12Device = On12(d3d9);
    if (!on12Device || !TargetRect(frame, target, rect))
        return false;

    if (!BeginSlot())
        return false;

    // Submission 1: Build scene acceleration structures and run 3-pass ray tracing into shared G-buffer & signal textures
    bk::List* traceList = BeginList();
    if (!traceList)
        return false;

    bk::SceneBindings scene;
    bool ok = false;
    uint64_t traceSubmitted = 0;
    {
        bk::Unwrapper traceUnwrapper(on12Device);
        constexpr auto read = D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        bk::RasterSurface surface{ traceUnwrapper.Get(traceList, raster.albedo, read),
            traceUnwrapper.Get(traceList, raster.reflection, read), traceUnwrapper.Get(traceList, raster.normal, read),
            traceUnwrapper.Get(traceList, raster.specular, read), traceUnwrapper.Get(traceList, raster.ambient, read),
            traceUnwrapper.Get(traceList, raster.receiver, read), traceUnwrapper.Get(traceList, raster.vertexNormal, read),
            traceUnwrapper.Get(traceList, raster.omniFalloff, read), traceUnwrapper.Get(traceList, raster.gameSpecular, read),
            traceUnwrapper.Get(traceList, raster.rainNormal, read),
            traceUnwrapper.Get(traceList, raster.reflectionNormal, read) };
        bk::TimeStamp(traceList, bk::Stamp_Begin);
        {
            const Timing::Span sceneSpan(Timing::Cpu_Scene);
            ok = bk::SceneBuild(traceList, traceUnwrapper, frame, scene, d3d9);
        }
        bk::TimeStamp(traceList, bk::Stamp_Scene);
        if (!bk::SceneWriteReceivers(raster.receiverLights))
            surface.receiver = nullptr;
        ok = ok &&
             bk::RenderTrace(traceList, frame, scene, settings, rect, frame.levelChanged || pt::MaterialOverrides::ConsumeHistoryReset(),
                 surface);
        traceUnwrapper.Restore(traceList);
        traceSubmitted = Submit();
        traceUnwrapper.Return(traceSubmitted);
    }
    if (!ok || traceSubmitted == 0)
    {
        EndSlot(traceSubmitted);
        return false;
    }

    // Cross-process zero-copy reconstruction (AMD FSR Ray Regeneration + FSR 4 / NVIDIA DLSS-RR + DLSS)
    bool reconstructed = false;
    {
        const Timing::Span reconstructSpan(Timing::Cpu_Reconstruct);
        reconstructed = bk::RenderReconstruct(queue);
    }
    if (!reconstructed)
    {
        EndSlot(traceSubmitted);
        return false;
    }

    // Submission 2: Composite reconstructed HDR output into SCCT's scene colour target
    bk::List* compList = BeginList();
    if (!compList)
    {
        EndSlot(traceSubmitted);
        return false;
    }

    bk::Unwrapper compUnwrapper(on12Device);
    IDirect3DSurface9* depth = nullptr;
    IDirect3DTexture9* depthContainer = nullptr;
    bk::CompositeSources sources;
    D3DVIEWPORT9 viewport{};
    if (useSceneDepth && SUCCEEDED(d3d9->GetViewport(&viewport)) && SUCCEEDED(d3d9->GetDepthStencilSurface(&depth)) && depth)
    {
        sources.depth = UnwrapSurface(compList, compUnwrapper, depth, depthContainer, D3D12_RESOURCE_STATE_DEPTH_READ);
        const auto& p = frame.camera.viewToClip.m;
        const float range = viewport.MaxZ - viewport.MinZ;
        sources.depthProjection = { p[2][2] * range + p[2][3] * viewport.MinZ, p[3][2] * range + p[3][3] * viewport.MinZ,
            p[2][3], p[3][3] };
    }

    IDirect3DTexture9* container = nullptr;
    ID3D12Resource* target12 = (!useSceneDepth || sources.depth)
        ? UnwrapSurface(compList, compUnwrapper, target, container, D3D12_RESOURCE_STATE_RENDER_TARGET)
        : nullptr;
    IDirect3DResource9* targetSource = container ? static_cast<IDirect3DResource9*>(container) : target;
    DXGI_FORMAT format = DXGI_FORMAT_UNKNOWN;
    const bool hotkeyDump = pt::MaterialOverrides::ConsumeDumpRequest();
    const bool dump = hotkeyDump || ++composites == static_cast<uint32_t>(std::max<int32_t>(bPtDumpFrame, 0));
    if (target12)
    {
        const D3D12_RESOURCE_DESC desc = target12->GetDesc();
        format = RenderTargetFormat(desc.Format);
        if (dump)
        {
            // The game's own opaque image, before the traced one replaces it
            RecordDump(compList, compUnwrapper, targetSource, target12, format, shots[Shot_Original]);
            compUnwrapper.Get(compList, targetSource, D3D12_RESOURCE_STATE_RENDER_TARGET);
            const std::pair<IDirect3DTexture9*, Shot> layers[]{ { raster.albedo, Shot_Albedo },
                { raster.reflection, Shot_Reflection }, { raster.effects, Shot_Effects }, { raster.unlit, Shot_Unlit },
                { raster.normal, Shot_Normal }, { raster.specular, Shot_Specular } };
            for (const auto& [layer, shot] : layers)
                if (ID3D12Resource* layer12 = compUnwrapper.Get(compList, layer, D3D12_RESOURCE_STATE_COPY_SOURCE))
                    RecordDump(compList, compUnwrapper, layer, layer12, RenderTargetFormat(layer12->GetDesc().Format), shots[shot]);
        }
        constexpr auto read = D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE;
        sources.albedo = compUnwrapper.Get(compList, raster.albedo, read);
        sources.effects = compUnwrapper.Get(compList, raster.effects, read);
        sources.unlit = compUnwrapper.Get(compList, raster.unlit, read);
        if (!targetLogged)
            spdlog::info("PathTracing: scene colour target {}x{} DXGI format {} samples {}, view {}x{} at {},{}",
                desc.Width, desc.Height, static_cast<int>(desc.Format), desc.SampleDesc.Count, rect.width, rect.height, rect.x, rect.y);
        targetLogged = true;
        bk::TimeStamp(compList, bk::Stamp_CompositeBegin);
        ok = (desc.Flags & D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET) &&
            bk::Composite(compList, target12, format, rect, settings, sources, frame);
        bk::TimeStamp(compList, bk::Stamp_CompositeEnd);
        bk::TimingResolve(compList);
    }
    else
    {
        ok = false;
    }

    if (dump && ok)
        RecordDump(compList, compUnwrapper, targetSource, target12, format, shots[Shot_Traced]);

    compUnwrapper.Restore(compList);
    const uint64_t submitted = Submit();
    compUnwrapper.Return(submitted);
    EndSlot(submitted ? submitted : traceSubmitted);
    if (ok && submitted != 0)
        Timing::FrameTraced();
    if (container)
        container->Release();
    bk::Drop(depthContainer);
    bk::Drop(depth);

    finalShotPending = dump && ok && submitted;
    finalShotHotkey = hotkeyDump;
    if (dump && submitted && WaitFence(submitted))
        WriteShots(hotkeyDump);
    else if (dump)
        for (auto& shot : shots)
            shot.recorded = false;

    return ok && submitted != 0 && !disabled;
}

void pt::Backend::DumpFinal(IDirect3DDevice9* d3d9, IDirect3DSurface9* target)
{
    if (!std::exchange(finalShotPending, false) || !d3d9 || !target || !Ready())
        return;
    auto on12Device = On12(d3d9);
    bk::List* list = on12Device ? BeginList() : nullptr;
    if (!list)
        return;
    bk::Unwrapper unwrapper(on12Device);
    IDirect3DTexture9* container = nullptr;
    ID3D12Resource* target12 = UnwrapSurface(list, unwrapper, target, container, D3D12_RESOURCE_STATE_COPY_SOURCE);
    IDirect3DResource9* source = container ? static_cast<IDirect3DResource9*>(container) : target;
    if (target12)
        RecordDump(list, unwrapper, source, target12, RenderTargetFormat(target12->GetDesc().Format), shots[Shot_Final]);
    unwrapper.Restore(list);
    const uint64_t submitted = Submit();
    unwrapper.Return(submitted);
    if (container)
        container->Release();
    if (submitted && WaitFence(submitted))
        WriteShots(finalShotHotkey);
    shots[Shot_Final].recorded = false;
}

bool pt::Backend::Preparing(float& progress, std::string& status)
{
    // In the order they finish after a load: relief maps and loose sets first (the virtual geometry reads the relief)
    if (const uint32_t maps = bk::ReliefMapsPending(); maps > 0)
    {
        progress = 0.1f;
        status = fmt::format("Building relief maps ({} left)", maps);
        return true;
    }
    if (const uint32_t loose = bk::LoosePending(); loose > 0)
    {
        progress = 0.2f;
        status = fmt::format("Loading materials ({} left)", loose);
        return true;
    }
    if (bk::VirtualGeometryEnabled())
    {
        float vg = 0.0f;
        if (bk::VirtualGeometryPreparing(vg, status))
        {
            progress = 0.25f + 0.75f * vg;
            return true;
        }
    }
    progress = 1.0f;
    status.clear();
    return false;
}

bool pt::Backend::VirtualGeometryHolding(float& progress, std::string& status)
{
    return bk::VirtualGeometryEnabled() && bk::VirtualGeometryHolding(progress, status);
}

void pt::Backend::CompositeGlassOverSky(IDirect3DDevice9* d3d9, const Frame& frame, IDirect3DSurface9* target)
{
    const Timing::Span span(Timing::Cpu_GlassOverSky);
    // Traced glass, or the volumetric fog over the sky zone; the game's own glass needs nothing over the sky
    if (!d3d9 || !target || !Ready() || (Capture::GameDrawsTranslucency() && !bk::FogActive()))
        return;
    const bk::Settings settings = ReadSettings();
    bk::Rect rect{};
    auto on12Device = On12(d3d9);
    if (!on12Device || !TargetRect(frame, target, rect))
        return;
    bk::List* list = BeginList();
    if (!list)
        return;

    bk::Unwrapper unwrapper(on12Device);
    IDirect3DSurface9* depth = nullptr;
    IDirect3DTexture9* depthContainer = nullptr;
    bk::CompositeSources sources;
    D3DVIEWPORT9 viewport{};
    if (SUCCEEDED(d3d9->GetViewport(&viewport)) && SUCCEEDED(d3d9->GetDepthStencilSurface(&depth)) && depth)
    {
        sources.depth = UnwrapSurface(list, unwrapper, depth, depthContainer, D3D12_RESOURCE_STATE_DEPTH_READ);
        const auto& p = frame.camera.viewToClip.m;
        const float range = viewport.MaxZ - viewport.MinZ;
        sources.depthProjection = { p[2][2] * range + p[2][3] * viewport.MinZ, p[3][2] * range + p[3][3] * viewport.MinZ,
            p[2][3], p[3][3] };
    }
    IDirect3DTexture9* container = nullptr;
    ID3D12Resource* target12 = sources.depth
        ? UnwrapSurface(list, unwrapper, target, container, D3D12_RESOURCE_STATE_RENDER_TARGET)
        : nullptr;
    if (target12 && (target12->GetDesc().Flags & D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET))
        bk::Composite(list, target12, RenderTargetFormat(target12->GetDesc().Format), rect, settings, sources, frame, true);

    unwrapper.Restore(list);
    const uint64_t submitted = Submit();
    unwrapper.Return(submitted);
    if (container)
        container->Release();
    bk::Drop(depthContainer);
    bk::Drop(depth);
}

void pt::Backend::OnLevelChanged()
{
    addressLogIn = 300;   // frames: the level's textures and meshes in by then
    if (initialized && !disabled)
        bk::SceneClear();
}

void pt::Backend::OnDeviceReset()
{
    pt::Capture::OnDeviceReset();
    pt::MaterialOverrides::OnDeviceLost();
    if (!initialized || disabled)
        return;
    bk::SceneClear();
    bk::RenderReleaseScreen();
}

void pt::Backend::OnDeviceRelease()
{
    pt::Capture::OnDeviceReset();
    pt::MaterialOverrides::OnDeviceLost();
    if (initialized && !disabled)
    {
        bk::WaitIdle();
        bk::SceneClear();
        bk::RenderShutdown();
        bk::WaitIdle();
    }
    on12Device = nullptr;
    bk::Drop(on12);
}

uint32_t PathTracing_Upscaler()
{
    return ParseUpscalerMode(sPtUpscaler);
}

bool PathTracing_SetUpscaler(uint32_t mode)
{
    static constexpr const char* Names[] = { "auto", "fsr", "dlss" };
    if (mode >= std::size(Names))
        return false;
    auto requested = sPtUpscaler;
    requested.text = Names[mode];
    if (!Config::Write(requested))
        return false;
    sPtUpscaler.text = requested.text;
    spdlog::info("PathTracing: upscaler set to {}", sPtUpscaler.text);
    return true;
}

uint32_t PathTracing_UpscaleQuality()
{
    return ParseQualityMode(sPtQuality);
}

bool PathTracing_SetUpscaleQuality(uint32_t quality)
{
    static constexpr const char* Names[] = { "native", "quality", "balanced", "performance", "ultra_performance" };
    if (quality >= std::size(Names))
        return false;
    auto requested = sPtQuality;
    requested.text = Names[quality];
    if (!Config::Write(requested))
        return false;
    sPtQuality.text = requested.text;
    spdlog::info("PathTracing: upscale quality set to {}", sPtQuality.text);
    return true;
}

uint32_t PathTracing_Bounces()
{
    return static_cast<uint32_t>(std::clamp<int32_t>(bPtBounces, 1, 4));
}

bool PathTracing_SetBounces(uint32_t bounces)
{
    bounces = std::clamp(bounces, 1u, 4u);
    auto requested = bPtBounces;
    requested.value = static_cast<float>(bounces);
    if (!Config::Write(requested))
        return false;
    bPtBounces.value = requested.value;
    spdlog::info("PathTracing: bounces set to {}", bounces);
    return true;
}

bool PathTracing_Denoiser()
{
    return bPtDenoiser != 0;
}

bool PathTracing_SetDenoiser(bool on)
{
    auto requested = bPtDenoiser;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPtDenoiser.value = requested.value;
    spdlog::info("PathTracing: denoiser set to {}", on ? "on" : "off");
    return true;
}

float PathTracing_Sharpness()
{
    return std::clamp(static_cast<float>(fPtSharpness), 0.0f, 1.0f);
}

bool PathTracing_SetSharpness(float sharpness)
{
    sharpness = std::clamp(sharpness, 0.0f, 1.0f);
    auto requested = fPtSharpness;
    requested.value = sharpness;
    if (!Config::Write(requested))
        return false;
    fPtSharpness.value = requested.value;
    spdlog::info("PathTracing: sharpness set to {:.2f}", sharpness);
    return true;
}

bool PathTracing_Relief()
{
    return bPtDisplacement != 0;
}

bool PathTracing_ReliefRunning()
{
    return PathTracing_Enabled() && pt::bk::DisplacementEnabled();
}

bool PathTracing_SetRelief(bool on)
{
    auto requested = bPtDisplacement;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPtDisplacement.value = requested.value;
    spdlog::info("PathTracing: relief {}, from the next start of the game", on ? "on" : "off");
    return true;
}

bool pt::bk::DisplacementEnabled()
{
    // Read once: the scene arenas are sized for it when the backend starts (pt_backend_scene.cpp SceneInit)
    static const bool enabled = bPtDisplacement != 0;
    return enabled;
}

bool pt::bk::VirtualGeometryEnabled()
{
    // Read once: the arenas hold its vertices and indices (pt_backend_scene.cpp SceneInit)
    static const bool enabled = DisplacementEnabled() && bPtVirtualGeometry != 0;
    return enabled;
}

float pt::bk::VirtualGeometryPixels()
{
    return std::clamp(static_cast<float>(fPtVgPixels), 0.5f, 64.0f);
}

bool pt::bk::VirtualGeometrySmooth()
{
    return bPtVgSmooth != 0;
}

bool pt::bk::GameLightLists()
{
    return bPtGameLightLists != 0;
}

bool pt::bk::VirtualGeometryCorners()
{
    return bPtVgCorners != 0;
}

bool pt::bk::VirtualGeometryOutOfViewCoarse()
{
    return bPtVgOutCoarse != 0;
}

bool pt::bk::VirtualGeometryJoin()
{
    return bPtVgJoin != 0;
}

uint32_t pt::bk::VirtualGeometryTriangles()
{
    // Read once, as the arenas are sized for it
    static const uint32_t millions = static_cast<uint32_t>(std::clamp(static_cast<int>(iPtVgTriangles), 1, 24));
    return millions * 1000000u;
}

bool pt::bk::VirtualGeometryNoBoxPasses()
{
    return bPtVgNoBoxPasses != 0;
}

bool pt::bk::VirtualGeometryOwnMarkers()
{
    static const bool own = bPtVgOwnMarkers != 0;
    return own;
}

bool pt::bk::VirtualGeometrySkipCrossing()
{
    return bPtVgSkipCrossing != 0;
}

uint32_t pt::bk::VirtualGeometryProbe()
{
    return VirtualGeometryEnabled() ? static_cast<uint32_t>(static_cast<int>(iPtVgProbe)) & 15u : 0u;
}

uint32_t pt::bk::VirtualGeometrySectionPatches()
{
    return static_cast<uint32_t>(std::clamp(static_cast<int>(iPtVgSectionPatches), 16, 4096));
}

bool pt::bk::ReliefSeamFade()
{
    return bPtReliefSeamFade != 0;
}

bool pt::bk::ReliefCarve()
{
    return bPtReliefCarve != 0;
}

bool pt::bk::GlassShadows()
{
    return bPtGlassShadows != 0;
}

float pt::bk::DisplacementPixels()
{
    return std::clamp(static_cast<float>(fPtDisplacementPixels), 0.25f, 64.0f);
}
