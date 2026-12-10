using System;
using System.Linq;
using System.Collections.Generic;
using UnityEngine;

namespace LordGame.Vfx
{
    [DisallowMultipleComponent]
    public sealed class VfxDemoPlayer : MonoBehaviour
    {
        [Serializable]
        public sealed class Cue
        {
            public GameObject target;
            public float startTime;
            public float stopEmissionTime;
            public float recycleTime;
            [NonSerialized] internal int phase;
            [NonSerialized] internal ParticleSystem[] particles;
        }

        [Serializable]
        public sealed class Actor
        {
            public string model, label;
            public Vector3 position, scale;
            public Quaternion rotation;
            public float startTime, offset, rate;
            public bool loop;
            [NonSerialized] internal GameObject instance;
            [NonSerialized] internal AnimationClip clip;
        }

        public Actor[] actors = Array.Empty<Actor>();
        public Cue[] cues = Array.Empty<Cue>();
        double started;

        void Start()
        {
            started = Time.timeAsDouble;
            foreach (var cue in cues)
            {
                if (!cue.target) continue;
                cue.target.SetActive(false);
                var particles = cue.target.GetComponentsInChildren<ParticleSystem>(true);
                var children = new HashSet<ParticleSystem>();
                foreach (var particle in particles)
                    for (int i = 0; i < particle.subEmitters.subEmittersCount; i++)
                        children.Add(particle.subEmitters.GetSubEmitterSystem(i));
                cue.particles = particles.Where(p => !children.Contains(p) &&
                    !p.GetComponentsInParent<ParticleSystem>(true).Any(parent => parent != p && particles.Contains(parent))).ToArray();
            }
            foreach (var actor in actors)
            {
                var model = Resources.Load<GameObject>(actor.model);
                if (!model) throw new InvalidOperationException("Missing exported character: " + actor.model);
                var placement = new GameObject(actor.label).transform;
                placement.SetParent(transform, false);
                placement.localPosition = actor.position;
                placement.localRotation = actor.rotation;
                placement.localScale = actor.scale;
                actor.instance = Instantiate(model, placement, false);
                var animation = actor.instance.GetComponent<Animation>();
                if (animation) animation.enabled = false;
                actor.clip = Resources.LoadAll<AnimationClip>(actor.model).FirstOrDefault(clip => !clip.name.StartsWith("__preview__", StringComparison.Ordinal));
            }
            Evaluate(0);
        }

        void Update() => Evaluate(Time.timeAsDouble - started);

        void Evaluate(double time)
        {
            foreach (var actor in actors)
            {
                if (!actor.clip || !actor.instance) continue;
                var local = (float)(Math.Max(0, time - actor.startTime) * actor.rate + actor.offset);
                actor.clip.SampleAnimation(actor.instance, actor.loop && actor.clip.length > 0
                    ? Mathf.Repeat(local, actor.clip.length) : Mathf.Clamp(local, 0, actor.clip.length));
            }
            foreach (var cue in cues)
            {
                if (!cue.target || cue.phase == 3 || time < cue.startTime) continue;
                if (time >= cue.recycleTime)
                {
                    cue.target.SetActive(false);
                    cue.phase = 3;
                    continue;
                }
                if (cue.phase == 0)
                {
                    cue.target.SetActive(true);
                    foreach (var ps in cue.particles)
                        if (ps.gameObject.activeInHierarchy) ps.Play(true);
                    cue.phase = 1;
                }
                if (cue.phase == 1 && time >= cue.stopEmissionTime)
                {
                    foreach (var ps in cue.particles)
                        ps.Stop(true, ParticleSystemStopBehavior.StopEmitting);
                    cue.phase = 2;
                }
            }
        }
    }
}

