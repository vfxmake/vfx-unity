#ifndef VFX_CHANNELS_INCLUDED
#define VFX_CHANNELS_INCLUDED

float4 VfxPickChannels(float4 sampleValue, float4 weights)
{
    return sampleValue * weights;
}

float VfxSumChannels(float4 channels)
{
    return saturate((channels.r + channels.g) + (channels.b + channels.a));
}

float VfxAddChannels(float4 sampleValue, float4 weights)
{
    return VfxSumChannels(VfxPickChannels(sampleValue, weights));
}

float VfxClampedChannels(float4 sampleValue, float4 weights)
{
    return VfxSumChannels(saturate(VfxPickChannels(sampleValue, weights)));
}

#endif
