// Pass 3b: Multi-bounce GGX VNDF (Heitz 2018) Specular Reflections.
// Outputs demodulated Indirect Specular radiance (.rgb) + first-bounce reflection hit distance (.a).

#include "pt_bounce.hlsli"

#define SPEC_GLASS_HITS 2u   // glass a reflection ray composites before it passes the rest

float3 SampleGgxVndf(float3 Vworld, float3 N, float roughness, inout uint rng)
{
    float3 t, b;
    BuildBasis(N, t, b);
    const float3 Ve = normalize(float3(dot(Vworld, t), dot(Vworld, b), max(dot(Vworld, N), 1e-4)));
    const float alpha = max(roughness * roughness, 0.002);

    const float3 Vh = normalize(float3(alpha * Ve.x, alpha * Ve.y, Ve.z));
    const float lensq = Vh.x * Vh.x + Vh.y * Vh.y;
    const float3 T1 = lensq > 1e-7 ? float3(-Vh.y, Vh.x, 0.0) * rsqrt(lensq) : float3(1.0, 0.0, 0.0);
    const float3 T2 = cross(Vh, T1);

    const float r = sqrt(Random(rng));
    const float phi = 2.0 * PI * Random(rng);
    float t1 = r * cos(phi);
    float t2 = r * sin(phi);
    const float s = 0.5 * (1.0 + Vh.z);
    t2 = (1.0 - s) * sqrt(max(0.0, 1.0 - t1 * t1)) + s * t2;

    const float3 Nh = t1 * T1 + t2 * T2 + sqrt(max(0.0, 1.0 - t1 * t1 - t2 * t2)) * Vh;
    const float3 Ne = normalize(float3(alpha * Nh.x, alpha * Nh.y, max(0.0, Nh.z)));
    return normalize(t * Ne.x + b * Ne.y + N * Ne.z);
}

float G2OverG1Ggx(float NoV, float NoL, float alpha)
{
    const float a2 = alpha * alpha;
    const float lambdaV = (-1.0 + sqrt(1.0 + a2 * (1.0 - NoV * NoV) / max(NoV * NoV, 1e-5))) * 0.5;
    const float lambdaL = (-1.0 + sqrt(1.0 + a2 * (1.0 - NoL * NoL) / max(NoL * NoL, 1e-5))) * 0.5;
    return (1.0 + lambdaV) / max(1.0 + lambdaV + lambdaL, 1e-5);
}

[RootSignature(PT_RS)]
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= renderSize))
        return;

    const uint2 pixel = id.xy;
    const float3 zoneAmbient = (lightGridSide & FLAG_NO_AMBIENT) != 0u ? 0.0 : ambient;
    if (screen[S_DIFFUSE_ALBEDO][pixel].a <= 0.5 || (lightGridSide & FLAG_PARITY) != 0u)
    {
        screen[S_NOISY_INDIRECT_SPEC][pixel] = float4(0, 0, 0, 0);
        return;
    }

    const float3 specAlb = screen[S_SPECULAR_ALBEDO][pixel].rgb;
    if (Luminance(specAlb) <= 1e-4)
    {
        screen[S_NOISY_INDIRECT_SPEC][pixel] = float4(0, 0, 0, 0);
        return;
    }

    const float3 pos    = screen[S_HIT_POS][pixel].xyz;
    const float4 nRough = screen[S_WORLD_NORMALS_ROUGH][pixel];
    const float3 N      = normalize(nRough.xyz);
    const float  rough  = clamp(nRough.w, 0.015, 0.95);
    // Skip expensive indirect specular rays on rough matte dielectrics where glossy reflections are invisible
    if (rough > 0.52 && Luminance(specAlb) < 0.055)
    {
        screen[S_NOISY_INDIRECT_SPEC][pixel] = float4(zoneAmbient, 250.0);
        return;
    }
    float3 face         = normalize(screen[S_FACE_NORM][pixel].xyz);
    // Negated: a cloth sheen (pt_shared.hlsli SheenColour), weighted by its colour instead of Fresnel
    const float3 storedF0 = screen[S_F0][pixel].rgb;
    const bool   sheen  = storedF0.r + storedF0.g + storedF0.b < 0.0;
    const float3 F0     = abs(storedF0);
    const float3 V      = normalize(cameraPos - pos);
    const float3 origin = BounceOrigin(pixel, pos, face);
    const float  NoV    = saturate(dot(N, V));

    uint rng = Hash(pixel.x * 61333u + pixel.y * 19417u + frameIndex * 52433u + 73u);

    const uint maxBounces = max(bounces, 1u);
    const uint sampleCount = max(samples, 1u);
    const uint specBounces = (rough < 0.14 && maxBounces >= 2u) ? 2u : 1u;

    float3 totalIndSpec = 0.0;
    float  specHitDist = 0.0;

    for (uint s = 0; s < sampleCount; ++s)
    {
        const float3 H = SampleGgxVndf(V, N, rough, rng);
        const float3 R = reflect(-V, H);
        const float NoL = dot(N, R);
        if (NoL <= 1e-4 || dot(R, face) <= 0.0)
            continue;

        const float VoH = saturate(dot(V, H));
        const float alpha = max(rough * rough, 0.002);
        const float3 F = sheen ? SheenColour(F0, NoV) : FresnelSchlick(F0, VoH);
        const float G2G1 = G2OverG1Ggx(max(NoV, 1e-3), NoL, alpha);
        const float3 demodWeight = clamp((F * G2G1) / max(specAlb, 0.004), 0.0, 3.0);

        float3 rayOrig = origin;
        float3 rayDir = R;
        float3 throughput = demodWeight;
        float3 specRad = 0.0;

        uint glassHits = 0u;
        float travelled = 0.0;
        for (uint b = 0; b < specBounces;)
        {
            // Glass and water on the way: their coat over what is behind (pt_bounce.hlsli ShadeGlassCoat), then on
            // through them. The last allowed one is passed by tracing opaque surfaces only.
            const uint mask = glassHits < SPEC_GLASS_HITS ? MASK_REFLECTION : (MASK_REFLECTION & ~0x04u);
            const Hit h = TraceBounce(rayOrig, rayDir, mask);
            if (!h.hit)
            {
                if (b == 0)
                    specHitDist += travelled + 4000.0;
                specRad += throughput * FogSkyRay(SkyRay(rayDir), rayOrig, rayDir);
                break;
            }

            if ((instances[h.instance].flags & INST_FLAG_TRANSLUCENT) != 0u)
            {
                const GlassCoat coat = ShadeGlassCoat(h, rayDir);
                specRad += throughput * GameToLinear(coat.overlay);
                throughput *= coat.transmit;
                travelled += h.t;
                rayOrig = coat.position + rayDir * 0.05;
                ++glassHits;
                if (Luminance(throughput) < 1e-3)
                    break;
                continue;
            }

            if (b == 0)
                specHitDist += travelled + h.t;

            const BounceHit bh = ShadeBounce(h, rayDir);
            const float3 direct = DirectLightAtBounce(bh, rayDir, true, rng);
            // Never inject fake outdoor sky into occluded indoor reflection hits; only true zone ambient applies
            const float3 ambFill = bh.albedo * zoneAmbient;
            specRad += throughput * (bh.emissive + direct + ambFill);

            if (b + 1u >= specBounces || bh.roughness > 0.35)
                break;

            const float3 V2 = -rayDir;
            const float3 H2 = SampleGgxVndf(V2, bh.normal, bh.roughness, rng);
            const float3 R2 = reflect(-V2, H2);
            const float NoL2 = dot(bh.normal, R2);
            if (NoL2 <= 1e-4 || dot(R2, bh.faceNormal) <= 0.0)
                break;

            const float3 F2 = FresnelSchlick(bh.F0, saturate(dot(V2, H2)));
            const float G2 = G2OverG1Ggx(max(dot(bh.normal, V2), 1e-3), NoL2, max(bh.roughness * bh.roughness, 0.002));
            throughput *= F2 * G2;
            rayOrig = RayOffset(bh.position, bh.faceNormal);
            rayDir = R2;
            ++b;
        }

        const float sLuma = Luminance(specRad);
        if (sLuma > 16.0)
            specRad *= 16.0 / sLuma;
        totalIndSpec += specRad;
    }

    const float invS = 1.0 / float(sampleCount);
    screen[S_NOISY_INDIRECT_SPEC][pixel] = float4(totalIndSpec * invS, specHitDist * invS);
}
