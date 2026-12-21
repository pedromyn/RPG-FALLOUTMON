using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Input;

/// <summary>
/// World layout of the combat grid. Picking uses tile centres, not mesh bounds.
/// Defaults match the 16×11 demo map; arena nodes may override origin and tile size.
/// </summary>
public readonly struct ArenaGrid
{
    public const int DemoWidth = 16;
    public const int DemoHeight = 11;
    public const float DefaultTileSize = 1f;

    public ArenaGrid(int width, int height, float tileSize, Vector3 origin)
    {
        Width = width > 0 ? width : DemoWidth;
        Height = height > 0 ? height : DemoHeight;
        TileSize = tileSize > 0.01f ? tileSize : DefaultTileSize;
        Origin = origin;
    }

    public int Width { get; }
    public int Height { get; }
    public float TileSize { get; }
    public Vector3 Origin { get; }

    public static ArenaGrid Demo { get; } = new(DemoWidth, DemoHeight, DefaultTileSize, Vector3.Zero);

    public static ArenaGrid FromSnapshot(CombatState snapshot, float tileSize, Vector3 origin) =>
        new(snapshot.Width, snapshot.Height, tileSize, origin);

    public Vector3 TileCenter(int x, int y, float height = 0f) =>
        Origin + new Vector3((x + 0.5f) * TileSize, height, (y + 0.5f) * TileSize);

    public Vector3 TileCenter(Pos pos, float height = 0f) => TileCenter(pos.X, pos.Y, height);

    public Vector3 BoundsCenter(float height = 0f) =>
        Origin + new Vector3(Width * TileSize * 0.5f, height, Height * TileSize * 0.5f);

    public Vector3 MinCorner => Origin;

    public Vector3 MaxCorner => Origin + new Vector3(Width * TileSize, 0f, Height * TileSize);

    public bool InBounds(int x, int y) => x >= 0 && y >= 0 && x < Width && y < Height;

    public bool TryWorldToTile(Vector3 world, out Pos tile)
    {
        var local = world - Origin;
        var x = Mathf.FloorToInt(local.X / TileSize);
        var y = Mathf.FloorToInt(local.Z / TileSize);
        if (!InBounds(x, y))
        {
            tile = default;
            return false;
        }

        tile = new Pos(x, y);
        return true;
    }

    public Vector3 ClampFocus(Vector3 focus, float marginTiles = 0.75f)
    {
        var margin = marginTiles * TileSize;
        var min = Origin + new Vector3(margin, 0f, margin);
        var max = Origin + new Vector3(Width * TileSize - margin, 0f, Height * TileSize - margin);
        return new Vector3(
            Mathf.Clamp(focus.X, min.X, max.X),
            focus.Y,
            Mathf.Clamp(focus.Z, min.Z, max.Z));
    }
}
