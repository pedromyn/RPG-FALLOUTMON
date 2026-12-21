namespace Falloutmon.Core;

public sealed record HudSnapshot(
    int Round,
    IReadOnlyList<int> TurnOrder,
    int ActiveId,
    int Hp,
    int MaxHp,
    int Ap,
    int MaxAp,
    int PreviewApCost,
    string Info,
    Telegraph Telegraph);

public sealed record AssetManifest(IReadOnlyDictionary<string, CreatureAssets> Creatures);

public sealed record CreatureAssets(string Key, string ModelGlb, string Albedo, string? Portrait);
