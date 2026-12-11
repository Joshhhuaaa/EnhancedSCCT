#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "pt_device.hpp"
#include "pt_backend_internal.hpp"
#include "pt_hdr_output.hpp"

#include <dxgi1_4.h>

// splintercell3.exe imports d3d9.dll!Direct3DCreate9 and calls it once from UD3DRenderDevice init, after PreInit.
// The import is redirected; the D3D12 device is created inside the hook rather than in Install, which runs under
// the loader lock. d3d12.dll, dxgi.dll and Direct3DCreate9On12 are resolved at run time so the ASI still loads on
// Windows 7 and on GPUs without DXR.

namespace
{
    using Direct3DCreate9_t   = IDirect3D9* (WINAPI*)(UINT);
    using Direct3DCreate9Ex_t = HRESULT (WINAPI*)(UINT, IDirect3D9Ex**);
    using CreateDXGIFactory1_t = HRESULT (WINAPI*)(REFIID, void**);
    using CreateDevice_t  = HRESULT (STDMETHODCALLTYPE*)(IDirect3D9*, UINT, D3DDEVTYPE, HWND, DWORD, D3DPRESENT_PARAMETERS*, IDirect3DDevice9**);
    using CreateTexture_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, UINT, UINT, UINT, DWORD, D3DFORMAT, D3DPOOL, IDirect3DTexture9**, HANDLE*);

    using CreateVertexBuffer_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, UINT, DWORD, DWORD, D3DPOOL, IDirect3DVertexBuffer9**, HANDLE*);
    using CreateIndexBuffer_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, UINT, DWORD, D3DFORMAT, D3DPOOL, IDirect3DIndexBuffer9**, HANDLE*);
    using CreateCubeTexture_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, UINT, UINT, DWORD, D3DFORMAT, D3DPOOL, IDirect3DCubeTexture9**, HANDLE*);
    using CreateVolumeTexture_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, UINT, UINT, UINT, UINT, DWORD, D3DFORMAT, D3DPOOL, IDirect3DVolumeTexture9**, HANDLE*);
    using DrawPrimitive_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, D3DPRIMITIVETYPE, UINT, UINT);
    using DrawIndexedPrimitive_t = HRESULT (STDMETHODCALLTYPE*)(IDirect3DDevice9*, D3DPRIMITIVETYPE, INT, UINT, UINT, UINT, UINT);
    DrawPrimitive_t realDrawPrimitive = nullptr;
    DrawIndexedPrimitive_t realDrawIndexedPrimitive = nullptr;
    pt::Device::DrawFilter_t drawFilter = nullptr;   // set only while the game's engine draws (pt_capture.cpp)
    constexpr size_t Slot_DrawPrimitive = 81, Slot_DrawIndexedPrimitive = 82;

    HRESULT STDMETHODCALLTYPE DrawPrimitive_Hook(IDirect3DDevice9* self, D3DPRIMITIVETYPE type, UINT start, UINT count)
    {
        if (drawFilter && drawFilter(self))
            return D3D_OK;
        return realDrawPrimitive(self, type, start, count);
    }

    HRESULT STDMETHODCALLTYPE DrawIndexedPrimitive_Hook(IDirect3DDevice9* self, D3DPRIMITIVETYPE type, INT base, UINT minIndex,
        UINT vertices, UINT start, UINT count)
    {
        if (drawFilter && drawFilter(self))
            return D3D_OK;
        return realDrawIndexedPrimitive(self, type, base, minIndex, vertices, start, count);
    }

    CreateVertexBuffer_t realCreateVertices = nullptr;
    CreateIndexBuffer_t realCreateIndices = nullptr;
    CreateCubeTexture_t realCreateCubeTexture = nullptr;
    CreateVolumeTexture_t realCreateVolumeTexture = nullptr;

    // IDirect3D9 and IDirect3DDevice9 vtable slots
    constexpr size_t Slot_CreateDevice        = 16;
    constexpr size_t Slot_CreateTexture       = 23;
    constexpr size_t Slot_CreateVolumeTexture = 24;
    constexpr size_t Slot_CreateCubeTexture   = 25;

    Direct3DCreate9_t realCreate9 = nullptr;
    CreateDevice_t    realCreateDevice = nullptr;
    CreateTexture_t   realCreateTexture = nullptr;

    bool                d3d12Tried = false;
    bool                using9On12Ex = false;
    ID3D12Device5*      device12 = nullptr;
    ID3D12CommandQueue* queue = nullptr;
    PFN_Direct3DCreate9On12 GetCreate9On12()
    {
        auto d3d9 = GetModuleHandleW(L"d3d9.dll");
        return d3d9 ? reinterpret_cast<PFN_Direct3DCreate9On12>(GetProcAddress(d3d9, "Direct3DCreate9On12")) : nullptr;
    }
    PFN_Direct3DCreate9On12Ex GetCreate9On12Ex()
    {
        auto d3d9 = GetModuleHandleW(L"d3d9.dll");
        return d3d9 ? reinterpret_cast<PFN_Direct3DCreate9On12Ex>(GetProcAddress(d3d9, "Direct3DCreate9On12Ex")) : nullptr;
    }
    std::vector<IDirect3D9*> on12Factories;
    bool active = false;

    template <typename T>
    void Drop(T*& object)
    {
        if (object)
            object->Release();
        object = nullptr;
    }

    template <typename Fn>
    bool PatchVtable(void* object, size_t slot, void* detour, Fn& original)
    {
        void** vtable = *static_cast<void***>(object);
        if (vtable[slot] == detour)
            return true;

        DWORD oldProtect;
        if (!VirtualProtect(&vtable[slot], sizeof(void*), PAGE_READWRITE, &oldProtect))
            return false;
        original = reinterpret_cast<Fn>(vtable[slot]);
        vtable[slot] = detour;
        VirtualProtect(&vtable[slot], sizeof(void*), oldProtect, &oldProtect);
        return true;
    }

    // D3D9 adapter 0 is the one driving the primary display; its LUID picks the same GPU in DXGI
    bool DefaultAdapterLuid(LUID& luid)
    {
        auto d3d9 = GetModuleHandleW(L"d3d9.dll");
        auto create9Ex = d3d9 ? reinterpret_cast<Direct3DCreate9Ex_t>(GetProcAddress(d3d9, "Direct3DCreate9Ex")) : nullptr;
        IDirect3D9Ex* d3d = nullptr;
        if (!create9Ex || FAILED(create9Ex(D3D_SDK_VERSION, &d3d)) || !d3d)
            return false;

        const bool ok = SUCCEEDED(d3d->GetAdapterLUID(D3DADAPTER_DEFAULT, &luid));
        d3d->Release();
        return ok;
    }

    IDXGIAdapter1* FindAdapter()
    {
        static const auto dxgi = LoadLibraryW(L"dxgi.dll");
        auto createFactory = dxgi ? reinterpret_cast<CreateDXGIFactory1_t>(GetProcAddress(dxgi, "CreateDXGIFactory1")) : nullptr;
        IDXGIFactory1* factory = nullptr;
        if (!createFactory || FAILED(createFactory(__uuidof(IDXGIFactory1), reinterpret_cast<void**>(&factory))))
            return nullptr;

        LUID luid{};
        const bool haveLuid = DefaultAdapterLuid(luid);

        IDXGIAdapter1* chosen = nullptr;
        IDXGIAdapter1* adapter = nullptr;
        for (UINT i = 0; SUCCEEDED(factory->EnumAdapters1(i, &adapter)); i++)
        {
            DXGI_ADAPTER_DESC1 desc{};
            adapter->GetDesc1(&desc);
            const bool match = haveLuid
                ? desc.AdapterLuid.LowPart == luid.LowPart && desc.AdapterLuid.HighPart == luid.HighPart
                : i == 0;
            if (match && !chosen)
                chosen = adapter;
            else
                adapter->Release();
        }
        factory->Release();
        return chosen;
    }

    bool ShaderModel65(ID3D12Device5* device)
    {
        D3D12_FEATURE_DATA_SHADER_MODEL model{ D3D_SHADER_MODEL_6_5 };
        return SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_SHADER_MODEL, &model, sizeof(model))) &&
            model.HighestShaderModel >= D3D_SHADER_MODEL_6_5;
    }

    // DRED, the runtime's device removed extended data: it records the operations each command list completes on the
    // GPU and the allocations a page fault touched, for ReportRemoval. Set before the device is created; D3D9On12's
    // command lists run on this device, so it covers the game's work too.
    Config::Value bPtDred("Graphics", "PathTracingDred", 1);

    void EnableDred(HMODULE d3d12)
    {
        if (bPtDred == 0)
        {
            spdlog::info("PathTracing: device removed reporting (DRED) off");
            return;
        }
        auto getDebug = reinterpret_cast<PFN_D3D12_GET_DEBUG_INTERFACE>(GetProcAddress(d3d12, "D3D12GetDebugInterface"));
        ID3D12DeviceRemovedExtendedDataSettings* settings = nullptr;
        if (!getDebug || FAILED(getDebug(__uuidof(ID3D12DeviceRemovedExtendedDataSettings), reinterpret_cast<void**>(&settings))) ||
            !settings)
        {
            spdlog::warn("PathTracing: device removed reporting (DRED) unavailable");
            return;
        }
        settings->SetAutoBreadcrumbsEnablement(D3D12_DRED_ENABLEMENT_FORCED_ON);
        settings->SetPageFaultEnablement(D3D12_DRED_ENABLEMENT_FORCED_ON);
        settings->Release();
        spdlog::info("PathTracing: device removed reporting (DRED) on: breadcrumbs and page faults");
    }

    const char* BreadcrumbOp(D3D12_AUTO_BREADCRUMB_OP op)
    {
        static constexpr const char* names[] = { "SetMarker", "BeginEvent", "EndEvent", "DrawInstanced", "DrawIndexedInstanced",
            "ExecuteIndirect", "Dispatch", "CopyBufferRegion", "CopyTextureRegion", "CopyResource", "CopyTiles",
            "ResolveSubresource", "ClearRenderTargetView", "ClearUnorderedAccessView", "ClearDepthStencilView",
            "ResourceBarrier", "ExecuteBundle", "Present", "ResolveQueryData", "BeginSubmission", "EndSubmission",
            "DecodeFrame", "ProcessFrames", "AtomicCopyBufferUint", "AtomicCopyBufferUint64", "ResolveSubresourceRegion",
            "WriteBufferImmediate", "DecodeFrame1", "SetProtectedResourceSession", "DecodeFrame2", "ProcessFrames1",
            "BuildRaytracingAccelerationStructure", "EmitRaytracingAccelerationStructurePostbuildInfo",
            "CopyRaytracingAccelerationStructure", "DispatchRays", "InitializeMetaCommand", "ExecuteMetaCommand",
            "EstimateMotion", "ResolveMotionVectorHeap", "SetPipelineState1", "InitializeExtensionCommand",
            "ExecuteExtensionCommand", "DispatchMesh", "EncodeFrame", "ResolveEncoderOutputMetadata" };
        const auto i = static_cast<size_t>(op);
        return i < std::size(names) ? names[i] : "?";
    }

    std::string DebugName(const char* narrow, const wchar_t* wide)
    {
        if (narrow && *narrow)
            return narrow;
        if (wide && *wide)
        {
            char name[128] = {};
            WideCharToMultiByte(CP_UTF8, 0, wide, -1, name, sizeof(name) - 1, nullptr, nullptr);
            return name;
        }
        return "unnamed";
    }

    // When the device is removed, every fence of it signals UINT64_MAX: a fence waited on for that value tells at once, on
    // a thread pool thread, before the game trips over the dead device in a frame or two (its buffer locks fail and it
    // writes through the null pointer). A crash while the device is removed goes the same way.
    ID3D12Fence* removalFence = nullptr;
    HANDLE       removalEvent = nullptr;
    HANDLE       removalWait = nullptr;

    void CALLBACK DeviceRemoved(void*, BOOLEAN)
    {
        pt::Device::CloseLostDevice("the device removed signal");
    }

    LONG CALLBACK CrashAfterRemoval(EXCEPTION_POINTERS* info)
    {
        if (info->ExceptionRecord->ExceptionCode == EXCEPTION_ACCESS_VIOLATION && device12 &&
            FAILED(device12->GetDeviceRemovedReason()))
            pt::Device::CloseLostDevice("a crash after the device was removed");
        return EXCEPTION_CONTINUE_SEARCH;
    }

    void WatchRemoval()
    {
        removalEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);
        if (!removalEvent || FAILED(device12->CreateFence(0, D3D12_FENCE_FLAG_NONE, __uuidof(ID3D12Fence),
                reinterpret_cast<void**>(&removalFence))) ||
            FAILED(removalFence->SetEventOnCompletion(UINT64_MAX, removalEvent)) ||
            !RegisterWaitForSingleObject(&removalWait, removalEvent, &DeviceRemoved, nullptr, INFINITE, WT_EXECUTEONLYONCE))
            spdlog::warn("PathTracing: no device removed signal; a lost device is noticed only when the game resets it");
        AddVectoredExceptionHandler(1, &CrashAfterRemoval);
    }

    bool CreateCompatibleDevice(ID3D12Device5*& device)
    {
        static const auto d3d12 = LoadLibraryW(L"d3d12.dll");
        auto createDevice = d3d12 ? reinterpret_cast<PFN_D3D12_CREATE_DEVICE>(GetProcAddress(d3d12, "D3D12CreateDevice")) : nullptr;
        if (!createDevice || !GetCreate9On12())
        {
            spdlog::info("PathTracing: d3d12.dll or Direct3DCreate9On12 not available, native D3D9");
            return false;
        }
        EnableDred(d3d12);

        IDXGIAdapter1* adapter = FindAdapter();
        DXGI_ADAPTER_DESC1 desc{};
        if (adapter)
            adapter->GetDesc1(&desc);

        const HRESULT hr = createDevice(adapter, D3D_FEATURE_LEVEL_11_0, __uuidof(ID3D12Device5), reinterpret_cast<void**>(&device));
        Drop(adapter);
        if (FAILED(hr))
        {
            spdlog::info("PathTracing: no ID3D12Device5 on the default adapter ({:08X}), native D3D9", static_cast<uint32_t>(hr));
            return false;
        }

        D3D12_FEATURE_DATA_D3D12_OPTIONS5 options5{};
        D3D12_FEATURE_DATA_D3D12_OPTIONS options{};
        const bool dxr11 = SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS5, &options5, sizeof(options5))) &&
            options5.RaytracingTier >= D3D12_RAYTRACING_TIER_1_1;
        const bool binding = SUCCEEDED(device->CheckFeatureSupport(D3D12_FEATURE_D3D12_OPTIONS, &options, sizeof(options))) &&
            options.ResourceBindingTier >= D3D12_RESOURCE_BINDING_TIER_2 && options.TypedUAVLoadAdditionalFormats;
        const bool sm65 = ShaderModel65(device);

        char name[128] = {};
        WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, name, sizeof(name) - 1, nullptr, nullptr);
        spdlog::info("PathTracing: D3D12 on {}, raytracing tier {:#x}, SM 6.5 {}, binding tier {}, typed UAV loads {}",
            name, static_cast<int>(options5.RaytracingTier), sm65,
            static_cast<int>(options.ResourceBindingTier), !!options.TypedUAVLoadAdditionalFormats);

        if (!dxr11 || !sm65 || !binding)
        {
            spdlog::info("PathTracing: GPU lacks DXR 1.1 / SM 6.5 / binding tier 2, native D3D9");
            Drop(device);
            return false;
        }

        return true;
    }

    bool CreateD3D12()
    {
        if (!CreateCompatibleDevice(device12))
            return false;

        D3D12_COMMAND_QUEUE_DESC queueDesc{};
        queueDesc.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
        queueDesc.Flags = D3D12_COMMAND_QUEUE_FLAG_NONE;
        if (FAILED(device12->CreateCommandQueue(&queueDesc, __uuidof(ID3D12CommandQueue), reinterpret_cast<void**>(&queue))))
        {
            spdlog::error("PathTracing: command queue creation failed, native D3D9");
            Drop(device12);
            return false;
        }
        queue->SetName(L"EnhancedSCCT and D3D9On12");   // for DRED (pt::Device::ReportRemoval)
        WatchRemoval();
        return true;
    }

    HRESULT STDMETHODCALLTYPE CreateTexture_Hook(IDirect3DDevice9* self, UINT width, UINT height, UINT levels, DWORD usage,
        D3DFORMAT format, D3DPOOL pool, IDirect3DTexture9** texture, HANDLE* shared)
    {
        if (using9On12Ex && pool == D3DPOOL_MANAGED)
        {
            pool = D3DPOOL_DEFAULT;
            usage |= D3DUSAGE_DYNAMIC;
        }
        const HRESULT hr = realCreateTexture(self, width, height, levels, usage, format, pool, texture, shared);
        // A new texture may reuse the address of one the backend copied
        if (SUCCEEDED(hr) && texture && *texture)
            pt::bk::ForgetTexture(*texture);
        return hr;
    }

    HRESULT STDMETHODCALLTYPE CreateCubeTexture_Hook(IDirect3DDevice9* self, UINT edgeLength, UINT levels, DWORD usage,
        D3DFORMAT format, D3DPOOL pool, IDirect3DCubeTexture9** texture, HANDLE* shared)
    {
        if (using9On12Ex && pool == D3DPOOL_MANAGED)
        {
            pool = D3DPOOL_DEFAULT;
            usage |= D3DUSAGE_DYNAMIC;
        }
        return realCreateCubeTexture(self, edgeLength, levels, usage, format, pool, texture, shared);
    }

    HRESULT STDMETHODCALLTYPE CreateVolumeTexture_Hook(IDirect3DDevice9* self, UINT width, UINT height, UINT depth, UINT levels,
        DWORD usage, D3DFORMAT format, D3DPOOL pool, IDirect3DVolumeTexture9** texture, HANDLE* shared)
    {
        if (using9On12Ex && pool == D3DPOOL_MANAGED)
        {
            pool = D3DPOOL_DEFAULT;
            usage |= D3DUSAGE_DYNAMIC;
        }
        return realCreateVolumeTexture(self, width, height, depth, levels, usage, format, pool, texture, shared);
    }

    template<typename Create>
    HRESULT CreateReadableGeometry(IDirect3DDevice9* device, DWORD usage, D3DPOOL pool, Create create)
    {
        if (using9On12Ex && pool == D3DPOOL_MANAGED)
            pool = D3DPOOL_DEFAULT;
        if (pool == D3DPOOL_DEFAULT && (usage & D3DUSAGE_WRITEONLY))
        {
            IDirect3DDevice9On12* on12 = nullptr;
            if (SUCCEEDED(device->QueryInterface(__uuidof(IDirect3DDevice9On12), reinterpret_cast<void**>(&on12))))
            {
                on12->Release();
                const HRESULT hr = create(usage & ~D3DUSAGE_WRITEONLY, pool);
                if (SUCCEEDED(hr))
                    return hr;
            }
        }
        return create(usage, pool);
    }

    HRESULT STDMETHODCALLTYPE CreateVertices(IDirect3DDevice9* self, UINT bytes, DWORD usage, DWORD fvf, D3DPOOL pool,
        IDirect3DVertexBuffer9** result, HANDLE* shared)
    {
        return CreateReadableGeometry(self, usage, pool, [&](DWORD flags, D3DPOOL actualPool) {
            return realCreateVertices(self, bytes, flags, fvf, actualPool, result, shared);
        });
    }

    HRESULT STDMETHODCALLTYPE CreateIndices(IDirect3DDevice9* self, UINT bytes, DWORD usage, D3DFORMAT format, D3DPOOL pool,
        IDirect3DIndexBuffer9** result, HANDLE* shared)
    {
        return CreateReadableGeometry(self, usage, pool, [&](DWORD flags, D3DPOOL actualPool) {
            return realCreateIndices(self, bytes, flags, format, actualPool, result, shared);
        });
    }

    // Each vision filter mesh has 64 x 64 packed DWORD vertices. The game's fill loop writes
    // all 16 KiB, but its Lock call specifies the vertex count in bytes. D3D9On12 uploads only
    // the locked quarter, leaving most of the fullscreen filter mesh undefined.
    void FixVisionGridUpload()
    {
        auto lock = hook::pattern("55 8D 4C 24 14 51 68 00 10 00 00 55 50 89 6C 24 24 FF 52 2C 8B 74 24 10");
        if (lock.size() != 1)
        {
            spdlog::warn("VisionGridUpload: vertex buffer lock pattern not found");
            return;
        }

        constexpr uint32_t gridBytes = 64 * 64 * sizeof(DWORD);
        injector::WriteMemory<uint32_t>(lock.get_first(7), gridBytes, true);
        spdlog::info("VisionGridUpload: locking all {} bytes of the vision filter meshes", gridBytes);
    }

    HRESULT STDMETHODCALLTYPE CreateDevice_Hook(IDirect3D9* self, UINT adapter, D3DDEVTYPE type, HWND window, DWORD flags,
        D3DPRESENT_PARAMETERS* parameters, IDirect3DDevice9** result)
    {
        const bool on12Factory = std::find(on12Factories.begin(), on12Factories.end(), self) != on12Factories.end();
        // The raster albedo pass saves and restores shader constants, which a pure device cannot report
        if (on12Factory)
            flags &= ~D3DCREATE_PUREDEVICE;
        const HRESULT hr = realCreateDevice(self, adapter, type, window, flags, parameters, result);
        if (FAILED(hr) || !result || !*result || !on12Factory)
            return hr;

        IDirect3DDevice9On12* on12 = nullptr;
        if (FAILED((*result)->QueryInterface(__uuidof(IDirect3DDevice9On12), reinterpret_cast<void**>(&on12))) || !on12)
        {
            spdlog::error("PathTracing: the device has no IDirect3DDevice9On12, tracing unavailable");
            return hr;
        }
        on12->Release();

        if (!PatchVtable(*result, Slot_CreateTexture, reinterpret_cast<void*>(&CreateTexture_Hook), realCreateTexture))
            spdlog::warn("PathTracing: CreateTexture hook failed, texture cache cannot see reused pointers");
        if (using9On12Ex)
        {
            PatchVtable(*result, Slot_CreateVolumeTexture, reinterpret_cast<void*>(&CreateVolumeTexture_Hook), realCreateVolumeTexture);
            PatchVtable(*result, Slot_CreateCubeTexture, reinterpret_cast<void*>(&CreateCubeTexture_Hook), realCreateCubeTexture);
        }

        if (!PatchVtable(*result, 26, reinterpret_cast<void*>(&CreateVertices), realCreateVertices))
            spdlog::warn("PathTracing: default-pool vertex buffers may be unreadable");
        if (!PatchVtable(*result, 27, reinterpret_cast<void*>(&CreateIndices), realCreateIndices))
            spdlog::warn("PathTracing: default-pool index buffers may be unreadable");

        if (!PatchVtable(*result, Slot_DrawPrimitive, reinterpret_cast<void*>(&DrawPrimitive_Hook), realDrawPrimitive) ||
            !PatchVtable(*result, Slot_DrawIndexedPrimitive, reinterpret_cast<void*>(&DrawIndexedPrimitive_Hook), realDrawIndexedPrimitive))
            spdlog::warn("PathTracing: draw hooks failed, the game's unneeded draws still run");

        if (!active)
            FixVisionGridUpload();
        pt::bk::SelfTestInstall(*result);
        pt::Hdr::Install(*result);
        active = true;
        // Compile D3D12 pipelines and allocate arenas while 32-bit VA space is plentiful
        pt::Backend::Ready();
        spdlog::info("PathTracing: D3D9 device created on D3D12 (9On12), adapter {}", adapter);
        return hr;
    }

    IDirect3D9* WINAPI Direct3DCreate9_Hook(UINT sdkVersion)
    {
        if (!d3d12Tried)
        {
            d3d12Tried = true;
            CreateD3D12();
        }
        if (!device12)
            return realCreate9(sdkVersion);

        D3D9ON12_ARGS args{};
        args.Enable9On12 = TRUE;
        args.pD3D12Device = device12;
        args.ppD3D12Queues[0] = queue;
        args.NumQueues = 1;
        IDirect3D9* d3d = GetCreate9On12()(sdkVersion, &args, 1);
        using9On12Ex = false;
        if (d3d)
        {
            D3DCAPS9 caps{};
            if (FAILED(d3d->GetDeviceCaps(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, &caps)))
            {
                d3d->Release();
                d3d = nullptr;
                if (auto createEx = GetCreate9On12Ex())
                {
                    IDirect3D9Ex* d3dEx = nullptr;
                    if (SUCCEEDED(createEx(sdkVersion, &args, 1, &d3dEx)) && d3dEx)
                    {
                        d3d = d3dEx;
                        using9On12Ex = true;
                        spdlog::info("PathTracing: using Direct3DCreate9On12Ex (display standby fallback)");
                    }
                }
            }
        }
        if (!d3d)
        {
            spdlog::error("PathTracing: Direct3DCreate9On12 failed, native D3D9");
            return realCreate9(sdkVersion);
        }

        if (!PatchVtable(d3d, Slot_CreateDevice, reinterpret_cast<void*>(&CreateDevice_Hook), realCreateDevice))
        {
            spdlog::error("PathTracing: CreateDevice hook failed, native D3D9");
            d3d->Release();
            return realCreate9(sdkVersion);
        }

        on12Factories.push_back(d3d);
        return d3d;
    }
}

void pt::Device::Install(bool useDx12)
{
    if (!useDx12)
    {
        spdlog::info("PathTracing: off, native D3D9");
        return;
    }

    HMODULE exe = GetModuleHandleW(nullptr);
    realCreate9 = reinterpret_cast<Direct3DCreate9_t>(Memory::ReadIAT(exe, "d3d9.dll", "Direct3DCreate9"));
    if (!realCreate9 || !Memory::WriteIAT(exe, "d3d9.dll", "Direct3DCreate9", reinterpret_cast<void*>(&Direct3DCreate9_Hook)))
    {
        spdlog::error("PathTracing: Direct3DCreate9 import not found, native D3D9");
        return;
    }
    spdlog::info("PathTracing: Direct3DCreate9 hooked, the device is created on D3D12 if the GPU supports DXR 1.1");
}

bool pt::Device::Active()
{
    return active;
}

bool pt::Device::Supported()
{
    if (active)
        return true;
    static const bool supported = [] {
        ID3D12Device5* probe = nullptr;
        const bool compatible = CreateCompatibleDevice(probe);
        Drop(probe);
        return compatible;
    }();
    return supported;
}

uint32_t pt::Device::VendorId()
{
    static const uint32_t vendor = [] {
        IDXGIAdapter1* adapter = FindAdapter();
        DXGI_ADAPTER_DESC1 desc{};
        if (adapter)
        {
            adapter->GetDesc1(&desc);
            adapter->Release();
        }
        return static_cast<uint32_t>(desc.VendorId);
    }();
    return vendor;
}

void pt::Device::SetDrawFilter(DrawFilter_t filter)
{
    drawFilter = filter;
}

ID3D12Device5* pt::Device::D3D12()
{
    return active ? device12 : nullptr;
}

ID3D12CommandQueue* pt::Device::Queue()
{
    return active ? queue : nullptr;
}

bool pt::Device::ReportRemoval(const char* where)
{
    if (!device12)
        return false;
    const HRESULT reason = device12->GetDeviceRemovedReason();
    if (SUCCEEDED(reason))
        return false;
    static bool reported = false;
    if (reported)
        return true;
    reported = true;

    const char* meaning = reason == DXGI_ERROR_DEVICE_HUNG ? "the GPU stopped responding" :
        reason == DXGI_ERROR_DEVICE_RESET ? "the GPU was reset for a bad command" :
        reason == DXGI_ERROR_DRIVER_INTERNAL_ERROR ? "a driver error" :
        reason == DXGI_ERROR_DEVICE_REMOVED ? "the GPU faulted or its driver was reset" : "unknown";
    spdlog::error("PathTracing: the D3D12 device was removed ({:08X}: {}), noticed by {}", static_cast<uint32_t>(reason), meaning,
        where);

    ID3D12DeviceRemovedExtendedData* dred = nullptr;
    if (FAILED(device12->QueryInterface(__uuidof(ID3D12DeviceRemovedExtendedData), reinterpret_cast<void**>(&dred))) || !dred)
    {
        spdlog::error("PathTracing: DRED: no data (PathTracingDred = 0, or the runtime has none)");
        spdlog::default_logger()->flush();
        return true;
    }

    // Each command list the GPU had not finished: the operations around the one it stopped at (marked >...<)
    D3D12_DRED_AUTO_BREADCRUMBS_OUTPUT crumbs{};
    if (SUCCEEDED(dred->GetAutoBreadcrumbsOutput(&crumbs)))
    {
        uint32_t lists = 0, started = 0, waiting = 0;
        for (auto* node = crumbs.pHeadAutoBreadcrumbNode; node; node = node->pNext)
        {
            ++lists;
            const uint32_t done = node->pLastBreadcrumbValue ? *node->pLastBreadcrumbValue : 0;
            if (done >= node->BreadcrumbCount)
                continue;
            if (done == 0)
            {
                ++waiting;
                continue;
            }
            if (++started > 8 || !node->pCommandHistory)
                continue;
            std::string ops;
            const uint32_t from = done > 8 ? done - 8 : 0;
            const uint32_t to = std::min(node->BreadcrumbCount, done + 3);
            for (uint32_t i = from; i < to; ++i)
                ops += i == done ? fmt::format(" >{}<", BreadcrumbOp(node->pCommandHistory[i]))
                                 : fmt::format(" {}", BreadcrumbOp(node->pCommandHistory[i]));
            spdlog::error("PathTracing: DRED: command list '{}' on queue '{}' finished {} of {} operations:{}",
                DebugName(node->pCommandListDebugNameA, node->pCommandListDebugNameW),
                DebugName(node->pCommandQueueDebugNameA, node->pCommandQueueDebugNameW), done, node->BreadcrumbCount, ops);
        }
        spdlog::error("PathTracing: DRED: {} command lists recorded, {} stopped part way, {} not started", lists, started, waiting);
    }
    else
        spdlog::error("PathTracing: DRED: no breadcrumbs");

    // A page fault: the GPU address and the allocations at it, live and recently freed (a freed one: used after its release)
    D3D12_DRED_PAGE_FAULT_OUTPUT fault{};
    if (SUCCEEDED(dred->GetPageFaultAllocationOutput(&fault)) && fault.PageFaultVA != 0)
    {
        spdlog::error("PathTracing: DRED: page fault at GPU address {:#x}", fault.PageFaultVA);
        auto list = [](const D3D12_DRED_ALLOCATION_NODE* node, const char* kind)
        {
            for (int n = 0; node && n < 16; node = node->pNext, ++n)
                spdlog::error("PathTracing: DRED:   {} allocation there: '{}' (type {})", kind,
                    DebugName(node->ObjectNameA, node->ObjectNameW), static_cast<int>(node->AllocationType));
        };
        list(fault.pHeadExistingAllocationNode, "live");
        list(fault.pHeadRecentFreedAllocationNode, "recently freed");
    }
    else
        spdlog::error("PathTracing: DRED: no page fault recorded (a hang, a timeout or a driver reset)");
    dred->Release();
    spdlog::default_logger()->flush();
    return true;
}

void pt::Device::CloseLostDevice(const char* where)
{
    static std::atomic<bool> closing = false;
    if (closing.exchange(true))
    {
        for (;;)
            Sleep(INFINITE);
    }
    ReportRemoval(where);
    spdlog::error("PathTracing: the graphics device is lost ({}); the game closes", where);
    spdlog::default_logger()->flush();
    ClipCursor(nullptr);   // the game confines the cursor to its window
    MessageBoxW(nullptr,
        L"The graphics device was lost (the GPU stopped or was reset) and cannot be recovered.\n\n"
        L"Splinter Cell: Chaos Theory closes now. Details are in System\\plugins\\EnhancedSCCT.log.",
        L"EnhancedSCCT", MB_OK | MB_ICONERROR | MB_TOPMOST | MB_SETFOREGROUND | MB_SYSTEMMODAL);
    TerminateProcess(GetCurrentProcess(), 1);
    for (;;)
        Sleep(INFINITE);
}
