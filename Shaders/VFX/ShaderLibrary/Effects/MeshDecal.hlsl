#ifndef VFX_MESH_DECAL_INCLUDED
#define VFX_MESH_DECAL_INCLUDED
#include "../Features/DecalFields.hlsl"

TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
TEXTURE2D(_Noise1); SAMPLER(sampler_Noise1);
TEXTURE2D(_Noise2); SAMPLER(sampler_Noise2);
TEXTURE2D(_RevealMap); SAMPLER(sampler_RevealMap);
TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

CBUFFER_START(UnityPerMaterial)
float4 _MainTex_ST;
float4 _DecalUV;
float4 _Noise1Coordinates, _Noise2Coordinates;
float4 _Noise1TilingSpeed, _Noise2TilingSpeed;
float4 _NoiseBias, _NoiseRemap;
float4 _ColorA, _ColorB, _Tint, _IntensityAlpha, _EmissionColor, _PulseRange;
float _Noise1Space, _Noise2Space, _Noise1Gather, _Noise2Gather, _NoiseCombine;
float _NoiseIntensity, _ColorMode, _ColorRange, _EmissionSource;
float _UsePulse, _PulseFrequency, _Alpha, _Conjuration, _RevealSoftness;
float _NormalStrength, _NormalOrientation, _ProjectorFade;
float _NormalFallbackMode;
float _UseParticleReveal;
float _PolarCustomSpeed, _PolarAlphaEdge, _UseAlphaClip, _Cutoff;
#include "../Features/DecalPatternProperties.hlsl"
CBUFFER_END
#include "../Features/DecalPatternTextures.hlsl"

struct VfxDecalSurface
{
    float3 albedo;
    float3 emission;
    float alpha;
    float3 normalTS;
    float normalWeight;
    float metallic, smoothness;
};

VfxDecalSurface VfxEvaluateDecal(float4 meshUV, float4 particleColor, float time)
{
    VfxDecalSurface s = (VfxDecalSurface)0;
    float2 uv = meshUV.xy * _DecalUV.xy + _DecalUV.zw;
    float4 main = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv * _MainTex_ST.xy + _MainTex_ST.zw);
    float n1 = VfxDecalSampleRed(TEXTURE2D_ARGS(_Noise1, sampler_Noise1),
        VfxDecalNoiseUV(uv, _Noise1Space, _Noise1Coordinates, _Noise1TilingSpeed, time), _Noise1Gather);
    float n2 = VfxDecalSampleRed(TEXTURE2D_ARGS(_Noise2, sampler_Noise2),
        VfxDecalNoiseUV(uv, _Noise2Space, _Noise2Coordinates, _Noise2TilingSpeed, time), _Noise2Gather);
    float noise = VfxDecalCombine(n1, n2, _NoiseBias.xy, _NoiseCombine, _NoiseRemap.xy) * _NoiseIntensity;
    float pattern = noise * main.r;
    if (_ColorMode < 0.5)
        s.albedo = lerp(_ColorA.rgb, _ColorB.rgb, smoothstep(0.0, _ColorRange, pattern));
    else if (_ColorMode < 1.5)
        s.albedo = main.rgb * noise * _Tint.rgb;
    else
        // Deliberately allow extrapolation for HDR patterns above one.
        s.albedo = lerp(_ColorA.rgb, _ColorB.rgb, pattern);
    s.albedo *= _IntensityAlpha.rgb * particleColor.rgb;
    float pulse = _UsePulse > 0.5 ? clamp(sin(time * _PulseFrequency), _PulseRange.x, _PulseRange.y) : 1.0;
    s.emission = (_EmissionSource > 0.5 ? s.albedo : pattern * _EmissionColor.rgb * particleColor.rgb) * pulse;
    float reveal = 1.0;
#if defined(VFX_KW_DECAL_REVEAL)
    float progress = _UseParticleReveal > 0.5 ? meshUV.z : _Conjuration;
    reveal = VfxDecalReveal(progress, SAMPLE_TEXTURE2D(_RevealMap, sampler_RevealMap, uv).r, _RevealSoftness);
#endif
    s.alpha = main.a * reveal * _Alpha * _IntensityAlpha.a * particleColor.a * _ProjectorFade;
    // In the original projector path emission has fade here, then coverage in blending.
    s.emission *= _ProjectorFade;
    s.normalTS = float3(0, 0, 1);
#if defined(VFX_KW_DECAL_NORMAL_MAP)
    s.normalTS = VfxDecalNormalStrength(UnpackNormal(SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, uv)), _NormalStrength);
    s.normalWeight = saturate(reveal * (1.0 - length(uv - 0.5) * 2.0) * _IntensityAlpha.a * _ProjectorFade);
#else
    // Source Conjuration still writes a constant (1,1,1) when its map toggle is off.
    // Explicitly enabled only by that recipe; neutral default keeps existing materials intact.
    if (_NormalFallbackMode > .5)
    {
        s.normalTS = float3(1,1,1);
        s.normalWeight = saturate(reveal * (1.0 - length(uv - 0.5) * 2.0) * _IntensityAlpha.a * _ProjectorFade);
    }
#endif
    return s;
}
#endif
