namespace Falloutmon.Core;

/// <summary>Pure combat reducer. Input snapshots are never mutated.</summary>
public static class CombatEngine
{
    public static CombatState CreateBattle(IReadOnlyList<string> rows, IReadOnlyList<Placement> placed)
    {
        if (rows.Count == 0) throw new ArgumentException("Map is empty.", nameof(rows));
        var width = rows[0].Length;
        if (width == 0 || rows.Any(r => r.Length != width))
            throw new ArgumentException("Map rows must be non-empty and the same length.", nameof(rows));

        var tiles = new Tile[width * rows.Count];
        var i = 0;
        foreach (var row in rows)
        foreach (var c in row)
        {
            if (!CombatQueries.Legend.TryGetValue(c, out var terrain))
                throw new ArgumentException($"Unknown map letter '{c}'.", nameof(rows));
            tiles[i++] = new Tile(terrain, 0);
        }

        var occupied = new HashSet<int>();
        var units = new Unit[placed.Count];
        for (var id = 0; id < placed.Count; id++)
        {
            var p = placed[id];
            if (p.X < 0 || p.Y < 0 || p.X >= width || p.Y >= rows.Count)
                throw new ArgumentException($"{p.Species.Name} is placed off the map.", nameof(placed));
            var key = p.Y * width + p.X;
            var tile = tiles[key];
            if (CombatQueries.Solid(tile))
                throw new ArgumentException($"{p.Species.Name} cannot stand on {tile.Terrain}.", nameof(placed));
            if (!occupied.Add(key))
                throw new ArgumentException($"Two units share tile {p.X},{p.Y}.", nameof(placed));
            var s = p.Species;
            units[id] = new Unit(id, s.Key, s.Name, s.Type, s.Hp, s.Hp, s.Ap, s.Ap, s.Atk, s.Def, s.Spd, s.Moves, s.Leader, p.Side, p.X, p.Y);
        }

        var state = new CombatState(width, rows.Count, tiles, units, [], 0, 1, null);
        return SortOrder(state);
    }

    public static CombatResult Apply(CombatState state, CombatCommand command, Func<double>? rng = null)
    {
        rng ??= Random.Shared.NextDouble;
        return command switch
        {
            MoveToCommand move => MoveTo(state, move.X, move.Y),
            AttackCommand attack => Attack(state, attack.MoveName, attack.X, attack.Y, rng),
            EndTurnCommand => EndTurn(state),
            _ => throw new ArgumentOutOfRangeException(nameof(command), command, "Unknown combat command."),
        };
    }

    public static CombatResult MoveTo(CombatState state, int x, int y)
    {
        var unit = state.Active;
        if (state.Winner is not null || !state.InBounds(x, y))
            throw new InvalidOperationException($"{unit.Name} cannot reach {x},{y}");
        var reach = CombatQueries.Reachable(state, unit);
        if (!reach.TryGetValue(state.Index(x, y), out var goal))
            throw new InvalidOperationException($"{unit.Name} cannot reach {x},{y}");

        var events = new List<CombatEvent>();
        foreach (var step in CombatQueries.PathTo(goal))
        {
            unit = unit with { X = step.X, Y = step.Y };
            state = state.ReplaceUnit(unit);
            events.Add(new StepEvent(unit.Id, step.X, step.Y));
            state = Burn(state, unit, events);
            unit = state.UnitById(unit.Id);
        }

        unit = unit with { Ap = unit.Ap - goal.Cost };
        state = state.ReplaceUnit(unit);
        if (unit.Hp > 0) return new CombatResult(state, events);
        var ended = EndTurn(state);
        events.AddRange(ended.Events);
        return new CombatResult(ended.State, events);
    }

    public static CombatResult Attack(CombatState state, string moveName, int x, int y, Func<double>? rng = null)
    {
        rng ??= Random.Shared.NextDouble;
        var unit = state.Active;
        var move = unit.Moves.FirstOrDefault(m => m.Name == moveName)
            ?? throw new InvalidOperationException($"{unit.Name} cannot use {moveName} on {x},{y}");
        if (state.Winner is not null || unit.Ap < move.Ap || CombatQueries.Targets(state, unit, move).All(p => p.X != x || p.Y != y))
            throw new InvalidOperationException($"{unit.Name} cannot use {move.Name} on {x},{y}");

        unit = unit with { Ap = unit.Ap - move.Ap };
        state = state.ReplaceUnit(unit);
        var events = new List<CombatEvent> { new AttackEvent(unit.Id, move, x, y) };

        foreach (var hit in CombatQueries.Preview(state, unit, move, x, y))
        {
            var target = state.UnitById(hit.UnitId);
            if (move.Heal)
            {
                target = target with { Hp = target.Hp - hit.Dmg };
                state = state.ReplaceUnit(target);
                events.Add(new HealEvent(target.Id, -hit.Dmg, target.Hp));
            }
            else if (rng() * 100 < hit.Chance)
            {
                var rolled = Math.Max(1, CombatQueries.JsRound(hit.Dmg * (0.9 + rng() * 0.2)));
                state = Hurt(state, target.Id, rolled, hit.Mult, events);
            }
            else events.Add(new MissEvent(target.Id));
        }

        var tile = state.TileAt(x, y);
        if (move.Type == ElementType.Ember && tile.Terrain == Terrain.Tall && tile.Fire == 0)
        {
            state = state.ReplaceTile(x, y, tile with { Fire = CombatQueries.FireRounds });
            events.Add(new TileEvent(x, y));
        }
        tile = state.TileAt(x, y);
        if (move.Type == ElementType.Tide && tile.Fire > 0)
        {
            state = state.ReplaceTile(x, y, tile with { Fire = 0 });
            events.Add(new TileEvent(x, y));
        }
        return new CombatResult(state, events);
    }

    public static CombatResult EndTurn(CombatState state)
    {
        var events = new List<CombatEvent>();
        while (state.Winner is null)
        {
            var turn = state.Turn + 1;
            if (turn >= state.Order.Count)
            {
                state = state with { Round = state.Round + 1, Turn = 0 };
                events.Add(new RoundEvent(state.Round));
                state = SpreadFire(state, events);
                state = SortOrder(state);
                turn = 0;
            }
            state = state with { Turn = turn };
            var unit = state.Active;
            if (unit.Hp <= 0) continue;
            unit = unit with { Ap = unit.MaxAp };
            state = state.ReplaceUnit(unit);
            events.Add(new TurnEvent(unit.Id));
            state = Burn(state, unit, events);
            unit = state.UnitById(unit.Id);
            if (unit.Hp > 0) break;
        }
        return new CombatResult(state, events);
    }

    static CombatState SortOrder(CombatState state)
    {
        var order = state.Units.Where(u => u.Hp > 0).OrderByDescending(u => u.Spd).Select(u => u.Id).ToArray();
        return state with { Order = order };
    }

    static CombatState Hurt(CombatState state, int id, int dmg, double mult, List<CombatEvent> events)
    {
        if (state.Winner is not null) return state;
        var unit = state.UnitById(id);
        unit = unit with { Hp = Math.Max(0, unit.Hp - dmg) };
        state = state.ReplaceUnit(unit);
        events.Add(new HitEvent(unit.Id, dmg, unit.Hp, mult));
        if (unit.Hp > 0) return state;
        events.Add(new FaintEvent(unit.Id));
        var standing = (Side side) => state.Units.Any(o => o.Side == side && o.Hp > 0);
        Side? winner = null;
        if ((unit.Leader && unit.Side == Side.Player) || !standing(Side.Player)) winner = Side.Foe;
        else if (!standing(Side.Foe)) winner = Side.Player;
        if (winner is { } w)
        {
            state = state with { Winner = w };
            events.Add(new EndEvent(w));
        }
        return state;
    }

    static CombatState Burn(CombatState state, Unit unit, List<CombatEvent> events)
    {
        if (state.TileAt(unit.X, unit.Y).Fire > 0 && unit.Type != ElementType.Ember)
            return Hurt(state, unit.Id, CombatQueries.FireDamage, 1, events);
        return state;
    }

    static CombatState SpreadFire(CombatState state, List<CombatEvent> events)
    {
        var burning = new List<Pos>();
        for (var i = 0; i < state.Tiles.Count; i++)
        {
            if (state.Tiles[i].Fire > 0)
                burning.Add(new Pos(i % state.Width, i / state.Width));
        }
        foreach (var p in burning)
        {
            foreach (var n in CombatQueries.Neighbours(state, p))
            {
                var tile = state.TileAt(n.X, n.Y);
                if (tile.Terrain == Terrain.Tall && tile.Fire == 0)
                {
                    state = state.ReplaceTile(n.X, n.Y, tile with { Fire = CombatQueries.FireRounds });
                    events.Add(new TileEvent(n.X, n.Y));
                }
            }
        }
        foreach (var p in burning)
        {
            var tile = state.TileAt(p.X, p.Y);
            var fire = tile.Fire - 1;
            if (fire == 0)
            {
                state = state.ReplaceTile(p.X, p.Y, new Tile(Terrain.Ash, 0));
                events.Add(new TileEvent(p.X, p.Y));
            }
            else state = state.ReplaceTile(p.X, p.Y, tile with { Fire = fire });
        }
        return state;
    }
}
