struct VSInput
{
    float3 POSITION;
    float3 NORMAL;
    float2 UV;
	uint ELEMENT_IDX;
};

struct VSOutput
{
    float4 POS : SV_Position;
    float2 UV;
	float3 WorldPos;
};

struct PSOutput
{
	float4 BASE_COLOR : SV_Target0;
	float4 NORMAL : SV_Target1;
	float4 RGAO : SV_Target2;
};

struct CBO
{
    float4x4 mProj;
    float4x4 mView;
    float4x4 mModel;
	float3 cameraPosWS;
	float time;
};

struct PerCallData
{
	uint OBJ_IDX;
	uint MAT_SLOT;
};

struct MaterialLayer
{
	int BaseColor;
	int Metallic;
	int Specular;
	int Roughness;
	int Normal;
	int AmbientOcclusion;
};

struct Material
{
	MaterialLayer MaterialLayers[4];
	int LayerCount = 1;
};

struct ObjectData
{
	float4x4 mModel;
	uint materialIdx;
};

ConstantBuffer<CBO> cbo;

[[vk::binding(1, 1)]]
Sampler2D textures[] : register(s1, space1);

[[vk::binding(2, 2)]]
StructuredBuffer<Material> materials: register(t2, space2);

[[vk::binding(3, 3)]]
StructuredBuffer<ObjectData> objData : register(t3, space3);

[[vk::binding(4, 4)]]
Sampler2D gbuffer[] : register(s4, space4);
