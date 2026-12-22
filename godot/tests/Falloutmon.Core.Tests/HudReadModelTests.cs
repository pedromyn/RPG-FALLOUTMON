using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

/// <summary>What the HUD and arena are told to draw before the player commits to anything.</summary>
public class HudReadModelTests
{
    static readonly CombatState Start = CombatData.CreateDemoBattle();

    [Fact]
    public void WalkableTilesShowWithoutHoveringOne()
    {
        var expected = CombatQueries.Reachable(Start, Start.Active).Values.Count(s => s.Cost > 0);
        Assert.Equal(expected, CombatQueries.Describe(Start, null, null).Reachable.Count);

        var foe = Start.Units.First(u => u.Side == Side.Foe);
        Assert.Equal(expected, CombatQueries.Describe(Start, foe.Position, null).Reachable.Count);
    }

    [Fact]
    public void AimingShowsTheWholeRangeEvenWithNoTarget()
    {
        var unit = Start.Active;
        var move = unit.Moves[0];
        var telegraph = CombatQueries.Describe(Start, null, move);
        Assert.NotNull(telegraph.Range);
        Assert.NotEmpty(telegraph.Range);
        Assert.All(telegraph.Range, p => Assert.True(CombatQueries.Dist(unit.Position, p) <= move.Range));
        Assert.Empty(telegraph.Reachable);
    }

    [Fact]
    public void HoveredUnitIsInspectedWithItsCurrentHp()
    {
        var foe = Start.Units.First(u => u.Side == Side.Foe);
        var hurt = Start.ReplaceUnit(foe with { Hp = 7 });
        Assert.Equal(7, CombatQueries.Hud(hurt, foe.Position, null).Inspected?.Hp);
        Assert.Null(CombatQueries.Hud(hurt, null, null).Inspected);
        Assert.Null(CombatQueries.Hud(hurt, hurt.Active.Position, null).Inspected);
    }

    [Fact]
    public void NothingIsOfferedOnAnEnemyTurn()
    {
        var state = CombatEngine.Apply(Start, EndTurnCommand.Instance).State;
        Assert.Equal(Side.Foe, state.Active.Side);
        Assert.Empty(CombatQueries.Describe(state, null, null).Reachable);
    }
}
