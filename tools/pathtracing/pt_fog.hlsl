// Volumetric fog: a medium filling the level, lit by every light of the scene with shadows, in a grid of cells aligned
// with the camera (froxels: 8 x 8 render pixels across, slices spaced exponentially in depth from volumeRange.x to .y).
// InjectCS: each cell's extinction (a) and the light its medium scatters towards the camera (rgb, linear radiance per
//   unit length), at a jittered point of the cell, blended with what the cell held last frame where that point was.
//   The light: the level's fog colour standing for the light that reaches the fog from everywhere (volumeLight.rgb),
//   plus one of the cell's lights picked by what it gives there (the light grid, RIS) through a shadow ray, so light
//   falls through the fog in beams and shadows cut through it.
// IntegrateCS: front to back along each column: at each slice's far edge the light scattered towards the camera from
//   the camera up to there (rgb) and the share of what lies behind that reaches the camera (a).
// ScreenCS: each render pixel's fog at its own depth (S_FOG_SCREEN), which the reconstructor lays over the image before
//   upscaling (reconstruct_compose.hlsl ComposeCS); the composite fogs the sky with the last slice (composite.hlsl).
// The level's values (pt_volume_fog.cpp): volumeShape density, height falloff, base height, anisotropy; volumeLight the
// fog colour's light, the lights' scale.

#include "pt_shared.hlsli"

// Its three volumes, then the sky's view (pt_sky.hlsl, which shares this root signature)
#define FOG_RS PT_RS_BASE ", DescriptorTable(UAV(u0, space=5, numDescriptors=4, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE))"

RWTexture3D<float4> fogIntegrated : register(u0, space5);
// The injected cells, alternate frames writing one and reading the other
RWTexture3D<float4> fogCellsA     : register(u1, space5);
RWTexture3D<float4> fogCellsB     : register(u2, space5);

#define FOG_KEEP        0.9    // share of the reprojected history kept each frame
#define FOG_SAMPLE_MAX  4.0    // one cell's light from one light at most (linear): a light glimpsed through a grating is a firefly
#define FOG_TILE        8.0    // render pixels across a cell (pt_backend_render.cpp FogTile)

float PhaseHG(float cosTheta, float g)
{
    const float d = 1.0 + g * g - 2.0 * g * cosTheta;
    return (1.0 - g * g) / (4.0 * PI * d * sqrt(d));
}

// The game's falloff is made for surfaces: nearly flat over most of a light's radius, so the air around a lamp would glow
// evenly far out from it. Past volumeNoise.w units (0: the game's falloff alone) the fog's light falls off as the inverse
// square of the distance, so a lamp's glow gathers around it.
float FogFalloff(float dist)
{
    const float r0 = volumeNoise.w;
    return r0 > 0.0 ? min(1.0, r0 * r0 / max(dist * dist, 1e-4)) : 1.0;
}

// What a light gives a point of the fog, in the game's units: its diffuse term on a white surface facing it
// (pt_shared.hlsli GameLightWith with N.L = 1, an omni's distance along the line to it), falling off as light does
// (FogFalloff)
float3 FogLightTerm(LightRecord light, float3 pos, out float3 toLight)
{
    if (light.kind == 2u)
    {
        toLight = -light.direction;
        return light.color;
    }
    const float3 d = light.position - pos;
    const float dist = length(d);
    toLight = d / max(dist, 1e-4);
    const GameLightConstants k = GameLightDefaults(light);
    if (light.kind == 0u)
    {
        const float x = max(dist * 0.01, 0.5);
        return k.diffuse.rgb * saturate(1.0 / x - 0.25 / (x * x) + k.diffuse.w) * FogFalloff(dist);
    }
    const float falloff = SpotFalloff(dot(k.ramp, float4(pos, 1.0)));
    if (falloff <= 0.0)
        return 0.0;
    return k.diffuse.rgb * falloff * GameCookie(light, pos, toLight) * FogFalloff(dist);
}

// The view depth of a slice coordinate w (0 the near edge of slice 0, volumeSize.z the far edge of the last)
float SliceDepth(float w)
{
    return volumeRange.x * exp(volumeRange.z * w / float(volumeSize.z));
}

// Smooth noise in 0..1 with features about a unit across (value noise on the integer lattice)
float LatticeValue(float3 c)
{
    const int3 i = int3(c);
    return float(Hash(uint(i.x) * 73856093u ^ uint(i.y) * 19349663u ^ uint(i.z) * 83492791u) & 0xFFFFu) / 65535.0;
}

float ValueNoise(float3 p)
{
    const float3 c = floor(p);
    const float3 f = p - c;
    const float3 u = f * f * (3.0 - 2.0 * f);
    const float x00 = lerp(LatticeValue(c), LatticeValue(c + float3(1, 0, 0)), u.x);
    const float x10 = lerp(LatticeValue(c + float3(0, 1, 0)), LatticeValue(c + float3(1, 1, 0)), u.x);
    const float x01 = lerp(LatticeValue(c + float3(0, 0, 1)), LatticeValue(c + float3(1, 0, 1)), u.x);
    const float x11 = lerp(LatticeValue(c + float3(0, 1, 1)), LatticeValue(c + float3(1, 1, 1)), u.x);
    return lerp(lerp(x00, x10, u.y), lerp(x01, x11, u.y), u.z);
}

// The medium's extinction at a world point: the level's density, varied by patches the wind carries along (volumeNoise),
// each layer of finer patches drifting a little faster and rising slowly, so the pattern changes shape as it moves
float Density(float3 p)
{
    float d = volumeShape.x;
    if (volumeShape.y > 0.0)
        d *= exp(-max(p.z - volumeShape.z, 0.0) * volumeShape.y);
    if (volumeNoise.x > 0.0)
    {
        const float3 wind = float3(0.83, 0.55, 0.0);
        const float drift = volumeNoise.z * skyTime;
        float sum = 0.0, weight = 0.0, amplitude = 1.0, scale = volumeNoise.y;
        [unroll]
        for (uint o = 0u; o < 3u; ++o)
        {
            const float3 moved = p - (wind * drift + float3(0.0, 0.0, 0.15 * drift)) * (1.0 + 0.35 * float(o));
            sum += amplitude * ValueNoise(moved * scale + float(o) * 17.31);
            weight += amplitude;
            amplitude *= 0.5;
            scale *= 2.03;
        }
        // About -1..1 (the layers' sum gathers near the middle), the mean density kept
        const float n = clamp((sum / weight - 0.5) * 3.0, -1.0, 1.0);
        d *= max(1.0 + volumeNoise.x * n, 0.0);
    }
    return d;
}

// A cell volume read between its cells (texel space, centres at integers)
float4 LoadTrilinear(RWTexture3D<float4> v, float3 t)
{
    const int3 size = int3(volumeSize.xyz);
    t = clamp(t, 0.0, float3(size - 1));
    const int3 a = int3(floor(t));
    const int3 b = min(a + 1, size - 1);
    const float3 f = t - float3(a);
    const float4 c00 = lerp(v[int3(a.x, a.y, a.z)], v[int3(b.x, a.y, a.z)], f.x);
    const float4 c10 = lerp(v[int3(a.x, b.y, a.z)], v[int3(b.x, b.y, a.z)], f.x);
    const float4 c01 = lerp(v[int3(a.x, a.y, b.z)], v[int3(b.x, a.y, b.z)], f.x);
    const float4 c11 = lerp(v[int3(a.x, b.y, b.z)], v[int3(b.x, b.y, b.z)], f.x);
    return lerp(lerp(c00, c10, f.y), lerp(c01, c11, f.y), f.z);
}

[RootSignature(FOG_RS)]
[numthreads(4, 4, 4)]
void InjectCS(uint3 id : SV_DispatchThreadID)
{
    if (any(id >= volumeSize.xyz))
        return;
    uint rng = Hash(id.x * 7919u + id.y * 104729u + id.z * 15485863u + frameIndex * 2654435761u);
    // A point of the cell, moved each frame: the frames' points fill it
    const float3 offset = float3(Random(rng), Random(rng), Random(rng));
    const float2 pixel = (float2(id.xy) + offset.xy) * FOG_TILE - 0.5;
    const float3 rayView = ViewRay(pixel);
    const float depth = SliceDepth(float(id.z) + offset.z);
    const float3 p = mul(float4(rayView * depth, 1.0), viewToWorld).xyz;
    const float3 dir = normalize(p - cameraPos);
    const float sigma = Density(p);

    float3 light = 0.0;
    if (sigma > 0.0)
    {
        // The light from everywhere: the fog's own colour, which the game blends distant surfaces towards
        light = volumeLight.rgb;
        // One of the cell's lights, picked by what it would give here unshadowed (RIS): every light of the cell weighed, as
        // the direct pass weighs them (a random subset of a full cell changed with the grid's edges)
        const uint2 cell = LightGridCell(p);
        float sumW = 0.0, chosenW = 0.0;
        uint chosen = 0u;
        float3 chosenL = 0.0;
        for (uint k = 0u; k < cell.y; ++k)
        {
            const uint index = lightGrid.Load((cell.x + k) * 4u);
            const LightRecord candidate = lights[index];
            // Lights the game gives only to characters (rim lights on Sam and the like) light no air
            if ((candidate.receiverMask & 1u) == 0u)
                continue;
            float3 toLight;
            const float3 term = FogLightTerm(candidate, p, toLight);
            float3 L = GameToLinear(term) * PhaseHG(dot(toLight, dir), volumeShape.w);
            // One light's light at a point of the fog at most volumeRange.w (linear, as it is scattered to the camera): the
            // game's lights fall off slowly near their centre, which would light a bright ball of fog around each lamp
            const float scattered = Luminance(L) * PI * volumeLight.w;
            if (volumeRange.w > 0.0 && scattered > volumeRange.w)
                L *= volumeRange.w / scattered;
            const float w = Luminance(L);
            if (w <= 0.0)
                continue;
            sumW += w;
            if (Random(rng) * sumW < w)
            {
                chosen = index;
                chosenW = w;
                chosenL = L;
            }
        }
        if (chosenW > 0.0)
        {
            const LightRecord picked = lights[chosen];
            bool lit = true;
            float3 trans = 1.0;   // through glass and water (GlassTransmit): a shaft through wired glass shows its wires
            if (picked.castShadows != 0u)
            {
                float3 sDir;
                float sDist;
                SoftShadowRay(picked, p, rng, sDir, sDist);
                lit = sDist <= 0.0 || VisibleFlat(p, sDir, sDist, 0.0);
                if (lit && sDist > 0.0)
                    trans = GlassTransmit(p, sDir, 0.0, sDist, 0.0);
            }
            if (lit && any(trans > 0.0))
            {
                const float share = sumW / chosenW;
                // A white surface's radiance is irradiance / pi: the light's irradiance is pi times its value
                const float3 L = PI * chosenL * share * volumeLight.w * trans;
                light += L * min(1.0, FOG_SAMPLE_MAX / max(Luminance(L), 1e-6));
            }
        }
    }
    float4 cellValue = float4(sigma * light, sigma);

    // With what the cell held last frame, where the same point was
    const bool even = (frameIndex & 1u) == 0u;
    if ((volumeSize.w & 1u) != 0u)
    {
        const float3 prevView = mul(float4(p, 1.0), prevWorldToView).xyz;
        const float4 prevClip = mul(float4(prevView, 1.0), prevViewToClip);
        if (prevView.z > volumeRange.x && prevClip.w > 1e-5)
        {
            const float2 uv = float2(prevClip.x / prevClip.w * 0.5 + 0.5, 0.5 - prevClip.y / prevClip.w * 0.5);
            const float w = log(prevView.z / volumeRange.x) / volumeRange.z * float(volumeSize.z);
            const float3 t = float3(uv * float2(renderSize) / FOG_TILE, w) - 0.5;
            if (all(t > -0.5) && all(t < float3(volumeSize.xyz) - 0.5))
            {
                const float4 h = even ? LoadTrilinear(fogCellsA, t) : LoadTrilinear(fogCellsB, t);
                if (all(isfinite(h)))
                    cellValue = lerp(cellValue, h, FOG_KEEP);
            }
        }
    }
    if (even)
        fogCellsB[id] = cellValue;
    else
        fogCellsA[id] = cellValue;
}

[RootSignature(FOG_RS)]
[numthreads(8, 8, 1)]
void IntegrateCS(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= volumeSize.xy))
        return;
    const bool even = (frameIndex & 1u) == 0u;
    // Length along the ray per unit of view depth, at the column's centre
    const float rayLength = length(ViewRay((float2(id.xy) + 0.5) * FOG_TILE - 0.5));
    float3 scattered = 0.0;
    float transmittance = 1.0;
    float nearDepth = 0.0;
    for (uint z = 0u; z < volumeSize.z; ++z)
    {
        const uint3 c = uint3(id.xy, z);
        const float4 cellValue = even ? fogCellsB[c] : fogCellsA[c];
        const float farDepth = SliceDepth(float(z + 1u));
        const float span = (farDepth - nearDepth) * rayLength;
        nearDepth = farDepth;
        const float sigma = max(cellValue.a, 0.0);
        const float through = exp(-sigma * span);
        // The light scattered along the slice, each part dimmed by the medium between it and the slice's near edge
        const float3 slice = sigma > 1e-9 ? max(cellValue.rgb, 0.0) * (1.0 - through) / sigma : max(cellValue.rgb, 0.0) * span;
        scattered += transmittance * slice;
        transmittance *= through;
        fogIntegrated[c] = float4(scattered, transmittance);
    }
}

// The fog between the camera and each render pixel's surface: rgb the light it scatters towards the camera (linear), a the
// share of the surface that comes through. At the pixel's own depth, before upscaling, so the upscaler smooths its edges
// with the surfaces'. The sky (no depth) is left to the composite.
[RootSignature(FOG_RS)]
[numthreads(8, 8, 1)]
void ScreenCS(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= renderSize))
        return;
    const float z = screen[S_LINEAR_DEPTH][id.xy].r;
    if (z <= 0.0)
    {
        screen[S_FOG_SCREEN][id.xy] = float4(0, 0, 0, 1);
        return;
    }
    // Slice coordinate: the far edge of slice k is at k + 1, where the volume holds its value
    const float w = log(max(z, volumeRange.x) / volumeRange.x) / volumeRange.z * float(volumeSize.z);
    const float2 t = clamp((float2(id.xy) + 0.5) / FOG_TILE - 0.5, 0.0, float2(volumeSize.xy - 1u));
    const int2 a = int2(floor(t));
    const int2 b = min(a + 1, int2(volumeSize.xy) - 1);
    const float2 f = t - float2(a);
    const float s = clamp(w - 1.0, -1.0, float(volumeSize.z - 1u));
    const int k0 = int(floor(s));
    const float fz = s - float(k0);
    float4 v[2];
    [unroll]
    for (int i = 0; i < 2; ++i)
    {
        const int k = k0 + i;
        if (k < 0)
        {
            v[i] = float4(0, 0, 0, 1);   // the camera: no fog in front yet
            continue;
        }
        const float4 top = lerp(fogIntegrated[int3(a.x, a.y, k)], fogIntegrated[int3(b.x, a.y, k)], f.x);
        const float4 bottom = lerp(fogIntegrated[int3(a.x, b.y, k)], fogIntegrated[int3(b.x, b.y, k)], f.x);
        v[i] = lerp(top, bottom, f.y);
    }
    const float4 fog = lerp(v[0], v[1], fz);
    screen[S_FOG_SCREEN][id.xy] = all(isfinite(fog)) ? float4(max(fog.rgb, 0.0), saturate(fog.a)) : float4(0, 0, 0, 1);
}
