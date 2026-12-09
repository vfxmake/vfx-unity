Shader "Hidden/LordGame/RendererFixtureSignals"
{
    Properties
    {
        [HideInInspector] _Signal ("Signal", Float) = 0
    }
    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Transparent" "Queue" = "Transparent" }
        Pass
        {
            Name "FixtureSignals"
            Tags { "LightMode" = "SRPDefaultUnlit" }
            Cull Off
            ZWrite Off
            Blend SrcAlpha OneMinusSrcAlpha

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float _Signal;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS : POSITION;
                half4 color : COLOR;
                float3 normal : NORMAL;
                float4 tangent : TANGENT;
                float4 tex0 : TEXCOORD0;
                float4 tex1 : TEXCOORD1;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                half4 color : COLOR;
            };

            Varyings Vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS);
                output.color = input.color * half4(input.tex0.x, input.tex0.y, .6, 1);
                if (_Signal == 1)
                    output.color = half4(abs(input.normal.z), abs(input.tangent.x), abs(input.normal.y), 1);
                else if (_Signal == 2)
                    output.color = half4(input.tex0.x, input.tex0.z, input.tex1.x, 1);
                else if (_Signal == 3)
                    output.color = half4(abs(input.tex0.x) * .7, abs(input.tex0.z), input.tex0.w, 1);
                else if (_Signal == 4)
                    output.color = half4(input.tex0.x, input.tex1.y, input.tex1.x, 1);
                else if (_Signal == 5)
                    output.color = half4(input.tex0.x, input.tex0.z, input.tex0.w * 2, 1);
                return output;
            }

            half4 Frag(Varyings input) : SV_Target
            {
                return input.color;
            }
            ENDHLSL
        }
    }
}
