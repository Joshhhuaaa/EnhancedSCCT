// ps_3_0 run in place of SCCT's lit world pixel shaders (retail-ps3.asm 0x1112a950, 0x1112d628, 0x1112df80) to give
// the path tracer the surface terms those shaders light with, from the same inputs:
//   COLOR0  rgb  shading normal in world space: the normal map (s1) at the parallax-offset UV, through the vertex's
//               tangent frame, at the texel's own length, which the game lights with (it does not normalize it); a  the game's alpha
//               (glow mask), which the alpha test reads
//   COLOR1  r    specular mask (s2.z * c2.x + c2.y, times the Fresnel factor when b14), g  specular exponent
//               (s1.a * c2.z + c2.w), a  coverage
//   COLOR2  rgb  the interpolated vertex normal in world space (the tangent frame's z), a  coverage
//   COLOR3  rgb  the normal the game's specular reflects the view about, in world space as COLOR0: the normal map's texel
//               blended towards the rain's (s8 at uv1.zw) by the vertex colour's alpha, the rain's share (lrp_pp r4, v9.w,
//               r3, r0); the vertex shader makes that share from how far the surface faces up into the rain and its
//               distance (retail-vs3.asm o9.w). Diffuse light keeps COLOR0. a  coverage
// The game's vertex shader runs unchanged, with its three projected spot lights (b4..b6) set far out along the world
// axes: their tangent-space light vectors v3, v5 and v7 are then the world axes as seen from the tangent frame, so
// dot(normal, v3) is the world normal's x and so on (the axes are rows of the inverse object transform, which also
// keeps normals right under scaling).

sampler2D normalMap    : register(s1);
sampler2D specularMask : register(s2);
sampler2D rainNormal   : register(s8);
sampler2D heightMap    : register(s10);
sampler2D glowMask     : register(s11);

float4 specular : register(c2);   // mask scale, mask bias, exponent scale, exponent bias
float4 glow     : register(c3);   // alpha = s11.z * x + y; Fresnel = sat((1 - N.V')^5 * z + w)
float4 parallax : register(c4);   // height scale, height bias, view scale (zzw)

bool specularOn : register(b12);
bool fresnelOn  : register(b14);
bool parallaxOn : register(b15);

struct Input
{
    float4 uv    : TEXCOORD0;   // xy colour, zw normal map
    float4 uv1   : TEXCOORD1;   // xy specular mask and glow, zw the rain
    float4 view  : TEXCOORD2;   // tangent-space vector to the camera
    float4 axisX : TEXCOORD3;
    float4 axisY : TEXCOORD5;
    float4 axisZ : TEXCOORD7;
    float4 colour : COLOR0;     // a  the rain's share of the specular normal
};

struct Output
{
    float4 normal   : COLOR0;
    float4 specular : COLOR1;
    float4 vertex   : COLOR2;
    float4 rain     : COLOR3;
};

float3 ToWorld(float3 local, Input input)
{
    const float3 world = float3(dot(local, input.axisX.xyz), dot(local, input.axisY.xyz), dot(local, input.axisZ.xyz));
    return normalize(world) * length(local);
}

Output main(Input input)
{
    float4 uv = input.uv;
    float2 maskUv = input.uv1.xy;
    if (parallaxOn)
    {
        const float3 view = normalize(input.view.xyz * parallax.zzw);
        const float height = tex2D(heightMap, input.uv.zw).y * parallax.x - parallax.y;
        uv += height * view.xyxy;
        maskUv += height * view.xy;
    }

    const float4 normal = tex2D(normalMap, uv.zw);
    const float3 local = normal.xyz * 2.0 - 1.0;
    const float3 rain = lerp(normal.xyz, tex2D(rainNormal, input.uv1.zw).xyz, input.colour.w) * 2.0 - 1.0;

    Output output;
    output.normal = float4(ToWorld(local, input), tex2D(glowMask, maskUv).z * glow.x + glow.y);
    output.specular = float4(0.0, 0.0, 0.0, 1.0);
    output.vertex = float4(normalize(float3(input.axisX.z, input.axisY.z, input.axisZ.z)), 1.0);
    output.rain = float4(ToWorld(rain, input), 1.0);    if (specularOn)
    {
        float mask = saturate(tex2D(specularMask, maskUv).z * specular.x + specular.y);
        if (fresnelOn)
        {
            const float3 view = normalize(input.view.xyz * parallax.zzw);
            mask *= saturate(pow(saturate(1.0 - dot(local, view)), 5.0) * glow.z + glow.w);
        }
        output.specular.rg = float2(mask, normal.w * specular.z + specular.w);
    }
    return output;
}
