using Falloutmon.Core;

namespace Falloutmon.Godot.Sim;

/// <summary>One applied command in a seeded fight, with the snapshots on either side.</summary>
public sealed record ReplayStep(
    int Index,
    CombatCommand Command,
    CombatState Before,
    CombatState After,
    IReadOnlyList<CombatEvent> Events);

/// <summary>A recorded AI-vs-AI fight that can be replayed from its seed and command list.</summary>
public sealed record FightReplay(
    int Seed,
    int RoundLimit,
    CombatState Start,
    CombatState End,
    IReadOnlyList<ReplayStep> Steps)
{
    public string Fingerprint => HeadlessSim.Fingerprint(End);

    public string Diagnose() =>
        $"seed={Seed} roundLimit={RoundLimit} steps={Steps.Count} {Fingerprint}";
}

/// <summary>Win/round totals from a seeded batch of demo fights.</summary>
public sealed record BalanceReport(
    int Fights,
    int PlayerWins,
    int FoeWins,
    int Unfinished,
    int TotalRounds,
    IReadOnlyList<FightOutcome> Outcomes)
{
    public double AverageRounds => Fights == 0 ? 0 : TotalRounds / (double)Fights;

    public double PlayerWinPercent => Fights == 0 ? 0 : 100.0 * PlayerWins / Fights;
}

public sealed record FightOutcome(int Seed, Side? Winner, int Round, string Fingerprint);
