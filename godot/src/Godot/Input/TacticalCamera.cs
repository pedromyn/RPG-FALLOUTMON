using Falloutmon.Core;
using Godot;
using GodotInput = Godot.Input;

namespace Falloutmon.Godot.Input;

/// <summary>
/// Tactical orbit camera: pan clamped to the arena, smooth zoom, focus on the active unit,
/// and a Nocturne-style punch-in while a command resolves.
/// Binds to an existing rig when present and creates a fallback Camera3D otherwise.
/// </summary>
public sealed class TacticalCamera
{
    public const float DefaultYaw = 0.72f;
    public const float DefaultPitch = 0.92f;
    public const float DefaultDistance = 18.5f;
    /// <summary>A punch-in turns the camera at most this far, so left and right never swap.</summary>
    const float MaxPunchTurn = 0.35f;
    public const float MinDistance = 8f;
    public const float MaxDistance = 32f;
    public const float MinPitch = 0.38f;
    public const float MaxPitch = 1.28f;

    Node3D? _rig;
    Camera3D? _camera;
    bool _ownsCamera;
    ArenaGrid _grid = ArenaGrid.Demo;
    Node3D? _arenaCenter;
    Node3D? _boundsMin;
    Node3D? _boundsMax;
    Node3D? _attackerFocus;
    Node3D? _targetFocus;
    Node3D? _defaultShot;

    float _yaw = DefaultYaw;
    float _pitch = DefaultPitch;
    float _distance = DefaultDistance;
    Vector3 _focus;
    float _yawNow = DefaultYaw;
    float _pitchNow = DefaultPitch;
    float _distanceNow = DefaultDistance;
    Vector3 _focusNow;

    float _punch;
    Vector3 _punchFocus;
    float _punchDistance = 11f;
    float _punchPitch = 0.62f;
    float _punchYaw;

    public Camera3D? Camera => _camera;
    public bool Bound => _camera is not null;
    public bool Punching => _punch > 0.01f;
    public bool AnchorsBound =>
        Live(_arenaCenter) && Live(_boundsMin) && Live(_boundsMax)
        && Live(_attackerFocus) && Live(_targetFocus) && Live(_defaultShot);

    public void Bind(Node host, ArenaGrid grid)
    {
        _grid = grid;
        _focus = grid.BoundsCenter();
        _focusNow = _focus;

        Discover(host);
        if (_camera is null)
            CreateFallback(host);

        if (_camera is not null)
        {
            _camera.Current = true;
            if (AnchorsBound)
                ApplyDefaultShot(snap: true);
            ApplyPose(immediate: true);
        }
    }

    public void SetGrid(ArenaGrid grid)
    {
        _grid = grid;
        _focus = grid.ClampFocus(_focus);
    }

    public void ResetTactical()
    {
        _punch = 0f;
        if (AnchorsBound)
        {
            ApplyDefaultShot(snap: false);
            return;
        }

        _yaw = DefaultYaw;
        _pitch = DefaultPitch;
        _distance = DefaultDistance;
        _focus = _grid.BoundsCenter();
    }

    public void FocusUnit(CombatState snapshot, int unitId, bool snap = false)
    {
        if (unitId < 0 || unitId >= snapshot.Units.Count) return;
        var unit = snapshot.UnitById(unitId);
        if (unit.Hp <= 0) return;
        FocusPoint(_grid.TileCenter(unit.X, unit.Y));
        if (snap)
        {
            _focusNow = _focus;
            ApplyPose(immediate: true);
        }
    }

    /// <summary>Leans towards a point but keeps most of the arena in frame, so the whole grid stays readable.</summary>
    public void FocusPoint(Vector3 point) =>
        _focus = _grid.ClampFocus(Home.Lerp(point with { Y = 0f }, FollowStrength));

    /// <summary>The centre of the grid, pulled towards the camera so the arena sits above the bottom HUD dock.</summary>
    Vector3 Home => _grid.BoundsCenter() + new Vector3(Mathf.Sin(_yaw), 0f, Mathf.Cos(_yaw)) * DockOffset;

    const float FollowStrength = 0.08f;
    const float DockOffset = 2.1f;

    public void FocusActive(CombatState snapshot, bool snap = false)
    {
        if (snapshot.Winner is not null || snapshot.Order.Count == 0) return;
        FocusUnit(snapshot, snapshot.Active.Id, snap);
    }

    /// <summary>
    /// Punch between pixel's attacker/target anchors when they already mark this strike,
    /// otherwise between the grid points pulse computed for the same tiles.
    /// </summary>
    public void PunchAttack(Vector3 fallbackFrom, Vector3 fallbackTo)
    {
        if (TryFocusPair(out var from, out var to)
            && from.DistanceSquaredTo(fallbackFrom) < 2.25f
            && to.DistanceSquaredTo(fallbackTo) < 2.25f)
            Punch(from, to);
        else
            Punch(fallbackFrom, fallbackTo);
    }

    public void Punch(Vector3 attacker, Vector3 target)
    {
        _punchFocus = _grid.ClampFocus(attacker.Lerp(target, 0.55f), 0.2f);
        _punchDistance = Mathf.Clamp(_distance * 0.62f, MinDistance, 15f);
        _punchPitch = 0.72f;
        var delta = target - attacker;
        _punchYaw = delta.LengthSquared() > 0.001f
            ? _yaw + Mathf.Clamp(Mathf.AngleDifference(_yaw, Mathf.Atan2(delta.X, delta.Z)), -MaxPunchTurn, MaxPunchTurn)
            : _yaw;
        _punch = 1f;
    }

    public void PunchTile(Vector3 tile) => Punch(tile, tile + new Vector3(0.4f, 0f, 0.2f));

    public void ReleasePunch() => _punch = 0f;

    public void HandleInput(float dt, bool allowOrbit)
    {
        if (!InputMap.HasAction(PulseBindings.PanLeft)) return;

        var pan = Vector2.Zero;
        if (GodotInput.IsActionPressed(PulseBindings.PanLeft)) pan.X -= 1f;
        if (GodotInput.IsActionPressed(PulseBindings.PanRight)) pan.X += 1f;
        if (GodotInput.IsActionPressed(PulseBindings.PanUp)) pan.Y -= 1f;
        if (GodotInput.IsActionPressed(PulseBindings.PanDown)) pan.Y += 1f;
        if (pan != Vector2.Zero)
            Pan(pan.Normalized() * 9.5f * dt);

        if (GodotInput.IsActionPressed(PulseBindings.ZoomIn))
            Zoom(-10f * dt);
        if (GodotInput.IsActionPressed(PulseBindings.ZoomOut))
            Zoom(10f * dt);

        if (allowOrbit)
        {
            if (GodotInput.IsActionPressed(PulseBindings.OrbitLeft))
                Orbit(-1.4f * dt, 0f);
            if (GodotInput.IsActionPressed(PulseBindings.OrbitRight))
                Orbit(1.4f * dt, 0f);

            var rx = GodotInput.GetJoyAxis(0, JoyAxis.RightX);
            var ry = GodotInput.GetJoyAxis(0, JoyAxis.RightY);
            if (Mathf.Abs(rx) > 0.22f || Mathf.Abs(ry) > 0.22f)
                Orbit(rx * 1.8f * dt, ry * 1.2f * dt);

            var lt = GodotInput.GetJoyAxis(0, JoyAxis.TriggerLeft);
            var rt = GodotInput.GetJoyAxis(0, JoyAxis.TriggerRight);
            if (rt > 0.15f) Zoom(-12f * rt * dt);
            if (lt > 0.15f) Zoom(12f * lt * dt);
        }
    }

    public void Orbit(float yawDelta, float pitchDelta)
    {
        _yaw += yawDelta;
        _pitch = Mathf.Clamp(_pitch + pitchDelta, MinPitch, MaxPitch);
        _punch = 0f;
    }

    public void Pan(Vector2 screenDelta)
    {
        var right = new Vector3(Mathf.Cos(_yaw), 0f, -Mathf.Sin(_yaw));
        var forward = new Vector3(Mathf.Sin(_yaw), 0f, Mathf.Cos(_yaw));
        _focus = _grid.ClampFocus(_focus + right * screenDelta.X + forward * screenDelta.Y);
        _punch *= 0.35f;
    }

    public void Zoom(float delta)
    {
        _distance = Mathf.Clamp(_distance + delta, MinDistance, MaxDistance);
    }

    public void Tick(float dt)
    {
        if (_camera is null || !GodotObject.IsInstanceValid(_camera)) return;

        var punchTarget = _punch;
        _punch = Mathf.MoveToward(_punch, punchTarget, dt); // hold until released
        var blend = 1f - Mathf.Exp(-10f * dt);
        var punchBlend = 1f - Mathf.Exp(-7f * dt);

        var yawGoal = _punch > 0.5f ? Mathf.LerpAngle(_yaw, _punchYaw, _punch) : _yaw;
        var pitchGoal = Mathf.Lerp(_pitch, _punchPitch, _punch);
        var distGoal = Mathf.Lerp(_distance, _punchDistance, _punch);
        var focusGoal = _focus.Lerp(_punchFocus, _punch);

        var follow = _punch > 0.01f ? punchBlend : blend;
        _yawNow = Mathf.LerpAngle(_yawNow, yawGoal, follow);
        _pitchNow = Mathf.Lerp(_pitchNow, pitchGoal, follow);
        _distanceNow = Mathf.Lerp(_distanceNow, distGoal, follow);
        _focusNow = _focusNow.Lerp(focusGoal, follow);
        ApplyPose(immediate: false);
    }

    void ApplyPose(bool immediate)
    {
        if (_camera is null) return;
        if (immediate)
        {
            _yawNow = _yaw;
            _pitchNow = _pitch;
            _distanceNow = _distance;
            _focusNow = _focus;
        }

        var cp = Mathf.Cos(_pitchNow);
        var offset = new Vector3(
            Mathf.Sin(_yawNow) * cp,
            Mathf.Sin(_pitchNow),
            Mathf.Cos(_yawNow) * cp) * _distanceNow;
        var eye = _focusNow + offset;
        var look = _focusNow + new Vector3(0f, 0.4f, 0f);

        // Only the camera moves. The rig carries the arena bounds that picking relies on.
        _camera.GlobalPosition = eye;
        if (!_camera.GlobalPosition.IsEqualApprox(look))
            _camera.LookAt(look, Vector3.Up);
    }

    void ApplyDefaultShot(bool snap)
    {
        if (!Live(_defaultShot)) return;
        var center = Live(_arenaCenter) ? _arenaCenter!.GlobalPosition : _grid.BoundsCenter();
        var offset = _defaultShot!.GlobalPosition - center;
        var dist = offset.Length();
        if (dist < 0.5f) return;

        _distance = Mathf.Clamp(dist, MinDistance, MaxDistance);
        _pitch = Mathf.Clamp(Mathf.Asin(Mathf.Clamp(offset.Y / dist, -1f, 1f)), MinPitch, MaxPitch);
        _yaw = Mathf.Atan2(offset.X, offset.Z);
        _focus = _grid.ClampFocus(Home);
        if (!snap) return;

        _distanceNow = _distance;
        _pitchNow = _pitch;
        _yawNow = _yaw;
        _focusNow = _focus;
    }

    bool TryFocusPair(out Vector3 attacker, out Vector3 target)
    {
        attacker = default;
        target = default;
        if (!Live(_attackerFocus) || !Live(_targetFocus)) return false;
        attacker = _attackerFocus!.GlobalPosition;
        target = _targetFocus!.GlobalPosition;
        return true;
    }

    static bool Live(Node3D? node) => node is not null && GodotObject.IsInstanceValid(node);

    void Discover(Node host)
    {
        var tree = host.GetTree();
        if (tree is null) return;
        var root = tree.CurrentScene ?? tree.Root;

        _arenaCenter = FindNamed<Node3D>(root, "ArenaCenter");
        _boundsMin = FindNamed<Node3D>(root, "ArenaBoundsMin");
        _boundsMax = FindNamed<Node3D>(root, "ArenaBoundsMax");
        _attackerFocus = FindNamed<Node3D>(root, "AttackerFocus");
        _targetFocus = FindNamed<Node3D>(root, "TargetFocus");
        _defaultShot = FindNamed<Node3D>(root, "DefaultShot");

        _rig = FindNamed<Node3D>(root, "CameraRig", "TacticalCamera", "CameraPivot", "PulseCamera");
        _camera = FindNamed<Camera3D>(root, "TacticalCamera", "BattleCamera", "Camera3D")
            ?? FindFirstCamera(root);

        if (_camera is null && _rig is not null)
            _camera = FindFirstCamera(_rig);

        if (_rig is null && _camera?.GetParent() is Node3D parent
            && parent.Name.ToString().Contains("Camera", StringComparison.OrdinalIgnoreCase))
            _rig = parent;

        _ownsCamera = false;
    }

    void CreateFallback(Node host)
    {
        var camera = new Camera3D
        {
            Name = "PulseCamera",
            Fov = 42f,
            Near = 0.08f,
            Far = 240f,
            Current = true,
        };
        host.AddChild(camera);
        _camera = camera;
        _rig = null;
        _ownsCamera = true;
    }

    static T? FindNamed<T>(Node root, params string[] names) where T : Node
    {
        foreach (var name in names)
        {
            var found = root.FindChild(name, recursive: true, owned: false);
            if (found is T match) return match;
        }

        return null;
    }

    static Camera3D? FindFirstCamera(Node root)
    {
        if (root is Camera3D self) return self;
        foreach (var child in root.GetChildren())
        {
            if (child is Camera3D camera) return camera;
            var nested = FindFirstCamera(child);
            if (nested is not null) return nested;
        }

        return null;
    }

    public void DisposeOwned()
    {
        if (_ownsCamera && _camera is not null && GodotObject.IsInstanceValid(_camera))
            _camera.QueueFree();
        _camera = null;
        _rig = null;
        _ownsCamera = false;
    }
}
