using Godot;

namespace Falloutmon.Godot.Audio;

/// <summary>Named combat, UI and ambience streams under res://assets/audio/.</summary>
public sealed class AudioBank
{
    readonly Dictionary<string, AudioStream> _streams = new(StringComparer.Ordinal);

    public AudioStream? this[string key] => _streams.TryGetValue(key, out var stream) ? stream : null;

    public void LoadAll()
    {
        Load("step_grass", "res://assets/audio/combat/step_grass.wav");
        Load("step_tall", "res://assets/audio/combat/step_tall.wav");
        Load("step_water", "res://assets/audio/combat/step_water.wav");
        Load("step_path", "res://assets/audio/combat/step_path.wav");
        Load("step_ruin", "res://assets/audio/combat/step_ruin.wav");
        Load("step_ash", "res://assets/audio/combat/step_ash.wav");
        Load("attack_ember", "res://assets/audio/combat/attack_ember.wav");
        Load("attack_tide", "res://assets/audio/combat/attack_tide.wav");
        Load("attack_volt", "res://assets/audio/combat/attack_volt.wav");
        Load("attack_bloom", "res://assets/audio/combat/attack_bloom.wav");
        Load("attack_stone", "res://assets/audio/combat/attack_stone.wav");
        Load("attack_scrap", "res://assets/audio/combat/attack_scrap.wav");
        Load("attack_neutral", "res://assets/audio/combat/attack_neutral.wav");
        Load("hit_super", "res://assets/audio/combat/hit_super.wav");
        Load("hit_normal", "res://assets/audio/combat/hit_normal.wav");
        Load("hit_resist", "res://assets/audio/combat/hit_resist.wav");
        Load("heal", "res://assets/audio/combat/heal.wav");
        Load("miss", "res://assets/audio/combat/miss.wav");
        Load("faint", "res://assets/audio/combat/faint.wav");
        Load("tile_ignite", "res://assets/audio/combat/tile_ignite.wav");
        Load("tile_spread", "res://assets/audio/combat/tile_spread.wav");
        Load("tile_steam", "res://assets/audio/combat/tile_steam.wav");
        Load("tile_ash", "res://assets/audio/combat/tile_ash.wav");
        Load("tile_volt", "res://assets/audio/combat/tile_volt.wav");
        Load("end_victory", "res://assets/audio/combat/end_victory.wav");
        Load("end_defeat", "res://assets/audio/combat/end_defeat.wav");
        Load("ui_hover", "res://assets/audio/ui/hover.wav");
        Load("ui_confirm", "res://assets/audio/ui/confirm.wav");
        Load("ui_cancel", "res://assets/audio/ui/cancel.wav");
        Load("ui_invalid", "res://assets/audio/ui/invalid.wav");
        Load("ui_turn", "res://assets/audio/ui/turn.wav");
        Load("ui_round", "res://assets/audio/ui/round.wav");
        Load("amb_wind", "res://assets/audio/ambience/wind.wav", loop: true);
        Load("amb_fire", "res://assets/audio/ambience/fire.wav", loop: true);
        Load("amb_water", "res://assets/audio/ambience/water.wav", loop: true);
    }

    void Load(string key, string path, bool loop = false)
    {
        var stream = WavLoader.Load(path, loop);
        if (stream is not null) _streams[key] = stream;
    }
}
