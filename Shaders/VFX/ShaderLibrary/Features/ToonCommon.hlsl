#ifndef VFX_TOON_COMMON_INCLUDED
#define VFX_TOON_COMMON_INCLUDED

#include "UberCommon.hlsl"
#include "PBRCommon.hlsl"

SurfaceDescription VfxToonSurface(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float2 uv = input.uv0.xy;
    float4 albedo = SAMPLE_TEXTURE2D(_BaseColorMap, sampler_BaseColorMap, uv);
    float3 baseColor = VfxHDRColor(_BaseColorTint) * albedo.rgb;
    float rim = step(1.0 - _RimLightSize,
        VfxFresnel(input.WorldSpaceNormal, input.WorldSpaceViewDirection, _RimLightPower));
    float3 rimColor = VfxHDRColor(_RimLightColor) * rim;
    float3 matcapDirection = input.ViewSpaceNormal;

#if !defined(VFX_EFFECT_TOON_SIMPLE)
    float3 orm = SAMPLE_TEXTURE2D(_OcclusionRoughnessMetallicMap, sampler_OcclusionRoughnessMetallicMap, uv).rgb;
    baseColor *= abs(_OcclusionScale * orm.r);
    float3 normalTS = UnpackNormal(SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv));
    matcapDirection = reflect(matcapDirection, VfxNormalStrength(normalTS, _NormalScale));
#endif

    float2 matcapUV = matcapDirection.xy * 0.5 + 0.5;
    float3 matcap = SAMPLE_TEXTURE2D(_ToonMatcapMap, sampler_ToonMatcapMap, matcapUV).rgb;
    float3 toonLight = matcap * baseColor * _ToonMatcapIntensity;
#if defined(_UseAlphaBlendedRimLight)
    float3 rimmedBase = lerp(baseColor, rimColor, rim);
#else
    float3 rimmedBase = rimColor * baseColor + baseColor;
#endif
#if !defined(VFX_EFFECT_TOON_SIMPLE)
    float3 metallicMatcap = SAMPLE_TEXTURE2D(_MetallicMatcap, sampler_MetallicMatcap, matcapUV).rgb;
    float3 smoothnessMatcap = SAMPLE_TEXTURE2D(_SmoothnessMatcap, sampler_SmoothnessMatcap, matcapUV).rgb;
    float3 metal = _MetalColor.rgb * (metallicMatcap * (orm.b * _MetallicScale));
    float3 smooth = baseColor * (smoothnessMatcap * (saturate(1.0 - orm.g) * _SmoothnessScale));
    surface.BaseColor = toonLight + ((rimmedBase + metal) + smooth);
#else
    surface.BaseColor = rimmedBase + toonLight;
#endif
    surface.Alpha = albedo.a;
    surface.AlphaClipThreshold = _AlphaClipping;
    return surface;
}
#endif
