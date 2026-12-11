#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "pathtracing.hpp"
#include "pt_device.hpp"
#include "pt_hdr_output.hpp"

#include <d3d12.h>
#include <d3d9on12.h>
#include <dxgi1_6.h>
#include <fstream>

#include "pt_hdr_shaders.h"

// HDR10 output under path tracing. The game's D3D9 device presents an 8-bit sRGB frame, which Windows shows at its SDR
// brightness. With PathTracingHdr, at the device's Present (after everything the game and the loading screen's hold drew),
// that frame is mapped to paper white and, where the traced scene held more than the game's white, the rest of it is
// added back (hdr_output.hlsl). The result is shown in BT.2020 / PQ through a flip-model swap chain on our D3D12 queue,
// in a child window that covers the game's client area and lets the mouse through. The game's own Present still runs
// under it and paces the frames.
//
// The highlights come from the scene colour target as the main view ends (SceneDone): composite.hlsl wrote the traced
// image there in its gamma-HDR encoding. The game's final pass (with its tone mapping, which path tracing turns on) makes
// the frame as that scene times an exposure it adapts plus the bloom, and the back buffer clips it at 1; its exposure and
// bloom are taken at that draw (PathTracing_HdrFinalInputs, glow_resolution.cpp) and the shader rebuilds what was
// clipped. Pixels the HUD or a menu drew on keep the game's frame at their own brightness: the back buffer is copied as
// the page stack starts (PathTracing_HdrBeforeUi), and what differs from it at Present was drawn by them.
//
// Only in a window or borderless (the child window cannot cover an exclusive full screen), and only while the display
// the game is on is in HDR mode (Windows' setting; this never changes it). Elsewhere, and with the original renderer, the
// game's frame shows as before.
//
// The Enhanced tab's HDR page (enhanced_hdr.cpp) shows its values here while it is on top (PathTracing_HdrPreview),
// saved or not, with a calibration box for the peak.

static Config::Value bPtHdr("Graphics", "PathTracingHdr", 0);
// Nits of the brightest highlight; 0: what the display reports
static Config::Value nPtHdrPeak("Graphics", "PathTracingHdrPeakNits", 0);
// Nits of the game's white; 0: Windows' SDR content brightness for that display, so the game looks as it did in SDR
static Config::Value nPtHdrPaperWhite("Graphics", "PathTracingHdrPaperWhite", 0);
// Nits of the HUD's and the menus' white; 0: the scene's
static Config::Value nPtHdrUiNits("Graphics", "PathTracingHdrUiNits", 0);
// How much of what the game's frame clipped comes back as highlights: 0 none (the frame as in SDR), 1 all
static Config::Float fPtHdrHighlights("Graphics", "PathTracingHdrHighlights", 1.0f);
// 1: the game's frame decoded with gamma 2.2; 0: with the sRGB curve, as Windows shows SDR in HDR mode
static Config::Value bPtHdrGamma22("Graphics", "PathTracingHdrGamma22", 0);
// Test bits: 1 shows red where the HUD or a menu drew and green where a highlight was added; 2 writes pt_dump_hdr.bmp
// (the PQ signal, 8 bit) at the 300th traced HDR frame
static Config::Value bPtHdrDebug("Graphics", "PathTracingHdrDebug", 0);

namespace
{
    constexpr size_t Slot_Present = 17;   // IDirect3DDevice9
    constexpr UINT   BufferCount = 3;
    constexpr DXGI_FORMAT SwapFormat = DXGI_FORMAT_R10G10B10A2_UNORM;
    constexpr D3DFORMAT   OutFormat  = D3DFMT_A2B10G10R10;   // DXGI_FORMAT_R10G10B10A2_UNORM
    constexpr ULONGLONG   DisplayCheckMs = 2000;

    using Present_t = HRESULT(__stdcall*)(IDirect3DDevice9*, const RECT*, const RECT*, HWND, const RGNDATA*);
    using CreateDXGIFactory1_t = HRESULT(WINAPI*)(REFIID, void**);

    Present_t          realPresent = nullptr;
    IDirect3DDevice9*  gameDevice = nullptr;
    bool               failed = false;        // gave up for this run
    uint32_t           failures = 0;          // in a row

    // D3D9
    IDirect3DTexture9*           shownTex = nullptr;     // the back buffer at Present
    IDirect3DTexture9*           beforeUiTex = nullptr;  // the back buffer as the page stack started
    IDirect3DTexture9*           sceneTex = nullptr;     // the scene colour target as the main view ended
    IDirect3DTexture9*           outTex = nullptr;       // PQ, BT.2020
    IDirect3DVertexShader9*      vs = nullptr;
    IDirect3DPixelShader9*       ps = nullptr;
    IDirect3DVertexDeclaration9* decl = nullptr;
    IDirect3DStateBlock9*        stateBlock = nullptr;
    UINT      width = 0, height = 0;
    D3DFORMAT shownFormat = D3DFMT_UNKNOWN;
    bool      sceneValid = false;   // this frame
    bool      uiValid = false;      // this frame
    bool      sceneSizeLogged = false;

    // The window and D3D12
    HWND                       parent = nullptr;
    HWND                       child = nullptr;
    bool                       childShown = false;
    IDXGISwapChain3*           swap = nullptr;
    UINT                       swapWidth = 0, swapHeight = 0;
    ID3D12CommandAllocator*    allocators[BufferCount]{};
    uint64_t                   allocatorDone[BufferCount]{};
    ID3D12GraphicsCommandList* list = nullptr;
    ID3D12Fence*               fence = nullptr;
    uint64_t                   fenceValue = 0;
    HANDLE                     fenceEvent = nullptr;
    bool                       formatLogged = false;

    // The display the game is on
    HMONITOR  monitor = nullptr;
    bool      displayHdr = false;
    bool      displayKnown = false;
    float     displayPeak = 0.0f;
    float     displayWhite = 0.0f;
    ULONGLONG nextDisplayCheck = 0;

    uint32_t  hdrFrames = 0;
    uint32_t  tracedFrames = 0;   // HDR frames with highlights from a traced view
    bool      skipLogged = false;
    bool      lastWindowed = true;   // the game's swap chain at the last Present
    bool      presentSeen = false;

    // The game's final pass, this frame
    IDirect3DBaseTexture9* exposureTex = nullptr;
    IDirect3DBaseTexture9* bloomTex = nullptr;
    bool                   inputsLogged = false;

    // The HDR page's values while it is on top
    PathTracingHdrLook previewLook{};
    ULONGLONG          previewUntil = 0;

    bool Previewing()
    {
        return GetTickCount64() < previewUntil;
    }

    PathTracingHdrLook SavedLook()
    {
        PathTracingHdrLook look;
        look.on = bPtHdr != 0;
        look.peak = static_cast<float>(std::max<int32_t>(nPtHdrPeak, 0));
        look.paper = static_cast<float>(std::max<int32_t>(nPtHdrPaperWhite, 0));
        look.ui = static_cast<float>(std::max<int32_t>(nPtHdrUiNits, 0));
        look.highlights = std::clamp(static_cast<float>(fPtHdrHighlights), 0.0f, 4.0f);
        look.calibrate = false;
        return look;
    }

    PathTracingHdrLook Look()
    {
        return Previewing() ? previewLook : SavedLook();
    }

    void ReleaseInputs()
    {
        if (exposureTex)
            exposureTex->Release();
        if (bloomTex)
            bloomTex->Release();
        exposureTex = bloomTex = nullptr;
    }

    template <typename T>
    void Drop(T*& object)
    {
        if (object)
            object->Release();
        object = nullptr;
    }

    void ReleaseD3D9()
    {
        ReleaseInputs();
        Drop(shownTex);
        Drop(beforeUiTex);
        Drop(sceneTex);
        Drop(outTex);
        Drop(vs);
        Drop(ps);
        Drop(decl);
        Drop(stateBlock);
        width = height = 0;
        sceneValid = uiValid = false;
    }

    IDXGIFactory1* NewFactory()
    {
        static const auto dxgi = LoadLibraryW(L"dxgi.dll");
        auto create = dxgi ? reinterpret_cast<CreateDXGIFactory1_t>(GetProcAddress(dxgi, "CreateDXGIFactory1")) : nullptr;
        IDXGIFactory1* factory = nullptr;
        if (!create || FAILED(create(__uuidof(IDXGIFactory1), reinterpret_cast<void**>(&factory))))
            return nullptr;
        return factory;
    }

    // Windows' SDR content brightness for the display with this GDI name, in nits; 0 if unknown
    float SdrWhiteLevel(const wchar_t* gdiName)
    {
        UINT32 pathCount = 0, modeCount = 0;
        if (GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, &pathCount, &modeCount) != ERROR_SUCCESS)
            return 0.0f;
        std::vector<DISPLAYCONFIG_PATH_INFO> paths(pathCount);
        std::vector<DISPLAYCONFIG_MODE_INFO> modes(modeCount);
        if (QueryDisplayConfig(QDC_ONLY_ACTIVE_PATHS, &pathCount, paths.data(), &modeCount, modes.data(), nullptr) != ERROR_SUCCESS)
            return 0.0f;
        for (UINT32 i = 0; i < pathCount; ++i)
        {
            DISPLAYCONFIG_SOURCE_DEVICE_NAME source{};
            source.header.type = DISPLAYCONFIG_DEVICE_INFO_GET_SOURCE_NAME;
            source.header.size = sizeof(source);
            source.header.adapterId = paths[i].sourceInfo.adapterId;
            source.header.id = paths[i].sourceInfo.id;
            if (DisplayConfigGetDeviceInfo(&source.header) != ERROR_SUCCESS || wcscmp(source.viewGdiDeviceName, gdiName) != 0)
                continue;
            DISPLAYCONFIG_SDR_WHITE_LEVEL white{};
            white.header.type = DISPLAYCONFIG_DEVICE_INFO_GET_SDR_WHITE_LEVEL;
            white.header.size = sizeof(white);
            white.header.adapterId = paths[i].targetInfo.adapterId;
            white.header.id = paths[i].targetInfo.id;
            if (DisplayConfigGetDeviceInfo(&white.header) == ERROR_SUCCESS && white.SDRWhiteLevel > 0)
                return white.SDRWhiteLevel / 1000.0f * 80.0f;
        }
        return 0.0f;
    }

    // Whether the display the window is on is in HDR mode, its peak and SDR white. A new factory each time: one caches
    // the outputs as they were.
    void CheckDisplay(HWND window)
    {
        const ULONGLONG now = GetTickCount64();
        HMONITOR current = MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST);
        if (displayKnown && current == monitor && now < nextDisplayCheck)
            return;
        nextDisplayCheck = now + DisplayCheckMs;

        bool hdr = false;
        float peak = 0.0f, white = 0.0f;
        wchar_t name[32] = L"?";
        if (IDXGIFactory1* factory = NewFactory())
        {
            IDXGIAdapter1* adapter = nullptr;
            for (UINT a = 0; SUCCEEDED(factory->EnumAdapters1(a, &adapter)); ++a)
            {
                IDXGIOutput* output = nullptr;
                for (UINT o = 0; SUCCEEDED(adapter->EnumOutputs(o, &output)); ++o)
                {
                    IDXGIOutput6* output6 = nullptr;
                    DXGI_OUTPUT_DESC1 desc{};
                    if (SUCCEEDED(output->QueryInterface(__uuidof(IDXGIOutput6), reinterpret_cast<void**>(&output6))) &&
                        SUCCEEDED(output6->GetDesc1(&desc)) && desc.Monitor == current)
                    {
                        hdr = desc.ColorSpace == DXGI_COLOR_SPACE_RGB_FULL_G2084_NONE_P2020;
                        peak = desc.MaxLuminance;
                        white = SdrWhiteLevel(desc.DeviceName);
                        wcsncpy_s(name, desc.DeviceName, _TRUNCATE);
                    }
                    Drop(output6);
                    Drop(output);
                }
                Drop(adapter);
            }
            factory->Release();
        }

        const bool changed = !displayKnown || current != monitor || hdr != displayHdr || peak != displayPeak || white != displayWhite;
        monitor = current;
        displayKnown = true;
        displayHdr = hdr;
        displayPeak = peak;
        displayWhite = white;
        if (changed)
        {
            char narrow[64] = {};
            WideCharToMultiByte(CP_UTF8, 0, name, -1, narrow, sizeof(narrow) - 1, nullptr, nullptr);
            spdlog::info("PathTracing: HDR output: display {} is {}, peak {:.0f} nits, SDR white {:.0f} nits", narrow,
                hdr ? "in HDR mode" : "not in HDR mode (the game's frame shows as it is)", peak, white);
        }
    }

    LRESULT CALLBACK ChildProc(HWND window, UINT message, WPARAM wParam, LPARAM lParam)
    {
        switch (message)
        {
        case WM_NCHITTEST:  return HTTRANSPARENT;   // the mouse goes to the game's window under it
        case WM_ERASEBKGND: return 1;
        case WM_PAINT:      ValidateRect(window, nullptr); return 0;
        default:            return DefWindowProcW(window, message, wParam, lParam);
        }
    }

    void ShowChild(bool show)
    {
        if (!child || show == childShown)
            return;
        ShowWindow(child, show ? SW_SHOWNA : SW_HIDE);
        childShown = show;
    }

    bool EnsureChild(HWND window)
    {
        if (child && parent == window && IsWindow(child))
            return true;
        if (child)
        {
            // A new game window: the old swap chain belongs to the old child
            spdlog::info("PathTracing: HDR output: the game's window changed, a new child window");
            Drop(swap);
            DestroyWindow(child);
            child = nullptr;
            childShown = false;
        }

        static ATOM atom = 0;
        if (!atom)
        {
            WNDCLASSEXW wc{ sizeof(wc) };
            wc.lpfnWndProc = ChildProc;
            wc.hInstance = GetModuleHandleW(nullptr);
            wc.lpszClassName = L"EnhancedSCCT_HdrOutput";
            atom = RegisterClassExW(&wc);
            if (!atom)
                return false;
        }
        RECT client{};
        GetClientRect(window, &client);
        child = CreateWindowExW(WS_EX_NOPARENTNOTIFY, L"EnhancedSCCT_HdrOutput", L"", WS_CHILD | WS_DISABLED | WS_CLIPSIBLINGS,
            0, 0, client.right - client.left, client.bottom - client.top, window, nullptr, GetModuleHandleW(nullptr), nullptr);
        parent = window;
        childShown = false;
        if (!child)
            spdlog::error("PathTracing: HDR output: child window not created ({})", GetLastError());
        return child != nullptr;
    }

    bool WaitFor(uint64_t value)
    {
        if (!fence || fence->GetCompletedValue() >= value)
            return true;
        if (FAILED(fence->SetEventOnCompletion(value, fenceEvent)))
            return false;
        return WaitForSingleObject(fenceEvent, 2000) == WAIT_OBJECT_0;
    }

    bool EnsureSwapChain(UINT w, UINT h)
    {
        ID3D12Device5* device12 = pt::Device::D3D12();
        ID3D12CommandQueue* queue = pt::Device::Queue();
        if (!device12 || !queue)
            return false;

        if (!fence)
        {
            if (FAILED(device12->CreateFence(0, D3D12_FENCE_FLAG_NONE, __uuidof(ID3D12Fence), reinterpret_cast<void**>(&fence))))
                return false;
            fenceEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);
            for (auto& allocator : allocators)
                if (FAILED(device12->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, __uuidof(ID3D12CommandAllocator),
                    reinterpret_cast<void**>(&allocator))))
                    return false;
            if (FAILED(device12->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, allocators[0], nullptr,
                __uuidof(ID3D12GraphicsCommandList), reinterpret_cast<void**>(&list))))
                return false;
            list->SetName(L"EnhancedSCCT HDR output");   // for DRED (pt::Device::ReportRemoval)
            list->Close();
        }

        if (swap && swapWidth == w && swapHeight == h)
            return true;

        // The buffers are idle once our last copy into them is done
        WaitFor(fenceValue);
        if (swap)
        {
            if (FAILED(swap->ResizeBuffers(BufferCount, w, h, SwapFormat, 0)))
            {
                spdlog::error("PathTracing: HDR output: swap chain resize to {}x{} failed", w, h);
                Drop(swap);
                return false;
            }
        }
        else
        {
            IDXGIFactory1* factory1 = NewFactory();
            IDXGIFactory2* factory = nullptr;
            if (factory1)
                factory1->QueryInterface(__uuidof(IDXGIFactory2), reinterpret_cast<void**>(&factory));
            Drop(factory1);
            if (!factory)
                return false;

            DXGI_SWAP_CHAIN_DESC1 desc{};
            desc.Width = w;
            desc.Height = h;
            desc.Format = SwapFormat;
            desc.SampleDesc.Count = 1;
            desc.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT;
            desc.BufferCount = BufferCount;
            desc.Scaling = DXGI_SCALING_STRETCH;
            desc.SwapEffect = DXGI_SWAP_EFFECT_FLIP_DISCARD;
            desc.AlphaMode = DXGI_ALPHA_MODE_IGNORE;
            IDXGISwapChain1* swap1 = nullptr;
            const HRESULT hr = factory->CreateSwapChainForHwnd(queue, child, &desc, nullptr, nullptr, &swap1);
            if (SUCCEEDED(hr))
                factory->MakeWindowAssociation(child, DXGI_MWA_NO_WINDOW_CHANGES | DXGI_MWA_NO_ALT_ENTER);
            factory->Release();
            if (FAILED(hr) || !swap1)
            {
                spdlog::error("PathTracing: HDR output: swap chain not created ({:08X})", static_cast<uint32_t>(hr));
                return false;
            }
            swap1->QueryInterface(__uuidof(IDXGISwapChain3), reinterpret_cast<void**>(&swap));
            swap1->Release();
            if (!swap)
                return false;
        }

        UINT support = 0;
        constexpr auto Pq2020 = DXGI_COLOR_SPACE_RGB_FULL_G2084_NONE_P2020;
        if (FAILED(swap->CheckColorSpaceSupport(Pq2020, &support)) || !(support & DXGI_SWAP_CHAIN_COLOR_SPACE_SUPPORT_FLAG_PRESENT) ||
            FAILED(swap->SetColorSpace1(Pq2020)))
        {
            spdlog::error("PathTracing: HDR output: the swap chain cannot present BT.2020 / PQ (support {:#x})", support);
            Drop(swap);
            return false;
        }
        swapWidth = w;
        swapHeight = h;
        for (auto& done : allocatorDone)
            done = 0;
        spdlog::info("PathTracing: HDR output: swap chain {}x{}, R10G10B10A2, BT.2020 / PQ", w, h);
        return true;
    }

    void Barrier(ID3D12Resource* resource, D3D12_RESOURCE_STATES before, D3D12_RESOURCE_STATES after)
    {
        D3D12_RESOURCE_BARRIER barrier{};
        barrier.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
        barrier.Transition.pResource = resource;
        barrier.Transition.Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES;
        barrier.Transition.StateBefore = before;
        barrier.Transition.StateAfter = after;
        list->ResourceBarrier(1, &barrier);
    }

    // outTex into the swap chain's next buffer, then present it
    bool PresentOut(IDirect3DDevice9* device)
    {
        IDirect3DDevice9On12* on12 = nullptr;
        if (FAILED(device->QueryInterface(__uuidof(IDirect3DDevice9On12), reinterpret_cast<void**>(&on12))) || !on12)
            return false;
        ID3D12CommandQueue* queue = pt::Device::Queue();

        const UINT index = swap->GetCurrentBackBufferIndex() % BufferCount;
        bool ok = WaitFor(allocatorDone[index]) && SUCCEEDED(allocators[index]->Reset()) &&
            SUCCEEDED(list->Reset(allocators[index], nullptr));

        ID3D12Resource* source = nullptr;
        ID3D12Resource* target = nullptr;
        if (ok)
            ok = SUCCEEDED(on12->UnwrapUnderlyingResource(outTex, queue, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&source))) &&
                source && SUCCEEDED(swap->GetBuffer(index, __uuidof(ID3D12Resource), reinterpret_cast<void**>(&target)));
        if (ok && !formatLogged)
        {
            formatLogged = true;
            spdlog::info("PathTracing: HDR output: its image is DXGI format {}, the swap chain's {}",
                static_cast<int>(source->GetDesc().Format), static_cast<int>(target->GetDesc().Format));
        }
        if (ok)
        {
            Barrier(source, D3D12_RESOURCE_STATE_COMMON, D3D12_RESOURCE_STATE_COPY_SOURCE);
            Barrier(target, D3D12_RESOURCE_STATE_PRESENT, D3D12_RESOURCE_STATE_COPY_DEST);
            list->CopyResource(target, source);
            Barrier(source, D3D12_RESOURCE_STATE_COPY_SOURCE, D3D12_RESOURCE_STATE_COMMON);
            Barrier(target, D3D12_RESOURCE_STATE_COPY_DEST, D3D12_RESOURCE_STATE_PRESENT);
        }
        if (list)
            list->Close();
        if (ok)
        {
            ID3D12CommandList* lists[] = { list };
            queue->ExecuteCommandLists(1, lists);
            ok = SUCCEEDED(queue->Signal(fence, ++fenceValue));
            allocatorDone[index] = fenceValue;
        }
        if (source)
        {
            if (ok)
                on12->ReturnUnderlyingResource(outTex, 1, &fenceValue, &fence);
            else
                on12->ReturnUnderlyingResource(outTex, 0, nullptr, nullptr);
            source->Release();
        }
        Drop(target);
        on12->Release();
        if (!ok)
            return false;

        const HRESULT hr = swap->Present(0, 0);
        if (FAILED(hr))
        {
            spdlog::error("PathTracing: HDR output: Present failed ({:08X})", static_cast<uint32_t>(hr));
            if (hr == DXGI_ERROR_DEVICE_REMOVED || hr == DXGI_ERROR_DEVICE_RESET || hr == DXGI_ERROR_DEVICE_HUNG)
                pt::Device::ReportRemoval("the HDR output's Present");
            return false;
        }
        return true;
    }

    bool EnsureD3D9(IDirect3DDevice9* device, UINT w, UINT h, D3DFORMAT format)
    {
        if (width != w || height != h || shownFormat != format)
            ReleaseD3D9();
        if (!vs)
        {
            static const D3DVERTEXELEMENT9 elements[] =
            {
                { 0, 0,  D3DDECLTYPE_FLOAT3, D3DDECLMETHOD_DEFAULT, D3DDECLUSAGE_POSITION, 0 },
                { 0, 12, D3DDECLTYPE_FLOAT2, D3DDECLMETHOD_DEFAULT, D3DDECLUSAGE_TEXCOORD, 0 },
                D3DDECL_END()
            };
            if (FAILED(device->CreateVertexShader(reinterpret_cast<const DWORD*>(HdrOutputVS), &vs)) ||
                FAILED(device->CreatePixelShader(reinterpret_cast<const DWORD*>(HdrOutputPS), &ps)) ||
                FAILED(device->CreateVertexDeclaration(elements, &decl)))
            {
                spdlog::error("PathTracing: HDR output: shaders not created");
                ReleaseD3D9();
                return false;
            }
        }
        // Default-pool resources may fail for a moment; they are tried again at the next Present
        if (!shownTex && FAILED(device->CreateTexture(w, h, 1, D3DUSAGE_RENDERTARGET, format, D3DPOOL_DEFAULT, &shownTex, nullptr)))
            return false;
        if (!beforeUiTex && FAILED(device->CreateTexture(w, h, 1, D3DUSAGE_RENDERTARGET, format, D3DPOOL_DEFAULT, &beforeUiTex, nullptr)))
            return false;
        if (!outTex && FAILED(device->CreateTexture(w, h, 1, D3DUSAGE_RENDERTARGET, OutFormat, D3DPOOL_DEFAULT, &outTex, nullptr)))
        {
            spdlog::error("PathTracing: HDR output: no {}x{} A2B10G10R10 render target", w, h);
            return false;
        }
        if (!stateBlock && FAILED(device->CreateStateBlock(D3DSBT_ALL, &stateBlock)))
            return false;
        width = w;
        height = h;
        shownFormat = format;
        return true;
    }

    void Copy(IDirect3DDevice9* device, IDirect3DSurface9* from, IDirect3DTexture9* to, bool& valid)
    {
        IDirect3DSurface9* surface = nullptr;
        valid = from && to && SUCCEEDED(to->GetSurfaceLevel(0, &surface)) && surface &&
            SUCCEEDED(device->StretchRect(from, nullptr, surface, nullptr, D3DTEXF_NONE));
        Drop(surface);
    }

    void Draw(IDirect3DDevice9* device, float paper, float peak, float ui, const PathTracingHdrLook& look)
    {
        IDirect3DSurface9* outSurface = nullptr;
        if (FAILED(outTex->GetSurfaceLevel(0, &outSurface)) || !outSurface)
            return;
        IDirect3DSurface9* savedTarget = nullptr;
        IDirect3DSurface9* savedDepth = nullptr;
        device->GetRenderTarget(0, &savedTarget);
        device->GetDepthStencilSurface(&savedDepth);
        stateBlock->Capture();

        device->SetDepthStencilSurface(nullptr);
        device->SetRenderTarget(0, outSurface);
        for (DWORD i = 1; i < 4; ++i)
            device->SetRenderTarget(i, nullptr);
        device->SetRenderState(D3DRS_ALPHABLENDENABLE, FALSE);
        device->SetRenderState(D3DRS_ALPHATESTENABLE, FALSE);
        device->SetRenderState(D3DRS_ZENABLE, D3DZB_FALSE);
        device->SetRenderState(D3DRS_ZWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_STENCILENABLE, FALSE);
        device->SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
        device->SetRenderState(D3DRS_FILLMODE, D3DFILL_SOLID);
        device->SetRenderState(D3DRS_COLORWRITEENABLE, 0xF);
        device->SetRenderState(D3DRS_FOGENABLE, FALSE);
        device->SetRenderState(D3DRS_SCISSORTESTENABLE, FALSE);
        device->SetRenderState(D3DRS_CLIPPLANEENABLE, 0);
        device->SetRenderState(D3DRS_SRGBWRITEENABLE, FALSE);
        device->SetRenderState(D3DRS_WRAP0, 0);
        device->SetVertexDeclaration(decl);
        device->SetVertexShader(vs);
        device->SetPixelShader(ps);

        const bool highlights = sceneValid && look.highlights > 0.0f;
        IDirect3DBaseTexture9* sources[5] = { shownTex, uiValid ? beforeUiTex : shownTex, sceneValid ? sceneTex : shownTex,
                                              highlights && bloomTex ? bloomTex : shownTex, highlights && exposureTex ? exposureTex : shownTex };
        for (DWORD s = 0; s < 5; ++s)
        {
            device->SetTexture(s, sources[s]);
            const D3DTEXTUREFILTERTYPE filter = s == 3 ? D3DTEXF_LINEAR : D3DTEXF_POINT;   // the bloom is smaller than the frame
            device->SetSamplerState(s, D3DSAMP_MINFILTER, filter);
            device->SetSamplerState(s, D3DSAMP_MAGFILTER, filter);
            device->SetSamplerState(s, D3DSAMP_MIPFILTER, D3DTEXF_NONE);
            device->SetSamplerState(s, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
            device->SetSamplerState(s, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
            device->SetSamplerState(s, D3DSAMP_SRGBTEXTURE, 0);
        }

        // The roll-off starts at the higher of paper white and 60% of the peak, below the peak
        const float knee = std::min(std::max(paper, 0.6f * peak), 0.95f * peak);
        const float nits[4] = { paper, peak, knee, highlights ? 1.0f : 0.0f };
        const float options[4] = { uiValid ? 1.0f : 0.0f, bPtHdrGamma22 ? 1.0f : 0.0f, (bPtHdrDebug & 1) ? 1.0f : 0.0f, look.highlights };
        const float inputs[4] = { ui, highlights && exposureTex ? 1.0f : 0.0f, highlights && bloomTex ? 1.0f : 0.0f, look.calibrate ? 1.0f : 0.0f };
        const float calNits[4] = { peak, 10000.0f, float(width) / float(std::max(height, 1u)), 0.0f };
        device->SetPixelShaderConstantF(0, nits, 1);
        device->SetPixelShaderConstantF(1, options, 1);
        device->SetPixelShaderConstantF(2, inputs, 1);
        // The box from the menus' 640 x 480 page, which is the screen's height wide 4:3 in its middle, to uv
        const float scale = float(height) / 480.0f, left = (float(width) - 640.0f * scale) * 0.5f;
        const float calRect[4] = { (left + look.calRect[0] * scale) / float(width), look.calRect[1] / 480.0f,
                                   (left + look.calRect[2] * scale) / float(width), look.calRect[3] / 480.0f };
        device->SetPixelShaderConstantF(3, calRect, 1);
        device->SetPixelShaderConstantF(4, calNits, 1);

        // Clip space with the D3D9 half-pixel offset; v = 0 at the top
        struct Vertex { float x, y, z, u, v; };
        const float ox = -1.0f / width, oy = 1.0f / height;
        const Vertex quad[4] =
        {
            { -1.0f + ox,  1.0f + oy, 0.0f, 0.0f, 0.0f },
            {  1.0f + ox,  1.0f + oy, 0.0f, 1.0f, 0.0f },
            { -1.0f + ox, -1.0f + oy, 0.0f, 0.0f, 1.0f },
            {  1.0f + ox, -1.0f + oy, 0.0f, 1.0f, 1.0f },
        };
        device->BeginScene();
        device->DrawPrimitiveUP(D3DPT_TRIANGLESTRIP, 2, quad, sizeof(Vertex));
        device->EndScene();

        for (DWORD s = 0; s < 5; ++s)
            device->SetTexture(s, nullptr);
        device->SetRenderTarget(0, savedTarget ? savedTarget : outSurface);
        device->SetDepthStencilSurface(savedDepth);
        stateBlock->Apply();
        Drop(savedTarget);
        Drop(savedDepth);
        Drop(outSurface);
    }

    float PqToNits(float signal)
    {
        constexpr float m1 = 0.1593017578125f, m2 = 78.84375f, c1 = 0.8359375f, c2 = 18.8515625f, c3 = 18.6875f;
        const float p = std::pow(std::max(signal, 0.0f), 1.0f / m2);
        return 10000.0f * std::pow(std::max(p - c1, 0.0f) / (c2 - c3 * p), 1.0f / m1);
    }

    float HalfToFloat(uint16_t h)
    {
        const uint32_t sign = uint32_t(h >> 15) << 31, exponent = (h >> 10) & 31, mantissa = h & 1023;
        uint32_t bits;
        if (exponent == 0)
        {
            if (mantissa == 0)
                bits = sign;
            else
            {
                float value = std::ldexp(static_cast<float>(mantissa), -24);
                return sign ? -value : value;
            }
        }
        else if (exponent == 31)
            bits = sign | 0x7F800000u | (mantissa << 13);
        else
            bits = sign | ((exponent + 112) << 23) | (mantissa << 13);
        float value;
        std::memcpy(&value, &bits, 4);
        return value;
    }

    float ScctHdrToLinear(float g)
    {
        g = std::max(g, 0.0f);
        const float s = g <= 0.04045f ? g / 12.92f : std::pow((g + 0.055f) / 1.055f, 2.4f);
        if (s <= 1.0f)
            return s;
        const float y = std::min(s - 1.0f, 2.8f);
        return 1.0f + y / std::max(1.6f - 0.55f * y, 1e-3f);
    }

    // A render target texture's level 0 in system memory, locked; empty on failure
    struct Readback
    {
        IDirect3DSurface9* copy = nullptr;
        D3DLOCKED_RECT     locked{};
        D3DSURFACE_DESC    desc{};
        ~Readback() { if (copy) { copy->UnlockRect(); copy->Release(); } }
    };

    bool ReadBack(IDirect3DDevice9* device, IDirect3DBaseTexture9* texture, Readback& out)
    {
        if (!texture || texture->GetType() != D3DRTYPE_TEXTURE)
            return false;
        IDirect3DSurface9* surface = nullptr;
        if (FAILED(static_cast<IDirect3DTexture9*>(texture)->GetSurfaceLevel(0, &surface)) || !surface)
            return false;
        surface->GetDesc(&out.desc);
        const bool ok = SUCCEEDED(device->CreateOffscreenPlainSurface(out.desc.Width, out.desc.Height, out.desc.Format, D3DPOOL_SYSTEMMEM,
                            &out.copy, nullptr)) &&
            SUCCEEDED(device->GetRenderTargetData(surface, out.copy)) && SUCCEEDED(out.copy->LockRect(&out.locked, nullptr, D3DLOCK_READONLY));
        surface->Release();
        if (!ok && out.copy)
        {
            out.copy->Release();
            out.copy = nullptr;
        }
        return ok;
    }

    float SrgbEncode(float c)
    {
        c = std::max(c, 0.0f);
        return c <= 0.0031308f ? 12.92f * c : 1.055f * std::pow(c, 1.0f / 2.4f) - 0.055f;
    }

    // With PathTracingHdrDebug & 4: the game's final pass rebuilt from the scene, the exposure and the bloom against the
    // frame it drew (before the HUD), where that frame is not clipped: the mean error in 8-bit steps, the bloom read as
    // the frame (v down) and flipped, and without the bloom
    void ReportModel(IDirect3DDevice9* device)
    {
        Readback scene, frame, bloom, exposure;
        if (!ReadBack(device, sceneTex, scene) || !ReadBack(device, uiValid ? beforeUiTex : shownTex, frame))
            return;
        const bool haveBloom = ReadBack(device, bloomTex, bloom) && bloom.desc.Format == D3DFMT_A8R8G8B8;
        float e = 1.0f;
        if (ReadBack(device, exposureTex, exposure) && exposure.desc.Format == D3DFMT_A16B16G16R16F)
            e = HalfToFloat(*static_cast<const uint16_t*>(exposure.locked.pBits));
        auto bloomAt = [&](float u, float v, int channel)
        {
            if (!haveBloom)
                return 0.0f;
            const float x = std::clamp(u * bloom.desc.Width - 0.5f, 0.0f, bloom.desc.Width - 1.0f);
            const float y = std::clamp(v * bloom.desc.Height - 0.5f, 0.0f, bloom.desc.Height - 1.0f);
            const UINT x0 = UINT(x), y0 = UINT(y), x1 = std::min(x0 + 1, bloom.desc.Width - 1), y1 = std::min(y0 + 1, bloom.desc.Height - 1);
            auto texel = [&](UINT tx, UINT ty)
            {
                const auto row = reinterpret_cast<const uint32_t*>(static_cast<const uint8_t*>(bloom.locked.pBits) + size_t(ty) * bloom.locked.Pitch);
                return ((row[tx] >> (16 - 8 * channel)) & 255) / 255.0f;
            };
            const float fx = x - x0, fy = y - y0;
            return (texel(x0, y0) * (1 - fx) + texel(x1, y0) * fx) * (1 - fy) + (texel(x0, y1) * (1 - fx) + texel(x1, y1) * fx) * fy;
        };
        double error[3]{};
        uint64_t n = 0;
        for (UINT y = 0; y < height; y += 2)
        {
            const auto* s = reinterpret_cast<const uint16_t*>(static_cast<const uint8_t*>(scene.locked.pBits) + size_t(y) * scene.locked.Pitch);
            const auto* f = reinterpret_cast<const uint32_t*>(static_cast<const uint8_t*>(frame.locked.pBits) + size_t(y) * frame.locked.Pitch);
            const float v = (y + 0.5f) / height;
            for (UINT x = 0; x < width; x += 2)
            {
                const float u = (x + 0.5f) / width;
                float shown[3], game[3][3];
                bool clipped = false;
                for (int c = 0; c < 3; ++c)
                {
                    shown[c] = ((f[x] >> (16 - 8 * c)) & 255) / 255.0f;
                    clipped = clipped || shown[c] > 0.9f;
                    const float base = SrgbEncode(ScctHdrToLinear(HalfToFloat(s[x * 4 + c]))) * e;
                    game[0][c] = std::min(base + bloomAt(u, v, c), 1.0f);
                    game[1][c] = std::min(base + bloomAt(u, 1.0f - v, c), 1.0f);
                    game[2][c] = std::min(base, 1.0f);
                }
                if (clipped)
                    continue;
                ++n;
                for (int m = 0; m < 3; ++m)
                    for (int c = 0; c < 3; ++c)
                        error[m] += std::abs(game[m][c] - shown[c]) * 255.0 / 3.0;
            }
        }
        if (n)
            spdlog::info("PathTracing: HDR model: exposure {:.3f}, bloom {} {}x{}; mean error over {} pixels: {:.2f} (bloom as the frame), "
                "{:.2f} (bloom flipped), {:.2f} (no bloom) 8-bit steps; frame {}", e, haveBloom, bloom.desc.Width, bloom.desc.Height, n,
                error[0] / n, error[1] / n, error[2] / n, uiValid ? "before the HUD" : "at Present");
    }

    // With PathTracingHdrDebug & 4, once: how bright the traced scene is (linear, the game's white 1), over the frame and
    // in a 4x4 grid, and how much of what lies past 1 the game's frame shows at its white
    void ReportScene(IDirect3DDevice9* device)
    {
        if (!(bPtHdrDebug & 4) || !sceneTex || !shownTex)
            return;
        ReportModel(device);
        IDirect3DSurface9* sceneSurface = nullptr;
        IDirect3DSurface9* shownSurface = nullptr;
        IDirect3DSurface9* sceneCopy = nullptr;
        IDirect3DSurface9* shownCopy = nullptr;
        D3DLOCKED_RECT sl{}, hl{};
        if (SUCCEEDED(sceneTex->GetSurfaceLevel(0, &sceneSurface)) && SUCCEEDED(shownTex->GetSurfaceLevel(0, &shownSurface)) &&
            SUCCEEDED(device->CreateOffscreenPlainSurface(width, height, D3DFMT_A16B16G16R16F, D3DPOOL_SYSTEMMEM, &sceneCopy, nullptr)) &&
            SUCCEEDED(device->CreateOffscreenPlainSurface(width, height, shownFormat, D3DPOOL_SYSTEMMEM, &shownCopy, nullptr)) &&
            SUCCEEDED(device->GetRenderTargetData(sceneSurface, sceneCopy)) && SUCCEEDED(device->GetRenderTargetData(shownSurface, shownCopy)) &&
            SUCCEEDED(sceneCopy->LockRect(&sl, nullptr, D3DLOCK_READONLY)))
        {
            if (SUCCEEDED(shownCopy->LockRect(&hl, nullptr, D3DLOCK_READONLY)))
            {
                constexpr float Edges[] = { 0.25f, 0.5f, 0.75f, 0.9f, 1.0f, 1.1f, 1.25f, 1.5f, 2.0f, 3.0f, 4.0f, 8.0f };
                constexpr int Buckets = static_cast<int>(std::size(Edges)) + 1;
                uint64_t count[Buckets]{}, atWhite[Buckets]{};
                double shownSum[Buckets]{};
                float brightest = 0.0f;
                UINT bx = 0, by = 0;
                // Per cell of a 4x4 grid: mean and 99th-ish (max of cell after dropping nothing) linear, share past 1
                double cellSum[16]{};
                float cellMax[16]{};
                uint64_t cellPast[16]{}, cellCount[16]{};
                for (UINT y = 0; y < height; ++y)
                {
                    const auto* scene = reinterpret_cast<const uint16_t*>(static_cast<const uint8_t*>(sl.pBits) + size_t(y) * sl.Pitch);
                    const auto* shown = reinterpret_cast<const uint32_t*>(static_cast<const uint8_t*>(hl.pBits) + size_t(y) * hl.Pitch);
                    for (UINT x = 0; x < width; ++x)
                    {
                        const float r = ScctHdrToLinear(HalfToFloat(scene[x * 4 + 0]));
                        const float g = ScctHdrToLinear(HalfToFloat(scene[x * 4 + 1]));
                        const float b = ScctHdrToLinear(HalfToFloat(scene[x * 4 + 2]));
                        const float m = std::max(r, std::max(g, b));
                        const uint32_t s = shown[x];
                        const uint32_t sm = std::max((s >> 16) & 255, std::max((s >> 8) & 255, s & 255));
                        int bucket = 0;
                        while (bucket < Buckets - 1 && m > Edges[bucket])
                            ++bucket;
                        ++count[bucket];
                        atWhite[bucket] += sm >= 240;
                        {
                            const float c = sm / 255.0f;
                            shownSum[bucket] += c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f);
                        }
                        if (m > brightest)
                        {
                            brightest = m;
                            bx = x;
                            by = y;
                        }
                        const int cell = int(y * 4 / height) * 4 + int(x * 4 / width);
                        cellSum[cell] += m;
                        cellMax[cell] = std::max(cellMax[cell], m);
                        cellPast[cell] += m > 1.0f;
                        ++cellCount[cell];
                    }
                }
                std::string buckets;
                for (int i = 0; i < Buckets; ++i)
                    buckets += std::format("{}{:.2f}: {:.3f}% ({:.0f}% at white, shown {:.3f}); ", i == Buckets - 1 ? ">" : "<=",
                        i == Buckets - 1 ? Edges[Buckets - 2] : Edges[i], 100.0 * count[i] / (double(width) * height),
                        count[i] ? 100.0 * atWhite[i] / count[i] : 0.0, count[i] ? shownSum[i] / count[i] : 0.0);
                spdlog::info("PathTracing: HDR scene: {}brightest {:.2f} at {},{}", buckets, brightest, bx, by);
                for (int row = 0; row < 4; ++row)
                {
                    std::string line;
                    for (int col = 0; col < 4; ++col)
                    {
                        const int c = row * 4 + col;
                        line += std::format("[mean {:.3f} max {:.2f} past1 {:.2f}%] ", cellCount[c] ? cellSum[c] / cellCount[c] : 0.0,
                            cellMax[c], cellCount[c] ? 100.0 * cellPast[c] / cellCount[c] : 0.0);
                    }
                    spdlog::info("PathTracing: HDR scene row {}: {}", row, line);
                }
                shownCopy->UnlockRect();
            }
            sceneCopy->UnlockRect();
        }
        Drop(sceneSurface);
        Drop(shownSurface);
        Drop(sceneCopy);
        Drop(shownCopy);
    }

    // Once, at the 300th HDR frame of a traced view: how much of the image went past paper white, and with PathTracingHdrDebug & 2 the PQ
    // signal as a BMP
    void Report(IDirect3DDevice9* device, float paper, float peak)
    {
        ReportScene(device);
        IDirect3DSurface9* surface = nullptr;
        IDirect3DSurface9* copy = nullptr;
        if (FAILED(outTex->GetSurfaceLevel(0, &surface)) ||
            FAILED(device->CreateOffscreenPlainSurface(width, height, OutFormat, D3DPOOL_SYSTEMMEM, &copy, nullptr)) ||
            FAILED(device->GetRenderTargetData(surface, copy)))
        {
            Drop(surface);
            Drop(copy);
            return;
        }
        D3DLOCKED_RECT locked{};
        if (SUCCEEDED(copy->LockRect(&locked, nullptr, D3DLOCK_READONLY)))
        {
            const bool bmp = (bPtHdrDebug & 2) != 0;
            const uint32_t rowBytes = (width * 3 + 3) & ~3u;
            std::vector<uint8_t> pixels(bmp ? size_t(rowBytes) * height : 0);
            size_t above = 0;
            float brightest = 0.0f;
            double cellSum[16]{};
            float cellMax[16]{};
            // A table from the 10-bit signal to nits
            std::vector<float> table(1024);
            for (int i = 0; i < 1024; ++i)
                table[i] = PqToNits(i / 1023.0f);
            for (UINT y = 0; y < height; ++y)
            {
                const auto* row = reinterpret_cast<const uint32_t*>(static_cast<const uint8_t*>(locked.pBits) + size_t(y) * locked.Pitch);
                uint8_t* out = bmp ? &pixels[size_t(height - 1 - y) * rowBytes] : nullptr;
                for (UINT x = 0; x < width; ++x)
                {
                    const uint32_t v = row[x];
                    const uint32_t r = v & 1023, g = (v >> 10) & 1023, b = (v >> 20) & 1023;
                    const float n = std::max(table[r], std::max(table[g], table[b]));
                    brightest = std::max(brightest, n);
                    above += n > paper * 1.05f;
                    const int cell = int(y * 4 / height) * 4 + int(x * 4 / width);
                    cellSum[cell] += n;
                    cellMax[cell] = std::max(cellMax[cell], n);
                    if (out)
                    {
                        out[x * 3 + 0] = static_cast<uint8_t>(b >> 2);
                        out[x * 3 + 1] = static_cast<uint8_t>(g >> 2);
                        out[x * 3 + 2] = static_cast<uint8_t>(r >> 2);
                    }
                }
            }
            copy->UnlockRect();
            spdlog::info("PathTracing: HDR output: paper white {:.0f}, peak {:.0f} nits; {:.2f}% of the image above paper white, "
                "the brightest {:.0f} nits; highlights from the scene this frame {}, HUD picture {}", paper, peak,
                100.0 * above / (double(width) * height), brightest, sceneValid, uiValid);
            for (int row = 0; row < 4; ++row)
            {
                std::string line;
                for (int col = 0; col < 4; ++col)
                    line += std::format("[mean {:.0f} max {:.0f}] ", cellSum[row * 4 + col] / (double(width) * height / 16.0),
                        cellMax[row * 4 + col]);
                spdlog::info("PathTracing: HDR output nits row {}: {}", row, line);
            }
            if (bmp)
            {
                const auto path = sAsiPath / "pt_dump_hdr.bmp";
                std::ofstream file(path, std::ios::binary);
                const uint32_t dataSize = rowBytes * height;
                uint8_t header[54] = { 'B', 'M' };
                auto put32 = [&](int at, uint32_t value) { std::memcpy(header + at, &value, 4); };
                put32(2, 54 + dataSize);
                put32(10, 54);
                put32(14, 40);
                put32(18, width);
                put32(22, height);
                header[26] = 1;
                header[28] = 24;
                put32(34, dataSize);
                file.write(reinterpret_cast<const char*>(header), sizeof(header));
                file.write(reinterpret_cast<const char*>(pixels.data()), pixels.size());
                spdlog::info("PathTracing: HDR output: wrote {} (the PQ signal)", path.string());
            }
        }
        Drop(surface);
        Drop(copy);
    }

    void Frame(IDirect3DDevice9* device, HWND window)
    {
        const PathTracingHdrLook look = Look();
        // The HDR page tells why HDR does not show even while it is unchecked
        if ((!look.on && !Previewing()) || failed || !PathTracing_Enabled())
        {
            ShowChild(false);
            return;
        }

        IDirect3DSwapChain9* chain = nullptr;
        D3DPRESENT_PARAMETERS pp{};
        if (FAILED(device->GetSwapChain(0, &chain)) || !chain || FAILED(chain->GetPresentParameters(&pp)))
        {
            Drop(chain);
            return;
        }
        Drop(chain);
        HWND target = window ? window : pp.hDeviceWindow;
        lastWindowed = pp.Windowed != FALSE;
        presentSeen = true;
        if (!pp.Windowed || !target)
        {
            if (!skipLogged && look.on)
                spdlog::info("PathTracing: HDR output: only in a window or borderless, the game is full screen");
            skipLogged = skipLogged || look.on;
            ShowChild(false);
            return;
        }

        CheckDisplay(target);
        if (!displayHdr || !look.on)
        {
            ShowChild(false);
            return;
        }

        IDirect3DSurface9* backBuffer = nullptr;
        if (FAILED(device->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)) || !backBuffer)
            return;
        D3DSURFACE_DESC desc{};
        backBuffer->GetDesc(&desc);
        bool shown = false;
        if (EnsureD3D9(device, desc.Width, desc.Height, desc.Format))
            Copy(device, backBuffer, shownTex, shown);
        backBuffer->Release();
        if (!shown || !EnsureChild(target) || !EnsureSwapChain(desc.Width, desc.Height))
        {
            if (++failures == 30)
            {
                spdlog::error("PathTracing: HDR output: failed 30 frames in a row, off for this run");
                failed = true;
                ShowChild(false);
            }
            return;
        }

        const float paper = look.paper > 0.0f ? look.paper : displayWhite > 0.0f ? displayWhite : 200.0f;
        const float ui = look.ui > 0.0f ? look.ui : paper;
        const float peak = std::max({ look.peak > 0.0f ? look.peak : displayPeak > 0.0f ? displayPeak : 1000.0f, paper, ui });
        if (sceneValid && !inputsLogged)
        {
            inputsLogged = true;
            spdlog::info("PathTracing: HDR output: the game's final pass: exposure {}, bloom {}", exposureTex != nullptr, bloomTex != nullptr);
        }
        Draw(device, paper, peak, ui, look);

        // Cover the game's client area
        RECT client{}, placed{};
        GetClientRect(target, &client);
        GetWindowRect(child, &placed);
        MapWindowPoints(HWND_DESKTOP, target, reinterpret_cast<POINT*>(&placed), 2);
        if (placed.left != 0 || placed.top != 0 || placed.right != client.right || placed.bottom != client.bottom)
            SetWindowPos(child, HWND_TOP, 0, 0, client.right, client.bottom, SWP_NOACTIVATE);

        if (!PresentOut(device))
        {
            if (++failures == 30)
            {
                spdlog::error("PathTracing: HDR output: failed 30 frames in a row, off for this run");
                failed = true;
                ShowChild(false);
            }
            return;
        }
        failures = 0;
        ShowChild(true);
        if (++hdrFrames == 1)
            spdlog::info("PathTracing: HDR output on: paper white {:.0f} nits, HUD and menus {:.0f}, peak {:.0f} nits, highlights {:.2f}",
                paper, ui, peak, look.highlights);
        if (sceneValid && (++tracedFrames == 300 || ((bPtHdrDebug & 4) && tracedFrames % 600 == 0)))
            Report(device, paper, peak);
    }

    HRESULT __stdcall Present_Hook(IDirect3DDevice9* device, const RECT* source, const RECT* dest, HWND window, const RGNDATA* dirty)
    {
        if (device == gameDevice)
        {
            Frame(device, window);
            sceneValid = uiValid = false;
            ReleaseInputs();
        }
        return realPresent(device, source, dest, window, dirty);
    }
}

void pt::Hdr::Install(IDirect3DDevice9* device)
{
    gameDevice = device;
    ReleaseD3D9();
    void** vtable = *reinterpret_cast<void***>(device);
    if (vtable[Slot_Present] == reinterpret_cast<void*>(&Present_Hook))
        return;
    DWORD protect = 0;
    if (!VirtualProtect(&vtable[Slot_Present], sizeof(void*), PAGE_READWRITE, &protect))
    {
        spdlog::error("PathTracing: HDR output: Present not hooked");
        return;
    }
    realPresent = reinterpret_cast<Present_t>(vtable[Slot_Present]);
    vtable[Slot_Present] = reinterpret_cast<void*>(&Present_Hook);
    VirtualProtect(&vtable[Slot_Present], sizeof(void*), protect, &protect);
}

void pt::Hdr::SceneDone(IDirect3DDevice9* device, IDirect3DSurface9* sceneColor, bool traced)
{
    sceneValid = false;
    if (!Look().on || failed || !traced || device != gameDevice || !sceneColor || !displayHdr)
        return;
    D3DSURFACE_DESC desc{};
    sceneColor->GetDesc(&desc);
    if (desc.Format != D3DFMT_A16B16G16R16F || desc.Width != width || desc.Height != height || !outTex)
    {
        if (!sceneSizeLogged && outTex)
            spdlog::info("PathTracing: HDR output: the scene target ({}x{}, format {}) is not the frame's {}x{} FP16, no highlights",
                desc.Width, desc.Height, static_cast<int>(desc.Format), width, height);
        sceneSizeLogged = sceneSizeLogged || outTex;
        return;
    }
    if (!sceneTex && FAILED(device->CreateTexture(width, height, 1, D3DUSAGE_RENDERTARGET, D3DFMT_A16B16G16R16F, D3DPOOL_DEFAULT,
        &sceneTex, nullptr)))
        return;
    Copy(device, sceneColor, sceneTex, sceneValid);
}

void PathTracing_HdrBeforeUi()
{
    if (uiValid || !Look().on || failed || !gameDevice || !beforeUiTex || !PathTracing_Enabled() || !displayHdr)
        return;
    IDirect3DSurface9* backBuffer = nullptr;
    if (FAILED(gameDevice->GetBackBuffer(0, 0, D3DBACKBUFFER_TYPE_MONO, &backBuffer)) || !backBuffer)
        return;
    Copy(gameDevice, backBuffer, beforeUiTex, uiValid);
    backBuffer->Release();
}

void PathTracing_HdrDeviceReset()
{
    ReleaseD3D9();
}

bool PathTracing_Hdr()
{
    return bPtHdr != 0;
}

bool PathTracing_SetHdr(bool on)
{
    auto requested = bPtHdr;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPtHdr.value = requested.value;
    spdlog::info("PathTracing: HDR output {}", on ? "on" : "off");
    return true;
}

PathTracingHdrLook PathTracing_HdrSaved()
{
    return SavedLook();
}

bool PathTracing_SetHdrLook(const PathTracingHdrLook& look)
{
    const PathTracingHdrLook saved = SavedLook();
    bool ok = true;
    auto write = [&ok](auto& setting, float value)
    {
        auto requested = setting;
        requested.value = value;
        if (Config::Write(requested))
            setting.value = value;
        else
            ok = false;
    };
    if (look.on != saved.on)
        write(bPtHdr, look.on ? 1.0f : 0.0f);
    if (look.peak != saved.peak)
        write(nPtHdrPeak, look.peak);
    if (look.paper != saved.paper)
        write(nPtHdrPaperWhite, look.paper);
    if (look.ui != saved.ui)
        write(nPtHdrUiNits, look.ui);
    if (look.highlights != saved.highlights)
        write(fPtHdrHighlights, look.highlights);
    spdlog::info("PathTracing: HDR output {}, peak {:.0f}, paper white {:.0f}, HUD and menus {:.0f} nits (0: automatic), highlights {:.2f}",
        bPtHdr ? "on" : "off", static_cast<float>(nPtHdrPeak), static_cast<float>(nPtHdrPaperWhite),
        static_cast<float>(nPtHdrUiNits), static_cast<float>(fPtHdrHighlights));
    return ok;
}

void PathTracing_HdrPreview(const PathTracingHdrLook& look)
{
    previewLook = look;
    previewUntil = GetTickCount64() + 300;
}

PathTracingHdrState PathTracing_HdrState()
{
    if (failed)
        return PathTracingHdrState::Failed;
    if (!PathTracing_Enabled())
        return PathTracingHdrState::NoPathTracing;
    if (presentSeen && !lastWindowed)
        return PathTracingHdrState::FullScreen;
    if (displayKnown && !displayHdr)
        return PathTracingHdrState::DisplayNotHdr;
    return PathTracingHdrState::Ready;
}

float PathTracing_HdrDisplayPeak()
{
    return displayKnown ? displayPeak : 0.0f;
}

float PathTracing_HdrDisplayWhite()
{
    return displayKnown ? displayWhite : 0.0f;
}

void PathTracing_HdrFinalInputs(IDirect3DBaseTexture9* exposure, IDirect3DBaseTexture9* bloom, IDirect3DBaseTexture9* scene)
{
    ReleaseInputs();
    // PathTracingHdrDebug & 8: the game's exposure every 120 final passes, HDR or not, traced or not, and its scene (the
    // game's units, before exposure and bloom) at a few places of the screen, a 9x9 block's mean luminance
    static uint32_t exposureFrames = 0;
    if ((bPtHdrDebug & 8) && exposure && ++exposureFrames % 120 == 0)
    {
        IDirect3DDevice9* device = nullptr;
        if (SUCCEEDED(exposure->GetDevice(&device)) && device)
        {
            Readback read, sceneRead;
            std::string places;
            if (scene && ReadBack(device, scene, sceneRead))
            {
                if (sceneRead.desc.Format == D3DFMT_A16B16G16R16F)
                {
                    // Seven places (the bank's monitor room: lamp spot, its edge, the wall below, the right wall's lamp and
                    // below it, the floor, a desk), 9x9 blocks; then a 4x4 grid of the whole screen, every 4th pixel
                    struct Area { float u, v; int half, step; };
                    std::vector<Area> areas{ { 0.500f, 0.153f, 4, 1 }, { 0.414f, 0.292f, 4, 1 }, { 0.535f, 0.361f, 4, 1 }, { 0.828f, 0.194f, 4, 1 },
                                             { 0.773f, 0.639f, 4, 1 }, { 0.688f, 0.833f, 4, 1 }, { 0.281f, 0.597f, 4, 1 } };
                    const int w = static_cast<int>(sceneRead.desc.Width), h = static_cast<int>(sceneRead.desc.Height);
                    for (int gy = 0; gy < 4; ++gy)
                        for (int gx = 0; gx < 4; ++gx)
                            areas.push_back({ (gx + 0.5f) / 4.0f, (gy + 0.5f) / 4.0f, -1, 4 });
                    for (size_t i = 0; i < areas.size(); ++i)
                    {
                        const auto& a = areas[i];
                        const int cx = static_cast<int>(a.u * w), cy = static_cast<int>(a.v * h);
                        const int hx = a.half >= 0 ? a.half : w / 8, hy = a.half >= 0 ? a.half : h / 8;
                        if (i == 7)
                            places += " | grid";
                        double sum = 0.0;
                        int n = 0;
                        for (int y = std::max(cy - hy, 0); y <= std::min(cy + hy, h - 1); y += a.step)
                            for (int x = std::max(cx - hx, 0); x <= std::min(cx + hx, w - 1); x += a.step)
                            {
                                const auto* px = reinterpret_cast<const uint16_t*>(static_cast<const uint8_t*>(sceneRead.locked.pBits) +
                                    y * sceneRead.locked.Pitch) + 4 * x;
                                sum += 0.2126 * HalfToFloat(px[0]) + 0.7152 * HalfToFloat(px[1]) + 0.0722 * HalfToFloat(px[2]);
                                ++n;
                            }
                        places += std::format(" {:.3f}", n ? sum / n : 0.0);
                    }
                }
                else
                    places = std::format(" (format {})", static_cast<int>(sceneRead.desc.Format));
            }
            if (ReadBack(device, exposure, read) && read.desc.Format == D3DFMT_A16B16G16R16F)
                spdlog::info("PathTracing: the game's exposure {:.3f}{}; scene at the places:{}", HalfToFloat(*static_cast<const uint16_t*>(read.locked.pBits)),
                    PathTracing_Enabled() ? "" : " (path tracing off)", places);
            device->Release();
        }
    }
    if (!Look().on || failed)
        return;
    static int orderLogged = 0;
    if (orderLogged < 3)
    {
        ++orderLogged;
        spdlog::info("PathTracing: HDR output: the final pass ({} exposure, {} bloom), the scene {} taken before it", exposure != nullptr,
            bloom != nullptr, sceneValid ? "was" : "was not");
    }
    exposureTex = exposure;
    bloomTex = bloom;
    if (exposureTex)
        exposureTex->AddRef();
    if (bloomTex)
        bloomTex->AddRef();
}
