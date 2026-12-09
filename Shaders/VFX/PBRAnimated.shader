Shader "Lordgame/VFX/PBRAnimated"
{
    Properties
    {
        _BaseColorMap("Base Color Map", 2D) = "white" {}
        _BaseColorUVPanSpeed("Base Map Panning", Vector) = (0, 0, 0, 0)
        [HDR]_BaseColorTint("Base Color Tint", Color) = (1, 1, 1, 1)
        [ToggleUI]_UseBaseColorAsNormal("Use Base as Normal?", Float) = 0
        _BaseNormalStrength("Base Normal Strength", Float) = 0.1
        _SelfIlluminationIntensity("Self Ilumination Intensity", Range(0, 3)) = 0
        [ToggleUI]_DisableBaseEmission("Disable Base Color Emission", Float) = 0
        _Emission("Emission", 2D) = "white" {}
        _EmissionUVPanSpeed("Emission Panning", Vector) = (0, 0, 0, 0)
        [HDR]_EmissiveTint("Emissive Tint", Color) = (0, 0, 0, 0)
        [ToggleUI]_UseParticleEmission("Independent Emission x UV1.w x Vertex RGB", Float) = 0
        _Intensity("Emission Intensity", Float) = 0
        [Normal]_Normal("Normal", 2D) = "bump" {}
        _NormalUVPanSpeed("Normal Panning", Vector) = (0, 0, 0, 0)
        _NormalScale("Normal Scale", Range(0, 4)) = 1
        _OcclusionRoughnessMetallicMap("Occlusion Rough Meal", 2D) = "white" {}
        _PBRMaskUVPanSpeed("PBR Mask Panning", Vector) = (0, 0, 0, 0)
        _OcclusionScale("Occlusion Scale", Range(0, 2)) = 1
        _SmoothnessScale("Smoothness Scale", Range(0, 2)) = 1
        _MetallicScale("Metallic Scale", Range(0, 2)) = 1
        _AlphaClipping("Alpha Clipping", Float) = 0.5
        _DetailMap("Detail Map", 2D) = "white" {}
        _DetailUVPanSpeed("Detail Map Panning", Vector) = (0, 0, 0, 0)
        [Header(Noise Color)]
        [ToggleUI]_UseNoiseTint("Use Detail R Noise Color", Float) = 0
        [HDR]_NoiseTintA("Noise Color A", Color) = (1, 1, 1, 1)
        [HDR]_NoiseTintB("Noise Color B", Color) = (1, 1, 1, 1)
        _NoiseTintRange("Noise Color Smoothstep Min Max", Vector) = (0, 1, 0, 0)
        [Toggle(VFX_KW_SECOND_NOISE_TINT)]_UseSecondNoiseTint("Multiply Second Noise (Requires Noise Color)", Float) = 0
        _NoiseTintSecondMap("Second Noise R", 2D) = "white" {}
        _NoiseTintSecondPanning("Second Noise Panning (Before Tiling)", Vector) = (0, 0, 0, 0)
        _DissolveMap("Dissolve Map", 2D) = "white" {}
        _DetailDissolveChannel("Detail Dissolve Channel", Vector) = (1, 0, 0, 0)
        _DissolveFadeRange("Dissolve Fade Range", Vector) = (0.1, 1.1, 0, 0)
        _DetailVertexOffsetChannel("Detail Vertex Offset Channel", Vector) = (0, 0, 0, 0)
        // Retain serialized properties for existing materials. The old keywords did not select a code path.
        [HideInInspector]_UseLegacyErosionBypass("Disable Erosion? (Legacy)", Float) = 0
        [HideInInspector]_UseParticleInputs("IsParticle? (Legacy)", Float) = 1
        _DissolveAmount("Dissolve_Amount", Float) = 0
        [HideInInspector]_UseFresnel("Use Fresnel? (Legacy)", Float) = 0
        [HideInInspector]_FresnelPower("Fresnel Power", Float) = 5
        [HideInInspector]_FresnelIntensity("Fresnel Intensity", Float) = 2
        [HDR][HideInInspector]_FresnelColor("Fresnel Color", Color) = (0, 0, 0, 0)
        [HideInInspector]_InvertFresnel("Invert Fresnel?", Float) = 0
        [HideInInspector]_TintFresnel("Tint Fresnel?", Float) = 0
        _DetailDistortionChannel("Detail Distortion Channel", Vector) = (0.5, 0, 0, 0)
        _DistortionBaseIntensity("Distortion Base Intensity", Float) = 1
        _DistortionNormalIntensity("Distortion Normal Intensity", Float) = 1
        _DistortionDissolveIntensity("Distortion Dissolve Intensity", Float) = 0.5
        [HideInInspector]_UseCustomMainUVOffset("Use UV Offset? (Legacy)", Float) = 0
        [HideInInspector]_WorkflowMode("_WorkflowMode", Float) = 0
        [HideInInspector]_CastShadows("_CastShadows", Float) = 1
        [HideInInspector]_ReceiveShadows("_ReceiveShadows", Float) = 1
        [HideInInspector]_Surface("_Surface", Float) = 0
        [HideInInspector]_Blend("_Blend", Float) = 0
        [HideInInspector]_AlphaClip("_AlphaClip", Float) = 1
        [HideInInspector]_BlendModePreserveSpecular("_BlendModePreserveSpecular", Float) = 0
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
            "UniversalMaterialType" = "Lit"
            "Queue"="AlphaTest"
            "DisableBatching"="False"
            "ShaderGraphShader"="true"
            "ShaderGraphTargetId"="UniversalLitSubTarget"
        }
        Pass
        {
            Name "Universal Forward"
            Tags
            {
                "LightMode" = "UniversalForwardOnly"
            }
            Cull [_Cull]
            Blend [_SrcBlend] [_DstBlend]
            ZTest [_ZTest]
            ZWrite [_ZWrite]
            AlphaToMask [_AlphaToMask]
            HLSLPROGRAM
            // VFX Forward contract: no shadow reception, fixed per-pixel SH policy.
            #define _RECEIVE_SHADOWS_OFF 1
            #pragma target 2.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS _FORWARD_PLUS
            #pragma shader_feature_fragment _ _SURFACE_TYPE_TRANSPARENT
            #pragma shader_feature_local_fragment _ _ALPHAPREMULTIPLY_ON _ALPHAMODULATE_ON
            #pragma shader_feature_local_fragment _ _ALPHATEST_ON
            #pragma shader_feature_local_fragment _ _SPECULAR_SETUP
            #pragma shader_feature_local_fragment _ VFX_KW_SECOND_NOISE_TINT
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_TEXCOORD2
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_TEXCOORD1
            #define VARYINGS_NEED_COLOR
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define VARYINGS_NEED_CULLFACE
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD
            #define _FOG_FRAGMENT 1
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_PBR_ANIMATED
            #define VFX_SLOT_STATIC_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_DYNAMIC_LIGHTMAP_UV INTERP1
            #define VFX_SLOT_SH INTERP2
            #define VFX_SLOT_TANGENT_WS INTERP4
            #define VFX_SLOT_TEXCOORD0 INTERP5
            #define VFX_SLOT_TEXCOORD1 INTERP6
            #define VFX_SLOT_COLOR INTERP7
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP8
            #define VFX_SLOT_POSITION_WS INTERP9
            #define VFX_SLOT_NORMAL_WS INTERP10
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRAnimated.hlsl"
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
            "BuiltInMaterialType" = "Lit"
            "Queue"="AlphaTest"
            "ShaderGraphShader"="true"
            "ShaderGraphTargetId"="BuiltInLitSubTarget"
        }
        Pass
        {
            Name "BuiltIn Forward"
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
            // VFX: realtime directional + vertex lights; no baked or shadow variants.
            #pragma multi_compile _ VERTEXLIGHT_ON
            #define DIRECTIONAL 1
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_local_fragment _ _BUILTIN_SURFACE_TYPE_TRANSPARENT
            #pragma shader_feature_local_fragment _ _BUILTIN_ALPHAPREMULTIPLY_ON
            #pragma shader_feature_local_fragment _ _BUILTIN_AlphaClip
            #pragma shader_feature_local_fragment _ _BUILTIN_ALPHATEST_ON
            #pragma shader_feature_local_fragment _ VFX_KW_SECOND_NOISE_TINT
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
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
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define VARYINGS_NEED_CULLFACE
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD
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
            #define VFX_PASS_BUILTIN_FORWARD
            #define VFX_EFFECT_PBR_ANIMATED
            #define VFX_SLOT_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_SH INTERP1
            #define VFX_SLOT_TANGENT_WS INTERP2
            #define VFX_SLOT_TEXCOORD0 INTERP3
            #define VFX_SLOT_TEXCOORD1 INTERP4
            #define VFX_SLOT_COLOR INTERP5
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP6
            #define VFX_SLOT_SHADOW_COORD INTERP7
            #define VFX_SLOT_POSITION_WS INTERP8
            #define VFX_SLOT_NORMAL_WS INTERP9
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRAnimated.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }
        Pass
        {
            Name "BuiltIn ForwardAdd"
            Tags
            {
                "LightMode" = "ForwardAdd"
            }
            Blend SrcAlpha One, One One
            ZWrite Off
            HLSLPROGRAM
            #pragma target 3.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            // Preserve per-pixel point/spot/directional additions without shadow/cookie variants.
            #pragma multi_compile POINT SPOT DIRECTIONAL
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature_local_fragment _ _BUILTIN_SURFACE_TYPE_TRANSPARENT
            #pragma shader_feature_local_fragment _ _BUILTIN_AlphaClip
            #pragma shader_feature_local_fragment _ _BUILTIN_ALPHATEST_ON
            #pragma shader_feature_local_fragment _ VFX_KW_SECOND_NOISE_TINT
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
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
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define VARYINGS_NEED_CULLFACE
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD_ADD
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
            #define VFX_PASS_BUILTIN_FORWARD_ADD
            #define VFX_EFFECT_PBR_ANIMATED
            #define VFX_SLOT_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_SH INTERP1
            #define VFX_SLOT_TANGENT_WS INTERP2
            #define VFX_SLOT_TEXCOORD0 INTERP3
            #define VFX_SLOT_TEXCOORD1 INTERP4
            #define VFX_SLOT_COLOR INTERP5
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP6
            #define VFX_SLOT_SHADOW_COORD INTERP7
            #define VFX_SLOT_POSITION_WS INTERP8
            #define VFX_SLOT_NORMAL_WS INTERP9
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRAnimated.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.VfxLitShaderGUI"
    FallBack "Hidden/Shader Graph/FallbackError"
}
