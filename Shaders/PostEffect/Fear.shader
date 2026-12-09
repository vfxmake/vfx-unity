Shader "Lordgame/PostEffect/Vignette/Fear"
{
    Properties
    {
        _EmissionMultiply("Emission Multiply", Float) = 3
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTSSSmoothness("LUT SS Smoothness", Float) = 1
        _LUTRange("LUT Range", Float) = 1
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        _LUTOffset("LUT Offset", Float) = 0
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _EdgeMaskPower("Edge Mask Power", Float) = 1
        _EdgeMaskMultiply("Edge Mask Multiply", Float) = 1
        _OpacityMultiply("Opacity Multiply", Float) = 1
        _OpacitySSSmoothness("Opacity SS Smoothness", Float) = 0.25
        [Space(33)][Header(Distortion)][Space(13)]_DistortionMap("Distortion Texture", 2D) = "white" {}
        _DistortionUVScale("Distortion UV Scale", Vector) = (2,0.1,0,0)
        _DistortionUVPanSpeed("Distortion UV Pan Speed", Vector) = (0.1,1,0,0)
        _DistortionUVSwirl("Distortion UV Swirl", Float) = 0.3
        _NoiseUVScale("Noise UV Scale", Vector) = (1,0.1,0,0)
        _NoiseUVPanSpeed("Noise UV Pan Speed", Vector) = (0.1,1.5,0,0)
        _NoiseUVSwirl("Noise UV Swirl", Float) = 0.3
        _DistortionMultiply("Distortion Multiply", Float) = 0.1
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
            TEXTURE2D(_NoiseMap); SAMPLER(sampler_NoiseMap);
            TEXTURE2D(_DistortionMap); SAMPLER(sampler_DistortionMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _DistortionUVScale;
                float2 _NoiseUVScale;
                float2 _NoiseUVPanSpeed;
                float2 _DistortionUVPanSpeed;
                float _EmissionMultiply;
                float _LUTOffset;
                float _LUTRange;
                float _EdgeMaskMultiply;
                float _EdgeMaskPower;
                float _DistortionMultiply;
                float _DistortionUVSwirl;
                float _Cull;
                float _NoiseUVSwirl;
                float _LUTSSSmoothness;
                float _LUTUVPanSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _OpacitySSSmoothness;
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
                float2 noiseUV = PolarUV(uv, _NoiseUVPanSpeed, _NoiseUVSwirl) * _NoiseUVScale + input.seed;
                float2 distortionUV = PolarUV(uv, _DistortionUVPanSpeed, _DistortionUVSwirl) * _DistortionUVScale + input.seed;
                float2 distortion = SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, distortionUV).rg * _DistortionMultiply;
                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, noiseUV + distortion).g;
                float edge = pow(EdgeDistance(uv, 0.0), _EdgeMaskPower) * _EdgeMaskMultiply;
                float intensity = saturate(noise * edge);

                float threshold = 1.0 - input.uv0.z;
                float gradient = saturate(smoothstep(threshold, threshold + _LUTSSSmoothness, intensity));
                float alpha = saturate(smoothstep(threshold, threshold + _OpacitySSSmoothness, intensity));
                float3 color = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(gradient, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;
                float finalAlpha = saturate(alpha * saturate(input.uv0.z * _OpacityMultiply));
                clip(finalAlpha - 0.5);
                return half4(color * _EmissionMultiply, finalAlpha);
            }
            ENDHLSL
        }
    }
}
