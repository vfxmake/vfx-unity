Shader "VFX/Tests/ParticleCustomDataReadout"
{
    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" }
        Pass
        {
            Tags { "LightMode" = "UniversalForward" }
            Cull Off

            HLSLPROGRAM
            #pragma target 3.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma shader_feature_local _ CUSTOM_DATA_READOUT_WITHOUT_STREAMS
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float3 positionOS : POSITION;
                float4 color : COLOR;
                #if defined(CUSTOM_DATA_READOUT_WITHOUT_STREAMS)
                    float2 uv : TEXCOORD0;
                #else
                    float4 uvAndCustom1XY : TEXCOORD0;
                    float4 custom1ZWAndCustom2XY : TEXCOORD1;
                    float2 custom2ZW : TEXCOORD2;
                #endif
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                nointerpolation float4 custom1 : TEXCOORD1;
                nointerpolation float4 custom2 : TEXCOORD2;
                nointerpolation float2 colorModes : TEXCOORD3;
            };

            Varyings Vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS);
                #if defined(CUSTOM_DATA_READOUT_WITHOUT_STREAMS)
                    output.uv = input.uv;
                    output.custom1 = 0.0;
                    output.custom2 = 0.0;
                #else
                    output.uv = input.uvAndCustom1XY.xy;
                    output.custom1 = float4(input.uvAndCustom1XY.zw, input.custom1ZWAndCustom2XY.xy);
                    output.custom2 = float4(input.custom1ZWAndCustom2XY.zw, input.custom2ZW);
                #endif
                // Green and blue select the display type for Custom1 and Custom2.
                output.colorModes = input.color.gb;
                return output;
            }

            float3 VectorReadout(float2 uv, float4 value)
            {
                float row = (1.0 - uv.y) * 4.0;
                int channel = min((int)row, 3);
                float3 axisColor = float3(0.05, 0.45, 0.80);
                if (channel == 1) axisColor = float3(0.12, 0.65, 0.25);
                if (channel == 2) axisColor = float3(0.68, 0.15, 0.62);
                if (channel == 3) axisColor = float3(0.65, 0.65, 0.12);

                float position = (uv.x - 0.5) * 2.0;
                float endpoint = clamp(value[channel] / 1.6, -1.0, 1.0);
                float bar = step(min(0.0, endpoint), position) * step(position, max(0.0, endpoint));
                axisColor = lerp(axisColor, float3(0.90, 0.25, 0.04), step(value[channel], -0.0001));
                float3 rowColor = lerp(axisColor * 0.12, axisColor, bar);
                rowColor = lerp(rowColor, float3(0.36, 0.36, 0.36), 1.0 - step(0.045, abs(position)));
                return rowColor * step(0.12, frac(row));
            }

            float3 ColorReadout(float2 uv, float4 value)
            {
                float3 rgb = max(value.rgb, 0.0);
                if (uv.y > 0.30)
                    return rgb / (0.6 + rgb);

                return lerp(float3(0.09, 0.09, 0.09), float3(0.83, 0.83, 0.83),
                    (1.0 - step(saturate(value.a), uv.x)) * step(0.09, uv.y) * step(uv.y, 0.22));
            }

            float4 Frag(Varyings input) : SV_Target
            {
                bool right = input.uv.x >= 0.5;
                float2 uv = float2(frac(input.uv.x * 2.0), input.uv.y);
                float4 value = right ? input.custom2 : input.custom1;
                float colorMode = right ? input.colorModes.y : input.colorModes.x;
                float3 rgb = colorMode > 0.5 ? ColorReadout(uv, value) : VectorReadout(uv, value);
                if (uv.x < 0.05 || uv.x > 0.95 || uv.y < 0.04 || uv.y > 0.96)
                    rgb = right ? float3(0.23, 0.23, 0.23) : float3(0.07, 0.07, 0.07);
                return float4(rgb, 1.0);
            }
            ENDHLSL
        }
    }
}
