extends "res://showcase/aspect.gd"
## Oco, whom Sachi lets out of the dead Champion: hunger, as the bare skeleton of a tyrannosaur, about two hundred and thirty metres high. Its eyes are caged behind its ribs. Model: tools/sculpt/oco.py.

const EYES := 46             # `EYES` in the model as well; the first are the largest
var stride := 0.0            # 1 running
var bow := 0.0               # 1 its head down at the ground
var sway := 0.0
var gape := 0.25             # 1 the jaws wide open
var shut := {}               # eye: 1 when it is closed
var gaze := Vector2.ZERO     # where all its eyes look: right and up, -1 to 1

func _model() -> String: return "oco"
func _size() -> float: return 17.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"bone": _c("f6f0e2", Color(0.62, 0.56, 0.72), {"rim": 0.25}, 1.8), "bone_b": _c("dccdb4", Color(0.60, 0.52, 0.68), {"rim": 0.2}, 1.2), "flesh": _c("b3222e", Color(0.52, 0.28, 0.46), {"gloss": 0.55, "rim": 0.25}, 0.8), "void": _c("14060c", Color(0.8, 0.7, 0.85)),
		"eye": _c("a5141f", Color(0.52, 0.30, 0.46), {"gloss": 0.8, "rim": 0.3}, 1.0), "iris": _glow("ff4a32", 1.05, 1.7), "steel": _c("5a606e", Color(0.50, 0.48, 0.72), {"gloss": 0.5}, 1.0), "steel_b": _c("353845", Color(0.5, 0.48, 0.7)), "light": _glow("ff5a3c", 1.2, 1.7)}

func _move(t: float, o: float) -> void:
	var u := t * 3.2
	var b := sin(t * 1.0)
	_bone("hip", Vector3(0.015 * b + 0.25 * bow, 0.05 * sin(u) * stride, 0.03 * sin(u) * stride), Vector3.ONE, Vector3(0, 0.05 * b + 0.15 * absf(sin(u)) * stride - 0.3 * bow, 0))
	_bone("chest", Vector3(0.02 * sin(t - 0.5) + 0.12 * bow - 0.08 * o, 0.14 * sway, 0))
	_bone("neck0", Vector3(0.04 * sin(t - 0.9) + 0.25 * bow - 0.08 * o, 0.20 * sway, 0))
	_bone("neck1", Vector3(0.04 * sin(t - 1.2) + 0.20 * bow - 0.08 * o, 0.20 * sway, 0.04 * sin(t * 0.4)))
	_bone("head", Vector3(0.05 * sin(t - 1.5) - 0.40 * bow - 0.15 * maxf(gape, o), 0.20 * sway + 0.10 * sin(t * 0.37), 0.12 * sin(t * 0.55)))
	_bone("jaw", Vector3(0.60 * maxf(gape, o) - 0.22 + 0.06 * maxf(0.0, sin(t * 7.0)) * maxf(0.0, sin(t * 0.5)), 0, 0))      # its teeth chatter now and then
	for i in 4: _bone("tail%d" % i, Vector3(0.03 * sin(t * 0.9 - i * 0.6), 0.10 * sin(t * 0.7 - i * 0.7) - 0.15 * sway, 0))
	for s in [["l", 1.0], ["r", -1.0]]:
		var k := sin(u) * float(s[1]) * stride
		_bone("leg0_" + s[0], Vector3(-0.45 * k, 0, 0))
		_bone("leg1_" + s[0], Vector3(0.35 * maxf(0.0, k), 0, 0))
		_bone("leg2_" + s[0], Vector3(-0.2 * k, 0, 0))
		_bone("foot_" + s[0], Vector3(0.3 * k, 0, 0))
		_bone("small0_" + s[0], Vector3(0.12 * sin(t * 2.3 + s[1]), 0, 0))
		_bone("small1_" + s[0], Vector3(0.20 * sin(t * 2.3 + s[1] - 0.6), 0, 0))
	for i in EYES:                                # they jostle for a place and blink, never all at once
		var open_: float = 1.0 - shut.get(i, 0.0)
		if fmod(t + i * 1.37, 6.1) < 0.14: open_ = minf(open_, 0.1)
		_bone("eye%d" % i, Vector3(0.18 * snappedf(sin(t * 0.8 + i * 2.0), 0.5) - 0.6 * gaze.y, 0.25 * snappedf(sin(t * 0.6 + i * 1.3), 0.5) + 0.6 * gaze.x, 0), Vector3(1, maxf(0.08, open_), 1), Vector3(0.03 * sin(t * 1.7 + i), 0.04 * sin(t * 1.3 + i * 2.0), 0.03 * sin(t * 1.1 + i)))
