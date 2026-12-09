Shader "Lordgame/PostEffect/Particle/Advanced"
{
    Properties
    {
        _EmissiveMult("Emissive Mult", Float) = 1
        [Space(13)][Header(Main Texture)][Space(33)]_MainTex("Main Texture", 2D) = "white" {}
        _Color("Tint", Color) = (1,1,1,0)
        _RealColor("Real Color", Float) = 0
        _UVPan("UV Pan", Vector) = (0,0,0,0)
        _UVScale("UV Scale", Vector) = (1,1,0,0)
        _ErosionSmoothness("Erosion Smoothness", Float) = 1
        [Space(33)][Header(Distortion Texture)][Space(33)]_DistortionMap("UVD Tex", 2D) = "white" {}
        _UVDPan("UVD Pan", Vector) = (0,0,0,0)
        _UVDScale("UVD Scale", Vector) = (1,1,0,0)
        _UVDLerp("UVD Lerp", Float) = 0
        [Space(33)][Header(Cutout)][Space(33)]_CutoutMap("Cutout Texture", 2D) = "white" {}
        _CutoutPower("Cutout Power", Float) = 1
        _CutoutMult("Cutout Mult", Float) = 1
        [Space(13)][Header(AR)][Space(13)]_Cull("Cull", Float) = 2
        _SrcBlend("Src", Float) = 5
        _DstBlend("Dst", Float) = 10
        _ZWrite("ZWrite", Float) = 0
        _ZTest("ZTest", Float) = 2
        _DepthFade("Depth Fade", Float) = 0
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
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
            TEXTURE2D(_DistortionMap); SAMPLER(sampler_DistortionMap);
            TEXTURE2D(_CutoutMap); SAMPLER(sampler_CutoutMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _CutoutMap_ST;
                float4 _Color;
                float2 _UVDPan;
                float2 _UVPan;
                float2 _UVScale;
                float2 _UVDScale;
                float _RealColor;
                float _CutoutMult;
                float _CutoutPower;
                float _ErosionSmoothness;
                float _Cull;
                float _EmissiveMult;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _UVDLerp;
                float _DepthFade;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS : POSITION;
                float2 uv0 : TEXCOORD0;
                float3 uv1 : TEXCOORD1;
                float4 color : COLOR;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv0 : TEXCOORD0;
                float seed : TEXCOORD1;
                float4 screenPos : TEXCOORD2;
                float4 color : COLOR;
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
                output.color = input.color;
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 noiseUV = input.uv0 * _UVDScale + _Time.y * _UVDPan;
                float2 distortion = (SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, noiseUV).rg - 0.5) * 2.0;
                float2 mainUV = input.uv0 * _UVScale + _Time.y * _UVPan + lerp(0.0, distortion, _UVDLerp);
                float4 main = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, mainUV);
                float4 cutout = SAMPLE_TEXTURE2D(_CutoutMap, sampler_CutoutMap, TRANSFORM_TEX(input.uv0, _CutoutMap));
                float4 coverage = saturate(input.color.a * saturate((main - input.seed) / _ErosionSmoothness)
                    * saturate(pow(cutout, _CutoutPower) * _CutoutMult));

                float3 projected = input.screenPos.xyz / input.screenPos.w;
                float deviceDepth = UNITY_NEAR_CLIP_VALUE >= 0 ? projected.z : projected.z * 0.5 + 0.5;
                float sceneDepth = LinearEyeDepth(SampleSceneDepth(projected.xy), _ZBufferParams);
                float particleDepth = LinearEyeDepth(deviceDepth, _ZBufferParams);
                float depthFade = saturate(abs((sceneDepth - particleDepth) / _DepthFade));

                float3 tint = input.color.rgb * _Color.rgb;
                float3 color = lerp(tint, tint * main.rgb * coverage.rgb, _RealColor) * _EmissiveMult;
                float finalAlpha = saturate(coverage.r * depthFade);
                clip(finalAlpha - 0.5);
                return half4(color, finalAlpha);
            }
            ENDHLSL
        }
    }
}
