Shader "Lordgame/VFX/Uber"
{
    Properties
    {
        _MainTex("Main Texture", 2D) = "white" {}
        // TEXCOORD2.xy = next-frame UV; TEXCOORD2.z = blend [0,1].
        // Mutually exclusive with Mask/Secondary Custom UV, which also use TEXCOORD2.
        // Existing TEXCOORD0.zw and TEXCOORD1 controls retain their original meaning.
        [ToggleUI]_UseFlipbookBlending("Blend Adjacent Flipbook Frames (RGBA)", Float) = 0
        _MainTextureChannel("Main Texture Channel", Vector) = (1, 1, 1, 0)
        _MainAlphaChannel("Main Alpha Channel", Vector) = (0, 0, 0, 1)
        _MainUVPanSpeed("Main Texture Panning", Vector) = (0, 0, 0, 0)
        _Desaturate("Desaturate?", Range(0, 1)) = 0
        [Header(Nonlinear U)]
        [ToggleUI]_UseUPower("Use Nonlinear U", Float) = 0
        _UPower("U Exponent (Positive)", Float) = 1
        // Base U is clamped and powered BEFORE rotation, pan, Custom offsets and ST.
        // X Main, Y Secondary, Z Mask, W Detail (vertex and fragment). No new keywords.
        _UPowerTargets("U Power Targets (Main, Secondary, Mask, Detail)", Vector) = (1, 1, 0, 0)
        [Toggle(VFX_KW_SOFT_PARTICLES)]_UseSoftParticles("Use Soft Particles?", Float) = 0
        _SoftParticlesFadeDistance("Soft Fade Factor", Range(0.1, 3)) = 0.1
        [Toggle(VFX_KW_ALPHA_OVERRIDE)]_UseAlphaOverrideMap("Use Alpha Override?", Float) = 0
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
        // Direction only. Zero channel weights or UV1.z still disable displacement.
        [ToggleUI]_UseXYZVertexOffset("Use XYZ Vertex Offset (Direction Only)", Float) = 0
        [ToggleUI]_UseLegacyColorRamp("Use Color Ramping?", Float) = 0
        [HDR]_RampHighColor("Highs", Color) = (1, 1, 1, 0)
        _RampHighPoint("Middle Point Highs", Range(-1, 0.99)) = 0.5
        [HDR]_RampMidColor("Middles", Color) = (0.5019608, 0.5019608, 0.5019608, 0)
        _RampLowPoint("Middle Point Lows", Range(-1, 0.99)) = 0.5
        [HDR]_RampLowColor("Lows", Color) = (0, 0, 0, 0)
        [ToggleUI]_UseFresnel("Use Fresnel?", Float) = 0
        _FresnelPower("Fresnel Power", Float) = 1
        _FresnelScale("Fresnel Scale", Float) = 1
        [ToggleUI]_InvertFresnel("Invert Fresnel?", Float) = 0
        [HDR]_FresnelColor("Fresnel Color", Color) = (1, 1, 1, 0)
        [ToggleUI]_TintFresnel("Tint Fresnel?", Float) = 0
        [ToggleUI]_UseCustomMainUVOffset("Use UV Offset?", Float) = 0
        [ToggleUI]_UseLegacyErosionBypass("Disable Erosion?", Float) = 0
        [Header(Texture Ramp)]
        // Material-uniform dynamic branch; ToggleUI does not create a shader keyword.
        [ToggleUI]_UseTextureRamp("Use Texture Ramp (Overrides Color Ramping)", Float) = 0
        [NoScaleOffset]_TextureRampMap("Texture Ramp (RGB, single row)", 2D) = "white" {}
        // X: U at input luminance 0 (dark endpoint).
        // Y: U at input luminance 1 (light endpoint); Y < X reverses the ramp.
        // Z: minimum sampling U. W: maximum sampling U. Require Z <= W.
        _TextureRampRemap("Ramp Remap (DarkU, LightU, MinU, MaxU)", Vector) = (0, 1, 0, 1)
        [Header(Sprite RGB Palette and Dual Alpha)]
        [ToggleUI]_UseSpritePalette("Use Sprite Palette and Dual Alpha", Float) = 0
        [HDR]_SpritePaletteBase("Palette Base (Black Texels)", Color) = (0, 0, 0, 1)
        [HDR]_SpritePaletteBlue("Palette B", Color) = (0, 0, 1, 1)
        [HDR]_SpritePaletteGreen("Palette G", Color) = (0, 1, 0, 1)
        [HDR]_SpritePaletteRed("Palette R", Color) = (1, 0, 0, 1)
        _SpritePaletteGain("Palette RGB Gain", Vector) = (1, 1, 1, 0)
        _SpriteErosionWidth("Main Alpha Erosion Width", Float) = 1
        [Header(Secondary Texture)]
        // Dynamic branches only: existing materials keep their original path.
        [ToggleUI]_UseSecondaryTexture("Use Secondary Texture", Float) = 0
        _SecondaryMap("Secondary Texture (RGB Add, Alpha Multiply)", 2D) = "white" {}
        [HDR]_SecondaryColor("Secondary Tint and Intensity (RGB Only)", Color) = (1, 1, 1, 1)
        _SecondaryPower("Secondary RGB Power (Positive)", Float) = 1
        // X/Y: U/V pan speeds in UV units per second BEFORE texture ST.
        // Z: static rotation in degrees about (0.5, 0.5).
        // W: influence of pure Detail distortion; 0 disables, 1 uses the full offset.
        _SecondaryUVParams("Secondary UV (PanU, PanV, Degrees, Distortion)", Vector) = (0, 0, 0, 0)
        // GPU TEXCOORD2.zw, not Unity's Custom2 module or Mesh.uv2 property.
        [ToggleUI]_UseSecondaryCustomUV("Secondary Custom UV (TEXCOORD2.zw)", Float) = 0
        [Header(Noise Shape and Color)]
        // Opt-in per layer. Shaped paths sample LOD0, retaining the texture's sampler.
        [Enum(LegacyRGBA,0,RawNoiseR,1,PackedShapeRGB,2)]_MainNoiseMode("Main Noise Input", Float) = 0
        [Enum(LegacyRGBA,0,RawNoiseR,1,PackedShapeRGB,2)]_SecondaryNoiseMode("Secondary Noise Input", Float) = 0
        _NoiseShapeRange("Noise Remap (Low, High)", Vector) = (0, 1, 0, 0)
        _NoiseColorRange("Color Remap (Low, High, Enable)", Vector) = (0, 1, 0, 0)
        [HDR]_NoiseColorA("Noise Low Color", Color) = (0, 0, 0, 1)
        [HDR]_NoiseColorB("Noise High Color", Color) = (1, 1, 1, 1)
        [Enum(Shaped,0,Raw,1)]_NoiseAlphaSource("Noise Alpha Source", Float) = 0
        [Header(Linear Dissolve)]
        // Linear dissolve takes precedence over the legacy erosion controls.
        [ToggleUI]_UseLinearDissolve("Linear Dissolve (Overrides Legacy Erosion)", Float) = 0
        _LinearDissolveWidth("Linear Dissolve Slope (Positive)", Float) = 1
        // New mode only; legacy mode always retains its original vertex Alpha multiply.
        [ToggleUI]_DissolveMultiplyVertexAlpha("Linear Dissolve Also Multiplies Vertex Alpha", Float) = 0
        [HDR]_DissolveEdgeColor("Dissolve Edge Tint and Intensity (RGB Only)", Color) = (0, 0, 0, 1)
        [ToggleUI]_UseSeparateDissolveTexture("Linear Dissolve Separate Texture (Otherwise Detail R)", Float) = 0
        _DissolveMap("Linear Dissolve Texture (Raw R)", 2D) = "white" {}
        // Independent map only. X/Y: pre-ST U/V speeds in UV units per second.
        // Z: degrees about (0.5, 0.5). W: pure Detail distortion influence (0 off, 1 full).
        _DissolveUVParams("Dissolve UV (PanU, PanV, Degrees, Distortion)", Vector) = (0, 0, 0, 0)
        // Applies to all Detail uses, both vertex and fragment, before original pan/ST.
        // Independent of linear dissolve; zero preserves the original Detail path.
        _DetailUVRotation("Detail UV Rotation (Degrees, Vertex and Fragment)", Float) = 0
        [Header(Facing Alpha)]
        // Material-uniform dynamic branches only; no algorithm keywords.
        [ToggleUI]_UseFacingAlpha("Use Facing Alpha", Float) = 0
        [Enum(Linear,0,Power,1)]_FacingAlphaMode("Facing Alpha Mode", Float) = 0
        // X/Y: linear endpoints; unequal, may be reversed. Linear mode reads only XY.
        // Z: positive power. W: nonnegative strength (may exceed 1). Power mode reads only ZW.
        _FacingAlphaParams("Facing Alpha (Min, Max, Power, Strength)", Vector) = (0, 1, 1, 1)
        [ToggleUI]_FacingAlphaFlipBackface("Facing Alpha Flip Backface Normal", Float) = 0
        // Applied after the selected curve, strength and saturation; independent of RGB Fresnel.
        [ToggleUI]_FacingAlphaInvert("Facing Alpha Invert Final Mask", Float) = 0
        [Header(Main and Mask UV)]
        // Each rotation affects only its base UV0.xy, before pan/Custom/Detail/ST.
        _MainUVRotation("Main UV Rotation (Degrees)", Float) = 0
        [Enum(Off,0,Material,1,ParticleUV1W,2)]_MainUVScaleMode("Main UV Center Scale Source", Float) = 0
        _MainUVScale("Main UV Center Scale (Signed)", Float) = 1
        _AlphaOverrideUVRotation("Mask UV Rotation (Degrees)", Float) = 0
        // Pure Detail only: excludes main Custom and procedural Warp. 0 off, 1 full.
        _AlphaOverrideDistortionInfluence("Mask Detail Distortion Influence", Float) = 0
        // GPU TEXCOORD2.xy; Secondary keeps zw and vertex displacement keeps UV1.z.
        [ToggleUI]_UseAlphaOverrideCustomUV("Mask Custom UV (TEXCOORD2.xy)", Float) = 0
        [Header(Procedural Warp)]
        [ToggleUI]_UseProceduralWarp("Use Procedural Warp (Main Only)", Float) = 0
        // X/Y: noise U/V pan speeds before Scale. Z: noise Scale (signed).
        // W: signed UV strength AFTER main ST. Zero strength skips the noise.
        _ProceduralWarpParams("Procedural Warp (PanU, PanV, Scale, Strength)", Vector) = (0, 0, 1, 0)
        [Header(Dynamic Density Field)]
        // Separate variant: OFF compiles out this uncommon surface feature.
        // ON replaces texture color/alpha, Ramp and erosion; keeps soft particles.
        [Toggle(VFX_KW_DYNAMIC_DENSITY)]_UseDynamicDensity("Dynamic Density (Overrides Texture Surface)", Float) = 0
        _DensityColorParams("Color Field (Scale, Mix, Exponent, Speed)", Vector) = (20, 0.5, 5, 1)
        _DensityAlphaParams("Alpha Field (Scale, Mix, Exponent, Speed)", Vector) = (10, 0.5, 5, 1)
        [HDR]_DensityColorA("Density Color A", Color) = (0,0,0,1)
        [HDR]_DensityColorB("Density Color B", Color) = (1,1,1,1)
        [HDR]_DensityIntensity("Density RGB Intensity", Color) = (1,1,1,1)
        // This mode exclusively interprets TEXCOORD0.zw as the two speeds.
        [ToggleUI]_DensityCustomSpeed("Density Custom Speeds (UV0.zw)", Float) = 0
        _DensityUVWeightPower("Color UV Product Exponent (0 Disables)", Float) = 0
        [ToggleUI]_DensityUseRadialMask("Density Radial Alpha Mask", Float) = 1
        _DensityRadialParams("Radial (Center X, Center Y, Radius, Exponent)", Vector) = (0.5,0.5,0.5,1)
        [Header(Depth Fade Mode)]
        // Both modes require the original VFX_KW_SOFT_PARTICLES switch. No new keyword.
        [Enum(LinearEye,0,RawDevice,1)]_DepthFadeMode("Depth Fade Mode (Requires Soft Particles)", Float) = 0
        _DeviceDepthFadeMultiplier("Device Depth Difference Multiplier", Float) = 100
        // Valid input must be > 0. Do not silently approximate source Max=0 materials.
        _DeviceDepthFadeDivisor("Device Depth Fade Divisor (Positive)", Float) = 1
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
            #pragma shader_feature_local_fragment _ VFX_KW_SOFT_PARTICLES
            #pragma shader_feature_local_fragment _ VFX_KW_ALPHA_OVERRIDE
            #pragma shader_feature_local_fragment _ VFX_KW_DYNAMIC_DENSITY
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_TEXCOORD2
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_TEXCOORD1
            #define VARYINGS_NEED_TEXCOORD2
            #define VARYINGS_NEED_COLOR
            #define VARYINGS_NEED_CULLFACE
            #define FEATURES_GRAPH_VERTEX
            #define SHADERPASS SHADERPASS_UNLIT
            #define _FOG_FRAGMENT 1
            #define REQUIRE_DEPTH_TEXTURE
            #define VFX_PIPELINE_URP
            #define VFX_PASS_URP_FORWARD
            #define VFX_EFFECT_UBER
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_TEXCOORD1 INTERP1
            #define VFX_SLOT_COLOR INTERP2
            #define VFX_SLOT_POSITION_WS INTERP3
            #define VFX_SLOT_NORMAL_WS INTERP4
            #define VFX_SLOT_TEXCOORD2 INTERP5
            #define VFX_PASS_GROUP_COLOR
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/Uber.hlsl"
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
            #pragma shader_feature_local_fragment _ VFX_KW_SOFT_PARTICLES
            #pragma shader_feature_local_fragment _ VFX_KW_ALPHA_OVERRIDE
            #pragma shader_feature_local_fragment _ VFX_KW_DYNAMIC_DENSITY
            #define ATTRIBUTES_NEED_NORMAL
            #define ATTRIBUTES_NEED_TANGENT
            #define ATTRIBUTES_NEED_TEXCOORD0
            #define ATTRIBUTES_NEED_TEXCOORD1
            #define ATTRIBUTES_NEED_TEXCOORD2
            #define ATTRIBUTES_NEED_COLOR
            #define VARYINGS_NEED_POSITION_WS
            #define VARYINGS_NEED_NORMAL_WS
            #define VARYINGS_NEED_TEXCOORD0
            #define VARYINGS_NEED_TEXCOORD1
            #define VARYINGS_NEED_TEXCOORD2
            #define VARYINGS_NEED_COLOR
            #define VARYINGS_NEED_CULLFACE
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
            #define VFX_EFFECT_UBER
            #define VFX_SLOT_TEXCOORD0 INTERP0
            #define VFX_SLOT_TEXCOORD1 INTERP1
            #define VFX_SLOT_COLOR INTERP2
            #define VFX_SLOT_POSITION_WS INTERP3
            #define VFX_SLOT_NORMAL_WS INTERP4
            #define VFX_SLOT_TEXCOORD2 INTERP5
            #define VFX_PASS_GROUP_COLOR
            #include "ShaderLibrary/VfxPipeline.hlsl"
            #include "ShaderLibrary/VfxTypes.hlsl"
            #include "ShaderLibrary/Effects/Uber.hlsl"
            #include "ShaderLibrary/Passes/VfxPassCommon.hlsl"
            #include "ShaderLibrary/Passes/VfxBuiltInPasses.hlsl"
            ENDHLSL
        }



    }

    FallBack "Hidden/Shader Graph/FallbackError"
}
