namespace Falloutmon.Core;

public abstract record CombatCommand;

public sealed record MoveToCommand(int X, int Y) : CombatCommand;

public sealed record AttackCommand(string MoveName, int X, int Y) : CombatCommand;

public sealed record EndTurnCommand : CombatCommand
{
    public static readonly EndTurnCommand Instance = new();
}
