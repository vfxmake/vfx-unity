#ifndef VFX_TEXTURE_RAMP_INCLUDED
#define VFX_TEXTURE_RAMP_INCLUDED

TEXTURE2D(_TextureRampMap);
SAMPLER(sampler_TextureRampMap);

float3 VfxTextureRampColor(float3 baseColor, float3 vertexColor, float brightness)
{
    // Vertex RGB influences the lookup; do not multiply it into the sampled RGB again.
    // Keep HDR luminance unclamped until after remapping to the lookup coordinate.
    float luminance = dot(baseColor * vertexColor, float3(0.2989, 0.587, 0.114));

    // _TextureRampRemap.x: lookup U when luminance is 0 (dark).
    // _TextureRampRemap.y: lookup U when luminance is 1 (light).
    // _TextureRampRemap.z: minimum allowed U after remapping.
    // _TextureRampRemap.w: maximum allowed U after remapping (must be >= z).
    float u = lerp(_TextureRampRemap.x, _TextureRampRemap.y, luminance);
    u = clamp(u, _TextureRampRemap.z, _TextureRampRemap.w);

    // One-row color ramp: use the texture's sampler/import settings, ignore its alpha.
    // Final coverage remains entirely in the existing Uber alpha calculation.
    return SAMPLE_TEXTURE2D(_TextureRampMap, sampler_TextureRampMap, float2(u, 0.5)).rgb * brightness;
}

#endif
