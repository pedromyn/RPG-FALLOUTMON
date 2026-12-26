extends "res://showcase/aspect.gd"
## Regaco, the aspect of Mercy (Chesed): a toad about fifty metres wide that carries its young in its back and gives without end. Model: tools/sculpt/regaco.py.

const EGGS := 27
var gape := 0.0              # 1 its throat swollen for a song
var give := 0.0              # 1 holding out the light in its hands
var hop := 0.0               # 1 gathered to leap, -1 stretched out in the air
var sway := 0.0
var eggs := 0

func _model() -> String: return "regaco"
func _size() -> float: return 10.0
func _inside() -> Array: return ["sky", "star", "web_l", "lamp"]

func _materials() -> Dictionary:
	var skin := _c("2f7f8e", Color(0.44, 0.50, 0.78), {"rim": 0.45, "gloss": 0.25}, 2.2)
	return {"skin": skin, "lid": _c("266a80", Color(0.44, 0.48, 0.78), {"rim": 0.4}, 1.8), "belly": _c("bfe8d4", Color(0.56, 0.62, 0.84), {"rim": 0.2}), "mouth": _c("173a52", Color(0.6, 0.6, 0.85)), "void": _c("173a52", Color(0.6, 0.6, 0.85)), "egg": _glow("ffeeb0", 1.05, 1.35), "tadpole": _c("24506a", Color(0.55, 0.6, 0.85)),
		"wart": _c("4fa8a4", Color(0.48, 0.56, 0.80), {"gloss": 0.5}), "spark": _glow("a8ffe0", 1.0, 1.4), "orb": _c("fff4d6", Color(0.72, 0.70, 0.86), {"gloss": 0.8}), "iris": _glow("ffc65a", 1.0, 1.15), "iris_b": _glow("ff9a6a", 1.0, 1.1), "pupil": _c("142a44", Color(0.6, 0.6, 0.85), {"gloss": 0.6}), "glint": _glow("ffffff", 1.0, 1.0),
		"tip": skin, "web": _c("58b8b0", Color(0.50, 0.58, 0.82)), "ray": _glow("fff6cc", 1.0, 1.3), "strand": _c("3e9a8c", Color(0.48, 0.56, 0.80)), "leaf": _glow("ffe08a", 1.0, 1.3), "sky": _glow("20286e", 1.0, 1.0), "star": _glow("fff2c4", 1.1, 1.4), "web_l": _glow("a8ffe8", 1.0, 1.2), "lamp": _glow("fffbe0", 1.1, 1.5)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.7)
	var g := maxf(gape, o)
	_bone("root")
	_bone("body", Vector3(0.03 * b - 0.12 * hop, 0.04 * sway, 0), Vector3(1.0 + 0.012 * b, 1.0 + 0.02 * b - 0.10 * maxf(hop, 0.0), 1.0 + 0.012 * b), Vector3(0, 0.04 * b - 0.25 * hop + 0.35 * o, 0))
	_bone("head", Vector3(-0.03 * b - 0.10 * g, 0.12 * sway + 0.03 * sin(t * 0.31), 0.02 * sin(t * 0.4)))
	_bone("jaw")
	_bone("sac", Vector3(0.04 * sin(t * 0.9), 0.05 * sin(t * 0.6), 0), Vector3.ONE * maxf(0.001, g * (1.0 + 0.05 * sin(t * 1.7))), Vector3(0, 0.10 * g, 0.55 * g))
	_bone("gift", Vector3(0.1 * sin(t * 0.8), t * 0.3, 0.1 * sin(t)), Vector3.ONE, Vector3(0, 0.10 * sin(t * 1.1) + 0.7 * give + 3.6 * o, 0.7 * give + 0.6 * o))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("eye_" + s, Vector3(0.06 * sin(t * 0.5) + 0.12 * give, 0.12 * sin(t * 0.37), 0))
		_bone("lid_" + s, Vector3(0.75 if asleep or fmod(t, 6.7) < 0.22 else -0.35 * o - 0.3 * rage, 0, 0))
		_bone("arm0_" + s, Vector3(-0.30 * give - 0.2 * hop, -m * 0.25 * o, m * (0.02 * b + 0.25 * o)))
		_bone("arm1_" + s, Vector3(-0.25 * give, 0, 0))
		_bone("hand_" + s, Vector3(0.1 * b, 0, 0))
		_bone("leg0_" + s, Vector3(-0.5 * minf(hop, 0.0), 0, 0))
		_bone("leg1_" + s, Vector3(0.9 * minf(hop, 0.0), 0, 0))
		_bone("foot_" + s)
		for i in 4: _bone("mane%d_%s" % [i, s], Vector3(0.05 * sin(t * 0.9 + i), 0, m * (0.06 * sin(t * 0.8 - i * 0.7) + 0.20 * o)))
	if eggs == 0: while bones.find_bone("egg%d" % eggs) >= 0: eggs += 1
	for i in eggs:                                       # its young rise in a ring over it
		var at := bones.get_bone_rest(bones.find_bone("egg%d" % i)).origin
		var a := i * 2.39996 + t * 0.22
		var r := 2.4 + 0.75 * fmod(i * 0.618, 1.0) * 2.0
		var to := Vector3(r * sin(a), 3.0 + 1.9 * fmod(i * 0.377, 1.0) + 0.2 * sin(t + i), r * cos(a) * 0.9 + 0.3)
		_bone("egg%d" % i, Vector3(0, a * o, 0), Vector3.ONE * (1.0 + 0.04 * sin(t * 1.4 + i) + 0.25 * o), (to - at) * o)
