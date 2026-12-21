using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

public class CombatRulesTests
{
    static readonly Move Bite = new("Bite", 3, 10, 1, 90);
    static Move Bolt(ElementType? type = null) => new("Bolt", 3, 10, 6, 90, type);
    static readonly Func<double> Hit = () => 0.5;
    static readonly Func<double> Miss = () => 0.99;

    static Placement At(int x, int y, Side side, ElementType? type = null, int hp = 40, int ap = 8, int atk = 10, int def = 10, int? spd = null, IReadOnlyList<Move>? moves = null, bool leader = false) =>
        new(new Species("dummy", "Dummy", type, hp, ap, atk, def, spd ?? (side == Side.Player ? 9 : 5), moves ?? [Bite], leader), side, x, y);

    static CombatState Fight(string[] rows, params Placement[] placed) => CombatEngine.CreateBattle(rows, placed);

    static int? CostTo(CombatState state, int x, int y) =>
        CombatQueries.Reachable(state, state.Active).TryGetValue(state.Index(x, y), out var step) ? step.Cost : null;

    static string[] Cells(IEnumerable<Pos> ps) => ps.Select(p => $"{p.X},{p.Y}").OrderBy(s => s).ToArray();

    static CombatState Apply(CombatState state, CombatCommand command, Func<double>? rng = null) =>
        CombatEngine.Apply(state, command, rng).State;

    [Fact]
    public void FastestUnitActsFirst()
    {
        var state = Fight(["...."], At(0, 0, Side.Player, spd: 2), At(3, 0, Side.Foe, spd: 7));
        Assert.Equal(Side.Foe, state.Active.Side);
    }

    [Fact]
    public void NewRoundStartsWithFullApAfterEveryoneActs()
    {
        var state = Fight(["...."], At(0, 0, Side.Player), At(3, 0, Side.Foe));
        state = Apply(state, new MoveToCommand(1, 0));
        state = Apply(state, EndTurnCommand.Instance);
        Assert.Equal(1, state.Round);
        state = Apply(state, EndTurnCommand.Instance);
        Assert.Equal(2, state.Round);
        Assert.Equal(Side.Player, state.Active.Side);
        Assert.Equal(8, state.Active.Ap);
    }

    [Fact]
    public void FaintedUnitsAreSkipped()
    {
        var state = Fight(["....."], At(0, 0, Side.Player), At(1, 0, Side.Foe, hp: 1), At(4, 0, Side.Foe, spd: 1));
        state = Apply(state, new AttackCommand("Bite", 1, 0), Hit);
        state = Apply(state, EndTurnCommand.Instance);
        Assert.Equal(4, state.Active.X);
    }

    [Fact]
    public void LandCostsOneApAndWaterCostsTwo()
    {
        var state = Fight([".~.."], At(0, 0, Side.Player), At(3, 0, Side.Foe));
        Assert.Equal(2, CostTo(state, 1, 0));
        Assert.Equal(3, CostTo(state, 2, 0));
    }

    [Fact]
    public void TideCreaturesSwimForOneAp()
    {
        var state = Fight([".~.."], At(0, 0, Side.Player, ElementType.Tide), At(3, 0, Side.Foe));
        Assert.Equal(1, CostTo(state, 1, 0));
    }

    [Fact]
    public void WalksAroundTreesRuinsAndUnits()
    {
        var state = Fight([".T..", "...."], At(0, 0, Side.Player), At(3, 0, Side.Foe));
        Assert.Null(CostTo(state, 1, 0));
        Assert.Equal(4, CostTo(state, 2, 0));
        Assert.Null(CostTo(state, 3, 0));
    }

    [Fact]
    public void CannotGoFurtherThanApAllows()
    {
        var state = Fight(["......"], At(0, 0, Side.Player, ap: 2), At(5, 0, Side.Foe));
        Assert.Equal(2, CostTo(state, 2, 0));
        Assert.Null(CostTo(state, 3, 0));
        Assert.Throws<InvalidOperationException>(() => CombatEngine.MoveTo(state, 3, 0));
    }

    [Fact]
    public void MoveSpendsAp()
    {
        var state = Fight(["......"], At(0, 0, Side.Player), At(5, 0, Side.Foe));
        state = Apply(state, new MoveToCommand(3, 0));
        Assert.Equal(3, state.Active.X);
        Assert.Equal(5, state.Active.Ap);
    }

    [Fact]
    public void EveryTypeIsStrongAgainstTwoAndWeakAgainstTwo()
    {
        foreach (var t in CombatData.Types)
        {
            Assert.Equal(2, CombatData.Types.Count(o => CombatQueries.TypeMult(t, o) == 1.5));
            Assert.Equal(2, CombatData.Types.Count(o => CombatQueries.TypeMult(t, o) == 0.5));
        }
        Assert.Equal(1.5, CombatQueries.TypeMult(ElementType.Tide, ElementType.Ember));
        Assert.Equal(0.5, CombatQueries.TypeMult(ElementType.Ember, ElementType.Tide));
        Assert.Equal(1, CombatQueries.TypeMult(ElementType.Ember, null));
    }

    [Fact]
    public void DamageScalesWithPowerAttackDefenceAndType()
    {
        var state = Fight([".."], At(0, 0, Side.Player, atk: 12, moves: [Bolt(ElementType.Tide)]), At(1, 0, Side.Foe, ElementType.Ember, def: 9));
        state = Apply(state, new AttackCommand("Bolt", 1, 0), Hit);
        Assert.Equal(20, state.Units[1].Hp); // 10 * 12/9 * 1.5
        Assert.Equal(5, state.Active.Ap);
    }

    [Fact]
    public void MissCostsApButDoesNoDamage()
    {
        var state = Fight([".."], At(0, 0, Side.Player), At(1, 0, Side.Foe));
        state = Apply(state, new AttackCommand("Bite", 1, 0), Miss);
        Assert.Equal(40, state.Units[1].Hp);
        Assert.Equal(5, state.Active.Ap);
    }

    [Fact]
    public void AttackNeedsEnoughAp()
    {
        var state = Fight([".."], At(0, 0, Side.Player, ap: 2), At(1, 0, Side.Foe));
        Assert.Throws<InvalidOperationException>(() => CombatEngine.Attack(state, "Bite", 1, 0, Hit));
    }

    [Fact]
    public void TreesAndRuinsBlockLineOfFireBothWays()
    {
        var state = Fight(["..R..", "....."], At(0, 0, Side.Player, moves: [Bolt()]), At(4, 0, Side.Foe));
        Assert.False(CombatQueries.HasLos(state, new Pos(0, 0), new Pos(4, 0)));
        Assert.False(CombatQueries.HasLos(state, new Pos(4, 0), new Pos(0, 0)));
        Assert.True(CombatQueries.HasLos(state, new Pos(0, 1), new Pos(4, 1)));
        Assert.Empty(CombatQueries.Targets(state, state.Active, state.Active.Moves[0]));
    }

    [Fact]
    public void PlainAttacksTargetOnlyFoesInRange()
    {
        var state = Fight(["...."], At(1, 0, Side.Player), At(0, 0, Side.Player, spd: 1), At(2, 0, Side.Foe), At(3, 0, Side.Foe));
        Assert.Equal(["2,0"], Cells(CombatQueries.Targets(state, state.Active, Bite)));
    }

    [Fact]
    public void HealingTargetsSelfAndAlliesAndNeverExceedsMaxHp()
    {
        var heal = new Move("Patch", 2, 15, 1, 100, Heal: true);
        var state = Fight(["..."], At(0, 0, Side.Player, moves: [heal]), At(1, 0, Side.Player, spd: 1), At(2, 0, Side.Foe));
        state = state.ReplaceUnit(state.Units[1] with { Hp = 30 });
        Assert.Equal(["0,0", "1,0"], Cells(CombatQueries.Targets(state, state.Active, heal)));
        state = Apply(state, new AttackCommand("Patch", 1, 0), Hit);
        Assert.Equal(40, state.Units[1].Hp);
    }

    [Fact]
    public void TallGrassMakesRangedAttacksLessAccurateButNotAdjacentOnes()
    {
        var state = Fight(["...\"\""], At(2, 0, Side.Player, moves: [Bolt()]), At(3, 0, Side.Foe), At(4, 0, Side.Foe));
        var move = state.Active.Moves[0];
        Assert.Equal(90, CombatQueries.Preview(state, state.Active, move, 3, 0)[0].Chance);
        Assert.Equal(65, CombatQueries.Preview(state, state.Active, move, 4, 0)[0].Chance);
    }

    [Fact]
    public void EmberAttacksCanTargetEmptyTallGrassAndSetItAlight()
    {
        var state = Fight(["..\".", ], At(0, 0, Side.Player, moves: [Bolt(ElementType.Ember)]), At(3, 0, Side.Foe));
        Assert.Equal(["2,0", "3,0"], Cells(CombatQueries.Targets(state, state.Active, state.Active.Moves[0])));
        state = Apply(state, new AttackCommand("Bolt", 2, 0), Hit);
        Assert.True(state.TileAt(2, 0).Fire > 0);
    }

    [Fact]
    public void FireSpreadsThroughTallGrassEachRoundThenLeavesAsh()
    {
        var state = Fight(["..\"\"\"."], At(0, 0, Side.Player, moves: [Bolt(ElementType.Ember)]), At(5, 0, Side.Foe));
        string[] Row() => new[] { 2, 3, 4 }.Select(x => state.TileAt(x, 0).Fire > 0 ? "fire" : state.TileAt(x, 0).Terrain.ToString().ToLowerInvariant()).ToArray();
        void Round() { state = Apply(state, EndTurnCommand.Instance); state = Apply(state, EndTurnCommand.Instance); }
        state = Apply(state, new AttackCommand("Bolt", 2, 0), Hit);
        Round();
        Assert.Equal(["fire", "fire", "tall"], Row());
        Round();
        Assert.Equal(["ash", "fire", "fire"], Row());
        Round(); Round();
        Assert.Equal(["ash", "ash", "ash"], Row());
    }

    [Fact]
    public void FireHurtsOnEnteringAndAtTurnStartExceptEmber()
    {
        (int Entered, int After) Run(ElementType? type)
        {
            var state = Fight([".\".."], At(0, 0, Side.Player, type), At(3, 0, Side.Foe));
            state = state.ReplaceTile(1, 0, state.TileAt(1, 0) with { Fire = 9 });
            state = Apply(state, new MoveToCommand(1, 0));
            var entered = state.Units[0].Hp;
            state = Apply(state, EndTurnCommand.Instance);
            state = Apply(state, EndTurnCommand.Instance);
            return (entered, state.Units[0].Hp);
        }
        Assert.Equal((34, 28), Run(null));
        Assert.Equal((40, 40), Run(ElementType.Ember));
    }

    [Fact]
    public void RouteNeverLeadsThroughFireOnItsOwn()
    {
        var state = Fight([".\".."], At(0, 0, Side.Player), At(3, 0, Side.Foe));
        state = state.ReplaceTile(1, 0, state.TileAt(1, 0) with { Fire = 2 });
        Assert.Equal(1, CostTo(state, 1, 0));
        Assert.Null(CostTo(state, 2, 0));
    }

    [Fact]
    public void TideAttacksPutFiresOut()
    {
        var state = Fight(["..\".", ], At(0, 0, Side.Player, moves: [Bolt(ElementType.Tide)]), At(3, 0, Side.Foe));
        state = state.ReplaceTile(2, 0, state.TileAt(2, 0) with { Fire = 2 });
        state = Apply(state, new AttackCommand("Bolt", 2, 0), Hit);
        Assert.Equal(0, state.TileAt(2, 0).Fire);
    }

    [Fact]
    public void VoltAttacksConductToEveryoneElseInTheSameWaterAtHalfDamage()
    {
        var state = Fight([".~~~.~"],
            At(0, 0, Side.Player, moves: [Bolt(ElementType.Volt)]),
            At(1, 0, Side.Player, spd: 1),
            At(3, 0, Side.Foe),
            At(5, 0, Side.Foe));
        state = Apply(state, new AttackCommand("Bolt", 3, 0), Hit);
        Assert.Equal([40, 35, 30, 40], state.Units.Select(u => u.Hp).ToArray());
    }

    [Fact]
    public void PlayerWinsWhenEveryFoeIsDown()
    {
        var state = Fight([".."], At(0, 0, Side.Player), At(1, 0, Side.Foe, hp: 5));
        state = Apply(state, new AttackCommand("Bite", 1, 0), Hit);
        Assert.Equal(Side.Player, state.Winner);
    }

    [Fact]
    public void PlayerLosesWhenOwnCharacterFallsEvenWithCreaturesStanding()
    {
        var state = Fight(["..."], At(1, 0, Side.Player, leader: true, hp: 5, spd: 1), At(0, 0, Side.Player, spd: 2), At(2, 0, Side.Foe));
        state = Apply(state, new AttackCommand("Bite", 1, 0), Hit);
        Assert.Equal(Side.Foe, state.Winner);
    }

    [Fact]
    public void CreatureFaintingDoesNotEndTheFight()
    {
        var state = Fight(["..."], At(0, 0, Side.Player, leader: true, spd: 1), At(1, 0, Side.Player, hp: 5, spd: 2), At(2, 0, Side.Foe));
        state = Apply(state, new AttackCommand("Bite", 1, 0), Hit);
        Assert.Equal(0, state.Units[1].Hp);
        Assert.Null(state.Winner);
    }

    [Fact]
    public void BurningToDeathOnOwnTurnPassesTheTurnOn()
    {
        var state = Fight([".\".."], At(0, 0, Side.Player, hp: 3), At(2, 0, Side.Player, spd: 2), At(3, 0, Side.Foe));
        state = state.ReplaceTile(1, 0, state.TileAt(1, 0) with { Fire = 2 });
        state = Apply(state, new MoveToCommand(1, 0));
        Assert.Equal(0, state.Units[0].Hp);
        Assert.Equal(Side.Foe, state.Active.Side);
    }

    [Fact]
    public void ApplyDoesNotMutateThePreviousSnapshot()
    {
        var start = Fight(["......"], At(0, 0, Side.Player), At(5, 0, Side.Foe));
        var next = Apply(start, new MoveToCommand(3, 0));
        Assert.Equal(0, start.Active.X);
        Assert.Equal(8, start.Active.Ap);
        Assert.Equal(3, next.Active.X);
        Assert.Equal(5, next.Active.Ap);
    }
}
