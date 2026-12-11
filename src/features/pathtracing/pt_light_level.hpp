#pragma once

#include "pt_scene.hpp"

#include <cstdint>

// The player's light level from the traced lighting (PathTracingLightLevel, off by default: it changes how the AI sees
// the player). The backend copies the box Sam covers on screen out of the tracer's diffuse lighting and its depth
// (PlanProbe, then Measured a ring of frames later); the average lighting on Sam stands in for the game's own measure
// (the pawn's LuminosityFactor), which the AI and the light meter read.
namespace pt::LightLevel
{
    // The largest box the backend copies (render pixels); a bigger one is cut around the pawn's middle
    constexpr uint32_t MaxProbeWidth = 512;
    constexpr uint32_t MaxProbeHeight = 640;
    // A probe every this many frames
    constexpr uint64_t ProbeEvery = 3;
    // The readback buffer: direct diffuse (RGBA16F), indirect diffuse (RGBA16F), depth (R32F)
    constexpr uint32_t LightPitch = MaxProbeWidth * 8;
    constexpr uint32_t DepthPitch = MaxProbeWidth * 4;
    constexpr uint64_t DirectOffset = 0;
    constexpr uint64_t IndirectOffset = uint64_t(LightPitch) * MaxProbeHeight;
    constexpr uint64_t DepthOffset = IndirectOffset * 2;
    constexpr uint64_t ReadbackSize = DepthOffset + uint64_t(DepthPitch) * MaxProbeHeight;

    struct Probe
    {
        uint32_t x = 0, y = 0, width = 0, height = 0;   // render pixels
        uint32_t renderW = 0, renderH = 0;
        float    nearZ = 0, farZ = 0;                   // view depth of Sam's pixels
        Float4x4 viewToWorld{};                         // to put the pixels back in the world
        Float4x4 viewToClip{};
        Float3   centre{};                              // the pawn's collision cylinder
        float    radius = 0, halfHeight = 0;
    };

    bool Enabled();
    // pt_capture.cpp, at the end of the main view: where the player's pawn is
    void Tick();
    // The box to copy this frame, in a render target of renderW x renderH; false when Sam is not in view or this frame
    // has no probe
    bool PlanProbe(const Camera& camera, uint64_t frameIndex, uint32_t renderW, uint32_t renderH, Probe& probe);
    // The copied box (ReadbackSize bytes, laid out as above)
    void Measured(const Probe& probe, const uint8_t* readback);
}
