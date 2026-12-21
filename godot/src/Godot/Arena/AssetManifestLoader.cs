using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>
/// Reads the shared asset manifest without throwing. Missing files fall back to
/// CombatData keys and the documented model paths.
/// </summary>
public static class AssetManifestLoader
{
    public const string ManifestPath = "res://assets/manifest/assets.json";

    static readonly Dictionary<string, string> DefaultModels = new()
    {
        ["you"] = "res://assets/models/characters/you.glb",
        ["kilnip"] = "res://assets/models/creatures/kilnip.glb",
        ["filamoth"] = "res://assets/models/creatures/filamoth.glb",
        ["poacher"] = "res://assets/models/characters/poacher.glb",
        ["bottlenewt"] = "res://assets/models/creatures/bottlenewt.glb",
        ["sodger"] = "res://assets/models/creatures/sodger.glb",
        ["tinhorn"] = "res://assets/models/creatures/tinhorn.glb",
    };

    public static IReadOnlyDictionary<string, string> LoadModelPaths()
    {
        var paths = new Dictionary<string, string>(DefaultModels);
        try
        {
            if (!global::Godot.FileAccess.FileExists(ManifestPath)) return paths;
            using var file = global::Godot.FileAccess.Open(ManifestPath, global::Godot.FileAccess.ModeFlags.Read);
            if (file is null) return paths;
            var parsed = Json.ParseString(file.GetAsText());
            if (parsed.VariantType != Variant.Type.Dictionary) return paths;
            var root = parsed.AsGodotDictionary();
            if (!root.ContainsKey("creatures")) return paths;
            var creatures = root["creatures"].AsGodotDictionary();
            foreach (var keyVar in creatures.Keys)
            {
                var key = keyVar.AsString();
                var entryVar = creatures[keyVar];
                if (entryVar.VariantType != Variant.Type.Dictionary) continue;
                var entry = entryVar.AsGodotDictionary();
                if (!entry.ContainsKey("model")) continue;
                var model = entry["model"].AsString();
                if (string.IsNullOrWhiteSpace(model)) continue;
                paths[key] = model.StartsWith("res://") ? model : "res://assets/" + model.TrimStart('/');
            }
        }
        catch (Exception ex)
        {
            GD.PushWarning($"Arena manifest unavailable, using defaults: {ex.Message}");
        }

        return paths;
    }

    public static Node3D? TryLoadGlb(string resPath)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(resPath)) return null;
            if (!global::Godot.FileAccess.FileExists(resPath) && !ResourceLoader.Exists(resPath)) return null;

            if (ResourceLoader.Exists(resPath))
            {
                var packed = ResourceLoader.Load<PackedScene>(resPath);
                if (packed is not null)
                {
                    var instanced = packed.Instantiate();
                    if (instanced is Node3D node3d) return node3d;
                    var wrap = new Node3D { Name = "GlbWrap" };
                    wrap.AddChild(instanced);
                    return wrap;
                }
            }

            var doc = new GltfDocument();
            var state = new GltfState();
            var err = doc.AppendFromFile(resPath, state);
            if (err != Error.Ok) return null;
            var generated = doc.GenerateScene(state);
            if (generated is Node3D scene) return scene;
            if (generated is null) return null;
            var holder = new Node3D { Name = "GlbWrap" };
            holder.AddChild(generated);
            return holder;
        }
        catch (Exception ex)
        {
            GD.PushWarning($"Arena GLB load failed for {resPath}: {ex.Message}");
            return null;
        }
    }
}
