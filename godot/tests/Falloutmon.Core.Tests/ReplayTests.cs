using Falloutmon.Core;
using Falloutmon.Godot.Sim;
using Xunit;

namespace Falloutmon.Core.Tests;

public class ReplayTests
{
    [Fact]
    public void SameSeedProducesTheSameFightTwice()
    {
        var sim = new HeadlessSim();
        var a = sim.Record(CombatData.CreateDemoBattle(), 7);
        var b = sim.Record(CombatData.CreateDemoBattle(), 7);
        Assert.Equal(a.Fingerprint, b.Fingerprint);
        Assert.Equal(a.Steps.Count, b.Steps.Count);
        Assert.Equal(a.Steps.Select(s => CommandKey(s.Command)), b.Steps.Select(s => CommandKey(s.Command)));
        Assert.NotNull(a.End.Winner);
    }

    [Fact]
    public void RecordedCommandsReplayToTheSameEndState()
    {
        var sim = new HeadlessSim();
        var recorded = sim.Record(CombatData.CreateDemoBattle(), 1);
        var replayed = sim.Replay(recorded);
        Assert.Equal(recorded.Fingerprint, HeadlessSim.Fingerprint(replayed));
        Assert.Equal(Side.Player, recorded.End.Winner);
        Assert.Equal(11, recorded.End.Round);
        Assert.Equal([16, 48, 0, 0, 0, 0, 0], recorded.End.Units.Select(u => u.Hp).ToArray());
    }

    [Fact]
    public void ReplaySeedHelperReproducesAKnownPrototypeFight()
    {
        var sim = new HeadlessSim();
        var end = sim.ReplaySeed(2);
        Assert.Equal(Side.Foe, end.Winner);
        Assert.Equal(4, end.Round);
        Assert.Equal([0, 48, 0, 0, 0, 34, 24], end.Units.Select(u => u.Hp).ToArray());
        Assert.Equal(HeadlessSim.Fingerprint(end), HeadlessSim.Fingerprint(sim.ReplaySeed(2)));
    }

    [Fact]
    public void DifferentSeedsCanDiverge()
    {
        var sim = new HeadlessSim();
        var fingerprints = Enumerable.Range(1, 20)
            .Select(seed => sim.ReplaySeed(seed))
            .Select(HeadlessSim.Fingerprint)
            .Distinct()
            .ToArray();
        Assert.True(fingerprints.Length > 1, "expected at least two distinct seeded outcomes");
    }

    [Fact]
    public void CreateRngMatchesThePrototypeLcgIncludingDiscardedDraws()
    {
        var rng = HeadlessSim.CreateRng(1);
        long s = 1;
        double Next()
        {
            s = s * 16807 % 2147483647;
            return s / 2147483647.0;
        }
        for (var k = 0; k < 5; k++) Next();
        for (var i = 0; i < 8; i++)
            Assert.Equal(Next(), rng());
    }

    [Fact]
    public void DiagnoseStringIncludesTheSeed()
    {
        var replay = new HeadlessSim().Record(CombatData.CreateDemoBattle(), 13);
        Assert.Contains("seed=13", replay.Diagnose());
        Assert.Contains("winner=", replay.Diagnose());
    }

    static string CommandKey(CombatCommand command) => command switch
    {
        MoveToCommand move => $"move:{move.X},{move.Y}",
        AttackCommand attack => $"attack:{attack.MoveName}:{attack.X},{attack.Y}",
        EndTurnCommand => "end",
        _ => command.GetType().Name,
    };
}
