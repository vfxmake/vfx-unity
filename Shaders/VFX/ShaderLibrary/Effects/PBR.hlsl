CBUFFER_START(UnityPerMaterial)
float4 _BaseColorMap_TexelSize;
float4 _BaseColorMap_ST;
float4 _Emission_TexelSize;
float4 _Emission_ST;
float4 _EmissiveTint;
float4 _Normal_TexelSize;
float4 _Normal_ST;
float _NormalScale;
float4 _OcclusionRoughnessMetallicMap_TexelSize;
float4 _OcclusionRoughnessMetallicMap_ST;
float _OcclusionScale;
float _SmoothnessScale;
float _MetallicScale;
float4 _BaseColorTint;
float _AlphaClipping;
float _SelfIlluminationIntensity;
float _Intensity;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_BaseColorMap);
SAMPLER(sampler_BaseColorMap);
TEXTURE2D(_Emission);
SAMPLER(sampler_Emission);
TEXTURE2D(_Normal);
SAMPLER(sampler_Normal);
TEXTURE2D(_OcclusionRoughnessMetallicMap);
SAMPLER(sampler_OcclusionRoughnessMetallicMap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/PBRCommon.hlsl"
#include "../Features/UberCommon.hlsl"

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
{
    VertexDescription description = (VertexDescription)0;
    description.Position = IN.ObjectSpacePosition;
    description.Normal = IN.ObjectSpaceNormal;
    description.Tangent = IN.ObjectSpaceTangent;
    return description;
}
SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float2 uv = input.uv0.xy;
    float4 albedo = SAMPLE_TEXTURE2D(_BaseColorMap, sampler_BaseColorMap, uv * _BaseColorMap_ST.xy + _BaseColorMap_ST.zw);
    float3 emission = SAMPLE_TEXTURE2D(_Emission, sampler_Emission, uv * _Emission_ST.xy + _Emission_ST.zw).rgb;
    float3 normalTS = UnpackNormal(SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv * _Normal_ST.xy + _Normal_ST.zw));
    float3 orm = SAMPLE_TEXTURE2D(_OcclusionRoughnessMetallicMap, sampler_OcclusionRoughnessMetallicMap, uv * _OcclusionRoughnessMetallicMap_ST.xy + _OcclusionRoughnessMetallicMap_ST.zw).rgb;
    surface.BaseColor = VfxHDRColor(_BaseColorTint) * albedo.rgb;
    surface.NormalTS = VfxNormalStrength(normalTS, _NormalScale);
    surface.Emission = surface.BaseColor * _SelfIlluminationIntensity + (VfxHDRColor(_EmissiveTint) * emission) * _Intensity;
    VfxApplyORM(surface, orm, _OcclusionScale, _SmoothnessScale, _MetallicScale);
    surface.Specular = IsGammaSpace() ? float3(0.5, 0.5, 0.5) : SRGBToLinear(float3(0.5, 0.5, 0.5));
    surface.Alpha = albedo.a;
    surface.AlphaClipThreshold = _AlphaClipping;
    return surface;
}
