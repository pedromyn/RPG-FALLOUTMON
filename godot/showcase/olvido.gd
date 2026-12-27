extends "res://showcase/aspect.gd"
## Olvido, the shape that forgetting took in a house with too many rooms, about ninety metres high. Model: tools/sculpt/olvido.py.

var bow := 0.0               # 1 bent down until its hands sweep the floor
var sway := 0.0
var lift_l := 0.0            # 1 an arm raised
var lift_r := 0.0
var out := 0.0               # 1 the lamps in its rooms have gone out

func _model() -> String: return "olvido"
func _size() -> float: return 10.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"grey": _c("8f909c", Color(0.58, 0.58, 0.78), {"rim": 0.25}, 2.0), "grey_b": _c("767785", Color(0.58, 0.56, 0.76), {}, 1.2), "paper": _c("f7f4ec", Color(0.80, 0.80, 0.92), {"rim": 0.1}, 1.4), "line": _c("4a4c5c", Color(0.7, 0.7, 0.85)),
		"wall": _c("ffe2b0", Color(0.86, 0.66, 0.62)), "wall_b": _c("f0b878", Color(0.84, 0.62, 0.60)), "wood": _c("7a5240", Color(0.62, 0.48, 0.60)), "frame": _c("fbf7ee", Color(0.8, 0.75, 0.8)), "blue": _c("4f8fd8", Color(0.5, 0.5, 0.8)), "roof": _c("5b6fa0", Color(0.52, 0.52, 0.78), {}, 1.0),
		"dark": _c("2c2c3c", Color(0.8, 0.8, 0.95)), "lamp": _glow("ffc873", 1.0, 1.3), "shade": _glow("fff0c8", 1.2, 1.5)}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.7)
	_bone("hip", Vector3(0.10 * bow, 0, 0.02 * sin(t * 0.35)), Vector3.ONE, Vector3(0, -0.5 * bow, 0))
	_bone("belly", Vector3(0.02 * f + 0.25 * bow - 0.05 * o, 0.08 * sway, 0))
	_bone("chest", Vector3(0.02 * sin(t * 0.7 - 0.5) + 0.30 * bow - 0.12 * o, 0.14 * sway, 0.02 * f))
	_bone("neck", Vector3(0.04 * f - 0.10 * bow, 0.20 * sway, 0))
	_bone("head", Vector3(0.05 * sin(t * 0.5) + 0.12, 0.12 * sin(t * 0.23), 0.16 * sin(t * 0.31) + 0.10))
	for s in [["l", 1.0, lift_l], ["r", -1.0, lift_r]]:
		_bone("arm0_" + s[0], Vector3(0.05 * sin(t * 0.6 + s[1]) - 1.5 * s[2] - 0.2 * bow, 0, s[1] * (0.03 * f + 0.25 * o + 0.2 * s[2])))
		_bone("arm1_" + s[0], Vector3(0.06 * sin(t * 0.6 + s[1] - 0.7) - 0.4 * s[2], 0, 0))
		_bone("hand_" + s[0], Vector3(0.10 * sin(t * 0.6 + s[1] - 1.3), 0, 0.05 * sin(t * 0.8)))
	for i in 26: _bone("sheet%d" % i, Vector3(t * 0.3 + i, t * 0.21 + i * 2.0, 0.6 * sin(t * 0.5 + i)), Vector3.ONE, Vector3(0.3 * sin(t * 0.3 + i), 0.5 * sin(t * 0.4 + i * 1.7) + 0.4 * o, 0.3 * cos(t * 0.27 + i)))
