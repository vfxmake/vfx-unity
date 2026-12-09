#ifndef VFX_LINEAR_DISSOLVE_INCLUDED
#define VFX_LINEAR_DISSOLVE_INCLUDED

TEXTURE2D(_DissolveMap);
SAMPLER(sampler_DissolveMap);

float2 VfxDissolveRotateUV(float2 uv, float degrees)
{
    // Preserve the source row-vector rotation and arithmetic; do not rotate other input UVs.
    float angle = degrees * (3.1415926f / 180.0f);
    float s = sin(angle);
    float c = cos(angle);
    float2x2 rotation = float2x2(c, -s, s, c);
    rotation *= 0.5;
    rotation += 0.5;
    rotation = rotation * 2 - 1;
    return mul(uv - float2(0.5, 0.5), rotation) + float2(0.5, 0.5);
}

float VfxSampleLinearDissolve(float2 uv, float2 detailDistortion, float time)
{
    // Independent map only: Z degrees about center; XY pre-ST pan; W pure Detail influence.
    UNITY_BRANCH if (_DissolveUVParams.z != 0.0)
        uv = VfxDissolveRotateUV(uv, _DissolveUVParams.z);
    uv += time * _DissolveUVParams.xy;
    // No Custom UV input. Never consume the offset containing main UV1.xy.
    uv += detailDistortion * _DissolveUVParams.w;
    uv = uv * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
    return SAMPLE_TEXTURE2D(_DissolveMap, sampler_DissolveMap, uv).r;
}

float VfxLinearDissolve(float noise, float vertexAlpha)
{
    // Do not clamp inputs or add epsilon. Width is a positive slope, not a reciprocal.
    float threshold = 2 * (1 - vertexAlpha) - 1;
    return saturate((noise - threshold) * _LinearDissolveWidth);
}

#ifdef VFX_PASS_GROUP_COLOR
float3 VfxLinearDissolveEdge(float dissolve)
{
    // HDR RGB only; not a narrow-band mask, not premultiplied by dissolve or surface Alpha.
    return VfxHDRColor(_DissolveEdgeColor) * (1 - dissolve);
}
#endif

#endif
