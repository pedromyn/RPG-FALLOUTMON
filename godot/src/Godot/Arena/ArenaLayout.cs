using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>World-space mapping for the 16×11 tactical diorama. Origin is the arena centre, Y-up, metres.</summary>
public static class ArenaLayout
{
    public const float TileSize = 1.25f;
    public const float GroundY = 0.0f;
    public const float UnitY = 0.08f;
    public const int DemoWidth = 16;
    public const int DemoHeight = 11;

    public static Vector3 TileCenter(int x, int y, int width = DemoWidth, int height = DemoHeight)
    {
        var ox = (width - 1) * 0.5f;
        var oz = (height - 1) * 0.5f;
        return new Vector3((x - ox) * TileSize, GroundY, (y - oz) * TileSize);
    }

    public static Vector3 UnitStand(int x, int y, int width = DemoWidth, int height = DemoHeight)
    {
        var p = TileCenter(x, y, width, height);
        p.Y = UnitY;
        return p;
    }

    public static Aabb Bounds(int width = DemoWidth, int height = DemoHeight)
    {
        var halfW = width * TileSize * 0.5f;
        var halfH = height * TileSize * 0.5f;
        return new Aabb(new Vector3(-halfW, -0.4f, -halfH), new Vector3(width * TileSize, 3.2f, height * TileSize));
    }

    public static Vector3 FacingVector(Falloutmon.Core.Side side) =>
        side == Falloutmon.Core.Side.Player ? Vector3.Right : Vector3.Left;
}
