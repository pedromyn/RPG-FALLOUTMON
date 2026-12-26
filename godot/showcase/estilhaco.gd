extends "res://showcase/aspect.gd"
## A design for the aspect of Splendour (Hod): a fox of broken mirror, about ninety metres high, with nothing inside. Model: tools/sculpt/estilhaco.py.

var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head low
var gape := 0.0              # 1 its jaws wide open

func _model() -> String: return "estilhaco"
func _size() -> float: return 10.0
func _inside() -> Array: return ["web", "lamp"]

func _materials() -> Dictionary:
	return {"core": _glow("ff8a3c", 1.0, 1.5), "mir_a": _c("eef8ff", Color(0.66, 0.70, 0.96), {"gloss": 1.0}, 1.5), "mir_b": _c("ccdcf4", Color(0.58, 0.62, 0.94), {"gloss": 1.0}, 1.5), "mir_c": _c("8ca6dc", Color(0.54, 0.56, 0.92), {"gloss": 1.0}, 1.5), "mir_d": _c("5a6cb4", Color(0.62, 0.56, 0.92), {"gloss": 1.0}, 1.5), "mir_e": _c("f6e6ff", Color(0.74, 0.60, 0.88), {"gloss": 1.0}, 1.5), "mir_f": _c("b4c4ea", Color(0.62, 0.70, 0.92), {"gloss": 1.0}, 1.5), "rim": _c("5a5a9c", Color(0.6, 0.58, 0.9), {"gloss": 0.8}),
		"void": _c("1a1440", Color(0.6, 0.55, 0.9)), "eye": _glow("fff27a", 1.2, 1.6), "pupil": _c("1a1440", Color(0.6, 0.55, 0.9)),
		"web": _glow("fff27a", 1.0, 1.2), "lamp": _glow("ffffff", 1.0, 1.4)}

func _jaw(n: String, wide: float) -> void: _bone(n + "_jaw", Vector3(wide, 0, 0))
func _ears(n: String, t: float) -> void:
	for s in [["_earl", 1.0], ["_earr", -1.0]]: _bone(n + s[0], Vector3(-0.35 * rage, 0, s[1] * 0.10 * pow(maxf(0.0, sin(t * 0.9 + s[1])), 8.0)))

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.04 * b, 0))
	for g in 48:
		var a := (g % 6 + 0.5) / 6.0 * TAU - PI
		var z := (floorf(g / 6.0) + 0.5) * 1.12 - 4.6
		var far := 0.015 * sin(t * 1.3 + g * 2.1) + 0.02 + o * (0.55 + 0.35 * sin(g * 4.7) + 0.08 * sin(t * 1.1 + g))
		var way := Vector3(sin(a), cos(a), 0.0) + Vector3(0, 0, z * 0.22)
		_bone("bit%d" % g, Vector3(0.12 * sin(g * 3.1), 0.12 * sin(g * 1.7), 0.10 * sin(g * 2.3)) * o, Vector3.ONE, way * far)
	_bone("head", Vector3.ZERO, Vector3.ONE * (1.0 + 0.15 * o), Vector3(0, 0, 0.5 * o))
	_bone("void", Vector3(0, 0, t * 0.2), Vector3.ONE * maxf(0.001, o))
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
