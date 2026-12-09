Shader "Lordgame/PostEffect/Vignette/Mud"
{
    Properties
    {
        _MudMap("Mud Texture", 2D) = "white" {}
        _ColorLight("Color Light", Color) = (0.372549,0.282353,0.1803922,0)
        _ColorDark("Color Dark", Color) = (0.1921569,0.1607843,0.1411765,0)
        [Space(33)][Header(Fake LongLat Reflections)][Space(13)]_FakeReflectionsMap("Fake Reflections Texture", 2D) = "white" {}
        _FakeReflectionsOffset("Fake Reflections Offset", Vector) = (0,0,0,0)
        _FakeReflectionsTile("Fake Reflections Tile", Vector) = (1,1,0,0)
        _FakeReflectionsIntensity("Fake Reflections Intensity", Float) = 1
        _FakeReflectionsNormalVector2("Fake Reflections Normal Vector 2", Float) = 1
        [Space(33)][Header(Noise)][Space(13)]_NoiseMap("Noise Texture", 2D) = "white" {}
        _NoiseUVScale("Noise UV Scale", Vector) = (1,1,0,0)
        _NormalStrength("Normal Strength", Float) = 1
        [Space(13)][Header(AR)][Space(13)]_Cull("Cull", Float) = 2
        _SrcBlend("Src", Float) = 5
        _DstBlend("Dst", Float) = 10
        _ZWrite("ZWrite", Float) = 0
        _ZTest("ZTest", Float) = 2
        _SpecsOpacity("Specs Opacity", Float) = 1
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
            TEXTURE2D(_MudMap); SAMPLER(sampler_MudMap);
            TEXTURE2D(_FakeReflectionsMap); SAMPLER(sampler_FakeReflectionsMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _MudMap_ST;
                float4 _ColorDark;
                float4 _ColorLight;
                float2 _NoiseUVScale;
                float2 _FakeReflectionsOffset;
                float2 _FakeReflectionsTile;
                float _Cull;
                float _SrcBlend;
                float _DstBlend;
                float _ZTest;
                float _ZWrite;
                float _NormalStrength;
                float _SpecsOpacity;
                float _FakeReflectionsNormalVector2;
                float _FakeReflectionsIntensity;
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
                float seed : TEXCOORD1;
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
                output.seed = input.uv1.z;
                output.screenPos = ComputeScreenPos(output.positionCS);
                output.positionWS = TransformObjectToWorld(input.positionOS);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                float2 uv = input.uv0.xy;
                float strength = saturate(input.uv0.z);
                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, uv * _NoiseUVScale + input.seed).g;
                float4 mud = SAMPLE_TEXTURE2D(_MudMap, sampler_MudMap, TRANSFORM_TEX(uv, _MudMap));

                float2 offset = saturate(noise * ((mud.rg - 0.5) * 2.0) * _NormalStrength) * mud.b;
                float3 scene = SampleSceneColor(SceneColorUV(input.screenPos) + saturate(offset) * strength);
                float coverage = max(noise * mud.b, mud.a * _SpecsOpacity);

                float2 reflectionUV = ReflectionUV(input.positionWS, input.normalWS, coverage.xx,
                    _FakeReflectionsNormalVector2, _FakeReflectionsOffset, _FakeReflectionsTile);
                float reflection = SAMPLE_TEXTURE2D(_FakeReflectionsMap, sampler_FakeReflectionsMap, reflectionUV).g;
                float highlight = saturate(saturate(reflection * _FakeReflectionsIntensity) * coverage) * saturate(mud.b * 3.0);
                float3 tint = lerp(_ColorDark.rgb, _ColorLight.rgb, coverage);
                float finalAlpha = saturate(strength * coverage);
                clip(finalAlpha - 0.5);
                return half4(scene * (tint + highlight), finalAlpha);
            }
            ENDHLSL
        }
    }
}
