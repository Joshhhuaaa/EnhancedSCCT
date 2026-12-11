// The ripples of the tracer's own water (pt_water.hlsli): a grid of WATER_CELLS x WATER_CELLS cells on the nearest deep
// water's plane that follows the camera. Each texel holds a world cell, the one in the grid's window whose index is the
// texel's modulo WATER_CELLS, so the window moves without its heights being copied: a texel that comes to hold another
// cell starts from still water.
// PlaneCS: the plane the camera's nearest deep water lies in, from what the primary pass met last frame (WATER_KEY).
// MaskCS: what stands in the water at each cell, by short level rays just under the plane: a surface through the cell, or
//   the cell inside a solid (its first surface along +x and along +y faces away). Last frame's mask stays beside it, so a
//   cell something moved into or out of starts a ring.
// SimCS: one step of the waves' equation: a cell's height follows its neighbours' at the waves' speed, damped; a cell
//   something stands in reflects the waves (its neighbours see their own height there). The first step of a frame adds
//   the rings of what moved (the mask) and the game's splashes (waterSplash). The grid's edge absorbs them.
// SurfaceCS: each cell's height and slope, for the tracing passes (RippleField).
// FlowCS: once a frame, how the water in each cell moves and how far it has moved, for the specks in it
//   (pt_primary.hlsl WaterParticles): it runs down the ripples' slopes, and what moves through the water pushes the water
//   beside it along; that dies down, and what it moved drifts slowly back.

#include "pt_shared.hlsli"

#define WATER_RS PT_RS_BASE ", DescriptorTable(UAV(u0, space=6, numDescriptors=6, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "RootConstants(num32BitConstants=2, b1)"

#define WATER_CELLS  1024           // pt_backend_render.cpp WaterCells
#define WATER_REACH  48.0           // units: how far a mask ray looks for the side of a solid it starts in
#define WATER_EDGE   24             // cells at the grid's edge that absorb the waves
#define WATER_REST   1.5            // radians a second: the water's level comes back to rest (a weak spring), so what the
                                    // rings leave over in a closed basin does not raise it

RWTexture2D<float2> waterHeights[2] : register(u0, space6);   // height, the step before's height (units)
RWTexture2D<float2> waterMask       : register(u2, space6);   // something stands in the cell: now, last frame
RWTexture2D<float4> waterSurface    : register(u3, space6);   // height, slope (dh/dx, dh/dy): RippleField
RWTexture2D<float4> waterFlow       : register(u4, space6);   // velocity (units a second), how far it moved (units):
                                                              // WaterFlowField
RWTexture2D<float2> waterSurfacePrev : register(u5, space6);   // the slope last frame (pt_water.hlsli RippleSlopePrev)

cbuffer WaterStep : register(b1)
{
    uint stepRead;    // the heights this step reads (0, 1); it writes the other
    uint stepFirst;   // the frame's first step: the window may have moved, rings and splashes start
};

// The world cell a texel holds in the window, and the texel of a world cell
int2 CellOf(int2 texel, int2 origin)
{
    return origin + ((texel - origin) % WATER_CELLS + WATER_CELLS) % WATER_CELLS;
}

int2 TexelOf(int2 cell)
{
    return (cell % WATER_CELLS + WATER_CELLS) % WATER_CELLS;
}

// A cell whose texel held another cell (last frame's window) or a grid that starts over: still water
bool Stale(int2 cell)
{
    if (pickOut.Load(WATER_VALID) == 2u && stepFirst != 0u)
        return true;
    return stepFirst != 0u && (any(cell < waterOrigin.zw) || any(cell >= waterOrigin.zw + WATER_CELLS));
}

[RootSignature(WATER_RS)]
[numthreads(1, 1, 1)]
void PlaneCS()
{
    const uint key = pickOut.Load(WATER_KEY);
    pickOut.Store(WATER_KEY, 0xFFFFFFFFu);
    const uint valid = pickOut.Load(WATER_VALID);
    if (key != 0xFFFFFFFFu && (key & 0xFFFFFu) != 0u)
    {
        const float z = (float(key & 0xFFFFFu) - 524288.0) * 0.25;
        const bool same = valid != 0u && abs(z - asfloat(pickOut.Load(WATER_PLANE))) < 2.0;
        if (!same)
            pickOut.Store(WATER_PLANE, asuint(z));
        pickOut.Store(WATER_VALID, same ? 1u : 2u);
    }
    else if (valid == 2u)
        pickOut.Store(WATER_VALID, 1u);
}

// A mask ray: whether a surface crosses the cell (within its side), else whether the ray starts inside a solid (the first
// surface it meets faces along it)
void MaskRay(float3 origin, float3 dir, float side, out bool crosses, out bool inside)
{
    crosses = false;
    inside = false;
    const Hit h = TraceTrianglesRange(origin, dir, 0.0, WATER_REACH, MASK_SECONDARY);
    if (!h.hit)
        return;
    if (h.t <= side)
    {
        crosses = true;
        return;
    }
    const InstanceRecord inst = instances[h.instance];
    const Triangle t = LoadTriangle(inst, h.primitive, h.bary);
    float3 n = mul(t.n, h.worldToObject);
    if (dot(n, n) < 1e-12)
        n = mul((float3x3)h.objectToWorld, cross(t.p1 - t.p0, t.p2 - t.p0));
    inside = dot(n, dir) > 0.0;
}

[RootSignature(WATER_RS)]
[numthreads(8, 8, 1)]
void MaskCS(uint3 id : SV_DispatchThreadID)
{
    const int2 texel = int2(id.xy);
    const int2 cell = CellOf(texel, waterOrigin.xy);
    const float side = waterGrid.x;
    const float z = WaterGridPlane() - 1.0;
    const float2 corner = float2(cell) * side;
    bool crossX, insideX, crossY, insideY;
    MaskRay(float3(corner.x, corner.y + 0.5 * side, z), float3(1.0, 0.0, 0.0), side, crossX, insideX);
    MaskRay(float3(corner.x + 0.5 * side, corner.y, z), float3(0.0, 1.0, 0.0), side, crossY, insideY);
    const float now = crossX || crossY || (insideX && insideY) ? 1.0 : 0.0;
    const bool fresh = Stale(cell) || pickOut.Load(WATER_VALID) == 0u;
    waterMask[texel] = float2(now, fresh ? now : waterMask[texel].x);
}

float NeighbourHeight(int2 cell, float centre)
{
    const int2 texel = TexelOf(cell);
    if (waterMask[texel].x > 0.5)
        return centre;   // something stands there: the wave comes back
    return Stale(cell) ? 0.0 : waterHeights[stepRead][texel].x;
}

[RootSignature(WATER_RS)]
[numthreads(8, 8, 1)]
void SimCS(uint3 id : SV_DispatchThreadID)
{
    const int2 texel = int2(id.xy);
    const int2 cell = CellOf(texel, waterOrigin.xy);
    const int2 rel = cell - waterOrigin.xy;
    const int edge = min(min(rel.x, rel.y), min(WATER_CELLS - 1 - rel.x, WATER_CELLS - 1 - rel.y));
    const float2 mask = waterMask[texel];
    if (mask.x > 0.5 || edge <= 0)
    {
        waterHeights[1u - stepRead][texel] = 0.0;
        return;
    }
    const float2 last = Stale(cell) ? 0.0 : waterHeights[stepRead][texel];
    const float dt = waterSim.x;
    const float courant = min(waterGrid.z * dt / waterGrid.x, 0.67);
    const float c2 = courant * courant;
    const float damp = exp(-waterGrid.w * dt);
    const float around = NeighbourHeight(cell + int2(1, 0), last.x) + NeighbourHeight(cell - int2(1, 0), last.x) +
                         NeighbourHeight(cell + int2(0, 1), last.x) + NeighbourHeight(cell - int2(0, 1), last.x);
    const float rest = WATER_REST * dt;
    float h = last.x + (last.x - last.y) * damp + c2 * (around - 4.0 * last.x) - rest * rest * last.x;
    if (edge < WATER_EDGE)
        h *= lerp(0.8, 1.0, float(edge) / float(WATER_EDGE));
    if (stepFirst != 0u)
    {
        // Something left this cell: the water falls in behind it. Something came into a cell beside it: the water it
        // took the place of goes to that cell's open neighbours, shared among them, so what moves adds as much as it takes
        if (mask.y > 0.5)
            h -= waterSim.y;
        const int2 sides[4] = { int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1) };
        [loop]
        for (uint i = 0u; i < 4u; ++i)
        {
            const int2 entered = cell + sides[i];
            const float2 m = waterMask[TexelOf(entered)];
            if (m.x > 0.5 && m.y < 0.5)
            {
                float open = 0.0;
                [unroll]
                for (uint j = 0u; j < 4u; ++j)
                    open += waterMask[TexelOf(entered + sides[j])].x > 0.5 ? 0.0 : 1.0;
                h += waterSim.y / max(open, 1.0);
            }
        }
        // The game's splashes on this plane: a dip as wide as they are strong
        const float2 at = (float2(cell) + 0.5) * waterGrid.x;
        const float plane = WaterGridPlane();
        for (uint s = 0u; s < min(waterInfo.z, 8u); ++s)
        {
            const float4 splash = waterSplash[s];
            const float radius = 3.0 + 2.0 * splash.w;
            const float d = distance(at, splash.xy);
            if (abs(splash.z - plane) < 48.0 && d < radius)
            {
                const float fall = 1.0 - d / radius;
                h -= splash.w * fall * fall;
            }
        }
    }
    waterHeights[1u - stepRead][texel] = float2(clamp(h, -waterSim.z, waterSim.z), last.x);
}

#define WATER_STIR        20.0   // units a second: the push on the water beside something moving through it, a frame
#define WATER_STIR_REACH  3      // cells: as far as that push reaches (and the next cell)
#define WATER_FLOW_DAMP   3.0    // per second: the water's motion dies down
#define WATER_SETTLE      0.25   // per second: what it moved drifts back
#define WATER_FLOW_MAX    24.0   // units: the farthest it moves

// Something came into the cell (1) or left it (-1) since the last frame
float MaskChange(int2 cell)
{
    const float2 m = waterMask[TexelOf(cell)];
    return m.x - m.y;
}

float CellHeight(int2 cell)
{
    return waterHeights[stepRead][TexelOf(cell)].x;
}

[RootSignature(WATER_RS)]
[numthreads(8, 8, 1)]
void FlowCS(uint3 id : SV_DispatchThreadID)
{
    const int2 texel = int2(id.xy);
    const int2 cell = CellOf(texel, waterOrigin.xy);
    float4 flow = Stale(cell) ? 0.0 : waterFlow[texel];
    const float dt = waterSim.x * float(waterInfo.w);
    if (dt <= 0.0)
    {
        waterFlow[texel] = flow;
        return;
    }
    // Down the ripples' slope (the shallow water's equations: as fast as gravity pulls it)
    const float2 slope = float2(CellHeight(cell + int2(1, 0)) - CellHeight(cell - int2(1, 0)),
                                CellHeight(cell + int2(0, 1)) - CellHeight(cell - int2(0, 1))) * (0.5 / waterGrid.x);
    float2 velocity = flow.xy - WATER_GRAVITY * slope * dt;
    // Something moving through: cells it came into ahead of it, cells it left behind it. The water ahead and behind is
    // pushed its way: against the change's gradient, from near and from a few cells off
    float2 stir = 0.0;
    [unroll]
    for (int reach = 1; reach <= WATER_STIR_REACH; reach += WATER_STIR_REACH - 1)
        stir += float2(MaskChange(cell + int2(reach, 0)) - MaskChange(cell - int2(reach, 0)),
                       MaskChange(cell + int2(0, reach)) - MaskChange(cell - int2(0, reach))) / (2.0 * float(reach));
    velocity -= WATER_STIR * stir;
    if (waterMask[texel].x > 0.5)
        velocity = 0.0;   // inside what stands in the water
    velocity *= exp(-WATER_FLOW_DAMP * dt);
    float2 moved = (flow.zw + velocity * dt) * exp(-WATER_SETTLE * dt);
    moved = clamp(moved, -WATER_FLOW_MAX, WATER_FLOW_MAX);
    waterFlow[texel] = float4(velocity, moved);
}

[RootSignature(WATER_RS)]
[numthreads(8, 8, 1)]
void SurfaceCS(uint3 id : SV_DispatchThreadID)
{
    const int2 texel = int2(id.xy);
    const int2 cell = CellOf(texel, waterOrigin.xy);
    const float h = waterHeights[stepRead][texel].x;
    const float x0 = waterHeights[stepRead][TexelOf(cell - int2(1, 0))].x;
    const float x1 = waterHeights[stepRead][TexelOf(cell + int2(1, 0))].x;
    const float y0 = waterHeights[stepRead][TexelOf(cell - int2(0, 1))].x;
    const float y1 = waterHeights[stepRead][TexelOf(cell + int2(0, 1))].x;
    waterSurfacePrev[texel] = waterSurface[texel].yz;
    waterSurface[texel] = float4(h, float2(x1 - x0, y1 - y0) / (2.0 * waterGrid.x), waterMask[texel].x);
}
