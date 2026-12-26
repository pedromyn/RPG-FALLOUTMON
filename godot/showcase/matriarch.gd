extends "res://showcase/leader_form.gd"
## The General's second form: the white city has grown into her, and she carries it on her back. Model: tools/sculpt/matriarch.py.

const WAIST := Vector3(0, 2.95, 0.0)       # where her own feet would be

var raise := 0.0             # 1 the sword high
var stride := 0.0            # how much it walks
var cradle := 0.0            # 1 the empty arm closed before her
var bow := 0.0
var blink := 0.0             # 1 all its eyes closed

func _init() -> void: body = 1.75
func _who() -> String: return "res_general"
func _model() -> String: return "matriarch"

func _materials() -> Dictionary:
	var shade := Color(0.60, 0.62, 0.86)
	return {"shell": _c("f6f6fa", shade, {"gloss": 0.35, "rim": 0.35}, 1.8), "line": _c("7f97c4", Color(0.52, 0.54, 0.82)), "frame": _c("b4c2dc", Color(0.56, 0.58, 0.82), {"gloss": 0.6}, 1.2), "night": _c("33406a", Color(0.52, 0.52, 0.82), {"gloss": 0.5}), "roof": _c("5f78b4", Color(0.52, 0.52, 0.84), {"rim": 0.2}, 1.2), "window": _glow("ffe2a0", 1.0, 1.4),
		"flesh": _c("c96c94", Color(0.62, 0.42, 0.66), {"rim": 0.35, "gloss": 0.3}, 1.8), "root": _c("a44c78", Color(0.54, 0.38, 0.66), {"rim": 0.3}, 1.2), "glove": _c("f2d3dc", Color(0.68, 0.54, 0.76), {"rim": 0.35, "gloss": 0.3}, 1.6), "silver": _c("dfe3ee", Color(0.62, 0.64, 0.84), {"gloss": 0.6, "rim": 0.4}, 1.0), "blade": _c("dfeaff", Color(0.56, 0.62, 0.88), {"gloss": 0.8, "metal": 1.0}, 1.6),
		"white": _c("fbf8ff", Color(0.74, 0.70, 0.88)), "iris": _glow("2f9cff", 1.0, 1.4), "pupil": _c("141a3a", Color(0.8, 0.8, 0.9)), "light": _glow("6fd0ff", 1.15, 1.6), "lamp": _glow("dff6ff", 1.3, 1.7), "glow": _glow("a8e4ff", 0.95, 1.3), "gold": _c("ffd24a", Color(0.80, 0.56, 0.52), {"gloss": 0.4}, 1.0), "red": _c("e2473c", Color(0.70, 0.44, 0.60), {}, 1.0), "green": _c("4fb06a", Color(0.50, 0.56, 0.68), {}, 1.0)}

func _dress() -> void:
	# she goes where the beast's neck carries her
	for b in ["L_UpperLeg", "R_UpperLeg"]: _fold(b)
	var i := bones.find_bone("waist") if bones else -1
	var g := bones.get_bone_global_pose(i) * bones.get_bone_global_rest(i).affine_inverse() if i >= 0 else Transform3D.IDENTITY
	person.transform = Transform3D(g.basis.orthonormalized().scaled(Vector3.ONE * body), g * WAIST)

func _move(t: float, _o: float) -> void:
	var b := sin(t * 1.2)
	_bone("body", Vector3(0.10 * bow + 0.008 * b, 0.03 * sin(t * 2.4) * stride, 0.02 * sin(t * 4.8) * stride), Vector3.ONE, Vector3(0, 0.05 * b, 0))
	_bone("waist", Vector3(0.18 * bow - 0.02 * b, -0.10 * raise, 0))
	_bone("city", Vector3(0.006 * b, 0, 0.008 * sin(t * 0.8)))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		for n in 3:                              # three feet stand while the other three step
			var w := t * 4.8 + (PI if (n % 2 == 0) == (s == "l") else 0.0)
			var up := maxf(0.0, sin(w)) * stride
			_bone("leg%da_%s" % [n, s], Vector3(-0.008 * b, -m * 0.22 * cos(w) * stride, m * (0.35 * up - 0.012 * b)))
			_bone("leg%db_%s" % [n, s], Vector3(0, 0, -m * (0.25 * up + 0.004 * b)))
	_bone("arm0_l", Vector3(0.03 * b, -0.15 * cradle, 0.03 * b))
	_bone("arm1_l", Vector3(0.03 * sin(t * 1.2 - 0.6), -0.35 * cradle, 0))
	_bone("hand_l", Vector3(0.05 * sin(t * 1.2 - 1.0), -0.25 * cradle, 0.04 * b))
	_bone("arm0_r", Vector3(-1.0 * raise + 0.02 * b, 0, -0.30 * raise))
	_bone("arm1_r", Vector3(-1.0 * raise, 0, 0))
	_bone("hand_r", Vector3(-0.3 * raise, 0, 0))
	_bone("sword")
	for k in 14:
		var shut := maxf(blink, smoothstep(0.985, 1.0, sin(t * 0.7 + k * 1.7)))
		_bone("eye%d" % k, Vector3(0.10 * sin(t * 0.6 + k), 0.16 * sin(t * 0.47 + k * 0.8), 0), Vector3(1, 1.0 - 0.9 * shut, 1))
