using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>Tactical overlays driven only by Telegraph / snapshot, never by local rule math.</summary>
public sealed class ArenaHighlights
{
    readonly ArenaMaterials _mats;
    readonly Node3D _root;
    readonly List<MeshInstance3D> _pool = new();
    readonly MeshInstance3D _hover;
    int _width = ArenaLayout.DemoWidth;
    int _height = ArenaLayout.DemoHeight;

    public Node3D Root => _root;

    public ArenaHighlights(ArenaMaterials mats)
    {
        _mats = mats;
        _root = new Node3D { Name = "Highlights" };
        _hover = MakeQuad(new Color(1f, 0.92f, 0.45f, 0.55f));
        _hover.Visible = false;
        _hover.Name = "Hover";
        _root.AddChild(_hover);
    }

    public void SetGrid(int width, int height)
    {
        _width = width;
        _height = height;
    }

    public void Show(Telegraph telegraph, CombatState? snapshot)
    {
        var needed = telegraph.Reachable.Count + telegraph.Targets.Count + telegraph.Path.Count + (telegraph.Range?.Count ?? 0);
        EnsurePool(needed);
        var i = 0;

        var healAim = telegraph.Text.Contains("green", StringComparison.OrdinalIgnoreCase)
            || telegraph.Hits.Any(h => h.Dmg < 0);

        foreach (var p in telegraph.Range ?? [])
            if (!telegraph.Targets.Contains(p))
                Place(_pool[i++], p, new Color(1f, 1f, 1f, 0.22f));
        foreach (var p in telegraph.Reachable)
            if (!telegraph.Path.Contains(p))
                Place(_pool[i++], p, new Color(0.40f, 0.78f, 1f, 0.50f));
        foreach (var p in telegraph.Targets)
            Place(_pool[i++], p, healAim ? new Color(0.30f, 0.95f, 0.40f, 0.85f) : new Color(1f, 0.22f, 0.16f, 0.85f), 0.65f);
        foreach (var p in telegraph.Path)
            Place(_pool[i++], p, new Color(1f, 0.88f, 0.30f, 0.90f), 0.45f);

        for (; i < _pool.Count; i++)
            _pool[i].Visible = false;

        if (telegraph.Path.Count > 0)
            Hover(telegraph.Path[^1]);
        else if (telegraph.Hits.Count > 0 && snapshot is not null)
        {
            var unit = snapshot.UnitById(telegraph.Hits[0].UnitId);
            Hover(unit.Position);
        }
        else
            _hover.Visible = false;
    }

    public void Hover(Pos pos)
    {
        _hover.Visible = true;
        _hover.Position = ArenaLayout.TileCenter(pos.X, pos.Y, _width, _height) + new Vector3(0f, 0.11f, 0f);
    }

    public void ClearHover() => _hover.Visible = false;

    /// <param name="fill">How solid the middle is. Targets and paths must read through tall grass.</param>
    void Place(MeshInstance3D quad, Pos pos, Color tint, float fill = 0.22f)
    {
        quad.Visible = true;
        quad.Position = ArenaLayout.TileCenter(pos.X, pos.Y, _width, _height) + new Vector3(0f, 0.10f, 0f);
        if (quad.MaterialOverride is not ShaderMaterial sm) return;
        sm.SetShaderParameter("tint", tint);
        sm.SetShaderParameter("fill", fill);
    }

    void EnsurePool(int count)
    {
        while (_pool.Count < count)
        {
            var quad = MakeQuad(new Color(0.25f, 0.55f, 1f, 0.42f));
            quad.Visible = false;
            _root.AddChild(quad);
            _pool.Add(quad);
        }
    }

    MeshInstance3D MakeQuad(Color tint)
    {
        return new MeshInstance3D
        {
            Mesh = new PlaneMesh { Size = new Vector2(ArenaLayout.TileSize * 0.92f, ArenaLayout.TileSize * 0.92f) },
            MaterialOverride = _mats.Highlight(tint),
        };
    }
}
