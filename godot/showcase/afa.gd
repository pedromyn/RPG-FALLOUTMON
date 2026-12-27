extends "res://showcase/aspect.gd"
## Afã, the king of nothing, about a hundred and thirty metres high with his crown. The crown carries him on threads. Model: tools/sculpt/afa.py.

var stride := 1.0            # 1 running on the spot, 0 standing
var bow := 0.0
var sway := 0.0
var swing := 0.0             # -1 the sword drawn back, 1 swung through
var slack := 0.0             # 1 the threads have gone slack and he hangs

func _model() -> String: return "afa"
func _size() -> float: return 10.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"grey": _c("8f909c", Color(0.58, 0.58, 0.78), {"rim": 0.25}, 2.0), "grey_b": _c("767785", Color(0.58, 0.56, 0.76), {}, 1.2), "paper": _c("f7f4ec", Color(0.80, 0.80, 0.92), {"rim": 0.1}, 1.4), "line": _c("4a4c5c", Color(0.7, 0.7, 0.85)),
		"gold": _glow("ffc23c", 1.0, 1.3), "gold_b": _glow("ff9a24", 1.0, 1.3), "flame": _glow("fff0b0", 1.3, 1.8)}

func _move(t: float, o: float) -> void:
	var u := t * 2.4
	var hang := 0.06 * sin(t * 1.2)
	_bone("crown", Vector3(0.03 * sin(t * 0.8), 0.05 * sin(t * 0.4), 0.03 * sin(t * 0.63)), Vector3.ONE * (1.0 + 0.12 * o), Vector3(0, 0.10 * sin(t * 1.2) + 0.3 * o, 0))
	_bone("hip", Vector3(0.12 + 0.25 * bow, 0.05 * sin(u) * stride, 0.03 * sin(u) * stride), Vector3.ONE, Vector3(0, hang + 0.08 * absf(sin(u)) * stride - 0.9 * slack, 0))
	_bone("chest", Vector3(0.10 + 0.35 * bow + 0.3 * slack, -0.10 * sin(u) * stride + 0.2 * sway + 0.35 * swing, 0.02 * sin(u)))
	_bone("head", Vector3(0.10 + 0.4 * slack - 0.2 * bow, 0.2 * sway, 0.06 * sin(t * 0.9)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var k := sin(u) * float(s[1]) * stride
		_bone("leg0_" + s[0], Vector3(-0.30 * k + 0.1 * stride, 0, 0))
		_bone("leg1_" + s[0], Vector3(0.25 * maxf(0.0, k) + 0.1 * slack, 0, 0))
		_bone("foot_" + s[0], Vector3(0.15 * k, 0, 0))
	_bone("arm0_l", Vector3(0.35 * sin(u) * stride - 0.2 * o, 0, 0.10 * o + 0.05 * sin(t)))
	_bone("arm1_l", Vector3(-0.15 * absf(sin(u)) * stride, 0, 0))
	_bone("arm0_r", Vector3(-0.10 * sin(u) * stride - 0.9 * maxf(0.0, -swing), -0.9 * swing, -0.10 * o))
	_bone("arm1_r", Vector3(-0.3 * maxf(0.0, -swing), -0.4 * swing, 0))
	for s in [["l", 1.0], ["r", -1.0]]:              # they pull at the crown, and it does not come off
		_bone("reach0_" + s[0], Vector3(0.03 * sin(t * 1.2), 0, s[1] * 0.04 * sin(t * 1.2)))
		_bone("reach1_" + s[0], Vector3(0.05 * sin(t * 3.1 + s[1]), 0, s[1] * 0.05 * sin(t * 2.3)))
		_bone("grip_" + s[0], Vector3(0.10 * sin(t * 3.1 + s[1]), 0, 0))
	for i in 13: for j in 3: _bone("cloak%d%s" % [i, "abc"[j]], Vector3(0.10 * sin(t * 2.1 - j * 0.9 + i * 0.4) + 0.05 * o, 0.05 * sin(t * 1.3 + i), 0.06 * sin(t * 1.7 - j * 0.8 + i * 0.9)))
	for i in 18: _bone("sheet%d" % i, Vector3(t * 0.3 + i, t * 0.21 + i * 2.0, 0.6 * sin(t * 0.5 + i)), Vector3.ONE, Vector3(0.3 * sin(t * 0.3 + i), 0.5 * sin(t * 0.4 + i * 1.7), 0.3 * cos(t * 0.27 + i)))
