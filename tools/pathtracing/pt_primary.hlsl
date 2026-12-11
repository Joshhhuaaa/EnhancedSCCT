// Pass 1: Primary ray visibility, ray-cone texture LOD, PBR material derivation,
// octahedral normals, ApproximateBRDF specular albedo, 2.5D motion vectors, and depth buffers.

#include "pt_bounce.hlsli"

float TextureLod(uint textureIndex, float uvFootprint)
{
    if (textureIndex == NO_TEXTURE)
        return 0.0;
    uint width, height, levels;
    textures[NonUniformResourceIndex(textureIndex)].GetDimensions(0, width, height, levels);
    return max(0.0, log2(max(1e-8, uvFootprint * sqrt(float(width) * float(height)))));
}

bool BuildTangentFrame(float2 uv0, float2 uv1, float2 uv2, float3 e1, float3 e2, float det, float3 normal,
                       out float3 tangent, out float3 bitangent)
{
    tangent = float3(1, 0, 0);
    bitangent = float3(0, 1, 0);
    if (abs(det) < 1e-12)
        return false;
    const float2 duv1 = uv1 - uv0;
    const float2 duv2 = uv2 - uv0;
    const float s = det >= 0.0 ? 1.0 : -1.0;
    const float3 du = (e1 * duv2.y - e2 * duv1.y) * s;
    const float3 dv = (e2 * duv1.x - e1 * duv2.x) * s;
    const float3 projected = du - normal * dot(normal, du);
    if (dot(projected, projected) < 1e-12)
        return false;
    tangent = normalize(projected);
    const float3 b = cross(normal, tangent);
    const float handedness = dot(b, dv) >= 0.0 ? 1.0 : -1.0;
    bitangent = b * handedness;
    return true;
}

float SampleHeight(uint heightTexture, float2 uv, float lod)
{
    const float4 h = textures[NonUniformResourceIndex(heightTexture)].SampleLevel(linearWrap, uv, lod);
    // Works for both L8/DXT1/RGB (a == 1, r == height) and A8 (r == 1, a == height)
    return min(h.r, h.a);
}

// Adaptive steep parallax relief mapping (4 steps close, 2 mid, 0 far) matching SCCT SM3 heightmap depth
float2 ApplyParallax(uint heightTexture, float heightScale, float2 baseUv, float3 V,
                     float3 tangent, float3 bitangent, float3 normal, float footprint, out float outHeight, out float outLod)
{
    outHeight = 1.0;
    outLod = 4.0;
    if (heightTexture == NO_TEXTURE || heightScale <= 1e-5)
        return baseUv;

    const float lod = max(TextureLod(heightTexture, footprint) - 0.5, 0.0);
    outLod = lod;
    const float fade = saturate(1.0 - lod * 0.32);
    if (fade <= 0.08)
        return baseUv;

    const float3 Vts = float3(dot(V, tangent), dot(V, bitangent), max(dot(V, normal), 0.30));
    const float2 maxOffset = (Vts.xy / Vts.z) * (heightScale * fade);

    const uint steps = (lod < 1.35) ? 4u : 2u;
    const float layerStep = 1.0 / float(steps);
    const float2 deltaUv = maxOffset * layerStep;

    float2 curUv = baseUv + maxOffset * 0.5;
    float curLayer = 0.0;
    float curHeight = SampleHeight(heightTexture, curUv, lod);
    float curDepth = 1.0 - curHeight;

    for (uint i = 0; i < steps; ++i)
    {
        if (curLayer >= curDepth)
            break;
        curUv -= deltaUv;
        curLayer += layerStep;
        curHeight = SampleHeight(heightTexture, curUv, lod);
        curDepth = 1.0 - curHeight;
    }

    const float2 prevUv = curUv + deltaUv;
    const float prevHeight = SampleHeight(heightTexture, prevUv, lod);
    const float afterDepth = curDepth - curLayer;
    const float beforeDepth = (1.0 - prevHeight) - (curLayer - layerStep);
    const float weight = saturate(afterDepth / max(afterDepth - beforeDepth, 1e-4));
    outHeight = lerp(curHeight, prevHeight, weight);
    return lerp(curUv, prevUv, weight);
}

// Smoothly bends a shading normal back into the visible hemisphere instead of collapsing it to the flat geometric normal
float3 VisibleNormal(float3 mapped, float3 face, float3 incoming)
{
    const float NoF = dot(mapped, face);
    if (NoF < 0.05)
        mapped = normalize(mapped + face * (0.05 - NoF));
    const float NoV = dot(mapped, -incoming);
    if (NoV < 0.03)
        mapped = normalize(mapped + (-incoming) * (0.03 - NoV));
    return mapped;
}

float3 ShadingNormal(InstanceRecord inst, float2 uv, float3 tangent, float3 bitangent, bool hasFrame,
                     float3 normal, float3 face, float3 incoming, float footprint, float centerHeight, float heightLod, out float4 normalSample)
{
    normalSample = float4(0.5, 0.5, 1.0, 1.0);
    if (!hasFrame)
        return normal;

    float3 ts = float3(0, 0, 1);
    bool haveNormal = false;
    const float nStrength = max(inst.normalStrength, 0.0);

    if (inst.normalTexture != NO_TEXTURE)
    {
        const float nLod = max(TextureLod(inst.normalTexture, footprint) - 1.0, 0.0);
        normalSample = textures[NonUniformResourceIndex(inst.normalTexture)].SampleLevel(linearWrap, uv, nLod);
        ts = (inst.flags & INST_FLAG_SIGNED_NORMAL) != 0 ? normalSample.xyz : (normalSample.xyz * 2.0 - 1.0);
        if ((inst.flags & INST_FLAG_TWO_CHANNEL_NORMAL) != 0 || abs(ts.z) < 1e-4)
            ts.z = sqrt(saturate(1.0 - dot(ts.xy, ts.xy)));
        ts.xy *= nStrength;
        haveNormal = true;
    }

    if (inst.heightTexture != NO_TEXTURE && inst.heightScale > 1e-5 && heightLod < 2.2)
    {
        // Fast 2-tap forward difference reusing centerHeight from ApplyParallax
        uint w, h, levels;
        textures[NonUniformResourceIndex(inst.heightTexture)].GetDimensions(0, w, h, levels);
        const float2 texel = 1.0 / max(float2(w, h), 1.0);
        const float hR = SampleHeight(inst.heightTexture, uv + float2(texel.x, 0.0), heightLod);
        const float hU = SampleHeight(inst.heightTexture, uv + float2(0.0, texel.y), heightLod);
        // The game's height maps: subtle, a fixed strength. A loose set's (INST_FLAG_LOOSE_HEIGHT, no normal map at all):
        // full range, so its own slope, heightScale deep over the uv tile (a texel's rise over its width), kept sane
        const bool looseHeight = (inst.flags & INST_FLAG_LOOSE_HEIGHT) != 0u;
        float2 bump = float2(centerHeight - hR, centerHeight - hU) * (haveNormal ? 1.45 : 4.5);
        if (looseHeight)
            bump = clamp(float2(centerHeight - hR, centerHeight - hU) * inst.heightScale * float2(w, h), -4.0, 4.0);
        ts.xy += bump * (nStrength * saturate(1.0 - heightLod * 0.4));
        haveNormal = true;
    }

    if (!haveNormal)
        return normal;

    const float3 mapped = tangent * ts.x + bitangent * ts.y + normal * max(ts.z, 0.08);
    if (dot(mapped, mapped) < 1e-10)
        return normal;
    return VisibleNormal(normalize(mapped), face, incoming);
}


// The game's unlit surface colour and reflection strength at the primary ray's sample position, when its world
// shaders drew the pixel. SCCT shades in gamma space, so the colour is decoded like the sRGB texture views the tracer
// samples. reflection is the strength of the cubemap reflection the game adds there, or -1 without that layer.
// The layer is drawn with the ambient term white, which leaves the material's diffuse colour out: the game folds it into
// its ambient and light constants (gamma space: PS c15 = zone ambient * colour). It is put back here before decoding, as
// the game multiplies, from the instance's tint (linear, pt_material.cpp).
bool RasterSurface(uint2 pixel, float3 tint, out float3 albedo, out float reflection, out float3 reflectionTint, out int3 texel)
{
    albedo = 0.0;
    reflection = -1.0;
    reflectionTint = 1.0;
    texel = 0;
    if ((lightGridSide & FLAG_RASTER_ALBEDO) == 0u)
        return false;
    texel = RasterTexel(pixel);
    const float4 raster = rasterAlbedo.Load(texel);
    if (raster.a <= 1.0 / 255.0)
        return false;
    const float3 c = saturate(raster.rgb * saturate(LinearToGame(tint)));
    albedo = select(c <= 0.04045, c / 12.92, pow((c + 0.055) / 1.055, 2.4));
    if ((lightGridSide & FLAG_RASTER_REFLECTION) != 0u)
    {
        const float3 r = max(rasterReflection.Load(texel).rgb, 0.0);
        reflection = saturate(max(r.r, max(r.g, r.b)));
        // Its colour: the environment pass's tint (the bank's velvet curtains reflect red only)
        if (reflection > 1e-3)
            reflectionTint = saturate(r / reflection);
    }
    return true;
}

float SelectChannel(float4 v, uint ch)
{
    if (ch == 0) return v.r;
    if (ch == 1) return v.g;
    if (ch == 2) return v.b;
    return v.a;
}

// ---- Rooms behind windows (interior mapping) ----
// A building's outside wall (INST_FLAG_FACADE) shows a room through each window: where the game reflects its cubemap on
// the wall. The windows are found once per mask texture (pt_window_map.cpp): its panes, the areas of the mask over the
// threshold, joined into windows across the bars between them for every count of the gaps between panes joined. Here the
// counts come from this wall's scale, so every pixel of a window finds the same window. The room is a box around it,
// wider than it, its floor below the sill and its ceiling above the top, as deep as it is wide.

#define ROOM_GAP_UP      40.0   // world units: a bar across a window up to this wide joins its panes above each other...
#define ROOM_GAP_ACROSS  40.0   // ...and this wide its panes side by side, into one window with one room
#define ROOM_MAX_GAPS    16u    // distinct gaps the map keeps along each axis (pt_window_map.cpp MaxGaps)
#define ROOM_SIDE        0.35   // the room past the window's sides, by its width
#define ROOM_BELOW       0.55   // its floor below the window, by its height
#define ROOM_ABOVE       0.30   // its ceiling above it
#define ROOM_LIT_SHARE   0.18   // rooms with their light on
#define ROOM_LAMP        1.2    // a lit room's ceiling light, linear radiance on a white surface under it
#define ROOM_PAINTED     0.25   // the game's painted pane over the room

// The window map of a wall's mask (pt_window_map.cpp BuildWindowMap)
struct WindowMap
{
    uint  slot;
    int2  size;       // texels of the mask's mip it was found in
    uint  mip;
    uint  panes;
    uint2 gaps;       // distinct gaps between panes side by side (u) and above each other (v)
    uint  tableRow;   // the first row of the table after the panes' texels
};

// Texel n of the table
float4 WindowTable(WindowMap m, uint n)
{
    return textures[NonUniformResourceIndex(m.slot)].Load(int3(int(n % uint(m.size.x)), int(m.tableRow + n / uint(m.size.x)), 0));
}

uint PaneAt(WindowMap m, int2 texel)
{
    const int2 t = ((texel % m.size) + m.size) % m.size;
    return uint(textures[NonUniformResourceIndex(m.slot)].Load(int3(t.x, t.y + 1, 0)).x + 0.5);
}

// How many of one axis' gaps (0: u, 1: v), smallest first, are no wider than limit texels
uint GapsWithin(WindowMap m, uint axis, float limit)
{
    uint n = 0u;
    [unroll]
    for (uint k = 0u; k < ROOM_MAX_GAPS / 4u; ++k)
        n += uint(dot(float4(WindowTable(m, axis * (ROOM_MAX_GAPS / 4u) + k) <= limit), float4(1, 1, 1, 1)) + 0.5);
    return min(n, axis == 0u ? m.gaps.x : m.gaps.y);
}

float3 RoomTexture(uint k, float2 world, float3 fallback, float coneWidth)
{
    // Selects, not roomTextures[k]: a cbuffer vector indexed by a value that differs per lane becomes an indexed local
    // array, and with that in the shader whole waves of this pass came out as garbage (AMD RDNA4)
    const uint slot = k == 0u ? roomTextures.x : (k == 1u ? roomTextures.y : roomTextures.z);
    if (slot == NO_TEXTURE)
        return fallback;
    uint w, h, levels;
    textures[NonUniformResourceIndex(slot)].GetDimensions(0, w, h, levels);
    // Unreal maps a texel to a world unit at scale 1
    const float2 size = float2(max(w, 1u), max(h, 1u));
    const float lod = max(log2(max(coneWidth, 1e-4)), 0.0);
    float3 c = textures[NonUniformResourceIndex(slot)].SampleLevel(linearWrap, world / size, lod).rgb;
    if ((roomTextures.w >> k) & 1u)
        c = select(c <= 0.04045, c / 12.92, pow((c + 0.055) / 1.055, 2.4));
    return saturate(c);
}

struct Room
{
    bool   valid;
    float3 albedo;   // what the room shows, as an albedo the window's light lights
    float3 glow;     // its own light when it is on (linear radiance)
    float  cover;    // how much of the pane the hit is on: the mask fades out at its border
};

// uv, dPdu, dPdv: the mask's texture coordinates at the hit and the world per unit of them; outward: the wall's normal
// towards the viewer
Room InteriorRoom(InstanceRecord inst, bool normalAlpha, float2 uv, float3 dPdu, float3 dPdv, float3 outward,
                  float3 rayDir, float3 hitPos, float coneWidth)
{
    Room room = (Room)0;
    const float lu = length(dPdu), lv = length(dPdv);
    if (inst.windowMap == NO_TEXTURE || lu < 1e-3 || lv < 1e-3)
        return room;
    WindowMap m;
    m.slot = inst.windowMap;
    const float4 header = textures[NonUniformResourceIndex(m.slot)].Load(int3(0, 0, 0));
    const float4 counts = textures[NonUniformResourceIndex(m.slot)].Load(int3(1, 0, 0));
    m.size = max(int2(header.xy), 1);
    m.panes = uint(header.z);
    m.mip = uint(header.w);
    m.gaps = uint2(counts.xy);
    m.tableRow = 1u + uint(header.y);

    // The pane under the hit; on the soft border of one, the pane next to it
    const float2 pos = uv * float2(m.size);
    const int2 texel = int2(floor(pos));
    uint pane = PaneAt(m, texel);
    int2 found = texel;
    [unroll]
    for (int k = 0; k < 8; ++k)
    {
        if (pane != 0u)
            break;
        const int2 o = int2(k < 3 ? k - 1 : (k < 5 ? (k == 3 ? -1 : 1) : k - 6), k < 3 ? -1 : (k < 5 ? 0 : 1));
        pane = PaneAt(m, texel + o);
        found = texel + o;
    }
    if (pane == 0u)
        return room;

    // How much of the pane the hit is on, by the mask as the game reads it (its threshold: pt_window_map.cpp)
    const uint maskSlot = normalAlpha ? inst.normalTexture : inst.specularTexture;
    const float raw = SelectChannel(textures[NonUniformResourceIndex(maskSlot)].SampleLevel(linearWrap, uv, float(m.mip)),
        normalAlpha ? 3u : inst.specularChannel);
    room.cover = saturate(raw / 0.25);

    // The room's axes: across the wall, up, into it. Whichever texture axis is nearer the vertical runs up.
    const float3 up = float3(0, 0, 1);
    const float3 U = dPdu / lu, Vt = dPdv / lv;
    const bool vUp = abs(dot(Vt, up)) >= abs(dot(U, up));
    // The bars joining its panes into one window, in texels at this wall's scale: the rails between sashes, the posts
    // between panes side by side
    const float limitU = (vUp ? ROOM_GAP_ACROSS : ROOM_GAP_UP) * float(m.size.x) / lu;
    const float limitV = (vUp ? ROOM_GAP_UP : ROOM_GAP_ACROSS) * float(m.size.y) / lv;
    // The window the pane is in with this many gaps joined along each axis, moved to the pane's own copy of the texture
    const uint iu = GapsWithin(m, 0u, limitU), iv = GapsWithin(m, 1u, limitV);
    const uint entriesAt = 2u * (ROOM_MAX_GAPS / 4u);
    const float4 entry = WindowTable(m, entriesAt + ((pane - 1u) * (m.gaps.x + 1u) + iu) * (m.gaps.y + 1u) + iv);
    const uint index = uint(entry.x + 0.5);
    if (index == 0u)
        return room;
    const uint windowsAt = entriesAt + m.panes * (m.gaps.x + 1u) * (m.gaps.y + 1u);
    const float2 shift = entry.yz * float2(m.size);
    const float4 window = WindowTable(m, windowsAt + index - 1u) - float4(shift, shift);

    // The hit in the window's copy of the texture: the tile of the wall it is in, by the pane's texel, inside the window
    // (a hit on its soft border just outside it would round to the copy next to it)
    float2 p = pos;
    const float2 size = float2(m.size);
    const float2 tile = floor((float2(found) + 0.5 - window.xy) / size);
    p -= tile * size;
    // The window around the hit point, in world units along u and v; a hit on its soft border just outside it is taken
    // onto its edge
    const float uNeg = max(p.x - window.x, 0.0) / size.x * lu, uPos = max(window.z - p.x, 0.0) / size.x * lu;
    const float vNeg = max(p.y - window.y, 0.0) / size.y * lv, vPos = max(window.w - p.y, 0.0) / size.y * lv;

    const float3 upAxis = vUp ? Vt : U;
    const float upSign = dot(upAxis, up) >= 0.0 ? 1.0 : -1.0;
    const float3 acrossAxis = vUp ? U : Vt;
    // The window around the hit point, in world units along them
    float h0 = vUp ? -uNeg : -vNeg, h1 = vUp ? uPos : vPos;
    float w0 = vUp ? -vNeg : -uNeg, w1 = vUp ? vPos : uPos;
    // The window's centre from the hit point, from its rectangle as it is: the same from every pixel of it, those on its
    // soft border outside it too
    const float uMid = (0.5 * (window.x + window.z) - p.x) / size.x * lu, vMid = (0.5 * (window.y + window.w) - p.y) / size.y * lv;
    const float hMid = vUp ? uMid : vMid;
    float wMid = vUp ? vMid : uMid;
    if (upSign < 0.0)
    {
        const float t0 = w0;
        w0 = -w1;
        w1 = -t0;
        wMid = -wMid;
    }
    const float paneW = h1 - h0, paneH = w1 - w0;
    // A sliver of mask is no window
    if (paneW < 4.0 || paneH < 4.0)
        return room;
    const float hMin = h0 - ROOM_SIDE * paneW, hMax = h1 + ROOM_SIDE * paneW;
    const float wMin = w0 - ROOM_BELOW * paneH, wMax = w1 + ROOM_ABOVE * paneH;
    const float depth = hMax - hMin;

    // Along the ray from the hit point, in those coordinates
    const float3 inward = -outward;
    const float3 d = float3(dot(rayDir, acrossAxis), dot(rayDir, upAxis) * upSign, dot(rayDir, inward));
    if (d.z <= 1e-4)
        return room;
    const float th = abs(d.x) > 1e-6 ? (d.x > 0.0 ? hMax : hMin) / d.x : 1e30;
    const float tw = abs(d.y) > 1e-6 ? (d.y > 0.0 ? wMax : wMin) / d.y : 1e30;
    const float td = depth / d.z;
    const float t = min(th, min(tw, td));
    const float3 q = d * t;   // across, up, in
    // The same point from the pane's centre: the room's textures hold still on it, whichever pixel looks in
    const float3 r = q - float3(hMid, wMid, 0.0);

    // The surface met, its texture in world units, how much of the window's light reaches it
    float3 colour;
    float shade;
    float edge;
    if (t == td)
    {
        colour = RoomTexture(0, float2(r.x, r.y), 0.45, coneWidth);
        shade = 0.8;
        edge = min(min(q.x - hMin, hMax - q.x), min(q.y - wMin, wMax - q.y));
    }
    else if (t == tw)
    {
        const bool floorHit = d.y < 0.0;
        colour = RoomTexture(floorHit ? 1 : 2, float2(r.x, r.z), floorHit ? 0.3 : 0.55, coneWidth);
        shade = floorHit ? 0.9 : 0.6;
        edge = min(min(q.x - hMin, hMax - q.x), depth - q.z);
    }
    else
    {
        colour = RoomTexture(0, float2(r.z, r.y), 0.45, coneWidth);
        shade = 0.75;
        edge = min(min(q.y - wMin, wMax - q.y), depth - q.z);
    }
    // Darker away from the window and into the corners
    const float ao = lerp(0.55, 1.0, saturate(edge / max(0.15 * paneH, 1.0)));
    room.albedo = colour * shade * ao * lerp(1.0, 0.3, saturate(q.z / depth));

    // Some rooms have their light on, chosen by where the pane is, so it holds from frame to frame
    const float3 centre = hitPos + acrossAxis * hMid + upAxis * upSign * wMid;
    const int3 cell = int3(floor(centre / 48.0));
    uint seed = Hash(uint(cell.x) * 73856093u ^ uint(cell.y) * 19349663u ^ uint(cell.z) * 83492791u);
    if (Random(seed) < ROOM_LIT_SHARE)
    {
        const float3 lampColour = Random(seed) < 0.7 ? float3(1.0, 0.72, 0.42) : float3(0.85, 0.95, 1.0);
        const float3 lamp = float3(0.5 * (hMin + hMax), wMax - 0.08 * (wMax - wMin), 0.5 * depth);
        const float reach = 0.8 * (wMax - wMin);
        const float3 toLamp = lamp - q;
        const float falloff = 1.0 / (1.0 + dot(toLamp, toLamp) / (reach * reach));
        room.glow = colour * ao * lampColour * (ROOM_LAMP * falloff);
    }
    room.valid = true;
    return room;
}

// ---------------------------------------------------------------------------------------------------------------------
// Glass and water, traced (PathTracingNativeWaterGlass = 0). SCCT draws a glass surface over what is behind it as
//   behind * (1 - alpha) + alpha * coat, then adds its environment pass: reflection * envColour * Fresnel,
// all in gamma space (pt_capture.cpp GlassPass): coat = texture * material colour * lighting, alpha = texture.a *
// opacity. Here the lighting is the traced lights' game terms with a shadow ray to each, the reflection a traced mirror
// ray lit the same way: exact, so neither needs the denoiser. The denoiser gets the surface behind, and the
// reconstructor's compose pass (reconstruct_compose.hlsl) lays the glass over it in the game's gamma space:
// S_EMISSIVE rgb = the overlay of the glass in front (gamma units), a = 1 + 0.49 * the share of the surface behind that
// shows through it, 1.5 + 0.49 * that share with own water in front (its surface moves where nothing else does: the
// reconstructor marks it reactive for the upscaler); a = 0 where no glass is in front, rgb then the surface's own
// emission.

#define GLASS_LAYERS 3
#define COPLANAR_GLASS 0.5   // Unreal units along the ray: glass this close to a surface lies on it
// Unreal units: a mirror whose reflection is traced is met again from this far in front, which tells that meeting from
// the first (within MIRROR_REMEET_TOLERANCE). Not a round figure: glass a round distance in front of a mirror (the ray
// goes on 0.05 past glass) would be taken for it
#define MIRROR_REMEET           0.037
#define MIRROR_REMEET_TOLERANCE 0.005
// Water darkens what is under it with depth (Beer-Lambert): at its reference depth it lets WATER_DEEP times its colour
// through, and the ground it soaks is darker still (WET_GROUND: water fills its pores, it scatters less light)
#define WATER_DEEP      0.6
#define WET_GROUND      0.55
#define SCX_WATER_DEPTH 200.0  // Unreal units: SCX water (pools, the sea)
#define PUDDLE_DEPTH    4.0    // a puddle (water drawn with the glass shaders) where it is wettest
// What a mirror ray off glass or water sees (linear radiance), the surface it hits lit as GameLighting lights
float3 MirrorRadiance(float3 pos, float3 n, float3 R)
{
    // From glass or water, off any relief: relief as its flat triangles (virtual geometry: the diced relief)
    const Hit h = TraceTrianglesRange(RayOffset(pos, n), R, 0.0, FAR_RAY, MASK_SECONDARY | (VgOn() ? 0u : 0x80u));
    if (!h.hit)
        return FogSkyRay(SkyRay(R), pos, R);
    const BounceHit bh = ShadeBounce(h, R);
    return bh.emissive + GameToLinear(LinearToGame(bh.albedo) * GameLighting(bh.position, bh.normal, bh.receiverMask, false));
}

// Own water (pt_water.hlsli): the glints of the lights of its grid cell on its waves, linear radiance: each light as the
// direct pass lights a PBR surface (PbrLightWith), through water's GGX (F0 0.02, WATER_ROUGHNESS for the waves too small
// to trace), its lobe widened by the light's size as seen from the water (a sphere light, energy kept), its centre seen
// from the water. Every light of the cell, no sampling: the overlay does not pass the denoiser. bathe: the same lights
// reaching the water there (Lambert about its surface, linear), what lights its volume (WaterVolume).
#define WATER_ROUGHNESS     0.08
#define WATER_GLINT_LIGHTS  8u
float3 WaterGlints(float3 pos, float3 n, float3 V, uint receiverMask, out float3 bathe)
{
    float3 sum = 0.0;
    bathe = 0.0;
    if (lightCount == 0u)
        return sum;
    const uint2 cell = LightGridCell(pos);
    const uint count = min(cell.y, WATER_GLINT_LIGHTS);
    const uint recMask = max(receiverMask & 3u, 1u);
    const float alpha = WATER_ROUGHNESS * WATER_ROUGHNESS;
    for (uint k = 0u; k < count; ++k)
    {
        const LightRecord light = lights[lightGrid.Load((cell.x + k) * 4u)];
        if ((light.receiverMask & recMask) == 0u)
            continue;
        const float dist = light.kind == 2u ? FAR_RAY : max(distance(light.position, pos), 1.0);
        const float wide = saturate(alpha + (light.kind == 2u ? 0.0 : light.sourceRadius / (2.0 * dist)));
        const PbrLightTerms t = PbrLightWith(light, GameLightDefaults(light), -1.0, pos, n, n, V, 0.02, sqrt(wide), false);
        const float3 glint = t.specular * (alpha / wide) * (alpha / wide);
        if (dot(n, t.toLight) <= 0.0 || max(max(glint.r, max(glint.g, glint.b)), max(t.diffuse.r, max(t.diffuse.g, t.diffuse.b))) < 1e-4)
            continue;
        if (LightCentreVisible(light, pos, n))
        {
            sum += glint;
            bathe += t.diffuse;
        }
    }
    return sum;
}

// Own water's volume (pt_water.hlsli): what it takes out of the light per unit, absorbed and scattered (Beer-Lambert).
// Absorption the level's (WaterAbsorption), or as deep as WaterDepth lets WATER_DEEP of its colour through; scattering
// its turbidity (WaterTurbidity).
float3 WaterExtinction(float3 hue)
{
    const float3 absorbed = waterAbsorb.w > 0.5 ? waterAbsorb.rgb
        : -log(max(WATER_DEEP * hue, 0.02)) / max(waterBody.w, 1.0);
    return absorbed + waterVolume.x;
}

// The specks drifting in own water (WaterParticles), along the camera's bent ray under its surface (origin, a unit
// direction, len units to what it meets; surfaceZ its flat plane): their light (linear, what the camera gets of it) and
// how much of what is behind them they hide. At most one in each cell of a grid (waterVolume.w units a side), anywhere
// in it; the grid drifts with the water (the wind's way, sinking slowly) and is carried by its flow (WaterFlowField: how
// far the water has moved, taken where the ray is halfway through it), so what wades through sweeps them along. Each
// sways on its own within its cell. Walked front to back through the cells the ray crosses, at most
// WATER_PARTICLE_CELLS; one smaller than the pixel fades as its share of it.
#define WATER_PARTICLE_CELLS  32u
#define WATER_PARTICLE_ALBEDO 0.8   // pale silt, a little of the water's hue
float4 WaterParticles(float3 origin, float3 dir, float len, float surfaceZ, float3 extinction, float3 lit, float3 hue,
    float travelled)
{
    float4 r = 0.0;
    if (waterVolume.y <= 0.0 || len <= 0.0)
        return r;
    const float side = waterVolume.w, radius = waterVolume.z, seconds = waterWave.w;
    float2 wind;
    sincos(waterWave.z, wind.y, wind.x);
    float3 drift = float3(wind * 0.8, -0.1) * seconds;
    const float2 middle = (origin + dir * (0.5 * len)).xy;
    if (RipplesOn() && abs(surfaceZ - WaterGridPlane()) < WATER_PLANE_BAND)
        drift.xy += WaterFlowField(middle).zw;
    const float3 o = (origin - drift) / side;   // in cells of the drifting grid
    // Where in its cell a speck may lie: off its sides by its sway and size
    const float sway = 0.1 * side;
    const float margin = min((sway + radius) / side, 0.45);
    int3 cell = int3(floor(o));
    const int3 stepCell = int3(dir.x >= 0.0 ? 1 : -1, dir.y >= 0.0 ? 1 : -1, dir.z >= 0.0 ? 1 : -1);
    const float3 delta = side / max(abs(dir), 1e-6);
    float3 next = (float3(cell) + float3(stepCell > 0) - o) * side / select(abs(dir) > 1e-6, dir, 1e-6);
    next = select(abs(dir) > 1e-6, next, 1e30);
    float t = 0.0;
    [loop]
    for (uint i = 0u; i < WATER_PARTICLE_CELLS && t < len && r.a < 0.98; ++i)
    {
        uint key = Hash(uint(cell.x) * 73856093u ^ uint(cell.y) * 19349663u ^ uint(cell.z) * 83492791u);
        if (float(key & 0xFFFFFFu) * (1.0 / 16777216.0) < waterVolume.y)
        {
            key = Hash(key);
            const float3 jitter = float3(key & 1023u, (key >> 10) & 1023u, (key >> 20) & 1023u) * (1.0 / 1023.0);
            key = Hash(key);
            const float3 phase = float3(key & 1023u, (key >> 10) & 1023u, (key >> 20) & 1023u) * (2.0 * PI / 1023.0);
            // Its place: anywhere in its cell, swaying (within it)
            float3 p = (float3(cell) + lerp(margin, 1.0 - margin, jitter)) * side + drift;
            p += float3(sin(seconds * 0.7 + phase.x), sin(seconds * 0.53 + phase.y), 0.5 * sin(seconds * 0.41 + phase.z)) * sway;
            const float along = dot(p - origin, dir);
            if (along > 0.0 && along < len && p.z < surfaceZ - radius)
            {
                const float miss = length(origin + dir * along - p);
                const float pixel = (travelled + along) * pixelSpread;
                const float size = max(radius, pixel);
                float cover = saturate(1.0 - miss / size);
                cover *= cover * (radius / size) * (radius / size);
                // The light that reaches it under the surface, what is left of its own on the way to the camera
                const float3 light = WATER_PARTICLE_ALBEDO * lerp(1.0, hue, 0.3) * lit * exp(-extinction * (surfaceZ - p.z + along));
                r.rgb += (1.0 - r.a) * cover * light;
                r.a += (1.0 - r.a) * cover;
            }
        }
        // On to the next cell the ray crosses
        t = min(next.x, min(next.y, next.z));
        if (next.x <= t) { cell.x += stepCell.x; next.x += delta.x; }
        else if (next.y <= t) { cell.y += stepCell.y; next.y += delta.y; }
        else { cell.z += stepCell.z; next.z += delta.z; }
    }
    return r;
}

// The render pixel a point lies on (its ray: pixel - jitter, ViewRay); false off screen
bool PixelOf(float3 worldPos, out uint2 pixel)
{
    pixel = 0;
    const float3 viewPos = mul(float4(worldPos, 1.0), worldToView).xyz;
    const float4 clip = mul(float4(viewPos, 1.0), viewToClip);
    if (viewPos.z <= 0.01 || clip.w <= 1e-5)
        return false;
    const float2 at = float2(clip.x / clip.w * 0.5 + 0.5, 0.5 - clip.y / clip.w * 0.5) * float2(renderSize) + jitter;
    if (any(at < 0.0) || any(at >= float2(renderSize)))
        return false;
    pixel = uint2(at);
    return true;
}

// The render pixel a point lies on, or the fallback off screen
uint2 ProjectToPixel(float3 worldPos, uint2 fallback)
{
    uint2 at;
    return PixelOf(worldPos, at) ? at : fallback;
}

float4 MotionVector(InstanceRecord inst, float3 localPos, float3 viewPos)
{
    const float4 curClip = mul(float4(viewPos, 1.0), viewToClip);
    if (historyValid == 0 || curClip.w <= 1e-5)
        return 0.0;
    const float2 curUV = float2(curClip.x / curClip.w * 0.5 + 0.5, 0.5 - curClip.y / curClip.w * 0.5);
    const float3 prevWorldPos = float3(
        dot(inst.prevObjRow0, float4(localPos, 1.0)),
        dot(inst.prevObjRow1, float4(localPos, 1.0)),
        dot(inst.prevObjRow2, float4(localPos, 1.0)));
    const float3 prevView = mul(float4(prevWorldPos, 1.0), prevWorldToView).xyz;
    const float4 prevClip = mul(float4(prevView, 1.0), prevViewToClip);
    if (prevView.z <= 0.01 || prevClip.w <= 1e-5)
        return 0.0;
    const float2 prevUV = float2(prevClip.x / prevClip.w * 0.5 + 0.5, 0.5 - prevClip.y / prevClip.w * 0.5);
    return float4(prevUV - curUV, prevView.z - max(viewPos.z, 1e-4), 0.0);
}

// A hit's surface as the primary pass shades it: its frame, texture coordinates, normals and position
struct Surface
{
    float2 triUv, triNUv;          // the triangle's texture coordinates at the hit, without parallax
    float3 e1, e2, cross12;        // its edges, world space, and their cross product
    float  worldArea;
    float3 face, vertexNormal, n;  // face (towards the ray), interpolated and shading normal
    bool   inside;                 // the ray met it from inside: against its vertex normal
    float2 d1, d2, nd1, nd2;       // its texture coordinates' edges, base and normal map
    float  det, ndet;
    float  coneWidth, grazing, footprint;
    float  parallaxHeight;
    float2 uv;
    float4 normalSample;
    float  lod;
    float3 baseColor;
    float3 flatPos, localPos, hitPos;
};

Surface SurfaceAt(Hit h, InstanceRecord inst, float3 rayDir, float travelled)
{
    const Triangle t = LoadTriangle(inst, h.primitive, h.bary);
    const float3x3 rotation = (float3x3)h.objectToWorld;

    const float3 e1 = mul(rotation, t.p1 - t.p0);
    const float3 e2 = mul(rotation, t.p2 - t.p0);
    const float3 cross12 = cross(e1, e2);
    const float worldArea = length(cross12);
    // Real relief: the face of the cell the ray met. Diced relief (virtual geometry): its flat triangle's, where the lights
    // end (S_FACE_NORM, pt_direct.hlsl). Up close under a grazing light every diced facet turned a little away from it
    // went black, facet by facet; the height map's normal shades the slopes smoothly, as on the relief traced in boxes,
    // and the diced rims still cast their shadows
    const float3 faceRaw = h.relief && !VgOn() ? mul(h.reliefNormal, h.worldToObject) : cross12;
    float3 face = dot(faceRaw, faceRaw) > 1e-24 ? normalize(faceRaw) : -rayDir;
    if (dot(face, rayDir) > 0.0)
        face = -face;

    const float3 transformedNormal = mul(t.n, h.worldToObject);
    const bool inside = dot(transformedNormal, rayDir) > 0.0;
    float3 n = dot(transformedNormal, transformedNormal) > 1e-12 ? normalize(transformedNormal) : face;
    if (dot(n, face) < 0.0)
        n = -n;
    const float3 vertexNormal = n;

    const float2 d1 = t.uv1 - t.uv0;
    const float2 d2 = t.uv2 - t.uv0;
    const float det = d1.x * d2.y - d2.x * d1.y;
    const float2 nd1 = t.nUv1 - t.nUv0;
    const float2 nd2 = t.nUv2 - t.nUv0;
    const float ndet = nd1.x * nd2.y - nd2.x * nd1.y;
    const float totalT = travelled + h.t;
    const float coneWidth = totalT * pixelSpread;
    const float grazing = sqrt(max(abs(dot(face, rayDir)), 0.12));
    const float footprint = coneWidth * sqrt(abs(det) / max(worldArea, 1e-12)) / grazing;
    const float nFootprint = coneWidth * sqrt(abs(ndet) / max(worldArea, 1e-12)) / grazing;

    float3 tangent, bitangent;
    const bool hasFrame = BuildTangentFrame(t.nUv0, t.nUv1, t.nUv2, e1, e2, ndet, n, tangent, bitangent);
    const float3 V = -rayDir;
    float parallaxHeight = 1.0;
    float parallaxLod = 4.0;
    // Real relief (INST_FLAG_RELIEF) is not shifted by the parallax: the ray met its texel. Its height map still shades it.
    // A loose set's height map (INST_FLAG_LOOSE_HEIGHT) neither: only its bump
    const bool displaced = (inst.flags & INST_FLAG_RELIEF) != 0u;
    const bool looseHeight = (inst.flags & INST_FLAG_LOOSE_HEIGHT) != 0u;
    const float2 nUv = hasFrame && !displaced && !looseHeight
        ? ApplyParallax(inst.heightTexture, inst.heightScale, t.nUv, V, tangent, bitangent, n, nFootprint, parallaxHeight, parallaxLod)
        : t.nUv;
    if (hasFrame && (displaced || looseHeight) && inst.heightTexture != NO_TEXTURE && inst.heightScale > 1e-5)
    {
        const float lod = max(TextureLod(inst.heightTexture, nFootprint) - 0.5, 0.0);
        if (saturate(1.0 - lod * 0.32) > 0.08)
        {
            parallaxLod = lod;
            parallaxHeight = SampleHeight(inst.heightTexture, nUv, lod);
        }
    }
    const float2 uv = t.uv + (nUv - t.nUv);

    float4 normalSample;
    n = ShadingNormal(inst, nUv, tangent, bitangent, hasFrame, n, face, rayDir, nFootprint, parallaxHeight, parallaxLod, normalSample);

    const float lod = TextureLod(inst.texture, footprint);
    const float4 texel = SampleAlbedo(inst, uv, max(lod, 0.0));
    float3 baseColor = saturate(texel.rgb);
    if (inst.heightTexture != NO_TEXTURE && inst.heightScale > 1e-5 && !displaced && !looseHeight)
        baseColor *= lerp(0.68, 1.0, parallaxHeight);

    // On real relief the point the ray met lies off the flat triangle, at the barycentrics of its texture coordinates
    const float3 flatPos = mul(h.objectToWorld, float4(t.p0, 1.0)) + e1 * h.bary.x + e2 * h.bary.y;
    const float3 localPos = h.relief ? h.reliefLocal : t.p0 + (t.p1 - t.p0) * h.bary.x + (t.p2 - t.p0) * h.bary.y;
    const float3 hitPos = h.relief ? mul(h.objectToWorld, float4(h.reliefLocal, 1.0)) : flatPos;

    Surface s;
    s.triUv = t.uv;
    s.triNUv = t.nUv;
    s.e1 = e1;
    s.e2 = e2;
    s.cross12 = cross12;
    s.worldArea = worldArea;
    s.face = face;
    s.vertexNormal = vertexNormal;
    s.n = n;
    s.inside = inside;
    s.d1 = d1;
    s.d2 = d2;
    s.nd1 = nd1;
    s.nd2 = nd2;
    s.det = det;
    s.ndet = ndet;
    s.coneWidth = coneWidth;
    s.grazing = grazing;
    s.footprint = footprint;
    s.parallaxHeight = parallaxHeight;
    s.uv = uv;
    s.normalSample = normalSample;
    s.lod = lod;
    s.baseColor = baseColor;
    s.flatPos = flatPos;
    s.localPos = localPos;
    s.hitPos = hitPos;
    return s;
}

// Whether two triangles of an instance share an edge: two corners in the same place (a hard edge splits its vertices)
bool SharesEdge(uint instance, uint a, uint b)
{
    const InstanceRecord inst = instances[instance];
    const uint3 ia = indices.Load3((inst.indexBase + a * 3) * 4) + inst.vertexBase;
    const uint3 ib = indices.Load3((inst.indexBase + b * 3) * 4) + inst.vertexBase;
    const float3 a0 = asfloat(vertices.Load3(ia.x * VERTEX_STRIDE)), a1 = asfloat(vertices.Load3(ia.y * VERTEX_STRIDE));
    const float3 a2 = asfloat(vertices.Load3(ia.z * VERTEX_STRIDE)), b0 = asfloat(vertices.Load3(ib.x * VERTEX_STRIDE));
    const float3 b1 = asfloat(vertices.Load3(ib.y * VERTEX_STRIDE)), b2 = asfloat(vertices.Load3(ib.z * VERTEX_STRIDE));
    const uint common = ((all(a0 == b0) || all(a0 == b1) || all(a0 == b2)) ? 1u : 0u) +
                        ((all(a1 == b0) || all(a1 == b1) || all(a1 == b2)) ? 1u : 0u) +
                        ((all(a2 == b0) || all(a2 == b1) || all(a2 == b2)) ? 1u : 0u);
    return common >= 2u;
}

// Where a ray meeting real relief (h) first crossed a flat triangle of real relief (mask 0x80), the surface the game drew
// there; t -1: it crossed none. The relief it met past that is the crossed triangle's own, or a neighbour's across an
// edge they share (a fold, or a ray slipping between the two). Any other surface met there (other) lies in the crossed
// relief's hollow and fills it (a beam through a ceiling, the ceiling's triangle running on behind the beam's face), unless
// a relief carves that surface away there (FaceCarved: a slab's side below its top, the top's triangle met past it not
// the one along that edge). The line where the two meet stays as the game draws it; hollows running into the other
// surface would show it down in dark crevices along that line.
struct Crossing
{
    float    t;
    bool     other;
    uint     instance;
    uint     primitive;
    float2   bary;
    float3x4 objectToWorld;
    float3x3 worldToObject;
};

Crossing ReliefCrossing(float3 origin, float3 direction, Hit h)
{
    Crossing c = (Crossing)0;
    c.t = -1.0;
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = 0.0;
    ray.TMax = h.t;
    // Virtual geometry's flat meshes (hit group index 1, pt_backend_scene.cpp WriteInstance) only mark where the game drew
    // its surface: its relief is real geometry, met where it stands, never filled
    RayQuery<RAY_FLAG_FORCE_NON_OPAQUE | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES> q;
    q.TraceRayInline(scene, RAY_FLAG_FORCE_NON_OPAQUE | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES, 0x80, ray);
    while (q.Proceed())
        if (q.CandidateInstanceContributionToHitGroupIndex() == 0u)
            q.CommitNonOpaqueTriangleHit();
    if (q.CommittedStatus() != COMMITTED_TRIANGLE_HIT)
        return c;
    c.t = q.CommittedRayT();
    c.instance = q.CommittedInstanceID();
    c.primitive = q.CommittedPrimitiveIndex();
    c.bary = q.CommittedTriangleBarycentrics();
    c.objectToWorld = q.CommittedObjectToWorld3x4();
    c.worldToObject = (float3x3)q.CommittedWorldToObject3x4();
    // Another draw of the same relief (the game splits one surface into several, displace.hlsl LinkCS): the ray went on
    // from its hollow into this one's
    const bool sameRelief = c.instance != h.instance &&
        instances[c.instance].reliefTexture == instances[h.instance].reliefTexture;
    c.other = !sameRelief && (c.instance != h.instance ||
        (c.primitive != h.primitive && !SharesEdge(h.instance, c.primitive, h.primitive)));
    return c;
}

// ReliefCrossing for the hit h shaded: the other surface crossed, unless carved (the trace loop's FaceCarved), becomes h,
// traced flat
float ReliefEntry(float3 origin, float3 direction, inout Hit h, bool crossingCarved)
{
    const Crossing c = ReliefCrossing(origin, direction, h);
    if (c.t >= 0.0 && c.other && !crossingCarved)
    {
        h.relief = false;
        h.instance = c.instance;
        h.primitive = c.primitive;
        h.bary = c.bary;
        h.t = c.t;
        h.objectToWorld = c.objectToWorld;
        h.worldToObject = c.worldToObject;
        return -1.0;
    }
    return c.t;
}

// Whether a ray crossed a flat triangle of real relief (mask 0x80) before tMax: asked of the camera ray up to what it
// meets first, unless that is relief. It went on past the surface the game drew there, beside a silhouette the relief
// cuts into. The game's depth and stencil still hold that surface, and what the game draws after the composite (its sky
// zone, rain, glass and water) would stop at it: the composite puts the traced depth in its place (S_F0 alpha:
// composite.hlsl, TransferReliefDepth).
// The flat markers of relief: virtual geometry's in a structure of their own (PathTracingVirtualGeometryOwnMarkers), else
// the scene, bound here (pt_backend_render.cpp)
RaytracingAccelerationStructure reliefMarkers : register(t6);

bool ReliefPassed(float3 origin, float3 direction, float tMax)
{
    if ((lightGridSide & FLAG_RELIEF) == 0u || (lightGridSide & FLAG_VG_PROBE_NO_PASSED) != 0u || !(tMax > 0.0))
        return false;
    RayDesc ray;
    ray.Origin = origin;
    ray.Direction = direction;
    ray.TMin = 0.0;
    ray.TMax = tMax;
    RayQuery<RAY_FLAG_FORCE_OPAQUE | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES | RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH> q;
    q.TraceRayInline(reliefMarkers, RAY_FLAG_FORCE_OPAQUE | RAY_FLAG_SKIP_PROCEDURAL_PRIMITIVES | RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH,
        0x80, ray);
    q.Proceed();
    return q.CommittedStatus() == COMMITTED_TRIANGLE_HIT;
}

// Where a ray meets the plane of the flat triangle a diced relief hit (h, VgResolve) lies on, at most h.t: the depth its
// G-buffer gives (ShadeSurface's tFlat)
float VgFlatT(Hit h, float3 origin, float3 direction)
{
    const InstanceRecord ri = instances[h.instance];
    const uint3 idx = indices.Load3((ri.indexBase + h.primitive * 3) * 4) + ri.vertexBase;
    const float3 a = mul(h.objectToWorld, float4(asfloat(vertices.Load3(idx.x * VERTEX_STRIDE)), 1.0));
    const float3 b = mul(h.objectToWorld, float4(asfloat(vertices.Load3(idx.y * VERTEX_STRIDE)), 1.0));
    const float3 c = mul(h.objectToWorld, float4(asfloat(vertices.Load3(idx.z * VERTEX_STRIDE)), 1.0));
    const float3 n = cross(b - a, c - a);
    const float crossing = dot(direction, n);
    return abs(crossing) > 1e-6 * length(n) ? clamp(dot(a - origin, n) / crossing, 0.0, h.t) : h.t;
}

// The surface a primary ray ends on, behind the glass and water it passed: what those add and let through, the water
// over it
void ShadeSurface(uint2 pixel, bool isCenterPixel, bool reliefPassed, Hit h, bool crossingCarved, InstanceRecord inst,
                  float3 rayOrig, float3 rayDir, float travelled,
                  bool inFront, float glassT, float3 glassOverlay, bool refracted, bool waterAbove, bool waterPuddle,
                  float waterWet, float3 waterColour, float3 puddleGround, bool ownWaterAbove, float3 waterLight)
{
    // Debug view 7 (wireframe): the triangles met, their edges green on diced relief (VgResolve keeps its barycentrics),
    // red on the rest, grey inside. Written here, while the hit is fresh: held to the end the pass spills to scratch
    if (debugView == 7u)
    {
        const bool edge = min(1.0 - h.bary.x - h.bary.y, min(h.bary.x, h.bary.y)) < 0.04;
        const bool diced = h.relief && VgOn();
        screen[S_DIFFUSE_ALBEDO][pixel] = float4(edge ? (diced ? float3(0.1, 1.0, 0.1) : float3(1.0, 0.1, 0.1)) : 0.3, 1.0);
    }
    // Debug view 8 (relief depth): how far a diced relief hit lies below its triangle's plane, as a share of the relief's
    // depth: green on the plane, red to yellow down to the floor, blue above the plane; grey where nothing is diced
    if (debugView == 8u)
    {
        float3 colour = 0.25;
        if (h.relief && VgOn())
        {
            const InstanceRecord ri = instances[h.instance];
            const float4 header = asfloat(vertices.Load4(ri.reliefBlock));
            const uint3 idx = indices.Load3((ri.indexBase + h.primitive * 3) * 4) + ri.vertexBase;
            const float3 p0 = asfloat(vertices.Load3(idx.x * VERTEX_STRIDE));
            float3 n = cross(asfloat(vertices.Load3(idx.y * VERTEX_STRIDE)) - p0, asfloat(vertices.Load3(idx.z * VERTEX_STRIDE)) - p0);
            n *= dot(n, VertexNormal(ri, idx.x) + VertexNormal(ri, idx.y) + VertexNormal(ri, idx.z)) < 0.0 ? -1.0 : 1.0;
            const float len = length(n), floorDepth = -header.w * header.x;
            const float depth = len > 1e-15 && floorDepth > 1e-9 ? -dot(h.reliefLocal - p0, n / len) / floorDepth : 0.0;
            colour = depth < -0.02 ? float3(0.1, 0.3, 1.0) : depth < 0.02 ? float3(0.1, 0.8, 0.1)
                                   : float3(1.0, saturate(depth), 0.0) * (0.35 + 0.65 * saturate(depth));
        }
        screen[S_DIFFUSE_ALBEDO][pixel] = float4(colour, 1.0);
    }
    float reliefEntry = -1.0;
    if (h.relief)
        reliefEntry = ReliefEntry(rayOrig, rayDir, h, crossingCarved);
    inst = instances[h.instance];   // h's, which ReliefEntry may have moved to another object (loaded again here, not
                                    // held from before: the pass keeps its registers)
    const Surface s = SurfaceAt(h, inst, rayDir, travelled);
    const float3 V = -rayDir;
    // Under water the bent ray can meet an opaque mesh from inside, through a gap the game's straight view never shows (a
    // character's knee pad at the water line): there it is shaded as its outside, lit and shadowed from that side
    const bool fromInside = refracted && s.inside && (inst.flags & (INST_FLAG_TRANSLUCENT | INST_FLAG_TWO_SIDED)) == 0u;
    const float flip = fromInside ? -1.0 : 1.0;
    const float3 face = s.face * flip, vertexNormal = s.vertexNormal * flip, hitPos = s.hitPos, flatPos = s.flatPos, localPos = s.localPos;
    const float3 e1 = s.e1, e2 = s.e2, cross12 = s.cross12, baseColor = s.baseColor;
    const float worldArea = s.worldArea, footprint = s.footprint, coneWidth = s.coneWidth, det = s.det, ndet = s.ndet;
    const float2 uv = s.uv, d1 = s.d1, d2 = s.d2, nd1 = s.nd1, nd2 = s.nd2;
    const float4 normalSample = s.normalSample;
    float3 n = s.n * flip;

    // Specular mask & shininess extraction from SCCT material
    float specMask = inst.specularStrength;
    if (inst.specularMaskScale != 0.0)
    {
        if (inst.specularChannel == 3 && inst.normalTexture != NO_TEXTURE && (inst.flags & INST_FLAG_LOOSE) == 0u)
        {
            specMask += inst.specularMaskScale * normalSample.a;
        }
        else if (inst.specularTexture != NO_TEXTURE)
        {
            const float4 sm = textures[NonUniformResourceIndex(inst.specularTexture)]
                .SampleLevel(linearWrap, uv, TextureLod(inst.specularTexture, footprint));
            specMask += inst.specularMaskScale * SelectChannel(sm, inst.specularChannel);
        }
    }
    specMask = saturate(specMask);

    float exponent = inst.specularExponent;
    // A loose set's normal map in place of the game's: the game's, whose alpha is its mask and exponent, comes in the
    // specular slot (pt_backend_scene.cpp WriteInstance)
    if (inst.specularExponentScale != 0.0 && (inst.flags & INST_FLAG_LOOSE) != 0u && inst.specularChannel == 3 &&
        inst.specularTexture != NO_TEXTURE)
        exponent += inst.specularExponentScale * textures[NonUniformResourceIndex(inst.specularTexture)]
            .SampleLevel(linearWrap, uv, TextureLod(inst.specularTexture, footprint)).a;
    else if (inst.specularExponentScale != 0.0 && inst.normalTexture != NO_TEXTURE)
        exponent += inst.specularExponentScale * normalSample.a;

    // Glass does not bend the view, so the raster layers (the game's opaque pass) hold the surface behind it too;
    // behind water they hold another
    float3 raster;
    float rasterRefl;
    float3 rasterReflTint = 1.0;
    int3 rasterTexel;
    const float waterDepth = waterPuddle ? waterWet * PUDDLE_DEPTH : 0.0;
    // Own water (pt_water.hlsli): the level's depth for its colour (WaterDepth)
    const float waterRefDepth = waterPuddle ? PUDDLE_DEPTH : ownWaterAbove ? max(waterBody.w, 1.0) : SCX_WATER_DEPTH;
    const float waterMaxDepth = waterPuddle ? 3.0 * PUDDLE_DEPTH : ownWaterAbove ? 2.0 * max(waterBody.w, 1.0) : 350.0;
    // Under a puddle: the ground the game drew, where the bent ray meets it (screen-space refraction)
    uint2 rasterPixel = waterAbove && waterDepth > 0.0 ? ProjectToPixel(h.t >= waterDepth ? hitPos : puddleGround, pixel) : pixel;
    // Real relief: the raster layers drew its flat surface without the game's parallax, so the texel the ray met is
    // where the flat surface has it on screen. That pixel holds it when the layers show this surface there (its vertex
    // normal), near enough to pass on to pt_direct.hlsl (RASTER_SHIFT).
    bool reliefRaster = !h.relief || PixelOf(flatPos, rasterPixel);
    const int2 rasterShift = h.relief ? int2(rasterPixel) - int2(pixel) : int2(0, 0);
    reliefRaster = reliefRaster && all(abs(rasterShift) <= RASTER_SHIFT);
    // A loose PBR set (INST_FLAG_LOOSE) on a game surface: the game's lighting, specular mask and reflection at the pixel
    // stay, its albedo and normal are the set's. A loose replacement mesh is not the surface the game drew.
    // The PBR variant (INST_FLAG_PBR) takes nothing of the game's surface: its own maps and the tracer's lights; at most
    // the game's ambient there (INST_FLAG_PBR_GAME_AMBIENT, where the game drew this surface)
    const bool looseSurface = (inst.flags & INST_FLAG_LOOSE) != 0u;
    const bool pbrSurface = (inst.flags & INST_FLAG_PBR) != 0u;
    const bool rasterSeen = !refracted && reliefRaster && (inst.flags & INST_FLAG_LOOSE_MESH) == 0u &&
        RasterSurface(rasterPixel, inst.tint.rgb, raster, rasterRefl, rasterReflTint, rasterTexel);
    bool rasterHit = rasterSeen && !pbrSurface;
    if (rasterHit && h.relief && (lightGridSide & FLAG_RASTER_SURFACE) != 0u)
    {
        const float3 drawn = rasterVertexNormal.Load(rasterTexel).xyz;
        rasterHit = dot(drawn, drawn) > 0.25 && dot(normalize(drawn), vertexNormal) > 0.98;
    }
    // The normal, specular mask and exponent the game's world shaders light this pixel with. The PBR variant: only the
    // environment pass's normal map, and only under a puddle, where the game's layers show it (rasterSeen; a vertex
    // normal check on relief, as rasterHit's, spilled registers on RDNA4): the water's ripples, which the puddle's ground
    // reflects about (the lighthouse's puddles lost them to their ground's set). Elsewhere its set's normal map shades it:
    // the game's pass laid over the lighthouse's whole ground flattened its set's relief
    if ((pbrSurface ? rasterSeen && waterPuddle && waterAbove : rasterHit) && (lightGridSide & FLAG_RASTER_SURFACE) != 0u)
    {
        const float4 surface = rasterSpecular.Load(rasterTexel);
        const float3 shading = rasterNormal.Load(rasterTexel).xyz;
        if (!looseSurface && dot(shading, shading) > 0.25)
            n = VisibleNormal(normalize(shading), face, rayDir);
        // The game's normal-mapped environment passes reflect about their own normal map (on wet ground its rain
        // ripples, rendered every frame): the traced reflection too, their normals weighted by how much each adds
        // and the rest of the reflection, from passes without a normal map, about the shading normal
        const float4 reflectionNormal = rasterReflectionNormal.Load(rasterTexel);
        if (reflectionNormal.a > 1e-3 && rasterRefl > 0.0)
        {
            const float3 blended = reflectionNormal.xyz + n * max(rasterRefl - reflectionNormal.a, 0.0);
            if (dot(blended, blended) > 1e-8)
                n = VisibleNormal(normalize(blended), face, rayDir);
        }
        if (surface.a > 0.5 && !pbrSurface)
        {
            specMask = saturate(surface.r);
            exponent = surface.g;
        }
    }

    float roughness;
    float metallic;
    float3 F0;
    const float envRefl = rasterHit && rasterRefl >= 0.0 ? rasterRefl : saturate(inst.envReflectivity);
    const float wet = saturate(inst.wetness);
    {
        const ScctSpec spec = ScctSpecular(inst, specMask, exponent, envRefl, wet, rasterHit && rasterRefl >= 0.0 ? rasterReflTint : 1.0);
        roughness = spec.roughness;
        metallic = spec.metallic;
        F0 = spec.F0;
    }
    LooseSpecular(inst, uv, max(s.lod, 0.0), baseColor, envRefl, wet, roughness, metallic, F0);
    // The PBR variant under a puddle: the film of water on it is what reflects, as smooth as water as far as it is wet
    // (its set's rough map lit the lighthouse's puddles as a broad milky glow under the lamp; the game's surface takes its
    // highlight from the game's specular, pt_direct.hlsl). Not the game's environment pass elsewhere: on the sets of the
    // lighthouse's wet rock and sand its strength sharpened them out of their own look
    if (pbrSurface)
    {
        F0 = PbrF0(baseColor, metallic);
        if (waterPuddle && waterAbove)
            roughness = lerp(roughness, min(roughness, 0.03), waterWet);
    }
    // The game's surfaces have no metal: the whole colour is diffuse, as the world shaders light it (unless a loose set's
    // metalness map says otherwise)
    if (rasterHit && (!looseSurface || (inst.pbrTextures >> 16) == NO_SLOT16))
        metallic = 0.0;
    // A strongly coloured environment pass: a cloth sheen in its colour (pt_shared.hlsli SheenPass). A loose set on the
    // surface keeps it: the game still draws its pass there (the bank's curtains, 03_Bank_Tex.furniture.Lobby_Rideaux_BNK_D,
    // lost their velvet to their set's roughness and the PBR variant's white Fresnel); the set's normal map gives the folds.
    // The PBR variant where the game's layers show the surface at all (rasterSeen; a vertex normal check on relief, as
    // rasterHit's, spilled registers on RDNA4)
    const bool sheen = (pbrSurface ? rasterSeen : rasterHit) && rasterRefl >= 0.0 && SheenPass(rasterRefl, rasterReflTint);
    if (sheen)
    {
        F0 = rasterRefl * rasterReflTint;
        roughness = SHEEN_ROUGHNESS;
        metallic = 0.0;
    }
    if (!inFront && isCenterPixel)
    {
        pickOut.Store4(0, uint4(h.instance, asuint(roughness), asuint(metallic), asuint(envRefl)));
        // The PBR inputs at the pixel (pt_material_overrides.cpp): shading, base colour (sRGB bytes), the SCX mask and
        // exponent the derived roughness comes from
        const uint3 c = uint3(round(LinearToGame(saturate(baseColor)) * 255.0));
        pickOut.Store4(16, uint4((pbrSurface ? 1u : 0u) | (looseSurface ? 2u : 0u) | (rasterHit ? 4u : 0u),
            c.r | (c.g << 8) | (c.b << 16), asuint(specMask), asuint(exponent)));
    }
    const float3 albedo = rasterHit && !looseSurface ? raster : baseColor;

    float3 diffuseAlbedo = albedo * (1.0 - metallic);
    const float NoV = saturate(dot(n, V));
    float3 specularAlbedo = sheen ? SheenColour(F0, NoV) : ApproximateBRDF(F0, roughness * roughness, NoV);
    // A mirror under its reflection, traced in front of it (the main loop's mirrorFace; met again from MIRROR_REMEET in
    // front): that is all its gloss. Matte here, so no reflection ray is spent on it (pt_indirect_specular.hlsl) and no
    // lamp glints off it twice
    if ((inst.flags & INST_FLAG_MIRROR) != 0u && inFront && abs(h.t - MIRROR_REMEET) <= MIRROR_REMEET_TOLERANCE)
    {
        specularAlbedo = 0.0;
        F0 = 0.0;
        roughness = 1.0;
    }
    // Under own water: its volume. The light this surface sends loses to it on the camera's bent ray through it (h.t
    // from just under its plane, rayOrig) and on the way down to it (as deep as it lies, the light from above); the water
    // on the ray glows with the light that reaches it (single scattering: the zone's ambient and a quarter of the lights
    // falling on its surface, waterLight, as a medium scatters them all round), and its particles hide some of the
    // surface and send their own light. Both laid over it, as glass lays its light (glassOverlay).
    if (waterAbove && ownWaterAbove)
    {
        const float surfaceZ = rayOrig.z;
        const float down = max(surfaceZ - hitPos.z, 0.0);
        const float3 extinction = WaterExtinction(waterColour);
        const float3 viewKept = exp(-extinction * h.t);
        const float3 lit = ambient + 0.25 * waterLight;
        const float3 glow = waterVolume.x / max(extinction, 1e-6) * (1.0 - viewKept) * waterColour * lit *
            exp(-extinction * (0.5 * down));
        // A speck is a solid grain: the side facing a light takes all of it
        const float4 specks = WaterParticles(rayOrig, rayDir, h.t, surfaceZ, extinction, ambient + waterLight, waterColour,
            travelled);
        const float3 kept = viewKept * exp(-extinction * down) * (1.0 - specks.a);
        diffuseAlbedo *= kept;
        specularAlbedo *= kept;
        glassOverlay += glassT * LinearToGame(glow * (1.0 - specks.a) + specks.rgb);
    }
    // Under water: Beer-Lambert by the depth through it, its ground soaked. SCX water fades in from the shoreline; a
    // puddle as the game blends it, by its wetness per pixel: the depth too, its mesh can lie above the ground at its edge
    else if (waterAbove)
    {
        const float realDepth = min(h.t, waterMaxDepth);
        const float depth = waterDepth > 0.0 ? waterWet * max(realDepth, PUDDLE_DEPTH) : realDepth;
        const float3 absorbed = pow(max(WATER_DEEP * waterColour, 0.02), depth / waterRefDepth);
        const float shoreFade = waterDepth > 0.0 ? 1.0 : smoothstep(0.0, 24.0, h.t);
        diffuseAlbedo *= lerp(1.0, absorbed * lerp(1.0, WET_GROUND, waterWet), shoreFade);
    }

    // Emissive: base emissive + HDR glow mask texture
    float3 emissive = rasterHit ? 0.0 : max(inst.emissive, 0.0);
    if (!rasterHit && inst.emissiveMaskScale > 0.0 && inst.emissiveTexture != NO_TEXTURE)
    {
        const float4 emTex = textures[NonUniformResourceIndex(inst.emissiveTexture)]
            .SampleLevel(linearWrap, uv, TextureLod(inst.emissiveTexture, footprint));
        const float mask = max(emTex.b, emTex.r);
        emissive += mask * inst.emissiveMaskScale * max(baseColor, float3(0.25, 0.25, 0.25));
    }
    // Behind glass the slot carries the glass instead, this surface's light folded into it as seen through it
    // A window pane in a building's wall: the room behind it, through the glass (what its reflection leaves), the
    // game's painted pane a thin layer over it
    const float pane = (inst.flags & INST_FLAG_FACADE) != 0u && rasterHit && abs(vertexNormal.z) < 0.35
        ? smoothstep(0.05, 0.25, rasterRefl) : 0.0;
    if (pane > 0.0)
    {
        const bool normalAlpha = inst.specularChannel == 3 && inst.normalTexture != NO_TEXTURE;
        const bool masked = normalAlpha || inst.specularTexture != NO_TEXTURE;
        const float2 m1 = normalAlpha ? nd1 : d1, m2 = normalAlpha ? nd2 : d2;
        const float mdet = normalAlpha ? ndet : det;
        if (masked && abs(mdet) > 1e-12)
        {
            const float3 dPdu = (e1 * m2.y - e2 * m1.y) / mdet;
            const float3 dPdv = (e2 * m1.x - e1 * m2.x) / mdet;
            const Room room = InteriorRoom(inst, normalAlpha, normalAlpha ? s.triNUv : s.triUv, dPdu, dPdv, vertexNormal,
                rayDir, hitPos, coneWidth);
            if (room.valid && all(isfinite(room.albedo)) && all(isfinite(room.glow)))
            {
                const float through = 1.0 - Luminance(FresnelSchlick(F0, NoV));
                const float share = pane * room.cover;
                diffuseAlbedo = lerp(diffuseAlbedo, lerp(room.albedo, albedo, ROOM_PAINTED) * through, share);
                emissive += room.glow * (through * share);
            }
        }
    }
    // An unlit surface (a light tube, a bulb) sends the colour the game shows it in and takes no light. Where the game
    // shows it, the composite lays that colour over the traced one (composite.hlsl WithRaster).
    if ((inst.flags & INST_FLAG_UNLIT) != 0u)
    {
        emissive = GameToLinear(saturate(baseColor * max(inst.emissive, 0.0)));
        diffuseAlbedo = 0.0;
    }
    float4 emissiveOut = float4(emissive, 0.0);
    if (inFront)
        emissiveOut = float4(glassOverlay + glassT * LinearToGame(emissive), (ownWaterAbove ? 1.5 : 1.0) + 0.49 * glassT);

    // World hit position & view-space depth. On real relief the depth is where the game drew it, where the ray first
    // crossed a flat triangle of relief: the composite is depth tested against the game's depth (composite.hlsl PSMain),
    // and a relief hit lies behind it, at grazing angles by far more than the test's margin. Near a fold the ray can
    // cross one triangle and meet its neighbour's relief, whose own plane it crosses behind the first. Without that
    // crossing, the hit triangle's plane. The motion is the hit's own.
    // Under own water, its surface where the ray met it (rayOrig): the ray bends there, so what lies under it shows where
    // the game did not draw it, and the game's depth holds its own unbent view of it (a wading leg); the composite would
    // keep the game's frame where that is in front of the bent ray's hit. Rain and splashes the game draws after the
    // composite meet the surface.
    float3 flatFace = worldArea > 1e-12 ? cross12 / worldArea : face;
    if (dot(flatFace, rayDir) > 0.0)
        flatFace = -flatFace;
    const float crossing = dot(rayDir, flatFace);
    const float tFlat = reliefEntry >= 0.0 ? reliefEntry
                      : crossing < -1e-6 ? clamp(dot(flatPos - rayOrig, flatFace) / crossing, 0.0, h.t) : h.t;
    const float3 viewPos = mul(float4(hitPos, 1.0), worldToView).xyz;
    const float3 depthView = waterAbove && ownWaterAbove ? mul(float4(rayOrig, 1.0), worldToView).xyz
                           : h.relief ? mul(float4(rayOrig + rayDir * tFlat, 1.0), worldToView).xyz : viewPos;
    const float linearDepth = max(depthView.z, 1e-4);
    const float4 depthClip = mul(float4(depthView, 1.0), viewToClip);
    const float deviceDepth = saturate(depthClip.z / max(depthClip.w, 1e-6));
    float4 motion = MotionVector(inst, localPos, viewPos);
    // Under own water: what this pixel shows of the ground moves as the surface above changes, where nothing else does.
    // Last frame's surface bent the ray to the point puddleGround * h.t on (the turn since, the main loop), so the point
    // seen here was then seen where that much the other way lies on screen now (the ground's mapping as good as a shift).
    if (waterAbove && ownWaterAbove && historyValid != 0u && any(puddleGround != 0.0))
    {
        const float4 hereClip = mul(float4(viewPos, 1.0), viewToClip);
        const float4 thenClip = mul(float4(mul(float4(hitPos - puddleGround * h.t, 1.0), worldToView).xyz, 1.0), viewToClip);
        if (hereClip.w > 1e-5 && thenClip.w > 1e-5)
        {
            const float2 here = hereClip.xy / hereClip.w;
            const float2 then = thenClip.xy / thenClip.w;
            motion.xy += float2(then.x - here.x, here.y - then.y) * 0.5;
        }
    }

    const float2 octNormal = NormalToOctahedronUv(n);
    const float matFrac = float(min(inst.materialType, 3u)) / 3.0;

    screen[S_LINEAR_DEPTH][pixel]          = float4(linearDepth, 0, 0, 0);
    screen[S_DEVICE_DEPTH][pixel]          = float4(deviceDepth, 0, 0, 0);
    screen[S_MOTION_VECTORS][pixel]        = motion;
    screen[S_NORMALS_OCT_ROUGH_MAT][pixel] = float4(octNormal, roughness, matFrac);
    screen[S_WORLD_NORMALS_ROUGH][pixel]   = float4(n, roughness);
    if (debugView != 7u && debugView != 8u)   // the wireframe's and the relief depth's own, written above
        screen[S_DIFFUSE_ALBEDO][pixel]    = float4(diffuseAlbedo, 1.0);
    screen[S_SPECULAR_ALBEDO][pixel]       = float4(specularAlbedo, metallic);
    screen[S_EMISSIVE][pixel]              = emissiveOut;
    // The PBR variant: -(1 + code) (pt_direct.hlsl PBR_CODE_*): 1 the game's ambient there, 2 the game's light response.
    // Where the game drew it, with LooseLightLists, RECEIVER_RASTER brings the object's light list and the game's vertex
    // normal (with RECEIVER_LOOSE: not the layers' normal map)
    const bool pbrGameAmbient = pbrSurface && rasterSeen && (inst.flags & INST_FLAG_PBR_GAME_AMBIENT) != 0u;
    const bool pbrResponse = pbrSurface && (inst.flags & INST_FLAG_PBR_GAME_RESPONSE) != 0u;
    const bool pbrLists = pbrSurface && rasterSeen && (inst.flags & INST_FLAG_PBR_LIGHT_LISTS) != 0u;
    const bool gameReceiver = rasterHit || pbrLists;
    const uint pbrCode = (pbrGameAmbient ? 1u : 0u) | (pbrResponse ? 2u : 0u);
    screen[S_HIT_POS][pixel]               = float4(hitPos, pbrSurface ? -1.0 - float(pbrCode)
                                                                       : PackGameSpecular(specMask, exponent));
    // A two-sided surface's face normal at length 0.5 (INST_FLAG_TWO_SIDED): pt_direct.hlsl lets light through it
    screen[S_FACE_NORM][pixel]             = float4(face * ((inst.flags & INST_FLAG_TWO_SIDED) != 0u ? 0.5 : 1.0), PackReceiver(inst.receiverMask | (gameReceiver ? RECEIVER_RASTER : 0u) |
                                                               (gameReceiver && looseSurface ? RECEIVER_LOOSE : 0u),
                                                               gameReceiver ? rasterShift : int2(0, 0)));
    // a: the relief flag; under own water +-(OWN_WATER_DEPTH_BASE + its depth here), the sign the flag (pt_direct.hlsl
    // lays its caustics)
    const float waterMark = waterAbove && ownWaterAbove ? OWN_WATER_DEPTH_BASE + max(rayOrig.z - hitPos.z, 0.0) : 0.0;
    screen[S_F0][pixel]                    = float4(sheen ? -F0 : F0, waterMark > 0.0 ? (reliefPassed ? waterMark : -waterMark)
                                                                                 : reliefPassed ? 1.0 : 0.0);
    // Real relief: the bounce rays meet relief as its flat triangles, so they leave this one's, from just above it.
    // Virtual geometry: they meet the diced relief, and leave from the point met
    const float lift = max(dot(RayOffset(flatPos, flatFace) - hitPos, flatFace), 1e-3);
    screen[S_BOUNCE_LIFT][pixel]           = h.relief && !VgOn() ? float4(flatFace, lift) : float4(0, 0, 0, 0);
}

[RootSignature(PT_RS)]
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= renderSize))
        return;

    const uint2 pixel = id.xy;
    // Apply inverse projection jitter offset so rays match FSR/DLSS projection jitter convention
    const float3 rayView = normalize(ViewRay(float2(pixel) - jitter));
    const float3 primaryDir = normalize(mul(float4(rayView, 0.0), viewToWorld).xyz);
    const bool isCenterPixel = all(pixel == (renderSize / 2u));

    float3 rayOrig = cameraPos;
    float3 rayDir  = primaryDir;
    // 0x01 opaque/masked + 0x04 glass and water, unless the game draws those itself
    const bool tracedTranslucency = (lightGridSide & FLAG_GAME_TRANSLUCENCY) == 0u;
    uint traceMask = tracedTranslucency ? 0x05 : 0x01;

    // The glass and water in front of the surface: what they add (gamma units) and the share of it they let through
    float  glassT = 1.0;
    float3 glassOverlay = 0.0;
    bool   inFront = false;
    bool   refracted = false;      // through water: the raster layers do not show the surface behind
    float  travelled = 0.0;        // ray length to this hit, for texture LOD
    bool   waterAbove = false;     // the last surface passed was water: its depth darkens and tints what is under it
    float3 waterColour = 1.0;      // its hue: what deep water of it absorbs least (WaterAbsorption)
    bool   waterPuddle = false;    // a puddle (the game's glass shaders): as deep as it is wet; else SCX water
    float  waterWet = 0.0;         // how soaked the ground under it is
    float3 puddleGround = 0.0;     // a puddle: its ground at its depth along the bent ray (ProjectToPixel)
    bool   ownWaterAbove = false;  // that water is the tracer's own (INST_FLAG_OWN_WATER): its depth is the level's
    float3 waterLight = 0.0;       // own water: the lights reaching its surface where the ray met it (WaterGlints bathe)

    // Glass the game lays flush on a surface (puddles): drawn after it with a less-or-equal depth test, so on top of it.
    // A ray meeting such a surface looks for glass about that distance, and the surface waits behind the glass.
    Hit behindGlass = (Hit)0;
    bool behindCarved = false;   // behindGlass's crossingCarved
    bool reliefPassed = false;   // the camera ray went past a relief's flat surface (ReliefPassed)

    // A lane whose ray has ended waits for the others of its wave: the loop runs while any of them has a ray, and the
    // lane shades and writes its surface before it waits. A lane leaving the loop would keep all it had shaded in
    // registers through the others' layers, their relief search (relief.hlsli) and mirror rays, and on RDNA4 a pass
    // that runs out of registers (spills to scratch) returns whole waves of garbage: blocks of 8x4 pixels.
    bool done = false;
    for (int layer = 0; layer <= GLASS_LAYERS && WaveActiveAnyTrue(!done); ++layer)
    {
        if (done)
            continue;
        Hit h = behindGlass;
        bool crossingCarved = behindCarved;   // the other surface the ray crossed to its relief is carved (ReliefCrossing)
        behindGlass = (Hit)0;
        behindCarved = false;
        if (!h.hit)
        {
            // A face a relief carves away (pt_shared.hlsli FaceCarved): the ray goes on past it, a triangle it meets or one
            // it crossed on its way to a relief (ReliefCrossing). Past a carved crossing the face met is looked at next, not
            // traced again (a slab's side left through from within its top's hollow). One trace and one test in the loop:
            // a second of either inlined spills the pass to scratch.
            float tStart = 0.0;
            bool retest = false;
            [loop]
            for (uint carve = 0u; ; ++carve)
            {
                if (!retest)
                    h = TraceClosestRange(rayOrig, rayDir, tStart, FAR_RAY, traceMask, true);
                Crossing c = (Crossing)0;
                if (!retest && h.hit && h.relief && (lightGridSide & FLAG_NO_BOX_RELIEF) == 0u)
                    c = ReliefCrossing(rayOrig, rayDir, h);
                // The face met (without relief, or of relief at an outside corner of another: ReliefCorner, past a
                // carved crossing only one the ray leaves through), or the other surface crossed on the way to the relief
                const bool own = h.hit && !c.other;
                const InstanceRecord faceRecord = instances[own ? h.instance : c.instance];
                const bool candidate = CarveOn() && (c.other || (own && (h.relief ? ReliefCorner(faceRecord, h.primitive, mul(h.worldToObject, rayDir), retest)
                                                                    : Carvable(faceRecord))));
                const bool carved = candidate && FaceCarved(faceRecord, own ? h.primitive : c.primitive,
                    own ? h.objectToWorld : c.objectToWorld, rayOrig + rayDir * (own ? h.t : c.t));
                crossingCarved = (retest && crossingCarved) || (c.other && carved);
                retest = c.other && carved;
                if (carve >= 3u || !(retest || (own && carved)))
                    break;
                if (!retest)
                    tStart = h.t * (1.0 + 1e-4) + 0.01;
            }
            if (h.hit && (traceMask & 0x04u) != 0u && (instances[h.instance].flags & INST_FLAG_TRANSLUCENT) == 0u)
            {
                const float window = COPLANAR_GLASS + h.t * 1e-3;
                const Hit g = TraceTrianglesRange(rayOrig, rayDir, max(h.t - window, 0.0), h.t + window, 0x04u);
                if (g.hit)
                {
                    behindGlass = h;
                    behindGlass.t = max(h.t - g.t, 0.0);
                    behindCarved = crossingCarved;
                    h = g;
                    crossingCarved = false;
                }
            }
        }
        // What the camera ray meets first; a hit just behind relief's flat triangle lies on it (a decal), not past it.
        // Diced relief (virtual geometry) up to its own flat plane, the depth it gives: met past a surface the game drew
        // in front of that (beside a silhouette its relief cuts into, the carved edge of a wall before the jamb behind
        // it), the game's depth there would hide it
        if (layer == 0 && (!h.relief || VgOn()))
            reliefPassed = ReliefPassed(rayOrig, rayDir, !h.hit ? FAR_RAY : (h.relief ? VgFlatT(h, rayOrig, rayDir) : h.t) * 0.999 - 0.05);
        if (!h.hit)
        {
            if (!inFront)
            {
                if (isCenterPixel)
                {
                    pickOut.Store4(0, uint4(0xFFFFFFFFu, 0u, 0u, 0u));
                    pickOut.Store4(16, uint4(0u, 0u, 0u, 0u));
                }
                screen[S_LINEAR_DEPTH][pixel]          = float4(0, 0, 0, 0);
                screen[S_DEVICE_DEPTH][pixel]          = float4(1, 0, 0, 0);
                screen[S_MOTION_VECTORS][pixel]        = float4(0, 0, 0, 0);
                screen[S_NORMALS_OCT_ROUGH_MAT][pixel] = float4(0.5, 0.5, 1.0, 0.0);
                screen[S_WORLD_NORMALS_ROUGH][pixel]   = float4(0, 0, 1, 1.0);
                screen[S_DIFFUSE_ALBEDO][pixel]        = float4(0, 0, 0, 0);
                screen[S_SPECULAR_ALBEDO][pixel]       = float4(0, 0, 0, 0);
                screen[S_EMISSIVE][pixel]              = float4(0, 0, 0, 0);
                screen[S_HIT_POS][pixel]               = float4(0, 0, 0, 0);
                screen[S_FACE_NORM][pixel]             = float4(0, 0, 0, 0);
                screen[S_F0][pixel]                    = float4(0, 0, 0, reliefPassed ? 1.0 : 0.0);
                done = true;
                continue;
            }

            // Open sky behind the glass or water: the G-buffer is the front surface's, the overlay what the glass adds.
            // The game draws its sky zone after the composite; the glass is laid over that sky afterwards with the share
            // of it the glass lets through (emissive.a = 3 + that share: composite.hlsl TransferGlassOverSky).
            const bool gameSky = !refracted;
            if (!gameSky)
                glassOverlay += glassT * LinearToGame(SkyRay(rayDir));
            screen[S_DIFFUSE_ALBEDO][pixel]        = float4(0, 0, 0, 1.0);
            screen[S_SPECULAR_ALBEDO][pixel]       = float4(0, 0, 0, 0);
            screen[S_EMISSIVE][pixel]              = float4(glassOverlay, gameSky ? 3.0 + glassT : 1.0);
            screen[S_F0][pixel]                    = float4(0, 0, 0, reliefPassed ? 1.0 : 0.0);
            screen[S_BOUNCE_LIFT][pixel]           = float4(0, 0, 0, 0);
            done = true;
            continue;
        }

        // The surface the ray ends on; glass and water are shaded below and the ray goes on through them
        const InstanceRecord inst = instances[h.instance];
        // Own water met from above under own water: one sea of two meshes, one over the other (the lighthouse's beach
        // water a little over its open sea, OceanWave_LGH: WaterMeshes). Its surface is the first one; the ray goes on.
        if (ownWaterAbove && (inst.flags & INST_FLAG_OWN_WATER) != 0u && rayDir.z < 0.0 && layer < GLASS_LAYERS)
        {
            travelled += h.t;
            rayOrig += rayDir * (h.t + 0.05);
            if (layer + 1 >= GLASS_LAYERS)
                traceMask = 0x01;
            continue;
        }
        // A mirror (SCX_reflection_material): its reflection traced here, as glass's, sharp (through the denoiser it was a
        // blur: the bank's washroom, whose mirror the ray meets behind glass); then the ray meets the mirror again from
        // MIRROR_REMEET in front, behind its reflection, and shades it as the surface under it (ShadeSurface: no gloss of
        // its own). That distance tells the two meetings apart: a flag carried through the loop, or the hit kept for it
        // (behindGlass), spilled the pass to scratch on RDNA4
        const bool mirrorFace = (inst.flags & INST_FLAG_MIRROR) != 0u && abs(h.t - MIRROR_REMEET) > MIRROR_REMEET_TOLERANCE;
        if (((inst.flags & INST_FLAG_TRANSLUCENT) == 0u && !mirrorFace) || layer >= GLASS_LAYERS)
        {
            ShadeSurface(pixel, isCenterPixel, reliefPassed, h, crossingCarved, inst, rayOrig, rayDir, travelled, inFront, glassT, glassOverlay, refracted,
                waterAbove, waterPuddle, waterWet, waterColour, puddleGround, ownWaterAbove, waterLight);
            done = true;
            continue;
        }
        const Surface s = SurfaceAt(h, inst, rayDir, travelled);
        const float3 n = s.n, V = -rayDir, hitPos = s.hitPos, localPos = s.localPos, vertexNormal = s.vertexNormal;
        const float2 uv = s.uv;
        const float lod = s.lod, parallaxHeight = s.parallaxHeight;
        const float coneWidth = s.coneWidth, worldArea = s.worldArea, grazing = s.grazing;
        const bool isWater = (inst.flags & INST_FLAG_WATER) != 0u;

        // The first of them is the G-buffer where nothing lies behind them (open sky); a surface behind writes its own
        if (!inFront)
        {
            if (isCenterPixel)
            {
                pickOut.Store4(0, uint4(h.instance, asuint(0.02), asuint(0.0), asuint(inst.envReflectivity)));
                pickOut.Store4(16, uint4(0u, 0u, 0u, 0u));
            }
            const float3 frontView = mul(float4(hitPos, 1.0), worldToView).xyz;
            const float4 frontClip = mul(float4(frontView, 1.0), viewToClip);
            screen[S_LINEAR_DEPTH][pixel]          = float4(max(frontView.z, 1e-4), 0, 0, 0);
            screen[S_DEVICE_DEPTH][pixel]          = float4(saturate(frontClip.z / max(frontClip.w, 1e-6)), 0, 0, 0);
            screen[S_MOTION_VECTORS][pixel]        = MotionVector(inst, localPos, frontView);
            screen[S_NORMALS_OCT_ROUGH_MAT][pixel] = float4(NormalToOctahedronUv(n), 0.05, 2.0 / 3.0);
            screen[S_WORLD_NORMALS_ROUGH][pixel]   = float4(n, 0.05);
            screen[S_HIT_POS][pixel]               = float4(hitPos, 0.0);
            screen[S_FACE_NORM][pixel]             = float4(n, 1.0);
        }
        const float NoV = saturate(dot(n, V));
        // One mirror ray per surface, whichever of the branches below asks for it: its weight and normal
        const float3 inDir = rayDir;
        float3 mirrorWeight = 0.0;
        float3 mirrorN = n;
        float3 waterPos = hitPos;   // own water: where the ray met its surface (pt_water.hlsli WaterMarch)

        if (mirrorFace)
        {
            // As strong as its silvering (its environment reflectivity: the game's nested view of it is not drawn under
            // path tracing, pt_capture.cpp), whatever loose set lies on it (03_Bank_Tex.03_Base.Base_Glass01_BNK_D: a
            // pale panel as PBR glass); flat, about its face
            const float3 mirrorFaceN = dot(vertexNormal, V) < 0.0 ? -vertexNormal : vertexNormal;
            const float3 F = FresnelSchlick(lerp(0.04, 0.92, saturate(inst.envReflectivity)).xxx, saturate(dot(mirrorFaceN, V)));
            mirrorWeight = glassT * F;
            mirrorN = mirrorFaceN;
            glassT *= 1.0 - F.g;
        }
        else if (isWater)
        {
            // Water the game draws with its glass shaders (puddles, streams) is traced where the game shows it wet,
            // its environment pass's mask (GlassEnvMask), with a mirror ray and a refracted ray in place of that
            // pass's cubemap; under that its base pass, as the game draws it (GlassLayerColour, opacity
            // GlassLayerAlpha). Its ripples are its normal map, already in n (the environment pass's, scrolling).
            const bool glassShaders = (inst.flags & INST_FLAG_GLASS_SHADERS) != 0u;
            // Own water (pt_water.hlsli): its surface is the waves and ripples over its flat plane, met where the ray
            // crosses them, not the game's normal map; none of the game's layers. Only a level plane has them.
            const bool ownWater = (inst.flags & INST_FLAG_OWN_WATER) != 0u && abs(vertexNormal.z) > 0.9;
            const bool gameLayers = glassShaders && !ownWater;
            float3 surfN = n;
            if (ownWater)
            {
                const bool ripples = RipplesOn() && abs(hitPos.z - WaterGridPlane()) < WATER_PLANE_BAND;
                float3 surface;
                const float tWater = WaterMarch(rayOrig, rayDir, h.t, hitPos.z, ripples, surface);
                waterPos = rayOrig + rayDir * tWater;
                surfN = normalize(float3(-surface.yz, 1.0));
                if (dot(surfN, V) < 0.0)
                    surfN = -surfN;   // seen from under it
                // The nearest deep water the camera sees, for the ripples' grid (pt_water.hlsl PlaneCS): one atomic a wave
                const uint key = (min(uint((travelled + h.t) / 32.0), 4095u) << 20) |
                    uint(clamp(hitPos.z * 4.0 + 524288.0, 1.0, 1048575.0));
                const uint nearest = WaveActiveMin(key);
                if (WaveIsFirstLane())
                {
                    uint previous;
                    pickOut.InterlockedMin(WATER_KEY, nearest, previous);
                }
            }
            else if (inst.normalTexture == NO_TEXTURE)
            {
                // No normal map: subtle animated micro-ripples, so even flat water planes reflect and refract with life
                const float tAnim = float(frameIndex) * 0.035;
                const float rx = sin(hitPos.x * 0.11 + tAnim) * cos(hitPos.y * 0.09 - tAnim * 0.7)
                               + 0.5 * sin(hitPos.x * 0.27 - hitPos.y * 0.23 + tAnim * 1.3);
                const float ry = cos(hitPos.x * 0.10 - tAnim * 0.8) * sin(hitPos.y * 0.13 + tAnim * 0.6)
                               + 0.5 * cos(hitPos.x * 0.24 + hitPos.y * 0.29 - tAnim * 1.1);
                surfN = normalize(n + float3(rx, ry, 0.0) * 0.032);
            }
            float4 raw = 0.0, vc = 0.0;
            float wet = 1.0;
            if (gameLayers)
            {
                raw = SampleTexel(inst, uv, max(lod, 0.0));
                vc = VertexColour(inst, h.primitive, h.bary);
                // Without the environment pass seen yet, where the base pass lays the water
                wet = any(inst.specularColor > 0.0) ? GlassEnvMask(inst, uv, max(lod, 0.0), vc) : saturate(raw.a * vc.a);
            }
            if (gameLayers && any(inst.specularColor > 0.0))
            {
                // As the game adds its environment pass (retail-ps3.asm 0x1112d158): the cubemap along the view
                // reflected about its normal map's normal, times the pass's colour, its mask and, with b2, its Fresnel
                // term; here a mirror ray. Both of a puddle's passes are in the colour (pt_backend_scene.cpp)
                const float fresnel = saturate(pow(1.0 - saturate(dot(surfN, V)), 5.0) * inst.envFresnelScale + inst.envFresnelBias);
                const float3 strength = max(inst.specularColor, 0.0) * wet * fresnel;
                if (glassT * max(strength.r, max(strength.g, strength.b)) > 0.002)
                {
                    mirrorWeight = glassT * strength;
                    mirrorN = surfN;
                }
            }
            else
            {
                // Fresnel of water (IOR 1.333): where the game shows it wet, or scaled by the SCX material's environment brightness
                const float F = FresnelSchlick(0.02, saturate(dot(surfN, V))).x *
                    (ownWater ? 1.0 : glassShaders ? wet : lerp(0.6, 1.0, saturate(inst.envReflectivity)));
                if (glassT * F > 0.002)
                {
                    mirrorWeight = glassT * F;
                    mirrorN = surfN;
                }
                if (ownWater)
                    glassOverlay += glassT * LinearToGame(WaterGlints(waterPos, surfN, V, inst.receiverMask, waterLight));
                glassT *= 1.0 - F;
            }
            if (gameLayers)
            {
                const float alpha = GlassLayerAlpha(inst, raw, vc);
                if (glassT * alpha > 0.002)
                {
                    float3 traced = 0.0;
                    bool haveTraced = false;
                    const float3 lights = GlassLayerLights(inst, hitPos, vertexNormal, inst.receiverMask, traced, haveTraced);
                    glassOverlay += glassT * alpha * GlassLayerColour(inst, raw, vc, lights, 1.0);
                }
                glassT *= 1.0 - alpha;
            }
            // What is under it: darkened and tinted by its depth, its ground soaked. Its colour: a puddle's base texture
            // (WaterBrown_LGH: brown), SCX water's own colour; only the hue, the depth sets how dark
            // (WaterBrown_LGH: brown), SCX water's own colour; own water the level's (WaterColour), or its base texture's
            // mean colour (its smallest mip: none of the game's scrolling pattern)
            const float3 hue = ownWater ? (waterBody.r >= 0.0 ? waterBody.rgb : saturate(SampleTexel(inst, uv, 14.0).rgb))
                : glassShaders ? saturate(raw.rgb) : saturate(inst.tint.rgb);
            waterColour = hue / max(max(hue.r, max(hue.g, hue.b)), 1e-3);
            ownWaterAbove = ownWater;
            // A puddle is a film on its ground; deep water (INST_FLAG_DEEP_WATER: the game walks it as medium water)
            // has things standing in it, so the bent ray is traced to what it meets under it, as under SCX water
            const bool puddle = glassShaders && (inst.flags & INST_FLAG_DEEP_WATER) == 0u;
            waterAbove = wet > 0.01;
            waterWet = glassShaders ? wet : 1.0;
            waterPuddle = puddle;
            const float waterDepth = puddle ? wet * PUDDLE_DEPTH : 0.0;
            const float bend = ownWater ? 1.0 : 0.65 * wet;
            const float3 refr = refract(rayDir, surfN, 1.0 / 1.333);
            if (bend > 0.01 && dot(refr, refr) > 1e-4)
            {
                rayDir = normalize(lerp(rayDir, normalize(refr), bend));
                refracted = !puddle;   // a puddle: the ground under it is the one the game drew (ProjectToPixel)
            }
            // Where its ground would lie at its depth along the bent ray, for the ground the game drew. Own water: how
            // far the bent ray turned since last frame (unit directions: last frame's minus this one's), the surface
            // then (WaterSlopePrev) at this point of it; what it shows below moves with that (ShadeSurface's motion)
            puddleGround = hitPos + rayDir * (waterDepth / max(abs(dot(rayDir, vertexNormal)), 0.2));
            if (ownWater)
            {
                puddleGround = 0.0;
                float3 prevN = normalize(float3(-WaterSlopePrev(waterPos.xy,
                    RipplesOn() && abs(hitPos.z - WaterGridPlane()) < WATER_PLANE_BAND), 1.0));
                if (dot(prevN, V) < 0.0)
                    prevN = -prevN;
                const float3 prevRefr = refract(inDir, prevN, 1.0 / 1.333);
                if (refracted && dot(prevRefr, prevRefr) > 1e-4)
                    puddleGround = normalize(prevRefr) - rayDir;
            }
        }
        else
        {
            // Glass: the coat over what is behind, lit as the game lights it (from both sides, the vertex normal),
            // then the environment pass, here a mirror ray along the shading normal (frosted glass: its normal map)
            // The game's base pass (its glass vertex and pixel shaders): 4 * texture * sat((vertex colour + 4 lights) *
            // c29 + c28), alpha texture.a * vertex alpha * c29.w (the vertex colour only in the variant that reads it:
            // INST_FLAG_VERTEX_COLOUR). Its lights and c28 as that pass set them (INST_FLAG_GAME_AMBIENT:
            // GlassVertexLights); without them, the traced lights and the zone's ambient for c28.
            // The materials the game layers over this surface follow, each under the one drawn after it
            // (pt_backend_scene.cpp LinkGlassLayers); this one is the top.
            float3 lights = 0.0;
            bool haveLights = false;
            const float parallaxShade = inst.heightTexture != NO_TEXTURE && inst.heightScale > 1e-5 &&
                (inst.flags & INST_FLAG_LOOSE_HEIGHT) == 0u ? lerp(0.68, 1.0, parallaxHeight) : 1.0;
            const float fresnelBase = pow(1.0 - NoV, 5.0);
            float3 reflSum = 0.0;   // every layer reflects along this hit's normal: one mirror ray for them all
            uint layerRecord = h.instance;
            for (uint stack = 0; stack < GLASS_STACK && layerRecord != NO_LAYER; ++stack)
            {
                const InstanceRecord li = instances[layerRecord];
                float2 luv = uv;
                float llod = lod;
                float shade = parallaxShade;
                if (stack > 0)
                {
                    const Triangle lt = LoadTriangle(li, h.primitive, h.bary);
                    const float2 ld1 = lt.uv1 - lt.uv0;
                    const float2 ld2 = lt.uv2 - lt.uv0;
                    const float ldet = ld1.x * ld2.y - ld2.x * ld1.y;
                    luv = lt.uv;
                    llod = TextureLod(li.texture, coneWidth * sqrt(abs(ldet) / max(worldArea, 1e-12)) / grazing);
                    shade = 1.0;
                }
                const float4 raw = SampleTexel(li, luv, max(llod, 0.0));
                const float4 vc = VertexColour(li, h.primitive, h.bary);
                const float alpha = GlassLayerAlpha(li, raw, vc);
                if (glassT * alpha > 0.002)
                {
                    const float3 layerLights = GlassLayerLights(li, hitPos, vertexNormal, inst.receiverMask, lights, haveLights);
                    glassOverlay += glassT * alpha * GlassLayerColour(li, raw, vc, layerLights, shade);
                }
                // Its strength: the environment pass's colour, mask (a channel of the base texture, as the game reads
                // it: pt_capture.cpp GlassPass, its bias times the vertex alpha when it reads that channel) and Fresnel
                const float mask = GlassEnvMask(li, luv, max(llod, 0.0), vc);
                const float3 envColour = saturate(li.specularColor) * mask;
                const float fresnel = saturate(fresnelBase * li.envFresnelScale + li.envFresnelBias);
                reflSum += glassT * envColour * fresnel;
                glassT *= 1.0 - alpha;
                layerRecord = li.nextLayer;
            }
            if (max(reflSum.r, max(reflSum.g, reflSum.b)) > 0.002)
                mirrorWeight = reflSum;
            waterAbove = false;
            ownWaterAbove = false;
        }

        if (any(mirrorWeight > 0.0))
            glassOverlay += mirrorWeight * LinearToGame(MirrorRadiance(waterPos, mirrorN, reflect(inDir, mirrorN)));
        inFront = true;
        travelled += h.t;
        rayOrig = hitPos + rayDir * (mirrorFace ? -MIRROR_REMEET : 0.05);   // a mirror: met again, behind its reflection
        // Own water: on from its surface, past its flat plane (the bent ray would meet that plane again under a crest)
        if (ownWaterAbove && rayDir.z < -1e-3)
            rayOrig = waterPos + rayDir * max((waterPos.z - hitPos.z + 0.05) / -rayDir.z, 0.05);
        if (layer + 1 >= GLASS_LAYERS)
            traceMask = 0x01;
    }
}
