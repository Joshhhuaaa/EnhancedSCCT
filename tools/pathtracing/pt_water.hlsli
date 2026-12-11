// The tracer's own water (Graphics.PathTracingWater): deep water's surface is not the game's scrolling normal map but
// waves and ripples over its flat plane, traced where the ray meets them (parallax). Included by pt_shared.hlsli.
//
// The waves: WATER_WAVES travelling sine waves about the level's wind (waterWave), wavelengths falling geometrically from
// the longest, each as fast as deep water carries it (WATER_GRAVITY), their amplitudes summing to the level's height.
// The ripples: a grid of heights that follows the camera on the nearest deep water's plane (pt_water.hlsl), where things
// moving through the water and the game's splashes start rings that bounce off what stands in it. Its surface texture
// (waterInfo.y) holds per cell the height and the slope; a cell's texel wraps around (cell index modulo the grid), so
// the grid moves with the camera without being copied.

#define WATER_OWN        1u     // waterInfo.x: Graphics.PathTracingWater
#define WATER_CAUSTICS   2u     // ...Graphics.PathTracingWaterCaustics
#define WATER_RIPPLES    4u     // ...the ripples' grid ran this frame: its surface is waterInfo.y
#define WATER_WAVES      8
#define WATER_MARCH      12     // steps through the surface's height range, then WATER_REFINE secant steps
#define WATER_REFINE     4
#define WATER_GRAVITY    490.0  // units / s^2 (an Unreal unit about 2 cm)
#define WATER_PLANE_BAND 6.0    // units: water this near the grid's plane has its ripples
// pickOut: the nearest deep water the camera met last frame (pt_primary.hlsl WaterSeen), the grid's plane and its state
#define WATER_KEY        32u    // InterlockedMin of: view distance / 32 (12 bits), world z * 4 + 2^19 (20 bits)
#define WATER_PLANE      36u    // world z (pt_water.hlsl PlaneCS)
#define WATER_VALID      40u    // 0: no plane yet, 1: the plane, 2: a new plane this frame (the grid starts over)

bool RipplesOn()
{
    return (waterInfo.x & WATER_RIPPLES) != 0u && pickOut.Load(WATER_VALID) != 0u;
}

float WaterGridPlane()
{
    return asfloat(pickOut.Load(WATER_PLANE));
}

// The waves at a world point at a time (seconds, as waterWave.w): height over the flat plane (units), slope (dh/dx,
// dh/dy)
float3 WaveFieldAt(float2 p, float seconds)
{
    float3 r = 0.0;
    const float longest = max(waterWave.y, 1.0);
    [unroll]
    for (uint i = 0u; i < WATER_WAVES; ++i)
    {
        const float fi = float(i);
        const float share = pow(0.63, fi);           // of the longest wavelength and of the first amplitude
        const float spread = frac(sin(fi * 12.9898 + 1.0) * 43758.5453) * 2.0 - 1.0;
        const float phase = frac(sin(fi * 78.233 + 2.0) * 12543.53) * 2.0 * PI;
        const float k = 2.0 * PI / (longest * share);
        float2 dir;
        sincos(waterWave.z + spread * 0.8, dir.y, dir.x);
        const float amp = waterWave.x * share * (1.0 / 2.636);   // 2.636: the sum of the shares
        float s, c;
        sincos(dot(dir, p) * k + sqrt(WATER_GRAVITY * k) * seconds + phase, s, c);
        r += amp * float3(s, c * k * dir);
    }
    return r;
}

// The waves now
float3 WaveField(float2 p)
{
    return WaveFieldAt(p, waterWave.w);
}

// The waves' curvature at a world point (d2h/dx2, d2h/dy2, d2h/dxdy): where they focus light (the caustics)
float3 WaveCurvature(float2 p)
{
    float3 r = 0.0;
    const float longest = max(waterWave.y, 1.0);
    [unroll]
    for (uint i = 0u; i < WATER_WAVES; ++i)
    {
        const float fi = float(i);
        const float share = pow(0.63, fi);
        const float spread = frac(sin(fi * 12.9898 + 1.0) * 43758.5453) * 2.0 - 1.0;
        const float phase = frac(sin(fi * 78.233 + 2.0) * 12543.53) * 2.0 * PI;
        const float k = 2.0 * PI / (longest * share);
        float2 dir;
        sincos(waterWave.z + spread * 0.8, dir.y, dir.x);
        const float amp = waterWave.x * share * (1.0 / 2.636);
        const float s = sin(dot(dir, p) * k + sqrt(WATER_GRAVITY * k) * waterWave.w + phase);
        r -= amp * s * k * k * float3(dir.x * dir.x, dir.y * dir.y, dir.x * dir.y);
    }
    return r;
}

// The ripples at a world point on the grid's plane: height, slope (dh/dx, dh/dy); faded out towards the grid's edge
float3 RippleField(float2 p)
{
    const float2 cell = p / waterGrid.x;
    const float2 rel = cell - float2(waterOrigin.xy);
    const float across = waterGrid.y;
    const float edge = min(min(rel.x, rel.y), min(across - rel.x, across - rel.y));
    if (edge <= 1.0)
        return 0.0;
    return textures[waterInfo.y].SampleLevel(linearWrap, cell / across, 0.0).xyz * saturate((edge - 1.0) / 24.0);
}

// The water's flow at a world point on the grid's plane (pt_water.hlsl FlowCS): its velocity (units a second), how far it
// has moved (units); faded out towards the grid's edge. Its texture is the slot before the ripples'.
float4 WaterFlowField(float2 p)
{
    const float2 cell = p / waterGrid.x;
    const float2 rel = cell - float2(waterOrigin.xy);
    const float across = waterGrid.y;
    const float edge = min(min(rel.x, rel.y), min(across - rel.x, across - rel.y));
    if (edge <= 1.0)
        return 0.0;
    return textures[waterInfo.y - 1u].SampleLevel(linearWrap, cell / across, 0.0) * saturate((edge - 1.0) / 24.0);
}

// The ripples' slope last frame (pt_water.hlsl SurfaceCS keeps it, the slot two before the ripples'); faded out towards
// the grid's edge. Without a last frame (waterPrev.y), the slope now.
float2 RippleSlopePrev(float2 p)
{
    if (waterPrev.y < 0.5)
        return RippleField(p).yz;
    const float2 cell = p / waterGrid.x;
    const float2 rel = cell - float2(waterOrigin.xy);
    const float across = waterGrid.y;
    const float edge = min(min(rel.x, rel.y), min(across - rel.x, across - rel.y));
    if (edge <= 1.0)
        return 0.0;
    return textures[waterInfo.y - 2u].SampleLevel(linearWrap, cell / across, 0.0).xy * saturate((edge - 1.0) / 24.0);
}

// The surface's slope last frame (waterPrev.x: the seconds since)
float2 WaterSlopePrev(float2 p, bool ripples)
{
    float2 slope = WaveFieldAt(p, waterWave.w - waterPrev.x).yz;
    if (ripples)
        slope += RippleSlopePrev(p);
    return slope;
}

// The ripples' curvature (d2h/dx2, d2h/dy2, d2h/dxdy), from the slope a cell away
float3 RippleCurvature(float2 p)
{
    const float step = waterGrid.x;
    const float2 s0 = RippleField(p).yz;
    const float2 sx = RippleField(p + float2(step, 0.0)).yz;
    const float2 sy = RippleField(p + float2(0.0, step)).yz;
    return float3(sx.x - s0.x, sy.y - s0.y, 0.5 * ((sx.y - s0.y) + (sy.x - s0.x))) / step;
}

// The water's surface over its flat plane at a world point: height, slope
float3 WaterSurface(float2 p, bool ripples)
{
    float3 r = WaveField(p);
    if (ripples)
        r += RippleField(p);
    return r;
}

// Light through own water's surface at p onto a point depth units below it: how much the surface's curvature gathers it
// there (caustics; > 1 brighter, < 1 darker). Through a slope the light bends uphill by (1 - 1/IOR) per unit of depth,
// so a surface point x lands at x + a * slope(x), a = depth * (1 - 1/IOR): the light spreads over det(I + a * H), the
// curvature H, a crest gathers it as a lens does. Its peak where it focuses is WATER_CAUSTIC_PEAK (a lamp is no point);
// the level's caustics (waterSim.w) scales how far it leaves 1.
#define WATER_CAUSTIC_PEAK 6.0
float WaterCaustic(float2 p, float depth, bool ripples)
{
    float3 h = WaveCurvature(p);
    if (ripples)
        h += RippleCurvature(p);
    const float a = depth * (1.0 - 1.0 / 1.333);
    const float det = (1.0 + a * h.x) * (1.0 + a * h.y) - a * a * h.z * h.z;
    const float gather = 1.0 / max(abs(det), 1.0 / WATER_CAUSTIC_PEAK);
    return max(1.0 + (gather - 1.0) * waterSim.w, 0.0);
}

// Light own water's surface at p reflects: how much its curvature gathers it at a point reach units away (the caustics
// over the water: on walls, under ledges). A slope turns the reflected light downhill by twice its angle, so from a point
// light seen at the surface from source units away the light lands at x - a * slope(x), a = 2 * reach * source / (reach
// + source) (the light leaves the surface spreading): it spreads over det(I - a * H), a crest spreads it as a convex
// mirror does, a trough gathers it.
float WaterReflectCaustic(float2 p, float reach, float source, bool ripples)
{
    float3 h = WaveCurvature(p);
    if (ripples)
        h += RippleCurvature(p);
    const float a = 2.0 * reach * source / max(reach + source, 1e-3);
    const float det = (1.0 - a * h.x) * (1.0 - a * h.y) - a * a * h.z * h.z;
    const float gather = 1.0 / max(abs(det), 1.0 / WATER_CAUSTIC_PEAK);
    return max(1.0 + (gather - 1.0) * waterSim.w, 0.0);
}

// The heights the surface can reach above and below its flat plane
float WaterShell(bool ripples)
{
    return waterWave.x + (ripples ? waterSim.z : 0.0) + 0.05;
}

// A ray from above that met the flat plane of own water (world z planeZ) at tFlat: where it meets the surface over that
// plane (parallax), and the surface there (height, slope)
float WaterMarch(float3 origin, float3 dir, float tFlat, float planeZ, bool ripples, out float3 surface)
{
    const float down = -dir.z;
    const float shell = WaterShell(ripples);
    const float tTop = max(tFlat - shell / max(down, 1e-3), 0.0);
    const float tBottom = tFlat + shell / max(down, 1e-3);
    const float span = tBottom - tTop;
    float tAbove = tTop;
    float fAbove = origin.z + dir.z * tTop - planeZ - WaterSurface((origin + dir * tTop).xy, ripples).x;
    float tBelow = tBottom;
    float fBelow = -1.0;
    if (down < 1e-3 || fAbove <= 0.0)
    {
        surface = WaterSurface((origin + dir * tFlat).xy, ripples);
        return tFlat;
    }
    [loop]
    for (uint i = 1u; i <= WATER_MARCH; ++i)
    {
        const float t = tTop + span * (float(i) / float(WATER_MARCH));
        const float f = origin.z + dir.z * t - planeZ - WaterSurface((origin + dir * t).xy, ripples).x;
        if (f <= 0.0)
        {
            tBelow = t;
            fBelow = f;
            break;
        }
        tAbove = t;
        fAbove = f;
    }
    [loop]
    for (uint j = 0u; j < WATER_REFINE; ++j)
    {
        const float t = lerp(tAbove, tBelow, saturate(fAbove / max(fAbove - fBelow, 1e-6)));
        const float f = origin.z + dir.z * t - planeZ - WaterSurface((origin + dir * t).xy, ripples).x;
        if (f > 0.0)
        {
            tAbove = t;
            fAbove = f;
        }
        else
        {
            tBelow = t;
            fBelow = f;
        }
    }
    const float t = lerp(tAbove, tBelow, saturate(fAbove / max(fAbove - fBelow, 1e-6)));
    surface = WaterSurface((origin + dir * t).xy, ripples);
    return t;
}
