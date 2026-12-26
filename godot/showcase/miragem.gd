extends "res://showcase/aspect.gd"
## A design for the aspect of Splendour (Hod): a coyote on legs as thin as rain, some ninety metres high, with a false moon in its jaws. Model: tools/sculpt/miragem.py.

var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head low
var gape := 0.0              # 1 its jaws wide open

func _model() -> String: return "miragem"
func _size() -> float: return 10.0
func _inside() -> Array: return ["web", "lamp", "ghost"]

func _materials() -> Dictionary:
	return {"fur": _c("e08a4c", Color(0.62, 0.44, 0.70), {"rim": 0.4}, 2.0), "night": _c("3a2a78", Color(0.46, 0.42, 0.80), {"rim": 0.6}, 2.0), "haze": _c("ffd9a8", Color(0.78, 0.60, 0.80), {"rim": 0.6}, 1.4), "cream": _c("ffeccc", Color(0.74, 0.62, 0.80)), "dark": _c("2a1c48", Color(0.55, 0.48, 0.78), {"gloss": 0.5}), "inner": _c("c65a78", Color(0.62, 0.46, 0.72)), "mouth": _c("7a2250", Color(0.6, 0.45, 0.7)), "teeth": _c("fff6e6", Color(0.74, 0.70, 0.88)),
		"eye": _glow("7af0ff", 1.1, 1.5), "pupil": _c("1c1238", Color(0.6, 0.55, 0.85)), "star": _glow("ffe9b8", 1.05, 1.4), "moon": _glow("fff3c4", 1.1, 1.4), "ring": _glow("ffc890", 0.95, 1.2), "ghost": _c("a68cff", Color(0.76, 0.68, 0.98), {"rim": 0.9}),
		"web": _glow("ffd9a0", 1.0, 1.2), "lamp": _glow("fff6dc", 1.0, 1.4)}

func _jaw(n: String, wide: float) -> void: _bone(n + "_jaw", Vector3(wide, 0, 0))
func _ears(n: String, t: float) -> void:
	for s in [["_earl", 1.0], ["_earr", -1.0]]: _bone(n + s[0], Vector3(-0.35 * rage, 0, s[1] * 0.10 * pow(maxf(0.0, sin(t * 0.9 + s[1])), 8.0)))

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3(0.02 * b, 0, 0), Vector3.ONE, Vector3(0, 0.05 * b, 0))
	_bone("neck", Vector3(0.03 * b + 0.8 * bow, 0.4 * sway, 0))
	_bone("head", Vector3(0.05 * sin(t * 0.8 - 0.8) - 0.3 * bow, 0.4 * sway + 0.06 * sin(t * 0.31), 0.05 * sin(t * 0.27)))
	_jaw("head", 0.48 + 0.25 * gape)
	_ears("head", t)
	_bone("moon", Vector3(0, t * 0.4, 0.3), Vector3.ONE * (1.0 + 0.3 * o))
	for i in 3: _bone("tail%d" % i, Vector3(0.05 * sin(t * 0.9 - i * 0.7), 0.12 * sin(t * 0.7 - i * 0.8), 0))
	for n in ["fore", "hind"]:
		for i in 3:
			for s in ["l", "r"]: _bone("%s%d_%s" % [n, i, s], Vector3(0.012 * sin(t * 0.8 + i + (1.0 if s == "l" else 0.0)), 0, 0))
	for i in 4:                                          # the heads it does not have
		_bone("echo%d" % i, Vector3(0.06 * sin(t * 0.7 + i), 0.10 * sin(t * 0.5 + i * 1.7), 0), Vector3.ONE * maxf(0.001, o))
		_jaw("echo%d" % i, 0.15 + 0.3 * absf(sin(t * 0.8 + i)))
		_ears("echo%d" % i, t + i)
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
