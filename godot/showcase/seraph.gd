extends "res://showcase/leader_form.gd"
## The Archmage's second form: a serpent with six wings, and everything she said the child had seen looks out of them. Model: tools/sculpt/seraph.py.

var beat := 0.0              # -1 her great wings back, 1 swung forward
var veil := 0.0              # 1 the lower wings folded before her
var reach_l := 0.0           # 1 a golden hand raised
var reach_r := 0.0
var gaze := Vector2.ZERO     # where all the eyes look: right and up
var blink := 0.0             # 1 all of them closed

func _init() -> void:
	body = 1.75
	act = "Spell_Simple_Idle_Loop"
func _who() -> String: return "con_archmage"
func _model() -> String: return "seraph"

func _materials() -> Dictionary:
	return {"scale": _c("4a3a92", Color(0.54, 0.46, 0.80), {"rim": 0.45, "gloss": 0.35}, 1.8), "belly": _c("f1e2c8", Color(0.72, 0.60, 0.78), {"rim": 0.2}, 1.2), "gold": _c("f2ba4c", Color(0.76, 0.54, 0.54), {"gloss": 0.6, "rim": 0.3}, 1.2), "feather": _c("38307e", Color(0.54, 0.46, 0.80), {"rim": 0.4}, 1.4), "page": _c("fbf1dc", Color(0.76, 0.66, 0.82), {"rim": 0.2}, 1.2), "lilac": _c("9a7ad8", Color(0.62, 0.52, 0.84), {"rim": 0.3}, 1.0),
		"skin": _c("e2a63c", Color(0.70, 0.48, 0.54), {"gloss": 0.6, "rim": 0.35}, 1.6), "white": _c("fffaf0", Color(0.80, 0.70, 0.86)), "iris": _glow("8a3ae0", 1.0, 1.3), "lamp": _glow("ffe9a8", 1.2, 1.8)}

func _dress() -> void:
	person.position = Vector3(0, 2.75, 0)
	for b in ["L_UpperLeg", "R_UpperLeg"]: _fold(b)

func _move(t: float, o: float) -> void:
	var f := sin(t * 1.5)
	_bone("hips", Vector3(0.02 * f, 0, 0.02 * sin(t * 0.7)))
	_bone("breast", Vector3(-0.02 * f, 0, 0))
	for i in 10: _bone("s%d" % i, Vector3(0, 0.05 * sin(t * 0.9 - i * 0.7) * smoothstep(2.0, 7.0, i), 0) if i > 2 else Vector3(0.02 * sin(t * 1.1 - i), 0, 0.02 * sin(t * 0.8 - i)))
	_bone("crown", Vector3(0.05 * sin(t * 0.8), 0.3 * t, 0.05 * cos(t * 0.7)), Vector3.ONE, Vector3(0, 0.05 * sin(t * 1.3), 0))
	_bone("wheel0", Vector3(0, 0.25 * sin(t * 0.4), 0.22 * t))
	_bone("wheel1", Vector3(0.2 * sin(t * 0.5), 0, -0.30 * t))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		for k in 3:
			var a := sin(t * 1.5 - k * 0.6)
			_bone("w%d0_%s" % [k, s], Vector3(0, -m * (0.10 * a + 0.6 * beat + (1.3 * veil if k == 2 else 0.0)), m * (0.08 * a + 0.10 * o)))
			_bone("w%d1_%s" % [k, s], Vector3(0, -m * (0.14 * sin(t * 1.5 - k * 0.6 - 0.8) + 0.5 * beat + (0.8 * veil if k == 2 else 0.0)), m * 0.10 * sin(t * 1.5 - k * 0.6 - 0.8)))
		var up := reach_l if s == "l" else reach_r
		_bone("arm0_" + s, Vector3(-0.9 * up + 0.04 * f, 0, m * (0.4 * up + 0.03 * f)))
		_bone("arm1_" + s, Vector3(-0.6 * up + 0.05 * sin(t * 1.5 - 0.7), 0, 0))
		_bone("hand_" + s, Vector3(0.06 * sin(t * 1.2 + m) + 0.4 * up, 0, 0.05 * sin(t * 0.9 + m)))
	for i in bones.get_bone_count():
		var n := bones.get_bone_name(i)
		if not (n.begins_with("se") or n.begins_with("we") or "e" in n.right(2) and n.begins_with("wheel") and n.length() > 6): continue
		var shut := maxf(blink, smoothstep(0.985, 1.0, sin(t * 0.7 + i * 1.7)))
		_bone(n, Vector3(-0.35 * gaze.y + 0.10 * sin(t * 0.6 + i), 0.45 * gaze.x + 0.14 * sin(t * 0.47 + i * 0.8), 0), Vector3(1, 1.0 - 0.9 * shut, 1))
