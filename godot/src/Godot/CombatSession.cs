using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot;

/// <summary>Command → core reducer → snapshot + events → ports. Holds the latest snapshot.</summary>
public sealed class CombatSession
{
    readonly IPixelPort _pixel;
    readonly IPulsePort _pulse;
    readonly IStagePort _stage;
    readonly ISynthPort _synth;
    readonly IGlitchPort _glitch;

    public CombatState State { get; private set; }

    public CombatSession(
        CombatState state,
        IPixelPort pixel,
        IPulsePort pulse,
        IStagePort stage,
        ISynthPort synth,
        IGlitchPort glitch)
    {
        State = state;
        _pixel = pixel;
        _pulse = pulse;
        _stage = stage;
        _synth = synth;
        _glitch = glitch;
    }

    public IGlitchPort Glitch => _glitch;

    public void Start()
    {
        Publish([], null, null);
    }

    public void Submit(CombatCommand command, Func<double>? rng = null)
    {
        var result = CombatEngine.Apply(State, command, rng);
        State = result.State;
        Publish(result.Events, null, null);
        foreach (var ev in result.Events) _synth.Play(ev);
        _pulse.Pace(State, result.Events);
    }

    public void Publish(IReadOnlyList<CombatEvent> events, Pos? cursor, Move? aiming)
    {
        var hud = CombatQueries.Hud(State, cursor, aiming);
        _pixel.Present(State, events);
        _pixel.ShowTelegraph(hud.Telegraph);
        _stage.BindHud(hud);
        _synth.SetAmbience(State);
    }

    public CombatCommand? Poll() => _pulse.Poll(State);
}
