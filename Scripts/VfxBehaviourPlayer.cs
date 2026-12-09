using System;
using System.Collections;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public sealed class VfxProjectileBehaviour
    {
        [UnityEngine.Scripting.Preserve]
        public float speed, lifetime, releaseAfterHit;
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem body, trail;
        [UnityEngine.Scripting.Preserve]
        public GameObject impactPrefab;
        [UnityEngine.Scripting.Preserve]
        public AudioSource audioSource;
        [UnityEngine.Scripting.Preserve]
        public GameObject muzzlePrefab;
        [UnityEngine.Scripting.Preserve]
        public float muzzleLifetime, impactLifetime;
        [UnityEngine.Scripting.Preserve]
        public bool autoPlay, hostReportsHit, stopAtHit;
        [UnityEngine.Scripting.Preserve]
        public Rigidbody flightBody;
        [UnityEngine.Scripting.Preserve]
        public Vector3 flightAcceleration;
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem[] clearOnHit = Array.Empty<ParticleSystem>();
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem[] drainOnHit = Array.Empty<ParticleSystem>();
        [UnityEngine.Scripting.Preserve]
        public TrailRenderer[] flightTrails = Array.Empty<TrailRenderer>();
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxBeamLine
    {
        [UnityEngine.Scripting.Preserve]
        public LineRenderer renderer;
        [UnityEngine.Scripting.Preserve]
        public float width;
        [UnityEngine.Scripting.Preserve]
        public bool fixedWidth;
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxBeamEmitter
    {
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem system;
        [UnityEngine.Scripting.Preserve]
        public float baseRate;
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public sealed class VfxBeamBehaviour
    {
        [UnityEngine.Scripting.Preserve]
        public Transform target, impactNode;
        [UnityEngine.Scripting.Preserve]
        public float formationSeconds, densityReferenceLength;
        [UnityEngine.Scripting.Preserve]
        public bool advanceFormationPerLine;
        [UnityEngine.Scripting.Preserve]
        public VfxBeamLine[] lines = Array.Empty<VfxBeamLine>();
        [UnityEngine.Scripting.Preserve]
        public VfxBeamEmitter[] emitters = Array.Empty<VfxBeamEmitter>();
    }

    public enum VfxCameraMode { SizeAtExistingPlane, FollowNearPlane, FaceRenderingCamera, FitViewportPlane }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public sealed class VfxCameraBehaviour
    {
        [UnityEngine.Scripting.Preserve]
        public VfxCameraMode mode;
        [UnityEngine.Scripting.Preserve]
        public Camera targetCamera;
        [UnityEngine.Scripting.Preserve]
        public float scaleCompensation = 1f, nearOffset;
        [UnityEngine.Scripting.Preserve]
        public bool turnOver;
        [UnityEngine.Scripting.Preserve]
        public Transform viewportTarget;
        [UnityEngine.Scripting.Preserve]
        public bool placeAtCameraOffset;
        [UnityEngine.Scripting.Preserve]
        public Vector3 cameraOffset;
    }

    [DisallowMultipleComponent]
    [AddComponentMenu("VFX/VFX Behaviour Player")]
    public sealed partial class VfxBehaviourPlayer : MonoBehaviour
    {
        public enum BehaviourKind { Projectile, Beam, Camera, ParticleEvents, Laser, DestroyAfter }
        [SerializeField] BehaviourKind kind;
        [SerializeField] VfxProjectileBehaviour projectile = new VfxProjectileBehaviour();
        [SerializeField] VfxBeamBehaviour beam = new VfxBeamBehaviour();
        [SerializeField] VfxCameraBehaviour cameraPresentation = new VfxCameraBehaviour();
        [SerializeField, Min(0)] float destroyAfterSeconds;

        Vector3 origin, direction;
        Transform targetOverride;
        float time, releaseTime;
        bool hit;
        bool muzzlePlayed;
        bool ownsFlightBody;
        bool[] initialTrailEmission;
        Vector3 hitPosition;
        Camera activeCamera;
        Vector2Int previousViewport;

        public BehaviourKind Kind => kind;
        internal bool UseTimelineClock { get; set; }
        Func<GameObject, Vector3, Quaternion, Transform, float, GameObject> timelineSpawn;
        float timelineStart;
        public VfxProjectileBehaviour Projectile => projectile;
        public VfxBeamBehaviour Beam => beam;
        public VfxCameraBehaviour CameraPresentation => cameraPresentation;
        public float DestroyAfterSeconds => destroyAfterSeconds;
        public bool HasHit => hit;
        public event Action<VfxBehaviourPlayer> ReleaseRequested;

        public void SetProjectile(VfxProjectileBehaviour data)
        {
            kind = BehaviourKind.Projectile;
            projectile = data;
        }

        public void SetBeam(VfxBeamBehaviour data)
        {
            kind = BehaviourKind.Beam;
            beam = data;
        }

        public void SetCameraPresentation(VfxCameraBehaviour data)
        {
            kind = BehaviourKind.Camera;
            cameraPresentation = data;
            ResetCameraViewport();
        }

        public void SetDestroyAfter(float seconds)
        {
            kind = BehaviourKind.DestroyAfter;
            destroyAfterSeconds = seconds;
        }

        void Awake()
        {
            if (!UseTimelineClock && kind == BehaviourKind.DestroyAfter) StartCoroutine(DestroyAfterDelay());
        }

        IEnumerator DestroyAfterDelay()
        {
            yield return new WaitForSeconds(destroyAfterSeconds);
            Destroy(gameObject);
        }

        void OnEnable()
        {
            if (UseTimelineClock) return;
            BeginPresentation(Time.deltaTime);
        }

        internal void BeginPresentation(float initialStep)
        {
            if (kind == BehaviourKind.Laser)
            {
                EnableLaser();
                return;
            }
            if (kind == BehaviourKind.ParticleEvents || kind == BehaviourKind.DestroyAfter) return;
            if (kind == BehaviourKind.Camera)
            {
                ResetCameraViewport();
                if (cameraPresentation.mode == VfxCameraMode.FollowNearPlane)
                {
                    activeCamera = cameraPresentation.targetCamera ? cameraPresentation.targetCamera : GetComponentInParent<Camera>();
                    if (!activeCamera) activeCamera = Camera.main;
                    SampleCamera(activeCamera, Screen.width, Screen.height);
                }
                return;
            }
            ResetPlayback();
            if (kind == BehaviourKind.Projectile && projectile.autoPlay)
            {
                if (projectile.flightBody && !projectile.flightBody.isKinematic)
                {
                    ownsFlightBody = true;
                    projectile.flightBody.isKinematic = true;
                }
                if (initialTrailEmission == null)
                {
                    initialTrailEmission = new bool[projectile.flightTrails.Length];
                    for (int i = 0; i < initialTrailEmission.Length; i++)
                        initialTrailEmission[i] = projectile.flightTrails[i].emitting;
                }
                for (int i = 0; i < initialTrailEmission.Length; i++)
                {
                    projectile.flightTrails[i].Clear();
                    projectile.flightTrails[i].emitting = initialTrailEmission[i];
                }
                Setup(transform.forward);
            }
            if (kind == BehaviourKind.Beam && beam.advanceFormationPerLine)
                SampleBeam(0, initialStep);
        }

        public void ResetPlayback()
        {
            origin = transform.position;
            time = 0;
            hit = false;
            muzzlePlayed = false;
            releaseTime = kind == BehaviourKind.Projectile && projectile.lifetime > 0 ? projectile.lifetime : float.PositiveInfinity;
        }

        public void Setup(Vector3 projectileDirection)
        {
            origin = transform.position;
            direction = projectileDirection;
            time = 0;
            hit = false;
            muzzlePlayed = false;
            releaseTime = projectile.lifetime > 0 ? projectile.lifetime : float.PositiveInfinity;
        }

        public void SetBeamTarget(Transform target) => targetOverride = target;

        void Update()
        {
            if (UseTimelineClock) return;
            if (kind == BehaviourKind.ParticleEvents)
            {
                UpdateParticleEvents();
                return;
            }
            if (kind == BehaviourKind.Camera || kind == BehaviourKind.Laser || kind == BehaviourKind.DestroyAfter) return;
            if (kind == BehaviourKind.Projectile && !hit && !muzzlePlayed && projectile.muzzlePrefab && direction.sqrMagnitude > 0)
            {
                muzzlePlayed = true;
                SpawnProjectileEffect(projectile.muzzlePrefab, origin, transform.rotation, projectile.muzzleLifetime);
            }
            Sample(time + Time.deltaTime, Time.deltaTime);
            if (kind == BehaviourKind.Projectile && time >= releaseTime)
            {
                enabled = false;
                if (ReleaseRequested == null) Destroy(gameObject);
                else ReleaseRequested(this);
            }
        }

        // Also used by the fixed-clock review instance, which keeps this component disabled.
        public void Sample(float seconds) => Sample(seconds, 0);

        public void Sample(float seconds, float stepSeconds)
        {
            time = seconds;
            if (kind == BehaviourKind.Projectile)
                transform.position = hit && projectile.stopAtHit ? hitPosition :
                    origin + direction * (projectile.speed * seconds) + projectile.flightAcceleration * (.5f * seconds * seconds);
            else if (kind == BehaviourKind.Beam) SampleBeam(seconds, stepSeconds);
        }

        void LateUpdate()
        {
            if (UseTimelineClock) return;
            if (kind == BehaviourKind.Laser)
            {
                UpdateLaser(Time.deltaTime);
                return;
            }
            if (kind == BehaviourKind.ParticleEvents)
            {
                UpdateParticleExpiry();
                return;
            }
            if (kind != BehaviourKind.Camera || cameraPresentation.mode == VfxCameraMode.FaceRenderingCamera) return;
            if (cameraPresentation.mode == VfxCameraMode.FitViewportPlane)
            {
                var camera = cameraPresentation.targetCamera ? cameraPresentation.targetCamera : GetComponentInParent<Camera>();
                SampleCamera(camera ? camera : Camera.main, Screen.width, Screen.height);
                return;
            }
            if (!activeCamera || cameraPresentation.mode == VfxCameraMode.SizeAtExistingPlane) activeCamera = Camera.main;
            SampleCamera(activeCamera, Screen.width, Screen.height);
        }

        void OnDisable()
        {
            if (kind == BehaviourKind.Laser) DisableLaser();
            if (ownsFlightBody)
            {
                if (projectile.flightBody) projectile.flightBody.isKinematic = false;
                ownsFlightBody = false;
            }
        }

        void OnWillRenderObject()
        {
            if (UseTimelineClock) return;
            if (kind == BehaviourKind.ParticleEvents) RenderParticleEvents();
            if (kind == BehaviourKind.Camera && cameraPresentation.mode == VfxCameraMode.FaceRenderingCamera)
                SampleCamera(Camera.current, 0, 0);
        }

        internal void BeginTimeline(Func<GameObject, Vector3, Quaternion, Transform, float, GameObject> spawn)
        {
            timelineSpawn = spawn;
            timelineStart = -1f;
            BeginPresentation(0);
            if (kind == BehaviourKind.ParticleEvents)
            {
                intervalElapsed = particleEvents.interval.initialElapsed;
                nextTimelineAudio = particleEvents.audio.startSeconds;
                randomTimelineAudioPlayed = false;
                if (particleEvents.expiry.prefab) expiryTracker = new VfxParticleExpiryTracker();
            }
            if (kind == BehaviourKind.Laser && !laser.line.renderer && laser.particles.emitter)
                StartParticleLaser();
        }

        internal void AdvanceTimeline(float elapsed, float delta, bool audible)
        {
            if (timelineStart < 0) timelineStart = elapsed;
            float age = elapsed - timelineStart;
            switch (kind)
            {
                case BehaviourKind.DestroyAfter:
                    if (age >= destroyAfterSeconds) gameObject.SetActive(false);
                    break;
                case BehaviourKind.Projectile:
                    if (projectile.autoPlay && !muzzlePlayed && projectile.muzzlePrefab)
                    {
                        muzzlePlayed = true;
                        timelineSpawn(projectile.muzzlePrefab, origin, transform.rotation, null, projectile.muzzleLifetime);
                    }
                    if (projectile.autoPlay) Sample(age, delta);
                    if (age >= releaseTime) gameObject.SetActive(false);
                    break;
                case BehaviourKind.Beam:
                    Sample(age, delta);
                    break;
                case BehaviourKind.ParticleEvents:
                    AdvanceParticleEvents(age, delta, audible);
                    break;
                case BehaviourKind.Laser:
                    UpdateLaser(delta);
                    break;
            }
        }

        public void ResetCameraViewport() => previousViewport = default;

        // Preview passes the camera and viewport explicitly on isolated instances.
        public void SampleCamera(Camera camera, int viewportWidth, int viewportHeight)
        {
            if (!camera) return;
            var data = cameraPresentation;
            var pose = camera.transform;
            if (data.mode == VfxCameraMode.FaceRenderingCamera)
            {
                transform.forward = data.turnOver ? pose.forward : -pose.forward;
                return;
            }
            if (data.mode == VfxCameraMode.FitViewportPlane)
            {
                FitViewportPlane(camera, data);
                return;
            }

            float halfHeight;
            if (data.mode == VfxCameraMode.FollowNearPlane)
            {
                float distance = camera.nearClipPlane + data.nearOffset;
                transform.SetPositionAndRotation(pose.position + pose.forward * distance, pose.rotation);
                halfHeight = camera.orthographic ? camera.orthographicSize : PerspectiveHalfHeight(camera, distance);
            }
            else
            {
                var viewport = new Vector2Int(viewportWidth, viewportHeight);
                if (viewport == previousViewport) return;
                previousViewport = viewport;
                // The legacy plane uses FOV even when the current camera is orthographic.
                halfHeight = PerspectiveHalfHeight(camera, Vector3.Distance(transform.position, pose.position));
            }
            float height = 2f * halfHeight * data.scaleCompensation;
            transform.localScale = new Vector3(height * camera.aspect, height, 1f);
        }

        static float PerspectiveHalfHeight(Camera camera, float distance) =>
            Mathf.Tan(camera.fieldOfView * 0.5f * Mathf.Deg2Rad) * distance;

        void FitViewportPlane(Camera camera, VfxCameraBehaviour data)
        {
            var pose = camera.transform;
            if (data.placeAtCameraOffset)
                transform.SetPositionAndRotation(pose.position + pose.rotation * data.cameraOffset, pose.rotation);

            var plane = data.viewportTarget ? data.viewportTarget : transform;
            float depth = Vector3.Dot(plane.position - pose.position, pose.forward);
            if (depth <= 0) return;

            float halfHeight = camera.orthographic ? camera.orthographicSize : PerspectiveHalfHeight(camera, depth);
            float height = 2f * halfHeight * data.scaleCompensation;
            var parent = plane.parent;
            float parentWidth = parent ? parent.TransformVector(plane.localRotation * Vector3.right).magnitude : 1f;
            float parentHeight = parent ? parent.TransformVector(plane.localRotation * Vector3.up).magnitude : 1f;
            if (parentWidth > 0 && parentHeight > 0)
                plane.localScale = new Vector3(height * camera.aspect / parentWidth, height / parentHeight, plane.localScale.z);
        }

        void OnTriggerEnter(Collider other)
        {
            if (kind == BehaviourKind.Projectile && !projectile.hostReportsHit) ReportHit(other.transform.position);
        }

        public void ReportHit(Vector3 point, Action<GameObject, Vector3> spawn = null)
        {
            if (hit || kind != BehaviourKind.Projectile) return;
            hit = true;
            hitPosition = point;
            if (projectile.impactPrefab)
            {
                if (spawn != null) spawn(projectile.impactPrefab, point);
                else if (timelineSpawn != null) timelineSpawn(projectile.impactPrefab, point, Quaternion.identity, null, projectile.impactLifetime);
                else SpawnProjectileEffect(projectile.impactPrefab, point, Quaternion.identity, projectile.impactLifetime);
            }
            if (projectile.body) projectile.body.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
            if (projectile.trail) projectile.trail.Stop(true, ParticleSystemStopBehavior.StopEmitting);
            foreach (var system in projectile.clearOnHit)
                if (system && system.gameObject.activeInHierarchy) system.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
            foreach (var system in projectile.drainOnHit)
                if (system && system.gameObject.activeInHierarchy) system.Stop(false, ParticleSystemStopBehavior.StopEmitting);
            foreach (var trail in projectile.flightTrails)
                if (trail) trail.emitting = false;
            if (projectile.stopAtHit) transform.position = point;
            if (projectile.audioSource) projectile.audioSource.Stop();
            releaseTime = Mathf.Min(releaseTime, time + projectile.releaseAfterHit);
        }

        static void SpawnProjectileEffect(GameObject prefab, Vector3 point, Quaternion rotation, float lifetime)
        {
            var instance = Instantiate(prefab, point, rotation);
            if (lifetime > 0) Destroy(instance, lifetime);
        }

        void SampleBeam(float seconds, float stepSeconds)
        {
            var target = targetOverride ? targetOverride : beam.target;
            if (!target) return;
            var endpoint = target.position;
            float elapsed = beam.advanceFormationPerLine ? seconds * beam.lines.Length : seconds;
            foreach (var line in beam.lines)
            {
                line.renderer.useWorldSpace = true;
                line.renderer.positionCount = 2;
                line.renderer.SetPosition(0, endpoint);
                line.renderer.SetPosition(1, line.renderer.transform.position);
                float width = line.fixedWidth || beam.formationSeconds <= 0 ? 1 : Mathf.Clamp01(elapsed / beam.formationSeconds);
                line.renderer.widthMultiplier = line.width * width;
                if (beam.advanceFormationPerLine) elapsed += stepSeconds;
            }
            float length = Vector3.Distance(transform.position, endpoint);
            float density = beam.densityReferenceLength > 0 ? Mathf.Max(1, length / beam.densityReferenceLength) : 1;
            foreach (var emitter in beam.emitters)
            {
                var ps = emitter.system;
                var direction = endpoint - ps.transform.position;
                if (direction.sqrMagnitude > 0) ps.transform.rotation = Quaternion.LookRotation(direction);
                var shape = ps.shape;
                shape.rotation = new Vector3(0, 90, 0);
                shape.radius = direction.magnitude * .5f;
                shape.position = Vector3.forward * shape.radius;
                var emission = ps.emission;
                emission.rateOverTime = emitter.baseRate * density;
            }
            if (!beam.impactNode) return;
            beam.impactNode.position = endpoint;
            if (endpoint != transform.position) beam.impactNode.LookAt(transform.position);
        }
    }
}
