using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Input;

/// <summary>
/// Raycasts the 3D arena onto the combat grid. Prefers physics colliders when present,
/// otherwise intersects the grid plane. Hover uses edge hysteresis so the telegraph stays still.
/// </summary>
public sealed class GridPicker
{
    public const float HoverStick = 0.16f;
    const float RayLength = 4000f;

    Pos? _hover;
    bool _pointerOnGrid;

    public Pos? Hover => _hover;
    public bool PointerOnGrid => _pointerOnGrid;
    public Vector3 LastHit { get; private set; }

    public void Clear()
    {
        _hover = null;
        _pointerOnGrid = false;
    }

    public void SetHover(Pos? tile)
    {
        _hover = tile;
        _pointerOnGrid = tile is not null;
    }

    public bool UpdateFromPointer(Viewport viewport, Camera3D camera, ArenaGrid grid, World3D? world)
    {
        var mouse = viewport.GetMousePosition();
        var from = camera.ProjectRayOrigin(mouse);
        var dir = camera.ProjectRayNormal(mouse);
        if (!TryHit(from, dir, grid, world, out var hit))
        {
            return ReleaseIfOutside(grid);
        }

        LastHit = hit;
        return ApplyHit(hit, grid);
    }

    public bool TryHit(Vector3 from, Vector3 dir, ArenaGrid grid, World3D? world, out Vector3 hit)
    {
        if (world is not null && TryPhysics(world, from, dir, grid, out hit))
            return true;
        return TryPlane(from, dir, grid, out hit);
    }

    bool ApplyHit(Vector3 hit, ArenaGrid grid)
    {
        var local = hit - grid.Origin;
        var fx = local.X / grid.TileSize;
        var fy = local.Z / grid.TileSize;

        if (_hover is { } current && StillOnTile(fx, fy, current))
        {
            _pointerOnGrid = true;
            return false;
        }

        if (!grid.TryWorldToTile(hit, out var tile))
            return ReleaseIfOutside(grid);

        var changed = _hover is not { } prev || prev.X != tile.X || prev.Y != tile.Y;
        _hover = tile;
        _pointerOnGrid = true;
        return changed;
    }

    bool ReleaseIfOutside(ArenaGrid grid)
    {
        if (_hover is { } current && _pointerOnGrid)
        {
            var local = LastHit - grid.Origin;
            var fx = local.X / grid.TileSize;
            var fy = local.Z / grid.TileSize;
            if (StillOnTile(fx, fy, current))
                return false;
        }

        if (_hover is null && !_pointerOnGrid) return false;
        _hover = null;
        _pointerOnGrid = false;
        return true;
    }

    static bool StillOnTile(float fx, float fy, Pos tile) =>
        fx >= tile.X - HoverStick
        && fx <= tile.X + 1f + HoverStick
        && fy >= tile.Y - HoverStick
        && fy <= tile.Y + 1f + HoverStick;

    static bool TryPhysics(World3D world, Vector3 from, Vector3 dir, ArenaGrid grid, out Vector3 hit)
    {
        hit = default;
        var space = world.DirectSpaceState;
        if (space is null) return false;

        var query = PhysicsRayQueryParameters3D.Create(from, from + dir * RayLength);
        query.CollideWithAreas = true;
        query.CollideWithBodies = true;
        var result = space.IntersectRay(query);
        if (result.Count == 0) return false;

        hit = result["position"].AsVector3();
        if (result.TryGetValue("collider", out var colliderVar)
            && colliderVar.AsGodotObject() is Node collider
            && TryMetaTile(collider, grid, out var tile))
        {
            hit = grid.TileCenter(tile, hit.Y);
        }

        return true;
    }

    static bool TryPlane(Vector3 from, Vector3 dir, ArenaGrid grid, out Vector3 hit)
    {
        hit = default;
        if (Mathf.Abs(dir.Y) < 0.0001f) return false;
        var planeY = grid.Origin.Y;
        var t = (planeY - from.Y) / dir.Y;
        if (t < 0f) return false;
        hit = from + dir * t;
        var local = hit - grid.Origin;
        return local.X >= -grid.TileSize && local.Z >= -grid.TileSize
            && local.X <= (grid.Width + 1) * grid.TileSize
            && local.Z <= (grid.Height + 1) * grid.TileSize;
    }

    static bool TryMetaTile(Node node, ArenaGrid grid, out Pos tile)
    {
        for (var n = node; n is not null; n = n.GetParent())
        {
            if (n.HasMeta("tile_x") && n.HasMeta("tile_y"))
            {
                var x = n.GetMeta("tile_x").AsInt32();
                var y = n.GetMeta("tile_y").AsInt32();
                if (grid.InBounds(x, y))
                {
                    tile = new Pos(x, y);
                    return true;
                }
            }

            if (n.HasMeta("grid_x") && n.HasMeta("grid_y"))
            {
                var x = n.GetMeta("grid_x").AsInt32();
                var y = n.GetMeta("grid_y").AsInt32();
                if (grid.InBounds(x, y))
                {
                    tile = new Pos(x, y);
                    return true;
                }
            }
        }

        tile = default;
        return false;
    }
}
