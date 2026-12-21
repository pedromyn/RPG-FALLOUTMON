using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot.Arena;

/// <summary>
/// pixel port stub. Later: diorama arena, PS2 lighting, creature .glb instances, elemental VFX.
/// Must not change combat results or preview math.
/// </summary>
public sealed class ArenaView : IPixelPort
{
    public CombatState? LastSnapshot { get; private set; }
    public Telegraph? LastTelegraph { get; private set; }

    public void Present(CombatState snapshot, IReadOnlyList<CombatEvent> events)
    {
        LastSnapshot = snapshot;
        _ = events;
    }

    public void ShowTelegraph(Telegraph telegraph) => LastTelegraph = telegraph;
}
