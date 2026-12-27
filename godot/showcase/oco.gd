extends "res://showcase/aspect.gd"
## Oco, whom Sachi lets out of the dead Champion: hunger, as a tyrannosaur of raw flesh, about two hundred and thirty metres high with the arms on its back. Its eyes hang in the air round it. Model: tools/sculpt/oco.py.

const EYES := 29             # the first nineteen in the air, the others in its flanks and its second throat
var stride := 0.0            # 1 running
var bow := 0.0               # 1 its head down at the ground
var sway := 0.0
var gape := 0.25             # 1 the jaws wide open
var lift := 0.0              # 1 the Champion's arm raised
var shut := {}               # eye: 1 when it is closed

func _model() -> String: return "oco"
func _size() -> float: return 17.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"flesh": _c("b02c34", Color(0.46, 0.26, 0.44), {"gloss": 0.55, "rim": 0.35}, 2.0), "gum": _c("e8707a", Color(0.62, 0.38, 0.52), {"gloss": 0.6, "rim": 0.2}, 1.0), "tongue": _c("7c1a3a", Color(0.50, 0.32, 0.56), {"gloss": 0.7, "rim": 0.3}, 1.2), "void": _c("0e0408", Color(0.9, 0.8, 0.9)),
		"bone": _c("f2e2c4", Color(0.70, 0.54, 0.62), {}, 1.2), "bone_b": _c("cfae8c", Color(0.66, 0.50, 0.60), {}, 1.0), "eye": _c("fff6dc", Color(0.82, 0.66, 0.72), {"gloss": 0.8}, 1.4), "iris": _glow("ffb01e", 1.1, 1.6),
		"steel": _c("5a606e", Color(0.50, 0.48, 0.72), {"gloss": 0.5}, 1.0), "steel_b": _c("353845", Color(0.5, 0.48, 0.7)), "light": _glow("ff5a3c", 1.2, 1.7)}

func _move(t: float, o: float) -> void:
	var u := t * 3.2
	var b := sin(t * 1.1)
	_bone("hip", Vector3(0.02 * b + 0.28 * bow, 0.06 * sin(u) * stride, 0.03 * sin(u) * stride), Vector3.ONE, Vector3(0, 0.05 * b + 0.12 * absf(sin(u)) * stride - 0.3 * bow, 0))
	_bone("chest", Vector3(0.03 * sin(t * 1.1 - 0.5) + 0.12 * bow - 0.10 * o, 0.18 * sway, 0), Vector3.ONE * (1.0 + 0.012 * b))
	_bone("neck", Vector3(0.05 * sin(t * 1.1 - 0.9) + 0.30 * bow - 0.15 * o, 0.25 * sway, 0))
	_bone("head", Vector3(0.05 * sin(t * 1.1 - 1.3) - 0.35 * bow - 0.22 * maxf(gape, o), 0.25 * sway + 0.08 * sin(t * 0.37), 0.10 * sin(t * 0.6)))
	_bone("jaw", Vector3(0.62 * maxf(gape, o) - 0.12, 0, 0))
	for i in 4: _bone("tail%d" % i, Vector3(0.04 * sin(t * 0.9 - i * 0.6), 0.10 * sin(t * 0.8 - i * 0.7) - 0.15 * sway, 0))
	for s in [["l", 1.0], ["r", -1.0]]:
		var k := sin(u) * float(s[1]) * stride
		_bone("leg0_" + s[0], Vector3(-0.45 * k, 0, 0))
		_bone("leg1_" + s[0], Vector3(0.35 * maxf(0.0, k), 0, 0))
		_bone("leg2_" + s[0], Vector3(-0.2 * k, 0, 0))
		_bone("foot_" + s[0], Vector3(0.3 * k, 0, 0))
	_bone("small0", Vector3(0.15 * sin(t * 2.7), 0, 0))
	_bone("small1", Vector3(0.25 * sin(t * 2.7 - 0.6), 0, 0))
	_bone("arm0", Vector3(0.04 * b - 1.3 * lift, 0, -0.03 * b))
	_bone("arm1", Vector3(0.03 * sin(t * 1.1 - 0.4) - 0.5 * lift, 0, 0))
	_bone("hand", Vector3(0.05 * sin(t * 1.3), 0, 0))
	_bone("ring", Vector3(0, t * 0.06, 0), Vector3.ONE * (1.0 + 0.12 * o))
	for i in EYES:
		var open_: float = 1.0 - shut.get(i, 0.0)
		if fmod(t + i * 1.37, 6.1) < 0.14: open_ = minf(open_, 0.1)      # they blink, never all at once
		_bone("eye%d" % i, Vector3(0.10 * sin(t * 0.9 + i * 2.0), 0.16 * sin(t * 0.7 + i), 0) if i < 19 else Vector3(0.12 * sin(t * 1.7 + i), 0.12 * sin(t * 1.3 + i * 2.0), 0), Vector3(1, maxf(0.06, open_), 1), Vector3(0, 0.25 * sin(t * 0.8 + i * 1.9), 0) if i < 19 else Vector3.ZERO)
	for i in 8:                                   # the arms on its back grope about, each for itself
		_bone("lost%da" % i, Vector3(0.12 * sin(t * 1.3 + i * 1.7), 0.10 * sin(t * 0.9 + i), 0.14 * sin(t * 1.1 + i * 2.3)))
		_bone("lost%db" % i, Vector3(0.20 * sin(t * 1.7 + i * 1.1) - 0.2 * o, 0, 0.14 * sin(t * 1.4 + i)))
		_bone("lost%dh" % i, Vector3(0.25 * sin(t * 2.3 + i * 2.0), 0, 0.15 * sin(t * 1.9 + i)))
