using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>
/// High-contrast fallback silhouettes when a .glb is missing. Origin at the feet,
/// distinct per species, original forms inspired by the design roster.
/// </summary>
public static class ProceduralCreatures
{
    public static Node3D Build(string key, Falloutmon.Core.Side side, ArenaMaterials mats)
    {
        var root = new Node3D { Name = $"Fallback_{key}" };
        var rim = ArenaMaterials.TeamRim(side);
        switch (key)
        {
            case "you":
                BuildPerson(root, mats, rim, new Color(0.72f, 0.58f, 0.40f), new Color(0.28f, 0.42f, 0.38f), true);
                break;
            case "poacher":
                BuildPerson(root, mats, rim, new Color(0.55f, 0.38f, 0.28f), new Color(0.32f, 0.22f, 0.18f), false);
                AddMesh(root, new CylinderMesh { TopRadius = 0.03f, BottomRadius = 0.03f, Height = 0.7f },
                    mats.Unit(new Color(0.25f, 0.25f, 0.28f), rim, Colors.Black, 0f, 0.6f),
                    new Vector3(0.22f, 0.55f, 0.05f), new Vector3(0f, 0f, 70f));
                break;
            case "kilnip":
                BuildKilnip(root, mats, rim);
                break;
            case "filamoth":
                BuildFilamoth(root, mats, rim);
                break;
            case "bottlenewt":
                BuildBottlenewt(root, mats, rim);
                break;
            case "sodger":
                BuildSodger(root, mats, rim);
                break;
            case "tinhorn":
                BuildTinhorn(root, mats, rim);
                break;
            default:
                AddMesh(root, new CapsuleMesh { Radius = 0.22f, Height = 0.7f },
                    mats.Unit(new Color(0.7f, 0.7f, 0.7f), rim, Colors.Black, 0f),
                    new Vector3(0f, 0.4f, 0f));
                break;
        }

        AddTeamDisc(root, mats, rim);
        AddFacingWedge(root, mats, rim);
        return root;
    }

    static void BuildPerson(Node3D root, ArenaMaterials mats, Color rim, Color cloth, Color accent, bool player)
    {
        AddMesh(root, new CapsuleMesh { Radius = 0.16f, Height = 0.72f },
            mats.Unit(cloth, rim, Colors.Black, 0f), new Vector3(0f, 0.52f, 0f));
        AddMesh(root, new SphereMesh { Radius = 0.13f, Height = 0.26f },
            mats.Unit(new Color(0.86f, 0.70f, 0.55f), rim, Colors.Black, 0f), new Vector3(0f, 1.02f, 0f));
        AddMesh(root, new BoxMesh { Size = new Vector3(0.38f, 0.12f, 0.22f) },
            mats.Unit(accent, rim, Colors.Black, 0f), new Vector3(0f, 0.78f, 0f));
        if (player)
        {
            AddMesh(root, new BoxMesh { Size = new Vector3(0.08f, 0.08f, 0.28f) },
                mats.Unit(new Color(0.45f, 0.45f, 0.48f), rim, Colors.Black, 0f, 0.55f),
                new Vector3(0.2f, 0.55f, 0.08f));
        }
    }

    static void BuildKilnip(Node3D root, ArenaMaterials mats, Color rim)
    {
        var clay = new Color(0.78f, 0.42f, 0.22f);
        AddMesh(root, new SphereMesh { Radius = 0.32f, Height = 0.58f },
            mats.Unit(clay, rim, new Color(1f, 0.4f, 0.1f), 0.15f), new Vector3(0f, 0.38f, 0f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.10f, BottomRadius = 0.14f, Height = 0.18f },
            mats.Unit(clay.Darkened(0.15f), rim, Colors.Black, 0f), new Vector3(0f, 0.72f, 0f));
        AddMesh(root, new SphereMesh { Radius = 0.10f, Height = 0.16f },
            mats.Unit(new Color(1f, 0.55f, 0.15f), rim, new Color(1f, 0.45f, 0.08f), 2.4f),
            new Vector3(0f, 0.34f, 0.22f));
        AddMesh(root, new SphereMesh { Radius = 0.07f, Height = 0.1f },
            mats.Unit(clay.Darkened(0.2f), rim, Colors.Black, 0f), new Vector3(-0.16f, 0.08f, 0.12f));
        AddMesh(root, new SphereMesh { Radius = 0.07f, Height = 0.1f },
            mats.Unit(clay.Darkened(0.2f), rim, Colors.Black, 0f), new Vector3(0.16f, 0.08f, 0.12f));
    }

    static void BuildFilamoth(Node3D root, ArenaMaterials mats, Color rim)
    {
        var wing = new Color(0.62f, 0.48f, 0.82f);
        AddMesh(root, new SphereMesh { Radius = 0.16f, Height = 0.34f },
            mats.Unit(new Color(1f, 0.92f, 0.55f), rim, new Color(1f, 0.85f, 0.3f), 1.8f),
            new Vector3(0f, 0.42f, 0f));
        AddMesh(root, new SphereMesh { Radius = 0.12f, Height = 0.22f },
            mats.Unit(new Color(0.90f, 0.84f, 0.70f), rim, Colors.Black, 0f), new Vector3(0f, 0.64f, 0.04f));
        AddMesh(root, new PrismMesh { Size = new Vector3(0.55f, 0.08f, 0.38f) },
            mats.Unit(wing, rim, new Color(0.9f, 0.7f, 1f), 0.25f), new Vector3(-0.28f, 0.48f, 0f), new Vector3(0f, 0f, 18f));
        AddMesh(root, new PrismMesh { Size = new Vector3(0.55f, 0.08f, 0.38f) },
            mats.Unit(wing, rim, new Color(0.9f, 0.7f, 1f), 0.25f), new Vector3(0.28f, 0.48f, 0f), new Vector3(0f, 0f, -18f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.015f, BottomRadius = 0.015f, Height = 0.22f },
            mats.Unit(new Color(0.7f, 0.7f, 0.75f), rim, Colors.Black, 0f, 0.5f),
            new Vector3(-0.08f, 0.78f, 0f), new Vector3(0f, 0f, 20f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.015f, BottomRadius = 0.015f, Height = 0.22f },
            mats.Unit(new Color(0.7f, 0.7f, 0.75f), rim, Colors.Black, 0f, 0.5f),
            new Vector3(0.08f, 0.78f, 0f), new Vector3(0f, 0f, -20f));
    }

    static void BuildBottlenewt(Node3D root, ArenaMaterials mats, Color rim)
    {
        var newt = new Color(0.28f, 0.62f, 0.72f);
        AddMesh(root, new SphereMesh { Radius = 0.22f, Height = 0.28f },
            mats.Unit(newt, rim, Colors.Black, 0f), new Vector3(0f, 0.18f, 0.04f));
        AddMesh(root, new SphereMesh { Radius = 0.14f, Height = 0.22f },
            mats.Unit(newt, rim, Colors.Black, 0f), new Vector3(0f, 0.22f, 0.26f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.04f, BottomRadius = 0.10f, Height = 0.28f },
            mats.Unit(newt.Darkened(0.1f), rim, Colors.Black, 0f), new Vector3(0f, 0.16f, -0.24f), new Vector3(70f, 0f, 0f));
        AddMesh(root, new SphereMesh { Radius = 0.16f, Height = 0.34f },
            mats.Unit(new Color(0.70f, 0.88f, 0.90f), rim, new Color(0.3f, 0.7f, 0.9f), 0.35f, 0.2f),
            new Vector3(0f, 0.42f, -0.02f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.05f, BottomRadius = 0.06f, Height = 0.12f },
            mats.Unit(new Color(0.55f, 0.38f, 0.22f), rim, Colors.Black, 0f), new Vector3(0f, 0.62f, -0.02f));
        AddMesh(root, new SphereMesh { Radius = 0.04f, Height = 0.08f },
            mats.Unit(new Color(0.95f, 0.45f, 0.50f), rim, Colors.Black, 0f), new Vector3(-0.12f, 0.26f, 0.22f));
        AddMesh(root, new SphereMesh { Radius = 0.04f, Height = 0.08f },
            mats.Unit(new Color(0.95f, 0.45f, 0.50f), rim, Colors.Black, 0f), new Vector3(0.12f, 0.26f, 0.22f));
    }

    static void BuildSodger(Node3D root, ArenaMaterials mats, Color rim)
    {
        var fur = new Color(0.38f, 0.36f, 0.42f);
        AddMesh(root, new SphereMesh { Radius = 0.28f, Height = 0.36f },
            mats.Unit(fur, rim, Colors.Black, 0f), new Vector3(0f, 0.24f, 0f));
        AddMesh(root, new SphereMesh { Radius = 0.16f, Height = 0.24f },
            mats.Unit(fur, rim, Colors.Black, 0f), new Vector3(0f, 0.28f, 0.26f));
        AddMesh(root, new BoxMesh { Size = new Vector3(0.08f, 0.16f, 0.22f) },
            mats.Unit(new Color(0.92f, 0.90f, 0.86f), rim, Colors.Black, 0f), new Vector3(0f, 0.30f, 0.28f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.30f, BottomRadius = 0.26f, Height = 0.10f },
            mats.Unit(new Color(0.42f, 0.28f, 0.16f), rim, Colors.Black, 0f), new Vector3(0f, 0.42f, -0.02f));
        AddMesh(root, new SphereMesh { Radius = 0.28f, Height = 0.18f },
            mats.Unit(new Color(0.38f, 0.62f, 0.24f), rim, new Color(0.3f, 0.6f, 0.2f), 0.12f),
            new Vector3(0f, 0.52f, -0.02f));
    }

    static void BuildTinhorn(Node3D root, ArenaMaterials mats, Color rim)
    {
        var metal = new Color(0.55f, 0.58f, 0.62f);
        AddMesh(root, new BoxMesh { Size = new Vector3(0.42f, 0.32f, 0.50f) },
            mats.Unit(metal, rim, Colors.Black, 0f, 0.65f), new Vector3(0f, 0.28f, 0f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.04f, BottomRadius = 0.12f, Height = 0.38f },
            mats.Unit(new Color(0.72f, 0.55f, 0.28f), rim, Colors.Black, 0f, 0.7f),
            new Vector3(0f, 0.42f, 0.28f), new Vector3(70f, 0f, 0f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.08f, BottomRadius = 0.08f, Height = 0.16f },
            mats.Unit(metal.Darkened(0.2f), rim, Colors.Black, 0f, 0.6f), new Vector3(-0.16f, 0.10f, 0.14f));
        AddMesh(root, new CylinderMesh { TopRadius = 0.08f, BottomRadius = 0.08f, Height = 0.16f },
            mats.Unit(metal.Darkened(0.2f), rim, Colors.Black, 0f, 0.6f), new Vector3(0.16f, 0.10f, 0.14f));
        AddMesh(root, new BoxMesh { Size = new Vector3(0.18f, 0.04f, 0.18f) },
            mats.Unit(new Color(0.35f, 0.22f, 0.16f), rim, Colors.Black, 0f, 0.4f), new Vector3(0.12f, 0.46f, -0.08f));
    }

    static void AddTeamDisc(Node3D root, ArenaMaterials mats, Color rim)
    {
        var disc = new MeshInstance3D
        {
            Mesh = new CylinderMesh { TopRadius = 0.28f, BottomRadius = 0.28f, Height = 0.03f },
            MaterialOverride = mats.Unit(rim, rim, rim, 0.35f),
            Position = new Vector3(0f, 0.02f, 0f),
            Name = "TeamDisc",
        };
        root.AddChild(disc);
    }

    static void AddFacingWedge(Node3D root, ArenaMaterials mats, Color rim)
    {
        var wedge = new MeshInstance3D
        {
            Mesh = new PrismMesh { Size = new Vector3(0.12f, 0.04f, 0.18f) },
            MaterialOverride = mats.Unit(rim, rim, rim, 0.5f),
            Position = new Vector3(0f, 0.04f, 0.32f),
            Name = "FacingCue",
        };
        root.AddChild(wedge);
    }

    static void AddMesh(Node3D root, Mesh mesh, Material material, Vector3 position, Vector3? rotationDeg = null)
    {
        var mi = new MeshInstance3D
        {
            Mesh = mesh,
            MaterialOverride = material,
            Position = position,
        };
        if (rotationDeg is { } r)
            mi.RotationDegrees = r;
        root.AddChild(mi);
    }
}
