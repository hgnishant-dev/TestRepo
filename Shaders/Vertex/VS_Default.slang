import Common.C_Default;









[shader("vertex")]
VSOutput vertMain(VSInput input, uniform PerCallData pcData) {
    VSOutput output;

    //float4 worldPos = mul(float4(input.POSITION, 1), objData[pcData.OBJ_IDX].mModel);
    //float4 pos = float4(input.POSITION, 1);
    //pos = mul(pos, objData[pcData.OBJ_IDX].mModel);
    //pos = mul(pos, cbo.mModel);
    //pos = mul(pos, cbo.mView);
    //pos = mul(pos, cbo.mProj);

    float4 world = mul(float4(input.POSITION,1), objData[pcData.OBJ_IDX].mModel);
    float4 view = mul(world, cbo.mView);
    output.POS = mul(view, cbo.mProj);
    output.WorldPos = world.xyz;
    output.UV = input.UV;
    
    return output;
}
