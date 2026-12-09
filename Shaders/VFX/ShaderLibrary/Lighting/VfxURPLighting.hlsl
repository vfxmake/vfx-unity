#if defined(VFX_PASS_URP_FORWARD)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBRForwardPass.hlsl"
#endif
#if defined(VFX_PASS_URP_GBUFFER)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBRGBufferPass.hlsl"
#endif
#if defined(VFX_PASS_URP_2D)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBR2DPass.hlsl"
#endif
