struct VSOutput
{
    float4 Position : SV_Position;
    float2 UV;
};

[shader("vertex")]
VSOutput vertMain(uint vertexID : SV_VertexID)
{
    VSOutput out;

    float2 pos[3] =
    {
        float2(-1.0, -1.0),
        float2( 3.0, -1.0),
        float2(-1.0,  3.0)
    };

    out.Position = float4(pos[vertexID], 0.0, 1.0);

    out.UV = pos[vertexID] * 0.5 + 0.5;

    return out;
}
