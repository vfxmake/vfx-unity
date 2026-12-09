// Mesh and particle streams used by the selected pass.
struct Attributes
{
    float3 positionOS : POSITION;
#ifdef ATTRIBUTES_NEED_NORMAL
    float3 normalOS : NORMAL;
#endif
#ifdef ATTRIBUTES_NEED_TANGENT
    float4 tangentOS : TANGENT;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD0
    float4 uv0 : TEXCOORD0;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD1
    float4 uv1 : TEXCOORD1;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD2
    float4 uv2 : TEXCOORD2;
#endif
#ifdef ATTRIBUTES_NEED_COLOR
    float4 color : COLOR;
#endif
#if UNITY_ANY_INSTANCING_ENABLED
    uint instanceID : INSTANCEID_SEMANTIC;
#endif
};

// Each pass supplies the original interpolator slots; the same layout is used on both sides of the rasterizer.
struct Varyings
{
    float4 positionCS : SV_POSITION;
#if defined(VFX_SLOT_POSITION_WS)
    float3 positionWS : VFX_SLOT_POSITION_WS;
#endif
#if defined(VFX_SLOT_NORMAL_WS)
    float3 normalWS : VFX_SLOT_NORMAL_WS;
#endif
#if defined(VFX_SLOT_TANGENT_WS)
    float4 tangentWS : VFX_SLOT_TANGENT_WS;
#endif
#if defined(VFX_SLOT_TEXCOORD0)
    float4 texCoord0 : VFX_SLOT_TEXCOORD0;
#endif
#if defined(VFX_SLOT_TEXCOORD1)
    float4 texCoord1 : VFX_SLOT_TEXCOORD1;
#endif
#if defined(VFX_SLOT_TEXCOORD2)
    float4 texCoord2 : VFX_SLOT_TEXCOORD2;
#endif
#if defined(VFX_SLOT_COLOR)
    float4 color : VFX_SLOT_COLOR;
#endif
#if defined(VFX_SLOT_STATIC_LIGHTMAP_UV) && defined(LIGHTMAP_ON)
    float2 staticLightmapUV : VFX_SLOT_STATIC_LIGHTMAP_UV;
#endif
#if defined(VFX_SLOT_DYNAMIC_LIGHTMAP_UV) && defined(DYNAMICLIGHTMAP_ON)
    float2 dynamicLightmapUV : VFX_SLOT_DYNAMIC_LIGHTMAP_UV;
#endif
#if defined(VFX_SLOT_LIGHTMAP_UV) && defined(LIGHTMAP_ON)
    float2 lightmapUV : VFX_SLOT_LIGHTMAP_UV;
#endif
#if defined(VFX_SLOT_SH) && !defined(LIGHTMAP_ON)
    float3 sh : VFX_SLOT_SH;
#endif
#if defined(VFX_SLOT_SHADOW_COORD) && (!defined(VFX_OPTIONAL_SHADOW_COORD) || defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR))
    float4 shadowCoord : VFX_SLOT_SHADOW_COORD;
#endif
#if defined(VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT)
    float4 fogFactorAndVertexLight : VFX_SLOT_FOG_FACTOR_AND_VERTEX_LIGHT;
#endif
#if UNITY_ANY_INSTANCING_ENABLED
    uint instanceID : CUSTOM_INSTANCE_ID;
#endif
#if defined(UNITY_STEREO_MULTIVIEW_ENABLED) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
    uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
#endif
#if defined(UNITY_STEREO_INSTANCING_ENABLED)
    uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
#endif
#if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
    FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
#endif
};

#define PackedVaryings Varyings
Varyings PackVaryings(Varyings input) { return input; }
Varyings UnpackVaryings(Varyings input) { return input; }

struct VertexDescriptionInputs
{
    float3 ObjectSpaceNormal;
    float3 ObjectSpacePosition;
    float3 ObjectSpaceTangent;
    float3 TimeParameters;
    float3 WorldSpacePosition;
    float3 WorldSpacePositionPredisplacement;
    float4 uv0;
    float4 uv1;
};

struct SurfaceDescriptionInputs
{
    float FaceSign;
    float2 NDCPosition;
    float2 PixelPosition;
    float3 ObjectSpacePosition;
    float3 ObjectSpaceViewDirection;
    float3 TangentSpaceNormal;
    float3 TangentSpaceViewDirection;
    float3 TimeParameters;
    float3 ViewSpaceNormal;
    float3 WorldSpaceBiTangent;
    float3 WorldSpaceNormal;
    float3 WorldSpacePosition;
    float3 WorldSpacePositionPredisplacement;
    float3 WorldSpaceTangent;
    float3 WorldSpaceViewDirection;
    float4 ScreenPosition;
    float4 VertexColor;
    float4 uv0;
    float4 uv1;
#ifdef VFX_SLOT_TEXCOORD2
    float4 uv2;
#endif
};

struct VertexDescription
{
    float3 Position;
    float3 Normal;
    float3 Tangent;
};

struct SurfaceDescription
{
    float3 BaseColor;
    float3 NormalTS;
    float3 Emission;
    float3 Specular;
    float Metallic;
    float Smoothness;
    float Occlusion;
    float Alpha;
    float AlphaClipThreshold;
};
