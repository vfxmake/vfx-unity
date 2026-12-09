#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
#if defined(VFX_PASS_URP_FORWARD) && !defined(VFX_LIT)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/UnlitPass.hlsl"
#endif
#if defined(VFX_PASS_DEPTHONLY)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthOnlyPass.hlsl"
#endif
#if defined(VFX_PASS_DEPTHNORMALS) || defined(VFX_PASS_DEPTHNORMALSONLY)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthNormalsOnlyPass.hlsl"
#endif
#if defined(VFX_PASS_SHADOWCASTER)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShadowCasterPass.hlsl"
#endif
#if defined(VFX_PASS_URP_GBUFFER) && !defined(VFX_LIT)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/UnlitGBufferPass.hlsl"
#endif
#if defined(VFX_PASS_SCENEPICKINGPASS) || defined(VFX_PASS_SCENESELECTIONPASS)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/SelectionPickingPass.hlsl"
#endif
#if defined(VFX_PASS_URP_GBUFFER) && defined(VFX_LIT)
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/UnityGBuffer.hlsl"
#endif
#if defined(VFX_LIT) && (defined(VFX_PASS_URP_GBUFFER) || defined(VFX_PASS_URP_FORWARD) || defined(VFX_PASS_URP_2D))
#include "../Lighting/VfxURPLighting.hlsl"
#endif
#if defined(VFX_PASS_META)
#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/LightingMetaPass.hlsl"
#endif
#ifdef HAVE_VFX_MODIFICATION
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
#endif
