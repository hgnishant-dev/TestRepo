import Common.C_Default;
import Common.C_DeferredResources;

// ACES — Tonemapping utilities

// -----------------------------------------------------------------------
// Accurate fit (Stephen Hill / Krzysztof Narkowicz's matrix fit)
// Approximates the full ACES RRT + ODT (sRGB, D60->D65) pipeline.
// Input/output expected in linear sRGB (Rec.709) space.
// -----------------------------------------------------------------------

static const float3x3 ACESInputMat = float3x3(
    0.59719, 0.35458, 0.04823,
    0.07600, 0.90834, 0.01566,
    0.02840, 0.13383, 0.83777
);

static const float3x3 ACESOutputMat = float3x3(
     1.60475, -0.53108, -0.07367,
    -0.10208,  1.10813, -0.00605,
    -0.00327, -0.07276,  1.07602
);

float3 RRTAndODTFit(float3 v)
{
    float3 a = v * (v + 0.0245786f) - 0.000090537f;
    float3 b = v * (0.983729f * v + 0.4329510f) + 0.238081f;
    return a / b;
}

float3 ACESFitted(float3 color)
{
    // Note: slang matrices are row-major by default like HLSL;
    // mul(M, v) treats v as a column vector here.
    color = mul(ACESInputMat, color);
    color = RRTAndODTFit(color);
    color = mul(ACESOutputMat, color);
    color = saturate(color);
    return color;
}

// -----------------------------------------------------------------------
// Cheap approximation (Narkowicz 2015) — no matrices, good for a fast
// path or mobile-class hardware. Slightly desaturates highlights more
// than the fitted version above.
// -----------------------------------------------------------------------

float3 ACESFilmApprox(float3 x)
{
    const float a = 2.51f;
    const float b = 0.03f;
    const float c = 2.43f;
    const float d = 0.59f;
    const float e = 0.14f;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

uint PCGHash(uint input)
{
    uint state = input * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float RandomFloat01(uint seed)
{
    return float(PCGHash(seed)) / 4294967295.0f;
}

float FilmGrain(float3 color, uint2 pixelCoord, float time, float response, float intensity)
{
    // Scale time up and truncate to uint so small time deltas still change the seed.
    // At 1000x, a time step of 0.001s (1ms) already shifts the seed by 1.
    uint timeSeed = uint(time * 1000.0f);

    uint seed = pixelCoord.x * 1973u + pixelCoord.y * 9277u + timeSeed * 26699u;
    float noise = RandomFloat01(PCGHash(seed)) - 0.5f;

    float luma = dot(color, float3(0.2126f, 0.7152f, 0.0722f));
    float responseCurve = lerp(1.0f, 1.0f - saturate(luma), response);

    return noise * intensity * responseCurve;
}

//////// Anti-Aliasing
float Luma(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }
// Increase Texel size for COD 
float3 SimpleFXAA(Sampler2D tex, float2 uv, float2 texelSize)
{
    float3 center = tex.Sample(uv).rgb;

    float3 n = tex.Sample(uv + float2(0, -texelSize.y)).rgb;
    float3 s = tex.Sample(uv + float2(0,  texelSize.y)).rgb;
    float3 e = tex.Sample(uv + float2( texelSize.x, 0)).rgb;
    float3 w = tex.Sample(uv + float2(-texelSize.x, 0)).rgb;

    float lumaC = Luma(center);
    float lumaMin = min(lumaC, min(min(Luma(n), Luma(s)), min(Luma(e), Luma(w))));
    float lumaMax = max(lumaC, max(max(Luma(n), Luma(s)), max(Luma(e), Luma(w))));
    float contrast = lumaMax - lumaMin;

    const float threshold = 0.05;  // start here, tune between 0.03-0.1
    const float rampWidth  = 0.10; // wider ramp = smoother transition into full blur

    if (contrast < threshold)
        return center;

    float3 blurred = (n + s + e + w + center) * 0.2;
    float blend = saturate((contrast - threshold) / rampWidth);
    return lerp(center, blurred, blend);
}

[shader("fragment")]
float4 fragMain(VSOutput input) : SV_Target
{
    float2 texelSize = float2(1.0 / 1920, 1.0 / 1080);

    float4 normal = gbuffer[1].Sample(input.UV);
    float4 baseColor = gbuffer[0].Sample(input.UV);

    
    float3 mapped = baseColor.rgb;
    mapped = ACESFitted(baseColor.rgb);
    //float3 mapped = ACESFilmApprox(baseColor.rgb);
    //mapped = pow(mapped, float3(1.0 / 2.2));


    uint2 pixelCoord = uint2(input.UV * float2(1920, 1080));
    //mapped += FilmGrain(mapped, pixelCoord, cbo.time, 0.0f, 0.05f);

    float4 finalColor = float4(mapped, 1.0);

    
    //finalColor.rgb = SimpleFXAA(gbuffer[0], input.UV, texelSize);

    return finalColor;
}
