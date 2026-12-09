#ifndef VFX_DECAL_FIELDS_INCLUDED
#define VFX_DECAL_FIELDS_INCLUDED

// Explicit source-compatible coordinates and sampling; no baked or generated textures.
float2 VfxDecalPolar(float2 uv, float2 center, float2 scales)
{
    float2 delta = uv - center;
    return float2(length(delta) * 2.0 * scales.x, atan2(delta.x, delta.y) / 6.28 * scales.y);
}

float2 VfxDecalNoiseUV(float2 uv, float polar, float4 coordinates, float4 tilingSpeed, float time)
{
    if (polar > 0.5) uv = VfxDecalPolar(uv, coordinates.xy, coordinates.zw);
    return uv * tilingSpeed.xy + time * tilingSpeed.zw;
}

float VfxDecalSampleRed(TEXTURE2D_PARAM(tex, samplerTex), float2 uv, float gather)
{
    // The source Gather Red node consumes the upper-left result, not a filtered Sample.
    float value = 0.0;
    if (gather > 0.5) value = tex.Gather(samplerTex, uv).r;
    else value = SAMPLE_TEXTURE2D(tex, samplerTex, uv).r;
    return value;
}

float VfxDecalCombine(float n1, float n2, float2 bias, float mode, float2 remap)
{
    n1 += bias.x; n2 += bias.y;
    float field = mode > 0.5 ? max(n1, n2) : n1 * n2;
    return smoothstep(remap.x, remap.y, field);
}

float VfxDecalReveal(float progress, float mask, float softness)
{
    return saturate((progress - mask) / max(softness, 1e-6));
}

float3 VfxDecalNormalStrength(float3 n, float strength)
{
    return float3(n.xy * strength, lerp(1.0, n.z, saturate(strength)));
}
#endif
