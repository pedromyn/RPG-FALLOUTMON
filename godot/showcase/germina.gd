extends "res://showcase/aspect.gd"
## Germina, the new thing that the seeds began by themselves, about ninety metres high. Model: tools/sculpt/germina.py.

var bow := 0.0               # 1 its head down to the floor
var sway := 0.0              # its head to the side
var tilt := 0.0              # its head leans, as it wonders
var crouch := 0.0            # 1 its legs bent, before a leap

func _model() -> String: return "germina"
func _inside() -> Array: return ["petal", "petal_b", "lamp"]

func _materials() -> Dictionary:
	return {"skin": _c("c4f0d4", Color(0.60, 0.66, 0.84), {"rim": 0.45}, 2.2), "vein": _c("58c096", Color(0.56, 0.60, 0.80), {"rim": 0.2}, 1.4), "leaf": _c("7ad860", Color(0.54, 0.62, 0.74), {"rim": 0.2}, 1.4), "rim": _c("2a5a60", Color(0.62, 0.62, 0.80)), "eye": _c("24224e", Color(0.62, 0.58, 0.88), {"gloss": 0.5}), "spark": _glow("ff7a90", 1.0, 1.5), "spark_b": _glow("ffffff", 1.2, 1.4), "cheek": _c("ffb0a8", Color(0.78, 0.68, 0.84)), "shell": _c("6a2c50", Color(0.56, 0.46, 0.76), {"gloss": 0.4, "rim": 0.3}, 2.2), "shell_b": _c("e8b48c", Color(0.70, 0.56, 0.70), {}, 1.4),
		"petal": _c("ff8a90", Color(0.76, 0.56, 0.78), {"rim": 0.3}, 1.6), "petal_b": _c("ffc4a4", Color(0.78, 0.60, 0.76), {"rim": 0.3}, 1.6), "lamp": _glow("fff2b0", 1.0, 1.6), "lamp2": _glow("ff8a90", 1.15, 1.7)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 1.1)
	_bone("root")
	_bone("body", Vector3(0.03 * b - 0.10 * o + 0.12 * bow, 0, 0.03 * sin(t * 0.7)), Vector3.ONE, Vector3(0, 0.06 * b - 1.3 * crouch, 0))
	_bone("neck", Vector3(0.05 * sin(t * 1.1 - 0.5) + 0.8 * bow - 0.15 * o, 0.3 * sway, 0))
	_bone("head", Vector3(0.10 + 0.04 * sin(t * 1.1 - 0.9) + 0.4 * bow - 0.12 * o, 0.4 * sway + 0.10 * sin(t * 0.37), 0.10 * sin(t * 0.45) + 0.4 * tilt))
	for s in [["l", 1.0], ["r", -1.0]]:
		_bone("hood_" + s[0], Vector3(-0.55 * o, s[1] * 0.55 * o, s[1] * -0.55 * o), Vector3.ONE, Vector3(s[1] * 0.45 * o, 0, -0.55 * o))
		for k in ["f", "b"]:
			var q := 1.0 if k == "f" else -1.0
			_bone(k + "0_" + s[0], Vector3(-0.03 * b * q - 0.45 * crouch * q, 0, s[1] * (0.02 * b + 0.15 * crouch)))
			_bone(k + "1_" + s[0], Vector3(0.05 * b * q + 0.8 * crouch * q, 0, 0))
			_bone(k + "2_" + s[0], Vector3(-0.03 * b * q - 0.4 * crouch * q, 0, 0))
	_bone("tail0", Vector3(0.06 * sin(t * 0.8), 0.10 * sin(t * 0.9), 0))
	_bone("tail1", Vector3(0.10 * sin(t * 0.8 - 0.8) + 0.25 * o, 0.12 * sin(t * 0.9 - 0.8), 0))
	_bone("sprout0", Vector3(0.10 * sin(t * 1.3), 0, 0.10 * sin(t * 1.0)))
	_bone("sprout1", Vector3(0.14 * sin(t * 1.3 - 0.8), 0, 0.14 * sin(t * 1.0 - 0.8)))
	for i in 11: _bone("petal%d" % i, Vector3(0.06 * sin(t * 1.2 + i), 0, 0.03 * sin(t * 0.9 + i * 0.7)), Vector3.ONE * maxf(0.001, smoothstep(0.15, 1.0, o)))
	_bone("heart", Vector3.ZERO, Vector3.ONE * (1.0 + 0.05 * sin(t * 2.4)))
