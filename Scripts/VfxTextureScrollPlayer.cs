using System;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    [DisallowMultipleComponent]
    public sealed class VfxTextureScrollPlayer : MonoBehaviour
    {
        [Serializable]
        public struct Track
        {
            public int slot;
            public Vector2 speed;
        }

        [SerializeField] Track[] tracks = Array.Empty<Track>();
        public Track[] Tracks => tracks;
        static readonly int MainTexture = Shader.PropertyToID("_MainTex");
        static readonly int MainTextureTransform = Shader.PropertyToID("_MainTex_ST");
        Renderer target;
        Material[] materials;
        MaterialPropertyBlock properties;

        public void Configure(Track[] value)
        {
            tracks = value ?? Array.Empty<Track>();
            materials = null;
        }

        void OnEnable() => materials = null;
        void Update() => Sample(Time.time);

        public void Sample(float seconds)
        {
            if (!target) target = GetComponent<Renderer>();
            if (!target) return;
            materials ??= target.sharedMaterials;
            properties ??= new MaterialPropertyBlock();
            foreach (var track in tracks)
            {
                if (track.slot < 0 || track.slot >= materials.Length) continue;
                var material = materials[track.slot];
                if (!material || !material.HasProperty(MainTexture)) continue;
                target.GetPropertyBlock(properties, track.slot);
                var scale = material.GetTextureScale(MainTexture);
                var offset = seconds * track.speed;
                properties.SetVector(MainTextureTransform, new Vector4(scale.x, scale.y, offset.x, offset.y));
                target.SetPropertyBlock(properties, track.slot);
            }
        }
    }
}
