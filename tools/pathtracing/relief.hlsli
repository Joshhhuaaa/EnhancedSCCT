// Real relief (Graphics.PathTracingDisplacement): a surface whose normal map has depth is traced as the solid it shows,
// without a mesh made of it. Its triangles are boxes in the acceleration structure (procedural primitives: displace.hlsl
// BoundsCS); a ray meeting one finds the relief inside here, as Thonat et al. trace displacement without tessellation
// ("Tessellation-free displacement mapping for ray tracing", 2021).
// The relief map (pt_relief_map.cpp) is a texture in the normal map's coordinates: per texel the height in texels at mip 0
// (the top of the relief 0, the rest below). The heights agree with the normal map: integrated from it, or the height map
// fitted to it.
// The lattice: the texel centres of the mip whose cells are PathTracingDisplacementPixels pixels wide where the ray enters
// the relief. Each corner is moved along the interpolated vertex normal by its height (in the mesh's units: the header's
// scale), each cell is two triangles. A ray looks at the cells under its stretch inside the relief's layer, front to back,
// and those off the triangle not at all (ReliefWalk). A hit counts where its lattice point lies in the triangle, so a cell
// two triangles share is the same surface from both. At a seam (an edge no neighbour shares smoothly, its corners) the
// heights fade to the surface over RELIEF_FADE cells, from RELIEF_SEAM cells off it: every corner of a cell the seam
// crosses lies on the surface, so the triangles on both sides meet on the seam itself. Faded by their corners alone, the
// cells there stay below it, two triangles at an angle leave a slit between them, and the rays through it meet the floor
// in lines along the seam. A ray slipping between two triangles' reliefs (neighbours at other mips or with other normals)
// meets the floor: the lowest height's triangle under them. A ray from in front of a triangle that crosses its plane
// beyond a seam does not meet its relief at all (ReliefAcrossSeam). A face's seams are split between its triangles: each
// also knows its smooth neighbours' seam edges through its corners (RELIEF_LINES) and takes them as its own.

#define RELIEF_HEADER    16u     // bytes before the boxes: scale, units per texel, triangles, floor (displace.hlsl)
#define RELIEF_FADE      2.0     // cells over which the relief fades to the surface at a seam
#define RELIEF_SEAM      1.5     // cells off a seam that lie on the surface: a cell's corners lie within sqrt(2) of a line through it
#define RELIEF_MAX_SPAN  32768   // cells across a triangle: a larger one takes a coarser mip
#define RELIEF_MAX_STEPS 1024u   // cells a ray looks at in one triangle
#define RELIEF_SLANT     0.05    // the most a slant shrinks a texel's area on screen, for the lattice's mip (ReliefLod)
#define RELIEF_FLAT      64u     // seam bit: a triangle too stretched for relief, traced flat (displace.hlsl Stretched)
// FrameConstants.lightGridSide bits (pt_backend_render.cpp): real relief is on (Graphics.PathTracingDisplacement), the
// scene holds relief's flat triangles (mask 0x80); Graphics.PathTracingReliefSeamFade; Graphics.PathTracingReliefCarve
// (pt_shared.hlsli ReliefCarved)
#define FLAG_RELIEF (1u << 25)
#define FLAG_RELIEF_SEAM_FADE (1u << 26)
#define FLAG_RELIEF_CARVE (1u << 27)
// Graphics.PathTracingVirtualGeometry (pt_vg.hpp): relief is traced as diced triangles (vg.hlsl), not as boxes; the
// scene's flat triangles of relief (mask 0x80) stand in only for where the game drew its surface (ReliefCrossing)
#define FLAG_VG (1u << 29)
// PathTracingVirtualGeometryProbe test bits (pt_backend_render.cpp): no ReliefPassed ray, no seen-section marks
#define FLAG_VG_PROBE_NO_PASSED (1u << 30)
// Virtual geometry with no relief traced in its boxes (PathTracingVirtualGeometrySkipCrossing): ReliefCrossing could meet
// nothing, as virtual geometry's flat markers never count for it, and is skipped
#define FLAG_NO_BOX_RELIEF (1u << 16)
#define FLAG_VG_PROBE_NO_SEEN (1u << 31)
#define RELIEF_LINES     256u    // seam bits 8..10: corners v0..v2 carry a seam line (displace.hlsl CornersCS)
#define RELIEF_CONTINUED 2048u   // seam bits 11..13: edges e0..e2 continued by another mesh's relief (displace.hlsl LinkCS)
#define RELIEF_CONCAVE   16384u  // seam bits 14..16: edges e0..e2 in an inside corner with another face (ClassifyCS, LinkCS)
#define RELIEF_CONVEX    131072u // seam bits 17..19: edges e0..e2 in an outside corner with another face's relief (ClassifyCS, LinkCS)

struct ReliefHit
{
    float  t;        // the hit point: the object-space ray at t
    float2 bary;     // of the mesh's triangle, at the lattice point hit (its texture coordinates)
    float3 normal;   // object space: the cell triangle's, unnormalized
};

struct Relief
{
    uint   texture;
    int    lod;          // the lattice's mip
    int    top;          // the relief map's last mip
    int2   size0;        // its size at mip 0: the mips' sizes from it (a size query in the traversal loop crashes AMD's compiler)
    int2   origin;       // lattice coordinates (at lod) of local (0, 0)
    int2   span;         // cells under the triangle
    float  scale;        // object units per texel of height
    float  floorHeight;  // the lowest height, texels
    float2 B, Bx, By;    // the triangle's barycentrics 1 and 2 at local lattice coordinates l: B + Bx l.x + By l.y
    // The triangle once, its corners as an edge form (the walk's points: p0 + e1 b1 + e2 b2, the normal likewise): a ray
    // in the primary pass walks the relief while the pass holds its glass layers, and on RDNA4 a pass that runs out of
    // registers (scratch) returns whole waves of garbage
    float2 uv0, uv1, uv2;  // its corners in the relief map's coordinates
    float3 p0, e1, e2;     // object space: corner 0, corners 1 and 2 less it
    float3 n0, f1, f2;     // their normals, the same way
    uint   seams;        // bits 0..2: edges v0-v1, v1-v2, v2-v0 on a seam; 3..5: corners v0..v2 on one; RELIEF_FLAT;
                         // RELIEF_LINES << corner
    // Per corner a seam line through it (RELIEF_LINES): one of the triangle's own seam edges, or a smooth neighbour's
    // (its own seams are only some of its face's). The next two corners' distances from it, object units, as two half
    // floats.
    uint3  lines;
    float  cell;         // the most object units a texel of mip 0 spans on the triangle, along any direction
    float3 plane;        // the triangle's unit normal, on the side its corners' normals point to; 0 without area
    float  texelArea;    // the area a texel of mip 0 covers on it
};

// The relief maps are powers of two (pt_relief_map.cpp)
int WrapTexel(int v, int size)
{
    return v & (size - 1);
}

int2 MipSize(Relief r, int mip)
{
    return max(r.size0 >> mip, int2(1, 1));
}

float4 ReliefTexel(Relief r, int2 texel, int mip)
{
    const int2 size = MipSize(r, mip);
    return textures[NonUniformResourceIndex(r.texture)].Load(int3(WrapTexel(texel.x, size.x), WrapTexel(texel.y, size.y), mip));
}

float3 ReliefBary(Relief r, float2 l)
{
    const float2 b = r.B + r.Bx * l.x + r.By * l.y;
    return float3(1.0 - b.x - b.y, b.x, b.y);
}

// The seam line through corner i (RELIEF_LINES): each corner's distance from it, object units, corner i on it
float3 ReliefLine(Relief r, uint i)
{
    const uint w = i == 0u ? r.lines.x : i == 1u ? r.lines.y : r.lines.z;
    const float dj = f16tof32(w & 0xFFFFu), dk = f16tof32(w >> 16);
    return i == 0u ? float3(0.0, dj, dk) : i == 1u ? float3(dk, 0.0, dj) : float3(dj, dk, 0.0);
}

// Only with Graphics.PathTracingReliefSeamFade (off): by default a height stays as its map gives it at a seam too, and
// an edge seen along shows the relief's profile.
// A height h (texels) at lattice point l, near a seam: on the surface within RELIEF_SEAM cells of it, down to h over
// RELIEF_FADE cells, and never deeper than the point lies from it (object units: a 45-degree bevel). Two faces meeting at
// a corner are each carved into the solid behind the other. With the fade alone a deep relief fell as a cliff a couple of
// cells off the seam, the two carvings reached into each other, and a ray in one face's hollow met the other face's relief
// from inside the solid: a lintel's end showed a black band as wide as its relief was deep. A thin face's relief stays
// within half its width too.
// The seams: lines through the corners (RELIEF_LINES: the triangle's own seam edges and its smooth neighbours', so the two
// triangles of a face bevel its edges alike either side of the diagonal they share), and the corners on one. One
// distance to the nearest of them, object units; in cells at most what it spans in the lattice (over the widest a cell
// is), so every corner of a cell a seam crosses lies on the surface.
float ReliefSeamHeight(Relief r, float2 l, float h)
{
    if ((lightGridSide & FLAG_RELIEF_SEAM_FADE) == 0u || (r.seams & (56u | 7u * RELIEF_LINES)) == 0u)
        return h;
    const float3 b = ReliefBary(r, l);
    float reach = 1e30;
    if ((r.seams & 8u) != 0u)
        reach = min(reach, length(r.e1 * b.y + r.e2 * b.z));
    if ((r.seams & 16u) != 0u)
        reach = min(reach, length(r.e1 * (b.y - 1.0) + r.e2 * b.z));
    if ((r.seams & 32u) != 0u)
        reach = min(reach, length(r.e1 * b.y + r.e2 * (b.z - 1.0)));
    [unroll]
    for (uint i = 0u; i < 3u; ++i)
    {
        if ((r.seams & (RELIEF_LINES << i)) != 0u)
            reach = min(reach, dot(b, ReliefLine(r, i)));
    }
    reach = max(reach, 0.0);
    const float f = saturate((reach / (r.cell * exp2(float(r.lod))) - RELIEF_SEAM) / RELIEF_FADE);
    return max(h * f, -reach / max(r.scale, 1e-12));
}

float3 ReliefPoint(Relief r, float2 l, float height)
{
    const float2 b = r.B + r.Bx * l.x + r.By * l.y;
    return r.p0 + r.e1 * b.x + r.e2 * b.y + (r.n0 + r.f1 * b.x + r.f2 * b.y) * (height * r.scale);
}

// The triangle and its relief's header, its texture coordinates in the relief map. False: they cannot carry a lattice, or
// it is traced flat.
// A relief triangle that meets another relief at an outside corner (RELIEF_CONVEX on one of its edges): one that relief
// may carve away where it hangs down from it (pt_shared.hlsli FaceCarved: a slab's side above its sunken top). With
// exitOnly, only met from its solid side (objectDirection, along its plane: ReliefLoad's r.plane), a ray leaving through
// it: the camera ray that went on into a relief's hollow past a face it carved (pt_primary.hlsl). The relief met there
// from the front is the surface seen through that face; tested, the two reliefs of a slab's edge carve each other away
// into a dark groove.
bool ReliefCorner(InstanceRecord inst, uint primitive, float3 objectDirection, bool exitOnly)
{
    const uint triangles = vertices.Load(inst.reliefBlock + 8u);   // the header's z (ReliefLoad)
    const uint seams = vertices.Load(inst.reliefBlock + RELIEF_HEADER + triangles * 24u + primitive * 4u);
    if ((seams & (7u * RELIEF_CONVEX)) == 0u)
        return false;
    if (!exitOnly)
        return true;
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 p0 = asfloat(vertices.Load3(idx.x * VERTEX_STRIDE));
    const float3 normal = cross(asfloat(vertices.Load3(idx.y * VERTEX_STRIDE)) - p0, asfloat(vertices.Load3(idx.z * VERTEX_STRIDE)) - p0);
    const float outward = dot(normal, VertexNormal(inst, idx.x) + VertexNormal(inst, idx.y) + VertexNormal(inst, idx.z));
    return dot(normal, objectDirection) * outward > 0.0;
}

bool ReliefLoad(InstanceRecord inst, uint primitive, out Relief r)
{
    r = (Relief)0;
    r.texture = inst.reliefTexture;
    const float4 header = asfloat(vertices.Load4(inst.reliefBlock));
    r.scale = header.x;
    const uint triangles = asuint(header.z);
    r.floorHeight = header.w;
    r.seams = vertices.Load(inst.reliefBlock + RELIEF_HEADER + triangles * 24u + primitive * 4u);
    r.lines = vertices.Load3(inst.reliefBlock + RELIEF_HEADER + triangles * 28u + primitive * 12u);

    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 p0 = asfloat(vertices.Load3(idx.x * VERTEX_STRIDE));
    const float3 p1 = asfloat(vertices.Load3(idx.y * VERTEX_STRIDE));
    const float3 p2 = asfloat(vertices.Load3(idx.z * VERTEX_STRIDE));
    float3 n0 = VertexNormal(inst, idx.x);
    float3 n1 = VertexNormal(inst, idx.y);
    float3 n2 = VertexNormal(inst, idx.z);
    // Without vertex normals the face's, as the relief was built (displace.hlsl TriangleCorner)
    const float3 faceRaw = cross(p2 - p0, p1 - p0);
    const float3 faceN = dot(faceRaw, faceRaw) > 1e-20 ? normalize(faceRaw) : 0.0;
    n0 = dot(n0, n0) < 1e-6 ? faceN : n0;
    n1 = dot(n1, n1) < 1e-6 ? faceN : n1;
    n2 = dot(n2, n2) < 1e-6 ? faceN : n2;
    r.p0 = p0;
    r.e1 = p1 - p0;
    r.e2 = p2 - p0;
    r.n0 = n0;
    r.f1 = n1 - n0;
    r.f2 = n2 - n0;
    const float2 raw0 = asfloat(vertices.Load2(idx.x * VERTEX_STRIDE + 24));
    const float2 raw1 = asfloat(vertices.Load2(idx.y * VERTEX_STRIDE + 24));
    const float2 raw2 = asfloat(vertices.Load2(idx.z * VERTEX_STRIDE + 24));
    const float2 uv0 = float2(dot(float4(raw0, 0.0, 1.0), inst.normalUvRowU), dot(float4(raw0, 0.0, 1.0), inst.normalUvRowV));
    const float2 uv1 = float2(dot(float4(raw1, 0.0, 1.0), inst.normalUvRowU), dot(float4(raw1, 0.0, 1.0), inst.normalUvRowV));
    const float2 uv2 = float2(dot(float4(raw2, 0.0, 1.0), inst.normalUvRowU), dot(float4(raw2, 0.0, 1.0), inst.normalUvRowV));
    r.uv0 = uv0;
    r.uv1 = uv1;
    r.uv2 = uv2;

    uint width, height, mips;
    textures[NonUniformResourceIndex(r.texture)].GetDimensions(0, width, height, mips);
    r.top = int(mips) - 1;
    r.size0 = int2(width, height);

    const float3 normal = cross(r.e1, r.e2);
    const float area = length(normal);
    r.plane = area > 1e-15 ? normal * ((dot(normal, n0 + n1 + n2) < 0.0 ? -1.0 : 1.0) / area) : 0.0;
    const float2 du = uv1 - uv0, dv = uv2 - uv0;
    const float texels = abs(du.x * dv.y - du.y * dv.x) * float(width) * float(height);
    r.texelArea = texels > 1e-12 ? area / texels : 0.0;
    // A texel step along u and along v on the triangle: the larger axis of the ellipse a texel's circle maps to
    const float2 t1 = du * float2(width, height), t2 = dv * float2(width, height);
    const float det = t1.x * t2.y - t2.x * t1.y;
    const float3 U = (r.e1 * t2.y - r.e2 * t1.y) / det, W = (r.e2 * t1.x - r.e1 * t2.x) / det;
    const float uu = dot(U, U), uw = dot(U, W), ww = dot(W, W), spread = 0.5 * (uu - ww);
    r.cell = abs(det) > 1e-12 ? sqrt(0.5 * (uu + ww) + sqrt(spread * spread + uw * uw)) : 0.0;
    return header.y > 0.0 && r.texelArea > 0.0 && r.cell > 0.0 && (r.seams & RELIEF_FLAT) == 0u &&
        all(isfinite(float4(uv0, uv1))) && all(isfinite(uv2));
}

// The ray's stretch inside the relief's layer: from the triangle's plane down to the lowest height along the corners'
// normals. False: the ray misses the layer.
bool ReliefLayer(Relief r, float3 o, float3 d, float tMin, float tMax, out float t0, out float t1)
{
    t0 = tMin;
    t1 = tMax;
    if (!any(r.plane != 0.0))
        return true;
    const float3 a = float3(dot(r.n0, r.plane), dot(r.n0 + r.f1, r.plane), dot(r.n0 + r.f2, r.plane)) * (r.floorHeight * r.scale);
    const float below = min(min(a.x, a.y), min(a.z, 0.0)), above = max(max(a.x, a.y), max(a.z, 0.0));
    const float s0 = dot(o - r.p0, r.plane), ds = dot(d, r.plane);
    if (abs(ds) > 1e-12)
    {
        const float ta = (below - s0) / ds, tb = (above - s0) / ds;
        t0 = max(t0, min(ta, tb));
        t1 = min(t1, max(ta, tb));
    }
    else if (s0 < below || s0 > above)
        return false;
    return t0 <= t1;
}

// Whether a ray starting in front of the triangle crosses its plane beyond a seam: outside the triangle, across an edge
// no neighbour shares smoothly. The relief lies behind the plane, so such a ray could reach it only from the side,
// through the hollows of the neighbour's relief where the two meet at an angle. There the relief is inside the
// neighbour's solid, and meeting it shows it in lines along the seam, lit as the other surface. A ray from behind the
// plane (the surface seen from behind) meets the relief from either side.
bool ReliefAcrossSeam(Relief r, float3 start, float3 d)
{
    const float s = dot(start - r.p0, r.plane), ds = dot(d, r.plane);
    if ((r.seams & (7u | 7u * RELIEF_LINES)) == 0u || !(s > 0.0) || !(ds < 0.0))
        return false;
    const float3 v = start - d * (s / ds) - r.p0;   // the crossing, from corner 0
    const float g11 = dot(r.e1, r.e1), g12 = dot(r.e1, r.e2), g22 = dot(r.e2, r.e2);
    const float gram = g11 * g22 - g12 * g12;
    if (!(gram > 0.0))
        return false;
    const float v1 = dot(v, r.e1), v2 = dot(v, r.e2);
    const float b1 = (g22 * v1 - g12 * v2) / gram, b2 = (g11 * v2 - g12 * v1) / gram, b0 = 1.0 - b1 - b2;
    // An edge another draw's relief continues (RELIEF_CONTINUED) is no seam here: the ray goes on into that relief
    const uint open = r.seams & ~(r.seams / RELIEF_CONTINUED);
    bool across = ((open & 1u) != 0u && b2 < -1e-4) || ((open & 2u) != 0u && b0 < -1e-4) ||
        ((open & 4u) != 0u && b1 < -1e-4);
    // beyond a neighbour's seam line: an edge of the face the triangle has only a corner of. Only with the seam fade
    // (PathTracingReliefSeamFade): the lines are worked out before LinkCS finds the edges other draws continue, and
    // without the fade a ray crossing one at such an edge met no relief at all (a black line along the split); the
    // triangles on an open edge meet the ray with their cut faces (ReliefCutFaces)
    [unroll]
    for (uint i = 0u; i < 3u; ++i)
    {
        if ((lightGridSide & FLAG_RELIEF_SEAM_FADE) == 0u || (r.seams & (RELIEF_LINES << i)) == 0u)
            continue;
        const float3 edgeLine = ReliefLine(r, i);
        across = across || dot(float3(b0, b1, b2), edgeLine) < -1e-4 * (abs(edgeLine.x) + abs(edgeLine.y) + abs(edgeLine.z));
    }
    return across;
}

// The mip at a point of the relief (object space): its cells PathTracingDisplacementPixels pixels across on screen there,
// as the camera sees the triangle's texels, foreshortened (their area's root, so a surface seen at a slant gets coarser
// cells, up to RELIEF_SLANT). A function of the point alone: a shadow ray from a hit meets the relief the camera saw.
int ReliefLod(InstanceRecord inst, Relief r, float3 p, float3 cameraLocal)
{
    const float3 view = p - cameraLocal;
    const float distance = max(length(view), 1.0);
    const float facing = max(abs(dot(view, r.plane)) / distance, RELIEF_SLANT);
    const float texel = sqrt(r.texelArea * facing);
    return clamp(int(floor(log2(max(distance * pixelSpread * inst.reliefPixels / texel, 1.0)))), 0, r.top);
}

// The lattice at a mip, or a coarser one where the triangle spans more than RELIEF_MAX_SPAN cells of it. False: the
// texture coordinates are degenerate.
bool ReliefLattice(inout Relief r, int lod)
{
    float2 c0, c1, c2;
    int2 cmin, cmax;
    bool fits = false;
    for (;;)
    {
        const float2 size = float2(MipSize(r, lod));
        c0 = r.uv0 * size - 0.5;
        c1 = r.uv1 * size - 0.5;
        c2 = r.uv2 * size - 0.5;
        cmin = int2(floor(min(c0, min(c1, c2))));
        cmax = int2(ceil(max(c0, max(c1, c2))));
        fits = all(cmax - cmin <= int2(RELIEF_MAX_SPAN, RELIEF_MAX_SPAN));
        if (fits || lod >= r.top)
            break;
        ++lod;
    }
    if (!fits)
        return false;
    r.lod = lod;
    r.origin = cmin;
    r.span = max(cmax - cmin, int2(1, 1));
    c0 -= float2(cmin);
    c1 -= float2(cmin);
    c2 -= float2(cmin);

    // Lattice coordinates to the triangle's barycentrics (affine), the points and normals from those (ReliefPoint)
    const float2 m0 = c1 - c0, m1 = c2 - c0;
    const float det = m0.x * m1.y - m1.x * m0.y;
    if (abs(det) < 1e-8)
        return false;
    r.Bx = float2(m1.y, -m0.y) / det;
    r.By = float2(-m1.x, m0.x) / det;
    r.B = -(r.Bx * c0.x + r.By * c0.y);
    return true;
}

// Moller-Trumbore, both sides
bool RayTriangle(float3 o, float3 d, float3 a, float3 b, float3 c, out float t, out float2 uv)
{
    t = 0.0;
    uv = 0.0;
    const float3 e1 = b - a, e2 = c - a;
    const float3 pv = cross(d, e2);
    const float det = dot(e1, pv);
    if (det == 0.0)
        return false;
    const float inv = 1.0 / det;
    const float3 tv = o - a;
    uv.x = dot(tv, pv) * inv;
    const float3 qv = cross(tv, e1);
    uv.y = dot(d, qv) * inv;
    t = dot(e2, qv) * inv;
    return uv.x >= -1e-5 && uv.y >= -1e-5 && uv.x + uv.y <= 1.0 + 1e-5;
}

// The relief's lattice point l in the triangle: the hit counts
bool ReliefAccept(Relief r, float2 l, float t, float tMin, float3 normal, inout ReliefHit hit)
{
    const float3 b = ReliefBary(r, l);
    if (any(b < -1e-4) || t < tMin || t >= hit.t)
        return false;
    hit.t = t;
    hit.bary = b.yz;
    hit.normal = normal;
    return true;
}

// Whether some lattice point of the rectangle lo..hi lies in the triangle, where its hits count (ReliefAccept): each
// barycentric's largest value on it
bool ReliefInTriangle(Relief r, float2 lo, float2 hi)
{
    const float3 b = float3(1.0 - r.B.x - r.B.y, r.B);
    const float3 bx = float3(-r.Bx.x - r.Bx.y, r.Bx), by = float3(-r.By.x - r.By.y, r.By);
    return all(b + max(bx * lo.x, bx * hi.x) + max(by * lo.y, by * hi.y) >= -1e-4);
}

// A lattice point's height, texels: its texel's, faded and bevelled at a seam
float ReliefCorner(Relief r, int2 l)
{
    return ReliefSeamHeight(r, float2(l), ReliefTexel(r, r.origin + l, r.lod).r);
}

// The heights at (x, y) and (x + 1, y) of the walk's axes (swap: x runs along the lattice's y)
float2 ReliefRow(Relief r, int x, int y, bool swap)
{
    return swap ? float2(ReliefCorner(r, int2(y, x)), ReliefCorner(r, int2(y, x + 1)))
                : float2(ReliefCorner(r, int2(x, y)), ReliefCorner(r, int2(x + 1, y)));
}

// A cell's two triangles, its corners' heights h: (0, 0), (1, 0), (0, 1), (1, 1). Only from the air side: the relief is a
// solid's carved face, and a ray that meets it from under the surface is leaving that solid. It was in another face's
// air: where two faces' layers overlap in an outside corner (a slab's top and side) each one's solid reaches into the
// other's hollows, and its surface met from behind lay as a dark line along the edge.
bool ReliefCell(Relief r, int2 cell, float4 h, float3 o, float3 d, float tMin, inout ReliefHit hit)
{
    const float2 l00 = float2(cell), l10 = l00 + float2(1, 0), l01 = l00 + float2(0, 1), l11 = l00 + float2(1, 1);
    const float3 p00 = ReliefPoint(r, l00, h.x), p10 = ReliefPoint(r, l10, h.y);
    const float3 p01 = ReliefPoint(r, l01, h.z), p11 = ReliefPoint(r, l11, h.w);
    // The cells' normals below point to the air for the lattice's one handedness: the sign of the triangle's normal
    // against the plane's side, times that of lattice to barycentrics
    const float air = dot(cross(r.e1, r.e2), r.plane) * (r.Bx.x * r.By.y - r.Bx.y * r.By.x);
    bool found = false;
    float t;
    float2 uv;
    if (RayTriangle(o, d, p00, p10, p11, t, uv))
    {
        const float3 n = cross(p10 - p00, p11 - p00);
        if (dot(n, d) * air <= 0.0)
            found = ReliefAccept(r, l00 + float2(uv.x + uv.y, uv.y), t, tMin, n, hit);
    }
    if (RayTriangle(o, d, p00, p11, p01, t, uv))
    {
        const float3 n = cross(p11 - p00, p01 - p00);
        if (dot(n, d) * air <= 0.0)
            found = ReliefAccept(r, l00 + float2(uv.x, uv.x + uv.y), t, tMin, n, hit) || found;
    }
    return found;
}

// The triangle at a height along its corners' normals: the floor a ray slipping under the relief meets, or at 0 the flat
// triangle where the lattice cannot be set up (degenerate texture coordinates)
bool ReliefFloor(Relief r, float down, float3 o, float3 d, float tMin, inout ReliefHit hit)
{
    const float3 a = r.p0 + r.n0 * down, b = r.p0 + r.e1 + (r.n0 + r.f1) * down, c = r.p0 + r.e2 + (r.n0 + r.f2) * down;
    float t;
    float2 uv;
    if (!RayTriangle(o, d, a, b, c, t, uv) || t < tMin || t >= hit.t)
        return false;
    hit.t = t;
    hit.bary = uv;
    hit.normal = cross(b - a, c - a);
    return true;
}

// The relief's height at a point of the triangle (its barycentrics 1 and 2), texels: between the lattice points around it
float ReliefHeightAt(Relief r, float2 bary)
{
    const float2 uv = r.uv0 + (r.uv1 - r.uv0) * bary.x + (r.uv2 - r.uv0) * bary.y;
    const float2 c = uv * float2(MipSize(r, r.lod)) - 0.5 - float2(r.origin);
    const int2 c0 = int2(floor(c));
    const float2 f = c - float2(c0);
    const float h00 = ReliefCorner(r, c0), h10 = ReliefCorner(r, c0 + int2(1, 0));
    const float h01 = ReliefCorner(r, c0 + int2(0, 1)), h11 = ReliefCorner(r, c0 + int2(1, 1));
    return lerp(lerp(h00, h10, f.x), lerp(h01, h11, f.x), f.y);
}

// The relief's cut faces: its open edges (a seam no other draw's relief continues, RELIEF_CONTINUED), each from the
// relief's height along it down to its floor along the corners' normals. The relief is traced as its map gives it up to
// its edges; a ray in a hollow there leaves the triangle under the surface and meets the solid's side, and an edge seen
// along shows the relief's profile. In an inside corner (RELIEF_CONCAVE: a wall on a floor) the other face's solid goes on
// past the edge: the cut face is whole, from the surface down, and a groove ends at it. In an outside corner with another
// face's relief (RELIEF_CONVEX: a slab's top and side) neither has one: each one's cut face would lie in the other's plane,
// above the other's relief, and cover it along the edge (a band down a slab's side, seen from above).
bool ReliefCutFaces(Relief r, float3 o, float3 d, float tMin, inout ReliefHit hit)
{
    const uint open = r.seams & 7u & ~(r.seams / RELIEF_CONTINUED) & ~(r.seams / RELIEF_CONVEX);
    if (open == 0u)
        return false;
    const uint whole = (r.seams / RELIEF_CONCAVE) & 7u;
    const float down = r.floorHeight * r.scale;
    bool found = false;
    [loop]
    for (uint e = 0u; e < 3u; ++e)
    {
        if ((open & (1u << e)) == 0u)
            continue;
        // Its ends' barycentrics 1 and 2: e0 v0-v1, e1 v1-v2, e2 v2-v0
        const float2 ba = e == 0u ? float2(0, 0) : e == 1u ? float2(1, 0) : float2(0, 1);
        const float2 bb = e == 0u ? float2(1, 0) : e == 1u ? float2(0, 1) : float2(0, 0);
        const float3 pa = r.p0 + r.e1 * ba.x + r.e2 * ba.y, pb = r.p0 + r.e1 * bb.x + r.e2 * bb.y;
        const float3 qa = pa + (r.n0 + r.f1 * ba.x + r.f2 * ba.y) * down, qb = pb + (r.n0 + r.f1 * bb.x + r.f2 * bb.y) * down;
        float t, s = 0.0, z = 0.0;
        float2 uv;
        bool met = false;
        if (RayTriangle(o, d, pa, pb, qb, t, uv))
        {
            s = uv.x + uv.y;   // along the edge
            z = uv.y;          // down to the floor
            met = true;
        }
        else if (RayTriangle(o, d, pa, qb, qa, t, uv))
        {
            s = uv.x;
            z = uv.x + uv.y;
            met = true;
        }
        if (!met || t < tMin || t >= hit.t)
            continue;
        const float2 bary = lerp(ba, bb, saturate(s));
        if ((whole & (1u << e)) == 0u && z * r.floorHeight > ReliefHeightAt(r, bary))
            continue;   // above the relief there: open air
        hit.t = t;
        hit.bary = bary;
        hit.normal = cross(pb - pa, qa - pa);
        found = true;
    }
    return found;
}

// The ray's stretch inside the relief's layer (t0..t1, ReliefLayer) on the lattice: from l0 to l1, the feet of its ends
// on the triangle's plane. The lattice points it can meet lie off it by reachLo..reachHi: how far a height moves a point
// sideways along the corners' normals. False: the triangle has no area.
bool ReliefFootprint(Relief r, float3 o, float3 d, float t0, float t1, out float2 l0, out float2 l1, out float2 reachLo,
                     out float2 reachHi)
{
    l0 = 0.0;
    l1 = 0.0;
    reachLo = 0.0;
    reachHi = 0.0;
    // The flat point at local lattice coordinates l: A + Ax l.x + Ay l.y. A point's foot on the plane in lattice
    // coordinates: the inverse Gram matrix of Ax, Ay
    const float3 A = r.p0 + r.e1 * r.B.x + r.e2 * r.B.y;
    const float3 Ax = r.e1 * r.Bx.x + r.e2 * r.Bx.y;
    const float3 Ay = r.e1 * r.By.x + r.e2 * r.By.y;
    const float g11 = dot(Ax, Ax), g12 = dot(Ax, Ay), g22 = dot(Ay, Ay);
    const float gram = g11 * g22 - g12 * g12;
    if (!(gram > 1e-30))
        return false;
    const float2x2 inverse = float2x2(g22, -g12, -g12, g11) / gram;
    // A point at height h (<= 0) along normal n lies at its lattice point plus h n's foot: the lattice point under a
    // foot lies off it by -h n's, up to the lowest height's
    const float depth = -r.floorHeight * r.scale;   // >= 0
    [unroll]
    for (uint k = 0; k < 3u; ++k)
    {
        const float3 n = k == 0u ? r.n0 : k == 1u ? r.n0 + r.f1 : r.n0 + r.f2;
        const float2 reach = mul(inverse, float2(dot(Ax, n), dot(Ay, n))) * depth;
        reachLo = min(reachLo, reach);
        reachHi = max(reachHi, reach);
    }
    const float3 p0 = o + d * t0 - A, p1 = o + d * t1 - A;
    l0 = mul(inverse, float2(dot(Ax, p0), dot(Ay, p0)));
    l1 = mul(inverse, float2(dot(Ax, p1), dot(Ay, p1)));
    return true;
}

// The nearest hit (anyHit: the first found) before hit.t in the cells the stretch l0..l1 can meet. They are walked front
// to back: along the axis it crosses more cells column by column, each column's cells along the other, which share their
// corners' heights. The walk ends at the first column the stretch reaches only beyond the nearest hit.
bool ReliefWalk(Relief r, float3 o, float3 d, float tMin, float t0, float t1, float2 l0, float2 l1, float2 reachLo,
                float2 reachHi, bool anyHit, inout ReliefHit hit)
{
    const float2 delta = l1 - l0;
    const bool swap = abs(delta.y) > abs(delta.x);
    const float2 a0 = swap ? l0.yx : l0, da = swap ? delta.yx : delta;
    const float2 lo = (swap ? reachLo.yx : reachLo) - 0.01, hi = (swap ? reachHi.yx : reachHi) + 0.01;
    const int2 span = swap ? r.span.yx : r.span;
    const int sx = da.x < 0.0 ? -1 : 1, sy = da.y < 0.0 ? -1 : 1;
    const float xa = min(a0.x, a0.x + da.x) + lo.x, xb = max(a0.x, a0.x + da.x) + hi.x;
    if (xb < 0.0 || xa >= float(span.x))
        return false;
    const int xFirst = clamp(int(floor(sx > 0 ? xa : xb)), 0, span.x - 1);
    const int xLast = clamp(int(floor(sx > 0 ? xb : xa)), 0, span.x - 1);
    const int columns = (xLast - xFirst) * sx;
    const float invDx = abs(da.x) > 1e-6 ? 1.0 / da.x : 0.0;
    const float invT = t1 > t0 ? 1.0 / (t1 - t0) : 0.0;
    float uHit = 2.0;   // the stretch's parameter (0 at l0, 1 at l1) at the nearest hit yet
    bool found = false;
    uint steps = 0u;
    for (int i = 0; i <= columns && steps < RELIEF_MAX_STEPS; ++i)
    {
        const int x = xFirst + i * sx;
        // The part of the stretch whose lattice points can lie in this column
        float u0 = 0.0, u1 = 1.0;
        if (invDx != 0.0)
        {
            const float ua = (float(x) - hi.x - a0.x) * invDx, ub = (float(x + 1) - lo.x - a0.x) * invDx;
            u0 = max(min(ua, ub), 0.0);
            u1 = min(max(ua, ub), 1.0);
        }
        if (u0 > uHit)
            break;
        if (u0 > u1)
            continue;
        const float ya = a0.y + da.y * u0, yb = a0.y + da.y * u1;
        const float ylo = min(ya, yb) + lo.y, yhi = max(ya, yb) + hi.y;
        if (yhi < 0.0 || ylo >= float(span.y))
            continue;
        const int yFirst = clamp(int(floor(sy > 0 ? ylo : yhi)), 0, span.y - 1);
        const int yLast = clamp(int(floor(sy > 0 ? yhi : ylo)), 0, span.y - 1);
        const int rows = (yLast - yFirst) * sy;
        // The heights of the cell's row of corners on the side the walk comes from, kept from the cell before
        float2 near = 0.0;
        bool kept = false;
        for (int j = 0; j <= rows && steps < RELIEF_MAX_STEPS; ++j)
        {
            ++steps;
            const int y = yFirst + j * sy;
            const int2 cell = swap ? int2(y, x) : int2(x, y);
            if (!ReliefInTriangle(r, float2(cell), float2(cell + 1)))
            {
                kept = false;
                continue;
            }
            if (!kept)
                near = ReliefRow(r, x, sy > 0 ? y : y + 1, swap);
            const float2 far = ReliefRow(r, x, sy > 0 ? y + 1 : y, swap);
            const float2 lower = sy > 0 ? near : far, upper = sy > 0 ? far : near;   // the corners at y and y + 1
            near = far;
            kept = true;
            if (ReliefCell(r, cell, float4(lower.x, swap ? upper.x : lower.y, swap ? lower.y : upper.x, upper.y), o, d, tMin, hit))
            {
                found = true;
                if (anyHit)
                    return true;
                uHit = (hit.t - t0) * invT;
            }
        }
    }
    return found;
}

// The relief of a procedural candidate: its instance, triangle and the object-space ray. tMax: the committed hit. anyHit:
// the first hit found will do (shadow rays), not the nearest.
// The lattice's mip is the ray's: its cells PathTracingDisplacementPixels pixels wide where the ray enters the layer, so a
// far stretch of a large triangle is not walked texel by texel. A nearest hit that lies at another mip's distance is
// looked for again at that mip: the shadow rays from it start there, and meet the same relief that way.
bool ReliefIntersect(uint instance, uint primitive, float3x4 worldToObject, float3 o, float3 d, float tMin, float tMax,
                     bool anyHit, out ReliefHit hit)
{
    hit = (ReliefHit)0;
    hit.t = tMax;
    const InstanceRecord inst = instances[instance];
    Relief r;
    bool lattice = ReliefLoad(inst, primitive, r);
    float t0, t1;
    if (lattice && (!ReliefLayer(r, o, d, tMin, tMax, t0, t1) || ReliefAcrossSeam(r, o + d * tMin, d)))
        return false;   // the ray misses the layer, floor and all, or would meet it from the side
    const float3 cameraLocal = mul(worldToObject, float4(cameraPos, 1.0));
    int lod = lattice ? ReliefLod(inst, r, o + d * t0, cameraLocal) : 0;
    bool found = false;
    [loop]
    for (uint pass = 0; lattice && pass < 2u; ++pass)
    {
        float2 l0, l1, reachLo, reachHi;
        lattice = ReliefLattice(r, lod) && ReliefFootprint(r, o, d, t0, t1, l0, l1, reachLo, reachHi);
        if (!lattice)
            break;
        found = ReliefWalk(r, o, d, tMin, t0, t1, l0, l1, reachLo, reachHi, anyHit, hit);
        if (!(found && anyHit))
            found = ReliefCutFaces(r, o, d, tMin, hit) || found;
        if (!found || anyHit)
            break;
        const int lodHit = ReliefLod(inst, r, o + d * hit.t, cameraLocal);
        if (lodHit == lod || pass > 0u)
            break;
        lod = lodHit;
        hit = (ReliefHit)0;
        hit.t = tMax;
        found = false;
    }
    // The floor from behind lies inside the solid under the relief: a ray there came through a neighbour's hollow (a
    // lintel's front, sunk deep, showed its end's floor through it as a black band). The flat triangle either way.
    if (!found && !(lattice && dot(d, r.plane) > 0.0))
        found = ReliefFloor(r, lattice ? r.floorHeight * r.scale : 0.0, o, d, tMin, hit);
    return found;
}
