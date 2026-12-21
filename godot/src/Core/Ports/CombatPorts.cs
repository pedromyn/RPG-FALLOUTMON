namespace Falloutmon.Core.Ports;

/// <summary>3D rendering and VFX. Plays events; never decides hits.</summary>
public interface IPixelPort
{
    void Present(CombatState snapshot, IReadOnlyList<CombatEvent> events);
    void ShowTelegraph(Telegraph telegraph);
}

/// <summary>Input, camera and turn pacing. Turns devices into commands.</summary>
public interface IPulsePort
{
    CombatCommand? Poll(CombatState snapshot);
    void Pace(CombatState snapshot, IReadOnlyList<CombatEvent> events);
}

/// <summary>Scenes, tactical HUD and the asset manifest.</summary>
public interface IStagePort
{
    AssetManifest Manifest { get; }
    void BindHud(HudSnapshot hud);
}

/// <summary>3D and adaptive audio. Mix follows events and terrain; it does not apply rules.</summary>
public interface ISynthPort
{
    void Play(CombatEvent ev);
    void SetAmbience(CombatState snapshot);
}

/// <summary>QA and headless simulation.</summary>
public interface IGlitchPort
{
    CombatState Simulate(CombatState start, int seed, int roundLimit = 60);
}
