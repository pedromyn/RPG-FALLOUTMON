using Falloutmon.Core;
using Falloutmon.Core.Ports;
using Godot;
using GodotInput = Godot.Input;
using Side = Falloutmon.Core.Side;

namespace Falloutmon.Godot.Input;

/// <summary>
/// pulse port: pointer, keyboard, gamepad, orbit camera and turn pacing.
/// Commands come from player intent; legality stays in Falloutmon.Core.
/// </summary>
public partial class BattleInput : Node3D, IPulsePort
{
    const float CursorRepeatDelay = 0.28f;
    const float CursorRepeatRate = 0.09f;
    const float StickDeadzone = 0.45f;
    const float OrbitDragPixels = 5f;

    readonly GridPicker _picker = new();
    readonly TacticalCamera _camera = new();
    readonly CombatPlayback _playback = new();
    readonly TurnDirector _turns = new();

    CombatState? _snapshot;
    CombatSession? _session;
    ArenaGrid _grid = ArenaGrid.Demo;
    Move? _aiming;
    CombatCommand? _queued;
    Telegraph? _telegraph;

    bool _attached;
    bool _sessionDriving;
    bool _selfDriving;
    bool _hoverDirty = true;
    bool _rmbDown;
    bool _orbiting;
    Vector2 _rmbStart;
    bool _mouseMoved;
    float _repeatWait;
    Vector2I _heldCursor;
    int _cycleIndex;

    public Pos? Cursor => _picker.Hover;
    public Move? Aiming => _aiming;
    public Telegraph? LastTelegraph => _telegraph;
    public bool Busy => _playback.Busy || _turns.AwaitingEnemyBeat;
    public ArenaGrid Grid => _grid;
    public TacticalCamera Camera => _camera;

    public BattleInput()
    {
        Name = "Pulse";
        ProcessMode = ProcessModeEnum.Always;
        ScheduleAttach();
    }

    public override void _Ready()
    {
        PulseBindings.Ensure();
        BindWorld(_snapshot);
        _session ??= SessionBridge.Find(this);
    }

    public override void _Process(double delta)
    {
        var dt = (float)delta;
        if (!_attached) TryAttach();
        _session ??= SessionBridge.Find(this);

        if (_snapshot is not null)
            RefreshGrid(_snapshot);

        _camera.HandleInput(dt, allowOrbit: true);
        _camera.Tick(dt);
        TickPlayback(dt);
        TickHover();
        TickCursorRepeat(dt);
        TickTurnLoop(dt);
    }

    public override void _UnhandledInput(InputEvent @event)
    {
        if (@event is InputEventMouseMotion motion)
        {
            _mouseMoved = true;
            if (_rmbDown)
            {
                var delta = motion.Relative;
                if (!_orbiting && _rmbStart.DistanceTo(motion.Position) >= OrbitDragPixels)
                    _orbiting = true;
                if (_orbiting)
                    _camera.Orbit(delta.X * 0.0075f, delta.Y * 0.0065f);
            }
            else if (GodotInput.IsMouseButtonPressed(MouseButton.Middle))
            {
                _camera.Pan(new Vector2(-motion.Relative.X, -motion.Relative.Y) * 0.025f * (_grid.TileSize));
            }

        }
        else if (@event is InputEventMouseButton button)
        {
            HandleMouseButton(button);
        }
    }

    public CombatCommand? Poll(CombatState snapshot)
    {
        if (!_selfDriving)
            _sessionDriving = true;

        Remember(snapshot);
        if (!CanAcceptPlayerCommand(snapshot))
            return null;

        ReadDeviceIntent(snapshot);

        var command = _queued;
        _queued = null;
        return command;
    }

    public void Pace(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        Remember(snapshot);
        _queued = null;
        _playback.Begin(snapshot, events);
        if (_playback.Tick(0f, _camera, _grid) is { } first)
            _playback.FrameEvent(first, _camera, _grid);
        if (_aiming is not null && !StillLegalAim(snapshot, _aiming))
            _aiming = null;
        _hoverDirty = true;
        if (events.Count == 0)
            _camera.ReleasePunch();
    }

    void ScheduleAttach()
    {
        try
        {
            if (Engine.GetMainLoop() is SceneTree tree)
                tree.CreateTimer(0.0).Timeout += TryAttach;
        }
        catch (Exception)
        {
            // Engine is not running (editor build / headless compile).
        }
    }

    void TryAttach()
    {
        if (_attached && IsInsideTree()) return;
        try
        {
            if (Engine.GetMainLoop() is not SceneTree tree) return;
            var host = tree.CurrentScene ?? tree.Root;
            if (host is null) return;
            if (!IsInsideTree())
            {
                if (GetParent() is null)
                    host.AddChild(this);
            }

            _attached = IsInsideTree();
            if (_attached)
            {
                PulseBindings.Ensure();
                BindWorld(_snapshot);
                _session ??= SessionBridge.Find(this);
            }
        }
        catch (Exception)
        {
            // Optional scene nodes may still be missing; keep polling next frame.
        }
    }

    void Remember(CombatState snapshot)
    {
        var turnChanged = _snapshot is null
            || _snapshot.Turn != snapshot.Turn
            || _snapshot.Round != snapshot.Round
            || (_snapshot.Order.Count > 0 && snapshot.Order.Count > 0 && _snapshot.Active.Id != snapshot.Active.Id);
        _snapshot = snapshot;
        RefreshGrid(snapshot);
        if (turnChanged && snapshot.Winner is null)
        {
            _camera.FocusActive(snapshot);
            if (_picker.Hover is null)
                _picker.SetHover(snapshot.Active.Position);
            if (_aiming is not null && !StillLegalAim(snapshot, _aiming))
                _aiming = null;
            _hoverDirty = true;
        }
    }

    void RefreshGrid(CombatState snapshot)
    {
        var tileSize = DiscoverTileSize();
        var origin = DiscoverOrigin();
        _grid = ArenaGrid.FromSnapshot(snapshot, tileSize, origin);
        _camera.SetGrid(_grid);
    }

    void BindWorld(CombatState? snapshot)
    {
        if (snapshot is not null) RefreshGrid(snapshot);
        _camera.Bind(this, _grid);
        if (snapshot is not null) _camera.FocusActive(snapshot, snap: true);
        else _camera.ResetTactical();
    }

    float DiscoverTileSize()
    {
        if (!IsInsideTree()) return ArenaGrid.DefaultTileSize;
        var root = GetTree().CurrentScene ?? GetTree().Root;
        var gridMap = FindNode<GridMap>(root);
        if (gridMap is not null && gridMap.CellSize.X > 0.01f)
            return gridMap.CellSize.X;

        var marked = FindMetaFloat(root, "tile_size");
        return marked ?? ArenaGrid.DefaultTileSize;
    }

    Vector3 DiscoverOrigin()
    {
        if (!IsInsideTree()) return Vector3.Zero;
        var root = GetTree().CurrentScene ?? GetTree().Root;
        var gridMap = FindNode<GridMap>(root);
        if (gridMap is not null) return gridMap.GlobalPosition;
        var arena = FindNamed(root, "Arena", "ArenaRoot", "Grid", "Diorama");
        return arena?.GlobalPosition ?? Vector3.Zero;
    }

    void TickPlayback(float dt)
    {
        if (!_playback.Busy) return;
        var started = _playback.Tick(dt, _camera, _grid);
        if (started is not null)
            _playback.FrameEvent(started, _camera, _grid);
        if (!_playback.Busy)
        {
            _camera.ReleasePunch();
            if (_snapshot is not null) _camera.FocusActive(_snapshot);
            _hoverDirty = true;
        }
    }

    void TickHover()
    {
        if (_snapshot is null || _camera.Camera is null || !IsInsideTree()) return;

        var viewport = GetViewport();
        var usedPointer = _mouseMoved || _picker.PointerOnGrid;
        if (usedPointer && !_orbiting && !_playback.Busy)
        {
            var world = GetWorld3D();
            if (_picker.UpdateFromPointer(viewport, _camera.Camera, _grid, world))
                _hoverDirty = true;
        }

        _mouseMoved = false;

        if (_hoverDirty)
        {
            PublishTelegraph(_snapshot);
            _hoverDirty = false;
        }
    }

    void TickCursorRepeat(float dt)
    {
        if (_snapshot is null || !CanAcceptPlayerCommand(_snapshot)) return;

        var dir = ReadCursorAxis();
        if (dir == Vector2I.Zero)
        {
            _heldCursor = Vector2I.Zero;
            _repeatWait = 0f;
            return;
        }

        if (dir != _heldCursor)
        {
            NudgeCursor(dir);
            _heldCursor = dir;
            _repeatWait = CursorRepeatDelay;
            return;
        }

        _repeatWait -= dt;
        if (_repeatWait <= 0f)
        {
            NudgeCursor(dir);
            _repeatWait = CursorRepeatRate;
        }
    }

    void TickTurnLoop(float dt)
    {
        _turns.Tick(dt);
        if (_sessionDriving || _session is null) return;
        if (_playback.Busy) return;

        var snapshot = _session.State;
        Remember(snapshot);

        if (snapshot.Winner is not null) return;

        var auto = _turns.NextAutoCommand(snapshot);
        if (auto is not null)
        {
            SubmitFromPulse(auto);
            return;
        }

        if (!_turns.PlayerCanAct(snapshot) || _turns.AwaitingEnemyBeat) return;

        _selfDriving = true;
        var command = Poll(snapshot);
        _selfDriving = false;
        if (command is not null)
            SubmitFromPulse(command);
    }

    void SubmitFromPulse(CombatCommand command)
    {
        if (_session is null) return;
        try
        {
            _session.Submit(command);
        }
        catch (InvalidOperationException)
        {
            // Core rejected a stale intent; drop it and keep the loop alive.
        }
    }

    void ReadDeviceIntent(CombatState snapshot)
    {
        if (!CanAcceptPlayerCommand(snapshot)) return;

        if (JustPressed(PulseBindings.Cancel))
        {
            CancelAim();
            return;
        }

        if (JustPressed(PulseBindings.EndTurn))
        {
            Queue(EndTurnCommand.Instance);
            return;
        }

        if (JustPressed(PulseBindings.FocusActive))
            _camera.FocusActive(snapshot);

        if (JustPressed(PulseBindings.CameraReset))
        {
            _camera.ResetTactical();
            _camera.FocusActive(snapshot);
        }

        for (var i = 0; i < PulseBindings.MoveActions.Length; i++)
        {
            if (!JustPressed(PulseBindings.MoveActions[i])) continue;
            SelectMove(snapshot, i);
        }

        if (JustPressed(PulseBindings.CycleMoveNext))
            CycleMove(snapshot, 1);
        if (JustPressed(PulseBindings.CycleMovePrev))
            CycleMove(snapshot, -1);

        if (JustPressed(PulseBindings.CycleTargetNext))
            CycleAimPoint(snapshot, 1);
        if (JustPressed(PulseBindings.CycleTargetPrev))
            CycleAimPoint(snapshot, -1);

        if (JustPressed(PulseBindings.Confirm))
            TryAct(snapshot);
    }

    void HandleMouseButton(InputEventMouseButton button)
    {
        if (button.ButtonIndex == MouseButton.WheelUp && button.Pressed)
        {
            _camera.Zoom(-1.35f);
            return;
        }

        if (button.ButtonIndex == MouseButton.WheelDown && button.Pressed)
        {
            _camera.Zoom(1.35f);
            return;
        }

        if (button.ButtonIndex == MouseButton.Right)
        {
            if (button.Pressed)
            {
                _rmbDown = true;
                _orbiting = false;
                _rmbStart = button.Position;
            }
            else
            {
                if (_rmbDown && !_orbiting)
                    CancelAim();
                _rmbDown = false;
                _orbiting = false;
            }

            return;
        }

        if (button.ButtonIndex == MouseButton.Left && button.Pressed)
        {
            if (_snapshot is null || !CanAcceptPlayerCommand(_snapshot)) return;
            if (_camera.Camera is not null && IsInsideTree())
                _picker.UpdateFromPointer(GetViewport(), _camera.Camera, _grid, GetWorld3D());
            TryAct(_snapshot);
        }
    }

    void TryAct(CombatState snapshot)
    {
        if (!CanAcceptPlayerCommand(snapshot)) return;
        if (_picker.Hover is not { } cursor) return;
        var unit = snapshot.Active;

        if (_aiming is { } move)
        {
            if (CombatQueries.Targets(snapshot, unit, move).Any(p => CombatQueries.Same(p, cursor)))
            {
                Queue(new AttackCommand(move.Name, cursor.X, cursor.Y));
                _aiming = null;
                _hoverDirty = true;
            }

            return;
        }

        var reach = CombatQueries.Reachable(snapshot, unit);
        if (reach.TryGetValue(snapshot.Index(cursor.X, cursor.Y), out var step) && step.Cost > 0)
        {
            Queue(new MoveToCommand(cursor.X, cursor.Y));
            _hoverDirty = true;
        }
    }

    void SelectMove(CombatState snapshot, int index)
    {
        var unit = snapshot.Active;
        if (index < 0 || index >= unit.Moves.Count) return;
        var move = unit.Moves[index];
        ToggleAim(snapshot, move);
    }

    void CycleMove(CombatState snapshot, int delta)
    {
        var moves = snapshot.Active.Moves;
        if (moves.Count == 0) return;
        var current = _aiming is null ? -1 : IndexOfMove(moves, _aiming);
        var next = current < 0 ? (delta > 0 ? 0 : moves.Count - 1) : (current + delta + moves.Count) % moves.Count;
        ToggleAim(snapshot, moves[next], forceOn: true);
    }

    void ToggleAim(CombatState snapshot, Move move, bool forceOn = false)
    {
        if (!CanAcceptPlayerCommand(snapshot) || snapshot.Active.Ap < move.Ap) return;
        _aiming = !forceOn && _aiming is { } current && current.Name == move.Name ? null : move;
        _cycleIndex = 0;
        _hoverDirty = true;
        if (_aiming is not null)
            SnapCursorToLegal(snapshot);
    }

    void CycleAimPoint(CombatState snapshot, int delta)
    {
        var unit = snapshot.Active;
        IReadOnlyList<Pos> points;
        if (_aiming is { } move)
            points = CombatQueries.Targets(snapshot, unit, move);
        else
        {
            points = CombatQueries.Reachable(snapshot, unit).Values
                .Where(s => s.Cost > 0)
                .Select(s => s.Position)
                .ToArray();
        }

        if (points.Count == 0) return;
        _cycleIndex = (_cycleIndex + delta + points.Count * 8) % points.Count;
        _picker.SetHover(points[_cycleIndex]);
        _hoverDirty = true;
    }

    void SnapCursorToLegal(CombatState snapshot)
    {
        if (_aiming is null) return;
        var legal = CombatQueries.Targets(snapshot, snapshot.Active, _aiming);
        if (legal.Count == 0) return;
        if (_picker.Hover is { } hover && legal.Any(p => CombatQueries.Same(p, hover))) return;
        _picker.SetHover(legal[0]);
        _cycleIndex = 0;
        _hoverDirty = true;
    }

    void NudgeCursor(Vector2I dir)
    {
        if (_snapshot is null) return;
        var current = _picker.Hover ?? _snapshot.Active.Position;
        var next = new Pos(
            Math.Clamp(current.X + dir.X, 0, _snapshot.Width - 1),
            Math.Clamp(current.Y + dir.Y, 0, _snapshot.Height - 1));
        _picker.SetHover(next);
        _hoverDirty = true;
    }

    void CancelAim()
    {
        if (_aiming is null) return;
        _aiming = null;
        _hoverDirty = true;
    }

    void Queue(CombatCommand command)
    {
        if (_playback.Busy) return;
        _queued = command;
    }

    void PublishTelegraph(CombatState snapshot)
    {
        var cursor = CanInspect(snapshot) ? _picker.Hover : null;
        var aiming = CanInspect(snapshot) ? _aiming : null;
        _telegraph = CombatQueries.Describe(snapshot, cursor, aiming);
        if (aiming is not null && cursor is { } at && CombatQueries.Targets(snapshot, snapshot.Active, aiming).Any(p => CombatQueries.Same(p, at)))
            _ = CombatQueries.Preview(snapshot, snapshot.Active, aiming, at.X, at.Y);
        if (_session is not null && !_playback.Busy)
            SessionBridge.PublishHover(_session, cursor, aiming);
        else if (_session is not null)
            SessionBridge.PublishHover(_session, null, null);
    }

    bool CanAcceptPlayerCommand(CombatState snapshot) =>
        !_playback.Busy
        && snapshot.Winner is null
        && snapshot.Order.Count > 0
        && snapshot.Active.Side == Side.Player
        && snapshot.Active.Hp > 0
        && snapshot.Active.Ap > 0;

    bool CanInspect(CombatState snapshot) =>
        snapshot.Winner is null && snapshot.Order.Count > 0 && snapshot.Active.Side == Side.Player;

    static bool StillLegalAim(CombatState snapshot, Move move) =>
        snapshot.Winner is null
        && snapshot.Active.Side == Side.Player
        && snapshot.Active.Ap >= move.Ap
        && snapshot.Active.Moves.Any(m => m.Name == move.Name);

    static int IndexOfMove(IReadOnlyList<Move> moves, Move move)
    {
        for (var i = 0; i < moves.Count; i++)
        {
            if (moves[i].Name == move.Name) return i;
        }

        return -1;
    }

    static Vector2I ReadCursorAxis()
    {
        var x = 0;
        var y = 0;
        if (Pressed(PulseBindings.CursorLeft)) x -= 1;
        if (Pressed(PulseBindings.CursorRight)) x += 1;
        if (Pressed(PulseBindings.CursorUp)) y -= 1;
        if (Pressed(PulseBindings.CursorDown)) y += 1;

        var lx = GodotInput.GetJoyAxis(0, JoyAxis.LeftX);
        var ly = GodotInput.GetJoyAxis(0, JoyAxis.LeftY);
        if (x == 0 && Mathf.Abs(lx) >= StickDeadzone) x = lx > 0 ? 1 : -1;
        if (y == 0 && Mathf.Abs(ly) >= StickDeadzone) y = ly > 0 ? 1 : -1;
        return new Vector2I(x, y);
    }

    static bool JustPressed(string action) =>
        InputMap.HasAction(action) && GodotInput.IsActionJustPressed(action);

    static bool Pressed(string action) =>
        InputMap.HasAction(action) && GodotInput.IsActionPressed(action);

    static T? FindNode<T>(Node root) where T : Node
    {
        if (root is T match) return match;
        foreach (var child in root.GetChildren())
        {
            var nested = FindNode<T>(child);
            if (nested is not null) return nested;
        }

        return null;
    }

    static Node3D? FindNamed(Node root, params string[] names)
    {
        foreach (var name in names)
        {
            var found = root.FindChild(name, recursive: true, owned: false);
            if (found is Node3D node) return node;
        }

        return null;
    }

    static float? FindMetaFloat(Node root, string key)
    {
        if (root.HasMeta(key)) return root.GetMeta(key).AsSingle();
        foreach (var child in root.GetChildren())
        {
            var nested = FindMetaFloat(child, key);
            if (nested is not null) return nested;
        }

        return null;
    }
}
