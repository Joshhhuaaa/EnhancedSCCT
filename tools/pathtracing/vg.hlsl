// Virtual geometry (Graphics.PathTracingVirtualGeometry, pt_vg.hpp): a relief mesh's patches diced into triangles as fine
// as their distance asks (pt_backend_scene.cpp UpdateVirtualGeometry), into the vertex and index arenas, for one
// acceleration structure a section. Per patch a job: its grid of N segments a side (a power of two), each edge's factor f
// (a power of two, at most N) and mip; its points displaced along the interpolated vertex normal by the relief map's
// height (relief.hlsli: texels at mip 0, 0 at the top), in object units (the relief header's scale).
//   Watertight along a smooth edge: the grid's points on an edge go to the nearest of the edge's f + 1 points, which both
//   sides work out alike: from the edge's lower point (by id) at the same exact binary fraction, along the parent's edge
//   from its lower corner where the patch edge lies on one (two parents' patches meet only there), with the edge's mip;
//   the patches' corners with their own mip (the bake's, the same for every patch on them).
//   A seam hangs a curtain (two triangles a segment) from the border (or the flat edge, in an inside corner) down to the
//   relief's floor.
//   An outside corner whose vertex normals are rounded over it (the bake's Rounded): the two faces, each moved along those
//   normals by its own height, part along the corner. A curtain closes the slit: from the border to the other face's
//   relief at the same point (Bridge: the other face of this mesh); from the edge down to the floor where the other face is
//   another mesh's (as on an open edge with rounded normals, whose neighbour the classification did not see).
//   An outside corner with another face of the mesh (Trim, DICE_CORNERS): a point standing out of the other face's solid,
//   above its relief where the edge is nearest, is taken back onto that relief along the other face's normal: the two
//   faces carve each other as one block would, and the corner's outline shows the relief.
//   A seam another relief meets (another mesh's edge on the same line, or another face of this mesh, at up to about 100
//   degrees: pt_backend_scene.cpp VgPartners): the job's partner records give that relief along the edge, and the
//   curtain becomes a joining strip from this face's border to the other's relief at the same point, taken back onto
//   this face's relief where it stands out of it (as Bridge). The two meshes close on each other as one: an inside
//   corner meets where the two reliefs cross, a seam in one plane closes the step between the two depths, a rounded
//   outside corner its slit; nothing stands up from the flat edge.
//   Smoothing: the parent bulges as a PN triangle (Vlachos et al. 2001) over its edges that are smooth and turn little;
//   straight edges keep their control points on the line.
//   Near the camera a patch is diced as M x M pieces (M 2, 4 or 8: the cells of its grid of M segments a side, pt_backend_scene.cpp
//   VgPlan), each with its own N, as fine as its own distance asks: a large patch is no longer diced all as finely as
//   its nearest point. A point on the patch's edge is the patch edge's point as above (both patches beside it work it out
//   alike); a point on an edge between two pieces is that edge's own point (its factor and mip the same from both
//   pieces); a piece's corner inside the patch with the patch's piece-corner mip. The patch's curtains are a job of
//   their own (no grid). One piece, M 1, is the patch as a whole.
// VerticesCS: one thread per vertex (20 bytes: object position, the parent's barycentrics 1 and 2), TrianglesCS: one per
// triangle (its three vertex indices, section-local, then the parent triangle after the section's indices). A group works
// on 64 items of one job: the frame's jobs, then per group its job and first item.

#define VG_RS "RootConstants(num32BitConstants=4, b0), UAV(u0), UAV(u1), SRV(t0), SRV(t1), " \
    "DescriptorTable(SRV(t0, space=2, numDescriptors=unbounded, flags=DESCRIPTORS_VOLATILE)), " \
    "StaticSampler(s0, filter=FILTER_MIN_MAG_MIP_LINEAR, addressU=TEXTURE_ADDRESS_WRAP, addressV=TEXTURE_ADDRESS_WRAP, addressW=TEXTURE_ADDRESS_WRAP)"

cbuffer Dice : register(b0)
{
    uint mapOffset;    // bytes into jobs: per group its job and first item
    uint groupCount;
    uint diceFlags;    // DICE_*
    uint partnerBase;  // bytes into jobs: the partner records (PARTNER_BYTES each)
};

#define DICE_CORNERS 1u   // Graphics.PathTracingVirtualGeometryCorners: outside corners trimmed (Trim)

RWByteAddressBuffer arenaVertices : register(u0);
RWByteAddressBuffer arenaIndices  : register(u1);
ByteAddressBuffer   vgData        : register(t0);   // the baked meshes: corners, patches (pt_vg.hpp)
ByteAddressBuffer   jobs          : register(t1);
Texture2D<float4>   textures[]    : register(t0, space2);
SamplerState        linearWrap    : register(s0);

#define VG_VERTEX_BYTES      20u
#define JOB_BYTES            80u
#define PARTNER_BYTES        80u
#define MAX_PARTNERS         8u
#define PARTNER_STRIP        1u   // a curtain on this edge becomes a joining strip (Partner)
#define PARTNER_CORNER       2u   // an outside corner with another mesh, trimmed (Trim)
#define PATCH_FLAT           1u
#define PATCH_CURTAIN        2u
#define PATCH_CURTAIN_FLAT   16u
#define PATCH_BASE_EDGE_SHIFT 8u
#define PATCH_SMOOTH_EDGE    65536u
#define PATCH_BRIDGE         (1u << 20)

#define HEIGHT_SAMPLED 0u
#define HEIGHT_ZERO    1u
#define HEIGHT_FLOOR   2u

#define PIECE_DOWN      256u    // the piece is its cell's second triangle
#define PIECE_NO_GRID   512u    // the patch's curtains only
#define PIECE_NO_CURTAIN 1024u  // a piece: its grid only

struct Job
{
    uint   patchAt;       // bytes into vgData
    uint   cornerBase;    // bytes into vgData: the mesh's corner 0
    float  scale;         // object units per texel of height
    float  floorHeight;   // texels, <= 0
    uint   texture;       // the relief map's slot
    uint   n;             // grid segments a side
    uint3  f;             // edge factors
    uint   interiorMip;
    uint3  edgeMip;
    uint   vertexOut;     // bytes into the vertex arena
    uint   firstVertex;   // the job's vertex 0 in its section
    uint   indexOut;      // words into the index arena
    uint   parentOut;     // words into the index arena: per triangle its parent
    uint   vertexCount;
    uint   triangleCount;
    uint   partnerFirst;  // its parent's partner records: the first (from partnerBase), how many
    uint   partnerCount;
    uint   piece;         // bits 0..1 log2 M, 2..4 its cell's i, 5..7 j, PIECE_*, 16..23 the patch's piece-corner mip
    uint3  pieceF;        // per edge of the piece inside the patch its factor
    uint3  pieceMip;      // ...and mip
};

struct Patch
{
    uint   parent;
    uint3  corners;
    float2 bary[3];
    uint   flags;
    uint   pointMips;
    uint3  points;
    uint   trim;          // bytes from the mesh's corner 0 to its parent's trim lines: a count, then per line 4 corner ids
};

#define TRIM_NONE 0xFFFFFFFFu

struct CornerData
{
    float3 p;
    float3 n;
    float2 uv;
};

struct Point
{
    float3 p;
    float2 bary;
};

static Job job;
static Patch patch;
static CornerData c0, c1, c2;   // the parent's corners
static uint2 q0, q1, q2;        // the piece's corners in the patch's grid of M segments a side (1 / M)
static uint  pieces;            // M

Job LoadJob(uint index)
{
    const uint at = index * JOB_BYTES;
    const uint4 a = jobs.Load4(at), b = jobs.Load4(at + 16u), c = jobs.Load4(at + 32u), d = jobs.Load4(at + 48u);
    const uint3 e = jobs.Load3(at + 64u);
    Job j;
    j.patchAt = a.x;
    j.cornerBase = a.y;
    j.scale = asfloat(a.z);
    j.floorHeight = asfloat(a.w);
    j.texture = b.x;
    j.n = 1u << (b.y & 31u);
    j.f = uint3(1u << ((b.y >> 5) & 31u), 1u << ((b.y >> 10) & 31u), 1u << ((b.y >> 15) & 31u));
    j.interiorMip = b.z & 0xFFu;
    j.edgeMip = uint3((b.z >> 8) & 0xFFu, (b.z >> 16) & 0xFFu, b.z >> 24);
    j.vertexOut = b.w;
    j.firstVertex = c.x;
    j.indexOut = c.y;
    j.parentOut = c.z;
    j.vertexCount = c.w;
    j.triangleCount = d.x;
    j.partnerFirst = d.y;
    j.partnerCount = min(d.z, MAX_PARTNERS);
    j.piece = d.w;
    j.pieceF = uint3(1u << (e.x & 31u), 1u << ((e.x >> 5) & 31u), 1u << ((e.x >> 10) & 31u));
    j.pieceMip = uint3(e.y & 0xFFu, (e.y >> 8) & 0xFFu, (e.y >> 16) & 0xFFu);
    return j;
}

Patch LoadPatch(uint at)
{
    const uint4 a = vgData.Load4(at), b = vgData.Load4(at + 16u), c = vgData.Load4(at + 32u), d = vgData.Load4(at + 48u);
    Patch p;
    p.parent = a.x;
    p.corners = a.yzw;
    p.bary[0] = asfloat(b.xy);
    p.bary[1] = asfloat(b.zw);
    p.bary[2] = asfloat(c.xy);
    p.flags = c.z;
    p.pointMips = c.w;
    p.points = d.xyz;
    p.trim = d.w;
    return p;
}

CornerData LoadCorner(uint id)
{
    const uint at = job.cornerBase + id * 32u;
    const uint4 a = vgData.Load4(at), b = vgData.Load4(at + 16u);
    CornerData c;
    c.p = asfloat(a.xyz);
    c.n = asfloat(uint3(a.w, b.xy));
    c.uv = asfloat(b.zw);
    return c;
}

CornerData CornerOf(uint k)
{
    if (k == 0u)
        return c0;
    if (k == 1u)
        return c1;
    return c2;
}

uint CornerId(uint k)
{
    return k == 0u ? patch.corners.x : k == 1u ? patch.corners.y : patch.corners.z;
}

float Height(float2 uv, uint mip, uint mode)
{
    if (mode == HEIGHT_ZERO || (patch.flags & PATCH_FLAT) != 0u)
        return 0.0;
    if (mode == HEIGHT_FLOOR)
        return job.floorHeight;
    return textures[NonUniformResourceIndex(job.texture)].SampleLevel(linearWrap, uv, float(mip)).r;
}

float3 UnitNormal(float3 n)
{
    const float l = length(n);
    return l > 1e-12 ? n / l : 0.0;
}

bool Bulges(uint parentEdge)
{
    return (patch.flags & (PATCH_SMOOTH_EDGE << parentEdge)) != 0u;
}

// The control point of the edge a -> b next to a (PN): on the line, or pulled to a's tangent plane
float3 Control(CornerData a, CornerData b, bool bulge)
{
    const float3 na = UnitNormal(a.n);
    return bulge ? (2.0 * a.p + b.p - dot(b.p - a.p, na) * na) / 3.0 : (2.0 * a.p + b.p) / 3.0;
}

// A point along the parent's edge from its lower corner lo to hi, tau of the way: the same from both triangles on it
float3 EdgeBase(CornerData lo, CornerData hi, float tau, bool bulge, out float3 n, out float2 uv)
{
    const float s = 1.0 - tau;
    n = lo.n * s + hi.n * tau;
    uv = lo.uv * s + hi.uv * tau;
    if (!bulge)
        return lo.p * s + hi.p * tau;
    const float3 a = Control(lo, hi, true), b = Control(hi, lo, true);
    return lo.p * (s * s * s) + a * (3.0 * s * s * tau) + b * (3.0 * s * tau * tau) + hi.p * (tau * tau * tau);
}

// A point inside the parent, its barycentrics 1 and 2
float3 InteriorBase(float2 b, out float3 n, out float2 uv)
{
    const float w = 1.0 - b.x - b.y, u = b.x, v = b.y;
    n = c0.n * w + c1.n * u + c2.n * v;
    uv = c0.uv * w + c1.uv * u + c2.uv * v;
    if ((patch.flags & (7u * PATCH_SMOOTH_EDGE)) == 0u || (patch.flags & PATCH_FLAT) != 0u)
        return c0.p * w + c1.p * u + c2.p * v;
    const float3 b210 = Control(c0, c1, Bulges(0u)), b120 = Control(c1, c0, Bulges(0u));
    const float3 b021 = Control(c1, c2, Bulges(1u)), b012 = Control(c2, c1, Bulges(1u));
    const float3 b102 = Control(c2, c0, Bulges(2u)), b201 = Control(c0, c2, Bulges(2u));
    const float3 e = (b210 + b120 + b021 + b012 + b102 + b201) / 6.0;
    const float3 m = (c0.p + c1.p + c2.p) / 3.0;
    const float3 b111 = e + (e - m) * 0.5;
    return c0.p * (w * w * w) + c1.p * (u * u * u) + c2.p * (v * v * v) +
           b210 * (3.0 * w * w * u) + b120 * (3.0 * w * u * u) + b201 * (3.0 * w * w * v) +
           b021 * (3.0 * u * u * v) + b102 * (3.0 * w * v * v) + b012 * (3.0 * u * v * v) + b111 * (6.0 * w * u * v);
}

// As Trim's lines, for the outside corners with another mesh (the job's partner records with PARTNER_CORNER): the
// other mesh's relief along the corner (its map, its displacement a texel of height in this mesh's units, its floor)
float3 PartnerTrim(float3 base, float3 own, float3 q, uint mip)
{
    [loop]
    for (uint i = 0u; i < job.partnerCount; ++i)
    {
        const uint at = partnerBase + (job.partnerFirst + i) * PARTNER_BYTES;
        const uint4 e = jobs.Load4(at + 64u);
        if ((e.z & PARTNER_CORNER) == 0u)
            continue;
        const float3 a = asfloat(vgData.Load3(job.cornerBase + e.x * 32u));
        const float3 ab = asfloat(vgData.Load3(job.cornerBase + e.y * 32u)) - a;
        const float tau = saturate(dot(base - a, ab) / max(dot(ab, ab), 1e-20));
        const uint4 r = jobs.Load4(at);
        const float tau0 = asfloat(r.x), tau1 = asfloat(r.y);
        if (tau < tau0 - 1e-4 || tau > tau1 + 1e-4)
            continue;
        const float w = tau1 > tau0 ? saturate((tau - tau0) / (tau1 - tau0)) : 0.0;
        const float4 b = asfloat(jobs.Load4(at + 16u)), c = asfloat(jobs.Load4(at + 32u)), d = asfloat(jobs.Load4(at + 48u));
        const float3 raw = lerp(b.xyz, c.xyz, w);
        const float len = length(raw);
        if (!(len > 1e-9))
            continue;
        const float3 n = raw / len;
        const float3 edge = a + ab * tau;
        const float depth = abs(c.w) * len;
        const float sine = length(cross(UnitNormal(own), n));
        if (dot(base - edge, n) > 0.01 * depth || length(base - edge) > depth / max(sine, 0.25) + 1e-4)
            continue;
        const float s = dot(q - edge, n);
        if (!(s > c.w * len))
            continue;
        const float h = textures[NonUniformResourceIndex(r.w)].SampleLevel(linearWrap, lerp(d.xy, d.zw, w), clamp(float(mip) + b.w, 0.0, 15.0)).r * len;
        if (s > h)
            q -= n * (s - h);
    }
    return q;
}

// The point q (displaced from base along own) taken back onto each outside corner's other face where it stands out of
// that face's solid: above its relief at the edge's nearest point, along its normal there (the bake's TrimLine). Only near
// the corner: its base on the solid's side of the other face's plane (a face across an opening, a window's far side, lies
// beyond the plane of the near reveal) and no further from the edge than the relief reaches there (depth / sin of the angle)
float3 Trim(float3 base, float3 own, float3 q, uint mip)
{
    if ((diceFlags & DICE_CORNERS) == 0u || (patch.flags & PATCH_FLAT) != 0u)
        return q;
    q = PartnerTrim(base, own, q, mip);
    if (patch.trim == TRIM_NONE)
        return q;
    const uint at = job.cornerBase + patch.trim;
    const uint lines = min(vgData.Load(at), 4u);
    for (uint i = 0u; i < lines; ++i)
    {
        const uint4 ids = vgData.Load4(at + 4u + i * 16u);
        const float3 a = asfloat(vgData.Load3(job.cornerBase + ids.x * 32u));
        const float3 ab = asfloat(vgData.Load3(job.cornerBase + ids.y * 32u)) - a;
        const float tau = saturate(dot(base - a, ab) / max(dot(ab, ab), 1e-20));
        const CornerData oa = LoadCorner(ids.z), ob = LoadCorner(ids.w);
        const float3 raw = lerp(oa.n, ob.n, tau);
        const float len = length(raw);
        if (!(len > 1e-6))
            continue;
        const float3 n = raw / len;
        const float3 e = a + ab * tau;
        const float depth = abs(job.floorHeight * job.scale) * len;
        const float sine = length(cross(UnitNormal(own), n));
        if (dot(base - e, n) > 0.01 * depth || length(base - e) > depth / max(sine, 0.25) + 1e-4)
            continue;
        const float s = dot(q - e, n);
        // Below the other face's floor no relief of it reaches the point
        if (!(s > job.floorHeight * job.scale * len))
            continue;
        const float h = textures[NonUniformResourceIndex(job.texture)].SampleLevel(linearWrap, lerp(oa.uv, ob.uv, tau), float(mip)).r *
            job.scale * len;
        if (s > h)
            q -= n * (s - h);
    }
    return q;
}

// The other face's point at the parent's edge k, tau of the way from its lower corner: its relief there (along its normals),
// taken back onto this face's relief where it stands out of it (as that face's own Trim does); the edge itself when the
// bake left no line for it
float3 Bridge(uint k, float tau, uint mip)
{
    const uint a = k, b = (k + 1u) % 3u;
    const bool aLow = CornerId(a) < CornerId(b);
    const uint loId = CornerId(aLow ? a : b), hiId = CornerId(aLow ? b : a);
    const CornerData lo = CornerOf(aLow ? a : b), hi = CornerOf(aLow ? b : a);
    const float3 base = lerp(lo.p, hi.p, tau);
    if (patch.trim == TRIM_NONE)
        return base;
    const uint at = job.cornerBase + patch.trim;
    const uint lines = min(vgData.Load(at), 4u);
    uint otherLo = 0xFFFFFFFFu, otherHi = 0u;
    for (uint i = 0u; i < lines; ++i)
    {
        const uint4 ids = vgData.Load4(at + 4u + i * 16u);
        if (ids.x == loId && ids.y == hiId)
        {
            otherLo = ids.z;
            otherHi = ids.w;
        }
        else if (ids.x == hiId && ids.y == loId)
        {
            otherLo = ids.w;
            otherHi = ids.z;
        }
    }
    if (otherLo == 0xFFFFFFFFu)
        return base;
    const CornerData olo = LoadCorner(otherLo), ohi = LoadCorner(otherHi);
    float3 q = base + lerp(olo.n, ohi.n, tau) *
        (textures[NonUniformResourceIndex(job.texture)].SampleLevel(linearWrap, lerp(olo.uv, ohi.uv, tau), float(mip)).r * job.scale);
    if ((diceFlags & DICE_CORNERS) != 0u)
    {
        const float3 raw = lerp(lo.n, hi.n, tau);
        const float len = length(raw);
        if (len > 1e-6)
        {
            const float3 n = raw / len;
            const float s = dot(q - base, n);
            const float h = textures[NonUniformResourceIndex(job.texture)].SampleLevel(linearWrap, lerp(lo.uv, hi.uv, tau), float(mip)).r *
                job.scale * len;
            if (s > h)
                q -= n * (s - h);
        }
    }
    return q;
}

// The other relief's point at the parent's edge k, tau of the way from its lower corner, from the job's partner records
// (a record: the stretch tau0..tau1 of the edge it covers, the edge, the other relief's map; at both ends its displacement
// a texel of height in this mesh's object units, the mip bias to its map's texels, its map coordinates), taken back onto
// this face's relief where it stands out of it. The strip from `top` goes a quarter on past it and a tenth of the relief's
// depth down: the other side's border is diced at its own points, so the two overlap inside the solid instead of meeting
// edge to edge (pinholes). False where no record covers the point
bool Partner(uint k, float tau, uint mip, float3 top, out float3 q)
{
    q = 0.0;
    [loop]
    for (uint i = 0u; i < job.partnerCount; ++i)
    {
        const uint at = partnerBase + (job.partnerFirst + i) * PARTNER_BYTES;
        const uint4 a = jobs.Load4(at);
        const float tau0 = asfloat(a.x), tau1 = asfloat(a.y);
        if (a.z != k || tau < tau0 - 1e-4 || tau > tau1 + 1e-4 || (jobs.Load(at + 72u) & PARTNER_STRIP) == 0u)
            continue;
        const float4 b = asfloat(jobs.Load4(at + 16u)), c = asfloat(jobs.Load4(at + 32u)), d = asfloat(jobs.Load4(at + 48u));
        const float w = tau1 > tau0 ? saturate((tau - tau0) / (tau1 - tau0)) : 0.0;
        const float otherMip = clamp(float(mip) + b.w, 0.0, 15.0);
        const float h = textures[NonUniformResourceIndex(a.w)].SampleLevel(linearWrap, lerp(d.xy, d.zw, w), otherMip).r;
        const uint ea = k, eb = (k + 1u) % 3u;
        const bool aLow = CornerId(ea) < CornerId(eb);
        const CornerData lo = CornerOf(aLow ? ea : eb), hi = CornerOf(aLow ? eb : ea);
        const float3 base = lerp(lo.p, hi.p, tau);
        q = base + lerp(b.xyz, c.xyz, w) * h;
        const float3 raw = lerp(lo.n, hi.n, tau);
        const float len = length(raw);
        if (len > 1e-6)
        {
            const float3 n = raw / len;
            const float s = dot(q - base, n);
            const float own = textures[NonUniformResourceIndex(job.texture)].SampleLevel(linearWrap, lerp(lo.uv, hi.uv, tau), float(mip)).r *
                job.scale * len;
            if (s > own)
                q -= n * (s - own);
            q += (q - top) * 0.25 - n * (0.1 * abs(job.floorHeight * job.scale) * len);
        }
        return true;
    }
    return false;
}

float3 Displace(float3 base, float3 n, float2 uv, uint mip, uint mode)
{
    return Trim(base, n, base + n * (Height(uv, mip, mode) * job.scale), mip);
}

// The weights of the parent's edge k's ends (k, k + 1) at barycentrics b, and how far along it from its lower corner
float TauOf(float2 b, uint k)
{
    const float b0 = 1.0 - b.x - b.y;
    const float wa = k == 0u ? b0 : k == 1u ? b.x : b.y;
    const float wb = k == 0u ? b.x : k == 1u ? b.y : b0;
    return CornerId(k) < CornerId((k + 1u) % 3u) ? wb : wa;
}

float3 AlongParentEdge(uint k, float tau, uint mip, uint mode)
{
    const uint a = k, b = (k + 1u) % 3u;
    const bool aLow = CornerId(a) < CornerId(b);
    const CornerData lo = CornerOf(aLow ? a : b), hi = CornerOf(aLow ? b : a);
    float3 n;
    float2 uv;
    const float3 base = EdgeBase(lo, hi, tau, Bulges(k), n, uv);
    return Displace(base, n, uv, mip, mode);
}

float3 Inside(float2 b, uint mip, uint mode)
{
    float3 n;
    float2 uv;
    const float3 base = InteriorBase(b, n, uv);
    return Displace(base, n, uv, mip, mode);
}

// The patch's corner k
Point PatchCorner(uint k, uint mode)
{
    const float2 b = patch.bary[k];
    const uint mip = (patch.pointMips >> (8u * k)) & 0xFFu;
    const float b0 = 1.0 - b.x - b.y;
    Point o;
    o.bary = b;
    if (b.x == 0.0 && b.y == 0.0)
        o.p = Displace(c0.p, c0.n, c0.uv, mip, mode);
    else if (b.x == 1.0 && b.y == 0.0)
        o.p = Displace(c1.p, c1.n, c1.uv, mip, mode);
    else if (b.x == 0.0 && b.y == 1.0)
        o.p = Displace(c2.p, c2.n, c2.uv, mip, mode);
    else if (b.y == 0.0)
        o.p = AlongParentEdge(0u, TauOf(b, 0u), mip, mode);
    else if (b0 == 0.0)
        o.p = AlongParentEdge(1u, TauOf(b, 1u), mip, mode);
    else if (b.x == 0.0)
        o.p = AlongParentEdge(2u, TauOf(b, 2u), mip, mode);
    else
        o.p = Inside(b, mip, mode);
    return o;
}

uint PointId(uint k)
{
    return k == 0u ? patch.points.x : k == 1u ? patch.points.y : patch.points.z;
}

uint EdgeFactor(uint e)
{
    return e == 0u ? job.f.x : e == 1u ? job.f.y : job.f.z;
}

uint EdgeMip(uint e)
{
    return e == 0u ? job.edgeMip.x : e == 1u ? job.edgeMip.y : job.edgeMip.z;
}

// The point s of the way along the patch's edge e (from its corner e), s one of the edge's own points (k / f)
Point PatchEdge(uint e, float s, uint mode)
{
    if (s <= 0.0)
        return PatchCorner(e, mode);
    if (s >= 1.0)
        return PatchCorner((e + 1u) % 3u, mode);
    const uint a = e, b = (e + 1u) % 3u;
    const bool aLow = PointId(a) < PointId(b);
    const uint lo = aLow ? a : b, hi = aLow ? b : a;
    const float t = aLow ? s : 1.0 - s;
    const float2 bl = patch.bary[lo], bh = patch.bary[hi];
    Point o;
    o.bary = bl * (1.0 - t) + bh * t;
    const uint k = (patch.flags >> (PATCH_BASE_EDGE_SHIFT + 2u * e)) & 3u;
    if (k < 3u)
        o.p = AlongParentEdge(k, TauOf(bl, k) * (1.0 - t) + TauOf(bh, k) * t, EdgeMip(e), mode);
    else
        o.p = Inside(o.bary, EdgeMip(e), mode);
    return o;
}

float Snap(float s, uint f)
{
    return floor(s * float(f) + 0.5) / float(f);
}

// Which point of the patch a grid point is, worked out before it is displaced: its corner k, the point s of the way
// along its edge k, or inside it at barycentrics `bary` with `mip`. One call evaluates it (Evaluate): each call of the
// displacement inlines all of it (Trim, the partners), so there is one.
struct Where
{
    uint   kind;   // WHERE_*
    uint   k;
    float  s;
    float2 bary;
    uint   mip;
};

#define WHERE_CORNER 0u
#define WHERE_EDGE   1u
#define WHERE_INSIDE 2u

Where InsideAt(float2 uv, uint mip)
{
    Where w;
    w.kind = WHERE_INSIDE;
    w.k = 0u;
    w.s = 0.0;
    w.bary = patch.bary[0] * (1.0 - uv.x - uv.y) + patch.bary[1] * uv.x + patch.bary[2] * uv.y;
    w.mip = mip;
    return w;
}

// The patch's point at (x, y) / d of the way along its edges 0 and 2 (from its corner 0): its corner, a point of its
// edge, or inside it with `mip`
Where PatchWhere(uint2 xy, uint d, uint mip)
{
    Where w;
    w.kind = WHERE_CORNER;
    w.s = 0.0;
    w.bary = 0.0;
    w.mip = mip;
    const float inv = 1.0 / float(d);
    if (xy.x == 0u && xy.y == 0u)
        w.k = 0u;
    else if (xy.x == d && xy.y == 0u)
        w.k = 1u;
    else if (xy.x == 0u && xy.y == d)
        w.k = 2u;
    else if (xy.y == 0u)
    {
        w.kind = WHERE_EDGE;
        w.k = 0u;
        w.s = Snap(float(xy.x) * inv, job.f.x);
    }
    else if (xy.x + xy.y == d)
    {
        w.kind = WHERE_EDGE;
        w.k = 1u;
        w.s = Snap(float(xy.y) * inv, job.f.y);
    }
    else if (xy.x == 0u)
    {
        w.kind = WHERE_EDGE;
        w.k = 2u;
        w.s = Snap(float(d - xy.y) * inv, job.f.z);
    }
    else
        w = InsideAt(float2(xy) * inv, mip);
    return w;
}

uint2 PieceCorner(uint k)
{
    return k == 0u ? q0 : k == 1u ? q1 : q2;
}

// The piece's corner k: the patch's corner or edge point, or inside it with the patch's piece-corner mip
Where PieceCornerWhere(uint k)
{
    return PatchWhere(PieceCorner(k), pieces, (job.piece >> 16) & 0xFFu);
}

// The piece's edge e (from its corner e) lies on the patch's edge
bool OnPatchEdge(uint2 a, uint2 b)
{
    return (a.y == 0u && b.y == 0u) || (a.x + a.y == pieces && b.x + b.y == pieces) || (a.x == 0u && b.x == 0u);
}

// The point `step` of n along the piece's edge e from its corner e: the patch edge's point where it lies on one; else the
// edge's own: of its factor's points the nearest, counted from its lower end (the same from both pieces on it)
Where PieceEdgeWhere(uint e, uint step, uint n)
{
    const uint e1 = (e + 1u) % 3u;
    const uint2 a = PieceCorner(e), b = PieceCorner(e1);
    if (OnPatchEdge(a, b))
        return PatchWhere(a * (n - step) + b * step, pieces * n, 0u);
    const bool aLow = a.y * 16u + a.x < b.y * 16u + b.x;
    const uint f = e == 0u ? job.pieceF.x : e == 1u ? job.pieceF.y : job.pieceF.z;
    const float s = float(step) / float(n);
    const float t = Snap(aLow ? s : 1.0 - s, f);
    if (t <= 0.0)
        return PieceCornerWhere(aLow ? e : e1);
    if (t >= 1.0)
        return PieceCornerWhere(aLow ? e1 : e);
    const float2 lo = float2(aLow ? a : b), hi = float2(aLow ? b : a);
    return InsideAt((lo + (hi - lo) * t) / float(pieces), e == 0u ? job.pieceMip.x : e == 1u ? job.pieceMip.y : job.pieceMip.z);
}

Where GridWhere(uint i, uint j)
{
    const uint n = job.n;
    if (i == 0u && j == 0u)
        return PieceCornerWhere(0u);
    if (i == n && j == 0u)
        return PieceCornerWhere(1u);
    if (i == 0u && j == n)
        return PieceCornerWhere(2u);
    if (j == 0u)
        return PieceEdgeWhere(0u, i, n);
    if (i + j == n)
        return PieceEdgeWhere(1u, j, n);
    if (i == 0u)
        return PieceEdgeWhere(2u, n - j, n);
    return PatchWhere(q0 * (n - i - j) + q1 * i + q2 * j, pieces * n, job.interiorMip);
}

Point Evaluate(Where w, uint mode)
{
    if (w.kind == WHERE_CORNER)
        return PatchCorner(w.k, mode);
    if (w.kind == WHERE_EDGE)
        return PatchEdge(w.k, w.s, mode);
    Point o;
    o.bary = w.bary;
    o.p = Inside(w.bary, w.mip, mode);
    return o;
}

uint GridVertices()
{
    return (job.piece & PIECE_NO_GRID) != 0u ? 0u : (job.n + 1u) * (job.n + 2u) / 2u;
}

uint GridTriangles()
{
    return (job.piece & PIECE_NO_GRID) != 0u ? 0u : job.n * job.n;
}

bool Curtain(uint e)
{
    return (patch.flags & (PATCH_CURTAIN << e)) != 0u && (patch.flags & PATCH_FLAT) == 0u && (job.piece & PIECE_NO_CURTAIN) == 0u;
}

void Begin(uint3 group, uint lane, out uint item, out bool valid)
{
    const uint2 entry = jobs.Load2(mapOffset + group.x * 8u);
    job = LoadJob(entry.x);
    patch = LoadPatch(job.patchAt);
    c0 = LoadCorner(patch.corners.x);
    c1 = LoadCorner(patch.corners.y);
    c2 = LoadCorner(patch.corners.z);
    // The piece: cell (i, j) of the patch's grid of M a side, its first triangle or its second
    pieces = 1u << (job.piece & 3u);
    const uint2 cell = uint2((job.piece >> 2) & 7u, (job.piece >> 5) & 7u);
    if ((job.piece & PIECE_DOWN) == 0u)
    {
        q0 = cell;
        q1 = cell + uint2(1u, 0u);
        q2 = cell + uint2(0u, 1u);
    }
    else
    {
        q0 = cell + uint2(1u, 1u);
        q1 = cell + uint2(0u, 1u);
        q2 = cell + uint2(1u, 0u);
    }
    item = entry.y + lane;
    valid = group.x < groupCount;
}

[RootSignature(VG_RS)]
[numthreads(64, 1, 1)]
void VerticesCS(uint3 group : SV_GroupID, uint lane : SV_GroupIndex)
{
    uint k;
    bool valid;
    Begin(group, lane, k, valid);
    if (!valid || k >= job.vertexCount)
        return;
    Point o;
    const uint grid = GridVertices();
    if (k < grid)
    {
        // Row j holds n + 1 - j vertices from j (2n + 3 - j) / 2
        const float a = float(2u * job.n + 3u);
        uint j = uint(max(floor((a - sqrt(max(a * a - 8.0 * float(k), 0.0))) * 0.5), 0.0));
        while (j > 0u && j * (2u * job.n + 3u - j) / 2u > k)
            --j;
        while ((j + 1u) * (2u * job.n + 2u - j) / 2u <= k)
            ++j;
        const uint i = k - j * (2u * job.n + 3u - j) / 2u;
        o = Evaluate(GridWhere(i, j), HEIGHT_SAMPLED);
    }
    else
    {
        // A curtain's: per segment end its top then its bottom
        uint rest = k - grid;
        o.p = 0.0;
        o.bary = 0.0;
        [unroll]
        for (uint e = 0u; e < 3u; ++e)
        {
            if (!Curtain(e))
                continue;
            const uint f = EdgeFactor(e);
            const uint count = 2u * (f + 1u);
            if (rest < count)
            {
                const float s = float(rest >> 1) / float(f);
                const bool bottom = (rest & 1u) != 0u;
                const uint k = (patch.flags >> (PATCH_BASE_EDGE_SHIFT + 2u * e)) & 3u;
                // Another relief along the edge: a joining strip from the border to it
                if (k < 3u && job.partnerCount != 0u)
                {
                    o = PatchEdge(e, s, HEIGHT_SAMPLED);
                    float3 q;
                    if (Partner(k, TauOf(o.bary, k), EdgeMip(e), o.p, q))
                    {
                        if (bottom)
                            o.p = q;
                        break;
                    }
                }
                const uint top = (patch.flags & (PATCH_CURTAIN_FLAT << e)) != 0u ? HEIGHT_ZERO : HEIGHT_SAMPLED;
                const bool bridge = (patch.flags & (PATCH_BRIDGE << e)) != 0u;
                o = PatchEdge(e, s, !bottom ? top : bridge ? HEIGHT_SAMPLED : HEIGHT_FLOOR);
                if (bottom && bridge && k < 3u)
                    o.p = Bridge(k, TauOf(o.bary, k), EdgeMip(e));
                break;
            }
            rest -= count;
        }
    }
    const uint at = job.vertexOut + k * VG_VERTEX_BYTES;
    arenaVertices.Store3(at, asuint(o.p));
    arenaVertices.Store2(at + 12u, asuint(o.bary));
}

uint GridIndex(uint i, uint j)
{
    return j * (2u * job.n + 3u - j) / 2u + i;
}

[RootSignature(VG_RS)]
[numthreads(64, 1, 1)]
void TrianglesCS(uint3 group : SV_GroupID, uint lane : SV_GroupIndex)
{
    uint k;
    bool valid;
    Begin(group, lane, k, valid);
    if (!valid || k >= job.triangleCount)
        return;
    const uint n = job.n;
    uint3 tri = 0u;
    if (k < GridTriangles())
    {
        // Row j holds 2 (n - j) - 1 triangles from 2 n j - j^2: up and down in turn
        uint j = uint(max(floor(float(n) - sqrt(max(float(n) * float(n) - float(k), 0.0))), 0.0));
        while (j > 0u && 2u * n * j - j * j > k)
            --j;
        while (j + 1u < n && 2u * n * (j + 1u) - (j + 1u) * (j + 1u) <= k)
            ++j;
        const uint r = k - (2u * n * j - j * j);
        const uint i = r >> 1;
        tri = (r & 1u) == 0u ? uint3(GridIndex(i, j), GridIndex(i + 1u, j), GridIndex(i, j + 1u))
                             : uint3(GridIndex(i + 1u, j), GridIndex(i + 1u, j + 1u), GridIndex(i, j + 1u));
    }
    else
    {
        uint rest = k - GridTriangles();
        uint base = GridVertices();
        [unroll]
        for (uint e = 0u; e < 3u; ++e)
        {
            if (!Curtain(e))
                continue;
            const uint f = EdgeFactor(e);
            if (rest < 2u * f)
            {
                const uint q = rest >> 1;
                const uint top0 = base + 2u * q, bottom0 = top0 + 1u, top1 = top0 + 2u, bottom1 = top0 + 3u;
                tri = (rest & 1u) == 0u ? uint3(top0, top1, bottom0) : uint3(top1, bottom1, bottom0);
                break;
            }
            rest -= 2u * f;
            base += 2u * (f + 1u);
        }
    }
    arenaIndices.Store3((job.indexOut + k * 3u) * 4u, tri + job.firstVertex);
    arenaIndices.Store((job.parentOut + k) * 4u, patch.parent);
}
