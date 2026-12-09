CBUFFER_START(UnityPerMaterial)
float3 _LocalBoundsMaximum;
float4 _MainTex_TexelSize;
float4 _MainTex_ST;
float4 _MainTextureChannel;
float4 _MainAlphaChannel;
float4 _DetailNoiseMap_TexelSize;
float2 _DetailNoiseUVPanSpeed;
float4 _DetailDistortionChannel;
float _DistortionIntensity;
float4 _DetailMultiplyChannel;
float4 _DetailAdditiveChannel;
float4 _DetailVertexOffsetChannel;
float _FresnelPower;
float _FresnelScale;
float4 _FresnelColor;
float _InvertFresnel;
float3 _LocalBoundsMinimum;
float _GradientScale;
float _GradientOffset;
float4 _DetailNoiseColor;
float2 _DetailUVTiling;
float _UVAxis;
float _GradientAxis;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_MainTex);
SAMPLER(sampler_MainTex);
TEXTURE2D(_DetailNoiseMap);
SAMPLER(sampler_DetailNoiseMap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/VfxChannels.hlsl"
#include "../Features/UberCommon.hlsl"
float3 VfxOverlayPosition(float3 worldPosition)
{
    float3 positionOS = TransformWorldToObject(worldPosition);
    return (positionOS - _LocalBoundsMinimum) / (_LocalBoundsMaximum - _LocalBoundsMinimum);
}

float2 VfxOverlayUV(float3 position, float time)
{
    if (_UVAxis < 0.5)
        return position.xy * _DetailUVTiling + _DetailNoiseUVPanSpeed * time;
    if (_UVAxis < 1.5)
        return position.yz * _DetailUVTiling + _DetailNoiseUVPanSpeed * time;
    return position.zx * _DetailUVTiling + _DetailNoiseUVPanSpeed.yx * time;
}

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    float3 position = VfxOverlayPosition(input.WorldSpacePositionPredisplacement);
    float2 uv = VfxOverlayUV(position, input.TimeParameters.x);
#if defined(SHADER_API_GLES) && (SHADER_TARGET < 30)
    float4 detail = float4(0, 0, 0, 1);
#else
    float4 detail = SAMPLE_TEXTURE2D_LOD(_DetailNoiseMap, sampler_DetailNoiseMap, uv, 0);
#endif
    VertexDescription vertex = (VertexDescription)0;
    vertex.Position = input.ObjectSpacePosition + VfxClampedChannels(detail, _DetailVertexOffsetChannel) * input.ObjectSpaceNormal;
    vertex.Normal = input.ObjectSpaceNormal;
    vertex.Tangent = input.ObjectSpaceTangent;
    return vertex;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    float3 position = VfxOverlayPosition(input.WorldSpacePositionPredisplacement);
    float4 detail = SAMPLE_TEXTURE2D(_DetailNoiseMap, sampler_DetailNoiseMap, VfxOverlayUV(position, input.TimeParameters.x));
    float3 tint = VfxHDRColor(_DetailNoiseColor);
    float4 weights = _DetailMultiplyChannel;
    float enabled = ((weights.r + weights.g) + (weights.b + weights.a)) * tint.r;
    float3 modulation = enabled > 0 ? VfxDesaturate((weights * detail).rgb, 1.0) : float3(1, 1, 1);
    float3 additive = VfxDesaturate((_DetailAdditiveChannel * detail).rgb, 1.0) * tint;
#if defined(_UseMatcap)
    float2 uv = input.ViewSpaceNormal.xy * 0.5 + 0.5;
    uv += VfxClampedChannels(detail, _DetailDistortionChannel) * _DistortionIntensity;
    float4 main = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv * _MainTex_ST.xy + _MainTex_ST.zw);
    float3 color = modulation * VfxPickChannels(main, _MainTextureChannel).rgb + additive;
    float mainAlpha = VfxAddChannels(main, _MainAlphaChannel);
#else
    float3 color = tint * modulation + additive;
    float mainAlpha = 0.0;
#endif
    float gradient = _GradientAxis < 0.5 ? position.x : (_GradientAxis < 1.5 ? position.y : position.z);
    float3 opacity = saturate(mainAlpha + additive) * modulation;
#if defined(_UseFresnel)
    float rim = VfxFresnel(input.WorldSpaceNormal, input.WorldSpaceViewDirection, _FresnelPower);
    float weight = saturate(_InvertFresnel ? 1.0 - rim : rim) * _FresnelScale;
    opacity += saturate(weight);
#endif
    opacity *= saturate(gradient * _GradientScale + _GradientOffset);
#if defined(_UseFresnel)
    if (input.FaceSign > 0)
        color = lerp(color, VfxHDRColor(_FresnelColor), weight) * opacity;
#endif
    SurfaceDescription surface = (SurfaceDescription)0;
    surface.BaseColor = color;
    surface.Alpha = opacity.r;
    surface.AlphaClipThreshold = 0.5;
    return surface;
}
