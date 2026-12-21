using System.Reflection;
using Falloutmon.Core;
using Falloutmon.Godot;
using Godot;

namespace Falloutmon.Godot.Input;

/// <summary>
/// Finds the live <see cref="CombatSession"/> without editing CombatDemo.
/// Hover republishes through <see cref="CombatSession.Publish"/> so HUD telegraph stays in sync.
/// </summary>
public static class SessionBridge
{
    static readonly FieldInfo? SessionField =
        typeof(CombatDemo).GetField("_session", BindingFlags.Instance | BindingFlags.NonPublic);

    public static CombatSession? Find(Node from)
    {
        if (from is CombatDemo self)
            return Read(self);

        for (var n = from; n is not null; n = n.GetParent())
        {
            if (n is CombatDemo demo)
                return Read(demo);
        }

        var tree = from.IsInsideTree() ? from.GetTree() : Engine.GetMainLoop() as SceneTree;
        var scene = tree?.CurrentScene ?? tree?.Root;
        if (scene is null) return null;
        var found = FindDemo(scene);
        return found is null ? null : Read(found);
    }

    public static void PublishHover(CombatSession session, Pos? cursor, Move? aiming) =>
        session.Publish([], cursor, aiming);

    static CombatSession? Read(CombatDemo demo)
    {
        if (SessionField?.GetValue(demo) is CombatSession session)
            return session;

        var prop = typeof(CombatDemo).GetProperty("Session", BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic);
        return prop?.GetValue(demo) as CombatSession;
    }

    static CombatDemo? FindDemo(Node node)
    {
        if (node is CombatDemo demo) return demo;
        foreach (var child in node.GetChildren())
        {
            var nested = FindDemo(child);
            if (nested is not null) return nested;
        }

        return null;
    }
}
