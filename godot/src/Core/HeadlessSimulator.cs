using Falloutmon.Core.Ports;

namespace Falloutmon.Core;

/// <summary>Seeded AI-vs-AI fight runner for QA. Matches the TypeScript 200-fight harness.</summary>
public sealed class HeadlessSimulator : IGlitchPort
{
    public CombatState Simulate(CombatState start, int seed, int roundLimit = 60)
    {
        var rng = CreateRng(seed);
        var state = start;
        while (state.Winner is null && state.Round < roundLimit)
        {
            var command = TacticalAi.NextCommand(state);
            state = command is null
                ? CombatEngine.EndTurn(state).State
                : CombatEngine.Apply(state, command, rng).State;
        }
        return state;
    }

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
}
