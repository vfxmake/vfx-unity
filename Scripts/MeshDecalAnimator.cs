using UnityEngine;
using UnityEngine.Scripting.APIUpdating;

namespace LordGame.Vfx.Shaders
{
    // Timeline fields intentionally retain the original animation property names.
    // No ExecuteAlways callbacks: preview invokes Apply explicitly on its isolated copy.
    [DisallowMultipleComponent]
    [MovedFrom(true, "PilotoStudio", null, "PilotoDecalAnimator")]
    public sealed class MeshDecalAnimator : MonoBehaviour
    {
        public enum InputMode { Alpha, ConjurationColor }
        public InputMode Mode;
        public Renderer TargetRenderer;
        public Transform PlaneRoot;
        public Vector3 Pivot;
        public bool ScaleInvariant = true;
        public float SurfaceOffset = .003f;
        public float Fade = 1;
        public float Alpha = 1;
        public float Conjuration = 1;
        public Color Color = Color.white;
        public float ColorIntensity = 1;
        public string ProgressProperty = "_Conjuration";
        public string ColorProperty = "_IntensityAlpha";
        public bool SourceEnabled = true;
        MaterialPropertyBlock block;

        void LateUpdate() { Apply(); }
        void OnEnable() { Apply(); }
        void OnDisable() { if (TargetRenderer) TargetRenderer.enabled = false; }

        public void Apply()
        {
            if (!TargetRenderer || !PlaneRoot) return;
            var center = ScaleInvariant ? transform.position + transform.rotation * Pivot : transform.TransformPoint(Pivot);
            var up = PlaneRoot.up;
            center += up * (SurfaceOffset - Vector3.Dot(center - PlaneRoot.position, up));
            TargetRenderer.transform.SetPositionAndRotation(center, transform.rotation);
            // Appended render nodes follow the original carrier's hierarchy scale/activation.
            // Local particle scaling keeps the particle size independent of its new parent.
            TargetRenderer.transform.localScale = ScaleInvariant ? Vector3.one : transform.lossyScale;
            TargetRenderer.enabled = SourceEnabled && gameObject.activeInHierarchy;
            if (block == null) block = new MaterialPropertyBlock();
            TargetRenderer.GetPropertyBlock(block);
            block.SetFloat("_NormalOrientation", Vector3.Dot(transform.rotation * Vector3.back, up) >= 0 ? 1 : -1);
            block.SetFloat("_ProjectorFade", Fade);
            if (Mode == InputMode.Alpha) block.SetFloat("_Alpha", Alpha);
            else
            {
                if (!string.IsNullOrEmpty(ProgressProperty)) block.SetFloat(ProgressProperty, Conjuration);
                // Source Material.SetColor on an HDR property preserves the raw values.
                // MPB.SetColor would apply sRGB -> linear again; SetVector preserves HDR.
                if (!string.IsNullOrEmpty(ColorProperty)) block.SetVector(ColorProperty, (Vector4)(Color * ColorIntensity));
            }
            TargetRenderer.SetPropertyBlock(block);
        }
    }
}
