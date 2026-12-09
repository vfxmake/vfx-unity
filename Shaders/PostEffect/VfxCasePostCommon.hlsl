#ifndef VFX_POST_COMMON_INCLUDED
#define VFX_POST_COMMON_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

#if defined(VFX_KW_POST_SCENE_COLOR)
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"
#else
    TEXTURE2D(_FrameMap);
    SAMPLER(sampler_FrameMap);
#endif

struct Attributes
{
    float3 positionOS : POSITION;
    float3 uv : TEXCOORD0;
    float4 color : COLOR;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float3 uv : TEXCOORD0;
    float4 color : COLOR;
    UNITY_VERTEX_OUTPUT_STEREO
};

Varyings Vert(Attributes input)
{
    Varyings output;
    UNITY_SETUP_INSTANCE_ID(input);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
    output.positionCS = TransformObjectToHClip(input.positionOS);
    output.uv = input.uv;
    output.color = input.color;
    return output;
}

// The effect controls use the same bottom-left origin as the original mesh UV.
float2 CameraTextureUV(float2 uv)
{
    #if UNITY_UV_STARTS_AT_TOP
        uv.y = 1.0 - uv.y;
    #endif
    return uv;
}

float2 FrameUV(Varyings input)
{
    #if defined(VFX_KW_POST_SCENE_COLOR)
        return CameraTextureUV(GetNormalizedScreenSpaceUV(input.positionCS));
    #else
        return input.uv.xy;
    #endif
}

float EffectStrength(Varyings input)
{
    #if defined(VFX_KW_POST_SCENE_COLOR)
        return input.color.a * saturate(input.uv.z);
    #else
        return input.color.a;
    #endif
}

half4 PostColor(float3 color, Varyings input)
{
    #if defined(VFX_KW_POST_SCENE_COLOR)
        // Bloody packs its Custom1.x lifetime curve after UV0.xy.
        return half4(color, saturate(input.uv.z));
    #else
        return half4(color, 1.0);
    #endif
}

float3 SampleFrame(float2 uv)
{
    #if defined(VFX_KW_POST_SCENE_COLOR)
        return SampleSceneColor(CameraTextureUV(uv));
    #else
        return SAMPLE_TEXTURE2D(_FrameMap, sampler_FrameMap, uv).rgb;
    #endif
}

float3 SampleRadialPair(inout float2 uv, float2 offset)
{
    uv -= offset;
    float3 first = SampleFrame(uv);
    uv -= offset;
    return first + SampleFrame(uv);
}

#endif
