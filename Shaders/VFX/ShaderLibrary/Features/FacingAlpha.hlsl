#ifndef VFX_FACING_ALPHA_INCLUDED
#define VFX_FACING_ALPHA_INCLUDED

// Valid inputs: finite nonzero normal/view, unequal linear endpoints, power > 0, strength >= 0.
// Reuse the pipeline view direction, including its orthographic-camera handling.
float VfxFacingAlpha(float3 normalWS, float3 viewDirectionWS, float faceSign)
{
    float3 normal = normalize(normalWS);
    float3 view = normalize(viewDirectionWS);
    // FaceSign is front=1/back=0. abs(dot) is not equivalent for arbitrary mesh normals.
    UNITY_BRANCH if (_FacingAlphaFlipBackface > 0.5 && faceSign <= 0.0)
        normal = -normal;
    float facing = saturate(dot(normal, view));
    float mask;
    UNITY_BRANCH if (_FacingAlphaMode > 0.5)
        mask = saturate(pow(1.0 - facing, _FacingAlphaParams.z) * _FacingAlphaParams.w);
    else
        mask = saturate((facing - _FacingAlphaParams.x) / (_FacingAlphaParams.y - _FacingAlphaParams.x));
    UNITY_BRANCH if (_FacingAlphaInvert > 0.5)
        mask = 1.0 - mask;
    return mask;
}

#endif
