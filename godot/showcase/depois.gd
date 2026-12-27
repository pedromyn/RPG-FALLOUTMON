extends "res://showcase/aspect.gd"
## Depois, whom Sachi lets out of the dead General: darkness as tall as a mountain that hates whatever is new, with pieces of her machine in it. About three hundred and sixty metres high. Model: tools/sculpt/depois.py.

var bow := 0.0               # 1 bent far over the ground
var sway := 0.0
var lift_l := 0.0            # 1 an arm raised: the machine's
var lift_r := 0.0            # the one of darkness
var lit := 0.0               # 1 what it has swallowed burns behind the plates

func _model() -> String: return "depois"
func _size() -> float: return 18.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"dark": _c("171326", Color(0.40, 0.34, 0.66), {"rim": 0.55}, 2.2), "dusk": _c("5a4a8c", Color(0.50, 0.44, 0.76), {"rim": 0.4}, 1.0), "pale": _glow("f0ecff", 1.1, 1.5), "shell": _c("f4f2ee", Color(0.62, 0.62, 0.82), {"gloss": 0.35, "rim": 0.2}, 1.8), "edge": _c("8f98ae", Color(0.56, 0.56, 0.78), {"gloss": 0.5}, 1.2),
		"heart": _glow("ff7a4a", 1.0, 1.8), "cable": _c("6d7488", Color(0.52, 0.52, 0.76), {"gloss": 0.5}, 1.0)}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.6)
	_bone("foot", Vector3.ZERO, Vector3(1.0 + 0.012 * f, 1.0, 1.0 + 0.012 * f))
	_bone("belly", Vector3(0.03 * f + 0.22 * bow, 0.10 * sway, 0.03 * sin(t * 0.41)))
	_bone("chest", Vector3(0.03 * sin(t * 0.6 - 0.6) + 0.34 * bow - 0.08 * o, 0.14 * sway, 0.03 * sin(t * 0.41 - 0.6)), Vector3.ONE * (1.0 + 0.02 * sin(t * 1.2)))
	_bone("neck", Vector3(0.04 * sin(t * 0.6 - 1.1) + 0.20 * bow, 0.2 * sway, 0))
	_bone("head", Vector3(0.06 * sin(t * 0.6 - 1.5) - 0.25 * bow + 0.06, 0.25 * sway + 0.10 * sin(t * 0.29), 0.10 * sin(t * 0.5)))
	_bone("arm0_r", Vector3(0.04 * f - 1.2 * lift_r, 0, 0.04 * f - 0.25 * o))
	_bone("arm1_r", Vector3(0.05 * sin(t * 0.6 - 0.7) - 0.5 * lift_r, 0, 0))
	_bone("hand_r", Vector3(0.06 * sin(t * 0.9), 0.05 * sin(t * 0.7), 0))
	_bone("arm0_b", Vector3(0.03 * sin(t * 0.5 + 1.0), 0, 0.03 * sin(t * 0.6 + 2.0)))
	_bone("arm1_b", Vector3(0.04 * sin(t * 0.5), 0, 0))
	_bone("hand_b", Vector3(0.05 * sin(t * 0.8 + 1.0), 0, 0))
	for q in [["c", 1.0, 0.7], ["d", -1.0, 1.9], ["e", 1.0, 3.1]]:      # three more, that wait their turn
		_bone("arm0_" + q[0], Vector3(0.05 * sin(t * 0.5 + q[2]) - 0.25 * o, 0, q[1] * 0.06 * sin(t * 0.45 + q[2])))
		_bone("arm1_" + q[0], Vector3(0.08 * sin(t * 0.5 + q[2] - 0.8), 0, 0))
		_bone("hand_" + q[0], Vector3(0.12 * sin(t * 0.7 + q[2]), 0.06 * sin(t * 0.6), 0))
	_bone("leaf_l", Vector3(0, 0.06 * sin(t * 0.8), 0.03 * sin(t * 0.6)))
	_bone("leaf_r", Vector3(0.10 * sin(t * 0.9), 0, 0.07 * sin(t * 0.7)))
	# the machine's arm goes in small jerks, as if somebody else moved it
	var j := snappedf(sin(t * 1.3), 0.35)
	_bone("arm0_l", Vector3(0.05 * j - 1.2 * lift_l, 0, 0.05 * j))
	_bone("arm1_l", Vector3(0.10 * snappedf(sin(t * 1.3 - 0.8), 0.35) - 0.4 * lift_l, 0, 0))
	_bone("hand_l", Vector3(0, 0.15 * snappedf(sin(t * 0.9), 0.5), 0))
	_bone("plate", Vector3(0.03 * j, 0, 0.03 * sin(t * 0.7)))
	_bone("helm", Vector3(0.04 * sin(t * 0.8), 0.05 * j, 0.05 * sin(t * 0.5)))
	for i in 5: _bone("coat%d" % i, Vector3(0.05 * sin(t * 0.7 + i), 0, 0.05 * sin(t * 0.5 + i * 2.0)), Vector3.ONE, Vector3(0, 0.12 * sin(t * 0.6 + i * 1.4), 0))
	for h in hot: if h[0].get_shader_parameter("tint") == Color("ff7a4a"): h[1] = lerpf(0.55, 1.7, lit)
