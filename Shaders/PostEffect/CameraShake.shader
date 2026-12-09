Shader "Lordgame/PostEffect/CameraShake"
{
    Properties
    {
        [NoScaleOffset] _FrameMap("RenderTex", 2D) = "white" {}
        [Toggle(VFX_KW_POST_SCENE_COLOR)] _UseSceneColor("Use Camera Opaque Texture", Float) = 0
        _ShakeUFrequency("U_频率", Range(0, 3)) = 1
        _ShakeVFrequency("V_频率", Range(0, 3)) = 2
        _ShakeUAmplitude("U_范围", Range(0, 0.2)) = 0.05
        _ShakeVAmplitude("V_范围", Range(0, 0.2)) = 0.05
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
                float _ShakeUFrequency;
                float _ShakeVFrequency;
                float _ShakeUAmplitude;
                float _ShakeVAmplitude;
            CBUFFER_END

            float Shake(float seed)
            {
                float random = frac(sin(dot(seed.xx, float2(12.9898, 78.233))) * 43758.5453);
                return lerp(-0.5, 0.5, random);
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float time = _TimeParameters.x;
                float2 offset = float2(Shake(_ShakeUFrequency * time) * _ShakeUAmplitude, Shake(time * _ShakeVFrequency) * _ShakeVAmplitude);
                return PostColor(SampleFrame(FrameUV(input) + offset * EffectStrength(input)), input);
            }
            ENDHLSL
        }
    }

    CustomEditor "HSUrpShaderGUI"
}
