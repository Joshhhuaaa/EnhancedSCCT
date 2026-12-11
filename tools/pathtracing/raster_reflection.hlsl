// ps_3_0 run in place of SCCT's normal-mapped environment pass (retail-ps3.asm 0x1112d158) to give the path tracer the
// normal that pass reflects the view about: its normal map (s0, at o0.zw, parallax-offset when b0) through the vertex's
// tangent frame (v1..v3, the rows c28..c30 give it, set to the rows of the inverse object transform: pt_raster.cpp
// RedrawReflectionNormal). On wet ground that map is the game's rain ripples, rendered every frame.
//   COLOR0  rgb  that normal in world space times the pass's strength, a  the strength: its mask (s2.w * v6.x + v6.y
//               with b1, else s2.z * c1.x + c1.y) times the strongest channel of its colour (v8). Passes add up (blend
//               ONE/ONE), so the layer holds their normals weighted by how much each adds, as the game adds their
//               cubemaps; the tracer normalizes it.

sampler2D normalMap : register(s0);
sampler2D maskMap   : register(s2);
sampler2D heightMap : register(s4);

float4 maskConstants : register(c1);   // mask scale, bias (b1 off)
float4 parallax      : register(c3);   // height scale, bias

bool parallaxOn     : register(b0);
bool maskFromVertex : register(b1);

struct Input
{
    float4 uv     : TEXCOORD0;   // xy mask, zw normal map
    float3 axisX  : TEXCOORD1;
    float3 axisY  : TEXCOORD2;
    float3 axisZ  : TEXCOORD3;
    float3 view   : TEXCOORD5;   // tangent-space vector to the camera
    float3 mask   : TEXCOORD6;   // xy the mask's scale and bias (b1)
    float4 colour : COLOR0;
};

float4 main(Input input) : COLOR0
{
    float4 uv = input.uv;
    if (parallaxOn)
    {
        const float3 view = normalize(input.view);
        uv += (tex2D(heightMap, input.uv.zw).y * parallax.x - parallax.y) * view.xyxy;
    }
    const float3 local = tex2D(normalMap, uv.zw).xyz * 2.0 - 1.0;
    const float3 world = float3(dot(local, input.axisX), dot(local, input.axisY), dot(local, input.axisZ));
    const float4 maskTexel = tex2D(maskMap, uv.xy);
    float mask;
    [branch] if (maskFromVertex)
        mask = saturate(maskTexel.w * input.mask.x + input.mask.y);
    else
        mask = saturate(maskTexel.z * maskConstants.x + maskConstants.y);
    const float strength = mask * max(input.colour.r, max(input.colour.g, input.colour.b));
    const float lengthSq = dot(world, world);
    return lengthSq > 1e-8 ? float4(world * rsqrt(lengthSq) * strength, strength) : float4(0.0, 0.0, 0.0, 0.0);
}
