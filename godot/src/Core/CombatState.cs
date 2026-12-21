namespace Falloutmon.Core;

/// <summary>Immutable combat snapshot. Only <see cref="CombatEngine"/> produces a new one.</summary>
public sealed record CombatState(
    int Width,
    int Height,
    IReadOnlyList<Tile> Tiles,
    IReadOnlyList<Unit> Units,
    IReadOnlyList<int> Order,
    int Turn,
    int Round,
    Side? Winner)
{
    public int Index(int x, int y) => y * Width + x;

    public bool InBounds(int x, int y) => x >= 0 && y >= 0 && x < Width && y < Height;

    public Tile TileAt(int x, int y) => Tiles[Index(x, y)];

    public Unit UnitById(int id) => Units[id];

    public Unit? UnitAt(int x, int y)
    {
        foreach (var unit in Units)
        {
            if (unit.Hp > 0 && unit.X == x && unit.Y == y) return unit;
        }
        return null;
    }

    public Unit Active => Units[Order[Turn]];

    public CombatState WithTiles(IReadOnlyList<Tile> tiles) => this with { Tiles = tiles };

    public CombatState WithUnits(IReadOnlyList<Unit> units) => this with { Units = units };

    public CombatState ReplaceUnit(Unit unit)
    {
        var next = Units.ToArray();
        next[unit.Id] = unit;
        return this with { Units = next };
    }

    public CombatState ReplaceTile(int x, int y, Tile tile)
    {
        var next = Tiles.ToArray();
        next[Index(x, y)] = tile;
        return this with { Tiles = next };
    }
}
