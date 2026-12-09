#ifndef VFX_PROCEDURAL_UV_WARP_INCLUDED
#define VFX_PROCEDURAL_UV_WARP_INCLUDED

// Material-uniform selection in Uber; no new algorithm keywords.
#ifndef TWO_PI
#define TWO_PI 6.28318530717958647693
#endif
#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"

float VfxProceduralValueNoise(float2 uv)
{
    float2 cell = floor(uv);
    float2 f = frac(uv);
    f = f * f * (3.0 - 2.0 * f);
    float a, b, c, d;
    Hash_LegacySine_2_1_float(cell, a);
    Hash_LegacySine_2_1_float(cell + float2(1, 0), b);
    Hash_LegacySine_2_1_float(cell + float2(0, 1), c);
    Hash_LegacySine_2_1_float(cell + float2(1, 1), d);
    return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
}

float2 VfxProceduralGradientDirection(float2 cell)
{
    float hash;
    Hash_Tchou_2_1_float(cell, hash);
    return normalize(float2(hash - floor(hash + 0.5), abs(hash) - 0.5));
}

float VfxProceduralGradientNoise(float2 uv)
{
    float2 cell = floor(uv);
    float2 f = frac(uv);
    float a = dot(VfxProceduralGradientDirection(cell), f);
    float b = dot(VfxProceduralGradientDirection(cell + float2(0, 1)), f - float2(0, 1));
    float c = dot(VfxProceduralGradientDirection(cell + float2(1, 0)), f - float2(1, 0));
    float d = dot(VfxProceduralGradientDirection(cell + float2(1, 1)), f - float2(1, 1));
    f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return lerp(lerp(a, b, f.y), lerp(c, d, f.y), f.x) + 0.5;
}

float2 VfxProceduralWarp(float2 uv, float scale)
{
    float value = VfxProceduralValueNoise(uv * scale) * 0.125
                + VfxProceduralValueNoise(uv * (scale * 0.5)) * 0.25
                + VfxProceduralValueNoise(uv * (scale * 0.25)) * 0.5;
    return float2(value, VfxProceduralGradientNoise(uv * scale)) - 0.5;
}

// Preserve the source half2 UV entry and pre-scale scrolling order.
float2 VfxProceduralWarpUV(half2 uv, float2 scroll, float time)
{
    return uv * float2(1, 1) + (time * scroll + float2(0, 0));
}

#endif
