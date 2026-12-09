#ifndef VFX_UBER_COMMON_INCLUDED
#define VFX_UBER_COMMON_INCLUDED

float3 VfxDesaturate(float3 color, float amount)
{
    float luma = dot(color, float3(0.2126729, 0.7151522, 0.0721750));
    return luma + (1.0 - amount) * (color - luma);
}

float3 VfxRamp(float3 value, float3 low, float3 mid, float3 high, float highPoint, float lowPoint)
{
    float width = 1.0 - highPoint;
    float3 t = saturate(value - highPoint) / width;
    float3 lowWeight = value * (t - lowPoint) / width;
    return lerp(lerp(low, mid, lowWeight), lerp(mid, high, t), value);
}

float VfxErosion(float stream, float noise, float2 fadeRange)
{
    float edge = fadeRange.x + (stream - 1.0) * (fadeRange.y - fadeRange.x);
    return saturate(smoothstep(edge, edge - fadeRange.x, noise));
}

float3 VfxHDRColor(float4 color)
{
    return IsGammaSpace() ? LinearToSRGB(color).rgb : color.rgb;
}

float VfxFresnel(float3 normalWS, float3 viewDirectionWS, float power)
{
    return pow(1.0 - saturate(dot(normalize(normalWS), normalize(viewDirectionWS))), power);
}

// These effects use uv1.z for object-space displacement and uv0.zw for HDR intensity and erosion.
#if defined(VFX_EFFECT_UBER) || defined(VFX_EFFECT_UBER_PARALLAX) || defined(VFX_EFFECT_UBER_MATCAP) || defined(VFX_EFFECT_UBER_CUBEMAP)
VertexDescription ApplyUberVertexOffset(VertexDescriptionInputs input)
{
    float2 uv = input.uv0.xy + _DetailNoiseUVPanSpeed * input.TimeParameters.x;
    uv = uv * _DetailNoiseMap_ST.xy + _DetailNoiseMap_ST.zw;
#if defined(SHADER_API_GLES) && (SHADER_TARGET < 30)
    float4 detail = float4(0, 0, 0, 1);
#else
    float4 detail = SAMPLE_TEXTURE2D_LOD(_DetailNoiseMap, sampler_DetailNoiseMap, uv, 0);
#endif
    float offset = input.uv1.z * VfxClampedChannels(detail, _DetailVertexOffsetChannel);
    VertexDescription result;
    result.Position = input.ObjectSpacePosition + offset * input.ObjectSpaceNormal;
    result.Normal = input.ObjectSpaceNormal;
    result.Tangent = input.ObjectSpaceTangent;
    return result;
}
#endif

#endif
