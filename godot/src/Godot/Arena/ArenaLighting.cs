using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>PS2-era sun, sky fill, distance fog and restrained bloom.</summary>
public static class ArenaLighting
{
    public static void Apply(Node3D host)
    {
        var sun = host.GetNodeOrNull<DirectionalLight3D>("Sun");
        if (sun is null)
        {
            sun = new DirectionalLight3D { Name = "Sun" };
            host.AddChild(sun);
        }

        sun.LightColor = new Color(1f, 0.90f, 0.72f);
        sun.LightEnergy = 1.35f;
        sun.ShadowEnabled = true;
        sun.DirectionalShadowMode = DirectionalLight3D.ShadowMode.Parallel4Splits;
        sun.ShadowBlur = 1.4f;
        sun.RotationDegrees = new Vector3(-48f, 38f, 0f);

        var fill = host.GetNodeOrNull<DirectionalLight3D>("SkyFill");
        if (fill is null)
        {
            fill = new DirectionalLight3D { Name = "SkyFill" };
            host.AddChild(fill);
        }

        fill.LightColor = new Color(0.55f, 0.68f, 0.82f);
        fill.LightEnergy = 0.28f;
        fill.ShadowEnabled = false;
        fill.RotationDegrees = new Vector3(-20f, -140f, 0f);

        var skyMat = new ProceduralSkyMaterial
        {
            SkyTopColor = new Color(0.42f, 0.62f, 0.82f),
            SkyHorizonColor = new Color(0.86f, 0.74f, 0.52f),
            GroundBottomColor = new Color(0.28f, 0.24f, 0.18f),
            GroundHorizonColor = new Color(0.72f, 0.60f, 0.42f),
            SunAngleMax = 28f,
        };
        var sky = new Sky { SkyMaterial = skyMat };

        var env = new global::Godot.Environment
        {
            BackgroundMode = global::Godot.Environment.BGMode.Sky,
            Sky = sky,
            AmbientLightSource = global::Godot.Environment.AmbientSource.Sky,
            AmbientLightEnergy = 0.42f,
            TonemapMode = global::Godot.Environment.ToneMapper.Filmic,
            GlowEnabled = true,
            GlowIntensity = 0.38f,
            GlowStrength = 0.85f,
            GlowBloom = 0.03f,
            GlowHdrThreshold = 1.1f,
            FogEnabled = true,
            FogLightColor = new Color(0.78f, 0.70f, 0.55f),
            FogDensity = 0.006f,
            FogAerialPerspective = 0.2f,
            FogSkyAffect = 0.4f,
            AdjustmentEnabled = true,
            AdjustmentContrast = 1.12f,
            AdjustmentSaturation = 1.12f,
            SsaoEnabled = false,
            SsilEnabled = false,
            SsrEnabled = false,
        };

        var world = host.GetNodeOrNull<WorldEnvironment>("WorldEnvironment")
            ?? host.GetNodeOrNull<WorldEnvironment>("ArenaEnvironment");
        if (world is null)
        {
            world = new WorldEnvironment { Name = "ArenaEnvironment" };
            host.AddChild(world);
        }

        world.Environment = env;
    }
}
