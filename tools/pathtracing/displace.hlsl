// Real relief (Graphics.PathTracingDisplacement, relief.hlsli): a static mesh whose normal map has depth is traced as
// that relief. Its triangles go into the acceleration structure as boxes (procedural primitives), each holding the relief
// over it, and the rays find the relief in them. Per mesh, once, into its block of the vertex arena: a header (the
// object units per texel of its relief map, times the relief's depth; those units; its triangles; the lowest height), a
// box per triangle (D3D12_RAYTRACING_AABB), per triangle its seams, then per triangle a seam line through each corner
// (CornersCS). Where triangles do not share an edge smoothly (a seam of the texture or of the normals, an open border, a
// hard corner) the relief fades to the surface: the passes below find those edges by their positions.
//   ScaleCS:     the object units per texel of the relief map over the whole mesh (one group), into the header
//   ClearCS:     the edge and corner tables, the seams
//   InsertCS:    each triangle edge into the edge table, by its two end positions
//   ClassifyCS:  an edge no other triangle shares with the same normals and texture coordinates at its ends, or that a
//                stretched triangle has (Stretched), is a seam: its triangle's bit, its ends into the corner table
//   CornersCS:   a triangle's corners that stand on a seam, and per corner a seam line through it: its own seam edges
//                and its smooth neighbours'; a stretched triangle flat
//   BoundsCS:    each triangle's box: its corners from the surface down to the lowest height along their normals
//   LinkCS:      each open edge (a seam) into the level's link table, in world space: where another mesh's open edge
//                continues the same surface (the same corners, relief map, facing, texture coordinates and scale), both
//                are marked continued (RELIEF_CONTINUED): the game draws one surface in several draws, and a ray in a
//                hollow at the split goes on into the other's relief instead of meeting a cut face (relief.hlsli)
//   LinkClearCS: the link table, at a level's first relief

#define RS "RootConstants(num32BitConstants=36, b0), UAV(u0), UAV(u1), UAV(u2), UAV(u3)"

cbuffer Displace : register(b0)
{
    uint   baseVertex;      // the mesh's vertex 0 in the vertex arena
    uint   baseIndex;       // its first index in the index arena (indices are relative to baseVertex)
    uint   triangles;
    uint   threadBase;      // the first thread of this dispatch: big meshes take several (DisplaceDispatch)
    uint   edgeMask;        // edge table entries - 1 (a power of two)
    uint   cornerMask;      // corner table entries - 1
    uint   cornerOffset;    // bytes into the scratch buffer: the corner table
    uint   packedNormal;    // the mesh carries a vertex colour: its normal packed, the colour beside it (gather.hlsl)
    uint   block;           // bytes into the vertex arena: the mesh's header, boxes, seams
    uint   texWidth;        // the relief map's size
    uint   texHeight;
    float  floorHeight;     // its lowest height, texels (0 at the top)
    float  depth;           // the relief's depth, times the normal map's
    uint   mapSlot;         // the relief map's texture slot: meshes continue each other only with the same map
    uint   linkMask;        // link table entries - 1 (a power of two)
    uint   pad0;
    float4 rowU;            // the normal map's texture coordinates from the vertex's (InstanceRecord::normalUvRowU/V)
    float4 rowV;
    float4 world0;          // the instance's object to world rows (x, y, z of a point: dot(row, float4(p, 1)))
    float4 world1;
    float4 world2;
};

RWByteAddressBuffer arenaVertices : register(u0);
RWByteAddressBuffer arenaIndices  : register(u1);
RWByteAddressBuffer scratch       : register(u2);   // edge table from 0, then the corner table
RWByteAddressBuffer links         : register(u3);   // the level's open edges (LinkCS), LINK_BYTES each

#define VERTEX_STRIDE 32
#define PROBES 64
#define HEADER_BYTES 16u
#define BOX_BYTES 24u

uint SeamsAt()
{
    return block + HEADER_BYTES + triangles * BOX_BYTES;
}

// Per triangle after the seams: per corner a seam line through it (CornersCS), 3 words
uint LinesAt()
{
    return SeamsAt() + triangles * 4u;
}

struct Corner
{
    float3 position;
    float3 normal;
    float2 uv;
    float4 colour;   // with packedNormal
};

uint Hash(uint x)
{
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return x;
}

uint HashPosition(float3 p)
{
    const uint3 b = asuint(p);
    return Hash(b.x ^ Hash(b.y ^ Hash(b.z)));
}

uint3 TriangleCorners(uint t)
{
    return arenaIndices.Load3((baseIndex + t * 3u) * 4u) + baseVertex;
}

float3 CornerPosition(uint3 corners, uint i)
{
    return asfloat(arenaVertices.Load3((i == 0u ? corners.x : i == 1u ? corners.y : corners.z) * VERTEX_STRIDE));
}

// As gather.hlsl PackNormal and pt_shared.hlsli UnpackNormal have it
float3 UnpackNormal(uint p)
{
    if (p == 0x80008000u)
        return 0;
    const float2 e = float2(int(p << 16) >> 16, int(p) >> 16) / 32767.0;
    float3 n = float3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0)
        n.xy = (1.0 - abs(n.yx)) * select(n.xy >= 0.0, 1.0, -1.0);
    return normalize(n);
}

uint PackNormal(float3 n)
{
    if (dot(n, n) < 1e-8)
        return 0x80008000u;
    n /= abs(n.x) + abs(n.y) + abs(n.z);
    float2 e = n.xy;
    if (n.z < 0.0)
        e = (1.0 - abs(n.yx)) * select(n.xy >= 0.0, 1.0, -1.0);
    const int2 q = int2(round(clamp(e, -1.0, 1.0) * 32767.0));
    return (uint(q.x) & 0xFFFFu) | (uint(q.y) << 16);
}

Corner LoadCorner(uint vertex)
{
    Corner c;
    const uint at = vertex * VERTEX_STRIDE;
    c.position = asfloat(arenaVertices.Load3(at));
    if (packedNormal != 0u)
    {
        const uint2 words = arenaVertices.Load2(at + 12u);
        c.normal = UnpackNormal(words.x);
        c.colour = float4(words.y & 0xFF, (words.y >> 8) & 0xFF, (words.y >> 16) & 0xFF, words.y >> 24);
    }
    else
    {
        c.normal = asfloat(arenaVertices.Load3(at + 12u));
        c.colour = 0.0;
    }
    c.uv = asfloat(arenaVertices.Load2(at + 24u));
    return c;
}

// A mesh without vertex normals (the gather stores 0 where its draw has none: many of the game's static meshes) is
// displaced along its triangles' faces: cross(e2, e1), the side the game's own vertex normals lie on. Its relief has no
// other direction to go, and was flat. Faces that meet at an angle then share no normal: their edge is a seam.
float3 FaceNormal(uint t)
{
    const uint3 v = TriangleCorners(t);
    const float3 p0 = asfloat(arenaVertices.Load3(v.x * VERTEX_STRIDE));
    const float3 p1 = asfloat(arenaVertices.Load3(v.y * VERTEX_STRIDE));
    const float3 p2 = asfloat(arenaVertices.Load3(v.z * VERTEX_STRIDE));
    const float3 n = cross(p2 - p0, p1 - p0);
    return dot(n, n) > 1e-20 ? normalize(n) : 0.0;
}

// Corner vertex of triangle t, its normal the face's where the mesh has none
Corner TriangleCorner(uint t, uint vertex)
{
    Corner c = LoadCorner(vertex);
    if (dot(c.normal, c.normal) < 1e-6)
        c.normal = FaceNormal(t);
    return c;
}

// The direction from edge e of the triangle p0 p1 p2 into it, in its plane, unit
float3 Inward(float3 p0, float3 p1, float3 p2, uint e)
{
    const float3 a = e == 0u ? p0 : e == 1u ? p1 : p2, b = e == 0u ? p1 : e == 1u ? p2 : p0, c = e == 0u ? p2 : e == 1u ? p0 : p1;
    const float3 along = b - a;
    const float3 inward = (c - a) - along * (dot(c - a, along) / max(dot(along, along), 1e-30));
    return dot(inward, inward) > 1e-30 ? normalize(inward) : 0.0;
}

float2 ReliefUv(float2 uv)
{
    return float2(dot(float4(uv, 0.0, 1.0), rowU), dot(float4(uv, 0.0, 1.0), rowV));
}

// Whether a triangle's texels are narrower, along some direction, than RELIEF_STRETCH times less than the mesh's units
// per texel (the header's, ScaleCS): its heights would rise that much steeper there than its normal map slopes. It is
// traced flat (seam bit RELIEF_FLAT), and its neighbours' relief fades at the edges they share with it.
#define RELIEF_STRETCH 2.0
#define RELIEF_FLAT    64u
#define RELIEF_LINES   256u   // seam bits 8..10: corners v0..v2 carry a seam line (CornersCS)
#define RELIEF_CONTINUED 2048u // seam bits 11..13: edges e0..e2 open here, continued by another mesh (LinkCS)
#define RELIEF_CONCAVE 16384u  // seam bits 14..16: edges e0..e2 where another face meets this one in an inside corner
#define RELIEF_CONVEX  131072u // seam bits 17..19: edges e0..e2 where another face's relief meets this one in an outside corner

bool Stretched(uint t)
{
    const float unitsPerTexel = asfloat(arenaVertices.Load(block + 4u));
    const uint3 v = TriangleCorners(t);
    const Corner a = LoadCorner(v.x), b = LoadCorner(v.y), c = LoadCorner(v.z);
    const float2 size = float2(texWidth, texHeight);
    const float2 ta = ReliefUv(a.uv) * size, e1 = ReliefUv(b.uv) * size - ta, e2 = ReliefUv(c.uv) * size - ta;
    const float det = e1.x * e2.y - e2.x * e1.y;
    if (!(abs(det) > 1e-12))
        return true;
    // The object space a texel step along u and along v spans, and the narrower width of the texel they make
    const float3 E1 = b.position - a.position, E2 = c.position - a.position;
    const float3 u = (E1 * e2.y - E2 * e1.y) / det, w = (E2 * e1.x - E1 * e2.x) / det;
    const float uu = dot(u, u), uw = dot(u, w), ww = dot(w, w);
    const float spread = 0.5 * (uu - ww);
    const float narrow = sqrt(max(0.5 * (uu + ww) - sqrt(spread * spread + uw * uw), 0.0));
    return !(narrow * RELIEF_STRETCH >= unitsPerTexel);
}

// The edge's bit for how a face facing `other` meets this one along it at an angle: an inside corner, where `other` faces
// over this face (its inward), RELIEF_CONCAVE; an outside corner RELIEF_CONVEX; 0 where the two lie in one plane (a
// texture seam)
uint CornerKind(float3 facing, float3 other, float3 inward)
{
    if (!(dot(facing, other) < 0.999))
        return 0u;
    return dot(other, inward) > 1e-3 ? RELIEF_CONCAVE : RELIEF_CONVEX;
}

// The ends of a triangle's edge e: e0 v0-v1, e1 v1-v2, e2 v2-v0
void EdgeEnds(uint3 corners, uint e, out uint a, out uint b)
{
    a = e == 0u ? corners.x : e == 1u ? corners.y : corners.z;
    b = e == 0u ? corners.y : e == 1u ? corners.z : corners.x;
}

// ---- ClearCS: one thread per word of the tables and per triangle's seams

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void ClearCS(uint3 id : SV_DispatchThreadID)
{
    const uint i = id.x + threadBase;
    const uint tables = (edgeMask + 1u) + (cornerMask + 1u);
    if (i < tables)
        scratch.Store(i * 4u, 0u);
    else if (i < tables + triangles)
        arenaVertices.Store(SeamsAt() + (i - tables) * 4u, 0u);
}

// ---- InsertCS: one thread per triangle edge

uint EdgeSlot(float3 a, float3 b)
{
    return HashPosition(a) + HashPosition(b);   // the same either way round
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void InsertCS(uint3 id : SV_DispatchThreadID)
{
    const uint i = id.x + threadBase;
    if (i >= triangles * 3u)
        return;
    const uint t = i / 3u, e = i % 3u;
    uint a, b;
    EdgeEnds(TriangleCorners(t), e, a, b);
    const uint start = EdgeSlot(asfloat(arenaVertices.Load3(a * VERTEX_STRIDE)), asfloat(arenaVertices.Load3(b * VERTEX_STRIDE)));
    for (uint p = 0; p < PROBES; ++p)
    {
        uint previous;
        scratch.InterlockedCompareExchange(((start + p) & edgeMask) * 4u, 0u, i + 1u, previous);
        if (previous == 0u)
            return;
    }
}

// ---- ClassifyCS: one thread per triangle edge

bool SameCorner(Corner x, Corner y)
{
    return all(abs(x.normal - y.normal) < 1e-4) && all(abs(x.uv - y.uv) < 1e-6);
}

void PinCorner(float3 position)
{
    const uint key = HashPosition(position) | 1u;
    const uint start = key;
    for (uint i = 0; i < PROBES; ++i)
    {
        uint previous;
        scratch.InterlockedCompareExchange(cornerOffset + ((start + i) & cornerMask) * 4u, 0u, key, previous);
        if (previous == 0u || previous == key)
            return;
    }
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void ClassifyCS(uint3 id : SV_DispatchThreadID)
{
    const uint self = id.x + threadBase;
    if (self >= triangles * 3u)
        return;
    const uint t = self / 3u, e = self % 3u;
    uint a, b;
    EdgeEnds(TriangleCorners(t), e, a, b);
    const Corner ca = TriangleCorner(t, a), cb = TriangleCorner(t, b);
    const uint start = EdgeSlot(ca.position, cb.position);
    bool smooth = false;
    const bool flat = Stretched(t);
    for (uint i = 0; i < PROBES && !smooth && !flat; ++i)
    {
        const uint stored = scratch.Load(((start + i) & edgeMask) * 4u);
        if (stored == 0u)
            break;
        const uint other = stored - 1u;
        if (other == self)
            continue;
        uint oa, ob;
        EdgeEnds(TriangleCorners(other / 3u), other % 3u, oa, ob);
        const Corner coa = TriangleCorner(other / 3u, oa), cob = TriangleCorner(other / 3u, ob);
        bool joined = false;
        if (all(coa.position == ca.position) && all(cob.position == cb.position))
        {
            joined = true;
            smooth = SameCorner(coa, ca) && SameCorner(cob, cb);
        }
        else if (all(coa.position == cb.position) && all(cob.position == ca.position))
        {
            joined = true;
            smooth = SameCorner(coa, cb) && SameCorner(cob, ca);
        }
        smooth = smooth && !Stretched(other / 3u);
        // A face meeting this one at an angle: in an inside corner its cut face there is the whole solid, in an outside
        // corner with a face that has relief it has none (relief.hlsli ReliefCutFaces). A stretched neighbour is traced
        // flat: no relief of its own there.
        if (joined && !smooth)
        {
            const uint3 v = TriangleCorners(t);
            const float3 inward = Inward(CornerPosition(v, 0u), CornerPosition(v, 1u), CornerPosition(v, 2u), e);
            uint corner = CornerKind(FaceNormal(t), FaceNormal(other / 3u), inward);
            if (corner == RELIEF_CONVEX && Stretched(other / 3u))
                corner = 0u;
            if (corner != 0u)
                arenaVertices.InterlockedOr(SeamsAt() + t * 4u, corner << e);
        }
    }
    if (smooth)
        return;
    arenaVertices.InterlockedOr(SeamsAt() + t * 4u, 1u << e);
    PinCorner(ca.position);
    PinCorner(cb.position);
}

// ---- CornersCS: one thread per triangle

bool Pinned(float3 position)
{
    const uint key = HashPosition(position) | 1u;
    for (uint i = 0; i < PROBES; ++i)
    {
        const uint stored = scratch.Load(cornerOffset + ((key + i) & cornerMask) * 4u);
        if (stored == key)
            return true;
        if (stored == 0u)
            return false;
    }
    return false;
}

// The triangle edge (3 x triangle + edge) that shares edge e of triangle t smoothly, as ClassifyCS found it; false where
// none does
bool SmoothNeighbour(uint t, uint e, out uint other)
{
    other = 0u;
    uint a, b;
    EdgeEnds(TriangleCorners(t), e, a, b);
    const Corner ca = TriangleCorner(t, a), cb = TriangleCorner(t, b);
    const uint start = EdgeSlot(ca.position, cb.position);
    for (uint i = 0; i < PROBES; ++i)
    {
        const uint stored = scratch.Load(((start + i) & edgeMask) * 4u);
        if (stored == 0u)
            return false;
        const uint o = stored - 1u;
        if (o == t * 3u + e)
            continue;
        uint oa, ob;
        EdgeEnds(TriangleCorners(o / 3u), o % 3u, oa, ob);
        const Corner coa = TriangleCorner(o / 3u, oa), cob = TriangleCorner(o / 3u, ob);
        bool smooth = false;
        if (all(coa.position == ca.position) && all(cob.position == cb.position))
            smooth = SameCorner(coa, ca) && SameCorner(cob, cb);
        else if (all(coa.position == cb.position) && all(cob.position == ca.position))
            smooth = SameCorner(coa, cb) && SameCorner(cob, ca);
        if (smooth && !Stretched(o / 3u))
        {
            other = o;
            return true;
        }
    }
    return false;
}

// The line through corner i of the triangle p0 p1 p2 and the point w, in the triangle's plane: each corner's distance
// from it on the side the triangle lies (object units), and that of the triangle's middle. False: no line, or one through
// the triangle (a face not convex there).
bool SeamLine(float3 p0, float3 p1, float3 p2, uint i, float3 w, out float3 distances, out float middle)
{
    distances = 0.0;
    middle = 1e30;
    const float3 pi = i == 0u ? p0 : i == 1u ? p1 : p2;
    float3 m = cross(cross(p1 - p0, p2 - p0), w - pi);
    const float len = length(m);
    if (!(len > 0.0))
        return false;
    m /= len;
    const float3 centre = (p0 + p1 + p2) / 3.0 - pi;
    if (dot(centre, m) < 0.0)
        m = -m;
    distances = float3(dot(p0 - pi, m), dot(p1 - pi, m), dot(p2 - pi, m));
    if (i == 0u)
        distances.x = 0.0;
    else if (i == 1u)
        distances.y = 0.0;
    else
        distances.z = 0.0;
    if (min(distances.x, min(distances.y, distances.z)) < -1e-3 * max(distances.x, max(distances.y, distances.z)))
        return false;
    middle = dot(centre, m);
    return true;
}

// A seam line through corner i (its distances per corner, 0 at corner i) as relief.hlsli ReliefLine reads it: the next
// two corners' distances, two half floats
uint PackLine(float3 distances, uint i)
{
    const float3 d = clamp(distances, 0.0, 65000.0);
    const float dj = i == 0u ? d.y : i == 1u ? d.z : d.x;
    const float dk = i == 0u ? d.z : i == 1u ? d.x : d.y;
    return f32tof16(dj) | (f32tof16(dk) << 16);
}

// Whether line a lies nowhere nearer than line b over the triangle (both linear in it: at its corners)
bool Covered(float3 a, float3 b)
{
    return all(a >= b);
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void CornersCS(uint3 id : SV_DispatchThreadID)
{
    const uint t = id.x + threadBase;
    if (t >= triangles)
        return;
    const uint3 v = TriangleCorners(t);
    uint bits = arenaVertices.Load(SeamsAt() + t * 4u);
    bits |= Pinned(asfloat(arenaVertices.Load3(v.x * VERTEX_STRIDE))) ? 8u : 0u;
    bits |= Pinned(asfloat(arenaVertices.Load3(v.y * VERTEX_STRIDE))) ? 16u : 0u;
    bits |= Pinned(asfloat(arenaVertices.Load3(v.z * VERTEX_STRIDE))) ? 32u : 0u;
    bits |= Stretched(t) ? RELIEF_FLAT : 0u;

    // The seams the relief bevels and fades at, as lines through the corners, one per corner (relief.hlsli
    // ReliefSeamHeight, ReliefAcrossSeam). The triangle's own seam edges, each through either of its ends, and as many of
    // its smooth neighbours' seam edges through the corners they share as fit: a face of two triangles has its seams
    // split between them, and each bevels them all alike either side of the diagonal they share. A neighbour's line that
    // another lies inside of over the whole triangle is no use; two at a corner: the one nearer the triangle.
    uint3 lines = 0u;
    if ((bits & RELIEF_FLAT) == 0u)
    {
        const float3 p0 = CornerPosition(v, 0u), p1 = CornerPosition(v, 1u), p2 = CornerPosition(v, 2u);
        const float area2 = length(cross(p1 - p0, p2 - p0));
        // Own edge e: 0 at its ends, its altitude at the corner across
        const float3 own0 = float3(0.0, 0.0, area2 / max(length(p1 - p0), 1e-12));
        const float3 own1 = float3(area2 / max(length(p2 - p1), 1e-12), 0.0, 0.0);
        const float3 own2 = float3(0.0, area2 / max(length(p0 - p2), 1e-12), 0.0);
        float3 line0 = 0.0, line1 = 0.0, line2 = 0.0, middle = 1e30;
        [loop]
        for (uint e = 0; e < 3u; ++e)
        {
            uint other;
            if ((bits & (1u << e)) != 0u || !SmoothNeighbour(t, e, other))
                continue;
            const uint n = other / 3u, oe = other % 3u;
            const uint neighbourSeams = arenaVertices.Load(SeamsAt() + n * 4u);
            const uint3 nv = TriangleCorners(n);
            const float3 w = CornerPosition(nv, (oe + 2u) % 3u);   // the neighbour's corner off the shared edge
            const float3 sharedCorner = CornerPosition(nv, oe);
            [unroll]
            for (uint s = 0; s < 2u; ++s)
            {
                // The shared edge's ends: corners e and e + 1 here. The neighbour's other edge at its corner oe is
                // edge oe + 2, at its corner oe + 1 edge oe + 1; both end at w.
                const uint i = (e + s) % 3u;
                const float3 pi = i == 0u ? p0 : i == 1u ? p1 : p2;
                const uint k = all(pi == sharedCorner) ? (oe + 2u) % 3u : (oe + 1u) % 3u;
                if ((neighbourSeams & (1u << k)) == 0u)
                    continue;
                float3 distances;
                float near;
                if (!SeamLine(p0, p1, p2, i, w, distances, near))
                    continue;
                if (i == 0u && near < middle.x)
                {
                    line0 = distances;
                    middle.x = near;
                }
                else if (i == 1u && near < middle.y)
                {
                    line1 = distances;
                    middle.y = near;
                }
                else if (i == 2u && near < middle.z)
                {
                    line2 = distances;
                    middle.z = near;
                }
            }
        }
        // The neighbours' lines worth keeping
        const bool e0 = (bits & 1u) != 0u, e1 = (bits & 2u) != 0u, e2 = (bits & 4u) != 0u;
        bool has0 = middle.x < 1e29, has1 = middle.y < 1e29, has2 = middle.z < 1e29;
        has0 = has0 && !(e0 && Covered(line0, own0)) && !(e1 && Covered(line0, own1)) && !(e2 && Covered(line0, own2)) &&
            !(has1 && Covered(line0, line1)) && !(has2 && Covered(line0, line2));
        has1 = has1 && !(e0 && Covered(line1, own0)) && !(e1 && Covered(line1, own1)) && !(e2 && Covered(line1, own2)) &&
            !(has0 && Covered(line1, line0)) && !(has2 && Covered(line1, line2));
        has2 = has2 && !(e0 && Covered(line2, own0)) && !(e1 && Covered(line2, own1)) && !(e2 && Covered(line2, own2)) &&
            !(has0 && Covered(line2, line0)) && !(has1 && Covered(line2, line1));

        // Own edge e at corner e or e + 1 (bit e of the choice): every choice whose own edges take a corner each, the one
        // leaving the most kept lines their corner, the nearer ones on a tie
        uint best = 0u;
        float bestScore = -1e30;
        [unroll]
        for (uint choice = 0u; choice < 8u; ++choice)
        {
            if ((choice & ~(bits & 7u)) != 0u)
                continue;
            const uint at0 = (choice & 1u) != 0u ? 2u : 1u, at1 = (choice & 2u) != 0u ? 4u : 2u, at2 = (choice & 4u) != 0u ? 1u : 4u;
            const uint taken0 = e0 ? at0 : 0u, taken1 = e1 ? at1 : 0u, taken2 = e2 ? at2 : 0u;
            if ((taken0 & taken1) != 0u || (taken0 & taken2) != 0u || (taken1 & taken2) != 0u)
                continue;
            const uint taken = taken0 | taken1 | taken2;
            float score = 0.0;
            score += has0 && (taken & 1u) == 0u ? 1e6 - middle.x : 0.0;
            score += has1 && (taken & 2u) == 0u ? 1e6 - middle.y : 0.0;
            score += has2 && (taken & 4u) == 0u ? 1e6 - middle.z : 0.0;
            if (score > bestScore)
            {
                bestScore = score;
                best = choice;
            }
        }
        uint taken = 0u;
        [unroll]
        for (uint edge = 0u; edge < 3u; ++edge)
        {
            if ((bits & (1u << edge)) == 0u)
                continue;
            const uint at = (best & (1u << edge)) != 0u ? (edge + 1u) % 3u : edge;
            const uint word = PackLine(edge == 0u ? own0 : edge == 1u ? own1 : own2, at);
            if (at == 0u)
                lines.x = word;
            else if (at == 1u)
                lines.y = word;
            else
                lines.z = word;
            taken |= 1u << at;
        }
        if (has0 && (taken & 1u) == 0u)
        {
            lines.x = PackLine(line0, 0u);
            taken |= 1u;
        }
        if (has1 && (taken & 2u) == 0u)
        {
            lines.y = PackLine(line1, 1u);
            taken |= 2u;
        }
        if (has2 && (taken & 4u) == 0u)
        {
            lines.z = PackLine(line2, 2u);
            taken |= 4u;
        }
        bits |= taken * RELIEF_LINES;
    }
    arenaVertices.Store(SeamsAt() + t * 4u, bits);
    arenaVertices.Store3(LinesAt() + t * 12u, lines);
}

// ---- ScaleCS: one group, the object units per texel of the relief map over the mesh: sqrt(object area / texel area)

#define SCALE_THREADS 256
groupshared float2 areaSums[SCALE_THREADS];

[RootSignature(RS)]
[numthreads(SCALE_THREADS, 1, 1)]
void ScaleCS(uint3 id : SV_DispatchThreadID)
{
    const uint lane = id.x;
    float2 sum = 0.0;
    const float2 size = float2(texWidth, texHeight);
    for (uint t = lane; t < triangles; t += SCALE_THREADS)
    {
        const uint3 v = TriangleCorners(t);
        const Corner a = LoadCorner(v.x), b = LoadCorner(v.y), c = LoadCorner(v.z);
        const float objectArea = 0.5 * length(cross(b.position - a.position, c.position - a.position));
        const float2 ta = ReliefUv(a.uv) * size, tb = ReliefUv(b.uv) * size, tc = ReliefUv(c.uv) * size;
        const float2 e1 = tb - ta, e2 = tc - ta;
        const float texelArea = 0.5 * abs(e1.x * e2.y - e2.x * e1.y);
        if (isfinite(objectArea) && isfinite(texelArea) && objectArea > 1e-10)
            sum += float2(objectArea, texelArea);
    }
    areaSums[lane] = sum;
    GroupMemoryBarrierWithGroupSync();
    for (uint stride = SCALE_THREADS / 2; stride > 0; stride >>= 1)
    {
        if (lane < stride)
            areaSums[lane] += areaSums[lane + stride];
        GroupMemoryBarrierWithGroupSync();
    }
    if (lane == 0u)
    {
        const float2 total = areaSums[0];
        const float unitsPerTexel = total.x > 0.0 && total.y > 0.0 ? sqrt(total.x / total.y) : 0.0;
        arenaVertices.Store4(block, uint4(asuint(unitsPerTexel * depth), asuint(unitsPerTexel), triangles, asuint(floorHeight)));
    }
}

// ---- BoundsCS: one thread per triangle, its box: its corners on the surface and at the lowest height

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void BoundsCS(uint3 id : SV_DispatchThreadID)
{
    const uint t = id.x + threadBase;
    if (t >= triangles)
        return;
    const float scale = asfloat(arenaVertices.Load(block));
    const uint3 v = TriangleCorners(t);
    const Corner a = TriangleCorner(t, v.x), b = TriangleCorner(t, v.y), c = TriangleCorner(t, v.z);
    const float down = (arenaVertices.Load(SeamsAt() + t * 4u) & RELIEF_FLAT) != 0u ? 0.0 : floorHeight * scale;
    const float3 a1 = a.position + a.normal * down, b1 = b.position + b.normal * down, c1 = c.position + c.normal * down;
    float3 lo = min(min(min(a.position, b.position), c.position), min(min(a1, b1), c1));
    float3 hi = max(max(max(a.position, b.position), c.position), max(max(a1, b1), c1));
    const float3 pad = 1e-4 * max(abs(lo), abs(hi)) + 1e-3;
    lo -= pad;
    hi += pad;
    const uint at = block + HEADER_BYTES + t * BOX_BYTES;
    arenaVertices.Store3(at, asuint(lo));
    arenaVertices.Store3(at + 12u, asuint(hi));
}

// ---- LinkCS: one thread per triangle edge; LinkClearCS: one thread per word of the link table
//
// An entry: its key (0: free), the mesh's block, triangle x 3 + edge, relief map slot, its ends in world space, their
// texture coordinates in the relief map, the triangle's facing (world), the header's scale, the direction from the edge
// into the triangle (world)

#define LINK_BYTES 96u
#define LINK_PROBES 64u

float3 WorldPoint(float3 p)
{
    const float4 q = float4(p, 1.0);
    return float3(dot(world0, q), dot(world1, q), dot(world2, q));
}

// World positions to a sixteenth of a unit: two draws placing one point by different transforms still meet
uint LinkPointHash(float3 w)
{
    return HashPosition(floor(w * 16.0 + 0.5));
}

bool SamePoint(float3 a, float3 b)
{
    return all(abs(a - b) <= 0.05 + 1e-5 * abs(a));
}

// Texture coordinates that agree up to whole repeats: the map wraps
bool SameUv(float2 a, float2 b)
{
    const float2 d = a - b;
    return all(abs(d - round(d)) < 1e-3);
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void LinkClearCS(uint3 id : SV_DispatchThreadID)
{
    const uint i = id.x + threadBase;
    if (i < (linkMask + 1u) * (LINK_BYTES / 4u))
        links.Store(i * 4u, 0u);
}

[RootSignature(RS)]
[numthreads(64, 1, 1)]
void LinkCS(uint3 id : SV_DispatchThreadID)
{
    const uint self = id.x + threadBase;
    if (self >= triangles * 3u)
        return;
    const uint t = self / 3u, e = self % 3u;
    const uint bits = arenaVertices.Load(SeamsAt() + t * 4u);
    if ((bits & (1u << e)) == 0u || (bits & RELIEF_FLAT) != 0u)
        return;
    const uint3 v = TriangleCorners(t);
    uint a, b;
    EdgeEnds(v, e, a, b);
    const Corner ca = LoadCorner(a), cb = LoadCorner(b);
    const float3 wa = WorldPoint(ca.position), wb = WorldPoint(cb.position);
    const float3 w0 = WorldPoint(CornerPosition(v, 0u)), w1 = WorldPoint(CornerPosition(v, 1u)), w2 = WorldPoint(CornerPosition(v, 2u));
    const float3 faceRaw = cross(w2 - w0, w1 - w0);
    if (!(dot(faceRaw, faceRaw) > 1e-20))
        return;
    const float3 facing = normalize(faceRaw);
    const float3 inward = Inward(w0, w1, w2, e);
    const float2 ua = ReliefUv(ca.uv), ub = ReliefUv(cb.uv);
    const float scale = asfloat(arenaVertices.Load(block));
    const uint key = (LinkPointHash(wa) + LinkPointHash(wb)) | 1u;

    for (uint p = 0u; p < LINK_PROBES; ++p)
    {
        const uint at = ((key + p) & linkMask) * LINK_BYTES;
        uint stored = links.Load(at);
        if (stored == 0u)
        {
            links.InterlockedCompareExchange(at, 0u, key, stored);
            if (stored == 0u)
            {
                // Ours: the entry, for the meshes built after this one
                links.Store4(at + 4u, uint4(block, self, mapSlot, asuint(wa.x)));
                links.Store4(at + 20u, uint4(asuint(wa.yz), asuint(wb.xy)));
                links.Store4(at + 36u, uint4(asuint(wb.z), asuint(ua), asuint(ub.x)));
                links.Store4(at + 52u, uint4(asuint(ub.y), asuint(facing)));
                links.Store4(at + 68u, uint4(asuint(scale), asuint(inward)));
                return;
            }
        }
        if (stored != key)
            continue;
        // Another mesh's open edge on the same two points: the same surface going on?
        const uint4 q0 = links.Load4(at + 4u), q1 = links.Load4(at + 20u), q2 = links.Load4(at + 36u), q3 = links.Load4(at + 52u);
        const uint otherBlock = q0.x, otherEdge = q0.y;
        if (otherBlock == block)
            continue;
        const float3 oa = float3(asfloat(q0.w), asfloat(q1.xy)), ob = float3(asfloat(q1.zw), asfloat(q2.x));
        const float2 oua = asfloat(q2.yz), oub = float2(asfloat(q2.w), asfloat(q3.x));
        const float3 oFacing = asfloat(q3.yzw);
        const float oScale = asfloat(links.Load(at + 68u));
        bool joined = false, same = false;
        if (SamePoint(oa, wa) && SamePoint(ob, wb))
        {
            joined = true;
            same = SameUv(oua, ua) && SameUv(oub, ub);
        }
        else if (SamePoint(oa, wb) && SamePoint(ob, wa))
        {
            joined = true;
            same = SameUv(oua, ub) && SameUv(oub, ua);
        }
        if (!joined)
            continue;
        same = same && q0.z == mapSlot && dot(oFacing, facing) > 0.999 && abs(oScale - scale) <= 0.02 * max(abs(oScale), abs(scale));
        const uint otherTriangles = arenaVertices.Load(otherBlock + 8u);
        const uint ot = otherEdge / 3u, oe = otherEdge % 3u;
        const uint otherSeams = otherBlock + HEADER_BYTES + otherTriangles * BOX_BYTES + ot * 4u;
        if (same)
        {
            arenaVertices.InterlockedOr(SeamsAt() + t * 4u, RELIEF_CONTINUED << e);
            if (ot < otherTriangles)
                arenaVertices.InterlockedOr(otherSeams, RELIEF_CONTINUED << oe);
            continue;
        }
        // Two draws' faces meeting at an angle: an inside corner for either is the whole solid there, an outside corner
        // has no cut face (both have relief: flat triangles are not in the table)
        const float3 oInward = asfloat(links.Load3(at + 72u));
        const uint corner = CornerKind(facing, oFacing, inward), oCorner = CornerKind(oFacing, facing, oInward);
        if (corner != 0u)
            arenaVertices.InterlockedOr(SeamsAt() + t * 4u, corner << e);
        if (ot < otherTriangles && oCorner != 0u)
            arenaVertices.InterlockedOr(otherSeams, oCorner << oe);
    }
}
