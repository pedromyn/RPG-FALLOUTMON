using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

static class TestFight
{
    public static readonly Move Bite = new("Bite", 3, 10, 1, 90);
    public static readonly Func<double> Hit = () => 0.5;
    public static readonly Func<double> Miss = () => 0.99;

    public static Move Bolt(ElementType? type = null, int range = 6, int acc = 90) =>
        new("Bolt", 3, 10, range, acc, type);

    public static Placement At(
        int x, int y, Side side,
        ElementType? type = null,
        int hp = 40, int ap = 8, int atk = 10, int def = 10,
        int? spd = null, IReadOnlyList<Move>? moves = null, bool leader = false) =>
        new(new Species("dummy", "Dummy", type, hp, ap, atk, def, spd ?? (side == Side.Player ? 9 : 5), moves ?? [Bite], leader), side, x, y);

    public static CombatState Fight(string[] rows, params Placement[] placed) =>
        CombatEngine.CreateBattle(rows, placed);

    public static CombatState Apply(CombatState state, CombatCommand command, Func<double>? rng = null) =>
        CombatEngine.Apply(state, command, rng).State;

    public static int? CostTo(CombatState state, int x, int y) =>
        CombatQueries.Reachable(state, state.Active).TryGetValue(state.Index(x, y), out var step) ? step.Cost : null;

    public static string[] Cells(IEnumerable<Pos> ps) =>
        ps.Select(p => $"{p.X},{p.Y}").OrderBy(s => s).ToArray();

    public static CombatState SnapshotClone(CombatState state) =>
        state with
        {
            Tiles = state.Tiles.ToArray(),
            Units = state.Units.ToArray(),
            Order = state.Order.ToArray(),
        };

    public static void AssertUnchanged(CombatState before, CombatState after)
    {
        Assert.Equal(before.Width, after.Width);
        Assert.Equal(before.Height, after.Height);
        Assert.Equal(before.Turn, after.Turn);
        Assert.Equal(before.Round, after.Round);
        Assert.Equal(before.Winner, after.Winner);
        Assert.Equal(before.Order, after.Order);
        Assert.Equal(before.Tiles, after.Tiles);
        Assert.Equal(before.Units, after.Units);
    }
}
