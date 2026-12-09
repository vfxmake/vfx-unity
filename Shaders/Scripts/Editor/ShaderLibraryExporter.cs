using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;
using PackageInfo = UnityEditor.PackageManager.PackageInfo;

namespace LordGame.Vfx.Shaders.Editor
{
    public static class ShaderLibraryExporter
    {
        public const string ShaderRoot = "Assets/Res/VFX/RefsShaders";
        const string ToolsRoot = ShaderRoot + "/Scripts/Editor/";
        const string RulesPath = ToolsRoot + "ShaderExportRules.json";

        static readonly HashSet<string> ToolPaths = new HashSet<string>(StringComparer.Ordinal)
        {
            ToolsRoot + "ShaderLibraryExporter.cs", ToolsRoot + "RuntimeShaderVariantStripper.cs", RulesPath
        };

        static readonly Regex Pragmas = new Regex(
            @"/\*[\s\S]*?\*/|(?m)^[ \t]*#[ \t]*pragma[ \t]+(?<directive>(?:multi_compile|shader_feature)(?:_local)?(?:_(?:vertex|fragment|hull|domain|geometry|raytracing))?)[ \t]+(?<keywords>[^/\r\n]+)");

        [Serializable]
        sealed class RuleFile
        {
            public int version;
            public Rule[] rules;
        }

        [Serializable]
        sealed class Rule
        {
            public string shader;
            public string directive;
            public string keywords;
        }

        [Serializable]
        sealed class RuleResult
        {
            public string shader;
            public string directive;
            public string keywords;
            public int converted;
            public int alreadyShaderFeature;
        }

        [Serializable]
        public sealed class ExportReport
        {
            public string unityVersion;
            public int shaderCount;
            public int assetCount;
            public int selectedMaterials;
            public int convertedDeclarations;
            public string[] packageDependencies;
        }

        [Serializable]
        sealed class ExportReceipt
        {
            public ExportReport summary;
            public RuleResult[] rules;
        }

        const string ExportMenu = "Tools/VFX/Shader Library/Export Target Shader Library";

        [MenuItem(ExportMenu, true)]
        static bool HasSourceLibrary() => File.Exists(RulesPath);

        [MenuItem(ExportMenu)]
        static void ExportFromMenu()
        {
            var parent = EditorUtility.OpenFolderPanel("Choose an export parent outside this Unity project", "", "");
            if (string.IsNullOrEmpty(parent)) return;
            var output = Path.Combine(parent, "RefsShaderLibrary-" + DateTime.Now.ToString("yyyyMMdd-HHmmss"));
            var materials = Selection.objects.OfType<Material>().Select(AssetDatabase.GetAssetPath).Distinct().ToArray();
            var report = Export(output, materials);
            Debug.Log($"Exported {report.shaderCount} shaders, {report.selectedMaterials} selected materials and " +
                      $"{report.convertedDeclarations} converted declarations to {output}.");
        }

        // Output mirrors Assets paths and excludes this project's build tools.
        // Import the emitted Assets tree into the target project to preserve GUID references.
        public static ExportReport Export(string destination, params string[] materialPaths)
        {
            var project = Directory.GetParent(Application.dataPath).FullName;
            destination = Path.GetFullPath(destination);
            if (string.Equals(destination, project, StringComparison.OrdinalIgnoreCase) ||
                destination.StartsWith(project + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
                throw new ArgumentException("Export to a new folder outside the source Unity project.", nameof(destination));
            if (Directory.Exists(destination) || File.Exists(destination))
                throw new IOException("Export destination already exists: " + destination);

            var root = Path.Combine(project, ShaderRoot);
            var rules = JsonUtility.FromJson<RuleFile>(File.ReadAllText(Path.Combine(project, RulesPath)));
            if (rules == null || rules.version != 1 || rules.rules == null)
                throw new InvalidDataException("Unsupported ShaderExportRules.json format.");

            var assets = Directory.EnumerateFiles(root, "*", SearchOption.AllDirectories)
                .Select(path => Path.GetRelativePath(project, path).Replace('\\', '/'))
                .Where(path => !path.EndsWith(".meta", StringComparison.OrdinalIgnoreCase) && !ToolPaths.Contains(path))
                .ToHashSet(StringComparer.Ordinal);
            if (assets.Contains(ShaderRoot + "/VFX/MeshDecal.shader"))
            {
                // MeshDecal's material inspector synchronizes its grouped local keywords.
                assets.Add("Assets/Editor/SpellsPack2DecalFXPatterns.cs");
                assets.Add("Assets/Editor/SpellsPack2DecalFXPatterns.json");
            }
            var selected = (materialPaths ?? Array.Empty<string>()).Distinct(StringComparer.Ordinal).ToArray();
            foreach (var path in selected)
            {
                var material = AssetDatabase.LoadAssetAtPath<Material>(path);
                if (!material || !AssetDatabase.IsMainAsset(material) ||
                    !AssetDatabase.GetAssetPath(material.shader).StartsWith(ShaderRoot + "/", StringComparison.Ordinal))
                    throw new ArgumentException("Expected a standalone material using a RefsShaders shader: " + path);
                assets.Add(path);
            }

            var dependencies = selected.Length == 0 ? Array.Empty<string>() : AssetDatabase.GetDependencies(selected, true);
            foreach (var path in dependencies)
                if (path.StartsWith("Assets/", StringComparison.Ordinal) && !ToolPaths.Contains(path) &&
                    File.Exists(Path.Combine(project, path)))
                    assets.Add(path);

            var results = new List<RuleResult>();
            var transformed = new Dictionary<string, string>(StringComparer.Ordinal);
            foreach (var group in rules.rules.GroupBy(rule => rule.shader, StringComparer.Ordinal))
            {
                if (string.IsNullOrEmpty(group.Key) || !group.Key.StartsWith(ShaderRoot + "/", StringComparison.Ordinal) ||
                    !group.Key.EndsWith(".shader", StringComparison.OrdinalIgnoreCase) || !assets.Contains(group.Key))
                    throw new InvalidDataException("Export rule points to an unknown Shader: " + group.Key);

                var source = File.ReadAllText(Path.Combine(project, group.Key));
                var perShader = group.Select(rule => new RuleResult
                {
                    shader = rule.shader,
                    directive = rule.directive,
                    keywords = NormalizeKeywords(rule.keywords ?? "")
                }).ToDictionary(rule => rule.directive + " " + rule.keywords, StringComparer.Ordinal);
                foreach (var rule in perShader.Values)
                    if (!Regex.IsMatch(rule.directive ?? "", @"^multi_compile(?:_local)?(?:_(?:vertex|fragment|hull|domain|geometry|raytracing))?$") ||
                        !Regex.IsMatch(rule.keywords, @"^[A-Za-z_]\w*(?: [A-Za-z_]\w*)+$"))
                        throw new InvalidDataException("Expected an explicit multi_compile directive and its full keyword group: " + rule.shader);

                transformed.Add(group.Key, RewritePragmas(source, perShader));
                foreach (var rule in perShader.Values)
                    if (rule.converted + rule.alreadyShaderFeature == 0)
                        throw new InvalidDataException($"Export rule did not match {rule.shader}: {rule.directive} {rule.keywords}");
                results.AddRange(perShader.Values);
            }

            // These packages supply the existing pipeline includes and material Inspector.
            var packages = new HashSet<string>(StringComparer.Ordinal)
            {
                "com.unity.render-pipelines.core", "com.unity.render-pipelines.universal",
                "com.unity.shadergraph", "com.unity.nuget.newtonsoft-json"
            };
            foreach (var path in dependencies)
                if (path.StartsWith("Packages/", StringComparison.Ordinal))
                    packages.Add(path.Split('/')[1]);
            var report = new ExportReport
            {
                unityVersion = Application.unityVersion,
                shaderCount = assets.Count(path => path.EndsWith(".shader", StringComparison.OrdinalIgnoreCase) ||
                                                    path.EndsWith(".shadergraph", StringComparison.OrdinalIgnoreCase)),
                assetCount = assets.Count,
                selectedMaterials = selected.Length,
                convertedDeclarations = results.Sum(rule => rule.converted),
                packageDependencies = PackageInfo.GetAllRegisteredPackages().Where(p => packages.Contains(p.name))
                    .OrderBy(p => p.name, StringComparer.Ordinal).Select(p => p.name + "@" + p.version).ToArray()
            };

            // Publish the output folder after all assets and the receipt have been written.
            var staging = destination + ".partial-" + Guid.NewGuid().ToString("N");
            Directory.CreateDirectory(staging);
            foreach (var path in assets.OrderBy(path => path, StringComparer.Ordinal))
            {
                var source = Path.Combine(project, path);
                var output = Path.Combine(staging, path);
                Directory.CreateDirectory(Path.GetDirectoryName(output));
                if (transformed.TryGetValue(path, out var content)) File.WriteAllText(output, content);
                else File.Copy(source, output);
                if (File.Exists(source + ".meta")) File.Copy(source + ".meta", output + ".meta");
            }
            File.WriteAllText(Path.Combine(staging, "ShaderLibraryExport.json"),
                JsonUtility.ToJson(new ExportReceipt { summary = report, rules = results.ToArray() }, true));
            Directory.Move(staging, destination);
            return report;
        }

        static string RewritePragmas(string source, Dictionary<string, RuleResult> rules) => Pragmas.Replace(source, match =>
        {
            var directive = match.Groups["directive"];
            if (!directive.Success) return match.Value;
            bool alreadyFeature = directive.Value.StartsWith("shader_feature", StringComparison.Ordinal);
            string multi = alreadyFeature ? "multi_compile" + directive.Value.Substring("shader_feature".Length) : directive.Value;
            var key = multi + " " + NormalizeKeywords(match.Groups["keywords"].Value);
            if (!rules.TryGetValue(key, out var rule)) return match.Value;
            if (alreadyFeature)
            {
                rule.alreadyShaderFeature++;
                return match.Value;
            }
            rule.converted++;
            int offset = directive.Index - match.Index;
            return match.Value.Substring(0, offset) + "shader_feature" +
                   match.Value.Substring(offset + "multi_compile".Length);
        });

        static string NormalizeKeywords(string text) => Regex.Replace(text.Trim(), @"\s+", " ");
    }
}
