extends "res://showcase/aspect.gd"
## A design for the aspect of Splendour (Hod): the shadow of a small golden fox, about a hundred metres high. Model: tools/sculpt/penumbra.py.

var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head low
var dart := Vector3.ZERO     # how far the little fox has run
var turned := 0.0            # where it looks
var scurry := 0.0            # 1 while it runs
var gape := 0.0              # 1 its jaws wide open

func _model() -> String: return "penumbra"
func _size() -> float: return 10.0
func _inside() -> Array: return ["web", "lamp", "spy", "spy_b"]

func _materials() -> Dictionary:
	return {"shadow": _c("2a2050", Color(0.44, 0.40, 0.76), {"rim": 0.35}, 2.2), "pool": _c("1e1740", Color(0.6, 0.55, 0.9)), "murk": _c("4a2c84", Color(0.50, 0.42, 0.82), {"rim": 0.5}), "grin": _glow("fff0b4", 1.15, 1.5), "eye": _glow("ffcf4a", 1.15, 1.6), "eye_b": _glow("7af0ff", 1.1, 1.4), "pupil": _c("1c1238", Color(0.6, 0.55, 0.85)), "spy": _glow("ffcf4a", 1.1, 1.4), "spy_b": _c("1c1238", Color(0.6, 0.55, 0.85)), "gold": _c("ffb43c", Color(0.70, 0.50, 0.58), {"rim": 0.5, "gloss": 0.4}, 1.2), "cream": _c("fff2d8", Color(0.74, 0.64, 0.82)), "dark": _c("4a2440", Color(0.55, 0.45, 0.7)), "inner": _c("f08a7a", Color(0.66, 0.46, 0.66)), "mouth": _c("4a2440", Color(0.55, 0.45, 0.7)), "web2": _glow("ffe08a", 1.1, 1.4),
		"web": _glow("ffcf4a", 1.0, 1.2), "lamp": _glow("fff6d0", 1.0, 1.4)}

func _jaw(n: String, wide: float) -> void: _bone(n + "_jaw", Vector3(wide, 0, 0))
func _ears(n: String, t: float) -> void:
	for s in [["_earl", 1.0], ["_earr", -1.0]]: _bone(n + s[0], Vector3(-0.35 * rage, 0, s[1] * 0.10 * pow(maxf(0.0, sin(t * 0.9 + s[1])), 8.0)))

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3(0.03 * b, 0, 0.04 * sin(t * 0.5)))
	_bone("chest", Vector3(0.03 * b + 0.3 * bow, 0.1 * sway, 0.03 * sin(t * 0.5 - 0.6)))
	_bone("neck", Vector3(0.03 * sin(t * 0.8 - 0.5) + 0.3 * bow, 0.2 * sway, 0))
	_bone("head", Vector3(0.05 * sin(t * 0.8 - 1.0), 0.3 * sway + 0.08 * sin(t * 0.33), 0.14 * sin(t * 0.29)))
	_jaw("head", 0.05 + 0.5 * maxf(gape, o * 0.6))
	_ears("head", t)
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("arm0_" + s, Vector3(0.05 * sin(t * 0.7 + m) - 0.5 * rage, 0, m * (0.06 * b + 0.15 * o)))
		_bone("arm1_" + s, Vector3(0.06 * sin(t * 0.7 + m - 0.7), 0, 0))
		_bone("hand_" + s, Vector3(0.08 * sin(t * 0.7 + m - 1.4), 0, 0))
		for i in 4: _bone("claw%d_%s" % [i, s], Vector3(0.12 * sin(t * 1.2 - i * 0.6 + m), 0, 0))
	_bone("fox", Vector3(0.12 * sin(t * 16.0) * scurry, turned, 0), Vector3.ONE * (1.0 + 0.02 * sin(t * 2.0)), dart + Vector3(0, 0.10 * absf(sin(t * 9.0)) * scurry, 0))
	_bone("face", Vector3(-0.1, 0.25 * sin(t * 0.7), 0.1 * sin(t * 0.9)))
	_jaw("face", 0.0)
	_ears("face", t * 1.6)
	for i in 2: _bone("wag%d" % i, Vector3(0, 0.25 * sin(t * 1.8 - i * 0.7), 0))
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
