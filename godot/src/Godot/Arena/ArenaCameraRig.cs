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
    bool _built;

    public void Build(int width, int height)
    {
        if (_built) return;
        if (string.IsNullOrEmpty(Name.ToString()))
            Name = "CameraRig";
        WorldBounds = ArenaLayout.Bounds(width, height);

        ArenaCenter = Adopt("ArenaCenter", Vector3.Zero);
        ArenaBoundsMin = Adopt("ArenaBoundsMin", WorldBounds.Position);
        ArenaBoundsMax = Adopt("ArenaBoundsMax", WorldBounds.End);
        AttackerFocus = Adopt("AttackerFocus", new Vector3(0f, 0.8f, 0f));
        TargetFocus = Adopt("TargetFocus", new Vector3(0f, 0.8f, 0f));
        DefaultShot = Adopt("DefaultShot", new Vector3(0.4f, 8.6f, 12.2f));

        PreviewCamera = GetNodeOrNull<Camera3D>("Camera3D")
            ?? GetNodeOrNull<Camera3D>("ArenaPreviewCamera");
        if (PreviewCamera is null)
        {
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

        _built = true;
    }

    Node3D Adopt(string name, Vector3 position)
    {
        var node = GetNodeOrNull<Node3D>(name);
        if (node is null)
        {
            node = new Node3D { Name = name, Position = position };
            AddChild(node);
            return node;
        }

        node.Position = position;
        return node;
    }

    public void SetAttacker(Vector3 world) => AttackerFocus.GlobalPosition = world + new Vector3(0f, 0.8f, 0f);

    public void SetTarget(Vector3 world) => TargetFocus.GlobalPosition = world + new Vector3(0f, 0.8f, 0f);

    public void EnsurePreviewCamera()
    {
        var viewport = GetViewport();
        if (viewport is null) return;
        if (PreviewCamera is not null && viewport.GetCamera3D() is null)
            PreviewCamera.Current = true;
    }
}
