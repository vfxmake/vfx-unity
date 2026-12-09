#ifndef VFX_VEFECTS_POST_EFFECT_INCLUDED
#define VFX_VEFECTS_POST_EFFECT_INCLUDED

float EdgeDistance(float2 uv, float offset)
{
    return (length(max(abs(uv - 0.5) - 0.075, 0.0)) + offset) * 1.5;
}

float VignetteMask(float edge, float power, float multiply, float enabled)
{
    float exponent = lerp(60.0, power, 1.0 - pow(1.0 - enabled, 3.0));
    return saturate(pow(edge, exponent) * multiply);
}

float2 PolarUV(float2 uv, float2 speed, float swirl)
{
    float2 centered = uv * 2.0 - 1.0;
    float radius = length(centered);
    float angle = frac(atan2(centered.x, centered.y) / TWO_PI);
    float2 panned = float2(angle, radius) + speed * _TimeParameters.x;
    return float2(panned.x + radius * swirl, panned.y);
}

float2 LutUV(float intensity, float range, float offset, float pan)
{
    float coordinate = _Time.y * pan + (intensity * range + offset);
    return coordinate.xx;
}

float2 SceneColorUV(float4 screenPosition)
{
    // Retain the original grab-space orientation before applying distortion.
    #if UNITY_UV_STARTS_AT_TOP
        const float scale = -1.0;
    #else
        const float scale = 1.0;
    #endif
    float center = screenPosition.w * 0.5;
    screenPosition.y = (screenPosition.y - center) * _ProjectionParams.x * scale + center;
    return screenPosition.xy / screenPosition.w;
}

float2 ReflectionUV(float3 positionWS, float3 normalWS, float2 mapNormal,
                    float normalWeight, float2 offset, float2 tile)
{
    float3 view = SafeNormalize(_WorldSpaceCameraPos.xyz - positionWS);
    float3 normal = lerp(normalize(normalWS), float3(mapNormal, 0.0), normalWeight);
    float3 reflected = reflect(view, normal);
    float2 angles = float2(atan2(reflected.z, reflected.x) + PI * 0.5, acos(reflected.y) + PI);
    return (angles * float2(0.1591549, -0.3183099) + offset) * tile;
}

float VerticalErosion(float uvY, float2 direction, float strength, float softness)
{
    // TEXCOORD1.xy controls the direction of the wipe.
    float ratio = direction.x / direction.y;
    float height = ratio > 0.5 ? uvY : (ratio < 0.5 ? 1.0 - uvY : 0.0);
    float edge = softness * strength + strength;
    return 1.0 - smoothstep(edge - softness, edge, height);
}

#endif
