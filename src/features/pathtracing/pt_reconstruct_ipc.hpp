#pragma once

// Shared 32-bit (EnhancedSCCT.asi) <-> 64-bit (EnhancedSCCT_Reconstruct64.exe) IPC contract.
// All fields are fixed-size POD with explicit alignment so x86 and x64 layouts match byte-for-byte.

#include <cstdint>

namespace pt::ipc
{
    constexpr uint32_t ProtocolVersion = 4;

    // Shared D3D12 texture indices opened via OpenSharedHandleByName
    enum SharedTexture : uint32_t
    {
        Tex_LinearDepth = 0,         // R32_FLOAT (renderSize): view-space linear Z, 0 on sky
        Tex_DeviceDepth,             // R32_FLOAT (renderSize): [0..1] device depth, 1 on sky
        Tex_MotionVectors,           // R16G16B16A16_FLOAT (renderSize): RG = prevUV - curUV, B = prevZ - curZ, A = reactive
        Tex_NormalsOctRoughMat,      // R16G16B16A16_FLOAT (renderSize): RG = oct normal, B = linear roughness, A = matType/3
        Tex_WorldNormalsRough,       // R16G16B16A16_FLOAT (renderSize): RGB = world normal, A = linear roughness
        Tex_DiffuseAlbedo,           // R16G16B16A16_FLOAT (renderSize): RGB = linear diffuse albedo, A = hit mask (0/1)
        Tex_SpecularAlbedo,          // R16G16B16A16_FLOAT (renderSize): RGB = ApproximateBRDF(F0, alpha, NoV), A = metallic
        Tex_Emissive,                // R16G16B16A16_FLOAT (renderSize): RGB = emissive + fog/sky, A = reserved
        Tex_NoisyDirectDiffuse,      // R16G16B16A16_FLOAT (renderSize): RGB = direct diffuse light in the game's units, without the albedo
        Tex_NoisyDirectSpecular,     // R16G16B16A16_FLOAT (renderSize): RGB = demodulated direct specular
        Tex_NoisyIndirectDiffuse,    // R16G16B16A16_FLOAT (renderSize): RGB = demodulated indirect diffuse, A = hit dist
        Tex_NoisyIndirectSpecular,   // R16G16B16A16_FLOAT (renderSize): RGB = demodulated indirect specular, A = hit dist
        Tex_OutputHdr,               // R16G16B16A16_FLOAT (displaySize): RGB = final linear HDR, A = hit mask (0/1)
        Tex_Fog,                     // R16G16B16A16_FLOAT (renderSize): the volumetric fog in front of each pixel's surface,
                                     //   RGB = its light (linear), A = the share of the surface that shows through
        Tex_Count
    };

    enum Command : uint32_t
    {
        Cmd_None = 0,
        Cmd_InitResources = 1,
        Cmd_DispatchFrame = 2,
        Cmd_Shutdown = 3,
    };

    enum UpscalerMode : uint32_t
    {
        Upscaler_Auto = 0,
        Upscaler_FSR  = 1,
        Upscaler_DLSS = 2,
    };

    enum QualityMode : uint32_t
    {
        Quality_NativeAA         = 0,
        Quality_Quality          = 1,
        Quality_Balanced         = 2,
        Quality_Performance      = 3,
        Quality_UltraPerformance = 4,
    };

    enum ActiveBackend : uint32_t
    {
        Backend_None    = 0,
        Backend_FSR_RR  = 1,   // AMD FSR Ray Regeneration + AMD FSR 4 / 3.1 Upscaler
        Backend_FSR_Up  = 2,   // AMD FSR 4 / 3.1 Upscaler (without RR)
        Backend_DLSS_RR = 3,   // NVIDIA DLSS Ray Reconstruction
        Backend_DLSS_SR = 4,   // NVIDIA DLSS Super Resolution
    };

    // The helper's GPU work, timed when SharedBlock::timing asks (PathTracingTiming): DLSS-RR denoises inside its upscale,
    // so there the denoise step is 0 and compose comes before it
    enum ReconstructStep : uint32_t
    {
        Step_Denoise = 0,   // FSR Ray Regeneration
        Step_Compose,       // the lighting remodulated with albedo, emissive, fog
        Step_Upscale,       // FSR 4 / 3.1, DLSS-RR or DLSS
        Step_Finalize,      // the hit mask and glass marks in OutputHdr.a
        Step_Count
    };

    struct alignas(8) SharedBlock
    {
        uint32_t version;
        uint32_t command;
        uint32_t generation;         // incremented whenever shared textures are recreated
        uint32_t status;             // 0 = OK, nonzero = error code

        // Adapter identity (matches 32-bit device LUID)
        uint32_t adapterLuidLow;
        int32_t  adapterLuidHigh;

        // Resolutions
        uint32_t renderWidth;
        uint32_t renderHeight;
        uint32_t displayWidth;
        uint32_t displayHeight;

        // Requested & active reconstruction modes
        uint32_t upscalerMode;       // UpscalerMode
        uint32_t qualityMode;        // QualityMode
        uint32_t enableDenoiser;     // 1 = use FSR-RR / DLSS-RR
        uint32_t activeBackend;      // written by 64-bit helper (ActiveBackend)
        uint32_t activeDenoiserOk;   // 1 if FSR-RR or DLSS-RR is active
        uint32_t activeUpscalerOk;   // 1 if FSR or DLSS upscaler is active

        // Frame synchronization (64-bit fence values on the shared ID3D12Fence)
        uint64_t waitFenceValue;     // 64-bit GPU waits for this value before reading inputs
        uint64_t signalFenceValue;   // 64-bit GPU signals this value after writing OutputHdr

        // Per-frame camera & dispatch data
        uint32_t frameIndex;
        uint32_t resetHistory;
        uint32_t debugView;          // 0 final, 1 albedo, 2 normals, 3 direct, 4 indirect, 5 split, 6 specular/roughness
        // reconstruct_compose.hlsl COMPOSE_*: 1 Tex_Fog holds this frame's fog, laid over the image before upscaling;
        // 2 the light is linear (the emissive lighting), the albedo laid on in linear
        uint32_t composeFlags;

        float view[16];              // row-major worldToView (v' = v * M)
        float projection[16];        // row-major unjittered viewToClip
        float prevView[16];          // row-major previous worldToView
        float prevProjection[16];    // row-major previous unjittered viewToClip

        float cameraPos[3];
        float cameraNear;
        float cameraPosDelta[3];     // prevPos - curPos (world space)
        float cameraFar;

        float cameraFwd[3];
        float cameraFovY;            // vertical FOV in radians
        float cameraUp[3];
        float frameTimeMs;
        float cameraRight[3];
        float exposure;

        float jitterOffset[2];       // subpixel jitter in render pixels
        float sharpness;
        float viewSpaceToMeters;     // 1 Unreal unit = 0.01m (1 cm in Chaos Theory!)

        char  backendSummary[128];   // human-readable description written by 64-bit helper

        // GPU time of the helper's steps (ReconstructStep), when timing is 1: read back when its command slot comes round
        // again, so a few frames late; timedFrames counts the times written
        uint32_t timing;
        uint32_t timedFrames;
        float    stepMs[Step_Count];
    };

    // Helper for building deterministic cross-process Windows kernel object names
    inline void FormatName(wchar_t* out, size_t count, const wchar_t* kind, uint32_t pid, uint32_t gen = 0, uint32_t idx = 0)
    {
        // Caller includes <cwchar>
        if (gen == 0 && idx == 0)
            swprintf_s(out, count, L"Local\\EnhancedSCCT_PT_%s_%u", kind, pid);
        else
            swprintf_s(out, count, L"Local\\EnhancedSCCT_PT_%s_%u_%u_%u", kind, pid, gen, idx);
    }
}
