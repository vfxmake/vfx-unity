CBUFFER_START(UnityPerMaterial)
float4 _MainTex_TexelSize;
float4 _MainTex_ST;
float4 _MainTextureChannel;
float4 _MainAlphaChannel;
float2 _MainUVPanSpeed;
float _Desaturate;
float _MultiplyColorByAlpha;
float _SoftParticlesFadeDistance;
float4 _AlphaOverrideMap_TexelSize;
float4 _AlphaOverrideMap_ST;
float4 _AlphaOverrideChannel;
float2 _AlphaOverrideUVPanSpeed;
float4 _DetailNoiseMap_TexelSize;
float4 _DetailNoiseMap_ST;
float2 _DetailNoiseUVPanSpeed;
float4 _DetailDistortionChannel;
float _DistortionIntensity;
float4 _DetailMultiplyChannel;
float _MultiplyNoiseDesaturation;
float4 _DetailAdditiveChannel;
float4 _DetailDissolveChannel;
float4 _DetailVertexOffsetChannel;
float4 _RampHighColor;
float _RampHighPoint;
float4 _RampMidColor;
float _RampLowPoint;
float4 _RampLowColor;
half2 _DissolveFadeRange;
float _AlphaClipThreshold;
float _Depth;
float _Zoom;
float _RotationSpeed;
CBUFFER_END
SAMPLER(SamplerState_Linear_Clamp);
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_MainTex);
SAMPLER(sampler_MainTex);
TEXTURE2D(_AlphaOverrideMap);
SAMPLER(sampler_AlphaOverrideMap);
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
#include "../Features/SoftParticles.hlsl"
#include "../Features/Parallax.hlsl"

#include "../Features/UberCommon.hlsl"

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    return ApplyUberVertexOffset(input);
}

float4 VfxSampleParallaxLayer(SurfaceDescriptionInputs input, float2 distortion, float depthScale, float rotation)
{
    float2 offset = VfxParallaxOffset(_Depth * depthScale, input.TangentSpaceViewDirection);
    float2 uv = VfxParallaxZoom(_Zoom * depthScale, offset, input.uv0.xy);
    uv = (uv + distortion) + _MainUVPanSpeed * input.TimeParameters.x;
    float angle = rotation * (3.1415926f / 180.0f);
    float sine = sin(angle);
    float cosine = cos(angle);
    float2x2 rotationMatrix = float2x2(cosine, -sine, sine, cosine);
    rotationMatrix = (rotationMatrix * 0.5 + 0.5) * 2.0 - 1.0;
    uv = mul(uv - 0.5, rotationMatrix) + 0.5;
    return SAMPLE_TEXTURE2D(_MainTex, SamplerState_Linear_Clamp, uv * _MainTex_ST.xy + _MainTex_ST.zw);
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float time = input.TimeParameters.x;
    float2 detailUV = (input.uv0.xy + time * _DetailNoiseUVPanSpeed) * _DetailNoiseMap_ST.xy + _DetailNoiseMap_ST.zw;
    float4 detail = SAMPLE_TEXTURE2D(_DetailNoiseMap, sampler_DetailNoiseMap, detailUV);
    float2 distortion = VfxClampedChannels(detail, _DetailDistortionChannel) * _DistortionIntensity;
    float rotation = time * _RotationSpeed;
    float4 nearLayer = VfxSampleParallaxLayer(input, distortion, 1, rotation);
    float4 middleLayer = VfxSampleParallaxLayer(input, distortion, 2, 120 + rotation);
    float4 farLayer = VfxSampleParallaxLayer(input, distortion, 3, 240 + rotation);

    float alpha = (VfxAddChannels(farLayer, _MainAlphaChannel) + VfxAddChannels(middleLayer, _MainAlphaChannel))
        + VfxAddChannels(nearLayer, _MainAlphaChannel);
#if defined(_UseAlphaOverrideMap)
    float2 alphaUV = (input.uv0.xy + time * _AlphaOverrideUVPanSpeed) * _AlphaOverrideMap_ST.xy + _AlphaOverrideMap_ST.zw;
    alpha *= VfxAddChannels(SAMPLE_TEXTURE2D(_AlphaOverrideMap, sampler_AlphaOverrideMap, alphaUV), _AlphaOverrideChannel);
#endif
#if defined(_UseSoftParticles)
    alpha *= VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    alpha *= VfxErosion(input.uv0.w, VfxClampedChannels(detail, _DetailDissolveChannel), _DissolveFadeRange);
    surface.Alpha = alpha * input.VertexColor.a;
    surface.AlphaClipThreshold = _AlphaClipThreshold;
    float3 color = ((middleLayer * _MainTextureChannel).rgb + (nearLayer * _MainTextureChannel).rgb)
        + (farLayer * _MainTextureChannel).rgb;
    color = VfxDesaturate(color, _Desaturate);
    float4 weights = _DetailMultiplyChannel;
    if ((weights.r + weights.g) + (weights.b + weights.a) > 0)
        color *= VfxDesaturate((detail * weights).rgb, _MultiplyNoiseDesaturation);
    color += VfxDesaturate((detail * _DetailAdditiveChannel).rgb, 1.0);
    surface.BaseColor = (color * input.VertexColor.rgb) * (input.uv0.z + 1.0);
    UNITY_BRANCH if (_MultiplyColorByAlpha > 0.5)
        surface.BaseColor *= surface.Alpha;
    return surface;
}
