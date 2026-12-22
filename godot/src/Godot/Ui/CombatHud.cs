using Falloutmon.Core;
using Falloutmon.Core.Ports;
using Falloutmon.Godot.Audio;
using Falloutmon.Godot.Input;
using Godot;

namespace Falloutmon.Godot.Ui;

/// <summary>
/// stage port: tactical HUD bound only to <see cref="HudSnapshot"/> / <see cref="Telegraph"/>.
/// Hit chance, damage and type multipliers come from core; this view never recomputes them.
/// </summary>
public partial class CombatHud : CanvasLayer, IStagePort
{
    readonly IReadOnlyDictionary<string, StageCreatureAssets> _catalog;
    HudSnapshot? _pending;
    bool _built;
    bool _attachQueued;
    int _hoverSpend;

    Control? _root;
    TurnTimelineView? _timeline;
    UnitCardView? _activeCard;
    UnitCardView? _inspectCard;
    MovePanelView? _moves;
    BattleEndView? _end;

    public CombatHud()
    {
        _catalog = AssetManifestLoader.LoadCatalog();
        Manifest = AssetManifestLoader.ToCore(_catalog);
        Layer = 20;
    }

    public AssetManifest Manifest { get; }

    public IReadOnlyDictionary<string, StageCreatureAssets> Catalog => _catalog;

    public HudSnapshot? LastHud { get; private set; }

    public bool FightEnded => LastHud?.State.Winner is not null;

    /// <summary>True when the HUD on screen is asking the player for a command.</summary>
    public bool PlayerTurn => LastHud is { State: { Winner: null } state } && state.Active.Side == Falloutmon.Core.Side.Player;

    public override void _Ready()
    {
        Build();
        if (_pending is { } hud) Apply(hud);
    }

    public override void _UnhandledInput(InputEvent @event)
    {
        if (_end is not { Visible: true }) return;
        if (@event.IsActionPressed("ui_accept") || IsRestartKey(@event))
        {
            // Reloading takes this node out of the tree, so mark the key first.
            GetViewport().SetInputAsHandled();
            RestartFight();
        }
    }

    public void BindHud(HudSnapshot hud)
    {
        LastHud = hud;
        var host = ResolveHost();
        if (host != this)
        {
            host.BindHud(hud);
            return;
        }

        if (!_built)
        {
            _pending = hud;
            return;
        }

        Apply(hud);
    }

    CombatHud ResolveHost()
    {
        if (IsInsideTree()) return this;

        var tree = Engine.GetMainLoop() as SceneTree;
        var scene = tree?.CurrentScene;
        if (scene is null) return this;

        var existing = FindSceneHud(scene);
        if (existing is not null && existing != this) return existing;

        if (!_attachQueued)
        {
            _attachQueued = true;
            scene.CallDeferred(Node.MethodName.AddChild, this);
        }

        return this;
    }

    static CombatHud? FindSceneHud(Node scene)
    {
        if (scene is CombatHud self) return self;
        var named = scene.GetNodeOrNull<CombatHud>("CombatHud");
        if (named is not null) return named;
        foreach (var child in scene.GetChildren())
        {
            if (child is CombatHud hud) return hud;
            var nested = child.GetNodeOrNull<CombatHud>("CombatHud");
            if (nested is not null) return nested;
        }
        return null;
    }

    const float DockTop = -186;

    void Build()
    {
        if (_built) return;
        _built = true;

        _root = GetNodeOrNull<Control>("Root") ?? new Control { Name = "Root" };
        if (_root.GetParent() is null) AddChild(_root);
        _root.SetAnchorsAndOffsetsPreset(Control.LayoutPreset.FullRect);
        _root.MouseFilter = Control.MouseFilterEnum.Ignore;

        // Thin timeline on top, one dock at the bottom. Nothing sits over the arena between them.
        _timeline = new TurnTimelineView { Name = "TurnTimeline" };
        Place(_timeline, 0.5f, 0f, 0.5f, 0f, -330, 8, 330, 88);

        _activeCard = new UnitCardView("ACTIVE") { Name = "ActiveUnitCard" };
        Place(_activeCard, 0.5f, 1f, 0.5f, 1f, -784, DockTop, -440, -10);

        _moves = new MovePanelView { Name = "MovePanel" };
        Place(_moves, 0.5f, 1f, 0.5f, 1f, -432, DockTop, 352, -10);

        _inspectCard = new UnitCardView("TARGET") { Name = "InspectUnitCard" };
        Place(_inspectCard, 0.5f, 1f, 0.5f, 1f, 360, DockTop, 784, -10);

        _moves.MoveHovered += cost =>
        {
            _hoverSpend = cost;
            if (LastHud is { } hud) RefreshPips(hud);
        };
        _moves.MoveHoverEnded += () =>
        {
            _hoverSpend = 0;
            if (LastHud is { } hud) RefreshPips(hud);
        };
        _moves.MovePressed += OnMovePressed;
        _moves.EndTurnPressed += OnEndTurn;

        _end = new BattleEndView { Name = "BattleEnd" };
        _end.RestartRequested += RestartFight;
        _root.AddChild(_end);
        _end.SetAnchorsAndOffsetsPreset(Control.LayoutPreset.FullRect);
    }

    void Place(Control node, float l, float t, float r, float b, float ol, float ot, float or, float ob)
    {
        _root!.AddChild(node);
        node.AnchorLeft = l;
        node.AnchorTop = t;
        node.AnchorRight = r;
        node.AnchorBottom = b;
        node.OffsetLeft = ol;
        node.OffsetTop = ot;
        node.OffsetRight = or;
        node.OffsetBottom = ob;
    }

    void Apply(HudSnapshot hud)
    {
        _pending = null;
        _timeline?.Bind(hud, _catalog);
        _activeCard?.BindActive(hud, _catalog);
        _inspectCard?.BindInspected(hud, _catalog);
        _moves?.Bind(hud);
        RefreshPips(hud);
        _end?.Bind(hud);
    }

    void RefreshPips(HudSnapshot hud) =>
        _activeCard?.BindAp(hud.Ap, hud.MaxAp, hud.PreviewApCost > 0 ? hud.PreviewApCost : _hoverSpend);

    void OnMovePressed(int index)
    {
        FindNode<BattleInput>()?.RequestAimMove(index);
        FindNode<CombatAudio>()?.PlayConfirm();
    }

    void OnEndTurn()
    {
        FindNode<BattleInput>()?.RequestEndTurn();
        FindNode<CombatAudio>()?.PlayClick();
    }

    void RestartFight()
    {
        var tree = GetTree() ?? Engine.GetMainLoop() as SceneTree;
        tree?.ReloadCurrentScene();
    }

    T? FindNode<T>() where T : Node
    {
        var tree = GetTree() ?? Engine.GetMainLoop() as SceneTree;
        var scene = tree?.CurrentScene ?? tree?.Root;
        if (scene is null) return null;
        if (scene is T self) return self;
        return FindChildOfType<T>(scene);
    }

    static T? FindChildOfType<T>(Node node) where T : Node
    {
        foreach (var child in node.GetChildren())
        {
            if (child is T typed) return typed;
            var nested = FindChildOfType<T>(child);
            if (nested is not null) return nested;
        }

        return null;
    }

    static bool IsRestartKey(InputEvent @event) =>
        @event is InputEventKey { Pressed: true, Echo: false } key
        && key.Keycode is Key.R or Key.Enter or Key.KpEnter or Key.Space;
}
