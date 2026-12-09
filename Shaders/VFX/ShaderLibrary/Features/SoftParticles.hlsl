#ifndef VFX_SOFT_PARTICLES_INCLUDED
#define VFX_SOFT_PARTICLES_INCLUDED

float VfxSoftParticleFade(float2 ndc, float4 screenPosition, float fadeDistance)
{
    float rawDepth = SHADERGRAPH_SAMPLE_SCENE_DEPTH(ndc);
    float sceneDepth = unity_OrthoParams.w == 1.0
        ? LinearEyeDepth(ComputeWorldSpacePosition(ndc, rawDepth, UNITY_MATRIX_I_VP), UNITY_MATRIX_V)
        : LinearEyeDepth(rawDepth, _ZBufferParams);
    float particleDepth = rcp(_ZBufferParams.z * (screenPosition.z / screenPosition.w) + _ZBufferParams.w);
    return saturate((sceneDepth - particleDepth) / max(0.0, fadeDistance));
}

#endif
