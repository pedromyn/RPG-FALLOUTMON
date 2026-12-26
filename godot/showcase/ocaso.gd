extends "res://showcase/aspect.gd"
## Ocaso, the end of everything: a whale a kilometre long whose body is the universe. Model: tools/sculpt/ocaso.py.

var gape := 0.0              # 1 its jaw hangs wide open
var bow := 0.0               # 1 its head down over the floor
var sway := 0.0              # its head to the side
var turn := 0.0              # its whole length bent to a side
var burst := 0.0             # 1 the worlds beside it quite broken apart

func _model() -> String: return "ocaso"
func _size() -> float: return 45.0
func _inside() -> Array: return ["core"]

func _materials() -> Dictionary:
	var skin := Looks.shader("cosmos.gdshader")
	skins.append(skin)
	return {"cosmos": skin, "folds": _c("4c4684", Color(0.46, 0.42, 0.78), {"rim": 0.3}, 2.0), "gum": _c("241c48", Color(0.6, 0.5, 0.8)), "ember": _glow("ff5a6a", 1.0, 1.6), "tooth": _c("fdf6ee", Color(0.72, 0.64, 0.84), {}, 1.2), "tooth_b": _c("dcd2e4", Color(0.68, 0.60, 0.82), {}, 1.2), "core": _glow("fff6e0", 1.3, 2.0), "corona": _glow("fff0dc", 1.15, 1.6), "void": _c("0a0816", Color(0.9, 0.9, 1.0)), "gold": _c("f0b440", Color(0.76, 0.52, 0.56), {"gloss": 0.5, "rim": 0.3}, 1.4), "gold_b": _c("d08e30", Color(0.72, 0.50, 0.56), {}, 1.2),
		"rose": _glow("f0688e", 1.0, 1.25), "peach": _glow("ffc49a", 1.05, 1.3), "blue": _glow("4a78e8", 1.0, 1.25), "ice": _glow("b4e0ff", 1.05, 1.3), "violet": _glow("8a4ce0", 1.0, 1.25), "star": _glow("ffffff", 1.1, 1.5), "world": _c("5aa8a0", Color(0.50, 0.50, 0.76), {"rim": 0.2}, 1.6), "world_b": _c("c88a6a", Color(0.58, 0.46, 0.70), {"rim": 0.2}, 1.6), "hot": _glow("ff8a3c", 1.1, 1.5)}

func _move(t: float, o: float) -> void:
	var g := maxf(o, gape)
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.25 * sin(t * 0.3), 0))
	_bone("head", Vector3(0.03 * sin(t * 0.4) + 0.30 * bow - 0.14 * g, 0.25 * sway, 0.03 * sin(t * 0.27)))
	_bone("jaw", Vector3(0.02 + 0.02 * sin(t * 0.4) + 0.50 * g, 0, 0))
	for i in 3: _bone("body%d" % i, Vector3(0.05 * sin(t * 0.4 - 0.7 * (i + 1)) - 0.15 * bow, 0.18 * turn + 0.02 * sin(t * 0.25 - i), 0))
	_bone("tail", Vector3(0.12 * sin(t * 0.4 - 3.0), 0.25 * turn, 0))
	_bone("sun", Vector3(0, 0, 0.3 * t), Vector3.ONE * lerpf(0.5, 1.0, g))
	for s in [["l", 1.0], ["r", -1.0]]:
		for i in 3: _bone("fin%d_%s" % [i, s[0]], Vector3(0, 0, s[1] * (0.10 * sin(t * 0.4 - 0.6 * i) + 0.05 * o)))
		_bone("eye_" + s[0])
	for i in 7: _bone("gal%d" % i, Vector3.ZERO, Vector3.ONE * (1.0 + 0.03 * sin(t * 0.8 + i)))
	for i in 3: _bone("far%d" % i, Vector3.ZERO, Vector3.ONE, Vector3(0, 0.2 * sin(t * 0.3 + i * 2.0), 0))
	for i in 4:
		_bone("icon%d" % i, Vector3(0.05 * sin(t * 0.5 + i), 0, 0.10 * sin(t * 0.22 + i * 1.3)), Vector3.ONE, Vector3(0, 0.08 * sin(t * 0.6 + i), 0))
		_bone("w%d" % i, Vector3(0, 0.08 * t, 0), Vector3.ONE, Vector3(0, 0.15 * sin(t * 0.35 + i * 1.7), 0))
		for k in 9:
			var n := "w%dp%d" % [i, k]
			var b := bones.find_bone(n)
			var away := bones.get_bone_rest(b).origin
			_bone(n, Vector3(0.1 * sin(t * 0.4 + k), 0, 0.1 * cos(t * 0.3 + k)), Vector3.ONE, away * (0.04 * sin(t * 0.5 + k) + 0.5 * o + 1.2 * burst))
