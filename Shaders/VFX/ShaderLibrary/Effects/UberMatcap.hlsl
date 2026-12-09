CBUFFER_START(UnityPerMaterial)
float4 _MainTex_TexelSize;
float4 _MainTex_ST;
float4 _MainTextureChannel;
float4 _MainAlphaChannel;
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
float _FresnelPower;
float _FresnelScale;
float4 _FresnelColor;
half2 _DissolveFadeRange;
float _AlphaClipThreshold;
CBUFFER_END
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
#include "../Features/UberCommon.hlsl"

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    return ApplyUberVertexOffset(input);
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float time = input.TimeParameters.x;
    float2 detailUV = (input.uv0.xy + time * _DetailNoiseUVPanSpeed) * _DetailNoiseMap_ST.xy + _DetailNoiseMap_ST.zw;
    float4 detail = SAMPLE_TEXTURE2D(_DetailNoiseMap, sampler_DetailNoiseMap, detailUV);
    float erosion = VfxErosion(input.uv0.w, VfxClampedChannels(detail, _DetailDissolveChannel), _DissolveFadeRange);
    float2 alphaUV = (input.uv0.xy + time * _AlphaOverrideUVPanSpeed) * _AlphaOverrideMap_ST.xy + _AlphaOverrideMap_ST.zw;

    float2 matcapUV = input.ViewSpaceNormal.xy * 0.5 + 0.5;
    matcapUV += VfxClampedChannels(detail, _DetailDistortionChannel) * _DistortionIntensity;
    float4 main = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, matcapUV * _MainTex_ST.xy + _MainTex_ST.zw);
    float alpha = VfxAddChannels(main, _MainAlphaChannel);
#if defined(_UseAlphaOverrideMap)
    alpha *= VfxAddChannels(SAMPLE_TEXTURE2D(_AlphaOverrideMap, sampler_AlphaOverrideMap, alphaUV), _AlphaOverrideChannel);
#endif
    float3 color = VfxPickChannels(main, _MainTextureChannel).rgb;

#if defined(_UseSoftParticles)
    alpha *= VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    surface.Alpha = (erosion * alpha) * input.VertexColor.a;
    surface.AlphaClipThreshold = _AlphaClipThreshold;

    float4 weights = _DetailMultiplyChannel;
    if ((weights.r + weights.g) + (weights.b + weights.a) > 0)
        color *= VfxDesaturate((detail * weights).rgb, _MultiplyNoiseDesaturation);
    color += VfxDesaturate((detail * _DetailAdditiveChannel).rgb, 1.0);
    color = (color * input.VertexColor.rgb) * (input.uv0.z + 1.0);
#if defined(_UseFresnel)
    if (input.FaceSign > 0)
    {
        float rim = VfxFresnel(input.WorldSpaceNormal, input.WorldSpaceViewDirection, _FresnelPower);
        color = lerp(color, VfxHDRColor(_FresnelColor), rim * _FresnelScale) * surface.Alpha;
    }
#endif
    surface.BaseColor = color;
    return surface;
}
