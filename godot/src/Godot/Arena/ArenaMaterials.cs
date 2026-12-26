using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>Shared stylized materials. Instances reuse these so the 16×11 grid stays cheap.</summary>
public sealed class ArenaMaterials
{
    public ShaderMaterial Grass { get; }
    public ShaderMaterial Path { get; }
    public ShaderMaterial Bed { get; }
    public ShaderMaterial Tall { get; }
    public ShaderMaterial Ash { get; }
    public ShaderMaterial Water { get; }
    public ShaderMaterial TreeBark { get; }
    public ShaderMaterial TreeLeaf { get; }
    public ShaderMaterial Ruin { get; }
    public ShaderMaterial Scrap { get; }
    public ShaderMaterial Fire { get; }
    public ShaderMaterial Steam { get; }

    /// <summary>Glowing ground under a burning tile.</summary>
    public StandardMaterial3D Scorch { get; } = new()
    {
        AlbedoColor = new Color(0.35f, 0.09f, 0.03f),
        EmissionEnabled = true,
        Emission = new Color(0.9f, 0.25f, 0.05f),
        EmissionEnergyMultiplier = 0.5f,
    };

    public Shader TerrainShader { get; }
    public Shader UnitShader { get; }
    public Shader HighlightShader { get; }

    public ArenaMaterials()
    {
        TerrainShader = ArenaShaders.Terrain;
        UnitShader = ArenaShaders.Unit;
        HighlightShader = ArenaShaders.Highlight;

        Grass = TerrainMat(new Color(0.92f, 0.80f, 0.62f), 0.9f, 0f, "ground_grass");
        Path = TerrainMat(new Color(0.86f, 0.80f, 0.74f), 0.82f, 0f, "ground_path");
        Bed = TerrainMat(new Color(0.10f, 0.20f, 0.24f), 0.9f);
        Tall = TerrainMat(new Color(0.95f, 0.90f, 0.60f), 0.92f, 0f, "foliage");
        Ash = TerrainMat(new Color(0.22f, 0.20f, 0.18f), 0.95f);
        TreeBark = TerrainMat(new Color(0.32f, 0.22f, 0.14f), 0.86f);
        TreeLeaf = TerrainMat(new Color(0.24f, 0.40f, 0.18f), 0.8f);
        Ruin = TerrainMat(new Color(0.78f, 0.76f, 0.68f), 0.85f, 0f, "ruin_stone");
        Scrap = TerrainMat(new Color(0.9f, 0.85f, 0.8f), 0.6f, 0.3f, "scrap_metal");

        Water = new ShaderMaterial { Shader = ArenaShaders.Water };
        Fire = new ShaderMaterial { Shader = ArenaShaders.Fire };
        Steam = new ShaderMaterial { Shader = ArenaShaders.Steam };
    }

    ShaderMaterial TerrainMat(Color albedo, float roughness, float metallic = 0f, string? texture = null)
    {
        var mat = new ShaderMaterial { Shader = TerrainShader };
        mat.SetShaderParameter("albedo", albedo);
        mat.SetShaderParameter("roughness", roughness);
        mat.SetShaderParameter("metallic", metallic);
        if (texture is not null && ResourceLoader.Load<Texture2D>($"res://assets/textures/arenas/{texture}_albedo.png") is { } albedoMap)
            mat.SetShaderParameter("detail", albedoMap);
        return mat;
    }

    public ShaderMaterial Highlight(Color tint)
    {
        var mat = new ShaderMaterial { Shader = HighlightShader };
        mat.SetShaderParameter("tint", tint);
        return mat;
    }

    public ShaderMaterial HpBar(Falloutmon.Core.Side side)
    {
        var mat = new ShaderMaterial { Shader = ArenaShaders.HpBar, RenderPriority = 10 };
        mat.SetShaderParameter("fill_color", side == Falloutmon.Core.Side.Player ? new Color(0.42f, 0.88f, 0.36f) : new Color(0.96f, 0.32f, 0.24f));
        return mat;
    }

    public ShaderMaterial Unit(Color albedo, Color teamRim, Color emission, float emissionEnergy, float metallic = 0.05f)
    {
        var mat = new ShaderMaterial { Shader = UnitShader };
        mat.SetShaderParameter("albedo", albedo);
        mat.SetShaderParameter("team_rim", teamRim);
        mat.SetShaderParameter("emission_color", emission);
        mat.SetShaderParameter("emission_energy", emissionEnergy);
        mat.SetShaderParameter("metallic", metallic);
        mat.SetShaderParameter("hit_flash", 0f);
        return mat;
    }

    public static Color TeamRim(Falloutmon.Core.Side side) =>
        side == Falloutmon.Core.Side.Player ? new Color(0.35f, 0.78f, 1f) : new Color(1f, 0.42f, 0.22f);

    public static Color ElementTint(ElementType? type) => type switch
    {
        ElementType.Ember => new Color(1f, 0.45f, 0.12f),
        ElementType.Tide => new Color(0.25f, 0.62f, 0.95f),
        ElementType.Bloom => new Color(0.40f, 0.78f, 0.28f),
        ElementType.Volt => new Color(1f, 0.86f, 0.28f),
        ElementType.Stone => new Color(0.66f, 0.64f, 0.60f),
        ElementType.Scrap => new Color(0.62f, 0.68f, 0.74f),
        _ => new Color(0.85f, 0.80f, 0.70f),
    };
}
