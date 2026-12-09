#ifndef VFX_DEVICE_DEPTH_FADE_INCLUDED
#define VFX_DEVICE_DEPTH_FADE_INCLUDED

// Raw device-depth mode only. The original linear Soft helper remains unchanged.
// Caller supplies existing screen UV; the sampling macro handles stereo transforms.
// Valid inputs: finite distanceMultiplier and positive fadeMax (no hidden epsilon).
float VfxDeviceDepthFade(float2 ndc, float4 screenPosition, float distanceMultiplier, float fadeMax)
{
    float sceneRaw = SHADERGRAPH_SAMPLE_SCENE_DEPTH(ndc);
    float particleRaw = screenPosition.z / screenPosition.w;
#if UNITY_REVERSED_Z
    float difference = particleRaw - sceneRaw;
#else
    // Match hardware depth texture [0,1], including clip-depth [-1,1] backends.
    particleRaw = (particleRaw - UNITY_NEAR_CLIP_VALUE) / (1.0 - UNITY_NEAR_CLIP_VALUE);
    float difference = sceneRaw - particleRaw;
#endif
    return saturate((difference * distanceMultiplier) / fadeMax);
}

#endif
