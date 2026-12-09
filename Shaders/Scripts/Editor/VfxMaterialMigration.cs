using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;

namespace LordGame.Vfx.Shaders.Editor
{
    public static class VfxMaterialMigration
    {
        private const string Root = "Assets/Res/VFX/RefsShaders/LordgameVFX/";
        private const string LegacyShaders = "Assets/Res/VFX/RefsShaders/PilotoStudio/Shaders/";
        private const string Graphs = Root + "Shaders_Reforged/";
        private const string Menu = "Tools/LordGame/VFX Materials/";
        private static readonly Dictionary<string, string> RenamedShaderFiles =
            new Dictionary<string, string>(StringComparer.Ordinal)
            {
                { "UberFXSG.shader", "Uber.shader" },
                { "UberFXSG_Parallax.shader", "UberParallax.shader" },
                { "Uber Matcap.shader", "UberMatcap.shader" },
                { "Uber Cubemap.shader", "UberCubemap.shader" },
                { "StatusFX/Uber Overlay FX.shader", "Surface/SurfaceOverlay.shader" },
                { "Piloto Warp.shader", "ScreenDistortion.shader" },
                { "Piloto DecalFX.shader", "MeshDecal.shader" },
                { "Piloto PBR Simple.shader", "PBR.shader" },
                { "PBR FX.shader", "PBRAnimated.shader" },
                { "Piloto PBR Gemstones.shader", "PBRGemstone.shader" },
                { "PilotoToon.shader", "Toon.shader" },
                { "PilotoToon Mobile.shader", "ToonSimple.shader" },
                { "PilotoToon Fish.shader", "ToonWiggle.shader" },
            };
        private static readonly Regex ShaderReference = new Regex(
            @"(?m)^  m_Shader:[ \t]*\{fileID:[ \t]*(?<id>-?\d+),[ \t]*guid:[ \t]*(?<guid>[a-f0-9]{32})(?=,)");
        private static readonly Encoding Utf8 = new UTF8Encoding(false, true);

        private sealed class Pair
        {
            public string Name, GraphId, ShaderId, ShaderGuid;
            public int Pending, Converted;
        }

        [MenuItem(Menu + "Preview Batch Conversion", true)]
        [MenuItem(Menu + "Convert Materials to Shaders", true)]
        private static bool HasSourceGraphs() => Directory.Exists(Graphs);

        [MenuItem(Menu + "Preview Batch Conversion")]
        public static void Preview() => Run(false);

        [MenuItem(Menu + "Convert Materials to Shaders")]
        public static void ConvertMaterials() => Run(true);

        public static string ResolveRecordedShaderPath(string path)
        {
            if (path != null && path.StartsWith(LegacyShaders, StringComparison.Ordinal) &&
                RenamedShaderFiles.TryGetValue(path.Substring(LegacyShaders.Length), out var renamed))
                return Root + "Shaders/" + renamed;
            return path;
        }

        private static Dictionary<string, Pair> LoadPairs()
        {
            var pairs = new Dictionary<string, Pair>();
            foreach (var file in Directory.GetFiles(Graphs, "*.shadergraph", SearchOption.AllDirectories))
            {
                string path = file.Replace('\\', '/');
                string relative = path.Substring(Graphs.Length);
                string previousFile = Path.ChangeExtension(relative, ".shader");
                string target = Root + "Shaders/" +
                    (RenamedShaderFiles.TryGetValue(previousFile, out var renamed) ? renamed : previousFile);
                var graph = AssetDatabase.LoadAssetAtPath<Shader>(path);
                var shader = AssetDatabase.LoadAssetAtPath<Shader>(target);
                if (!graph || !shader ||
                    !AssetDatabase.TryGetGUIDAndLocalFileIdentifier(graph, out string graphGuid, out long graphId) ||
                    !AssetDatabase.TryGetGUIDAndLocalFileIdentifier(shader, out string shaderGuid, out long shaderId))
                    throw new InvalidDataException($"Missing shader pair: {path} → {target}");
                var pair = new Pair { Name = relative, GraphId = graphId.ToString(), ShaderId = shaderId.ToString(), ShaderGuid = shaderGuid };
                pairs.Add(graphGuid, pair);
                pairs.Add(shaderGuid, pair);
            }
            if (pairs.Count == 0) throw new InvalidDataException("No Shader Graph source pairs found in " + Graphs);
            return pairs;
        }

        private static void Run(bool apply)
        {
            var pairs = LoadPairs();
            var pending = new List<string>();
            foreach (var file in Directory.EnumerateFiles("Assets", "*.mat", SearchOption.AllDirectories))
            {
                string path = file.Replace('\\', '/');
                string content = File.ReadAllText(path);
                foreach (Match match in ShaderReference.Matches(content))
                {
                    string guid = match.Groups["guid"].Value;
                    if (!pairs.TryGetValue(guid, out var pair)) continue;
                    string id = match.Groups["id"].Value;
                    if (guid == pair.ShaderGuid && id == pair.ShaderId) pair.Converted++;
                    if (guid == pair.ShaderGuid || id != pair.GraphId) continue;
                    pair.Pending++;
                    pending.Add(path);
                    break;
                }
            }
            var rows = pairs.Values.Distinct().OrderBy(p => p.Name).ToArray();
            Debug.Log($"Lordgame VFX 材质：待转换 {pending.Count}，已转换 {rows.Sum(p => p.Converted)}\n" +
                string.Join("\n", rows.Select(p => $"{p.Name}  待转换 {p.Pending}，已转换 {p.Converted}")));
            if (!apply || pending.Count == 0) return;

            var changed = new List<string>();
            AssetDatabase.StartAssetEditing();
            try
            {
                foreach (string path in pending)
                {
                    // Flush pending Inspector edits on this asset before reading its serialized reference.
                    AssetDatabase.SaveAssetIfDirty(AssetDatabase.GUIDFromAssetPath(path));
                    if (ReplaceReference(path, pairs)) changed.Add(path);
                }
            }
            finally
            {
                try
                {
                    foreach (string path in changed) AssetDatabase.ImportAsset(path);
                }
                finally
                {
                    AssetDatabase.StopAssetEditing();
                    Debug.Log($"Lordgame VFX 本次已转换 {changed.Count} 份材质。");
                }
            }
        }

        private static bool ReplaceReference(string path, Dictionary<string, Pair> pairs)
        {
            // Decoding bytes directly retains a leading BOM and the original line endings.
            byte[] original = File.ReadAllBytes(path);
            string content = Utf8.GetString(original);
            string updated = ShaderReference.Replace(content, match =>
            {
                string guid = match.Groups["guid"].Value;
                if (!pairs.TryGetValue(guid, out var pair) || guid == pair.ShaderGuid || match.Groups["id"].Value != pair.GraphId)
                    return match.Value;
                return match.Value.Replace(pair.GraphId, pair.ShaderId).Replace(guid, pair.ShaderGuid);
            });
            if (updated == content) return false;

            // Unity ignores files ending in '~'. Replace atomically on the material's volume.
            string temporary = path + "." + Guid.NewGuid().ToString("N") + "~";
            try
            {
                File.WriteAllBytes(temporary, Utf8.GetBytes(updated));
                if (!File.ReadAllBytes(path).SequenceEqual(original))
                    throw new IOException("Material changed during conversion: " + path);
                File.Replace(temporary, path, null);
            }
            finally
            {
                if (File.Exists(temporary)) File.Delete(temporary);
            }
            return true;
        }
    }
}
