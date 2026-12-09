CBUFFER_START(UnityPerMaterial)
float _Desaturate;
float _SoftParticlesFadeDistance;
float4 _AlphaOverrideMap_TexelSize;
float4 _AlphaOverrideMap_ST;
float4 _AlphaOverrideChannel;
float2 _AlphaOverrideUVPanSpeed;
float4 _DetailNoiseMap_TexelSize;
float4 _DetailNoiseMap_ST;
float2 _DetailNoiseUVPanSpeed;
float4 _DetailMultiplyChannel;
float _MultiplyNoiseDesaturation;
float4 _DetailAdditiveChannel;
float4 _DetailDissolveChannel;
float4 _DetailVertexOffsetChannel;
float _FresnelPower;
float _FresnelScale;
float4 _FresnelColor;
half2 _DissolveFadeRange;
float _AlphaClipThreshold;
float _CubemapRotation;
float3 _RotationAxis;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_AlphaOverrideMap);
SAMPLER(sampler_AlphaOverrideMap);
TEXTURE2D(_DetailNoiseMap);
SAMPLER(sampler_DetailNoiseMap);
TEXTURECUBE(_Cubemap);
SAMPLER(sampler_Cubemap);
#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif
#include "../Features/VfxChannels.hlsl"
#include "../Features/SoftParticles.hlsl"
#include "../Features/UberCommon.hlsl"

void VfxRotateAboutAxis(float3 In, float3 Axis, float Rotation, out float3 Out)
{
    Rotation = radians(Rotation);
    float s = sin(Rotation);
    float c = cos(Rotation);
    float one_minus_c = 1.0 - c;
    Axis = normalize(Axis);
    float3x3 rot_mat = { one_minus_c * Axis.x * Axis.x + c,            one_minus_c * Axis.x * Axis.y - Axis.z * s,     one_minus_c * Axis.z * Axis.x + Axis.y * s,
    one_minus_c * Axis.x * Axis.y + Axis.z * s,   one_minus_c * Axis.y * Axis.y + c,              one_minus_c * Axis.y * Axis.z - Axis.x * s,
    one_minus_c * Axis.z * Axis.x - Axis.y * s,   one_minus_c * Axis.y * Axis.z + Axis.x * s,     one_minus_c * Axis.z * Axis.z + c
    };
    Out = mul(rot_mat,  In);
}

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    return ApplyUberVertexOffset(input);
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
    SurfaceDescription surface = (SurfaceDescription)0;
    float time = input.TimeParameters.x;
    float2 detailUV = (input.uv0.xy + time * _DetailNoiseUVPanSpeed) * _DetailNoiseMap_ST.xy + _DetailNoiseMap_ST.zw;
    float4 detail = SAMPLE_TEXTURE2D(_DetailNoiseMap, sampler_DetailNoiseMap, detailUV);
    float erosion = VfxErosion(input.uv0.w, VfxClampedChannels(detail, _DetailDissolveChannel), _DissolveFadeRange);
    float2 alphaUV = (input.uv0.xy + time * _AlphaOverrideUVPanSpeed) * _AlphaOverrideMap_ST.xy + _AlphaOverrideMap_ST.zw;

    float alpha = VfxAddChannels(SAMPLE_TEXTURE2D(_AlphaOverrideMap, sampler_AlphaOverrideMap, alphaUV), _AlphaOverrideChannel);
    float3 rotatedView;
    VfxRotateAboutAxis(input.WorldSpaceViewDirection, _RotationAxis, _CubemapRotation * time, rotatedView);
    float3 cube = SAMPLE_TEXTURECUBE_LOD(_Cubemap, sampler_Cubemap, reflect(-rotatedView, rotatedView), 0).rgb;
    float3 color = VfxDesaturate(cube, _Desaturate);

#if defined(_UseSoftParticles)
    alpha *= VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    surface.Alpha = (erosion * alpha) * input.VertexColor.a;
    surface.AlphaClipThreshold = _AlphaClipThreshold;

    float4 weights = _DetailMultiplyChannel;
    if ((weights.r + weights.g) + (weights.b + weights.a) > 0)
        color *= VfxDesaturate((detail * weights).rgb, _MultiplyNoiseDesaturation);
    color += (detail * _DetailAdditiveChannel).rgb;
    color = (color * input.VertexColor.rgb) * (input.uv0.z + 1.0);
#if defined(_UseFresnel)
    if (input.FaceSign > 0)
    {
        float rim = VfxFresnel(input.WorldSpaceNormal, input.WorldSpaceViewDirection, _FresnelPower);
        color = lerp(color, VfxHDRColor(_FresnelColor), rim * _FresnelScale) * surface.Alpha;
    }
#endif
    surface.BaseColor = color;
    return surface;
}
