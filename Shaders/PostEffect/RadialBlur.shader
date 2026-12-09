Shader "Lordgame/PostEffect/RadialBlur"
{
    Properties
    {
        [NoScaleOffset] _FrameMap("RenderTex", 2D) = "white" {}
        [Toggle(VFX_KW_POST_SCENE_COLOR)] _UseSceneColor("Use Camera Opaque Texture", Float) = 0
        _BlurCenter("模糊中心点", Vector) = (0.5, 0.5, 0, 0)
        _BlurIntensity("模糊强度", Range(-6.6, 6.6)) = 1.88
        [ToggleUI] _MoreBlur("MoreBlur", Float) = 1
        [HideInInspector] _CastShadows("_CastShadows", Float) = 0
        [HideInInspector] _Surface("_Surface", Float) = 1
        [HideInInspector] _Blend("_Blend", Float) = 0
        [HideInInspector] _AlphaClip("_AlphaClip", Float) = 0
        [HideInInspector] _SrcBlend("_SrcBlend", Float) = 1
        [HideInInspector] _DstBlend("_DstBlend", Float) = 0
        [HideInInspector][ToggleUI] _ZWrite("_ZWrite", Float) = 0
        [HideInInspector] _ZWriteControl("_ZWriteControl", Float) = 2
        [HideInInspector] _ZTest("_ZTest", Float) = 4
        [HideInInspector] _Cull("_Cull", Float) = 0
        [HideInInspector] _AlphaToMask("_AlphaToMask", Float) = 0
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
            Cull [_Cull]
            Blend [_SrcBlend] [_DstBlend]
            ZTest [_ZTest]
            ZWrite [_ZWrite]
            AlphaToMask [_AlphaToMask]

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_instancing
            #pragma shader_feature_local_fragment _ VFX_KW_POST_SCENE_COLOR

            #include "VfxCasePostCommon.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _BlurCenter;
                float _BlurIntensity;
                float _MoreBlur;
            CBUFFER_END

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = FrameUV(input);
                float2 offset = ((uv - _BlurCenter.xy) * 0.01) * (_BlurIntensity * EffectStrength(input));
                float3 pair1 = SampleRadialPair(uv, offset);
                float3 pair2 = SampleRadialPair(uv, offset);
                float3 pair3 = SampleRadialPair(uv, offset);
                float3 sum = (pair1 + pair2) + pair3;
                if (_MoreBlur == 0.0)
                    return PostColor(sum / 6.0, input);

                float3 pair4 = SampleRadialPair(uv, offset);
                float3 pair5 = SampleRadialPair(uv, offset);
                // The last two graph taps share the same UV.
                float3 last = SampleFrame(uv - offset);
                sum += pair4 + (pair5 + (last + last));
                return PostColor(sum / 12.0, input);
            }
            ENDHLSL
        }
    }

    CustomEditor "HSUrpShaderGUI"
}
