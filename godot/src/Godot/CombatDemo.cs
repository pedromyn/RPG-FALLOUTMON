using Falloutmon.Core;
using Falloutmon.Godot.Arena;
using Falloutmon.Godot.Audio;
using Falloutmon.Godot.Input;
using Falloutmon.Godot.Sim;
using Falloutmon.Godot.Ui;
using Godot;

namespace Falloutmon.Godot;

/// <summary>
/// Wires the pure combat core to the presentation ports that live in the scene.
/// A <c>new</c> port is only created when this node is spun up outside <c>combat_demo.tscn</c>.
/// </summary>
public partial class CombatDemo : Node3D
{
    CombatSession? _session;

    public CombatSession? Session => _session;

    public override void _Ready()
    {
        var pixel = ResolveChild<ArenaView>("ArenaView");
        var pulse = ResolveChild<BattleInput>("BattleInput");
        var stage = ResolveChild<CombatHud>("CombatHud");
        var synth = ResolveChild<CombatAudio>("CombatAudio");
        var glitch = ResolveChild<HeadlessSim>("HeadlessSim");

        _session = new CombatSession(
            CombatData.CreateDemoBattle(),
            pixel,
            pulse,
            stage,
            synth,
            glitch);
        _session.Start();
        pulse.BindArena(pixel);
        synth.AttachTo(pixel);
        pixel.EventStarted += synth.Play;
    }

    T ResolveChild<T>(string childName) where T : Node, new()
    {
        var found = GetNodeOrNull<T>(childName);
        if (found is not null) return found;

        foreach (var child in GetChildren())
        {
            if (child is T typed) return typed;
        }

        var created = new T { Name = childName };
        AddChild(created);
        return created;
    }
}
