#include "stdafx.h"
#include "pt_scene.hpp"

#include <cmath>
#include <unordered_set>

// Frame assembly for the path tracer. The capture hooks fill the current frame; the backend reads it when the
// composite hook runs. Everything here runs on the render thread.

namespace
{
    pt::Frame g_frame;
    std::unordered_set<IDirect3DResource9*> frameResources;
    // What draws kept for the next frame use (Carry): held until that frame has added them again
    std::unordered_set<IDirect3DResource9*> carriedResources;
    uint64_t  g_nextIndex = 0;
    bool      g_levelChanged = true;
    // Every spot light texture seen so far in this level, with its last projection: the game only sets it while a draw
    // on screen is in the light, the tracer needs it whenever the light reaches anything
    std::vector<pt::SpotCookie> g_cookieMemory;

    bool SamePlace(const pt::Float3& a, const pt::Float3& b)
    {
        const float x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
        return x * x + y * y + z * z < 1.0f;
    }

    void Remember(const pt::SpotCookie& cookie)
    {
        cookie.texture->AddRef();
        for (auto& known : g_cookieMemory)
            if (SamePlace(known.position, cookie.position))
            {
                known.texture->Release();
                known = cookie;
                return;
            }
        g_cookieMemory.push_back(cookie);
    }

    void Forget()
    {
        for (auto& known : g_cookieMemory)
            known.texture->Release();
        g_cookieMemory.clear();
    }

    void Retain(IDirect3DResource9* resource)
    {
        if (resource && frameResources.insert(resource).second)
            resource->AddRef();
    }
}

bool pt::InverseAffine(const Float4x4& m, Float4x4& out)
{
    const float a = m.m[0][0], b = m.m[0][1], c = m.m[0][2];
    const float d = m.m[1][0], e = m.m[1][1], f = m.m[1][2];
    const float g = m.m[2][0], h = m.m[2][1], i = m.m[2][2];
    const float det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g);
    if (std::abs(det) < 1e-12f)
        return false;
    const float k = 1.0f / det;
    out = {};
    out.m[0][0] = (e * i - f * h) * k; out.m[0][1] = (c * h - b * i) * k; out.m[0][2] = (b * f - c * e) * k;
    out.m[1][0] = (f * g - d * i) * k; out.m[1][1] = (a * i - c * g) * k; out.m[1][2] = (c * d - a * f) * k;
    out.m[2][0] = (d * h - e * g) * k; out.m[2][1] = (b * g - a * h) * k; out.m[2][2] = (a * e - b * d) * k;
    const Float3 t{ m.m[3][0], m.m[3][1], m.m[3][2] };
    out.m[3][0] = -(t.x * out.m[0][0] + t.y * out.m[1][0] + t.z * out.m[2][0]);
    out.m[3][1] = -(t.x * out.m[0][1] + t.y * out.m[1][1] + t.z * out.m[2][1]);
    out.m[3][2] = -(t.x * out.m[0][2] + t.y * out.m[1][2] + t.z * out.m[2][2]);
    out.m[3][3] = 1.0f;
    return true;
}

pt::Float4 pt::Pullback(const Float4x4& m, const Float4& row)
{
    float r[4];
    for (int i = 0; i < 4; ++i)
        r[i] = m.m[i][0] * row.x + m.m[i][1] * row.y + m.m[i][2] * row.z + m.m[i][3] * row.w;
    return { r[0], r[1], r[2], r[3] };
}

void pt::Capture::BeginFrame()
{
    g_frame.index = g_nextIndex++;
    g_frame.camera = {};
    EndFrame();
    g_frame.levelChanged = g_levelChanged;
    if (g_levelChanged)
    {
        g_frame.survey = 0;
        Forget();
        Backend::OnLevelChanged();
    }
    g_levelChanged = false;
    for (const auto& known : g_cookieMemory)
    {
        Retain(known.texture);
        g_frame.cookies.push_back(known);
    }
}

void pt::Capture::EndFrame()
{
    g_frame.draws.clear();
    g_frame.cookies.clear();
    for (auto* resource : frameResources)
        resource->Release();
    frameResources.clear();
}

void pt::Capture::SetCamera(const Camera& camera)
{
    g_frame.camera = camera;
}

void pt::Capture::AddDraw(const DrawPacket& draw)
{
    for (const auto& stream : draw.streams)
        Retain(stream.buffer);
    Retain(draw.indexBuffer);
    Retain(draw.albedo);
    Retain(draw.normalMap);
    Retain(draw.specularMap);
    Retain(draw.emissiveMap);
    Retain(draw.heightMap);
    Retain(draw.glowTexture);
    g_frame.draws.push_back(draw);
}

void pt::Capture::Carry(const DrawPacket& draw)
{
    auto hold = [](IDirect3DResource9* resource) {
        if (resource && carriedResources.insert(resource).second)
            resource->AddRef();
    };
    for (const auto& stream : draw.streams)
        hold(stream.buffer);
    hold(draw.indexBuffer);
    hold(draw.albedo);
    hold(draw.normalMap);
    hold(draw.specularMap);
    hold(draw.emissiveMap);
    hold(draw.heightMap);
    hold(draw.glowTexture);
}

void pt::Capture::ReleaseCarried()
{
    for (auto* resource : carriedResources)
        resource->Release();
    carriedResources.clear();
}

void pt::Capture::ReplaceDraw(size_t index, const DrawPacket& draw)
{
    if (index >= g_frame.draws.size())
        return;
    for (const auto& stream : draw.streams)
        Retain(stream.buffer);
    Retain(draw.indexBuffer);
    Retain(draw.albedo);
    Retain(draw.normalMap);
    Retain(draw.specularMap);
    Retain(draw.emissiveMap);
    Retain(draw.heightMap);
    Retain(draw.glowTexture);
    g_frame.draws[index] = draw;
}

void pt::Capture::SetLights(std::vector<Light>&& lights, Float3 ambient, const Environment& env)
{
    g_frame.lights = std::move(lights);
    g_frame.ambient = ambient;
    g_frame.env = env;
}

void pt::Capture::SetActorPoses(std::vector<ActorPose>&& poses)
{
    g_frame.actorPoses = std::move(poses);
}

void pt::Capture::AddCookie(const SpotCookie& cookie)
{
    Retain(cookie.texture);
    Remember(cookie);
    for (auto& known : g_frame.cookies)
        if (SamePlace(known.position, cookie.position))
        {
            known = cookie;   // this frame's projection replaces the remembered one
            return;
        }
    g_frame.cookies.push_back(cookie);
}

void pt::Capture::SetSurvey(uint32_t survey)
{
    g_frame.survey = survey;
}

void pt::Capture::LevelChanged()
{
    g_levelChanged = true;
}

const pt::Frame& pt::Capture::Current()
{
    return g_frame;
}
