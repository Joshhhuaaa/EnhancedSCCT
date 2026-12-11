// HDR10 output (pt_hdr_output.cpp), D3D9 shader model 3 (fxc): the frame as the game shows it, its highlights carried past
// paper white from the traced scene, in BT.2020 and PQ for the swap chain of the HDR window.
//
// The game's frame (its glow, vision filters, fades, HUD and menus) is mapped to paper white as Windows maps SDR. The
// game's final pass makes the frame as the scene times its exposure plus the bloom, and the back buffer clips that at
// 1: what lies past 1 is rebuilt here from the same inputs (the traced scene without the composite's shoulder) and,
// where the frame stands at its white, added back; and the top of the game's range spreads into the display's headroom.
// Both go by the highlight strength (0: the frame as in SDR). Only for a traced view. Pixels the HUD or a menu drew on
// (the frame differs from the picture taken as they started) keep the game's frame at their own brightness. The sum
// rolls off towards the peak. On the HDR page, a calibration box: the peak setting around a symbol at the signal's
// most, which the display shows apart only while the setting is below what it can show.

sampler2D shownFrame : register(s0);   // the back buffer at Present (sRGB, 8 bit)
sampler2D beforeUi   : register(s1);   // the back buffer as the page stack (HUD, menus) started on it
sampler2D scene      : register(s2);   // the scene colour target at the end of the main view (composite.hlsl LinearToScctHdr)
sampler2D bloomTex   : register(s3);   // the bloom the game's final pass added
sampler2D exposureTex : register(s4);  // 1x1, x: the exposure the game's final pass applied

float4 nits     : register(c0);   // x paper white, y peak, z where the roll-off starts, w 1: highlights from the scene
float4 options  : register(c1);   // x 1: beforeUi was taken this frame; y 1: gamma 2.2 for the game's frame, 0: sRGB;
                                  // z 1: debug view (red: drawn by the HUD or a menu, green: a highlight added);
                                  // w the highlight strength
float4 inputs   : register(c2);   // x nits of the HUD and menus; y 1: exposureTex is bound; z 1: bloomTex is bound;
                                  // w 1: the calibration box
float4 calRect  : register(c3);   // the calibration box, uv: left, top, right, bottom
float4 calNits  : register(c4);   // x its field (the peak setting), y its symbol, z the screen's width / height

struct VsOut
{
    float4 position : POSITION;
    float2 uv       : TEXCOORD0;
};

VsOut VSMain(float4 position : POSITION, float2 uv : TEXCOORD0)
{
    VsOut o;
    o.position = position;
    o.uv = uv;
    return o;
}

float3 SrgbToLinear(float3 c)
{
    c = saturate(c);
    const float3 low = c / 12.92;
    const float3 high = pow((c + 0.055) / 1.055, 2.4);
    return lerp(low, high, step(0.04045, c));
}

// The sRGB curve both ways, continued past 1 as it is
float3 LinearToSrgbOpen(float3 c)
{
    c = max(c, 0.0);
    return lerp(12.92 * c, 1.055 * pow(max(c, 1e-6), 1.0 / 2.4) - 0.055, step(0.0031308, c));
}

float3 SrgbToLinearOpen(float3 g)
{
    g = max(g, 0.0);
    return lerp(g / 12.92, pow((g + 0.055) / 1.055, 2.4), step(0.04045, g));
}

// composite.hlsl ScctHdrToLinearExact: the inverse of its LinearToScctHdr
float3 ScctHdrToLinear(float3 g)
{
    g = max(g, 0.0);
    const float3 s = lerp(g / 12.92, pow((g + 0.055) / 1.055, 2.4), step(0.04045, g));
    const float3 y = min(s - 1.0, 2.8);
    return lerp(s, 1.0 + y / max(1.6 - 0.55 * y, 1e-3), step(1.0, s));
}

float3 Pq(float3 nitsRgb)
{
    const float m1 = 0.1593017578125;
    const float m2 = 78.84375;
    const float c1 = 0.8359375;
    const float c2 = 18.8515625;
    const float c3 = 18.6875;
    const float3 y = pow(max(nitsRgb / 10000.0, 1e-10), m1);
    return pow((c1 + c2 * y) / (1.0 + c3 * y), m2);
}

// The calibration symbol in the box (uv in 0..1 of the box, square): a ring around a dot
float Symbol(float2 p)
{
    const float r = length(p - 0.5);
    return (r < 0.08 || (r > 0.18 && r < 0.26)) ? 1.0 : 0.0;
}

float4 PSMain(float2 uv : TEXCOORD0) : COLOR
{
    const float3 shown = tex2D(shownFrame, uv).rgb;
    const float3 shownLinear = options.y > 0.5 ? pow(saturate(shown), 2.2) : SrgbToLinear(shown);

    float drawnOver = 0.0;
    if (options.x > 0.5)
    {
        const float3 d = abs(shown - tex2D(beforeUi, uv).rgb);
        drawnOver = step(1.5 / 255.0, max(d.r, max(d.g, d.b)));
    }

    float3 added = 0.0;
    if (nits.w > 0.5)
    {
        // The game's final pass without the back buffer's clip: the scene times the exposure plus the bloom
        const float3 traced = ScctHdrToLinear(tex2D(scene, uv).rgb);
        const float exposure = inputs.y > 0.5 ? tex2D(exposureTex, float2(0.5, 0.5)).x : 1.0;
        const float3 bloom = inputs.z > 0.5 ? tex2D(bloomTex, uv).rgb : 0.0;
        const float3 game = SrgbToLinearOpen(LinearToSrgbOpen(traced) * exposure + bloom);
        // Only where the game's frame stands at its white: a fade or a darkened view keeps what the game made of it
        const float3 atWhite = saturate((shown - 0.94) / 0.05);
        added = max(game - 1.0, 0.0) * atWhite * (1.0 - drawnOver) * min(options.w, 1.0);
    }

    float3 linear709 = shownLinear + added;
    float gain = 1.0;
    if (nits.w > 0.5)
    {
        // The top of the game's range spreads into the display's headroom, by luminance (hues stay): below the knee as
        // it was, the game's white at k + (1 - k) (1 + strength (headroom - 1)) of paper white, past it on to the peak
        const float k = 0.35;
        const float headroom = max(nits.y / max(nits.x, 1.0), 1.0);
        const float y = dot(linear709, float3(0.2126, 0.7152, 0.0722));
        const float x = max(y - k, 0.0) / (1.0 - k);
        const float expanded = y <= k ? y : k + (1.0 - k) * x * (1.0 + options.w * x * (headroom - 1.0));
        gain = lerp(expanded / max(y, 1e-5), 1.0, drawnOver);
        linear709 *= gain;
    }
    // BT.709 to BT.2020, in nits
    float3 c = float3(dot(float3(0.6274040, 0.3292820, 0.0433136), linear709),
                      dot(float3(0.0690970, 0.9195400, 0.0113612), linear709),
                      dot(float3(0.0163916, 0.0880132, 0.8955950), linear709)) * lerp(nits.x, inputs.x, drawnOver);
    c = max(c, 0.0);

    // Roll off each channel above the knee towards the peak: the brightest highlights go to white, as the game's clip
    // makes them
    const float span = max(nits.y - nits.z, 1.0);
    const float3 rolled = nits.z + span * (1.0 - exp(-max(c - nits.z, 0.0) / span));
    c = lerp(c, rolled, step(nits.z, c));

    if (inputs.w > 0.5 && uv.x >= calRect.x && uv.x <= calRect.z && uv.y >= calRect.y && uv.y <= calRect.w)
    {
        // Square: the box's height in screen units
        const float2 box = (uv - calRect.xy) / (calRect.zw - calRect.xy);
        const float aspect = (calRect.z - calRect.x) * calNits.z / (calRect.w - calRect.y);
        const float2 p = float2((box.x - 0.5) * aspect + 0.5, box.y);
        c = lerp(calNits.x, calNits.y, Symbol(p));
    }

    float3 signal = Pq(c);
    if (options.z > 0.5)
        signal = float3(drawnOver * 0.5, saturate(max(added.r, max(added.g, added.b)) + gain - 1.0) * 0.5, dot(signal, 1.0 / 3.0) * 0.5);
    return float4(signal, 1.0);
}
