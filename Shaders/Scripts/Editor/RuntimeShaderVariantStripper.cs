using System;
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Rendering;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace LordGame.Vfx.Shaders.Editor
{
    public sealed class RuntimeShaderVariantStripper : IPreprocessShaders
    {
        static readonly ShaderTagId RenderPipeline = new ShaderTagId("RenderPipeline");
        static readonly ShaderTagId BuiltInMaterialType = new ShaderTagId("BuiltInMaterialType");

        public int callbackOrder => -100;

        public void OnProcessShader(Shader shader, ShaderSnippetData snippet, IList<ShaderCompilerData> data)
        {
            if (data.Count == 0 || !IsUrpOnlyProject() || !ShouldStrip(shader, snippet.pass.SubshaderIndex)) return;
            Debug.Log($"[RefsShaders] Stripped {data.Count} Built-in variants from {shader.name}/{snippet.passName} ({snippet.shaderType}).");
            data.Clear();
        }

        static bool IsUrpOnlyProject()
        {
            if (!(GraphicsSettings.defaultRenderPipeline is UniversalRenderPipelineAsset)) return false;
            for (int index = 0; index < QualitySettings.names.Length; index++)
            {
                var asset = QualitySettings.GetRenderPipelineAssetAt(index);
                if (asset != null && !(asset is UniversalRenderPipelineAsset)) return false;
            }
            return true;
        }

        // Match the actual SubShader, even when passes in both pipelines share a name.
        internal static bool ShouldStrip(Shader shader, uint subshaderIndex)
        {
            if (!AssetDatabase.GetAssetPath(shader).StartsWith(ShaderLibraryExporter.ShaderRoot + "/", StringComparison.Ordinal))
                return false;

            var data = ShaderUtil.GetShaderData(shader);
            if (subshaderIndex >= data.SerializedSubshaderCount) return false;
            var subshader = data.GetSubshader((int)subshaderIndex);
            if (!string.IsNullOrEmpty(subshader.FindTagValue(RenderPipeline).name) ||
                string.IsNullOrEmpty(subshader.FindTagValue(BuiltInMaterialType).name))
                return false;

            for (int index = 0; index < data.SerializedSubshaderCount; index++)
                if (data.GetSubshader(index).FindTagValue(RenderPipeline).name == "UniversalPipeline")
                    return true;
            return false;
        }
    }
}
