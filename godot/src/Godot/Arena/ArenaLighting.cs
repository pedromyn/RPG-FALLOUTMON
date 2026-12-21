using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>PS2-era sun, sky fill, distance fog and restrained bloom.</summary>
public static class ArenaLighting
{
    public static void Apply(Node3D host)
    {
        var sun = new DirectionalLight3D
        {
            Name = "Sun",
            LightColor = new Color(1f, 0.90f, 0.72f),
            LightEnergy = 1.35f,
            ShadowEnabled = true,
            DirectionalShadowMode = DirectionalLight3D.ShadowMode.Parallel4Splits,
            ShadowBlur = 1.4f,
        };
        host.AddChild(sun);
        sun.RotationDegrees = new Vector3(-48f, 38f, 0f);

        var fill = new DirectionalLight3D
        {
            Name = "SkyFill",
            LightColor = new Color(0.55f, 0.68f, 0.82f),
            LightEnergy = 0.28f,
            ShadowEnabled = false,
        };
        host.AddChild(fill);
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
            GlowBloom = 0.12f,
            GlowHdrThreshold = 0.85f,
            FogEnabled = true,
            FogLightColor = new Color(0.78f, 0.70f, 0.55f),
            FogDensity = 0.016f,
            FogAerialPerspective = 0.35f,
            FogSkyAffect = 0.4f,
            SsaoEnabled = false,
            SsilEnabled = false,
            SsrEnabled = false,
        };

        var world = new WorldEnvironment { Name = "ArenaEnvironment", Environment = env };
        host.AddChild(world);
    }
}
