Shader "Lordgame/VFX/ScreenDistortion"
{
    Properties
    {
        _DistortionMap("Distortion Texture", 2D) = "white" {}
        [ToggleUI]_UseDistortionNormalMap("Unpack Normals?", Float) = 1
        _DistortionIntensity("Distortion Strength", Float) = 0.25
        _AlphaMaskMap("Alpha Texture", 2D) = "white" {}
        _AlphaMaskChannel("Alpha Channel Picker", Vector) = (0, 0, 0, 1)
        [ToggleUI]_UsePolarCoordinates("Polar Coordinates", Float) = 0
        _DistortionUVPanSpeed("Distortion Panning", Vector) = (0, 0, 0, 0)
        _AlphaMaskUVPanSpeed("Alpha Panning", Vector) = (0, 0, 0, 0)
        [Toggle(VFX_KW_SOFT_PARTICLES)]_UseSoftParticles("Use Soft Alpha", Float) = 0
        _SoftParticlesFadeDistance("Soft Fade Factor", Range(0.0001, 3)) = 0.0001
        [HideInInspector]_QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector]_QueueControl("_QueueControl", Float) = -1
        [HideInInspector][NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}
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
            Cull Back
            Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZTest LEqual
            ZWrite Off
            HLSLPROGRAM
            #pragma target 2.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_local _ VFX_KW_SOFT_PARTICLES
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_COLOR
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define _FOG_FRAGMENT 1
            #define _SURFACE_TYPE_TRANSPARENT 1
            #define REQUIRE_DEPTH_TEXTURE
            #define REQUIRE_OPAQUE_TEXTURE
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_SCREEN_DISTORTION
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_COLOR INTERP1
            #define VFX_SLOT_POSITION_WS INTERP2
            #define VFX_SLOT_NORMAL_WS INTERP3
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/ScreenDistortion.hlsl"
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
            Cull Back
            Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZTest LEqual
            ZWrite Off
            ColorMask RGB
            HLSLPROGRAM
            #pragma target 3.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_local _ VFX_KW_SOFT_PARTICLES
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_COLOR
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define BUILTIN_TARGET_API 1
            #define _BUILTIN_SURFACE_TYPE_TRANSPARENT 1
            #define REQUIRE_DEPTH_TEXTURE
            #define REQUIRE_OPAQUE_TEXTURE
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
            #define VFX_EFFECT_SCREEN_DISTORTION
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_COLOR INTERP1
            #define VFX_SLOT_POSITION_WS INTERP2
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/ScreenDistortion.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }

    FallBack "Hidden/Shader Graph/FallbackError"
}
