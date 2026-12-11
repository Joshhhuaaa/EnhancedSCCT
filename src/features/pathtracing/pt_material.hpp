#pragma once

#include "pt_scene.hpp"
#include <algorithm>
#include <cmath>
#include <string>

namespace pt
{
    inline float SrgbChannelToLinear(float c)
    {
        c = std::clamp(c, 0.0f, 1.0f);
        return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f);
    }

    // Retail FGetHSV (109752D0) treats saturation 255 as white.
    // Converts chromaticity (hue/saturation) to linear space while keeping brightness linear,
    // so colored lights retain rich physical saturation without crushing mid-brightness emitters.
    inline Float3 AuthoredColor(uint8_t hue, uint8_t sat, uint8_t brightness, float scale = 1.0f)
    {
        const float h = hue * (6.0f / 256.0f);
        const int sector = std::clamp(static_cast<int>(h), 0, 5);
        const float fraction = h - sector;
        const float s = (255 - sat) / 255.0f;
        const float p = 1.0f - s;
        const float q = 1.0f - s * fraction;
        const float t = 1.0f - s * (1.0f - fraction);
        const Float3 chroma[] = { { 1.0f, t, p }, { q, 1.0f, p }, { p, 1.0f, t }, { p, q, 1.0f }, { t, p, 1.0f }, { 1.0f, p, q } };
        const Float3 c = chroma[sector];
        const float intensity = (brightness / 255.0f) * scale;
        return {
            SrgbChannelToLinear(c.x) * intensity,
            SrgbChannelToLinear(c.y) * intensity,
            SrgbChannelToLinear(c.z) * intensity,
        };
    }

    // A material's diffuse colour as the game applies it, linear. The game multiplies the surface by the colour in gamma
    // space, chroma and brightness together (PS c15 = zone ambient * colour: the bank's red curtains, brightness 100, give
    // 4/255 * (0.395, 0.153, 0.217)), so the brightness is decoded with the chroma.
    inline Float3 AuthoredSurfaceColor(uint8_t hue, uint8_t sat, uint8_t brightness)
    {
        const float h = hue * (6.0f / 256.0f);
        const int sector = std::clamp(static_cast<int>(h), 0, 5);
        const float fraction = h - sector;
        const float s = (255 - sat) / 255.0f;
        const float p = 1.0f - s;
        const float q = 1.0f - s * fraction;
        const float t = 1.0f - s * (1.0f - fraction);
        const Float3 chroma[] = { { 1.0f, t, p }, { q, 1.0f, p }, { p, 1.0f, t }, { p, q, 1.0f }, { t, p, 1.0f }, { 1.0f, p, q } };
        const Float3 c = chroma[sector];
        const float b = brightness / 255.0f;
        return { SrgbChannelToLinear(c.x * b), SrgbChannelToLinear(c.y * b), SrgbChannelToLinear(c.z * b) };
    }

    namespace Material
    {
        // Glow: SCX_glow_material (render interface slot 34); Particle: SCX_particle_material (slot 32)
        enum class Kind : uint8_t { None, Basic, Glass, Water, Reflection, Glow, Particle };

        void Install(const uintptr_t* renderInterfaceVtable);
        Kind ActiveKind(const uint8_t* renderInterface);
        // The material object being drawn through one of the hooked material passes, null outside them
        const void* ActiveObject(const uint8_t* renderInterface);
        // The material being drawn is the game's interface's (the OPSAT's 3D map, a HUD or menu package): not the world's
        bool MenuDraw(const uint8_t* renderInterface);
        // The glow or particle material being drawn is a light of the emissive lighting: a glow with a surface of its own
        // (bRenderBase), a glow card or beam only with Lights::EmissiveGlowCards, a particle only with Lights::EmissiveParticles
        bool GlowLights(const uint8_t* renderInterface);
        void Capture(DrawPacket& draw, const uint8_t* renderInterface);
        // The glow or particle material being drawn, its bytes as text for the capture's log; empty outside one
        std::string GlowDetails(const uint8_t* renderInterface);
    }
}
