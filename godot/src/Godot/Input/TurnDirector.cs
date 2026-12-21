using Falloutmon.Core;

namespace Falloutmon.Godot.Input;

/// <summary>
/// Player vs AI cadence. Asks <see cref="TacticalAi.NextCommand"/> for foes and
/// ends a turn only when the core unit is done. Never mutates combat state.
/// </summary>
public sealed class TurnDirector
{
    public const float EnemyCadence = 0.32f;

    float _enemyWait;
    bool _awaitingEnemy;

    public bool AwaitingEnemyBeat => _awaitingEnemy && _enemyWait > 0f;

    public void Reset()
    {
        _enemyWait = 0f;
        _awaitingEnemy = false;
    }

    public void Tick(float dt)
    {
        if (_enemyWait > 0f)
            _enemyWait = Math.Max(0f, _enemyWait - dt);
    }

    public bool PlayerCanAct(CombatState snapshot) =>
        snapshot.Winner is null
        && snapshot.Order.Count > 0
        && snapshot.Active.Side == Side.Player
        && snapshot.Active.Ap > 0
        && snapshot.Active.Hp > 0;

    /// <summary>
    /// Next automatic command: enemy AI, enemy end-turn, or player auto end-turn at 0 AP.
    /// Returns null when the player should act or the cadence beat is still holding.
    /// </summary>
    public CombatCommand? NextAutoCommand(CombatState snapshot)
    {
        if (snapshot.Winner is not null || snapshot.Order.Count == 0)
        {
            Reset();
            return null;
        }

        var unit = snapshot.Active;
        if (unit.Side == Side.Player && unit.Ap > 0 && unit.Hp > 0)
        {
            Reset();
            return null;
        }

        if (unit.Side == Side.Foe)
        {
            if (!_awaitingEnemy)
            {
                _awaitingEnemy = true;
                _enemyWait = EnemyCadence;
                return null;
            }

            if (_enemyWait > 0f) return null;

            _awaitingEnemy = false;
            return TacticalAi.NextCommand(snapshot) ?? EndTurnCommand.Instance;
        }

        Reset();
        return EndTurnCommand.Instance;
    }
}
