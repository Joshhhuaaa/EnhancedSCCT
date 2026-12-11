// Composite: writes the FSR/DLSS-reconstructed path traced HDR image into SCCT's scene colour target, with the
// game's distance fog and its vision modes.

#define RS "RootConstants(num32BitConstants=20, b0), " \
    "DescriptorTable(UAV(u0, numDescriptors=1, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "DescriptorTable(UAV(u1, numDescriptors=1, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "DescriptorTable(UAV(u2, numDescriptors=1, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "DescriptorTable(SRV(t0, numDescriptors=1, flags=DESCRIPTORS_VOLATILE)), "     "DescriptorTable(SRV(t1, numDescriptors=4, flags=DESCRIPTORS_VOLATILE)), " \
    "DescriptorTable(UAV(u3, numDescriptors=4, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE)), " \
    "DescriptorTable(UAV(u7, numDescriptors=1, flags=DESCRIPTORS_VOLATILE | DATA_VOLATILE))"

cbuffer Params : register(b0)
{
    int2   origin;          // 0..1: top-left of main view in target
    uint2  displaySize;     // 2..3: main view size (OutputHdr size)
    float4 depthProjection; // 4..7: projection Z coefficients
    uint2  renderSize;      // 8..9: LinearDepth / SpecularAlbedo size
    uint   visionResponse;  // 10: 0 normal, 1 thermal/EMF sensor, 2 night vision
    uint   transferMode;    // 11: bits 0..7 = 0 raw, 1 SCCT gamma-HDR, 2 ACES+sRGB;
                            //     bit 9 (0x200) = add the raster effects layer, bit 10 (0x400) = show unlit surfaces,
                            //     bit 13 (0x2000) = the relief depth pass, bit 14 (0x4000) its draw for the sky (PSMain)
    float3 fogPad0;         // 12..14
    uint   fogOn;           // 15: fog the image with the volumetric fog (fogVolume); | 2: the reconstructor fogged its
                            //     surfaces already, before upscaling (pt_fog.hlsl ScreenCS): only the sky is fogged here
    float2 fogRange;        // 16..17: its cells' nearest view depth, log(farthest / nearest)
    float2 fogPad;
};

RWTexture2D<float4> image         : register(u0); // Tex_OutputHdr (displaySize)
RWTexture2D<float>  viewDepth     : register(u1); // Tex_LinearDepth (renderSize)
RWTexture2D<float4> specAlbedoTex : register(u2); // Tex_SpecularAlbedo (renderSize): rgb=BRDF, a=metallic
Texture2D<float4>   sceneColor    : register(t0); // Native SCCT SM3 SceneColor copy (displaySize)
// What SCCT drew in its opaque pass (pt_raster.cpp), target size and encoding. albedo.a > 0 where a world shader drew
// the visible surface; unlit.rgb is the final colour of surfaces other shaders drew, unlit.a 0 where they did;
// effects.rgb is added, effects.a the share of the surface below that remains. t2 (the reflection layer) is unused here.
Texture2D<float4>   rasterAlbedo  : register(t1);
Texture2D<float4>   effects       : register(t3);
Texture2D<float4>   unlit         : register(t4);
// pt_fog.hlsl IntegrateCS: per cell of 8 x 8 render pixels and slice of depth, at the slice's far edge, the light the fog
// scatters towards the camera from there (rgb, linear) and the share of what lies behind that comes through (a)
RWTexture3D<float4> fogVolume     : register(u3);
// pt_sky.hlsl ViewCS (half renderSize): the physical sky in the game's gamma space, a = 1 where it stands (u4, u5 the fog's
// histories)
RWTexture2D<float4> skyView       : register(u6);
// S_F0 (renderSize): a = 1 where the trace went past a relief's flat surface, the one the game drew (pt_primary.hlsl
// ReliefPassed)
RWTexture2D<float4> reliefPassed  : register(u7);

// glassInFront: traced glass or water covers the pixel; the game drew what is behind it (often the sky) and the traced
// colour already holds it under the glass, so the game's colour must not replace it.
float4 WithRaster(float4 colour, float2 position, bool glassInFront = false)
{
    const int3 texel = int3(int2(position), 0);
    if ((transferMode & 0x400u) != 0u && !glassInFront && rasterAlbedo.Load(texel).a <= 1.0 / 255.0)
    {
        const float4 u = unlit.Load(texel);
        if (u.a < 0.5)
            colour.rgb = u.rgb;
    }
    if ((transferMode & 0x200u) != 0u)
    {
        const float4 fx = effects.Load(texel);
        colour.rgb = colour.rgb * saturate(fx.a) + max(fx.rgb, 0.0);
    }
    return colour;
}

float3 LinearToSrgb(float3 c)
{
    c = max(c, 0.0);
    return select(c <= 0.0031308, 12.92 * c, 1.055 * pow(c, 1.0 / 2.4) - 0.055);
}

// Soft highlight shoulder for SCCT's A16B16G16R16F HDR pipeline:
// SCCT's native SM3 renderer writes gamma-encoded colors into A16B16G16R16F (values > 1.0 trigger HDR bloom).
float3 LinearToScctHdr(float3 c)
{
    c = max(c, 0.0);
    const float3 shoulder = select(c <= 1.0, c, 1.0 + 1.6 * (c - 1.0) / (1.0 + 0.55 * (c - 1.0)));
    return select(shoulder <= 0.0031308, 12.92 * shoulder, 1.055 * pow(shoulder, 1.0 / 2.4) - 0.055);
}

// The exact inverse of LinearToScctHdr (pt_shared.hlsli GameToLinear)
float3 ScctHdrToLinearExact(float3 g)
{
    g = max(g, 0.0);
    const float3 s = select(g <= 0.04045, g / 12.92, pow((g + 0.055) / 1.055, 2.4));
    const float3 y = min(s - 1.0, 2.8);
    return select(s <= 1.0, s, 1.0 + y / max(1.6 - 0.55 * y, 1e-3));
}

// The fog's light around a render pixel: a depth-aware blur over 5x5 render pixels (9 taps), the noise of its few rays a
// pixel smoothed where the surfaces behind are alike
// The fog between the camera and view depth z (0: the sky, the whole volume) at a screen position: rgb the light it
// scatters towards the camera, a the share of what lies behind that comes through
float4 FogAt(float2 uv, float z)
{
    uint3 size;
    fogVolume.GetDimensions(size.x, size.y, size.z);
    // Slice coordinate w: the far edge of slice k is at w = k + 1, where the volume holds its value
    const float w = z > 0.0 ? log(max(z, fogRange.x) / fogRange.x) / fogRange.y * float(size.z) : float(size.z);
    // Cells of 8 x 8 render pixels (pt_backend_render.cpp FogTile)
    const float2 t = clamp(uv * float2(renderSize) / 8.0 - 0.5, 0.0, float2(size.xy - 1));
    const int2 a = int2(floor(t));
    const int2 b = min(a + 1, int2(size.xy) - 1);
    const float2 f = t - float2(a);
    const float s = clamp(w - 1.0, -1.0, float(size.z - 1));
    const int k0 = int(floor(s));
    const float fz = s - float(k0);
    float4 v[2];
    [unroll]
    for (int i = 0; i < 2; ++i)
    {
        const int k = k0 + i;
        if (k < 0)
        {
            v[i] = float4(0, 0, 0, 1);   // the camera: no fog in front yet
            continue;
        }
        const float4 top = lerp(fogVolume[int3(a.x, a.y, k)], fogVolume[int3(b.x, a.y, k)], f.x);
        const float4 bottom = lerp(fogVolume[int3(a.x, b.y, k)], fogVolume[int3(b.x, b.y, k)], f.x);
        v[i] = lerp(top, bottom, f.y);
    }
    const float4 fog = lerp(v[0], v[1], fz);
    return float4(max(fog.rgb, 0.0), saturate(fog.a));
}

// The physical sky at a display pixel (transferMode 0x1000): a tent over the half-size texels around it (four bilinear
// taps half a texel apart), which also smooths the dither of the clouds' march; a = 0 where none stands (the game's sky stays)
float4 PhysicalSky(float2 uv)
{
    const int2 size = int2((renderSize + 1u) / 2u);
    float4 sum = 0.0;
    [unroll]
    for (int t = 0; t < 4; ++t)
    {
        const float2 at = uv * float2(size) - 0.5 + float2(t & 1, t >> 1) - 0.5;
        const int2 i = int2(floor(at));
        const float2 f = frac(at);
        [unroll]
        for (int k = 0; k < 4; ++k)
        {
            const int2 o = int2(k & 1, k >> 1);
            const int2 sp = clamp(i + o, int2(0, 0), size - 1);
            const float4 s = skyView[sp];
            const float w = (o.x ? f.x : 1.0 - f.x) * (o.y ? f.y : 1.0 - f.y) * (s.a > 0.5 ? 1.0 : 0.0);
            sum += float4(s.rgb, 1.0) * w;
        }
    }
    return sum.a > 1e-4 ? float4(sum.rgb / sum.a, 1.0) : 0.0;
}

// The game's sky as the target holds it, or the physical sky in that encoding
float3 SkyColour(float2 position, float2 uv)
{
    const float3 game = sceneColor.Load(int3(int2(position), 0)).rgb;
    if ((transferMode & 0x1000u) == 0u)
        return game;
    const float4 physical = PhysicalSky(uv);
    if (physical.a <= 0.0)
        return game;
    const uint skyTransfer = transferMode & 0xFFu;
    const float3 linearSky = ScctHdrToLinearExact(physical.rgb);
    return skyTransfer == 1 ? physical.rgb : skyTransfer == 2 ? LinearToSrgb(saturate(linearSky)) : linearSky;
}

float3 AcesFilmic(float3 x)
{
    x = max(x, 0.0);
    return saturate((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14));
}

[RootSignature(RS)]
float4 VSMain(uint id : SV_VertexID) : SV_Position
{
    const float2 uv = float2((id << 1) & 2, id & 2);
    return float4(uv * float2(2, -2) + float2(-1, 1), 0, 1);
}

[RootSignature(RS)]
float4 PSMain(float4 position : SV_Position, out float depth : SV_Depth) : SV_Target
{
    const int2 p = clamp(int2(position.xy) - origin, int2(0, 0), int2(displaySize) - 1);
    const float2 uv = (float2(p) + 0.5) / float2(displaySize);
    const int2 rp = clamp(int2(uv * float2(renderSize)), int2(0, 0), int2(renderSize) - 1);

    const float linearZ = viewDepth[rp];

    // TransferReliefDepth (0x2000), the pass before the composite, its depth written and not tested: where the trace went
    // past a relief's flat surface (a silhouette the relief cuts into), the game's depth holds that surface. The traced
    // depth replaces it. Where the trace sees the sky, through glass or water or not (its own draw, 0x4000, which clears
    // the stencil too), the far plane and black in place of the game's colour of the surface, as where the game drew
    // nothing. What the game draws next (its sky zone, rain, the glass over the sky) then shows there as it does around
    // the silhouette.
    // The mark is a render pixel's, its ray jittered and up to a render pixel off this one: along the flat surface's
    // silhouette a pixel the game covered can read a ray that went past it and leave dashes of the game's surface. A
    // mark within two render pixels counts (one is not enough: jittered, the next one in can sample this pixel's centre).
    if ((transferMode & 0x2000u) != 0u)
    {
        const float shown = image[p].a;   // FinalizeAlphaCS: 0 the sky, 3 + its share where glass stands before it
        const bool sky = shown <= 0.01 || shown > 2.5;
        if (sky != ((transferMode & 0x4000u) != 0u))
            discard;
        bool passed = false;
        [unroll]
        for (int k = 0; k < 25; ++k)
        {
            const int2 sp = clamp(rp + int2(k % 5 - 2, k / 5 - 2), int2(0, 0), int2(renderSize) - 1);
            passed = passed || reliefPassed[sp].a >= 0.5;
        }
        if (!passed)
            discard;
        if (sky || !(linearZ > 0.0))   // a surface in the image the render pixel saw as sky: behind all the game drew
        {
            depth = 1.0;
            return float4(0, 0, 0, sky ? 1.0 : 0.0);
        }
        depth = saturate((linearZ * depthProjection.x + depthProjection.y) / (linearZ * depthProjection.z + depthProjection.w));
        return float4(0, 0, 0, 0);   // the composite lays the traced colour, its depth test now passing
    }

    // Use closest traced surface in the 3x3 render-res neighborhood so jittered upscaled silhouettes
    // never fail the display-res raster depth test and flicker black, while untraced render-target screens pass through.
    float minZ = linearZ > 0.0 ? linearZ : 1e30;
    [unroll]
    for (int dy = -1; dy <= 1; ++dy)
    {
        [unroll]
        for (int dx = -1; dx <= 1; ++dx)
        {
            const int2 sp = clamp(rp + int2(dx, dy), int2(0, 0), int2(renderSize) - 1);
            const float sz = viewDepth[sp];
            if (sz > 0.0)
                minZ = min(minZ, sz);
        }
    }
    const float z = minZ < 1e29 ? max(minZ * 0.985 - 2.0, 1e-4) : 1e6;
    depth = saturate((z * depthProjection.x + depthProjection.y) / (z * depthProjection.z + depthProjection.w));

    float4 traced = image[p];
    if (traced.a <= 0.01)
    {
        // The sky: in the pass after the game's sky zone, the physical sky in place of it (pt_sky.hlsl), seen through the
        // whole of the fog (pt_fog.hlsl)
        const bool physicalSky = (transferMode & 0x1800u) == 0x1800u;
        if ((transferMode & 0x800u) != 0u && (fogOn != 0u || physicalSky))
        {
            const float4 fog = fogOn != 0u ? FogAt(uv, 0.0) : float4(0, 0, 0, 1);
            if (any(fog.rgb > 1e-6) || fog.a < 0.9999 || physicalSky)
            {
                float3 skyGame = SkyColour(position.xy, uv);
                if (fogOn != 0u && !physicalSky)
                {
                    // Beside a silhouette the game's depth may hold the surface where the trace sees sky: the sky zone
                    // left the pixel as it was. The sky two pixels out instead, the brightest of it
                    bool edge = false;
                    [unroll]
                    for (int e = 0; e < 4; ++e)
                    {
                        const int2 o = int2(e == 0 ? 1 : e == 1 ? -1 : 0, e == 2 ? 1 : e == 3 ? -1 : 0);
                        edge = edge || image[clamp(p + o, int2(0, 0), int2(displaySize) - 1)].a > 0.01;
                    }
                    if (edge)
                    {
                        static const int2 Around[8] = { int2(-2, -2), int2(0, -2), int2(2, -2), int2(-2, 0),
                                                        int2(2, 0), int2(-2, 2), int2(0, 2), int2(2, 2) };
                        float best = -1.0;
                        [unroll]
                        for (int k = 0; k < 8; ++k)
                        {
                            const int2 o = Around[k];
                            const int2 q = clamp(p + o, int2(0, 0), int2(displaySize) - 1);
                            if (image[q].a > 0.01)
                                continue;
                            const float3 s = sceneColor.Load(int3(int2(position.xy) + o, 0)).rgb;
                            const float l = dot(s, float3(0.2126, 0.7152, 0.0722));
                            if (l > best)
                            {
                                best = l;
                                skyGame = s;
                            }
                        }
                    }
                }
                const float3 sky = ScctHdrToLinearExact(skyGame) * fog.a + fog.rgb;
                const uint skyTransfer = transferMode & 0xFFu;
                const float3 rgb = skyTransfer == 1 ? LinearToScctHdr(sky)
                                 : skyTransfer == 2 ? LinearToSrgb(saturate(sky)) : sky;
                // The sky zone's depths are its own camera's: the sky always passes
                depth = 0.0;
                return float4(rgb, 1.0);
            }
        }
        return float4(0, 0, 0, 0);
    }
    // FinalizeAlphaCS: 2 where traced glass is in front, 3 + the share it lets through where it stands before the sky
    const bool glassInFront = traced.a > 1.5;
    const bool overSky = traced.a > 2.5;
    const float skyShare = saturate(traced.a - 3.0);
    traced.a = min(traced.a, 1.0);
    // The pass after the game's sky zone: only glass before the sky, over that sky (sceneColor: the target as drawn)
    if ((transferMode & 0x800u) != 0u)
    {
        const uint glassTransfer = transferMode & 0xFFu;
        // With the fog: where the trace's silhouette reaches past the game's, the sky zone drew over the surface (its
        // depth test passes there, nowhere else): the surface again, as the pass before the sky zone composited it.
        // Glass or water in front of a surface, with or without the fog: the sky zone draws wherever none of the game's
        // own solid surfaces lies, which a ray the water bent still reaches (past the end of the lighthouse's ground, the
        // sand under its beach water: a band of the sky zone's sea over the traced water and sea). Again too.
        const bool redraw = !overSky && ((fogOn != 0u && glassTransfer == 1 && !glassInFront && traced.a >= 0.999) || glassInFront);
        if (!overSky && !redraw)
        {
            // A silhouette against the sky the trace covers in part: the sky zone drew over it; the surface again, over
            // the sky through the whole of the fog
            if (fogOn == 0u || glassTransfer != 1 || glassInFront || traced.a <= 0.01)
                discard;
            const float4 whole = FogAt(uv, 0.0);
            const float3 skyLinear = ScctHdrToLinearExact(SkyColour(position.xy, uv)) * whole.a + whole.rgb;
            float3 surface = traced.rgb;
            if ((fogOn & 2u) == 0u)
            {
                const float4 front = FogAt(uv, linearZ);
                surface = surface * front.a + front.rgb;
            }
            const float3 rgb = surface * traced.a + skyLinear * (1.0 - traced.a);
            return float4(LinearToScctHdr(rgb), 1.0);
        }
        // The volumetric fog: in front of the glass or water over everything seen there, and over the sky through it
        // the whole of the fog (linear: the fog between the surface and the sky stays as it was, the glass lets
        // skyShare of it through)
        if (!redraw && fogOn != 0u && glassTransfer == 1)
        {
            const float4 front = FogAt(uv, linearZ);
            const float4 whole = FogAt(uv, 0.0);
            const float3 skyLinear = ScctHdrToLinearExact(SkyColour(position.xy, uv)) * whole.a + whole.rgb;
            // Fogged already (fogOn & 2): traced is the surface * front.a + front.rgb, of which skyShare's fog goes to the sky
            const float3 rgb = (fogOn & 2u) != 0u
                ? traced.rgb + (skyLinear - front.rgb) * skyShare
                : traced.rgb * front.a + front.rgb * (1.0 - skyShare) + skyLinear * skyShare;
            return float4(LinearToScctHdr(rgb), 1.0);
        }
        if (!redraw)
        {
            const float3 overlay = glassTransfer == 1 ? LinearToScctHdr(traced.rgb)
                                 : glassTransfer == 2 ? LinearToSrgb(AcesFilmic(traced.rgb)) : traced.rgb;
            const float3 sky = SkyColour(position.xy, uv);
            return float4(overlay + sky * skyShare, 1.0);
        }
    }

    const uint baseTransfer = transferMode & 0xFFu;

    // The volumetric fog between the camera and the surface (pt_fog.hlsl), in place of the game's distance fog, unless the
    // reconstructor laid it on before upscaling
    if (fogOn != 0u && (fogOn & 2u) == 0u)
    {
        const float4 fog = FogAt(uv, linearZ);
        traced.rgb = traced.rgb * fog.a + fog.rgb;
    }

    if (visionResponse == 1)
    {
        // Thermal / EMF: preserve SCCT's native heat/electrical signature with subtle RT lighting modulation
        const float lum = dot(traced.rgb, float3(0.2126, 0.7152, 0.0722));
        const float gain = 1.0 - traced.a * 0.22 * (1.0 - saturate(lum));
        return float4(gain.xxx, 1.0);
    }

    if (visionResponse == 2)
    {
        // Night vision: SCCT amplifies scene luminance into green phosphor + bloom
        const float3 nv = LinearToSrgb(traced.rgb / (1.0 + dot(traced.rgb, float3(0.2126, 0.7152, 0.0722))));
        return WithRaster(float4(nv, traced.a), position.xy, glassInFront);
    }

    if (baseTransfer == 1)
        traced.rgb = LinearToScctHdr(traced.rgb);
    else if (baseTransfer == 2)
        traced.rgb = LinearToSrgb(AcesFilmic(traced.rgb));

    return WithRaster(traced, position.xy, glassInFront);
}
