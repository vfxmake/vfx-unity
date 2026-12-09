using System.Collections.Generic;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    [DisallowMultipleComponent]
    [AddComponentMenu("VFX/VFX Post Process Player")]
    public sealed class VfxPostProcessPlayer : MonoBehaviour
    {
        [SerializeField] Transform viewportPlane;
        [SerializeField, Min(0)] float nearClipOffset;
        [SerializeField, Min(0)] float coverageScale = 1f;

        readonly List<Renderer> hiddenWhileUnbound = new List<Renderer>();
        Camera cameraOverride;
        Camera attachedCamera;
        Transform spawnParent;

        public Transform ViewportPlane => viewportPlane;
        internal bool UseTimelineClock { get; set; }
        public float NearClipOffset => nearClipOffset;
        public float CoverageScale => coverageScale;

        public void Configure(Transform plane, float offset, float coverage)
        {
            viewportPlane = plane;
            nearClipOffset = offset;
            coverageScale = coverage;
        }

        void Awake() => spawnParent = transform.parent;
        void OnEnable() { if (!UseTimelineClock) RefreshCamera(); }
        void LateUpdate() { if (!UseTimelineClock) RefreshCamera(); }
        void OnDisable() => RestoreVisibility();

        // Passing null resumes automatic selection. Call before retiring an old camera GameObject.
        public void BindCamera(Camera camera)
        {
            cameraOverride = camera;
            if (isActiveAndEnabled && !UseTimelineClock) RefreshCamera();
        }

        void RefreshCamera()
        {
            var camera = cameraOverride ? cameraOverride : Camera.main;
            if (!camera || !camera.isActiveAndEnabled)
            {
                if (attachedCamera)
                {
                    transform.SetParent(spawnParent, true);
                    attachedCamera = null;
                }
                HidePlane();
                return;
            }

            if (transform.parent != camera.transform) transform.SetParent(camera.transform, false);
            attachedCamera = camera;
            if (SampleCamera(camera)) RestoreVisibility();
            else HidePlane();
        }

        // The editor supplies its own camera and retains ownership of the preview hierarchy.
        public bool SampleCamera(Camera camera)
        {
            if (!camera || !viewportPlane) return false;
            float near = camera.nearClipPlane;
            float depth = near + nearClipOffset;
            if (depth <= near || depth >= camera.farClipPlane) return false;

            var pose = camera.transform;
            var rotation = pose.rotation;
            transform.SetPositionAndRotation(pose.position + pose.forward * near, rotation);
            var center = camera.ViewportToWorldPoint(new Vector3(.5f, .5f, depth));
            var corner = camera.ViewportToWorldPoint(new Vector3(1f, 1f, depth));
            var size = Quaternion.Inverse(rotation) * (corner - center) * (2f * coverageScale);
            viewportPlane.SetPositionAndRotation(center, rotation);

            var parent = viewportPlane.parent;
            var localRotation = viewportPlane.localRotation;
            float widthUnit = parent ? parent.TransformVector(localRotation * Vector3.right).magnitude : 1f;
            float heightUnit = parent ? parent.TransformVector(localRotation * Vector3.up).magnitude : 1f;
            if (widthUnit <= 0 || heightUnit <= 0) return false;
            viewportPlane.localScale = new Vector3(size.x / widthUnit, size.y / heightUnit, viewportPlane.localScale.z);
            return true;
        }

        void HidePlane()
        {
            if (!viewportPlane || hiddenWhileUnbound.Count != 0) return;
            foreach (var renderer in viewportPlane.GetComponentsInChildren<Renderer>(true))
            {
                if (renderer.forceRenderingOff) continue;
                renderer.forceRenderingOff = true;
                hiddenWhileUnbound.Add(renderer);
            }
        }

        void RestoreVisibility()
        {
            foreach (var renderer in hiddenWhileUnbound)
                if (renderer) renderer.forceRenderingOff = false;
            hiddenWhileUnbound.Clear();
        }
    }
}
