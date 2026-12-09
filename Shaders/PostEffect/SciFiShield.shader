Shader "Lordgame/PostEffect/Vignette/SciFiShield"
{
    Properties
    {
        _ShieldEmissive("Shield Emissive", Float) = 2
        _OpacityMultiply("Opacity Multiply", Float) = 1
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        _LUTOffset("LUT Offset", Float) = 0
        [Space(33)][Header(Shield)][Space(13)]_ShieldMap("Shield Texture", 2D) = "white" {}
        _ShieldUVScale("Shield UV Scale", Vector) = (14,10,0,0)
        _ShieldUVScaleUniform("Shield UV Scale Uniform", Float) = 1
        _ShieldPatternMultiply("Shield Pattern Multiply", Float) = 3.5
        _EdgeMaskPower("Edge Mask Power", Float) = 7
        _EdgeMaskMultiply("Edge Mask Multiply", Float) = 3
        _EdgeMaskAdd("Edge Mask Add", Float) = -0.1
        _EdgeOffset("Edge Offset", Float) = 0
        _BGGlowStrength("BG Glow Strength", Float) = 0.2
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseUVScale("Noise UV Scale", Vector) = (4,1,0,0)
        _NoiseUVPanSpeed("Noise UV Pan Speed", Vector) = (0.03,1,0,0)
        _NoiseUVSwirl("Noise UV Swirl", Float) = 0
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
            #include "VefectsPosteffect.hlsl"

            TEXTURE2D(_LUTMap); SAMPLER(sampler_LUTMap);
            TEXTURE2D(_ShieldMap); SAMPLER(sampler_ShieldMap);
            TEXTURE2D(_NoiseMap); SAMPLER(sampler_NoiseMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _ShieldUVScale;
                float2 _NoiseUVScale;
                float2 _NoiseUVPanSpeed;
                float _Cull;
                float _LUTOffset;
                float _LUTRange;
                float _BGGlowStrength;
                float _EdgeMaskAdd;
                float _EdgeMaskMultiply;
                float _EdgeMaskPower;
                float _EdgeOffset;
                float _NoiseUVSwirl;
                float _ShieldEmissive;
                float _ShieldUVScaleUniform;
                float _LUTUVPanSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _ShieldPatternMultiply;
                float _OpacityMultiply;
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
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                float2 uv = input.uv0.xy;
                float aspect = (_ScreenParams.x / _ScreenParams.y) / 1.78;
                float2 shieldScale = float2(aspect * _ShieldUVScale.x, _ShieldUVScale.y) * _ShieldUVScaleUniform;
                float2 shieldUV = (uv + input.seed) * shieldScale;
                float2 noiseUV = PolarUV(uv, _NoiseUVPanSpeed, _NoiseUVSwirl) * _NoiseUVScale + input.seed;
                float shield = SAMPLE_TEXTURE2D(_ShieldMap, sampler_ShieldMap, shieldUV).g;
                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, noiseUV).g;

                float edge = saturate(pow(EdgeDistance(uv, _EdgeOffset), _EdgeMaskPower));
                float mask = saturate(saturate(edge * _EdgeMaskMultiply) + _EdgeMaskAdd);
                float intensity = saturate(max((shield * noise) * _ShieldPatternMultiply * mask, saturate(edge * _BGGlowStrength)));
                float3 color = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(intensity, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;
                float finalAlpha = saturate(saturate(input.uv0.z) * intensity * _OpacityMultiply);
                clip(finalAlpha - 0.5);
                return half4(color * _ShieldEmissive, finalAlpha);
            }
            ENDHLSL
        }
    }
}
