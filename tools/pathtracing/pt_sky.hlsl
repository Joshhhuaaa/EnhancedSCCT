// The physical sky (pt_sky.hlsli), three passes with the fog's root signature:
// StatsCS (before the primary rays): the game's own sky measured, from its sky zone with its dome, into pickOut SKY_STATS:
//   its light by height above the horizon and below it, where its moon glows (the brightest part of it, if one stands
//   out), how much of it the dome's blended layers (its clouds) cover. Smoothed over frames: the game's clouds drift.
// GameMapCS (first): the game's sky, its dome and all but a painted moon glow (the physical moon has its own), at 32 x 16
//   directions, 4 rays each (SKY_GAME): what lights the physical sky, so it keeps the level's bright and dark sides.
// MapCS: the physical sky at 128 x 64 directions (SKY_MAP), what rays that leave the world see (SkyRay).
// ViewCS (after the fog): the camera's view of it in full at half the render size, the sky zone's other layers over it, for
//   the composite (S_SkyView, the game's gamma space, a = 1 where it stands: where the camera sees the sky, glass in front
//   or not).

#include "pt_shared.hlsli"

#define SKY_RS PT_RS_BASE ", DescriptorTable(UAV(u0, space=5, numDescriptors=4, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE))"

RWTexture2D<float4> skyView : register(u3, space5);

#define STATS_THREADS     128
#define STATS_PER_THREAD  16
#define STATS_SAMPLES     (STATS_THREADS * STATS_PER_THREAD)
#define STATS_GROUND      2      // a thread's samples below the horizon
// The moon's light: the radiance of a white surface facing it against the mean radiance of the game's sky. Under a clear
// full moon a sky is about 1/12..1/16 as bright as that; the game paints its skies brighter than real ones
#define SKY_MOON_K        7.0
#define SKY_KEEP          0.92   // of the last frame's measure
#define SKY_MOON_FRAMES   90u    // frames the moon's direction is measured over, then kept
#define SKY_MOON_UNSEEN   0.35   // the moon's light where the game's sky shows none
// The physical sky stands down where the game's sky measures darker than this (linear): its shaders are not ones
// SkyLayers reads (Hokkaido's dome, lit by what pt_capture.cpp CaptureSkyDraw does not take), so there is nothing to
// make the sky from, and the game's own stays
#define SKY_USABLE        1e-5

#define SKY_LIMIT_K       4.0    // the game map's cells are held to this many times its log-average (GameSkySample)

groupshared float4 sums[STATS_THREADS][7];
groupshared float  peaks[STATS_THREADS];
groupshared float  glowPeaks[STATS_THREADS];
groupshared float2 logs[STATS_THREADS];

float3 StatsDirection(uint j)
{
    const float z = 1.0 - (float(j) + 0.5) / float(STATS_SAMPLES);   // uniform over the upper half's solid angle
    const float phi = float(j) * 2.39996323;
    const float r = sqrt(saturate(1.0 - z * z));
    return float3(r * cos(phi), r * sin(phi), z);
}

uint SkyBandOf(float z)
{
    return z < 0.139 ? 0u : z < 0.423 ? 1u : z < 0.766 ? 2u : 3u;   // 8, 25, 50 degrees
}

[RootSignature(SKY_RS)]
[numthreads(STATS_THREADS, 1, 1)]
void StatsCS(uint3 gtid : SV_GroupThreadID)
{
    const uint tid = gtid.x;
    // The game sky's usual brightness, which a few very bright cells (a moon's glow painted on an HDR card, 200 times the
    // rest) do not move: the log-average of its map's upper half, by solid angle. The map is this frame's (GameMapCS)
    float2 logSum = 0.0;
    for (uint m = tid; m < SKY_GAME_W * SKY_GAME_H / 2u; m += STATS_THREADS)
    {
        const uint row = m / SKY_GAME_W;
        const float w = cos((0.5 - (float(row) + 0.5) / float(SKY_GAME_H)) * PI);
        logSum += float2(w * log(max(Luminance(asfloat(pickOut.Load3(SKY_GAME + m * 16u))), 1e-6)), w);
    }
    logs[tid] = logSum;
    GroupMemoryBarrierWithGroupSync();
    for (uint ls = STATS_THREADS / 2; ls > 0; ls >>= 1)
    {
        if (tid < ls)
            logs[tid] += logs[tid + ls];
        GroupMemoryBarrierWithGroupSync();
    }
    const float limit = SKY_LIMIT_K * exp(logs[0].x / max(logs[0].y, 1e-6));

    float4 mean = 0.0, band[4] = { (float4)0, (float4)0, (float4)0, (float4)0 }, ground = 0.0, physical = 0.0;
    float lum[STATS_PER_THREAD];
    float glow[STATS_PER_THREAD];   // the game's sky above its map, which leaves out a painted moon glow
    float peak = 0.0, glowPeak = 0.0;
    for (uint k = 0; k < STATS_PER_THREAD; ++k)
    {
        const float3 dir = StatsDirection(tid + k * STATS_THREADS);
        float share, cover;
        float domeFog;
        const float3 c = GameToLinear(SkyLayersFull(dir, false, 0u, false, share, cover, domeFog));
        mean += float4(c, cover);
        const uint b = SkyBandOf(dir.z);
        [unroll]
        for (uint i = 0; i < 4; ++i)
            band[i] += b == i ? float4(c, 1.0) : 0.0;
        lum[k] = Luminance(c);
        peak = max(peak, lum[k]);
        // The physical sky as the last frame's map has it, against the game's that lights it (its map, without a painted
        // moon glow, its brightest parts held as GameSkySample does)
        const float gameLum = Luminance(max(LatLongSample(SKY_GAME, SKY_GAME_W, SKY_GAME_H, dir), 0.0));
        glow[k] = max(lum[k] - 2.0 * gameLum, 0.0);
        glowPeak = max(glowPeak, glow[k]);
        const float over = max(gameLum - limit, 0.0);
        physical += float4(Luminance(SkyMapSample(dir)), min(gameLum, limit) + over / (1.0 + over / limit), 0.0, 0.0);
    }
    for (uint g = 0; g < STATS_GROUND; ++g)
    {
        const float z = -(float(tid * STATS_GROUND + g) + 0.5) / float(STATS_THREADS * STATS_GROUND);
        const float phi = float(tid * STATS_GROUND + g) * 2.39996323;
        const float r = sqrt(saturate(1.0 - z * z));
        float share, cover;
        float domeFog;
        ground += float4(GameToLinear(SkyLayersFull(float3(r * cos(phi), r * sin(phi), z), false, 0u, false, share, cover, domeFog)), 1.0);
    }
    sums[tid][0] = mean;
    [unroll]
    for (uint i = 0; i < 4; ++i)
        sums[tid][1 + i] = band[i];
    sums[tid][5] = ground;
    sums[tid][6] = physical;
    peaks[tid] = peak;
    glowPeaks[tid] = glowPeak;
    GroupMemoryBarrierWithGroupSync();
    for (uint stride = STATS_THREADS / 2; stride > 0; stride >>= 1)
    {
        if (tid < stride)
        {
            [unroll]
            for (uint q = 0; q < 7; ++q)
                sums[tid][q] += sums[tid + stride][q];
            peaks[tid] = max(peaks[tid], peaks[tid + stride]);
            glowPeaks[tid] = max(glowPeaks[tid], glowPeaks[tid + stride]);
        }
        GroupMemoryBarrierWithGroupSync();
    }
    const float4 total = sums[0][0];
    float4 totalBand[4];
    [unroll]
    for (uint i = 0; i < 4; ++i)
        totalBand[i] = sums[0][1 + i];
    const float4 totalGround = sums[0][5];
    const float physicalMean = sums[0][6].x / float(STATS_SAMPLES);
    const float heldMean = max(sums[0][6].y / float(STATS_SAMPLES), 1e-6);
    const float totalPeak = peaks[0];
    const float totalGlowPeak = glowPeaks[0];
    GroupMemoryBarrierWithGroupSync();

    // Where the moon glows: the centre of the sky's brightest part; and of the glow the game painted for it, if it did
    float4 glowSum = 0.0, paintedSum = 0.0;
    for (uint k2 = 0; k2 < STATS_PER_THREAD; ++k2)
    {
        const float3 dir = StatsDirection(tid + k2 * STATS_THREADS);
        const float w = lum[k2] - 0.6 * totalPeak;
        if (w > 0.0)
            glowSum += float4(dir * w, w);
        const float wp = glow[k2] - 0.6 * totalGlowPeak;
        if (wp > 0.0)
            paintedSum += float4(dir * wp, wp);
    }
    sums[tid][0] = glowSum;
    sums[tid][1] = paintedSum;
    GroupMemoryBarrierWithGroupSync();
    for (uint stride2 = STATS_THREADS / 2; stride2 > 0; stride2 >>= 1)
    {
        if (tid < stride2)
        {
            sums[tid][0] += sums[tid + stride2][0];
            sums[tid][1] += sums[tid + stride2][1];
        }
        GroupMemoryBarrierWithGroupSync();
    }
    if (tid != 0)
        return;

    const float3 meanColour = total.rgb / float(STATS_SAMPLES);
    const float meanLum = max(Luminance(meanColour), 1e-6);
    // The game's cloud layers cover most of its sky with some cloud; the physical clouds leave gaps between theirs
    const float coverage = clamp(0.3 + 0.45 * total.w / float(STATS_SAMPLES), 0.3, 0.75);
    const float3 c = sums[0][0].xyz;
    const float3 glowDir = normalize(c + float3(0.0, 0.0, 1e-6));
    const float3 cp = sums[0][1].xyz;
    const float3 paintedDir = normalize(cp + float3(0.0, 0.0, 1e-6));
    // A moon glow the game painted on its own card (pt_capture.cpp SkyGlow: low over the sea, in Cargo Ship), else the
    // brightest part of its sky if it stands out and is high enough not to be a town's glow, else a moon high in the sky
    const bool card = (skyMode & 2u) != 0u && totalGlowPeak > 2.2 * meanLum && length(cp) > 0.0 && paintedDir.z > 0.03;
    const bool painted = totalPeak > 2.2 * meanLum && length(c) > 0.0 && glowDir.z > 0.26;
    const bool shownNow = card || painted;
    const float3 seenDir = card ? paintedDir : glowDir;

    // With the last frame's, while it is recent
    const uint stamp = pickOut.Load(SKY_STATS + 128u);
    const bool recent = asfloat(pickOut.Load4(SKY_STATS)).w > 0.5 && frameIndex - stamp <= 3u;
    const float keep = recent ? SKY_KEEP : 0.0;
    const SkyState last = LoadSky();
    // The moon: over the first frames (the game's clouds drift, its lightning flashes) how often the game's sky shows
    // it and the mean of where, then kept
    const uint settled = recent ? pickOut.Load(SKY_STATS + 132u) : 0u;
    float moonShown = shownNow ? 1.0 : 0.0;
    float3 moonDir = shownNow ? seenDir : normalize(float3(-0.52, 0.40, 0.66));
    if (recent && settled >= SKY_MOON_FRAMES)
    {
        moonShown = last.moonShown;
        moonDir = last.moonDir;
    }
    else if (recent && settled > 0u)
    {
        const float seenFrames = last.moonShown * float(settled);
        moonShown = (seenFrames + moonShown) / float(settled + 1u);
        moonDir = !shownNow ? last.moonDir : seenFrames > 0.5 ? normalize(last.moonDir * seenFrames + seenDir) : seenDir;
    }
    pickOut.Store(SKY_STATS + 132u, min(settled + 1u, SKY_MOON_FRAMES));
    // As bright as the sky is on the whole without its painted glow. A moon the game shows is its cool white; where it
    // shows none (a town's overcast night, Seoul) a faint one, of the sky's own hue, shapes the light without changing it
    const float shown = saturate(moonShown * 2.0);
    const float3 hue = lerp(meanColour / meanLum, float3(0.80, 0.90, 1.08), lerp(0.15, 0.6, shown));
    const float3 moonLight = SKY_MOON_K * lerp(SKY_MOON_UNSEEN, 1.0, shown) * heldMean * hue / max(Luminance(hue), 1e-6);

    float4 bands[4];
    [unroll]
    for (uint i2 = 0; i2 < 4; ++i2)
        bands[i2] = float4(totalBand[i2].w > 0.0 ? totalBand[i2].rgb / totalBand[i2].w : meanColour, 0.0);
    const float3 groundColour = totalGround.rgb / max(totalGround.w, 1.0);

    // w: 1 where the measure can be used, 0.75 where the game's sky reads black to it (SKY_USABLE): it stands down
    const float3 keptMean = lerp(meanColour, last.mean, keep);
    pickOut.Store4(SKY_STATS, asuint(float4(keptMean, Luminance(keptMean) > SKY_USABLE ? 1.0 : 0.75)));
    [unroll]
    for (uint i3 = 0; i3 < 4; ++i3)
        pickOut.Store4(SKY_STATS + 16u + 16u * i3, asuint(float4(lerp(bands[i3].rgb, last.band[i3], keep), 0.0)));
    // The physical sky as bright as the game's on the whole, its painted glow held: the map was made with the last frame's
    // scale
    const float lastScale = recent && last.scale > 0.0 ? last.scale : 1.0;
    const float scale = physicalMean > 1e-7 ? clamp(heldMean / (physicalMean / lastScale), 0.2, 10.0) : lastScale;
    pickOut.Store4(SKY_STATS + 80u, asuint(float4(moonDir, lerp(coverage, last.coverage, keep))));
    pickOut.Store4(SKY_STATS + 96u, asuint(float4(lerp(moonLight, last.moonLight, keep), totalPeak / meanLum)));
    pickOut.Store4(SKY_STATS + 112u, asuint(float4(lerp(groundColour, last.ground, keep), recent ? lerp(scale, lastScale, SKY_KEEP) : scale)));
    pickOut.Store(SKY_STATS + 128u, frameIndex);
    pickOut.Store(SKY_STATS + 136u, asuint(recent ? lerp(limit, last.limit, keep) : limit));
    pickOut.Store(SKY_STATS + 140u, asuint(moonShown));
}

[RootSignature(SKY_RS)]
[numthreads(8, 8, 1)]
void GameMapCS(uint3 id : SV_DispatchThreadID)
{
    if (id.x >= SKY_GAME_W || id.y >= SKY_GAME_H)
        return;
    float3 sum = 0.0;
    for (uint k = 0; k < 4u; ++k)
    {
        const float2 cell = (float2(k & 1u, k >> 1) + 0.5) / 2.0;
        float share, cover;
        const float3 dir = SkyMapDirection((float2(id.xy) + cell) / float2(SKY_GAME_W, SKY_GAME_H));
        float domeFog;
        sum += GameToLinear(SkyLayersFull(dir, false, INST_FLAG_SKY_GLOW, false, share, cover, domeFog));
    }
    const uint at = SKY_GAME + (id.y * SKY_GAME_W + id.x) * 16u;
    const bool recent = asfloat(pickOut.Load4(SKY_STATS)).w > 0.5 && frameIndex - pickOut.Load(SKY_STATS + 128u) <= 3u;
    const float3 last = asfloat(pickOut.Load3(at));
    pickOut.Store4(at, asuint(float4(lerp(sum / 4.0, last, recent ? SKY_KEEP : 0.0), 1.0)));
}

[RootSignature(SKY_RS)]
[numthreads(8, 8, 1)]
void MapCS(uint3 id : SV_DispatchThreadID)
{
    if (id.x >= SKY_MAP_W || id.y >= SKY_MAP_H)
        return;
    const SkyState s = LoadSky();
    const float3 dir = SkyMapDirection((float2(id.xy) + 0.5) / float2(SKY_MAP_W, SKY_MAP_H));
    const float3 c = s.valid ? PhysicalSkyRadiance(s, dir, 10u, 3u, 0.5, 2.0 * PI / float(SKY_MAP_W)) : 0.0;
    pickOut.Store4(SKY_MAP + (id.y * SKY_MAP_W + id.x) * 16u, asuint(float4(c, 1.0)));
}

[RootSignature(SKY_RS)]
[numthreads(8, 8, 1)]
void ViewCS(uint3 id : SV_DispatchThreadID)
{
    // Half the render size: the sky is soft. A texel stands for the render pixels it covers, the sky where any shows it
    const uint2 half = (renderSize + 1u) / 2u;
    if (any(id.xy >= half))
        return;
    const uint2 texel = id.xy;
    bool open = false;
    [unroll]
    for (uint k = 0; k < 4u; ++k)
    {
        // The sky: nothing hit, or glass in front of it (pt_primary.hlsl: emissive.a = 3 + the share the glass lets through)
        const uint2 pixel = min(texel * 2u + uint2(k & 1u, k >> 1), renderSize - 1u);
        open = open || screen[S_LINEAR_DEPTH][pixel].x <= 0.0 || screen[S_EMISSIVE][pixel].a > 2.5;
    }
    const SkyState s = LoadSky();
    if (!open || !s.valid)
    {
        skyView[texel] = 0.0;
        return;
    }
    const float3 rayView = normalize(ViewRay(float2(texel) * 2.0 + 0.5));
    const float3 dir = normalize(mul(float4(rayView, 0.0), viewToWorld).xyz);
    float share, cover, domeFog;
    float3 colour = SkyLayersFull(dir, true, 0u, true, share, cover, domeFog);
    if (share > 0.0)
    {
        // A fixed dither of the clouds' points from texel to texel: no banding, nothing that flickers. The fog the game
        // laid over its dome over this sky in its place
        const float jitter = frac(52.9829189 * frac(dot(float2(texel), float2(0.06711056, 0.00583715))));
        colour += share * lerp(LinearToGame(PhysicalSkyRadiance(s, dir, 40u, 4u, jitter, 2.0 * pixelSpread)), skyFogColour.rgb, domeFog);
    }
    skyView[texel] = float4(colour, 1.0);
}
