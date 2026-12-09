CBUFFER_START(UnityPerMaterial)
float2 _DistortionUVPanSpeed;
float2 _AlphaMaskUVPanSpeed;
float _UsePolarCoordinates;
float4 _DistortionMap_TexelSize;
float4 _DistortionMap_ST;
float _DistortionIntensity;
float _UseDistortionNormalMap;
float4 _AlphaMaskMap_TexelSize;
float4 _AlphaMaskMap_ST;
float _SoftParticlesFadeDistance;
float4 _AlphaMaskChannel;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_DistortionMap);
SAMPLER(sampler_DistortionMap);
TEXTURE2D(_AlphaMaskMap);
SAMPLER(sampler_AlphaMaskMap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/VfxChannels.hlsl"
#include "../Features/SoftParticles.hlsl"
#include "../Features/PBRCommon.hlsl"
VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    VertexDescription vertex = (VertexDescription)0;
    vertex.Position = input.ObjectSpacePosition;
    vertex.Normal = input.ObjectSpaceNormal;
    vertex.Tangent = input.ObjectSpaceTangent;
    return vertex;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    float2 uv = input.uv0.xy;
    if (_UsePolarCoordinates)
    {
        float2 delta = uv - 0.5;
        uv = float2(length(delta) * 2, atan2(delta.x, delta.y) * (1.0 / 6.28));
    }
    float2 distortionUV = (uv + _DistortionUVPanSpeed * input.TimeParameters.x) * _DistortionMap_ST.xy + _DistortionMap_ST.zw;
    float4 distortion = SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, distortionUV);
    float3 normal = _UseDistortionNormalMap ? UnpackNormal(distortion) : distortion.rgb;
    float fade = 1;
#if defined(_UseSoftParticles)
    fade = VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    float strength = (_DistortionIntensity * saturate(input.VertexColor.a)) * fade;
    float2 displacedUV = input.NDCPosition + VfxNormalStrength(normal, strength).xy;
    float2 mirroredUV = 1.0 - abs(frac(displacedUV * 0.5) * 2.0 - 1.0);
    float2 alphaUV = (uv + _AlphaMaskUVPanSpeed * input.TimeParameters.x) * _AlphaMaskMap_ST.xy + _AlphaMaskMap_ST.zw;
#if defined(SHADER_API_GLES) && (SHADER_TARGET < 30)
    float4 mask = float4(0, 0, 0, 1);
#else
    float4 mask = SAMPLE_TEXTURE2D_LOD(_AlphaMaskMap, sampler_AlphaMaskMap, alphaUV, 0);
#endif
    SurfaceDescription surface = (SurfaceDescription)0;
    surface.BaseColor = SHADERGRAPH_SAMPLE_SCENE_COLOR(mirroredUV);
#if !defined(SHADERGRAPH_PREVIEW) && defined(SHADEROPTIONS_PRE_EXPOSITION)
    surface.BaseColor *= GetCurrentExposureMultiplier();
#endif
    surface.Alpha = fade * VfxAddChannels(mask, _AlphaMaskChannel);
    return surface;
}
