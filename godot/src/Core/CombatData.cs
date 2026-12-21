namespace Falloutmon.Core;

/// <summary>Creatures, moves, the demo map and starting places. Ported from <c>src/data.ts</c>.</summary>
public static class CombatData
{
    public static readonly IReadOnlyDictionary<ElementType, ElementType[]> Strong =
        new Dictionary<ElementType, ElementType[]>
        {
            [ElementType.Ember] = [ElementType.Bloom, ElementType.Scrap],
            [ElementType.Tide] = [ElementType.Ember, ElementType.Stone],
            [ElementType.Bloom] = [ElementType.Tide, ElementType.Volt],
            [ElementType.Volt] = [ElementType.Tide, ElementType.Scrap],
            [ElementType.Stone] = [ElementType.Ember, ElementType.Volt],
            [ElementType.Scrap] = [ElementType.Bloom, ElementType.Stone],
        };

    public static readonly ElementType[] Types =
    [
        ElementType.Ember, ElementType.Tide, ElementType.Bloom,
        ElementType.Volt, ElementType.Stone, ElementType.Scrap,
    ];

    static Move Mv(string name, int ap, int power, int range, int acc, ElementType? type = null, bool heal = false) =>
        new(name, ap, power, range, acc, type, heal);

    public static readonly Species You = new(
        "you", "You", null, 46, 8, 10, 10, 7,
        [Mv("Wrench", 3, 11, 1, 95), Mv("Slingshot", 4, 9, 5, 85), Mv("Patch up", 4, 13, 1, 100, heal: true)],
        Leader: true);

    public static readonly Species Kilnip = new(
        "kilnip", "Kilnip", ElementType.Ember, 48, 7, 11, 12, 4,
        [Mv("Cinder spit", 3, 9, 3, 90, ElementType.Ember), Mv("Headbutt", 3, 11, 1, 95)]);

    public static readonly Species Filamoth = new(
        "filamoth", "Filamoth", ElementType.Volt, 36, 9, 11, 8, 9,
        [Mv("Arc", 4, 10, 4, 90, ElementType.Volt), Mv("Wing cut", 3, 8, 1, 95)]);

    public static readonly Species Poacher = new(
        "poacher", "Poacher", null, 34, 8, 9, 9, 6,
        [Mv("Bolt thrower", 5, 11, 6, 80), Mv("Boot", 3, 8, 1, 95)]);

    public static readonly Species Bottlenewt = new(
        "bottlenewt", "Bottlenewt", ElementType.Tide, 32, 8, 10, 9, 8,
        [Mv("Water jet", 4, 9, 4, 90, ElementType.Tide), Mv("Nip", 3, 8, 1, 95)]);

    public static readonly Species Sodger = new(
        "sodger", "Sodger", ElementType.Bloom, 38, 7, 10, 11, 3,
        [Mv("Bramble", 4, 10, 2, 90, ElementType.Bloom), Mv("Claw", 3, 9, 1, 95)]);

    public static readonly Species Tinhorn = new(
        "tinhorn", "Tinhorn", ElementType.Scrap, 34, 7, 10, 13, 5,
        [Mv("Tin horn", 3, 10, 1, 90, ElementType.Scrap), Mv("Lid toss", 4, 7, 3, 85, ElementType.Scrap)]);

    public static readonly IReadOnlyDictionary<string, Species> SpeciesByKey =
        new Dictionary<string, Species>
        {
            ["you"] = You,
            ["kilnip"] = Kilnip,
            ["filamoth"] = Filamoth,
            ["poacher"] = Poacher,
            ["bottlenewt"] = Bottlenewt,
            ["sodger"] = Sodger,
            ["tinhorn"] = Tinhorn,
        };

    // . grass   , path   " tall grass   ~ water   T tree   R ruin
    public static readonly string[] Map =
    [
        "TTT.T..TT..TTTTT",
        "T...\"\"..RR.\"\"\".T",
        "...\"\"\"\"..R.\"\"\"\".",
        "....\"\"..~~..\"\"..",
        ".,,,,..~~~~.....",
        ",,..,,,~~~~,,,,,",
        "......,~~~,,.,..",
        "..R...~~~...\"\"..",
        ".RR.\"\"...R.\"\"\"\".",
        "T..\"\"\"\"..R..\"\".\"",
        "TT..\"\"....TT.TTT",
    ];

    public static readonly Placement[] Placed =
    [
        new(You, Side.Player, 1, 5),
        new(Kilnip, Side.Player, 3, 4),
        new(Filamoth, Side.Player, 3, 6),
        new(Bottlenewt, Side.Foe, 12, 4),
        new(Sodger, Side.Foe, 12, 2),
        new(Tinhorn, Side.Foe, 12, 7),
        new(Poacher, Side.Foe, 14, 5),
    ];

    public static CombatState CreateDemoBattle() => CombatEngine.CreateBattle(Map, Placed);
}
