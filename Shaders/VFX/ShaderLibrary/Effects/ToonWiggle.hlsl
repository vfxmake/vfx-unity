CBUFFER_START(UnityPerMaterial)
float4 _SmoothnessMatcap_TexelSize;
float4 _ToonMatcapMap_TexelSize;
float4 _BaseColorMap_TexelSize;
float4 _Normal_TexelSize;
float _NormalScale;
float4 _OcclusionRoughnessMetallicMap_TexelSize;
float _OcclusionScale;
float _SmoothnessScale;
float _MetallicScale;
float4 _BaseColorTint;
float _AlphaClipping;
float4 _MetallicMatcap_TexelSize;
float4 _MetalColor;
float _RimLightSize;
float4 _RimLightColor;
float _RimLightPower;
float _ToonMatcapIntensity;
float _WiggleFrequency;
float _WiggleSpeed;
float _WiggleAmplitude;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_SmoothnessMatcap);
SAMPLER(sampler_SmoothnessMatcap);
TEXTURE2D(_ToonMatcapMap);
SAMPLER(sampler_ToonMatcapMap);
TEXTURE2D(_BaseColorMap);
SAMPLER(sampler_BaseColorMap);
TEXTURE2D(_Normal);
SAMPLER(sampler_Normal);
TEXTURE2D(_OcclusionRoughnessMetallicMap);
SAMPLER(sampler_OcclusionRoughnessMetallicMap);
TEXTURE2D(_MetallicMatcap);
SAMPLER(sampler_MetallicMatcap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif

#include "../Features/ToonCommon.hlsl"

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    VertexDescription vertex = (VertexDescription)0;
    vertex.Position = input.ObjectSpacePosition;
    float phase = input.TimeParameters.x * _WiggleSpeed + input.ObjectSpacePosition.z * _WiggleFrequency;
    vertex.Position.x += _WiggleAmplitude * sin(phase);
    vertex.Normal = input.ObjectSpaceNormal;
    vertex.Tangent = input.ObjectSpaceTangent;
    return vertex;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    return VfxToonSurface(input);
}
