Shader "Lordgame/PostEffect/Vignette/Burning"
{
    Properties
    {
        _FireEmissive("Fire Emissive", Float) = 1
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTOffset("LUT Offset", Float) = 0
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        _EdgeMaskPower("Edge Mask Power", Float) = 1
        _EdgeMaskMultiply("Edge Mask Multiply", Float) = 1
        _EdgeMaskAdd("Edge Mask Add", Float) = 0.3
        _EdgeMaskOffset("Edge Mask Offset", Float) = 0
        [Space(33)][Header(Fire)][Space(13)]_FireMap("Fire Texture", 2D) = "white" {}
        _FireUVScale("Fire UV Scale", Vector) = (2,0.1,0,0)
        _FireUVPanSpeed("Fire UV Pan Speed", Vector) = (0.1,1,0,0)
        _FireUVSwirl("Fire UV Swirl", Float) = 0.05
        _FireSecondaryUVScale("Fire Secondary UV Scale", Vector) = (4,0.2,0,0)
        _FireSecondaryUVPanSpeed("Fire Secondary UV Pan Speed", Vector) = (0.2,2,0,0)
        _FireSecondaryUVSwirl("Fire Secondary UV Swirl", Float) = 0.05
        _ErosionSmoothness("Erosion Smoothness", Float) = 0.5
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
            TEXTURE2D(_FireMap); SAMPLER(sampler_FireMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _FireUVScale;
                float2 _FireUVPanSpeed;
                float2 _FireSecondaryUVPanSpeed;
                float2 _FireSecondaryUVScale;
                float _Cull;
                float _LUTRange;
                float _EdgeMaskAdd;
                float _EdgeMaskMultiply;
                float _EdgeMaskPower;
                float _EdgeMaskOffset;
                float _FireSecondaryUVSwirl;
                float _FireUVSwirl;
                float _ErosionSmoothness;
                float _LUTUVPanSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _LUTOffset;
                float _FireEmissive;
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
                float2 flameUV = PolarUV(uv, _FireUVPanSpeed, _FireUVSwirl) * _FireUVScale + input.seed;
                float2 secondaryUV = PolarUV(uv, _FireSecondaryUVPanSpeed, _FireSecondaryUVSwirl) * _FireSecondaryUVScale + input.seed;
                float flame = SAMPLE_TEXTURE2D(_FireMap, sampler_FireMap, flameUV).g;
                float secondary = SAMPLE_TEXTURE2D(_FireMap, sampler_FireMap, secondaryUV).g;
                float combined = 0.0;
                if (flame > 0.5)
                    combined = 1.0 - (1.0 - flame) * (1.0 - secondary);
                else if (flame < 0.5)
                    combined = flame * secondary;

                float edge = saturate(pow(1.0 - EdgeDistance(uv, _EdgeMaskOffset), _EdgeMaskPower));
                float mask = saturate(saturate(edge * _EdgeMaskMultiply) + _EdgeMaskAdd);
                float threshold = 1.0 - input.uv0.z;
                float alpha = saturate(smoothstep(threshold, threshold + _ErosionSmoothness, saturate(saturate(combined) - mask)));
                float3 color = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(alpha, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;
                clip(alpha - 0.5);
                return half4(color * ((alpha + 1.0) * _FireEmissive), alpha);
            }
            ENDHLSL
        }
    }
}
