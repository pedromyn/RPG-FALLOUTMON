extends "res://showcase/aspect.gd"
## Depois, whom Sachi lets out of the dead General: hatred of whatever is new. Her machine, whole and black, about three hundred metres high, with a cloak of darkness that hides the horizon. Model: tools/sculpt/depois.py.

var bow := 0.0               # 1 bent forward over the ground
var sway := 0.0
var lift_l := 0.0            # 1 an arm raised
var lift_r := 0.0            # the one with the glaive
var sweep := 0.0             # -1 the glaive drawn back, 1 swung through
var step_ := 0.0             # 1 one foot forward
var lit := 0.0               # 1 the streak in its face burns white
var tide := 0.0              # 1 the cloak rises and comes forward

func _model() -> String: return "depois"
func _size() -> float: return 18.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"dark0": _glow("30245a", 1.0, 1.0), "dark1": _glow("1c1538", 1.0, 1.0), "dark2": _glow("0b0817", 1.0, 1.0), "shell": _c("2d2b3a", Color(0.44, 0.40, 0.66), {"gloss": 0.55, "rim": 0.6}, 2.0), "edge": _c("6b6a80", Color(0.46, 0.44, 0.68), {"gloss": 0.6, "rim": 0.4}, 1.2), "cable": _c("34323f", Color(0.46, 0.44, 0.68), {"gloss": 0.4, "rim": 0.3}, 1.0), "heart": _glow("ff6a2a", 1.15, 1.9)}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.55)
	_bone("hip", Vector3(0.10 * bow, 0.05 * sway, 0), Vector3.ONE, Vector3(0, 0.03 * f - 0.6 * bow - 0.3 * step_, 0.5 * step_))
	_bone("chest", Vector3(0.012 * f + 0.45 * bow - 0.06 * o, 0.18 * sway + 0.45 * sweep, 0.01 * sin(t * 0.4)))
	_bone("neck", Vector3(0.02 * sin(t * 0.55 - 0.6) + 0.10 * bow, 0.15 * sway - 0.2 * sweep, 0))
	_bone("head", Vector3(0.10 + 0.02 * sin(t * 0.55 - 1.0) - 0.15 * bow, 0.30 * sway + 0.12 * snappedf(sin(t * 0.23), 0.5), 0))      # it only moves its head when it has to
	for s in [["l", 1.0, lift_l, 1.0], ["r", -1.0, lift_r, -1.0]]:
		_bone("leaf_" + s[0], Vector3(0, 0, s[1] * (0.02 * f + 0.25 * s[2] + 0.10 * o)))
		_bone("arm0_" + s[0], Vector3(0.015 * f - 1.5 * s[2], (-0.5 * sweep) if s[1] < 0.0 else 0.0, s[1] * (0.02 * f + 0.06 * o)))
		_bone("arm1_" + s[0], Vector3(0.02 * sin(t * 0.55 - 0.7) - 0.3 * s[2], 0, 0))
		_bone("hand_" + s[0], Vector3(0.03 * sin(t * 0.7), 0, 0))
		_bone("leg0_" + s[0], Vector3(-0.5 * step_ * maxf(0.0, s[1]) + 0.2 * step_ * maxf(0.0, -s[1]) - 0.25 * bow, 0, 0))
		_bone("leg1_" + s[0], Vector3(0.35 * step_ + 0.3 * bow, 0, 0))
		_bone("foot_" + s[0], Vector3(-0.1 * step_ - 0.05 * bow, 0, 0))
	_bone("bar")
	for i in 10: _bone("coat%d" % i, Vector3(0.04 * sin(t * 0.7 + i) - 0.10 * step_, 0, 0.04 * sin(t * 0.5 + i * 1.7)))
	for i in 11:                                  # the cloak breathes from one end of the horizon to the other
		var far := absf(i - 5) / 5.0
		_bone("cape%d" % i, Vector3(0.03 * sin(t * 0.4 + i * 0.9) * far, 0, 0), Vector3(1, 1.0 + (0.07 * sin(t * 0.45 + i * 1.1) + 0.5 * tide) * minf(1.0, far * 3.0), 1), Vector3(0, 0, (0.8 * sin(t * 0.33 + i * 0.8) + 6.0 * tide) * far))
	hot[-1][1] = lerpf(1.15, 2.4, lit)
