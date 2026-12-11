#pragma once

#include "pt_scene.hpp"

#include <string>
#include <string_view>
#include <vector>

// The tracer's own water (tools/pathtracing/pt_water.hlsli, pt_water.hlsl): deep water (the game walks it as
// SURFACE_MediumWater) traced with waves and ripples of its own in place of the game's scrolling normal map and layers.
// Graphics.PathTracingWater (default 1) turns it on; 0 traces the game's water as before.
namespace pt::Water
{
    bool On();          // Graphics.PathTracingWater
    bool CausticsOn();  // Graphics.PathTracingWaterCaustics
    bool ReflectionOn();  // Graphics.PathTracingWaterReflection (default 0): the light it reflects onto walls

    // The level's values (EnhancedSCCT_PathTracing.ini, its section over [Default])
    struct Values
    {
        float waveHeight = 0.3f;     // WaterWaveHeight: the waves' amplitudes summed, units
        float waveLength = 140.0f;   // WaterWaveLength: the longest wave, units
        float wind = 35.0f;          // WaterWind: the direction the waves run, degrees from +x
        float rippleSpeed = 110.0f;  // WaterRippleSpeed: how fast rings spread, units a second
        float rippleDamping = 0.7f;  // WaterRippleDamping: how fast they die down, per second
        float ripplePush = 0.08f;    // WaterRipplePush: how high a thing moving through the water pushes it, units
        float rippleMax = 1.5f;      // WaterRippleMax: the highest a ripple gets, units
        float splash = 1.0f;         // WaterSplash: times the game's splashes' rings
        float caustics = 1.0f;       // WaterCaustics: times the caustics' contrast
        float reflection = 1.0f;     // WaterReflection: times the light it reflects onto what stands over it (its Fresnel share)
        float depth = 200.0f;        // WaterDepth: the depth (units) at which 60% of the water's colour gets through
        bool  colourGiven = false;   // WaterColour R G B 0..255: the hue deep water keeps; left out, the base texture's
        Float3 colour{ 1, 1, 1 };
        bool  absorptionGiven = false;   // WaterAbsorption R G B: what 100 units of water absorb of each (Beer-Lambert,
        Float3 absorption{ 0, 0, 0 };    // kept: e^-(value * units / 100)); left out, from WaterColour and WaterDepth
        float turbidity = 0.0f;      // WaterTurbidity: what 100 units of it scatter (its glow in the light), as absorption
        float particles = 0.0f;      // WaterParticles: specks drifting in it, per 1000 cubic units (at most one per cell)
        float particleSize = 0.3f;   // WaterParticleSize: their radius, units
        // WaterMeshes: glass materials, comma separated, traced as the level's deep water though the game does not walk
        // them as water (the lighthouse's open sea, OceanWave_LGH and Ocean_LGH, beside its beach water): one sea
        std::vector<std::string> meshes;
    };
    const Values& Level();
    bool LevelWater(std::string_view materialName);   // one of the level's WaterMeshes (its name, any case)

    // The game's water splashes (its script Spawn of a splash effect), since the last Take
    struct Splash
    {
        Float3 position;   // world
        float  strength;   // units
    };
    std::vector<Splash> TakeSplashes();
}
