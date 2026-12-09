Shader "Lordgame/PostEffect/BlackWhiteFlash"
{
    Properties
    {
        [NoScaleOffset] _FrameMap("RenderTex", 2D) = "white" {}
        [Toggle(VFX_KW_POST_SCENE_COLOR)] _UseSceneColor("Use Camera Opaque Texture", Float) = 0
        _FlashThreshold("黑白范围", Range(0, 1)) = 0.5
        _FlashTransition("黑白过渡", Range(0, 0.2)) = 0
        _ShineBackgroundBlend("ShineBG_Lerp", Range(0, 1)) = 0.5
        _ShineMap("Shine_Tex", 2D) = "white" {}
        _ShineCenter("Shine_Center", Vector) = (0.5, 0.5, 0.1, 5)
        _ShineUVPower("Shine_UV_Pow", Vector) = (-1, 0.5, 1, 0)
        _ShineMask("ShineMask", 2D) = "black" {}
        _RadialBlur("RadialBlur", Range(-6.6, 6.6)) = 1.88
        [HideInInspector] _QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector] _QueueControl("_QueueControl", Float) = -1
    }

    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" "UniversalMaterialType"="Unlit" }

        Pass
        {
            Name "Universal Forward"
            Tags { "LightMode"="UniversalForwardOnly" }
            Cull Off
            Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZTest LEqual
            ZWrite Off

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_instancing
            #pragma shader_feature_local_fragment _ VFX_KW_POST_SCENE_COLOR

            #include "VfxCasePostCommon.hlsl"

            TEXTURE2D(_ShineMap);
            SAMPLER(sampler_ShineMap);
            TEXTURE2D(_ShineMask);
            SAMPLER(sampler_ShineMask);

            CBUFFER_START(UnityPerMaterial)
                float4 _ShineMap_ST;
                float4 _ShineMask_ST;
                float4 _ShineCenter;
                float4 _ShineUVPower;
                float _FlashThreshold;
                float _FlashTransition;
                float _ShineBackgroundBlend;
                float _RadialBlur;
            CBUFFER_END

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = FrameUV(input);
                float2 delta = uv - _ShineCenter.xy;
                float2 offset = (delta * 0.01) * _RadialBlur;
                float2 sampleUV = uv;
                float3 pair1 = SampleRadialPair(sampleUV, offset);
                float3 pair2 = SampleRadialPair(sampleUV, offset);
                float3 pair3 = SampleRadialPair(sampleUV, offset);
                float3 pair4 = SampleRadialPair(sampleUV, offset);
                float3 blurred = ((pair1 + pair2) + (pair3 + pair4)) / 8.0;
                float luma = dot(blurred, float3(0.2126729, 0.7151522, 0.0721750));

                float2 polar = float2(length(delta) * 2.0 * _ShineCenter.z,
                    atan2(delta.x, delta.y) / 6.28 * _ShineCenter.w);
                float2 shineUV = polar + _TimeParameters.x * _ShineUVPower.xy;
                float shine = SAMPLE_TEXTURE2D(_ShineMap, sampler_ShineMap, TRANSFORM_TEX(shineUV, _ShineMap)).r;
                float mask = SAMPLE_TEXTURE2D(_ShineMask, sampler_ShineMask, TRANSFORM_TEX(uv, _ShineMask)).r;
                float intensity = lerp(luma, pow(abs(shine), _ShineUVPower.z) + mask, _ShineBackgroundBlend);
                float threshold = smoothstep(_FlashThreshold, _FlashThreshold + _FlashTransition, intensity);
                float inverted = lerp(threshold, 1.0 - threshold, input.color.a);
                return PostColor(inverted * input.color.rgb, input);
            }
            ENDHLSL
        }
    }

    CustomEditor "HSUrpShaderGUI"
}
