Shader "Lordgame/VFX/MeshDecal"
{
    Properties
    {
        [Header(Pattern)]
        _MainTex("Pattern (RGB Color or R Field, A Coverage)", 2D) = "white" {}
        _DecalUV("UV Scale XY Offset ZW", Vector) = (1,1,0,0)
        [Header(Noise Fields)]
        [NoScaleOffset]_Noise1("Noise 1 (R)", 2D) = "white" {}
        [NoScaleOffset]_Noise2("Noise 2 (R)", 2D) = "white" {}
        [Enum(UV,0,Polar,1)]_Noise1Space("Noise 1 Coordinates", Float) = 1
        [Enum(UV,0,Polar,1)]_Noise2Space("Noise 2 Coordinates", Float) = 1
        _Noise1Coordinates("Noise 1 Center XY Radius Angle ZW", Vector) = (.5,.5,1,1)
        _Noise2Coordinates("Noise 2 Center XY Radius Angle ZW", Vector) = (.5,.5,1,1)
        _Noise1TilingSpeed("Noise 1 Tiling XY Speed ZW", Vector) = (1,1,0,0)
        _Noise2TilingSpeed("Noise 2 Tiling XY Speed ZW", Vector) = (1,1,0,0)
        [ToggleUI]_Noise1Gather("Noise 1 Gather Red", Float) = 0
        [ToggleUI]_Noise2Gather("Noise 2 Gather Red", Float) = 0
        [Enum(Multiply,0,Maximum,1)]_NoiseCombine("Noise Combination", Float) = 0
        _NoiseBias("Noise Bias 1 2", Vector) = (0,0,0,0)
        _NoiseRemap("Noise Smoothstep Min Max", Vector) = (0,1,0,0)
        _NoiseIntensity("Noise Intensity", Float) = 1
        [Header(Color)]
        [Enum(DualColor,0,TextureTint,1,LinearDualColor,2)]_ColorMode("Color Mode", Float) = 0
        [HDR]_ColorA("Color A (Linear)", Color) = (0,0,0,1)
        [HDR]_ColorB("Color B (Linear)", Color) = (1,1,1,1)
        _ColorRange("Dual Color Smoothstep Range", Float) = 1
        [HDR]_Tint("Texture Tint", Color) = (1,1,1,1)
        [HDR]_IntensityAlpha("Animated RGB Multiplier and Alpha", Color) = (1,1,1,1)
        _Alpha("Coverage", Float) = 1
        [Header(Emission)]
        [Enum(Pattern,0,BaseColor,1)]_EmissionSource("Emission Source", Float) = 0
        [HDR]_EmissionColor("Pattern Emission", Color) = (1,1,1,1)
        [ToggleUI]_UsePulse("Emission Pulse", Float) = 0
        _PulseFrequency("Pulse Radians Per Second", Float) = 1
        _PulseRange("Pulse Clamp Min Max", Vector) = (0,1,0,0)
        [Header(Reveal)]
        [ToggleUI]_UseReveal("Use Mask Reveal", Float) = 0
        [NoScaleOffset]_RevealMap("Reveal Mask (R)", 2D) = "black" {}
        _Conjuration("Reveal Progress", Float) = 1
        // Optional UV0.z (Particle Custom1.x). Off preserves material progress.
        [ToggleUI]_UseParticleReveal("Reveal Progress From Particle UV0.z", Float) = 0
        _RevealSoftness("Reveal Linear Softness", Float) = .05
        [Header(Normal)]
        [ToggleUI]_UseNormal("Use Normal Map", Float) = 0
        [Normal][NoScaleOffset]_NormalMap("Normal", 2D) = "bump" {}
        _NormalStrength("Signed Normal Strength", Float) = 1
        [ToggleUI]_NormalFallbackMode("Conjuration Constant Normal Fallback", Float) = 0
        [HideInInspector]_NormalOrientation("Mesh Normal Orientation", Float) = 1
        [HideInInspector]_ProjectorFade("Source Fade", Float) = 1
        // BEGIN DECAL PATTERN PROPERTIES
        [HideInInspector]_DecalPattern("Surface Recipe", Float) = 0
        _NoiseLengthScale("Noise Length Scale", Float) = 2
        _NoiseSpeed("Noise Speed", Vector) = (0.1, -0.2, 0, 0)
        _NoiseRadialScale("Noise Radial Scale", Float) = 2
        _MaskCenter("Mask Center", Vector) = (0.5, 0.5, 0, 0)
        _MaskSpeed("Mask Speed", Float) = 2
        _MaskOpacity("Mask Opacity", Range(0, 1)) = 0.9
        [ToggleUI]_FlipMask("Flip Mask", Float) = 0
        [NoScaleOffset]_MaskMap("Mask Texture", 2D) = "white" {}
        [HDR]_ColorStars("Color Stars", Color) = (3.031433, 3.031433, 3.031433, 1)
        _EnergyContrast("Energy Contrast", Float) = 7.49
        _EnergySpeed("Energy Speed", Float) = 0.2
        _EnergyScale("Energy Scale", Float) = 35
        _EnergyMix("Energy Mix", Float) = 0.52
        _StarsTiling("Stars Tiling", Vector) = (25, 25, 0, 0)
        _StarsSpeed("Stars Speed", Float) = 2
        _StarsMaskScale("Stars Mask Scale", Float) = 90
        _StarsMaskTiling("Stars Mask Tiling", Vector) = (1, 3, 0, 0)
        _StarsMaskRemap("Stars Mask Remap", Vector) = (0.45, 1, 0, 0)
        _StarsMaskSpeed("Stars Mask Speed", Vector) = (0, -0.1, 0, 0)
        _AddROpacity("Add R Opacity", Range(0, 1)) = 0.5
        [ToggleUI]_StarsScreen("StarsScreen", Float) = 0
        _Noise1Tiling("Noise 1 Tiling", Vector) = (1, 1, 0, 0)
        _Noise1Speed("Noise 1 Speed", Vector) = (-1, -1, 0, 0)
        _PolarCenter("Polar Center", Vector) = (0.5, 0.5, 0, 0)
        _Noise1RadialScale("Noise 1 Radial Scale", Float) = 1
        _Noise1LengthScale("Noise 1 Length Scale", Float) = 1
        _Noise2Tiling("Noise 2 Tiling", Vector) = (2, 1, 0, 0)
        _Noise2Speed("Noise 2 Speed", Vector) = (-1, -1, 0, 0)
        _Noise2RadialScale("Noise 2 Radial Scale", Float) = 1
        _Noise2LengthScale("Noise 2 Length Scale", Float) = 1
        _RampGradientRemap("Ramp Gradient Remap", Vector) = (0, 1, 0, 0)
        [ToggleUI]_ColorMixing("Color Mixing", Float) = 0
        _LiquidTiling("Liquid Tiling", Vector) = (1, 1, 0, 0)
        _LiquidSpeed("Liquid Speed", Vector) = (-0.3, -0.3, 0, 0)
        _LiquidRadialScale("Liquid Radial Scale", Float) = 1
        _LiquidLengthScale("Liquid Length Scale", Float) = 1
        _FoamTiling("Foam Tiling", Vector) = (2, 1, 0, 0)
        _FoamSpeed("Foam Speed", Vector) = (-0.5, -0.5, 0, 0)
        _FoamRadialScale("Foam Radial Scale", Float) = 1
        _FoamLengthScale("Foam Length Scale", Float) = 1
        _LiquidRemap("Liquid Remap", Vector) = (0, 1, 0, 0)
        [HDR]_FoamColor("Foam Color", Color) = (0.1682093, 0.2636554, 0.3396226, 1)
        _AlphaRemap("Alpha Remap", Vector) = (0, 0.07, 0, 0)
        _TwirlStrength("Twirl Strength", Float) = 15
        _LiquidHighlightsRemap("Liquid Highlights Remap", Vector) = (0.3, 3.21, 0, 0)
        [NoScaleOffset]_FoamMap("Foam Texture", 2D) = "white" {}
        [NoScaleOffset]_LiquidMap("Liquid Texture", 2D) = "white" {}
        _DistortionStrength("Distortion Strength", Float) = 0.1
        _BubblesAlbedoIntensity("Bubbles Albedo Intensity", Float) = 1.5
        _BubblesSpeed("Bubbles Speed", Float) = 5
        _BubblesDensity("Bubbles Density", Float) = 10
        _BubblesMaskScale("Bubbles Mask Scale", Float) = 25
        _BubblesMaskSpeed("Bubbles Mask Speed", Float) = 0.05
        _BubblesMaskRemap("Bubbles Mask Remap", Vector) = (0.27, 1, 0, 0)
        [NoScaleOffset]_DistortionMap("Distortion Texture", 2D) = "white" {}
        _Noise1Scale("Noise 1 Scale", Float) = 15
        _RotationSpeed("Rotation Speed", Float) = -3
        _Noise2Scale("Noise 2 Scale", Float) = 5
        _Noise2Remap("Noise 2 Remap", Vector) = (0.47, 0.87, 0, 0)
        _Noise1Remap("Noise 1 Remap", Vector) = (0.01, 1, 0, 0)
        _DetailsContrast("Details Contrast", Float) = 7.5
        _DetailsSpeed("Details Speed", Float) = 0.3
        _DetailsScale("Details Scale", Float) = 100
        _DetailsMix("Details Mix", Float) = 0.61
        _DetailsRangeMix("Details Range Mix", Float) = -0.39
        _BlendOpacity("Blend Opacity", Range(0, 1)) = 0.5
        _DepthRemap("Depth Remap", Vector) = (0, 0.5, 0, 0)
        _Smoothness("Smoothness", Range(0, 1)) = 0.3
        _AlphaNormalRemap("Alpha Normal Remap", Vector) = (0, 2, 0, 0)
        [HDR]_DitherColor("Dither Color", Color) = (5.992157, 3.573353, 1.667629, 1)
        _DitherTiling("Dither Tiling", Vector) = (15, 15, 0, 0)
        _DitherRemap("Dither Remap", Vector) = (0.94, 1, 0, 0)
        _DitherSpeed("Dither Speed", Float) = 10
        _DitherMaskScale("Dither Mask Scale", Float) = 25
        _DitherMaskTiling("Dither Mask Tiling", Vector) = (2, 2, 0, 0)
        _DitherMaskRemap("Dither Mask Remap", Vector) = (0.12, 1, 0, 0)
        _DitherMaskSpeed("Dither Mask Speed", Vector) = (-0.1, 0.1, 0, 0)
        [ToggleUI]_UseStars("UseStars", Float) = 0
        _MAOSAlpha("MAOS Alpha", Range(0, 1)) = 1
        _NormalAlpha("Normal Alpha", Range(0, 0.5)) = 0.4
        _WavesIntensity("Waves Intensity", Range(0, 0.1)) = 0.02
        _WavesScale("Waves Scale", Float) = 15
        _WavesSpeed("Waves Speed", Vector) = (-0.5, -0.1, 0, 0)
        _WavesTiling("Waves Tiling", Vector) = (1, 1, 0, 0)
        _WaveLOD("Wave LOD", Float) = 4
        _Metallic("Metallic", Range(0, 1)) = 1
        [HDR]_OutlineColor("Outline Color", Color) = (2.94259, 4.867144, 1.446368, 1)
        _OutlineWidth("Outline Width", Range(0.05, 0.9)) = 0.5
        _OutlineBlend("Outline Blend", Range(0, 1)) = 1
        _OutlineNoiseContrast("Outline Noise Contrast", Float) = 0.97
        _OutlineNoiseSpeed("Outline Noise Speed", Float) = 0.5
        _OutlineNoiseScale("Outline Noise Scale", Float) = 100
        _OutlineNoiseMix("Outline Noise Mix", Float) = 0.5
        [ToggleUI]_ReplaceAlbedoColor("ReplaceAlbedoColor", Float) = 0
        // END DECAL PATTERN PROPERTIES
        [Header(Particle Inputs)]
        [ToggleUI]_PolarCustomSpeed("Polar Speed from UV0.zw and UV1.xy", Float) = 0
        _PolarAlphaEdge("Polar Alpha Smoothstep (0 Keeps Decal Gradient)", Float) = 0
        [ToggleUI]_UseAlphaClip("Alpha Clip", Float) = 0
        _Cutoff("Alpha Clip Threshold", Range(0,1)) = 0
        [Enum(UnityEngine.Rendering.BlendMode)]_SrcBlend("Source Blend", Float) = 5
        [Enum(UnityEngine.Rendering.BlendMode)]_DstBlend("Destination Blend", Float) = 10
        [Enum(UnityEngine.Rendering.BlendMode)]_SrcBlendAlpha("Source Alpha Blend", Float) = 1
        [Enum(UnityEngine.Rendering.BlendMode)]_DstBlendAlpha("Destination Alpha Blend", Float) = 10
        [Enum(UnityEngine.Rendering.CullMode)]_Cull("Cull", Float) = 0
        [ToggleUI]_ZWrite("Depth Write", Float) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)]_ZTest("Depth Test", Float) = 4
        [ToggleUI]_AlphaToMask("Alpha To Coverage", Float) = 0
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        Pass
        {
            Name "DecalFX Forward"
            Tags { "LightMode"="UniversalForwardOnly" }
            Blend [_SrcBlend] [_DstBlend], [_SrcBlendAlpha] [_DstBlendAlpha]
            ZWrite [_ZWrite]
            ZTest [_ZTest]
            Cull [_Cull]
            AlphaToMask [_AlphaToMask]
            HLSLPROGRAM
            #pragma target 4.5
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS _FORWARD_PLUS
            #pragma shader_feature_local_fragment _ VFX_KW_DECAL_BASE_REVEAL VFX_KW_DECAL_BASE_NORMAL VFX_KW_DECAL_BASE_REVEAL_NORMAL VFX_KW_DECAL_PATTERN_AREA_MASK VFX_KW_DECAL_PATTERN_ASTRAL VFX_KW_DECAL_PATTERN_POLAR VFX_KW_DECAL_PATTERN_LIQUID VFX_KW_DECAL_PATTERN_POISON VFX_KW_DECAL_PATTERN_SWIRL VFX_KW_DECAL_PATTERN_EARTHQUAKE VFX_KW_DECAL_PATTERN_PBR_CONJURATION
            #define _SURFACE_TYPE_TRANSPARENT 1
            #define _RECEIVE_SHADOWS_OFF 1
            #if defined(VFX_KW_DECAL_BASE_REVEAL) || defined(VFX_KW_DECAL_BASE_REVEAL_NORMAL)
            #define VFX_KW_DECAL_REVEAL 1
            #endif
            #if defined(VFX_KW_DECAL_BASE_NORMAL) || defined(VFX_KW_DECAL_BASE_REVEAL_NORMAL)
            #define VFX_KW_DECAL_NORMAL_MAP 1
            #endif
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Packing.hlsl"
            #include "ShaderLibrary/Effects/MeshDecal.hlsl"
            #include "ShaderLibrary/Effects/MeshDecalPatterns.hlsl"
            struct Attributes
            {
                float4 positionOS:POSITION;
                float3 normalOS:NORMAL;
                float4 tangentOS:TANGENT;
                float4 color:COLOR;
                float4 uv:TEXCOORD0;
                float2 uv1:TEXCOORD1;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };
            struct Varyings
            {
                float4 positionCS:SV_POSITION;
                float3 positionWS:TEXCOORD0;
                float3 normalWS:TEXCOORD1;
                float4 tangentWS:TEXCOORD2;
                float4 uv:TEXCOORD3;
                float2 uv1:TEXCOORD6;
                float4 color:TEXCOORD4;
                float fog:TEXCOORD5;
                UNITY_VERTEX_INPUT_INSTANCE_ID
                UNITY_VERTEX_OUTPUT_STEREO
            };
            Varyings Vert(Attributes v)
            {
                Varyings o=(Varyings)0;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_TRANSFER_INSTANCE_ID(v,o);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                VertexPositionInputs pos=GetVertexPositionInputs(v.positionOS.xyz);
                VertexNormalInputs basis=GetVertexNormalInputs(v.normalOS,v.tangentOS);
                o.positionWS=pos.positionWS; o.positionCS=pos.positionCS;
                o.normalWS=basis.normalWS * _NormalOrientation;
                o.tangentWS=float4(basis.tangentWS,v.tangentOS.w * GetOddNegativeScale() * _NormalOrientation);
                o.uv=v.uv; o.uv1=v.uv1; o.color=v.color; o.fog=ComputeFogFactor(pos.positionCS.z);
                return o;
            }
            half4 Frag(Varyings v):SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(v);
                float3 n=normalize(v.normalWS), t=normalize(v.tangentWS.xyz);
                float3 b=cross(n,t)*v.tangentWS.w;
                VfxDecalSurface d=VfxEvaluatePattern(v.uv,v.uv1,v.color,_TimeParameters.x,v.positionWS,t,b,n);
                if (_UseAlphaClip > .5) clip(d.alpha - _Cutoff);
                // Forward surface approximation of independent DBuffer normal coverage.
                float3 ns=normalize(lerp(float3(0,0,1),d.normalTS,d.normalWeight));
                InputData input=(InputData)0;
                input.positionWS=v.positionWS;
                input.normalWS=normalize(mul(ns,float3x3(t,b,n)));
                input.viewDirectionWS=GetWorldSpaceNormalizeViewDir(v.positionWS);
                input.vertexLighting=VertexLighting(v.positionWS,input.normalWS);
                input.bakedGI=SampleSH(input.normalWS);
                input.normalizedScreenSpaceUV=GetNormalizedScreenSpaceUV(v.positionCS);
                input.shadowMask=half4(1,1,1,1);
                SurfaceData surface=(SurfaceData)0;
                surface.albedo=d.albedo; surface.emission=d.emission; surface.alpha=saturate(d.alpha);
                surface.normalTS=ns; surface.occlusion=1; surface.smoothness=d.smoothness; surface.metallic=d.metallic;
                half4 color=UniversalFragmentPBR(input,surface);
                color.rgb=MixFog(color.rgb,v.fog); color.a=surface.alpha;
                return color;
            }
            ENDHLSL
        }
    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.MeshDecalShaderGUI"
    FallBack Off
}
