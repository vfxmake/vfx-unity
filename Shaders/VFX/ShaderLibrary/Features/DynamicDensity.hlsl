#ifndef VFX_DYNAMIC_DENSITY_INCLUDED
#define VFX_DYNAMIC_DENSITY_INCLUDED

// Reuse the existing pure noise helpers without changing the accepted Decal path.
// Included only by the _PILOTO_DYNAMIC_DENSITY fragment variant.
#include "DecalProcedural.hlsl"

float VfxDynamicDensity(float2 uv, float time, float speed, float4 parameters)
{
    VfxDecal_AnimatedNoiseInputs field;
    field.uv0 = float4(uv, 0, 0);
    field.TimeParameters = float3(time, sin(time), cos(time));
    float4 density;
    // Parameters: scale, mix, exponent, material speed. Output is continuous 1-pow.
    VfxDecal_AnimatedNoise(float4(1,1,1,1), float4(0,0,0,0),
        parameters.z, speed, parameters.x, parameters.y, field, density);
    return density.x;
}

float VfxDensityRadialMask(float2 uv, float4 parameters)
{
    // Center XY, positive radius Z, positive falloff exponent W.
    return pow(saturate(1.0 - length(uv - parameters.xy) / parameters.z), parameters.w);
}

#endif
