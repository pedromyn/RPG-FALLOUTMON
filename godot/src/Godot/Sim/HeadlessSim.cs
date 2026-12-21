using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot.Sim;

/// <summary>glitch port stub. Delegates to the pure core simulator.</summary>
public sealed class HeadlessSim : IGlitchPort
{
    readonly HeadlessSimulator _inner = new();

    public CombatState Simulate(CombatState start, int seed, int roundLimit = 60) =>
        _inner.Simulate(start, seed, roundLimit);
}
