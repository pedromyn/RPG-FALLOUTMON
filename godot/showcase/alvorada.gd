extends "res://showcase/aspect.gd"
## Alvorada, the last sunrise as a white moth, about a hundred and twenty metres high and a hundred and eighty wide. Model: tools/sculpt/alvorada.py.

var fold := 0.0              # 1 her wings shut before her, like a cloak
var beat := 0.0              # -1 wings back, 1 wings forward: one blow with them
var bow := 0.0               # 1 her head low
var sway := 0.0

func _model() -> String: return "alvorada"
func _inside() -> Array: return ["orb", "ray"]

func _materials() -> Dictionary:
	return {"down": _c("fffaf2", Color(0.74, 0.68, 0.88), {"rim": 0.4}, 2.2), "gold": _c("ffc65a", Color(0.76, 0.58, 0.62), {"rim": 0.3}, 1.4), "vein": _c("fff2dc", Color(0.78, 0.68, 0.82)), "day": _c("fff6e2", Color(0.84, 0.74, 0.86)), "dawn": _c("ffd884", Color(0.84, 0.66, 0.76)), "peach": _c("ffaf80", Color(0.80, 0.60, 0.76)), "rose": _c("f47c8e", Color(0.74, 0.56, 0.80)), "dusk": _c("8a5ab0", Color(0.66, 0.56, 0.86)), "night": _c("2c2664", Color(0.62, 0.56, 0.90)),
		"sun": _glow("fffbe4", 1.1, 1.6), "sun_b": _glow("ffe49a", 1.0, 1.4), "orb": _glow("fff0c0", 1.0, 1.15), "ray": _glow("ffd68a", 1.0, 1.2)}

func _move(t: float, o: float) -> void:
	var f := sin(t * 1.1)
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.25 - 0.18 * f, 0))
	_bone("body", Vector3(0.04 * sin(t * 1.1 - 0.6) + 0.20 * bow, 0, 0.02 * sin(t * 0.5)))
	_bone("abdomen", Vector3(0.05 * sin(t * 1.1 - 1.0), 0, 0))
	_bone("tip", Vector3(0.09 * sin(t * 1.1 - 1.5), 0, 0))
	_bone("head", Vector3(0.12 + 0.03 * f + 0.4 * bow - 0.08 * o, 0.35 * sway, 0.05 * sin(t * 0.4)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var wide := 0.10 * f + 0.55 * beat + 1.25 * fold
		_bone("fore_" + s[0], Vector3(0.03 * f, s[1] * -wide, s[1] * (0.05 * f + 0.10 * o)))
		_bone("hind_" + s[0], Vector3(0.03 * f, s[1] * -(0.09 * sin(t * 1.1 - 0.5) + 0.5 * beat + 1.15 * fold), s[1] * (0.04 * sin(t * 1.1 - 0.5) - 0.06 * o)))
		for w in ["foreeye_", "hindeye_"]: _bone(w + s[0], Vector3.ZERO, Vector3(maxf(0.001, o * (1.0 + 0.10 * sin(t * 1.7))), maxf(0.001, minf(1.0, o * 1.5)), 1.0))
		_bone("ant0_" + s[0], Vector3(0.06 * sin(t * 0.9 + s[1]), 0, s[1] * 0.06 * sin(t * 0.8)))
		_bone("ant1_" + s[0], Vector3(0.10 * sin(t * 0.9 + s[1] - 0.8), 0, s[1] * 0.08 * sin(t * 0.8 - 0.8)))
		for i in 3:
			_bone("leg%da_%s" % [i, s[0]], Vector3(0.04 * sin(t * 0.9 + i), 0, 0))
			_bone("leg%db_%s" % [i, s[0]], Vector3(0.06 * sin(t * 0.9 + i - 0.7), 0, 0))
	_bone("halo", Vector3(0, 0, 0.05 * t), Vector3.ONE * maxf(0.001, o))
