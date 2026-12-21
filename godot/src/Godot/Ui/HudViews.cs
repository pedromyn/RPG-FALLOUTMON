using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Ui;

internal partial class TurnTimelineView : PanelContainer
{
    readonly HBoxContainer _row = new() { Alignment = BoxContainer.AlignmentMode.Center };
    readonly Label _round = HudChrome.Label("ROUND 1", HudFonts.Display, 14, HudPalette.Amber, HorizontalAlignment.Center);
    IReadOnlyDictionary<string, StageCreatureAssets> _catalog = new Dictionary<string, StageCreatureAssets>();

    public override void _Ready()
    {
        MouseFilter = MouseFilterEnum.Stop;
        AddThemeStyleboxOverride("panel", HudChrome.Panel("res://assets/ui/hud/panel_charcoal.png", HudPalette.Charcoal));
        var col = new VBoxContainer();
        col.AddThemeConstantOverride("separation", 6);
        var title = HudChrome.Label("TURN ORDER", HudFonts.Display, 12, HudPalette.AmberDim, HorizontalAlignment.Center);
        col.AddChild(title);
        col.AddChild(_round);
        col.AddChild(_row);
        AddChild(col);
        _row.AddThemeConstantOverride("separation", 8);
    }

    public void Bind(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        _catalog = catalog;
        _round.Text = $"ROUND {hud.Round}";
        foreach (var child in _row.GetChildren())
            child.QueueFree();

        foreach (var id in hud.TurnOrder)
        {
            var species = HudRead.SpeciesOf(id);
            if (species is null) continue;
            _row.AddChild(MakeToken(id, species, id == hud.ActiveId));
        }
    }

    Control MakeToken(int id, Species species, bool active)
    {
        var wrap = new VBoxContainer { CustomMinimumSize = new Vector2(64, 86) };
        wrap.AddThemeConstantOverride("separation", 2);

        var frame = new PanelContainer { CustomMinimumSize = new Vector2(56, 56) };
        var side = HudRead.SideOf(id);
        var border = active ? HudPalette.Amber : side == Falloutmon.Core.Side.Foe ? HudPalette.Foe : HudPalette.Ally;
        frame.AddThemeStyleboxOverride("panel", new StyleBoxFlat
        {
            BgColor = HudPalette.Charcoal,
            BorderColor = border,
            BorderWidthLeft = active ? 3 : 2,
            BorderWidthTop = active ? 3 : 2,
            BorderWidthRight = active ? 3 : 2,
            BorderWidthBottom = active ? 3 : 2,
            ContentMarginLeft = 3,
            ContentMarginTop = 3,
            ContentMarginRight = 3,
            ContentMarginBottom = 3,
        });

        var portrait = new TextureRect
        {
            Texture = HudTextures.Load(HudRead.PortraitPath(species.Key, _catalog)),
            ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
            StretchMode = TextureRect.StretchModeEnum.KeepAspectCovered,
            CustomMinimumSize = new Vector2(50, 50),
        };
        frame.AddChild(portrait);
        wrap.AddChild(frame);

        var name = HudChrome.Label(species.Name.ToUpperInvariant(), HudFonts.Mono, 10, active ? HudPalette.Amber : HudPalette.Bone, HorizontalAlignment.Center);
        wrap.AddChild(name);
        if (active)
            wrap.AddChild(HudChrome.Label("ACTIVE", HudFonts.Display, 9, HudPalette.Amber, HorizontalAlignment.Center));
        return wrap;
    }
}

internal partial class ApPipView : HBoxContainer
{
    readonly List<TextureRect> _pips = [];
    int _hoverSpend;

    public override void _Ready()
    {
        AddThemeConstantOverride("separation", 4);
        MouseFilter = MouseFilterEnum.Ignore;
    }

    public void SetHoverSpend(int cost)
    {
        _hoverSpend = Math.Max(0, cost);
    }

    public void Bind(int ap, int maxAp, int previewCost)
    {
        var spend = previewCost > 0 ? previewCost : _hoverSpend;
        Ensure(maxAp);
        for (var i = 0; i < _pips.Count; i++)
        {
            var pip = _pips[i];
            pip.Visible = i < maxAp;
            if (i >= maxAp) continue;
            var filled = i < ap;
            var ghost = filled && spend > 0 && i >= ap - spend;
            pip.Texture = HudTextures.Load(ghost
                ? "res://assets/ui/hud/pip_spend.png"
                : filled
                    ? "res://assets/ui/hud/pip_on.png"
                    : "res://assets/ui/hud/pip_off.png");
            pip.Modulate = ghost ? new Color(1f, 0.72f, 0.45f) : Colors.White;
        }
    }

    void Ensure(int maxAp)
    {
        while (_pips.Count < maxAp)
        {
            var pip = new TextureRect
            {
                Texture = HudTextures.Load("res://assets/ui/hud/pip_off.png"),
                CustomMinimumSize = new Vector2(22, 22),
                ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
                StretchMode = TextureRect.StretchModeEnum.KeepAspectCentered,
                MouseFilter = MouseFilterEnum.Ignore,
            };
            _pips.Add(pip);
            AddChild(pip);
        }
    }
}

internal partial class MovePanelView : PanelContainer
{
    readonly VBoxContainer _list = new();
    readonly Label _hints = HudChrome.Label("1-3 MOVES  ·  ENTER CONFIRM  ·  ESC CANCEL  ·  E END TURN", HudFonts.Mono, 10, HudPalette.AmberDim);
    public event Action<int>? MoveHovered;
    public event Action? MoveHoverEnded;
    public event Action<int>? MovePressed;
    public event Action? EndTurnPressed;

    public override void _Ready()
    {
        AddThemeStyleboxOverride("panel", HudChrome.Panel("res://assets/ui/hud/panel_metal.png", HudPalette.Metal));
        MouseFilter = MouseFilterEnum.Stop;
        var col = new VBoxContainer();
        col.AddThemeConstantOverride("separation", 8);
        col.AddChild(HudChrome.Label("ACTIONS", HudFonts.Display, 13, HudPalette.Amber));
        col.AddChild(_list);
        col.AddChild(_hints);
        AddChild(col);
        _list.AddThemeConstantOverride("separation", 6);
    }

    public void Bind(HudSnapshot hud)
    {
        foreach (var child in _list.GetChildren())
            child.QueueFree();

        var species = HudRead.SpeciesOf(hud.ActiveId);
        var ended = HudRead.FightEnded(hud);
        var foeTurn = hud.Telegraph.Text.Contains("is acting.", StringComparison.Ordinal);
        var aimed = HudRead.AimedMove(hud);

        if (species is null || ended)
        {
            _list.AddChild(HudChrome.Label(ended ? "Fight closed." : "No active unit.", HudFonts.Body, 14, HudPalette.Bone));
            return;
        }

        for (var i = 0; i < species.Moves.Count; i++)
        {
            var move = species.Moves[i];
            var selected = aimed is not null && aimed.Name == move.Name;
            var disabled = foeTurn || hud.Ap < move.Ap;
            _list.AddChild(MakeMoveRow(i, move, selected, disabled));
        }

        var end = HudChrome.TacticalButton(foeTurn ? "ENEMY TURN" : "END TURN  [E]");
        end.Disabled = foeTurn || ended;
        end.Pressed += () => EndTurnPressed?.Invoke();
        _list.AddChild(end);
    }

    Control MakeMoveRow(int index, Move move, bool selected, bool disabled)
    {
        var button = HudChrome.TacticalButton("");
        button.Disabled = disabled;
        button.CustomMinimumSize = new Vector2(280, 52);
        if (selected)
        {
            button.AddThemeStyleboxOverride("normal", new StyleBoxFlat
            {
                BgColor = new Color(0.42f, 0.22f, 0.10f),
                BorderColor = HudPalette.Amber,
                BorderWidthLeft = 2,
                BorderWidthTop = 2,
                BorderWidthRight = 2,
                BorderWidthBottom = 2,
                ContentMarginLeft = 10,
                ContentMarginRight = 10,
                ContentMarginTop = 6,
                ContentMarginBottom = 6,
            });
        }

        var row = new HBoxContainer { MouseFilter = MouseFilterEnum.Ignore };
        row.AddThemeConstantOverride("separation", 8);
        row.AddChild(HudChrome.Label($"[{index + 1}]", HudFonts.MonoBold, 14, selected ? HudPalette.Amber : HudPalette.Bone));
        var text = new VBoxContainer { SizeFlagsHorizontal = SizeFlags.ExpandFill, MouseFilter = MouseFilterEnum.Ignore };
        text.AddChild(HudChrome.Label(move.Name.ToUpperInvariant(), HudFonts.Display, 14, disabled ? HudPalette.AmberDim : HudPalette.Bone));
        var meta = $"{move.Ap} AP   RNG {move.Range}   {(move.Heal ? "HEAL" : HudRead.TypeName(move.Type))}";
        text.AddChild(HudChrome.Label(meta, HudFonts.Mono, 11, HudPalette.AmberDim));
        row.AddChild(text);

        var badge = new TextureRect
        {
            Texture = HudTextures.Load($"res://assets/ui/icons/type_{(move.Type?.ToString().ToLowerInvariant() ?? "none")}.png"),
            CustomMinimumSize = new Vector2(54, 20),
            ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
            StretchMode = TextureRect.StretchModeEnum.KeepAspectCentered,
            MouseFilter = MouseFilterEnum.Ignore,
        };
        row.AddChild(badge);
        button.AddChild(row);
        row.SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);

        var cost = move.Ap;
        var moveIndex = index;
        button.MouseEntered += () => MoveHovered?.Invoke(cost);
        button.MouseExited += () => MoveHoverEnded?.Invoke();
        button.Pressed += () => MovePressed?.Invoke(moveIndex);
        return button;
    }
}

internal partial class UnitCardView : PanelContainer
{
    readonly Label _kicker;
    readonly TextureRect _portrait = new()
    {
        CustomMinimumSize = new Vector2(72, 72),
        ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
        StretchMode = TextureRect.StretchModeEnum.KeepAspectCovered,
    };
    readonly Label _name = HudChrome.Label("—", HudFonts.Display, 18, HudPalette.PaperInk);
    readonly Label _type = HudChrome.Label("UNTYPED", HudFonts.MonoBold, 12, HudPalette.Rust);
    readonly Label _hp = HudChrome.Label("HP —", HudFonts.Mono, 13, HudPalette.PaperInk);
    readonly Label _ap = HudChrome.Label("AP —", HudFonts.Mono, 13, HudPalette.PaperInk);
    readonly Label _moves = HudChrome.Label("", HudFonts.Body, 12, HudPalette.PaperInk);
    readonly Label _matchup = HudChrome.Label("", HudFonts.Body, 12, HudPalette.PaperInk);
    readonly ColorRect _hpFill = new() { Color = HudPalette.Olive, CustomMinimumSize = new Vector2(0, 8) };
    readonly ColorRect _hpBack = new() { Color = new Color(0.28f, 0.22f, 0.14f), CustomMinimumSize = new Vector2(160, 8) };

    public UnitCardView() : this("UNIT")
    {
    }

    public UnitCardView(string kicker)
    {
        _kicker = HudChrome.Label(kicker, HudFonts.Display, 11, HudPalette.Rust);
    }

    public override void _Ready()
    {
        AddThemeStyleboxOverride("panel", HudChrome.Panel("res://assets/ui/hud/panel_paper.png", HudPalette.Paper));
        MouseFilter = MouseFilterEnum.Stop;
        CustomMinimumSize = new Vector2(280, 0);

        var col = new VBoxContainer();
        col.AddThemeConstantOverride("separation", 6);
        col.AddChild(_kicker);

        var head = new HBoxContainer();
        head.AddThemeConstantOverride("separation", 10);
        head.AddChild(_portrait);
        var ident = new VBoxContainer { SizeFlagsHorizontal = SizeFlags.ExpandFill };
        ident.AddChild(_name);
        ident.AddChild(_type);
        ident.AddChild(_hp);
        ident.AddChild(_ap);
        head.AddChild(ident);
        col.AddChild(head);

        var bar = new Control { CustomMinimumSize = new Vector2(0, 8) };
        _hpBack.SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);
        _hpFill.SetAnchorsAndOffsetsPreset(LayoutPreset.LeftWide);
        bar.AddChild(_hpBack);
        bar.AddChild(_hpFill);
        col.AddChild(bar);
        col.AddChild(_moves);
        col.AddChild(_matchup);
        AddChild(col);
    }

    public void BindActive(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        var species = HudRead.SpeciesOf(hud.ActiveId);
        if (species is null)
        {
            Clear("No active unit");
            return;
        }

        Paint(species, catalog, hud.Hp, hud.MaxHp, hud.Ap, hud.MaxAp);
    }

    public void BindInspected(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        var id = HudRead.InspectedId(hud);
        if (id is null)
        {
            Clear("Hover a unit or aim a move.");
            return;
        }

        var species = HudRead.SpeciesOf(id.Value);
        if (species is null)
        {
            Clear("Unknown contact.");
            return;
        }

        int? hp = null, maxHp = null;
        if (id == hud.ActiveId)
        {
            hp = hud.Hp;
            maxHp = hud.MaxHp;
        }
        else if (HudRead.TryParseInspectedHp(hud.Telegraph.Text, out var parsed, out var parsedMax))
        {
            hp = parsed;
            maxHp = parsedMax;
        }

        Paint(species, catalog, hp, maxHp ?? species.Hp, null, species.Ap);
        if (hp is null)
            _hp.Text = $"HP — / {species.Hp}";
    }

    void Paint(Species species, IReadOnlyDictionary<string, StageCreatureAssets> catalog, int? hp, int maxHp, int? ap, int maxAp)
    {
        _portrait.Texture = HudTextures.Load(HudRead.PortraitPath(species.Key, catalog));
        _name.Text = species.Name.ToUpperInvariant();
        _type.Text = HudRead.TypeName(species.Type);
        _type.AddThemeColorOverride("font_color", HudPalette.TypeColor(species.Type));
        _hp.Text = hp is null ? $"HP — / {maxHp}" : $"HP {hp} / {maxHp}";
        _ap.Text = ap is null ? $"AP — / {maxAp}" : $"AP {ap} / {maxAp}";
        _moves.Text = "MOVES  " + string.Join("  ·  ", species.Moves.Select(m => $"{m.Name} ({m.Ap})"));
        if (species.Type is { } type)
        {
            var weak = string.Join(", ", HudRead.WeakTo(type));
            var strong = string.Join(", ", CombatData.Strong[type]);
            _matchup.Text = $"STRONG VS {strong.ToUpperInvariant()}\nWEAK TO {weak.ToUpperInvariant()}";
        }
        else _matchup.Text = "NO ELEMENTAL TYPE";

        var ratio = hp is null || maxHp <= 0 ? 0f : Math.Clamp(hp.Value / (float)maxHp, 0f, 1f);
        _hpFill.AnchorRight = ratio;
        _hpFill.OffsetRight = 0;
        _hpFill.Color = ratio < 0.35f ? HudPalette.Danger : HudPalette.Olive;
    }

    void Clear(string message)
    {
        _portrait.Texture = HudTextures.Load("res://assets/ui/hud/token_active.png");
        _name.Text = "NO CONTACT";
        _type.Text = "INSPECT";
        _type.AddThemeColorOverride("font_color", HudPalette.Rust);
        _hp.Text = message;
        _ap.Text = "Hover a unit on the field.";
        _moves.Text = "";
        _matchup.Text = "";
        _hpFill.AnchorRight = 0;
    }
}

internal partial class TelegraphView : PanelContainer
{
    readonly Label _title = HudChrome.Label("TELEGRAPH", HudFonts.Display, 12, HudPalette.Amber);
    readonly Label _body = HudChrome.Label("Awaiting orders.", HudFonts.Body, 14, HudPalette.Bone);
    readonly VBoxContainer _hits = new();

    public override void _Ready()
    {
        AddThemeStyleboxOverride("panel", HudChrome.Panel("res://assets/ui/hud/panel_charcoal.png", HudPalette.Charcoal));
        MouseFilter = MouseFilterEnum.Stop;
        CustomMinimumSize = new Vector2(300, 120);
        var col = new VBoxContainer();
        col.AddThemeConstantOverride("separation", 6);
        col.AddChild(_title);
        col.AddChild(_body);
        col.AddChild(_hits);
        AddChild(col);
        _hits.AddThemeConstantOverride("separation", 4);
    }

    public void Bind(HudSnapshot hud)
    {
        var telegraph = hud.Telegraph;
        _body.Text = string.IsNullOrWhiteSpace(telegraph.Text) ? hud.Info : telegraph.Text;
        foreach (var child in _hits.GetChildren())
            child.QueueFree();

        if (telegraph.ApCost > 0)
            _hits.AddChild(HudChrome.Label($"SPEND  {telegraph.ApCost} AP", HudFonts.MonoBold, 12, HudPalette.Amber));

        foreach (var hit in telegraph.Hits)
        {
            var name = HudRead.SpeciesOf(hit.UnitId)?.Name ?? $"UNIT {hit.UnitId}";
            string line;
            Color color;
            if (hit.Dmg < 0)
            {
                line = $"{name}: heal {-hit.Dmg} HP";
                color = HudPalette.Heal;
            }
            else
            {
                var tag = hit.Mult > 1 ? "STRONG" : hit.Mult < 1 ? "WEAK" : "EVEN";
                line = $"{name}: {hit.Chance}% HIT   ~{hit.Dmg} DMG   {tag}";
                color = hit.Mult > 1 ? HudPalette.Amber : hit.Mult < 1 ? HudPalette.Ally : HudPalette.Bone;
            }
            _hits.AddChild(HudChrome.Label(line, HudFonts.Mono, 12, color));
        }

        foreach (var note in TerrainNotes(telegraph.Text))
            _hits.AddChild(HudChrome.Label(note, HudFonts.Body, 12, HudPalette.Amber));
    }

    static IEnumerable<string> TerrainNotes(string text)
    {
        if (text.Contains("Cover from ranged", StringComparison.OrdinalIgnoreCase))
            yield return "TALL GRASS COVER";
        if (text.Contains("on fire", StringComparison.OrdinalIgnoreCase) || text.Contains("Sets the grass", StringComparison.OrdinalIgnoreCase))
            yield return "FIRE IGNITION / SPREAD RISK";
        if (text.Contains("Puts the fire out", StringComparison.OrdinalIgnoreCase))
            yield return "TIDE EXTINGUISH";
        if (text.Contains("conduct", StringComparison.OrdinalIgnoreCase))
            yield return "VOLT WATER CONDUCTION";
        if (text.Contains("burning", StringComparison.OrdinalIgnoreCase))
            yield return "FIRE ON PATH";
    }
}

internal partial class BattleEndView : ColorRect
{
    readonly Label _title = HudChrome.Label("VICTORY", HudFonts.Display, 42, HudPalette.Amber, HorizontalAlignment.Center);
    readonly Label _sub = HudChrome.Label("", HudFonts.Body, 16, HudPalette.Bone, HorizontalAlignment.Center);
    readonly Button _restart = HudChrome.TacticalButton("RESTART FIGHT   [R]");

    public event Action? RestartRequested;

    public override void _Ready()
    {
        Color = new Color(0.05f, 0.04f, 0.03f, 0.78f);
        MouseFilter = MouseFilterEnum.Stop;
        Visible = false;
        SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);

        var center = new CenterContainer();
        center.SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);
        var panel = HudChrome.CharcoalPanel();
        panel.CustomMinimumSize = new Vector2(460, 240);
        var col = new VBoxContainer { Alignment = BoxContainer.AlignmentMode.Center };
        col.AddThemeConstantOverride("separation", 14);
        col.AddChild(_title);
        col.AddChild(_sub);
        _restart.Pressed += () => RestartRequested?.Invoke();
        col.AddChild(_restart);
        col.AddChild(HudChrome.Label("ENTER / SPACE / R TO REDEPLOY", HudFonts.Mono, 12, HudPalette.AmberDim, HorizontalAlignment.Center));
        panel.AddChild(col);
        center.AddChild(panel);
        AddChild(center);
    }

    public void Bind(HudSnapshot hud)
    {
        var ended = HudRead.FightEnded(hud);
        Visible = ended;
        if (!ended) return;
        var victory = HudRead.LeaderStanding(hud);
        _title.Text = victory ? "VICTORY" : "DEFEAT";
        _title.AddThemeColorOverride("font_color", victory ? HudPalette.Amber : HudPalette.Danger);
        _sub.Text = victory
            ? "The yard is quiet. Your line still stands."
            : "You fell. The fight is lost.";
    }
}
