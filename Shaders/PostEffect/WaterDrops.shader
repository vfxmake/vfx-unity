Shader "Lordgame/PostEffect/Vignette/WaterDrops"
{
    Properties
    {
        _DistortionMaxMultiplier("Distortion Max Multiplier", Float) = 1.1
        [Space(33)][Header(Drips Texture)][Space(13)]_DripsMap("Drips Texture", 2D) = "white" {}
        _DripsHorizontalTiling("Drips Horizontal Tiling", Float) = 2
        [Space(33)][Header(Drips Mask)][Space(13)]_DripsMaskMap("Drips Mask Texture", 2D) = "white" {}
        _DripsSeparation("Drips Sepparation", Float) = 1
        _DripsSpeed("Drips Speed", Vector) = (0,-0.5,0,0)
        _DripsDirection("Drips Direction", Float) = 0
        [Space(33)][Header(Drops Texture)][Space(13)]_DropsMap("Drops Texture", 2D) = "white" {}
        _DropsSpawnRate("Drops Spawn Rate", Float) = 0.25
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

            TEXTURE2D(_DripsMaskMap); SAMPLER(sampler_DripsMaskMap);
            TEXTURE2D(_DripsMap); SAMPLER(sampler_DripsMap);
            TEXTURE2D(_DropsMap); SAMPLER(sampler_DropsMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _DripsSpeed;
                float _Cull;
                float _SrcBlend;
                float _DstBlend;
                float _ZTest;
                float _ZWrite;
                float _DistortionMaxMultiplier;
                float _DripsHorizontalTiling;
                float _DripsSeparation;
                float _DripsDirection;
                float _DropsSpawnRate;
            CBUFFER_END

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
                float aspect = (_ScreenParams.x / _ScreenParams.y) / 1.78;
                float4 drips = SAMPLE_TEXTURE2D(_DripsMap, sampler_DripsMap, uv * float2(aspect * _DripsHorizontalTiling, 1.0));
                float dripY = uv.y + drips.b * _DripsSeparation;
                float2 dripUV = float2(uv.x, lerp(1.0 - dripY, dripY, _DripsDirection)) + input.seed + _Time.y * _DripsSpeed;
                float dripMask = SAMPLE_TEXTURE2D(_DripsMaskMap, sampler_DripsMaskMap, dripUV).g * drips.a;

                float4 drops = SAMPLE_TEXTURE2D(_DropsMap, sampler_DropsMap, uv * float2(aspect, 1.0));
                float phase = frac(drops.b - _TimeParameters.x * _DropsSpawnRate);
                float dropMask = saturate((phase - 0.5) * 2.0) * drops.a;
                float alpha = saturate(max(dripMask, dropMask));
                float refraction = lerp(1.0, _DistortionMaxMultiplier, alpha * saturate(input.uv0.z));
                clip(alpha - 0.5);
                return half4(SampleSceneColor(SceneColorUV(input.screenPos) * refraction), alpha);
            }
            ENDHLSL
        }
    }
}
