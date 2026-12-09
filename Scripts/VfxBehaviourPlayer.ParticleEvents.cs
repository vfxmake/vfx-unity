using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    public enum VfxParticleIntervalAction { TriggerSubEmitters, Replay }
    public enum VfxImpactRotation { SurfaceNormal, TowardSource, FixedEuler }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxParticleInterval
    {
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem system;
        [UnityEngine.Scripting.Preserve]
        public VfxParticleIntervalAction action;
        [UnityEngine.Scripting.Preserve]
        public float seconds, initialElapsed;
        [UnityEngine.Scripting.Preserve]
        public int[] subEmitterSlots;

        // The source runs at most once in an update and drops the remainder.
        public bool Tick(ref float elapsed, float delta, bool ready)
        {
            elapsed += delta;
            if (elapsed < seconds || !ready) return false;
            elapsed = 0;
            return true;
        }
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxEventAudio
    {
        [UnityEngine.Scripting.Preserve]
        public AudioSource source;
        [UnityEngine.Scripting.Preserve]
        public bool repeat, randomVolume;
        [UnityEngine.Scripting.Preserve]
        public float startSeconds, repeatSeconds, minVolume, maxVolume;
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxParticleImpact
    {
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem system;
        [UnityEngine.Scripting.Preserve]
        public GameObject prefab;
        [UnityEngine.Scripting.Preserve]
        public float surfaceOffset, lifetime;
        [UnityEngine.Scripting.Preserve]
        public bool worldSpace;
        [UnityEngine.Scripting.Preserve]
        public VfxImpactRotation rotationMode;
        [UnityEngine.Scripting.Preserve]
        public Vector3 euler;

        public Pose At(Vector3 point, Vector3 normal, Vector3 sourcePosition)
        {
            var position = point + normal * surfaceOffset;
            var look = rotationMode == VfxImpactRotation.TowardSource ? sourcePosition - position : point + normal - position;
            var rotation = rotationMode == VfxImpactRotation.FixedEuler ? Quaternion.Euler(euler)
                : look.sqrMagnitude > 0 ? Quaternion.LookRotation(look) : Quaternion.identity;
            return new Pose(position, rotation);
        }
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxParticleExpiry
    {
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem system;
        [UnityEngine.Scripting.Preserve]
        public GameObject prefab;
        [UnityEngine.Scripting.Preserve]
        public int reserve;
        [UnityEngine.Scripting.Preserve]
        public float lifetime;
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public sealed class VfxParticleEvents
    {
        [UnityEngine.Scripting.Preserve]
        public VfxParticleInterval interval;
        [UnityEngine.Scripting.Preserve]
        public VfxEventAudio audio;
        [UnityEngine.Scripting.Preserve]
        public VfxParticleImpact impact;
        [UnityEngine.Scripting.Preserve]
        public VfxParticleExpiry expiry;
    }

    // Runtime and review both observe the last live sample. A particle can only
    // report expiration once, even if it survives to the next sample.
    public sealed class VfxParticleExpiryTracker
    {
        ParticleSystem.Particle[] particles = Array.Empty<ParticleSystem.Particle>();
        readonly HashSet<uint> triggered = new HashSet<uint>();
        readonly HashSet<uint> alive = new HashSet<uint>();
        readonly Predicate<uint> noLongerAlive;

        public VfxParticleExpiryTracker() => noLongerAlive = seed => !alive.Contains(seed);

        public void Reset() => triggered.Clear();

        public void Sample(ParticleSystem system, float delta, Action<Vector3> expire)
        {
            if (particles.Length < system.particleCount) Array.Resize(ref particles, system.particleCount);
            int count = system.GetParticles(particles);
            var main = system.main;
            var space = main.simulationSpace == ParticleSystemSimulationSpace.Local ? system.transform
                : main.simulationSpace == ParticleSystemSimulationSpace.Custom ? main.customSimulationSpace : null;
            alive.Clear();
            for (int i = 0; i < count; i++)
            {
                var particle = particles[i];
                uint seed = particle.randomSeed;
                alive.Add(seed);
                if (particle.remainingLifetime <= delta && triggered.Add(seed))
                    expire(space ? space.TransformPoint(particle.position) : particle.position);
            }
            triggered.RemoveWhere(noLongerAlive);
        }
    }

    public sealed partial class VfxBehaviourPlayer
    {
        [SerializeField] VfxParticleEvents particleEvents = new VfxParticleEvents();
        float nextTimelineAudio;
        bool randomTimelineAudioPlayed;
        float intervalElapsed, lastRenderTime;
        List<ParticleCollisionEvent> collisionEvents;
        List<GameObject> expiryPool;
        VfxParticleExpiryTracker expiryTracker;
        Action<Vector3> spawnExpiry;

        public VfxParticleEvents ParticleEvents => particleEvents;

        public void SetParticleEvents(VfxParticleEvents data)
        {
            kind = BehaviourKind.ParticleEvents;
            particleEvents = data;
        }

        void Start()
        {
            if (UseTimelineClock) return;
            if (kind == BehaviourKind.Laser)
            {
                StartParticleLaser();
                return;
            }
            if (kind != BehaviourKind.ParticleEvents) return;
            intervalElapsed = particleEvents.interval.initialElapsed;
            lastRenderTime = Time.time;
            var audio = particleEvents.audio;
            if (audio.source)
            {
                if (audio.randomVolume)
                {
                    audio.source.volume = UnityEngine.Random.Range(audio.minVolume, audio.maxVolume);
                    PlayEventAudio();
                }
                if (audio.repeat) InvokeRepeating(nameof(PlayEventAudio), audio.startSeconds, audio.repeatSeconds);
            }
            var expiry = particleEvents.expiry;
            if (expiry.prefab)
            {
                expiryTracker = new VfxParticleExpiryTracker();
                spawnExpiry = SpawnExpiredParticleEffect;
                expiryPool = new List<GameObject>(expiry.reserve);
                for (int i = 0; i < expiry.reserve; i++) CreateExpiryInstance();
            }
        }

        void PlayEventAudio() => particleEvents.audio.source.Play(0);

        void UpdateParticleEvents()
        {
            var interval = particleEvents.interval;
            if (interval.system && interval.action == VfxParticleIntervalAction.Replay &&
                interval.Tick(ref intervalElapsed, Time.deltaTime, true))
                interval.system.Play();
        }

        void RenderParticleEvents()
        {
            var interval = particleEvents.interval;
            if (!interval.system || interval.action != VfxParticleIntervalAction.TriggerSubEmitters) return;
            float now = Time.time;
            if (interval.Tick(ref intervalElapsed, now - lastRenderTime, interval.system.isPlaying))
                foreach (int slot in interval.subEmitterSlots) interval.system.TriggerSubEmitter(slot);
            lastRenderTime = now;
        }

        void OnParticleCollision(GameObject other)
        {
            if (kind != BehaviourKind.ParticleEvents || !particleEvents.impact.prefab || !particleEvents.impact.system ||
                (UseTimelineClock && timelineSpawn == null)) return;
            var impact = particleEvents.impact;
            collisionEvents ??= new List<ParticleCollisionEvent>();
            int count = impact.system.GetCollisionEvents(other, collisionEvents);
            for (int i = 0; i < count; i++)
            {
                var collision = collisionEvents[i];
                var pose = impact.At(collision.intersection, collision.normal, transform.position);
                if (timelineSpawn != null) timelineSpawn(impact.prefab, pose.position, pose.rotation, impact.worldSpace ? null : transform, impact.lifetime);
                else
                {
                    var instance = Instantiate(impact.prefab, pose.position, pose.rotation, impact.worldSpace ? null : transform);
                    Destroy(instance, impact.lifetime);
                }
            }
        }

        void AdvanceParticleEvents(float age, float delta, bool audible)
        {
            var interval = particleEvents.interval;
            if (interval.system && interval.system.gameObject.activeInHierarchy && interval.Tick(ref intervalElapsed, delta, true))
            {
                if (interval.action == VfxParticleIntervalAction.Replay) interval.system.Play(false);
                else foreach (int slot in interval.subEmitterSlots) interval.system.TriggerSubEmitter(slot);
            }
            var expiry = particleEvents.expiry;
            expiryTracker?.Sample(expiry.system, delta, point => timelineSpawn(expiry.prefab, point, Quaternion.identity, transform, expiry.lifetime));
            var audio = particleEvents.audio;
            if (!audio.source || !audio.source.enabled) return;
            if (audio.randomVolume && !randomTimelineAudioPlayed && (audible || age > 0))
            {
                randomTimelineAudioPlayed = true;
                if (audible)
                {
                    audio.source.volume = UnityEngine.Random.Range(audio.minVolume, audio.maxVolume);
                    PlayEventAudio();
                }
            }
            if (audio.repeat && audio.repeatSeconds > 0 && age >= nextTimelineAudio && (audible || age > 0))
            {
                nextTimelineAudio += (Mathf.Floor((age - nextTimelineAudio) / audio.repeatSeconds) + 1f) * audio.repeatSeconds;
                if (audible) PlayEventAudio();
            }
        }

        void UpdateParticleExpiry() => expiryTracker?.Sample(particleEvents.expiry.system, Time.deltaTime, spawnExpiry);

        GameObject CreateExpiryInstance()
        {
            var instance = Instantiate(particleEvents.expiry.prefab, transform);
            instance.SetActive(false);
            expiryPool.Add(instance);
            return instance;
        }

        void SpawnExpiredParticleEffect(Vector3 point)
        {
            var instance = expiryPool.Find(obj => !obj.activeSelf);
            if (!instance) instance = CreateExpiryInstance();
            instance.transform.SetPositionAndRotation(point, Quaternion.identity);
            instance.SetActive(true);
            StartCoroutine(ReturnToExpiryPool(instance));
        }

        IEnumerator ReturnToExpiryPool(GameObject instance)
        {
            yield return new WaitForSeconds(particleEvents.expiry.lifetime);
            if (instance) instance.SetActive(false);
        }
    }
}
