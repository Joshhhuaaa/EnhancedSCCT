// Pass 3a: Multi-bounce Indirect Diffuse Global Illumination.
// Outputs demodulated Indirect Diffuse radiance (.rgb) + first-bounce hit distance (.a).

#include "pt_bounce.hlsli"

float3 SampleCosineHemisphere(float3 N, inout uint rng)
{
    const float r1 = Random(rng);
    const float r2 = Random(rng);
    const float phi = 2.0 * PI * r1;
    const float r = sqrt(r2);
    float3 t, b;
    BuildBasis(N, t, b);
    return normalize(t * (r * cos(phi)) + b * (r * sin(phi)) + N * sqrt(max(0.0, 1.0 - r2)));
}

[RootSignature(PT_RS)]
[numthreads(8, 8, 1)]
void main(uint3 id : SV_DispatchThreadID)
{
    if (any(id.xy >= renderSize))
        return;

    const uint2 pixel = id.xy;
    if (screen[S_DIFFUSE_ALBEDO][pixel].a <= 0.5 || (lightGridSide & FLAG_PARITY) != 0u)
    {
        screen[S_NOISY_INDIRECT_DIFF][pixel] = float4(0, 0, 0, 0);
        return;
    }

    const float3 pos    = screen[S_HIT_POS][pixel].xyz;
    const float3 N      = normalize(screen[S_WORLD_NORMALS_ROUGH][pixel].xyz);
    float3 face         = normalize(screen[S_FACE_NORM][pixel].xyz);
    const float3 origin = BounceOrigin(pixel, pos, face);

    uint rng = Hash(pixel.x * 48611u + pixel.y * 97213u + frameIndex * 65537u + 37u);

    const uint maxBounces = max(bounces, 1u);
    const uint sampleCount = max(samples, 1u);

    float3 totalIndDiff = 0.0;
    float  diffHitDist = 0.0;

    for (uint s = 0; s < sampleCount; ++s)
    {
        float3 rayOrig = origin;
        float3 rayDir = SampleCosineHemisphere(N, rng);
        if (dot(rayDir, face) <= 0.0)
            rayDir = SampleCosineHemisphere(face, rng);

        float3 throughput = 1.0;
        float3 rad = 0.0;

        for (uint b = 0; b < maxBounces; ++b)
        {
            const Hit h = TraceBounce(rayOrig, rayDir, MASK_SECONDARY);
            if (!h.hit)
            {
                if (b == 0)
                    diffHitDist += 4000.0;
                // Open sky: the light of the game's sky zone (SkyRay), as much as the level takes of it (skyLight); a
                // level without one has no sky light
                if (skyValid != 0u)
                    rad += throughput * SkyRay(rayDir) * skyLight;
                break;
            }

            if (b == 0)
                diffHitDist += h.t;

            const BounceHit bh = ShadeBounce(h, rayDir);
            const float3 direct = DirectLightAtBounce(bh, rayDir, false, rng);
            // Only light from the lights travels: the game's ambient term already stands for all the indirect light a
            // surface gets (the direct pass adds it), so bouncing it again would count it twice. A lamp's glowing mesh
            // (an unlit surface) lights nothing: the lamp's game light does
            rad += throughput * ((bh.unlit ? 0.0 : bh.emissive) + direct);

            if (b + 1u >= maxBounces)
                break;

            // What it sends on is its texture's colour as the game uses it (gamma units), the reflectance the game's
            // lights see too; the PBR variant's is its linear diffuse albedo, and so is every surface's in the emissive
            // lighting (physical: common.hlsli EMIT_LIGHTING)
            throughput *= bh.pbr || EmitLighting() ? bh.albedo : LinearToGame(bh.albedo);
            // Aggressive Russian roulette after first bounce so dark stealth interiors don't trace wasted 3rd/4th bounces
            const float maxT = max(throughput.r, max(throughput.g, throughput.b));
            const float survive = (b == 0u) ? clamp(maxT * 0.95, 0.05, 0.85) : clamp(maxT * 0.70, 0.02, 0.65);
            if (Random(rng) > survive)
                break;
            throughput /= survive;

            rayOrig = RayOffset(bh.position, bh.faceNormal);
            rayDir = SampleCosineHemisphere(bh.normal, rng);
            if (dot(rayDir, bh.faceNormal) <= 0.0)
                rayDir = SampleCosineHemisphere(bh.faceNormal, rng);
        }

        totalIndDiff += rad;
    }

    const float invS = 1.0 / float(sampleCount);
    screen[S_NOISY_INDIRECT_DIFF][pixel] = float4(totalIndDiff * invS, diffHitDist * invS);
}
