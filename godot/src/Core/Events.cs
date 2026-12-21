namespace Falloutmon.Core;

public abstract record CombatEvent;

public sealed record StepEvent(int Id, int X, int Y) : CombatEvent;

public sealed record AttackEvent(int Id, Move Move, int X, int Y) : CombatEvent;

public sealed record HitEvent(int Id, int Dmg, int Hp, double Mult) : CombatEvent;

public sealed record HealEvent(int Id, int Amount, int Hp) : CombatEvent;

public sealed record MissEvent(int Id) : CombatEvent;

public sealed record FaintEvent(int Id) : CombatEvent;

public sealed record TileEvent(int X, int Y) : CombatEvent;

public sealed record RoundEvent(int N) : CombatEvent;

public sealed record TurnEvent(int Id) : CombatEvent;

public sealed record EndEvent(Side Winner) : CombatEvent;

public sealed record CombatResult(CombatState State, IReadOnlyList<CombatEvent> Events);
