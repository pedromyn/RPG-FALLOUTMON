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
        AddThemeStyleboxOverride("panel", HudChrome.Plate(HudPalette.Charcoal, HudPalette.AmberDim));
        var bar = new HBoxContainer { Alignment = BoxContainer.AlignmentMode.Center };
        bar.AddThemeConstantOverride("separation", 16);
        _round.AutowrapMode = TextServer.AutowrapMode.Off;
        _round.SizeFlagsVertical = SizeFlags.ShrinkCenter;
        bar.AddChild(_round);
        bar.AddChild(_row);
        AddChild(bar);
        _row.AddThemeConstantOverride("separation", 8);
    }

    public void Bind(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        _catalog = catalog;
        _round.Text = $"ROUND {hud.Round}";
        foreach (var child in _row.GetChildren())
            child.QueueFree();

        foreach (var id in hud.TurnOrder)
            _row.AddChild(MakeToken(hud.State.UnitById(id), id == hud.ActiveId));
    }

    Control MakeToken(Unit unit, bool active)
    {
        var border = active ? HudPalette.Amber : unit.Side == Falloutmon.Core.Side.Foe ? HudPalette.Foe : HudPalette.Ally;
        var frame = new PanelContainer
        {
            CustomMinimumSize = active ? new Vector2(64, 64) : new Vector2(54, 54),
            SizeFlagsVertical = SizeFlags.ShrinkCenter,
            TooltipText = unit.Name,
        };
        frame.AddThemeStyleboxOverride("panel", HudChrome.Plate(HudPalette.Charcoal, border, active ? 4 : 3, 3));
        frame.AddChild(new TextureRect
        {
            Texture = HudTextures.Load(HudRead.PortraitPath(unit.Key, _catalog)),
            ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
            StretchMode = TextureRect.StretchModeEnum.KeepAspectCovered,
        });
        return frame;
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
                CustomMinimumSize = new Vector2(20, 20),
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
    readonly HBoxContainer _list = new();
    readonly Label _info = HudChrome.Label("", HudFonts.Body, 17, HudPalette.Bone);
    public event Action<int>? MoveHovered;
    public event Action? MoveHoverEnded;
    public event Action<int>? MovePressed;
    public event Action? EndTurnPressed;

    public override void _Ready()
    {
        AddThemeStyleboxOverride("panel", HudChrome.Plate(HudPalette.Metal, HudPalette.AmberDim));
        MouseFilter = MouseFilterEnum.Stop;
        var col = new VBoxContainer();
        col.AddThemeConstantOverride("separation", 8);
        _info.CustomMinimumSize = new Vector2(0, 46);
        _info.VerticalAlignment = VerticalAlignment.Center;
        col.AddChild(_info);
        col.AddChild(_list);
        col.AddChild(HudChrome.Label("1-3 move   ENTER confirm   ESC cancel   E end turn   right-drag orbit   wheel zoom   HOME reset", HudFonts.Mono, 12, HudPalette.AmberSoft, HorizontalAlignment.Center));
        AddChild(col);
        _list.AddThemeConstantOverride("separation", 8);
    }

    public void Bind(HudSnapshot hud)
    {
        _info.Text = hud.Telegraph.Text;
        foreach (var child in _list.GetChildren())
        {
            _list.RemoveChild(child);
            child.QueueFree();
        }

        var unit = hud.State.UnitById(hud.ActiveId);
        var yourTurn = hud.State.Winner is null && unit.Side == Falloutmon.Core.Side.Player;
        if (yourTurn)
        {
            for (var i = 0; i < unit.Moves.Count; i++)
                _list.AddChild(MakeMoveButton(i, unit.Moves[i], hud.Aiming?.Name == unit.Moves[i].Name, hud.Ap < unit.Moves[i].Ap));
        }

        var end = HudChrome.TacticalButton(yourTurn ? "END\nTURN" : "ENEMY TURN");
        end.Disabled = !yourTurn;
        end.CustomMinimumSize = new Vector2(90, 74);
        if (!yourTurn) end.SizeFlagsHorizontal = SizeFlags.ExpandFill;
        end.Pressed += () => EndTurnPressed?.Invoke();
        _list.AddChild(end);
    }

    Control MakeMoveButton(int index, Move move, bool selected, bool disabled)
    {
        var button = HudChrome.TacticalButton("");
        button.Disabled = disabled;
        button.CustomMinimumSize = new Vector2(150, 74);
        button.SizeFlagsHorizontal = SizeFlags.ExpandFill;
        if (selected)
            button.AddThemeStyleboxOverride("normal", HudChrome.Plate(new Color(0.45f, 0.20f, 0.08f), HudPalette.Amber, 3));

        var text = new VBoxContainer { MouseFilter = MouseFilterEnum.Ignore, Alignment = BoxContainer.AlignmentMode.Center };
        text.AddThemeConstantOverride("separation", 2);
        text.AddChild(HudChrome.Label($"{index + 1}. {move.Name}", HudFonts.Display, 18, disabled ? HudPalette.Disabled : HudPalette.Bone, HorizontalAlignment.Center));
        text.AddChild(HudChrome.Label($"{move.Ap} AP   {(move.Heal ? "heals" : $"range {move.Range}")}", HudFonts.Mono, 14, disabled ? HudPalette.Disabled : HudPalette.AmberSoft, HorizontalAlignment.Center));
        if (move.Type is { } type)
            text.AddChild(HudChrome.Label(HudRead.TypeName(type), HudFonts.MonoBold, 13, disabled ? HudPalette.Disabled : HudPalette.TypeColor(type), HorizontalAlignment.Center));
        button.AddChild(text);
        text.SetAnchorsAndOffsetsPreset(LayoutPreset.FullRect);

        button.MouseEntered += () => MoveHovered?.Invoke(move.Ap);
        button.MouseExited += () => MoveHoverEnded?.Invoke();
        button.Pressed += () => MovePressed?.Invoke(index);
        return button;
    }
}

/// <summary>Portrait, name, type, HP and matchups. The active card adds AP pips; the target card adds the previewed hits.</summary>
internal partial class UnitCardView : PanelContainer
{
    readonly string _kicker;
    readonly TextureRect _portrait = new()
    {
        CustomMinimumSize = new Vector2(96, 96),
        ExpandMode = TextureRect.ExpandModeEnum.IgnoreSize,
        StretchMode = TextureRect.StretchModeEnum.KeepAspectCovered,
        SizeFlagsVertical = SizeFlags.ShrinkBegin,
    };
    readonly Label _name = HudChrome.Label("", HudFonts.Display, 22, HudPalette.Bone);
    readonly Label _type = HudChrome.Label("", HudFonts.MonoBold, 14, HudPalette.AmberSoft);
    readonly Label _hp = HudChrome.Label("", HudFonts.MonoBold, 15, HudPalette.Bone);
    readonly Label _matchup = HudChrome.Label("", HudFonts.Body, 14, HudPalette.Bone);
    readonly ApPipView _pips = new();
    readonly VBoxContainer _hits = new();
    readonly HBoxContainer _body = new();
    readonly Label _empty = HudChrome.Label("Point at a unit to inspect it.", HudFonts.Body, 16, HudPalette.AmberSoft, HorizontalAlignment.Center);
    readonly ProgressBar _bar = new() { ShowPercentage = false, CustomMinimumSize = new Vector2(0, 12), MaxValue = 1, Step = 0 };

    public UnitCardView() : this("UNIT")
    {
    }

    public UnitCardView(string kicker) => _kicker = kicker;

    public override void _Ready()
    {
        AddThemeStyleboxOverride("panel", HudChrome.Plate(HudPalette.Charcoal, HudPalette.AmberDim));
        MouseFilter = MouseFilterEnum.Stop;
        _body.AddThemeConstantOverride("separation", 12);
        _body.AddChild(_portrait);
        var col = new VBoxContainer { SizeFlagsHorizontal = SizeFlags.ExpandFill };
        col.AddThemeConstantOverride("separation", 4);
        foreach (var child in new Control[] { _name, _type, _hp, _bar, _pips, _hits, _matchup })
            col.AddChild(child);
        _bar.AddThemeStyleboxOverride("background", new StyleBoxFlat { BgColor = new Color(0.25f, 0.22f, 0.19f) });
        _body.AddChild(col);
        _empty.VerticalAlignment = VerticalAlignment.Center;
        AddChild(_body);
        AddChild(_empty);
        _body.Visible = false;
    }

    public void BindActive(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        Paint(hud.State.UnitById(hud.ActiveId), catalog);
        _matchup.Visible = false;
    }

    public void BindAp(int ap, int maxAp, int spend) => _pips.Bind(ap, maxAp, spend);

    public void BindInspected(HudSnapshot hud, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        _body.Visible = hud.Inspected is not null;
        _empty.Visible = hud.Inspected is null;
        if (hud.Inspected is not { } unit) return;
        Paint(unit, catalog);
        foreach (var child in _hits.GetChildren())
        {
            _hits.RemoveChild(child);
            child.QueueFree();
        }

        foreach (var hit in hud.Telegraph.Hits)
        {
            var target = hud.State.UnitById(hit.UnitId);
            var ally = target.Side == Falloutmon.Core.Side.Player;
            var who = hit.UnitId == unit.Id ? "" : $"{target.Name}: ";
            var line = hit.Dmg <= 0
                ? $"{who}+{-hit.Dmg} HP"
                : $"{who}{hit.Chance}%  {hit.Dmg} dmg{(hit.Mult > 1 ? "  STRONG" : hit.Mult < 1 ? "  weak" : "")}{(ally ? "  YOUR SIDE!" : "")}";
            _hits.AddChild(HudChrome.Label(line, HudFonts.MonoBold, 15, hit.Dmg <= 0 ? HudPalette.Heal : ally ? HudPalette.Danger : hit.Mult > 1 ? HudPalette.Amber : HudPalette.Bone));
        }

        // Matchups and moves give way to the hit preview, which is what matters while aiming.
        _matchup.Visible = hud.Telegraph.Hits.Count == 0;
    }

    void Paint(Unit unit, IReadOnlyDictionary<string, StageCreatureAssets> catalog)
    {
        _body.Visible = true;
        _empty.Visible = false;
        _portrait.Texture = HudTextures.Load(HudRead.PortraitPath(unit.Key, catalog));
        _name.Text = unit.Name;
        _type.Text = $"{_kicker}   {HudRead.TypeName(unit.Type)}";
        _type.AddThemeColorOverride("font_color", HudPalette.TypeColor(unit.Type));
        _hp.Text = $"HP {unit.Hp} / {unit.MaxHp}";
        var weak = unit.Type is { } type ? $"Weak to {string.Join(" and ", HudRead.WeakTo(type))}\n" : "";
        _matchup.Text = weak + string.Join(", ", unit.Moves.Select(m => $"{m.Name} ({m.Ap})"));
        var ratio = unit.Hp / (float)unit.MaxHp;
        _bar.Value = ratio;
        _bar.AddThemeStyleboxOverride("fill", new StyleBoxFlat { BgColor = ratio < 0.35f ? HudPalette.Danger : HudPalette.Heal });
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
        var ended = hud.State.Winner is not null;
        Visible = ended;
        if (!ended) return;
        var victory = hud.State.Winner == Falloutmon.Core.Side.Player;
        _title.Text = victory ? "VICTORY" : "DEFEAT";
        _title.AddThemeColorOverride("font_color", victory ? HudPalette.Amber : HudPalette.Danger);
        _sub.Text = victory
            ? "The yard is quiet. Your line still stands."
            : "You fell. The fight is lost. Keep yourself behind your creatures, or out of sight.";
    }
}
