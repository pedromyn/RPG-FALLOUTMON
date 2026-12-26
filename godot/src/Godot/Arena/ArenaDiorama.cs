using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>Builds the 16×11 diorama: terrain plates, cover, water, ruins, scrap frame.</summary>
public sealed class ArenaDiorama
{
    readonly ArenaMaterials _mats;
    readonly Node3D _root;
    readonly Dictionary<int, TileVisual> _tiles = new();
    CombatState? _state;

    public Node3D Root => _root;

    public ArenaDiorama(ArenaMaterials mats)
    {
        _mats = mats;
        _root = new Node3D { Name = "Diorama" };
    }

    public void Build(CombatState snapshot)
    {
        _state = snapshot;
        BuildBase(snapshot.Width, snapshot.Height);
        BuildFrame(snapshot.Width, snapshot.Height);
        for (var y = 0; y < snapshot.Height; y++)
        for (var x = 0; x < snapshot.Width; x++)
            SpawnTile(snapshot, x, y);
        Sync(snapshot);
    }

    public void Sync(CombatState snapshot)
    {
        _state = snapshot;
        for (var y = 0; y < snapshot.Height; y++)
        for (var x = 0; x < snapshot.Width; x++)
            ApplyTile(x, y, snapshot.TileAt(x, y), snapshot.Width);
    }

    public void ApplyTile(int x, int y, Tile tile, int width)
    {
        var key = y * width + x;
        if (!_tiles.TryGetValue(key, out var vis)) return;
        vis.Apply(tile, _mats);
    }

    public TileVisual? VisualAt(int x, int y, int width) =>
        _tiles.TryGetValue(y * width + x, out var vis) ? vis : null;

    void SpawnTile(CombatState snapshot, int x, int y)
    {
        var tile = snapshot.TileAt(x, y);
        var vis = new TileVisual(x, y, snapshot.Width, snapshot.Height, _mats);
        vis.Build(tile);
        _root.AddChild(vis.Root);
        _tiles[snapshot.Index(x, y)] = vis;
    }

    void BuildBase(int width, int height)
    {
        var size = new Vector3(width * ArenaLayout.TileSize + 1.6f, 0.45f, height * ArenaLayout.TileSize + 1.6f);
        var slab = new MeshInstance3D
        {
            Name = "DioramaSlab",
            Mesh = new BoxMesh { Size = size },
            MaterialOverride = _mats.Scrap,
            Position = new Vector3(0f, -0.28f, 0f),
        };
        _root.AddChild(slab);

        var lip = new MeshInstance3D
        {
            Name = "DioramaLip",
            Mesh = new BoxMesh { Size = new Vector3(size.X + 0.35f, 0.12f, size.Z + 0.35f) },
            MaterialOverride = _mats.Ruin,
            Position = new Vector3(0f, -0.08f, 0f),
        };
        _root.AddChild(lip);
    }

    void BuildFrame(int width, int height)
    {
        var hx = width * ArenaLayout.TileSize * 0.5f + 0.55f;
        var hz = height * ArenaLayout.TileSize * 0.5f + 0.55f;
        AddScrapRail(new Vector3(0f, 0.18f, -hz), new Vector3(hx * 2f, 0.08f, 0.08f));
        AddScrapRail(new Vector3(0f, 0.18f, hz), new Vector3(hx * 2f, 0.08f, 0.08f));
        AddScrapRail(new Vector3(-hx, 0.18f, 0f), new Vector3(0.08f, 0.08f, hz * 2f));
        AddScrapRail(new Vector3(hx, 0.18f, 0f), new Vector3(0.08f, 0.08f, hz * 2f));

        AddPipe(new Vector3(-hx + 0.2f, 0.55f, -hz + 0.2f), 1.1f);
        AddPipe(new Vector3(hx - 0.2f, 0.7f, hz - 0.3f), 1.4f);
        // Old walls along the far side and corners only: nothing tall stands between the camera and the grid.
        var rng = new Random(2077);
        for (var x = -hx - 1f; x <= hx + 1f; x += 1.55f)
        {
            if (rng.Next(5) == 0) continue;
            var pillar = rng.Next(4) == 0;
            AddBackdrop(pillar ? "arenas/ruin_pillar" : "arenas/ruin_wall", new Vector3(x, -0.1f, -hz - 0.9f + (float)rng.NextDouble() * 0.3f), 1f + (float)rng.NextDouble() * 0.25f, 0f);
        }
        for (var z = -hz; z <= hz * 0.4f; z += 1.9f)
        {
            if (rng.Next(3) > 0) AddBackdrop("arenas/ruin_wall", new Vector3(-hx - 0.9f, -0.1f, z), 0.95f, 90f);
            if (rng.Next(3) > 0) AddBackdrop("arenas/ruin_wall", new Vector3(hx + 0.9f, -0.1f, z), 0.95f, 90f);
        }
        AddBackdrop("props/tree_overgrown", new Vector3(-hx - 2.6f, -0.3f, -hz - 1.6f), 1.5f, 40f);
        AddBackdrop("props/tree_overgrown", new Vector3(hx + 2.2f, -0.3f, -hz - 2.0f), 1.7f, 160f);
        AddBackdrop("props/scrap_relic", new Vector3(hx + 1.4f, -0.1f, hz * 0.7f), 1.8f, 70f);

        // Moss-green ground so the arena sits in a landscape instead of floating in the sky.
        _root.AddChild(new MeshInstance3D
        {
            Name = "Surroundings",
            Mesh = new PlaneMesh { Size = new Vector2(160f, 160f) },
            MaterialOverride = _mats.Grass,
            Position = new Vector3(0f, -0.42f, 0f),
        });
    }

    void AddBackdrop(string model, Vector3 at, float scale, float turn)
    {
        if (TileVisual.Prop(model, at, scale, turn) is { } prop) _root.AddChild(prop);
    }

    void AddScrapRail(Vector3 pos, Vector3 size)
    {
        _root.AddChild(new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = size },
            MaterialOverride = _mats.Scrap,
            Position = pos,
        });
    }

    void AddPipe(Vector3 pos, float height)
    {
        _root.AddChild(new MeshInstance3D
        {
            Mesh = new CylinderMesh { TopRadius = 0.09f, BottomRadius = 0.11f, Height = height },
            MaterialOverride = _mats.Scrap,
            Position = pos,
        });
        _root.AddChild(new MeshInstance3D
        {
            Mesh = new CylinderMesh { TopRadius = 0.13f, BottomRadius = 0.13f, Height = 0.08f },
            MaterialOverride = _mats.Ruin,
            Position = pos + new Vector3(0f, height * 0.5f, 0f),
        });
    }
}

public sealed class TileVisual
{
    public Node3D Root { get; }
    public int X { get; }
    public int Y { get; }
    public Tile Current { get; private set; }

    readonly ArenaMaterials _mats;
    MeshInstance3D _ground = null!;
    MeshInstance3D? _water;
    Node3D? _cover;
    Node3D? _blocker;
    Node3D? _fire;
    OmniLight3D? _ember;
    GpuParticles3D? _embers;
    readonly int _width;
    readonly int _height;

    public TileVisual(int x, int y, int width, int height, ArenaMaterials mats)
    {
        X = x;
        Y = y;
        _width = width;
        _height = height;
        _mats = mats;
        Root = new Node3D
        {
            Name = $"Tile_{x}_{y}",
            Position = ArenaLayout.TileCenter(x, y, width, height),
        };
    }

    public void Build(Tile tile)
    {
        _ground = new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = new Vector3(ArenaLayout.TileSize * 0.98f, 0.08f, ArenaLayout.TileSize * 0.98f) },
            Position = new Vector3(0f, 0.04f, 0f),
        };
        Root.AddChild(_ground);
        Apply(tile, _mats);
    }

    public void Apply(Tile tile, ArenaMaterials mats)
    {
        Current = tile;
        _ground.MaterialOverride = tile.Terrain switch
        {
            Terrain.Path => mats.Path,
            Terrain.Tall => mats.Tall,
            Terrain.Ash => mats.Ash,
            Terrain.Water => mats.Bed,
            Terrain.Tree => mats.Grass,
            Terrain.Ruin => mats.Path,
            _ => mats.Grass,
        };
        _ground.Position = new Vector3(0f, tile.Terrain == Terrain.Water ? -0.06f : 0.04f, 0f);

        SetWater(tile.Terrain == Terrain.Water);
        SetTall(tile.Terrain == Terrain.Tall && tile.Fire == 0);
        SetBlocker(tile.Terrain);
        SetFire(tile.Fire > 0);
        if (tile.Terrain == Terrain.Ash)
            ScatterAsh();
    }

    void SetWater(bool on)
    {
        if (on && _water is null)
        {
            _water = new MeshInstance3D
            {
                Name = "Water",
                Mesh = new PlaneMesh { Size = new Vector2(ArenaLayout.TileSize, ArenaLayout.TileSize) },
                MaterialOverride = _mats.Water,
                Position = new Vector3(0f, 0.03f, 0f),
            };
            Root.AddChild(_water);
        }
        if (_water is not null) _water.Visible = on;
    }

    void SetTall(bool on)
    {
        if (on && _cover is null)
        {
            _cover = new Node3D { Name = "TallGrass" };
            var rng = new Random(X * 73856093 ^ Y * 19349663);
            for (var i = 0; i < 5; i++)
            {
                // Low enough that a unit standing in it still shows its body.
                var at = new Vector3((i % 2 == 0 ? -0.3f : 0.3f) + Jitter(rng), 0.06f, (i - 2) * 0.24f + Jitter(rng));
                if (Prop("props/tall_grass_clump", at, 0.72f + (float)rng.NextDouble() * 0.2f, (float)rng.NextDouble() * 360f) is { } clump)
                    _cover.AddChild(clump);
            }
            Root.AddChild(_cover);
        }
        if (_cover is not null) _cover.Visible = on;
    }

    void SetBlocker(Terrain terrain)
    {
        var need = terrain is Terrain.Tree or Terrain.Ruin;
        if (!need)
        {
            if (_blocker is not null) _blocker.Visible = false;
            return;
        }

        if (_blocker is null)
        {
            _blocker = new Node3D { Name = "Blocker" };
            Root.AddChild(_blocker);
        }
        foreach (var child in _blocker.GetChildren())
            child.QueueFree();
        _blocker.Visible = true;

        var rng = new Random(X * 7919 ^ Y * 104729);
        var turn = (float)rng.NextDouble() * 360f;
        // Scaled down so cover never hides the tile behind it.
        var prop = terrain == Terrain.Tree
            ? Prop("props/tree_overgrown", new Vector3(0f, 0.06f, 0f), 0.60f + (float)rng.NextDouble() * 0.08f, turn)
            : rng.Next(3) == 0
                ? Prop("props/scrap_relic", new Vector3(0f, 0.06f, 0f), 0.95f, turn)
                : Prop("arenas/ruin_wall", new Vector3(0f, 0.06f, 0f), 0.72f, rng.Next(2) * 90f);
        if (prop is not null) _blocker.AddChild(prop);
    }

    static float Jitter(Random rng) => ((float)rng.NextDouble() - 0.5f) * 0.16f;

    public static Node3D? Prop(string model, Vector3 at, float scale, float turn)
    {
        var node = AssetManifestLoader.TryLoadGlb($"res://assets/models/{model}.glb");
        if (node is null) return null;
        node.Position = at;
        node.Scale = Vector3.One * scale;
        node.RotationDegrees = new Vector3(0f, turn, 0f);
        return node;
    }

    void SetFire(bool on)
    {
        if (on && _fire is null)
        {
            _fire = new Node3D { Name = "Fire" };
            // Flames across the whole tile, so a burning tile reads from the default camera.
            for (var i = 0; i < 6; i++)
            {
                _fire.AddChild(new MeshInstance3D
                {
                    Mesh = new QuadMesh { Size = new Vector2(0.55f, 0.95f) },
                    MaterialOverride = _mats.Fire,
                    Position = new Vector3((i % 3 - 1) * 0.36f, 0.5f, i < 3 ? -0.24f : 0.28f),
                    RotationDegrees = new Vector3(-18f, (i % 2) * 40f - 20f, 0f),
                    CastShadow = GeometryInstance3D.ShadowCastingSetting.Off,
                });
            }
            _fire.AddChild(new MeshInstance3D
            {
                Mesh = new PlaneMesh { Size = new Vector2(ArenaLayout.TileSize * 0.94f, ArenaLayout.TileSize * 0.94f) },
                MaterialOverride = _mats.Scorch,
                Position = new Vector3(0f, 0.09f, 0f),
            });
            Root.AddChild(_fire);

            _ember = new OmniLight3D
            {
                Name = "EmberLight",
                LightColor = new Color(1f, 0.48f, 0.16f),
                LightEnergy = 2.4f,
                OmniRange = 2.4f,
                ShadowEnabled = false,
                Position = new Vector3(0f, 0.45f, 0f),
            };
            Root.AddChild(_ember);

            _embers = MakeEmbers();
            Root.AddChild(_embers);
        }

        if (_fire is not null) _fire.Visible = on;
        if (_ember is not null) _ember.Visible = on;
        if (_embers is not null) _embers.Emitting = on;
    }

    void ScatterAsh()
    {
        if (Root.HasNode("AshBits")) return;
        var bits = new Node3D { Name = "AshBits" };
        var rng = new Random(X * 31 + Y * 17);
        for (var i = 0; i < 4; i++)
        {
            bits.AddChild(new MeshInstance3D
            {
                Mesh = new BoxMesh { Size = new Vector3(0.12f, 0.03f, 0.08f) },
                MaterialOverride = _mats.Ash,
                Position = new Vector3(((float)rng.NextDouble() - 0.5f) * 0.7f, 0.09f, ((float)rng.NextDouble() - 0.5f) * 0.7f),
            });
        }
        Root.AddChild(bits);
    }

    static GpuParticles3D MakeEmbers()
    {
        var mat = new ParticleProcessMaterial
        {
            Direction = new Vector3(0f, 1f, 0f),
            Spread = 28f,
            InitialVelocityMin = 0.25f,
            InitialVelocityMax = 0.7f,
            Gravity = new Vector3(0f, 0.15f, 0f),
            ScaleMin = 0.03f,
            ScaleMax = 0.07f,
            Color = new Color(1f, 0.55f, 0.15f),
        };
        var draw = new SphereMesh { Radius = 0.035f, Height = 0.07f };
        return new GpuParticles3D
        {
            Name = "Embers",
            Amount = 10,
            Lifetime = 0.7,
            Explosiveness = 0.05f,
            ProcessMaterial = mat,
            DrawPass1 = draw,
            Position = new Vector3(0f, 0.2f, 0f),
        };
    }
}
