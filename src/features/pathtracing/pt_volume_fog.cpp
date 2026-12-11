#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "pathtracing.hpp"
#include "pt_level_settings.hpp"
#include "pt_volume_fog.hpp"
#include "scct_globals.hpp"

#include <algorithm>
#include <cmath>
#include <optional>
#include <sstream>
#include <unordered_map>
#include <vector>

// The level's keys in plugins\EnhancedSCCT_PathTracing.ini (pt_level_settings.hpp), a section per map over [Default]:
//   FogEnabled       1 / 0
//   FogDensity       extinction per 1000 units; left out: the game's fog there, half of the light through where the
//                    game's fog is half way to its colour
//   FogDensityScale  times that density (1)
//   FogHeightFalloff the height above FogBaseHeight over which the density falls to 1/e; 0 or left out: even through
//                    the level
//   FogBaseHeight    world Z (0)
//   FogAnisotropy    how much the fog scatters forward, -1..1 (0.3)
//   FogColour        R G B, 0..255, the game's gamma: the light reaching the fog from everywhere; left out: the game's
//                    fog colour
//   FogAmbient       times that light (1)
//   FogLights        times the scene's lights' light in the fog (1)
//   FogLightMax      the most light one light gives a point of the fog (linear, as scattered to the camera), its colour
//                    kept: no bright ball of fog around a lamp; 0: no limit
//   FogLightFalloff  the distance past which a light's light in the fog falls off as real light does (1 / d^2), so a
//                    lamp's glow gathers around it; 0: the game's own falloff, nearly flat over the light's radius (100)
//   FogRange         the farthest view depth the fog's cells reach (20000)
//   FogNoiseAmount   how much the density varies about its mean, 0..1 (0: even); patches that drift with the wind
//   FogNoiseSize     the patches' size, world units
//   FogNoiseSpeed    how fast they drift, units a second
//   FogHide          material names, comma separated: the game's own fog sheets, light beams and mist sprites, skipped

// The player's switch for the volumetric fog (the options' Graphics page); off, the traced image has no fog
static Config::Value bPtFog("Graphics", "PathTracingFog", 1);

bool PathTracing_Fog()
{
    return bPtFog != 0;
}

bool PathTracing_SetFog(bool on)
{
    auto requested = bPtFog;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPtFog.value = requested.value;
    spdlog::info("PathTracing: volumetric fog {}", on ? "on" : "off");
    return true;
}

namespace
{
    struct Level
    {
        bool enabled = true;
        std::optional<float> density;
        float densityScale = 1.0f;
        float heightFalloff = 0.0f;
        float baseHeight = 0.0f;
        float anisotropy = 0.3f;
        std::optional<pt::Float3> colour;   // linear
        float ambient = 1.0f;
        float lights = 1.0f;
        float lightMax = 0.0f;
        float lightFalloff = 100.0f;
        float range = 20000.0f;
        float noiseAmount = 0.0f;
        float noiseSize = 600.0f;
        float noiseSpeed = 40.0f;
        std::vector<std::string> hide;
    };

    Level level;
    // The level settings' generation the values were read at: read again when it changes (a new map, a changed file)
    uint32_t loadedGeneration = 0;
    // When the fog was last on (Resolve): the game's fake fog is hidden only while it is
    ULONGLONG fogOnTick = 0;
    // Materials by object, hidden or not (cleared when the level's values are read)
    std::unordered_map<const void*, bool> hiddenMaterials;
    bool hiding = false;   // inside a draw of a hidden material
    const void* drawing = nullptr;   // the material of the hooked draw the game is in

    float GammaToLinear(float c)
    {
        c = std::clamp(c, 0.0f, 1.0f);
        return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f);
    }

    Level Load()
    {
        using namespace pt::LevelSettings;
        Level l;
        if (!Exists())
            return l;
        if (auto v = Float("FogEnabled"))
            l.enabled = *v != 0.0f;
        if (auto v = Float("FogDensity"))
            l.density = std::max(*v, 0.0f) / 1000.0f;
        if (auto v = Float("FogDensityScale"))
            l.densityScale = std::max(*v, 0.0f);
        if (auto v = Float("FogHeightFalloff"))
            l.heightFalloff = *v > 0.0f ? 1.0f / *v : 0.0f;
        if (auto v = Float("FogBaseHeight"))
            l.baseHeight = *v;
        if (auto v = Float("FogAnisotropy"))
            l.anisotropy = std::clamp(*v, -0.95f, 0.95f);
        if (auto text = Key("FogColour"))
        {
            std::istringstream in(*text);
            float r, g, b;
            if (in >> r >> g >> b)
                l.colour = pt::Float3{ GammaToLinear(r / 255.0f), GammaToLinear(g / 255.0f), GammaToLinear(b / 255.0f) };
            else
                spdlog::warn("PtVolumeFog: [{}] FogColour = {} is not R G B", Map(), *text);
        }
        if (auto v = Float("FogAmbient"))
            l.ambient = std::max(*v, 0.0f);
        if (auto v = Float("FogLights"))
            l.lights = std::max(*v, 0.0f);
        if (auto v = Float("FogLightMax"))
            l.lightMax = std::max(*v, 0.0f);
        if (auto v = Float("FogLightFalloff"))
            l.lightFalloff = std::max(*v, 0.0f);
        if (auto v = Float("FogRange"))
            l.range = std::clamp(*v, 500.0f, 200000.0f);
        if (auto v = Float("FogNoiseAmount"))
            l.noiseAmount = std::clamp(*v, 0.0f, 1.0f);
        if (auto v = Float("FogNoiseSize"))
            l.noiseSize = std::clamp(*v, 10.0f, 100000.0f);
        if (auto v = Float("FogNoiseSpeed"))
            l.noiseSpeed = std::clamp(*v, 0.0f, 10000.0f);
        if (auto text = Key("FogHide"))
        {
            std::istringstream in(*text);
            std::string name;
            while (std::getline(in, name, ','))
            {
                name.erase(0, name.find_first_not_of(" \t"));
                name.erase(name.find_last_not_of(" \t") + 1);
                if (!name.empty())
                    l.hide.push_back(name);
            }
        }
        return l;
    }
}

namespace
{
    void LogLevel()
    {
        const auto& map = pt::LevelSettings::Map();
        spdlog::info("PtVolumeFog: map {}: {}, density {}, height falloff {:.6f}/unit above {}, anisotropy {}, lights x{}, range {}, "
        "light at most {}, falling off past {} units, noise {} of {} units drifting {} units/s, {} hidden materials", map.empty() ? "?" : map, level.enabled ? "on" : "off",
        level.density ? std::format("{:.6f}/unit", *level.density) : std::string("from the game's fog"), level.heightFalloff,
        level.baseHeight, level.anisotropy, level.lights, level.range, level.lightMax, level.lightFalloff, level.noiseAmount, level.noiseSize, level.noiseSpeed,
        level.hide.size());
    }

    // The level's values, read again after a map change or a change to the file
    void Sync()
    {
        if (loadedGeneration == pt::LevelSettings::Generation())
            return;
        loadedGeneration = pt::LevelSettings::Generation();
        level = Load();
        hiddenMaterials.clear();
        LogLevel();
    }
}

pt::VolumeFog::Values pt::VolumeFog::Resolve(const Raster::Fog& gameFog, const Environment& env, const Float3& cameraPos)
{
    Sync();
    Values v;
    if (!level.enabled || bPtFog == 0)
        return v;

    // The game's fog: as much light comes through as the game's fog leaves of a surface, where it is half way to its
    // colour, or where it stops thickening (its coordinate at 1) if it never gets there
    float density = 0.0f;
    Float3 colour{};
    if (gameFog.valid && gameFog.scale > 1e-6f)
    {
        const float n = std::sqrt(gameFog.plane[0] * gameFog.plane[0] + gameFog.plane[1] * gameFog.plane[1] + gameFog.plane[2] * gameFog.plane[2]);
        const float u0 = gameFog.plane[0] * cameraPos.x + gameFog.plane[1] * cameraPos.y + gameFog.plane[2] * cameraPos.z + gameFog.plane[3];
        const float u = std::min((0.5f - gameFog.bias) / gameFog.scale, 1.0f);
        const float f = std::clamp(u * gameFog.scale + gameFog.bias, 0.0f, 0.95f);
        if (n > 1e-9f && f > 0.0f)
            density = -std::log(1.0f - f) / std::max((u - u0) / n, 100.0f);
        colour = { GammaToLinear(gameFog.colour[0]), GammaToLinear(gameFog.colour[1]), GammaToLinear(gameFog.colour[2]) };
    }
    else if (env.fogDensity > 0.0f && env.fogEnd > env.fogStart)
    {
        density = -std::log(1.0f - std::min(env.fogDensity, 0.95f)) / std::max(env.fogEnd, 100.0f);
        colour = env.fogColor;
    }
    if (level.density)
        density = *level.density;
    density *= level.densityScale;
    if (level.colour)
        colour = *level.colour;

    v.on = density > 0.0f;
    v.density = density;
    v.heightFalloff = level.heightFalloff;
    v.baseHeight = level.baseHeight;
    v.anisotropy = level.anisotropy;
    v.light = { colour.x * level.ambient, colour.y * level.ambient, colour.z * level.ambient };
    v.lightScale = level.lights;
    v.lightMax = level.lightMax;
    v.lightFalloff = level.lightFalloff;
    v.farDepth = level.range;
    v.noiseAmount = level.noiseAmount;
    v.noiseSize = level.noiseSize;
    v.noiseSpeed = level.noiseSpeed;
    if (v.on)
        fogOnTick = GetTickCount64();
    return v;
}

namespace
{
    // The render interface's per-material-class draws: thiscall (material, geometry), ret 8
    constexpr int HideSlots[] = { 26, 32, 34 };
    SafetyHookInline hideHooks[std::size(HideSlots)];

    bool HiddenMaterial(const void* material)
    {
        Sync();
        if (!material || level.hide.empty())
            return false;
        auto [it, added] = hiddenMaterials.try_emplace(material, false);
        if (added && scct::IsReadable(material, 0x24))
        {
            const char* name = scct::NameAnsi(*reinterpret_cast<const int32_t*>(static_cast<const uint8_t*>(material) + 0x20));
            if (name && scct::IsReadable(name, 1))
            {
                it->second = pt::VolumeFog::Hides(name);
                if (it->second)
                    spdlog::info("PtVolumeFog: hiding {} ({}) while the fog is on", name, pt::LevelSettings::Map());
            }
        }
        return it->second;
    }

    template <int I>
    uint32_t __fastcall DrawHidable(void* ri, void*, void* material, void* geometry)
    {
        const bool hide = GetTickCount64() - fogOnTick < 500 && HiddenMaterial(material);
        const bool before = std::exchange(hiding, hide);
        const void* drawingBefore = std::exchange(drawing, material);
        const auto result = hideHooks[I].thiscall<uint32_t>(ri, material, geometry);
        hiding = before;
        drawing = drawingBefore;
        return result;
    }
    using DrawFn = uint32_t(__fastcall*)(void*, void*, void*, void*);
    constexpr DrawFn hideDetours[] = { &DrawHidable<0>, &DrawHidable<1>, &DrawHidable<2> };
}

void pt::VolumeFog::InstallHide(const uintptr_t* vtable)
{
    int installed = 0;
    for (size_t i = 0; i < std::size(HideSlots); ++i)
    {
        hideHooks[i] = safetyhook::create_inline(reinterpret_cast<void*>(vtable[HideSlots[i]]), reinterpret_cast<void*>(hideDetours[i]));
        if (hideHooks[i])
            ++installed;
        else
            spdlog::warn("PtVolumeFog: render interface slot {} not hooked: its fake fog stays", HideSlots[i]);
    }
    spdlog::info("PtVolumeFog: {} of {} material draws hooked for hiding fake fog", installed, std::size(HideSlots));
}

bool pt::VolumeFog::HidingDraw()
{
    return hiding;
}

const void* pt::VolumeFog::DrawingMaterial()
{
    return drawing;
}

std::string pt::VolumeFog::MaterialName(const void* material)
{
    if (!material || !scct::IsReadable(material, 0x24))
        return {};
    const char* name = scct::NameAnsi(*reinterpret_cast<const int32_t*>(static_cast<const uint8_t*>(material) + 0x20));
    return name && scct::IsReadable(name, 1) ? std::string(name) : std::string();
}

bool pt::VolumeFog::Hides(std::string_view material)
{
    if (material.empty() || !level.enabled)
        return false;
    for (const auto& name : level.hide)
        if (name.size() == material.size() &&
            std::equal(name.begin(), name.end(), material.begin(), [](char a, char b) { return std::tolower(a) == std::tolower(b); }))
            return true;
    return false;
}
