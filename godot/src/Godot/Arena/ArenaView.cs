using Falloutmon.Core;
using Falloutmon.Core.Ports;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>
/// pixel port: diorama arena, PS2 lighting, creature instances, elemental VFX.
/// Must not change combat results or preview math. On-screen positions follow
/// event playback, not the already-advanced snapshot.
///
/// Camera anchors for pulse (child names under CameraRig):
/// ArenaCenter, ArenaBoundsMin, ArenaBoundsMax, AttackerFocus, TargetFocus, DefaultShot.
/// </summary>
public sealed partial class ArenaView : Node3D, IPixelPort
{
    public CombatState? LastSnapshot { get; private set; }
    public Telegraph? LastTelegraph { get; private set; }

    public ArenaCameraRig? Rig { get; private set; }
    public Node3D? ArenaCenterAnchor => Rig?.ArenaCenter;
    public Node3D? AttackerFocusAnchor => Rig?.AttackerFocus;
    public Node3D? TargetFocusAnchor => Rig?.TargetFocus;
    public Aabb ArenaWorldBounds => Rig?.WorldBounds ?? ArenaLayout.Bounds();

    /// <summary>True while events are still being shown. Input and the HUD wait for it.</summary>
    public bool Playing => _playing;

    /// <summary>Raised as each event starts on screen, so sound and camera stay in step.</summary>
    public event Action<CombatEvent>? EventStarted;

    ArenaMaterials? _mats;
    ArenaDiorama? _diorama;
    ArenaUnits? _units;
    ArenaHighlights? _highlights;
    ArenaVfx? _vfx;
    Tile[,] _visualTiles = new Tile[ArenaLayout.DemoWidth, ArenaLayout.DemoHeight];
    readonly Queue<(CombatState Snapshot, IReadOnlyList<CombatEvent> Events)> _queue = new();
    IReadOnlyList<CombatEvent>? _pendingEvents;
    bool _built;
    bool _playing;
    bool _mountQueued;
    AttackEvent? _lastAttack;

    /// <summary>Where a unit is drawn right now, which can trail the snapshot during playback.</summary>
    public Vector3? ScreenPosition(int id) => _units?.Get(id)?.Root.Position;

    public override void _Ready()
    {
        Name = "ArenaView";
        if (LastSnapshot is not { } snapshot) return;
        EnsureBuilt(snapshot);
        if (_pendingEvents is { Count: > 0 } pending)
        {
            _pendingEvents = null;
            _queue.Enqueue((snapshot, pending));
            if (!_playing) _ = DrainQueue();
        }
        else if (!_playing)
        {
            SnapTo(snapshot);
        }

        if (LastTelegraph is { } telegraph)
            ShowTelegraph(telegraph);
    }

    public override void _Process(double delta)
    {
        Rig?.EnsurePreviewCamera();
        _ = delta;
    }

    public void Present(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        LastSnapshot = snapshot;
        if (!IsInsideTree())
        {
            _pendingEvents = events;
            EnsureMounted();
            return;
        }

        EnsureBuilt(snapshot);

        if (events.Count == 0)
        {
            if (!_playing)
                SnapTo(snapshot);
            else
                _units?.SetSelected(snapshot.Winner is null ? snapshot.Active.Id : null);
            return;
        }

        _queue.Enqueue((snapshot, events));
        if (!_playing)
            _ = DrainQueue();
    }

    public void ShowTelegraph(Telegraph telegraph)
    {
        LastTelegraph = telegraph;
        EnsureMounted();
        if (!_built || _highlights is null) return;
        _highlights.Show(telegraph, LastSnapshot);
        if (LastSnapshot is { Winner: null } snap)
            _units?.SetSelected(snap.Active.Id);
    }

    void EnsureMounted()
    {
        if (IsInsideTree() || GetParent() is not null || _mountQueued) return;
        if (Engine.GetMainLoop() is not SceneTree tree) return;
        Node host = tree.CurrentScene ?? tree.Root;
        _mountQueued = true;
        host.CallDeferred(Node.MethodName.AddChild, this);
    }

    void EnsureBuilt(CombatState snapshot)
    {
        if (_built) return;
        Name = "ArenaView";
        _mats = new ArenaMaterials();
        ArenaLighting.Apply(this);

        Rig = GetNodeOrNull<ArenaCameraRig>("CameraRig");
        if (Rig is null)
        {
            var plain = GetNodeOrNull<Node3D>("CameraRig");
            if (plain is not null)
                plain.Name = "CameraRigScene";
            Rig = new ArenaCameraRig { Name = "CameraRig" };
            AddChild(Rig);
        }

        Rig.Build(snapshot.Width, snapshot.Height);

        _diorama = new ArenaDiorama(_mats);
        AddChild(_diorama.Root);
        _diorama.Build(snapshot);

        _units = new ArenaUnits(_mats);
        AddChild(_units.Root);

        _highlights = new ArenaHighlights(_mats);
        AddChild(_highlights.Root);
        _highlights.SetGrid(snapshot.Width, snapshot.Height);

        _vfx = new ArenaVfx(_mats);
        AddChild(_vfx.Root);

        CopyTiles(snapshot);
        _units.SyncAll(snapshot, snapPositions: true);
        _built = true;
        Rig.EnsurePreviewCamera();
        if (LastTelegraph is { } tel)
            _highlights.Show(tel, snapshot);
    }

    void SnapTo(CombatState snapshot)
    {
        CopyTiles(snapshot);
        _diorama?.Sync(snapshot);
        _units?.SyncAll(snapshot, snapPositions: true);
        if (snapshot.Winner is null)
        {
            _units?.SetSelected(snapshot.Active.Id);
            var stand = ArenaLayout.UnitStand(snapshot.Active.X, snapshot.Active.Y, snapshot.Width, snapshot.Height);
            Rig?.SetAttacker(stand);
            Rig?.SetTarget(stand);
        }
        if (LastTelegraph is { } tel)
            _highlights?.Show(tel, snapshot);
    }

    async Task DrainQueue()
    {
        _playing = true;
        try
        {
            while (_queue.Count > 0)
            {
                var (snapshot, events) = _queue.Dequeue();
                await PlayEvents(snapshot, events);
                SnapTo(snapshot);
            }
        }
        finally
        {
            _playing = false;
        }
    }

    async Task PlayEvents(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        _lastAttack = null;
        foreach (var ev in events)
        {
            EventStarted?.Invoke(ev);
            switch (ev)
            {
                case StepEvent step:
                    await PlayStep(snapshot, step);
                    break;
                case AttackEvent attack:
                    await PlayAttack(snapshot, attack);
                    break;
                case HitEvent hit:
                    await PlayHit(snapshot, hit);
                    break;
                case HealEvent heal:
                    await PlayHeal(snapshot, heal);
                    break;
                case MissEvent miss:
                    await PlayMiss(snapshot, miss);
                    break;
                case FaintEvent faint:
                    await PlayFaint(snapshot, faint);
                    break;
                case TileEvent tile:
                    PlayTile(snapshot, tile);
                    await Wait(0.12);
                    break;
                case TurnEvent turn:
                    PlayTurn(snapshot, turn);
                    await Wait(0.08);
                    break;
                case RoundEvent:
                    await Wait(0.1);
                    break;
                case EndEvent:
                    await Wait(0.2);
                    break;
            }
        }
    }

    async Task PlayStep(CombatState snapshot, StepEvent step)
    {
        var view = _units?.Get(step.Id);
        if (view is null) return;
        var dest = ArenaLayout.UnitStand(step.X, step.Y, snapshot.Width, snapshot.Height);
        _units!.FaceToward(step.Id, dest);
        Rig?.SetAttacker(view.Root.Position);
        _vfx?.StepDust(view.Root.Position);
        await TweenPosition(view.Root, dest, 0.14);
        view.X = step.X;
        view.Y = step.Y;
        Rig?.SetAttacker(dest);
    }

    async Task PlayAttack(CombatState snapshot, AttackEvent attack)
    {
        _lastAttack = attack;
        var attacker = _units?.Get(attack.Id);
        var targetPos = ArenaLayout.UnitStand(attack.X, attack.Y, snapshot.Width, snapshot.Height);
        if (attacker is not null)
        {
            _units!.FaceToward(attack.Id, targetPos);
            Rig?.SetAttacker(attacker.Root.Position);
            var windup = attacker.Root.Position + (attacker.Root.Position - targetPos).Normalized() * 0.12f;
            windup.Y = attacker.Root.Position.Y;
            await TweenPosition(attacker.Root, windup, 0.08);
            await TweenPosition(attacker.Root, ArenaLayout.UnitStand(attacker.X, attacker.Y, snapshot.Width, snapshot.Height), 0.08);
        }

        Rig?.SetTarget(targetPos);
        var from = attacker?.Root.Position ?? targetPos;
        _vfx?.AttackWindup(from, targetPos, attack.Move);

        if (attack.Move.Type == ElementType.Volt && snapshot.InBounds(attack.X, attack.Y)
            && snapshot.TileAt(attack.X, attack.Y).Terrain == Terrain.Water)
        {
            foreach (var q in CombatQueries.Pool(snapshot, new Pos(attack.X, attack.Y)))
            {
                if (q.X == attack.X && q.Y == attack.Y) continue;
                var other = ArenaLayout.TileCenter(q.X, q.Y, snapshot.Width, snapshot.Height);
                _vfx?.VoltArc(targetPos, other);
            }
        }

        await Wait(0.16);
    }

    async Task PlayHit(CombatState snapshot, HitEvent hit)
    {
        var view = _units?.Get(hit.Id);
        if (view is null) return;
        view.Hp = hit.Hp;
        _units!.Flash(hit.Id);
        _vfx?.Hit(view.Root.Position, hit.Mult);
        var note = hit.Mult > 1 ? $"{hit.Dmg} STRONG!" : hit.Mult < 1 ? $"{hit.Dmg} weak" : $"{hit.Dmg}";
        _vfx?.FloatText(view.Root.Position, note, hit.Mult > 1 ? new Color(1f, 0.85f, 0.25f) : hit.Mult < 1 ? new Color(0.78f, 0.82f, 0.90f) : Colors.White);
        Rig?.SetTarget(view.Root.Position);

        var knock = view.Root.Position;
        if (_lastAttack is { } atk)
        {
            var from = _units.Get(atk.Id)?.Root.Position ?? knock;
            var dir = knock - from;
            dir.Y = 0f;
            if (dir.LengthSquared() > 0.0001f)
                knock += dir.Normalized() * 0.18f;
        }

        var home = ArenaLayout.UnitStand(view.X, view.Y, snapshot.Width, snapshot.Height);
        await TweenPosition(view.Root, knock, 0.06);
        await TweenPosition(view.Root, home, 0.08);
        view.ClearFlash();
        await Wait(0.22);
    }

    async Task PlayHeal(CombatState snapshot, HealEvent heal)
    {
        var view = _units?.Get(heal.Id);
        if (view is null) return;
        view.Hp = heal.Hp;
        _vfx?.Heal(view.Root.Position);
        _vfx?.FloatText(view.Root.Position, $"+{heal.Amount}", new Color(0.60f, 1f, 0.55f));
        Rig?.SetTarget(view.Root.Position);
        await Wait(0.35);
        _ = snapshot;
    }

    async Task PlayMiss(CombatState snapshot, MissEvent miss)
    {
        var view = _units?.Get(miss.Id);
        if (view is null) return;
        _vfx?.Miss(view.Root.Position);
        _vfx?.FloatText(view.Root.Position, "Miss", new Color(0.78f, 0.82f, 0.90f));
        var home = ArenaLayout.UnitStand(view.X, view.Y, snapshot.Width, snapshot.Height);
        var sidestep = home + new Vector3(0.16f, 0f, 0.08f);
        await TweenPosition(view.Root, sidestep, 0.06);
        await TweenPosition(view.Root, home, 0.06);
        await Wait(0.2);
    }

    async Task PlayFaint(CombatState snapshot, FaintEvent faint)
    {
        var view = _units?.Get(faint.Id);
        if (view is null) return;
        view.Fainting = true;
        view.Hp = 0;
        _vfx?.Faint(view.Root.Position);
        var down = view.Root.Position + new Vector3(0f, -0.35f, 0f);
        await TweenPosition(view.Root, down, 0.22);
        view.Root.Visible = false;
        view.Fainting = false;
        _ = snapshot;
    }

    void PlayTile(CombatState snapshot, TileEvent tile)
    {
        if (!snapshot.InBounds(tile.X, tile.Y)) return;
        var visual = _visualTiles[tile.X, tile.Y];
        var final = snapshot.TileAt(tile.X, tile.Y);
        var world = ArenaLayout.TileCenter(tile.X, tile.Y, snapshot.Width, snapshot.Height);
        Tile next;

        if (visual.Fire > 0 && final.Terrain == Terrain.Ash)
        {
            next = new Tile(Terrain.Ash, 0);
            _vfx?.Ash(world);
        }
        else if (visual.Fire > 0 && final.Fire == 0)
        {
            next = visual with { Fire = 0 };
            _vfx?.Steam(world);
        }
        else
        {
            next = visual with { Fire = Math.Max(final.Fire, CombatQueries.FireRounds) };
            if (visual.Terrain == Terrain.Tall || final.Terrain == Terrain.Tall)
                next = next with { Terrain = Terrain.Tall };
            _vfx?.Ignite(world);
        }

        _visualTiles[tile.X, tile.Y] = next;
        _diorama?.ApplyTile(tile.X, tile.Y, next, snapshot.Width);
        Rig?.SetTarget(world);
    }

    void PlayTurn(CombatState snapshot, TurnEvent turn)
    {
        _units?.SetSelected(turn.Id);
        var view = _units?.Get(turn.Id);
        if (view is not null)
            Rig?.SetAttacker(view.Root.Position);
        _ = snapshot;
    }

    void CopyTiles(CombatState snapshot)
    {
        if (_visualTiles.GetLength(0) != snapshot.Width || _visualTiles.GetLength(1) != snapshot.Height)
            _visualTiles = new Tile[snapshot.Width, snapshot.Height];
        for (var y = 0; y < snapshot.Height; y++)
        for (var x = 0; x < snapshot.Width; x++)
            _visualTiles[x, y] = snapshot.TileAt(x, y);
    }

    async Task TweenPosition(Node3D node, Vector3 dest, double seconds)
    {
        if (!IsInsideTree())
        {
            node.Position = dest;
            return;
        }

        var tween = CreateTween();
        tween.TweenProperty(node, "position", dest, seconds).SetTrans(Tween.TransitionType.Sine).SetEase(Tween.EaseType.Out);
        await ToSignal(tween, Tween.SignalName.Finished);
    }

    async Task Wait(double seconds)
    {
        if (!IsInsideTree()) return;
        await ToSignal(GetTree().CreateTimer(seconds), SceneTreeTimer.SignalName.Timeout);
    }
}
