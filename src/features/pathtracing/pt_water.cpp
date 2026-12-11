#include "stdafx.h"
#include "pt_water.hpp"
#include "pt_level_settings.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "pathtracing.hpp"
#include "scct_addrs.h"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <mutex>
#include <sstream>

// The tracer's own water: its switches, the level's values, and the game's splashes. The splashes come from the engine's
// ULevel::SpawnActor (hooked through the script's Spawn, native 278, the first time it runs): a spawned actor whose class
// is a splash or a step in water (XWaterSplash, XEM_JumpWaterSplash, XFootstepWater...) starts a ring where it spawns
// (pt_water.hlsl SimCS).

static Config::Value bPtWater("Graphics", "PathTracingWater", 1);
static Config::Value bPtWaterCaustics("Graphics", "PathTracingWaterCaustics", 1);
// The light the water reflects onto what stands over it (pt_direct.hlsl ReflectedCaustic): off by default, it cost about
// 3.6 ms on the GPU at the cargo ship for what it adds (2026-12-10); 1 turns it back on, the level's WaterReflection its scale
static Config::Value bPtWaterReflection("Graphics", "PathTracingWaterReflection", 0);

namespace
{
    constexpr int     NativeSpawn  = 278;   // Actor.Spawn
    constexpr size_t  MaxPending   = 64;

    using Native_t = void(__thiscall*)(void* object, void* stack, void* result);

    Native_t g_spawn = nullptr;
    std::mutex g_lock;
    std::vector<pt::Water::Splash> g_pending;

    Native_t* Natives()
    {
        return reinterpret_cast<Native_t*>(&scct::GNatives);
    }

    bool Contains(const std::string& text, const char* part)
    {
        return std::search(text.begin(), text.end(), part, part + std::strlen(part),
            [](char a, char b) { return std::tolower(static_cast<unsigned char>(a)) == std::tolower(static_cast<unsigned char>(b)); }) != text.end();
    }

    // A splash actor's ring strength (units): the big ones of a jump or a fall, the small ones of a bullet or a step
    float SplashStrength(const std::string& name)
    {
        // A step in water (XFootstepWater, XFootstepWaterSmall when sneaking)
        if (Contains(name, "footstepwater"))
            return Contains(name, "small") ? 0.7f : 1.3f;
        if (!Contains(name, "splash"))
            return 0.0f;
        if (Contains(name, "jump") || Contains(name, "huge") || Contains(name, "big"))
            return 3.0f;
        if (Contains(name, "small") || Contains(name, "bullet"))
            return 1.0f;
        return 1.8f;
    }

    // ULevel::SpawnActor (virtual, its vtable's +0x94), every actor the game spawns, from script or native code:
    // (class, name, location, rotation, template, no collision fail, remote owned, owner, instigator)
    struct SpawnVector { float x, y, z; };
    struct SpawnRotator { int32_t pitch, yaw, roll; };
    constexpr ptrdiff_t Actor_XLevel = 0x7C;          // execSpawn: the level it spawns into
    constexpr size_t    Level_SpawnActor = 0x94 / 4;  // its vtable slot
    SafetyHookInline g_spawnActor{};
    bool g_spawnTried = false;

    void NoteSpawn(const void* type, const SpawnVector& at)
    {
        if (!type || !scct::IsReadable(type, sizeof(void*)))
            return;
        const char* raw = scct::NameAnsi(ue::Reference(type).name);
        const std::string name = raw && scct::IsReadable(raw, 1) ? raw : std::string{};
        const float strength = SplashStrength(name);
        if (strength <= 0.0f)
            return;
        std::lock_guard lock(g_lock);
        if (g_pending.size() < MaxPending)
            g_pending.push_back({ { at.x, at.y, at.z }, strength });
    }

    void* __fastcall SpawnActor_Hook(void* level, void*, void* type, int32_t name, SpawnVector at, SpawnRotator rotation,
        void* source, int32_t noFail, int32_t remote, void* owner, void* instigator)
    {
        void* actor = g_spawnActor.thiscall<void*>(level, type, name, at, rotation, source, noFail, remote, owner, instigator);
        if (actor && bPtWater)
            NoteSpawn(type, at);
        return actor;
    }

    // The script's Spawn: at its first call, the level it spawns into gives ULevel::SpawnActor to hook
    void __fastcall execSpawn(void* self, void*, void* stack, void* result)
    {
        if (!g_spawnTried && self)
        {
            g_spawnTried = true;
            void* level = scct::IsReadable(static_cast<uint8_t*>(self) + Actor_XLevel, sizeof(void*))
                ? *reinterpret_cast<void**>(static_cast<uint8_t*>(self) + Actor_XLevel) : nullptr;
            void** vtable = level && scct::IsReadable(level, sizeof(void*)) ? *static_cast<void***>(level) : nullptr;
            void* spawn = vtable && scct::IsReadable(vtable + Level_SpawnActor, sizeof(void*)) ? vtable[Level_SpawnActor] : nullptr;
            if (spawn)
            {
                g_spawnActor = safetyhook::create_inline(spawn, SpawnActor_Hook);
                spdlog::info("PathTracing: the water's splashes come from ULevel::SpawnActor at {:08X}{}",
                    reinterpret_cast<uintptr_t>(spawn), g_spawnActor ? "" : ": not hooked");
            }
            else
                spdlog::error("PathTracing: ULevel::SpawnActor not found: the water's splashes are not seen");
        }
        g_spawn(self, stack, result);
    }

    float LevelFloat(const char* key, float fallback, float lo, float hi)
    {
        const auto v = pt::LevelSettings::Float(key);
        return v ? std::clamp(*v, lo, hi) : fallback;
    }
}

bool pt::Water::On()
{
    return bPtWater != 0;
}

bool pt::Water::CausticsOn()
{
    return bPtWaterCaustics != 0;
}

bool pt::Water::ReflectionOn()
{
    return bPtWaterReflection != 0;
}

const pt::Water::Values& pt::Water::Level()
{
    static Values values;
    static uint32_t generation = ~0u;
    if (generation == LevelSettings::Generation())
        return values;
    generation = LevelSettings::Generation();
    const Values defaults{};
    values.waveHeight = LevelFloat("WaterWaveHeight", defaults.waveHeight, 0.0f, 20.0f);
    values.waveLength = LevelFloat("WaterWaveLength", defaults.waveLength, 4.0f, 5000.0f);
    values.wind = LevelFloat("WaterWind", defaults.wind, -360.0f, 360.0f);
    values.rippleSpeed = LevelFloat("WaterRippleSpeed", defaults.rippleSpeed, 1.0f, 400.0f);
    values.rippleDamping = LevelFloat("WaterRippleDamping", defaults.rippleDamping, 0.0f, 20.0f);
    values.ripplePush = LevelFloat("WaterRipplePush", defaults.ripplePush, 0.0f, 10.0f);
    values.rippleMax = LevelFloat("WaterRippleMax", defaults.rippleMax, 0.1f, 20.0f);
    values.splash = LevelFloat("WaterSplash", defaults.splash, 0.0f, 10.0f);
    values.caustics = LevelFloat("WaterCaustics", defaults.caustics, 0.0f, 10.0f);
    values.reflection = LevelFloat("WaterReflection", defaults.reflection, 0.0f, 50.0f);
    values.depth = LevelFloat("WaterDepth", defaults.depth, 1.0f, 100000.0f);
    values.colourGiven = false;
    if (const auto text = LevelSettings::Key("WaterColour"))
    {
        float r = 0, g = 0, b = 0;
        if (std::sscanf(text->c_str(), "%f %f %f", &r, &g, &b) == 3)
        {
            values.colourGiven = true;
            values.colour = { std::clamp(r, 0.0f, 255.0f) / 255.0f, std::clamp(g, 0.0f, 255.0f) / 255.0f, std::clamp(b, 0.0f, 255.0f) / 255.0f };
        }
        else
            spdlog::warn("PtLevelSettings: [{}] WaterColour = {} is not R G B", LevelSettings::Map(), *text);
    }
    values.absorptionGiven = false;
    if (const auto text = LevelSettings::Key("WaterAbsorption"))
    {
        float r = 0, g = 0, b = 0;
        if (std::sscanf(text->c_str(), "%f %f %f", &r, &g, &b) == 3)
        {
            values.absorptionGiven = true;
            values.absorption = { std::clamp(r, 0.0f, 1000.0f), std::clamp(g, 0.0f, 1000.0f), std::clamp(b, 0.0f, 1000.0f) };
        }
        else
            spdlog::warn("PtLevelSettings: [{}] WaterAbsorption = {} is not R G B", LevelSettings::Map(), *text);
    }
    values.turbidity = LevelFloat("WaterTurbidity", defaults.turbidity, 0.0f, 1000.0f);
    values.particles = LevelFloat("WaterParticles", defaults.particles, 0.0f, 100.0f);
    values.particleSize = LevelFloat("WaterParticleSize", defaults.particleSize, 0.02f, 2.0f);
    values.meshes.clear();
    if (const auto text = LevelSettings::Key("WaterMeshes"))
    {
        std::istringstream in(*text);
        std::string name;
        while (std::getline(in, name, ','))
        {
            name.erase(0, name.find_first_not_of(" \t"));
            name.erase(name.find_last_not_of(" \t") + 1);
            if (!name.empty())
                values.meshes.push_back(name);
        }
        spdlog::info("PtLevelSettings: map {}: {} glass materials traced as its water (WaterMeshes)",
            LevelSettings::Map().empty() ? "?" : LevelSettings::Map(), values.meshes.size());
    }
    spdlog::info("PtLevelSettings: map {}: water waves {:.2f} high, {:.0f} long, wind {:.0f} deg; ripples {:.0f}/s, damping {:.2f}, "
        "push {:.2f}, max {:.1f}, splashes x{:.1f}; caustics x{:.1f}, reflected {}; depth {:.0f}, colour {}; absorption {}, turbidity {:.2f}, "
        "particles {:.2f} of {:.2f}",
        LevelSettings::Map().empty() ? "?" : LevelSettings::Map(), values.waveHeight, values.waveLength, values.wind,
        values.rippleSpeed, values.rippleDamping, values.ripplePush, values.rippleMax, values.splash, values.caustics, ReflectionOn() ? fmt::format("x{:.1f}", values.reflection) : std::string("off"), values.depth,
        values.colourGiven ? "given" : "the texture's",
        values.absorptionGiven ? fmt::format("{:.2f} {:.2f} {:.2f}", values.absorption.x, values.absorption.y, values.absorption.z)
                               : std::string("from the colour"),
        values.turbidity, values.particles, values.particleSize);
    return values;
}

bool pt::Water::LevelWater(std::string_view materialName)
{
    for (const auto& name : Level().meshes)
        if (name.size() == materialName.size() && std::equal(name.begin(), name.end(), materialName.begin(),
                [](char a, char b) { return std::tolower(static_cast<unsigned char>(a)) == std::tolower(static_cast<unsigned char>(b)); }))
            return true;
    return false;
}

std::vector<pt::Water::Splash> pt::Water::TakeSplashes()
{
    std::lock_guard lock(g_lock);
    std::vector<Splash> out;
    out.swap(g_pending);
    return out;
}

FEATURE(PostInit, PathTracingWaterSplashes)
{
    if (!PathTracing_Setting() || !scct::IsReadable(&scct::GIsEditor, sizeof(int)) || scct::GIsEditor)
        return;
    auto& slot = Natives()[NativeSpawn];
    if (!slot || !scct::IsReadable(reinterpret_cast<const void*>(slot), 1))
    {
        spdlog::error("PathTracing: native {} (Actor.Spawn) is empty: the water's splashes are not seen", NativeSpawn);
        return;
    }
    g_spawn = slot;
    slot = reinterpret_cast<Native_t>(&execSpawn);
    spdlog::info("PathTracing: Actor.Spawn (native {}) hooked: its first call finds ULevel::SpawnActor", NativeSpawn);
}
