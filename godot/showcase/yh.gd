extends "res://showcase/aspect.gd"
## YH, the old world as people like to remember it: a grey angel with a face that somebody drew, whose closed wings are the sky. About a hundred and forty metres high. Model: tools/sculpt/yh.py.

var close := 0.0             # 1 the wings folded round the garden, as its sky
var beat := 0.0              # 1 swung forward
var bow := 0.0
var sway := 0.0
var lift_l := 0.0
var lift_r := 0.0

func _model() -> String: return "yh"
func _size() -> float: return 12.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"grey": _c("8f909c", Color(0.58, 0.58, 0.78), {"rim": 0.25}, 2.0), "grey_b": _c("767785", Color(0.58, 0.56, 0.76), {}, 1.2), "paper": _c("f7f4ec", Color(0.80, 0.80, 0.92), {"rim": 0.1}, 1.4), "line": _c("4a4c5c", Color(0.7, 0.7, 0.85)),
		"white": _c("fdfdff", Color(0.72, 0.78, 0.94), {"rim": 0.25}, 1.6), "cream": _c("f4ead8", Color(0.80, 0.74, 0.86), {"rim": 0.2}, 1.3), "sky": _c("8cc8f4", Color(0.62, 0.66, 0.92), {"rim": 0.2}, 1.2), "dusk": _c("c9b6ee", Color(0.70, 0.64, 0.88), {}, 1.0), "gold": _c("f4cc74", Color(0.80, 0.62, 0.62), {"gloss": 0.4}, 1.0), "ring": _glow("ffe7a6", 1.1, 1.5),
		"moon": _glow("dcecff", 1.05, 1.5), "crater": _c("a9bde8", Color(0.8, 0.8, 0.95)), "beak": _c("e0a94e", Color(0.74, 0.56, 0.60), {"gloss": 0.4}, 1.2), "tower": _c("ffffff", Color(0.74, 0.78, 0.94), {}, 0.8), "window": _glow("ffdf90", 1.0, 1.3), "leaf": _c("6fae78", Color(0.52, 0.62, 0.72))}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.8)
	_bone("body", Vector3(0.02 * f, 0, 0.012 * sin(t * 0.4)))
	_bone("chest", Vector3(0.02 * sin(t * 0.8 - 0.5) + 0.35 * bow, 0.12 * sway, 0))
	_bone("neck", Vector3(0.10 + 0.20 * bow, 0.10 * sway, 0))
	_bone("head", Vector3(0.10 + 0.02 * f, 0.30 * sway, 0.35 * smoothstep(0.55, 1.0, sin(t * 0.31)) - 0.03))      # now and then it tilts its head
	_bone("halo", Vector3(0, 0, 0.03 * t))
	for s in [["l", 1.0, lift_l], ["r", -1.0, lift_r]]:
		var m: float = s[1]
		_bone("wing0_" + s[0], Vector3(0.10 * close, -m * (0.06 * f + 0.55 * beat + 0.95 * close), m * (0.05 * f + 0.10 * o - 0.05 * close)))
		_bone("wing1_" + s[0], Vector3(0.0, -m * (0.08 * sin(t * 0.8 - 0.7) + 0.5 * beat + 0.75 * close), m * 0.06 * sin(t * 0.8 - 0.7)))
		_bone("wingb0_" + s[0], Vector3(0, -m * (0.05 * sin(t * 0.8 - 0.4) + 0.3 * beat + 0.55 * close), m * 0.04 * sin(t * 0.8 - 0.4)))
		_bone("wingb1_" + s[0], Vector3(0, -m * (0.06 * sin(t * 0.8 - 1.0) + 0.5 * close), 0))
		_bone("wingc0_" + s[0], Vector3(0.5 * close, 0, m * (0.03 * f - 0.10 * o + 0.10 * close)))
		_bone("wingc1_" + s[0], Vector3(0.6 * close, 0, m * (0.05 * sin(t * 0.8 - 0.9) + 0.25 * close)))
		_bone("arm0_" + s[0], Vector3(0.03 * f - 0.9 * s[2], m * 0.35 * o, m * 0.15 * o))
		_bone("arm1_" + s[0], Vector3(0.03 * sin(t * 0.8 - 0.5) - 0.3 * s[2], m * 0.30 * o, 0))
		_bone("hand_" + s[0], Vector3(0.05 * sin(t + m), 0, 0.04 * sin(t * 0.7)))
	for i in 18: _bone("sheet%d" % i, Vector3(t * 0.3 + i, t * 0.21 + i * 2.0, 0.6 * sin(t * 0.5 + i)), Vector3.ONE, Vector3(0.3 * sin(t * 0.3 + i), 0.5 * sin(t * 0.4 + i * 1.7), 0.3 * cos(t * 0.27 + i)))
