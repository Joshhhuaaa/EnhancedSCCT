// Companion helper shaders for 64-bit reconstructor:
// 1. ComposeCS: combines FSR Ray Regeneration's 4 denoised demodulated signals with diffuse/specular albedo + emissive
//    into linear HDR render-resolution radiance (exact AMD FidelityFX SDK 2.4 section 5.1.1 step), or outputs debug views.
// 2. FinalizeAlphaCS: writes hit mask (1 = traced surface, 0 = sky/miss) into OutputHdr.a at display resolution,
//    and optionally copies render-res color directly when upscaling is bypassed or debug view is active.

#define RS "RootConstants(num32BitConstants=8, b0), " \
    "DescriptorTable(SRV(t0, numDescriptors=10, flags=DESCRIPTORS_VOLATILE)), " \
    "DescriptorTable(UAV(u0, numDescriptors=2, flags=DESCRIPTORS_VOLATILE))"

cbuffer Params : register(b0)
{
    uint2 renderSize;
    uint2 displaySize;
    uint  debugView;      // 0 final, 1 albedo, 2 normals, 3 direct, 4 indirect, 5 split, 6 spec/rough
    float exposure;
    uint  copyRgb;        // 1 = copy nearest/bilinear RGB from t0 into u0 (when upscaler bypassed)
    uint  composeFlags;   // COMPOSE_* bits
};

#define COMPOSE_FOG          1u   // lay t8 (the volumetric fog in front of each pixel) over the final image
// The light is linear (the emissive lighting, pt_direct.hlsl): the direct and the bounce diffuse light per unit of albedo,
// the albedo laid on in linear, not as the game sums its lights in gamma
#define COMPOSE_LINEAR_LIGHT 2u

// ComposeCS bindings:
// t0 = directDiffuse, t1 = directSpecular, t2 = indirectDiffuse, t3 = indirectSpecular
// t4 = diffuseAlbedo (a = hit mask), t5 = specularAlbedo, t6 = emissive, t7 = worldNormalsRough
// t8 = fog (rgb its light, linear; a the share of the surface that shows through it: pt_fog.hlsl ScreenCS)
// t9 = the direct diffuse light as the tracer wrote it, before denoising: its a is own water's caustic factor
// u0 = composedColor (renderSize), u1 = the upscaler's reactive mask (renderSize, R8): own water in front
Texture2D<float4> t0 : register(t0);
Texture2D<float4> t1 : register(t1);
Texture2D<float4> t2 : register(t2);
Texture2D<float4> t3 : register(t3);
Texture2D<float4> t4 : register(t4);
Texture2D<float4> t5 : register(t5);
Texture2D<float4> t6 : register(t6);
Texture2D<float4> t7 : register(t7);
Texture2D<float4> t8 : register(t8);
Texture2D<float4> t9 : register(t9);
RWTexture2D<float4> u0 : register(u0);
RWTexture2D<float>  u1 : register(u1);

// How much the upscaler takes the current frame where own water is in front (FSR's reactive mask): its surface, the
// glints and specks on it and the floor seen through it move while what is behind stays (its motion vectors)
#define WATER_REACTIVE 0.6

// emissive.a of glass or water in front (pt_primary.hlsl): 1 + 0.49 * the share it lets through, 1.5 + ... own water
bool OwnWaterInFront(float a)
{
    return a >= 1.495 && a < 2.5;
}

float GlassShare(float a)
{
    return saturate((a - (OwnWaterInFront(a) ? 1.5 : 1.0)) / 0.49);
}

float Luminance(float3 c)
{
    return dot(c, float3(0.2126, 0.7152, 0.0722));
}

float3 SafeRadiance(float3 c)
{
    return (any(isnan(c)) || any(isinf(c))) ? 0.0 : max(c, 0.0);
}

// pt_shared.hlsli GameToLinear / LinearToGame: the game's gamma-space units and linear radiance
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

// The exact inverse of GameToLinear, overbright values included (composite.hlsl LinearToScctHdr)
float3 GameFromLinear(float3 c)
{
    c = max(c, 0.0);
    return LinearToGame(select(c <= 1.0, c, 1.0 + 1.6 * (c - 1.0) / (1.0 + 0.55 * (c - 1.0))));
}

// The bounce light as the game adds a light: the light arriving (indDiff, linear) in the game's units, times the
// texture's colour as the game uses it
float3 BounceGame(float3 indDiff, float3 diffAlb)
{
    return LinearToGame(diffAlb) * GameFromLinear(indDiff);
}

// The colour of a pixel the trace hit
float3 ComposeAt(int3 p)
{
    const float4 diffAlb = t4.Load(p);

    const float4 specAlb = t5.Load(p);
    // Own water's caustics on the direct light (pt_direct.hlsl CausticCS): a factor kept out of the denoiser's input, in
    // the alpha of the direct light the tracer wrote (t9). Not t0's: FSR Ray Regeneration's output does not keep it, and
    // the caustics were lost under the denoiser
    const float4 dirDiffRaw = t0.Load(p);
    const float causticA = t9.Load(p).a;
    const float caustics = causticA > 0.0 && causticA <= 32.0 ? causticA : 1.0;
    const float3 dirDiff = SafeRadiance(dirDiffRaw.rgb) * caustics;
    const float3 dirSpec = SafeRadiance(t1.Load(p).rgb);
    const float3 indDiff = SafeRadiance(t2.Load(p).rgb);
    const float3 indSpec = SafeRadiance(t3.Load(p).rgb);
    // emissive.a >= 1: glass or water in front (pt_primary.hlsl), rgb its overlay in game units, a - 1 the share of the
    // surface behind that shows through it. The game blends glass in gamma space, so it is laid over here.
    const float4 emissiveRaw = t6.Load(p);
    // a = REFLECT_MARK (pt_direct.hlsl ReflectedCaustic): own water's reflected light is in the emissive's rgb
    const bool glass = emissiveRaw.a >= 0.5;
    const float3 emissive = glass ? 0.0 : SafeRadiance(emissiveRaw.rgb);

    const bool linearLight = (composeFlags & COMPOSE_LINEAR_LIGHT) != 0u;
    float3 color = 0.0;
    // 8: the relief depth (pt_primary.hlsl), 9: own water's caustics (pt_direct.hlsl CausticCS), unlit in the albedo
    if (debugView == 1 || debugView == 8 || debugView == 9)
    {
        color = diffAlb.rgb;
    }
    else if (debugView == 2)
    {
        color = t7.Load(p).xyz * 0.5 + 0.5;
    }
    else if (debugView == 3)
    {
        const float3 diffuse = linearLight ? diffAlb.rgb * dirDiff : GameToLinear(LinearToGame(diffAlb.rgb) * dirDiff);
        color = (diffuse + dirSpec * specAlb.rgb) * exposure;
    }
    else if (debugView == 4)
    {
        const float3 diffuse = linearLight ? diffAlb.rgb * indDiff : GameToLinear(BounceGame(indDiff, diffAlb.rgb));
        color = (diffuse + indSpec * specAlb.rgb) * exposure;
    }
    else if (debugView == 6)
    {
        // Visualize specular albedo & roughness (R=roughness, G=specAlb luma, B=metallic)
        const float rough = t7.Load(p).w;
        color = float3(rough, dot(specAlb.rgb, float3(0.3, 0.6, 0.1)), specAlb.a);
    }
    else
    {
        // The direct light is the game's sum of light in its gamma units (pt_direct.hlsl), the texture's colour laid on
        // as the game does; the bounce light is added to that sum as one more of its lights. Linear light (the emissive
        // lighting): the albedo times both.
        const float3 diffuse  = linearLight ? diffAlb.rgb * (dirDiff + indDiff)
                                            : GameToLinear(LinearToGame(diffAlb.rgb) * dirDiff + BounceGame(indDiff, diffAlb.rgb));
        const float3 specular = (dirSpec + indSpec) * specAlb.rgb;
        color = (diffuse + specular + emissive) * exposure;
        if (glass)
            color = GameToLinear(LinearToGame(SafeRadiance(color)) * GlassShare(emissiveRaw.a) + SafeRadiance(emissiveRaw.rgb));
        // The volumetric fog in front, at this pixel's own depth, before the upscaler smooths its edges
        if ((composeFlags & COMPOSE_FOG) != 0u)
        {
            const float4 fog = t8.Load(p);
            color = SafeRadiance(color) * saturate(fog.a) + SafeRadiance(fog.rgb);
        }
    }

    return SafeRadiance(color);
}

[RootSignature(RS)]
[numthreads(8, 8, 1)]
void ComposeCS(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= renderSize))
        return;

    const int3 p = int3(id.xy, 0);
    if (t4.Load(p).a > 0.0)
    {
        const float3 color = ComposeAt(p);
        u0[id.xy] = float4(color, 1.0);
        // Own water in front, or the light it reflects (pt_direct.hlsl REFLECT_MARK) as far as it makes this pixel's colour
        const float4 emissiveRaw = t6.Load(p);
        const bool reflected = emissiveRaw.a > 0.2 && emissiveRaw.a < 0.3;
        const float share = reflected ? saturate(4.0 * Luminance(SafeRadiance(emissiveRaw.rgb)) * exposure / max(Luminance(color), 1e-4)) : 0.0;
        u1[id.xy] = OwnWaterInFront(emissiveRaw.a) ? WATER_REACTIVE : WATER_REACTIVE * share;
        return;
    }
    u1[id.xy] = 0.0;
    // Where the trace sees the sky, the colour of a surface beside it, if any: the upscaler blends a silhouette's pixels
    // with their neighbours, and black here would darken its edge (the composite shows the sky by the hit mask)
    static const int2 Around[8] = { int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1),
                                    int2(1, 1), int2(-1, 1), int2(1, -1), int2(-1, -1) };
    [unroll]
    for (int k = 0; k < 8; ++k)
    {
        const int2 q = int2(id.xy) + Around[k];
        if (all(q >= 0) && all(q < int2(renderSize)) && t4.Load(int3(q, 0)).a > 0.0)
        {
            u0[id.xy] = float4(ComposeAt(int3(q, 0)), 0.0);
            return;
        }
    }
    u0[id.xy] = float4(0, 0, 0, 0);
}

// FinalizeAlphaCS bindings:
// t0 = composedColor (renderSize), t4 = diffuseAlbedo (renderSize, a = hit mask)
// u0 = OutputHdr (displaySize)
[RootSignature(RS)]
[numthreads(8, 8, 1)]
void FinalizeAlphaCS(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= displaySize))
        return;

    const float2 uv = (float2(id.xy) + 0.5) / float2(displaySize);
    const int2 rp = clamp(int2(uv * float2(renderSize)), int2(0, 0), int2(renderSize) - 1);
    const float hitMask = t4.Load(int3(rp, 0)).a;

    float alphaOut = 0.0;
    if (hitMask > 0.5)
    {
        // 2: glass or water in front (emissive.a >= 1), so the composite keeps this colour over the game's own;
        // 3 + the share it lets through: in front of the sky, laid again over the game's sky once that is drawn
        const float glassA = t6.Load(int3(rp, 0)).a;
        alphaOut = glassA >= 2.5 ? glassA : (glassA >= 0.5 ? 2.0 : 1.0);
    }

    if (copyRgb != 0)
    {
        const float3 rgb = SafeRadiance(t0.Load(int3(rp, 0)).rgb);
        u0[id.xy] = float4(rgb, alphaOut);
    }
    else
    {
        const float3 rgb = SafeRadiance(u0[id.xy].rgb);
        u0[id.xy] = float4(rgb, alphaOut);
    }
}
