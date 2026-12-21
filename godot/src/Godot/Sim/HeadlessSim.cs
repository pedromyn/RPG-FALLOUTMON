using Falloutmon.Core;
using Falloutmon.Core.Ports;
using Side = Falloutmon.Core.Side;
#if GODOT
using Godot;
#endif

namespace Falloutmon.Godot.Sim;

/// <summary>
/// glitch <see cref="IGlitchPort"/>: seeded AI-vs-AI fights, deterministic replay, and 200-fight balance.
/// Uses <see cref="TacticalAi"/> on both sides and the same LCG as the TypeScript harness.
/// The Godot build is a scene node so <c>combat_demo.tscn</c> can host the same instance.
/// Tests compile this file without Godot and keep the plain class.
/// </summary>
#if GODOT
public partial class HeadlessSim : Node, IGlitchPort
#else
public sealed class HeadlessSim : IGlitchPort
#endif
{
    public const int DefaultRoundLimit = 60;
    public const int DefaultFightCount = 200;
    public const int PrototypeWinFloor = 20;
    public const int PrototypeWinCeiling = 180;
    const int MaxSteps = 20_000;

    public CombatState Simulate(CombatState start, int seed, int roundLimit = DefaultRoundLimit) =>
        Record(start, seed, roundLimit).End;

    /// <summary>Same LCG as <c>src/data.test.ts</c>, including the five discarded draws.</summary>
    public static Func<double> CreateRng(int seed)
    {
        long s = seed;
        double Next()
        {
            s = s * 16807 % 2147483647;
            return s / 2147483647.0;
        }
        for (var k = 0; k < 5; k++) Next();
        return Next;
    }

    /// <summary>Play the demo battle for <paramref name="seed"/> and return the final snapshot.</summary>
    public CombatState ReplaySeed(int seed, int roundLimit = DefaultRoundLimit) =>
        Simulate(CombatData.CreateDemoBattle(), seed, roundLimit);

    /// <summary>Record every AI command so a later failure can be replayed from the seed.</summary>
    public FightReplay Record(CombatState start, int seed, int roundLimit = DefaultRoundLimit)
    {
        var rng = CreateRng(seed);
        var state = start;
        var steps = new List<ReplayStep>();
        while (state.Winner is null && state.Round < roundLimit)
        {
            if (steps.Count >= MaxSteps)
                throw new InvalidOperationException($"Fight seed {seed} exceeded {MaxSteps} commands without finishing.");

            var command = TacticalAi.NextCommand(state) ?? EndTurnCommand.Instance;
            var before = state;
            var result = CombatEngine.Apply(state, command, rng);
            steps.Add(new ReplayStep(steps.Count, command, before, result.State, result.Events));
            state = result.State;
        }
        return new FightReplay(seed, roundLimit, start, state, steps);
    }

    /// <summary>Re-apply a recorded command list with a fresh RNG for the same seed.</summary>
    public CombatState Replay(FightReplay replay)
    {
        var rng = CreateRng(replay.Seed);
        var state = replay.Start;
        foreach (var step in replay.Steps)
            state = CombatEngine.Apply(state, step.Command, rng).State;
        return state;
    }

    /// <summary>Run the TypeScript 200-fight harness: seeds 1..n, TacticalAi on both sides.</summary>
    public BalanceReport RunBalance(int fights = DefaultFightCount, int firstSeed = 1, int roundLimit = DefaultRoundLimit)
    {
        var outcomes = new FightOutcome[fights];
        var playerWins = 0;
        var foeWins = 0;
        var unfinished = 0;
        var rounds = 0;
        for (var i = 0; i < fights; i++)
        {
            var seed = firstSeed + i;
            var end = Simulate(CombatData.CreateDemoBattle(), seed, roundLimit);
            outcomes[i] = new FightOutcome(seed, end.Winner, end.Round, Fingerprint(end));
            rounds += end.Round;
            if (end.Winner == Side.Player) playerWins++;
            else if (end.Winner == Side.Foe) foeWins++;
            else unfinished++;
        }
        return new BalanceReport(fights, playerWins, foeWins, unfinished, rounds, outcomes);
    }

    /// <summary>Compact end-state key used to compare two runs of the same seed.</summary>
    public static string Fingerprint(CombatState state)
    {
        var units = string.Join(";", state.Units.Select(u => $"{u.Id}:{u.Hp}:{u.Ap}:{u.X},{u.Y}"));
        var tiles = string.Join("", state.Tiles.Select(t => $"{TerrainLetter(t.Terrain)}{t.Fire}"));
        var winner = state.Winner?.ToString().ToLowerInvariant() ?? "none";
        return $"winner={winner}|round={state.Round}|turn={state.Turn}|units={units}|tiles={tiles}";
    }

    static char TerrainLetter(Terrain terrain) => terrain switch
    {
        Terrain.Grass => '.',
        Terrain.Path => ',',
        Terrain.Tall => '"',
        Terrain.Ash => 'a',
        Terrain.Water => '~',
        Terrain.Tree => 'T',
        Terrain.Ruin => 'R',
        _ => '?',
    };
}
