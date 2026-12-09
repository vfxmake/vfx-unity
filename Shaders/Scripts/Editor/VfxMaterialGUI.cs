using System;
using System.Linq;
using Newtonsoft.Json.Linq;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace LordGame.Vfx.Shaders.Editor
{
    public abstract class VfxMaterialGUI : ShaderGUI
    {
        protected abstract string SurfaceType { get; }
        private ShaderGUI inspector;
        private string inspectorType;

        private ShaderGUI PipelineInspector()
        {
            string name = GraphicsSettings.currentRenderPipeline
                ? "UnityEditor.ShaderGraph" + SurfaceType + "GUI"
                : "UnityEditor.Rendering.BuiltIn.ShaderGraph.BuiltIn" + SurfaceType + "GUI";
            if (name != inspectorType)
            {
                // URP's graph inspectors are internal but registered as ShaderGUIs.
                var type = TypeCache.GetTypesDerivedFrom<ShaderGUI>().FirstOrDefault(t => t.FullName == name);
                inspector = type == null ? null : (ShaderGUI)Activator.CreateInstance(type, true);
                inspectorType = name;
            }
            return inspector;
        }

        public override void OnGUI(MaterialEditor editor, MaterialProperty[] properties)
        {
            var gui = PipelineInspector();
            if (gui != null) gui.OnGUI(editor, properties);
            else base.OnGUI(editor, properties);
            if (editor.targets.OfType<Material>().Any(m => m.HasProperty("_UseFlipbookBlending") &&
                m.GetFloat("_UseFlipbookBlending") > 0.5f &&
                (m.GetFloat("_UseAlphaOverrideCustomUV") > 0.5f || m.GetFloat("_UseSecondaryCustomUV") > 0.5f)))
                EditorGUILayout.HelpBox("Flipbook blending reserves TEXCOORD2.xyz. Disable Mask Custom UV and Secondary Custom UV, and configure the particle streams before previewing.", MessageType.Warning);
        }

        public override void ValidateMaterial(Material material)
        {
            PipelineInspector()?.ValidateMaterial(material);
        }

        private static readonly System.Collections.Generic.Dictionary<string, string> ConvertedShaders =
            new System.Collections.Generic.Dictionary<string, string>(StringComparer.Ordinal)
            {
                { "Piloto Studio/PBR FX", "Lordgame/VFX/PBRAnimated" },
                { "Piloto Studio/Piloto PBR Gemstones", "Lordgame/VFX/PBRGemstone" },
                { "Piloto Studio/Piloto PBR Simple", "Lordgame/VFX/PBR" },
                { "Piloto Studio/Piloto Warp", "Lordgame/VFX/ScreenDistortion" },
                { "Piloto Studio/PilotoToon Fish", "Lordgame/VFX/ToonWiggle" },
                { "Piloto Studio/PilotoToon Mobile", "Lordgame/VFX/ToonSimple" },
                { "Piloto Studio/PilotoToon", "Lordgame/VFX/Toon" },
                { "Piloto Studio/Uber Overlay FX", "Lordgame/VFX/SurfaceOverlay" },
                { "Piloto Studio/Uber Cubemap", "Lordgame/VFX/UberCubemap" },
                { "Piloto Studio/Uber Matcap", "Lordgame/VFX/UberMatcap" },
                { "Piloto Studio/UberFXSG", "Lordgame/VFX/Uber" },
                { "Piloto Studio/UberFXSG_Parallax", "Lordgame/VFX/UberParallax" },
            };

        public override void AssignNewShaderToMaterial(Material material, Shader oldShader, Shader newShader)
        {
            if (!oldShader || !newShader || !ConvertedShaders.TryGetValue(oldShader.name, out var target) || newShader.name != target)
            {
                var gui = PipelineInspector();
                if (gui != null) gui.AssignNewShaderToMaterial(material, oldShader, newShader);
                else base.AssignNewShaderToMaterial(material, oldShader, newShader);
                return;
            }

            var copy = CreateCompatibleCopy(material, newShader);
            try
            {
                if (material.parent != null) material.parent = null;
                material.shader = newShader;
                material.CopyPropertiesFromMaterial(copy);
                CopyRenderState(copy, material);
            }
            finally
            {
                UnityEngine.Object.DestroyImmediate(copy);
            }
        }

        private static readonly System.Collections.Generic.Dictionary<string, string> UberProperties =
            new System.Collections.Generic.Dictionary<string, string>(StringComparer.Ordinal)
            {
                { "_MainTexturePanning", "_MainUVPanSpeed" },
                { "_USESOFTALPHA", "_UseSoftParticles" },
                { "_SoftFadeFactor", "_SoftParticlesFadeDistance" },
                { "_USEALPHAOVERRIDE", "_UseAlphaOverrideMap" },
                { "_AlphaOverride", "_AlphaOverrideMap" },
                { "_AlphaOverridePanning", "_AlphaOverrideUVPanSpeed" },
                { "_Alpha_Clip_Threshold", "_AlphaClipThreshold" },
                { "_DetailNoise", "_DetailNoiseMap" },
                { "_DetailNoisePanning", "_DetailNoiseUVPanSpeed" },
                { "_DetailDisolveChannel", "_DetailDissolveChannel" },
                { "_Disolve_Fade_Range", "_DissolveFadeRange" },
                { "_USERAMP", "_UseLegacyColorRamp" },
                { "_WhiteColor", "_RampHighColor" },
                { "_MidColor", "_RampMidColor" },
                { "_LastColor", "_RampLowColor" },
                { "_MiddlePointPos", "_RampHighPoint" },
                { "_MiddlePointPos1", "_RampLowPoint" },
                { "_FRESNEL", "_UseFresnel" },
                { "_Invert_Fresnel", "_InvertFresnel" },
                { "_Tint_Fresnel", "_TintFresnel" },
                { "_USEUVOFFSET", "_UseCustomMainUVOffset" },
                { "_DISABLEEROSION", "_UseLegacyErosionBypass" },
                { "_DeviceDepthFadeDistance", "_DeviceDepthFadeMultiplier" },
                { "_DeviceDepthFadeMax", "_DeviceDepthFadeDivisor" },
            };

        private static readonly System.Collections.Generic.Dictionary<string, string> UberKeywords =
            new System.Collections.Generic.Dictionary<string, string>(StringComparer.Ordinal)
            {
                { "_USESOFTALPHA", "VFX_KW_SOFT_PARTICLES" },
                { "_USEALPHAOVERRIDE", "VFX_KW_ALPHA_OVERRIDE" },
                { "_USERAMP", "VFX_KW_LEGACY_COLOR_RAMP" },
                { "_USEUVOFFSET", "VFX_KW_CUSTOM_MAIN_UV_OFFSET" },
                { "_FRESNEL", "VFX_KW_FRESNEL" },
                { "_DISABLEEROSION", "VFX_KW_EROSION_OFF" },
                { "_PILOTO_DYNAMIC_DENSITY", "VFX_KW_DYNAMIC_DENSITY" },
            };

        internal static string ResolveUberProperty(string name) => UberProperties.TryGetValue(name, out var current) ? current : name;
        internal static string ResolveUberKeyword(string name) => UberKeywords.TryGetValue(name, out var current) ? current : name;

        private static readonly System.Collections.Generic.Dictionary<string, string> UberKeywordProperties =
            new System.Collections.Generic.Dictionary<string, string>(StringComparer.Ordinal)
            {
                { "VFX_KW_CUSTOM_MAIN_UV_OFFSET", "_UseCustomMainUVOffset" },
                { "VFX_KW_LEGACY_COLOR_RAMP", "_UseLegacyColorRamp" },
                { "VFX_KW_FRESNEL", "_UseFresnel" },
                { "VFX_KW_EROSION_OFF", "_UseLegacyErosionBypass" }
            };

        internal static bool IsUberPropertyKeyword(string name) => UberKeywordProperties.ContainsKey(name);

        private static readonly Lazy<System.Collections.Generic.Dictionary<string, JToken>> NamingRules =
            new Lazy<System.Collections.Generic.Dictionary<string, JToken>>(() =>
                JObject.Parse(AssetDatabase.LoadAssetAtPath<TextAsset>(
                    AssetDatabase.GUIDToAssetPath("ac27d5df95f616d46bc2e75b665969bb")).text)["shaders"]
                    .ToDictionary(row => (string)row["name"], StringComparer.Ordinal));

        private static string ResolveName(JToken rules, string name) => (string)rules?[name] ?? name;

        // Read each resolved property so a detached copy of a Material Variant retains inherited values.
        public static Material CreateCompatibleCopy(Material source, Shader target)
        {
            var copy = new Material(target);
            bool converted = ConvertedShaders.TryGetValue(source.shader.name, out string expected) && target.name == expected;
            bool renameUber = converted && target.name == "Lordgame/VFX/Uber";
            JToken rules = null;
            if (converted && !renameUber) NamingRules.Value.TryGetValue(target.name, out rules);
            for (int i = 0; i < source.shader.GetPropertyCount(); i++)
            {
                int id = source.shader.GetPropertyNameId(i);
                string name = source.shader.GetPropertyName(i);
                string targetName = renameUber ? ResolveUberProperty(name) : ResolveName(rules?["properties"], name);
                int targetId = targetName == name ? id : Shader.PropertyToID(targetName);
                switch (source.shader.GetPropertyType(i))
                {
                    case ShaderPropertyType.Texture:
                        copy.SetTexture(targetId, source.GetTexture(id));
                        copy.SetTextureScale(targetId, source.GetTextureScale(id));
                        copy.SetTextureOffset(targetId, source.GetTextureOffset(id));
                        break;
                    case ShaderPropertyType.Color: copy.SetColor(targetId, source.GetColor(id)); break;
                    case ShaderPropertyType.Vector: copy.SetVector(targetId, source.GetVector(id)); break;
                    case ShaderPropertyType.Int: copy.SetInteger(targetId, source.GetInteger(id)); break;
                    default: copy.SetFloat(targetId, source.GetFloat(id)); break;
                }
            }
            CopyRenderState(source, copy, renameUber, rules?["keywords"]);
            return copy;
        }

        private static void CopyRenderState(Material source, Material destination, bool renameUber = false, JToken keywordRules = null)
        {
            var keywords = source.shaderKeywords;
            if (renameUber)
            {
                keywords = keywords.Select(ResolveUberKeyword).ToArray();
                foreach (var toggle in UberKeywordProperties)
                    destination.SetFloat(toggle.Value, keywords.Contains(toggle.Key) ? 1f : 0f);
                keywords = keywords.Where(name => !IsUberPropertyKeyword(name)).ToArray();
            }
            else if (keywordRules != null)
            {
                keywords = keywords.Select(name => ResolveName(keywordRules, name)).ToArray();
                switch (destination.shader.name)
                {
                    case "Lordgame/VFX/UberParallax":
                        keywords = keywords.Where(name => !IsUberPropertyKeyword(name)).ToArray();
                        break;
                    case "Lordgame/VFX/SurfaceOverlay":
                        keywords = CopyOverlayAxis(destination, keywords, "VFX_KW_UV_AXIS_", "_UVAxis");
                        keywords = CopyOverlayAxis(destination, keywords, "VFX_KW_GRADIENT_AXIS_", "_GradientAxis");
                        break;
                }
            }
            destination.shaderKeywords = keywords;
            destination.SetOverrideTag("RenderType", source.GetTag("RenderType", false));
            destination.doubleSidedGI = source.doubleSidedGI;
            destination.globalIlluminationFlags = source.globalIlluminationFlags;
            destination.enableInstancing = source.enableInstancing;
            // A material variant can inherit its effective queue from a parent.
            using var serialized = new SerializedObject(source);
            int queue = serialized.FindProperty("m_CustomRenderQueue").intValue;
            destination.renderQueue = queue < 0 && source.renderQueue == destination.shader.renderQueue ? -1 : source.renderQueue;
            for (int i = 0; i < source.passCount; i++)
            {
                string pass = source.GetPassName(i);
                destination.SetShaderPassEnabled(pass, source.GetShaderPassEnabled(pass));
            }
        }

        private static string[] CopyOverlayAxis(Material destination, string[] enabled, string prefix, string property)
        {
            var axes = new[] { prefix + "X", prefix + "Y", prefix + "Z" };
            int axis = Array.FindIndex(axes, name => enabled.Contains(name));
            if (axis >= 0) destination.SetFloat(property, axis);
            return enabled.Where(name => !axes.Contains(name)).ToArray();
        }
    }

    public sealed class VfxAxisDrawer : MaterialPropertyDrawer
    {
        private static readonly string[] Axes = { "X", "Y", "Z" };
        private readonly string prefix;

        public VfxAxisDrawer(string prefix) => this.prefix = prefix;

        public override void OnGUI(Rect position, MaterialProperty property, string label, MaterialEditor editor)
        {
            EditorGUI.showMixedValue = property.hasMixedValue;
            EditorGUI.BeginChangeCheck();
            int selection = EditorGUI.Popup(position, label, (int)property.floatValue, Axes);
            if (EditorGUI.EndChangeCheck())
            {
                editor.RegisterPropertyChangeUndo(label);
                property.floatValue = selection;
                Apply(property);
            }
            EditorGUI.showMixedValue = false;
        }

        public override void Apply(MaterialProperty property)
        {
            if (property.hasMixedValue) return;
            int selection = (int)property.floatValue;
            foreach (var material in property.targets.OfType<Material>())
                for (int index = 0; index < Axes.Length; index++)
                {
                    string keyword = prefix + "_" + Axes[index];
                    if (index == selection) material.EnableKeyword(keyword);
                    else material.DisableKeyword(keyword);
                }
        }
    }

    public sealed class VfxLitShaderGUI : VfxMaterialGUI { protected override string SurfaceType => "Lit"; }
    public sealed class VfxUnlitShaderGUI : VfxMaterialGUI { protected override string SurfaceType => "Unlit"; }
}
