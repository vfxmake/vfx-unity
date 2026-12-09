#ifndef VFX_SECONDARY_TEXTURE_INCLUDED
#define VFX_SECONDARY_TEXTURE_INCLUDED

TEXTURE2D(_SecondaryMap);
SAMPLER(sampler_SecondaryMap);

float2 VfxSecondaryUV(float2 uv, float2 customUV, float2 detailDistortion, float time)
{
    // Z is a static angle in degrees, with the source VfxCase row-vector convention.
    UNITY_BRANCH if (_SecondaryUVParams.z != 0.0)
    {
        float s, c;
        sincos(radians(_SecondaryUVParams.z), s, c);
        uv = mul(uv - 0.5, float2x2(c, -s, s, c)) + 0.5;
    }
    // XY are U/V speeds BEFORE ST, not angular speed or texture offsets.
    uv += time * _SecondaryUVParams.xy;
    UNITY_BRANCH if (_UseSecondaryCustomUV > 0.5)
        uv += customUV; // TEXCOORD2.zw; never consumes main UV1.xy or displacement UV1.z.
    // W scales only the pure Detail distortion, excluding main Custom UV.
    uv += detailDistortion * _SecondaryUVParams.w;
    return uv * _SecondaryMap_ST.xy + _SecondaryMap_ST.zw;
}

float4 VfxSampleSecondary(float2 uv, float2 customUV, float2 detailDistortion, float time)
{
    return SAMPLE_TEXTURE2D(_SecondaryMap, sampler_SecondaryMap,
        VfxSecondaryUV(uv, customUV, detailDistortion, time));
}

#ifdef VFX_PASS_GROUP_COLOR
float3 VfxSecondaryColor(float3 sampleRGB)
{
    float3 color = abs(sampleRGB);
    UNITY_BRANCH if (_SecondaryPower != 1.0)
        color = pow(color, _SecondaryPower); // Require Power > 0. Alpha stays raw.
    return color * VfxHDRColor(_SecondaryColor);
}
#endif

#endif
