using System.Diagnostics;

namespace Falloutmon.Godot.Audio;

/// <summary>
/// Detects a live Godot native runtime without calling Godot APIs.
/// Managed GodotSharp can load in a plain .NET process; native calls there can crash.
/// </summary>
public static class GodotRuntime
{
    static readonly Lazy<bool> Cached = new(Detect);

    public static bool IsAvailable => Cached.Value;

    static bool Detect()
    {
        try
        {
            var processPath = Environment.ProcessPath ?? "";
            if (IsGodotHostBinary(processPath))
                return true;

            foreach (ProcessModule module in Process.GetCurrentProcess().Modules)
            {
                if (IsNativeGodotLibrary(module.ModuleName, module.FileName))
                    return true;
            }

            if (File.Exists("/proc/self/maps"))
            {
                foreach (var line in File.ReadLines("/proc/self/maps"))
                {
                    if (IsNativeGodotLibrary(Path.GetFileName(line), line))
                        return true;
                }
            }
        }
        catch
        {
            return false;
        }

        return false;
    }

    static bool IsGodotHostBinary(string path)
    {
        var name = Path.GetFileNameWithoutExtension(path);
        if (string.IsNullOrEmpty(name)) return false;
        return name.Contains("godot", StringComparison.OrdinalIgnoreCase);
    }

    static bool IsNativeGodotLibrary(string? moduleName, string? path)
    {
        var name = (moduleName ?? "") + " " + (path ?? "");
        if (name.Contains("godotsharp_", StringComparison.OrdinalIgnoreCase)) return true;
        if (name.Contains("libgodotsharp", StringComparison.OrdinalIgnoreCase)) return true;
        if (name.Contains("libgodot.", StringComparison.OrdinalIgnoreCase)) return true;
        return false;
    }
}
