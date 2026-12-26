extends "res://showcase/aspect.gd"
## Ocaso, the end of everything as a black whale that comes up through the floor, about a hundred metres high. Model: tools/sculpt/ocaso.py.

var gape := 0.0              # 1 its jaw hangs wide open
var bow := 0.0               # 1 bent down over the floor
var sway := 0.0
var sweep_l := 0.0           # 1 a fin raised high
var sweep_r := 0.0

func _model() -> String: return "ocaso"
func _inside() -> Array: return ["core"]

func _materials() -> Dictionary:
	return {"black": _c("1e1a34", Color(0.50, 0.44, 0.78), {"rim": 0.45}, 2.4), "ash": _c("6e6688", Color(0.52, 0.46, 0.72), {"rim": 0.2}, 2.0), "fin": _c("3a2c58", Color(0.52, 0.46, 0.78), {"rim": 0.4}, 1.6), "gum": _c("2c2444", Color(0.6, 0.5, 0.8)), "ember": _glow("ff3c30", 1.0, 1.6), "tooth": _c("f6f0ea", Color(0.70, 0.62, 0.80), {}, 1.4), "tooth_b": _c("dcd2d8", Color(0.68, 0.60, 0.80), {}, 1.4), "core": _glow("fff6e0", 1.3, 2.0), "corona": _glow("fff0dc", 1.15, 1.6), "star": _glow("cfd4ff", 1.0, 1.4), "void": _c("0c0a18", Color(0.9, 0.9, 1.0)), "slab": _c("a8a8b4", Color(0.56, 0.56, 0.70), {}, 1.6), "slab_b": _c("8c8c9c", Color(0.56, 0.56, 0.70), {}, 1.6)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.5)
	_bone("root")
	_bone("body0", Vector3(0.02 * b, 0, 0.03 * sin(t * 0.4)))
	_bone("body1", Vector3(0.02 * b + 0.18 * bow, 0.08 * sway, 0.03 * sin(t * 0.4 - 0.5)))
	_bone("body2", Vector3(0.03 * sin(t * 0.5 - 0.5) + 0.25 * bow - 0.06 * o, 0.10 * sway, 0.03 * sin(t * 0.4 - 1.0)))
	_bone("head", Vector3(0.05 + 0.03 * sin(t * 0.5 - 1.0) + 0.25 * bow - 0.16 * maxf(o, gape), 0.15 * sway, 0))
	_bone("jaw", Vector3(0.02 + 0.03 * b + 0.62 * maxf(o, gape), 0, 0))
	_bone("sun", Vector3(0, 0, 0.3 * t), Vector3.ONE * lerpf(0.55, 1.0, maxf(o, gape)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var up := sweep_l if s[0] == "l" else sweep_r
		_bone("fin0_" + s[0], Vector3(0.05 * b, 0, s[1] * (0.07 * b + 0.45 * up + 0.12 * o)))
		_bone("fin1_" + s[0], Vector3(0, 0, s[1] * (0.09 * sin(t * 0.5 - 0.7) + 0.35 * up + 0.15 * o)))
		_bone("fin2_" + s[0], Vector3(0, 0, s[1] * (0.12 * sin(t * 0.5 - 1.3) + 0.3 * up)))
		_bone("eye_" + s[0])
