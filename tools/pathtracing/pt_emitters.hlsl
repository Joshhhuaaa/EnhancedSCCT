// Builds the emissive lighting's lights each frame (pt_emitters.hlsli), from the glowing meshes the scene lists
// (pt_backend_scene.cpp PlanEmitters), in five passes:
//   TrianglesCS  per triangle: the light it sends per unit of area, how often it is cut (to its texels, while its light
//                varies)
//   ScanCS       one group: each triangle's first emitter, the emitters in all (MAX_EMITTERS at most); the clusters,
//                each mesh's emitters in runs of EMIT_CLUSTER_RUN, longer while there would be more than
//                MAX_EMIT_CLUSTERS (in runs over all the emitters if even a cluster a mesh is too many)
//   WriteCS      per triangle: its emitters, each with the light it sends
//   ClustersCS   per cluster: its emitters' running sum of light, its bounds and light, each emitter's cluster
//   GridCS       per cell of the grid around the camera: how likely each cluster is picked from there, its light over
//                its nearest distance squared

#include "pt_shared.hlsli"
#include "pt_emitters.hlsli"

#define EMIT_RS PT_RS_BASE ", SRV(t7), UAV(u1, space=3)"

ByteAddressBuffer emitTable : register(t7);

struct GlowMesh
{
    uint   record;
    uint   firstTriangle;
    float4 row0, row1, row2;   // object to world
};

GlowMesh LoadGlowMesh(uint m)
{
    const uint base = m * EMIT_MESH_BYTES;
    GlowMesh g;
    g.record = emitTable.Load(base);
    g.firstTriangle = emitTable.Load(base + 4u);
    g.row0 = asfloat(emitTable.Load4(base + 16u));
    g.row1 = asfloat(emitTable.Load4(base + 32u));
    g.row2 = asfloat(emitTable.Load4(base + 48u));
    return g;
}

// The glowing mesh triangle t is of: the last whose first triangle is not past t
uint GlowMeshOf(uint t)
{
    uint lo = 0u, hi = emitInfo.x - 1u;
    [loop]
    while (lo < hi)
    {
        const uint mid = (lo + hi + 1u) >> 1;
        if (emitTable.Load(mid * EMIT_MESH_BYTES + 4u) <= t)
            lo = mid;
        else
            hi = mid - 1u;
    }
    return lo;
}

float3 ToWorld(GlowMesh g, float3 p)
{
    const float4 q = float4(p, 1.0);
    return float3(dot(g.row0, q), dot(g.row1, q), dot(g.row2, q));
}

struct GlowTriangle
{
    uint   record;
    uint   primitive;
    float3 p0, e1, e2;        // world
    float2 uv0, duv1, duv2;
};

GlowTriangle LoadGlowTriangle(uint t)
{
    const GlowMesh g = LoadGlowMesh(GlowMeshOf(t));
    GlowTriangle r;
    r.record = g.record;
    r.primitive = t - g.firstTriangle;
    const Triangle tri = LoadTriangle(instances[g.record], r.primitive, 0.0);
    r.p0 = ToWorld(g, tri.p0);
    r.e1 = ToWorld(g, tri.p1) - r.p0;
    r.e2 = ToWorld(g, tri.p2) - r.p0;
    r.uv0 = tri.uv0;
    r.duv1 = tri.uv1 - tri.uv0;
    r.duv2 = tri.uv2 - tri.uv0;
    return r;
}

// The texels a stretch of uv covers of the textures its light comes from: the most of its glow texture's and its unlit
// surface's
float TexelsOver(InstanceRecord inst, float uvArea)
{
    float texels = 0.0;
    uint w, h, levels;
    if (inst.glowTexture != NO_TEXTURE)
    {
        textures[NonUniformResourceIndex(inst.glowTexture)].GetDimensions(0, w, h, levels);
        texels = uvArea * float(w) * float(h);
    }
    if ((inst.flags & INST_FLAG_UNLIT) != 0u && inst.texture != NO_TEXTURE)
    {
        textures[NonUniformResourceIndex(inst.texture)].GetDimensions(0, w, h, levels);
        texels = max(texels, uvArea * float(w) * float(h));
    }
    return texels;
}

// The luminance of the light at a point of the triangle (b: the weights of its corners 1 and 2), its textures read at lod
float LightAt(InstanceRecord inst, GlowTriangle g, float2 b, float lod, out float3 colour)
{
    colour = (inst.flags & INST_FLAG_GLOW_PARTICLE) != 0u ? saturate(VertexColour(inst, g.primitive, b).rgb) : 1.0;
    return Luminance(GlowRadiance(inst, g.uv0 + g.duv1 * b.x + g.duv2 * b.y, lod, colour));
}

float UvArea(GlowTriangle g)
{
    return 0.5 * abs(g.duv1.x * g.duv2.y - g.duv1.y * g.duv2.x);
}

[RootSignature(EMIT_RS)]
[numthreads(64, 1, 1)]
void TrianglesCS(uint3 id : SV_DispatchThreadID)
{
    const uint t = id.x;
    if (t >= emitInfo.y)
        return;
    const GlowTriangle g = LoadGlowTriangle(t);
    const InstanceRecord inst = instances[g.record];
    const float area = 0.5 * length(cross(g.e1, g.e2));
    const float texels = TexelsOver(inst, UvArea(g));
    // Its centre and its three corner quarters' centres, each read over a quarter's texels
    const float lod = 0.5 * log2(max(texels * 0.25, 1.0));
    float3 colour;
    const float l0 = LightAt(inst, g, float2(1.0, 1.0) / 3.0, lod, colour);
    const float l1 = LightAt(inst, g, float2(1.0, 1.0) / 6.0, lod, colour);
    const float l2 = LightAt(inst, g, float2(4.0, 1.0) / 6.0, lod, colour);
    const float l3 = LightAt(inst, g, float2(1.0, 4.0) / 6.0, lod, colour);
    const float mean = (l0 + l1 + l2 + l3) * 0.25;
    uint level = EMIT_NONE;
    if (mean > 1e-6 && area > 0.0)
    {
        // Cut until a piece covers some 16 texels, but no piece under some 4 by 4 units; an even light only until no edge
        // of a piece is longer than some 512 units (each cut halves them), so that a cluster stays where its light is
        const float byTexels = ceil(0.5 * log2(max(texels / 16.0, 1.0)));
        const float byArea = floor(0.5 * log2(max(area / 16.0, 1.0)));
        const float edge = max(max(length(g.e1), length(g.e2)), length(g.e2 - g.e1));
        const float bySize = ceil(log2(max(edge / 512.0, 1.0)));
        const float spread = max(max(abs(l0 - mean), abs(l1 - mean)), max(abs(l2 - mean), abs(l3 - mean)));
        const float cuts = spread <= 0.15 * mean ? bySize : max(min(byTexels, byArea), bySize);
        level = uint(clamp(cuts, 0.0, float(EMIT_MAX_LEVEL)));
    }
    // The first word holds its emitters until ScanCS makes it its first emitter
    emitData.Store4(EMIT_TRIANGLES + t * EMIT_TRIANGLE_BYTES,
        uint4(level == EMIT_NONE ? 0u : 1u << (2u * level), level, asuint(mean), 0u));
}

groupshared uint scanSums[1024];
groupshared uint scanKept;
groupshared uint scanLit;
groupshared uint runClusters[12];   // the clusters with runs of EMIT_CLUSTER_RUN << j emitters

// The running sum of value over the group's threads, the thread's own included. A barrier first: scanSums may still be
// read from the sum before.
uint GroupScan(uint tid, uint value)
{
    GroupMemoryBarrierWithGroupSync();
    scanSums[tid] = value;
    GroupMemoryBarrierWithGroupSync();
    [unroll]
    for (uint d = 1u; d < 1024u; d <<= 1u)
    {
        const uint add = tid >= d ? scanSums[tid - d] : 0u;
        GroupMemoryBarrierWithGroupSync();
        scanSums[tid] += add;
        GroupMemoryBarrierWithGroupSync();
    }
    return scanSums[tid];
}

// A glowing mesh's first emitter (kept past the last mesh)
uint MeshFirstEmitter(uint m, uint kept)
{
    if (m >= emitInfo.x)
        return kept;
    const uint t = emitTable.Load(m * EMIT_MESH_BYTES + 4u);
    return min(emitData.Load(EMIT_TRIANGLES + t * EMIT_TRIANGLE_BYTES), kept);
}

[RootSignature(EMIT_RS)]
[numthreads(1024, 1, 1)]
void ScanCS(uint tid : SV_GroupIndex)
{
    // Each triangle's first emitter
    const uint triangles = emitInfo.y;
    const uint per = (triangles + 1023u) / 1024u;
    const uint first = min(tid * per, triangles);
    const uint last = min(first + per, triangles);
    if (tid == 0u)
    {
        scanKept = 0u;
        scanLit = 0u;
    }
    if (tid < 12u)
        runClusters[tid] = 0u;
    uint sum = 0u;
    for (uint t = first; t < last; ++t)
        sum += emitData.Load(EMIT_TRIANGLES + t * EMIT_TRIANGLE_BYTES);
    uint running = GroupScan(tid, sum) - sum;
    const uint wanted = scanSums[1023];
    uint kept = 0u, lit = 0u;
    for (uint t2 = first; t2 < last; ++t2)
    {
        const uint address = EMIT_TRIANGLES + t2 * EMIT_TRIANGLE_BYTES;
        const uint count = emitData.Load(address);
        // Past MAX_EMITTERS a triangle sends no light; every one after it neither (the running sum only grows)
        if (running + count > MAX_EMITTERS)
            emitData.Store2(address, uint2(min(running, MAX_EMITTERS), EMIT_NONE));
        else
        {
            emitData.Store(address, running);
            kept = running + count;
            lit += count > 0u ? 1u : 0u;
        }
        running += count;
    }
    InterlockedMax(scanKept, kept);
    InterlockedAdd(scanLit, lit);
    AllMemoryBarrierWithGroupSync();

    // The clusters: how many each run would give, the shortest run that gives few enough
    const uint emitters = scanKept;
    const uint meshes = emitInfo.x;
    const uint perMesh = (meshes + 1023u) / 1024u;
    const uint m0 = min(tid * perMesh, meshes);
    const uint m1 = min(m0 + perMesh, meshes);
    for (uint m = m0; m < m1; ++m)
    {
        const uint n = MeshFirstEmitter(m + 1u, emitters) - MeshFirstEmitter(m, emitters);
        [unroll]
        for (uint j = 0u; j < 12u; ++j)
            InterlockedAdd(runClusters[j], (n + (EMIT_CLUSTER_RUN << j) - 1u) >> (5u + j));
    }
    GroupMemoryBarrierWithGroupSync();
    uint run = 0u;
    [unroll]
    for (uint j2 = 0u; j2 < 12u; ++j2)
        if (run == 0u && runClusters[j2] <= MAX_EMIT_CLUSTERS)
            run = EMIT_CLUSTER_RUN << j2;
    // Each mesh's clusters, after the meshes' before it
    uint own = 0u;
    if (run != 0u)
        for (uint m2 = m0; m2 < m1; ++m2)
            own += (MeshFirstEmitter(m2 + 1u, emitters) - MeshFirstEmitter(m2, emitters) + run - 1u) / run;
    uint cluster = GroupScan(tid, own) - own;
    uint clusters = scanSums[1023];
    if (run != 0u)
    {
        for (uint m3 = m0; m3 < m1; ++m3)
        {
            const uint f = MeshFirstEmitter(m3, emitters);
            const uint n = MeshFirstEmitter(m3 + 1u, emitters) - f;
            for (uint e = 0u; e < n; e += run)
                emitData.Store2(EMIT_CLUSTERS + (cluster++) * EMIT_CLUSTER_BYTES, uint2(f + e, min(run, n - e)));
        }
    }
    else
    {
        // More meshes that glow than clusters: runs over all the emitters, meshes or not
        run = max((emitters + MAX_EMIT_CLUSTERS - 1u) / MAX_EMIT_CLUSTERS, 1u);
        clusters = (emitters + run - 1u) / run;
        for (uint k = tid; k < clusters; k += 1024u)
            emitData.Store2(EMIT_CLUSTERS + k * EMIT_CLUSTER_BYTES, uint2(k * run, min(run, emitters - k * run)));
    }
    if (tid == 0u)
    {
        emitData.Store3(EMIT_HEADER, uint3(emitters, scanLit, wanted - emitters));
        emitData.Store(EMIT_HEADER_CLUSTERS, clusters);
        emitData.Store(EMIT_HEADER + 24u, run);
    }
}

uint PackColour8(float3 c)
{
    const uint3 q = uint3(saturate(c) * 255.0 + 0.5);
    return q.x | (q.y << 8) | (q.z << 16) | 0xFF000000u;
}

[RootSignature(EMIT_RS)]
[numthreads(64, 1, 1)]
void WriteCS(uint3 id : SV_DispatchThreadID)
{
    const uint t = id.x;
    if (t >= emitInfo.y)
        return;
    const uint4 tri = emitData.Load4(EMIT_TRIANGLES + t * EMIT_TRIANGLE_BYTES);
    const uint level = tri.y & 0xFFu;
    if (level == EMIT_NONE)
        return;
    const GlowTriangle g = LoadGlowTriangle(t);
    const InstanceRecord inst = instances[g.record];
    const uint pieces = 1u << (2u * level);
    const float lod = 0.5 * log2(max(TexelsOver(inst, UvArea(g)) / float(pieces), 1.0));
    const float area = 0.5 * length(cross(g.e1, g.e2)) / float(pieces);
    // No piece of a triangle that sends light goes without: at least a hundredth of the triangle's mean
    const float least = asfloat(tri.z) * area * 0.01;
    [loop]
    for (uint s = 0u; s < pieces; ++s)
    {
        // The piece's corners as weights of the triangle's corners 1 and 2: s's base-4 digits pick a quarter each time
        // (0..2 the corners' quarters, 3 the middle one, the same way round)
        float2 a = float2(0.0, 0.0), b = float2(1.0, 0.0), c = float2(0.0, 1.0);
        [loop]
        for (uint d = 0u; d < level; ++d)
        {
            const uint digit = (s >> (2u * (level - 1u - d))) & 3u;
            const float2 ab = (a + b) * 0.5, bc = (b + c) * 0.5, ca = (c + a) * 0.5;
            const float2 na = digit == 0u ? a : (digit == 1u ? ab : (digit == 2u ? ca : bc));
            const float2 nb = digit == 0u ? ab : (digit == 1u ? b : (digit == 2u ? bc : ca));
            const float2 nc = digit == 0u ? ca : (digit == 1u ? bc : (digit == 2u ? c : ab));
            a = na;
            b = nb;
            c = nc;
        }
        float3 colour;
        const float light = LightAt(inst, g, (a + b + c) / 3.0, lod, colour);
        const float3 pa = g.p0 + g.e1 * a.x + g.e2 * a.y;
        const float3 pb = g.p0 + g.e1 * b.x + g.e2 * b.y;
        const float3 pc = g.p0 + g.e1 * c.x + g.e2 * c.y;
        const float2 ua = g.uv0 + g.duv1 * a.x + g.duv2 * a.y;
        const float2 ub = g.uv0 + g.duv1 * b.x + g.duv2 * b.y;
        const float2 uc = g.uv0 + g.duv1 * c.x + g.duv2 * c.y;
        const uint2 d1 = f32tof16(ub - ua);
        const uint2 d2 = f32tof16(uc - ua);
        const uint address = EMIT_RECORDS + (tri.x + s) * EMIT_RECORD_BYTES;
        emitData.Store4(address, uint4(asuint(pa), g.record));
        emitData.Store4(address + 16u, uint4(asuint(pb - pa), PackColour8(colour)));
        emitData.Store4(address + 32u, uint4(asuint(pc - pa), asuint(max(light * area, least))));
        emitData.Store4(address + 48u, uint4(asuint(ua), d1.x | (d1.y << 16), d2.x | (d2.y << 16)));
    }
}

groupshared float clusterSums[64];
groupshared float3 clusterLow[64];
groupshared float3 clusterHigh[64];

[RootSignature(EMIT_RS)]
[numthreads(64, 1, 1)]
void ClustersCS(uint3 gid : SV_GroupID, uint tid : SV_GroupIndex)
{
    const uint k = gid.x;
    if (k >= emitData.Load(EMIT_HEADER_CLUSTERS))
        return;
    const uint2 range = emitData.Load2(EMIT_CLUSTERS + k * EMIT_CLUSTER_BYTES);
    const uint first = range.x;
    const uint count = range.y;
    const uint per = (count + 63u) / 64u;
    const uint lo = first + min(tid * per, count);
    const uint hi = first + min(tid * per + per, count);
    float sum = 0.0;
    float3 low = 1e30, high = -1e30;
    for (uint e = lo; e < hi; ++e)
    {
        const uint base = EMIT_RECORDS + e * EMIT_RECORD_BYTES;
        const float3 p0 = asfloat(emitData.Load3(base));
        const float3 p1 = p0 + asfloat(emitData.Load3(base + 16u));
        const float3 p2 = p0 + asfloat(emitData.Load3(base + 32u));
        sum += EmitLoadFloat(base + 44u);
        low = min(low, min(p0, min(p1, p2)));
        high = max(high, max(p0, max(p1, p2)));
    }
    clusterSums[tid] = sum;
    clusterLow[tid] = low;
    clusterHigh[tid] = high;
    GroupMemoryBarrierWithGroupSync();
    [unroll]
    for (uint d = 1u; d < 64u; d <<= 1u)
    {
        const float add = tid >= d ? clusterSums[tid - d] : 0.0;
        const float3 l = tid >= d ? clusterLow[tid - d] : 1e30;
        const float3 h = tid >= d ? clusterHigh[tid - d] : -1e30;
        GroupMemoryBarrierWithGroupSync();
        clusterSums[tid] += add;
        clusterLow[tid] = min(clusterLow[tid], l);
        clusterHigh[tid] = max(clusterHigh[tid], h);
        GroupMemoryBarrierWithGroupSync();
    }
    float running = clusterSums[tid] - sum;
    for (uint e2 = lo; e2 < hi; ++e2)
    {
        running += EmitLoadFloat(EMIT_RECORDS + e2 * EMIT_RECORD_BYTES + 44u);
        emitData.Store(EMIT_CDF + e2 * 4u, asuint(running));
        emitData.Store(EMIT_CLUSTER_OF + e2 * 4u, k);
    }
    if (tid == 63u)
    {
        const bool any = count > 0u;
        const uint base = EMIT_CLUSTERS + k * EMIT_CLUSTER_BYTES;
        emitData.Store4(base, uint4(first, count, asuint(any ? clusterSums[63] : 0.0), 0u));
        emitData.Store4(base + 16u, uint4(asuint(any ? clusterLow[63] : 0.0), 0u));
        emitData.Store4(base + 32u, uint4(asuint(any ? clusterHigh[63] : 0.0), 0u));
    }
}

groupshared float gridSums[256];
groupshared float gridPower[256];
groupshared uint gridLit;

// A cluster's weight in a cell: its light over the square of the nearest distance between their bounds, no nearer than
// half a cell
float ClusterWeight(uint k, float3 low, float3 high, float near2, out float power)
{
    const uint base = EMIT_CLUSTERS + k * EMIT_CLUSTER_BYTES;
    power = EmitLoadFloat(base + 8u);
    const float3 clusterLow = asfloat(emitData.Load3(base + 16u));
    const float3 clusterHigh = asfloat(emitData.Load3(base + 32u));
    const float3 gap = max(0.0, max(clusterLow - high, low - clusterHigh));
    return power / max(dot(gap, gap), near2);
}

[RootSignature(EMIT_RS)]
[numthreads(256, 1, 1)]
void GridCS(uint3 gid : SV_GroupID, uint tid : SV_GroupIndex)
{
    const uint cell = gid.x;
    const uint3 c = uint3(cell % EMIT_GRID_SIDE, (cell / EMIT_GRID_SIDE) % EMIT_GRID_SIDE, cell / (EMIT_GRID_SIDE * EMIT_GRID_SIDE));
    const float side = emitGrid.w;
    const float3 low = emitGrid.xyz + float3(c) * side;
    const float3 high = low + side;
    const float near2 = 0.25 * side * side;
    const uint clusters = emitData.Load(EMIT_HEADER_CLUSTERS);
    const uint per = (clusters + 255u) / 256u;
    const uint k0 = min(tid * per, clusters);
    const uint k1 = min(k0 + per, clusters);
    if (tid == 0u)
        gridLit = 0u;
    float sum = 0.0, power = 0.0;
    uint lit = 0u;
    for (uint k = k0; k < k1; ++k)
    {
        float p;
        sum += ClusterWeight(k, low, high, near2, p);
        power += p;
        lit += p > 0.0 ? 1u : 0u;
    }
    gridSums[tid] = sum;
    gridPower[tid] = power;
    GroupMemoryBarrierWithGroupSync();
    InterlockedAdd(gridLit, lit);
    [unroll]
    for (uint d = 1u; d < 256u; d <<= 1u)
    {
        const float add = tid >= d ? gridSums[tid - d] : 0.0;
        const float addPower = tid >= d ? gridPower[tid - d] : 0.0;
        GroupMemoryBarrierWithGroupSync();
        gridSums[tid] += add;
        gridPower[tid] += addPower;
        GroupMemoryBarrierWithGroupSync();
    }
    float running = gridSums[tid] - sum;
    const uint base = EMIT_CELLS + cell * MAX_EMIT_CLUSTERS * 4u;
    for (uint k2 = k0; k2 < k1; ++k2)
    {
        float p;
        running += ClusterWeight(k2, low, high, near2, p);
        emitData.Store(base + k2 * 4u, asuint(running));
    }
    if (cell == 0u && tid == 0u)
    {
        emitData.Store(EMIT_HEADER + 12u, asuint(gridPower[255]));
        emitData.Store(EMIT_HEADER + 20u, gridLit);
    }
}
