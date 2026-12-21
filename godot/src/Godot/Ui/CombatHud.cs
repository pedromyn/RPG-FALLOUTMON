using Falloutmon.Core;
using Falloutmon.Core.Ports;

namespace Falloutmon.Godot.Ui;

/// <summary>
/// stage port stub. Later: turn-order timeline, AP pips, hover telegraph, unit cards.
/// Hit chance and damage come only from CombatQueries.Preview / Hud.
/// </summary>
public sealed class CombatHud : IStagePort
{
    public AssetManifest Manifest { get; } = new(new Dictionary<string, CreatureAssets>
    {
        ["you"] = new("you", "res://assets/models/characters/you.glb", "res://assets/textures/creatures/you_albedo.png", null),
        ["kilnip"] = new("kilnip", "res://assets/models/creatures/kilnip.glb", "res://assets/textures/creatures/kilnip_albedo.png", null),
        ["filamoth"] = new("filamoth", "res://assets/models/creatures/filamoth.glb", "res://assets/textures/creatures/filamoth_albedo.png", null),
        ["poacher"] = new("poacher", "res://assets/models/characters/poacher.glb", "res://assets/textures/creatures/poacher_albedo.png", null),
        ["bottlenewt"] = new("bottlenewt", "res://assets/models/creatures/bottlenewt.glb", "res://assets/textures/creatures/bottlenewt_albedo.png", null),
        ["sodger"] = new("sodger", "res://assets/models/creatures/sodger.glb", "res://assets/textures/creatures/sodger_albedo.png", null),
        ["tinhorn"] = new("tinhorn", "res://assets/models/creatures/tinhorn.glb", "res://assets/textures/creatures/tinhorn_albedo.png", null),
    });

    public HudSnapshot? LastHud { get; private set; }

    public void BindHud(HudSnapshot hud) => LastHud = hud;
}
