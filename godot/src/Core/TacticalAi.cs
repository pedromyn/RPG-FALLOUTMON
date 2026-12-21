namespace Falloutmon.Core;

/// <summary>Does one thing (walk or attack) for the active unit. Returns null when it has nothing left to do.</summary>
public static class TacticalAi
{
    public static CombatCommand? NextCommand(CombatState state)
    {
        var unit = state.Active;
        (double Score, Step Step, Move Move, Pos At)? best = null;
        foreach (var step in CombatQueries.ReachableInOrder(state, unit))
        {
            foreach (var move in unit.Moves)
            {
                var uses = (unit.Ap - step.Cost) / move.Ap;
                if (uses < 1) continue;
                foreach (var at in CombatQueries.Targets(state, unit, move, step.Position))
                {
                    var worth = Value(state, unit, move, at, step.Position, uses);
                    if (worth <= 0) continue;
                    var score = worth + Footing(state, unit, step);
                    if (best is null || score > best.Value.Score)
                        best = (score, step, move, at);
                }
            }
        }
        if (best is { } pick)
            return pick.Step.Cost > 0
                ? new MoveToCommand(pick.Step.X, pick.Step.Y)
                : new AttackCommand(pick.Move.Name, pick.At.X, pick.At.Y);
        return Approach(state, unit);
    }

    static double Value(CombatState state, Unit unit, Move move, Pos at, Pos from, int uses)
    {
        double total = 0;
        foreach (var hit in CombatQueries.Preview(state, unit, move, at.X, at.Y, from))
        {
            var target = state.UnitById(hit.UnitId);
            if (move.Heal)
            {
                if (target.Hp < target.MaxHp / 2.0) total -= hit.Dmg;
                continue;
            }
            var p = hit.Chance / 100.0;
            var worth = Math.Min(target.Hp, hit.Dmg * p * uses) + (hit.Dmg >= target.Hp ? 15 * p : 0);
            total += target.Side == unit.Side ? -1.5 * worth : worth * (target.Leader ? 1.2 : 1);
        }
        return total;
    }

    static double Footing(CombatState state, Unit unit, Step step)
    {
        var tile = state.TileAt(step.X, step.Y);
        return (Shockable(state, unit, step.Position) ? -8 : 0)
            + (tile.Fire > 0 && unit.Type != ElementType.Ember ? -2 * CombatQueries.FireDamage : 0)
            + (tile.Terrain == Terrain.Tall ? 1 : 0)
            - step.Cost * 0.1;
    }

    static bool Shockable(CombatState state, Unit unit, Pos p) =>
        state.TileAt(p.X, p.Y).Terrain == Terrain.Water
        && state.Units.Any(f => f.Hp > 0 && f.Side != unit.Side && f.Moves.Any(m => m.Type == ElementType.Volt));

    /// <summary>Heads for the nearest enemy, unless one is already in range and only AP is missing.</summary>
    static CombatCommand? Approach(CombatState state, Unit unit)
    {
        if (unit.Moves.Any(m => !m.Heal && CombatQueries.Targets(state, unit, m).Count > 0)) return null;
        var foes = state.Units.Where(f => f.Hp > 0 && f.Side != unit.Side).ToArray();
        Step? goal = null;
        foreach (var step in CombatQueries.ReachableInOrder(state, unit, int.MaxValue))
        {
            if (foes.Any(f => CombatQueries.Dist(f, step.Position) == 1) && (goal is null || step.Cost < goal.Cost))
                goal = step;
        }
        while (goal is not null && (goal.Cost > unit.Ap || (goal.Cost > 0 && Shockable(state, unit, goal.Position))))
            goal = goal.From;
        return goal is { Cost: > 0 } ? new MoveToCommand(goal.X, goal.Y) : null;
    }
}
