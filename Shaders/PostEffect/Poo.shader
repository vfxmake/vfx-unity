Shader "Lordgame/PostEffect/Vignette/Poo"
{
    Properties
    {
        _OpacityMinimum("OpacityMinimum", Float) = 0.75
        _RefractionMax("Refraction Max", Float) = 5
        _PerlinOpacity("Perlin Opacity", Float) = 0.25
        [Space(33)][Header(Fake LongLat Reflections)][Space(13)]_FakeReflectionsMap("Fake Reflections Texture", 2D) = "white" {}
        _FakeReflectionsOffset("Fake Reflections Offset", Vector) = (0,0,0,0)
        _FakeReflectionsTile("Fake Reflections Tile", Vector) = (1,1,0,0)
        _FakeReflectionsIntensity("Fake Reflections Intensity", Float) = 1
        _FakeReflectionsNormalVector2("Fake Reflections Normal Vector 2", Float) = 1
        [Space(33)][Header(LUT)][Space(13)]_LUTMap("LUT", 2D) = "white" {}
        _LUTRange("LUT Range", Float) = 1
        _LUTOffset("LUT Offset", Float) = 0
        _LUTUVPanSpeed("LUT Pan", Float) = 0
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseUVScale1("Noise UV Scale", Vector) = (1,1,0,0)
        _NoiseUVScale("Noise UV Scale", Vector) = (1,1,0,0)
        _NoiseUVPan("Noise UV Pan", Vector) = (0,0.128,0,0)
        _NoiseUVPan1("Noise UV Pan", Vector) = (0,0.128,0,0)
        _ErosionSoftness("Ero Softness", Float) = 1
        [Space(33)][Header(Drops Texture)][Space(13)]_DropsMap("Drops Texture", 2D) = "white" {}
        _DropsUVScale("Drops UV Scale", Vector) = (1,1,0,0)
        _DropsUVPan("Drops UV Pan", Vector) = (0,0.25,0,0)
        [Space(33)][Header(Grunge Texture)][Space(13)]_GrungeMap("Grunge Texture", 2D) = "white" {}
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

            TEXTURE2D(_NoiseMap); SAMPLER(sampler_NoiseMap);
            TEXTURE2D(_DropsMap); SAMPLER(sampler_DropsMap);
            TEXTURE2D(_FakeReflectionsMap); SAMPLER(sampler_FakeReflectionsMap);
            TEXTURE2D(_LUTMap); SAMPLER(sampler_LUTMap);
            TEXTURE2D(_GrungeMap); SAMPLER(sampler_GrungeMap);

            CBUFFER_START(UnityPerMaterial)
                float2 _DropsUVScale;
                float2 _FakeReflectionsTile;
                float2 _FakeReflectionsOffset;
                float2 _NoiseUVPan1;
                float2 _DropsUVPan;
                float2 _NoiseUVScale;
                float2 _NoiseUVScale1;
                float2 _NoiseUVPan;
                float _RefractionMax;
                float _PerlinOpacity;
                float _ZWrite;
                float _ZTest;
                float _FakeReflectionsNormalVector2;
                float _DstBlend;
                float _SrcBlend;
                float _FakeReflectionsIntensity;
                float _LUTUVPanSpeed;
                float _LUTRange;
                float _LUTOffset;
                float _OpacityMinimum;
                float _ErosionSoftness;
                float _Cull;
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
                float2 noiseUV = ((uv + seed) * float2(aspect * 0.56, 0.27)) * _NoiseUVScale + _Time.y * _NoiseUVPan;
                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, noiseUV).g;

                float2 dropsPan = _Time.y * _DropsUVPan;
                float2 dropsUV1 = ((uv * float2(aspect, 1.0)) + seed) * _DropsUVScale + dropsPan;
                float2 dropsUV2 = ((uv * float2(aspect * 1.27, 2.0)) + seed) * _DropsUVScale + dropsPan;
                float2 dropsUV3 = ((uv * float2(aspect * 0.76, 0.5)) + seed) * _DropsUVScale + dropsPan;
                float drops1 = SAMPLE_TEXTURE2D(_DropsMap, sampler_DropsMap, dropsUV1).a;
                float drops2 = SAMPLE_TEXTURE2D(_DropsMap, sampler_DropsMap, dropsUV2).a;
                float drops3 = SAMPLE_TEXTURE2D(_DropsMap, sampler_DropsMap, dropsUV3).a;
                float coverage = max(noise * _PerlinOpacity, max(max(drops1, drops2), drops3));

                float refraction = lerp(1.0, _RefractionMax, saturate(strength - 0.5));
                float3 scene = SampleSceneColor(SceneColorUV(input.screenPos) * lerp(1.0, refraction, coverage));
                float2 reflectionUV = ReflectionUV(input.positionWS, input.normalWS, coverage.xx,
                    _FakeReflectionsNormalVector2, _FakeReflectionsOffset, _FakeReflectionsTile);
                float reflection = SAMPLE_TEXTURE2D(_FakeReflectionsMap, sampler_FakeReflectionsMap, reflectionUV).g;
                float highlight = saturate(reflection * _FakeReflectionsIntensity) * coverage;
                float3 tint = SAMPLE_TEXTURE2D(_LUTMap, sampler_LUTMap, LutUV(coverage, _LUTRange, _LUTOffset, _LUTUVPanSpeed)).rgb;

                float2 grungeUV = (uv * float2(aspect * 0.76, 0.5)) * _NoiseUVScale1 + _Time.y * _NoiseUVPan1;
                float grunge = SAMPLE_TEXTURE2D(_GrungeMap, sampler_GrungeMap, grungeUV).g;
                float erosion = VerticalErosion(uv.y, input.uv1.xy, strength, _ErosionSoftness);
                float mask = saturate(erosion * lerp(grunge, 1.0, strength));
                float alpha = saturate(max(coverage, _OpacityMinimum) - (1.0 - mask));
                clip(alpha - 0.5);
                return half4(lerp(scene, scene + (highlight + tint), alpha), alpha);
            }
            ENDHLSL
        }
    }
}
