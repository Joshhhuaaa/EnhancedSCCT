// ps_3_0 run in place of SCCT's lit world pixel shaders (retail-ps3.asm 0x1112a950, 0x1112df80) on a pass that lights
// the surface with omni lights b0..b3: the range term the game's vertex shader computes per vertex for each of them
// (o3.w..o6.w, retail-vs3.asm 0x11120c10: 1/x - 0.25/x^2 from the distance along the vertex normal), as the rasterizer
// interpolates it. The path tracer multiplies it by the light's cube alpha as the game's pixel shader does.

struct Input
{
    float4 omni0 : TEXCOORD3;
    float4 omni1 : TEXCOORD4;
    float4 omni2 : TEXCOORD5;
    float4 omni3 : TEXCOORD6;
};

float4 main(Input input) : COLOR0
{
    return float4(input.omni0.w, input.omni1.w, input.omni2.w, input.omni3.w);
}
