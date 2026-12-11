#include "stdafx.h"
#include "common.hpp"
#include "pt_backend_internal.hpp"
#include "pt_reconstruct_ipc.hpp"
#include "pt_timing.hpp"

#include <cwchar>

// 32-bit side of the zero-copy DX12 bridge to EnhancedSCCT_Reconstruct64.exe, which hosts
// AMD FSR Ray Regeneration + AMD FSR 4 / 3.1 Upscaler and NVIDIA DLSS Ray Reconstruction + DLSS.

namespace
{
    using namespace pt;
    using namespace pt::bk;
    using namespace pt::ipc;

    constexpr DXGI_FORMAT SharedFormats[Tex_Count] =
    {
        DXGI_FORMAT_R32_FLOAT,            // Tex_LinearDepth
        DXGI_FORMAT_R32_FLOAT,            // Tex_DeviceDepth
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_MotionVectors
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_NormalsOctRoughMat
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_WorldNormalsRough
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_DiffuseAlbedo
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_SpecularAlbedo
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_Emissive
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_NoisyDirectDiffuse
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_NoisyDirectSpecular
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_NoisyIndirectDiffuse
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_NoisyIndirectSpecular
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_OutputHdr (displaySize)
        DXGI_FORMAT_R16G16B16A16_FLOAT,   // Tex_Fog
    };

    HANDLE       hMap = nullptr;
    HANDLE       hReq = nullptr;
    HANDLE       hAck = nullptr;
    HANDLE       hProc = nullptr;
    SharedBlock* blk = nullptr;

    ID3D12Fence*    sharedFence = nullptr;
    HANDLE          sharedFenceHandle = nullptr;
    uint64_t        sharedFenceValue = 0;

    ID3D12Resource* sharedTex[Tex_Count]{};
    HANDLE          sharedTexHandles[Tex_Count]{};

    uint32_t generation = 0;
    uint32_t curRenderW = 0, curRenderH = 0;
    uint32_t curDisplayW = 0, curDisplayH = 0;
    uint32_t curUpscaler = UINT32_MAX;
    uint32_t curQuality = UINT32_MAX;
    bool     curDenoiser = true;
    bool     started = false;
    bool     failed = false;

    void ComputeRenderSize(uint32_t displayW, uint32_t displayH, uint32_t qualityMode, uint32_t& outW, uint32_t& outH)
    {
        float ratio = 1.0f;
        switch (qualityMode)
        {
        case Quality_NativeAA:         ratio = 1.0f; break;
        case Quality_Quality:          ratio = 1.5f; break;
        case Quality_Balanced:         ratio = 1.7f; break;
        case Quality_Performance:      ratio = 2.0f; break;
        case Quality_UltraPerformance: ratio = 3.0f; break;
        default:                       ratio = 1.5f; break;
        }
        outW = std::max(64u, static_cast<uint32_t>(std::lround(static_cast<float>(displayW) / ratio)) & ~1u);
        outH = std::max(64u, static_cast<uint32_t>(std::lround(static_cast<float>(displayH) / ratio)) & ~1u);
    }

    bool WaitAck(DWORD timeoutMs, const char* op)
    {
        if (!hAck || !hProc)
            return false;
        HANDLE waits[2] = { hAck, hProc };
        const DWORD w = WaitForMultipleObjects(2, waits, FALSE, timeoutMs);
        if (w == WAIT_OBJECT_0)
            return true;
        if (w == WAIT_OBJECT_0 + 1)
        {
            DWORD code = 0;
            GetExitCodeProcess(hProc, &code);
            spdlog::error("PathTracing: 64-bit reconstructor exited unexpectedly during {} (exit code {})", op, code);
        }
        else
        {
            spdlog::error("PathTracing: 64-bit reconstructor timed out during {}", op);
        }
        failed = true;
        return false;
    }

    void CloseSharedResources()
    {
        for (uint32_t i = 0; i < Tex_Count; ++i)
        {
            if (sharedTexHandles[i])
            {
                CloseHandle(sharedTexHandles[i]);
                sharedTexHandles[i] = nullptr;
            }
            if (sharedTex[i])
            {
                sharedTex[i]->Release();
                sharedTex[i] = nullptr;
            }
        }
        if (sharedFenceHandle)
        {
            CloseHandle(sharedFenceHandle);
            sharedFenceHandle = nullptr;
        }
        if (sharedFence)
        {
            sharedFence->Release();
            sharedFence = nullptr;
        }
        sharedFenceValue = 0;
        curRenderW = curRenderH = curDisplayW = curDisplayH = 0;
    }
}

bool pt::bk::ReconstructInit()
{
    if (started)
        return !failed;
    started = true;

    const std::filesystem::path exePath = sAsiPath / "EnhancedSCCT_Reconstruct64.exe";
    if (!std::filesystem::exists(exePath))
    {
        spdlog::error("PathTracing: missing 64-bit reconstructor at {}", exePath.string());
        failed = true;
        return false;
    }

    const uint32_t pid = GetCurrentProcessId();
    wchar_t shmName[128]{}, reqName[128]{}, ackName[128]{};
    FormatName(shmName, std::size(shmName), L"SHM", pid);
    FormatName(reqName, std::size(reqName), L"REQ", pid);
    FormatName(ackName, std::size(ackName), L"ACK", pid);

    hMap = CreateFileMappingW(INVALID_HANDLE_VALUE, nullptr, PAGE_READWRITE, 0, sizeof(SharedBlock), shmName);
    hReq = CreateEventW(nullptr, FALSE, FALSE, reqName);
    hAck = CreateEventW(nullptr, FALSE, FALSE, ackName);
    if (!hMap || !hReq || !hAck)
    {
        spdlog::error("PathTracing: failed to create reconstructor IPC objects ({})", GetLastError());
        failed = true;
        return false;
    }

    blk = static_cast<SharedBlock*>(MapViewOfFile(hMap, FILE_MAP_ALL_ACCESS, 0, 0, sizeof(SharedBlock)));
    if (!blk)
    {
        spdlog::error("PathTracing: MapViewOfFile for reconstructor failed ({})", GetLastError());
        failed = true;
        return false;
    }

    std::memset(blk, 0, sizeof(SharedBlock));
    blk->version = ProtocolVersion;
    const LUID luid = Dev()->GetAdapterLuid();
    blk->adapterLuidLow = luid.LowPart;
    blk->adapterLuidHigh = luid.HighPart;

    std::wstring cmdLine = L"\"" + exePath.wstring() + L"\" " + std::to_wstring(pid);
    STARTUPINFOW si{};
    si.cb = sizeof(si);
    PROCESS_INFORMATION pi{};
    if (!CreateProcessW(exePath.c_str(), cmdLine.data(), nullptr, nullptr, FALSE, CREATE_NO_WINDOW, nullptr,
            sAsiPath.c_str(), &si, &pi))
    {
        spdlog::error("PathTracing: CreateProcessW({}) failed ({})", exePath.string(), GetLastError());
        failed = true;
        return false;
    }
    CloseHandle(pi.hThread);
    hProc = pi.hProcess;

    if (!WaitAck(15000, "startup") || blk->status != 0)
    {
        spdlog::error("PathTracing: 64-bit reconstructor initialization failed (status {})", blk->status);
        failed = true;
        return false;
    }

    spdlog::info("PathTracing: 64-bit reconstructor helper connected (PID {})", pi.dwProcessId);
    return true;
}

bool pt::bk::ReconstructEnsure(uint32_t displayW, uint32_t displayH, const Settings& settings,
    uint32_t& outRenderW, uint32_t& outRenderH, ID3D12Resource* outTextures[pt::ipc::Tex_Count])
{
    if (failed || (!started && !ReconstructInit()) || failed)
        return false;

    uint32_t renderW = displayW, renderH = displayH;
    ComputeRenderSize(displayW, displayH, settings.upscaleQuality, renderW, renderH);

    if (sharedTex[0] && renderW == curRenderW && renderH == curRenderH &&
        displayW == curDisplayW && displayH == curDisplayH &&
        settings.upscalerMode == curUpscaler && settings.upscaleQuality == curQuality &&
        settings.denoise == curDenoiser)
    {
        outRenderW = curRenderW;
        outRenderH = curRenderH;
        for (uint32_t i = 0; i < Tex_Count; ++i)
            outTextures[i] = sharedTex[i];
        return true;
    }

    // Drain GPU before dropping old shared textures
    if (sharedTex[0])
        WaitIdle();
    CloseSharedResources();

    const uint32_t pid = GetCurrentProcessId();
    ++generation;
    wchar_t name[128]{};

    // Shared DX12 fence
    if (Fail(Dev()->CreateFence(0, D3D12_FENCE_FLAG_SHARED, __uuidof(ID3D12Fence),
            reinterpret_cast<void**>(&sharedFence)), "CreateFence(shared)"))
    {
        failed = true;
        return false;
    }
    FormatName(name, std::size(name), L"Fence", pid, generation, 0);
    if (Fail(Dev()->CreateSharedHandle(sharedFence, nullptr, GENERIC_ALL, name, &sharedFenceHandle), "CreateSharedHandle(fence)"))
    {
        failed = true;
        return false;
    }

    // Shared DX12 textures (renderSize, but displaySize for Tex_OutputHdr)
    D3D12_HEAP_PROPERTIES props{ D3D12_HEAP_TYPE_DEFAULT };
    for (uint32_t i = 0; i < Tex_Count; ++i)
    {
        const uint32_t w = (i == Tex_OutputHdr) ? displayW : renderW;
        const uint32_t h = (i == Tex_OutputHdr) ? displayH : renderH;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension = D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width = w;
        desc.Height = h;
        desc.DepthOrArraySize = 1;
        desc.MipLevels = 1;
        desc.Format = SharedFormats[i];
        desc.SampleDesc.Count = 1;
        desc.Flags = D3D12_RESOURCE_FLAG_ALLOW_UNORDERED_ACCESS;

        if (Fail(Dev()->CreateCommittedResource(&props, D3D12_HEAP_FLAG_SHARED, &desc, D3D12_RESOURCE_STATE_COMMON, nullptr,
                __uuidof(ID3D12Resource), reinterpret_cast<void**>(&sharedTex[i])), "shared reconstruct texture"))
        {
            CloseSharedResources();
            failed = true;
            return false;
        }

        FormatName(name, std::size(name), L"Tex", pid, generation, i);
        if (Fail(Dev()->CreateSharedHandle(sharedTex[i], nullptr, GENERIC_ALL, name, &sharedTexHandles[i]), "CreateSharedHandle(tex)"))
        {
            CloseSharedResources();
            failed = true;
            return false;
        }

        D3D12_UNORDERED_ACCESS_VIEW_DESC uav{};
        uav.Format = SharedFormats[i];
        uav.ViewDimension = D3D12_UAV_DIMENSION_TEXTURE2D;
        Dev()->CreateUnorderedAccessView(sharedTex[i], nullptr, &uav, CpuHandle(i));
    }

    blk->generation = generation;
    blk->renderWidth = renderW;
    blk->renderHeight = renderH;
    blk->displayWidth = displayW;
    blk->displayHeight = displayH;
    blk->upscalerMode = settings.upscalerMode;
    blk->qualityMode = settings.upscaleQuality;
    blk->enableDenoiser = settings.denoise ? 1u : 0u;
    blk->command = Cmd_InitResources;
    SetEvent(hReq);
    if (!WaitAck(20000, "InitResources") || blk->status != 0)
    {
        spdlog::error("PathTracing: reconstructor InitResources failed (status {})", blk->status);
        CloseSharedResources();
        failed = true;
        return false;
    }

    curRenderW = renderW;
    curRenderH = renderH;
    curDisplayW = displayW;
    curDisplayH = displayH;
    curUpscaler = settings.upscalerMode;
    curQuality = settings.upscaleQuality;
    curDenoiser = settings.denoise;

    outRenderW = curRenderW;
    outRenderH = curRenderH;
    for (uint32_t i = 0; i < Tex_Count; ++i)
        outTextures[i] = sharedTex[i];

    spdlog::info("PathTracing: reconstruction active ({}x{} -> {}x{}): {}",
        renderW, renderH, displayW, displayH, blk->backendSummary);
    return true;
}

bool pt::bk::ReconstructDispatch(ID3D12CommandQueue* queue, const ReconstructFrameParams& p)
{
    if (failed || !blk || !sharedFence || !queue)
        return false;

    const uint64_t waitVal = ++sharedFenceValue;
    const uint64_t signalVal = ++sharedFenceValue;
    if (Fail(queue->Signal(sharedFence, waitVal), "Signal(sharedFence)"))
        return false;

    blk->waitFenceValue = waitVal;
    blk->signalFenceValue = signalVal;
    blk->frameIndex = p.frameIndex;
    blk->resetHistory = p.resetHistory ? 1u : 0u;
    blk->debugView = p.debugView;
    blk->composeFlags = (p.fogBaked ? 1u : 0u) | (p.linearLight ? 2u : 0u);   // reconstruct_compose.hlsl COMPOSE_*
    std::memcpy(blk->view, p.worldToView.m, sizeof(blk->view));
    std::memcpy(blk->projection, p.viewToClip.m, sizeof(blk->projection));
    std::memcpy(blk->prevView, p.prevWorldToView.m, sizeof(blk->prevView));
    std::memcpy(blk->prevProjection, p.prevViewToClip.m, sizeof(blk->prevProjection));

    blk->cameraPos[0] = p.cameraPos.x; blk->cameraPos[1] = p.cameraPos.y; blk->cameraPos[2] = p.cameraPos.z;
    blk->cameraNear = p.cameraNear;
    blk->cameraPosDelta[0] = p.cameraPosDelta.x; blk->cameraPosDelta[1] = p.cameraPosDelta.y; blk->cameraPosDelta[2] = p.cameraPosDelta.z;
    blk->cameraFar = p.cameraFar;
    blk->cameraFwd[0] = p.cameraFwd.x; blk->cameraFwd[1] = p.cameraFwd.y; blk->cameraFwd[2] = p.cameraFwd.z;
    blk->cameraFovY = p.cameraFovY;
    blk->cameraUp[0] = p.cameraUp.x; blk->cameraUp[1] = p.cameraUp.y; blk->cameraUp[2] = p.cameraUp.z;
    blk->frameTimeMs = p.frameTimeMs;
    blk->cameraRight[0] = p.cameraRight.x; blk->cameraRight[1] = p.cameraRight.y; blk->cameraRight[2] = p.cameraRight.z;
    blk->exposure = p.exposure;
    blk->jitterOffset[0] = p.jitterX;
    blk->jitterOffset[1] = p.jitterY;
    blk->sharpness = p.sharpness;
    blk->viewSpaceToMeters = 0.01f; // Chaos Theory: 1 Unreal unit = 1 cm
    blk->timing = Timing::On() ? 1u : 0u;

    const uint32_t timedBefore = blk->timedFrames;
    blk->command = Cmd_DispatchFrame;
    SetEvent(hReq);
    if (!WaitAck(10000, "DispatchFrame") || blk->status != 0)
    {
        spdlog::error("PathTracing: reconstructor DispatchFrame failed (status {})", blk->status);
        return false;
    }
    // Its steps' GPU time, for an earlier frame (the helper reads them back when that frame's slot comes round)
    if (blk->timedFrames != timedBefore)
        Timing::AddReconstruct(blk->stepMs);

    if (Fail(queue->Wait(sharedFence, signalVal), "Wait(sharedFence)"))
        return false;
    return true;
}

void pt::bk::ReconstructReleaseResources()
{
    CloseSharedResources();
}

void pt::bk::ReconstructShutdown()
{
    if (blk && hReq && hProc && !failed)
    {
        blk->command = Cmd_Shutdown;
        SetEvent(hReq);
        WaitAck(3000, "Shutdown");
    }
    CloseSharedResources();
    if (blk) { UnmapViewOfFile(blk); blk = nullptr; }
    if (hMap) { CloseHandle(hMap); hMap = nullptr; }
    if (hReq) { CloseHandle(hReq); hReq = nullptr; }
    if (hAck) { CloseHandle(hAck); hAck = nullptr; }
    if (hProc)
    {
        WaitForSingleObject(hProc, 2000);
        CloseHandle(hProc);
        hProc = nullptr;
    }
    started = false;
    failed = false;
}
