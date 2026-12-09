#ifndef VFX_PBR_COMMON_INCLUDED
#define VFX_PBR_COMMON_INCLUDED

float3 VfxNormalStrength(float3 normalTS, float strength)
{
    return float3(normalTS.xy * strength, lerp(1.0, normalTS.z, saturate(strength)));
}

void VfxApplyORM(inout SurfaceDescription surface, float3 orm, float occlusionScale, float smoothnessScale, float metallicScale)
{
    surface.Occlusion = abs(occlusionScale * orm.r);
    surface.Smoothness = saturate(1.0 - orm.g) * smoothnessScale;
    surface.Metallic = orm.b * metallicScale;
}

#endif
