// The physical sky (Graphics.PathTracingSky, skyMode 1): in place of the game's sky dome, a sky of its own light with the
// moon as a light that casts shadows, a slab of clouds that drifts, lit by the moon, and the sky's light on everything
// outdoors. It keeps each level's mood: pt_sky.hlsl StatsCS measures the game's own sky every frame (its light by
// height above the horizon, where its moon glows, how much of it its cloud layers cover) and this sky is made from that.
// What the sky zone holds besides its dome stays (mountains, the sea, buildings, painted backdrops): SkyRay lays it over
// this sky as the game lays it over its dome.
// Kept in pickOut past the picker's result: the measure (SKY_STATS) and a map of the sky for every ray that leaves the
// world (SKY_MAP, written by pt_sky.hlsl MapCS). The camera's own view of it is drawn in full by ViewCS.

#define SKY_STATS        64u     // bytes into pickOut
#define SKY_MAP          256u
#define SKY_MAP_W        128u
#define SKY_MAP_H        64u
// The game's own sky (pt_sky.hlsl GameMapCS), low resolution: where it is bright and what colour, which lights the
// physical sky so it keeps the level's mood (its moonlit side, its dark side)
#define SKY_GAME         (SKY_MAP + SKY_MAP_W * SKY_MAP_H * 16u)
#define SKY_GAME_W       32u
#define SKY_GAME_H       16u

// Unreal units above the camera: the clouds' slab, the size of their shapes, their density
#define SKY_CLOUD_BASE   60000.0
#define SKY_CLOUD_TOP    110000.0
#define SKY_CLOUD_SCALE  (1.0 / 40000.0)
#define SKY_CLOUD_SIGMA  (1.0 / 5000.0)   // extinction per unit at full density
#define SKY_CLOUD_FAR    1500000.0        // beyond this the clouds fade into the haze at the horizon
#define SKY_WIND         float2(420.0, 160.0)   // units a second
#define SKY_MOON_RADIUS  0.0125           // radians: larger than the real moon's 0.0045, as it is seen on a screen
#define SKY_MOON_CANDELA 2.5              // the moon's disc, linear: bright enough to bloom, no more
#define SKY_CLEAR        0.3              // the clear sky against the game's (mostly cloud) in its direction...
#define SKY_CLEAR_HAZE   0.65             // ...and in a sky with no moon under the most cover: its gaps are haze
#define SKY_CLOUD_LIT    1.0              // the clouds' light from the sky against the game's in their direction
#define SKY_CLOUD_MOON   1.5              // and what the moon adds where it reaches them, against that

struct SkyState
{
    bool   valid;
    float3 mean;          // the game's sky, linear: the mean over the upper half
    float3 band[4];       // its mean at 4, 16, 37 and 70 degrees above the horizon (StatsCS SkyBandOf)
    float3 ground;        // below the horizon
    float3 moonDir;
    float  coverage;      // 0..1: how much of the sky the clouds cover
    float3 moonLight;     // the radiance of a white surface facing the moon, under a clear sky (linear)
    float  scale;         // of the physical sky's light: as bright on the whole as the game's sky (StatsCS)
    float  limit;         // the brightest the game map's cells are taken as (StatsCS: a few times its log-average)
    float  moonShown;     // 1 where the game's sky shows its moon, 0 where it shows none (smoothed)
};

SkyState LoadSky()
{
    SkyState s;
    const float4 m = asfloat(pickOut.Load4(SKY_STATS));
    s.valid = m.w > 0.9;   // measured, and usable (pt_sky.hlsl StatsCS SKY_USABLE)
    s.mean = m.rgb;
    [unroll]
    for (uint k = 0; k < 4; ++k)
        s.band[k] = asfloat(pickOut.Load4(SKY_STATS + 16u + 16u * k)).rgb;
    const float4 md = asfloat(pickOut.Load4(SKY_STATS + 80u));
    s.moonDir = normalize(md.xyz + float3(0.0, 0.0, 1e-6));
    s.coverage = md.w;
    s.moonLight = asfloat(pickOut.Load4(SKY_STATS + 96u)).rgb;
    const float4 g = asfloat(pickOut.Load4(SKY_STATS + 112u));
    s.ground = g.rgb;
    s.scale = g.w;
    s.limit = asfloat(pickOut.Load(SKY_STATS + 136u));
    s.moonShown = asfloat(pickOut.Load(SKY_STATS + 140u));
    return s;
}

bool PhysicalSkyOn()
{
    return skyMode != 0u && skyValid != 0u && asfloat(pickOut.Load(SKY_STATS + 12u)) > 0.9;
}

// The game's sky by height above the horizon (sin of the elevation), between the bands
float3 SkyGradient(SkyState s, float z)
{
    const float e = asin(clamp(z, -1.0, 1.0)) * (180.0 / PI);
    if (e < 16.0)
        return lerp(s.band[0], s.band[1], saturate((e - 4.0) / 12.0));
    if (e < 37.0)
        return lerp(s.band[1], s.band[2], (e - 16.0) / 21.0);
    return lerp(s.band[2], s.band[3], saturate((e - 37.0) / 33.0));
}

// Value noise, smooth, 0..1
float SkyLattice(int3 p)
{
    return float(Hash(uint(p.x) * 73856093u ^ uint(p.y) * 19349663u ^ uint(p.z) * 83492791u) >> 8) * (1.0 / 16777216.0);
}

float SkyNoise(float3 p)
{
    const int3 i = int3(floor(p));
    float3 f = frac(p);
    f = f * f * (3.0 - 2.0 * f);
    const float a = lerp(SkyLattice(i), SkyLattice(i + int3(1, 0, 0)), f.x);
    const float b = lerp(SkyLattice(i + int3(0, 1, 0)), SkyLattice(i + int3(1, 1, 0)), f.x);
    const float c = lerp(SkyLattice(i + int3(0, 0, 1)), SkyLattice(i + int3(1, 0, 1)), f.x);
    const float d = lerp(SkyLattice(i + int3(0, 1, 1)), SkyLattice(i + int3(1, 1, 1)), f.x);
    return lerp(lerp(a, b, f.y), lerp(c, d, f.y), f.z);
}

// The clouds' density at a world point (0..1): a slab above the camera, its shapes drifting with the wind
float CloudDensity(float3 p, float coverage, uint octaves)
{
    const float h = (p.z - cameraPos.z - SKY_CLOUD_BASE) / (SKY_CLOUD_TOP - SKY_CLOUD_BASE);
    if (h <= 0.0 || h >= 1.0)
        return 0.0;
    float3 q = float3(p.xy + SKY_WIND * skyTime, p.z * 1.6) * SKY_CLOUD_SCALE;
    // Their shapes: a few octaves of noise; the view's march (octaves > 3) frays their edges with finer noise
    const uint shapeOctaves = min(octaves, 3u);
    float n = 0.0, amplitude = 0.55, total = 0.0;
    for (uint o = 0; o < shapeOctaves; ++o)
    {
        n += amplitude * SkyNoise(q);
        total += amplitude;
        q = q * 2.07 + float3(17.3, -9.1, 4.7);
        amplitude *= 0.48;
    }
    n /= total;
    // Rounded below, thinning towards the top
    const float profile = saturate(h * 5.0) * saturate((1.0 - h) * 2.0);
    const float threshold = lerp(0.68, 0.36, coverage);
    float d = saturate((n * lerp(0.75, 1.0, profile) - threshold) * 4.0);
    if (octaves > 3u && d > 0.0 && d < 1.0)
    {
        const float detail = 0.6 * SkyNoise(q * 1.9) + 0.4 * SkyNoise(q * 4.1 + 3.7);
        d = saturate(d - (1.0 - d) * detail * 0.85);
    }
    return d;
}

// Henyey-Greenstein, two lobes: the bright rim towards the moon, some light sent back
float CloudPhase(float cosTheta)
{
    const float g0 = 0.6, g1 = -0.25;
    const float d0 = 1.0 + g0 * g0 - 2.0 * g0 * cosTheta;
    const float d1 = 1.0 + g1 * g1 - 2.0 * g1 * cosTheta;
    return lerp((1.0 - g1 * g1) / (d1 * sqrt(d1)), (1.0 - g0 * g0) / (d0 * sqrt(d0)), 0.7) / (4.0 * PI);
}

// The share of the moon's light the clouds let through to a point of the world
float CloudShadow(SkyState s, float3 pos)
{
    if (s.moonDir.z <= 0.02)
        return 0.0;
    const float base = cameraPos.z + SKY_CLOUD_BASE - pos.z;
    const float span = (SKY_CLOUD_TOP - SKY_CLOUD_BASE) / s.moonDir.z;
    float depth = 0.0;
    [unroll]
    for (uint k = 0; k < 3; ++k)
    {
        const float t = base / s.moonDir.z + span * (float(k) + 0.5) / 3.0;
        depth += CloudDensity(pos + s.moonDir * t, s.coverage, 2u);
    }
    return exp(-depth * SKY_CLOUD_SIGMA * min(span, 200000.0) / 3.0);
}

float2 SkyMapUv(float3 dir)
{
    return float2(atan2(dir.y, dir.x) * (0.5 / PI) + 0.5, 0.5 - asin(clamp(dir.z, -1.0, 1.0)) / PI);
}

float3 SkyMapDirection(float2 uv)
{
    const float phi = (uv.x - 0.5) * 2.0 * PI;
    const float elevation = (0.5 - uv.y) * PI;
    return float3(cos(elevation) * cos(phi), cos(elevation) * sin(phi), sin(elevation));
}

// A lat-long map in pickOut (float4 texels from base), bilinear
float3 LatLongSample(uint base, uint w, uint h, float3 dir)
{
    const float2 at = SkyMapUv(dir) * float2(w, h) - 0.5;
    const float2 f = frac(at);
    const int2 i = int2(floor(at));
    const uint x0 = uint(i.x + int(w)) % w, x1 = (x0 + 1u) % w;
    const uint y0 = uint(clamp(i.y, 0, int(h) - 1)), y1 = uint(clamp(i.y + 1, 0, int(h) - 1));
    const float3 a = asfloat(pickOut.Load3(base + (y0 * w + x0) * 16u)), b = asfloat(pickOut.Load3(base + (y0 * w + x1) * 16u));
    const float3 c = asfloat(pickOut.Load3(base + (y1 * w + x0) * 16u)), d = asfloat(pickOut.Load3(base + (y1 * w + x1) * 16u));
    return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
}

// The sky map (MapCS): what a ray that leaves the world sees of the physical sky
float3 SkyMapSample(float3 dir)
{
    return LatLongSample(SKY_MAP, SKY_MAP_W, SKY_MAP_H, dir);
}

// The game's sky, low resolution (GameMapCS), linear. Its brightest cells are held to a few times the sky's usual
// brightness (StatsCS limit): some levels paint their moon's glow on an HDR card (Cargo Ship's SkyBoxMoonFade, 200 times
// the mean), which in so coarse a map would light a whole block of cloud; the physical moon draws its own glow
float3 GameSkySample(SkyState s, float3 dir)
{
    const float3 game = max(LatLongSample(SKY_GAME, SKY_GAME_W, SKY_GAME_H, dir), 0.0);
    const float limit = s.limit > 0.0 ? s.limit : 3.0 * max(Luminance(s.mean), 1e-5);
    const float lum = Luminance(game);
    if (lum <= limit)
        return game;
    const float over = lum - limit;
    return game * ((limit + over / (1.0 + over / limit)) / lum);
}

// The physical sky in a direction (linear radiance). steps: the clouds' march, 0 for none; jitter 0..1 moves its points
float3 PhysicalSkyUnscaled(SkyState s, float3 dir, uint steps, uint octaves, float jitter, float footprint)
{
    // The game's sky in this direction lights it: a clear sky is darker than its clouds were, the physical clouds as
    // bright; below the horizon the game's own
    const float3 game = GameSkySample(s, dir);
    if (dir.z < 0.0)
        return game;
    const float3 clear = game * lerp(SKY_CLEAR, SKY_CLEAR_HAZE, saturate((s.coverage - 0.3) / 0.45) * (1.0 - saturate(s.moonShown * 2.0)));

    float3 sky = clear;
    const float cosMoon = dot(dir, s.moonDir);
    // The moon's halo in the haze, its disc
    sky += s.moonLight * (0.0025 / max(1.0001 - cosMoon, 1e-4) * 0.01 + 0.04 * pow(saturate(cosMoon), 24.0));
    // Its edge smoothed over what a texel sees (footprint, radians)
    if (cosMoon > cos(SKY_MOON_RADIUS + footprint))
    {
        const float angle = acos(saturate(cosMoon));
        const float edge = saturate(angle / SKY_MOON_RADIUS);
        const float covered = saturate((SKY_MOON_RADIUS - angle) / max(footprint, 1e-5) + 0.5);
        sky += s.moonLight / max(Luminance(s.moonLight), 1e-6) * SKY_MOON_CANDELA * (1.0 - edge * edge * 0.6) * covered;
    }
    // Stars, where the sky is clear enough to show them
    if (s.coverage < 0.75)
    {
        const float3 cellP = dir * 220.0;
        const int3 cell = int3(floor(cellP));
        const float r = SkyLattice(cell);
        if (r > 0.965)
        {
            const float3 centre = (float3(cell) + 0.25 + 0.5 * float3(SkyLattice(cell + 7), SkyLattice(cell + 13), SkyLattice(cell + 29))) / 220.0;
            const float d = length(normalize(centre) - dir) * 220.0;
            const float glow = exp(-d * d * 18.0) * (r - 0.965) * 28.5;
            sky += glow * Luminance(SkyGradient(s, 1.0)) * 3.0 * (1.0 - s.coverage / 0.75) * float3(0.9, 0.95, 1.0) * saturate(dir.z * 6.0);
        }
    }
    if (steps == 0u || dir.z < 0.008)
        return sky;

    // The clouds: marched through the slab, each point lit by the moon through the clouds above it and by the sky
    const float t0 = SKY_CLOUD_BASE / dir.z;
    const float t1 = min(SKY_CLOUD_TOP / dir.z, t0 + 250000.0);
    if (t0 > SKY_CLOUD_FAR * 1.5)
        return sky;
    const float fade = saturate(1.0 - t0 / SKY_CLOUD_FAR);
    // Steps by the length of the path through the slab: few overhead, steps at most towards the horizon
    const uint count = clamp(uint((t1 - t0) / 5000.0), max(steps / 2u, 1u), steps);
    const float stepLength = (t1 - t0) / float(count);
    const float3 ambient = game * SKY_CLOUD_LIT;
    // The moon shapes them as strongly as it shines: faintly where the game's sky shows none (StatsCS SKY_MOON_UNSEEN)
    const float phase = CloudPhase(cosMoon) * lerp(0.35, 1.0, saturate(s.moonShown * 2.0));
    float transmittance = 1.0;
    float3 light = 0.0;
    for (uint i = 0; i < count; ++i)
    {
        const float3 p = cameraPos + dir * (t0 + stepLength * (float(i) + jitter));
        const float density = CloudDensity(p, s.coverage, octaves);
        if (density <= 0.0)
            continue;
        // Towards the moon, through the clouds above
        float above = 0.0;
        [unroll]
        for (uint k = 1; k <= 3; ++k)
            above += CloudDensity(p + s.moonDir * (4500.0 * float(k)), s.coverage, 2u);
        const float toMoon = exp(-above * 4500.0 * SKY_CLOUD_SIGMA);
        const float sigma = density * SKY_CLOUD_SIGMA;
        // What lights the cloud is the game's sky in its direction: the moon only shapes it (bright rims towards it,
        // dark undersides), so a dark sky keeps dark clouds and its moonlit side bright ones
        const float3 source = ambient * (1.0 + SKY_CLOUD_MOON * toMoon * phase * 4.0 * PI * (1.0 - exp(-sigma * 9000.0)));
        const float absorbed = 1.0 - exp(-sigma * stepLength);
        light += transmittance * absorbed * source;
        transmittance *= 1.0 - absorbed;
        if (transmittance < 0.01)
            break;
    }
    transmittance = lerp(1.0, transmittance, fade);
    return sky * transmittance + light * fade;
}

float3 PhysicalSkyRadiance(SkyState s, float3 dir, uint steps, uint octaves, float jitter, float footprint)
{
    return PhysicalSkyUnscaled(s, dir, steps, octaves, jitter, footprint) * (s.scale > 0.0 ? s.scale : 1.0);
}

// The moon as a light at a point (linear radiance of a white surface facing it, times the clouds' shadow), and a
// direction to it within its disc; 0 without the physical sky
float3 MoonLight(float3 pos, inout uint rng, out float3 toMoon)
{
    toMoon = float3(0.0, 0.0, 1.0);
    if (!PhysicalSkyOn())
        return 0.0;
    const SkyState s = LoadSky();
    if (!s.valid || s.moonDir.z <= 0.0)
        return 0.0;
    // A point of the disc: soft shadows as wide as the moon
    float3 t = abs(s.moonDir.z) < 0.9 ? float3(0, 0, 1) : float3(1, 0, 0);
    const float3 b0 = normalize(cross(t, s.moonDir));
    const float3 b1 = cross(s.moonDir, b0);
    const float r = SKY_MOON_RADIUS * sqrt(Random(rng));
    const float a = 2.0 * PI * Random(rng);
    toMoon = normalize(s.moonDir + (b0 * cos(a) + b1 * sin(a)) * r);
    return s.moonLight * CloudShadow(s, pos);
}
