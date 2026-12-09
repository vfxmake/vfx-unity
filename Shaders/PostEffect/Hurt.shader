Shader "Lordgame/PostEffect/Vignette/Hurt"
{
    Properties
    {
        [Space(33)][Header(Blood)][Space(13)]_BloodMap("Blood Texture", 2D) = "white" {}
        _Color("Color", Color) = (0.6705883,0,0,0)
        _BloodDropsAlphaMultiply("Blood Drops Alpha Multiply", Float) = 0.5
        _EdgesOffset("Edges Offset", Float) = 0
        [Space(33)][Header(Veins)][Space(13)]_VeinsMap("Veins Texture", 2D) = "white" {}
        _VeinsUVScale("Veins UV Scale", Vector) = (3,1,0,0)
        _VeinsUVPanSpeed("Veins UV Pan Speed", Vector) = (0,0,0,0)
        _VeinsUVSwirl("Veins UV Swirl", Float) = 0
        _VeinsMinimum("Veins Minimum", Float) = 1
        _VeinsOffset("Veins Offset", Vector) = (0,0,0,0)
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _HeartbeatStrength("Heartbeat Strength", Float) = 1
        _HeartbeatSpeed("Heartbeat Speed", Float) = 1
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

            TEXTURE2D(_BloodMap); SAMPLER(sampler_BloodMap);
            TEXTURE2D(_VeinsMap); SAMPLER(sampler_VeinsMap);
            TEXTURE2D(_LUTMap); SAMPLER(sampler_LUTMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _BloodMap_ST;
                float4 _Color;
                float2 _VeinsUVScale;
                float2 _VeinsUVPanSpeed;
                float2 _VeinsOffset;
                float _Cull;
                float _SrcBlend;
                float _DstBlend;
                float _ZTest;
                float _ZWrite;
                float _VeinsUVSwirl;
                float _EdgesOffset;
                float _HeartbeatSpeed;
                float _HeartbeatStrength;
                float _VeinsMinimum;
                float _BloodDropsAlphaMultiply;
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
                float strength = saturate(input.uv0.z);
                float blood = SAMPLE_TEXTURE2D(_BloodMap, sampler_BloodMap, TRANSFORM_TEX(uv, _BloodMap)).a;
                // The original blood layer samples a shifted copy of the opaque background.
                float shift = lerp(1.0, lerp(1.0, 3.0, strength), blood);
                float3 scene = SampleSceneColor(SceneColorUV(input.screenPos) + shift);

                float2 veinsUV = PolarUV(uv, _VeinsUVPanSpeed, _VeinsUVSwirl) * _VeinsUVScale;
                float edge = veinsUV.y + _EdgesOffset;
                float veins = SAMPLE_TEXTURE2D(_VeinsMap, sampler_VeinsMap, veinsUV + _VeinsOffset + input.seed).g;
                float beat = frac(_TimeParameters.x * _HeartbeatSpeed);
                float pulse = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, beat.xx).r * _HeartbeatStrength + _VeinsMinimum;
                float veinAlpha = saturate((edge + veins * saturate(edge)) * pulse);
                float alpha = max(veinAlpha, saturate(blood * _BloodDropsAlphaMultiply)) * strength;
                clip(alpha - 0.5);
                return half4(scene * _Color.rgb, alpha);
            }
            ENDHLSL
        }
    }
}
