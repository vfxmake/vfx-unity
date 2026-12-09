CBUFFER_START(UnityPerMaterial)
float4 _BaseColorMap_TexelSize;
float4 _Emission_TexelSize;
float4 _EmissiveTint;
float4 _Normal_TexelSize;
float _NormalScale;
float4 _OcclusionRoughnessMetallicMap_TexelSize;
float _OcclusionScale;
float _SmoothnessScale;
float _MetallicScale;
float4 _BaseColorTint;
float _AlphaClipping;
float _SelfIlluminationIntensity;
float4 _ParallaxMap_TexelSize;
float _ParallaxAmplitude;
float _ParallaxSteps;
float4 _ParallaxColor;
float2 _ParallaxTile;
float2 _ParallaxOffset;
float4 _GlitterMap_TexelSize;
float4 _GlitterColor;
float2 _GlitterScale;
float _GlitterUVRotateSpeed;
float _GlitterOffset;
float4 _ColorTop;
float _ColorTopOffset;
float _ColorTopFade;
float4 _ColorBottom;
float _ColorBottomOffset;
float _ColorBottomFade;
float _ZGradientUp;
float _Refraction;
float _RefractionPower;
float4 _SSSColor;
float3 _SSSCenter;
float _SSSRefraction;
float _UseFresnel;
float3 _FresnelMasking;
float4 _FresnelColor;
float _FresnelPower;
float4 _DetailMask_TexelSize;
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
TEXTURE2D(_ParallaxMap);
SAMPLER(sampler_ParallaxMap);
TEXTURE2D(_GlitterMap);
SAMPLER(sampler_GlitterMap);
TEXTURE2D(_DetailMask);
SAMPLER(sampler_DetailMask);
#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/UberCommon.hlsl"
#include "../Features/PBRCommon.hlsl"
float Unity_SimpleNoise_ValueNoise_LegacySine_float (float2 uv)
{
    float2 i = floor(uv);
    float2 f = frac(uv);
    f = f * f * (3.0 - 2.0 * f);
    uv = abs(frac(uv) - 0.5);
    float2 c0 = i + float2(0.0, 0.0);
    float2 c1 = i + float2(1.0, 0.0);
    float2 c2 = i + float2(0.0, 1.0);
    float2 c3 = i + float2(1.0, 1.0);
    float r0; Hash_LegacySine_2_1_float(c0, r0);
    float r1; Hash_LegacySine_2_1_float(c1, r1);
    float r2; Hash_LegacySine_2_1_float(c2, r2);
    float r3; Hash_LegacySine_2_1_float(c3, r3);
    float bottomOfGrid = lerp(r0, r1, f.x);
    float topOfGrid = lerp(r2, r3, f.x);
    float t = lerp(bottomOfGrid, topOfGrid, f.y);
    return t;
}
void Unity_SimpleNoise_LegacySine_float(float2 UV, float Scale, out float Out)
{
    float freq, amp;
    Out = 0.0f;
    freq = pow(2.0, 0);
    amp = pow(0.5, 3-0);
    Out += Unity_SimpleNoise_ValueNoise_LegacySine_float(float2(UV.xy*(Scale/freq)))*amp;
    freq = pow(2.0, 1);
    amp = pow(0.5, 3-1);
    Out += Unity_SimpleNoise_ValueNoise_LegacySine_float(float2(UV.xy*(Scale/freq)))*amp;
    freq = pow(2.0, 2);
    amp = pow(0.5, 3-2);
    Out += Unity_SimpleNoise_ValueNoise_LegacySine_float(float2(UV.xy*(Scale/freq)))*amp;
}
struct PerPixelHeightDisplacementParam
{
    float2 uv;
};
float3 GetDisplacementObjectScale_float()
{
    float3 objectScale = float3(1.0, 1.0, 1.0);
    float4x4 worldTransform = GetWorldToObjectMatrix();
    objectScale.x = length(float3(worldTransform._m00, worldTransform._m01, worldTransform._m02));
    objectScale.z = length(float3(worldTransform._m20, worldTransform._m21, worldTransform._m22));
    return objectScale;
}
float VfxGemHeight(float2 texOffsetCurrent, float lod, PerPixelHeightDisplacementParam param, TEXTURE2D_PARAM(heightTexture, heightSampler))
{
    return SAMPLE_TEXTURE2D_LOD(heightTexture, heightSampler, param.uv + texOffsetCurrent, lod)[0];
}
#define ComputePerPixelHeightDisplacement VfxGemHeight
#define POM_NAME_ID VfxGemParallax_float
#define POM_USER_DATA_PARAMETERS , TEXTURE2D_PARAM(heightTexture, samplerState)
#define POM_USER_DATA_ARGUMENTS , TEXTURE2D_ARGS(heightTexture, samplerState)
#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/PerPixelDisplacement.hlsl"
#undef ComputePerPixelHeightDisplacement
#undef POM_NAME_ID
#undef POM_USER_DATA_PARAMETERS
#undef POM_USER_DATA_ARGUMENTS
void Unity_Hue_Degrees_float(float3 In, float Offset, out float3 Out)
{
    float4 K = float4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    float4 P = lerp(float4(In.bg, K.wz), float4(In.gb, K.xy), step(In.b, In.g));
    float4 Q = lerp(float4(P.xyw, In.r), float4(In.r, P.yzx), step(P.x, In.r));
    float D = Q.x - min(Q.w, Q.y);
    float E = 1e-10;
    float V = (D == 0) ? Q.x : (Q.x + E);
    float3 hsv = float3(abs(Q.z + (Q.w - Q.y)/(6.0 * D + E)), D / (Q.x + E), V);
    float hue = hsv.x + Offset / 360;
    hsv.x = (hue < 0)
    ? hue + 1
    : (hue > 1)
    ? hue - 1
    : hue;
    float4 hsvOffsets = float4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    float3 rgbSectors = abs(frac(hsv.xxx + hsvOffsets.xyz) * 6.0 - hsvOffsets.www);
    Out = hsv.z * lerp(hsvOffsets.xxx, saturate(rgbSectors - hsvOffsets.xxx), hsv.y);
}
VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
{
    VertexDescription description = (VertexDescription)0;
    description.Position = IN.ObjectSpacePosition;
    description.Normal = IN.ObjectSpaceNormal;
    description.Tangent = IN.ObjectSpaceTangent;
    return description;
}
float3 VfxGemParallaxLayer(float2 uv, float3 viewTS)
{
    float3 view = viewTS * GetDisplacementObjectScale_float().xzy;
    // The material exposes height in centimeters.
    float height = (_ParallaxAmplitude * 0.01) * (2.0 / (abs(_ParallaxTile.x) + abs(_ParallaxTile.y)));
    float3 ray = normalize(float3(view.xy * (height * _ParallaxTile), view.z));
    PerPixelHeightDisplacementParam heightParameters;
    heightParameters.uv = uv * _ParallaxTile + _ParallaxOffset;
    float hitHeight;
    float2 hit = heightParameters.uv + ParallaxOcclusionMappingVfxGemParallax_float(
        0, 0, clamp(_ParallaxSteps, 1, 256), ray, heightParameters, hitHeight, TEXTURE2D_ARGS(_ParallaxMap, SamplerState_Linear_Repeat));
    return SAMPLE_TEXTURE2D(_ParallaxMap, sampler_ParallaxMap, hit).rgb * VfxHDRColor(_ParallaxColor);
}

float3 VfxGemSubsurface(SurfaceDescriptionInputs input)
{
    float3 center = input.ObjectSpacePosition - normalize(input.ObjectSpaceViewDirection) * _SSSRefraction;
    float falloff = saturate(1.0 - distance(center, _SSSCenter));
    falloff *= falloff;
    float noise;
    Unity_SimpleNoise_LegacySine_float(input.uv0.xy, 1.0, noise);
    return VfxHDRColor(_SSSColor) * ((falloff * falloff) * noise);
}

float3 VfxGemRim(SurfaceDescriptionInputs input)
{
    float mask = 1.0 - saturate(dot(_FresnelMasking, input.ViewSpaceNormal));
    float rim = VfxFresnel(input.WorldSpaceNormal, input.WorldSpaceViewDirection, _FresnelPower);
    float3 normal = UnpackNormal(SAMPLE_TEXTURE2D(_Normal, SamplerState_Linear_Repeat, input.uv0.xy));
    float facing = 1.0 - saturate(dot(normal, input.ViewSpaceNormal));
    return _UseFresnel ? VfxHDRColor(_FresnelColor) * ((mask * rim) * facing) : float3(0, 0, 0);
}

float3 VfxGemGlitter(SurfaceDescriptionInputs input)
{
    float3 sampleColor = SAMPLE_TEXTURE2D(_GlitterMap, sampler_GlitterMap, input.uv0.xy * _GlitterScale).rgb;
    float3 hue;
    Unity_Hue_Degrees_float(sampleColor, _GlitterUVRotateSpeed * input.TimeParameters.x, hue);
    float sparkle = saturate(dot(normalize(hue - _GlitterOffset), 1.0 - normalize(input.WorldSpaceViewDirection)));
    return sparkle * VfxHDRColor(_GlitterColor);
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float2 uv = input.uv0.xy;
    float4 albedo = SAMPLE_TEXTURE2D(_BaseColorMap, sampler_BaseColorMap, uv);
    float3 baseColor = VfxHDRColor(_BaseColorTint) * albedo.rgb;
    float3 position = normalize(input.ObjectSpacePosition);
    float axis = _ZGradientUp ? position.z : position.y;
    float3 top = smoothstep(1.0 - axis, _ColorTopFade, _ColorTopOffset) * VfxHDRColor(_ColorTop);
    float3 bottom = smoothstep(axis, _ColorBottomFade, _ColorBottomOffset) * VfxHDRColor(_ColorBottom);
    float3 tinted = baseColor + (top + bottom);
    float3 normal = UnpackNormal(SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv));
    float3 sceneColor = SHADERGRAPH_SAMPLE_SCENE_COLOR(input.NDCPosition + normal.xy * _RefractionPower);
    surface.BaseColor = _Refraction ? lerp(sceneColor, tinted, tinted) : tinted;
    surface.NormalTS = VfxNormalStrength(normal, _NormalScale);
    float3 emissive = VfxHDRColor(_EmissiveTint) * SAMPLE_TEXTURE2D(_Emission, sampler_Emission, uv).rgb;
    float3 layers = (baseColor * _SelfIlluminationIntensity + emissive) + VfxGemParallaxLayer(uv, input.TangentSpaceViewDirection);
    float3 emission = (VfxGemSubsurface(input) + (VfxGemRim(input) + layers)) + VfxGemGlitter(input);
#if !defined(SHADERGRAPH_PREVIEW) && defined(SHADEROPTIONS_PRE_EXPOSITION)
    emission *= GetCurrentExposureMultiplier();
#endif
    surface.Emission = SAMPLE_TEXTURE2D(_DetailMask, sampler_DetailMask, uv).rgb * emission;
    float3 orm = SAMPLE_TEXTURE2D(_OcclusionRoughnessMetallicMap, sampler_OcclusionRoughnessMetallicMap, uv).rgb;
    VfxApplyORM(surface, orm, _OcclusionScale, _SmoothnessScale, _MetallicScale);
    surface.Alpha = albedo.a;
    surface.AlphaClipThreshold = _AlphaClipping;
    return surface;
}
