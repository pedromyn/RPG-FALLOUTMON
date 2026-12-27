extends "res://showcase/leader_form.gd"
## The General's second form: the war machine she let herself be shut in, eleven metres high. Its hatch opens, and there she is. Model: tools/sculpt/matriarch.py.

const SEAT := Vector3(0, 5.42, 0.42)       # where her feet would be, in the model

var raise := 0.0             # 1 the sword high
var stride := 0.0            # how much it walks
var guard := 0.0             # 1 the shield before it
var hatch := 0.0             # 1 the door in its breast open
var spread := 0.0            # 1 its six blades fanned out
var bow := 0.0               # 1 on one knee
var chop := 0.0              # 1 the sword level before it
var twist := 0.0             # -1 to 1: turned in its waist
var stamp := 0.0             # 1 a foot lifted

func _init() -> void: body = 1.0
func _who() -> String: return "res_general"
func _model() -> String: return "matriarch"
func _size() -> float: return 1.2

func _materials() -> Dictionary:
	var shade := Color(0.60, 0.64, 0.86)
	var beam := StandardMaterial3D.new()
	beam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.albedo_color = Color(0.20, 0.66, 1.0, 0.55)
	return {"shell": _c("f7f8fc", shade, {"gloss": 0.4, "rim": 0.25}, 1.6), "navy": _c("3a56a0", Color(0.50, 0.50, 0.80), {"gloss": 0.5, "rim": 0.2}, 1.2), "night": _c("2c3350", Color(0.52, 0.52, 0.80), {"gloss": 0.5}, 1.0), "metal": _c("7e889e", Color(0.50, 0.52, 0.74), {"gloss": 0.8, "metal": 1.0}, 1.2), "frame": _c("aab8d4", Color(0.54, 0.56, 0.80), {"gloss": 0.6}, 1.0),
		"gold": _c("f4c04a", Color(0.76, 0.54, 0.54), {"gloss": 0.7, "metal": 1.0}, 1.0), "silver": _c("dfe3ee", Color(0.62, 0.64, 0.84), {"gloss": 0.6, "rim": 0.4}, 1.2), "light": _glow("5fd0ff", 1.15, 1.6), "lamp": _glow("dff6ff", 1.4, 1.8), "glow": _glow("8fdcff", 1.0, 1.4), "beam": beam, "red": _c("e2473c", Color(0.70, 0.44, 0.60)), "green": _c("4fb06a", Color(0.50, 0.56, 0.68))}

func _dress() -> void:
	for b in ["L_UpperLeg", "R_UpperLeg"]: _fold(b)
	person.visible = hatch > 0.02
	var i := bones.find_bone("chest") if bones else -1
	var g := bones.get_bone_global_pose(i) * bones.get_bone_global_rest(i).affine_inverse() if i >= 0 else Transform3D.IDENTITY
	person.transform = Transform3D(g.basis.orthonormalized().scaled(Vector3.ONE * body), g * SEAT)

func _move(t: float, _o: float) -> void:
	var b := sin(t * 1.3)
	var w := sin(t * 2.6) * stride
	_bone("hips", Vector3(0.10 * bow, 0.08 * w, 0), Vector3.ONE, Vector3(0, 0.02 * b - 0.08 * absf(w) - 1.75 * bow, 0))
	_bone("chest", Vector3(0.012 * b + 0.14 * bow, -0.14 * w - 0.22 * raise + 0.30 * guard + 0.9 * twist, 0))
	_bone("neck")
	_bone("head", Vector3(0.05 + 0.10 * bow, 0.10 * sin(t * 0.5) * (1.0 - bow) + 0.18 * raise - 0.28 * guard, 0))
	_bone("hatch", Vector3(1.75 * hatch, 0, 0))
	for k in 3: _bone("hair%d" % k, Vector3(0.05 * sin(t * 0.9 + k * 1.3) - 0.14 * absf(stride), 0, 0.04 * sin(t * 0.7 + k * 1.9)))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		var front := bow if s == "l" else 0.0
		var back := bow if s == "r" else 0.0
		var a := -0.48 * w * m - 1.45 * front - 0.10 * back
		var k := 0.45 * maxf(0.0, w * m) + 0.08 * absf(stride) + 1.55 * front + 1.45 * back
		if s == "r":
			a -= 1.0 * stamp
			k += 1.1 * stamp
		_bone("leg0_" + s, Vector3(a, 0, m * 0.05))
		_bone("leg1_" + s, Vector3(k, 0, 0))
		_bone("foot_" + s, Vector3(-a - k + 0.9 * back, 0, -m * 0.05))
		_bone("front_" + s, Vector3(-0.10 + minf(a, 0.0) * 0.9 - 0.02 * b, 0, 0))
		_bone("side_" + s, Vector3(0.5 * a * bow, 0, m * (0.05 + 0.02 * b + 0.10 * absf(stride))))
		_bone("tail_" + s, Vector3(0.05 + 0.03 * sin(t * 1.3 - 0.7) + 0.25 * absf(stride) + 0.4 * bow, 0, m * 0.03))
		for i in 3: _bone("wing%d_%s" % [i, s], Vector3(0.02 * sin(t * 1.3 - i * 0.5), 0, -m * (0.24 * (i - 0.6) * spread + 0.02 * sin(t * 1.1 - i))))
	_bone("arm0_l", Vector3(-0.10 - 0.75 * guard + 0.02 * b, 0, 0.10 + 0.02 * b))
	_bone("arm1_l", Vector3(-0.15 - 0.55 * guard, -0.5 * guard, 0))
	_bone("hand_l")
	_bone("shield", Vector3(1.40 * guard, 0.15 * guard, 0))
	_bone("arm0_r", Vector3(0.10 - 2.35 * raise - 0.9 * chop + 0.02 * b, 0, -0.10 - 0.25 * raise))
	_bone("arm1_r", Vector3(-0.25 - 0.55 * raise - 0.3 * chop, 0, 0))
	_bone("hand_r", Vector3(0.6 * raise, 0, 0))
	_bone("sword", Vector3(1.25 * raise + 2.1 * chop, 0, 0))
	var glow := 1.0 + 0.12 * sin(t * 23.0)
	_bone("beam", Vector3.ZERO, Vector3(glow, 1, glow))
