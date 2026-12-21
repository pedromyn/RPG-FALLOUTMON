using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot.Audio;

/// <summary>
/// synth port stub. Later: spatial combat cues and terrain ambience.
/// Mix follows events; it does not apply damage.
/// </summary>
public sealed class CombatAudio : ISynthPort
{
    public CombatEvent? LastEvent { get; private set; }

    public void Play(CombatEvent ev) => LastEvent = ev;

    public void SetAmbience(CombatState snapshot) => _ = snapshot;
}
