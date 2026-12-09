Shader "Lordgame/VFX/UberParallax"
{
    Properties
    {
        _MainTex("Main Texture", 2D) = "white" {}
        _MainTextureChannel("Main Texture Channel", Vector) = (1, 1, 1, 0)
        _MainAlphaChannel("Main Alpha Channel", Vector) = (0, 0, 0, 1)
        _MainUVPanSpeed("Main Texture Panning", Vector) = (0, 0, 0, 0)
        _Desaturate("Desaturate?", Range(0, 1)) = 0
        [ToggleUI]_MultiplyColorByAlpha("Multiply Color by Alpha", Float) = 1
        [HideInInspector]_UseSoftParticles("Use Soft Particles?", Float) = 0
        _SoftParticlesFadeDistance("Soft Fade Factor", Range(0.1, 3)) = 0.1
        [HideInInspector]_UseAlphaOverrideMap("Use Alpha Override?", Float) = 0
        _AlphaOverrideMap("Alpha Override", 2D) = "white" {}
        _AlphaOverrideChannel("Alpha Override Channel", Vector) = (0, 0, 0, 1)
        _AlphaOverrideUVPanSpeed("Alpha Override Panning", Vector) = (0, 0, 0, 0)
        _AlphaClipThreshold("Alpha Clip Threshold", Float) = 0.5
        _DetailNoiseMap("Detail Noise", 2D) = "white" {}
        _DetailNoiseUVPanSpeed("Detail Noise Panning", Vector) = (0, 0, 0, 0)
        _DetailDistortionChannel("Detail Distortion Channel", Vector) = (0, 0, 0, 0)
        _DistortionIntensity("Distortion Intensity", Range(0, 3)) = 0
        _DetailMultiplyChannel("Detail Multiply Channel", Vector) = (0, 0, 0, 0)
        _MultiplyNoiseDesaturation("Multiply Noise Desaturation", Range(0, 1)) = 0
        _DetailAdditiveChannel("Detail Additive Channel", Vector) = (0, 0, 0, 0)
        _DetailDissolveChannel("Detail Disolve Channel", Vector) = (1, 0, 0, 0)
        _DissolveFadeRange("Disolve Fade Range", Vector) = (-0.25, 1, 0, 0)
        _DetailVertexOffsetChannel("Detail Vertex Offset Channel", Vector) = (0, 0, 0, 0)
        [ToggleUI]_UseLegacyColorRamp("Use Color Ramping?", Float) = 0
        [HDR]_RampHighColor("Highs", Color) = (1, 1, 1, 0)
        _RampHighPoint("Middle Point Highs", Range(-1, 0.99)) = 0.5
        [HDR]_RampMidColor("Middles", Color) = (0.5019608, 0.5019608, 0.5019608, 0)
        _RampLowPoint("Middle Point Lows", Range(-1, 0.99)) = 0.5
        [HDR]_RampLowColor("Lows", Color) = (0, 0, 0, 0)
        [ToggleUI]_UseCustomMainUVOffset("Use UV Offset?", Float) = 0
        [ToggleUI]_UseLegacyErosionBypass("Disable Erosion?", Float) = 0
        _Depth("Depth", Float) = 0
        _Zoom("Zoom", Float) = 0
        _RotationSpeed("Rotation Speed", Float) = 0
        [HideInInspector]_CastShadows("_CastShadows", Float) = 0
        [HideInInspector]_Surface("_Surface", Float) = 1
        [HideInInspector]_Blend("_Blend", Float) = 0
        [HideInInspector]_AlphaClip("_AlphaClip", Float) = 0
        [HideInInspector]_SrcBlend("_SrcBlend", Float) = 1
        [HideInInspector]_DstBlend("_DstBlend", Float) = 0
        [HideInInspector][ToggleUI]_ZWrite("_ZWrite", Float) = 0
        [HideInInspector]_ZWriteControl("_ZWriteControl", Float) = 0
        [HideInInspector]_ZTest("_ZTest", Float) = 4
        [HideInInspector]_Cull("_Cull", Float) = 0
        [HideInInspector]_AlphaToMask("_AlphaToMask", Float) = 0
        [HideInInspector]_QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector]_QueueControl("_QueueControl", Float) = -1
        [HideInInspector][NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}
        [HideInInspector]_BUILTIN_Surface("Float", Float) = 1
        [HideInInspector]_BUILTIN_Blend("Float", Float) = 0
        [HideInInspector]_BUILTIN_AlphaClip("Float", Float) = 0
        [HideInInspector]_BUILTIN_SrcBlend("Float", Float) = 1
        [HideInInspector]_BUILTIN_DstBlend("Float", Float) = 0
        [HideInInspector]_BUILTIN_ZWrite("Float", Float) = 0
        [HideInInspector]_BUILTIN_ZWriteControl("Float", Float) = 0
        [HideInInspector]_BUILTIN_ZTest("Float", Float) = 4
        [HideInInspector]_BUILTIN_CullMode("Float", Float) = 0
        [HideInInspector]_BUILTIN_QueueOffset("Float", Float) = 0
        [HideInInspector]_BUILTIN_QueueControl("Float", Float) = -1
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Transparent"
            "UniversalMaterialType" = "Unlit"
            "Queue"="Transparent"
            "DisableBatching"="False"
            "ShaderGraphShader"="true"
            "ShaderGraphTargetId"="UniversalUnlitSubTarget"
        }
        Pass
        {
            Name "Universal Forward"
            Tags
            {
            }
            Cull [_Cull]
            Blend [_SrcBlend] [_DstBlend]
            ZTest [_ZTest]
            ZWrite [_ZWrite]
            AlphaToMask [_AlphaToMask]
            HLSLPROGRAM
            #pragma target 2.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_fragment _ _SURFACE_TYPE_TRANSPARENT
            #pragma shader_feature_local_fragment _ _ALPHAPREMULTIPLY_ON
            #pragma shader_feature_local_fragment _ _ALPHAMODULATE_ON
            #pragma shader_feature_local_fragment _ _ALPHATEST_ON
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_TEXCOORD1
            #define VARYINGS_NEED_COLOR
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define _FOG_FRAGMENT 1
            #define REQUIRE_DEPTH_TEXTURE
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_UBER_PARALLAX
            #define VFX_SLOT_TANGENT_WS INTERP0
            #define VFX_SLOT_TEXCOORD0 INTERP1
            #define VFX_SLOT_COLOR INTERP2
            #define VFX_SLOT_POSITION_WS INTERP3
            #define VFX_SLOT_NORMAL_WS INTERP4
            #define VFX_SLOT_TEXCOORD1 INTERP5
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/UberParallax.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxURPPasses.hlsl"
            ENDHLSL
        }



    }
    SubShader
    {
        Tags
        {
            "RenderType"="Transparent"
            "BuiltInMaterialType" = "Unlit"
            "Queue"="Transparent"
            "ShaderGraphShader"="true"
            "ShaderGraphTargetId"="BuiltInUnlitSubTarget"
        }
        Pass
        {
            Name "Pass"
            Tags
            {
                "LightMode" = "ForwardBase"
            }
            Cull [_BUILTIN_CullMode]
            Blend [_BUILTIN_SrcBlend] [_BUILTIN_DstBlend]
            ZTest [_BUILTIN_ZTest]
            ZWrite [_BUILTIN_ZWrite]
            HLSLPROGRAM
            #pragma target 3.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_local_fragment _ _BUILTIN_SURFACE_TYPE_TRANSPARENT
            #pragma shader_feature_local_fragment _ _BUILTIN_ALPHAPREMULTIPLY_ON
            #pragma shader_feature_local_fragment _ _BUILTIN_AlphaClip
            #pragma shader_feature_local_fragment _ _BUILTIN_ALPHATEST_ON
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_TEXCOORD1
            #define VARYINGS_NEED_COLOR
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define BUILTIN_TARGET_API 1
            #define REQUIRE_DEPTH_TEXTURE
            #ifdef _BUILTIN_SURFACE_TYPE_TRANSPARENT
            #define _SURFACE_TYPE_TRANSPARENT _BUILTIN_SURFACE_TYPE_TRANSPARENT
            #endif
            #ifdef _BUILTIN_ALPHATEST_ON
            #define _ALPHATEST_ON _BUILTIN_ALPHATEST_ON
            #endif
            #ifdef _BUILTIN_AlphaClip
            #define _AlphaClip _BUILTIN_AlphaClip
            #endif
            #ifdef _BUILTIN_ALPHAPREMULTIPLY_ON
            #define _ALPHAPREMULTIPLY_ON _BUILTIN_ALPHAPREMULTIPLY_ON
            #endif
            #define VFX_PIPELINE_BUILTIN
            #define VFX_PASS_BUILTIN_UNLIT_FORWARD
            #define VFX_EFFECT_UBER_PARALLAX
            #define VFX_SLOT_TANGENT_WS INTERP0
            #define VFX_SLOT_TEXCOORD0 INTERP1
            #define VFX_SLOT_COLOR INTERP2
            #define VFX_SLOT_POSITION_WS INTERP3
            #define VFX_SLOT_NORMAL_WS INTERP4
            #define VFX_SLOT_TEXCOORD1 INTERP5
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/UberParallax.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.VfxUnlitShaderGUI"
    FallBack "Hidden/Shader Graph/FallbackError"
}
