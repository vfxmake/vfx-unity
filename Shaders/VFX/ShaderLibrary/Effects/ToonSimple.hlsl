CBUFFER_START(UnityPerMaterial)
float4 _ToonMatcapMap_TexelSize;
float4 _BaseColorMap_TexelSize;
float4 _BaseColorTint;
float _AlphaClipping;
float _RimLightSize;
float4 _RimLightColor;
float _RimLightPower;
float _ToonMatcapIntensity;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_ToonMatcapMap);
SAMPLER(sampler_ToonMatcapMap);
TEXTURE2D(_BaseColorMap);
SAMPLER(sampler_BaseColorMap);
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
    vertex.Normal = input.ObjectSpaceNormal;
    vertex.Tangent = input.ObjectSpaceTangent;
    return vertex;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    return VfxToonSurface(input);
}
