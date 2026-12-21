using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot.Input;

/// <summary>
/// pulse port stub. Later: pointer, keyboard, orbit camera, dramatic turn pacing.
/// Commands come from player intent; legality stays in Falloutmon.Core.
/// </summary>
public sealed class BattleInput : IPulsePort
{
    public CombatCommand? Poll(CombatState snapshot)
    {
        _ = snapshot;
        return null;
    }

    public void Pace(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        _ = snapshot;
        _ = events;
    }
}
