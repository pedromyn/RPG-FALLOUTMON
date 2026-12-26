extends "res://showcase/aspect.gd"
## Unissono, the last form of the founder of the Concord, about a hundred metres high with his halo. Model: tools/sculpt/unissono.py.

var bow := 0.0               # 1 his face low over the floor
var sway := 0.0              # his head to the side
var embrace := 0.0           # 1 all hands closed before him
var lift_l := 0.0            # 1 the hands of one side raised to strike
var lift_r := 0.0

func _model() -> String: return "unissono"
func _inside() -> Array: return ["core", "inner"]

func _materials() -> Dictionary:
	return {"cream": _c("fdf3e0", Color(0.76, 0.66, 0.80), {"rim": 0.25}, 2.2), "gold": _c("f0b440", Color(0.76, 0.52, 0.52), {"gloss": 0.5, "rim": 0.3}, 1.8), "gold_b": _c("d08e30", Color(0.72, 0.50, 0.54), {"gloss": 0.4}, 1.4), "deep": _c("2c2470", Color(0.52, 0.46, 0.76), {"rim": 0.2}, 1.6), "skin": _c("fff6ec", Color(0.80, 0.66, 0.76), {"rim": 0.3}, 1.8), "line": _c("6a4030", Color(0.7, 0.6, 0.7)), "lip": _c("e09a86", Color(0.74, 0.60, 0.70)), "hair": _c("fbeec4", Color(0.80, 0.68, 0.74), {"rim": 0.4}, 1.8),
		"lamp": _glow("fff0a8", 1.2, 1.6), "sleep": _glow("ffdf80", 1.0, 1.35), "child": _c("fffaf0", Color(0.86, 0.66, 0.66)), "core": _glow("fffbe6", 1.3, 1.9), "inner": _glow("ffd870", 1.0, 1.15)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.7)
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.12 + 0.12 * sin(t * 0.5), 0))
	_bone("body", Vector3(0.03 * sin(t * 0.45), 0, 0.02 * sin(t * 0.38)))
	_bone("chest", Vector3(0.02 * b + 0.45 * bow - 0.05 * o, 0.12 * sway, 0))
	_bone("neck", Vector3(0.06 + 0.25 * bow, 0.15 * sway, 0))
	_bone("head", Vector3(0.10 + 0.02 * b + 0.1 * bow - 0.16 * o, 0.25 * sway, 0.05 * sin(t * 0.3)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var up := lift_l if s[0] == "l" else lift_r
		_bone("face_" + s[0], Vector3(0, s[1] * 0.75 * o, s[1] * -0.10 * o), Vector3.ONE, Vector3(s[1] * 0.42 * o, 0, 0.05 * o))
		for h in [["up_", 0.0, 1.0], ["mid_", 1.7, 0.8], ["low_", 3.1, 0.6]]:
			var f := sin(t * 0.8 + h[1] + s[1])
			_bone(h[0] + s[0], Vector3(-0.8 * up, s[1] * (0.06 * f - 0.9 * embrace), s[1] * (0.05 * f + 0.25 * o)), Vector3.ONE, Vector3(s[1] * (0.5 * o - 1.1 * embrace), 0.16 * f + 1.6 * up * h[2], 0.9 * embrace + 0.3 * o))
		for i in 9:
			for j in 3: _bone("h%d%d_%s" % [i, j, s[0]], Vector3(0.07 * sin(t * 0.9 - j * 0.9 + i), 0, s[1] * (0.06 * sin(t * 0.7 - j * 0.8 + i * 1.3) + 0.10 * o)))
	_bone("ring", Vector3(0, 0, 0.02 * sin(t * 0.3)))
	_bone("rays", Vector3(0, 0, -0.10 * t), Vector3.ONE * (1.0 + 0.10 * o))
	for k in 12:
		var a := k * TAU / 12.0
		var far := 0.95 * o + 0.10 * o * sin(t * 1.1 + k * 1.9)
		_bone("arc%d" % k, Vector3(0, 0, -0.25 * o * sin(t * 0.5 + k)), Vector3.ONE, Vector3(sin(a) * far, cos(a) * far, 0.35 * o))
