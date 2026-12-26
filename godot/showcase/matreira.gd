extends "res://showcase/aspect.gd"
## A design for the aspect of Splendour (Hod): a sitting fox, about ninety metres high, whose seven tails are foxes too. Model: tools/sculpt/matreira.py.

var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head low
var gape := 0.0              # 1 its jaws wide open

func _model() -> String: return "matreira"
func _size() -> float: return 11.0
func _inside() -> Array: return ["web", "lamp"]

func _materials() -> Dictionary:
	return {"fur": _c("e8622c", Color(0.60, 0.40, 0.62), {"rim": 0.35}, 2.0), "cream": _c("fff0dc", Color(0.74, 0.66, 0.84)), "dark": _c("2c2038", Color(0.56, 0.50, 0.76), {"rim": 0.3, "gloss": 0.4}, 1.6), "inner": _c("f0a088", Color(0.68, 0.48, 0.68)), "mouth": _c("8a1f3c", Color(0.6, 0.42, 0.62)), "teeth": _c("fffaf0", Color(0.76, 0.72, 0.88)), "pupil": _c("20142c", Color(0.6, 0.55, 0.8)),
		"eye_a": _glow("4ad8ff", 1.05, 1.5), "eye_b": _glow("7cf06a", 1.05, 1.5), "eye_c": _glow("ffd23c", 1.05, 1.5), "eye_d": _glow("ff6ad0", 1.05, 1.5),
		"web": _glow("ffd23c", 1.0, 1.2), "lamp": _glow("fff6d0", 1.0, 1.4)}

func _jaw(n: String, wide: float) -> void: _bone(n + "_jaw", Vector3(wide, 0, 0))
func _ears(n: String, t: float) -> void:
	for s in [["_earl", 1.0], ["_earr", -1.0]]: _bone(n + s[0], Vector3(-0.35 * rage, 0, s[1] * 0.10 * pow(maxf(0.0, sin(t * 0.9 + s[1])), 8.0)))

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3.ZERO, Vector3(1.0, 1.0 + 0.012 * b, 1.0))
	_bone("chest", Vector3(0.02 * b, 0.08 * sway, 0))
	_bone("neck", Vector3(0.02 * b + 0.5 * bow, 0.3 * sway, 0))
	_bone("head", Vector3(0.03 * b, 0.4 * sway + 0.08 * sin(t * 0.3), 0.10 * sin(t * 0.37)))
	_jaw("head", 0.35 * gape)
	_ears("head", t)
	_bone("lamp")
	for s in ["l", "r"]:
		for n in ["arm0_", "arm1_", "paw_"]: _bone(n + s)
	for i in 7:
		for j in 4: _bone("tail%d_%d" % [i, j], Vector3(0.05 * sin(t * 0.9 + i * 1.3 - j * 0.6) - 0.08 * rage, 0, 0.05 * sin(t * 0.7 + i * 0.9 - j * 0.7) - 0.06 * o * signf(i - 3)))
		_bone("face%d" % i, Vector3(0.08 * sin(t * 1.1 + i * 2.0), 0.16 * sin(t * 0.6 + i * 1.7), 0.08 * sin(t * 0.5 + i)), Vector3.ONE * (1.0 + 0.22 * o))
		_jaw("face%d" % i, 0.06 + 0.10 * (i % 3) + 0.45 * maxf(o, rage) * absf(sin(t * 1.4 + i * 1.1)))
		_ears("face%d" % i, t + i * 1.9)
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
