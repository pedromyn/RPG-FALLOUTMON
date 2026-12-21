using Godot;

namespace Falloutmon.Godot.Audio;

/// <summary>Idempotent Master / SFX / UI / Ambience mix layout. Does not edit project.godot.</summary>
public static class AudioBuses
{
    public const string Master = "Master";
    public const string Sfx = "SFX";
    public const string Ui = "UI";
    public const string Ambience = "Ambience";

    static readonly string[] Routed = [Sfx, Ui, Ambience];

    public static bool TryEnsure()
    {
        if (!GodotRuntime.IsAvailable) return false;
        try
        {
            Ensure();
            return true;
        }
        catch
        {
            return false;
        }
    }

    public static void Ensure()
    {
        if (AudioServer.GetBusIndex(Master) < 0)
            AudioServer.AddBus(0);

        foreach (var name in Routed)
        {
            var idx = AudioServer.GetBusIndex(name);
            if (idx < 0)
            {
                AudioServer.AddBus();
                idx = AudioServer.GetBusCount() - 1;
                AudioServer.SetBusName(idx, name);
            }

            AudioServer.SetBusSend(idx, Master);
        }
    }

    public static int IndexOf(string bus)
    {
        if (!GodotRuntime.IsAvailable) return -1;
        try
        {
            return AudioServer.GetBusIndex(bus);
        }
        catch
        {
            return -1;
        }
    }

    public static void SetVolumeDb(string bus, float db)
    {
        var idx = IndexOf(bus);
        if (idx < 0) return;
        AudioServer.SetBusVolumeDb(idx, db);
    }

    public static float GetVolumeDb(string bus)
    {
        var idx = IndexOf(bus);
        return idx < 0 ? 0f : AudioServer.GetBusVolumeDb(idx);
    }

    public static void SetVolumeLinear(string bus, float linear)
    {
        linear = Mathf.Clamp(linear, 0f, 1f);
        var db = linear <= 0.0001f ? -80f : Mathf.LinearToDb(linear);
        SetVolumeDb(bus, db);
    }

    public static float GetVolumeLinear(string bus)
    {
        var db = GetVolumeDb(bus);
        return db <= -79f ? 0f : Mathf.DbToLinear(db);
    }

    public static void SetMute(string bus, bool mute)
    {
        var idx = IndexOf(bus);
        if (idx < 0) return;
        AudioServer.SetBusMute(idx, mute);
    }

    public static bool IsMute(string bus)
    {
        var idx = IndexOf(bus);
        return idx >= 0 && AudioServer.IsBusMute(idx);
    }
}
