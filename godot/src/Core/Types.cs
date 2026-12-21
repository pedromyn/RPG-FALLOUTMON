namespace Falloutmon.Core;

public enum ElementType { Ember, Tide, Bloom, Volt, Stone, Scrap }

public enum Terrain { Grass, Path, Tall, Ash, Water, Tree, Ruin }

public enum Side { Player, Foe }

public readonly record struct Pos(int X, int Y);

public sealed record Move(
    string Name,
    int Ap,
    int Power,
    int Range,
    int Acc,
    ElementType? Type = null,
    bool Heal = false);

public sealed record Species(
    string Key,
    string Name,
    ElementType? Type,
    int Hp,
    int Ap,
    int Atk,
    int Def,
    int Spd,
    IReadOnlyList<Move> Moves,
    bool Leader = false);

public sealed record Unit(
    int Id,
    string Key,
    string Name,
    ElementType? Type,
    int Hp,
    int MaxHp,
    int Ap,
    int MaxAp,
    int Atk,
    int Def,
    int Spd,
    IReadOnlyList<Move> Moves,
    bool Leader,
    Side Side,
    int X,
    int Y)
{
    public Pos Position => new(X, Y);
}

public readonly record struct Tile(Terrain Terrain, int Fire);

public sealed record HitPreview(int UnitId, int Chance, int Dmg, double Mult);

public sealed record Step(int X, int Y, int Cost, Step? From)
{
    public Pos Position => new(X, Y);
}

public sealed record Placement(Species Species, Side Side, int X, int Y);
