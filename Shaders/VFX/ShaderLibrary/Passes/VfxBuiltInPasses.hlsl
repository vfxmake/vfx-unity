#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/Varyings.hlsl"
#if defined(VFX_PASS_BUILTIN_UNLIT_FORWARD)
#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/UnlitPass.hlsl"
#endif
#if defined(VFX_PASS_DEPTHONLY) || defined(VFX_PASS_SCENEPICKINGPASS) || defined(VFX_PASS_SCENESELECTIONPASS)
#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/DepthOnlyPass.hlsl"
#endif
#if defined(VFX_PASS_SHADOWCASTER)
#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/ShadowCasterPass.hlsl"
#endif
#if defined(VFX_PASS_BUILTIN_DEFERRED) || defined(VFX_PASS_BUILTIN_FORWARD) || defined(VFX_PASS_BUILTIN_FORWARD_ADD)
#include "../Lighting/VfxBuiltInLighting.hlsl"
#endif
#if defined(VFX_PASS_META)
#include "Packages/com.unity.shadergraph/Editor/Generation/Targets/BuiltIn/Editor/ShaderGraph/Includes/LightingMetaPass.hlsl"
#endif
