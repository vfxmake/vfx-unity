using System;
using UnityEngine;

namespace LordGame.Vfx.Analysis
{
    public enum VfxSequenceWrap { Once, Hold, Loop, PingPong }
    public enum VfxActivationOnStop { Restore, Inactive, Keep, Active }
    public enum VfxTransformProperty { Position, Rotation, Scale }

    [Serializable]
    public struct VfxTimeWindow
    {
        public float start, end;
        public bool includeEnd;
        public bool Contains(float seconds) => seconds >= start && (seconds < end || (includeEnd && seconds == end));
    }

    [Serializable]
    public sealed class VfxActivationTrack
    {
        public int binding;
        public VfxTimeWindow[] windows;
        public bool activeOutside;
        public bool restartOnWindowChange;
        public VfxActivationOnStop onStop;
    }

    [Serializable]
    public struct VfxParticleClip
    {
        public VfxTimeWindow window;
        public float clipIn, rate;
    }

    [Serializable]
    public sealed class VfxParticleTrack
    {
        public int binding;
        public uint seed;
        public VfxParticleClip[] clips;
    }

    [Serializable]
    public struct VfxTransformKey
    {
        public float time;
        public Vector3 value;
        public Quaternion rotation;
    }

    [Serializable]
    public sealed class VfxTransformTrack
    {
        public int binding;
        public VfxTransformProperty property;
        public int axes = 7; // X = 1, Y = 2, Z = 4. Rotations always write a whole quaternion.
        public VfxTimeWindow window;
        public bool holdOutside = true;
        public VfxTransformKey[] keys;
    }

    public enum VfxPropertyKind { LineWidthMultiplier, MaterialFloat, MaterialVector }

    [Serializable]
    public struct VfxPropertyKey
    {
        public float time;
        public Vector4 value;
        public bool assigned;
    }

    [Serializable]
    public sealed class VfxPropertyTrack
    {
        public int binding;
        public VfxPropertyKind kind;
        public string property;
        public VfxPropertyKey[] keys;
    }

    [Serializable]
    public sealed class VfxLocalMotion
    {
        public int binding;
        public Vector3 spinAxis;
        public float degreesPerSecond, stepSeconds, positionPeriod;
        public bool resumeRotationOnEnable;
        public VfxTransformKey[] positionKeys = Array.Empty<VfxTransformKey>();
    }

    [Serializable]
    public sealed class VfxParticleStage
    {
        public int binding;
        public float start, stopAfter;
        public bool overrideStartEmissionRate;
        public float startEmissionRate;
        public int[] stopEmissionBindings = Array.Empty<int>();
        public int[] clearBindings = Array.Empty<int>();
    }

    // Portable data. Indices in the tracks refer to nodes in the exported Prefab.
    [Serializable]
    public sealed class VfxSequenceData
    {
        [Min(.001f)] public float duration = 1f;
        public bool autoPlay = true;
        public bool unscaledTime;
        public bool resetTransformsOnDisable;
        public VfxSequenceWrap wrap;
        public string[] nodeIds = Array.Empty<string>();
        public VfxActivationTrack[] activation = Array.Empty<VfxActivationTrack>();
        public VfxParticleTrack[] particles = Array.Empty<VfxParticleTrack>();
        public VfxTransformTrack[] transforms = Array.Empty<VfxTransformTrack>();
        public VfxPropertyTrack[] properties = Array.Empty<VfxPropertyTrack>();
        public VfxLocalMotion[] localMotions = Array.Empty<VfxLocalMotion>();
        public VfxParticleStage[] particleStages = Array.Empty<VfxParticleStage>();
    }

    [DisallowMultipleComponent]
    [AddComponentMenu("VFX/VFX Sequence Player")]
    public sealed class VfxSequencePlayer : MonoBehaviour
    {
        public const int SimulationHz = 50;
        const float StepSeconds = 1f / SimulationHz;
        const float TimeEpsilon = .000001f, TickEpsilon = .0001f;

        [SerializeField] VfxSequenceData sequence = new VfxSequenceData();
        [SerializeField] Transform[] bindings = Array.Empty<Transform>();
        [SerializeField] Transform activationSource;
        [SerializeField] GameObject[] exportExcludedBranches = Array.Empty<GameObject>();
        [SerializeField] Component[] exportExcludedComponents = Array.Empty<Component>();
        struct ParticleState { public int clip; public float time; }
        struct Pose { public Vector3 position, scale; public Quaternion rotation; }
        sealed class StageState
        {
            public ParticleSystem root;
            public ParticleSystem[] stop, clear;
            public bool[] emissionEnabled;
            public float originalRate;
            public int tick;
            public bool started, ended;
        }
        ParticleSystem[] emitters, subEmitters;
        StageState[] stages;
        ParticleState[] particleStates;
        bool[] initialActive;
        int[] activationWindows;
        Pose[] initialPoses;
        Quaternion[] motionRotations;
        struct PropertyState
        {
            public Renderer renderer;
            public int id;
            public Vector4 initial;
            public bool written;
        }
        PropertyState[] propertyStates;
        MaterialPropertyBlock propertyBlock;
        bool playing, stopped = true;
        bool motionPlaying;
        bool activationActive;
        float elapsed, sampledTime;
        float motionTime;
        int cycle;

        public VfxSequenceData Sequence => sequence;
        internal bool UseTimelineClock { get; set; }
        public bool IsPlaying => playing;
        public float TimeSeconds => elapsed;
        public int BindingCount => bindings.Length;
        public Transform ActivationSource => activationSource;
        public System.Collections.Generic.IReadOnlyList<GameObject> ExportExcludedBranches => exportExcludedBranches;
        public System.Collections.Generic.IReadOnlyList<Component> ExportExcludedComponents => exportExcludedComponents;
        public Transform Target(int binding) => bindings[binding];
        public ParticleSystem ParticleTarget(int binding) => Target(binding).GetComponent<ParticleSystem>();

        public void SetSequence(VfxSequenceData data, Transform[] targets)
        {
            Stop();
            if (emitters != null) ClearParticles();
            sequence = data;
            bindings = targets;
            emitters = null;
        }

        public void SetActivationSource(Transform source) => activationSource = source;

        public void SetExportExclusions(GameObject[] branches, Component[] components)
        {
            exportExcludedBranches = branches;
            exportExcludedComponents = components;
        }

        void OnEnable()
        {
            if (UseTimelineClock) return;
            BeginTimeline();
        }

        internal void BeginTimeline()
        {
            activationActive = !activationSource || activationSource.gameObject.activeInHierarchy;
            if (activationActive) BeginActivation();
        }

        public void BeginActivation()
        {
            if (sequence.autoPlay) Play();
            motionPlaying = sequence.localMotions.Length != 0;
            if (!motionPlaying) return;
            Initialize();
            for (int i = 0; i < sequence.localMotions.Length; i++)
                if (sequence.localMotions[i].resumeRotationOnEnable)
                    motionRotations[i] = Target(sequence.localMotions[i].binding).localRotation;
        }

        void OnDisable() => Stop();

        void Update()
        {
            if (!UseTimelineClock) Advance(sequence.unscaledTime ? Time.unscaledDeltaTime : Time.deltaTime);
        }

        internal void Advance(float delta)
        {
            if (activationSource)
            {
                bool active = activationSource.gameObject.activeInHierarchy;
                if (active != activationActive)
                {
                    activationActive = active;
                    if (active) BeginActivation();
                    else Stop();
                }
                if (!active) return;
            }
            if (playing)
            {
                float next = elapsed + delta;
                if (next < sequence.duration || sequence.wrap == VfxSequenceWrap.Loop || sequence.wrap == VfxSequenceWrap.PingPong)
                    SeekSequence(next);
                else
                {
                    SeekSequence(sequence.duration);
                    if (sequence.wrap == VfxSequenceWrap.Once) FinishSequence();
                    playing = false;
                }
            }
            if (motionPlaying)
            {
                motionTime += delta;
                SampleMotions(motionTime);
            }
        }

        internal System.Collections.Generic.IEnumerable<ParticleSystem> TimelineParticles()
        {
            Initialize();
            foreach (var emitter in emitters) yield return emitter;
            foreach (var emitter in subEmitters) yield return emitter;
            foreach (var stage in stages)
                foreach (var system in stage.root.GetComponentsInChildren<ParticleSystem>(true))
                    yield return system;
        }

        public void Play()
        {
            if (stopped || (elapsed >= sequence.duration &&
                (sequence.wrap == VfxSequenceWrap.Once || sequence.wrap == VfxSequenceWrap.Hold)))
                SeekSequence(0);
            playing = true;
            motionPlaying = sequence.localMotions.Length != 0;
        }

        public void Pause() => playing = motionPlaying = false;

        // Sample the absolute sequence time. Review and recording call this on a disabled copy.
        public void Seek(float seconds)
        {
            SeekSequence(seconds);
            motionTime = Mathf.Max(0, seconds);
            SampleMotions(motionTime);
        }

        void SeekSequence(float seconds)
        {
            Initialize();
            elapsed = Mathf.Max(0, seconds);
            float local = LocalTime(sequence.wrap, elapsed, sequence.duration);
            int nextCycle = sequence.wrap == VfxSequenceWrap.Loop ? Mathf.FloorToInt(elapsed / sequence.duration) : 0;
            if (stopped || local < sampledTime || cycle != nextCycle)
            {
                ClearParticles();
                Sample(0);
                sampledTime = 0;
                cycle = nextCycle;
                stopped = false;
            }
            if (emitters.Length > 0 || stages.Length > 0)
            {
                while (local - sampledTime > StepSeconds + TimeEpsilon)
                {
                    sampledTime += StepSeconds;
                    Sample(sampledTime);
                }
            }
            Sample(local);
            sampledTime = local;
        }

        public void Stop()
        {
            Pause();
            motionTime = 0;
            FinishSequence();
            if (sequence.resetTransformsOnDisable && emitters != null) SampleTransforms(0);
        }

        void FinishSequence()
        {
            if (stopped) return;
            stopped = true;
            for (int i = 0; i < sequence.activation.Length; i++)
            {
                var track = sequence.activation[i];
                activationWindows[i] = -1;
                if (track.onStop != VfxActivationOnStop.Keep)
                    bindings[track.binding].gameObject.SetActive(track.onStop == VfxActivationOnStop.Active ||
                        (track.onStop == VfxActivationOnStop.Restore && initialActive[i]));
            }
            RestoreProperties();
            elapsed = 0;
        }

        public static float LocalTime(VfxSequenceWrap wrap, float seconds, float duration)
        {
            if (duration <= 0) return 0;
            if (wrap == VfxSequenceWrap.Loop) return Mathf.Repeat(seconds, duration);
            if (wrap == VfxSequenceWrap.PingPong) return Mathf.PingPong(seconds, duration);
            return Mathf.Min(seconds, duration);
        }

        void Initialize()
        {
            if (emitters != null) return;
            initialActive = new bool[sequence.activation.Length];
            activationWindows = new int[initialActive.Length];
            for (int i = 0; i < initialActive.Length; i++)
            {
                initialActive[i] = bindings[sequence.activation[i].binding].gameObject.activeSelf;
                activationWindows[i] = -1;
            }
            InitializeProperties();

            initialPoses = new Pose[sequence.transforms.Length];
            for (int i = 0; i < initialPoses.Length; i++)
            {
                var target = bindings[sequence.transforms[i].binding];
                initialPoses[i] = new Pose { position = target.localPosition, scale = target.localScale, rotation = target.localRotation };
            }
            motionRotations = new Quaternion[sequence.localMotions.Length];
            for (int i = 0; i < motionRotations.Length; i++)
                motionRotations[i] = Target(sequence.localMotions[i].binding).localRotation;

            stages = new StageState[sequence.particleStages.Length];
            for (int i = 0; i < stages.Length; i++)
            {
                var track = sequence.particleStages[i];
                var ps = ParticleTarget(track.binding);
                var state = stages[i] = new StageState {
                    root = ps, originalRate = ps.emission.rateOverTimeMultiplier,
                    stop = Array.ConvertAll(track.stopEmissionBindings, ParticleTarget),
                    clear = Array.ConvertAll(track.clearBindings, ParticleTarget)
                };
                state.emissionEnabled = Array.ConvertAll(state.stop, system => system.emission.enabled);
                foreach (var system in ps.GetComponentsInChildren<ParticleSystem>(true))
                {
                    uint seed = system.useAutoRandomSeed ? (uint)UnityEngine.Random.Range(1, int.MaxValue) : system.randomSeed;
                    PrepareEmitter(system, seed);
                }
            }

            emitters = new ParticleSystem[sequence.particles.Length];
            particleStates = new ParticleState[emitters.Length];
            var dependencies = new System.Collections.Generic.HashSet<ParticleSystem>();
            for (int i = 0; i < emitters.Length; i++)
            {
                var track = sequence.particles[i];
                var ps = emitters[i] = ParticleTarget(track.binding);
                PrepareEmitter(ps, Math.Max(1u, track.seed));
                var module = ps.subEmitters;
                if (!module.enabled) continue;
                for (int j = 0; j < module.subEmittersCount; j++)
                {
                    var child = module.GetSubEmitterSystem(j);
                    if (child && dependencies.Add(child))
                        PrepareEmitter(child, child.useAutoRandomSeed ? Math.Max(1u, track.seed) + (uint)j + 1 : child.randomSeed);
                }
            }
            subEmitters = new ParticleSystem[dependencies.Count];
            dependencies.CopyTo(subEmitters);
        }

        static void PrepareEmitter(ParticleSystem ps, uint seed)
        {
            var main = ps.main;
            main.playOnAwake = false;
            ps.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
            ps.useAutoRandomSeed = false;
            ps.randomSeed = seed;
        }

        void ClearParticles()
        {
            Array.Fill(activationWindows, -1);
            foreach (var stage in stages)
            {
                stage.root.Stop(true, ParticleSystemStopBehavior.StopEmittingAndClear);
                stage.root.gameObject.SetActive(false);
                var rootEmission = stage.root.emission;
                rootEmission.rateOverTimeMultiplier = stage.originalRate;
                for (int i = 0; i < stage.stop.Length; i++)
                {
                    var emission = stage.stop[i].emission;
                    emission.enabled = stage.emissionEnabled[i];
                }
                stage.tick = 0;
                stage.started = stage.ended = false;
            }
            foreach (var child in subEmitters) child.Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
            for (int i = 0; i < emitters.Length; i++)
            {
                emitters[i].Stop(false, ParticleSystemStopBehavior.StopEmittingAndClear);
                particleStates[i].clip = -1;
            }
        }

        void Sample(float seconds)
        {
            for (int i = 0; i < sequence.activation.Length; i++)
            {
                var track = sequence.activation[i];
                int window = -1;
                for (int j = 0; j < track.windows.Length; j++)
                    if (track.windows[j].Contains(seconds)) { window = j; break; }
                var target = bindings[track.binding].gameObject;
                if (track.restartOnWindowChange && window >= 0 && activationWindows[i] >= 0 && window != activationWindows[i])
                    target.SetActive(false);
                target.SetActive(track.activeOutside || window >= 0);
                activationWindows[i] = window;
            }
            SampleTransforms(seconds);
            SampleProperties(seconds);
            for (int i = 0; i < emitters.Length; i++) SampleParticle(i, seconds);
            for (int i = 0; i < stages.Length; i++) SampleStage(stages[i], sequence.particleStages[i], seconds);
        }

        void SampleTransforms(float seconds)
        {
            for (int i = 0; i < sequence.transforms.Length; i++)
            {
                var track = sequence.transforms[i];
                var target = bindings[track.binding];
                bool useTrack = track.holdOutside || track.window.Contains(seconds) || seconds == track.window.end;
                var key = useTrack ? SampleKeys(track.keys, Mathf.Clamp(seconds, track.window.start, track.window.end)) : default;
                var initial = initialPoses[i];
                switch (track.property)
                {
                    case VfxTransformProperty.Position:
                        target.localPosition = WriteAxes(target.localPosition, useTrack ? key.value : initial.position, track.axes);
                        break;
                    case VfxTransformProperty.Rotation:
                        target.localRotation = useTrack ? key.rotation : initial.rotation;
                        break;
                    case VfxTransformProperty.Scale:
                        target.localScale = WriteAxes(target.localScale, useTrack ? key.value : initial.scale, track.axes);
                        break;
                }
            }
        }

        void InitializeProperties()
        {
            propertyStates = new PropertyState[sequence.properties.Length];
            if (propertyStates.Length == 0) return;
            propertyBlock ??= new MaterialPropertyBlock();
            for (int i = 0; i < propertyStates.Length; i++)
            {
                var track = sequence.properties[i];
                var renderer = bindings[track.binding].GetComponent<Renderer>();
                ref var state = ref propertyStates[i];
                state.renderer = renderer;
                if (track.kind == VfxPropertyKind.LineWidthMultiplier)
                {
                    state.initial.x = ((LineRenderer)renderer).widthMultiplier;
                    continue;
                }
                state.id = Shader.PropertyToID(track.property);
                renderer.GetPropertyBlock(propertyBlock);
                if (propertyBlock.HasProperty(state.id))
                    state.initial = track.kind == VfxPropertyKind.MaterialFloat
                        ? new Vector4(propertyBlock.GetFloat(state.id), 0, 0, 0) : propertyBlock.GetVector(state.id);
                else if (renderer.sharedMaterial && renderer.sharedMaterial.HasProperty(state.id))
                    state.initial = track.kind == VfxPropertyKind.MaterialFloat
                        ? new Vector4(renderer.sharedMaterial.GetFloat(state.id), 0, 0, 0) : renderer.sharedMaterial.GetVector(state.id);
            }
        }

        void SampleProperties(float seconds)
        {
            for (int i = 0; i < propertyStates.Length; i++)
            {
                var track = sequence.properties[i];
                var key = SamplePropertyKeys(track.keys, seconds);
                ref var state = ref propertyStates[i];
                if (key.assigned || state.written)
                    WriteProperty(track.kind, state, key.assigned ? key.value : state.initial);
                state.written = key.assigned;
            }
        }

        void RestoreProperties()
        {
            for (int i = 0; i < propertyStates.Length; i++)
            {
                ref var state = ref propertyStates[i];
                if (!state.written) continue;
                WriteProperty(sequence.properties[i].kind, state, state.initial);
                state.written = false;
            }
        }

        void WriteProperty(VfxPropertyKind kind, PropertyState state, Vector4 value)
        {
            if (kind == VfxPropertyKind.LineWidthMultiplier)
            {
                ((LineRenderer)state.renderer).widthMultiplier = value.x;
                return;
            }
            state.renderer.GetPropertyBlock(propertyBlock);
            if (kind == VfxPropertyKind.MaterialFloat) propertyBlock.SetFloat(state.id, value.x);
            else propertyBlock.SetVector(state.id, value);
            state.renderer.SetPropertyBlock(propertyBlock);
        }

        static VfxPropertyKey SamplePropertyKeys(VfxPropertyKey[] keys, float time)
        {
            int low = 0, high = keys.Length - 1;
            if (time <= keys[low].time) return keys[low];
            if (time >= keys[high].time) return keys[high];
            while (high - low > 1)
            {
                int middle = (low + high) / 2;
                if (keys[middle].time <= time) low = middle;
                else high = middle;
            }
            var key = keys[low];
            if (key.assigned && keys[high].assigned)
                key.value = Vector4.LerpUnclamped(key.value, keys[high].value, Mathf.InverseLerp(key.time, keys[high].time, time));
            return key;
        }

        void SampleMotions(float seconds)
        {
            Initialize();
            for (int i = 0; i < sequence.localMotions.Length; i++)
            {
                var motion = sequence.localMotions[i];
                var target = Target(motion.binding);
                float time = motion.stepSeconds > 0
                    ? Mathf.Floor(seconds / motion.stepSeconds + TickEpsilon) * motion.stepSeconds : seconds;
                target.localRotation = motionRotations[i] * Quaternion.AngleAxis(time * motion.degreesPerSecond, motion.spinAxis);
                if (motion.positionKeys.Length != 0)
                    target.localPosition = SampleKeys(motion.positionKeys, Mathf.Repeat(time, motion.positionPeriod)).value;
            }
        }

        static void SampleStage(StageState state, VfxParticleStage stage, float seconds)
        {
            if (seconds + TimeEpsilon < stage.start) return;
            if (!state.started)
            {
                state.root.gameObject.SetActive(true);
                if (stage.overrideStartEmissionRate)
                {
                    var emission = state.root.emission;
                    emission.rateOverTimeMultiplier = stage.startEmissionRate;
                }
                state.root.Simulate(0, true, true, false);
                state.started = true;
            }
            int tick = Mathf.FloorToInt((seconds - stage.start) * SimulationHz + TickEpsilon);
            while (state.tick < tick)
            {
                state.root.Simulate(StepSeconds, true, false, false);
                state.tick++;
            }
            float local = seconds - stage.start;
            if (state.ended || stage.stopAfter <= 0 || local + TimeEpsilon < stage.stopAfter) return;
            var rootEmission = state.root.emission;
            rootEmission.rateOverTimeMultiplier = 0;
            foreach (var system in state.stop)
            {
                var emission = system.emission;
                emission.enabled = false;
            }
            foreach (var system in state.clear) system.Clear(false);
            state.ended = true;
        }

        void SampleParticle(int index, float seconds)
        {
            var ps = emitters[index];
            var clips = sequence.particles[index].clips;
            ref var state = ref particleStates[index];
            int clip = -1;
            if (ps.gameObject.activeInHierarchy)
                for (int i = 0; i < clips.Length; i++)
                    if (clips[i].window.Contains(seconds)) { clip = i; break; }
            if (clip < 0)
            {
                state.clip = -1;
                return;
            }
            var current = clips[clip];
            float local = current.clipIn + (seconds - current.window.start) * current.rate;
            if (state.clip != clip || local < state.time)
            {
                ps.Simulate(0, false, true, false);
                state.time = 0;
            }
            float remaining = local - state.time;
            while (remaining > Time.maximumDeltaTime)
            {
                ps.Simulate(Time.maximumDeltaTime, false, false, false);
                remaining -= Time.maximumDeltaTime;
            }
            if (remaining > 0) ps.Simulate(remaining, false, false, false);
            state = new ParticleState { clip = clip, time = local };
        }

        static VfxTransformKey SampleKeys(VfxTransformKey[] keys, float time)
        {
            int low = 0, high = keys.Length - 1;
            if (time <= keys[low].time) return keys[low];
            if (time >= keys[high].time) return keys[high];
            while (high - low > 1)
            {
                int mid = (low + high) / 2;
                if (keys[mid].time <= time) low = mid;
                else high = mid;
            }
            float t = Mathf.InverseLerp(keys[low].time, keys[high].time, time);
            return new VfxTransformKey
            {
                value = Vector3.LerpUnclamped(keys[low].value, keys[high].value, t),
                rotation = Quaternion.SlerpUnclamped(keys[low].rotation, keys[high].rotation, t)
            };
        }

        static Vector3 WriteAxes(Vector3 current, Vector3 value, int axes)
        {
            if ((axes & 1) != 0) current.x = value.x;
            if ((axes & 2) != 0) current.y = value.y;
            if ((axes & 4) != 0) current.z = value.z;
            return current;
        }
    }
}
