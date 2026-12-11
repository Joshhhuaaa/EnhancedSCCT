#include "stdafx.h"
#include "pt_scene.hpp"
#include "pt_material.hpp"
#include "pt_loose_assets.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "pathtracing.hpp"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <numbers>
#include <random>
#include <unordered_map>
#include <unordered_set>

namespace
{
    using namespace pt;
    using ue::FindClass;
    using ue::FindProperty;
    using ue::Property;
    using ue::Read;
    using Clock = std::chrono::steady_clock;

    Config::Float lightScale("Graphics", "PathTracingLightScale", 1.0f);
    Config::Float lightDistance("Graphics", "PathTracingLightDistance", 8000.0f);
    // Test: logs the nearest lights (name, set, effect, colour, radius, place) every five seconds
    Config::Value lightLog("Graphics", "PathTracingLightLog", 0);
    constexpr auto RefreshInterval = std::chrono::milliseconds(500);
    constexpr size_t MaxLights = 512;

    struct ColorFields
    {
        Property hue, saturation, brightness;
    };

    struct BgraColor
    {
        uint8_t b, g, r, a;
    };

    struct Fields
    {
        const ue::UClass* game = FindClass("Engine.GameEngine");
        const ue::UClass* level = FindClass("Engine.Level");
        const ue::UClass* actor = FindClass("Engine.Actor");
        const ue::UClass* light = FindClass("Engine.Light");
        const ue::UClass* zone = FindClass("Engine.ZoneInfo");
        const ue::UClass* info = FindClass("Engine.LevelInfo");

        Property current = FindProperty(game, "GLevel", "ObjectProperty");
        Property xLevel = FindProperty(actor, "XLevel", "ObjectProperty");
        Property location = FindProperty(actor, "Location", "StructProperty");
        Property rotation = FindProperty(actor, "Rotation", "StructProperty");
        Property base = FindProperty(actor, "Base", "ObjectProperty");
        Property regionZone = ue::FindMember(FindProperty(actor, "Region", "StructProperty"), "Zone", "ObjectProperty");
        Property deleting = FindProperty(actor, "bDeleteMe", "BoolProperty");
        Property pending = FindProperty(actor, "bPendingDelete", "BoolProperty");

        ColorFields color{ FindProperty(light, "LightHue", "ByteProperty"),
            FindProperty(light, "LightSaturation", "ByteProperty"), FindProperty(light, "LightBrightness", "ByteProperty") };
        ColorFields ambient{ FindProperty(zone, "AmbientHue", "ByteProperty"),
            FindProperty(zone, "AmbientSaturation", "ByteProperty"), FindProperty(zone, "AmbientBrightness", "ByteProperty") };
        ColorFields specularColor{ FindProperty(light, "LightSpecularHue", "ByteProperty"),
            FindProperty(light, "LightSpecularSaturation", "ByteProperty"), FindProperty(light, "LightSpecularBrightness", "ByteProperty") };

        Property type = FindProperty(light, "LightType", "ByteProperty");
        Property effect = FindProperty(light, "LightEffect", "ByteProperty");
        Property lightRadius = FindProperty(light, "LightRadius", "ByteProperty");
        Property flicker = FindProperty(light, "FlickerMinIntensity", "ByteProperty");
        Property cone = FindProperty(light, "LightCone", "ByteProperty");
        Property diffuse = FindProperty(light, "DiffuseRadius", "FloatProperty");
        Property specularRange = FindProperty(light, "SpecularRadius", "FloatProperty");
        Property independentSpecular = FindProperty(light, "bIndependentSpecularColor", "BoolProperty");
        Property diffuseIntensity = FindProperty(light, "SM3_LightIntensity", "ByteProperty");
        Property specularIntensity = FindProperty(light, "SM3_LightSpecularIntensity", "ByteProperty");
        Property lightSet = FindProperty(light, "LightSet", "ByteProperty");
        Property specular = FindProperty(light, "bEnableSpecular", "BoolProperty");
        Property shadows = FindProperty(light, "bCastShadows", "BoolProperty");

        // ZoneInfo environment / fog properties
        Property interiorZone = FindProperty(zone, "InteriorZone", "BoolProperty");
        Property bDistanceFog = FindProperty(zone, "bDistanceFog", "BoolProperty");
        Property distanceFogColor = FindProperty(zone, "DistanceFogColor", "StructProperty");
        Property distanceFogStart = FindProperty(zone, "DistanceFogStart", "FloatProperty");
        Property distanceFogEnd = FindProperty(zone, "DistanceFogEnd", "FloatProperty");
        Property distanceFogDensity = FindProperty(zone, "DistanceFogDensity", "ByteProperty");

        bool Ready() const
        {
            return level && info && current.offset >= 0 && xLevel.offset >= 0 && location.elementSize == sizeof(Float3) &&
                type.offset >= 0 && effect.offset >= 0 && color.brightness.offset >= 0 && pending.mask && deleting.mask &&
                rotation.elementSize == 12 && diffuse.offset >= 0 && lightSet.offset >= 0 &&
                color.hue.offset >= 0 && color.saturation.offset >= 0 && shadows.mask && cone.offset >= 0;
        }

        bool InLevel(ue::View view, const void* activeLevel) const
        {
            return Read<const void*>(view, xLevel) == activeLevel &&
                ue::ReadBool(view, deleting) == false && ue::ReadBool(view, pending) == false;
        }
    };

    struct Emitter
    {
        ue::ObjectRef actor;
        bool echelon;
    };

    struct Rotator { int pitch, yaw, roll; };

    // Rows are the rotated X, Y and Z axes (FRotationMatrix)
    struct Axes { Float3 x, y, z; };

    // A light based on the lamp actor that carries it, as the light was when the lamp last stood still
    struct Mount
    {
        Float3 lightAt{};   // the light's own Location: the game never updates it when the lamp moves
        Float3 baseAt{};    // the lamp when the light was bound
        Axes   baseAxes{};
        Float3 local{};     // light position in the lamp's frame
        Float3 localDir{};  // light direction in the lamp's frame
        bool   oriented = false;
    };

    struct Scene
    {
        ue::ObjectRef level, info;
        Property deadLight;
        std::vector<Emitter> emitters;
        std::vector<ue::ObjectRef> cameras;
        Clock::time_point nextScan;
        bool loggedSummary = false;
        std::unordered_map<const void*, Mount> mounts;
        std::shared_ptr<const MeshZones> meshZones;
        // The actors that place remembered meshes (ActorOf), and where a search found none, when to look again
        std::unordered_map<const void*, Float4x4> placers;   // with its pose this frame
        std::unordered_map<uint64_t, Clock::time_point> searchedAt;
        uint32_t searchesThisFrame = 0;
        // The level's moving actors: what turns, swings, slides or is thrown, and what hangs on those (ScanMovers); their
        // poses and the placers', read once a frame and kept by where they stand (PoseCell), for ActorOf to match every
        // static mesh drawn against
        std::vector<const void*> movers;
        Clock::time_point nextMoverScan;
        uint32_t moverScans = 0;
        uint32_t moverPlacersLogged = 0;
        std::vector<std::pair<const void*, Float4x4>> moverPoses;
        std::unordered_multimap<uint64_t, uint32_t> moverCells;

        void Scan(const Fields& f, ue::ObjectRef active, Clock::time_point now)
        {
            if (active != level)
            {
                loggedSummary = false;
                mounts.clear();
                placers.clear();
                searchedAt.clear();
                movers.clear();
                moverPoses.clear();
                moverCells.clear();
                nextMoverScan = {};
                moverScans = 0;
                moverPlacersLogged = 0;
            }
            level = active;
            nextScan = now + RefreshInterval;
            info = {};
            emitters.clear();
            cameras.clear();
            if (!level.address)
                return;
            auto echelon = FindClass("Echelon.ELight");
            auto camera = FindClass("Echelon.EPlayerCam");
            deadLight = FindProperty(echelon, "bDeadLight", "BoolProperty");
            const ue::UClass* types[] = { f.light, f.info, camera, FindClass("Engine.PlayerController") };
            ue::ForEachObjectOfClass(types, [&](ue::ObjectRef ref) {
                if (!f.InLevel(ref.Open(), level.address))
                    return;
                if (ue::IsA(ref.address, f.light))
                    emitters.push_back({ ref, ue::IsA(ref.address, echelon) });
                else if (ue::IsA(ref.address, f.info))
                    info = ref;
                else
                    cameras.push_back(ref);
            });
        }
    };

    float DistanceSquared(Float3 a, Float3 b)
    {
        const float x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
        return x * x + y * y + z * z;
    }

    std::optional<Float3> LightColor(ue::View view, const ColorFields& fields, float scale)
    {
        const auto hue = Read<uint8_t>(view, fields.hue);
        const auto sat = Read<uint8_t>(view, fields.saturation);
        const auto brightness = Read<uint8_t>(view, fields.brightness);
        if (!hue || !sat || !brightness)
            return {};
        return pt::AuthoredColor(*hue, *sat, *brightness, scale);
    }

    std::optional<Float3> AmbientColorLinear(ue::View view, const ColorFields& fields, float scale)
    {
        const auto hue = Read<uint8_t>(view, fields.hue);
        const auto sat = Read<uint8_t>(view, fields.saturation);
        const auto brightness = Read<uint8_t>(view, fields.brightness);
        if (!hue || !sat || !brightness)
            return {};
        if (*brightness == 0)
            return Float3{ 0.0f, 0.0f, 0.0f };
        // Zone ambient is authored in sRGB/gamma space (e.g. 5/255 in dark caves -> ~0.0015 linear, NOT 0.0196 linear).
        const Float3 unitChroma = pt::AuthoredColor(*hue, *sat, 255, 1.0f);
        const float linIntensity = SrgbChannelToLinear(*brightness / 255.0f) * scale;
        return Float3{ unitChroma.x * linIntensity, unitChroma.y * linIntensity, unitChroma.z * linIntensity };
    }

    Environment CollectEnvironment(const Scene& scene, const Fields& f, Float3 eye, float scale)
    {
        Environment env{};
        ue::View activeZoneView{};
        float bestDistSq = 250.0f * 250.0f;

        for (const auto& camera : scene.cameras)
        {
            auto view = camera.Open();
            auto position = Read<Float3>(view, f.location);
            if (!position || !f.InLevel(view, scene.level.address))
                continue;
            const float d2 = DistanceSquared(*position, eye);
            if (d2 >= bestDistSq)
                continue;
            auto zone = Read<const void*>(view, f.regionZone).value_or(nullptr);
            if (!ue::IsA(zone, f.zone))
                continue;
            auto zoneView = ue::Reference(zone).Open();
            if (f.InLevel(zoneView, scene.level.address))
            {
                bestDistSq = d2;
                activeZoneView = zoneView;
                env.zone = zone;
            }
        }
        if (activeZoneView.empty())
        {
            auto infoView = scene.info.Open();
            if (f.InLevel(infoView, scene.level.address))
            {
                activeZoneView = infoView;
                env.zone = scene.info.address;
            }
        }

        if (!activeZoneView.empty())
        {
            // Properly gamma-decoded linear zone ambient so pitch-black stealth rooms stay truly dark when lights are out
            env.ambient = AmbientColorLinear(activeZoneView, f.ambient, scale * 0.85f).value_or(Float3{ 0.0012f, 0.0015f, 0.0020f });
            env.interiorZone = ue::ReadBool(activeZoneView, f.interiorZone).value_or(false);

            if (ue::ReadBool(activeZoneView, f.bDistanceFog).value_or(false))
            {
                const auto fogCol = Read<BgraColor>(activeZoneView, f.distanceFogColor);
                const float start = Read<float>(activeZoneView, f.distanceFogStart).value_or(3000.0f);
                const float end = Read<float>(activeZoneView, f.distanceFogEnd).value_or(8000.0f);
                const uint8_t density = Read<uint8_t>(activeZoneView, f.distanceFogDensity).value_or(0);
                if (fogCol && end > start && density > 0)
                {
                    env.fogColor = {
                        SrgbChannelToLinear(fogCol->r / 255.0f),
                        SrgbChannelToLinear(fogCol->g / 255.0f),
                        SrgbChannelToLinear(fogCol->b / 255.0f),
                    };
                    env.fogStart = start;
                    env.fogEnd = end;
                    env.fogDensity = density / 255.0f;
                }
            }
        }

        // Physical night sky dome (only sampled by rays that actually miss all geometry and escape to the open sky)
        if (env.interiorZone)
        {
            env.skyZenith  = { env.ambient.x * 0.50f, env.ambient.y * 0.50f, env.ambient.z * 0.50f };
            env.skyHorizon = { env.ambient.x * 0.75f, env.ambient.y * 0.75f, env.ambient.z * 0.75f };
        }
        else
        {
            // Night sky: the zone's distance-fog colour is what SCCT fades distant geometry and its sky dome into,
            // so it is the sky colour. Without fog, fall back to the zone ambient. No invented colour bias.
            const float fogLuma = env.fogColor.x * 0.2126f + env.fogColor.y * 0.7152f + env.fogColor.z * 0.0722f;
            const Float3 src = fogLuma > 0.002f ? env.fogColor : env.ambient;
            auto limit = [](Float3 c, float maxChannel)
            {
                const float m = std::max({ c.x, c.y, c.z, 1e-6f });
                const float k = m > maxChannel ? maxChannel / m : 1.0f;
                return Float3{ c.x * k, c.y * k, c.z * k };
            };
            env.skyZenith  = limit({ src.x * 0.35f + env.ambient.x * 0.5f, src.y * 0.35f + env.ambient.y * 0.5f,
                                     src.z * 0.35f + env.ambient.z * 0.5f }, 0.02f);
            env.skyHorizon = limit({ src.x * 0.60f + env.ambient.x * 0.5f, src.y * 0.60f + env.ambient.y * 0.5f,
                                     src.z * 0.60f + env.ambient.z * 0.5f }, 0.03f);
        }

        return env;
    }

    enum Effect : uint8_t { Omni = 0, Spotlight = 1, PerPixelOmni = 2, PerPixelSpot = 3, ShadowSpot = 4 };

    // LT_Flicker modulates EPP lights by 1 - k + k * appFrand() (10AC04A8).
    float Flicker(ue::View view, const Fields& f, uint8_t effect)
    {
        if (effect != PerPixelOmni && effect != PerPixelSpot)
            return 1.0f;
        auto intensity = Read<uint8_t>(view, f.flicker);
        if (!intensity)
            return 1.0f;
        static std::minstd_rand random;
        const float k = *intensity * 0.00392f;
        return 1.0f - k + k * std::generate_canonical<float, 24>(random);
    }

    Axes AxesOf(const Rotator& r)
    {
        constexpr float unit = std::numbers::pi_v<float> / 32768.0f;
        const float p = uint16_t(r.pitch) * unit, y = uint16_t(r.yaw) * unit, w = uint16_t(r.roll) * unit;
        const float sp = std::sin(p), cp = std::cos(p), sy = std::sin(y), cy = std::cos(y), sr = std::sin(w), cr = std::cos(w);
        return { { cp * cy, cp * sy, sp },
                 { sr * sp * cy - cr * sy, sr * sp * sy + cr * cy, -sr * cp },
                 { -(cr * sp * cy + sr * sy), cy * sr - cr * sp * sy, cr * cp } };
    }

    float Dot(const Float3& a, const Float3& b) { return a.x * b.x + a.y * b.y + a.z * b.z; }

    Float3 ToLocal(const Axes& a, const Float3& v) { return { Dot(v, a.x), Dot(v, a.y), Dot(v, a.z) }; }

    Float3 ToWorld(const Axes& a, const Float3& v)
    {
        return { v.x * a.x.x + v.y * a.y.x + v.z * a.z.x, v.x * a.x.y + v.y * a.y.y + v.z * a.z.y,
                 v.x * a.x.z + v.y * a.y.z + v.z * a.z.z };
    }

    bool Orient(Light& light, ue::View view, const Fields& f)
    {
        auto rot = Read<Rotator>(view, f.rotation);
        if (!rot)
            return false;
        light.direction = AxesOf(*rot).x;
        if (light.kind == LightKind::Spot)
        {
            auto cone = Read<uint8_t>(view, f.cone);
            if (!cone || !*cone)
            {
                // Spotlight with zero cone acts as an omni point emitter
                light.kind = LightKind::Point;
                return true;
            }
            // RenderLightInfo.Theta = 0, Phi = LightCone * pi / 256 (10AC06F0). Phi is the full angle.
            const float halfAngle = *cone * (std::numbers::pi_v<float> / 512.0f);
            light.cosOuter = std::cos(halfAngle);
            light.cosInner = std::cos(halfAngle * 0.55f);
        }
        return true;
    }

    struct Candidate
    {
        float distanceSquared;
        Light light;
    };

    float LocalRadius(ue::View view, Property field)
    {
        const float radius = Read<float>(view, field).value_or(0.0f);
        return std::isfinite(radius) && radius > 0.0f ? radius : 0.0f;
    }

    // The colour SCCT's SM3 world shaders light with, as they receive it (verified against the PS constants c6..c13 the
    // game sets per draw): an HSV colour with the hue byte as 0..360 degrees and saturation inverted (255 is white),
    // times brightness / 255, times intensity * 2 / 255, times 8 for omni lights and 4 for spots. It is in the shaders'
    // gamma-space units (the shaders light in gamma space).
    Float3 GameColor(uint8_t hue, uint8_t saturation, uint8_t brightness, uint8_t intensity, float factor)
    {
        const float h = hue * (6.0f / 256.0f);
        const float s = 1.0f - saturation / 255.0f;
        const int sector = static_cast<int>(h) % 6;
        const float f = h - std::floor(h);
        const float p = 1.0f - s, q = 1.0f - s * f, t = 1.0f - s * (1.0f - f);
        const Float3 rgb[6]{ { 1, t, p }, { q, 1, p }, { p, 1, t }, { p, q, 1 }, { t, p, 1 }, { 1, p, q } };
        const float scale = brightness / 255.0f * (intensity * 2.0f / 255.0f) * factor;
        return { rgb[sector].x * scale, rgb[sector].y * scale, rgb[sector].z * scale };
    }

    bool SetEmission(Light& light, ue::View view, const Fields& f, float scale, float modulation, uint8_t effect)
    {
        // Lightmap lights (Omni, Spotlight) are baked into the lightmaps and vertex colours the game lights with as
        // ambient; only the per-pixel lights are applied by the shaders
        if (effect == Omni || effect == Spotlight)
            return false;
        const float factor = (effect == PerPixelOmni ? 8.0f : 4.0f) * scale;
        const auto byte = [&](Property p, uint8_t fallback) { return Read<uint8_t>(view, p).value_or(fallback); };
        const uint8_t diffuseIntensity = byte(f.diffuseIntensity, 128), specularIntensity = byte(f.specularIntensity, 128);
        const bool independent = ue::ReadBool(view, f.independentSpecular).value_or(false);
        const ColorFields& specularFields = independent ? f.specularColor : f.color;
        light.color = GameColor(byte(f.color.hue, 0), byte(f.color.saturation, 255), byte(f.color.brightness, 0),
            diffuseIntensity, factor * modulation);
        light.specularColor = GameColor(byte(specularFields.hue, 0), byte(specularFields.saturation, 255),
            byte(specularFields.brightness, 0), specularIntensity, factor * (independent ? 1.0f : modulation));
        if (!light.enableSpecular)
            light.specularColor = {};
        const auto lit = [](Float3 c) { return c.x > 0.0005f || c.y > 0.0005f || c.z > 0.0005f; };
        return light.radius > 0.0f && (lit(light.color) || lit(light.specularColor));
    }

    // SCCT leaves a Light actor where it was placed when the lamp it is based on swings or falls (a lamp hit by a
    // thrown object). The light is bound to its Base while both are at rest and from then on moves and turns with it.
    void FollowBase(Light& light, const Emitter& emitter, ue::View view, Scene& scene, const Fields& f)
    {
        constexpr float MaxOffset = 512.0f;   // a light further from its Base was placed elsewhere on purpose
        const void* base = Read<const void*>(view, f.base).value_or(nullptr);
        if (!base || base == scene.level.address || !ue::IsA(base, f.actor))
            return;
        const auto baseView = ue::Reference(base).Open();
        const auto at = Read<Float3>(baseView, f.location);
        const auto rot = Read<Rotator>(baseView, f.rotation);
        if (!at || !rot)
            return;
        const Float3 offset{ light.position.x - at->x, light.position.y - at->y, light.position.z - at->z };
        const Axes axes = AxesOf(*rot);
        auto& mount = scene.mounts[emitter.actor.address];
        if (mount.lightAt.x != light.position.x || mount.lightAt.y != light.position.y || mount.lightAt.z != light.position.z)
        {
            // First sight, or the game moved the light itself: bind anew
            mount.lightAt = light.position;
            mount.baseAt = *at;
            mount.baseAxes = axes;
            mount.local = ToLocal(axes, offset);
            mount.oriented = light.kind != LightKind::Point;
            mount.localDir = mount.oriented ? ToLocal(axes, light.direction) : Float3{};
        }
        if (Dot(mount.local, mount.local) > MaxOffset * MaxOffset)
            return;
        const Float3 moved = ToWorld(axes, mount.local);
        light.position = { at->x + moved.x, at->y + moved.y, at->z + moved.z };
        if (mount.oriented)
            light.direction = ToWorld(axes, mount.localDir);
        light.followsActor = true;
        // Back to where the game has the light: into the lamp's frame now, out of it as it was when bound
        auto& m = light.toPlaced.m;
        const float* now[3]{ &axes.x.x, &axes.y.x, &axes.z.x };
        const float* then[3]{ &mount.baseAxes.x.x, &mount.baseAxes.y.x, &mount.baseAxes.z.x };
        m[0][3] = m[1][3] = m[2][3] = 0.0f;
        m[3][3] = 1.0f;
        for (int i = 0; i < 3; ++i)
            for (int j = 0; j < 3; ++j)
                m[i][j] = now[0][i] * then[0][j] + now[1][i] * then[1][j] + now[2][i] * then[2][j];
        const float* bindAt = &mount.baseAt.x;
        for (int j = 0; j < 3; ++j)
            m[3][j] = bindAt[j] - (at->x * m[0][j] + at->y * m[1][j] + at->z * m[2][j]);
    }

    std::optional<Candidate> Sample(const Emitter& emitter, Scene& scene, const Fields& f, Float3 eye,
                                    float distanceLimit, float scale)
    {
        const auto view = emitter.actor.Open();
        if (!f.InLevel(view, scene.level.address) || (emitter.echelon && ue::ReadBool(view, scene.deadLight) != false))
            return {};
        const auto type = Read<uint8_t>(view, f.type);
        const auto effect = Read<uint8_t>(view, f.effect);
        const auto position = Read<Float3>(view, f.location);
        const auto shadows = ue::ReadBool(view, f.shadows);
        const auto lightSet = Read<uint8_t>(view, f.lightSet);

        // Engine.Light.ELightSet: 0=All, 1=Characters, 2=NonCharacters, 3=Particles, 4=Selective.
        // Skip Particles (3, e.g. 20000-unit dust lights). Keep Selective (4) as world lights since SCCT uses
        // LS_Selective for many primary room bulbs and swinging lamps (e.g. ELight70/42/90/93/95 in 01_lighthouse).
        if (!lightSet || *lightSet == 3 || *lightSet > 4)
            return {};
        constexpr uint32_t receiverMasks[]{ AllReceivers, CharacterReceiver, WorldReceiver, 0u, WorldReceiver };
        // Accept all active Unreal LightTypes (>= 1: Steady, Pulse, Blink, Flicker, Strobe, etc.)
        if (!type || *type == 0 || !effect || *effect > ShadowSpot || !position)
            return {};

        Light light;
        light.actor = emitter.actor.address;
        light.position = *position;
        light.receiverMask = receiverMasks[*lightSet];
        // In path tracing, all world-affecting local lights cast real soft ray-traced shadows;
        // character-only rim/fill lights respect their authored bCastShadows flag.
        light.castShadows = (*lightSet == 1) ? shadows.value_or(false) : true;
        light.enableSpecular = ue::ReadBool(view, f.specular).value_or(true);

        const bool isSpot = (*effect == Spotlight || *effect == PerPixelSpot || *effect == ShadowSpot);
        if (isSpot)
            light.kind = LightKind::Spot;

        const float squared = DistanceSquared(*position, eye);
        // The shaders' range is DiffuseRadius: omni lights fade out by it, spots run their falloff texture over it
        light.radius = LocalRadius(view, f.diffuse);
        if (light.radius <= 0.0f)
            light.radius = Read<uint8_t>(view, f.lightRadius).value_or(0) * 25.0f;
        // Skip oversized outdoor/special LS_Selective lights (>2000 units) so they never wash out adjacent interiors
        if (*lightSet == 4 && light.radius > 2000.0f)
            return {};
        light.specularRadius = light.enableSpecular ? light.radius : 0.0f;

        // Small emitters keep the shadows of lamp shades, bars and beams crisp
        light.sourceRadius = isSpot ? std::clamp(light.radius * 0.0035f, 1.5f, 4.0f) : std::clamp(light.radius * 0.007f, 2.0f, 6.0f);

        const float extent = std::max(light.radius, light.specularRadius);
        if (!std::isfinite(squared) || extent <= 0.0f || std::sqrt(squared) - extent > distanceLimit)
            return {};
        if (light.kind != LightKind::Point && !Orient(light, view, f))
            return {};
        FollowBase(light, emitter, view, scene, f);
        const float modulation = *type == 2 ? Flicker(view, f, *effect) : 1.0f;
        if (!SetEmission(light, view, f, scale, modulation, *effect))
            return {};
        return Candidate{ squared, light };
    }

    std::vector<Light> Nearest(Scene& scene, const Fields& f, Float3 eye, float distanceLimit, float scale)
    {
        static std::vector<Candidate> candidates;
        candidates.clear();
        for (const auto& emitter : scene.emitters)
        {
            auto candidate = Sample(emitter, scene, f, eye, distanceLimit, scale);
            if (candidate)
                candidates.push_back(*candidate);
        }
        const size_t count = std::min(MaxLights, candidates.size());
        std::partial_sort(candidates.begin(), candidates.begin() + count, candidates.end(),
            [](const Candidate& a, const Candidate& b) { return a.distanceSquared < b.distanceSquared; });
        std::vector<Light> lights;
        lights.reserve(count);
        for (size_t i = 0; i < count; ++i)
            lights.push_back(candidates[i].light);

        // PathTracingLightLog: the nearest lights to the camera, every few seconds
        static ULONGLONG nextLog = 0;
        if (lightLog && GetTickCount64() >= nextLog)
        {
            nextLog = GetTickCount64() + 5000;
            std::string line;
            for (size_t i = 0; i < std::min<size_t>(count, 16); ++i)
            {
                const auto& c = candidates[i].light;
                const auto view = ue::Reference(c.actor).Open();
                const char* name = scct::NameAnsi(ue::Reference(c.actor).name);
                const auto byte = [&](Property p) { return int(Read<uint8_t>(view, p).value_or(255)); };
                line += std::format(" [{} d{:.0f} set{} fx{} type{} hsb {}/{}/{} r{:.0f} rgb {:.2f} {:.2f} {:.2f} spec {:.2f} {:.2f} {:.2f} at {:.0f} {:.0f} {:.0f} mask{} shadows{}]",
                    name ? name : "?", std::sqrt(candidates[i].distanceSquared), byte(f.lightSet), byte(f.effect), byte(f.type),
                    byte(f.color.hue), byte(f.color.saturation), byte(f.color.brightness), c.radius, c.color.x, c.color.y,
                    c.color.z, c.specularColor.x, c.specularColor.y, c.specularColor.z, c.position.x, c.position.y, c.position.z,
                    c.receiverMask, c.castShadows ? 1 : 0);
            }
            spdlog::info("PathTracing: nearest lights:{}", line);
        }
        return lights;
    }

    // Each static mesh actor of the level by where it stands, to its zone
    std::shared_ptr<const MeshZones> MapMeshZones(const Scene& scene, const Fields& f)
    {
        auto zones = std::make_shared<MeshZones>();
        const auto* meshActor = FindClass("Engine.StaticMeshActor");
        if (!meshActor || !scene.level.address)
            return zones;
        const Property staticMesh = FindProperty(meshActor, "StaticMesh", "ObjectProperty");
        std::vector<std::string> standInNames;
        // Loose meshes (pt_loose_assets.cpp): each place's mesh by name, its replacement loaded from the start
        const bool looseMeshes = Loose::MeshesOn();
        std::unordered_set<std::string> meshNames;
        ue::ForEachObjectOfClass(meshActor, [&](ue::ObjectRef ref) {
            const auto view = ref.Open();
            const auto position = Read<Float3>(view, f.location);
            if (!position || !f.InLevel(view, scene.level.address))
                return;
            // A stand-in: its mesh is named ...MOCKUP...
            if (const void* mesh = Read<const void*>(view, staticMesh).value_or(nullptr))
            {
                if (looseMeshes)
                {
                    std::string path = Loose::ObjectPath(mesh);
                    const auto [it, added] = zones->meshNames.try_emplace(MeshZones::Key(*position), path);
                    if (!added && it->second != path)
                        it->second.clear();
                    if (!path.empty())
                        meshNames.insert(std::move(path));
                }
                const char* name = scct::NameAnsi(ue::Reference(mesh).name);
                if (name && scct::IsReadable(name, 1))
                {
                    std::string upper(name);
                    for (auto& c : upper)
                        c = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
                    if (upper.find("MOCKUP") != std::string::npos && zones->standIns.insert(MeshZones::Key(*position)).second)
                        standInNames.emplace_back(name);
                }
            }
            const auto zone = Read<const void*>(view, f.regionZone).value_or(nullptr);
            if (!ue::IsA(zone, f.zone))
                return;
            const auto [it, added] = zones->at.try_emplace(MeshZones::Key(*position), zone);
            if (!added && it->second != zone)
                it->second = nullptr;
        });
        if (looseMeshes)
            Loose::PrefetchMeshes(std::vector<std::string>(meshNames.begin(), meshNames.end()));
        size_t known = 0;
        for (const auto& [key, zone] : zones->at)
            known += zone != nullptr;
        spdlog::info("PathTracing: zones of {} static mesh places ({} shared by several zones)", known, zones->at.size() - known);
        if (!standInNames.empty())
        {
            std::string list;
            for (const auto& n : standInNames)
                list += (list.empty() ? "" : ", ") + n;
            spdlog::info("PathTracing: {} stand-in meshes, traced only while the game draws them: {}", standInNames.size(), list);
        }
        return zones;
    }

    ue::ObjectRef CurrentLevel(const Fields& f)
    {
        if (!scct::IsReadable(&scct::GEngine, sizeof(void*)))
            return {};
        auto engine = scct::GEngine;
        if (!ue::IsA(engine, f.game))
            return {};
        auto level = Read<const void*>(ue::Reference(engine).Open(), f.current).value_or(nullptr);
        return ue::IsA(level, f.level) ? ue::Reference(level) : ue::ObjectRef{};
    }
}

FEATURE(PostInit, PathTracingLightReflection)
{
    if (PathTracing_Setting() && scct::IsReadable(&scct::GIsEditor, sizeof(int)) && !scct::GIsEditor)
        ue::Validate();
}

namespace
{
    Scene scene;
    std::optional<Fields> fields;

    // An actor's pose: rows its axes, then its Location
    std::optional<Float4x4> PoseOf(ue::View view, const Fields& f)
    {
        const auto at = Read<Float3>(view, f.location);
        const auto rot = Read<Rotator>(view, f.rotation);
        if (!at || !rot)
            return std::nullopt;
        const Axes a = AxesOf(*rot);
        Float4x4 pose{};
        const Float3 rows[4]{ a.x, a.y, a.z, *at };
        for (int i = 0; i < 4; ++i)
        {
            pose.m[i][0] = rows[i].x;
            pose.m[i][1] = rows[i].y;
            pose.m[i][2] = rows[i].z;
            pose.m[i][3] = i == 3 ? 1.0f : 0.0f;
        }
        return pose;
    }

    // EPhysics values that move an actor by itself: Rotating 4 (fans, the lighthouse's lamp), MovingBrush 5 (lifts, doors),
    // Trailer 6, Linear 8, Havok 10 (swinging, knocked, thrown). A ragdoll (11) is skinned: traced as the game draws it.
    bool MovingPhysics(uint8_t physics)
    {
        return physics == 4 || physics == 5 || physics == 6 || physics == 8 || physics == 10;
    }

    // ActorOf matches a mesh to an actor standing within a unit of its origin: each pose is kept in every cell that unit
    // reaches, so one cell holds all a mesh's candidates
    constexpr float PoseCellSize = 32.0f;

    uint64_t PoseCell(int64_t x, int64_t y, int64_t z)
    {
        return (static_cast<uint64_t>(x) & 0x1FFFFF) << 42 | (static_cast<uint64_t>(y) & 0x1FFFFF) << 21 |
            (static_cast<uint64_t>(z) & 0x1FFFFF);
    }

    uint64_t PoseCellOf(Float3 at)
    {
        return PoseCell(static_cast<int64_t>(std::floor(at.x / PoseCellSize)), static_cast<int64_t>(std::floor(at.y / PoseCellSize)),
            static_cast<int64_t>(std::floor(at.z / PoseCellSize)));
    }

    // The level's moving actors and the actors that hang on them (Base, and on those), at its start and once MoverRescan
    // later (what its scripts spawn as it begins). A scan reads every actor: 24 ms at the lighthouse.
    constexpr auto MoverRescan = std::chrono::seconds(15);

    void ScanMovers(const Fields& f, Clock::time_point now)
    {
        if (now < scene.nextMoverScan || !scene.level.address || scene.moverScans >= 2)
            return;
        scene.nextMoverScan = now + MoverRescan;
        ++scene.moverScans;
        static const Property physics = FindProperty(f.actor, "Physics", "ByteProperty");
        if (physics.offset < 0 || f.base.offset < 0)
            return;
        const auto start = Clock::now();
        std::unordered_set<const void*> moving;
        std::vector<std::pair<const void*, const void*>> hanging;   // an actor and what it hangs on
        ue::ForEachObjectOfClass(f.actor, [&](ue::ObjectRef ref) {
            const auto view = ref.Open();
            if (!f.InLevel(view, scene.level.address))
                return;
            if (MovingPhysics(Read<uint8_t>(view, physics).value_or(0)))
                moving.insert(ref.address);
            else if (const void* base = Read<const void*>(view, f.base).value_or(nullptr))
                hanging.emplace_back(ref.address, base);
        });
        const size_t own = moving.size();
        for (bool grew = true; grew; )
        {
            grew = false;
            for (auto& [actor, base] : hanging)
                if (actor && moving.contains(base))
                {
                    moving.insert(actor);
                    actor = nullptr;
                    grew = true;
                }
        }
        const bool changed = moving.size() != scene.movers.size();
        scene.movers.assign(moving.begin(), moving.end());
        if (changed)
            spdlog::info("PathTracing: {} moving actors in the level ({} moving by themselves, {} hanging on them), found in {:.1f} ms: "
                "the meshes they place move with them out of view", moving.size(), own, moving.size() - own,
                std::chrono::duration<float, std::milli>(Clock::now() - start).count());
    }

    // Where the game has the actors that place remembered meshes, for the frame; and those and the movers by place, for
    // ActorOf
    void ReportPlacers()
    {
        std::vector<ActorPose> poses;
        scene.moverPoses.clear();
        scene.moverCells.clear();
        if (fields)
        {
            for (auto it = scene.placers.begin(); it != scene.placers.end(); )
            {
                const auto view = ue::Reference(it->first).Open();
                const auto pose = fields->InLevel(view, scene.level.address) ? PoseOf(view, *fields) : std::nullopt;
                if (!pose)
                {
                    it = scene.placers.erase(it);
                    continue;
                }
                it->second = *pose;
                poses.push_back({ it->first, *pose });
                scene.moverPoses.emplace_back(it->first, *pose);
                ++it;
            }
            for (const void* actor : scene.movers)
            {
                if (scene.placers.contains(actor))
                    continue;
                const auto view = ue::Reference(actor).Open();
                if (const auto pose = fields->InLevel(view, scene.level.address) ? PoseOf(view, *fields) : std::nullopt)
                    scene.moverPoses.emplace_back(actor, *pose);
            }
            for (uint32_t i = 0; i < scene.moverPoses.size(); ++i)
            {
                const auto& m = scene.moverPoses[i].second.m;
                int64_t lo[3], hi[3];
                for (int a = 0; a < 3; ++a)
                {
                    lo[a] = static_cast<int64_t>(std::floor((m[3][a] - 1.0f) / PoseCellSize));
                    hi[a] = static_cast<int64_t>(std::floor((m[3][a] + 1.0f) / PoseCellSize));
                }
                for (int64_t x = lo[0]; x <= hi[0]; ++x)
                    for (int64_t y = lo[1]; y <= hi[1]; ++y)
                        for (int64_t z = lo[2]; z <= hi[2]; ++z)
                            scene.moverCells.emplace(PoseCell(x, y, z), i);
            }
        }
        Capture::SetActorPoses(std::move(poses));
    }
}

std::vector<pt::Lights::SkyZone> pt::Lights::SkyZones()
{
    std::vector<SkyZone> zones;
    static const ue::UClass* skyClass = FindClass("Engine.SkyZoneInfo");
    if (!fields || !skyClass || !scene.level.address)
        return zones;
    const Fields& f = *fields;
    ue::ForEachObjectOfClass(skyClass, [&](ue::ObjectRef ref) {
        const auto view = ref.Open();
        const auto position = Read<Float3>(view, f.location);
        if (!position || !f.InLevel(view, scene.level.address))
            return;
        // The zone it stands in, whose ZoneInfo it is
        const void* zone = Read<const void*>(view, f.regionZone).value_or(nullptr);
        zones.push_back({ ue::IsA(zone, f.zone) ? zone : ref.address, *position });
    });
    return zones;
}

const void* pt::Lights::ActorOf(const Float4x4& m, bool search, Float4x4& pose)
{
    if (!fields || !scene.level.address)
        return nullptr;
    const Fields& f = *fields;
    const Float3 at{ m.m[3][0], m.m[3][1], m.m[3][2] };
    // Geometry in world space (the level's own, effects) is placed by no actor; many actors stand at the origin
    if (Dot(at, at) < 1.0f)
        return nullptr;
    Float3 axes[3];
    for (int i = 0; i < 3; ++i)
    {
        const Float3 row{ m.m[i][0], m.m[i][1], m.m[i][2] };
        const float length = std::sqrt(Dot(row, row));
        if (!std::isfinite(length) || length < 1e-6f)
            return nullptr;
        axes[i] = { row.x / length, row.y / length, row.z / length };
    }
    const auto same = [&](const Float4x4& actorPose)
    {
        const auto& p = actorPose.m;
        if (DistanceSquared(at, { p[3][0], p[3][1], p[3][2] }) > 1.0f)
            return false;
        for (int i = 0; i < 3; ++i)
            if (Dot(axes[i], { p[i][0], p[i][1], p[i][2] }) < 0.999f)
                return false;
        return true;
    };
    // The actors already found and the level's moving actors, where they stood as the frame began (ReportPlacers)
    const auto [first, last] = scene.moverCells.equal_range(PoseCellOf(at));
    for (auto it = first; it != last; ++it)
    {
        const auto& [actor, actorPose] = scene.moverPoses[it->second];
        if (!same(actorPose))
            continue;
        pose = actorPose;
        if (scene.placers.try_emplace(actor, actorPose).second && scene.moverPlacersLogged++ < 24)
        {
            const char* name = scct::NameAnsi(ue::Reference(actor).name);
            spdlog::info("PathTracing: {} moves and places a mesh at {:.0f} {:.0f} {:.0f}: it moves with it while the game does not draw it",
                name && scct::IsReadable(name, 1) ? name : "an actor", at.x, at.y, at.z);
        }
        return actor;
    }
    const auto places = [&](const void* actor) -> bool
    {
        const auto view = ue::Reference(actor).Open();
        if (!f.InLevel(view, scene.level.address))
            return false;
        const auto actorPose = PoseOf(view, f);
        if (!actorPose || !same(*actorPose))
            return false;
        pose = *actorPose;
        return true;
    };
    if (!search)
        return nullptr;
    // ... or where they stand now: one attached to another (a guard's lamp) is moved while the frame draws, and missed
    // there it was searched for among all actors twice a frame (the penthouse's guards took the capture to 24 ms). Only
    // for a glowing mesh: asked of every draw, reading the actors took the capture to 8 ms.
    for (auto& [actor, actorPose] : scene.placers)
        if (places(actor))
        {
            actorPose = pose;
            return actor;
        }
    // Each place is looked for once a while, and only a few searches a frame
    const auto now = Clock::now();
    const uint64_t key = MeshZones::Key(at);
    if (auto it = scene.searchedAt.find(key); it != scene.searchedAt.end() && now < it->second)
        return nullptr;
    if (scene.searchesThisFrame >= 2)
        return nullptr;
    ++scene.searchesThisFrame;
    const void* found = nullptr;
    ue::ForEachObjectOfClass(f.actor, [&](ue::ObjectRef ref) {
        if (!found && places(ref.address))
            found = ref.address;
    });
    if (!found)
    {
        scene.searchedAt[key] = now + std::chrono::seconds(2);
        return nullptr;
    }
    scene.placers[found] = pose;
    const char* name = scct::NameAnsi(ue::Reference(found).name);
    spdlog::info("PathTracing: {} places a glowing mesh at {:.0f} {:.0f} {:.0f}: it moves with it while the game does not draw it",
        name && scct::IsReadable(name, 1) ? name : "an actor", at.x, at.y, at.z);
    return found;
}

namespace
{
    // Emissive lighting: glowing surfaces light the scene in place of the game's placed lights and ambient, only with the
    // traced light level (the game's own light level goes by its placed lights). Off by default (disabled 2026-12-11): 1
    // turns it on
    Config::Value bPtEmissiveLighting("Graphics", "PathTracingEmissiveLighting", 0);
    // Particles (fire, smoke, dust, spray) as lights of it: off by default (a smoke or dust system lights a whole yard flat)
    Config::Value bPtEmissiveParticles("Graphics", "PathTracingEmissiveParticles", 0);
    // Glows with no surface of their own (bRenderBase off: light beams, halo cards) as lights of it: off by default, they
    // paint light that is already there
    Config::Value bPtEmissiveGlowCards("Graphics", "PathTracingEmissiveGlowCards", 0);
}

bool pt::Lights::EmissiveParticles()
{
    return EmissiveLighting() && bPtEmissiveParticles != 0;
}

bool pt::Lights::EmissiveGlowCards()
{
    return EmissiveLighting() && bPtEmissiveGlowCards != 0;
}

bool pt::Lights::EmissiveLighting()
{
    // The traced light level's hooks are in from the start (PreInit) or never
    const bool on = bPtEmissiveLighting != 0 && PathTracing_LightLevelRunning();
    static const bool logged = [on] {
        spdlog::info("PathTracing: emissive lighting {} (Graphics.PathTracingEmissiveLighting {}, traced light level {})",
            on ? "on: glowing surfaces light the scene, the game's placed lights and ambient are left out" : "off",
            static_cast<int>(bPtEmissiveLighting), PathTracing_LightLevelRunning() ? "on" : "off");
        return true;
    }();
    return on;
}

void pt::Lights::Collect(const Camera& camera)
{
    static Clock::time_point nextBind;
    scene.searchesThisFrame = 0;
    auto now = Clock::now();
    if (!fields && now >= nextBind)
    {
        nextBind = now + RefreshInterval;
        if (ue::Validate() && !fields.emplace().Ready())
            fields.reset();
    }
    const float scale = lightScale, distanceLimit = lightDistance;
    if (!fields || !camera.valid || !std::isfinite(DistanceSquared(camera.position, {})) ||
        !std::isfinite(scale) || scale <= 0 || !std::isfinite(distanceLimit) || distanceLimit < 0)
    {
        Capture::SetLights({}, {});
        Capture::SetActorPoses({});
        return;
    }
    auto active = CurrentLevel(*fields);
    const bool newLevel = active != scene.level || Capture::Current().levelChanged;
    if (newLevel || now >= scene.nextScan)
        scene.Scan(*fields, active, now);
    ScanMovers(*fields, now);
    if (newLevel || !scene.meshZones)
        scene.meshZones = MapMeshZones(scene, *fields);
    auto lights = Nearest(scene, *fields, camera.position, distanceLimit, scale);
    auto env = CollectEnvironment(scene, *fields, camera.position, scale);
    env.meshZones = scene.meshZones;
    if (!scene.loggedSummary && !lights.empty())
    {
        scene.loggedSummary = true;
        size_t spots = 0, shadowCasters = 0;
        for (const auto& l : lights)
        {
            spots += (l.kind == LightKind::Spot);
            shadowCasters += l.castShadows;
        }
        spdlog::info("PathTracing: collected {} lights ({} spot, {} shadow-casting) from {} emitters; interior={}, ambient=({:.3f},{:.3f},{:.3f}), sky=({:.3f},{:.3f},{:.3f})",
            lights.size(), spots, shadowCasters, scene.emitters.size(), env.interiorZone ? "yes" : "no",
            env.ambient.x, env.ambient.y, env.ambient.z, env.skyHorizon.x, env.skyHorizon.y, env.skyHorizon.z);
    }
    {
        static Float4 loggedFog{ -1, -1, -1, -1 };
        const Float4 fog{ env.fogStart, env.fogEnd, env.fogDensity, env.fogColor.x + env.fogColor.y + env.fogColor.z };
        if (fog.x != loggedFog.x || fog.y != loggedFog.y || fog.z != loggedFog.z || fog.w != loggedFog.w)
        {
            loggedFog = fog;
            spdlog::info("PathTracing: zone fog from {:.0f} to {:.0f}, density {:.3f}, colour ({:.4f},{:.4f},{:.4f})",
                env.fogStart, env.fogEnd, env.fogDensity, env.fogColor.x, env.fogColor.y, env.fogColor.z);
        }
    }
    Capture::SetLights(std::move(lights), env.ambient, env);
    ReportPlacers();
}
