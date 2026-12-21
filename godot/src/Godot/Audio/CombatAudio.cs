using Falloutmon.Core;
using Falloutmon.Core.Ports;
using Falloutmon.Godot.Arena;
using Godot;

namespace Falloutmon.Godot.Audio;

/// <summary>
/// synth port: spatial combat cues, tactile UI ticks, and terrain-driven ruins ambience.
/// Mix follows events and snapshots; it does not apply damage.
/// Lives on the CombatAudio scene node and mounts its 3D rig under the arena.
/// </summary>
public partial class CombatAudio : Node, ISynthPort
{
    public CombatEvent? LastEvent { get; private set; }
    public AudioBank Bank { get; } = new();
    public CombatState? LastSnapshot { get; private set; }
    public float TileSize { get; set; } = 1f;
    public float TileHeight { get; set; } = 0.2f;
    public bool IsAttached => _rig is not null && SafeValid(_rig);

    readonly Dictionary<int, Pos> _unitPos = [];
    CombatAudioRig? _rig;
    Node3D? _host;
    CombatState? _previous;
    AttackEvent? _lastAttack;
    bool _bankLoaded;
    bool _busesReady;
    bool _disposed;
    float _windTarget = 0.55f;
    float _fireTarget;
    float _waterTarget;

    public override void _Ready()
    {
        var arena = GetParent()?.GetNodeOrNull<Node3D>("ArenaView")
            ?? (GetParent() as Node3D)
            ?? FindHost();
        if (arena is not null)
            AttachTo(arena);
    }

    public override void _ExitTree()
    {
        _disposed = true;
        Detach();
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            _disposed = true;
            Detach();
        }

        base.Dispose(disposing);
    }

    /// <summary>Mount player pools and ambience voices under a Node3D arena host.</summary>
    public void AttachTo(Node3D host)
    {
        if (_disposed || !GodotRuntime.IsAvailable || host is null || !SafeValid(host)) return;
        if (_rig is not null && SafeValid(_rig) && _host == host && _rig.IsInsideTree()) return;

        Detach();
        try
        {
            EnsureBank();
            EnsureBuses();
            _host = host;
            _rig = new CombatAudioRig
            {
                Name = "CombatAudioRig",
                OwnerAudio = this,
            };
            host.AddChild(_rig);
            _rig.SetAmbienceTargets(_windTarget, _fireTarget, _waterTarget);
        }
        catch
        {
            _rig = null;
            _host = null;
        }
    }

    public void Detach()
    {
        try
        {
            if (GodotRuntime.IsAvailable && _rig is not null && SafeValid(_rig))
            {
                _rig.Shutdown();
                _rig.QueueFree();
            }
        }
        catch
        {
            // Headless or already-freed hosts must not throw.
        }

        _rig = null;
        _host = null;
    }

    public void Play(CombatEvent ev)
    {
        LastEvent = ev;
        if (_disposed || ev is null) return;

        try
        {
            Track(ev);
            EnsureMounted();
            if (_rig is null || !SafeValid(_rig)) return;
            PlayCue(ev);
        }
        catch
        {
            // Playback must never break the combat session.
        }
    }

    public void SetAmbience(CombatState snapshot)
    {
        if (_disposed || snapshot is null) return;
        try
        {
            _previous = LastSnapshot;
            LastSnapshot = snapshot;
            foreach (var unit in snapshot.Units)
                _unitPos[unit.Id] = unit.Position;

            CountTerrain(snapshot, out var burning, out var water);
            _windTarget = 0.58f;
            _fireTarget = burning <= 0 ? 0f : Mathf.Clamp(0.16f + 0.84f * (1f - MathF.Exp(-burning / 6f)), 0f, 1f);
            _waterTarget = water <= 0 ? 0f : Mathf.Clamp(0.14f + 0.72f * (water / 18f), 0f, 1f);

            EnsureMounted();
            _rig?.SetAmbienceTargets(_windTarget, _fireTarget, _waterTarget);
        }
        catch
        {
            // Ambience updates stay silent rather than crashing a headless run.
        }
    }

    public void PlayHover() => PlayUi("ui_hover", -8f, 0.02f);
    public void PlayConfirm() => PlayUi("ui_confirm", -4f, 0.025f);
    public void PlayClick() => PlayConfirm();
    public void PlayCancel() => PlayUi("ui_cancel", -5f, 0.025f);
    public void PlayInvalid() => PlayUi("ui_invalid", -3.5f, 0.02f);
    public void PlayBlocked() => PlayInvalid();

    public void SetBusVolumeDb(string bus, float db) => SafeBus(() => AudioBuses.SetVolumeDb(bus, db));
    public void SetBusVolumeLinear(string bus, float linear) => SafeBus(() => AudioBuses.SetVolumeLinear(bus, linear));
    public float GetBusVolumeDb(string bus) => SafeBus(() => AudioBuses.GetVolumeDb(bus), 0f);
    public float GetBusVolumeLinear(string bus) => SafeBus(() => AudioBuses.GetVolumeLinear(bus), 1f);
    public void SetBusMute(string bus, bool mute) => SafeBus(() => AudioBuses.SetMute(bus, mute));
    public bool IsBusMute(string bus) => SafeBus(() => AudioBuses.IsMute(bus), false);

    public Vector3 TileToWorld(int x, int y)
    {
        var snapshot = LastSnapshot;
        var width = snapshot?.Width ?? ArenaLayout.DemoWidth;
        var height = snapshot?.Height ?? ArenaLayout.DemoHeight;
        var center = ArenaLayout.TileCenter(x, y, width, height);
        return new Vector3(center.X, center.Y + TileHeight, center.Z);
    }

    void PlayCue(CombatEvent ev)
    {
        switch (ev)
        {
            case StepEvent step:
                PlaySpatial(FootstepKey(step.X, step.Y), TileToWorld(step.X, step.Y), -6f, 0.07f);
                break;
            case AttackEvent attack:
                _lastAttack = attack;
                if (!attack.Move.Heal)
                    PlaySpatial(AttackKey(attack.Move), TileToWorld(attack.X, attack.Y), -3.5f, 0.05f);
                if (attack.Move.Type == ElementType.Volt && TerrainAt(attack.X, attack.Y) == Terrain.Water)
                    PlayVoltConduction(attack.X, attack.Y);
                break;
            case HitEvent hit:
                PlaySpatial(HitKey(hit.Mult), UnitWorld(hit.Id), HitVolume(hit), 0.05f);
                if (_lastAttack?.Move.Type == ElementType.Volt && UnitOnWater(hit.Id))
                    PlaySpatial("tile_volt", UnitWorld(hit.Id), -8f, 0.08f);
                break;
            case HealEvent heal:
                PlaySpatial("heal", UnitWorld(heal.Id), -4f, 0.03f);
                break;
            case MissEvent miss:
                PlaySpatial("miss", UnitWorld(miss.Id), -7f, 0.06f);
                break;
            case FaintEvent faint:
                PlaySpatial("faint", UnitWorld(faint.Id), -2.5f, 0.03f);
                break;
            case TileEvent tile:
                PlaySpatial(TileKey(tile.X, tile.Y), TileToWorld(tile.X, tile.Y), -4.5f, 0.06f);
                break;
            case RoundEvent:
                PlayUi("ui_round", -5f, 0.015f);
                break;
            case TurnEvent:
                PlayUi("ui_turn", -6f, 0.02f);
                break;
            case EndEvent end:
                PlaySpatial(end.Winner == Falloutmon.Core.Side.Player ? "end_victory" : "end_defeat", ArenaCenter(), -2f, 0.01f);
                PlayUi(end.Winner == Falloutmon.Core.Side.Player ? "ui_confirm" : "ui_invalid", -6f, 0.01f);
                break;
        }
    }

    void PlayVoltConduction(int x, int y)
    {
        PlaySpatial("tile_volt", TileToWorld(x, y), -5.5f, 0.08f);
        var snapshot = LastSnapshot;
        if (snapshot is null || !snapshot.InBounds(x, y)) return;
        foreach (var pos in CombatQueries.Pool(snapshot, new Pos(x, y)))
        {
            if (pos.X == x && pos.Y == y) continue;
            PlaySpatial("tile_volt", TileToWorld(pos.X, pos.Y), -9f, 0.1f);
        }
    }

    string FootstepKey(int x, int y)
    {
        var tile = TileAt(x, y);
        if (tile is null) return "step_grass";
        if (tile.Value.Fire > 0) return "step_ash";
        return tile.Value.Terrain switch
        {
            Terrain.Tall => "step_tall",
            Terrain.Water => "step_water",
            Terrain.Path => "step_path",
            Terrain.Ruin => "step_ruin",
            Terrain.Ash => "step_ash",
            Terrain.Tree => "step_ruin",
            _ => "step_grass",
        };
    }

    static string AttackKey(Move move) => move.Type switch
    {
        ElementType.Ember => "attack_ember",
        ElementType.Tide => "attack_tide",
        ElementType.Volt => "attack_volt",
        ElementType.Bloom => "attack_bloom",
        ElementType.Stone => "attack_stone",
        ElementType.Scrap => "attack_scrap",
        _ => "attack_neutral",
    };

    static string HitKey(double mult) => mult > 1.0 ? "hit_super" : mult < 1.0 ? "hit_resist" : "hit_normal";

    static float HitVolume(HitEvent hit)
    {
        var intensity = Mathf.Clamp(hit.Dmg / 16f, 0.35f, 1.15f);
        var db = -8f + intensity * 5f;
        if (hit.Mult > 1.0) db += 1.4f;
        if (hit.Mult < 1.0) db -= 1.6f;
        return db;
    }

    string TileKey(int x, int y)
    {
        var before = TileAt(_previous, x, y);
        var after = TileAt(LastSnapshot, x, y) ?? TileAt(x, y);
        if (after is null) return "tile_ignite";

        if (after.Value.Terrain == Terrain.Ash && (before is null || before.Value.Terrain != Terrain.Ash))
            return "tile_ash";
        if (before is { Fire: > 0 } && after.Value.Fire == 0 && after.Value.Terrain != Terrain.Ash)
            return "tile_steam";
        if ((before is null || before.Value.Fire == 0) && after.Value.Fire > 0)
            return NeighborWasBurning(x, y) ? "tile_spread" : "tile_ignite";
        if (after.Value.Terrain == Terrain.Water)
            return "tile_volt";
        return "tile_ignite";
    }

    bool NeighborWasBurning(int x, int y)
    {
        var snapshot = _previous ?? LastSnapshot;
        if (snapshot is null) return false;
        foreach (var n in CombatQueries.Neighbours(snapshot, new Pos(x, y)))
        {
            if (snapshot.TileAt(n.X, n.Y).Fire > 0) return true;
        }
        return false;
    }

    void PlaySpatial(string key, Vector3 world, float volumeDb, float pitchJitter)
    {
        _rig?.PlaySpatial(Bank[key], world, volumeDb, pitchJitter);
    }

    void PlayUi(string key, float volumeDb, float pitchJitter)
    {
        if (_disposed) return;
        try
        {
            EnsureMounted();
            _rig?.PlayUi(Bank[key], volumeDb, pitchJitter);
        }
        catch
        {
            // UI ticks are optional feedback.
        }
    }

    Vector3 UnitWorld(int id)
    {
        if (_unitPos.TryGetValue(id, out var pos)) return TileToWorld(pos.X, pos.Y);
        var snapshot = LastSnapshot;
        if (snapshot is not null && id >= 0 && id < snapshot.Units.Count)
        {
            var unit = snapshot.UnitById(id);
            return TileToWorld(unit.X, unit.Y);
        }
        return ArenaCenter();
    }

    Vector3 ArenaCenter()
    {
        var snapshot = LastSnapshot;
        if (snapshot is null) return new Vector3(0f, TileHeight, 0f);
        return TileToWorld(snapshot.Width / 2, snapshot.Height / 2);
    }

    Terrain? TerrainAt(int x, int y) => TileAt(x, y)?.Terrain;

    Tile? TileAt(int x, int y) => TileAt(LastSnapshot, x, y);

    static Tile? TileAt(CombatState? snapshot, int x, int y)
    {
        if (snapshot is null || !snapshot.InBounds(x, y)) return null;
        return snapshot.TileAt(x, y);
    }

    bool UnitOnWater(int id)
    {
        if (!_unitPos.TryGetValue(id, out var pos)) return false;
        return TerrainAt(pos.X, pos.Y) == Terrain.Water;
    }

    void Track(CombatEvent ev)
    {
        switch (ev)
        {
            case StepEvent step:
                _unitPos[step.Id] = new Pos(step.X, step.Y);
                break;
            case AttackEvent attack:
                _lastAttack = attack;
                break;
        }
    }

    void EnsureMounted()
    {
        if (_disposed) return;
        if (_rig is not null && SafeValid(_rig) && _rig.IsInsideTree()) return;
        var host = FindHost();
        if (host is not null) AttachTo(host);
    }

    static Node3D? FindHost()
    {
        if (!GodotRuntime.IsAvailable) return null;
        try
        {
            if (Engine.GetMainLoop() is not SceneTree tree) return null;
            if (tree.CurrentScene is Node3D current) return current;
            if (tree.Root is null) return null;
            foreach (var child in tree.Root.GetChildren())
            {
                if (child is Node3D node) return node;
            }
        }
        catch
        {
            return null;
        }

        return null;
    }

    void EnsureBank()
    {
        if (_bankLoaded || !GodotRuntime.IsAvailable) return;
        Bank.LoadAll();
        _bankLoaded = true;
    }

    void EnsureBuses()
    {
        if (_busesReady || !GodotRuntime.IsAvailable) return;
        if (!AudioBuses.TryEnsure()) return;
        AudioBuses.SetVolumeDb(AudioBuses.Sfx, -1.5f);
        AudioBuses.SetVolumeDb(AudioBuses.Ui, -3f);
        AudioBuses.SetVolumeDb(AudioBuses.Ambience, -6f);
        _busesReady = true;
    }

    static void CountTerrain(CombatState snapshot, out int burning, out int water)
    {
        burning = 0;
        water = 0;
        foreach (var tile in snapshot.Tiles)
        {
            if (tile.Fire > 0) burning++;
            if (tile.Terrain == Terrain.Water) water++;
        }
    }

    static bool SafeValid(GodotObject? obj)
    {
        if (!GodotRuntime.IsAvailable) return obj is not null;
        try
        {
            return obj is not null && GodotObject.IsInstanceValid(obj);
        }
        catch
        {
            return false;
        }
    }

    static void SafeBus(Action action)
    {
        if (!GodotRuntime.IsAvailable) return;
        try
        {
            AudioBuses.TryEnsure();
            action();
        }
        catch
        {
            // Bus edits are no-ops when AudioServer is unavailable.
        }
    }

    static T SafeBus<T>(Func<T> action, T fallback)
    {
        if (!GodotRuntime.IsAvailable) return fallback;
        try
        {
            AudioBuses.TryEnsure();
            return action();
        }
        catch
        {
            return fallback;
        }
    }
}
