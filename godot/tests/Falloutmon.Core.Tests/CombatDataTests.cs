using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

public class CombatDataTests
{
    [Fact]
    public void EveryoneStartsOnOpenGroundAndCanReachEachOther()
    {
        Assert.Single(CombatData.Map.Select(r => r.Length).Distinct());
        var state = CombatData.CreateDemoBattle();
        foreach (var unit in state.Units)
        {
            Assert.DoesNotContain(state.TileAt(unit.X, unit.Y).Terrain, new[] { Terrain.Tree, Terrain.Ruin });
            Assert.True(CombatQueries.Reachable(state, unit, int.MaxValue).Count > 80);
        }
    }

    [Fact]
    public void FightsAlwaysFinishAndNeitherSideWinsAutomatically()
    {
        var wins = 0;
        var rounds = 0;
        var sim = new HeadlessSimulator();
        for (var i = 0; i < 200; i++)
        {
            var start = CombatData.CreateDemoBattle();
            var end = sim.Simulate(start, i + 1);
            Assert.NotNull(end.Winner);
            if (end.Winner == Side.Player) wins++;
            rounds += end.Round;
        }
        Assert.True(wins > 20, $"player wins {wins}");
        Assert.True(wins < 180, $"player wins {wins}");
        Assert.True(rounds > 0);
    }
}
