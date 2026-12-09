using UnityEditor;
using UnityEditor.Rendering;
using UnityEngine;
using UnityEngine.Rendering;

// Keeps the original URP material-state contract without depending on Shader Graph.
public sealed class HSUrpShaderGUI : BaseShaderGUI
{
    MaterialProperty[] inputs;

    public override void FindProperties(MaterialProperty[] properties)
    {
        inputs = properties;
        base.FindProperties(properties);
    }

    public override void DrawSurfaceInputs(Material material)
    {
        foreach (var property in inputs)
            if ((property.flags & MaterialProperty.PropFlags.HideInInspector) == 0)
                materialEditor.ShaderProperty(property, property.displayName);
    }

    public override void DrawSurfaceOptions(Material material)
    {
        var workflow = FindProperty("_WorkflowMode", inputs, false);
        if (workflow != null)
            materialEditor.IntPopupShaderProperty(workflow, "Workflow", new[] { "Specular", "Metallic" }, new[] { 0, 1 });
        base.DrawSurfaceOptions(material);
    }

    public override void DrawAdvancedOptions(Material material)
    {
        materialEditor.IntPopupShaderProperty(queueControlProp, "Render Queue", new[] { "Auto", "User Override" }, new[] { 0, 1 });
        if (queueControlProp.floatValue == 1)
            materialEditor.RenderQueueField();
        else
            DrawQueueOffsetField();
        materialEditor.EnableInstancingField();
    }

    public override void ValidateMaterial(Material material)
    {
        if (material.HasProperty("_Surface"))
        {
            int queue = material.renderQueue;
            bool userQueue = material.GetFloat("_QueueControl") == 1;
            BaseShaderGUI.SetMaterialKeywords(material);
            if (userQueue)
                material.renderQueue = queue;
            if (material.HasProperty("_WorkflowMode"))
                CoreUtils.SetKeyword(material, "_SPECULAR_SETUP", material.GetFloat("_WorkflowMode") == 0);
        }
        else if (material.GetFloat("_QueueControl") != 1)
        {
            // Fixed-surface graphs still expose sorting priority.
            material.renderQueue = material.shader.renderQueue + (int)material.GetFloat("_QueueOffset");
        }
    }

    public override void AssignNewShaderToMaterial(Material material, Shader oldShader, Shader newShader)
    {
        base.AssignNewShaderToMaterial(material, oldShader, newShader);
        ValidateMaterial(material);
    }
}
