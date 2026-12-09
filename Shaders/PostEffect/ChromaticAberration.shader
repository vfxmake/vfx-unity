Shader "Lordgame/PostEffect/ChromaticAberration"
{
    Properties
    {
        [NoScaleOffset] _FrameMap("RenderTex", 2D) = "white" {}
        [Toggle(VFX_KW_POST_SCENE_COLOR)] _UseSceneColor("Use Camera Opaque Texture", Float) = 0
        _AberrationCenter("色散中心点", Vector) = (0.5, 0.5, 0, 0)
        _AberrationIntensity("色散强度", Range(0, 18.8)) = 6.6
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

            CBUFFER_START(UnityPerMaterial)
                float4 _AberrationCenter;
                float _AberrationIntensity;
            CBUFFER_END

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = FrameUV(input);
                float2 offset = ((uv - _AberrationCenter.xy) * 0.01) * (_AberrationIntensity * EffectStrength(input));
                float2 inward = uv - offset;
                float red = SampleFrame(uv + offset).r;
                float green = SampleFrame(inward + offset).g;
                float blue = SampleFrame((inward - offset) + offset).b;
                return PostColor(float3(red, green, blue), input);
            }
            ENDHLSL
        }
    }

    CustomEditor "HSUrpShaderGUI"
}
