using Godot;

namespace Falloutmon.Godot.Input;

/// <summary>Registers keyboard and gamepad actions at runtime so project.godot stays untouched.</summary>
public static class PulseBindings
{
    public const string CursorUp = "pulse_cursor_up";
    public const string CursorDown = "pulse_cursor_down";
    public const string CursorLeft = "pulse_cursor_left";
    public const string CursorRight = "pulse_cursor_right";
    public const string Confirm = "pulse_confirm";
    public const string Cancel = "pulse_cancel";
    public const string EndTurn = "pulse_end_turn";
    public const string CycleTargetNext = "pulse_cycle_target_next";
    public const string CycleTargetPrev = "pulse_cycle_target_prev";
    public const string CycleMoveNext = "pulse_cycle_move_next";
    public const string CycleMovePrev = "pulse_cycle_move_prev";
    public const string FocusActive = "pulse_focus_active";
    public const string CameraReset = "pulse_camera_reset";
    public const string PanUp = "pulse_pan_up";
    public const string PanDown = "pulse_pan_down";
    public const string PanLeft = "pulse_pan_left";
    public const string PanRight = "pulse_pan_right";
    public const string ZoomIn = "pulse_zoom_in";
    public const string ZoomOut = "pulse_zoom_out";
    public const string OrbitLeft = "pulse_orbit_left";
    public const string OrbitRight = "pulse_orbit_right";
    public const string Move1 = "pulse_move_1";
    public const string Move2 = "pulse_move_2";
    public const string Move3 = "pulse_move_3";
    public const string Move4 = "pulse_move_4";
    public const string Move5 = "pulse_move_5";
    public const string Move6 = "pulse_move_6";
    public const string Move7 = "pulse_move_7";
    public const string Move8 = "pulse_move_8";
    public const string Move9 = "pulse_move_9";

    public static readonly string[] MoveActions =
    [
        Move1, Move2, Move3, Move4, Move5, Move6, Move7, Move8, Move9,
    ];

    public static void Ensure()
    {
        Bind(CursorUp, Key.Up, JoyButton.DpadUp);
        Bind(CursorDown, Key.Down, JoyButton.DpadDown);
        Bind(CursorLeft, Key.Left, JoyButton.DpadLeft);
        Bind(CursorRight, Key.Right, JoyButton.DpadRight);

        Bind(Confirm, Key.Enter, JoyButton.A);
        AddKey(Confirm, Key.Space);
        AddKey(Confirm, Key.KpEnter);

        Bind(Cancel, Key.Escape, JoyButton.B);
        Bind(EndTurn, Key.E, JoyButton.Y);
        AddJoy(EndTurn, JoyButton.Start);

        Bind(CycleTargetNext, Key.Tab, JoyButton.RightShoulder);
        Bind(CycleTargetPrev, Key.Q, JoyButton.LeftShoulder);
        AddKey(CycleTargetPrev, Key.Backtab);

        Bind(CycleMoveNext, Key.Bracketright, JoyButton.X);
        Bind(CycleMovePrev, Key.Bracketleft, JoyButton.Back);

        Bind(FocusActive, Key.F, JoyButton.LeftStick);
        Bind(CameraReset, Key.Home, JoyButton.RightStick);

        BindKey(PanUp, Key.W);
        BindKey(PanDown, Key.S);
        BindKey(PanLeft, Key.A);
        BindKey(PanRight, Key.D);

        BindKey(ZoomIn, Key.Equal);
        AddKey(ZoomIn, Key.KpAdd);
        BindKey(ZoomOut, Key.Minus);
        AddKey(ZoomOut, Key.KpSubtract);

        BindKey(OrbitLeft, Key.Z);
        BindKey(OrbitRight, Key.C);

        BindKey(Move1, Key.Key1);
        BindKey(Move2, Key.Key2);
        BindKey(Move3, Key.Key3);
        BindKey(Move4, Key.Key4);
        BindKey(Move5, Key.Key5);
        BindKey(Move6, Key.Key6);
        BindKey(Move7, Key.Key7);
        BindKey(Move8, Key.Key8);
        BindKey(Move9, Key.Key9);
        AddKey(Move1, Key.Kp1);
        AddKey(Move2, Key.Kp2);
        AddKey(Move3, Key.Kp3);
        AddKey(Move4, Key.Kp4);
        AddKey(Move5, Key.Kp5);
        AddKey(Move6, Key.Kp6);
        AddKey(Move7, Key.Kp7);
        AddKey(Move8, Key.Kp8);
        AddKey(Move9, Key.Kp9);
    }

    static void Bind(string action, Key key, JoyButton button)
    {
        EnsureAction(action);
        AddKey(action, key);
        AddJoy(action, button);
    }

    static void BindKey(string action, Key key)
    {
        EnsureAction(action);
        AddKey(action, key);
    }

    static void EnsureAction(string action)
    {
        if (!InputMap.HasAction(action))
            InputMap.AddAction(action, 0.2f);
    }

    static void AddKey(string action, Key key)
    {
        EnsureAction(action);
        var ev = new InputEventKey { Keycode = key };
        if (!HasEvent(action, ev))
            InputMap.ActionAddEvent(action, ev);
    }

    static void AddJoy(string action, JoyButton button)
    {
        EnsureAction(action);
        var ev = new InputEventJoypadButton { ButtonIndex = button };
        if (!HasEvent(action, ev))
            InputMap.ActionAddEvent(action, ev);
    }

    static bool HasEvent(string action, InputEvent candidate)
    {
        foreach (var existing in InputMap.ActionGetEvents(action))
        {
            if (existing is InputEventKey a && candidate is InputEventKey b && a.Keycode == b.Keycode)
                return true;
            if (existing is InputEventJoypadButton ja && candidate is InputEventJoypadButton jb && ja.ButtonIndex == jb.ButtonIndex)
                return true;
        }

        return false;
    }
}
