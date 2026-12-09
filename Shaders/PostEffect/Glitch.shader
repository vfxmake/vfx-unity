Shader "Lordgame/PostEffect/Vignette/Glitch"
{
    Properties
    {
        _Opacity("Opacity", Float) = 1
        [Space(33)][Header(Glitch Texture)][Space(13)]_GlitchMap("Glitch Texture", 2D) = "white" {}
        _DisplacementTextureRandomFrequency("Displacement Texture Random Frequency", Float) = 0.12
        _DisplacementFrequency("Displacement Frequency", Float) = 0.25
        _DisplacementStrength("Displacement Strength", Float) = 0.01
        _ChromaticAberrationFrequency("Chromatic Aberation Frequency", Float) = 0.17
        _ChromaticAberrationMinimum("Chromatic Aberation Minimum", Float) = 0.1
        _ChromaticAberration("Chromatic Aberation", Float) = 0.5
        [Space(33)][Header(Use Mask)][Space(13)]_UseMask("Use Mask", Float) = 0
        _EdgeMaskPower("Edge Mask Power", Float) = 5
        _EdgeMaskMultiply("Edge Mask Multiply", Float) = 3
        _EdgeMaskOffset("Edge Mask Offset", Float) = 0
        [Space(13)][Header(AR)][Space(13)]_Cull("Cull", Float) = 2
        _SrcBlend("Src", Float) = 5
        _DstBlend("Dst", Float) = 10
        _ZWrite("ZWrite", Float) = 0
        _ZTest("ZTest", Float) = 2
    }

    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" "UniversalMaterialType"="Unlit" }

        Pass
        {
            Name "Forward"
            Tags { "LightMode"="UniversalForwardOnly" }
            Cull [_Cull]
            Blend [_SrcBlend] [_DstBlend], One OneMinusSrcAlpha
            ZWrite [_ZWrite]
            ZTest [_ZTest]

            HLSLPROGRAM
            #pragma target 3.5
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"
            #include "VefectsPosteffect.hlsl"

            TEXTURE2D(_GlitchMap); SAMPLER(sampler_GlitchMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _GlitchMap_ST;
                float _Cull;
                float _EdgeMaskMultiply;
                float _EdgeMaskPower;
                float _EdgeMaskOffset;
                float _ChromaticAberration;
                float _ChromaticAberrationMinimum;
                float _ChromaticAberrationFrequency;
                float _DisplacementStrength;
                float _DisplacementFrequency;
                float _DisplacementTextureRandomFrequency;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _UseMask;
                float _Opacity;
            CBUFFER_END

            float2 GlitchSeed(float seed, float frequency, float ySpeed)
            {
                float time = _TimeParameters.x * frequency;
                return seed + frac(float2(time, time * ySpeed));
            }

            struct Attributes
            {
                float3 positionOS : POSITION;
                float3 uv0 : TEXCOORD0;
                float3 uv1 : TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 uv0 : TEXCOORD0;
                float seed : TEXCOORD1;
                float4 screenPos : TEXCOORD2;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            Varyings Vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                output.positionCS = TransformObjectToHClip(input.positionOS);
                output.uv0 = input.uv0;
                output.seed = input.uv1.z;
                output.screenPos = ComputeScreenPos(output.positionCS);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = input.uv0.xy;
                float strength = saturate(input.uv0.z);
                float4 bands = SAMPLE_TEXTURE2D(_GlitchMap, sampler_GlitchMap, TRANSFORM_TEX(uv, _GlitchMap));
                float channel = SAMPLE_TEXTURE2D(_GlitchMap, sampler_GlitchMap,
                    GlitchSeed(input.seed, _DisplacementTextureRandomFrequency, 0.5)).b * 6.0;
                float band = lerp(bands.r, bands.g, saturate(channel));
                band = lerp(band, bands.b, saturate(channel - 1.0));
                band = lerp(band, bands.a, saturate(channel - 2.0));

                float displacement = saturate(input.uv0.z * saturate(band));
                float jitter = SAMPLE_TEXTURE2D(_GlitchMap, sampler_GlitchMap,
                    GlitchSeed(input.seed, _DisplacementFrequency, 0.5)).g;
                float shift = (displacement - 0.5) * 2.0 * jitter * (_DisplacementStrength * strength);
                float split = SAMPLE_TEXTURE2D(_GlitchMap, sampler_GlitchMap,
                    GlitchSeed(input.seed, _ChromaticAberrationFrequency, 0.75)).r;
                float chroma = (split + _ChromaticAberrationMinimum) * (strength * _ChromaticAberration) * 0.05;

                float2 screenUV = SceneColorUV(input.screenPos);
                float3 glitch = float3(SampleSceneColor(screenUV + shift).r,
                    SampleSceneColor((screenUV + chroma) + shift).g,
                    SampleSceneColor((screenUV - chroma) + shift).b);
                float edge = saturate(saturate(pow(EdgeDistance(uv, _EdgeMaskOffset), _EdgeMaskPower)) * _EdgeMaskMultiply);
                float3 masked = lerp(SampleSceneColor(screenUV), glitch, edge);
                float finalAlpha = _Opacity;
                clip(finalAlpha - 0.5);
                return half4(lerp(glitch, masked, _UseMask), finalAlpha);
            }
            ENDHLSL
        }
    }
}
