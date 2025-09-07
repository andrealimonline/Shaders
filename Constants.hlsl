// Use row major matrices
#pragma pack_matrix(row_major)

// b0, 1, 2, etc. are constant buffers defined here
cbuffer PerCameraConstants : register(b0)
{
    float4x4 c_viewProj;
    
    float3 c_cameraPosition;
    float padding_camera;
};

cbuffer PerObjectConstants : register(b1)
{
    float4x4 c_modelToWorld;
};

SamplerState DefaultSampler : register(s0);

Texture2D DiffuseTexture : register(t0);

TextureCube<float4> CubeTexture : register(t1);

cbuffer MaterialConstants : register(b2)
{
    float3 c_diffuseColor;
    float c_specularPower;
    
    float3 c_specularColor;
    float padding_material;
};

// Constant buffer for lighting data
// (support for 1 ambient light, up to 8 point lights)
#define MAX_POINT_LIGHTS 8
struct PointLightData
{
    float3 position;
    float innerRadius;
    
    float3 lightColor;
    float outerRadius;
    
    bool isEnabled;
    float3 padding_pointLights;
};
cbuffer LightingConstants : register(b3)
{
    float3 c_ambient;
    float padding_lightingConstants;
    PointLightData c_pointLight[MAX_POINT_LIGHTS];
};

