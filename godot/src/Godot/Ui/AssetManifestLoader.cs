using System.Text.Json;
using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Ui;

/// <summary>Richer stage-side asset row. Core <see cref="CreatureAssets"/> stays the port contract.</summary>
public sealed record StageCreatureAssets(
    string Key,
    string Kind,
    string? Type,
    string ModelGlb,
    string Albedo,
    string? Orm,
    string? Portrait,
    string? Vfx,
    bool ModelPresent,
    bool AlbedoPresent,
    bool PortraitPresent);

/// <summary>Loads <c>assets.json</c> and resolves paths with on-disk fallbacks.</summary>
public static class AssetManifestLoader
{
    public const string ManifestPath = "res://assets/manifest/assets.json";
    public const string AssetRoot = "res://assets/";

    static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        ReadCommentHandling = JsonCommentHandling.Skip,
        AllowTrailingCommas = true,
    };

    public static AssetManifest LoadCoreManifest() => ToCore(LoadCatalog());

    public static IReadOnlyDictionary<string, StageCreatureAssets> LoadCatalog()
    {
        var parsed = TryReadManifest();
        var catalog = new Dictionary<string, StageCreatureAssets>(StringComparer.Ordinal);
        foreach (var key in CombatData.SpeciesByKey.Keys)
            catalog[key] = Resolve(key, parsed);
        return catalog;
    }

    public static AssetManifest ToCore(IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        var creatures = new Dictionary<string, CreatureAssets>(StringComparer.Ordinal);
        foreach (var (key, row) in catalog)
            creatures[key] = new CreatureAssets(row.Key, row.ModelGlb, row.Albedo, row.Portrait);
        return new AssetManifest(creatures);
    }

    public static bool ResourcePresent(string resPath)
    {
        if (string.IsNullOrWhiteSpace(resPath)) return false;
        if (ResourceLoader.Exists(resPath) || global::Godot.FileAccess.FileExists(resPath)) return true;
        var global = ProjectSettings.GlobalizePath(resPath);
        return System.IO.File.Exists(global);
    }

    public static string ToResPath(string path)
    {
        if (string.IsNullOrWhiteSpace(path)) return path;
        if (path.StartsWith("res://", StringComparison.Ordinal)) return path;
        var trimmed = path.Replace('\\', '/').TrimStart('/');
        if (trimmed.StartsWith("assets/", StringComparison.Ordinal)) return "res://" + trimmed;
        return AssetRoot + trimmed;
    }

    static StageCreatureAssets Resolve(string key, ManifestFile? file)
    {
        var fallback = Fallback(key);
        ManifestCreature? row = null;
        file?.Creatures?.TryGetValue(key, out row);

        var model = ToResPath(row?.Model ?? fallback.Model!);
        var albedo = ToResPath(row?.Albedo ?? fallback.Albedo!);
        var orm = string.IsNullOrWhiteSpace(row?.Orm) ? ToResPath(fallback.Orm!) : ToResPath(row!.Orm!);
        var portrait = string.IsNullOrWhiteSpace(row?.Portrait) ? ToResPath(fallback.Portrait!) : ToResPath(row!.Portrait!);
        var vfx = row?.Vfx ?? fallback.Vfx;
        if (!string.IsNullOrWhiteSpace(vfx) && !vfx.StartsWith("res://", StringComparison.Ordinal))
            vfx = ToResPath(vfx);

        return new StageCreatureAssets(
            key,
            row?.Kind ?? fallback.Kind ?? "creature",
            row?.Type ?? fallback.Type,
            model,
            albedo,
            orm,
            portrait,
            vfx,
            ResourcePresent(model),
            ResourcePresent(albedo),
            ResourcePresent(portrait));
    }

    static ManifestFile? TryReadManifest()
    {
        try
        {
            string? json = null;
            if (global::Godot.FileAccess.FileExists(ManifestPath))
                json = global::Godot.FileAccess.GetFileAsString(ManifestPath);
            else
            {
                var global = ProjectSettings.GlobalizePath(ManifestPath);
                if (System.IO.File.Exists(global))
                    json = System.IO.File.ReadAllText(global);
            }

            if (string.IsNullOrWhiteSpace(json)) return null;
            return JsonSerializer.Deserialize<ManifestFile>(json, JsonOptions);
        }
        catch (Exception ex)
        {
            GD.PushWarning($"Stage manifest fallback: {ex.Message}");
            return null;
        }
    }

    static ManifestCreature Fallback(string key)
    {
        var species = CombatData.SpeciesByKey[key];
        var character = key is "you" or "poacher";
        var folder = character ? "models/characters" : "models/creatures";
        var type = species.Type?.ToString();
        return new ManifestCreature
        {
            Key = key,
            Kind = character ? "character" : "creature",
            Type = type,
            Model = $"{folder}/{key}.glb",
            Albedo = $"textures/creatures/{key}_albedo.png",
            Orm = $"textures/creatures/{key}_orm.png",
            Portrait = $"ui/icons/{key}_portrait.png",
            Vfx = type is null ? null : $"vfx/{type.ToLowerInvariant()}",
        };
    }

    sealed class ManifestFile
    {
        public Dictionary<string, ManifestCreature>? Creatures { get; set; }
    }

    sealed class ManifestCreature
    {
        public string? Key { get; set; }
        public string? Kind { get; set; }
        public string? Type { get; set; }
        public string? Model { get; set; }
        public string? Albedo { get; set; }
        public string? Orm { get; set; }
        public string? Portrait { get; set; }
        public string? Vfx { get; set; }
    }
}
