#include "Constants.hlsl"

struct VIn
{
    float3 position : POSITION0;
    float3 normal : NORMAL0;
    float2 uv : TEXCOORD0;
};

struct VOut
{
    float4 position : SV_POSITION;
    float3 normal : NORMAL0;
    float2 uv : TEXCOORD0;
    float4 worldPos : POSITION1;
};

VOut VS(VIn vIn)
{
    VOut output;

    // transform input position from model to world space
    output.worldPos = mul(float4(vIn.position, 1.0f), c_modelToWorld);
    
    // transform position from world to projection space
    output.position = mul(output.worldPos, c_viewProj);
    
    output.uv = vIn.uv; // pass UV coordinates into pixel shader
    
    // transform input normal from model to world space, 0.0f for direction vector
    output.normal = mul(float4(vIn.normal, 0.0f), c_modelToWorld).xyz;

    return output;
}

float4 PS(VOut pIn) : SV_TARGET
{
    // get texture
    float4 textureColor = DiffuseTexture.Sample(DefaultSampler, pIn.uv);
    // return accumulated light color
    return textureColor;
}
