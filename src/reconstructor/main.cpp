#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <d3d12.h>
#include <dxgi1_4.h>
#include <wrl/client.h>

#include <algorithm>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <cwchar>
#include <filesystem>
#include <string>
#include <vector>

#include "../features/pathtracing/pt_reconstruct_ipc.hpp"
#include "reconstruct_shaders.h"

// AMD FidelityFX SDK 2.4.0 (dynamic loader)
#include "ffx_api.h"
#include "ffx_api_types.h"
#include "dx12/ffx_api_dx12.h"
#include "ffx_denoiser.h"
#include "ffx_upscale.h"

// NVIDIA Streamline SDK 2.14.16 (dynamic interposer)
#include "sl.h"
#include "sl_dlss.h"
#include "sl_dlss_d.h"

using Microsoft::WRL::ComPtr;
using namespace pt::ipc;

namespace
{
    FILE* g_logFile = nullptr;

    void Log(const char* fmt, ...)
    {
        if (!g_logFile)
            return;
        SYSTEMTIME st{};
        GetLocalTime(&st);
        std::fprintf(g_logFile, "[%02u:%02u:%02u.%03u] ", st.wHour, st.wMinute, st.wSecond, st.wMilliseconds);
        va_list ap;
        va_start(ap, fmt);
        std::vfprintf(g_logFile, fmt, ap);
        va_end(ap);
        std::fputc('\n', g_logFile);
        std::fflush(g_logFile);
    }

    // Dynamic AMD FidelityFX Loader API
    struct FfxLoader
    {
        HMODULE dll = nullptr;
        PfnFfxCreateContext  createContext = nullptr;
        PfnFfxDestroyContext destroyContext = nullptr;
        PfnFfxConfigure      configure = nullptr;
        PfnFfxQuery          query = nullptr;
        PfnFfxDispatch       dispatch = nullptr;

        bool Load(const std::wstring& dir)
        {
            const std::wstring path = dir + L"\\amd_fidelityfx_loader_dx12.dll";
            dll = LoadLibraryExW(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
            if (!dll)
                dll = LoadLibraryW(L"amd_fidelityfx_loader_dx12.dll");
            if (!dll)
            {
                Log("FFX: amd_fidelityfx_loader_dx12.dll not found (%lu)", GetLastError());
                return false;
            }
            createContext  = reinterpret_cast<PfnFfxCreateContext>(GetProcAddress(dll, "ffxCreateContext"));
            destroyContext = reinterpret_cast<PfnFfxDestroyContext>(GetProcAddress(dll, "ffxDestroyContext"));
            configure      = reinterpret_cast<PfnFfxConfigure>(GetProcAddress(dll, "ffxConfigure"));
            query          = reinterpret_cast<PfnFfxQuery>(GetProcAddress(dll, "ffxQuery"));
            dispatch       = reinterpret_cast<PfnFfxDispatch>(GetProcAddress(dll, "ffxDispatch"));
            if (!createContext || !destroyContext || !configure || !query || !dispatch)
            {
                Log("FFX: loader missing exports");
                return false;
            }
            return true;
        }
    };

    // Dynamic NVIDIA Streamline Interposer API
    struct SlLoader
    {
        HMODULE dll = nullptr;
        PFun_slInit*               init = nullptr;
        PFun_slShutdown*           shutdown = nullptr;
        PFun_slSetD3DDevice*       setD3DDevice = nullptr;
        PFun_slIsFeatureSupported* isFeatureSupported = nullptr;
        PFun_slGetFeatureFunction* getFeatureFunction = nullptr;
        PFun_slGetNewFrameToken*   getNewFrameToken = nullptr;
        PFun_slSetConstants*       setConstants = nullptr;
        PFun_slSetTagForFrame*     setTagForFrame = nullptr;
        PFun_slEvaluateFeature*    evaluateFeature = nullptr;
        PFun_slFreeResources*      freeResources = nullptr;

        PFun_slDLSSDSetOptions*    dlssdSetOptions = nullptr;
        PFun_slDLSSSetOptions*     dlssSetOptions = nullptr;

        bool initialized = false;
        bool dlssRRSupported = false;
        bool dlssSRSupported = false;

        bool LoadAndInit(const std::wstring& dir, ID3D12Device* dev, LUID adapterLuid)
        {
            const std::wstring path = dir + L"\\sl.interposer.dll";
            dll = LoadLibraryExW(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
            if (!dll)
            {
                Log("SL: sl.interposer.dll not found");
                return false;
            }
            init               = reinterpret_cast<PFun_slInit*>(GetProcAddress(dll, "slInit"));
            shutdown           = reinterpret_cast<PFun_slShutdown*>(GetProcAddress(dll, "slShutdown"));
            setD3DDevice       = reinterpret_cast<PFun_slSetD3DDevice*>(GetProcAddress(dll, "slSetD3DDevice"));
            isFeatureSupported = reinterpret_cast<PFun_slIsFeatureSupported*>(GetProcAddress(dll, "slIsFeatureSupported"));
            getFeatureFunction = reinterpret_cast<PFun_slGetFeatureFunction*>(GetProcAddress(dll, "slGetFeatureFunction"));
            getNewFrameToken   = reinterpret_cast<PFun_slGetNewFrameToken*>(GetProcAddress(dll, "slGetNewFrameToken"));
            setConstants       = reinterpret_cast<PFun_slSetConstants*>(GetProcAddress(dll, "slSetConstants"));
            setTagForFrame     = reinterpret_cast<PFun_slSetTagForFrame*>(GetProcAddress(dll, "slSetTagForFrame"));
            evaluateFeature    = reinterpret_cast<PFun_slEvaluateFeature*>(GetProcAddress(dll, "slEvaluateFeature"));
            freeResources      = reinterpret_cast<PFun_slFreeResources*>(GetProcAddress(dll, "slFreeResources"));
            if (!init || !shutdown || !setD3DDevice || !isFeatureSupported || !getFeatureFunction ||
                !getNewFrameToken || !setConstants || !setTagForFrame || !evaluateFeature)
            {
                Log("SL: interposer missing exports");
                return false;
            }

            const wchar_t* pluginPaths[] = { dir.c_str() };
            const sl::Feature features[] = { sl::kFeatureDLSS_RR, sl::kFeatureDLSS };

            sl::Preferences pref{};
            pref.showConsole = false;
            pref.logLevel = sl::LogLevel::eDefault;
            pref.pathsToPlugins = pluginPaths;
            pref.numPathsToPlugins = 1;
            pref.featuresToLoad = features;
            pref.numFeaturesToLoad = 2;
            pref.renderAPI = sl::RenderAPI::eD3D12;
            pref.flags = sl::PreferenceFlags::eDisableCLStateTracking | sl::PreferenceFlags::eUseFrameBasedResourceTagging;
            pref.applicationId = 231313132; // generic app id for Streamline D3D12
            pref.engine = sl::EngineType::eCustom;

            if (init(pref, sl::kSDKVersion) != sl::Result::eOk)
            {
                Log("SL: slInit failed");
                return false;
            }
            initialized = true;

            if (setD3DDevice(dev) != sl::Result::eOk)
            {
                Log("SL: slSetD3DDevice failed");
                return false;
            }

            sl::AdapterInfo info{};
            info.deviceLUID = reinterpret_cast<uint8_t*>(&adapterLuid);
            info.deviceLUIDSizeInBytes = sizeof(LUID);

            if (isFeatureSupported(sl::kFeatureDLSS_RR, info) == sl::Result::eOk)
            {
                void* fn = nullptr;
                if (getFeatureFunction(sl::kFeatureDLSS_RR, "slDLSSDSetOptions", fn) == sl::Result::eOk && fn)
                {
                    dlssdSetOptions = reinterpret_cast<PFun_slDLSSDSetOptions*>(fn);
                    dlssRRSupported = true;
                }
            }
            if (isFeatureSupported(sl::kFeatureDLSS, info) == sl::Result::eOk)
            {
                void* fn = nullptr;
                if (getFeatureFunction(sl::kFeatureDLSS, "slDLSSSetOptions", fn) == sl::Result::eOk && fn)
                {
                    dlssSetOptions = reinterpret_cast<PFun_slDLSSSetOptions*>(fn);
                    dlssSRSupported = true;
                }
            }
            Log("SL: ready (DLSS-RR=%d, DLSS-SR=%d)", dlssRRSupported ? 1 : 0, dlssSRSupported ? 1 : 0);
            return dlssRRSupported || dlssSRSupported;
        }

        void Shutdown()
        {
            if (initialized && shutdown)
                shutdown();
            initialized = false;
        }
    };

    void Transition(ID3D12GraphicsCommandList* list, ID3D12Resource* res,
        D3D12_RESOURCE_STATES& curState, D3D12_RESOURCE_STATES newState)
    {
        if (!res || curState == newState)
            return;
        D3D12_RESOURCE_BARRIER b{};
        b.Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION;
        b.Transition.pResource = res;
        b.Transition.Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES;
        b.Transition.StateBefore = curState;
        b.Transition.StateAfter = newState;
        list->ResourceBarrier(1, &b);
        curState = newState;
    }

    void UavBarrier(ID3D12GraphicsCommandList* list, ID3D12Resource* res = nullptr)
    {
        D3D12_RESOURCE_BARRIER b{};
        b.Type = D3D12_RESOURCE_BARRIER_TYPE_UAV;
        b.UAV.pResource = res;
        list->ResourceBarrier(1, &b);
    }

    // Simple 4x4 matrix helpers for Streamline constants
    void InvertMatrix4x4(const float m[16], float out[16])
    {
        float inv[16];
        inv[0]  =  m[5]*m[10]*m[15] - m[5]*m[11]*m[14] - m[9]*m[6]*m[15] + m[9]*m[7]*m[14] + m[13]*m[6]*m[11] - m[13]*m[7]*m[10];
        inv[4]  = -m[4]*m[10]*m[15] + m[4]*m[11]*m[14] + m[8]*m[6]*m[15] - m[8]*m[7]*m[14] - m[12]*m[6]*m[11] + m[12]*m[7]*m[10];
        inv[8]  =  m[4]*m[9] *m[15] - m[4]*m[11]*m[13] - m[8]*m[5]*m[15] + m[8]*m[7]*m[13] + m[12]*m[5]*m[11] - m[12]*m[7]*m[9];
        inv[12] = -m[4]*m[9] *m[14] + m[4]*m[10]*m[13] + m[8]*m[5]*m[14] - m[8]*m[6]*m[13] - m[12]*m[5]*m[10] + m[12]*m[6]*m[9];
        inv[1]  = -m[1]*m[10]*m[15] + m[1]*m[11]*m[14] + m[9]*m[2]*m[15] - m[9]*m[3]*m[14] - m[13]*m[2]*m[11] + m[13]*m[3]*m[10];
        inv[5]  =  m[0]*m[10]*m[15] - m[0]*m[11]*m[14] - m[8]*m[2]*m[15] + m[8]*m[3]*m[14] + m[12]*m[2]*m[11] - m[12]*m[3]*m[10];
        inv[9]  = -m[0]*m[9] *m[15] + m[0]*m[11]*m[13] + m[8]*m[1]*m[15] - m[8]*m[3]*m[13] - m[12]*m[1]*m[11] + m[12]*m[3]*m[9];
        inv[13] =  m[0]*m[9] *m[14] - m[0]*m[10]*m[13] - m[8]*m[1]*m[14] + m[8]*m[2]*m[13] + m[12]*m[1]*m[10] - m[12]*m[2]*m[9];
        inv[2]  =  m[1]*m[6] *m[15] - m[1]*m[7] *m[14] - m[5]*m[2]*m[15] + m[5]*m[3]*m[14] + m[13]*m[2]*m[7]  - m[13]*m[3]*m[6];
        inv[6]  = -m[0]*m[6] *m[15] + m[0]*m[7] *m[14] + m[4]*m[2]*m[15] - m[4]*m[3]*m[14] - m[12]*m[2]*m[7]  + m[12]*m[3]*m[6];
        inv[10] =  m[0]*m[5] *m[15] - m[0]*m[7] *m[13] - m[4]*m[1]*m[15] + m[4]*m[3]*m[13] + m[12]*m[1]*m[7]  - m[12]*m[3]*m[5];
        inv[14] = -m[0]*m[5] *m[14] + m[0]*m[6] *m[13] + m[4]*m[1]*m[14] - m[4]*m[2]*m[13] - m[12]*m[1]*m[6]  + m[12]*m[2]*m[5];
        inv[3]  = -m[1]*m[6] *m[11] + m[1]*m[7] *m[10] + m[5]*m[2]*m[11] - m[5]*m[3]*m[10] - m[9] *m[2]*m[7]  + m[9] *m[3]*m[6];
        inv[7]  =  m[0]*m[6] *m[11] - m[0]*m[7] *m[10] - m[4]*m[2]*m[11] + m[4]*m[3]*m[10] + m[8] *m[2]*m[7]  - m[8] *m[3]*m[6];
        inv[11] = -m[0]*m[5] *m[11] + m[0]*m[7] *m[9]  + m[4]*m[1]*m[11] - m[4]*m[3]*m[9]  - m[8] *m[1]*m[7]  + m[8] *m[3]*m[5];
        inv[15] =  m[0]*m[5] *m[10] - m[0]*m[6] *m[9]  - m[4]*m[1]*m[10] + m[4]*m[2]*m[9]  + m[8] *m[1]*m[6]  - m[8] *m[2]*m[5];
        const float det = m[0]*inv[0] + m[1]*inv[4] + m[2]*inv[8] + m[3]*inv[12];
        if (std::fabs(det) < 1e-20f)
        {
            std::memset(out, 0, 16 * sizeof(float));
            out[0] = out[5] = out[10] = out[15] = 1.0f;
            return;
        }
        const float invDet = 1.0f / det;
        for (int i = 0; i < 16; ++i) out[i] = inv[i] * invDet;
    }

    void MulMatrix4x4(const float a[16], const float b[16], float out[16])
    {
        float r[16]{};
        for (int i = 0; i < 4; ++i)
            for (int j = 0; j < 4; ++j)
                r[i * 4 + j] = a[i * 4 + 0] * b[0 * 4 + j] + a[i * 4 + 1] * b[1 * 4 + j] +
                               a[i * 4 + 2] * b[2 * 4 + j] + a[i * 4 + 3] * b[3 * 4 + j];
        std::memcpy(out, r, sizeof(r));
    }

    sl::DLSSMode ToDlssMode(uint32_t qualityMode)
    {
        switch (qualityMode)
        {
        case Quality_NativeAA:         return sl::DLSSMode::eDLAA;
        case Quality_Quality:          return sl::DLSSMode::eMaxQuality;
        case Quality_Balanced:         return sl::DLSSMode::eBalanced;
        case Quality_Performance:      return sl::DLSSMode::eMaxPerformance;
        case Quality_UltraPerformance: return sl::DLSSMode::eUltraPerformance;
        default:                       return sl::DLSSMode::eMaxQuality;
        }
    }

    struct Reconstructor
    {
        uint32_t parentPid = 0;
        std::wstring exeDir;

        ComPtr<ID3D12Device5> device;
        ComPtr<ID3D12CommandQueue> queue;
        ComPtr<ID3D12CommandAllocator> allocators[3];
        ComPtr<ID3D12GraphicsCommandList4> cmdList;
        ComPtr<ID3D12Fence> localFence;
        HANDLE localFenceEvent = nullptr;
        uint64_t localFenceValue = 0;
        uint64_t slotFences[3]{};
        uint32_t slot = 0;

        uint32_t vendorId = 0;
        LUID adapterLuid{};

        // Compose & FinalizeAlpha pipelines
        ComPtr<ID3D12RootSignature> composeRS;
        ComPtr<ID3D12PipelineState> composePSO;
        ComPtr<ID3D12PipelineState> finalizeAlphaPSO;
        ComPtr<ID3D12DescriptorHeap> descHeap;
        uint32_t descInc = 0;

        // Shared resources opened from 32-bit process
        ComPtr<ID3D12Fence> sharedFence;
        ComPtr<ID3D12Resource> sharedTex[Tex_Count];
        D3D12_RESOURCE_STATES sharedState[Tex_Count]{};

        // Internal render-res textures (denoised signals + composed HDR + reactive mask)
        ComPtr<ID3D12Resource> denoisedDirDiff;
        ComPtr<ID3D12Resource> denoisedDirSpec;
        ComPtr<ID3D12Resource> denoisedIndDiff;
        ComPtr<ID3D12Resource> denoisedIndSpec;
        ComPtr<ID3D12Resource> composedHdr;
        // The upscaler's reactive mask (R8): where own water is in front, written by ComposeCS
        ComPtr<ID3D12Resource> reactiveMask;
        D3D12_RESOURCE_STATES internalState[6]{};

        uint32_t renderW = 0, renderH = 0;
        uint32_t displayW = 0, displayH = 0;
        uint32_t activeBackend = Backend_None;
        uint32_t lastFrameIndex = UINT32_MAX;

        FfxLoader ffx;
        ffxContext ffxDenoiserCtx = nullptr;
        ffxContext ffxUpscaleCtx = nullptr;
        std::string ffxDenoiserName;
        std::string ffxUpscalerName;

        SlLoader sl;
        bool slTried = false;

        // GPU time of the steps (SharedBlock::timing): a timestamp before the first and after each, per command slot, read
        // back when the slot comes round again
        enum Mark : uint32_t { Mark_Begin, Mark_Denoised, Mark_Composed, Mark_Upscaled, Mark_End, Mark_Count };
        ComPtr<ID3D12QueryHeap> timeQueries;
        ComPtr<ID3D12Resource> timeReadback;
        double ticksToMs = 0.0;
        bool timeUnavailable = false;
        bool timing = false;          // this frame's list is timed
        bool timed[3]{};              // the slot's last list was timed and resolved

        bool TimingReady()
        {
            if (timeQueries)
                return true;
            if (timeUnavailable)
                return false;
            uint64_t frequency = 0;
            D3D12_QUERY_HEAP_DESC qd{};
            qd.Type = D3D12_QUERY_HEAP_TYPE_TIMESTAMP;
            qd.Count = Mark_Count * 3;
            D3D12_HEAP_PROPERTIES hp{};
            hp.Type = D3D12_HEAP_TYPE_READBACK;
            D3D12_RESOURCE_DESC rd{};
            rd.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER;
            rd.Width = sizeof(uint64_t) * qd.Count;
            rd.Height = 1;
            rd.DepthOrArraySize = 1;
            rd.MipLevels = 1;
            rd.SampleDesc.Count = 1;
            rd.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR;
            if (FAILED(queue->GetTimestampFrequency(&frequency)) || frequency == 0 ||
                FAILED(device->CreateQueryHeap(&qd, IID_PPV_ARGS(&timeQueries))) ||
                FAILED(device->CreateCommittedResource(&hp, D3D12_HEAP_FLAG_NONE, &rd, D3D12_RESOURCE_STATE_COPY_DEST, nullptr,
                    IID_PPV_ARGS(&timeReadback))))
            {
                Log("GPU timestamps are not available, the steps are not timed");
                timeQueries.Reset();
                timeReadback.Reset();
                timeUnavailable = true;
                return false;
            }
            ticksToMs = 1000.0 / static_cast<double>(frequency);
            return true;
        }

        void Stamp(Mark mark)
        {
            if (timing)
                cmdList->EndQuery(timeQueries.Get(), D3D12_QUERY_TYPE_TIMESTAMP, slot * Mark_Count + mark);
        }

        // The slot's last timed list has completed (its fence waited for): its steps into the block
        void CollectTiming(SharedBlock& blk)
        {
            if (!timed[slot])
                return;
            timed[slot] = false;
            void* mapped = nullptr;
            const D3D12_RANGE range{ slot * Mark_Count * sizeof(uint64_t), (slot + 1) * Mark_Count * sizeof(uint64_t) };
            if (FAILED(timeReadback->Map(0, &range, &mapped)) || !mapped)
                return;
            uint64_t ticks[Mark_Count]{};
            std::memcpy(ticks, static_cast<const uint8_t*>(mapped) + range.Begin, sizeof(ticks));
            const D3D12_RANGE none{ 0, 0 };
            timeReadback->Unmap(0, &none);
            for (uint32_t s = 0; s < Step_Count; ++s)
                blk.stepMs[s] = ticks[s + 1] > ticks[s] ? static_cast<float>(static_cast<double>(ticks[s + 1] - ticks[s]) * ticksToMs) : 0.0f;
            ++blk.timedFrames;
        }

        void WaitIdle()
        {
            if (!queue || !localFence)
                return;
            ++localFenceValue;
            if (SUCCEEDED(queue->Signal(localFence.Get(), localFenceValue)))
            {
                if (localFence->GetCompletedValue() < localFenceValue)
                {
                    localFence->SetEventOnCompletion(localFenceValue, localFenceEvent);
                    WaitForSingleObject(localFenceEvent, 10000);
                }
            }
        }

        bool InitDevice(LUID luid)
        {
            adapterLuid = luid;
            ComPtr<IDXGIFactory4> factory;
            if (FAILED(CreateDXGIFactory1(IID_PPV_ARGS(&factory))))
            {
                Log("CreateDXGIFactory1 failed");
                return false;
            }
            ComPtr<IDXGIAdapter1> adapter;
            if (FAILED(factory->EnumAdapterByLuid(luid, IID_PPV_ARGS(&adapter))))
            {
                if (FAILED(factory->EnumAdapters1(0, &adapter)))
                {
                    Log("EnumAdapter failed");
                    return false;
                }
            }
            DXGI_ADAPTER_DESC1 desc{};
            adapter->GetDesc1(&desc);
            vendorId = desc.VendorId;
            char name[128]{};
            WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, name, sizeof(name) - 1, nullptr, nullptr);
            Log("GPU: %s (VendorId=0x%04X, LUID=%08X:%08X)", name, vendorId, luid.HighPart, luid.LowPart);

            if (FAILED(D3D12CreateDevice(adapter.Get(), D3D_FEATURE_LEVEL_12_0, IID_PPV_ARGS(&device))))
            {
                Log("D3D12CreateDevice failed");
                return false;
            }

            D3D12_COMMAND_QUEUE_DESC qd{};
            qd.Type = D3D12_COMMAND_LIST_TYPE_DIRECT;
            if (FAILED(device->CreateCommandQueue(&qd, IID_PPV_ARGS(&queue))))
                return false;

            for (int i = 0; i < 3; ++i)
            {
                if (FAILED(device->CreateCommandAllocator(D3D12_COMMAND_LIST_TYPE_DIRECT, IID_PPV_ARGS(&allocators[i]))))
                    return false;
            }
            if (FAILED(device->CreateCommandList(0, D3D12_COMMAND_LIST_TYPE_DIRECT, allocators[0].Get(), nullptr, IID_PPV_ARGS(&cmdList))))
                return false;
            cmdList->Close();

            if (FAILED(device->CreateFence(0, D3D12_FENCE_FLAG_NONE, IID_PPV_ARGS(&localFence))))
                return false;
            localFenceEvent = CreateEventW(nullptr, FALSE, FALSE, nullptr);

            // Create compose / finalize compute pipelines
            if (FAILED(device->CreateRootSignature(0, PtComposeCS, sizeof(PtComposeCS), IID_PPV_ARGS(&composeRS))))
            {
                Log("CreateRootSignature(Compose) failed");
                return false;
            }
            D3D12_COMPUTE_PIPELINE_STATE_DESC psoDesc{};
            psoDesc.pRootSignature = composeRS.Get();
            psoDesc.CS = { PtComposeCS, sizeof(PtComposeCS) };
            if (FAILED(device->CreateComputePipelineState(&psoDesc, IID_PPV_ARGS(&composePSO))))
            {
                Log("CreateComputePipelineState(ComposeCS) failed");
                return false;
            }
            psoDesc.CS = { PtFinalizeAlphaCS, sizeof(PtFinalizeAlphaCS) };
            if (FAILED(device->CreateComputePipelineState(&psoDesc, IID_PPV_ARGS(&finalizeAlphaPSO))))
            {
                Log("CreateComputePipelineState(FinalizeAlphaCS) failed");
                return false;
            }

            // Descriptor heap: 3 frames * 32 descriptors (Compose SRVs/UAV + Finalize SRVs/UAV)
            D3D12_DESCRIPTOR_HEAP_DESC hd{};
            hd.Type = D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV;
            hd.NumDescriptors = 3 * 32;
            hd.Flags = D3D12_DESCRIPTOR_HEAP_FLAG_SHADER_VISIBLE;
            if (FAILED(device->CreateDescriptorHeap(&hd, IID_PPV_ARGS(&descHeap))))
                return false;
            descInc = device->GetDescriptorHandleIncrementSize(D3D12_DESCRIPTOR_HEAP_TYPE_CBV_SRV_UAV);

            ffx.Load(exeDir);
            return true;
        }

        void DestroyContextsAndResources()
        {
            WaitIdle();
            if (ffxUpscaleCtx && ffx.destroyContext)
            {
                ffx.destroyContext(&ffxUpscaleCtx, nullptr);
                ffxUpscaleCtx = nullptr;
            }
            if (ffxDenoiserCtx && ffx.destroyContext)
            {
                ffx.destroyContext(&ffxDenoiserCtx, nullptr);
                ffxDenoiserCtx = nullptr;
            }
            if (sl.initialized && sl.freeResources)
            {
                sl::ViewportHandle vp(0);
                sl.freeResources(sl::kFeatureDLSS_RR, vp);
                sl.freeResources(sl::kFeatureDLSS, vp);
            }
            denoisedDirDiff.Reset();
            denoisedDirSpec.Reset();
            denoisedIndDiff.Reset();
            denoisedIndSpec.Reset();
            composedHdr.Reset();
            reactiveMask.Reset();
            for (auto& t : sharedTex) t.Reset();
            sharedFence.Reset();
            activeBackend = Backend_None;
            lastFrameIndex = UINT32_MAX;
        }

        bool CreateInternalTexture(ComPtr<ID3D12Resource>& out, uint32_t w, uint32_t h, DXGI_FORMAT fmt, D3D12_RESOURCE_STATES& state)
        {
            D3D12_HEAP_PROPERTIES hp{ D3D12_HEAP_TYPE_DEFAULT };
            D3D12_RESOURCE_DESC rd{};
            rd.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
            rd.Width = w;
            rd.Height = h;
            rd.DepthOrArraySize = 1;
            rd.MipLevels = 1;
            rd.Format = fmt;
            rd.SampleDesc.Count = 1;
            rd.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;
            state = D3D12_RESOURCE_STATE_COMMON;
            return SUCCEEDED(device->CreateCommittedResource(&hp, D3D12_HEAP_FLAG_NONE, &rd, state, nullptr, IID_PPV_ARGS(&out)));
        }

        bool InitResources(SharedBlock& blk)
        {
            DestroyContextsAndResources();

            renderW = blk.renderWidth;
            renderH = blk.renderHeight;
            displayW = blk.displayWidth;
            displayH = blk.displayHeight;

            // Open shared fence by name
            wchar_t name[128]{};
            FormatName(name, std::size(name), L"Fence", parentPid, blk.generation, 0);
            HANDLE fh = nullptr;
            if (FAILED(device->OpenSharedHandleByName(name, GENERIC_ALL, &fh)) || !fh)
            {
                Log("OpenSharedHandleByName(Fence) failed");
                return false;
            }
            const HRESULT hrFence = device->OpenSharedHandle(fh, IID_PPV_ARGS(&sharedFence));
            CloseHandle(fh);
            if (FAILED(hrFence))
            {
                Log("OpenSharedHandle(Fence) failed: %08X", static_cast<unsigned>(hrFence));
                return false;
            }

            // Open all shared textures by name
            for (uint32_t i = 0; i < Tex_Count; ++i)
            {
                FormatName(name, std::size(name), L"Tex", parentPid, blk.generation, i);
                HANDLE th = nullptr;
                if (FAILED(device->OpenSharedHandleByName(name, GENERIC_ALL, &th)) || !th)
                {
                    Log("OpenSharedHandleByName(Tex %u) failed", i);
                    return false;
                }
                const HRESULT hrTex = device->OpenSharedHandle(th, IID_PPV_ARGS(&sharedTex[i]));
                CloseHandle(th);
                if (FAILED(hrTex))
                {
                    Log("OpenSharedHandle(Tex %u) failed: %08X", i, static_cast<unsigned>(hrTex));
                    return false;
                }
                sharedState[i] = D3D12_RESOURCE_STATE_COMMON;
            }

            // Allocate internal render-resolution textures
            if (!CreateInternalTexture(denoisedDirDiff, renderW, renderH, DXGI_FORMAT_R16G16B16A16_FLOAT, internalState[0]) ||
                !CreateInternalTexture(denoisedDirSpec, renderW, renderH, DXGI_FORMAT_R16G16B16A16_FLOAT, internalState[1]) ||
                !CreateInternalTexture(denoisedIndDiff, renderW, renderH, DXGI_FORMAT_R16G16B16A16_FLOAT, internalState[2]) ||
                !CreateInternalTexture(denoisedIndSpec, renderW, renderH, DXGI_FORMAT_R16G16B16A16_FLOAT, internalState[3]) ||
                !CreateInternalTexture(composedHdr,     renderW, renderH, DXGI_FORMAT_R16G16B16A16_FLOAT, internalState[4]) ||
                !CreateInternalTexture(reactiveMask,    renderW, renderH, DXGI_FORMAT_R8_UNORM, internalState[5]))
            {
                Log("CreateInternalTexture failed (%ux%u)", renderW, renderH);
                return false;
            }

            const bool preferDlss = (blk.upscalerMode == Upscaler_DLSS) ||
                                    (blk.upscalerMode == Upscaler_Auto && vendorId == 0x10DE);

            blk.activeDenoiserOk = 0;
            blk.activeUpscalerOk = 0;
            std::string summary;

            if (preferDlss)
            {
                if (!slTried)
                {
                    slTried = true;
                    sl.LoadAndInit(exeDir, device.Get(), adapterLuid);
                }
                if (sl.dlssRRSupported && blk.enableDenoiser)
                {
                    activeBackend = Backend_DLSS_RR;
                    blk.activeDenoiserOk = 1;
                    blk.activeUpscalerOk = 1;
                    summary = "NVIDIA DLSS Ray Reconstruction";
                }
                else if (sl.dlssSRSupported)
                {
                    activeBackend = Backend_DLSS_SR;
                    blk.activeUpscalerOk = 1;
                    summary = "NVIDIA DLSS Super Resolution";
                }
            }

            // AMD FSR Ray Regeneration + AMD FSR 4 / 3.1 Upscaler (also fallback when DLSS unavailable)
            if (activeBackend == Backend_None && ffx.dll)
            {
                ffxCreateBackendDX12Desc bd{};
                bd.header.type = FFX_API_CREATE_CONTEXT_DESC_TYPE_BACKEND_DX12;
                bd.device = device.Get();

                // 1. AMD FSR Ray Regeneration (Denoiser)
                if (blk.enableDenoiser)
                {
                    uint64_t count = 0;
                    ffxQueryDescGetVersions qd{};
                    qd.header.type = FFX_API_QUERY_DESC_TYPE_GET_VERSIONS;
                    qd.createDescType = FFX_API_CREATE_CONTEXT_DESC_TYPE_DENOISER;
                    qd.device = device.Get();
                    qd.outputCount = &count;
                    if (ffx.query(nullptr, &qd.header) == FFX_API_RETURN_OK && count > 0)
                    {
                        std::vector<uint64_t> ids(count);
                        std::vector<const char*> names(count);
                        qd.versionIds = ids.data();
                        qd.versionNames = names.data();
                        ffx.query(nullptr, &qd.header);
                        ffxDenoiserName = names[0] ? names[0] : "FSR Ray Regeneration";
                        Log("FFX Denoiser available: %s", ffxDenoiserName.c_str());

                        ffxCreateContextDescDenoiser dd{};
                        dd.header.type = FFX_API_CREATE_CONTEXT_DESC_TYPE_DENOISER;
                        dd.header.pNext = &bd.header;
                        dd.version = FFX_DENOISER_VERSION;
                        dd.maxRenderSize = { renderW, renderH };
                        dd.signalFlags = FFX_DENOISER_SIGNAL_DIRECT_DIFFUSE | FFX_DENOISER_SIGNAL_DIRECT_SPECULAR |
                                         FFX_DENOISER_SIGNAL_INDIRECT_DIFFUSE | FFX_DENOISER_SIGNAL_INDIRECT_SPECULAR;
                        const auto rc = ffx.createContext(&ffxDenoiserCtx, &dd.header, nullptr);
                        if (rc == FFX_API_RETURN_OK && ffxDenoiserCtx)
                        {
                            blk.activeDenoiserOk = 1;
                            // Tune FSR Ray Regeneration to be more responsive to dynamic lighting, swinging lamps,
                            // and moving doors/characters so stale illumination clears quickly instead of sticking.
                            float defStability = 0.5f, defDisocc = 0.05f;
                            ffxQueryDescDenoiserGetDefaultKeyValue qk{};
                            qk.header.type = FFX_API_QUERY_DESC_TYPE_DENOISER_GET_DEFAULT_KEYVALUE;
                            qk.count = 1;
                            qk.key = FFX_API_CONFIGURE_DENOISER_KEY_STABILITY_BIAS;
                            qk.data = &defStability;
                            const bool gotStab = (ffx.query(&ffxDenoiserCtx, &qk.header) == FFX_API_RETURN_OK);
                            qk.key = FFX_API_CONFIGURE_DENOISER_KEY_DISOCCLUSION_THRESHOLD;
                            qk.data = &defDisocc;
                            const bool gotDis = (ffx.query(&ffxDenoiserCtx, &qk.header) == FFX_API_RETURN_OK);

                            const float tunedStability = gotStab ? std::clamp(defStability * 0.45f, 0.0f, 0.45f) : 0.25f;
                            ffxConfigureDescDenoiserKeyValue cfg{};
                            cfg.header.type = FFX_API_CONFIGURE_DESC_TYPE_DENOISER_KEYVALUE;
                            cfg.key = FFX_API_CONFIGURE_DENOISER_KEY_STABILITY_BIAS;
                            cfg.count = 1;
                            cfg.data = &tunedStability;
                            ffx.configure(&ffxDenoiserCtx, &cfg.header);
                            Log("FFX Denoiser context created (%ux%u, stability=%.3f->%.3f, disocc=%.4f)",
                                renderW, renderH, defStability, tunedStability, defDisocc);
                        }
                        else
                        {
                            Log("FFX Denoiser CreateContext failed (%u)", rc);
                        }
                    }
                }

                // 2. AMD FSR 4 / 3.1 Upscaler
                {
                    uint64_t count = 0;
                    ffxQueryDescGetVersions qu{};
                    qu.header.type = FFX_API_QUERY_DESC_TYPE_GET_VERSIONS;
                    qu.createDescType = FFX_API_CREATE_CONTEXT_DESC_TYPE_UPSCALE;
                    qu.device = device.Get();
                    qu.outputCount = &count;
                    if (ffx.query(nullptr, &qu.header) == FFX_API_RETURN_OK && count > 0)
                    {
                        std::vector<uint64_t> ids(count);
                        std::vector<const char*> names(count);
                        qu.versionIds = ids.data();
                        qu.versionNames = names.data();
                        ffx.query(nullptr, &qu.header);
                        ffxUpscalerName = names[0] ? names[0] : "FSR";
                        Log("FFX Upscaler available: FSR %s (%llu providers)", ffxUpscalerName.c_str(), static_cast<unsigned long long>(count));

                        ffxCreateContextDescUpscale ud{};
                        ud.header.type = FFX_API_CREATE_CONTEXT_DESC_TYPE_UPSCALE;
                        ud.header.pNext = &bd.header;
                        ud.flags = FFX_UPSCALE_ENABLE_HIGH_DYNAMIC_RANGE | FFX_UPSCALE_ENABLE_AUTO_EXPOSURE;
                        ud.maxRenderSize = { renderW, renderH };
                        ud.maxUpscaleSize = { displayW, displayH };
                        const auto rc = ffx.createContext(&ffxUpscaleCtx, &ud.header, nullptr);
                        if (rc == FFX_API_RETURN_OK && ffxUpscaleCtx)
                        {
                            blk.activeUpscalerOk = 1;
                            Log("FFX Upscaler context created (%ux%u -> %ux%u)", renderW, renderH, displayW, displayH);
                        }
                        else
                        {
                            Log("FFX Upscaler CreateContext failed (%u)", rc);
                        }
                    }
                }

                if (ffxDenoiserCtx)
                {
                    activeBackend = Backend_FSR_RR;
                    summary = ffxDenoiserName + (ffxUpscaleCtx ? (" + AMD FSR " + ffxUpscalerName) : "");
                }
                else if (ffxUpscaleCtx)
                {
                    activeBackend = Backend_FSR_Up;
                    summary = "AMD FSR " + ffxUpscalerName;
                }
            }

            if (summary.empty())
                summary = "Passthrough (no FSR/DLSS provider available)";

            blk.activeBackend = activeBackend;
            strncpy_s(blk.backendSummary, sizeof(blk.backendSummary), summary.c_str(), _TRUNCATE);
            Log("InitResources gen=%u (%ux%u -> %ux%u): %s", blk.generation, renderW, renderH, displayW, displayH, blk.backendSummary);
            return true;
        }

        void CreateSrv(uint32_t descIdx, ID3D12Resource* res)
        {
            D3D12_CPU_DESCRIPTOR_HANDLE h = descHeap->GetCPUDescriptorHandleForHeapStart();
            h.ptr += static_cast<SIZE_T>(descIdx) * descInc;
            D3D12_SHADER_RESOURCE_VIEW_DESC srv{};
            srv.Format = res->GetDesc().Format;
            srv.ViewDimension = D3D12_SRV_DIMENSION_TEXTURE2D;
            srv.Shader4ComponentMapping = D3D12_DEFAULT_SHADER_4_COMPONENT_MAPPING;
            srv.Texture2D.MipLevels = 1;
            device->CreateShaderResourceView(res, &srv, h);
        }

        void CreateUav(uint32_t descIdx, ID3D12Resource* res)
        {
            D3D12_CPU_DESCRIPTOR_HANDLE h = descHeap->GetCPUDescriptorHandleForHeapStart();
            h.ptr += static_cast<SIZE_T>(descIdx) * descInc;
            D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
            uav.Format = res->GetDesc().Format;
            uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
            device->CreateUnorderedAccessView(res, nullptr, &uav, h);
        }

        D3D12_GPU_DESCRIPTOR_HANDLE GpuHandle(uint32_t descIdx)
        {
            D3D12_GPU_DESCRIPTOR_HANDLE h = descHeap->GetGPUDescriptorHandleForHeapStart();
            h.ptr += static_cast<UINT64>(descIdx) * descInc;
            return h;
        }

        void RunCompose(uint32_t baseSlot, ID3D12Resource* dirDiff, ID3D12Resource* dirSpec,
            ID3D12Resource* indDiff, ID3D12Resource* indSpec, uint32_t debugView, float exposure, uint32_t composeFlags)
        {
            CreateSrv(baseSlot + 0, dirDiff);
            CreateSrv(baseSlot + 1, dirSpec);
            CreateSrv(baseSlot + 2, indDiff);
            CreateSrv(baseSlot + 3, indSpec);
            CreateSrv(baseSlot + 4, sharedTex[Tex_DiffuseAlbedo].Get());
            CreateSrv(baseSlot + 5, sharedTex[Tex_SpecularAlbedo].Get());
            CreateSrv(baseSlot + 6, sharedTex[Tex_Emissive].Get());
            CreateSrv(baseSlot + 7, sharedTex[Tex_WorldNormalsRough].Get());
            CreateSrv(baseSlot + 8, sharedTex[Tex_Fog].Get());
            // t9: the direct diffuse light the tracer wrote, whose alpha (own water's caustic factor) the denoiser's
            // output does not keep
            CreateSrv(baseSlot + 9, sharedTex[Tex_NoisyDirectDiffuse].Get());
            CreateUav(baseSlot + 10, composedHdr.Get());
            CreateUav(baseSlot + 11, reactiveMask.Get());
            Transition(cmdList.Get(), reactiveMask.Get(), internalState[5], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

            ID3D12DescriptorHeap* heaps[] = { descHeap.Get() };
            cmdList->SetDescriptorHeaps(1, heaps);
            cmdList->SetComputeRootSignature(composeRS.Get());
            cmdList->SetPipelineState(composePSO.Get());
            // composeFlags: reconstruct_compose.hlsl COMPOSE_* (the fog, linear light), as the shared block gives them
            struct { uint32_t rw, rh, dw, dh, dbg; float exp; uint32_t copyRgb, composeFlags; } rc{
                renderW, renderH, displayW, displayH, debugView, exposure, 0, composeFlags
            };
            cmdList->SetComputeRoot32BitConstants(0, 8, &rc, 0);
            cmdList->SetComputeRootDescriptorTable(1, GpuHandle(baseSlot + 0));
            cmdList->SetComputeRootDescriptorTable(2, GpuHandle(baseSlot + 10));
            cmdList->Dispatch((renderW + 7) / 8, (renderH + 7) / 8, 1);
            UavBarrier(cmdList.Get(), composedHdr.Get());
            UavBarrier(cmdList.Get(), reactiveMask.Get());
            Transition(cmdList.Get(), reactiveMask.Get(), internalState[5], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
        }

        void RunFinalizeAlpha(uint32_t baseSlot, bool copyRgb)
        {
            CreateSrv(baseSlot + 16, composedHdr.Get());
            CreateSrv(baseSlot + 17, composedHdr.Get());
            CreateSrv(baseSlot + 18, composedHdr.Get());
            CreateSrv(baseSlot + 19, composedHdr.Get());
            CreateSrv(baseSlot + 20, sharedTex[Tex_DiffuseAlbedo].Get());
            CreateSrv(baseSlot + 21, sharedTex[Tex_SpecularAlbedo].Get());
            CreateSrv(baseSlot + 22, sharedTex[Tex_Emissive].Get());
            CreateSrv(baseSlot + 23, sharedTex[Tex_WorldNormalsRough].Get());
            CreateSrv(baseSlot + 24, sharedTex[Tex_Fog].Get());
            CreateSrv(baseSlot + 25, composedHdr.Get());                // t9, unused here (the table holds ten)
            CreateUav(baseSlot + 26, sharedTex[Tex_OutputHdr].Get());
            CreateUav(baseSlot + 27, sharedTex[Tex_OutputHdr].Get());   // u1, unused here (the table holds two)

            ID3D12DescriptorHeap* heaps[] = { descHeap.Get() };
            cmdList->SetDescriptorHeaps(1, heaps);
            cmdList->SetComputeRootSignature(composeRS.Get());
            cmdList->SetPipelineState(finalizeAlphaPSO.Get());
            struct { uint32_t rw, rh, dw, dh, dbg; float exp; uint32_t copyRgb, composeFlags; } rc{
                renderW, renderH, displayW, displayH, 0, 1.0f, copyRgb ? 1u : 0u, 0u
            };
            cmdList->SetComputeRoot32BitConstants(0, 8, &rc, 0);
            cmdList->SetComputeRootDescriptorTable(1, GpuHandle(baseSlot + 16));
            cmdList->SetComputeRootDescriptorTable(2, GpuHandle(baseSlot + 26));
            cmdList->Dispatch((displayW + 7) / 8, (displayH + 7) / 8, 1);
            UavBarrier(cmdList.Get(), sharedTex[Tex_OutputHdr].Get());
        }

        bool DispatchFrame(SharedBlock& blk)
        {
            if (!sharedFence || !sharedTex[0])
                return false;

            // Wait for our command allocator slot to finish
            if (localFence->GetCompletedValue() < slotFences[slot])
            {
                localFence->SetEventOnCompletion(slotFences[slot], localFenceEvent);
                WaitForSingleObject(localFenceEvent, 5000);
            }

            CollectTiming(blk);

            // GPU-side wait for 32-bit process to finish tracing into shared textures
            queue->Wait(sharedFence.Get(), blk.waitFenceValue);

            if (FAILED(allocators[slot]->Reset()) || FAILED(cmdList->Reset(allocators[slot].Get(), nullptr)))
                return false;
            timing = blk.timing != 0 && TimingReady();
            Stamp(Mark_Begin);

            const uint32_t baseDesc = slot * 32;
            const bool isLightingView = (blk.debugView == 0 || blk.debugView == 3 || blk.debugView == 4 || blk.debugView == 5);
            const bool isFinalUpscaleView = (blk.debugView == 0 || blk.debugView == 5);

            // Transition all shared input textures from COMMON -> NON_PIXEL_SHADER_RESOURCE
            for (uint32_t i = 0; i < Tex_Count; ++i)
                if (i != Tex_OutputHdr)
                    Transition(cmdList.Get(), sharedTex[i].Get(), sharedState[i], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);

            bool upscaled = false;

            if ((activeBackend == Backend_DLSS_RR || activeBackend == Backend_DLSS_SR) && sl.initialized)
            {
                // Compose raw noisy lighting for DLSS-RR / DLSS-SR input (DLSS-RR denoises in its upscale)
                Stamp(Mark_Denoised);
                Transition(cmdList.Get(), composedHdr.Get(), internalState[4], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                RunCompose(baseDesc,
                    sharedTex[Tex_NoisyDirectDiffuse].Get(), sharedTex[Tex_NoisyDirectSpecular].Get(),
                    sharedTex[Tex_NoisyIndirectDiffuse].Get(), sharedTex[Tex_NoisyIndirectSpecular].Get(),
                    blk.debugView, blk.exposure, blk.composeFlags);
                Stamp(Mark_Composed);

                if (isFinalUpscaleView)
                {
                    Transition(cmdList.Get(), composedHdr.Get(), internalState[4], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                    Transition(cmdList.Get(), sharedTex[Tex_OutputHdr].Get(), sharedState[Tex_OutputHdr], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

                    sl::FrameToken* frameToken = nullptr;
                    uint32_t fidx = blk.frameIndex;
                    if (sl.getNewFrameToken(frameToken, &fidx) == sl::Result::eOk && frameToken)
                    {
                        sl::ViewportHandle vp(0);
                        sl::Constants consts{};
                        std::memcpy(&consts.cameraViewToClip, blk.projection, sizeof(blk.projection));
                        float invProj[16], invView[16], viewToPrevView[16], tmp[16], clipToPrevClip[16], prevClipToClip[16];
                        InvertMatrix4x4(blk.projection, invProj);
                        InvertMatrix4x4(blk.view, invView);
                        std::memcpy(&consts.clipToCameraView, invProj, sizeof(invProj));
                        MulMatrix4x4(invView, blk.prevView, viewToPrevView);
                        MulMatrix4x4(invProj, viewToPrevView, tmp);
                        MulMatrix4x4(tmp, blk.prevProjection, clipToPrevClip);
                        InvertMatrix4x4(clipToPrevClip, prevClipToClip);
                        std::memcpy(&consts.clipToPrevClip, clipToPrevClip, sizeof(clipToPrevClip));
                        std::memcpy(&consts.prevClipToClip, prevClipToClip, sizeof(prevClipToClip));

                        consts.jitterOffset = { blk.jitterOffset[0], blk.jitterOffset[1] };
                        consts.mvecScale = { 1.0f, 1.0f };
                        consts.cameraPos = { blk.cameraPos[0], blk.cameraPos[1], blk.cameraPos[2] };
                        consts.cameraFwd = { blk.cameraFwd[0], blk.cameraFwd[1], blk.cameraFwd[2] };
                        consts.cameraUp = { blk.cameraUp[0], blk.cameraUp[1], blk.cameraUp[2] };
                        consts.cameraRight = { blk.cameraRight[0], blk.cameraRight[1], blk.cameraRight[2] };
                        consts.cameraNear = blk.cameraNear;
                        consts.cameraFar = blk.cameraFar;
                        consts.cameraFOV = blk.cameraFovY;
                        consts.cameraAspectRatio = static_cast<float>(displayW) / std::max(1.0f, static_cast<float>(displayH));
                        consts.depthInverted = sl::Boolean::eFalse;
                        consts.cameraMotionIncluded = sl::Boolean::eTrue;
                        consts.motionVectors3D = sl::Boolean::eFalse;
                        consts.reset = blk.resetHistory ? sl::Boolean::eTrue : sl::Boolean::eFalse;
                        consts.motionVectorsJittered = sl::Boolean::eFalse;
                        sl.setConstants(consts, *frameToken, vp);

                        sl::Extent renderExt{ 0, 0, renderW, renderH };
                        sl::Extent displayExt{ 0, 0, displayW, displayH };
                        sl::Resource rColor(sl::ResourceType::eTex2d, composedHdr.Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rOut(sl::ResourceType::eTex2d, sharedTex[Tex_OutputHdr].Get(), D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                        sl::Resource rDepth(sl::ResourceType::eTex2d, sharedTex[Tex_DeviceDepth].Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rMvec(sl::ResourceType::eTex2d, sharedTex[Tex_MotionVectors].Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rDiffAlb(sl::ResourceType::eTex2d, sharedTex[Tex_DiffuseAlbedo].Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rSpecAlb(sl::ResourceType::eTex2d, sharedTex[Tex_SpecularAlbedo].Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rNorm(sl::ResourceType::eTex2d, sharedTex[Tex_WorldNormalsRough].Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        sl::Resource rBias(sl::ResourceType::eTex2d, reactiveMask.Get(), D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);

                        std::vector<sl::ResourceTag> tags = {
                            sl::ResourceTag(&rColor, sl::kBufferTypeScalingInputColor, sl::ResourceLifecycle::eOnlyValidNow, &renderExt),
                            sl::ResourceTag(&rOut,   sl::kBufferTypeScalingOutputColor, sl::ResourceLifecycle::eOnlyValidNow, &displayExt),
                            sl::ResourceTag(&rDepth, sl::kBufferTypeDepth, sl::ResourceLifecycle::eOnlyValidNow, &renderExt),
                            sl::ResourceTag(&rMvec,  sl::kBufferTypeMotionVectors, sl::ResourceLifecycle::eOnlyValidNow, &renderExt),
                            // Own water in front (ComposeCS): the current frame preferred there
                            sl::ResourceTag(&rBias,  sl::kBufferTypeBiasCurrentColorHint, sl::ResourceLifecycle::eOnlyValidNow, &renderExt),
                        };
                        if (activeBackend == Backend_DLSS_RR && sl.dlssdSetOptions)
                        {
                            tags.push_back(sl::ResourceTag(&rDiffAlb, sl::kBufferTypeAlbedo, sl::ResourceLifecycle::eOnlyValidNow, &renderExt));
                            tags.push_back(sl::ResourceTag(&rSpecAlb, sl::kBufferTypeSpecularAlbedo, sl::ResourceLifecycle::eOnlyValidNow, &renderExt));
                            tags.push_back(sl::ResourceTag(&rNorm, sl::kBufferTypeNormalRoughness, sl::ResourceLifecycle::eOnlyValidNow, &renderExt));

                            sl::DLSSDOptions opts{};
                            opts.mode = ToDlssMode(blk.qualityMode);
                            opts.outputWidth = displayW;
                            opts.outputHeight = displayH;
                            opts.colorBuffersHDR = sl::Boolean::eTrue;
                            opts.normalRoughnessMode = sl::DLSSDNormalRoughnessMode::ePacked;
                            std::memcpy(&opts.worldToCameraView, blk.view, sizeof(blk.view));
                            std::memcpy(&opts.cameraViewToWorld, invView, sizeof(invView));
                            sl.dlssdSetOptions(vp, opts);
                            sl.setTagForFrame(*frameToken, vp, tags.data(), static_cast<uint32_t>(tags.size()), cmdList.Get());
                            const sl::BaseStructure* inputs[] = { &vp };
                            upscaled = (sl.evaluateFeature(sl::kFeatureDLSS_RR, *frameToken, inputs, 1, cmdList.Get()) == sl::Result::eOk);
                        }
                        else if (sl.dlssSetOptions)
                        {
                            sl::DLSSOptions opts{};
                            opts.mode = ToDlssMode(blk.qualityMode);
                            opts.outputWidth = displayW;
                            opts.outputHeight = displayH;
                            opts.colorBuffersHDR = sl::Boolean::eTrue;
                            sl.dlssSetOptions(vp, opts);
                            sl.setTagForFrame(*frameToken, vp, tags.data(), static_cast<uint32_t>(tags.size()), cmdList.Get());
                            const sl::BaseStructure* inputs[] = { &vp };
                            upscaled = (sl.evaluateFeature(sl::kFeatureDLSS, *frameToken, inputs, 1, cmdList.Get()) == sl::Result::eOk);
                        }
                    }
                }
                Stamp(Mark_Upscaled);
            }
            else
            {
                // AMD FSR Ray Regeneration 1.2.1 + AMD FSR 4.1.2 / 3.1.6 Upscaler
                ID3D12Resource* dirDiffOut = sharedTex[Tex_NoisyDirectDiffuse].Get();
                ID3D12Resource* dirSpecOut = sharedTex[Tex_NoisyDirectSpecular].Get();
                ID3D12Resource* indDiffOut = sharedTex[Tex_NoisyIndirectDiffuse].Get();
                ID3D12Resource* indSpecOut = sharedTex[Tex_NoisyIndirectSpecular].Get();

                if (ffxDenoiserCtx && blk.enableDenoiser && isLightingView)
                {
                    Transition(cmdList.Get(), denoisedDirDiff.Get(), internalState[0], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                    Transition(cmdList.Get(), denoisedDirSpec.Get(), internalState[1], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                    Transition(cmdList.Get(), denoisedIndDiff.Get(), internalState[2], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                    Transition(cmdList.Get(), denoisedIndSpec.Get(), internalState[3], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

                    ffxDispatchDescDenoiser dd{};
                    dd.header.type = FFX_API_DISPATCH_DESC_TYPE_DENOISER;
                    dd.commandList = cmdList.Get();
                    dd.linearDepth = ffxApiGetResourceDX12(sharedTex[Tex_LinearDepth].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dd.motionVectors = ffxApiGetResourceDX12(sharedTex[Tex_MotionVectors].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dd.normals = ffxApiGetResourceDX12(sharedTex[Tex_NormalsOctRoughMat].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dd.diffuseAlbedo = ffxApiGetResourceDX12(sharedTex[Tex_DiffuseAlbedo].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dd.specularAlbedo = ffxApiGetResourceDX12(sharedTex[Tex_SpecularAlbedo].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dd.motionVectorScale = { 1.0f, 1.0f, 1.0f };
                    dd.jitterOffsets = { blk.jitterOffset[0], blk.jitterOffset[1] };
                    dd.cameraPositionDelta = { blk.cameraPosDelta[0], blk.cameraPosDelta[1], blk.cameraPosDelta[2] };
                    std::memcpy(&dd.view, blk.view, sizeof(blk.view));
                    std::memcpy(&dd.projection, blk.projection, sizeof(blk.projection));
                    dd.linearDepthBounds = { 0.1f, 50000.0f };
                    dd.renderSize = { renderW, renderH };
                    const uint32_t ffxFrame = (lastFrameIndex == UINT32_MAX || blk.resetHistory) ? 0u : (lastFrameIndex + 1u);
                    lastFrameIndex = ffxFrame;
                    dd.frameIndex = ffxFrame;
                    dd.flags = FFX_DENOISER_DISPATCH_NON_ENCODED_ALBEDO | (blk.resetHistory ? FFX_DENOISER_DISPATCH_RESET : 0u);

                    ffxDispatchDescDenoiserDirectDiffuse dDD{};
                    dDD.header.type = FFX_API_DISPATCH_DESC_TYPE_DENOISER_DIRECT_DIFFUSE;
                    dDD.signal.input  = ffxApiGetResourceDX12(sharedTex[Tex_NoisyDirectDiffuse].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dDD.signal.output = ffxApiGetResourceDX12(denoisedDirDiff.Get(), FFX_API_RESOURCE_STATE_UNORDERED_ACCESS);

                    ffxDispatchDescDenoiserDirectSpecular dDS{};
                    dDS.header.type = FFX_API_DISPATCH_DESC_TYPE_DENOISER_DIRECT_SPECULAR;
                    dDS.signal.input  = ffxApiGetResourceDX12(sharedTex[Tex_NoisyDirectSpecular].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dDS.signal.output = ffxApiGetResourceDX12(denoisedDirSpec.Get(), FFX_API_RESOURCE_STATE_UNORDERED_ACCESS);

                    ffxDispatchDescDenoiserIndirectDiffuse dID{};
                    dID.header.type = FFX_API_DISPATCH_DESC_TYPE_DENOISER_INDIRECT_DIFFUSE;
                    dID.signal.input  = ffxApiGetResourceDX12(sharedTex[Tex_NoisyIndirectDiffuse].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dID.signal.output = ffxApiGetResourceDX12(denoisedIndDiff.Get(), FFX_API_RESOURCE_STATE_UNORDERED_ACCESS);

                    ffxDispatchDescDenoiserIndirectSpecular dIS{};
                    dIS.header.type = FFX_API_DISPATCH_DESC_TYPE_DENOISER_INDIRECT_SPECULAR;
                    dIS.signal.input  = ffxApiGetResourceDX12(sharedTex[Tex_NoisyIndirectSpecular].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    dIS.signal.output = ffxApiGetResourceDX12(denoisedIndSpec.Get(), FFX_API_RESOURCE_STATE_UNORDERED_ACCESS);

                    dd.header.pNext  = &dDD.header;
                    dDD.header.pNext = &dDS.header;
                    dDS.header.pNext = &dID.header;
                    dID.header.pNext = &dIS.header;
                    dIS.header.pNext = nullptr;

                    const auto rc = ffx.dispatch(&ffxDenoiserCtx, &dd.header);
                    if (rc == FFX_API_RETURN_OK)
                    {
                        Transition(cmdList.Get(), denoisedDirDiff.Get(), internalState[0], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        Transition(cmdList.Get(), denoisedDirSpec.Get(), internalState[1], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        Transition(cmdList.Get(), denoisedIndDiff.Get(), internalState[2], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        Transition(cmdList.Get(), denoisedIndSpec.Get(), internalState[3], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                        dirDiffOut = denoisedDirDiff.Get();
                        dirSpecOut = denoisedDirSpec.Get();
                        indDiffOut = denoisedIndDiff.Get();
                        indSpecOut = denoisedIndSpec.Get();
                    }
                    else
                    {
                        static bool logged = false;
                        if (!logged) { Log("FFX Denoiser dispatch failed: %u", rc); logged = true; }
                    }
                }

                Stamp(Mark_Denoised);

                // Remodulate denoised signals with albedo + emissive -> composedHdr
                Transition(cmdList.Get(), composedHdr.Get(), internalState[4], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
                RunCompose(baseDesc, dirDiffOut, dirSpecOut, indDiffOut, indSpecOut, blk.debugView, blk.exposure, blk.composeFlags);
                Stamp(Mark_Composed);

                // Upscale with AMD FSR 4 / 3.1
                if (ffxUpscaleCtx && isFinalUpscaleView)
                {
                    Transition(cmdList.Get(), composedHdr.Get(), internalState[4], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
                    Transition(cmdList.Get(), sharedTex[Tex_OutputHdr].Get(), sharedState[Tex_OutputHdr], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);

                    ffxDispatchDescUpscale ud{};
                    ud.header.type = FFX_API_DISPATCH_DESC_TYPE_UPSCALE;
                    ud.commandList = cmdList.Get();
                    ud.color = ffxApiGetResourceDX12(composedHdr.Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    ud.depth = ffxApiGetResourceDX12(sharedTex[Tex_DeviceDepth].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    ud.motionVectors = ffxApiGetResourceDX12(sharedTex[Tex_MotionVectors].Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    ud.reactive = ffxApiGetResourceDX12(reactiveMask.Get(), FFX_API_RESOURCE_STATE_COMPUTE_READ);
                    ud.output = ffxApiGetResourceDX12(sharedTex[Tex_OutputHdr].Get(), FFX_API_RESOURCE_STATE_UNORDERED_ACCESS);
                    ud.jitterOffset = { blk.jitterOffset[0], blk.jitterOffset[1] };
                    ud.motionVectorScale = { static_cast<float>(renderW), static_cast<float>(renderH) };
                    ud.renderSize = { renderW, renderH };
                    ud.upscaleSize = { displayW, displayH };
                    ud.enableSharpening = blk.sharpness > 0.001f;
                    ud.sharpness = std::clamp(blk.sharpness, 0.0f, 1.0f);
                    ud.frameTimeDelta = std::clamp(blk.frameTimeMs, 1.0f, 200.0f);
                    ud.preExposure = 1.0f;
                    ud.reset = blk.resetHistory != 0;
                    ud.cameraNear = blk.cameraNear;
                    ud.cameraFar = blk.cameraFar;
                    ud.cameraFovAngleVertical = blk.cameraFovY;
                    ud.viewSpaceToMetersFactor = blk.viewSpaceToMeters > 0.0f ? blk.viewSpaceToMeters : 0.01f;

                    const auto rc = ffx.dispatch(&ffxUpscaleCtx, &ud.header);
                    if (rc == FFX_API_RETURN_OK)
                        upscaled = true;
                    else
                    {
                        static bool logged = false;
                        if (!logged) { Log("FFX Upscale dispatch failed: %u", rc); logged = true; }
                    }
                }
                Stamp(Mark_Upscaled);
            }

            // The hit mask and the glass marks in OutputHdr.a
            Transition(cmdList.Get(), composedHdr.Get(), internalState[4], D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE);
            Transition(cmdList.Get(), sharedTex[Tex_OutputHdr].Get(), sharedState[Tex_OutputHdr], D3D12_RESOURCE_STATE_UNORDERED_ACCESS);
            RunFinalizeAlpha(baseDesc, !upscaled);
            Stamp(Mark_End);
            if (timing)
                cmdList->ResolveQueryData(timeQueries.Get(), D3D12_QUERY_TYPE_TIMESTAMP, slot * Mark_Count, Mark_Count,
                    timeReadback.Get(), slot * Mark_Count * sizeof(uint64_t));

            // Transition all shared textures back to COMMON before returning to 32-bit process
            for (uint32_t i = 0; i < Tex_Count; ++i)
                Transition(cmdList.Get(), sharedTex[i].Get(), sharedState[i], D3D12_RESOURCE_STATE_COMMON);

            if (FAILED(cmdList->Close()))
                return false;

            ID3D12CommandList* lists[] = { cmdList.Get() };
            queue->ExecuteCommandLists(1, lists);
            queue->Signal(sharedFence.Get(), blk.signalFenceValue);
            ++localFenceValue;
            queue->Signal(localFence.Get(), localFenceValue);
            slotFences[slot] = localFenceValue;
            timed[slot] = timing;
            slot = (slot + 1) % 3;
            return true;
        }
    };
}

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR cmdLine, int)
{
    wchar_t exePath[MAX_PATH]{};
    GetModuleFileNameW(nullptr, exePath, MAX_PATH);
    std::filesystem::path dir = std::filesystem::path(exePath).parent_path();
    const std::wstring logPath = (dir / L"EnhancedSCCT_Reconstruct64.log").wstring();
    _wfopen_s(&g_logFile, logPath.c_str(), L"w");

    const uint32_t parentPid = cmdLine && *cmdLine ? static_cast<uint32_t>(wcstoul(cmdLine, nullptr, 10)) : 0;
    if (!parentPid)
    {
        Log("Missing parent PID argument");
        if (g_logFile) fclose(g_logFile);
        return 1;
    }
    Log("Starting EnhancedSCCT_Reconstruct64 for parent PID %u", parentPid);

    HANDLE parentProc = OpenProcess(SYNCHRONIZE, FALSE, parentPid);
    if (!parentProc)
    {
        Log("OpenProcess(%u) failed (%lu)", parentPid, GetLastError());
        if (g_logFile) fclose(g_logFile);
        return 2;
    }

    wchar_t shmName[128]{}, reqName[128]{}, ackName[128]{};
    FormatName(shmName, std::size(shmName), L"SHM", parentPid);
    FormatName(reqName, std::size(reqName), L"REQ", parentPid);
    FormatName(ackName, std::size(ackName), L"ACK", parentPid);

    HANDLE hMap = OpenFileMappingW(FILE_MAP_ALL_ACCESS, FALSE, shmName);
    HANDLE hReq = OpenEventW(SYNCHRONIZE | EVENT_MODIFY_STATE, FALSE, reqName);
    HANDLE hAck = OpenEventW(SYNCHRONIZE | EVENT_MODIFY_STATE, FALSE, ackName);
    if (!hMap || !hReq || !hAck)
    {
        Log("Failed to open IPC objects (%p %p %p, err=%lu)", hMap, hReq, hAck, GetLastError());
        CloseHandle(parentProc);
        if (g_logFile) fclose(g_logFile);
        return 3;
    }

    auto* blk = static_cast<SharedBlock*>(MapViewOfFile(hMap, FILE_MAP_ALL_ACCESS, 0, 0, sizeof(SharedBlock)));
    if (!blk || blk->version != ProtocolVersion)
    {
        Log("Invalid shared memory block or version mismatch");
        if (blk) UnmapViewOfFile(blk);
        CloseHandle(hMap); CloseHandle(hReq); CloseHandle(hAck); CloseHandle(parentProc);
        if (g_logFile) fclose(g_logFile);
        return 4;
    }

    Reconstructor rec;
    rec.parentPid = parentPid;
    rec.exeDir = dir.wstring();
    LUID luid{ blk->adapterLuidLow, blk->adapterLuidHigh };
    if (!rec.InitDevice(luid))
    {
        blk->status = 1;
        SetEvent(hAck);
        UnmapViewOfFile(blk);
        CloseHandle(hMap); CloseHandle(hReq); CloseHandle(hAck); CloseHandle(parentProc);
        if (g_logFile) fclose(g_logFile);
        return 5;
    }

    blk->status = 0;
    SetEvent(hAck);
    Log("Ready, entering dispatch loop");

    HANDLE waits[2] = { hReq, parentProc };
    bool running = true;
    while (running)
    {
        const DWORD w = WaitForMultipleObjects(2, waits, FALSE, INFINITE);
        if (w != WAIT_OBJECT_0)
        {
            Log("Parent exited, shutting down");
            break;
        }

        switch (blk->command)
        {
        case Cmd_InitResources:
            blk->status = rec.InitResources(*blk) ? 0u : 1u;
            SetEvent(hAck);
            break;
        case Cmd_DispatchFrame:
            blk->status = rec.DispatchFrame(*blk) ? 0u : 2u;
            SetEvent(hAck);
            break;
        case Cmd_Shutdown:
            Log("Shutdown command received");
            blk->status = 0;
            SetEvent(hAck);
            running = false;
            break;
        default:
            blk->status = 0;
            SetEvent(hAck);
            break;
        }
    }

    rec.DestroyContextsAndResources();
    rec.sl.Shutdown();
    if (rec.localFenceEvent) CloseHandle(rec.localFenceEvent);
    UnmapViewOfFile(blk);
    CloseHandle(hMap);
    CloseHandle(hReq);
    CloseHandle(hAck);
    CloseHandle(parentProc);
    if (g_logFile) fclose(g_logFile);
    return 0;
}
