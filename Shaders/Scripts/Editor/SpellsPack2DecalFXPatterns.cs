using System;
using System.Linq;
using Newtonsoft.Json.Linq;
using UnityEditor;
using UnityEngine;

// Reviewed property contract for the additional eight surface compositions.
public static class SpellsPack2DecalFXPatterns
{
    static JArray recipes;
    public static JArray Recipes => recipes ?? (recipes = JArray.Parse(AssetDatabase.LoadAssetAtPath<TextAsset>(
        AssetDatabase.GUIDToAssetPath("2f78bd557b5e48349b20150c03e415fd")).text));
    public static Material Map(Material source)
    {
        var recipe = Recipes.SingleOrDefault(r => (string)r["shader"] == source.shader.name);
        if (recipe == null) throw new InvalidOperationException("Unsupported DecalFX source: " + source.shader.name);
        var material = new Material(Shader.Find("Lordgame/VFX/MeshDecal")) { name = source.name + "_DecalFX" };
        material.SetFloat("_DecalPattern", (int)recipe["index"]);
        foreach (var p in recipe["properties"])
        {
            string from = (string)p["source"], to = (string)p["target"];
            if (!source.HasProperty(from) || !material.HasProperty(to)) throw new InvalidOperationException("Missing DecalFX mapping: " + from + " -> " + to);
            switch ((string)p["type"])
            {
                case "Texture": material.SetTexture(to, source.GetTexture(from)); break; // Source NoScale sampling.
                case "Color":
                    var color = source.GetColor(from);
                    material.SetColor(to, (bool)p["linearize"] && QualitySettings.activeColorSpace == ColorSpace.Linear ? color.linear : color);
                    break;
                case "Vector": material.SetVector(to, source.GetVector(from)); break;
                default: material.SetFloat(to, source.GetFloat(from)); break;
            }
        }
        foreach (var flag in recipe["flags"]) material.SetFloat((string)flag["target"], source.IsKeywordEnabled((string)flag["source"]) ? 1 : 0);
        SyncKeywords(material);
        return material;
    }
    public static void SyncKeywords(Material material)
    {
        int index = Mathf.RoundToInt(material.GetFloat("_DecalPattern"));
        foreach (var recipe in Recipes)
        {
            string keyword = (string)recipe["keyword"];
            if (index == (int)recipe["index"]) material.EnableKeyword(keyword); else material.DisableKeyword(keyword);
        }

        var keywords = material.shader.keywordSpace;
        var revealOnly = keywords.FindKeyword("VFX_KW_DECAL_BASE_REVEAL");
        if (!revealOnly.isValid) return;

        bool reveal = index == 0 && material.GetFloat("_UseReveal") > 0.5f;
        bool normal = index == 0 && material.GetFloat("_UseNormal") > 0.5f;
        material.SetKeyword(revealOnly, reveal && !normal);
        material.SetKeyword(keywords.FindKeyword("VFX_KW_DECAL_BASE_NORMAL"), normal && !reveal);
        material.SetKeyword(keywords.FindKeyword("VFX_KW_DECAL_BASE_REVEAL_NORMAL"), reveal && normal);
    }
}

// Show only the selected composition's actual controls, instead of a 10-type union.
namespace LordGame.Vfx.Shaders.Editor
{
    public sealed class MeshDecalShaderGUI : ShaderGUI
    {
        public override void ValidateMaterial(Material material) { SpellsPack2DecalFXPatterns.SyncKeywords(material); }
        public override void OnGUI(MaterialEditor editor, MaterialProperty[] properties)
        {
            var recipes = SpellsPack2DecalFXPatterns.Recipes;
            var mode = FindProperty("_DecalPattern", properties);
            var names = new[] { "Aura / Mask Conjuration" }.Concat(recipes.Select(r => (string)r["kind"])).ToArray();
            EditorGUI.BeginChangeCheck();
            int selected = EditorGUILayout.Popup("Surface composition", Mathf.RoundToInt(mode.floatValue), names);
            if (EditorGUI.EndChangeCheck())
            {
                editor.RegisterPropertyChangeUndo("DecalFX composition"); mode.floatValue = selected;
                foreach (Material material in editor.targets) SpellsPack2DecalFXPatterns.SyncKeywords(material);
            }
            if (selected == 0)
            {
                EditorGUI.BeginChangeCheck();
                foreach (var property in properties.TakeWhile(p => p.name != "_DecalPattern"))
                    if ((property.flags & MaterialProperty.PropFlags.HideInInspector) == 0) editor.ShaderProperty(property, property.displayName);
                if (EditorGUI.EndChangeCheck())
                    foreach (Material material in editor.targets) SpellsPack2DecalFXPatterns.SyncKeywords(material);
            }
            else
            {
                var recipe = recipes.Single(r => (int)r["index"] == selected);
                var used = recipe["properties"].Select(p => (string)p["target"]).Concat(recipe["flags"].Select(p => (string)p["target"])).Concat(new[] { "_DecalUV" }).Distinct();
                foreach (string name in used) { var p = FindProperty(name, properties); editor.ShaderProperty(p, p.displayName); }
            }
            EditorGUILayout.Space(); EditorGUILayout.LabelField("Particle / Render Controls", EditorStyles.boldLabel);
            foreach (string name in new[] { "_PolarCustomSpeed", "_PolarAlphaEdge", "_UseAlphaClip", "_Cutoff", "_SrcBlend", "_DstBlend", "_SrcBlendAlpha", "_DstBlendAlpha", "_Cull", "_ZWrite", "_ZTest", "_AlphaToMask" })
            { var p = FindProperty(name, properties); editor.ShaderProperty(p, p.displayName); }
            editor.RenderQueueField(); editor.EnableInstancingField();
        }
    }
}
