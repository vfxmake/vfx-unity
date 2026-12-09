Shader "Lordgame/VFX/SurfaceOverlay"
{
    Properties
    {
        [HideInInspector]_UseMatcap("Use Matcap?", Float) = 1
        _MainTex("Main Texture", 2D) = "white" {}
        _MainTextureChannel("Main Texture Channel", Vector) = (1, 1, 1, 0)
        _MainAlphaChannel("Main Alpha Channel", Vector) = (0, 0, 0, 1)
        [Enum(X,0,Y,1,Z,2)]_GradientAxis("Gradient Axis", Float) = 0
        _GradientScale("Gradient Scale", Float) = 1
        _GradientOffset("Gradient Offset", Float) = 0
        [NoScaleOffset]_DetailNoiseMap("Detail Noise", 2D) = "white" {}
        [Enum(X,0,Y,1,Z,2)]_UVAxis("UV Direction", Float) = 0
        _DetailUVTiling("Detail Tiling", Vector) = (1, 1, 0, 0)
        _DetailNoiseUVPanSpeed("Detail Noise Panning", Vector) = (0, 0, 0, 0)
        [HDR]_DetailNoiseColor("Detail Noise Color", Color) = (1, 1, 1, 0)
        _DetailDistortionChannel("Detail Distortion Channel", Vector) = (0, 0, 0, 0)
        _DistortionIntensity("Distortion Intensity", Range(0, 3)) = 0
        _DetailMultiplyChannel("Detail Multiply Channel", Vector) = (0, 0, 0, 0)
        _DetailAdditiveChannel("Detail Additive Channel", Vector) = (0, 0, 0, 0)
        _DetailVertexOffsetChannel("Detail Vertex Offset Channel", Vector) = (0, 0, 0, 0)
        [HideInInspector]_UseFresnel("Use Fresnel?", Float) = 0
        _FresnelPower("Fresnel Power", Float) = 1
        _FresnelScale("Fresnel Scale", Float) = 1
        [ToggleUI]_InvertFresnel("Invert Fresnel?", Float) = 0
        [HDR]_FresnelColor("Fresnel Color", Color) = (1, 1, 1, 0)
        _LocalBoundsMinimum("LocalBounds Minimum", Vector) = (0, 0, 0, 0)
        _LocalBoundsMaximum("LocalBounds Maximum", Vector) = (0, 0, 0, 0)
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
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_CULLFACE
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define _FOG_FRAGMENT 1
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_SURFACE_OVERLAY
            #define VFX_SLOT_POSITION_WS INTERP0
            #define VFX_SLOT_NORMAL_WS INTERP1
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/SurfaceOverlay.hlsl"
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
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_CULLFACE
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
            #define VFX_EFFECT_SURFACE_OVERLAY
            #define VFX_SLOT_POSITION_WS INTERP0
            #define VFX_SLOT_NORMAL_WS INTERP1
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/SurfaceOverlay.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.VfxUnlitShaderGUI"
    FallBack "Hidden/Shader Graph/FallbackError"
}
