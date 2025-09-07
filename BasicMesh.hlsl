#include "Constants.hlsl"

struct VIn
{
    float3 position : POSITION0;
    float3 normal : NORMAL0;
    float4 color : COLOR0;
    float2 uv : TEXCOORD0;
};

struct VOut
{
    float4 position : SV_POSITION;
    float3 normal : NORMAL0;
    float4 color : COLOR0;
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
    
    output.color = vIn.color;
    output.uv = vIn.uv; // pass UV coordinates into pixel shader
    
    // transform input normal from model to world space, 0.0f for direction vector
    output.normal = mul(float4(vIn.normal, 0.0f), c_modelToWorld);

    return output;
}

float4 PS(VOut pIn) : SV_TARGET
{
    // Re-normalize normal
    pIn.normal = normalize(pIn.normal);
    float3 diffuseLight = float3(0.0f, 0.0f, 0.0f);
    float3 specularLight = float3(0.0f, 0.0f, 0.0f);
    float3 worldPosXYZ = pIn.worldPos.xyz;
    
    // For each light, if enabled, calculate the diffuse and specular lighting contribution
    for (int i = 0; i < MAX_POINT_LIGHTS; i++)
    {
        if (c_pointLight[i].isEnabled)
        {
            // Distance from light source to pixel
            float distFromLight = length(c_pointLight[i].position - worldPosXYZ);
            float lightDistCoefficient = 0.0f;
            if (distFromLight >= c_pointLight[i].outerRadius)
            {
                lightDistCoefficient = 0.0f;
            }
            else if (distFromLight <= c_pointLight[i].innerRadius)
            {
                lightDistCoefficient = 1.0f;
            }
            else
            {
                lightDistCoefficient = smoothstep(c_pointLight[i].outerRadius, c_pointLight[i].innerRadius, distFromLight);
            }
            
            // --- DIFFUSE LIGHT ---
            // Diffuse light = color of light * (diffuse color of material * (dot(surface normal, direction TO light)))
            float3 directionToLight = normalize(c_pointLight[i].position - worldPosXYZ);
            // clamp dot products to ensure lights cannot be negative
            float diffuseContribution = max(dot(pIn.normal, directionToLight), 0.0f);
            // Add up the results
            diffuseLight += c_pointLight[i].lightColor * (c_diffuseColor * diffuseContribution * lightDistCoefficient);
            
            // --- SPECULAR LIGHT ---
            // Specular light = color * (dot(reflected light direction, direction to viewer (camera))^(specular power)
            float3 reflectedLight = reflect(-directionToLight, pIn.normal);
            float3 viewDirection = normalize(c_cameraPosition - worldPosXYZ);
            float3 specularContribution = pow(max(dot(reflectedLight, viewDirection), 0.0f), c_specularPower);
            specularLight += c_pointLight[i].lightColor * (c_specularColor * specularContribution * lightDistCoefficient);
        }
    }
    // get texture
    float4 textureColor = DiffuseTexture.Sample(DefaultSampler, pIn.uv) * pIn.color;
    // calculate ambient light color * diffuse color of material
    float ambientLight = c_ambient * c_diffuseColor;
    // return accumulated light color
    return float4(diffuseLight + specularLight + ambientLight, 1.0f) * textureColor;
}
