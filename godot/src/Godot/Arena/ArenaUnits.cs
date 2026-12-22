using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>On-screen unit views. Positions and HP stay here while events play back.</summary>
public sealed class ArenaUnits
{
    readonly ArenaMaterials _mats;
    readonly Node3D _root;
    readonly Dictionary<int, UnitView> _views = new();
    readonly IReadOnlyDictionary<string, string> _models;
    /// <summary>The sculpts are about a metre tall; tiles are 1.25 m and are seen from high up.</summary>
    const float ModelScale = 1.2f;
    int _width = ArenaLayout.DemoWidth;
    int _height = ArenaLayout.DemoHeight;

    public Node3D Root => _root;
    public IReadOnlyDictionary<int, UnitView> Views => _views;

    public ArenaUnits(ArenaMaterials mats)
    {
        _mats = mats;
        _root = new Node3D { Name = "Units" };
        _models = AssetManifestLoader.LoadModelPaths();
    }

    public void SyncAll(CombatState snapshot, bool snapPositions)
    {
        _width = snapshot.Width;
        _height = snapshot.Height;
        foreach (var unit in snapshot.Units)
        {
            if (!_views.TryGetValue(unit.Id, out var view))
            {
                view = Spawn(unit);
                _views[unit.Id] = view;
            }

            view.MaxHp = unit.MaxHp;
            view.Hp = unit.Hp;
            view.Side = unit.Side;
            if (snapPositions)
            {
                view.X = unit.X;
                view.Y = unit.Y;
                view.Root.Position = ArenaLayout.UnitStand(unit.X, unit.Y, _width, _height);
            }

            view.Root.Visible = unit.Hp > 0 || view.Fainting;
            if (unit.Hp <= 0 && !view.Fainting)
                view.Root.Visible = false;
        }
    }

    public UnitView? Get(int id) => _views.TryGetValue(id, out var view) ? view : null;

    public Vector3 WorldOf(int id)
    {
        var view = Get(id);
        return view?.Root.Position ?? Vector3.Zero;
    }

    public void FaceToward(int id, Vector3 target)
    {
        var view = Get(id);
        if (view is null) return;
        var from = view.Root.Position;
        var dir = target - from;
        dir.Y = 0f;
        if (dir.LengthSquared() < 0.0001f) return;
        view.Root.LookAt(from + dir, Vector3.Up, useModelFront: true); // glTF models face +Z
    }

    public void FaceDefault(UnitView view)
    {
        var dir = ArenaLayout.FacingVector(view.Side);
        view.Root.LookAt(view.Root.Position + dir, Vector3.Up, useModelFront: true);
    }

    public void SetSelected(int? id)
    {
        foreach (var view in _views.Values)
            view.SetSelected(id is { } selected && view.Id == selected);
    }

    public void Flash(int id)
    {
        var view = Get(id);
        view?.Flash();
    }

    UnitView Spawn(Unit unit)
    {
        var root = new Node3D { Name = $"Unit_{unit.Id}_{unit.Key}" };
        Node3D body;
        var path = _models.TryGetValue(unit.Key, out var modelPath) ? modelPath : "";
        var loaded = AssetManifestLoader.TryLoadGlb(path);
        if (loaded is not null)
        {
            body = loaded;
            body.Name = "Model";
            body.Scale = Vector3.One * ModelScale;
        }
        else
        {
            body = ProceduralCreatures.Build(unit.Key, unit.Side, _mats);
        }

        root.AddChild(body);
        var select = new MeshInstance3D
        {
            Name = "SelectRing",
            Mesh = new TorusMesh { InnerRadius = 0.50f, OuterRadius = 0.60f },
            MaterialOverride = _mats.Unit(ArenaMaterials.TeamRim(unit.Side), ArenaMaterials.TeamRim(unit.Side), ArenaMaterials.TeamRim(unit.Side), 0.8f),
            Position = new Vector3(0f, 0.05f, 0f),
            Visible = false,
        };
        root.AddChild(select);
        root.AddChild(new MeshInstance3D
        {
            Name = "TeamDisc",
            Mesh = new CylinderMesh { TopRadius = 0.46f, BottomRadius = 0.46f, Height = 0.02f },
            MaterialOverride = new StandardMaterial3D
            {
                ShadingMode = BaseMaterial3D.ShadingModeEnum.Unshaded,
                Transparency = BaseMaterial3D.TransparencyEnum.Alpha,
                AlbedoColor = ArenaMaterials.TeamRim(unit.Side) with { A = 0.55f },
            },
            Position = new Vector3(0f, 0.06f, 0f),
        });
        var bar = new MeshInstance3D
        {
            Name = "HpBar",
            Mesh = new QuadMesh { Size = new Vector2(1.0f, 0.16f) },
            MaterialOverride = _mats.HpBar(unit.Side),
            Position = new Vector3(0f, 1.85f, 0f),
            CastShadow = GeometryInstance3D.ShadowCastingSetting.Off,
        };
        root.AddChild(bar);
        _root.AddChild(root);

        var view = new UnitView(unit.Id, unit.Key, unit.Side, root, body, select, bar)
        {
            MaxHp = unit.MaxHp,
            X = unit.X,
            Y = unit.Y,
            Hp = unit.Hp,
        };
        root.Position = ArenaLayout.UnitStand(unit.X, unit.Y, _width, _height);
        FaceDefault(view);
        return view;
    }
}

public sealed class UnitView
{
    public int Id { get; }
    public string Key { get; }
    public Falloutmon.Core.Side Side { get; set; }
    public Node3D Root { get; }
    public Node3D Body { get; }
    public MeshInstance3D SelectRing { get; }
    public int X { get; set; }
    public int Y { get; set; }
    public int MaxHp { get; set; }
    public int Hp
    {
        get => _hp;
        set
        {
            _hp = value;
            _hpBar.SetShaderParameter("fill", MaxHp > 0 ? Mathf.Clamp(value / (float)MaxHp, 0f, 1f) : 0f);
        }
    }

    readonly ShaderMaterial _hpBar;
    int _hp;

    static readonly StandardMaterial3D FlashOverlay = new()
    {
        ShadingMode = BaseMaterial3D.ShadingModeEnum.Unshaded,
        Transparency = BaseMaterial3D.TransparencyEnum.Alpha,
        AlbedoColor = new Color(1f, 1f, 1f, 0.75f),
    };
    public bool Fainting { get; set; }

    public UnitView(int id, string key, Falloutmon.Core.Side side, Node3D root, Node3D body, MeshInstance3D selectRing, MeshInstance3D hpBar)
    {
        _hpBar = (ShaderMaterial)hpBar.MaterialOverride;
        Id = id;
        Key = key;
        Side = side;
        Root = root;
        Body = body;
        SelectRing = selectRing;
    }

    public void SetSelected(bool on) => SelectRing.Visible = on;

    public void Flash()
    {
        ApplyFlash(Body, 1f);
    }

    public void ClearFlash()
    {
        ApplyFlash(Body, 0f);
    }

    static void ApplyFlash(Node node, float amount)
    {
        if (node is MeshInstance3D mi)
        {
            if (mi.MaterialOverride is ShaderMaterial sm) sm.SetShaderParameter("hit_flash", amount);
            else mi.MaterialOverlay = amount > 0f ? FlashOverlay : null; // .glb models keep their own materials
        }
        foreach (var child in node.GetChildren())
            ApplyFlash(child, amount);
    }
}
