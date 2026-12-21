using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Ui;

internal static class HudPalette
{
    public static readonly Color Charcoal = new(0.10f, 0.09f, 0.08f, 0.94f);
    public static readonly Color Metal = new(0.18f, 0.16f, 0.13f, 0.96f);
    public static readonly Color Paper = new(0.78f, 0.71f, 0.54f, 0.96f);
    public static readonly Color PaperInk = new(0.10f, 0.07f, 0.04f);
    public static readonly Color Amber = new(0.91f, 0.64f, 0.24f);
    public static readonly Color AmberDim = new(0.62f, 0.42f, 0.16f);
    public static readonly Color Rust = new(0.62f, 0.30f, 0.16f);
    public static readonly Color Olive = new(0.38f, 0.44f, 0.26f);
    public static readonly Color Bone = new(0.93f, 0.88f, 0.74f);
    public static readonly Color Danger = new(0.86f, 0.28f, 0.18f);
    public static readonly Color Heal = new(0.46f, 0.74f, 0.32f);
    public static readonly Color Foe = new(0.72f, 0.28f, 0.22f);
    public static readonly Color Ally = new(0.42f, 0.62f, 0.78f);
    public static readonly Color Ghost = new(0.91f, 0.64f, 0.24f, 0.35f);

    public static Color TypeColor(ElementType? type) => type switch
    {
        ElementType.Ember => new Color(0.86f, 0.38f, 0.16f),
        ElementType.Tide => new Color(0.28f, 0.62f, 0.78f),
        ElementType.Bloom => new Color(0.42f, 0.68f, 0.28f),
        ElementType.Volt => new Color(0.92f, 0.80f, 0.22f),
        ElementType.Stone => new Color(0.66f, 0.64f, 0.58f),
        ElementType.Scrap => new Color(0.58f, 0.66f, 0.72f),
        _ => AmberDim,
    };
}

internal static class HudFonts
{
    static Font? _display;
    static Font? _body;
    static Font? _mono;
    static Font? _monoBold;

    public static Font Display => _display ??= Load("res://assets/ui/fonts/LiberationSans-Bold.ttf", ["Liberation Sans", "Noto Sans"]);
    public static Font Body => _body ??= Load("res://assets/ui/fonts/LiberationSans-Regular.ttf", ["Liberation Sans", "Noto Sans"]);
    public static Font Mono => _mono ??= Load("res://assets/ui/fonts/JetBrainsMono-Regular.ttf", ["JetBrains Mono", "Liberation Mono"]);
    public static Font MonoBold => _monoBold ??= Load("res://assets/ui/fonts/JetBrainsMono-Bold.ttf", ["JetBrains Mono", "Liberation Mono"]);

    static Font Load(string resPath, string[] fallbacks)
    {
        var global = ProjectSettings.GlobalizePath(resPath);
        if (System.IO.File.Exists(global))
        {
            var file = new FontFile();
            if (file.LoadDynamicFont(global) == Error.Ok) return file;
        }

        return new SystemFont { FontNames = fallbacks };
    }
}

internal static class HudTextures
{
    static readonly Dictionary<string, Texture2D?> Cache = new(StringComparer.Ordinal);

    public static Texture2D? Load(string? resPath)
    {
        if (string.IsNullOrWhiteSpace(resPath)) return null;
        if (Cache.TryGetValue(resPath, out var cached)) return cached;

        Texture2D? texture = null;
        if (ResourceLoader.Exists(resPath))
            texture = GD.Load<Texture2D>(resPath);

        if (texture is null)
        {
            var global = ProjectSettings.GlobalizePath(resPath);
            if (System.IO.File.Exists(global))
            {
                var image = new Image();
                if (image.Load(global) == Error.Ok)
                    texture = ImageTexture.CreateFromImage(image);
            }
        }

        Cache[resPath] = texture;
        return texture;
    }
}

internal static class HudChrome
{
    public static StyleBox Panel(string texturePath, Color fallback)
    {
        var texture = HudTextures.Load(texturePath);
        if (texture is null)
        {
            return new StyleBoxFlat
            {
                BgColor = fallback,
                BorderColor = HudPalette.Rust,
                BorderWidthLeft = 2,
                BorderWidthTop = 2,
                BorderWidthRight = 2,
                BorderWidthBottom = 2,
                ContentMarginLeft = 12,
                ContentMarginTop = 10,
                ContentMarginRight = 12,
                ContentMarginBottom = 10,
                ShadowColor = new Color(0, 0, 0, 0.45f),
                ShadowSize = 6,
            };
        }

        return new StyleBoxTexture
        {
            Texture = texture,
            TextureMarginLeft = 16,
            TextureMarginTop = 16,
            TextureMarginRight = 16,
            TextureMarginBottom = 16,
            ContentMarginLeft = 14,
            ContentMarginTop = 12,
            ContentMarginRight = 14,
            ContentMarginBottom = 12,
            AxisStretchHorizontal = StyleBoxTexture.AxisStretchMode.Stretch,
            AxisStretchVertical = StyleBoxTexture.AxisStretchMode.Stretch,
        };
    }

    public static Label Label(string text, Font font, int size, Color color, HorizontalAlignment align = HorizontalAlignment.Left)
    {
        var label = new Label
        {
            Text = text,
            HorizontalAlignment = align,
            AutowrapMode = TextServer.AutowrapMode.WordSmart,
        };
        label.AddThemeFontOverride("font", font);
        label.AddThemeFontSizeOverride("font_size", size);
        label.AddThemeColorOverride("font_color", color);
        return label;
    }

    public static void PaintLabel(Label label, Font font, int size, Color color)
    {
        label.AddThemeFontOverride("font", font);
        label.AddThemeFontSizeOverride("font_size", size);
        label.AddThemeColorOverride("font_color", color);
    }

    public static Button TacticalButton(string text)
    {
        var button = new Button
        {
            Text = text,
            FocusMode = Control.FocusModeEnum.None,
            CustomMinimumSize = new Vector2(0, 36),
        };
        button.AddThemeFontOverride("font", HudFonts.Display);
        button.AddThemeFontSizeOverride("font_size", 15);
        button.AddThemeColorOverride("font_color", HudPalette.Bone);
        button.AddThemeColorOverride("font_hover_color", HudPalette.Amber);
        button.AddThemeColorOverride("font_pressed_color", HudPalette.Charcoal);
        button.AddThemeColorOverride("font_disabled_color", new Color(0.55f, 0.50f, 0.42f));
        button.AddThemeStyleboxOverride("normal", ButtonBox(HudPalette.Metal, HudPalette.Rust));
        button.AddThemeStyleboxOverride("hover", ButtonBox(new Color(0.24f, 0.20f, 0.14f), HudPalette.Amber));
        button.AddThemeStyleboxOverride("pressed", ButtonBox(HudPalette.Amber, HudPalette.Bone));
        button.AddThemeStyleboxOverride("disabled", ButtonBox(new Color(0.12f, 0.11f, 0.10f), new Color(0.28f, 0.24f, 0.18f)));
        button.AddThemeStyleboxOverride("focus", ButtonBox(HudPalette.Metal, HudPalette.Amber));
        return button;
    }

    static StyleBoxFlat ButtonBox(Color bg, Color border) => new()
    {
        BgColor = bg,
        BorderColor = border,
        BorderWidthLeft = 2,
        BorderWidthTop = 2,
        BorderWidthRight = 2,
        BorderWidthBottom = 2,
        ContentMarginLeft = 10,
        ContentMarginRight = 10,
        ContentMarginTop = 6,
        ContentMarginBottom = 6,
    };

    public static PanelContainer MetalPanel()
    {
        var panel = new PanelContainer { MouseFilter = Control.MouseFilterEnum.Stop };
        panel.AddThemeStyleboxOverride("panel", Panel("res://assets/ui/hud/panel_metal.png", HudPalette.Metal));
        return panel;
    }

    public static PanelContainer PaperPanel()
    {
        var panel = new PanelContainer { MouseFilter = Control.MouseFilterEnum.Stop };
        panel.AddThemeStyleboxOverride("panel", Panel("res://assets/ui/hud/panel_paper.png", HudPalette.Paper));
        return panel;
    }

    public static PanelContainer CharcoalPanel()
    {
        var panel = new PanelContainer { MouseFilter = Control.MouseFilterEnum.Stop };
        panel.AddThemeStyleboxOverride("panel", Panel("res://assets/ui/hud/panel_charcoal.png", HudPalette.Charcoal));
        return panel;
    }
}

/// <summary>Read-only mapping from the HUD snapshot and CombatData content. No combat math.</summary>
internal static class HudRead
{
    public const string FightOver = "The fight is over.";

    public static Species? SpeciesOf(int id)
    {
        var placed = CombatData.Placed;
        return id >= 0 && id < placed.Length ? placed[id].Species : null;
    }

    public static Falloutmon.Core.Side? SideOf(int id)
    {
        var placed = CombatData.Placed;
        return id >= 0 && id < placed.Length ? placed[id].Side : null;
    }

    public static bool FightEnded(HudSnapshot hud) =>
        string.Equals(hud.Info, FightOver, StringComparison.Ordinal)
        || string.Equals(hud.Telegraph.Text, FightOver, StringComparison.Ordinal);

    public static bool LeaderStanding(HudSnapshot hud) => hud.Hp > 0;

    public static Move? AimedMove(HudSnapshot hud)
    {
        var species = SpeciesOf(hud.ActiveId);
        if (species is null) return null;
        foreach (var move in species.Moves)
        {
            if (hud.Telegraph.Text.StartsWith(move.Name, StringComparison.Ordinal))
                return move;
        }
        return null;
    }

    public static int? InspectedId(HudSnapshot hud)
    {
        if (hud.Telegraph.Hits.Count > 0) return hud.Telegraph.Hits[0].UnitId;
        for (var id = 0; id < CombatData.Placed.Length; id++)
        {
            var name = CombatData.Placed[id].Species.Name;
            if (hud.Telegraph.Text.StartsWith(name + ":", StringComparison.Ordinal) && id != hud.ActiveId)
                return id;
        }
        return null;
    }

    public static bool TryParseInspectedHp(string text, out int hp, out int maxHp)
    {
        hp = 0;
        maxHp = 0;
        var colon = text.IndexOf(':');
        var slash = text.IndexOf('/');
        var hpMark = text.IndexOf(" HP", StringComparison.Ordinal);
        if (colon < 0 || slash < colon || hpMark < slash) return false;
        return int.TryParse(text[(colon + 1)..slash].Trim(), out hp)
            && int.TryParse(text[(slash + 1)..hpMark].Trim(), out maxHp);
    }

    public static IReadOnlyList<ElementType> WeakTo(ElementType type) =>
        CombatData.Types.Where(t => CombatData.Strong[t].Contains(type)).ToArray();

    public static string TypeName(ElementType? type) => type?.ToString().ToUpperInvariant() ?? "UNTYPED";

    public static string PortraitPath(string key, IReadOnlyDictionary<string, StageCreatureAssets> catalog) =>
        catalog.TryGetValue(key, out var row) && !string.IsNullOrWhiteSpace(row.Portrait)
            ? row.Portrait!
            : $"res://assets/ui/icons/{key}_portrait.png";
}
