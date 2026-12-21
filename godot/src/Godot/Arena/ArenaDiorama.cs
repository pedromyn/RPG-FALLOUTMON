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
        AddRuinSilhouette(new Vector3(-hx - 1.8f, 0f, -hz + 1.2f), 2.4f);
        AddRuinSilhouette(new Vector3(hx + 2.1f, 0f, hz - 1.6f), 2.8f);
        AddRuinSilhouette(new Vector3(hx + 1.4f, 0f, -hz - 1.5f), 1.9f);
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

    void AddRuinSilhouette(Vector3 pos, float height)
    {
        _root.AddChild(new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = new Vector3(1.1f, height, 0.7f) },
            MaterialOverride = _mats.Ruin,
            Position = pos + new Vector3(0f, height * 0.5f - 0.2f, 0f),
        });
        _root.AddChild(new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = new Vector3(0.45f, height * 0.55f, 0.45f) },
            MaterialOverride = _mats.Ruin,
            Position = pos + new Vector3(0.7f, height * 0.28f - 0.2f, 0.2f),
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
            Terrain.Water => mats.Path,
            Terrain.Tree => mats.Grass,
            Terrain.Ruin => mats.Path,
            _ => mats.Grass,
        };
        _ground.Position = new Vector3(0f, tile.Terrain == Terrain.Water ? 0.01f : 0.04f, 0f);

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
                Mesh = new PlaneMesh { Size = new Vector2(ArenaLayout.TileSize * 0.96f, ArenaLayout.TileSize * 0.96f) },
                MaterialOverride = _mats.Water,
                Position = new Vector3(0f, 0.07f, 0f),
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
            for (var i = 0; i < 11; i++)
            {
                var blade = new MeshInstance3D
                {
                    Mesh = new BoxMesh { Size = new Vector3(0.07f, 0.48f + (float)rng.NextDouble() * 0.22f, 0.05f) },
                    MaterialOverride = _mats.Tall,
                    Position = new Vector3(
                        ((float)rng.NextDouble() - 0.5f) * 0.8f,
                        0.28f,
                        ((float)rng.NextDouble() - 0.5f) * 0.8f),
                    RotationDegrees = new Vector3(0f, (float)rng.NextDouble() * 180f, ((float)rng.NextDouble() - 0.5f) * 12f),
                };
                _cover.AddChild(blade);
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

        if (terrain == Terrain.Tree)
        {
            _blocker.AddChild(new MeshInstance3D
            {
                Mesh = new CylinderMesh { TopRadius = 0.08f, BottomRadius = 0.12f, Height = 0.7f },
                MaterialOverride = _mats.TreeBark,
                Position = new Vector3(0f, 0.42f, 0f),
            });
            _blocker.AddChild(new MeshInstance3D
            {
                Mesh = new SphereMesh { Radius = 0.38f, Height = 0.62f },
                MaterialOverride = _mats.TreeLeaf,
                Position = new Vector3(0f, 0.92f, 0f),
            });
        }
        else
        {
            _blocker.AddChild(new MeshInstance3D
            {
                Mesh = new BoxMesh { Size = new Vector3(0.85f, 0.72f, 0.7f) },
                MaterialOverride = _mats.Ruin,
                Position = new Vector3(0f, 0.42f, 0f),
            });
            _blocker.AddChild(new MeshInstance3D
            {
                Mesh = new BoxMesh { Size = new Vector3(0.4f, 0.28f, 0.35f) },
                MaterialOverride = _mats.Scrap,
                Position = new Vector3(0.22f, 0.86f, -0.1f),
            });
        }
    }

    void SetFire(bool on)
    {
        if (on && _fire is null)
        {
            _fire = new Node3D { Name = "Fire" };
            for (var i = 0; i < 3; i++)
            {
                _fire.AddChild(new MeshInstance3D
                {
                    Mesh = new QuadMesh { Size = new Vector2(0.28f, 0.55f) },
                    MaterialOverride = _mats.Fire,
                    Position = new Vector3((i - 1) * 0.12f, 0.38f, (i % 2) * 0.08f),
                    RotationDegrees = new Vector3(0f, i * 55f, 0f),
                });
            }
            Root.AddChild(_fire);

            _ember = new OmniLight3D
            {
                Name = "EmberLight",
                LightColor = new Color(1f, 0.48f, 0.16f),
                LightEnergy = 1.6f,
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
