Shader "Lordgame/PostEffect/Vignette/Poison"
{
    Properties
    {
        _OpacityMult("Opacity Mult", Float) = 10
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTOffset("LUT Offset", Float) = 0
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseUVScale("Noise UV Scale", Vector) = (4,1,0,0)
        _NoiseUVPanSpeed("Noise UV Pan Speed", Vector) = (0.002,0.1,0,0)
        _NoiseUVSwirl("Noise UV Swirl", Float) = 0.3
        _NoiseMaskPower("Noise Mask Power", Float) = 2.5
        _NoiseEdgeOffset("Noise Edge Offset", Float) = 0
        _NoiseOpacity("Noise Opacity", Float) = 0.25
        _SecondaryNoiseUVScale("Secondary Noise UV Scale", Vector) = (8,2,0,0)
        _SecondaryNoiseUVPanSpeed("Secondary Noise UV Pan Speed", Vector) = (0.01,0.2,0,0)
        _SecondaryNoiseUVSwirl("Secondary Noise UV Swirl", Float) = 0.3
        _SecondaryNoiseMaskPower("Secondary Noise Mask Power", Float) = 2
        _SecondaryNoiseEdgeOffset("Secondary Noise Edge Offset", Float) = 0
        [Space(33)][Header(Distortion)][Space(13)]_DistortionMap("Distortion Texture", 2D) = "white" {}
        _DistortionUVScale("Distortion UV Scale", Vector) = (2,0.1,0,0)
        _DistortionUVPanSpeed("Distortion UV Pan Speed", Vector) = (0.1,1,0,0)
        _DistortionUVSwirl("Distortion UV Swirl", Float) = 0.2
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
                float2 _DistortionUVPanSpeed;
                float2 _SecondaryNoiseUVPanSpeed;
                float2 _SecondaryNoiseUVScale;
                float2 _NoiseUVScale;
                float2 _NoiseUVPanSpeed;
                float2 _DistortionUVScale;
                float _LUTRange;
                float _SecondaryNoiseMaskPower;
                float _SecondaryNoiseEdgeOffset;
                float _SecondaryNoiseUVSwirl;
                float _NoiseOpacity;
                float _NoiseMaskPower;
                float _DistortionMultiply;
                float _Cull;
                float _LUTOffset;
                float _NoiseUVSwirl;
                float _NoiseEdgeOffset;
                float _LUTUVPanSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _DistortionUVSwirl;
                float _OpacityMult;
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
                float2 distortionUV = PolarUV(uv, _DistortionUVPanSpeed, _DistortionUVSwirl) * _DistortionUVScale + input.seed;
                float2 distortion = SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, distortionUV).rg * _DistortionMultiply;

                float2 noiseUV = PolarUV(uv, _NoiseUVPanSpeed, _NoiseUVSwirl) * _NoiseUVScale + input.seed;
                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, noiseUV + distortion).g;
                float edge = EdgeDistance(uv, _NoiseEdgeOffset);
                float haze = (1.0 - saturate(pow(1.0 - edge, _NoiseMaskPower))) * 0.2;
                float baseSmoke = saturate(saturate(edge * noise + haze) * _NoiseOpacity);

                float2 secondaryUV = PolarUV(uv, _SecondaryNoiseUVPanSpeed, _SecondaryNoiseUVSwirl) * _SecondaryNoiseUVScale + input.seed;
                float secondaryNoise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, secondaryUV + distortion).g;
                float secondaryEdge = EdgeDistance(uv, _SecondaryNoiseEdgeOffset);
                float secondarySmoke = saturate(secondaryNoise - saturate(pow(1.0 - secondaryEdge, _SecondaryNoiseMaskPower)));

                float intensity = input.uv0.z * lerp(baseSmoke, secondarySmoke, secondarySmoke);
                float3 color = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(intensity, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;
                float finalAlpha = saturate(intensity * _OpacityMult);
                clip(finalAlpha - 0.5);
                return half4(color, finalAlpha);
            }
            ENDHLSL
        }
    }
}
