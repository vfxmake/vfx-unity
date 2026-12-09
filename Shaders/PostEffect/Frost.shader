Shader "Lordgame/PostEffect/Vignette/Frost"
{
    Properties
    {
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTOffset("LUT Offset", Float) = 0
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseTileX("Noise Tile X", Float) = 2
        _NoiseTileY("Noise Tile Y", Float) = 1
        _EdgeMaskPower("Edge Mask Power", Float) = 1
        _EdgeMaskMultiply("Edge Mask Multiply", Float) = 1
        _EdgeMaskOffset("Edge Mask Offset", Float) = 0
        _UseVignette("Vignette ON", Range( 0 , 1)) = 1
        [Space(33)][Header(Smoke)][Space(13)]_SmokeMap("Smoke Texture", 2D) = "white" {}
        _SmokeUVScale("Smoke UV Scale", Vector) = (2,0.1,0,0)
        _SmokeUVPanSpeed("Smoke UV Pan Speed", Vector) = (0.1,1,0,0)
        _SmokeUVSwirl("Smoke UV Swirl", Float) = 0.3
        _SmokeMultiply("Smoke Multiply", Float) = 0.1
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
            TEXTURE2D(_SmokeMap); SAMPLER(sampler_SmokeMap);
            TEXTURE2D(_NoiseMap); SAMPLER(sampler_NoiseMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _SmokeUVScale;
                float2 _SmokeUVPanSpeed;
                float _Cull;
                float _EdgeMaskPower;
                float _EdgeMaskOffset;
                float _LUTOffset;
                float _LUTRange;
                float _NoiseTileY;
                float _NoiseTileX;
                float _SmokeUVSwirl;
                float _UseVignette;
                float _LUTUVPanSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _SmokeMultiply;
                float _EdgeMaskMultiply;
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
                float2 smokeUV = PolarUV(uv, _SmokeUVPanSpeed, _SmokeUVSwirl) * _SmokeUVScale + input.seed;
                float smoke = SAMPLE_TEXTURE2D(_SmokeMap, sampler_SmokeMap, smokeUV).g * _SmokeMultiply;
                float2 iceUV = uv * float2(_NoiseTileX, _NoiseTileY) + input.seed;
                float ice = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, iceUV).g;

                float edge = EdgeDistance(uv, _EdgeMaskOffset);
                float mask = VignetteMask(edge, _EdgeMaskPower, _EdgeMaskMultiply, _UseVignette);
                float alpha = saturate(input.uv0.z * saturate((smoke + ice + edge) * mask));
                float3 color = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(smoke * 0.1 + ice, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;
                clip(alpha - 0.5);
                return half4(color, alpha);
            }
            ENDHLSL
        }
    }
}
