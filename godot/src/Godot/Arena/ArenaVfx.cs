using Falloutmon.Core;
using Godot;

namespace Falloutmon.Godot.Arena;

/// <summary>One-shot elemental and combat VFX. Never invents hits or terrain changes.</summary>
public sealed class ArenaVfx
{
    readonly ArenaMaterials _mats;
    readonly Node3D _root;

    public Node3D Root => _root;

    public ArenaVfx(ArenaMaterials mats)
    {
        _mats = mats;
        _root = new Node3D { Name = "Vfx" };
    }

    public void StepDust(Vector3 at) => Burst(at + new Vector3(0f, 0.08f, 0f), new Color(0.62f, 0.52f, 0.36f), 8, 0.35f);

    public void AttackWindup(Vector3 from, Vector3 to, Move move)
    {
        var tint = ArenaMaterials.ElementTint(move.Type);
        Burst(from + new Vector3(0f, 0.55f, 0f), tint, 10, 0.28f);
        if (move.Type is null)
            Bolt(from, to, new Color(0.85f, 0.8f, 0.7f));
        else
            Beam(from, to, tint, move.Type.Value);
    }

    public void Hit(Vector3 at, double mult)
    {
        var tint = mult > 1.0 ? new Color(1f, 0.85f, 0.25f) : mult < 1.0 ? new Color(0.6f, 0.65f, 0.75f) : new Color(1f, 0.45f, 0.25f);
        Burst(at + new Vector3(0f, 0.5f, 0f), tint, 14, 0.4f);
        FlashLight(at + new Vector3(0f, 0.6f, 0f), tint, 2.4f, 0.18f);
    }

    /// <summary>Damage, heal or miss text that rises off a unit and fades.</summary>
    public void FloatText(Vector3 at, string text, Color color)
    {
        var label = new Label3D
        {
            Text = text,
            FontSize = 72,
            OutlineSize = 20,
            PixelSize = 0.0085f,
            Modulate = color,
            OutlineModulate = new Color(0.06f, 0.05f, 0.04f),
            Billboard = BaseMaterial3D.BillboardModeEnum.Enabled,
            NoDepthTest = true,
            RenderPriority = 20,
            OutlineRenderPriority = 19,
            Position = at + new Vector3(0f, 1.7f, 0f),
        };
        _root.AddChild(label);
        var tween = label.CreateTween().SetParallel();
        tween.TweenProperty(label, "position:y", label.Position.Y + 0.7f, 0.9).SetEase(Tween.EaseType.Out).SetTrans(Tween.TransitionType.Quad);
        tween.TweenProperty(label, "modulate:a", 0f, 0.3).SetDelay(0.6);
        tween.TweenProperty(label, "outline_modulate:a", 0f, 0.3).SetDelay(0.6);
        tween.Finished += label.QueueFree;
    }

    public void Miss(Vector3 at) => Burst(at + new Vector3(0.2f, 0.55f, 0f), new Color(0.85f, 0.85f, 0.9f), 6, 0.25f);

    public void Heal(Vector3 at) => Burst(at + new Vector3(0f, 0.4f, 0f), new Color(0.45f, 0.95f, 0.55f), 12, 0.5f);

    public void Faint(Vector3 at) => Burst(at + new Vector3(0f, 0.3f, 0f), new Color(0.35f, 0.32f, 0.30f), 16, 0.55f);

    public void Ignite(Vector3 at)
    {
        Burst(at + new Vector3(0f, 0.25f, 0f), new Color(1f, 0.45f, 0.1f), 14, 0.45f);
        FlashLight(at + new Vector3(0f, 0.4f, 0f), new Color(1f, 0.5f, 0.15f), 2.8f, 0.25f);
    }

    public void Steam(Vector3 at)
    {
        Burst(at + new Vector3(0f, 0.3f, 0f), new Color(0.86f, 0.90f, 0.92f), 16, 0.7f);
        var puff = new MeshInstance3D
        {
            Mesh = new QuadMesh { Size = new Vector2(0.7f, 0.7f) },
            MaterialOverride = _mats.Steam,
            Position = at + new Vector3(0f, 0.45f, 0f),
        };
        _root.AddChild(puff);
        FadeFree(puff, 0.7f);
    }

    public void Ash(Vector3 at) => Burst(at + new Vector3(0f, 0.12f, 0f), new Color(0.25f, 0.22f, 0.20f), 10, 0.4f);

    public void VoltArc(Vector3 from, Vector3 to)
    {
        var mid = (from + to) * 0.5f + new Vector3(0f, 0.55f, 0f);
        var dir = to - from;
        var len = Math.Max(0.2f, dir.Length());
        var arc = new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = new Vector3(0.05f, 0.05f, len) },
            MaterialOverride = _mats.Unit(new Color(1f, 0.92f, 0.35f), new Color(1f, 0.95f, 0.5f), new Color(1f, 0.9f, 0.3f), 3.2f),
            Position = mid,
        };
        _root.AddChild(arc);
        if (dir.LengthSquared() > 0.0001f)
            arc.LookAt(to + new Vector3(0f, 0.55f, 0f), Vector3.Up);
        FlashLight(mid, new Color(1f, 0.9f, 0.35f), 3.2f, 0.16f);
        FadeFree(arc, 0.22f);
        Burst(to + new Vector3(0f, 0.45f, 0f), new Color(1f, 0.88f, 0.3f), 10, 0.28f);
    }

    public void BloomSpores(Vector3 at) => Burst(at + new Vector3(0f, 0.35f, 0f), new Color(0.45f, 0.8f, 0.3f), 12, 0.5f);

    public void ScrapSparks(Vector3 at) => Burst(at + new Vector3(0f, 0.4f, 0f), new Color(0.85f, 0.75f, 0.45f), 12, 0.3f);

    public void StoneChips(Vector3 at) => Burst(at + new Vector3(0f, 0.3f, 0f), new Color(0.62f, 0.60f, 0.56f), 10, 0.35f);

    void Beam(Vector3 from, Vector3 to, Color tint, ElementType type)
    {
        switch (type)
        {
            case ElementType.Tide:
                Bolt(from, to, tint);
                Burst(to + new Vector3(0f, 0.2f, 0f), tint, 10, 0.35f);
                break;
            case ElementType.Ember:
                Bolt(from, to, tint);
                Burst(to + new Vector3(0f, 0.3f, 0f), tint, 10, 0.35f);
                break;
            case ElementType.Volt:
                VoltArc(from, to);
                break;
            case ElementType.Bloom:
                BloomSpores(to);
                Bolt(from, to, tint);
                break;
            case ElementType.Scrap:
                ScrapSparks(to);
                Bolt(from, to, tint);
                break;
            case ElementType.Stone:
                StoneChips(to);
                Bolt(from, to, tint);
                break;
        }
    }

    void Bolt(Vector3 from, Vector3 to, Color tint)
    {
        var start = from + new Vector3(0f, 0.55f, 0f);
        var end = to + new Vector3(0f, 0.45f, 0f);
        var dir = end - start;
        var len = Math.Max(0.15f, dir.Length());
        var bolt = new MeshInstance3D
        {
            Mesh = new BoxMesh { Size = new Vector3(0.06f, 0.06f, len) },
            MaterialOverride = _mats.Unit(tint, tint, tint, 1.6f),
            Position = (start + end) * 0.5f,
        };
        _root.AddChild(bolt);
        if (dir.LengthSquared() > 0.0001f)
            bolt.LookAt(end, Vector3.Up);
        FadeFree(bolt, 0.18f);
    }

    void Burst(Vector3 at, Color color, int amount, float lifetime)
    {
        var mat = new ParticleProcessMaterial
        {
            Direction = new Vector3(0f, 1f, 0f),
            Spread = 55f,
            InitialVelocityMin = 0.4f,
            InitialVelocityMax = 1.3f,
            Gravity = new Vector3(0f, -1.2f, 0f),
            ScaleMin = 0.03f,
            ScaleMax = 0.08f,
            Color = color,
        };
        var particles = new GpuParticles3D
        {
            Amount = amount,
            Lifetime = lifetime,
            OneShot = true,
            Explosiveness = 0.9f,
            Emitting = true,
            ProcessMaterial = mat,
            DrawPass1 = new SphereMesh { Radius = 0.04f, Height = 0.08f },
            Position = at,
        };
        _root.AddChild(particles);
        FreeLater(particles, lifetime + 0.2f);
    }

    void FlashLight(Vector3 at, Color color, float energy, float seconds)
    {
        var light = new OmniLight3D
        {
            LightColor = color,
            LightEnergy = energy,
            OmniRange = 2.6f,
            ShadowEnabled = false,
            Position = at,
        };
        _root.AddChild(light);
        FreeLater(light, seconds);
    }

    void FadeFree(Node3D node, float seconds) => FreeLater(node, seconds);

    void FreeLater(Node node, float seconds)
    {
        var tree = _root.GetTree();
        if (tree is null)
        {
            node.QueueFree();
            return;
        }

        var timer = tree.CreateTimer(seconds);
        timer.Timeout += () =>
        {
            if (GodotObject.IsInstanceValid(node))
                node.QueueFree();
        };
    }
}
