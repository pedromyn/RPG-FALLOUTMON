using Godot;

namespace Falloutmon.Godot.Audio;

/// <summary>
/// Scene-tree host for spatial voices, UI ticks and looping ambience.
/// Created by <see cref="CombatAudio.AttachTo"/>; safe to free with the arena.
/// </summary>
public partial class CombatAudioRig : Node3D
{
    const int SpatialVoices = 24;
    const int UiVoices = 8;

    readonly List<AudioStreamPlayer3D> _spatial = [];
    readonly List<AudioStreamPlayer> _ui = [];
    readonly Random _rng = new(0x51A7);
    AudioStreamPlayer? _wind;
    AudioStreamPlayer? _fire;
    AudioStreamPlayer? _water;
    float _windGain;
    float _fireGain;
    float _waterGain;
    float _windTarget = 0.55f;
    float _fireTarget;
    float _waterTarget;
    int _spatialCursor;
    int _uiCursor;
    int _busyHint;
    bool _shutDown;

    public CombatAudio? OwnerAudio { get; set; }

    public override void _Ready()
    {
        TreeExiting += Shutdown;
        if (!GodotRuntime.IsAvailable) return;
        AudioBuses.TryEnsure();
        BuildPools();
        StartAmbience();
    }

    public override void _Process(double delta)
    {
        var dt = (float)delta;
        _windGain = Approach(_windGain, _windTarget, dt, 0.45f);
        _fireGain = Approach(_fireGain, _fireTarget, dt, 0.55f);
        _waterGain = Approach(_waterGain, _waterTarget, dt, 0.55f);
        ApplyAmbienceGains();
        _busyHint = 0;
        foreach (var voice in _spatial)
            if (GodotObject.IsInstanceValid(voice) && voice.Playing) _busyHint++;
    }

    public void SetAmbienceTargets(float wind, float fire, float water)
    {
        _windTarget = Mathf.Clamp(wind, 0f, 1f);
        _fireTarget = Mathf.Clamp(fire, 0f, 1f);
        _waterTarget = Mathf.Clamp(water, 0f, 1f);
    }

    public void PlaySpatial(AudioStream? stream, Vector3 world, float volumeDb, float pitchJitter = 0.06f)
    {
        if (stream is null || _spatial.Count == 0) return;
        var player = NextSpatial();
        if (player is null) return;
        player.Stop();
        player.Stream = stream;
        player.GlobalPosition = world;
        var duck = _busyHint >= 8 ? -3.5f : _busyHint >= 4 ? -1.8f : 0f;
        player.VolumeDb = volumeDb + duck + Jitter(-1.1f, 0.6f);
        player.PitchScale = 1f + Jitter(-pitchJitter, pitchJitter);
        player.Play();
    }

    public void PlayUi(AudioStream? stream, float volumeDb = -4f, float pitchJitter = 0.03f)
    {
        if (stream is null || _ui.Count == 0) return;
        var player = NextUi();
        if (player is null) return;
        player.Stop();
        player.Stream = stream;
        player.VolumeDb = volumeDb + Jitter(-0.6f, 0.4f);
        player.PitchScale = 1f + Jitter(-pitchJitter, pitchJitter);
        player.Play();
    }

    public void Shutdown()
    {
        if (_shutDown) return;
        _shutDown = true;

        try
        {
            AudioServer.Lock();
        }
        catch
        {
            ReleaseAll();
            return;
        }

        try
        {
            ReleaseAll();
        }
        finally
        {
            try
            {
                AudioServer.Unlock();
            }
            catch
            {
                // The server can shut down between lock and unlock.
            }
        }

        // Give the mix thread a chance to drop the playbacks Stop() just queued.
        // Godot 4.3 otherwise reports those streams still in use when the process exits.
        Thread.Sleep(80);
    }

    void ReleaseAll()
    {
        foreach (var player in _spatial)
            Release(player);
        foreach (var player in _ui)
            Release(player);
        Release(_wind);
        Release(_fire);
        Release(_water);
        _wind = null;
        _fire = null;
        _water = null;
    }

    static void Release(AudioStreamPlayer? player)
    {
        if (player is null || !GodotObject.IsInstanceValid(player)) return;
        Silence(player);
    }

    static void Release(AudioStreamPlayer3D? player)
    {
        if (player is null || !GodotObject.IsInstanceValid(player)) return;
        Silence(player);
    }

    internal static void Silence(AudioStreamPlayer player)
    {
        if (!GodotObject.IsInstanceValid(player)) return;
        if (player.Stream is AudioStreamWav wav)
            wav.LoopMode = AudioStreamWav.LoopModeEnum.Disabled;
        AudioStreamPlayback? playback = player.HasStreamPlayback() ? player.GetStreamPlayback() : null;
        player.Stop();
        try
        {
            playback?.Dispose();
        }
        catch
        {
            // A second shutdown can observe a playback the mix thread already freed.
        }

        player.Stream = null;
    }

    internal static void Silence(AudioStreamPlayer3D player)
    {
        if (!GodotObject.IsInstanceValid(player)) return;
        if (player.Stream is AudioStreamWav wav)
            wav.LoopMode = AudioStreamWav.LoopModeEnum.Disabled;
        AudioStreamPlayback? playback = player.HasStreamPlayback() ? player.GetStreamPlayback() : null;
        player.Stop();
        try
        {
            playback?.Dispose();
        }
        catch
        {
            // A second shutdown can observe a playback the mix thread already freed.
        }

        player.Stream = null;
    }

    void BuildPools()
    {
        if (_spatial.Count > 0) return;
        for (var i = 0; i < SpatialVoices; i++)
        {
            var player = new CombatVoice3D
            {
                Name = $"SfxVoice{i}",
                Bus = AudioBuses.Sfx,
                UnitSize = 4.5f,
                MaxDistance = 48f,
                AttenuationModel = AudioStreamPlayer3D.AttenuationModelEnum.InverseDistance,
            };
            AddChild(player);
            _spatial.Add(player);
        }

        for (var i = 0; i < UiVoices; i++)
        {
            var player = new CombatVoice
            {
                Name = $"UiVoice{i}",
                Bus = AudioBuses.Ui,
            };
            AddChild(player);
            _ui.Add(player);
        }

        _wind = MakeAmbience("AmbienceWind");
        _fire = MakeAmbience("AmbienceFire");
        _water = MakeAmbience("AmbienceWater");
    }

    AudioStreamPlayer MakeAmbience(string name)
    {
        var player = new CombatVoice
        {
            Name = name,
            Bus = AudioBuses.Ambience,
            VolumeDb = -80f,
        };
        AddChild(player);
        return player;
    }

    void StartAmbience()
    {
        var bank = OwnerAudio?.Bank;
        if (bank is null) return;
        PlayLoop(_wind, bank["amb_wind"]);
        PlayLoop(_fire, bank["amb_fire"]);
        PlayLoop(_water, bank["amb_water"]);
        ApplyAmbienceGains();
    }

    static void PlayLoop(AudioStreamPlayer? player, AudioStream? stream)
    {
        if (player is null || stream is null) return;
        player.Stream = stream;
        player.Play();
    }

    void ApplyAmbienceGains()
    {
        SetGain(_wind, _windGain);
        SetGain(_fire, _fireGain);
        SetGain(_water, _waterGain);
    }

    static void SetGain(AudioStreamPlayer? player, float linear)
    {
        if (player is null || !GodotObject.IsInstanceValid(player)) return;
        player.VolumeDb = linear <= 0.001f ? -80f : Mathf.LinearToDb(Mathf.Clamp(linear, 0.001f, 1f));
    }

    AudioStreamPlayer3D? NextSpatial()
    {
        for (var i = 0; i < _spatial.Count; i++)
        {
            var idx = (_spatialCursor + i) % _spatial.Count;
            var player = _spatial[idx];
            if (!GodotObject.IsInstanceValid(player)) continue;
            if (!player.Playing)
            {
                _spatialCursor = (idx + 1) % _spatial.Count;
                return player;
            }
        }

        var steal = _spatial[_spatialCursor];
        _spatialCursor = (_spatialCursor + 1) % _spatial.Count;
        return GodotObject.IsInstanceValid(steal) ? steal : null;
    }

    AudioStreamPlayer? NextUi()
    {
        for (var i = 0; i < _ui.Count; i++)
        {
            var idx = (_uiCursor + i) % _ui.Count;
            var player = _ui[idx];
            if (!GodotObject.IsInstanceValid(player)) continue;
            if (!player.Playing)
            {
                _uiCursor = (idx + 1) % _ui.Count;
                return player;
            }
        }

        var steal = _ui[_uiCursor];
        _uiCursor = (_uiCursor + 1) % _ui.Count;
        return GodotObject.IsInstanceValid(steal) ? steal : null;
    }

    float Jitter(float min, float max) => min + (float)_rng.NextDouble() * (max - min);

    static float Approach(float current, float target, float dt, float tau)
    {
        if (tau <= 0f) return target;
        var a = 1f - MathF.Exp(-dt / tau);
        return current + (target - current) * a;
    }
}

/// <summary>Stops its playback before the node is freed so quit does not leak the stream.</summary>
public partial class CombatVoice : AudioStreamPlayer
{
    public override void _ExitTree() => CombatAudioRig.Silence(this);
}

/// <summary>Stops its playback before the node is freed so quit does not leak the stream.</summary>
public partial class CombatVoice3D : AudioStreamPlayer3D
{
    public override void _ExitTree() => CombatAudioRig.Silence(this);
}
