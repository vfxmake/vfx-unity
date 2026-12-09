using System;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxParticleLaser
    {
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem emitter, startEffect, stopEffect;
        [UnityEngine.Scripting.Preserve]
        public Transform head;
        [UnityEngine.Scripting.Preserve]
        public ParticleSystem[] bodies;
        [UnityEngine.Scripting.Preserve]
        public float distance, endOffset;

        public static void SizeBody(ParticleSystem system, float length)
        {
            var main = system.main;
            main.startSize3D = true;
            main.startSizeX = main.startSizeX.constant;
            main.startSizeY = length;
            main.startSizeZ = 1f;
        }

        public void Place(float length)
        {
            if (head) head.localPosition = Vector3.forward * length;
            foreach (var system in bodies)
                SizeBody(system, length);
        }
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public struct VfxLineLaser
    {
        [UnityEngine.Scripting.Preserve]
        public LineRenderer renderer;
        [UnityEngine.Scripting.Preserve]
        public GameObject impact;
        [UnityEngine.Scripting.Preserve]
        public float maxLength, size, growthSeconds, holdSeconds, releaseSeconds, impactOffset;
        [UnityEngine.Scripting.Preserve]
        public float mainTilesPerUnit, noiseTilesPerUnit;
        [UnityEngine.Scripting.Preserve]
        public string noiseTexture;
        [UnityEngine.Scripting.Preserve]
        public bool continuous, playOnEnable, deactivateOnFinish, orientImpactAlongBeam, tileNoise;

        public VfxLaserFrame Sample(float age, float stopAt, float range, float contactDistance)
        {
            if (!continuous) stopAt = Mathf.Min(stopAt, growthSeconds + holdSeconds);
            if (age >= stopAt) return new VfxLaserFrame { stopping = true, releaseElapsed = age - stopAt };
            float length = Mathf.Min(range, maxLength) * (growthSeconds <= 0f ? 1f : Mathf.Clamp01(age / growthSeconds));
            bool hit = contactDistance <= length;
            return new VfxLaserFrame { visible = true, length = hit ? contactDistance : length, contact = hit };
        }
    }

    public struct VfxLaserFrame
    {
        public bool visible, contact, stopping;
        public float length, releaseElapsed;
    }

    [Serializable]
    [UnityEngine.Scripting.Preserve]
    public sealed class VfxLaserBehaviour
    {
        [UnityEngine.Scripting.Preserve]
        public VfxParticleLaser particles;
        [UnityEngine.Scripting.Preserve]
        public VfxLineLaser line;
    }

    public sealed partial class VfxBehaviourPlayer
    {
        [SerializeField] VfxLaserBehaviour laser = new VfxLaserBehaviour();
        public VfxLaserBehaviour Laser => laser;
        public VfxLaserFrame LaserFrame { get; private set; }

        float laserAge, laserStopAt, laserRange, laserWidth;
        float particleLaserLength;
        Vector3 laserContactPoint, laserContactNormal, particleLaserEnd, laserBaseScale;
        Vector4 laserMainST, laserNoiseST;
        int laserNoiseSTId;
        static readonly int LaserMainSTId = Shader.PropertyToID("_MainTex_ST");
        MaterialPropertyBlock laserProperties;
        ParticleSystem[] lineParticles, lineImpactParticles;
        bool laserRunning, laserContact, hasLaserRange, laserStartPlayed, stoppedLine, lineFinished;

        public void SetLaserPresentation(VfxLaserBehaviour data)
        {
            kind = BehaviourKind.Laser;
            laser = data;
        }

        // The host supplies geometry and the surface contact, if any. These calls never query targets.
        public void SetLaserEndpoints(Vector3 start, Vector3 end)
        {
            var delta = end - start;
            transform.position = start;
            if (delta.sqrMagnitude > 0) transform.rotation = Quaternion.LookRotation(delta);
            laserRange = delta.magnitude;
            hasLaserRange = true;
            if (laser.line.renderer) return;
            particleLaserEnd = end;
            particleLaserLength = Mathf.Max(0f, laserRange - laser.particles.endOffset);
            laser.particles.Place(particleLaserLength);
        }

        public void SetLaserContact(Vector3 point, Vector3 normal)
        {
            laserContact = true;
            laserContactPoint = point;
            laserContactNormal = normal;
        }

        public void ClearLaserContact() => laserContact = false;

        void EnableLaser()
        {
            if (laser.line.renderer)
            {
                PrepareLaserLine();
                laser.line.renderer.enabled = false;
                if (laser.line.playOnEnable) PlayLaser();
                return;
            }
            if (!hasLaserRange)
            {
                particleLaserLength = laser.particles.distance;
                particleLaserEnd = transform.position + transform.forward * (particleLaserLength + laser.particles.endOffset);
                laser.particles.Place(particleLaserLength);
            }
            laserRunning = true;
        }

        void StartParticleLaser()
        {
            if (!laser.line.renderer && laserRunning && !laserStartPlayed) SpawnParticleLaserStart();
        }

        void SpawnParticleLaserStart()
        {
            var effect = laser.particles.startEffect;
            if (effect)
            {
                if (timelineSpawn != null) timelineSpawn(effect.gameObject, transform.position, transform.rotation, transform, 0);
                else
                {
                    var instance = Instantiate(effect, transform);
                    instance.transform.SetLocalPositionAndRotation(Vector3.zero, Quaternion.identity);
                }
            }
            laserStartPlayed = true;
        }

        public void PlayLaser()
        {
            laserRunning = true;
            if (!laser.line.renderer)
            {
                var particles = laser.particles;
                particles.emitter.Play();
                SpawnParticleLaserStart();
                return;
            }
            PrepareLaserLine();
            laserAge = 0;
            laserStopAt = float.PositiveInfinity;
            stoppedLine = lineFinished = false;
            foreach (var system in lineParticles)
            {
                system.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
                if (Array.IndexOf(lineImpactParticles, system) < 0) system.Play(false);
            }
            UpdateLaser(0);
        }

        public void StopLaser()
        {
            if (!laserRunning) return;
            if (laser.line.renderer)
            {
                laserStopAt = Mathf.Min(laserStopAt, laserAge);
                UpdateLaser(0);
                return;
            }
            laserRunning = false;
            laser.particles.emitter.Stop();
            var stop = laser.particles.stopEffect;
            if (stop)
            {
                var instance = timelineSpawn != null ?
                    timelineSpawn(stop.gameObject, transform.position, transform.rotation, transform, 0).GetComponent<ParticleSystem>() :
                    Instantiate(stop, transform);
                if (!instance) return;
                instance.transform.position = transform.position;
                instance.transform.LookAt(particleLaserEnd);
                VfxParticleLaser.SizeBody(instance, particleLaserLength);
            }
        }

        void UpdateLaser(float delta)
        {
            if (!laserRunning || !laser.line.renderer) return;
            var data = laser.line;
            laserAge += delta;
            float range = hasLaserRange ? laserRange : data.maxLength;
            float contactDistance = laserContact ? Vector3.Distance(transform.position, laserContactPoint) : float.PositiveInfinity;
            var frame = data.Sample(laserAge, laserStopAt, range, contactDistance);
            RenderLaserLine(frame, laserContactPoint, laserContactNormal);
            if (!frame.stopping)
            {
                foreach (var ps in lineImpactParticles)
                {
                    if (frame.contact && !ps.isPlaying) ps.Play(false);
                    else if (!frame.contact && ps.isPlaying) ps.Stop(false, ParticleSystemStopBehavior.StopEmitting);
                }
                return;
            }
            if (!stoppedLine)
            {
                stoppedLine = true;
                foreach (var ps in lineParticles) ps.Stop(false, ParticleSystemStopBehavior.StopEmitting);
            }
            if (frame.releaseElapsed < data.releaseSeconds) return;
            if (!lineFinished)
            {
                lineFinished = true;
                foreach (var ps in lineParticles)
                    if (Array.IndexOf(lineImpactParticles, ps) < 0) ps.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
            }
            if (Array.Exists(lineImpactParticles, ps => ps.gameObject.activeInHierarchy && ps.IsAlive(false))) return;
            laserRunning = false;
            if (data.deactivateOnFinish) gameObject.SetActive(false);
        }

        void DisableLaser()
        {
            laserRunning = false;
            LaserFrame = default;
            if (!laser.line.renderer || lineParticles == null) return;
            laser.line.renderer.enabled = false;
            foreach (var ps in lineParticles) ps.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
        }

        void PrepareLaserLine()
        {
            if (laserProperties != null) return;
            var data = laser.line;
            laserProperties = new MaterialPropertyBlock();
            laserWidth = data.renderer.widthMultiplier;
            laserBaseScale = transform.localScale;
            laserNoiseSTId = Shader.PropertyToID(data.noiseTexture + "_ST");
            var material = data.renderer.sharedMaterial;
            if (material && material.HasProperty(LaserMainSTId)) laserMainST = material.GetVector(LaserMainSTId);
            if (material && material.HasProperty(laserNoiseSTId)) laserNoiseST = material.GetVector(laserNoiseSTId);
            lineParticles = GetComponentsInChildren<ParticleSystem>(true);
            lineImpactParticles = data.impact ? data.impact.GetComponentsInChildren<ParticleSystem>(true) : Array.Empty<ParticleSystem>();
            data.renderer.useWorldSpace = true;
            data.renderer.positionCount = 2;
        }

        // Geometry only. The fixed-clock preview supplies the same host inputs on both sides.
        public void RenderLaserLine(VfxLaserFrame frame, Vector3 point, Vector3 normal)
        {
            PrepareLaserLine();
            LaserFrame = frame;
            var data = laser.line;
            var line = data.renderer;
            line.enabled = frame.visible;
            if (!frame.visible) return;
            transform.localScale = laserBaseScale * data.size;
            line.widthMultiplier = laserWidth * data.size;
            var start = transform.position;
            var end = start + transform.forward * frame.length;
            line.SetPosition(0, start);
            line.SetPosition(1, end);
            line.GetPropertyBlock(laserProperties);
            laserMainST.x = data.mainTilesPerUnit * frame.length / data.size;
            laserMainST.z = 0f;
            laserProperties.SetVector(LaserMainSTId, laserMainST);
            if (data.tileNoise)
            {
                laserNoiseST.x = data.noiseTilesPerUnit * frame.length / data.size;
                laserNoiseST.z = 0f;
                laserProperties.SetVector(laserNoiseSTId, laserNoiseST);
            }
            line.SetPropertyBlock(laserProperties);
            if (!data.impact) return;
            if (normal.sqrMagnitude == 0) normal = -transform.forward;
            data.impact.transform.position = frame.contact ? point + normal * data.impactOffset : end;
            if (frame.contact)
                data.impact.transform.rotation = data.orientImpactAlongBeam ? transform.rotation : Quaternion.LookRotation(normal);
        }
    }
}
