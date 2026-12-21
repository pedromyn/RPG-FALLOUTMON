using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

public class ParityTests
{
    [Fact]
    public void LineOfSightIsBlockedByTreesAndRuinsBothWays()
    {
        var state = TestFight.Fight(["..R..", ".....", "T...."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt()]), TestFight.At(4, 0, Side.Foe));
        Assert.False(CombatQueries.HasLos(state, new Pos(0, 0), new Pos(4, 0)));
        Assert.False(CombatQueries.HasLos(state, new Pos(4, 0), new Pos(0, 0)));
        Assert.True(CombatQueries.HasLos(state, new Pos(0, 1), new Pos(4, 1)));
        Assert.Empty(CombatQueries.Targets(state, state.Active, state.Active.Moves[0]));
    }

    [Fact]
    public void LineOfSightIsSymmetricOnTheDemoMap()
    {
        var state = CombatData.CreateDemoBattle();
        for (var y1 = 0; y1 < state.Height; y1++)
        for (var x1 = 0; x1 < state.Width; x1++)
        for (var y2 = 0; y2 < state.Height; y2++)
        for (var x2 = 0; x2 < state.Width; x2++)
        {
            var a = new Pos(x1, y1);
            var b = new Pos(x2, y2);
            Assert.Equal(CombatQueries.HasLos(state, a, b), CombatQueries.HasLos(state, b, a));
        }
    }

    [Fact]
    public void AdjacentTilesAlwaysHaveLineOfSight()
    {
        var state = TestFight.Fight([".T", "R."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt()]), TestFight.At(1, 1, Side.Foe));
        Assert.True(CombatQueries.HasLos(state, new Pos(0, 0), new Pos(1, 0)));
        Assert.True(CombatQueries.HasLos(state, new Pos(0, 0), new Pos(0, 1)));
        Assert.True(CombatQueries.HasLos(state, new Pos(0, 0), new Pos(1, 1)));
    }

    [Fact]
    public void TallGrassCutsRangedAccuracyByTwentyFiveButNotAdjacentShots()
    {
        var state = TestFight.Fight(["...\"\""], TestFight.At(2, 0, Side.Player, moves: [TestFight.Bolt()]), TestFight.At(3, 0, Side.Foe), TestFight.At(4, 0, Side.Foe));
        var move = state.Active.Moves[0];
        Assert.Equal(90, CombatQueries.Preview(state, state.Active, move, 3, 0)[0].Chance);
        Assert.Equal(65, CombatQueries.Preview(state, state.Active, move, 4, 0)[0].Chance);
        Assert.Equal(CombatQueries.GrassCover, 25);
    }

    [Fact]
    public void AshDoesNotGrantTallGrassCover()
    {
        var state = TestFight.Fight(["...."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt()]), TestFight.At(3, 0, Side.Foe));
        state = state.ReplaceTile(3, 0, new Tile(Terrain.Ash, 0));
        Assert.Equal(90, CombatQueries.Preview(state, state.Active, state.Active.Moves[0], 3, 0)[0].Chance);
    }

    [Fact]
    public void FireLastsTwoRoundsThenBecomesAsh()
    {
        var state = TestFight.Fight(["..\"."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Ember)]), TestFight.At(3, 0, Side.Foe));
        state = TestFight.Apply(state, new AttackCommand("Bolt", 2, 0), TestFight.Hit);
        Assert.Equal(CombatQueries.FireRounds, state.TileAt(2, 0).Fire);
        Assert.Equal(Terrain.Tall, state.TileAt(2, 0).Terrain);

        state = TestFight.Apply(state, EndTurnCommand.Instance);
        state = TestFight.Apply(state, EndTurnCommand.Instance);
        Assert.Equal(1, state.TileAt(2, 0).Fire);
        Assert.Equal(Terrain.Tall, state.TileAt(2, 0).Terrain);

        state = TestFight.Apply(state, EndTurnCommand.Instance);
        state = TestFight.Apply(state, EndTurnCommand.Instance);
        Assert.Equal(0, state.TileAt(2, 0).Fire);
        Assert.Equal(Terrain.Ash, state.TileAt(2, 0).Terrain);
        Assert.Equal(2, CombatQueries.FireRounds);
    }

    [Fact]
    public void FireSpreadsThroughTallGrassEachRoundThenLeavesAsh()
    {
        var state = TestFight.Fight(["..\"\"\"."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Ember)]), TestFight.At(5, 0, Side.Foe));
        string[] Row() => new[] { 2, 3, 4 }.Select(x => state.TileAt(x, 0).Fire > 0 ? "fire" : state.TileAt(x, 0).Terrain.ToString().ToLowerInvariant()).ToArray();
        void Round() { state = TestFight.Apply(state, EndTurnCommand.Instance); state = TestFight.Apply(state, EndTurnCommand.Instance); }
        state = TestFight.Apply(state, new AttackCommand("Bolt", 2, 0), TestFight.Hit);
        Round();
        Assert.Equal(["fire", "fire", "tall"], Row());
        Round();
        Assert.Equal(["ash", "fire", "fire"], Row());
        Round(); Round();
        Assert.Equal(["ash", "ash", "ash"], Row());
    }

    [Fact]
    public void FireDoesNotSpreadOntoPlainGrassOrPath()
    {
        var state = TestFight.Fight([".\".,"], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Ember)]), TestFight.At(3, 0, Side.Foe));
        state = TestFight.Apply(state, new AttackCommand("Bolt", 1, 0), TestFight.Hit);
        state = TestFight.Apply(state, EndTurnCommand.Instance);
        state = TestFight.Apply(state, EndTurnCommand.Instance);
        Assert.Equal(Terrain.Grass, state.TileAt(0, 0).Terrain);
        Assert.Equal(0, state.TileAt(0, 0).Fire);
        Assert.Equal(Terrain.Path, state.TileAt(3, 0).Terrain);
        Assert.Equal(0, state.TileAt(3, 0).Fire);
        Assert.True(state.TileAt(1, 0).Fire > 0 || state.TileAt(1, 0).Terrain == Terrain.Ash);
    }

    [Fact]
    public void WaterCostsTwoApExceptForTide()
    {
        var land = TestFight.Fight([".~.."], TestFight.At(0, 0, Side.Player), TestFight.At(3, 0, Side.Foe));
        Assert.Equal(2, TestFight.CostTo(land, 1, 0));
        Assert.Equal(3, TestFight.CostTo(land, 2, 0));
        land = TestFight.Apply(land, new MoveToCommand(1, 0));
        Assert.Equal(6, land.Active.Ap);

        var tide = TestFight.Fight([".~.."], TestFight.At(0, 0, Side.Player, ElementType.Tide), TestFight.At(3, 0, Side.Foe));
        Assert.Equal(1, TestFight.CostTo(tide, 1, 0));
        tide = TestFight.Apply(tide, new MoveToCommand(1, 0));
        Assert.Equal(7, tide.Active.Ap);
    }

    [Fact]
    public void EmberCreaturesIgnoreFireDamageAndCanWalkThroughFire()
    {
        (int Entered, int After) Run(ElementType? type)
        {
            var state = TestFight.Fight([".\".."], TestFight.At(0, 0, Side.Player, type), TestFight.At(3, 0, Side.Foe));
            state = state.ReplaceTile(1, 0, state.TileAt(1, 0) with { Fire = 9 });
            state = TestFight.Apply(state, new MoveToCommand(1, 0));
            var entered = state.Units[0].Hp;
            state = TestFight.Apply(state, EndTurnCommand.Instance);
            state = TestFight.Apply(state, EndTurnCommand.Instance);
            return (entered, state.Units[0].Hp);
        }
        Assert.Equal((34, 28), Run(null));
        Assert.Equal((40, 40), Run(ElementType.Ember));
        Assert.Equal(6, CombatQueries.FireDamage);

        var ember = TestFight.Fight([".\".."], TestFight.At(0, 0, Side.Player, ElementType.Ember), TestFight.At(3, 0, Side.Foe));
        ember = ember.ReplaceTile(1, 0, ember.TileAt(1, 0) with { Fire = 2 });
        Assert.Equal(1, TestFight.CostTo(ember, 1, 0));
        Assert.Equal(2, TestFight.CostTo(ember, 2, 0));
    }

    [Fact]
    public void VoltConductsAcrossContiguousWaterAtHalfDamage()
    {
        var state = TestFight.Fight([".~~~.~"],
            TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Volt)]),
            TestFight.At(1, 0, Side.Player, spd: 1),
            TestFight.At(3, 0, Side.Foe),
            TestFight.At(5, 0, Side.Foe));
        var preview = CombatQueries.Preview(state, state.Active, state.Active.Moves[0], 3, 0);
        Assert.Equal(2, preview.Count);
        Assert.Equal(2, preview[0].UnitId);
        Assert.Equal(10, preview[0].Dmg);
        Assert.Equal(1, preview[1].UnitId);
        Assert.Equal(5, preview[1].Dmg);
        Assert.Equal(100, preview[1].Chance);

        state = TestFight.Apply(state, new AttackCommand("Bolt", 3, 0), TestFight.Hit);
        Assert.Equal([40, 35, 30, 40], state.Units.Select(u => u.Hp).ToArray());
    }

    [Fact]
    public void VoltDoesNotJumpAcrossADryGapBetweenPools()
    {
        var state = TestFight.Fight([".~~.~~"],
            TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Volt)]),
            TestFight.At(2, 0, Side.Foe),
            TestFight.At(5, 0, Side.Foe, spd: 1));
        var preview = CombatQueries.Preview(state, state.Active, state.Active.Moves[0], 2, 0);
        Assert.Single(preview);
        Assert.Equal(1, preview[0].UnitId);
        state = TestFight.Apply(state, new AttackCommand("Bolt", 2, 0), TestFight.Hit);
        Assert.Equal(40, state.Units[2].Hp);
    }

    [Fact]
    public void VoltCanTargetEmptyWaterWhenAFoeSharesThePool()
    {
        var state = TestFight.Fight([".~~~"],
            TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Volt)]),
            TestFight.At(3, 0, Side.Foe));
        Assert.Contains(new Pos(1, 0), CombatQueries.Targets(state, state.Active, state.Active.Moves[0]));
        var preview = CombatQueries.Preview(state, state.Active, state.Active.Moves[0], 1, 0);
        Assert.Single(preview);
        Assert.Equal(1, preview[0].UnitId);
        Assert.Equal(5, preview[0].Dmg);
        Assert.Equal(100, preview[0].Chance);
    }

    [Fact]
    public void PreviewMatchesAttackForHitsMissesCoverHealAndVoltSplash()
    {
        var hitState = TestFight.Fight([".."], TestFight.At(0, 0, Side.Player, atk: 12, moves: [TestFight.Bolt(ElementType.Tide)]), TestFight.At(1, 0, Side.Foe, ElementType.Ember, def: 9));
        AssertPreviewMatchesAttack(hitState, "Bolt", 1, 0, TestFight.Hit);

        var missState = TestFight.Fight([".."], TestFight.At(0, 0, Side.Player), TestFight.At(1, 0, Side.Foe));
        var missPreview = CombatQueries.Preview(missState, missState.Active, TestFight.Bite, 1, 0);
        var missed = TestFight.Apply(missState, new AttackCommand("Bite", 1, 0), TestFight.Miss);
        Assert.Equal(missState.Units[1].Hp, missed.Units[1].Hp);
        Assert.Equal(40, missed.Units[1].Hp);
        Assert.True(missPreview[0].Chance < 99);

        var cover = TestFight.Fight(["...\""], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt()]), TestFight.At(3, 0, Side.Foe));
        Assert.Equal(65, CombatQueries.Preview(cover, cover.Active, cover.Active.Moves[0], 3, 0)[0].Chance);
        AssertPreviewMatchesAttack(cover, "Bolt", 3, 0, TestFight.Hit);

        var healMove = new Move("Patch", 2, 15, 1, 100, Heal: true);
        var heal = TestFight.Fight(["..."], TestFight.At(0, 0, Side.Player, moves: [healMove]), TestFight.At(1, 0, Side.Player, spd: 1), TestFight.At(2, 0, Side.Foe));
        heal = heal.ReplaceUnit(heal.Units[1] with { Hp = 30 });
        AssertPreviewMatchesAttack(heal, "Patch", 1, 0, TestFight.Hit);

        var volt = TestFight.Fight([".~~~"],
            TestFight.At(0, 0, Side.Player, moves: [TestFight.Bolt(ElementType.Volt)]),
            TestFight.At(1, 0, Side.Player, spd: 1),
            TestFight.At(3, 0, Side.Foe));
        AssertPreviewMatchesAttack(volt, "Bolt", 3, 0, TestFight.Hit);
    }

    [Fact]
    public void CombatStateSnapshotsStayImmutableAcrossCommandsAndQueries()
    {
        var start = TestFight.Fight([".~\".."], TestFight.At(0, 0, Side.Player, moves: [TestFight.Bite, TestFight.Bolt(ElementType.Ember)]), TestFight.At(4, 0, Side.Foe));
        var frozen = TestFight.SnapshotClone(start);

        _ = CombatQueries.Reachable(start, start.Active);
        _ = CombatQueries.HasLos(start, start.Active.Position, start.Units[1].Position);
        _ = CombatQueries.Targets(start, start.Active, TestFight.Bite);
        _ = CombatQueries.Preview(start, start.Active, TestFight.Bite, 4, 0);
        TestFight.AssertUnchanged(frozen, start);

        var moved = TestFight.Apply(start, new MoveToCommand(1, 0));
        TestFight.AssertUnchanged(frozen, start);
        Assert.Equal(1, moved.Active.X);

        var attacked = TestFight.Apply(moved, new AttackCommand("Bolt", 2, 0), TestFight.Hit);
        TestFight.AssertUnchanged(frozen, start);
        Assert.True(attacked.TileAt(2, 0).Fire > 0);
        Assert.Equal(0, start.TileAt(2, 0).Fire);

        var ended = TestFight.Apply(attacked, EndTurnCommand.Instance);
        TestFight.AssertUnchanged(frozen, start);
        Assert.NotEqual(attacked.Turn, ended.Turn);
        Assert.Equal(0, start.Turn);
    }

    static void AssertPreviewMatchesAttack(CombatState state, string moveName, int x, int y, Func<double> rng)
    {
        var unit = state.Active;
        var move = unit.Moves.First(m => m.Name == moveName);
        var preview = CombatQueries.Preview(state, unit, move, x, y);
        var beforeHp = state.Units.ToDictionary(u => u.Id, u => u.Hp);
        var result = CombatEngine.Apply(state, new AttackCommand(moveName, x, y), rng);

        foreach (var hit in preview)
        {
            var after = result.State.UnitById(hit.UnitId);
            if (move.Heal)
            {
                Assert.Equal(beforeHp[hit.UnitId] - hit.Dmg, after.Hp);
                Assert.Contains(result.Events, e => e is HealEvent h && h.Id == hit.UnitId && h.Amount == -hit.Dmg);
            }
            else
            {
                Assert.Equal(beforeHp[hit.UnitId] - hit.Dmg, after.Hp);
                Assert.Contains(result.Events, e => e is HitEvent h && h.Id == hit.UnitId && h.Dmg == hit.Dmg && h.Mult == hit.Mult);
            }
        }
    }
}
