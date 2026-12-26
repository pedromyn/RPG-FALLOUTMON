extends "res://showcase/leader_form.gd"
## The General's second form: her white city closes round her and stands up, fourteen metres high. She stands in the door in its breast. Model: tools/sculpt/matriarch.py.

const FLOOR := Vector3(0, 7.93, 1.15)      # where she stands

var raise := 0.0             # 1 the sword high
var stride := 0.0            # how much it walks
var shut := 0.0              # 1 the gate's leaves closed before it
var bow := 0.0

func _init() -> void: body = 1.12
func _who() -> String: return "res_general"
func _model() -> String: return "matriarch"

func _materials() -> Dictionary:
	var shade := Color(0.66, 0.70, 0.88)
	return {"shell": _c("f8f8f8", shade, {"gloss": 0.35, "rim": 0.35}, 1.8), "line": _c("8fa6c8", Color(0.52, 0.56, 0.82)), "frame": _c("c3cde0", Color(0.56, 0.60, 0.82), {"gloss": 0.6}, 1.2), "metal": _c("8e99b0", Color(0.50, 0.52, 0.72), {"gloss": 0.8, "metal": 1.0}, 1.2), "night": _c("39435f", Color(0.52, 0.56, 0.82), {"gloss": 0.5}, 1.2), "glove": _c("ffffff", Color(0.68, 0.70, 0.88), {"rim": 0.35}, 1.6), "silver": _c("dfe3ee", Color(0.62, 0.64, 0.84), {"gloss": 0.6, "rim": 0.4}, 1.4), "blade": _c("e6eefb", Color(0.60, 0.66, 0.88), {"gloss": 0.8, "metal": 1.0}, 1.6),
		"light": _glow("6fd0ff", 1.15, 1.5), "lamp": _glow("dff6ff", 1.3, 1.7), "glow": _glow("a8e4ff", 1.0, 1.3), "gold": _c("ffd24a", Color(0.80, 0.56, 0.52), {"gloss": 0.4}, 1.2), "red": _c("e2574c", Color(0.70, 0.44, 0.60), {}, 1.2), "green": _c("4fb06a", Color(0.50, 0.56, 0.68), {}, 1.2)}

func _dress() -> void:
	# the door carries her: her own place follows the breast
	var i := bones.find_bone("chest") if bones else -1
	if i < 0: return
	var g := bones.get_bone_global_pose(i) * bones.get_bone_global_rest(i).affine_inverse()
	person.transform = Transform3D(g.basis.orthonormalized().scaled(Vector3.ONE * body), g * FLOOR)

func _move(t: float, o: float) -> void:
	var b := sin(t * 1.1)
	var w := sin(t * 2.0) * stride
	_bone("hips", Vector3(0.10 * bow, 0.05 * w, 0), Vector3.ONE, Vector3(0, 0.03 * b - 0.10 * absf(w), 0))
	_bone("chest", Vector3(0.012 * b + 0.22 * bow, -0.08 * w - 0.10 * raise, 0))
	_bone("neck", Vector3(-0.10 * bow, 0, 0))
	_bone("head", Vector3(0.05 + 0.015 * b, 0.10 * sin(t * 0.4) * (1.0 - bow), 0))
	for k in 3: _bone("hair%d" % k, Vector3(0.05 * sin(t * 0.9 + k * 1.3) - 0.10 * stride, 0, 0.04 * sin(t * 0.7 + k * 1.9)))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("leg0_" + s, Vector3(-0.42 * w * m, 0, 0))
		_bone("leg1_" + s, Vector3(0.35 * maxf(0.0, w * m) + 0.1 * absf(stride), 0, 0))
		_bone("foot_" + s, Vector3(0.12 * w * m, 0, 0))
		_bone("gate_" + s, Vector3(0, -m * 0.95 * shut, m * (0.03 * b)), Vector3.ONE, Vector3(-m * 0.9 * shut, 0, 1.3 * shut))
		_bone("leaf_" + s, Vector3(0, -m * 0.03 * b, 0))
		for i in 4: _bone("coat%d_%s" % [i, s], Vector3(0.03 * sin(t * 1.1 - 0.6 + i) * (1.0 if i < 2 else -1.0) - (0.30 * maxf(0.0, w * m) if i == 0 else 0.0), 0, m * 0.025 * sin(t * 0.9 + i)))
	_bone("arm0_l", Vector3(0.03 * b, 0, 0.05 + 0.02 * b))
	_bone("arm1_l", Vector3(-0.15 + 0.02 * b, 0, 0))
	_bone("hand_l", Vector3(0.05 * b, 0, 0))
	_bone("arm0_r", Vector3(-2.0 * raise, 0, -0.03 - 0.25 * raise))
	_bone("arm1_r", Vector3(-0.9 * raise, 0, 0))
	_bone("hand_r", Vector3(0.3 * raise, 0, 0))
	_bone("sword")
