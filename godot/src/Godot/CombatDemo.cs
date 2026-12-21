using Falloutmon.Core;
using Falloutmon.Godot.Arena;
using Falloutmon.Godot.Audio;
using Falloutmon.Godot.Input;
using Falloutmon.Godot.Sim;
using Falloutmon.Godot.Ui;
using Godot;

namespace Falloutmon.Godot;

/// <summary>Wires the pure combat core to the presentation ports. No rule logic lives here.</summary>
public partial class CombatDemo : Node3D
{
    CombatSession? _session;

    public override void _Ready()
    {
        _session = new CombatSession(
            CombatData.CreateDemoBattle(),
            new ArenaView(),
            new BattleInput(),
            new CombatHud(),
            new CombatAudio(),
            new HeadlessSim());
        _session.Start();
    }
}
