#ifndef VFX_NOISE_SHAPE_INCLUDED
#define VFX_NOISE_SHAPE_INCLUDED

// Equal endpoints are a hard threshold; reversed ranges remain meaningful.
float VfxNoiseSmooth(float2 range, float value)
{
    float result = value < range.x ? 0.0 : 1.0;
    UNITY_BRANCH if (abs(range.y - range.x) >= 0.000001)
    {
        float t = saturate((value - range.x) / (range.y - range.x));
        result = t * t * (3.0 - 2.0 * t);
    }
    return result;
}

// Mode 0: unchanged RGBA. Mode 1: raw R, runtime smoothstep + sqrt.
// Mode 2: shared pre-shaped field R=h, G=sqrt(h), B=sqrt(raw R).
// UVs and compositing stay in the caller. There is no runtime arbitrary Pow.
float4 VfxNoiseShape(float4 sampleValue, float mode)
{
    float4 result = sampleValue;
    UNITY_BRANCH if (mode > 0.5)
    {
    float h = sampleValue.r, alpha = sampleValue.a;
    UNITY_BRANCH if (mode < 1.5)
    {
        float n = saturate(sampleValue.r);
        h = VfxNoiseSmooth(_NoiseShapeRange.xy, n);
        alpha = sqrt(saturate(_NoiseAlphaSource > 0.5 ? n : h));
    }
    else
    {
        h = sampleValue.r;
        alpha = _NoiseAlphaSource > 0.5 ? sampleValue.b : sampleValue.g;
    }
    float weight = h;
    UNITY_BRANCH if (_NoiseColorRange.z > 0.5)
        weight = VfxNoiseSmooth(_NoiseColorRange.xy, h);
    result = float4(lerp(VfxHDRColor(_NoiseColorA), VfxHDRColor(_NoiseColorB), weight), alpha);
    }
    return result;
}

#endif
