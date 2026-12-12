import Common.C_Default;

float2 DirToEquirectUV(float3 dir)
{
    float phi   = atan2(dir.z, dir.x);
    float theta = acos(dir.y);
    return float2(phi / (2.0 * 3.14159265) + 0.5, theta / 3.14159265);
}

[shader("fragment")]
PSOutput fragMain(VSOutput input, uniform PerCallData pcData)
{
    PSOutput out;

    float3 N = normalize(float3(0.5, 0.5, 0.5));
    float3 V = normalize(cbo.cameraPosWS - input.WorldPos);
    float3 R = reflect(-V, N);

    Material mat = materials[pcData.MAT_SLOT];
    //Material mat = materials[1];

    
    float3 baseColor = textures[mat.MaterialLayers[0].BaseColor].Sample(input.UV).xyz;
    float3 outlineColor = textures[mat.MaterialLayers[0].BaseColor].Sample(input.UV - 0.001).xyz;
    float2 uv = DirToEquirectUV(R);
    float3 reflection = textures[2].Sample(uv).rgb;
    float NdotV = saturate(dot(N, V));
    float fresnel = pow(1.0 - NdotV, 5.0);
    float reflectivity = lerp(0.04, 0.0, fresnel);
    float3 finalColor = lerp(baseColor, reflection, reflectivity);

    if (length(baseColor - outlineColor) > 0.2)
    {
        //finalColor = 0;
    }
    
    out.BASE_COLOR = float4(finalColor, 1.0);
    out.NORMAL = float4(input.UV.xy, 1.0, 1.0);
    out.RGAO = float4(0, 0, 1, 1);

    return out;
}
