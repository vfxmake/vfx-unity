// Stage inputs are constructed once for all materials. Only the interpolators declared by the pass are read.
VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
{
    VertexDescriptionInputs output = (VertexDescriptionInputs)0;
    output.ObjectSpacePosition = input.positionOS;
    output.WorldSpacePosition = TransformObjectToWorld(input.positionOS);
    output.WorldSpacePositionPredisplacement = output.WorldSpacePosition;
#ifdef ATTRIBUTES_NEED_NORMAL
    output.ObjectSpaceNormal = input.normalOS;
#endif
#ifdef ATTRIBUTES_NEED_TANGENT
    output.ObjectSpaceTangent = input.tangentOS.xyz;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD0
    output.uv0 = input.uv0;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD1
    output.uv1 = input.uv1;
#endif
    output.TimeParameters = _TimeParameters.xyz;
    return output;
}

SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
{
    SurfaceDescriptionInputs output = (SurfaceDescriptionInputs)0;
    output.TangentSpaceNormal = float3(0, 0, 1);
#ifdef VFX_SLOT_NORMAL_WS
    float inverseLength = 1.0 / length(input.normalWS);
    output.WorldSpaceNormal = inverseLength * input.normalWS;
    output.ViewSpaceNormal = mul(output.WorldSpaceNormal, (float3x3)UNITY_MATRIX_I_V);
#endif
#ifdef VFX_SLOT_POSITION_WS
    output.WorldSpacePosition = input.positionWS;
    output.WorldSpacePositionPredisplacement = input.positionWS;
    output.ObjectSpacePosition = TransformWorldToObject(input.positionWS);
    output.WorldSpaceViewDirection = GetWorldSpaceNormalizeViewDir(input.positionWS);
    output.ObjectSpaceViewDirection = TransformWorldToObjectDir(output.WorldSpaceViewDirection);
    output.ScreenPosition = ComputeScreenPos(TransformWorldToHClip(input.positionWS), _ProjectionParams.x);
#endif
#if defined(VFX_SLOT_NORMAL_WS) && defined(VFX_SLOT_TANGENT_WS)
    float sign = (input.tangentWS.w > 0.0 ? 1.0 : -1.0) * GetOddNegativeScale();
    output.WorldSpaceTangent = inverseLength * input.tangentWS.xyz;
    output.WorldSpaceBiTangent = inverseLength * (sign * cross(input.normalWS, input.tangentWS.xyz));
    float3x3 worldToTangent = float3x3(output.WorldSpaceTangent, output.WorldSpaceBiTangent, output.WorldSpaceNormal);
    output.TangentSpaceViewDirection = mul(worldToTangent, output.WorldSpaceViewDirection);
#endif
    float2 screenSize = VfxScreenSize();
    output.PixelPosition = input.positionCS.xy;
#if UNITY_UV_STARTS_AT_TOP
    if (_ProjectionParams.x < 0)
#else
    if (_ProjectionParams.x > 0)
#endif
        output.PixelPosition.y = screenSize.y - output.PixelPosition.y;
    output.NDCPosition = output.PixelPosition / screenSize;
    output.NDCPosition.y = 1.0 - output.NDCPosition.y;
#ifdef VFX_SLOT_TEXCOORD0
    output.uv0 = input.texCoord0;
#endif
#ifdef VFX_SLOT_TEXCOORD1
    output.uv1 = input.texCoord1;
#endif
#ifdef VFX_SLOT_TEXCOORD2
    output.uv2 = input.texCoord2;
#endif
#ifdef VFX_SLOT_COLOR
    output.VertexColor = input.color;
#endif
#if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
    output.FaceSign = IS_FRONT_VFACE(input.cullFace, true, false);
#endif
    output.TimeParameters = _TimeParameters.xyz;
    return output;
}

#ifdef VFX_PIPELINE_BUILTIN
void BuildAppDataFull(Attributes a, VertexDescription vertex, inout appdata_full result)
{
    result.vertex = float4(vertex.Position, 1);
    result.normal = vertex.Normal;
    result.tangent = float4(vertex.Tangent, 0);
#ifdef ATTRIBUTES_NEED_TEXCOORD0
    result.texcoord = a.uv0;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD1
    result.texcoord1 = a.uv1;
#endif
#ifdef ATTRIBUTES_NEED_TEXCOORD2
    result.texcoord2 = a.uv2;
#endif
#ifdef ATTRIBUTES_NEED_COLOR
    result.color = a.color;
#endif
}

void VaryingsToSurfaceVertex(Varyings input, inout v2f_surf result)
{
    result.pos = input.positionCS;
#ifdef VFX_SLOT_POSITION_WS
    result.worldPos = input.positionWS;
#endif
#ifdef VFX_SLOT_NORMAL_WS
    result.worldNormal = input.normalWS;
#endif
#ifdef VFX_SLOT_SHADOW_COORD
    result._ShadowCoord = input.shadowCoord;
#endif
#if defined(VFX_SLOT_SH) && UNITY_SHOULD_SAMPLE_SH && !defined(LIGHTMAP_ON)
    result.sh = input.sh;
#endif
#if defined(VFX_SLOT_LIGHTMAP_UV) && defined(LIGHTMAP_ON)
    result.lmap.xy = input.lightmapUV;
#endif
#ifdef VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
    result.fogCoord = input.fogFactorAndVertexLight.x;
    COPY_TO_LIGHT_COORDS(result, input.fogFactorAndVertexLight.yzw);
#endif
    DEFAULT_UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(input, result);
}

void SurfaceVertexToVaryings(v2f_surf input, inout Varyings result)
{
    result.positionCS = input.pos;
#ifdef VFX_SLOT_POSITION_WS
    result.positionWS = input.worldPos;
#endif
#ifdef VFX_SLOT_NORMAL_WS
    result.normalWS = input.worldNormal;
#endif
#ifdef VFX_SLOT_SHADOW_COORD
    result.shadowCoord = input._ShadowCoord;
#endif
#if defined(VFX_SLOT_SH) && UNITY_SHOULD_SAMPLE_SH && !defined(LIGHTMAP_ON)
    result.sh = input.sh;
#endif
#if defined(VFX_SLOT_LIGHTMAP_UV) && defined(LIGHTMAP_ON)
    result.lightmapUV = input.lmap.xy;
#endif
#ifdef VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
    result.fogFactorAndVertexLight.x = input.fogCoord;
    COPY_FROM_LIGHT_COORDS(result.fogFactorAndVertexLight.yzw, input);
#endif
    DEFAULT_UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(input, result);
}
#endif
