#if defined(VFX_EFFECT_PBR_ANIMATED) || defined(VFX_EFFECT_PBR) || defined(VFX_EFFECT_PBR_GEMSTONE)
#define VFX_LIT
#endif

#if defined(VFX_PIPELINE_URP)
#include "Pipeline/VfxURP.hlsl"
#else
#include "Pipeline/VfxBuiltIn.hlsl"
#endif
