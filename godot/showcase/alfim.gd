extends "res://showcase/aspect.gd"
## Alfim, the angel that is the end and the beginning of everything, about a hundred and eighty metres high. Model: tools/sculpt/alfim.py.

var beat := 0.0              # -1 its great wings back, 1 swung forward
var bow := 0.0               # 1 bent over the floor
var sway := 0.0
var part := 0.0              # 1 its hands far apart, the orb large between them
var lift_l := 0.0            # 1 an arm raised
var lift_r := 0.0
var near := 0.0              # 1 its head and the orb drawn together, so that one can stand before them
var small := {}              # planet: how large it is beside the size it was made with

func _model() -> String: return "alfim"
func _size() -> float: return 12.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"ivory": _c("fff6e6", Color(0.80, 0.70, 0.84), {"rim": 0.3}, 2.0), "pearl": _c("f6dcc0", Color(0.80, 0.66, 0.80), {"rim": 0.2}, 1.4), "gold": _c("f2ba4c", Color(0.76, 0.54, 0.54), {"gloss": 0.5, "rim": 0.3}, 1.4), "night": _c("2a2250", Color(0.52, 0.46, 0.80), {"rim": 0.45}, 2.0), "dusk": _c("4a3288", Color(0.54, 0.46, 0.80), {"rim": 0.4}, 1.4), "violet": _c("a05ae0", Color(0.62, 0.52, 0.84), {"rim": 0.3}), "violet_l": _glow("b07aff", 1.1, 1.6),
		"void": _c("0a0814", Color(0.9, 0.9, 1.0)), "coral": _c("ee7a6a", Color(0.70, 0.50, 0.66), {"rim": 0.35}, 1.4), "peach": _c("ffc79a", Color(0.76, 0.58, 0.68), {"rim": 0.2}, 1.2), "teal": _c("3f9c9a", Color(0.48, 0.52, 0.76), {"rim": 0.35}, 1.4), "foam": _c("bfe8dc", Color(0.62, 0.64, 0.82), {"rim": 0.2}, 1.2), "blue": _c("4a68c8", Color(0.50, 0.48, 0.80), {"rim": 0.35}, 1.4),
		"lamp": _glow("ffe9a8", 1.2, 1.8), "sun": _glow("fff6d8", 1.2, 1.7)}

## How the ways of its planets lean, and how fast each goes round. As in tools/sculpt/alfim.py.
const WAYS := [[0.16, 0.10, 0.10], [-0.20, 0.16, 0.07], [-0.20, 0.16, 0.07], [0.10, -0.24, -0.055], [0.10, -0.24, -0.055], [-0.10, -0.10, 0.04], [-0.10, -0.10, 0.04], [0.20, 0.06, -0.03], [0.20, 0.06, -0.03]]

func _move(t: float, o: float) -> void:
	for i in 9:
		var n := Vector3(sin(WAYS[i][0]), 1.0, sin(WAYS[i][1])).normalized()
		_bone("way%d" % i, Basis(n, t * WAYS[i][2] * (1.0 + 2.0 * rage)).get_euler())
		_bone("planet%d" % i, Vector3(0, t * 0.3, 0), Vector3.ONE * maxf(small.get(i, 1.0), 0.001))
	var f := sin(t * 0.9)
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.55 - 0.16 * f, 0))
	_bone("body", Vector3(0.03 * sin(t * 0.9 - 0.7) + 0.20 * bow, 0, 0.02 * sin(t * 0.4)))
	_bone("chest", Vector3(-0.04 + 0.02 * f + 0.30 * bow - 0.08 * o, 0.12 * sway, 0))
	_bone("neck", Vector3(0.10 + 0.15 * bow, 0.10 * sway, 0))
	_bone("head", Vector3(0.12 + 0.02 * f - 0.14 * o, 0.25 * sway, 0.04 * sin(t * 0.35)), Vector3.ONE * lerpf(1.0, 0.5, near))
	_bone("corona", Vector3(0, 0, 0.2 * t), Vector3.ONE * lerpf(0.55, 1.35, o))
	for s in [["l", 1.0], ["r", -1.0]]:
		var q: String = s[0]
		var m: float = s[1]
		for i in 3: _bone("lid%d_%s" % [i, q], Vector3(0, m * (0.95 * o + 0.02 * sin(t * 1.2 + i)), m * (0.8 - 0.7 * i) * o), Vector3.ONE, Vector3(m * 0.25 * o, 0, -0.1 * o))
		_bone("ring_" + q, Vector3(0.05 * sin(t * 0.5), m * (0.10 * sin(t * 0.33) + 0.35 * o), m * 0.12 * t), Vector3.ONE, Vector3(m * 0.35 * o, 0.3 * o, 0))
		_bone("wing0_" + q, Vector3(0, -m * (0.10 * f + 0.6 * beat), m * (0.07 * f + 0.10 * o)))
		_bone("wing1_" + q, Vector3(0, -m * (0.12 * sin(t * 0.9 - 0.7) + 0.5 * beat), m * (0.09 * sin(t * 0.9 - 0.7) + 0.08 * o)))
		_bone("wingb0_" + q, Vector3(0, -m * (0.08 * sin(t * 0.9 - 0.4) + 0.4 * beat), m * 0.06 * sin(t * 0.9 - 0.4)))
		_bone("wingb1_" + q, Vector3(0, -m * 0.08 * sin(t * 0.9 - 1.1), m * 0.08 * sin(t * 0.9 - 1.1)))
		for i in 4:
			_bone("leg%d0_%s" % [i, q], Vector3(0.05 * sin(t * 0.7 + i * 1.4), 0, m * (0.05 * sin(t * 0.6 + i * 1.9) + 0.14 * o)))
			_bone("leg%d1_%s" % [i, q], Vector3(0.09 * sin(t * 0.7 + i * 1.4 - 0.9), 0, m * (0.09 * sin(t * 0.6 + i * 1.9 - 0.9) + 0.10 * o)))
		var up := lift_l if q == "l" else lift_r
		_bone("arm0_" + q, Vector3(0.03 * f - 1.0 * up, m * 0.25 * maxf(part, o * 0.6), m * (0.25 * maxf(part, o * 0.6) + 0.5 * up)))
		_bone("arm1_" + q, Vector3(0.03 * sin(t * 0.9 - 0.5) - 0.4 * up, m * 0.4 * maxf(part, o * 0.6), 0))
		_bone("hand_" + q, Vector3(0.05 * sin(t * 1.0 + m), 0, 0.05 * sin(t * 0.8 + m)))
	_bone("orb", Vector3(0, 0.0, 0.10 * sin(t * 0.5)), Vector3.ONE * (1.0 + 0.5 * maxf(part, o)) * lerpf(1.0, 0.42, near), Vector3(0, 0.08 * sin(t * 1.3) - 1.1 * o, 0.3 * maxf(part, o)))
