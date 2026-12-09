Shader "Lordgame/PostEffect/Vignette/Vomit"
{
    Properties
    {
        _OpacityMultiply1("Opacity Multiply", Float) = 1
        _OpacityMultiplyWithDistortion("Opacity Multiply With Distortion", Float) = 0.5
        _OpacityMultiplyFinal("Opacity Multiply Final", Float) = 1
        _ErosionSoftness("Ero Softness", Float) = 1
        _BGAdd("BG Add", Float) = 0.3
        [Space(33)][Header(Fake LongLat Reflections)][Space(13)]_FakeReflectionsMap("Fake Reflections Texture", 2D) = "white" {}
        _FakeReflectionsOffset("Fake Reflections Offset", Vector) = (0,0,0,0)
        _FakeReflectionsTile("Fake Reflections Tile", Vector) = (1,1,0,0)
        _FakeReflectionsIntensity("Fake Reflections Intensity", Float) = 1
        _FakeReflectionsNormalVector2("Fake Reflections Normal Vector 2", Float) = 1
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTOffset("LUT Offset", Float) = 0
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        [Space(33)][Header(Puke Texture)][Space(13)]_PukeMap("Puke Texture", 2D) = "white" {}
        _Puke01UVScale("Puke 01 UV Scale", Vector) = (1,1,0,0)
        _Puke01UVPan("Puke 01 UV Pan", Vector) = (0.001,0.25,0,0)
        _Puke02UVScale("Puke 02 UV Scale", Vector) = (2,2,0,0)
        _Puke02UVPan("Puke 02 UV Pan", Vector) = (0.001,0.12,0,0)
        _PukeNoiseNormalStrength("Puke Noise Normal Strength", Float) = 1.5
        [Space(33)][Header(Distortion)][Space(13)]_DistortionMap("Distortion Texture", 2D) = "white" {}
        _DistortionUVScale("Distortion UV Scale", Vector) = (0.25,0.25,0,0)
        _DistortionUVPan("Distortion UV Pan", Vector) = (0,0.05,0,0)
        _DistortionMultiply("Distortion Multiply", Float) = 0.1
        [Space(13)][Header(AR)][Space(13)]_Cull("Cull", Float) = 2
        _SrcBlend("Src", Float) = 5
        _DstBlend("Dst", Float) = 10
        _ZWrite("ZWrite", Float) = 0
        _ZTest("ZTest", Float) = 2
        _Refract("Refract", Float) = 0
        _EmissionIntensity("Em", Float) = 1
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

            TEXTURE2D(_PukeMap); SAMPLER(sampler_PukeMap);
            TEXTURE2D(_DistortionMap); SAMPLER(sampler_DistortionMap);
            TEXTURE2D(_FakeReflectionsMap); SAMPLER(sampler_FakeReflectionsMap);
            TEXTURE2D(_LUTMap); SAMPLER(sampler_LUTMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _DistortionUVScale;
                float2 _Puke02UVScale;
                float2 _Puke02UVPan;
                float2 _FakeReflectionsOffset;
                float2 _DistortionUVPan;
                float2 _Puke01UVScale;
                float2 _FakeReflectionsTile;
                float2 _Puke01UVPan;
                float _EmissionIntensity;
                float _OpacityMultiply1;
                float _LUTOffset;
                float _LUTRange;
                float _OpacityMultiplyWithDistortion;
                float _BGAdd;
                float _LUTUVPanSpeed;
                float _FakeReflectionsIntensity;
                float _Cull;
                float _Refract;
                float _ErosionSoftness;
                float _PukeNoiseNormalStrength;
                float _DistortionMultiply;
                float _ZWrite;
                float _ZTest;
                float _DstBlend;
                float _SrcBlend;
                float _FakeReflectionsNormalVector2;
                float _OpacityMultiplyFinal;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS : POSITION;
                float3 uv0 : TEXCOORD0;
                float3 uv1 : TEXCOORD1;
                float3 normalOS : NORMAL;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 uv0 : TEXCOORD0;
                float3 uv1 : TEXCOORD1;
                float4 screenPos : TEXCOORD2;
                float3 positionWS : TEXCOORD3;
                float3 normalWS : TEXCOORD4;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            Varyings Vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);
                output.positionCS = TransformObjectToHClip(input.positionOS);
                output.uv0 = input.uv0;
                output.uv1 = input.uv1;
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.positionWS = TransformObjectToWorld(input.positionOS);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = input.uv0.xy;
                float strength = input.uv0.z;
                float seed = input.uv1.z;
                float aspect = (_ScreenParams.x / _ScreenParams.y) / 1.333;
                float2 distortionUV = (uv * float2(aspect * 0.56, 0.27)) * _DistortionUVScale + _Time.y * _DistortionUVPan;
                float distortion = SAMPLE_TEXTURE2D(_DistortionMap, sampler_DistortionMap, distortionUV + seed).g * _DistortionMultiply;
                float2 layerUV1 = (uv * aspect) * _Puke01UVScale + _Time.y * _Puke01UVPan;
                float2 layerUV2 = (uv * aspect) * _Puke02UVScale + _Time.y * _Puke02UVPan;
                float4 layer1 = SAMPLE_TEXTURE2D(_PukeMap, sampler_PukeMap, (layerUV1 + distortion) + seed);
                float4 layer2 = SAMPLE_TEXTURE2D(_PukeMap, sampler_PukeMap, (layerUV2 + distortion) + seed);

                float2 normal1 = layer1.rg * _PukeNoiseNormalStrength;
                float2 normal2 = layer2.rg * _PukeNoiseNormalStrength;
                float2 offset = (normal1 + normal2 - 0.5) * 2.0;
                float3 scene = SampleSceneColor(SceneColorUV(input.screenPos) + offset * _Refract);
                float coverage = (saturate(layer1.a) + saturate(layer2.a)) * 0.5;
                float2 reflectionUV = ReflectionUV(input.positionWS, input.normalWS, offset,
                    _FakeReflectionsNormalVector2, _FakeReflectionsOffset, _FakeReflectionsTile);
                float reflection = SAMPLE_TEXTURE2D(_FakeReflectionsMap, sampler_FakeReflectionsMap, reflectionUV).g;
                float highlight = saturate(reflection * _FakeReflectionsIntensity) * coverage;
                float3 tint = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(coverage, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;

                float opacity = saturate(saturate(coverage * _OpacityMultiply1) * lerp(1.0, distortion, _OpacityMultiplyWithDistortion));
                float mask = saturate(VerticalErosion(uv.y, input.uv1.xy, strength, _ErosionSoftness) * strength);
                float alpha = saturate(saturate(saturate(opacity + _BGAdd) * mask) * _OpacityMultiplyFinal);
                clip(alpha - 0.5);
                return half4(lerp(scene, (highlight + tint) * _EmissionIntensity, alpha), alpha);
            }
            ENDHLSL
        }
    }
}
