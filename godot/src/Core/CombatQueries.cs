namespace Falloutmon.Core;

/// <summary>Read-only combat queries. Preview is the only hit-chance and damage calculator.</summary>
public static class CombatQueries
{
    public const int FireDamage = 6;
    public const int FireRounds = 2;
    public const int GrassCover = 25;

    public static readonly IReadOnlyDictionary<char, Terrain> Legend = new Dictionary<char, Terrain>
    {
        ['.'] = Terrain.Grass,
        [','] = Terrain.Path,
        ['"'] = Terrain.Tall,
        ['~'] = Terrain.Water,
        ['T'] = Terrain.Tree,
        ['R'] = Terrain.Ruin,
    };

    public static int Dist(Pos p, Pos q) => Math.Abs(p.X - q.X) + Math.Abs(p.Y - q.Y);

    public static int Dist(Unit p, Pos q) => Dist(p.Position, q);

    public static bool Same(Pos p, Pos q) => p.X == q.X && p.Y == q.Y;

    public static bool Solid(Tile tile) => tile.Terrain is Terrain.Tree or Terrain.Ruin;

    /// <summary>JavaScript <c>Math.round</c>: halves go toward +infinity.</summary>
    public static int JsRound(double n) => (int)Math.Floor(n + 0.5);

    public static double TypeMult(ElementType? attack, ElementType? defend)
    {
        if (attack is null || defend is null) return 1;
        if (CombatData.Strong[attack.Value].Contains(defend.Value)) return 1.5;
        if (CombatData.Strong[defend.Value].Contains(attack.Value)) return 0.5;
        return 1;
    }

    public static IReadOnlyList<Pos> Neighbours(CombatState state, Pos p)
    {
        Pos[] raw = [new(p.X + 1, p.Y), new(p.X - 1, p.Y), new(p.X, p.Y + 1), new(p.X, p.Y - 1)];
        return raw.Where(n => state.InBounds(n.X, n.Y)).ToArray();
    }

    /// <summary>Every tile the unit can walk to, keyed by y * w + x. Fire can be a destination but never a shortcut.</summary>
    public static IReadOnlyDictionary<int, Step> Reachable(CombatState state, Unit unit, int? budget = null)
    {
        var seen = new Dictionary<int, Step>();
        foreach (var step in ReachableInOrder(state, unit, budget))
            seen[state.Index(step.X, step.Y)] = step;
        return seen;
    }

    /// <summary>Reachable tiles in discovery order, matching the TypeScript Map insertion order.</summary>
    public static IReadOnlyList<Step> ReachableInOrder(CombatState state, Unit unit, int? budget = null)
    {
        var limit = budget ?? unit.Ap;
        var start = new Step(unit.X, unit.Y, 0, null);
        var seen = new Dictionary<int, Step> { [state.Index(unit.X, unit.Y)] = start };
        var order = new List<Step> { start };
        var open = new List<Step> { start };
        while (open.Count > 0)
        {
            var best = 0;
            for (var i = 1; i < open.Count; i++)
                if (open[i].Cost < open[best].Cost) best = i;
            var s = open[best];
            open.RemoveAt(best);
            var current = seen[state.Index(s.X, s.Y)];
            if (current.Cost != s.Cost || !SameFrom(current.From, s.From)) continue;
            if ((s.X != start.X || s.Y != start.Y) && state.TileAt(s.X, s.Y).Fire > 0 && unit.Type != ElementType.Ember)
                continue;
            foreach (var n in Neighbours(state, s.Position))
            {
                var tile = state.TileAt(n.X, n.Y);
                if (Solid(tile) || state.UnitAt(n.X, n.Y) is not null) continue;
                var cost = s.Cost + (tile.Terrain == Terrain.Water && unit.Type != ElementType.Tide ? 2 : 1);
                var key = state.Index(n.X, n.Y);
                if (cost > limit || cost >= (seen.TryGetValue(key, out var prev) ? prev.Cost : int.MaxValue)) continue;
                var step = new Step(n.X, n.Y, cost, s);
                if (seen.ContainsKey(key))
                {
                    var idx = order.FindIndex(o => o.X == n.X && o.Y == n.Y);
                    if (idx >= 0) order[idx] = step;
                }
                else order.Add(step);
                seen[key] = step;
                open.Add(step);
            }
        }
        return order;
    }

    static bool SameFrom(Step? a, Step? b) =>
        a is null ? b is null : b is not null && a.X == b.X && a.Y == b.Y && a.Cost == b.Cost;

    public static IReadOnlyList<Step> PathTo(Step step)
    {
        var path = new List<Step>();
        for (var s = step; s?.From is not null; s = s.From) path.Insert(0, s);
        return path;
    }

    static bool ClearLine(CombatState state, Pos p, Pos q)
    {
        var n = Math.Max(Math.Abs(q.X - p.X), Math.Abs(q.Y - p.Y));
        for (var i = 1; i < n; i++)
        {
            var x = JsRound(p.X + (q.X - p.X) * i / (double)n);
            var y = JsRound(p.Y + (q.Y - p.Y) * i / (double)n);
            if (Solid(state.TileAt(x, y))) return false;
        }
        return true;
    }

    // Rounding can differ by direction, so either way counts: if I can shoot you, you can shoot me.
    public static bool HasLos(CombatState state, Pos p, Pos q) => ClearLine(state, p, q) || ClearLine(state, q, p);

    /// <summary>Tiles the unit may aim a move at, optionally as if it stood somewhere else.</summary>
    public static IReadOnlyList<Pos> Targets(CombatState state, Unit unit, Move move, Pos? from = null)
    {
        var origin = from ?? unit.Position;
        var output = new List<Pos>();
        for (var y = 0; y < state.Height; y++)
        for (var x = 0; x < state.Width; x++)
        {
            var p = new Pos(x, y);
            if (Dist(origin, p) > move.Range || !HasLos(state, origin, p)) continue;
            var tile = state.TileAt(x, y);
            var there = Same(origin, p) ? unit : state.UnitAt(x, y);
            var who = there is not null && there.Id == unit.Id && !Same(origin, p) ? null : there;
            var ok = move.Heal
                ? who?.Side == unit.Side
                : who is not null
                    ? who.Side != unit.Side
                    : (move.Type == ElementType.Ember && tile.Terrain == Terrain.Tall && tile.Fire == 0)
                      || (move.Type == ElementType.Tide && tile.Fire > 0)
                      || (move.Type == ElementType.Volt && Pool(state, p).Any(q =>
                      {
                          var v = state.UnitAt(q.X, q.Y);
                          return v is not null && v.Side != unit.Side;
                      }));
            if (ok) output.Add(p);
        }
        return output;
    }

    /// <summary>The connected body of water containing a tile; empty on dry land.</summary>
    public static IReadOnlyList<Pos> Pool(CombatState state, Pos p)
    {
        if (state.TileAt(p.X, p.Y).Terrain != Terrain.Water) return [];
        var output = new List<Pos> { p };
        for (var i = 0; i < output.Count; i++)
        {
            foreach (var n in Neighbours(state, output[i]))
            {
                if (state.TileAt(n.X, n.Y).Terrain == Terrain.Water && output.All(o => !Same(o, n)))
                    output.Add(n);
            }
        }
        return output;
    }

    /// <summary>Who a move would affect, with hit chance and average damage. Used by the screen, the AI and Attack.</summary>
    public static IReadOnlyList<HitPreview> Preview(CombatState state, Unit unit, Move move, int x, int y, Pos? from = null)
    {
        var origin = from ?? unit.Position;
        var p = new Pos(x, y);
        if (move.Heal)
        {
            var target = Same(p, origin) ? unit : state.UnitAt(x, y)
                ?? throw new InvalidOperationException($"No ally to heal at {x},{y}");
            return [new HitPreview(target.Id, 100, -Math.Min(move.Power, target.MaxHp - target.Hp), 1)];
        }

        HitPreview Hit(Unit target, double share, int chance)
        {
            var mult = TypeMult(move.Type, target.Type);
            var dmg = Math.Max(1, JsRound(move.Power * unit.Atk / (double)target.Def * mult * share));
            return new HitPreview(target.Id, chance, dmg, mult);
        }

        var direct = state.UnitAt(x, y);
        var output = new List<HitPreview>();
        if (direct is not null && direct.Id != unit.Id)
        {
            var cover = state.TileAt(x, y).Terrain == Terrain.Tall && Dist(origin, p) > 1 ? GrassCover : 0;
            output.Add(Hit(direct, 1, move.Acc - cover));
        }
        if (move.Type == ElementType.Volt)
        {
            foreach (var q in Pool(state, p))
            {
                var wet = state.UnitAt(q.X, q.Y);
                if (wet is not null && wet.Id != unit.Id && wet.Id != direct?.Id)
                    output.Add(Hit(wet, 0.5, 100));
            }
        }
        return output;
    }

    public static Telegraph Describe(CombatState state, Pos? cursor, Move? aiming)
    {
        if (state.Winner is not null)
            return new Telegraph("The fight is over.", 0, [], [], [], []);

        var unit = state.Active;
        if (unit.Side == Side.Foe)
            return new Telegraph($"{unit.Name} is acting.", 0, [], [], [], []);

        if (aiming is not null)
        {
            var legal = Targets(state, unit, aiming);
            if (cursor is { } c && legal.Any(p => Same(p, c)))
            {
                var hits = Preview(state, unit, aiming, c.X, c.Y);
                var notes = new List<string>();
                foreach (var hit in hits)
                {
                    var target = state.UnitById(hit.UnitId);
                    notes.Add(aiming.Heal
                        ? $"{target.Name}: heals {-hit.Dmg} HP."
                        : $"{target.Name}{(target.Side == Side.Player ? " (your side!)" : "")}: {hit.Chance}% to hit, about {hit.Dmg} damage{(hit.Mult > 1 ? ", strong" : hit.Mult < 1 ? ", weak" : "")}.");
                }
                var tile = state.TileAt(c.X, c.Y);
                if (aiming.Type == ElementType.Ember && tile.Terrain == Terrain.Tall && tile.Fire == 0)
                    notes.Add("Sets the grass on fire.");
                if (aiming.Type == ElementType.Tide && tile.Fire > 0)
                    notes.Add("Puts the fire out.");
                if (aiming.Type == ElementType.Volt && tile.Terrain == Terrain.Water)
                    notes.Add("Volt moves conduct through this water.");
                return new Telegraph(string.Join(" ", notes), aiming.Ap, hits, [], legal, [], InRange(state, unit, aiming));
            }
            var prompt = legal.Count > 0
                ? $"{aiming.Name}: choose a {(aiming.Heal ? "green" : "red")} tile."
                : $"{aiming.Name}: nothing in range. Move closer or pick another move.";
            return new Telegraph(prompt, aiming.Ap, [], [], legal, [], InRange(state, unit, aiming));
        }

        var reach = Reachable(state, unit);
        var walkable = reach.Values.Where(s => s.Cost > 0).Select(s => s.Position).ToArray();
        if (cursor is { } hover)
        {
            var there = state.UnitAt(hover.X, hover.Y);
            if (there is not null && there.Id != unit.Id)
            {
                var weak = there.Type is { } type
                    ? $" {type} type, weak to {string.Join(" and ", CombatData.Types.Where(t => CombatData.Strong[t].Contains(type)))}."
                    : "";
                return new Telegraph($"{there.Name}: {there.Hp}/{there.MaxHp} HP.{weak}", 0, [], walkable, [], []);
            }

            if (state.InBounds(hover.X, hover.Y))
            {
                if (reach.TryGetValue(state.Index(hover.X, hover.Y), out var step) && step.Cost > 0)
                {
                    var tile = state.TileAt(step.X, step.Y);
                    var note = tile.Fire > 0 && unit.Type != ElementType.Ember ? " This tile is burning!"
                        : tile.Terrain == Terrain.Tall ? " Cover from ranged attacks."
                        : tile.Terrain == Terrain.Water ? " Volt moves conduct here."
                        : "";
                    return new Telegraph(
                        $"Walk here for {step.Cost} AP.{note}",
                        step.Cost,
                        [],
                        walkable,
                        [],
                        PathTo(step).Select(s => s.Position).ToArray());
                }
            }
        }

        var whoTurn = unit.Leader ? "Your" : $"{unit.Name}'s";
        return new Telegraph($"{whoTurn} turn. Click a blue tile to walk, or pick a move.", 0, [], walkable, [], []);
    }

    public static HudSnapshot Hud(CombatState state, Pos? cursor, Move? aiming)
    {
        var telegraph = Describe(state, cursor, aiming);
        var unit = state.Winner is null ? state.Active : state.Units[0];
        var order = state.Order.Skip(state.Turn).Concat(state.Order.Take(state.Turn))
            .Where(id => state.UnitById(id).Hp > 0).ToArray();
        return new HudSnapshot(state.Round, order, unit.Id, unit.Hp, unit.MaxHp, unit.Ap, unit.MaxAp, telegraph.ApCost, telegraph.Text, telegraph,
            state, aiming, Inspected(state, unit, cursor, telegraph));
    }

    /// <summary>The unit the player is asking about: the one under the cursor, else the first one a move would hit.</summary>
    static Unit? Inspected(CombatState state, Unit active, Pos? cursor, Telegraph telegraph)
    {
        if (state.Winner is not null) return null;
        if (cursor is { } c && state.UnitAt(c.X, c.Y) is { } there && there.Id != active.Id) return there;
        return telegraph.Hits.Count > 0 ? state.UnitById(telegraph.Hits[0].UnitId) : null;
    }

    /// <summary>Every tile within a move's range, legal target or not. Drawn as the range ring.</summary>
    static IReadOnlyList<Pos> InRange(CombatState state, Unit unit, Move move)
    {
        var tiles = new List<Pos>();
        for (var y = 0; y < state.Height; y++)
        for (var x = 0; x < state.Width; x++)
        {
            var p = new Pos(x, y);
            if (Dist(unit.Position, p) <= move.Range) tiles.Add(p);
        }
        return tiles;
    }
}

public sealed record Telegraph(
    string Text,
    int ApCost,
    IReadOnlyList<HitPreview> Hits,
    IReadOnlyList<Pos> Reachable,
    IReadOnlyList<Pos> Targets,
    IReadOnlyList<Pos> Path,
    IReadOnlyList<Pos>? Range = null);
