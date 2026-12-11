// Shared by the path tracer's compute passes. Layouts must match pt_backend_internal.hpp and pt_backend_render.cpp.

#define NO_TEXTURE 0xFFFFFFFFu
#define VERTEX_STRIDE 32
#define PI 3.14159265359

struct InstanceRecord
{
    uint   vertexBase;
    uint   indexBase;
    uint   texture;
    uint   decodeSrgb;
    float4 tint;
    float3 emissive;
    float  alphaRef;
    float4 uvRowU;
    float4 uvRowV;
    float  specularStrength;
    float  specularExponent;
    uint   receiverMask;
    uint   normalTexture;
    uint   specularTexture;
    float3 specularColor;
    float  specularMaskScale;
    float  specularExponentScale;
    uint   emissiveTexture;
    float  emissiveMaskScale;
    float  envReflectivity;
    float  wetness;
    uint   specularChannel;
    uint   materialType;
    uint   heightTexture;
    float  heightScale;
    uint   flags;         // bit 0: signed normal map, bit 1: 2-channel normal map (reconstruct Z)
    float  envFresnelBias;   // glass: the game's environment pass Fresnel, sat((1 - N.V)^5 * scale + bias)
    float4 normalUvRowU;
    float4 normalUvRowV;
    float  roughnessOverride;
    float  metallicOverride;
    float  normalStrength;
    float  envFresnelScale;
    float4 prevObjRow0;
    float4 prevObjRow1;
    float4 prevObjRow2;
    uint   nextLayer;     // glass: the layer the game drew under this one on the same surface (pt_primary.hlsl), or NO_LAYER
    float3 glassAmbient;  // glass: its base pass's ambient (VS c28), with INST_FLAG_GAME_AMBIENT
    // glass: the four lights its base pass adds (pt_bounce.hlsli GlassVertexLights), with INST_FLAG_GAME_AMBIENT
    float4 glassLightPosition[4];   // world space, the falloff's bias in w
    float4 glassLightColour[4];
    float4 glassLightFalloff;       // VS c4
    float4 glassLightShape;         // the distance scale per world unit, the normal scale, the back side, the floor
    uint   windowMap;     // a building wall: the windows in its mask (pt_window_map.cpp, pt_primary.hlsl InteriorRoom)
    // Real relief (relief.hlsli), with INST_FLAG_RELIEF: its relief map (pt_relief_map.cpp), the byte offset of its mesh's
    // boxes in the vertex arena (displace.hlsl), the screen pixels a cell of its lattice spans
    uint   reliefTexture;
    uint   reliefBlock;
    float  reliefPixels;
    // A loose PBR set (pt_loose_assets.cpp), with INST_FLAG_LOOSE: the slot of its roughness map in the low 16 bits, of its
    // metalness map in the high 16; NO_SLOT16 where it has none (pt_shared.hlsli LooseSpecular)
    uint   pbrTextures;
    // A light of the emissive lighting, with INST_FLAG_GLOW: glowTexture's texel (decoded as a colour) times glowColour
    // (linear) is the light it gives, over the light of its unlit surface (pt_emitters.hlsl)
    float3 glowColour;
    uint   glowTexture;
    // ...its first triangle in the emitters' triangles (pt_emitters.hlsli EMIT_TRIANGLES), NO_EMITTER without any
    uint   glowTriangle;
};

#define NO_LAYER 0xFFFFFFFFu

#define INST_FLAG_SIGNED_NORMAL      1u
#define INST_FLAG_TWO_CHANNEL_NORMAL 2u
#define INST_FLAG_TRANSLUCENT        4u
#define INST_FLAG_WATER              8u
#define INST_FLAG_DECAL              16u   // alpha-blended decal: stochastic coverage, no shadows
#define INST_FLAG_MIRROR             32u   // SCX_reflection_material
#define INST_FLAG_SKY                64u   // the sky zone (pt_capture.cpp CaptureSkyDraw)
#define INST_FLAG_VERTEX_COLOUR      128u  // glass with its vertex colour: normal packed, colour beside it (gather.hlsl)
#define INST_FLAG_GAME_AMBIENT       256u  // glass lit as the game's base pass lights it: glassAmbient, then its lights...
#define INST_FLAG_GAME_UNLIT         512u  // ...unless the game gave it none
#define INST_FLAG_GLASS_SHADERS      1024u // drawn with the game's glass shaders (water too: puddles, streams)
#define INST_FLAG_UNLIT              4096u // drawn with the game's unlit shader: it gives texture * emissive (gamma units) as light
#define INST_FLAG_SKY_DOME           16384u // of the sky zone, its dome: the physical sky replaces it (pt_capture.cpp SkyDome)
#define INST_FLAG_SKY_GLOW           32768u // of the dome, a moon's glow the game painted (pt_capture.cpp SkyGlow)
#define INST_FLAG_SKY_FOG            65536u // of the sky zone, fogged as the game fogs it (pt_shared.hlsli SkyFog)
#define INST_FLAG_RELIEF             131072u // traced as real relief (relief.hlsli): no parallax on it
// heightTexture is a loose set's height map on a surface with no normal map at all (pt_backend_scene.cpp WriteInstance):
// full-range heights, so only a bump at their own slope (heightScale deep over the uv tile), no parallax, no darkening.
// A set with its own normal map never puts its height here: that normal carries the detail, the height only the relief.
#define INST_FLAG_LOOSE_HEIGHT       262144u
#define INST_FLAG_NORMAL_UV_POSITION 524288u // its normal map's UV maps the object-space position, not the texcoord (a puddle's ripples)
#define INST_FLAG_FACADE             2048u // a building's outside wall: rooms behind its window panes (pt_primary.hlsl InteriorRoom)
// Its material comes from loose files (pt_loose_assets.cpp): a set's albedo, normal and height in place of the game's
// (the raster layers still give the game's lighting, specular mask and reflection at the pixel), and roughness and
// metalness from pbrTextures where the set has them
#define INST_FLAG_LOOSE              8192u
// A loose replacement mesh (with INST_FLAG_LOOSE): the raster layers drew the original mesh, which is not this surface
#define INST_FLAG_LOOSE_MESH         1048576u
// The PBR variant of its SCX material (with INST_FLAG_LOOSE, LooseShading = pbr): metal/roughness GGX with the tracer's
// own lights, no raster layer (pt_shared.hlsli PbrBrdf). Without it a loose set keeps the game's lighting (LooseShading = game).
#define INST_FLAG_PBR                2097152u
// ...its ambient the game's ambient layer at the pixel instead of the zone's (LooseAmbient = game)
#define INST_FLAG_PBR_GAME_AMBIENT   4194304u
// ...lit by the lights the game lit this object with, in the colours it gave them for it, where the game drew it
// (LooseLightLists = 1; elsewhere the light grid's)
#define INST_FLAG_PBR_LIGHT_LISTS    8388608u
// ...its diffuse light as the game's lights deliver it: the game's N.L' and its sum in gamma (LooseLightResponse = game);
// without it a Lambert N.L in linear light (physical). Specular is GGX either way.
#define INST_FLAG_PBR_GAME_RESPONSE  16777216u
// A two-sided static surface (cloth, leaves, sheets, a single-plane wall): light behind it comes through, thin cloth's
// diffuse transmission (pt_direct.hlsl TRANSMISSION). Its face normal goes out at length 0.5 (pt_primary.hlsl).
#define INST_FLAG_TWO_SIDED          33554432u
// Water drawn with the game's glass shaders that the game walks as SURFACE_MediumWater (the cargo ship's flooded hold):
// as deep as things stand in it, not a film on its ground like a puddle (pt_primary.hlsl)
#define INST_FLAG_DEEP_WATER         67108864u
// Water traced as the tracer's own (Graphics.PathTracingWater, pt_water.hlsli): deep water, its surface from the waves and
// ripples, not the game's normal map and layers
#define INST_FLAG_OWN_WATER          134217728u
// A light of the emissive lighting (Graphics.PathTracingEmissiveLighting, with the traced light level): a glow material's
// surface, a light beam, a particle that adds light, Sam's goggles' lights (pt_capture.cpp, pt_emitters.hlsl)
#define INST_FLAG_GLOW               268435456u
// ...that fades where it is seen edge-on (SCX_glow_material.bSideFade)
#define INST_FLAG_GLOW_SIDE_FADE     536870912u
// ...whose glowTexture holds sRGB colour, decoded as it is read (as SampleTexel decodes with decodeSrgb)
#define INST_FLAG_GLOW_SRGB          1073741824u
// ...whose light is times its vertex colour (a particle's, which fades it)
#define INST_FLAG_GLOW_PARTICLE      2147483648u
#define NO_SLOT16                    0xFFFFu
struct LightRecord
{
    float3 position;
    float  radius;
    float3 direction;
    float  cosInner;
    float3 color;
    float  cosOuter;
    uint   kind;          // 0 point, 1 spot, 2 directional
    uint   castShadows;
    uint   receiverMask;
    uint   enableSpecular;
    float3 specularColor;
    float  specularRadius;
    float  sourceRadius;
    uint   cookieTexture; // NO_TEXTURE: the spot cone shapes the light
    uint   reserved;
    float  pad;
    float4 cookieU;       // world position -> projective cookie coordinates (u/w, v/w)
    float4 cookieV;
    float4 cookieW;
};

// Screen UAV slots (0..12 shared with 64-bit reconstructor, 13..15 local pass intermediates)
#define S_LINEAR_DEPTH          0
#define S_DEVICE_DEPTH          1
#define S_MOTION_VECTORS        2
#define S_NORMALS_OCT_ROUGH_MAT 3
#define S_WORLD_NORMALS_ROUGH   4
#define S_DIFFUSE_ALBEDO        5
#define S_SPECULAR_ALBEDO       6
#define S_EMISSIVE              7
#define S_NOISY_DIRECT_DIFFUSE  8
#define S_NOISY_DIRECT_SPECULAR 9
#define S_NOISY_INDIRECT_DIFF   10
#define S_NOISY_INDIRECT_SPEC   11
#define S_OUTPUT_HDR            12
#define S_FOG_SCREEN            13
#define S_HIT_POS               14
#define S_FACE_NORM             15
#define S_F0                    16   // rgb the surface's F0; a 1 where the primary ray went past a relief's flat surface
                                     // (pt_primary.hlsl ReliefPassed), for the composite
#define S_COUNT                 17
// The fog's screen is written after the bounce passes: until then it carries, per pixel on real relief (relief.hlsli),
// its flat surface's normal (xyz, towards the camera) and how far along it the hit lies below a point just above that
// surface (w > 0), where the bounce rays start (pt_bounce.hlsli BounceOrigin); 0 elsewhere. Read only where the primary
// pass found a surface (S_DIFFUSE_ALBEDO alpha).
#define S_BOUNCE_LIFT           S_FOG_SCREEN

#define DEBUG_FINAL    0
#define DEBUG_ALBEDO   1
#define DEBUG_NORMALS  2
#define DEBUG_DIRECT   3
#define DEBUG_INDIRECT 4
#define DEBUG_SPLIT    5
#define DEBUG_MATERIAL 6
#define DEBUG_CAUSTICS 9   // own water's caustics, how far each pixel gets (pt_direct.hlsl CausticCS)

cbuffer FrameConstants : register(b0)
{
    row_major float4x4 viewToWorld;
    row_major float4x4 worldToView;
    row_major float4x4 viewToClip;
    row_major float4x4 prevWorldToView;
    row_major float4x4 prevViewToClip;
    float4 proj;              // P00, P11, P20, P21
    float3 cameraPos;
    uint   frameIndex;
    uint2  renderSize;
    uint2  displaySize;
    float2 jitter;            // subpixel jitter in render pixels
    uint   lightCount;
    uint   bounces;
    uint   samples;
    uint   debugView;
    uint   historyValid;
    float  pixelSpread;
    float3 ambient;
    float  exposure;
    float3 skyZenith;
    uint   interiorZone;
    float3 skyHorizon;
    float  fogDensity;
    float3 fogColor;
    float  fogStart;
    float3 lightGridOrigin;
    float  fogEnd;
    float3 lightGridScale;
    uint   lightGridSide;
    float3 skyOrigin;         // the camera the game draws its sky zone with (pt_shared.hlsli SkyRay)
    uint   skyValid;          // 0: no sky zone
    float4 skyDirX;           // a world direction of the main view to the sky camera's: dot with each
    float4 skyDirY;
    float4 skyDirZ;
    uint4  roomTextures;      // rooms behind windows (pt_primary.hlsl InteriorRoom): wall, floor, ceiling, their sRGB bits
    float4 fogPlane;          // the game's fog (pt_fog.hlsl): a world point's fog coordinate P . xyz + w...
    float  fogScale;          // ...its factor sat(sat(u) * scale + bias)
    float  fogBias;
    uint   fogMode;           // bit 0: fog, bit 1: pt_fog.hlsl's history is from the last frame
    uint   fogPad;
    uint   skyMode;           // 1: the physical sky (pt_sky.hlsli) in place of the game's sky dome; | 2: the zone has a
                              //    moon glow painted on its own card (pt_capture.cpp SkyGlow)
    float  skyTime;           // seconds: the clouds' drift
    float  skyLight;          // how much of the sky's light a diffuse bounce gathers (the level's SkyLight, 0..1)
    float  skyPad;
    float4 skyFogShape;       // the sky zone's fog (pt_shared.hlsli SkyFog): distance's weight, u at the sky camera, scale, bias
    float4 skyFogColour;      // its colour (gamma), w = 1 with fog
    // The volumetric fog (pt_fog.hlsl), the level's values (pt_volume_fog.cpp)
    float4 volumeShape;       // extinction per unit, height falloff per unit above the base (0: even), base height, anisotropy
    float4 volumeLight;       // the light reaching the fog from everywhere (linear radiance), the scale of the lights' light
    float4 volumeRange;       // the cells' nearest and farthest view depth, log(far / near), one light's light in the fog at most (0: any)
    uint4  volumeSize;        // cells across, down, in depth; bit 0 of w: the cells of the last frame are valid
    float4 volumeNoise;       // the density's variation (pt_fog.hlsl Density): amount, 1 / patch size, drift (units a second);
                              // w: the distance past which the lights' light in the fog falls off as 1 / d^2 (FogFalloff)
    // The tracer's own water (pt_water.hlsli, Graphics.PathTracingWater), the level's values (pt_water.cpp)
    float4 waterWave;         // the waves: their height (sum of amplitudes, units), longest wavelength (units), wind angle
                              // (radians), seconds
    float4 waterGrid;         // the ripples' grid (pt_water.hlsl): a cell's size (units), cells across, the waves' speed
                              // (units a second), damping (per second)
    int4   waterOrigin;       // the grid's first cell (world cell index), this frame's (xy) and last frame's (zw)
    float4 waterBody;         // rgb: the hue deep water keeps (what it absorbs least), w: the depth (units) at which
                              // WATER_DEEP of it gets through
    uint4  waterInfo;         // x: WATER_* bits, y: the ripples' surface (a texture slot), z: splashes this frame, w: the
                              // grid's steps this frame
    float4 waterSim;          // x: a step's seconds, y: how far a thing moving into the water pushes it up (units), z: the
                              // ripples' largest height (units), w: the caustics' strength
    float4 waterSplash[8];    // the game's splashes this frame: world position, strength (units)
    float4 waterAbsorb;       // rgb: what own water absorbs, per unit (Beer-Lambert); w: 1 given (WaterAbsorption), 0 from
                              // its colour and depth (waterBody)
    float4 waterVolume;       // x: what it scatters, per unit (WaterTurbidity); y: its particles, a cell's chance of one;
                              // z: their radius (units); w: their cells' side (units)
    float4 waterPrev;         // last frame's surface (the motion of what is seen through it): x the seconds since, y 1
                              // where the ripples' last surface is kept (pt_water.hlsl SurfaceCS); z the light it reflects
                              // onto what stands over it, times (pt_direct.hlsl ReflectedCaustic); w unused
    // The emissive lighting (pt_emitters.hlsli, Graphics.PathTracingEmissiveLighting with the traced light level)
    float4 emitGrid;          // the emitters' grid: xyz its first corner (world), w a cell's side (units)
    uint4  emitInfo;          // x the glowing meshes, y their triangles, z unused, w EMIT_* bits
    float4 emitLight;         // x the level's EmissiveScale, yzw unused
};

// emitInfo.w
#define EMIT_ON             1u      // the emitters light the scene (the scene has some)
// The emissive lighting is on (Lights::EmissiveLighting): the glowing surfaces are the only lights. None of the level's
// placed lights are traced (lightCount 0), the game's ambient is left out (ambient 0, FLAG_NO_AMBIENT: its zone ambient,
// lightmaps, vertex colours), and the light is physical: linear, Lambert diffuse and GGX specular, the albedo laid on in
// linear (reconstruct_compose.hlsl COMPOSE_LINEAR_LIGHT), not the game's gamma-space sums
#define EMIT_LIGHTING       2u

// PT_EMIT_LIGHTING: a pass's variant for the emissive lighting alone (pt_direct.hlsl's: the placed lights' code left out)
bool EmitLighting()
{
#ifdef PT_EMIT_LIGHTING
    return true;
#else
    return (emitInfo.w & EMIT_LIGHTING) != 0u;
#endif
}

RWTexture2D<float4> screen[S_COUNT] : register(u0, space1);

float Luminance(float3 c)
{
    return dot(c, float3(0.2126, 0.7152, 0.0722));
}

// Primary ray direction in view space (D3D: +z forward), unnormalized with z = 1
float3 ViewRay(float2 pixel)
{
    float2 ndc = (pixel + 0.5) / float2(renderSize) * 2.0 - 1.0;
    ndc.y = -ndc.y;
    return float3((ndc.x - proj.z) / proj.x, (ndc.y - proj.w) / proj.y, 1.0);
}

// PCG hash (uncorrelated white noise, recommended by AMD FSR Ray Regeneration spec 5.1.3)
uint Hash(uint v)
{
    const uint state = v * 747796405u + 2891336453u;
    const uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float Random(inout uint rng)
{
    rng = Hash(rng);
    return float(rng >> 8) * (1.0 / 16777216.0);
}

// Octahedral normal encoding to [0, 1]^2 (AMD FidelityFX SDK 2.4 denoising.md 5.3.1)
float2 NormalToOctahedronUv(float3 n)
{
    n.xy /= max(abs(n.x) + abs(n.y) + abs(n.z), 1e-8);
    if (n.z < 0.0)
    {
        const float2 s = select(n.xy >= 0.0, 1.0, -1.0);
        n.xy = (1.0 - abs(n.yx)) * s;
    }
    return n.xy * 0.5 + 0.5;
}

// [Ray Tracing Gems, Chapter 32] Specular albedo approximation for FSR-RR / DLSS-RR
float3 ApproximateBRDF(float3 F0, float alpha, float NoV)
{
    NoV = saturate(abs(NoV));
    const float4 x = float4(1.0, NoV, NoV * NoV, NoV * NoV * NoV);
    const float4 y = float4(1.0, alpha, alpha * alpha, alpha * alpha * alpha);

    const float2x2 M1 = float2x2(0.99044, -1.28514,
                                 1.29678, -0.755907);
    const float3x3 M2 = float3x3(1.0,      2.92338,  59.4188,
                                 20.3225, -27.0302, 222.592,
                                 121.563,  626.13,  316.627);
    const float2x2 M3 = float2x2(0.0365463, 3.32707,
                                 9.0632,   -9.04756);
    const float3x3 M4 = float3x3(1.0,      3.59685, -1.36772,
                                 9.04401, -16.3174,  9.22949,
                                 5.56589,  19.7886, -20.2123);

    float bias = dot(mul(M1, x.xy), y.xy) * rcp(max(dot(mul(M2, x.xyw), y.xyw), 1e-6));
    const float scale = dot(mul(M3, x.xy), y.xy) * rcp(max(dot(mul(M4, x.xzw), y.xyw), 1e-6));
    bias *= saturate(F0.g * 50.0);
    return max(F0 * max(0.0, scale) + max(0.0, bias), 0.0);
}

// Procedural physical sky dome for secondary GI bounces and sky reflections (SCCT world +Z is up)
float3 SkyRadiance(float3 dir)
{
    const float up = saturate(dir.z);
    const float down = saturate(-dir.z);
    float3 sky = lerp(skyHorizon, skyZenith, pow(up, 0.55));
    // Subtle dark ground bounce below horizon
    sky = lerp(sky, skyHorizon * 0.25, pow(down, 0.5));
    return max(sky, 0.0);
}

float3 RayOffset(float3 pos, float3 faceNormal)
{
    const float3 a = abs(pos);
    return pos + faceNormal * (0.06 + 2e-5 * max(a.x, max(a.y, a.z)));
}

void BuildBasis(float3 n, out float3 t, out float3 b)
{
    const float3 up = abs(n.z) < 0.999 ? float3(0, 0, 1) : float3(1, 0, 0);
    t = normalize(cross(up, n));
    b = cross(n, t);
}
