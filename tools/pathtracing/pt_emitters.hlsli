// The emissive lighting's lights (Graphics.PathTracingEmissiveLighting, with the traced light level on): every glowing
// surface (a glow material's, a light beam's, a particle that adds light, Sam's goggles') cut into small triangles to its
// texels, each with the light it sends. pt_emitters.hlsl builds them each frame on the GPU from the glowing meshes the
// scene lists (pt_backend_scene.cpp PlanEmitters), groups them in clusters (a mesh's emitters in runs of 32, or more
// while there would be more than MAX_EMIT_CLUSTERS), and gives each cell of a grid around the camera how likely each
// cluster is picked from there. Include after pt_shared.hlsli. Layouts match pt_backend_internal.hpp (Emit*).

#define MAX_EMIT_MESHES     4096
#define MAX_EMIT_TRIANGLES  65536
#define MAX_EMITTERS        65536
#define MAX_EMIT_CLUSTERS   2048
#define EMIT_CLUSTER_RUN    32u     // a cluster's emitters, at the finest
#define EMIT_GRID_SIDE      16
#define EMIT_GRID_CELLS     (EMIT_GRID_SIDE * EMIT_GRID_SIDE * EMIT_GRID_SIDE)
#define EMIT_MAX_LEVEL      3       // a triangle is cut into 4^level pieces, at most 64
#define EMIT_NONE           0xFFu   // a triangle's level when it sends no light (or did not fit)
#define NO_EMITTER          0xFFFFFFFFu

// emitInfo.w: EMIT_ON, EMIT_LIGHTING (common.hlsli)

// The table the scene writes (pt_backend_scene.cpp PlanEmitters): per glowing mesh (EMIT_MESH_BYTES) its instance record,
// first triangle, triangles, then its object-to-world rows
#define EMIT_MESH_BYTES     64

// emitData, bytes. The header: the emitters, the triangles that send light, the emitters that did not fit, the light of
// all (float), the clusters, the clusters that send any, a cluster's emitters at most
#define EMIT_HEADER         0
#define EMIT_HEADER_CLUSTERS (EMIT_HEADER + 16)
// Per triangle (EMIT_TRIANGLE_BYTES): its first emitter, its level (bits 0..7), the light it sends per unit of area (the
// luminance of its mean radiance, float), unused
#define EMIT_TRIANGLES      64
#define EMIT_TRIANGLE_BYTES 16
// Per emitter (EMIT_RECORD_BYTES): its first corner and instance, its two edges, its vertex colour (RGBA8, white without)
// and the light it sends (luminance times area), its first corner's uv and the other two's from it (half2 each)
#define EMIT_RECORDS        (EMIT_TRIANGLES + MAX_EMIT_TRIANGLES * EMIT_TRIANGLE_BYTES)
#define EMIT_RECORD_BYTES   64
// Per emitter: the sum of its cluster's emitters' light up to it, itself included
#define EMIT_CDF            (EMIT_RECORDS + MAX_EMITTERS * EMIT_RECORD_BYTES)
// Per emitter: its cluster
#define EMIT_CLUSTER_OF     (EMIT_CDF + MAX_EMITTERS * 4)
// Per cluster (EMIT_CLUSTER_BYTES): its first emitter, emitters, light (float), unused; its bounds' low and high corner
#define EMIT_CLUSTERS       (EMIT_CLUSTER_OF + MAX_EMITTERS * 4)
#define EMIT_CLUSTER_BYTES  48
// Per cell, per cluster: the sum of the cell's weights of the clusters up to it, itself included
#define EMIT_CELLS          (EMIT_CLUSTERS + MAX_EMIT_CLUSTERS * EMIT_CLUSTER_BYTES)
#define EMIT_BYTES          (EMIT_CELLS + EMIT_GRID_CELLS * MAX_EMIT_CLUSTERS * 4)

RWByteAddressBuffer emitData : register(u1, space3);

bool EmittersOn()
{
    return (emitInfo.w & EMIT_ON) != 0u && emitInfo.y > 0u;
}

uint3 EmitCellOf(float3 p)
{
    return uint3(clamp(int3(floor((p - emitGrid.xyz) / emitGrid.w)), 0, EMIT_GRID_SIDE - 1));
}

uint EmitCellIndex(uint3 c)
{
    return c.x + EMIT_GRID_SIDE * (c.y + EMIT_GRID_SIDE * c.z);
}

float EmitLoadFloat(uint address)
{
    return asfloat(emitData.Load(address));
}

// In a running sum of count weights at base: the first entry whose sum passes u times the whole sum. Entries with no
// weight are never chosen: their sum is the one before theirs.
uint EmitSearch(uint base, uint count, float u)
{
    const float target = u * EmitLoadFloat(base + (count - 1u) * 4u);
    uint lo = 0u, hi = count - 1u;
    [loop]
    while (lo < hi)
    {
        const uint mid = (lo + hi) >> 1;
        if (EmitLoadFloat(base + mid * 4u) > target)
            hi = mid;
        else
            lo = mid + 1u;
    }
    return lo;
}

// The chance of entry i of a running sum of count weights
float EmitChance(uint base, uint count, uint i)
{
    const float total = EmitLoadFloat(base + (count - 1u) * 4u);
    const float upTo = EmitLoadFloat(base + i * 4u);
    const float before = i > 0u ? EmitLoadFloat(base + (i - 1u) * 4u) : 0.0;
    return total > 0.0 ? max(upTo - before, 0.0) / total : 0.0;
}

float3 UnpackColour8(uint c)
{
    return float3(c & 0xFFu, (c >> 8) & 0xFFu, (c >> 16) & 0xFFu) / 255.0;
}

// The light a glowing surface sends from a point, linear radiance before the level's scale (emitLight.x): its glow
// texture's colour times the glow's colour, over the light of its unlit surface (pt_bounce.hlsli ShadeBounce), times a
// particle's vertex colour
float3 GlowRadiance(InstanceRecord inst, float2 uv, float lod, float3 vertexColour)
{
    float3 light = inst.glowColour;
    if (inst.glowTexture != NO_TEXTURE)
    {
        float3 t = textures[NonUniformResourceIndex(inst.glowTexture)].SampleLevel(linearWrap, uv, lod).rgb;
        if ((inst.flags & INST_FLAG_GLOW_SRGB) != 0u)
            t = select(t <= 0.04045, t / 12.92, pow((t + 0.055) / 1.055, 2.4));
        light *= t;
    }
    if ((inst.flags & INST_FLAG_UNLIT) != 0u)
        light += GameToLinear(saturate(SampleAlbedo(inst, uv, lod).rgb * max(inst.emissive, 0.0)));
    if ((inst.flags & INST_FLAG_GLOW_PARTICLE) != 0u)
        light *= vertexColour;
    return light;
}

struct Emitter
{
    float3 p0;
    uint   instance;
    float3 e1;
    uint   colour;
    float3 e2;
    float  power;
    float2 uv0;
    float2 duv1;
    float2 duv2;
};

Emitter LoadEmitter(uint e)
{
    const uint base = EMIT_RECORDS + e * EMIT_RECORD_BYTES;
    const uint4 a = emitData.Load4(base);
    const uint4 b = emitData.Load4(base + 16u);
    const uint4 c = emitData.Load4(base + 32u);
    const uint4 d = emitData.Load4(base + 48u);
    Emitter r;
    r.p0 = asfloat(a.xyz);
    r.instance = a.w;
    r.e1 = asfloat(b.xyz);
    r.colour = b.w;
    r.e2 = asfloat(c.xyz);
    r.power = asfloat(c.w);
    r.uv0 = asfloat(d.xy);
    r.duv1 = f16tof32(uint2(d.z, d.z >> 16));
    r.duv2 = f16tof32(uint2(d.w, d.w >> 16));
    return r;
}

// A point on the glowing surfaces, picked for a point at p in proportion to how much light each cluster could send to
// p's cell, each emitter of the cluster to the light it sends, and evenly over the emitter's area. Its light is read only
// for a point kept (EmitterSampleRadiance): estimate, its emitter's mean, stands for it in a choice among several.
struct EmitterSample
{
    float3 position;
    float3 normal;     // the emitter's (it sends light to both sides)
    float  pdfArea;    // the chance per unit of area of picking it
    float  estimate;   // the luminance of the emitter's mean light, before the level's scale
    uint   instance;
    float2 uv;
    uint   colour;     // its vertex colour, RGBA8
    uint   emitter;    // which (EmitterAt gives it again from this and bary)
    float2 bary;       // the point: the weights of the emitter's corners 1 and 2
};

// The point bary of emitter e as SampleEmitter gives it, without its chance (pdfArea, estimate 0)
EmitterSample EmitterAt(uint e, float2 b)
{
    EmitterSample s = (EmitterSample)0;
    const Emitter r = LoadEmitter(e);
    const float3 cr = cross(r.e1, r.e2);
    s.position = r.p0 + r.e1 * b.x + r.e2 * b.y;
    s.normal = cr * rsqrt(max(dot(cr, cr), 1e-30));
    s.instance = r.instance;
    s.uv = r.uv0 + r.duv1 * b.x + r.duv2 * b.y;
    s.colour = r.colour;
    s.emitter = e;
    s.bary = b;
    return s;
}

bool SampleEmitter(float3 p, float3 u, float u4, out EmitterSample s)
{
    s = (EmitterSample)0;
    if (!EmittersOn())
        return false;
    const uint clusters = emitData.Load(EMIT_HEADER_CLUSTERS);
    if (clusters == 0u)
        return false;
    const uint cellBase = EMIT_CELLS + EmitCellIndex(EmitCellOf(p)) * MAX_EMIT_CLUSTERS * 4u;
    if (EmitLoadFloat(cellBase + (clusters - 1u) * 4u) <= 0.0)
        return false;
    const uint k = EmitSearch(cellBase, clusters, u.x);
    const float pk = EmitChance(cellBase, clusters, k);
    const uint4 cluster = emitData.Load4(EMIT_CLUSTERS + k * EMIT_CLUSTER_BYTES);
    if (cluster.y == 0u || pk <= 0.0)
        return false;
    const uint cdfBase = EMIT_CDF + cluster.x * 4u;
    const uint i = EmitSearch(cdfBase, cluster.y, u.y);
    const float pe = EmitChance(cdfBase, cluster.y, i);
    const Emitter e = LoadEmitter(cluster.x + i);
    const float3 cr = cross(e.e1, e.e2);
    const float area2 = length(cr);
    if (pe <= 0.0 || area2 <= 0.0)
        return false;
    // Even over the triangle
    const float su = sqrt(u.z);
    const float2 b = float2(su * (1.0 - u4), su * u4);
    s.position = e.p0 + e.e1 * b.x + e.e2 * b.y;
    s.normal = cr / area2;
    s.pdfArea = pk * pe / (0.5 * area2);
    s.estimate = e.power / (0.5 * area2);
    s.instance = e.instance;
    s.uv = e.uv0 + e.duv1 * b.x + e.duv2 * b.y;
    s.colour = e.colour;
    s.emitter = cluster.x + i;
    s.bary = b;
    return true;
}

// The light a point picked sends (linear radiance), the level's scale applied
float3 EmitterSampleRadiance(EmitterSample s)
{
    return GlowRadiance(instances[s.instance], s.uv, 0.0, UnpackColour8(s.colour)) * emitLight.x;
}
