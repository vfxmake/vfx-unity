// Fixed surface compositions; all recipes use the same forward lighting and blend path.
#ifndef VFX_DECAL_PATTERNS_INCLUDED
#define VFX_DECAL_PATTERNS_INCLUDED
#include "../Features/DecalProcedural.hlsl"
struct VfxPatternInputs {
    float4 uv0, uv1;
    float3 TimeParameters, WorldSpacePosition, WorldSpaceTangent, WorldSpaceBiTangent, WorldSpaceNormal;
};
struct VfxPatternSurface {
    float3 BaseColor, Emission, NormalTS;
    float Alpha, NormalAlpha, Metallic, Smoothness, Occlusion, MAOSAlpha;
};
static Gradient _Color_Ramp_Gradient = {0,5,2,{float4(0.6839622,0.8355633,1,0.04692149),float4(0.01735493,0.4625396,0.735849,0.2639353),float4(0,0.1596226,0.254717,0.5395895),float4(0,0.01773585,0.02830189,0.8651102),float4(0,0,0,1),float4(0,0,0,0),float4(0,0,0,0),float4(0,0,0,0)},{float2(1,0),float2(1,1),float2(0,0),float2(0,0),float2(0,0),float2(0,0),float2(0,0),float2(0,0)}};

#if defined(VFX_KW_DECAL_PATTERN_AREA_MASK)
VfxPatternSurface VfxPatternAreaDecalMask(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float channelRValue = _NoiseRemap.xy[0];
    float channelGValue = _NoiseRemap.xy[1];
    UnityTexture2D texNoiseTexture = UnityBuildTexture2DStructNoScale(_Noise1);
    VfxDecal_SimpleAnimatedTextureInputs sP2SimpleAnimatedTextureValue;
    sP2SimpleAnimatedTextureValue.uv0 = input.uv0;
    sP2SimpleAnimatedTextureValue.uv1 = input.uv1;
    sP2SimpleAnimatedTextureValue.TimeParameters = input.TimeParameters;
    float sP2SimpleAnimatedTextureTextureValue;
    VfxDecal_SimpleAnimatedTexture(texNoiseTexture, float2 (1, 1), _NoiseSpeed.xy, 0, 0, 1, 1, float2 (0.5, 0.5), _NoiseRadialScale, _NoiseLengthScale, 0, 1.0, sP2SimpleAnimatedTextureValue, sP2SimpleAnimatedTextureTextureValue);
    float addValue = (sP2SimpleAnimatedTextureTextureValue + float(0.5));
    float smoothstepValue = smoothstep(channelRValue, channelGValue, addValue);
    UnityTexture2D texDecalTexture = UnityBuildTexture2DStructNoScale(_MainTex);
    float4 decalTextureSample = SAMPLE_TEXTURE2D(texDecalTexture.tex, texDecalTexture.samplerstate, texDecalTexture.GetTransformedUV(input.uv0.xy) );
    float decalTextureSampleR = decalTextureSample.r;
    float decalTextureSampleA = decalTextureSample.a;
    float multiplyValue = (smoothstepValue * decalTextureSampleR);
    UnityTexture2D texMaskTexture = UnityBuildTexture2DStructNoScale(_MaskMap);
    float channelR2 = input.uv0[0];
    float channelG2 = input.uv0[1];
    float4 combineValue;
    float3 combineRGBValue;
    float2 combineRGValue;
    VfxDecal_Combine_float(channelG2, channelR2, 0.0, 0.0, combineValue, combineRGBValue, combineRGValue);
    float2 branchValue = (_FlipMask ? combineRGValue : (input.uv0.xy));
    float multiply2 = (input.TimeParameters.x * _MaskSpeed);
    float2 rotateValue;
    VfxDecal_Rotate_Radians_float(branchValue, _MaskCenter.xy, multiply2, rotateValue);
    float4 maskTextureSample = SAMPLE_TEXTURE2D(texMaskTexture.tex, texMaskTexture.samplerstate, texMaskTexture.GetTransformedUV(rotateValue) );
    float maskTextureSampleR = maskTextureSample.r;
    float blendValue;
    VfxDecal_Blend_Darken_float(multiplyValue, maskTextureSampleR, blendValue, _MaskOpacity);
    float clampValue = clamp(blendValue, 0.0, 1.0);

    float4 sP2ColorMixing2;
    VfxDecal_ColorMixing(clampValue, _ColorA, _ColorB, _ColorRange, sP2ColorMixing2);
    float multiply3 = (decalTextureSampleA * _Alpha);
    float4 emissionTint = IsGammaSpace() ? LinearToSRGB(_EmissionColor) : _EmissionColor;
    float4 multiply4 = ((clampValue.xxxx) * emissionTint);
    surface.BaseColor = (sP2ColorMixing2.xyz);
    surface.Alpha = multiply3;
    surface.Emission = (multiply4.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_ASTRAL)
VfxPatternSurface VfxPatternAstralDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float4 colorATint = IsGammaSpace() ? LinearToSRGB(_ColorA) : _ColorA;
    float4 colorBTint = IsGammaSpace() ? LinearToSRGB(_ColorB) : _ColorB;
    VfxDecal_AnimatedNoiseInputs sP2AnimatedNoiseValue;
    sP2AnimatedNoiseValue.uv0 = input.uv0;
    sP2AnimatedNoiseValue.TimeParameters = input.TimeParameters;
    float4 sP2AnimatedNoise2;
    VfxDecal_AnimatedNoise(colorATint, colorBTint, _EnergyContrast, _EnergySpeed, _EnergyScale, _EnergyMix, sP2AnimatedNoiseValue, sP2AnimatedNoise2);
    UnityTexture2D texTexture = UnityBuildTexture2DStructNoScale(_MainTex);
    float4 textureSample = SAMPLE_TEXTURE2D(texTexture.tex, texTexture.samplerstate, texTexture.GetTransformedUV(input.uv0.xy) );
    float textureSampleR = textureSample.r;
    float textureSampleA = textureSample.a;
    float previewValue = textureSampleA;
    float4 multiplyValue = (sP2AnimatedNoise2 * (previewValue.xxxx));
    float4 blendValue;
    VfxDecal_Blend_Screen_float4(multiplyValue, (textureSampleR.xxxx), blendValue, _AddROpacity);
float4 addRAlbedoValue = _StarsScreen > .5 ? blendValue : multiplyValue;
    float multiply2 = (_Alpha * previewValue);
    float4 emissionColorTint = IsGammaSpace() ? LinearToSRGB(_EmissionColor) : _EmissionColor;
    float4 colorStarsTint = IsGammaSpace() ? LinearToSRGB(_ColorStars) : _ColorStars;
    VfxDecal_DitherInputs sP2DitherValue;
    sP2DitherValue.uv0 = input.uv0;
    sP2DitherValue.TimeParameters = input.TimeParameters;
    float4 sP2Dither2;
    VfxDecal_Dither(colorStarsTint, _StarsTiling.xy, float2 (0.99, 1), _StarsSpeed, _StarsMaskScale, _StarsMaskTiling.xy, _StarsMaskRemap.xy, _StarsMaskSpeed.xy, 0.0, float2 (1, 1), sP2DitherValue, sP2Dither2);
    float4 addValue = (multiplyValue + sP2Dither2);
    float4 multiply3 = (emissionColorTint * addValue);
    surface.BaseColor = (addRAlbedoValue.xyz);
    surface.Alpha = multiply2;
    surface.Metallic = 0.0;
    surface.Occlusion = 1.0;
    surface.Smoothness = 0.0;
    surface.MAOSAlpha = multiply2;
    surface.Emission = (multiply3.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_POLAR)
VfxPatternSurface VfxPatternPolarDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float4 intensityAlphaTint = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    Gradient property3 = _Color_Ramp_Gradient;
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), 1.0, 1.0, polarCoordinatesValue);
    float channelRValue = polarCoordinatesValue[0];
    float4 sampleGradientValue;
    VfxDecal_SampleGradientV1_float(property3, channelRValue, sampleGradientValue);
    float dotProductValue = dot(sampleGradientValue, _RampGradientRemap);
    float clampValue = clamp(dotProductValue, 0.0, 1.0);
    float channelR2 = _NoiseRemap.xy[0];
    float channelG2 = _NoiseRemap.xy[1];
    UnityTexture2D texNoise1Texture = UnityBuildTexture2DStructNoScale(_Noise1);
    VfxDecal_SimpleAnimatedTextureInputs sP2SimpleAnimatedTextureValue;
    sP2SimpleAnimatedTextureValue.uv0 = input.uv0;
    sP2SimpleAnimatedTextureValue.uv1 = input.uv1;
    sP2SimpleAnimatedTextureValue.TimeParameters = input.TimeParameters;
    float sP2SimpleAnimatedTextureTextureValue;
    VfxDecal_SimpleAnimatedTexture(texNoise1Texture, _Noise1Tiling.xy, _Noise1Speed.xy, _PolarCustomSpeed, 0, 1, 1, _PolarCenter.xy, _Noise1RadialScale, _Noise1LengthScale, 0, 5.0, sP2SimpleAnimatedTextureValue, sP2SimpleAnimatedTextureTextureValue);
    UnityTexture2D texNoise2Texture = UnityBuildTexture2DStructNoScale(_Noise2);
    VfxDecal_SimpleAnimatedTextureInputs sP2SimpleAnimatedTexture2;
    sP2SimpleAnimatedTexture2.uv0 = input.uv0;
    sP2SimpleAnimatedTexture2.uv1 = input.uv1;
    sP2SimpleAnimatedTexture2.TimeParameters = input.TimeParameters;
    float sP2SimpleAnimatedTextureTexture2;
    VfxDecal_SimpleAnimatedTexture(texNoise2Texture, _Noise2Tiling.xy, _Noise2Speed.xy, _PolarCustomSpeed, 1, 1, 1, _PolarCenter.xy, _Noise2RadialScale, _Noise2LengthScale, 0, 5.0, sP2SimpleAnimatedTexture2, sP2SimpleAnimatedTextureTexture2);
    float blendValue;
    VfxDecal_Blend_Lighten_float(sP2SimpleAnimatedTextureTextureValue, sP2SimpleAnimatedTextureTexture2, blendValue, 1.0);
    float smoothstepValue = smoothstep(channelR2, channelG2, blendValue);
    float multiplyValue = (clampValue * smoothstepValue);
    float saturateValue = saturate(multiplyValue);
    float4 color1Tint = IsGammaSpace() ? LinearToSRGB(_ColorA) : _ColorA;
    float4 color2Tint = IsGammaSpace() ? LinearToSRGB(_ColorB) : _ColorB;

    float4 sP2ColorMixing2;
    VfxDecal_ColorMixing(saturateValue, color1Tint, color2Tint, _ColorRange, sP2ColorMixing2);
    float4 branchValue = (_ColorMixing ? sP2ColorMixing2 : (saturateValue.xxxx));
    float4 multiply2 = (intensityAlphaTint * branchValue);
    Gradient gradientValue = NewGradient(0, 2, 2, float4(1, 1, 1, 0),float4(0, 0, 0, 0.9618829),float4(0, 0, 0, 0),float4(0, 0, 0, 0),float4(0, 0, 0, 0),float4(0, 0, 0, 0),float4(0, 0, 0, 0),float4(0, 0, 0, 0), float2(1, 0),float2(1, 1),float2(0, 0),float2(0, 0),float2(0, 0),float2(0, 0),float2(0, 0),float2(0, 0));
    float channelR3 = polarCoordinatesValue[0];
    float4 sampleGradient2;
    VfxDecal_SampleGradientV1_float(gradientValue, channelR3, sampleGradient2);
    if (_PolarAlphaEdge > 0) sampleGradient2 = smoothstep(0.0, _PolarAlphaEdge, sampleGradient2);
    float4 multiply3 = ((smoothstepValue.xxxx) * sampleGradient2);
    float4 intensityAlphaTint2 = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    float channelA4 = intensityAlphaTint2[3];
    float4 multiply4 = (multiply3 * (channelA4.xxxx));
    surface.BaseColor = (multiply2.xyz);
    surface.Alpha = (multiply4).x;
    surface.Emission = (multiply2.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_LIQUID)
VfxPatternSurface VfxPatternLiquidDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float4 intensityAlphaTint = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    Gradient property2 = _Color_Ramp_Gradient;
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), 1.0, 1.0, polarCoordinatesValue);
    float channelRValue = polarCoordinatesValue[0];
    float4 sampleGradientValue;
    VfxDecal_SampleGradientV1_float(property2, channelRValue, sampleGradientValue);
    float dotProductValue = dot(sampleGradientValue, _RampGradientRemap);
    float clampValue = clamp(dotProductValue, 0.0, 1.0);
    float4 foamColorTint = IsGammaSpace() ? LinearToSRGB(_FoamColor) : _FoamColor;
    UnityTexture2D texFoamTexture = UnityBuildTexture2DStructNoScale(_FoamMap);
    float2 twirlValue;
    VfxDecal_Twirl_float(input.uv0.xy, float2 (0.5, 0.5), _TwirlStrength, float2 (0, 0), twirlValue);
    float2 polarCoordinates2;
    VfxDecal_PolarCoordinates_float(twirlValue, float2 (0.5, 0.5), _FoamRadialScale, _FoamLengthScale, polarCoordinates2);
    float2 multiplyValue = ((input.TimeParameters.x.xx) * _FoamSpeed.xy);
    float2 tilingAndOffsetValue = (polarCoordinates2 * _FoamTiling.xy + multiplyValue);
    float4 foamTextureSample = SAMPLE_TEXTURE2D(texFoamTexture.tex, texFoamTexture.samplerstate, texFoamTexture.GetTransformedUV(tilingAndOffsetValue) );
    float foamTextureSampleR = foamTextureSample.r;
    float4 multiply2 = (foamColorTint * (foamTextureSampleR.xxxx));
    float channelR2 = _LiquidHighlightsRemap.xy[0];
    float channelG2 = _LiquidHighlightsRemap.xy[1];
    UnityTexture2D texLiquidTexture = UnityBuildTexture2DStructNoScale(_LiquidMap);
    float2 polarCoordinates3;
    VfxDecal_PolarCoordinates_float(twirlValue, float2 (0.5, 0.5), _LiquidRadialScale, _LiquidLengthScale, polarCoordinates3);
    float2 multiply3 = ((input.TimeParameters.x.xx) * _LiquidSpeed.xy);
    float2 tilingAndOffset2 = (polarCoordinates3 * _LiquidTiling.xy + multiply3);
    float4 liquidTextureSample = SAMPLE_TEXTURE2D(texLiquidTexture.tex, texLiquidTexture.samplerstate, texLiquidTexture.GetTransformedUV(tilingAndOffset2) );
    float liquidTextureSampleR = liquidTextureSample.r;
    float smoothstepValue = smoothstep(channelR2, channelG2, liquidTextureSampleR);
    float channelR3 = _LiquidRemap.xy[0];
    float channelG3 = _LiquidRemap.xy[1];
    float smoothstep2 = smoothstep(channelR3, channelG3, liquidTextureSampleR);
    float addValue = (smoothstepValue + smoothstep2);
    float4 color1Tint = IsGammaSpace() ? LinearToSRGB(_ColorA) : _ColorA;
    float4 color2Tint = IsGammaSpace() ? LinearToSRGB(_ColorB) : _ColorB;

    float4 sP2ColorMixing2;
    VfxDecal_ColorMixing(addValue, color1Tint, color2Tint, _ColorRange, sP2ColorMixing2);
    float4 add2 = (multiply2 + sP2ColorMixing2);
    float4 multiply4 = ((clampValue.xxxx) * add2);
    float4 multiply5 = (intensityAlphaTint * multiply4);
    float channelR4 = _AlphaRemap.xy[0];
    float channelG4 = _AlphaRemap.xy[1];
    float channelR5 = polarCoordinatesValue[0];
    float oneMinusValue = (1.0 - channelR5);
    float smoothstep3 = smoothstep(channelR4, channelG4, oneMinusValue);
    float4 intensityAlphaTint2 = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    float channelA6 = intensityAlphaTint2[3];
    float multiply6 = (smoothstep3 * channelA6);
    surface.BaseColor = (multiply5.xyz);
    surface.Alpha = multiply6;
    surface.Metallic = 0.0;
    surface.Occlusion = 1.0;
    surface.Smoothness = 0.0;
    surface.MAOSAlpha = multiply6;
    surface.Emission = (multiply5.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_POISON)
VfxPatternSurface VfxPatternPoisonDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float4 intensityAlphaTint = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    Gradient property2 = _Color_Ramp_Gradient;
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), 1.0, 1.0, polarCoordinatesValue);
    float channelRValue = polarCoordinatesValue[0];
    float4 sampleGradientValue;
    VfxDecal_SampleGradientV1_float(property2, channelRValue, sampleGradientValue);
    float dotProductValue = dot(sampleGradientValue, _RampGradientRemap);
    float clampValue = clamp(dotProductValue, 0.0, 1.0);
    float4 foamColorTint = IsGammaSpace() ? LinearToSRGB(_FoamColor) : _FoamColor;
    UnityTexture2D texFoamTexture = UnityBuildTexture2DStructNoScale(_FoamMap);
    float2 multiplyValue = ((input.TimeParameters.x.xx) * _FoamSpeed.xy);
    float2 tilingAndOffsetValue = (input.uv0.xy * _FoamTiling.xy + multiplyValue);
    float multiply2 = (input.TimeParameters.x * _BubblesSpeed);
    float voronoiValue;
    float voronoiCellsValue;
    VfxDecal_Voronoi_Deterministic_float(input.uv0.xy, multiply2, _BubblesDensity, voronoiValue, voronoiCellsValue);
    float oneMinusValue = (1.0 - voronoiValue);
    float remapValue = (float2 (0, 1).x + (oneMinusValue - float2 (-1, 1).x) * (float2 (0, 1).y - float2 (0, 1).x) / (float2 (-1, 1).y - float2 (-1, 1).x));
    float negateValue = (-_BubblesMaskSpeed);
    float multiply3 = (input.TimeParameters.x * negateValue);
    float2 tilingAndOffset2 = (input.uv0.xy * float2 (1, 1) + (multiply3.xx));
    float divideValue = (_BubblesMaskScale / 2.0);
    float gradientNoiseValue;
    VfxDecal_GradientNoise_Deterministic_float(tilingAndOffset2, divideValue, gradientNoiseValue);
    float multiply4 = (input.TimeParameters.x * _BubblesMaskSpeed);
    float2 tilingAndOffset3 = (input.uv0.xy * float2 (1, 1) + (multiply4.xx));
    float simpleNoiseValue;
    VfxDecal_SimpleNoise_Deterministic_float(tilingAndOffset3, _BubblesMaskScale, simpleNoiseValue);
    float multiply5 = (gradientNoiseValue * simpleNoiseValue);
    float smoothstepValue = smoothstep(0.0, 1.0, multiply5);
    float channelR2 = _BubblesMaskRemap.xy[0];
    float channelG2 = _BubblesMaskRemap.xy[1];
    float smoothstep2 = smoothstep(channelR2, channelG2, simpleNoiseValue);
    float lerpValue = lerp(smoothstepValue, smoothstep2, float(0.6));
    float lerp2 = lerp(remapValue, -1.0, lerpValue);
    float multiply6 = (oneMinusValue * lerp2);
    float saturateValue = saturate(multiply6);
    UnityTexture2D texDistortionTexture = UnityBuildTexture2DStructNoScale(_DistortionMap);
    float4 multiply7 = (input.uv0 * (saturateValue.xxxx));
    float4 multiply8 = (multiply7 * (float(0.1).xxxx));
    float4 lerp3 = lerp(multiply8, input.uv0, (float(0.4).xxxx));
    float4 distortionTextureSample = SAMPLE_TEXTURE2D(texDistortionTexture.tex, texDistortionTexture.samplerstate, texDistortionTexture.GetTransformedUV((lerp3.xy)) );
    float distortionTextureSampleR = distortionTextureSample.r;
    float multiply9 = (saturateValue * distortionTextureSampleR);
    float multiply10 = (multiply9 * _DistortionStrength);
    float2 addValue = (tilingAndOffsetValue + (multiply10.xx));
    float4 foamTextureSample = SAMPLE_TEXTURE2D(texFoamTexture.tex, texFoamTexture.samplerstate, texFoamTexture.GetTransformedUV(addValue) );
    float foamTextureSampleR = foamTextureSample.r;
    float multiply11 = (multiply9 * _BubblesAlbedoIntensity);
    float add2 = (foamTextureSampleR + multiply11);
    float4 multiply12 = (foamColorTint * (add2.xxxx));
    float channelR3 = _LiquidHighlightsRemap.xy[0];
    float channelG3 = _LiquidHighlightsRemap.xy[1];
    UnityTexture2D texLiquidTexture = UnityBuildTexture2DStructNoScale(_LiquidMap);
    float2 multiply13 = ((input.TimeParameters.x.xx) * _LiquidSpeed.xy);
    float2 tilingAndOffset4 = (input.uv0.xy * _LiquidTiling.xy + multiply13);
    float2 add3 = (tilingAndOffset4 + (multiply10.xx));
    float4 liquidTextureSample = SAMPLE_TEXTURE2D(texLiquidTexture.tex, texLiquidTexture.samplerstate, texLiquidTexture.GetTransformedUV(add3) );
    float liquidTextureSampleR = liquidTextureSample.r;
    float smoothstep3 = smoothstep(channelR3, channelG3, liquidTextureSampleR);
    float channelR4 = _LiquidRemap.xy[0];
    float channelG4 = _LiquidRemap.xy[1];
    float smoothstep4 = smoothstep(channelR4, channelG4, liquidTextureSampleR);
    float add4 = (smoothstep3 + smoothstep4);

    float4 sP2ColorMixing2;
    VfxDecal_ColorMixing(add4, _ColorA, _ColorB, _ColorRange, sP2ColorMixing2);
    float4 add5 = (multiply12 + sP2ColorMixing2);
    float4 multiply14 = ((clampValue.xxxx) * add5);
    float4 multiply15 = (intensityAlphaTint * multiply14);
    float channelR5 = _AlphaRemap.xy[0];
    float channelG5 = _AlphaRemap.xy[1];
    float channelR6 = polarCoordinatesValue[0];
    float oneMinus2 = (1.0 - channelR6);
    float smoothstep5 = smoothstep(channelR5, channelG5, oneMinus2);
    float4 intensityAlphaTint2 = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    float channelA7 = intensityAlphaTint2[3];
    float multiply16 = (smoothstep5 * channelA7);
    surface.BaseColor = (multiply15.xyz);
    surface.Alpha = multiply16;
    surface.Metallic = 0.0;
    surface.Occlusion = 1.0;
    surface.Smoothness = 0.0;
    surface.MAOSAlpha = multiply16;
    surface.Emission = (multiply15.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_SWIRL)
VfxPatternSurface VfxPatternSwirlDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float channelRValue = _DepthRemap.xy[0];
    float channelGValue = _DepthRemap.xy[1];
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), 1.0, 1.0, polarCoordinatesValue);
    float channelR2 = polarCoordinatesValue[0];
    float smoothstepValue = smoothstep(channelRValue, channelGValue, channelR2);
    float channelR3 = _Noise1Remap.xy[0];
    float channelG3 = _Noise1Remap.xy[1];
    float2 twirlValue;
    VfxDecal_Twirl_float(input.uv0.xy, float2 (0.5, 0.5), _TwirlStrength, float2 (0, 0), twirlValue);
    float multiplyValue = (input.TimeParameters.x * _RotationSpeed);
    float2 rotateValue;
    VfxDecal_Rotate_Radians_float(twirlValue, float2 (0.5, 0.5), multiplyValue, rotateValue);
    float simpleNoiseValue;
    VfxDecal_SimpleNoise_Deterministic_float(rotateValue, _Noise1Scale, simpleNoiseValue);
    float smoothstep2 = smoothstep(channelR3, channelG3, simpleNoiseValue);
    float multiply2 = (smoothstep2 * simpleNoiseValue);
    float channelR4 = _Noise2Remap.xy[0];
    float channelG4 = _Noise2Remap.xy[1];
    float gradientNoiseValue;
    VfxDecal_GradientNoise_Deterministic_float(rotateValue, _Noise2Scale, gradientNoiseValue);
    float smoothstep3 = smoothstep(channelR4, channelG4, gradientNoiseValue);
    float addValue = (multiply2 + smoothstep3);
    VfxDecal_AnimatedNoiseInputs sP2AnimatedNoiseValue;
    sP2AnimatedNoiseValue.uv0 = input.uv0;
    sP2AnimatedNoiseValue.TimeParameters = input.TimeParameters;
    float4 sP2AnimatedNoise2;
    VfxDecal_AnimatedNoise(float4 (0, 0, 0, 0), float4 (1, 1, 1, 1), _DetailsContrast, _DetailsSpeed, _DetailsScale, _DetailsMix, sP2AnimatedNoiseValue, sP2AnimatedNoise2);
    float3 replaceColorValue;
    VfxDecal_ReplaceColor_float((addValue.xxx), IsGammaSpace() ? float3(1, 1, 1) : SRGBToLinear(float3(1, 1, 1)), (sP2AnimatedNoise2.xyz), _DetailsRangeMix, replaceColorValue, 1.0);
    float4 colorATint = IsGammaSpace() ? LinearToSRGB(_ColorA) : _ColorA;
    float4 colorBTint = IsGammaSpace() ? LinearToSRGB(_ColorB) : _ColorB;

    float4 sP2ColorMixing2;
    VfxDecal_ColorMixing((replaceColorValue).x, colorATint, colorBTint, _ColorRange, sP2ColorMixing2);
    float4 blendValue;
    VfxDecal_Blend_Multiply_float4(sP2ColorMixing2, (smoothstep2.xxxx), blendValue, _BlendOpacity);
    float4 multiply3 = ((smoothstepValue.xxxx) * blendValue);
    float channelR5 = _AlphaRemap.xy[0];
    float channelG5 = _AlphaRemap.xy[1];
    float oneMinusValue = (1.0 - channelR2);
    float smoothstep4 = smoothstep(channelR5, channelG5, oneMinusValue);
    float multiply4 = (smoothstep4 * _Alpha);
    float4 oneMinus2 = (1.0 - blendValue);
    float3 normalFromHeightValue;
    float3x3 normalFromHeightTangentMatrixValue = float3x3(input.WorldSpaceTangent, input.WorldSpaceBiTangent, input.WorldSpaceNormal);
    VfxDecal_NormalFromHeight_Tangent_float((oneMinus2).x,_NormalStrength,input.WorldSpacePosition,normalFromHeightTangentMatrixValue, normalFromHeightValue);
    float channelR6 = _AlphaNormalRemap.xy[0];
    float channelG6 = _AlphaNormalRemap.xy[1];
    float smoothstep5 = smoothstep(channelR6, channelG6, oneMinusValue);
    float4 multiply5 = (oneMinus2 * (smoothstep5.xxxx));
    float4 multiply6 = (multiply5 * (_Alpha.xxxx));
    float3 multiply7 = ((_Smoothness.xxx) * replaceColorValue);
    float4 ditherColorTint = IsGammaSpace() ? LinearToSRGB(_DitherColor) : _DitherColor;
    VfxDecal_DitherInputs sP2DitherValue;
    sP2DitherValue.uv0 = input.uv0;
    sP2DitherValue.TimeParameters = input.TimeParameters;
    float4 sP2Dither2;
    VfxDecal_Dither(ditherColorTint, _DitherTiling.xy, _DitherRemap.xy, _DitherSpeed, _DitherMaskScale, _DitherMaskTiling.xy, _DitherMaskRemap.xy, _DitherMaskSpeed.xy, 1.0, rotateValue, sP2DitherValue, sP2Dither2);
float4 ditherValue = _UseStars > .5 ? sP2Dither2 : float4(0, 0, 0, 0);
    float4 add2 = (ditherValue + blendValue);
    float4 multiply8 = (add2 * (smoothstepValue.xxxx));
    surface.BaseColor = (multiply3.xyz);
    surface.Alpha = multiply4;
    surface.NormalTS = normalFromHeightValue;
    surface.NormalAlpha = (multiply6).x;
    surface.Metallic = 0.0;
    surface.Occlusion = 1.0;
    surface.Smoothness = (multiply7).x;
    surface.MAOSAlpha = multiply4;
    surface.Emission = (multiply8.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_EARTHQUAKE)
VfxPatternSurface VfxPatternEarthquakeDecal(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    UnityTexture2D texAlbedoTexture = UnityBuildTexture2DStructNoScale(_MainTex);
    UnityTexture2D texMaskmapTexture = UnityBuildTexture2DStructNoScale(_MaskMap);
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), 1.0, 1.0, polarCoordinatesValue);
    float2 multiplyValue = ((input.TimeParameters.x.xx) * _WavesSpeed.xy);
    float2 tilingAndOffsetValue = (polarCoordinatesValue * _WavesTiling.xy + multiplyValue);
    float simpleNoiseValue;
    VfxDecal_SimpleNoise_Deterministic_float(tilingAndOffsetValue, _WavesScale, simpleNoiseValue);
    float multiply2 = (0.1 * simpleNoiseValue);
    float4 addValue = (input.uv0 + (multiply2.xxxx));
#if defined(SHADER_API_GLES) && (SHADER_TARGET < 30)
    float4 sampleRGBAValue = float4(0.0f, 0.0f, 0.0f, 1.0f);
#else
    float4 sampleRGBAValue = SAMPLE_TEXTURE2D_LOD(texMaskmapTexture.tex, texMaskmapTexture.samplerstate, texMaskmapTexture.GetTransformedUV((addValue.xy)), _WaveLOD);
#endif
    float sampleBValue = sampleRGBAValue.b;
    float previewValue = sampleBValue;
    float multiply3 = (previewValue * _WavesIntensity);
    float4 add2 = (input.uv0 + (multiply3.xxxx));
    float4 albedoTextureSample = SAMPLE_TEXTURE2D(texAlbedoTexture.tex, texAlbedoTexture.samplerstate, texAlbedoTexture.GetTransformedUV((add2.xy)) );
    float albedoTextureSampleA = albedoTextureSample.a;
    float multiply4 = (albedoTextureSampleA * _Alpha);
    UnityTexture2D texNormalTexture = UnityBuildTexture2DStructNoScale(_NormalMap);
    float4 normalTextureSample = SAMPLE_TEXTURE2D(texNormalTexture.tex, texNormalTexture.samplerstate, texNormalTexture.GetTransformedUV((add2.xy)) );
    normalTextureSample.rgb = UnpackNormal(normalTextureSample);
    float3 normalStrengthValue;
    VfxDecal_NormalStrength_float((normalTextureSample.xyz), _NormalStrength, normalStrengthValue);
    float channelRValue = polarCoordinatesValue[0];
    float oneMinusValue = (1.0 - channelRValue);
    float multiply5 = (oneMinusValue * _NormalAlpha);
    float multiply6 = (multiply5 * _Alpha);
    UnityTexture2D texMaskmapTexture2 = UnityBuildTexture2DStructNoScale(_MaskMap);
    float4 maskmapTexture2Sample = SAMPLE_TEXTURE2D(texMaskmapTexture2.tex, texMaskmapTexture2.samplerstate, texMaskmapTexture2.GetTransformedUV((add2.xy)) );
    float maskmapTexture2SampleR = maskmapTexture2Sample.r;
    float maskmapTexture2SampleG = maskmapTexture2Sample.g;
    float maskmapTexture2SampleA = maskmapTexture2Sample.a;
    float multiply7 = (maskmapTexture2SampleR * _Metallic);
    float multiply8 = (maskmapTexture2SampleG * _Smoothness);
    float multiply9 = (_MAOSAlpha * oneMinusValue);
    float multiply10 = (multiply9 * _Alpha);
    float4 emissionColorTint = IsGammaSpace() ? LinearToSRGB(_EmissionColor) : _EmissionColor;
    float4 multiply11 = ((maskmapTexture2SampleA.xxxx) * emissionColorTint);
    surface.BaseColor = (albedoTextureSample.xyz);
    surface.Alpha = multiply4;
    surface.NormalTS = normalStrengthValue;
    surface.NormalAlpha = multiply6;
    surface.Metallic = multiply7;
    surface.Occlusion = 1.0;
    surface.Smoothness = multiply8;
    surface.MAOSAlpha = multiply10;
    surface.Emission = (multiply11.xyz);
    return surface;
}
#endif

#if defined(VFX_KW_DECAL_PATTERN_PBR_CONJURATION)
VfxPatternSurface VfxPatternPBRTexture_DecalConjuration(VfxPatternInputs input)
{
    VfxPatternSurface surface = (VfxPatternSurface)0;
    float4 intensityAlphaTint = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    float4 colorTint = IsGammaSpace() ? LinearToSRGB(_Tint) : _Tint;
    UnityTexture2D texAlbedoTexture = UnityBuildTexture2DStructNoScale(_MainTex);
    float4 albedoTextureSample = SAMPLE_TEXTURE2D(texAlbedoTexture.tex, texAlbedoTexture.samplerstate, texAlbedoTexture.GetTransformedUV(input.uv0.xy) );
    float albedoTextureSampleA = albedoTextureSample.a;
    float3 saturationValue;
    VfxDecal_Saturation_float((albedoTextureSample.xyz), 0.0, saturationValue);
float3 replaceAlbedoColorValue = _ReplaceAlbedoColor > .5 ? saturationValue : (albedoTextureSample.xyz);
    float4 outlineColorTint = IsGammaSpace() ? LinearToSRGB(_OutlineColor) : _OutlineColor;
    float oneMinusValue = (1.0 - _OutlineWidth);
    float oneMinus2 = (1.0 - _Conjuration);
    float multiplyValue = (8 * oneMinus2);
    float2 polarCoordinatesValue;
    VfxDecal_PolarCoordinates_float(input.uv0.xy, float2 (0.5, 0.5), multiplyValue, 1.0, polarCoordinatesValue);
    float channelRValue = polarCoordinatesValue[0];
    float oneMinus3 = (1.0 - channelRValue);
    float clampValue = clamp(oneMinus3, 0.0, 1.0);
    float oneMinus4 = (1.0 - clampValue);
    UnityTexture2D texMaskTexture = UnityBuildTexture2DStructNoScale(_MaskMap);
    float4 maskTextureSample = SAMPLE_TEXTURE2D(texMaskTexture.tex, texMaskTexture.samplerstate, texMaskTexture.GetTransformedUV(input.uv0.xy) );
    float maskTextureSampleR = maskTextureSample.r;
    float maskTextureSampleG = maskTextureSample.g;
    float maskTextureSampleB = maskTextureSample.b;
    float previewValue = maskTextureSampleB;
    VfxDecal_AnimatedNoiseInputs sP2AnimatedNoiseValue;
    sP2AnimatedNoiseValue.uv0 = input.uv0;
    sP2AnimatedNoiseValue.TimeParameters = input.TimeParameters;
    float4 sP2AnimatedNoise2;
    VfxDecal_AnimatedNoise(float4 (0, 0, 0, 0), float4 (1, 1, 1, 1), _OutlineNoiseContrast, _OutlineNoiseSpeed, _OutlineNoiseScale, _OutlineNoiseMix, sP2AnimatedNoiseValue, sP2AnimatedNoise2);
    float swizzleValue = sP2AnimatedNoise2.x;
    float multiply2 = (previewValue * swizzleValue);
    float smoothstepValue = smoothstep(0.0, _OutlineBlend, multiply2);
    float subtractValue = (oneMinus4 - smoothstepValue);
    float smoothstep2 = smoothstep(oneMinusValue, 1.0, subtractValue);
    float4 multiply3 = (outlineColorTint * (smoothstep2.xxxx));
    float3 addValue = (replaceAlbedoColorValue + (multiply3.xyz));
    float3 multiply4 = ((colorTint.xyz) * addValue);
    float3 multiply5 = ((intensityAlphaTint.xyz) * multiply4);
    float4 intensityAlphaTint2 = IsGammaSpace() ? LinearToSRGB(_IntensityAlpha) : _IntensityAlpha;
    float channelA2 = intensityAlphaTint2[3];
    float multiply6 = (albedoTextureSampleA * clampValue);
    float multiply7 = (channelA2 * multiply6);
    UnityTexture2D texNormalTexture = UnityBuildTexture2DStructNoScale(_NormalMap);
    float4 normalTextureSample = SAMPLE_TEXTURE2D(texNormalTexture.tex, texNormalTexture.samplerstate, texNormalTexture.GetTransformedUV(input.uv0.xy) );
    normalTextureSample.rgb = UnpackNormal(normalTextureSample);
    float3 normalStrengthValue;
    VfxDecal_NormalStrength_float((normalTextureSample.xyz), _NormalStrength, normalStrengthValue);
    float multiply8 = (clampValue * albedoTextureSampleA);
    float multiply9 = (channelA2 * multiply8);
    float multiply10 = (maskTextureSampleR * _Metallic);
    float multiply11 = (maskTextureSampleG * _Smoothness);
    surface.BaseColor = multiply5;
    surface.Alpha = multiply7;
    surface.NormalTS = normalStrengthValue;
    surface.NormalAlpha = multiply9;
    surface.Metallic = multiply10;
    surface.Occlusion = 1.0;
    surface.Smoothness = multiply11;
    surface.MAOSAlpha = multiply9;
    surface.Emission = multiply5;
    return surface;
}
#endif

VfxDecalSurface VfxEvaluatePattern(float4 uv, float2 uv1, float4 color, float time, float3 position, float3 tangent, float3 bitangent, float3 normal)
{
    VfxPatternInputs i=(VfxPatternInputs)0;
    i.uv0=float4(uv.xy*_DecalUV.xy+_DecalUV.zw,uv.zw); i.uv1=float4(uv1,0,0); i.TimeParameters=float3(time,sin(time),cos(time));
    i.WorldSpacePosition=position; i.WorldSpaceTangent=tangent; i.WorldSpaceBiTangent=bitangent; i.WorldSpaceNormal=normal;
    VfxPatternSurface p=(VfxPatternSurface)0;
#if defined(VFX_KW_DECAL_PATTERN_AREA_MASK)
    p=VfxPatternAreaDecalMask(i);
#elif defined(VFX_KW_DECAL_PATTERN_ASTRAL)
    p=VfxPatternAstralDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_POLAR)
    p=VfxPatternPolarDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_LIQUID)
    p=VfxPatternLiquidDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_POISON)
    p=VfxPatternPoisonDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_SWIRL)
    p=VfxPatternSwirlDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_EARTHQUAKE)
    p=VfxPatternEarthquakeDecal(i);
#elif defined(VFX_KW_DECAL_PATTERN_PBR_CONJURATION)
    p=VfxPatternPBRTexture_DecalConjuration(i);
#else
    return VfxEvaluateDecal(uv,color,time);
#endif
    VfxDecalSurface s=(VfxDecalSurface)0;
    s.albedo=p.BaseColor*color.rgb; s.emission=p.Emission*color.rgb*_ProjectorFade;
    s.alpha=p.Alpha*color.a*_ProjectorFade;
    s.normalTS=p.NormalAlpha!=0 ? p.NormalTS : float3(0,0,1);
    s.normalWeight=saturate(p.NormalAlpha*_ProjectorFade);
    float weight=saturate(p.MAOSAlpha*_ProjectorFade);
    s.metallic=p.Metallic*weight; s.smoothness=p.Smoothness*weight;
    return s;
}
#endif
