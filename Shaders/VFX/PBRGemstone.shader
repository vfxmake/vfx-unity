Shader "Lordgame/VFX/PBRGemstone"
{
    Properties
    {
        [NoScaleOffset]_BaseColorMap("Base Color Map", 2D) = "white" {}
        [HDR]_BaseColorTint("Base Color Tint", Color) = (1, 1, 1, 1)
        _SelfIlluminationIntensity("Self Ilumination Intensity", Range(0, 3)) = 0
        [NoScaleOffset]_Emission("Emission", 2D) = "white" {}
        [HDR]_EmissiveTint("Emissive Tint", Color) = (0, 0, 0, 0)
        [Normal][NoScaleOffset]_Normal("Normal", 2D) = "bump" {}
        _NormalScale("Normal Scale", Range(0, 4)) = 1
        [NoScaleOffset]_OcclusionRoughnessMetallicMap("Occlusion Rough Meal", 2D) = "white" {}
        _OcclusionScale("Occlusion Scale", Range(1, 2)) = 1
        _SmoothnessScale("Smoothness Scale", Range(0, 2)) = 1
        _MetallicScale("Metallic Scale", Range(0, 2)) = 1
        _AlphaClipping("Alpha Clipping", Float) = 0.5
        [NoScaleOffset]_DetailMask("Detail Mask", 2D) = "white" {}
        [ToggleUI]_UseFresnel("Use Fresnel", Float) = 0
        _FresnelMasking("Fresnel Masking", Vector) = (0, 0, 0, 0)
        [HDR]_FresnelColor("Fresnel Color", Color) = (1, 1, 1, 0)
        _FresnelPower("Fresnel Power", Range(0.1, 10)) = 1
        [HDR]_ColorTop("Color Top", Color) = (1, 1, 1, 0)
        _ColorTopOffset("Color Top Offset", Range(0, 1)) = 0.7
        _ColorTopFade("Color Top Fade", Range(2, 12)) = 5
        [HDR]_ColorBottom("Color Bottom", Color) = (1, 1, 1, 0)
        _ColorBottomOffset("Color Bottom Offset", Range(0, 1)) = 0.25
        _ColorBottomFade("Color Bottom Fade", Range(2, 12)) = 5
        [ToggleUI]_ZGradientUp("Z Gradient Up", Float) = 0
        [HDR]_SSSColor("SSS Color", Color) = (1, 1, 1, 0)
        _SSSCenter("SSS Center", Vector) = (0, 0, 0, 0)
        _SSSRefraction("SSS Refraction", Float) = 0.5
        [NoScaleOffset]_ParallaxMap("Parallax Map", 2D) = "white" {}
        _ParallaxAmplitude("Parallax Amplitude", Float) = 20
        _ParallaxSteps("Parallax Steps", Float) = 5
        [HDR]_ParallaxColor("Parallax Color", Color) = (0, 0, 0, 0)
        _ParallaxTile("Parallax Tile", Vector) = (1, 1, 0, 0)
        _ParallaxOffset("Parallax Offset", Vector) = (1, 1, 0, 0)
        [NoScaleOffset]_GlitterMap("Glitter Map", 2D) = "white" {}
        [HDR]_GlitterColor("Glitter Color", Color) = (2, 2, 2, 0)
        _GlitterScale("Glitter Scale", Vector) = (7, 7, 0, 0)
        _GlitterUVRotateSpeed("Glitter Rotator Speed", Float) = 10
        _GlitterOffset("Glitter Offset", Float) = 1
        [ToggleUI]_Refraction("Refraction", Float) = 0
        _RefractionPower("Refraction Power", Range(0, 1)) = 0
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
            Cull Back
            Blend One Zero
            ZTest LEqual
            ZWrite On
            AlphaToMask On
            HLSLPROGRAM
            // VFX Forward contract: no shadow reception, fixed per-pixel SH policy.
            #define _RECEIVE_SHADOWS_OFF 1
            #pragma target 2.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _FORWARD_PLUS
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_TEXCOORD2
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD
            #define _FOG_FRAGMENT 1
            #define _ALPHATEST_ON 1
            #define REQUIRE_OPAQUE_TEXTURE
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_PBR_GEMSTONE
            #define VFX_SLOT_STATIC_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_DYNAMIC_LIGHTMAP_UV INTERP1
            #define VFX_SLOT_SH INTERP2
            #define VFX_SLOT_TANGENT_WS INTERP4
            #define VFX_SLOT_TEXCOORD0 INTERP5
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP6
            #define VFX_SLOT_POSITION_WS INTERP7
            #define VFX_SLOT_NORMAL_WS INTERP8
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRGemstone.hlsl"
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
            Cull Back
            Blend One Zero
            ZTest LEqual
            ZWrite On
            HLSLPROGRAM
            #pragma target 3.0
            #pragma multi_compile_instancing
            #pragma multi_compile_fog
            // VFX: realtime directional + vertex lights; no baked or shadow variants.
            #pragma multi_compile _ VERTEXLIGHT_ON
            #define DIRECTIONAL 1
            #pragma vertex vert
            #pragma fragment frag
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD
            #define BUILTIN_TARGET_API 1
            #define _BUILTIN_AlphaClip 1
            #define _BUILTIN_ALPHATEST_ON 1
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
            #define VFX_PASS_BUILTIN_FORWARD
            #define VFX_EFFECT_PBR_GEMSTONE
            #define VFX_SLOT_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_SH INTERP1
            #define VFX_SLOT_TANGENT_WS INTERP2
            #define VFX_SLOT_TEXCOORD0 INTERP3
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP4
            #define VFX_SLOT_SHADOW_COORD INTERP5
            #define VFX_SLOT_POSITION_WS INTERP6
            #define VFX_SLOT_NORMAL_WS INTERP7
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRGemstone.hlsl"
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
            #define _NORMALMAP 1
            #define _NORMAL_DROPOFF_TS 1
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TANGENT_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_FORWARD_ADD
            #define BUILTIN_TARGET_API 1
            #define _BUILTIN_AlphaClip 1
            #define _BUILTIN_ALPHATEST_ON 1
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
            #define VFX_PASS_BUILTIN_FORWARD_ADD
            #define VFX_EFFECT_PBR_GEMSTONE
            #define VFX_SLOT_LIGHTMAP_UV INTERP0
            #define VFX_SLOT_SH INTERP1
            #define VFX_SLOT_TANGENT_WS INTERP2
            #define VFX_SLOT_TEXCOORD0 INTERP3
            #define VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT INTERP4
            #define VFX_SLOT_SHADOW_COORD INTERP5
            #define VFX_SLOT_POSITION_WS INTERP6
            #define VFX_SLOT_NORMAL_WS INTERP7
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/PBRGemstone.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }
    CustomEditor "LordGame.Vfx.Shaders.Editor.VfxLitShaderGUI"
    FallBack "Hidden/Shader Graph/FallbackError"
}
