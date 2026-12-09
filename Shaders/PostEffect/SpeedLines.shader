Shader "Lordgame/PostEffect/Vignette/SpeedLines"
{
    Properties
    {
        _OpacityMultiply("Opacity Multiply", Float) = 1
        [Space(33)][Header(Lines)][Space(13)]_LinesMap("Lines Texture", 2D) = "white" {}
        [Space(33)][Header(Distortion)][Space(13)]_DistortionMap("Distortion Texture", 2D) = "white" {}
        _DistortionUVScale("Distortion UV Scale", Vector) = (2,0.1,0,0)
        _DistortionUVPanSpeed("Distortion UV Pan Speed", Vector) = (0.1,1,0,0)
        _DistortionUVSwirl("Distortion UV Swirl", Float) = 0
        _Lines01UVScale("Lines 01 UV Scale", Vector) = (1,1,0,0)
        _Lines02UVScale("Lines 02 UV Scale", Vector) = (1,1,0,0)
        _Lines02UVPanSpeed("Lines 02 UV Pan Speed", Vector) = (0.1,-2,0,0)
        _Lines01UVPanSpeed("Lines 01 UV Pan Speed", Vector) = (0,0,0,0)
        _Lines01UVSwirl("Lines 01 UV Swirl", Float) = 0
        _Lines02UVSwirl("Lines 02 UV Swirl", Float) = 0
        _DistortionMultiply("Distortion Multiply", Float) = 0
        [Space(13)][Header(AR)][Space(13)]_Cull("Cull", Float) = 2
        _SrcBlend("Src", Float) = 5
        _DstBlend("Dst", Float) = 10
        _ZWrite("ZWrite", Float) = 0
        _Color("Color", Color) = (1,1,1,0)
        _PrimaryLinesUVOffset("Vector 4", Vector) = (0,0.5,0,0)
        _ZTest("ZTest", Float) = 2
        _MaskPower("Mask Power", Float) = 3
        _LinesMultiply("Lines Multiply", Float) = 20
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

            TEXTURE2D(_LinesMap); SAMPLER(sampler_LinesMap);
            TEXTURE2D(_DistortionMap); SAMPLER(sampler_DistortionMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _Color;
                float2 _PrimaryLinesUVOffset;
                float2 _Lines02UVPanSpeed;
                float2 _Lines02UVScale;
                float2 _Lines01UVScale;
                float2 _Lines01UVPanSpeed;
                float2 _DistortionUVScale;
                float2 _DistortionUVPanSpeed;
                float _MaskPower;
                float _Lines02UVSwirl;
                float _DistortionMultiply;
                float _DistortionUVSwirl;
                float _Cull;
                float _Lines01UVSwirl;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _LinesMultiply;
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
                float2 radial1 = PolarUV(uv, _Lines01UVPanSpeed, _Lines01UVSwirl) * _Lines01UVScale;
                float2 radial2 = PolarUV(uv, _Lines02UVPanSpeed, _Lines02UVSwirl) * _Lines02UVScale;
                float2 distortionUV = PolarUV(uv, _DistortionUVPanSpeed, _DistortionUVSwirl) * _DistortionUVScale + input.seed;
                float2 distortion = SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, distortionUV).rg * _DistortionMultiply;

                float2 linesUV1 = (1.0 - radial1) + _PrimaryLinesUVOffset + distortion;
                float2 linesUV2 = (1.0 - radial2) + distortion + input.seed;
                float lines1 = SAMPLE_TEXTURE2D(_LinesMap, sampler_LinesMap, linesUV1).g;
                float lines2 = SAMPLE_TEXTURE2D(_LinesMap, sampler_LinesMap, linesUV2).g;
                float edge = pow(radial1.y - 0.45, _MaskPower);
                float intensity = saturate((lines1 * lines2) * edge * _LinesMultiply);
                float finalAlpha = saturate(saturate(input.uv0.z) * intensity * _OpacityMultiply);
                clip(finalAlpha - 0.5);
                return half4(_Color.rgb, finalAlpha);
            }
            ENDHLSL
        }
    }
}
