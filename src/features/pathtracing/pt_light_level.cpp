#include "stdafx.h"
#include "common.hpp"
#include "config.hpp"
#include "feature.hpp"
#include "pathtracing.hpp"
#include "scct_globals.hpp"
#include "ue_reflect.hpp"
#include "pt_light_level.hpp"

#include <cmath>

// The player's light level from the traced lighting. The game measures how lit the player is in the pawn's luminosity
// update (round robin over the pawn's sample points, each through GetPointLuminosity, averaged into LuminosityFactor at
// pawn+0x264, 0..255) and hands it out through GetLuminosity; the AI's sight and the light meter go through those.
// With PathTracingLightLevel, for the player's pawn only, both give the traced value instead: the average luminance of
// the tracer's diffuse lighting (direct and indirect, without the surfaces' colour) over Sam's pixels, or over the floor
// and walls around him where that is brighter (the camera sees his back), sRGB encoded and scaled to the game's range
// (PathTracingLightLevelScale). The pixels are picked by their world position: inside the pawn's collision cylinder, or
// in a ring around it from the floor to his height. When Sam is not on screen (out of view, hidden, first person) or path tracing is off, the
// game's own value comes back after a second.

static Config::Value bPtLightLevel("Graphics", "PathTracingLightLevel", 0);
// The traced value is Scale * 255 * sRGB(lighting - DarkToe); 0.65 matches the game's at the lighthouse's lamps
static Config::Float fPtLightLevelScale("Graphics", "PathTracingLightLevelScale", 0.65f);
// Logs the game's value next to the traced one once a second (to fit the scale)
static Config::Value bPtLightLevelLog("Graphics", "PathTracingLightLevelLog", 0);

namespace
{
    constexpr ptrdiff_t Engine_Client     = 0x44;
    constexpr ptrdiff_t Client_Viewports  = 0x2C;
    constexpr ptrdiff_t Viewport_Actor    = 0x30;
    constexpr ptrdiff_t Actor_Location    = 0xE8;
    constexpr ptrdiff_t Pawn_Luminosity   = 0x264;   // LuminosityFactor
    constexpr ULONGLONG FreshMs           = 1000;
    constexpr float     SmoothSeconds     = 0.3f;
    constexpr uint32_t  MinPixels         = 48;
    constexpr float     FloorRing         = 3.0f;    // what is around Sam (floor, walls), to this many collision radii
    constexpr float     DarkToe           = 0.004f;  // what the game calls dark (0) at the lighthouse's start

    template <typename T>
    T Field(const void* object, ptrdiff_t offset)
    {
        return *reinterpret_cast<const T*>(static_cast<const uint8_t*>(object) + offset);
    }

    bool installed = false;
    SafetyHookInline updateHook{};
    SafetyHookInline getHook{};

    // The player's pawn as the main view ended (Tick)
    uint8_t* playerPawn = nullptr;
    float    pawnAt[3]{};
    float    pawnRadius = 0, pawnHeight = 0;
    bool     pawnValid = false;

    // The traced value
    float     traced = 0;          // 0..255
    float     smoothedLum = 0;
    bool      haveTraced = false;
    ULONGLONG tracedAt = 0;
    ULONGLONG lastMeasure = 0;

    // Logging
    ULONGLONG nextLog = 0;
    float     lastGame = -1;
    float     lastLum = 0;
    uint32_t  lastPixels = 0;
    uint32_t  lastBoxW = 0, lastBoxH = 0;
    uint32_t  lastFloorPixels = 0;
    float     lastFloorLum = 0;
    double    lastMs = 0;

    uint8_t* LocalController()
    {
        auto engine = static_cast<uint8_t*>(scct::GEngine);
        auto client = engine ? Field<uint8_t*>(engine, Engine_Client) : nullptr;
        auto viewports = client ? Field<uint8_t**>(client, Client_Viewports) : nullptr;
        auto viewport = viewports ? viewports[0] : nullptr;
        return viewport ? Field<uint8_t*>(viewport, Viewport_Actor) : nullptr;
    }

    bool Fresh()
    {
        return haveTraced && bPtLightLevel && PathTracing_Enabled() && GetTickCount64() - tracedAt < FreshMs;
    }

    float HalfToFloat(uint16_t h)
    {
        const uint32_t sign = uint32_t(h & 0x8000) << 16;
        uint32_t exponent = (h >> 10) & 0x1F;
        uint32_t mantissa = h & 0x3FF;
        uint32_t bits;
        if (exponent == 0x1F)
            return 0.0f;   // inf / NaN: leave the pixel out
        if (exponent == 0)
        {
            if (mantissa == 0)
                bits = sign;
            else
            {
                exponent = 1;
                while (!(mantissa & 0x400)) { mantissa <<= 1; --exponent; }
                mantissa &= 0x3FF;
                bits = sign | ((exponent + 112) << 23) | (mantissa << 13);
            }
        }
        else
            bits = sign | ((exponent + 112) << 23) | (mantissa << 13);
        float f;
        std::memcpy(&f, &bits, sizeof(f));
        return f;
    }

    // The sRGB curve, continued past 1 (pt_shared.hlsli GameLightToLinear)
    float GameLightToLinear(float g)
    {
        g = std::max(g, 0.0f);
        return g <= 0.04045f ? g / 12.92f : std::pow((g + 0.055f) / 1.055f, 2.4f);
    }

    // gameUnits: the direct light, which the tracer keeps in the game's units (pt_direct.hlsl)
    float Luminance(const uint8_t* rgba16f, bool gameUnits = false)
    {
        uint16_t c[3];
        std::memcpy(c, rgba16f, sizeof(c));
        float v[3];
        for (int i = 0; i < 3; ++i)
            v[i] = gameUnits ? GameLightToLinear(HalfToFloat(c[i])) : HalfToFloat(c[i]);
        return 0.2126f * v[0] + 0.7152f * v[1] + 0.0722f * v[2];
    }

    float LinearToGame(float c)
    {
        c = std::max(c, 0.0f);
        return c <= 0.0031308f ? 12.92f * c : 1.055f * std::pow(c, 1.0f / 2.4f) - 0.055f;
    }

    void LogNow()
    {
        if (!bPtLightLevelLog)
            return;
        const ULONGLONG now = GetTickCount64();
        if (now < nextLog)
            return;
        nextLog = now + 1000;
        spdlog::info("LightLevel: game {:.1f}, traced {:.1f}{} (lighting {:.4f} over {} pixels, floor {:.4f} over {}, box {}x{}, {:.2f} ms)", lastGame, traced,
            Fresh() ? "" : " stale", lastLum, lastPixels, lastFloorLum, lastFloorPixels, lastBoxW, lastBoxH, lastMs);
    }

    // The pawn's luminosity update (thiscall): the game's value, then the traced one for the player
    void __fastcall Update_Hook(uint8_t* pawn, void*)
    {
        updateHook.thiscall<void>(pawn);
        if (!pawn || pawn != playerPawn)
            return;
        lastGame = Field<float>(pawn, Pawn_Luminosity);
        if (Fresh())
            *reinterpret_cast<float*>(pawn + Pawn_Luminosity) = traced;
        LogNow();
    }

    // GetLuminosity(full) (thiscall, x87 return): 0 the cached factor, else measured anew at the bones
    float __fastcall Get_Hook(uint8_t* pawn, void*, int full)
    {
        const float game = getHook.thiscall<float>(pawn, full);
        if (pawn && pawn == playerPawn && Fresh())
            return traced;
        return game;
    }
}

bool pt::LightLevel::Enabled()
{
    // Off takes effect at once (the game's value is back a second later); on needs the hooks of the game's start
    return installed && bPtLightLevel && PathTracing_Enabled();
}

void pt::LightLevel::Tick()
{
    if (!installed)
        return;
    pawnValid = false;
    auto controller = LocalController();
    if (!controller || !scct::IsReadable(controller, 0x400))
    {
        playerPawn = nullptr;
        return;
    }
    static const ue::Property pawnField = ue::FindProperty(ue::FindClass("Engine.Controller"), "Pawn", "ObjectProperty");
    static const ue::Property radiusField = ue::FindProperty(ue::FindClass("Engine.Actor"), "CollisionRadius", "FloatProperty");
    static const ue::Property heightField = ue::FindProperty(ue::FindClass("Engine.Actor"), "CollisionHeight", "FloatProperty");
    auto pawn = pawnField.offset >= 0 ? Field<uint8_t*>(controller, pawnField.offset) : nullptr;
    playerPawn = pawn;
    if (!pawn || radiusField.offset < 0 || heightField.offset < 0)
        return;
    std::memcpy(pawnAt, pawn + Actor_Location, sizeof(pawnAt));
    pawnRadius = Field<float>(pawn, radiusField.offset);
    pawnHeight = Field<float>(pawn, heightField.offset);
    pawnValid = std::isfinite(pawnAt[0]) && std::isfinite(pawnAt[1]) && std::isfinite(pawnAt[2]) &&
        pawnRadius > 1.0f && pawnRadius < 500.0f && pawnHeight > 1.0f && pawnHeight < 500.0f;
}

bool pt::LightLevel::PlanProbe(const Camera& camera, uint64_t frameIndex, uint32_t renderW, uint32_t renderH, Probe& probe)
{
    if (!Enabled() || !pawnValid || !camera.valid || renderW == 0 || renderH == 0 || frameIndex % ProbeEvery != 0)
        return false;
    const auto& v = camera.worldToView.m;
    const auto& pr = camera.viewToClip.m;
    // A world point to render pixels; false when it is not in front of the camera
    const auto project = [&](const float p[3], float& sx, float& sy, float& vz) {
        const float vx = p[0] * v[0][0] + p[1] * v[1][0] + p[2] * v[2][0] + v[3][0];
        const float vy = p[0] * v[0][1] + p[1] * v[1][1] + p[2] * v[2][1] + v[3][1];
        vz = p[0] * v[0][2] + p[1] * v[1][2] + p[2] * v[2][2] + v[3][2];
        if (vz < 5.0f)
            return false;
        const float cx = vx * pr[0][0] + vy * pr[1][0] + vz * pr[2][0] + pr[3][0];
        const float cy = vx * pr[0][1] + vy * pr[1][1] + vz * pr[2][1] + pr[3][1];
        const float cw = vx * pr[0][3] + vy * pr[1][3] + vz * pr[2][3] + pr[3][3];
        if (cw <= 1e-4f)
            return false;
        sx = (cx / cw * 0.5f + 0.5f) * float(renderW);
        sy = (0.5f - cy / cw * 0.5f) * float(renderH);
        return true;
    };
    float centreX, centreY, centreZ;
    if (!project(pawnAt, centreX, centreY, centreZ))
        return false;   // the camera is in or behind the pawn (first person)
    float minX = centreX, minY = centreY, maxX = centreX, maxY = centreY;
    // The corners of the collision cylinder's box (all in front of the camera), then of the floor ring's: a corner of
    // the ring behind the camera means the floor reaches the bottom of the screen
    for (int corner = 0; corner < 12; ++corner)
    {
        const bool ring = corner >= 8;
        const float r = ring ? pawnRadius * FloorRing : pawnRadius;
        const float p[3] = { pawnAt[0] + ((corner & 1) ? r : -r), pawnAt[1] + ((corner & 2) ? r : -r),
            pawnAt[2] + ((!ring && (corner & 4)) ? pawnHeight : -pawnHeight) };
        float sx, sy, vz;
        if (!project(p, sx, sy, vz))
        {
            if (!ring)
                return false;
            maxY = float(renderH);
            continue;
        }
        minX = std::min(minX, sx); maxX = std::max(maxX, sx);
        minY = std::min(minY, sy); maxY = std::max(maxY, sy);
    }
    minX = std::max(minX, 0.0f); minY = std::max(minY, 0.0f);
    maxX = std::min(maxX, float(renderW)); maxY = std::min(maxY, float(renderH));
    if (maxX - minX < 2.0f || maxY - minY < 2.0f)
        return false;
    uint32_t x0 = uint32_t(minX), y0 = uint32_t(minY);
    uint32_t w = std::min(uint32_t(std::ceil(maxX)), renderW) - x0;
    uint32_t h = std::min(uint32_t(std::ceil(maxY)), renderH) - y0;
    // Too big: the part around the pawn's middle
    const auto crop = [](uint32_t& start, uint32_t& size, uint32_t maxSize, float centre) {
        if (size <= maxSize)
            return;
        const float want = centre - float(maxSize) * 0.5f;
        start = uint32_t(std::clamp(want, float(start), float(start + size - maxSize)));
        size = maxSize;
    };
    crop(x0, w, MaxProbeWidth, centreX);
    crop(y0, h, MaxProbeHeight, centreY);
    probe.x = x0;
    probe.y = y0;
    probe.width = w;
    probe.height = h;
    const float reach = pawnRadius * FloorRing * 1.45f + 8.0f;
    probe.nearZ = std::max(centreZ - reach, 1.0f);
    probe.farZ = centreZ + reach;
    probe.renderW = renderW;
    probe.renderH = renderH;
    if (!InverseAffine(camera.worldToView, probe.viewToWorld))
        return false;
    probe.viewToClip = camera.viewToClip;
    probe.centre = { pawnAt[0], pawnAt[1], pawnAt[2] };
    probe.radius = pawnRadius;
    probe.halfHeight = pawnHeight;
    return true;
}

void pt::LightLevel::Measured(const Probe& probe, const uint8_t* readback)
{
    // Only the pixels inside the pawn's collision cylinder (a little wider, for the arms): Sam, not the floor and the
    // walls around him. The pixel's view position from its depth: clip x = vx P00 + vz P20 + P30, w = vz P23 + P33.
    const auto& p = probe.viewToClip.m;
    const auto& m = probe.viewToWorld.m;
    if (std::abs(p[0][0]) < 1e-6f || std::abs(p[1][1]) < 1e-6f)
        return;
    const float radius2 = probe.radius * probe.radius * 1.3f;
    const float bottom = probe.centre.z - probe.halfHeight;
    const float top = probe.centre.z + probe.halfHeight * 1.1f;
    const float ringIn2 = radius2;
    const float ringOut2 = probe.radius * probe.radius * FloorRing * FloorRing;
    double sum = 0, floorSum = 0;
    uint32_t pixels = 0, floorPixels = 0;
    LARGE_INTEGER t0, t1, freq;
    QueryPerformanceCounter(&t0);
    // At most about 40000 pixels a probe
    const uint32_t step = std::max(1u, uint32_t(std::sqrt(double(probe.width) * probe.height / 40000.0) + 0.999));
    for (uint32_t y = 0; y < probe.height; y += step)
    {
        const auto* depthRow = reinterpret_cast<const float*>(readback + DepthOffset + uint64_t(y) * DepthPitch);
        const uint8_t* directRow = readback + DirectOffset + uint64_t(y) * LightPitch;
        const uint8_t* indirectRow = readback + IndirectOffset + uint64_t(y) * LightPitch;
        const float ndcY = 1.0f - (float(probe.y + y) + 0.5f) / float(probe.renderH) * 2.0f;
        for (uint32_t x = 0; x < probe.width; x += step)
        {
            const float z = depthRow[x];
            if (!(z >= probe.nearZ && z <= probe.farZ))
                continue;
            const float ndcX = (float(probe.x + x) + 0.5f) / float(probe.renderW) * 2.0f - 1.0f;
            const float w = z * p[2][3] + p[3][3];
            const float vx = (ndcX * w - z * p[2][0] - p[3][0]) / p[0][0];
            const float vy = (ndcY * w - z * p[2][1] - p[3][1]) / p[1][1];
            const float wx = vx * m[0][0] + vy * m[1][0] + z * m[2][0] + m[3][0];
            const float wy = vx * m[0][1] + vy * m[1][1] + z * m[2][1] + m[3][1];
            const float wz = vx * m[0][2] + vy * m[1][2] + z * m[2][2] + m[3][2];
            const float dx = wx - probe.centre.x, dy = wy - probe.centre.y;
            const float d2 = dx * dx + dy * dy;
            const bool onSam = d2 <= radius2 && wz >= bottom && wz <= top;
            const bool onFloor = d2 > ringIn2 && d2 <= ringOut2 && wz >= bottom - 24.0f && wz <= top;
            if (!onSam && !onFloor)
                continue;
            const float lum = Luminance(directRow + x * 8, true) + Luminance(indirectRow + x * 8);
            if (!std::isfinite(lum) || lum < 0.0f)
                continue;
            // One firefly must not light Sam up
            if (onSam) { sum += std::min(lum, 64.0f); ++pixels; }
            else { floorSum += std::min(lum, 64.0f); ++floorPixels; }
        }
    }
    QueryPerformanceCounter(&t1);
    QueryPerformanceFrequency(&freq);
    lastMs = double(t1.QuadPart - t0.QuadPart) * 1000.0 / double(freq.QuadPart);
    lastPixels = pixels;
    lastFloorPixels = floorPixels;
    lastFloorLum = floorPixels ? float(floorSum / floorPixels) : 0.0f;
    lastBoxW = probe.width;
    lastBoxH = probe.height;
    if (pixels < MinPixels)
        return;
    lastLum = float(sum / pixels);
    // The camera mostly sees Sam's back: a lamp in front of him lights the floor and the walls around him, which face all
    // ways, more than what the camera sees of him. The brighter of the two.
    const float lum = floorPixels >= MinPixels ? std::max(lastLum, lastFloorLum) : lastLum;
    const ULONGLONG now = GetTickCount64();
    const float dt = haveTraced ? std::clamp(float(now - lastMeasure) / 1000.0f, 0.0f, 1.0f) : 1.0f;
    const float blend = haveTraced ? 1.0f - std::exp(-dt / SmoothSeconds) : 1.0f;
    smoothedLum += (lum - smoothedLum) * blend;
    lastMeasure = now;
    traced = std::clamp(float(fPtLightLevelScale) * 255.0f * LinearToGame(std::max(smoothedLum - DarkToe, 0.0f)),
        0.0f, 255.0f);
    haveTraced = true;
    tracedAt = now;
}

FEATURE(PreInit, PathTracingLightLevel)
{
    if (!bPtLightLevel || !PathTracing_Setting())
        return;
    // The pawn's luminosity update and GetLuminosity (both virtual, each in three vtables; hooked in their bodies)
    auto update = hook::pattern("83 EC 10 53 56 8B F1 8B 86 18 15 00 00 8B 0D ? ? ? ? 57 99 52 50 A1");
    auto get = hook::pattern("8B 44 24 04 83 EC 0C 85 C0 56 8B F1 75 0D D9 86 64 02 00 00");
    if (update.size() != 1 || get.size() != 1)
    {
        spdlog::error("LightLevel: pattern not found ({}, {}), not installed", update.size(), get.size());
        return;
    }
    updateHook = safetyhook::create_inline(update.get_first(0), reinterpret_cast<void*>(Update_Hook));
    getHook = safetyhook::create_inline(get.get_first(0), reinterpret_cast<void*>(Get_Hook));
    if (!updateHook || !getHook)
    {
        spdlog::error("LightLevel: hooks FAILED");
        updateHook = {};
        getHook = {};
        return;
    }
    installed = true;
    spdlog::info("LightLevel: the player's light level comes from the traced lighting (scale {:.3f})",
        float(fPtLightLevelScale));
}

bool PathTracing_LightLevel()
{
    return bPtLightLevel != 0;
}

bool PathTracing_LightLevelRunning()
{
    return installed;
}

bool PathTracing_SetLightLevel(bool on)
{
    auto requested = bPtLightLevel;
    requested.value = on ? 1.0f : 0.0f;
    if (!Config::Write(requested))
        return false;
    bPtLightLevel.value = requested.value;
    spdlog::info("PathTracing: traced light level {}, from the next start of the game", on ? "on" : "off");
    return true;
}
