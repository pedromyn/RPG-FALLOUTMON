using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>
/// Predictable camera anchors for the pulse camera controller.
/// Pixel owns the nodes; pulse owns orbit, clamp, punch-in and pacing.
/// </summary>
public partial class ArenaCameraRig : Node3D
{
    public Node3D ArenaCenter { get; private set; } = null!;
    public Node3D ArenaBoundsMin { get; private set; } = null!;
    public Node3D ArenaBoundsMax { get; private set; } = null!;
    public Node3D AttackerFocus { get; private set; } = null!;
    public Node3D TargetFocus { get; private set; } = null!;
    public Node3D DefaultShot { get; private set; } = null!;
    public Camera3D PreviewCamera { get; private set; } = null!;

    public Aabb WorldBounds { get; private set; }

    public void Build(int width, int height)
    {
        Name = "CameraRig";
        WorldBounds = ArenaLayout.Bounds(width, height);

        ArenaCenter = Anchor("ArenaCenter", Vector3.Zero);
        ArenaBoundsMin = Anchor("ArenaBoundsMin", WorldBounds.Position);
        ArenaBoundsMax = Anchor("ArenaBoundsMax", WorldBounds.End);
        AttackerFocus = Anchor("AttackerFocus", new Vector3(0f, 0.8f, 0f));
        TargetFocus = Anchor("TargetFocus", new Vector3(0f, 0.8f, 0f));
        DefaultShot = Anchor("DefaultShot", new Vector3(0.4f, 8.6f, 12.2f));

        PreviewCamera = new Camera3D
        {
            Name = "ArenaPreviewCamera",
            Fov = 42f,
            Near = 0.08f,
            Far = 80f,
            Current = false,
        };
        AddChild(PreviewCamera);
        PreviewCamera.Position = DefaultShot.Position;
        PreviewCamera.LookAt(ArenaCenter.GlobalPosition + new Vector3(0f, 0.4f, 0f), Vector3.Up);
    }

    public void SetAttacker(Vector3 world) => AttackerFocus.GlobalPosition = world + new Vector3(0f, 0.8f, 0f);

    public void SetTarget(Vector3 world) => TargetFocus.GlobalPosition = world + new Vector3(0f, 0.8f, 0f);

    public void EnsurePreviewCamera()
    {
        var viewport = GetViewport();
        if (viewport is null) return;
        if (viewport.GetCamera3D() is null)
            PreviewCamera.Current = true;
    }

    Node3D Anchor(string name, Vector3 position)
    {
        var node = new Node3D { Name = name, Position = position };
        AddChild(node);
        return node;
    }
}
