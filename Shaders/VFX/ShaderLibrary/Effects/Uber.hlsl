CBUFFER_START(UnityPerMaterial)
float4 _MainTex_TexelSize;
float4 _MainTex_ST;
float4 _MainTextureChannel;
float4 _MainAlphaChannel;
float2 _MainUVPanSpeed;
float _Desaturate;
float _SoftParticlesFadeDistance;
float4 _AlphaOverrideMap_TexelSize;
float4 _AlphaOverrideMap_ST;
float4 _AlphaOverrideChannel;
float2 _AlphaOverrideUVPanSpeed;
float4 _DetailNoiseMap_TexelSize;
float4 _DetailNoiseMap_ST;
float2 _DetailNoiseUVPanSpeed;
float4 _DetailDistortionChannel;
float _DistortionIntensity;
float4 _DetailMultiplyChannel;
float _MultiplyNoiseDesaturation;
float4 _DetailAdditiveChannel;
float4 _DetailDissolveChannel;
float4 _DetailVertexOffsetChannel;
float4 _RampHighColor;
float _RampHighPoint;
float4 _RampMidColor;
float _RampLowPoint;
float4 _RampLowColor;
float _FresnelPower;
float _FresnelScale;
float4 _FresnelColor;
half2 _DissolveFadeRange;
float _AlphaClipThreshold;
float _InvertFresnel;
float _TintFresnel;
// Default 0 preserves the existing Piloto color algorithm without material migration.
float _UseTextureRamp;
// XY: U coordinates at input luminance 0/1. ZW: final U clamp bounds (min/max).
// Defaults to (0, 1, 0, 1); use X > Y for a reversed ramp. Require Z <= W.
float4 _TextureRampRemap;
// Append uniformly across variants; default-off needs no material migration.
float _UseSecondaryTexture;
float4 _SecondaryMap_ST;
float4 _SecondaryColor; // RGB tint/intensity; A deliberately unused.
float _SecondaryPower; // Positive RGB exponent; never applied to Alpha.
// XY: pre-ST U/V pan speeds. Z: degrees about UV center. W: Detail distortion influence.
float4 _SecondaryUVParams;
float _UseSecondaryCustomUV; // GPU TEXCOORD2.zw; UV1.z remains vertex displacement.
// Uniform layout across variants. All new operations are opt-in; no new keywords.
float _UseLinearDissolve;
float _LinearDissolveWidth; // Positive slope, not reciprocal width.
float _DissolveMultiplyVertexAlpha; // New mode only; VertexColor.a always drives its threshold.
float4 _DissolveEdgeColor; // HDR RGB tint/intensity; A ignored.
float _UseSeparateDissolveTexture; // New mode: 0 uses existing Detail.r, >0.5 samples own map.
float4 _DissolveMap_ST;
// Independent map only: XY pre-ST pan speeds, Z center rotation degrees, W pure Detail influence.
float4 _DissolveUVParams;
float _DetailUVRotation; // Degrees before original pan/ST, vertex and fragment; zero is legacy.
// Uniform across variants; default-off leaves the original Alpha path untouched.
float _UseFacingAlpha;
float _FacingAlphaMode; // 0: linear endpoints. 1: power curve.
// X/Y: unequal linear endpoints (reversed allowed); Z: positive power; W: nonnegative strength.
float4 _FacingAlphaParams;
float _FacingAlphaFlipBackface; // Local normal flip only; FaceSign is 1/0, not +/-1.
float _FacingAlphaInvert; // 1-F AFTER curve, strength and saturation.
float _MainUVRotation; // Degrees about (0.5, 0.5), before main offset/pan/ST.
float _AlphaOverrideUVRotation; // Independent Mask base UV rotation in degrees.
float _AlphaOverrideDistortionInfluence; // Pure Detail multiplier; no main Custom or Warp.
float _UseAlphaOverrideCustomUV; // GPU TEXCOORD2.xy; Secondary retains zw.
float _UseProceduralWarp; // Main RGBA only; material-uniform dynamic switch.
// X/Y: pre-scale noise pan. Z: signed noise scale. W: signed POST-main-ST UV strength.
float4 _ProceduralWarpParams;
float _DepthFadeMode; // Under original VFX_KW_SOFT_PARTICLES: 0 legacy linear, 1 raw device.
float _DeviceDepthFadeMultiplier; // Raw depth difference multiplier, NOT world distance.
float _DeviceDepthFadeDivisor; // Positive divisor. No epsilon/fallback for invalid zero.
float _UseXYZVertexOffset; // Default 0: legacy normal direction. >0.5: unnormalized object-space (1,1,1).
// Default off, same CBUFFER in every pass. No additional shader keyword.
// TEXCOORD2.xyz is reserved for next UV + frame blend when enabled.
float _UseFlipbookBlending;
float _UseUPower;
float _UPower;
float4 _UPowerTargets;
// Keep CBUFFER layout identical in ON/OFF variants.
float _UseDynamicDensity;
float4 _DensityColorParams, _DensityAlphaParams;
float4 _DensityColorA, _DensityColorB, _DensityIntensity;
float _DensityCustomSpeed, _DensityUVWeightPower, _DensityUseRadialMask;
float4 _DensityRadialParams;
// Ordinary Main only. Zero/negative scales are valid; default mode 0 preserves legacy UVs.
float _MainUVScaleMode;
float _MainUVScale;
// Per-layer opt-in; identical layout in every pass, no new keyword variants.
float _MainNoiseMode, _SecondaryNoiseMode;
float4 _NoiseShapeRange, _NoiseColorRange;
float4 _NoiseColorA, _NoiseColorB;
float _NoiseAlphaSource;
float _UseSpritePalette, _SpriteErosionWidth;
float4 _SpritePaletteBase, _SpritePaletteBlue, _SpritePaletteGreen, _SpritePaletteRed;
float4 _SpritePaletteGain;
float _UseLegacyColorRamp;
float _UseCustomMainUVOffset;
float _UseLegacyErosionBypass;
float _UseFresnel;
CBUFFER_END
SAMPLER(SamplerState_Linear_Repeat);
TEXTURE2D(_MainTex);
SAMPLER(sampler_MainTex);
TEXTURE2D(_AlphaOverrideMap);
SAMPLER(sampler_AlphaOverrideMap);
TEXTURE2D(_DetailNoiseMap);
SAMPLER(sampler_DetailNoiseMap);

#include "../Features/VfxChannels.hlsl"
#include "../Features/SoftParticles.hlsl"
#include "../Features/UberCommon.hlsl"
#include "../Features/NoiseShape.hlsl"
#include "../Features/SecondaryTexture.hlsl"
#include "../Features/LinearDissolve.hlsl"
#include "../Features/FacingAlpha.hlsl"
#if !defined(VFX_KW_DYNAMIC_DENSITY)
#include "../Features/ProceduralUVWarp.hlsl"
#endif
#include "../Features/DeviceDepthFade.hlsl"
#if defined(VFX_KW_DYNAMIC_DENSITY)
#include "../Features/DynamicDensity.hlsl"
#endif

#ifdef VFX_PASS_GROUP_COLOR
#include "../Features/TextureRamp.hlsl"

// Preserve the legacy Ramp/Detail operations and vertex-color/brightness order.
float3 VfxLegacyUberColor(float3 baseColor, float4 detailSample, float3 vertexColor, float brightness)
{
    UNITY_BRANCH if (_UseLegacyColorRamp > 0.5)
        baseColor = VfxRamp(baseColor, VfxHDRColor(_RampLowColor), VfxHDRColor(_RampMidColor), VfxHDRColor(_RampHighColor), _RampHighPoint, _RampLowPoint);
    else
    {
        float4 channelWeights = _DetailMultiplyChannel;
        if ((channelWeights.r + channelWeights.g) + (channelWeights.b + channelWeights.a) > 0)
            baseColor *= VfxDesaturate((detailSample * channelWeights).rgb, _MultiplyNoiseDesaturation);
        baseColor += VfxDesaturate((detailSample * _DetailAdditiveChannel).rgb, 1.0);
    }
    return (baseColor * vertexColor) * brightness;
}
#endif

#ifdef SCENEPICKINGPASS
float4 _SelectionID;
#endif
#ifdef SCENESELECTIONPASS
int _ObjectId;
int _PassValue;
#endif

// Disabled path returns the original UV, including coordinates outside [0,1].
// Power=1 with the toggle ON still clamps U, matching the source trail operation.
float2 VfxUberUPower(float2 uv, float target)
{
    UNITY_BRANCH if (_UseUPower > 0.5 && target > 0.5)
        uv.x = saturate(pow(saturate(uv.x), max(_UPower, 0.0001)));
    return uv;
}

// Apply the same main-texture coordinate operations to each frame, before RGBA blending.
// Detail/Custom offset is shared; procedural warp is evaluated at each frame's base UV.
#if !defined(VFX_KW_DYNAMIC_DENSITY)
float4 VfxUberSampleMain(float2 uv, float2 offsetUV, float timeSeconds, float particleScale)
{
    uv = VfxUberUPower(uv, _UPowerTargets.x);
    float2 centeredUV = uv;
    UNITY_BRANCH if (_MainUVRotation != 0.0)
        centeredUV = VfxDissolveRotateUV(uv, _MainUVRotation);
    UNITY_BRANCH if (_MainUVScaleMode > 0.5)
    {
        float scale = _MainUVScaleMode > 1.5 ? particleScale : _MainUVScale;
        centeredUV = (centeredUV - 0.5) * scale + 0.5;
    }
    float2 mainUV = centeredUV + offsetUV + _MainUVPanSpeed * timeSeconds;
    float2 sampleUV = mainUV * _MainTex_ST.xy + _MainTex_ST.zw;
    UNITY_BRANCH if (_UseProceduralWarp > 0.5 && _ProceduralWarpParams.w != 0.0)
    {
        float2 noiseUV = VfxProceduralWarpUV(uv, _ProceduralWarpParams.xy, timeSeconds);
        float2 warpOffsetUV = VfxProceduralWarp(noiseUV, _ProceduralWarpParams.z) * _ProceduralWarpParams.w;
        sampleUV += warpOffsetUV;
    }
    float4 result = float4(0, 0, 0, 0);
    UNITY_BRANCH if (_MainNoiseMode > 0.5)
        result = SAMPLE_TEXTURE2D_LOD(_MainTex, sampler_MainTex, sampleUV, 0);
    else
        result = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, sampleUV);
    return result;
}
#endif

VertexDescription VertexDescriptionFunction(VertexDescriptionInputs input)
{
    input.uv0.xy = VfxUberUPower(input.uv0.xy, _UPowerTargets.w);
    UNITY_BRANCH if (_DetailUVRotation != 0.0)
    {
        // input is passed by value: only this local sampling UV changes.
        // Shared LOD0/normal/UV1.z math and the surface input stay intact.
        input.uv0.xy = VfxDissolveRotateUV(input.uv0.xy, _DetailUVRotation);
    }
    // Reuse the exact shared sampling/channel/UV1.z calculation once.
    // Substitute only its displacement direction; keep the shading normal intact.
    VertexDescriptionInputs displacementInput = input;
    UNITY_BRANCH if (_UseXYZVertexOffset > 0.5)
        displacementInput.ObjectSpaceNormal = float3(1.0, 1.0, 1.0);
    VertexDescription result = ApplyUberVertexOffset(displacementInput);
    result.Normal = input.ObjectSpaceNormal;
    return result;
}

SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs input)
{
#if defined(VFX_KW_DYNAMIC_DENSITY)
    SurfaceDescription surface = (SurfaceDescription)0;
    float2 densitySpeeds = _DensityCustomSpeed > 0.5 ? input.uv0.zw : float2(_DensityColorParams.w, _DensityAlphaParams.w);
    float alpha = VfxDynamicDensity(input.uv0.xy, input.TimeParameters.x, densitySpeeds.y, _DensityAlphaParams);
    UNITY_BRANCH if (_DensityUseRadialMask > 0.5)
        alpha *= VfxDensityRadialMask(input.uv0.xy, _DensityRadialParams);
    surface.Alpha = saturate(alpha) * input.VertexColor.a;
#if defined(VFX_KW_SOFT_PARTICLES)
    UNITY_BRANCH if (_DepthFadeMode > 0.5)
        surface.Alpha *= VfxDeviceDepthFade(input.NDCPosition, input.ScreenPosition, _DeviceDepthFadeMultiplier, _DeviceDepthFadeDivisor);
    else
        surface.Alpha *= VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    surface.AlphaClipThreshold = _AlphaClipThreshold;
#ifdef VFX_PASS_GROUP_COLOR
    float weight = VfxDynamicDensity(input.uv0.xy, input.TimeParameters.x, densitySpeeds.x, _DensityColorParams);
    UNITY_BRANCH if (_DensityUVWeightPower != 0.0)
        weight *= saturate(pow(saturate(input.uv0.x * input.uv0.y), _DensityUVWeightPower));
    surface.BaseColor = input.VertexColor.rgb * VfxHDRColor(_DensityIntensity)
        * lerp(VfxHDRColor(_DensityColorA), VfxHDRColor(_DensityColorB), saturate(weight));
#endif
    return surface;
#else
    float2 uv = input.uv0.xy;
    float timeSeconds = input.TimeParameters.x;
    float2 detailBaseUV = VfxUberUPower(uv, _UPowerTargets.w);
    float2 detailUV = detailBaseUV + _DetailNoiseUVPanSpeed * timeSeconds;
    UNITY_BRANCH if (_DetailUVRotation != 0.0)
        detailUV = VfxDissolveRotateUV(detailBaseUV, _DetailUVRotation) + _DetailNoiseUVPanSpeed * timeSeconds;
    float4 detailSample = SAMPLE_TEXTURE2D(_DetailNoiseMap, sampler_DetailNoiseMap, detailUV * _DetailNoiseMap_ST.xy + _DetailNoiseMap_ST.zw);
    float2 offsetUV = VfxClampedChannels(detailSample, _DetailDistortionChannel) * _DistortionIntensity;
    // Capture before the main-only Custom UV is added below.
    float2 secondaryDistortion = offsetUV;
    UNITY_BRANCH if (_UseCustomMainUVOffset > 0.5)
        offsetUV += input.uv1.xy;
    float4 mainSample = VfxUberSampleMain(uv, offsetUV, timeSeconds, input.uv1.w);
    UNITY_BRANCH if (_UseFlipbookBlending > 0.5)
    {
        float4 nextFrame = VfxUberSampleMain(input.uv2.xy, offsetUV, timeSeconds, input.uv1.w);
        mainSample = lerp(mainSample, nextFrame, saturate(input.uv2.z));
    }
    mainSample = VfxNoiseShape(mainSample, _MainNoiseMode);
    float alpha = VfxAddChannels(mainSample, _MainAlphaChannel);
    UNITY_BRANCH if (_UseSpritePalette > 0.5)
    {
        float2 controls = input.uv0.zw;
        float dissolveSample = 1.0;
        UNITY_BRANCH if (_UseSeparateDissolveTexture > 0.5)
            dissolveSample = SAMPLE_TEXTURE2D(_DissolveMap, sampler_DissolveMap,
                uv * _DissolveMap_ST.xy + _DissolveMap_ST.zw).r;
        float threshold = (controls.y - 1.0) + controls.x * (2.0 - controls.y);
        alpha = smoothstep(controls.x, controls.x + _SpriteErosionWidth, mainSample.a)
            * smoothstep(threshold, threshold + controls.y, dissolveSample);
    }
    float4 secondarySample = float4(0, 0, 0, 1);
    UNITY_BRANCH if (_UseSecondaryTexture > 0.5)
    {
        // One RGBA sample serves both coverage and the later color stage.
        float2 secondaryUV = VfxUberUPower(uv, _UPowerTargets.y);
        UNITY_BRANCH if (_SecondaryNoiseMode > 0.5)
            secondarySample = SAMPLE_TEXTURE2D_LOD(_SecondaryMap, sampler_SecondaryMap,
                VfxSecondaryUV(secondaryUV, input.uv2.zw, secondaryDistortion, timeSeconds), 0);
        else
            secondarySample = VfxSampleSecondary(secondaryUV, input.uv2.zw, secondaryDistortion, timeSeconds);
        secondarySample = VfxNoiseShape(secondarySample, _SecondaryNoiseMode);
        alpha *= secondarySample.a;
    }
#if defined(VFX_KW_ALPHA_OVERRIDE)
    float2 alphaBaseUV = VfxUberUPower(uv, _UPowerTargets.z);
    float2 alphaUV = alphaBaseUV + timeSeconds * _AlphaOverrideUVPanSpeed;
    UNITY_BRANCH if (_AlphaOverrideUVRotation != 0.0)
        alphaUV = VfxDissolveRotateUV(alphaBaseUV, _AlphaOverrideUVRotation) + timeSeconds * _AlphaOverrideUVPanSpeed;
    UNITY_BRANCH if (_UseAlphaOverrideCustomUV > 0.5)
        alphaUV += input.uv2.xy;
    UNITY_BRANCH if (_AlphaOverrideDistortionInfluence != 0.0)
        alphaUV += secondaryDistortion * _AlphaOverrideDistortionInfluence;
    float4 mask = SAMPLE_TEXTURE2D(_AlphaOverrideMap, sampler_AlphaOverrideMap, alphaUV * _AlphaOverrideMap_ST.xy + _AlphaOverrideMap_ST.zw);
    alpha *= VfxAddChannels(mask, _AlphaOverrideChannel);
#endif
#if defined(VFX_KW_SOFT_PARTICLES)
    UNITY_BRANCH if (_DepthFadeMode > 0.5)
        alpha *= VfxDeviceDepthFade(input.NDCPosition, input.ScreenPosition, _DeviceDepthFadeMultiplier, _DeviceDepthFadeDivisor);
    else
        alpha *= VfxSoftParticleFade(input.NDCPosition, input.ScreenPosition, _SoftParticlesFadeDistance);
#endif
    SurfaceDescription surface = (SurfaceDescription)0;
    float dissolve = 1.0;
    UNITY_BRANCH if (_UseSpritePalette > 0.5)
    {
        surface.Alpha = alpha * input.VertexColor.a;
    }
    else if (_UseLinearDissolve > 0.5)
    {
        // Raw R: do not clamp or use the legacy erosion channel weights.
        float dissolveNoise = detailSample.r;
        UNITY_BRANCH if (_UseSeparateDissolveTexture > 0.5)
            dissolveNoise = VfxSampleLinearDissolve(uv, secondaryDistortion, timeSeconds);
        dissolve = VfxLinearDissolve(dissolveNoise, input.VertexColor.a);
        alpha *= dissolve;
        UNITY_BRANCH if (_DissolveMultiplyVertexAlpha > 0.5)
            alpha *= input.VertexColor.a;
        surface.Alpha = alpha;
    }
    else
    {
        // Keep the legacy expression order, including final vertex Alpha.
        UNITY_BRANCH if (_UseLegacyErosionBypass <= 0.5)
            alpha *= VfxErosion(input.uv0.w, VfxClampedChannels(detailSample, _DetailDissolveChannel), _DissolveFadeRange);
        surface.Alpha = alpha * input.VertexColor.a;
    }
    // Do not modify vertex Alpha: it still drives the original dissolve threshold.
    // The existing RGB Fresnel below deliberately retains its surface.Alpha dependency.
    UNITY_BRANCH if (_UseFacingAlpha > 0.5)
        surface.Alpha *= VfxFacingAlpha(input.WorldSpaceNormal, input.WorldSpaceViewDirection, input.FaceSign);
    surface.AlphaClipThreshold = _AlphaClipThreshold;
#ifdef VFX_PASS_GROUP_COLOR
    float3 baseColor = VfxDesaturate(VfxPickChannels(mainSample, _MainTextureChannel).rgb, _Desaturate);
    // Sprite Palette and Texture Ramp take precedence over the legacy color path.
    UNITY_BRANCH if (_UseSpritePalette > 0.5)
    {
        float3 palette = lerp(_SpritePaletteBase.rgb, _SpritePaletteBlue.rgb, mainSample.b);
        palette = lerp(palette, _SpritePaletteGreen.rgb, mainSample.g);
        palette = lerp(palette, _SpritePaletteRed.rgb, mainSample.r);
        baseColor = (palette * input.VertexColor.rgb) * _SpritePaletteGain.rgb;
    }
    else if (_UseTextureRamp > 0.5)
        baseColor = VfxTextureRampColor(baseColor, input.VertexColor.rgb, input.uv0.z + 1.0);
    else
        baseColor = VfxLegacyUberColor(baseColor, detailSample, input.VertexColor.rgb, input.uv0.z + 1.0);
    UNITY_BRANCH if (_UseSecondaryTexture > 0.5)
        baseColor += (VfxSecondaryColor(secondarySample.rgb) * input.VertexColor.rgb) * (input.uv0.z + 1.0);
    UNITY_BRANCH if (_UseSpritePalette <= 0.5 && _UseLinearDissolve > 0.5)
        baseColor += (VfxLinearDissolveEdge(dissolve) * input.VertexColor.rgb) * (input.uv0.z + 1.0);
    UNITY_BRANCH if (_UseFresnel > 0.5 && input.FaceSign > 0)
    {
        float fresnelRim = pow(1.0 - saturate(dot(normalize(input.WorldSpaceNormal), normalize(input.WorldSpaceViewDirection))), _FresnelPower);
        float weight = saturate(_InvertFresnel ? 1.0 - fresnelRim : fresnelRim) * _FresnelScale;
        float3 rimColor = VfxHDRColor(_FresnelColor) * (_TintFresnel ? input.VertexColor.rgb : float3(1, 1, 1));
        baseColor = lerp(baseColor, rimColor, weight) * surface.Alpha;
    }
    surface.BaseColor = baseColor;
#endif
    return surface;
#endif
}
