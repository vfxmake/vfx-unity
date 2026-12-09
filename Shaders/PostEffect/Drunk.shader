Shader "Lordgame/PostEffect/Vignette/Drunk"
{
    Properties
    {
        _Color01("Color 01", Color) = (0.2941177,0.2666667,0.1294118,0)
        _Color02("Color 02", Color) = (0.1960784,0.2627451,0.1490196,0)
        _OpacityNoiseLerp("Opacity Noise Lerp", Float) = 0
        _OpacityMultiply("Opacity Multiply", Float) = 1
        _NormalDistortionMultiply("Normal Distortion Multiply", Float) = 1
        _DistortionAxis("Distortion Axis", Vector) = (0,1,0,0)
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseTextureIndividualScale("Noise Texture Individual Scale", Vector) = (1,1,0,0)
        _NoiseTextureUniformScale("Noise Texture Uniform Scale", Float) = 1
        _NoiseTextureChaosSpeed("Noise Texture Chaos Speed", Float) = 1
        [Space(33)][Header(Normal)][Space(13)]_NormalMap("Normal Texture", 2D) = "bump" {}
        _NormalTextureIndividualScale("Normal Texture Individual Scale", Vector) = (1,1,0,0)
        _NormalTextureUniformScale("Normal Texture Uniform Scale", Float) = 1
        _NormalTextureChaosSpeed("Normal Texture Chaos Speed", Float) = 1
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
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareOpaqueTexture.hlsl"
            #include "VefectsPosteffect.hlsl"

            TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
            TEXTURE2D(_NoiseMap); SAMPLER(sampler_NoiseMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _Color02;
                float4 _Color01;
                float2 _NoiseTextureIndividualScale;
                float2 _NormalTextureIndividualScale;
                float2 _DistortionAxis;
                float _Cull;
                float _NoiseTextureUniformScale;
                float _NoiseTextureChaosSpeed;
                float _NormalDistortionMultiply;
                float _NormalTextureUniformScale;
                float _NormalTextureChaosSpeed;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _OpacityNoiseLerp;
                float _OpacityMultiply;
            CBUFFER_END

            float4 ChaosSample(TEXTURE2D_PARAM(map, mapSampler), float2 uv, float speed)
            {
                float p = (speed * _TimeParameters.x) * 0.1;
                float4 a = SAMPLE_TEXTURE2D(map, mapSampler, uv + p);
                float4 b = SAMPLE_TEXTURE2D(map, mapSampler, uv + float2(0.423, 0.377) - p);
                float4 c = SAMPLE_TEXTURE2D(map, mapSampler, uv + float2(0.777, 0.123) + float2(-p, p));
                float4 d = SAMPLE_TEXTURE2D(map, mapSampler, uv + float2(0.651, 0.123) + float2(p, -p));
                return ((a + b) + (c + d)) * 0.25;
            }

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
                float4 screenPos : TEXCOORD2;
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
                output.screenPos = ComputeScreenPos(output.positionCS);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = input.uv0.xy;
                float strength = saturate(input.uv0.z);
                float2 normalUV = (uv * _NormalTextureIndividualScale) * _NormalTextureUniformScale + input.seed;
                float2 noiseUV = (uv * _NoiseTextureIndividualScale) * _NoiseTextureUniformScale + input.seed;

                float2 normal = ChaosSample(TEXTURE2D_ARGS(_NormalMap, sampler_NormalMap), normalUV, _NormalTextureChaosSpeed).rg;
                float2 displacement = (normal - 0.5) * 2.0 * (_NormalDistortionMultiply * strength) * _DistortionAxis;
                float3 scene = SampleSceneColor(SceneColorUV(input.screenPos) + displacement);

                float3 noise = saturate(ChaosSample(TEXTURE2D_ARGS(_NoiseMap, sampler_NoiseMap), noiseUV, _NoiseTextureChaosSpeed).rgb);
                float3 tint = lerp(_Color01.rgb, _Color02.rgb, noise);
                float alpha = saturate(lerp(1.0, noise.r, _OpacityNoiseLerp) * _OpacityMultiply);
                clip(alpha - 0.5);
                return half4(lerp(scene, tint, noise * strength), alpha);
            }
            ENDHLSL
        }
    }
}
