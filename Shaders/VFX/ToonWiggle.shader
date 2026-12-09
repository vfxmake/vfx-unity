Shader "Lordgame/VFX/ToonWiggle"
{
    Properties
    {
        [NoScaleOffset]_BaseColorMap("Base Color Map", 2D) = "white" {}
        [HDR]_BaseColorTint("Base Color Tint", Color) = (1, 1, 1, 1)
        [Normal][NoScaleOffset]_Normal("Normal", 2D) = "bump" {}
        _NormalScale("Normal Scale", Range(0, 4)) = 4
        [NoScaleOffset]_OcclusionRoughnessMetallicMap("Occlusion Rough Meal", 2D) = "white" {}
        _OcclusionScale("Occlusion Scale", Range(1, 2)) = 1
        _SmoothnessScale("Smoothness Scale", Range(0, 2)) = 1
        _MetallicScale("Metallic Scale", Range(0, 2)) = 1
        _AlphaClipping("Alpha Clipping", Float) = 0.5
        _ToonMatcapIntensity("Global Toon Matcap Intensity", Range(0.5, 10)) = 1
        [NoScaleOffset]_ToonMatcapMap("Global Toon Matcap", 2D) = "white" {}
        [NoScaleOffset]_MetallicMatcap("Metallic Matcap", 2D) = "white" {}
        [NoScaleOffset]_SmoothnessMatcap("Smoothness Matcap", 2D) = "white" {}
        _MetalColor("Metal Color", Color) = (0.8820755, 0.9805058, 1, 1)
        _RimLightSize("Rimlight Size", Float) = 0.4
        [HDR]_RimLightColor("Rimlight Color", Color) = (0.2070577, 0.4433962, 0.4268111, 0)
        _RimLightPower("Rimlight Power", Float) = 2
        [HideInInspector]_UseAlphaBlendedRimLight("Alpha Blended Rimlight", Float) = 0
        _WiggleFrequency("Wiggle Frequency", Float) = 1
        _WiggleSpeed("Wiggle Speed", Float) = 1
        _WiggleAmplitude("Wiggle Amplitude", Float) = 1
        [HideInInspector]_CastShadows("_CastShadows", Float) = 1
        [HideInInspector]_Surface("_Surface", Float) = 0
        [HideInInspector]_Blend("_Blend", Float) = 0
        [HideInInspector]_AlphaClip("_AlphaClip", Float) = 1
        [HideInInspector]_SrcBlend("_SrcBlend", Float) = 1
        [HideInInspector]_DstBlend("_DstBlend", Float) = 0
        [HideInInspector][ToggleUI]_ZWrite("_ZWrite", Float) = 1
        [HideInInspector]_ZWriteControl("_ZWriteControl", Float) = 0
        [HideInInspector]_ZTest("_ZTest", Float) = 4
        [HideInInspector]_Cull("_Cull", Float) = 2
        [HideInInspector]_AlphaToMask("_AlphaToMask", Float) = 1
        [HideInInspector]_QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector]_QueueControl("_QueueControl", Float) = -1
        [HideInInspector][NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}
        [HideInInspector]_BUILTIN_Surface("Float", Float) = 0
        [HideInInspector]_BUILTIN_Blend("Float", Float) = 0
        [HideInInspector]_BUILTIN_AlphaClip("Float", Float) = 1
        [HideInInspector]_BUILTIN_SrcBlend("Float", Float) = 1
        [HideInInspector]_BUILTIN_DstBlend("Float", Float) = 0
        [HideInInspector]_BUILTIN_ZWrite("Float", Float) = 1
        [HideInInspector]_BUILTIN_ZWriteControl("Float", Float) = 0
        [HideInInspector]_BUILTIN_ZTest("Float", Float) = 4
        [HideInInspector]_BUILTIN_CullMode("Float", Float) = 2
        [HideInInspector]_BUILTIN_QueueOffset("Float", Float) = 0
        [HideInInspector]_BUILTIN_QueueControl("Float", Float) = -1
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque"
            "UniversalMaterialType" = "Unlit"
            "Queue"="AlphaTest"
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
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define _FOG_FRAGMENT 1
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_TOON_WIGGLE
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_POSITION_WS INTERP1
            #define VFX_SLOT_NORMAL_WS INTERP2
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/ToonWiggle.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxURPPasses.hlsl"
            ENDHLSL
        }



    }
    SubShader
    {
        Tags
        {
            "RenderType"="Opaque"
            "BuiltInMaterialType" = "Unlit"
            "Queue"="AlphaTest"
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
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define BUILTIN_TARGET_API 1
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
            #define VFX_EFFECT_TOON_WIGGLE
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_POSITION_WS INTERP1
            #define VFX_SLOT_NORMAL_WS INTERP2
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/ToonWiggle.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.VfxUnlitShaderGUI"
    FallBack "Hidden/Shader Graph/FallbackError"
}
