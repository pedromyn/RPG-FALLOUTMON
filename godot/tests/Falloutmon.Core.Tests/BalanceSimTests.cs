using Falloutmon.Core;
using Falloutmon.Godot.Sim;
using Xunit;
using Xunit.Abstractions;

namespace Falloutmon.Core.Tests;

public class BalanceSimTests
{
    readonly ITestOutputHelper _output;

    public BalanceSimTests(ITestOutputHelper output) => _output = output;

    [Fact]
    public void TwoHundredSeededFightsStayInsidePrototypeWinBand()
    {
        var sim = new HeadlessSim();
        var report = sim.RunBalance(HeadlessSim.DefaultFightCount);
        _output.WriteLine(
            $"AI playing player side wins {report.PlayerWins}/{report.Fights} ({report.PlayerWinPercent:0.##}%), " +
            $"{report.AverageRounds:0.###} rounds on average, unfinished {report.Unfinished}");

        Assert.Equal(HeadlessSim.DefaultFightCount, report.Fights);
        Assert.Equal(0, report.Unfinished);
        Assert.All(report.Outcomes, outcome => Assert.NotNull(outcome.Winner));
        Assert.True(report.PlayerWins > HeadlessSim.PrototypeWinFloor, $"player wins {report.PlayerWins}");
        Assert.True(report.PlayerWins < HeadlessSim.PrototypeWinCeiling, $"player wins {report.PlayerWins}");
        Assert.Equal(report.Fights, report.PlayerWins + report.FoeWins);
        Assert.True(report.AverageRounds > 0);
    }

    [Fact]
    public void HeadlessSimMatchesCoreSimulatorOnThePrototypeSeeds()
    {
        var glitch = new HeadlessSim();
        var core = new HeadlessSimulator();
        for (var seed = 1; seed <= HeadlessSim.DefaultFightCount; seed++)
        {
            var start = CombatData.CreateDemoBattle();
            var fromPort = glitch.Simulate(start, seed);
            var fromCore = core.Simulate(CombatData.CreateDemoBattle(), seed);
            Assert.Equal(HeadlessSim.Fingerprint(fromCore), HeadlessSim.Fingerprint(fromPort));
        }
    }

    [Fact]
    public void SimulateDoesNotMutateTheStartingSnapshot()
    {
        var start = CombatData.CreateDemoBattle();
        var frozen = TestFight.SnapshotClone(start);
        _ = new HeadlessSim().Simulate(start, 1);
        TestFight.AssertUnchanged(frozen, start);
    }
}
