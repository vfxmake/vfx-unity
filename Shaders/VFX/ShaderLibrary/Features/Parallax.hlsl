#ifndef VFX_PARALLAX_INCLUDED
#define VFX_PARALLAX_INCLUDED

float2 VfxParallaxOffset(float depth, float3 viewDirectionTS)
{
    return depth * -normalize(viewDirectionTS).xy;
}

float2 VfxParallaxZoom(float zoom, float2 offset, half2 uv)
{
    return uv * zoom + (offset * zoom + (0.5 - zoom / 2.0));
}

#endif
