CBUFFER_START(UnityPerMaterial)
float _TintFresnel;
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
float _DisableBaseEmission;
float _UseParticleEmission;
float _Intensity;
float4 _DetailMap_TexelSize;
float4 _DetailMap_ST;
float2 _DetailUVPanSpeed;
float _UseNoiseTint;
float4 _NoiseTintA;
float4 _NoiseTintB;
float2 _NoiseTintRange;
float _UseSecondNoiseTint;
float4 _NoiseTintSecondMap_ST;
float4 _NoiseTintSecondMap_TexelSize;
float2 _NoiseTintSecondPanning;
float4 _DetailDissolveChannel;
float2 _DissolveFadeRange;
float _FresnelPower;
float _FresnelIntensity;
float _InvertFresnel;
float4 _FresnelColor;
float4 _DetailVertexOffsetChannel;
float2 _BaseColorUVPanSpeed;
float2 _EmissionUVPanSpeed;
float2 _NormalUVPanSpeed;
float _UseBaseColorAsNormal;
float _BaseNormalStrength;
float2 _PBRMaskUVPanSpeed;
float4 _DetailDistortionChannel;
float _DistortionBaseIntensity;
float _DistortionNormalIntensity;
float _DistortionDissolveIntensity;
float4 _DissolveMap_TexelSize;
float4 _DissolveMap_ST;
float _DissolveAmount;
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
TEXTURE2D(_DetailMap);
SAMPLER(sampler_DetailMap);
#if defined(VFX_KW_SECOND_NOISE_TINT)
TEXTURE2D(_NoiseTintSecondMap);
SAMPLER(sampler_NoiseTintSecondMap);
#endif
float _Distortion_Emissive_Intensity;
TEXTURE2D(_DissolveMap);
SAMPLER(sampler_DissolveMap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/VfxChannels.hlsl"
#include "../Features/UberCommon.hlsl"
#include "../Features/PBRCommon.hlsl"
void Unity_NormalFromHeight_Tangent_float(float In, float Strength, float3 Position, float3x3 TangentMatrix, out float3 Out)
{
#if defined(SHADER_STAGE_RAY_TRACING) && defined(RAYTRACING_SHADER_GRAPH_DEFAULT)
#error 'Normal From Height' node is not supported in ray tracing, please provide an alternate implementation, relying for instance on the 'Raytracing Quality' keyword
#endif
    float3 worldDerivativeX = ddx(Position);
    float3 worldDerivativeY = ddy(Position);
    float3 crossX = cross(TangentMatrix[2].xyz, worldDerivativeX);
    float3 crossY = cross(worldDerivativeY, TangentMatrix[2].xyz);
    float d = dot(worldDerivativeX, crossY);
    float sgn = d < 0.0 ? (-1.0f) : 1.0f;
    float surface = sgn / max(0.000000000000001192093f, abs(d));
    float dHdx = ddx(In);
    float dHdy = ddy(In);
    float3 surfGrad = surface * (dHdx*crossY + dHdy*crossX);
    Out = SafeNormalize(TangentMatrix[2].xyz - (Strength * surfGrad));
    Out = TransformWorldToTangent(Out, TangentMatrix);
}
float2 VfxDetailMapUV(float2 uv, float time)
{
    return (uv + _DetailUVPanSpeed * time) * _DetailMap_ST.xy + _DetailMap_ST.zw;
}

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    float2 uv = VfxDetailMapUV(input.uv0.xy, input.TimeParameters.x);
#if defined(SHADER_API_GLES) && (SHADER_TARGET < 30)
    float4 detail = float4(0, 0, 0, 1);
#else
    float4 detail = SAMPLE_TEXTURE2D_LOD(_DetailMap, sampler_DetailMap, uv, 0);
#endif
    float offset = input.uv1.z * VfxClampedChannels(detail, _DetailVertexOffsetChannel);
    VertexDescription vertex = (VertexDescription)0;
    vertex.Position = input.ObjectSpacePosition + offset * input.ObjectSpaceNormal;
    vertex.Normal = input.ObjectSpaceNormal;
    vertex.Tangent = input.ObjectSpaceTangent;
    return vertex;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float2 uv = input.uv0.xy;
    float time = input.TimeParameters.x;
#if defined(VFX_KW_SECOND_NOISE_TINT)
    // Grain mode: preserve fine dots rather than averaging them away in mipmaps.
    // Same single texel as the source Gather(...).r fallback; no extra first-layer sample.
    float2 detailUV = VfxDetailMapUV(uv, time);
    detailUV = (floor(detailUV * _DetailMap_TexelSize.zw + float2(-0.5, 0.5)) + 0.5) * _DetailMap_TexelSize.xy;
    float4 detail = SAMPLE_TEXTURE2D_LOD(_DetailMap, sampler_DetailMap, detailUV, 0);
#else
    float4 detail = SAMPLE_TEXTURE2D(_DetailMap, sampler_DetailMap, VfxDetailMapUV(uv, time));
#endif
    float distortion = VfxClampedChannels(detail, _DetailDistortionChannel);
    float2 baseUV = (uv + distortion * _DistortionBaseIntensity) + _BaseColorUVPanSpeed * time;
    float4 albedo = SAMPLE_TEXTURE2D(_BaseColorMap, sampler_BaseColorMap, baseUV * _BaseColorMap_ST.xy + _BaseColorMap_ST.zw);
    float3 illuminated = (VfxHDRColor(_BaseColorTint) * albedo.rgb) * _SelfIlluminationIntensity;
    surface.BaseColor = (input.VertexColor.rgb * illuminated) * (input.uv0.z + 1.0);
    // Default-off; reuse the existing Detail sample. Independent emission is unchanged.
    UNITY_BRANCH if (_UseNoiseTint > 0.5)
    {
        float noiseTint = detail.r;
#if defined(VFX_KW_SECOND_NOISE_TINT)
        float2 secondUV = (uv + _NoiseTintSecondPanning * time) * _NoiseTintSecondMap_ST.xy + _NoiseTintSecondMap_ST.zw;
        secondUV = (floor(secondUV * _NoiseTintSecondMap_TexelSize.zw + float2(-0.5, 0.5)) + 0.5) * _NoiseTintSecondMap_TexelSize.xy;
        noiseTint *= SAMPLE_TEXTURE2D_LOD(_NoiseTintSecondMap, sampler_NoiseTintSecondMap, secondUV, 0).r;
#endif
        surface.BaseColor *= lerp(VfxHDRColor(_NoiseTintA), VfxHDRColor(_NoiseTintB),
            smoothstep(_NoiseTintRange.x, _NoiseTintRange.y, noiseTint));
    }
    float2 normalUV = (uv + distortion * _DistortionNormalIntensity) + _NormalUVPanSpeed * time;
    float3 normalTS = UnpackNormal(SAMPLE_TEXTURE2D(_Normal, sampler_Normal, normalUV * _Normal_ST.xy + _Normal_ST.zw));
    float3 heightNormal;
    float3x3 tangentBasis = float3x3(input.WorldSpaceTangent, input.WorldSpaceBiTangent, input.WorldSpaceNormal);
    Unity_NormalFromHeight_Tangent_float(albedo.r, _BaseNormalStrength, input.WorldSpacePosition, tangentBasis, heightNormal);
    surface.NormalTS = (_UseBaseColorAsNormal ? heightNormal : float3(0, 0, 0)) + VfxNormalStrength(normalTS, _NormalScale);
    float2 emissionUV = (uv + _EmissionUVPanSpeed * time) * _Emission_ST.xy + _Emission_ST.zw;
    float3 independentEmission = VfxHDRColor(_EmissiveTint) * SAMPLE_TEXTURE2D(_Emission, sampler_Emission, emissionUV).rgb;
    // Default off. UV1.w is independent of brightness UV0.z, erosion UV0.w,
    // UV offset UV1.xy and displacement UV1.z. Base emission is unchanged.
    UNITY_BRANCH if (_UseParticleEmission > 0.5)
        independentEmission *= input.uv1.w * input.VertexColor.rgb;
    surface.Emission = (_DisableBaseEmission > 0.5 ? float3(0, 0, 0) : illuminated) + independentEmission;
    float2 ormUV = (uv + _PBRMaskUVPanSpeed * time) * _OcclusionRoughnessMetallicMap_ST.xy + _OcclusionRoughnessMetallicMap_ST.zw;
    float3 orm = SAMPLE_TEXTURE2D(_OcclusionRoughnessMetallicMap, sampler_OcclusionRoughnessMetallicMap, ormUV).rgb;
    VfxApplyORM(surface, orm, _OcclusionScale, _SmoothnessScale, _MetallicScale);
    surface.Specular = IsGammaSpace() ? float3(0.5, 0.5, 0.5) : SRGBToLinear(float3(0.5, 0.5, 0.5));
    float erosion = 1.0;
    float2 offset = distortion * _DistortionDissolveIntensity;
    float2 dissolveUV = (uv + offset) * _DissolveMap_ST.xy + _DissolveMap_ST.zw;
    float4 dissolve = SAMPLE_TEXTURE2D(_DissolveMap, sampler_DissolveMap, dissolveUV);
    float amount = _DissolveAmount;
    erosion = VfxErosion(amount, VfxClampedChannels(dissolve, _DetailDissolveChannel), _DissolveFadeRange);
    surface.Alpha = (erosion * albedo.a) * input.VertexColor.a;
    surface.AlphaClipThreshold = _AlphaClipping;
    return surface;
}
