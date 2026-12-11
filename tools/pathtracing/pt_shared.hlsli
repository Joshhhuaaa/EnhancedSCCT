// Shared raytracing, triangle fetch, PBR BRDF, and light-grid helpers for pt_primary, pt_direct, pt_indirect.

#include "common.hlsli"

#define PT_RS_BASE "CBV(b0), SRV(t0), SRV(t1), SRV(t2), SRV(t3), SRV(t4), SRV(t5), " \
    "DescriptorTable(UAV(u0, space=1, numDescriptors=17, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "DescriptorTable(SRV(t0, space=2, numDescriptors=unbounded, flags=DESCRIPTORS_VOLATILE)), " \
    "UAV(u0, space=3), " \
    "DescriptorTable(SRV(t0, space=4, numDescriptors=13, flags=DESCRIPTORS_VOLATILE)), " \
    "StaticSampler(s0, filter=FILTER_MIN_MAG_MIP_LINEAR, addressU=TEXTURE_ADDRESS_WRAP, addressV=TEXTURE_ADDRESS_WRAP, addressW=TEXTURE_ADDRESS_WRAP)"
// The tracing passes': the base, then (root parameter 11) the flat markers of relief, apart from the scene or the scene
// itself (pt_primary.hlsl reliefMarkers), (12) the emissive lighting's lights (pt_emitters.hlsli emitData). The fog's,
// sky's and water's signatures extend the base.
#define PT_RS PT_RS_BASE ", SRV(t6), UAV(u1, space=3)"

#define FAR_RAY 1.0e6

RaytracingAccelerationStructure scene : register(t0);
ByteAddressBuffer vertices : register(t1);
ByteAddressBuffer indices  : register(t2);
StructuredBuffer<InstanceRecord> instances : register(t3);
StructuredBuffer<LightRecord> lights : register(t4);
ByteAddressBuffer lightGrid : register(t5);
Texture2D<float4> textures[] : register(t0, space2);
RWByteAddressBuffer pickOut : register(u0, space3);
// SCCT's own shaders (pt_raster.cpp), display resolution, unjittered. Albedo: the world shaders with lighting off,
// alpha > 0 where drawn. Reflection: the environment cubemap passes with a white cubemap, the reflection's strength.
// Normal: the world-space shading normal the world shaders light with. Specular: r mask, g exponent, a coverage.
// t2 and t3 are the composite's effects and unlit layers.
Texture2D<float4> rasterAlbedo     : register(t0, space4);
Texture2D<float4> rasterReflection : register(t1, space4);
Texture2D<float4> rasterNormal     : register(t4, space4);
Texture2D<float4> rasterSpecular   : register(t5, space4);
Texture2D<float4> rasterAmbient    : register(t6, space4);
// Receiver: which object a pixel belongs to, for its light list (ReceiverLights)
Texture2D<float4> rasterReceiver   : register(t7, space4);
// Vertex normal: the interpolated vertex normal, the frame the game's lighting halves vectors in
Texture2D<float4> rasterVertexNormal : register(t8, space4);
Texture2D<float4> rasterOmniFalloff  : register(t9, space4);
Texture2D<float4> rasterGameSpecular : register(t10, space4);   // with FLAG_RASTER_AMBIENT
// Rain normal: the normal the game's specular reflects the view about, the normal map blended towards the rain's
// droplets on surfaces facing up into it (raster_surface.hlsl COLOR3). Diffuse light keeps rasterNormal.
Texture2D<float4> rasterRainNormal   : register(t11, space4);
// The normal the game's normal-mapped environment passes reflect about times their strength, alpha that strength
// (raster_reflection.hlsl); with FLAG_RASTER_SURFACE
Texture2D<float4> rasterReflectionNormal : register(t12, space4);
SamplerState linearWrap : register(s0);

#include "pt_water.hlsli"

struct Triangle
{
    float3 p0, p1, p2;
    float3 n;
    float2 uv;
    float2 uv0, uv1, uv2;
    float2 nUv;
    float2 nUv0, nUv1, nUv2;
};

// A normal packed octahedral as two snorm16 (gather.hlsl PackNormal); 0 for none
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

float3 VertexNormal(InstanceRecord inst, uint vertex)
{
    if ((inst.flags & INST_FLAG_VERTEX_COLOUR) != 0u)
        return UnpackNormal(vertices.Load(vertex * VERTEX_STRIDE + 12));
    return asfloat(vertices.Load3(vertex * VERTEX_STRIDE + 12));
}

// Glass the game colours per vertex (INST_FLAG_VERTEX_COLOUR): the colour at a hit. Any other surface: no colour, opaque
float4 VertexColour(InstanceRecord inst, uint primitive, float2 bary)
{
    if ((inst.flags & INST_FLAG_VERTEX_COLOUR) == 0u)
        return float4(0, 0, 0, 1);
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 w = float3(1.0 - bary.x - bary.y, bary.x, bary.y);
    float4 c = 0;
    [unroll]
    for (uint k = 0; k < 3; ++k)
    {
        const uint p = vertices.Load(idx[k] * VERTEX_STRIDE + 16);
        c += float4(p & 0xFF, (p >> 8) & 0xFF, (p >> 16) & 0xFF, p >> 24) / 255.0 * w[k];
    }
    return c;
}

Triangle LoadTriangle(InstanceRecord inst, uint primitive, float2 bary)
{
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 w = float3(1.0 - bary.x - bary.y, bary.x, bary.y);

    Triangle t;
    t.p0 = asfloat(vertices.Load3(idx.x * VERTEX_STRIDE));
    t.p1 = asfloat(vertices.Load3(idx.y * VERTEX_STRIDE));
    t.p2 = asfloat(vertices.Load3(idx.z * VERTEX_STRIDE));
    t.n = VertexNormal(inst, idx.x) * w.x + VertexNormal(inst, idx.y) * w.y + VertexNormal(inst, idx.z) * w.z;
    const float2 raw0 = asfloat(vertices.Load2(idx.x * VERTEX_STRIDE + 24));
    const float2 raw1 = asfloat(vertices.Load2(idx.y * VERTEX_STRIDE + 24));
    const float2 raw2 = asfloat(vertices.Load2(idx.z * VERTEX_STRIDE + 24));
    t.uv0 = float2(dot(float4(raw0, 0.0, 1.0), inst.uvRowU), dot(float4(raw0, 0.0, 1.0), inst.uvRowV));
    t.uv1 = float2(dot(float4(raw1, 0.0, 1.0), inst.uvRowU), dot(float4(raw1, 0.0, 1.0), inst.uvRowV));
    t.uv2 = float2(dot(float4(raw2, 0.0, 1.0), inst.uvRowU), dot(float4(raw2, 0.0, 1.0), inst.uvRowV));
    t.uv = t.uv0 * w.x + t.uv1 * w.y + t.uv2 * w.z;
    // The normal map's UV from the texcoord, or from the object-space position (a puddle's ripples, its glass
    // environment pass: retail-vs3.asm 0x11120588 o0.zw with c22.z set)
    const bool fromPosition = (inst.flags & INST_FLAG_NORMAL_UV_POSITION) != 0u;
    const float4 n0 = fromPosition ? float4(t.p0, 1.0) : float4(raw0, 0.0, 1.0);
    const float4 n1 = fromPosition ? float4(t.p1, 1.0) : float4(raw1, 0.0, 1.0);
    const float4 n2 = fromPosition ? float4(t.p2, 1.0) : float4(raw2, 0.0, 1.0);
    t.nUv0 = float2(dot(n0, inst.normalUvRowU), dot(n0, inst.normalUvRowV));
    t.nUv1 = float2(dot(n1, inst.normalUvRowU), dot(n1, inst.normalUvRowV));
    t.nUv2 = float2(dot(n2, inst.normalUvRowU), dot(n2, inst.normalUvRowV));
    t.nUv = t.nUv0 * w.x + t.nUv1 * w.y + t.nUv2 * w.z;
    return t;
}

// The base texture (linear), without the instance's tint
float4 SampleTexel(InstanceRecord inst, float2 uv, float lod)
{
    float4 texel = 1.0;
    if (inst.texture != NO_TEXTURE)
        texel = textures[NonUniformResourceIndex(inst.texture)].SampleLevel(linearWrap, uv, lod);
    if (inst.decodeSrgb)
        texel.rgb = select(texel.rgb <= 0.04045, texel.rgb / 12.92, pow((texel.rgb + 0.055) / 1.055, 2.4));
    return texel;
}

float4 SampleAlbedo(InstanceRecord inst, float2 uv, float lod)
{
    return SampleTexel(inst, uv, lod) * inst.tint;
}

bool AlphaPasses(uint instance, uint primitive, float2 bary)
{
    const InstanceRecord inst = instances[instance];
    const Triangle t = LoadTriangle(inst, primitive, bary);
    const float alpha = SampleAlbedo(inst, t.uv, 0).a;
    if ((inst.flags & INST_FLAG_DECAL) != 0u)
    {
        // Alpha-blended decals use stochastic coverage; the temporal denoiser/upscaler resolves it into a soft blend
        const uint h = Hash(asuint(bary.x * 8192.0) * 73856093u ^ asuint(bary.y * 8192.0) * 19349663u ^
                            primitive * 83492791u ^ frameIndex * 2654435761u);
        return alpha > float(h >> 8) * (1.0 / 16777216.0);
    }
    return alpha >= inst.alphaRef;
}

#include "relief.hlsli"

struct Hit
{
    bool     hit;
    uint     instance;
    uint     primitive;
    float2   bary;
    float    t;
    float3x4 objectToWorld;
    float3x3 worldToObject;
    // Real relief (relief.hlsli): bary is the triangle's at the lattice point hit; the point and the cell's normal
    bool     relief;
    float3   reliefLocal;    // object space
    float3   reliefNormal;   // object space, unnormalized
};

// Virtual geometry (FLAG_VG, vg.hlsl): the acceleration structure's entries from the first one the VG table names
// (lightGrid after the receivers: that entry, then per section its vertices' bytes and its indices' and parents' words
// in the arenas) are sections of diced relief. A hit on one is the hit on the mesh's own triangle it was diced from, as
// real relief's is (Hit.relief): that triangle's barycentrics at the point met, the point and the face met there.
#define VG_TABLE_BASE   617856u
#define VG_VERTEX_BYTES 20u
// The sections the camera sees: per section entry of the frame the frame's index + 1, stored by the primary rays
// (pt_backend_internal.hpp VgSeenOffset; read back to dice what is seen finer than what is hidden)
#define VG_SEEN         139520u

bool VgOn()
{
    return (lightGridSide & FLAG_VG) != 0u;
}

bool VgSection(uint entry, out uint section)
{
    section = 0u;
    if (!VgOn())
        return false;
    const uint first = lightGrid.Load(VG_TABLE_BASE * 4u);
    if (entry < first)
        return false;
    section = entry - first;
    return true;
}

void VgResolve(inout Hit h, uint section)
{
    const uint3 at = lightGrid.Load3((VG_TABLE_BASE + 1u + section * 3u) * 4u);
    const uint3 v = indices.Load3((at.y + h.primitive * 3u) * 4u);
    const uint parent = indices.Load((at.z + h.primitive) * 4u);
    const uint a0 = at.x + v.x * VG_VERTEX_BYTES, a1 = at.x + v.y * VG_VERTEX_BYTES, a2 = at.x + v.z * VG_VERTEX_BYTES;
    const float3 p0 = asfloat(vertices.Load3(a0)), p1 = asfloat(vertices.Load3(a1)), p2 = asfloat(vertices.Load3(a2));
    const float2 b0 = asfloat(vertices.Load2(a0 + 12u)), b1 = asfloat(vertices.Load2(a1 + 12u)), b2 = asfloat(vertices.Load2(a2 + 12u));
    const float w = 1.0 - h.bary.x - h.bary.y;
    h.reliefLocal = p0 * w + p1 * h.bary.x + p2 * h.bary.y;
    h.reliefNormal = cross(p1 - p0, p2 - p0);
    // Debug view 7 (wireframe): the diced triangle's own barycentrics, its edges drawn (pt_primary.hlsl ShadeSurface)
    if (debugView != 7u)
        h.bary = b0 * w + b1 * h.bary.x + b2 * h.bary.y;
    h.primitive = parent;
    h.relief = true;
}

Hit TraceClosestRange(float3 origin, float3 direction, float tMin, float tMax, uint instanceMask, bool markSeen = false)
{
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = tMin;
    ray.TMax = tMax;

    // PT_NO_BOX_RELIEF: the passes' variant for virtual geometry with no relief in its boxes (pt_backend_render.cpp
    // BoxReliefFree): the boxes skipped and their search compiled out, 64 registers fewer in pt_direct.hlsl
#ifdef PT_NO_BOX_RELIEF
    RayQuery<RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES> q;
    q.TraceRayInline(scene, RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES, instanceMask, ray);
#else
    RayQuery<RAY_FLAG_NONE> q;
    q.TraceRayInline(scene, RAY_FLAG_NONE, instanceMask, ray);
#endif
    ReliefHit relief = (ReliefHit)0;
    while (q.Proceed())
    {
#ifndef PT_NO_BOX_RELIEF
        if (q.CandidateType() == CANDIDATE_PROCEDURAL_PRIMITIVE)
        {
            ReliefHit candidate;
            if (ReliefIntersect(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateWorldToObject3x4(),
                    q.CandidateObjectRayOrigin(), q.CandidateObjectRayDirection(), tMin, q.CommittedRayT(), false, candidate))
            {
                relief = candidate;
                q.CommitProceduralPrimitiveHit(candidate.t);
            }
        }
        else
#endif
        if (q.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE &&
            AlphaPasses(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateTriangleBarycentrics()))
            q.CommitNonOpaqueTriangleHit();
    }

    Hit h = (Hit)0;
    const uint status = q.CommittedStatus();
    h.hit = status == COMMITTED_TRIANGLE_HIT || status == COMMITTED_PROCEDURAL_PRIMITIVE_HIT;
    if (h.hit)
    {
        h.instance = q.CommittedInstanceID();
        h.primitive = q.CommittedPrimitiveIndex();
        h.t = q.CommittedRayT();
        h.objectToWorld = q.CommittedObjectToWorld3x4();
        h.worldToObject = (float3x3)q.CommittedWorldToObject3x4();
        h.relief = status == COMMITTED_PROCEDURAL_PRIMITIVE_HIT;
        h.bary = h.relief ? relief.bary : q.CommittedTriangleBarycentrics();
        // the point on the object-space ray the relief was met on (ReliefHit.t is the committed t)
        h.reliefLocal = h.relief ? q.CommittedObjectRayOrigin() + q.CommittedObjectRayDirection() * h.t : 0.0;
        h.reliefNormal = relief.normal;
        uint section;
        if (status == COMMITTED_TRIANGLE_HIT && VgSection(q.CommittedInstanceIndex(), section))
        {
            if (markSeen && (lightGridSide & FLAG_VG_PROBE_NO_SEEN) == 0u)
                pickOut.Store(VG_SEEN + section * 4u, frameIndex + 1u);
            VgResolve(h, section);
        }
    }
    return h;
}

// As TraceClosestRange, for rays that never meet real relief (the sky zone, glass): its boxes skipped, which keeps the
// relief's search out of these sites
Hit TraceTrianglesRange(float3 origin, float3 direction, float tMin, float tMax, uint instanceMask)
{
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = tMin;
    ray.TMax = tMax;

    RayQuery<RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES> q;
    q.TraceRayInline(scene, RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES, instanceMask, ray);
    while (q.Proceed())
    {
        if (q.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE &&
            AlphaPasses(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateTriangleBarycentrics()))
            q.CommitNonOpaqueTriangleHit();
    }

    Hit h = (Hit)0;
    h.hit = q.CommittedStatus() == COMMITTED_TRIANGLE_HIT;
    if (h.hit)
    {
        h.instance = q.CommittedInstanceID();
        h.primitive = q.CommittedPrimitiveIndex();
        h.bary = q.CommittedTriangleBarycentrics();
        h.t = q.CommittedRayT();
        h.objectToWorld = q.CommittedObjectToWorld3x4();
        h.worldToObject = (float3x3)q.CommittedWorldToObject3x4();
        uint section;
        if (VgSection(q.CommittedInstanceIndex(), section))
            VgResolve(h, section);
    }
    return h;
}

Hit TraceClosestMask(float3 origin, float3 direction, float tMax, uint instanceMask)
{
    return TraceClosestRange(origin, direction, 0.0, tMax, instanceMask);
}

// Instance masks (pt_backend_scene.cpp WriteInstance): 0x01 opaque, 0x02 shadow casters, 0x04 translucent; 0x08 and
// 0x10 the opaque and translucent geometry the game did not draw this frame, which only secondary rays hit; 0x80 the
// flat triangles of real relief, for the rays that skip its boxes (pt_bounce.hlsli VisibleOpaque)
#define MASK_SECONDARY      0x09u
#define MASK_REFLECTION     0x1Du

Hit TraceClosest(float3 origin, float3 direction, float tMax)
{
    return TraceClosestMask(origin, direction, tMax, MASK_SECONDARY);
}

// A cut-out layer laid on a surface (a crater or its rim over a floor) casts no shadow onto the surface it lies on: the
// game's shadows never catch it, and its parallax shows the layer sunk into that surface. The layers of one crater lie
// up to some 30 units off each other's planes. The surface lit (origin, its normal receiverN) lies within LAYER_GAP of
// the layer's plane and faces as the layer does: a grass card or a fence stands across the ground and still shadows it.
// receiverN zero (a point in the air): no layer is skipped. Own water (INST_FLAG_OWN_WATER) is a body over what it
// covers, no layer: the floor under shallow water still gets its light through the surface.
#define LAYER_GAP 30.0
#define LAYER_PARALLEL 0.9

bool OnLayerPlane(uint instance, uint primitive, float3x4 objectToWorld, float3 origin, float3 receiverN)
{
    const InstanceRecord inst = instances[instance];
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 p0 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.x * VERTEX_STRIDE)), 1.0));
    const float3 p1 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.y * VERTEX_STRIDE)), 1.0));
    const float3 p2 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.z * VERTEX_STRIDE)), 1.0));
    const float3 c = cross(p1 - p0, p2 - p0);
    const float area = length(c);
    const float receiverLength = length(receiverN);
    return (inst.flags & INST_FLAG_OWN_WATER) == 0u && area > 1e-8 && receiverLength > 1e-4 &&
        abs(dot(c, receiverN)) > LAYER_PARALLEL * area * receiverLength &&
        abs(dot(origin - p0, c)) < LAYER_GAP * area;
}

// Whether the point p of a face without relief (its corners c0..c2, world space) lies in a relief's hollow. Relief only
// sinks below the surface the game drew, so a face that hangs down from a relief's edge (a slab's end below its top)
// stands up out of the solid by up to the relief's depth along that edge: the relief carves it away with the rest of the
// solid. Such a face has no corner above the relief's plane: a wall standing on a relief floor rises above it, and its
// foot stays where the floor sinks. Nor does it lie along the plane (a floor under a relief rug laid on it). Only the
// part above the relief's surface goes; below it the face is the solid's side. A probe of no length at p meets the
// relief triangles whose boxes hold it. PathTracingReliefCarve (FLAG_RELIEF_CARVE).

bool ReliefCarved(float3 p, float3 c0, float3 c1, float3 c2)
{
    RayDesc probe;
    probe.Origin = p;
    probe.Direction = float3(0.0, 0.0, 1.0);
    probe.TMin = 0.0;
    probe.TMax = 1e-3;
    RayQuery<RAY_FLAG_SKIP_TRIANGLES> q;
    q.TraceRayInline(scene, RAY_FLAG_SKIP_TRIANGLES, 0x03, probe);
    bool carved = false;
    while (q.Proceed())
    {
        const InstanceRecord inst = instances[q.CandidateInstanceID()];
        Relief r;
        if (!ReliefLoad(inst, q.CandidatePrimitiveIndex(), r))
            continue;
        const float3x4 toObject = q.CandidateWorldToObject3x4();
        const float3 lp = mul(toObject, float4(p, 1.0)) - r.p0;
        const float3 l0 = mul(toObject, float4(c0, 1.0)) - r.p0;
        const float3 l1 = mul(toObject, float4(c1, 1.0)) - r.p0;
        const float3 l2 = mul(toObject, float4(c2, 1.0)) - r.p0;
        const float down = r.floorHeight * r.scale;   // the relief's depth, negative
        const float slack = 0.02 * abs(down) + 0.01;
        const float3 lf = cross(l1 - l0, l2 - l0);
        const float s = dot(lp, r.plane);
        if (max(max(dot(l0, r.plane), dot(l1, r.plane)), dot(l2, r.plane)) > slack ||
            abs(dot(lf, r.plane)) > 0.7 * length(lf) || s > slack || s < down)
            continue;
        // Where p lies over the triangle: its barycentrics on the plane
        const float3 v = lp - r.plane * s;
        const float g11 = dot(r.e1, r.e1), g12 = dot(r.e1, r.e2), g22 = dot(r.e2, r.e2);
        const float gram = g11 * g22 - g12 * g12;
        if (!(gram > 0.0))
            continue;
        // A face that meets the relief's edge from beyond it (the front of what a slab abuts) lies off the triangle by
        // less than the relief's depth: the relief's height at the edge there
        const float v1 = dot(v, r.e1), v2 = dot(v, r.e2);
        float3 b = float3(0.0, (g22 * v1 - g12 * v2) / gram, (g11 * v2 - g12 * v1) / gram);
        b.x = 1.0 - b.y - b.z;
        b = max(b, 0.0);
        b /= b.x + b.y + b.z;
        if (length(v - r.e1 * b.y - r.e2 * b.z) > abs(down) + slack)
            continue;
        const float3 cameraLocal = mul(toObject, float4(cameraPos, 1.0));
        if (!ReliefLattice(r, ReliefLod(inst, r, lp + r.p0, cameraLocal)))
            continue;
        if (s > ReliefHeightAt(r, b.yz) * r.scale)
        {
            carved = true;
            q.Abort();
        }
    }
    return carved;
}

// Graphics.PathTracingReliefCarve (default 0): off, nothing of the carving runs. Nor with virtual geometry: no boxes to
// probe
bool CarveOn()
{
    return (lightGridSide & (FLAG_RELIEF | FLAG_RELIEF_CARVE | FLAG_VG)) == (FLAG_RELIEF | FLAG_RELIEF_CARVE);
}

// Whether a relief carves away the point p of the triangle `primitive` of `instance` (ReliefCarved)
bool FaceCarved(InstanceRecord inst, uint primitive, float3x4 objectToWorld, float3 p)
{
    if (!CarveOn())
        return false;
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 c0 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.x * VERTEX_STRIDE)), 1.0));
    const float3 c1 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.y * VERTEX_STRIDE)), 1.0));
    const float3 c2 = mul(objectToWorld, float4(asfloat(vertices.Load3(idx.z * VERTEX_STRIDE)), 1.0));
    return ReliefCarved(p, c0, c1, c2);
}

// Triangles without relief a relief may carve away (FaceCarved): the opaque surfaces the game draws. Of relief, those
// at an outside corner of another (relief.hlsli ReliefCorner), and in camera rays those crossed on the way to a relief
// (pt_primary.hlsl ReliefCrossing).
bool Carvable(InstanceRecord inst)
{
    return (inst.flags & (INST_FLAG_TRANSLUCENT | INST_FLAG_WATER | INST_FLAG_DECAL | INST_FLAG_SKY | INST_FLAG_RELIEF)) == 0u;
}

float3 FresnelSchlick(float3 F0, float cosTheta)
{
    const float m = 1.0 - saturate(cosTheta);
    const float m2 = m * m;
    return F0 + (1.0 - F0) * (m2 * m2 * m);
}

// Graphics.PathTracingGlassShadows (default 1): light through glass and water (GlassTransmit)
#define FLAG_GLASS_SHADOWS (1u << 28)

// Light through glass and water on its way to a point: the share of it (linear colour) the panes on the way let through.
// The shadow rays (mask 0x02) skip glass and water (0x04, and 0x10 for those the game did not draw this frame); a ray of
// their own meets every pane, in any order (GlassThrough at each). A glass layer lets through what the camera sees
// through it, 1 - its alpha (texture alpha * vertex alpha * the material's opacity: the wires of wired glass stop the
// light, the clear glass between dims it), coloured as far as the layer lies there (its alpha) by its colour's hue (the
// base texture times the material's colour, brought to its brightest channel); every layer the game lays over the pane
// (nextLayer) as the camera sees them; water takes off what its surface reflects (Fresnel, IOR 1.333), and a puddle drawn
// with the glass shaders its base layer as glass does. A layer lying on the surface lit (OnLayerPlane: a puddle on its
// ground, grime on glass) leaves its light alone. receiverN zero: none is skipped.
#define GLASS_RAY_MASK 0x14u
#define GLASS_SHADOW_STACK 4u
#define GLASS_RAY_FLAGS (RAY_FLAG_FORCE_NON_OPAQUE | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES)

bool GlassShadowsOn()
{
    return (lightGridSide & FLAG_GLASS_SHADOWS) != 0u;
}

// pt_direct.hlsl (WATER_CAUSTIC_SPLIT): own water's caustics are not laid on the shadow rays here; that pass lays them
// itself after each ray (a value held through the traversal spilled registers on RDNA4), the strongest light's on the
// albedo, not on the denoised light (the light under rippling water changes from frame to frame where nothing moves:
// the denoiser smears it)
// Own water above a camera hit (pt_primary.hlsl): S_F0.a = +-(OWN_WATER_DEPTH_BASE + its depth there), the sign the
// relief flag (the composite's >= 0.5)
#define OWN_WATER_DEPTH_BASE 2.0

// One pane a glass ray meets (a candidate of its query): what it lets through times through; false once nearly nothing is
// left (the ray may end)
bool GlassThrough(inout float3 through, uint id, uint primitive, float3x4 toWorld, float2 bary, float3 origin, float3 direction,
    float3 receiverN)
{
    if (OnLayerPlane(id, primitive, toWorld, origin, receiverN))
        return true;
    const InstanceRecord head = instances[id];
    if ((head.flags & INST_FLAG_WATER) != 0u)
    {
        const Triangle t = LoadTriangle(head, primitive, bary);
        const float3 c = mul((float3x3)toWorld, cross(t.p1 - t.p0, t.p2 - t.p0));
        const float len = length(c);
        through *= 1.0 - FresnelSchlick(0.02, len > 1e-12 ? abs(dot(c, direction)) / len : 1.0).x;
        // Own water's caustics (Graphics.PathTracingWaterCaustics): light down through its surface onto a point under it.
        // The crossing is on its flat plane, where the ray from the point meets it.
#ifndef WATER_CAUSTIC_SPLIT
        if ((head.flags & INST_FLAG_OWN_WATER) != 0u && (waterInfo.x & WATER_CAUSTICS) != 0u && direction.z > 0.05 &&
            abs(c.z) > 0.9 * len)
        {
            const float planeZ = mul(toWorld, float4(t.p0, 1.0)).z;
            const float depth = planeZ - origin.z;
            if (depth > 0.0)
            {
                const float2 crossing = origin.xy + direction.xy * (depth / direction.z);
                const bool ripples = RipplesOn() && abs(planeZ - WaterGridPlane()) < WATER_PLANE_BAND;
                through *= WaterCaustic(crossing, depth, ripples);
            }
        }
#endif
    }
    // Each glass layer the game lays over this surface: only the top one is in the scene, the rest follow it
    // (pt_backend_scene.cpp LinkGlassLayers: wired glass's wires are a layer under its pane)
    // (own water, INST_FLAG_OWN_WATER: none, the game's layers are not drawn)
    if ((head.flags & INST_FLAG_WATER) == 0u || (head.flags & (INST_FLAG_GLASS_SHADERS | INST_FLAG_OWN_WATER)) == INST_FLAG_GLASS_SHADERS)
    {
        uint record = id;
        for (uint stack = 0u; stack < GLASS_SHADOW_STACK && record != NO_LAYER; ++stack)
        {
            const InstanceRecord li = instances[record];
            const float4 texel = SampleTexel(li, LoadTriangle(li, primitive, bary).uv, 0.0);
            const float alpha = saturate(texel.a * li.tint.a * VertexColour(li, primitive, bary).a);
            const float3 colour = saturate(texel.rgb * li.tint.rgb);
            const float peak = max(colour.r, max(colour.g, colour.b));
            // Where the layer lies (alpha), its colour's hue; where it is open, nothing
            through *= (1.0 - alpha) * lerp(1.0, peak > 0.02 ? colour / peak : 1.0, alpha);
            record = li.nextLayer;
        }
    }
    if (max(through.r, max(through.g, through.b)) >= 0.002)
        return true;
    through = 0.0;
    return false;
}

// What glass and water let through from origin + direction * tMin to origin + direction * distance (Visible traces it in
// its own query)
float3 GlassTransmit(float3 origin, float3 direction, float tMin, float distance, float3 receiverN)
{
    float3 through = 1.0;
    if (!GlassShadowsOn())
        return through;
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = tMin;
    ray.TMax = distance;
    RayQuery<GLASS_RAY_FLAGS> q;
    q.TraceRayInline(scene, GLASS_RAY_FLAGS, GLASS_RAY_MASK, ray);
    while (q.Proceed())
        if (!GlassThrough(through, q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateObjectToWorld3x4(),
                q.CandidateTriangleBarycentrics(), origin, direction, receiverN))
            q.Abort();
    return through;
}

// A face a relief carves away (FaceCarved) casts no shadow where it is carved: the first hit found is looked at, and
// where it is such a face the ray looks again for the nearest hits, on past each of them. Unshadowed, the same query site
// traces the glass and water on the way (GlassThrough, a pass of its own: a second query site spilled registers in
// pt_direct.hlsl on RDNA4). Returns what reaches the point of the light, linear: 0 shadowed, 1 lit, between through glass.
// tMin: where the ray starts along its direction (a ray from a two-sided surface's front side through to its back:
// pt_direct.hlsl). nearEnd, in the emissive lighting's variant (PT_EMIT_LIGHTING) only: how far along the ray the boxes'
// relief is searched; on from there the ray meets relief as its flat triangles (mask 0x80, as VisibleFlat), a pass of
// its own. The search costs per box the ray goes through, not per unit of length searched, so along the long rays to the
// glowing surfaces it cost most of the direct pass's time at the lighthouse (46 ms); the near stretch keeps a surface's
// relief's shadows on itself. In the pass's other variants the stretch spilled registers on RDNA4.
float3 Visible(float3 origin, float3 direction, float distance, float3 receiverN, float tMin = 0.0, float nearEnd = FAR_RAY)
{
    float tStart = tMin;
    uint flags = RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH;
    uint mask = 0x02u;
    float3 through = 1.0;
#ifdef PT_EMIT_LIGHTING
    float tEnd = min(distance, max(nearEnd, tMin));
#else
    const float tEnd = distance;
#endif
    [loop]
    for (uint pass = 0u; pass < 5u; ++pass)
    {
        RayDesc ray;
        ray.Origin = origin;
        ray.Direction = direction;
        ray.TMin = tStart;
        ray.TMax = tEnd;

        // Bit 0 (0x01) = visible to primary/GI/reflection rays; Bit 1 (0x02) = casts shadows.
        // Emissive bulbs and light panels omit bit 1 so they never self-shadow their own local light source.
#ifdef PT_NO_BOX_RELIEF
        RayQuery<RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES> q;
        q.TraceRayInline(scene, flags | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES, mask, ray);
#else
        RayQuery<RAY_FLAG_NONE> q;
        q.TraceRayInline(scene, flags, mask, ray);
#endif
        while (q.Proceed())
        {
            if (mask == GLASS_RAY_MASK)
            {
                if (!GlassThrough(through, q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateObjectToWorld3x4(),
                        q.CandidateTriangleBarycentrics(), origin, direction, receiverN))
                    q.Abort();
            }
#ifndef PT_NO_BOX_RELIEF
            else if (q.CandidateType() == CANDIDATE_PROCEDURAL_PRIMITIVE)
            {
                ReliefHit relief;
                if (ReliefIntersect(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateWorldToObject3x4(),
                        q.CandidateObjectRayOrigin(), q.CandidateObjectRayDirection(), tStart, q.CommittedRayT(),
                        flags != RAY_FLAG_NONE, relief))
                    q.CommitProceduralPrimitiveHit(relief.t);
            }
#endif
            else if (q.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE &&
                !OnLayerPlane(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateObjectToWorld3x4(), origin, receiverN) &&
                AlphaPasses(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateTriangleBarycentrics()))
                q.CommitNonOpaqueTriangleHit();
        }
        if (mask == GLASS_RAY_MASK)
            return through;
        // A triangle without relief, or one of relief at an outside corner of another (ReliefCorner: a slab's side above
        // its sunken top). The hit's record only of a hit: with none, the instance index is undefined (on RDNA4 one far past
        // the records, whose read page-faulted the GPU in the emissive lighting's shadow rays)
        const InstanceRecord inst = instances[q.CommittedStatus() != COMMITTED_NOTHING ? q.CommittedInstanceID() : 0u];
#ifdef PT_EMIT_LIGHTING
        // The far stretch meets relief flat and carves nothing (as VisibleFlat)
        const bool farStretch = (flags & RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES) != 0u;
#else
        const bool farStretch = false;
#endif
        const bool candidate = !CarveOn() || farStretch ? false : q.CommittedStatus() == COMMITTED_TRIANGLE_HIT ? Carvable(inst)
            : q.CommittedStatus() == COMMITTED_PROCEDURAL_PRIMITIVE_HIT &&
              ReliefCorner(inst, q.CommittedPrimitiveIndex(), 0.0, false);
        if (!candidate || !FaceCarved(inst, q.CommittedPrimitiveIndex(), q.CommittedObjectToWorld3x4(),
                origin + direction * q.CommittedRayT()))
        {
            if (q.CommittedStatus() != COMMITTED_NOTHING)
                return 0.0;
#ifdef PT_EMIT_LIGHTING
            // The near stretch unshadowed: the rest of the way, relief as its flat triangles
            if (tEnd < distance)
            {
                tStart = tEnd;
                tEnd = distance;
                mask = VgOn() ? 0x02u : 0x82u;
                flags = RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES;
                continue;
            }
#endif
            if (!GlassShadowsOn())
                return through;
            // Unshadowed: the glass on the way, from where the ray started
            mask = GLASS_RAY_MASK;
            flags = GLASS_RAY_FLAGS;
            tStart = tMin;
            continue;
        }
        if (flags != RAY_FLAG_NONE)
            flags = RAY_FLAG_NONE;   // the first hit found was one: the nearest ones from the start
        else
            tStart = q.CommittedRayT() * (1.0 + 1e-4) + 0.01;
    }
    return 0.0;
}

// As Visible, real relief as its flat triangles (mask 0x80): for rays from points off any relief (in the air, on glass,
// at a bounce, which meets relief flat: pt_bounce.hlsli TraceBounce), which keeps the relief's search out of these sites.
// Virtual geometry is triangles: the diced relief itself, not the flat ones
bool VisibleFlat(float3 origin, float3 direction, float distance, float3 receiverN)
{
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = 0.0;
    ray.TMax = distance;

    // Bit 0 (0x01) = visible to primary/GI/reflection rays; Bit 1 (0x02) = casts shadows.
    // Emissive bulbs and light panels omit bit 1 so they never self-shadow their own local light source.
    RayQuery<RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES> q;
    q.TraceRayInline(scene, RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES, VgOn() ? 0x02u : 0x82u, ray);
    while (q.Proceed())
    {
        if (q.CandidateType() == CANDIDATE_NON_OPAQUE_TRIANGLE &&
            !OnLayerPlane(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateObjectToWorld3x4(), origin, receiverN) &&
            AlphaPasses(q.CandidateInstanceID(), q.CandidatePrimitiveIndex(), q.CandidateTriangleBarycentrics()))
            q.CommitNonOpaqueTriangleHit();
    }
    return q.CommittedStatus() == COMMITTED_NOTHING;
}

// How far the game's environment pass sharpens the traced reflection toward a mirror (roughness 0.03): as far as the
// pass is strong, all the way from ENV_SHARP_FULL. A faint pass (the bank's velvet curtains, 0.1) only glosses the
// surface: made a mirror, Fresnel turned it into a sharp coat at grazing angles, rubber.
#define ENV_SHARP_FULL 0.5
float EnvSharpness(float envRefl)
{
    return saturate(envRefl / ENV_SHARP_FULL);
}

// Cloth sheen: a game surface whose environment pass is strongly coloured (the bank's velvet curtains: its cubemap
// times pure red) reflects in that colour, rising toward grazing angles, without the white Fresnel coat of a dielectric
// (that coat made the velvet a white-ish rubber). pt_primary.hlsl stores its F0 (the pass's colour) negated in S_F0
// to mark it; pt_indirect_specular.hlsl weights its rays by SheenColour instead of Fresnel, and on a PBR surface (a loose
// set) the direct pass's lights reflect so too (PbrBrdf).
#define SHEEN_MIN_CHROMA  0.5    // the tint's smallest channel below this share of its largest
#define SHEEN_ROUGHNESS   0.25   // sharp enough that the normal map's folds show as the game's streaks
#define SHEEN_NORMAL      1.4    // the share of the pass's colour reflected head on
#define SHEEN_GRAZING     3.2    // ... and at grazing angles
bool SheenPass(float strength, float3 tint)
{
    return strength > 0.02 && min(tint.r, min(tint.g, tint.b)) < SHEEN_MIN_CHROMA;
}
float3 SheenColour(float3 colour, float NoV)
{
    const float m = 1.0 - saturate(NoV);
    return colour * lerp(SHEEN_NORMAL, SHEEN_GRAZING, m * m);
}

struct ScctSpec
{
    float  roughness;   // perceptual (GGX alpha = roughness^2)
    float3 F0;
    float  metallic;
};

// SCCT's SM3 pixel shader (retail ps_3_0 at 0x1112a950) shades specular as
//   mask * lightSpecular * pow(saturate(R.L), exponent)
// with mask = SpecMask * MaskFactor + MaskLevel and exponent = NormalAlpha * ExpFactor + ExpLevel:
// an unnormalized Phong lobe without Fresnel or metalness. The environment cubemap is a separate additive layer.
// GGX equivalent: Beckmann/GGX alpha = sqrt(2 / (n + 2)), and F0 matches the integrated Phong energy mask * 2/(n+2).
ScctSpec ScctSpecular(InstanceRecord inst, float specMask, float exponent, float envRefl, float wet, float3 envTint = 1.0)
{
    const float3 tint = max(inst.specularColor, 0.0);
    const float tintMax = max(tint.r, max(tint.g, tint.b));
    const float3 hue = tintMax > 1e-3 ? tint / tintMax : float3(1, 1, 1);

    const float n = max(exponent, 1.0);
    const float alpha = sqrt(2.0 / (n + 2.0));
    float rough = sqrt(alpha);
    // SpecularBrightness 128 is SCCT's nominal 1.0 (bytes are scaled by 2/255); 0 disables the authored highlight
    const float highlight = saturate(specMask) * saturate(tintMax * 2.0);
    // Thin two-sided surfaces (cloth, leaves, paper: INST_FLAG_TWO_SIDED) have no dielectric coat: only the game's own
    // highlight and environment pass reflect off them. With one, Fresnel gave the bank's dark red velvet a grey sheen
    // that outweighed its colour (rubber).
    const float coat = (inst.flags & INST_FLAG_TWO_SIDED) != 0u ? 0.0 : 0.02;
    float f0 = coat + highlight * min(6.0 / (n + 2.0), 0.30);
    // What the game gives no highlight (its mask or colour 0: brick, plaster) it lights matte: rough, so its exponent
    // never makes a mirror of it at grazing angles
    rough = lerp(0.9, rough, smoothstep(0.0, 0.25, highlight));

    // The game's environment pass is a sharp cubemap lookup along the reflected view: where it draws one, the traced
    // reflection is as strong as its mask and colour make it (pt_raster.cpp RedrawReflection), and as sharp as that
    // strength (EnvSharpness), in its colour (envTint: the raster reflection layer's, the bank's red velvet reflects red
    // only; a grey reflection there was the rubber look)
    float3 envF0 = 0.0;
    if (envRefl > 0.0)
    {
        envF0 = envRefl * 0.18 * envTint;
        rough = lerp(rough, min(rough, 0.03), EnvSharpness(envRefl));
    }
    if (wet > 0.01)
    {
        // Rain/wet state: SCCT blends a ripple normal map in, it never becomes a mirror
        rough = lerp(rough, min(rough, 0.24), wet * 0.6);
        f0 = lerp(f0, max(f0, 0.035), wet);
    }

    ScctSpec s;
    s.roughness = clamp(rough, 0.05, 0.95);
    s.F0 = saturate(f0 * hue + envF0);
    s.metallic = 0.0;
    if ((inst.flags & INST_FLAG_MIRROR) != 0u)
    {
        s.roughness = 0.03;
        s.metallic = saturate(envRefl);
        s.F0 = lerp(s.F0, float3(0.92, 0.92, 0.92) * hue, s.metallic);
    }
    if (inst.roughnessOverride >= 0.0)
        s.roughness = clamp(inst.roughnessOverride, 0.01, 1.0);
    if (inst.metallicOverride >= 0.0)
        s.metallic = saturate(inst.metallicOverride);
    return s;
}

// A loose PBR set's roughness and metalness maps (INST_FLAG_LOOSE, pt_loose_assets.cpp), each only where the set has it:
// the rest stays what ScctSpecular made of the game's specular terms. A metal's F0 goes from the game's toward its colour.
// The map is the material's own roughness: the game's sharp reflection layer and rain still smooth it as ScctSpecular
// does. The material picker's overrides still win.
void LooseSpecular(InstanceRecord inst, float2 uv, float lod, float3 baseColor, float envRefl, float wet,
                   inout float roughness, inout float metallic, inout float3 F0)
{
    if ((inst.flags & INST_FLAG_LOOSE) == 0u)
        return;
    const uint roughSlot = inst.pbrTextures & NO_SLOT16;
    const uint metalSlot = inst.pbrTextures >> 16;
    if (roughSlot != NO_SLOT16)
    {
        roughness = clamp(textures[NonUniformResourceIndex(roughSlot)].SampleLevel(linearWrap, uv, lod).r, 0.03, 1.0);
        if (envRefl > 0.0)
            roughness = lerp(roughness, min(roughness, 0.03), EnvSharpness(envRefl));
        if (wet > 0.01)
            roughness = lerp(roughness, min(roughness, 0.24), wet * 0.6);
        if (inst.roughnessOverride >= 0.0)
            roughness = clamp(inst.roughnessOverride, 0.01, 1.0);
    }
    if (metalSlot != NO_SLOT16)
    {
        metallic = saturate(textures[NonUniformResourceIndex(metalSlot)].SampleLevel(linearWrap, uv, lod).r);
        if (inst.metallicOverride >= 0.0)
            metallic = saturate(inst.metallicOverride);
        F0 = lerp(F0, baseColor, metallic);
    }
}

// Flags above the light grid side in lightGridSide (pt_backend_render.cpp)
#define FLAG_RASTER_ALBEDO (1u << 17)
#define FLAG_RASTER_REFLECTION (1u << 18)
// The game draws water and glass over the traced image: primary rays see what is behind them
#define FLAG_GAME_TRANSLUCENCY (1u << 19)
#define FLAG_RASTER_SURFACE (1u << 20)
#define FLAG_RASTER_AMBIENT (1u << 21)
// PathTracingParity: direct light only (no bounces), for comparing with the game's image
#define FLAG_PARITY (1u << 22)
#define FLAG_RASTER_RECEIVER (1u << 23)
// Pause key (off by default): the game's ambient term (its baked lighting: lightmaps, vertex colour, the zone's ambient) left out, to look at
// what the traced lights and bounces give on their own
#define FLAG_NO_AMBIENT (1u << 24)
// FLAG_RELIEF (1u << 25): relief.hlsli

// Spatial light grid lookup (lightGridSide^3 cells; high 16 bits carry FLAG_*)
uint2 LightGridCell(float3 worldPos)
{
    const uint side = max(lightGridSide & 0xFFFFu, 1u);
    const uint3 c = uint3(clamp((worldPos - lightGridOrigin) * lightGridScale, 0.0, float(side - 1)));
    const uint cellIndex = c.x + side * (c.y + side * c.z);
    return lightGrid.Load2(cellIndex * 8);
}

// Compute jittered shadow ray direction & distance toward a finite-radius area light for physical soft shadows
// Clear small unlit bulb cores (~3..8cm) around light.position while keeping crisp shadows from shades, bars, and walls:
// how far short of the light a shadow ray stops
float LightFixtureMargin(LightRecord light)
{
    return light.kind == 1 ? clamp(light.sourceRadius * 0.90, 3.0, 5.5) : clamp(light.sourceRadius * 1.15, 4.5, 8.5);
}

void SoftShadowRay(LightRecord light, float3 origin, inout uint rng, out float3 dir, out float dist)
{
    if (light.kind == 2)
    {
        // Directional sun/moon light with angular cone radius
        float3 baseDir = -light.direction;
        float3 t, b;
        BuildBasis(baseDir, t, b);
        const float r = sqrt(Random(rng)) * 0.018;
        const float phi = 2.0 * PI * Random(rng);
        dir = normalize(baseDir + (t * cos(phi) + b * sin(phi)) * r);
        dist = FAR_RAY;
        return;
    }

    const float3 toCenter = light.position - origin;
    const float centerDist = length(toCenter);
    if (centerDist < 1e-3)
    {
        dir = float3(0, 0, 1);
        dist = 0.0;
        return;
    }

    const float3 centerDir = toCenter / centerDist;
    // Keep area-light disk tight so swinging metal lamp shades cast crisp moving shadows
    const float diskR = min(max(light.sourceRadius, 1.2), centerDist * 0.25);
    float3 t, b;
    BuildBasis(centerDir, t, b);
    const float r = sqrt(Random(rng)) * diskR;
    const float phi = 2.0 * PI * Random(rng);
    const float3 samplePos = light.position + (t * cos(phi) + b * sin(phi)) * r;
    const float3 toSample = samplePos - origin;
    const float sampleDist = length(toSample);
    dir = toSample / max(sampleDist, 1e-4);
    dist = max(sampleDist - LightFixtureMargin(light), 0.0);
}

// ---------------------------------------------------------------------------------------------------------------------
// SCCT's SM3 world lighting (retail-ps3.asm 0x1112a950 / 0x1112d628 / 0x1112df80, retail-vs3.asm 0x11120c10), in the
// shaders' gamma-space units. Light colours come from pt_lights.cpp GameColor.
// Omni light k:  diffuse = colour * sat(N.L') * sat(a * (1/x - 0.25/x^2) + bias)
//                specular = max(specColour * a * (1/x - 0.25/x^2) + 8 * bias, 0) * pow(sat(R.L') + 1e-4, exponent)
//   x = max((lightPos - P).Ng / 100, 0.5)  (vertex shader, c1.x = 0.01, c0.y = 0.5, c3 = (1, -0.25))
//   L' = the light direction with its component along the normal halved: the game's light cube (s3) holds that
//   direction, not the true one, and the lights' N.L use it. Normalised: read from the cube in game (64x64 A8R8G8B8),
//   the +Z face's texels are unit length, (1, 0, 1)/sqrt(2) holding (0.89, 0, 0.46)
//   a = the cube's alpha in the light's direction, a function of L'.Ng (OmniCubeAlpha)
//   bias = -(1/xR + 0.25/xR^2) with xR = radius / 100 (PS c6.w; the specular bias c7.w is 8 times it)
// Projected spot k: diffuse = colour * sat(N.L') * falloff(u) * cookie, specular = specColour * falloff(u) * cookie * pow
//   u = (P - lightPos).forward / radius (VS c106), falloff = the game's 64 texel ramp (s4), cookie = the projected
//   texture (s5..s7, texldp)
// Specular: R = reflect the view vector V' about N; V' and L' have their component along the vertex normal halved
// (c4.zzww = 1, 1, 0.5, 0.5 in tangent space). The game adds mask * specular to albedo * (ambient + diffuse).

static const float OmniCubeAlpha[33] = {
    0.0000, 0.0648, 0.1340, 0.2027, 0.2684, 0.3309, 0.3897, 0.4453, 0.4966, 0.5443, 0.5884, 0.6289, 0.6658, 0.7000,
    0.7310, 0.7594, 0.7858, 0.8095, 0.8313, 0.8512, 0.8699, 0.8865, 0.9021, 0.9163, 0.9292, 0.9411, 0.9519, 0.9621,
    0.9709, 0.9794, 0.9871, 0.9947, 1.0000 };

static const float SpotFalloffRamp[64] = {
    1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000, 1.0000,
    1.0000, 1.0000, 1.0000, 1.0000, 0.9882, 0.9882, 0.9882, 0.9765, 0.9765, 0.9765, 0.9647, 0.9647, 0.9529, 0.9412,
    0.9333, 0.9333, 0.9098, 0.9098, 0.9020, 0.8784, 0.8784, 0.8549, 0.8353, 0.8118, 0.8118, 0.7922, 0.7725, 0.7490,
    0.7255, 0.7059, 0.6745, 0.6431, 0.6118, 0.5804, 0.5451, 0.5137, 0.4824, 0.4510, 0.4157, 0.3725, 0.3294, 0.2902,
    0.2549, 0.2235, 0.1922, 0.1608, 0.1255, 0.0941, 0.0627, 0.0314 };

// The tables are read by an unrolled compare, not OmniCubeAlpha[i]: a constant array indexed by a varying value is a local
// array to the driver, and on RDNA4 a shader holding one returned whole waves (8x4 pixels) of garbage, blocks across the
// lit parts of the frame (as InteriorRoom's texture slot in pt_primary.hlsl did)
float OmniAlpha(float z)
{
    if (z <= 0.0)
        return 0.0;
    const float f = saturate(z) * 32.0;
    const uint i = min(uint(f), 31u);
    float a = 0.0, b = 0.0;
    [unroll]
    for (uint k = 0; k < 32u; ++k)
    {
        a = k == i ? OmniCubeAlpha[k] : a;
        b = k == i ? OmniCubeAlpha[k + 1u] : b;
    }
    return lerp(a, b, f - float(i));
}

// Linear filtering of the 64 texel ramp, clamped at both ends; nothing past the radius
float SpotFalloff(float u)
{
    if (u < 0.0 || u > 1.0)
        return 0.0;
    const float f = clamp(u * 64.0 - 0.5, 0.0, 63.0);
    const uint i = min(uint(f), 62u);
    float a = 0.0, b = 0.0;
    [unroll]
    for (uint k = 0; k < 63u; ++k)
    {
        a = k == i ? SpotFalloffRamp[k] : a;
        b = k == i ? SpotFalloffRamp[k + 1u] : b;
    }
    return lerp(a, b, f - float(i));
}

// The projected texture as the game samples it, in its own (gamma) values
float3 GameCookie(LightRecord light, float3 pos, float3 toLight)
{
    if (light.cookieTexture != NO_TEXTURE)
    {
        const float4 p = float4(pos, 1.0);
        const float w = dot(light.cookieW, p);
        if (w <= 1e-4)
            return 0.0;
        const float2 uv = float2(dot(light.cookieU, p), dot(light.cookieV, p)) / w;
        if (any(uv < 0.0) || any(uv > 1.0))
            return 0.0;
        return textures[NonUniformResourceIndex(light.cookieTexture)].SampleLevel(linearWrap, uv, 0.0).rgb;
    }
    return smoothstep(light.cosOuter, light.cosInner, dot(-toLight, light.direction));
}

// The view or light vector as the specular term sees it: its component along the vertex normal halved
float3 GameSpecularVector(float3 v, float3 Ng)
{
    return normalize(v - 0.5 * dot(v, Ng) * Ng);
}

struct GameLightTerms
{
    float3 diffuse;    // times albedo
    float3 specular;   // times the specular mask
    float3 toLight;
    float  distance;
};

// N: the shading normal (normal map), Ng: the vertex normal on the viewer's side, R: GameReflection(N, V, Ng)
// The constants of the game's pass that lights an object with a light: colours (rgb, w bias: the omni range term, c6.w
// diffuse and c7.w specular) and a spot's falloff plane (u = ramp . (P, 1), VS c106); an omni's ramp.x is 1 + its
// channel in the raster omni falloff layer, 0 without one
struct GameLightConstants
{
    float4 diffuse;
    float4 specular;
    float4 ramp;
};

// range: an omni's range term as the game's rasterizer interpolates it between the vertices, < 0 to evaluate it here
GameLightTerms GameLightWith(LightRecord light, GameLightConstants k, float3 pos, float3 N, float3 Ng, float3 R, float exponent,
    float range)
{
    GameLightTerms t;
    t.diffuse = 0.0;
    t.specular = 0.0;
    const float3 d = light.position - pos;
    t.distance = length(d);
    t.toLight = d / max(t.distance, 1e-4);
    const float3 cubeL = GameSpecularVector(t.toLight, Ng);
    const float NoL = saturate(dot(N, cubeL));
    const float phong = pow(saturate(dot(R, cubeL)) + 1e-4, max(exponent, 0.0));
    if (light.kind == 0)
    {
        const float x = max(dot(d, Ng) * 0.01, 0.5);
        const float raw = OmniAlpha(dot(cubeL, Ng)) * (range >= 0.0 ? range : 1.0 / x - 0.25 / (x * x));
        t.diffuse = k.diffuse.rgb * (NoL * saturate(raw + k.diffuse.w));
        t.specular = max(k.specular.rgb * raw + k.specular.w, 0.0) * phong;
    }
    else
    {
        const float falloff = SpotFalloff(dot(k.ramp, float4(pos, 1.0)));
        if (falloff <= 0.0)
            return t;
        const float3 shape = falloff * GameCookie(light, pos, t.toLight);
        t.diffuse = k.diffuse.rgb * shape * NoL;
        t.specular = k.specular.rgb * shape * phong;
    }
    return t;
}

// With the colours the game derives from the light's own: the omni range bias -(1/xR + 0.25/xR^2), xR = radius / 100,
// eight times that for specular
float GameOmniBias(LightRecord light)
{
    const float xR = max(light.radius * 0.01, 1.0);
    return -(1.0 / xR + 0.25 / (xR * xR));
}

// The constants the game derives from the light's own properties; a spot's ramp runs along its direction over its radius
GameLightConstants GameLightDefaults(LightRecord light)
{
    const float bias = GameOmniBias(light);
    const float3 plane = light.direction / max(light.radius, 1e-3);
    GameLightConstants k;
    k.diffuse = float4(light.color, bias);
    k.specular = float4(light.specularColor, 8.0 * bias);
    k.ramp = float4(plane, -dot(plane, light.position));
    return k;
}

GameLightTerms GameLight(LightRecord light, float3 pos, float3 N, float3 Ng, float3 R, float exponent)
{
    return GameLightWith(light, GameLightDefaults(light), pos, N, Ng, R, exponent, -1.0);
}


float3 GameReflection(float3 N, float3 V, float3 Ng)
{
    const float3 v = GameSpecularVector(V, Ng);
    return 2.0 * dot(N, v) * N - v;
}

// The game's gamma-space values to the linear radiance whose composite encoding (composite.hlsl LinearToScctHdr) gives
// them back exactly, overbright (> 1) values included
float3 GameToLinear(float3 g)
{
    g = max(g, 0.0);
    const float3 s = select(g <= 0.04045, g / 12.92, pow((g + 0.055) / 1.055, 2.4));
    const float3 y = min(s - 1.0, 2.8);
    return select(s <= 1.0, s, 1.0 + y / max(1.6 - 0.55 * y, 1e-3));
}

float3 LinearToGame(float3 c)
{
    c = max(c, 0.0);
    return select(c <= 0.0031308, 12.92 * c, 1.055 * pow(c, 1.0 / 2.4) - 0.055);
}

// ---- The PBR variant of the SCX materials (INST_FLAG_PBR: a surface with a loose PBR set, docs/LooseAssetLoader.md)
// Metal/roughness: GGX distribution, height-correlated Smith visibility, Schlick Fresnel, F0 = lerp(0.04, albedo, metallic),
// Lambert diffuse times (1 - F) (and (1 - metallic), in the diffuse albedo). The light arriving from a light is defined so
// that a white Lambert surface facing it shows it: radiance out = albedo * arriving * N.L, irradiance pi * arriving * N.L.

float GgxD(float NoH, float alpha)
{
    const float a2 = alpha * alpha;
    const float d = NoH * NoH * (a2 - 1.0) + 1.0;
    return a2 / max(PI * d * d, 1e-8);
}

// G2 / (4 N.L N.V), height-correlated (Heitz 2014)
float SmithGgxVisibility(float NoV, float NoL, float alpha)
{
    const float a2 = alpha * alpha;
    const float gv = NoL * sqrt(NoV * NoV * (1.0 - a2) + a2);
    const float gl = NoV * sqrt(NoL * NoL * (1.0 - a2) + a2);
    return 0.5 / max(gv + gl, 1e-6);
}

struct PbrTerms
{
    float3 diffuse;    // per unit of arriving light, times the diffuse albedo
    float3 specular;   // per unit of arriving light: radiance
};

PbrTerms PbrBrdf(float3 N, float3 V, float3 L, float3 F0, float roughness)
{
    PbrTerms r;
    r.diffuse = 0.0;
    r.specular = 0.0;
    const float NoL = saturate(dot(N, L));
    if (NoL <= 0.0)
        return r;
    const float NoV = max(dot(N, V), 1e-3);
    const float3 H = normalize(V + L);
    const float alpha = max(roughness * roughness, 0.002);
    // A cloth sheen (its colour stored negated, SheenPass): reflects in that colour without a Fresnel coat, and takes
    // nothing from the diffuse, as on the game's surfaces
    const bool sheen = F0.r + F0.g + F0.b < 0.0;
    const float3 F = sheen ? SheenColour(-F0, NoV) : FresnelSchlick(F0, saturate(dot(V, H)));
    r.diffuse = sheen ? NoL : NoL * (1.0 - F);
    r.specular = (PI * NoL * GgxD(saturate(dot(N, H)), alpha) * SmithGgxVisibility(NoV, NoL, alpha)) * F;
    return r;
}

// What a light of the level gives a PBR surface. The light as it arrives: its colour (k: the constants the game lights
// with, the object's own from its light list or the light's defaults) times its omni range term (range: as the game's
// rasterizer interpolates it, < 0 to evaluate it here), spot fall-off or projected texture, as GameLightWith forms them.
// Ng: the vertex normal on the viewer's side (the game's omni range and its halved light vector run along it).
// specular: linear radiance, the light as it arrives through GGX (PbrBrdf).
// diffuse, gameResponse (LooseLightResponse = game): the game's own diffuse term in gamma units, the light times N.L'
// (L' the light vector with its component along Ng halved, GameSpecularVector), times the share 1 - F leaves to the
// diffuse (as the gamma-unit scale that is 1 - F in linear). The caller sums these with the ambient in gamma and turns
// the sum times the albedo linear, as the game does: the level's lights were set for that response, whose linear fall-off
// is about (N.L')^2.2, not N.L. Otherwise (physical): linear, per unit of diffuse albedo, the light times N.L (1 - F).
struct PbrLightTerms
{
    float3 diffuse;
    float3 specular;
    float3 toLight;
};

// A light's colour in the game's gamma units to linear: the sRGB curve, continued past 1 as it is
float3 GameLightToLinear(float3 g)
{
    g = max(g, 0.0);
    return select(g <= 0.04045, g / 12.92, pow((g + 0.055) / 1.055, 2.4));
}

PbrLightTerms PbrLightWith(LightRecord light, GameLightConstants k, float range, float3 pos, float3 N, float3 Ng, float3 V,
    float3 F0, float roughness, bool gameResponse)
{
    PbrLightTerms r;
    const float3 d = light.position - pos;
    const float dist = length(d);
    r.toLight = light.kind == 2u ? -light.direction : d / max(dist, 1e-4);
    const float3 cubeL = GameSpecularVector(r.toLight, Ng);
    float3 shape;
    if (light.kind == 0u)
    {
        const float x = max(dot(d, Ng) * 0.01, 0.5);
        const float raw = OmniAlpha(dot(cubeL, Ng)) * (range >= 0.0 ? range : 1.0 / x - 0.25 / (x * x));
        shape = k.diffuse.rgb * saturate(raw + k.diffuse.w);
    }
    else
    {
        const float falloff = SpotFalloff(dot(k.ramp, float4(pos, 1.0)));
        shape = falloff > 0.0 ? k.diffuse.rgb * falloff * GameCookie(light, pos, r.toLight) : 0.0;
    }
    // A light's own colour goes well past 1 in the game's units (a bright lamp near its source): GameToLinear, the inverse
    // of the composite's shoulder, runs into that shoulder's pole from about 1.8 up and blew one channel up fifty-fold
    // (04_Penthouse's teal spots lit Sam, the guards and the brick bright green). The plain sRGB curve instead.
    const float3 arriving = GameLightToLinear(shape);
    const PbrTerms p = PbrBrdf(N, V, r.toLight, F0, roughness);
    r.specular = arriving * p.specular;
    if (gameResponse)
    {
        // A cloth sheen (F0 negated) takes nothing from the diffuse (PbrBrdf)
        const float3 F = F0.r + F0.g + F0.b < 0.0 ? 0.0 : FresnelSchlick(F0, saturate(dot(V, normalize(V + r.toLight))));
        r.diffuse = shape * saturate(dot(N, cubeL)) * pow(saturate(1.0 - F), 1.0 / 2.2);
    }
    else
        r.diffuse = arriving * p.diffuse;
    return r;
}

// A PBR surface's F0 and metalness. roughness and metallic come in as ScctSpecular derived them from the SCX material's
// specular terms (and LooseSpecular put the set's maps over them): a metal's F0 is its colour
float3 PbrF0(float3 baseColor, float metallic)
{
    return lerp(float3(0.04, 0.04, 0.04), baseColor, saturate(metallic));
}

// Primary hit data packed in S_HIT_POS.w: the game's specular mask (8 bits) and exponent
float PackGameSpecular(float mask, float exponent)
{
    return round(saturate(mask) * 255.0) * 1024.0 + clamp(round(exponent), 0.0, 1023.0);
}

void UnpackGameSpecular(float packed, out float mask, out float exponent)
{
    const float m = floor(packed / 1024.0);
    mask = m / 255.0;
    exponent = packed - m * 1024.0;
}

// S_FACE_NORM.w: the receiver mask, plus this bit where the pixel is one of the game's own surfaces (raster layers),
// above them the pixel the raster layers hold it at, off this one by up to RASTER_SHIFT each way: on real relief, where
// its flat surface lies (pt_primary.hlsl). Under 2048, so a half float holds it exactly.
#define RECEIVER_RASTER 4u
#define RASTER_SHIFT    7

// A game surface traced with a loose set's normal map (INST_FLAG_LOOSE): the game's lighting, but about the set's normal,
// not the raster layers' (pt_direct.hlsl). Kept as the packed value's sign: half floats hold no further bit exactly.
#define RECEIVER_LOOSE  8u

float PackReceiver(uint receiver, int2 shift)
{
    const uint code = uint(shift.x + RASTER_SHIFT) + uint(shift.y + RASTER_SHIFT) * uint(2 * RASTER_SHIFT + 1);
    const float v = float((receiver & 7u) | (code << 3));
    return (receiver & RECEIVER_LOOSE) != 0u ? -(v + 1.0) : v;
}

uint UnpackReceiver(float packed, out int2 shift)
{
    const bool loose = packed < -0.5;
    const uint v = uint((loose ? -packed - 1.0 : packed) + 0.5);
    const uint code = v >> 3;
    shift = int2(code % uint(2 * RASTER_SHIFT + 1), code / uint(2 * RASTER_SHIFT + 1)) - RASTER_SHIFT;
    return (v & 7u) | (loose ? RECEIVER_LOOSE : 0u);
}

// The raster layers' texel for a render pixel (display resolution, unjittered)
int3 RasterTexel(uint2 pixel)
{
    uint width, height;
    rasterAlbedo.GetDimensions(width, height);
    const float2 uv = (float2(pixel) + 0.5 - jitter) / float2(renderSize);
    return int3(clamp(int2(uv * float2(width, height)), int2(0, 0), int2(width, height) - 1), 0);
}

// The lights the game lit the object at a raster pixel with (pt_raster.cpp RecordReceiverLights): per receiver id the
// first entry's word in lightGrid and the entry count; an entry is the light's index, then the constants the game lit
// that object with (GameLightConstants). False where the pixel's object is unknown or has no list.
#define RECEIVER_BASE        396672u
#define MAX_RECEIVERS        4096u
#define RECEIVER_ENTRY_WORDS 13u

bool ReceiverLights(uint2 pixel, out uint first, out uint count)
{
    first = 0u;
    count = 0u;
    if ((lightGridSide & FLAG_RASTER_RECEIVER) == 0u)
        return false;
    const uint3 code = uint3(round(saturate(rasterReceiver.Load(RasterTexel(pixel)).rgb) * 255.0));
    const uint id = code.x | (code.y << 8);
    if (id == 0u || id >= MAX_RECEIVERS || code.z != ((id * 151u + 89u) & 255u))
        return false;
    const uint2 entries = lightGrid.Load2((RECEIVER_BASE + 2u * id) * 4u);
    first = entries.x;
    count = entries.y;
    return count != 0xFFFFFFFFu;   // lit by lights the tracer does not have: the light grid's instead
}

uint ReceiverLightIndex(uint entry) { return lightGrid.Load(entry * 4u); }
GameLightConstants ReceiverConstants(uint entry)
{
    GameLightConstants k;
    k.diffuse = asfloat(lightGrid.Load4((entry + 1u) * 4u));
    k.specular = asfloat(lightGrid.Load4((entry + 5u) * 4u));
    k.ramp = asfloat(lightGrid.Load4((entry + 9u) * 4u));
    return k;
}

#include "pt_sky.hlsli"

// 0x20: the sky zone (pt_backend_scene.cpp WriteInstance), which only SkyRay looks for; 0x40 its dome
#define MASK_SKY            0x20u
#define MASK_SKY_DOME       0x40u
#define SKY_LAYERS          6

// The vertex colour a sky draw keeps in its normal slot, packed RGBA8 (gather.hlsl)
float4 SkyVertexColour(InstanceRecord inst, uint primitive, float2 bary)
{
    const uint3 idx = indices.Load3((inst.indexBase + primitive * 3) * 4) + inst.vertexBase;
    const float3 w = float3(1.0 - bary.x - bary.y, bary.x, bary.y);
    float4 c = 0.0;
    [unroll]
    for (uint k = 0; k < 3; ++k)
    {
        const uint p = vertices.Load(idx[k] * VERTEX_STRIDE + 12);
        c += w[k] * float4(p & 0xFFu, (p >> 8) & 0xFFu, (p >> 16) & 0xFFu, p >> 24);
    }
    return c / 255.0;
}

// The sky zone's fog at a point of it, seen from the sky camera (pt::SkyCamera::fog): the share of its colour
float SkyFog(float3 p)
{
    if (skyFogColour.w < 0.5)
        return 0.0;
    const float u = skyFogShape.y + length(p - skyOrigin) * skyFogShape.x;
    return saturate(saturate(u) * skyFogShape.z + skyFogShape.w);
}

// The sky zone's layers in a direction, front to back, as the game's sky shaders colour them (pt_capture.cpp
// CaptureSkyDraw: texture * (vertex colour * tint + emissive), in gamma units, nothing lights them), seen from the camera
// the game draws the sky zone with: an opaque one ends the ray, alpha-blended ones (clouds, horizon, sea) are laid over
// what is behind them in that gamma space. share: of what lies behind the layers; domeCover: the share of it the dome's
// own blended layers (its clouds) cover. physical: the physical sky replaces the dome and all behind it (a backdrop the
// dome hides), so the ray ends at the dome.
// skip: instance flags of layers to look through (pt_sky.hlsl GameMapCS: the game's painted moon glow).
// fog: the zone's layers fogged as the game draws them (SkyFog); domeFog, with physical: the zone's fog where the ray
// ends at the dome, for the physical sky in its place (pt_sky.hlsl measures the sky without fog)
float3 SkyLayersFull(float3 dir, bool physical, uint skip, bool fog, out float share, out float domeCover, out float domeFog)
{
    const float3 d = normalize(float3(dot(dir, skyDirX.xyz), dot(dir, skyDirY.xyz), dot(dir, skyDirZ.xyz)));
    float3 origin = skyOrigin;
    domeFog = 0.0;
    float3 colour = 0.0;   // gamma units
    share = 1.0;
    float domeShare = 1.0;
    for (uint layer = 0; layer < SKY_LAYERS; ++layer)
    {
        const Hit h = TraceTrianglesRange(origin, d, 0.0, FAR_RAY, MASK_SKY | MASK_SKY_DOME);
        if (!h.hit)
            break;
        const InstanceRecord inst = instances[h.instance];
        if (physical && (inst.flags & INST_FLAG_SKY_DOME) != 0u)
        {
            // The zone's fog as it lies over its dome there: the dome's first layer may be one of its glass shaders'
            // (Seoul's clouds), which the game does not fog, laid over a fogged one behind it
            if (fog)
                domeFog = SkyFog(origin + d * h.t);
            break;
        }
        if ((inst.flags & skip) != 0u)
        {
            origin += d * (h.t + 0.05);
            continue;
        }
        const Triangle t = LoadTriangle(inst, h.primitive, h.bary);
        float4 texel = 1.0;
        if (inst.texture != NO_TEXTURE)
        {
            texel = textures[NonUniformResourceIndex(inst.texture)].SampleLevel(linearWrap, t.uv, 0.0);
            // The game's values: a view that decodes sRGB gave linear ones
            if (inst.decodeSrgb == 0u)
                texel.rgb = LinearToGame(texel.rgb);
        }
        const float4 vc = SkyVertexColour(inst, h.primitive, h.bary);
        float3 c = max(texel.rgb * (vc.rgb * inst.tint.rgb + inst.emissive), 0.0);
        if (fog && (inst.flags & INST_FLAG_SKY_FOG) != 0u)
            c = lerp(c, skyFogColour.rgb, SkyFog(origin + d * h.t));
        if ((inst.flags & INST_FLAG_TRANSLUCENT) == 0u)
        {
            colour += share * c;
            share = 0.0;
            break;
        }
        const float a = saturate(texel.a * vc.a * inst.tint.w);
        colour += share * a * c;
        share *= 1.0 - a;
        if ((inst.flags & INST_FLAG_SKY_DOME) != 0u)
            domeShare *= 1.0 - a;
        if (share < 0.004)
            break;
        origin += d * (h.t + 0.05);
    }
    domeCover = 1.0 - domeShare;
    return colour;
}

// The sky zone as the game draws it, fog and all
float3 SkyLayers(float3 dir, out float share, out float domeCover)
{
    float domeFog;
    return SkyLayersFull(dir, false, 0u, true, share, domeCover, domeFog);
}

// What a ray that leaves the world sees (linear radiance): the sky zone, seen from the camera the game draws it with
// and in the same direction (SkyLayers). With the physical sky (pt_sky.hlsli), its map in place of the sky zone's dome,
// behind what else the zone holds. Without a sky zone, the procedural sky.
float3 SkyRay(float3 dir)
{
    if (skyValid == 0u)
        return SkyRadiance(dir);
    float share, domeCover, domeFog;
    const bool physical = PhysicalSkyOn();
    float3 colour = SkyLayersFull(dir, physical, 0u, true, share, domeCover, domeFog);
    if (physical && share > 0.0)
        colour += share * lerp(LinearToGame(SkyMapSample(dir)), skyFogColour.rgb, domeFog);
    return GameToLinear(colour);
}

// A reflected ray that leaves the world, under the volumetric fog (pt_fog.hlsl) as the composite lays it over the sky:
// the fog's whole depth (volumeRange.y) out from the ray's start, lit by its light from everywhere (volumeLight). The sky
// zone has no fog of its own on some maps (the lighthouse's sea below the horizon), which the main view sees only through
// this fog. Without the fog (volumeShape.x 0) the sky as it is.
float3 FogSkyRay(float3 radiance, float3 origin, float3 dir)
{
    const float sigma = volumeShape.x;
    if (!(sigma > 0.0))
        return radiance;
    const float dist = volumeRange.y;
    float depth = sigma * dist;
    // Thinning with height: the density's integral along the ray from its start's height (above the base)
    if (volumeShape.y > 0.0)
    {
        const float k = volumeShape.y;
        const float rise = k * dir.z * dist;
        depth *= exp(-k * max(origin.z - volumeShape.z, 0.0)) * (abs(rise) > 1e-4 ? (1.0 - exp(-rise)) / rise : 1.0);
        depth = min(depth, sigma * dist);
    }
    const float through = exp(-depth);
    return radiance * through + volumeLight.rgb * (1.0 - through);
}
