using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Input;

/// <summary>
/// Sequential pacing for domain events. Durations follow the TypeScript playback
/// so movement, strikes, hits and terrain stay readable. Does not apply rules.
/// </summary>
public sealed class CombatPlayback
{
    readonly Queue<CombatEvent> _queue = new();
    CombatEvent? _current;
    float _hold;
    float _elapsed;
    CombatState? _snapshot;

    public bool Busy => _current is not null || _queue.Count > 0;
    public CombatEvent? Current => _current;
    public float Progress => _hold <= 0f ? 1f : Mathf.Clamp(_elapsed / _hold, 0f, 1f);

    public void Begin(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        _snapshot = snapshot;
        _queue.Clear();
        foreach (var ev in events)
            _queue.Enqueue(ev);
        _current = null;
        _hold = 0f;
        _elapsed = 0f;
    }

    public void Clear()
    {
        _queue.Clear();
        _current = null;
        _hold = 0f;
        _elapsed = 0f;
    }

    /// <summary>Returns the event that started this frame, if any.</summary>
    public CombatEvent? Tick(float dt, TacticalCamera camera, ArenaGrid grid)
    {
        CombatEvent? started = null;
        if (_current is null && _queue.Count > 0)
            started = Advance();

        if (_current is null) return started;

        _elapsed += dt;
        if (_elapsed + 0.0001f < _hold) return started;

        _current = null;
        if (_queue.Count > 0)
            started = Advance() ?? started;
        else
            camera.ReleasePunch();

        return started;
    }

    CombatEvent? Advance()
    {
        if (_queue.Count == 0)
        {
            _current = null;
            return null;
        }

        _current = _queue.Dequeue();
        _hold = Duration(_current);
        _elapsed = 0f;
        return _current;
    }

    /// <param name="onScreen">Where a unit is drawn now. The snapshot may already be a step ahead.</param>
    public void FrameEvent(CombatEvent ev, TacticalCamera camera, ArenaGrid grid, Func<int, Vector3?>? onScreen = null)
    {
        Vector3? Where(int id) => onScreen?.Invoke(id)
            ?? (_snapshot is { } s ? grid.TileCenter(s.UnitById(id).X, s.UnitById(id).Y) : null);
        switch (ev)
        {
            case AttackEvent attack:
            {
                var from = (Where(attack.Id) ?? Vector3.Zero) with { Y = 0.6f };
                var to = grid.TileCenter(attack.X, attack.Y, 0.6f);
                camera.PunchAttack(from, to);
                break;
            }
            case HitEvent hit:
            case HealEvent:
            case MissEvent:
            case FaintEvent:
            {
                var id = ev switch
                {
                    HitEvent h => h.Id,
                    HealEvent h => h.Id,
                    MissEvent m => m.Id,
                    FaintEvent f => f.Id,
                    _ => -1,
                };
                if (Where(id) is { } at) camera.FocusPoint(at);
                break;
            }
            case StepEvent step:
                if (Where(step.Id) is { } walker) camera.FocusPoint(walker);
                break;
            case TileEvent tile:
                camera.PunchTile(grid.TileCenter(tile.X, tile.Y, 0.2f));
                break;
            case TurnEvent turn:
                camera.ReleasePunch();
                if (Where(turn.Id) is { } next) camera.FocusPoint(next);
                break;
            case EndEvent:
                camera.ReleasePunch();
                camera.ResetTactical();
                break;
            case RoundEvent:
                camera.ReleasePunch();
                break;
        }
    }

    public static float Duration(CombatEvent ev) => ev switch
    {
        StepEvent => 0.11f,
        AttackEvent attack => attack.Move.Heal ? 0.22f : 0.28f + Math.Min(0.18f, attack.Move.Range * 0.03f),
        HitEvent hit => hit.Mult > 1.01 ? 0.38f : 0.30f,
        HealEvent => 0.30f,
        MissEvent => 0.30f,
        FaintEvent => 0.35f,
        TileEvent => 0.10f,
        RoundEvent => 0.22f,
        TurnEvent => 0.24f,
        EndEvent => 0.50f,
        _ => 0.16f,
    };
}
