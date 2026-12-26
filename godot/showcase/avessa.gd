extends "res://showcase/aspect.gd"
## Avessa, the old Tree upside down and all that has lived and died in it, about a hundred and eighty metres high. Model: tools/sculpt/avessa.py.

var bow := 0.0               # 1 its trunk bent over the floor
var sway := 0.0              # its face to the side
var look := Vector2.ZERO     # where the eye in its belly turns
var reach := 0.0             # 1 all arms stretched forward
var snap := 0.0              # 1 the beasts lunge forward
var lift_l := 0.0            # 1 its foremost leg of one side raised high
var lift_r := 0.0

const MIDDLE := [0.475, 1.35, 2.25, 3.175, 4.075, 4.975, 5.817]      # of each wedge of the sawn end, clockwise from the top

func _model() -> String: return "avessa"
func _size() -> float: return 12.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"bark": _c("55404e", Color(0.54, 0.46, 0.68), {"rim": 0.25}, 2.2), "bark_b": _c("342838", Color(0.56, 0.48, 0.72), {}, 1.4), "ash": _c("8c8492", Color(0.56, 0.52, 0.70), {"rim": 0.25}, 2.2), "root": _c("c9a884", Color(0.64, 0.52, 0.66), {"rim": 0.3}, 2.0), "bone": _c("ece4d4", Color(0.66, 0.60, 0.76), {"rim": 0.3}, 2.0), "bone_b": _c("cfc2b4", Color(0.62, 0.56, 0.74), {}, 1.2), "fawn": _c("d89a5c", Color(0.68, 0.50, 0.62), {"rim": 0.3}, 2.0), "wood": _c("f0d6a4", Color(0.74, 0.56, 0.62), {}, 1.4), "ring": _c("a8683c", Color(0.68, 0.52, 0.62)), "pit": _c("2a1a26", Color(0.7, 0.6, 0.8)), "husk": _c("8a7a78", Color(0.60, 0.54, 0.70), {}, 1.2),
		"leaf": _c("f0a83a", Color(0.74, 0.52, 0.56), {"rim": 0.2}, 1.0), "leaf_b": _c("d8682c", Color(0.72, 0.48, 0.58), {"rim": 0.2}, 1.0), "bloom": _c("fff2dc", Color(0.82, 0.68, 0.78), {"rim": 0.3}, 1.0), "iris": _glow("ffa02c", 1.15, 1.5), "pupil": _c("2a1220", Color(0.8, 0.7, 0.8)), "fire": _glow("ff7a1c", 1.1, 1.7)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.7)
	_bone("root")
	_bone("body", Vector3(0.015 * b + 0.18 * bow, 0, 0.012 * sin(t * 0.45)), Vector3.ONE, Vector3(0, 0.06 * b - 0.5 * bow, 0))
	_bone("chest", Vector3(0.02 * sin(t * 0.7 - 0.5) + 0.22 * bow, 0.10 * sway, 0.015 * sin(t * 0.45 - 0.6)))
	_bone("neckc0", Vector3(0.03 * sin(t * 0.7 - 0.9) + 0.25 * bow, 0.15 * sway, 0.05 * sin(t * 0.4)))
	_bone("neckc1", Vector3(0.04 * sin(t * 0.7 - 1.3) + 0.20 * bow, 0.15 * sway, 0.05 * sin(t * 0.4 - 0.7)))
	_bone("face", Vector3(0.05 * sin(t * 0.7 - 1.7) - 0.10 * bow, 0.25 * sway, 0.12 + 0.05 * sin(t * 0.4 - 1.2)))
	_bone("eye", Vector3(0.06 * sin(t * 0.6) - 0.3 * look.y, 0.08 * sin(t * 0.43) + 0.3 * look.x, 0), Vector3.ONE * (1.0 + 0.25 * o), Vector3(0, 0, 0.15 * o))
	for k in 7:
		var a: float = MIDDLE[k]
		bones.set_bone_pose_rotation(bones.find_bone("petal%d" % k), Quaternion(Vector3(cos(a), -sin(a), 0).normalized(), -(0.95 * o + 0.06 * o * sin(t * 2.0 + k))))
	for s in [["l", 1.0], ["r", -1.0]]:
		var q: String = s[0]
		var m: float = s[1]
		var up := lift_l if q == "l" else lift_r
		for i in 3:
			var f := up if i == 0 else 0.0
			_bone("leg%da_%s" % [i, q], Vector3(-0.35 * f, 0, m * (0.45 * f - 0.015 * b)))
			_bone("leg%db_%s" % [i, q], Vector3(-0.25 * f, 0, m * (0.25 * f + 0.02 * b)))
			_bone("leg%dc_%s" % [i, q], Vector3(-0.3 * f, 0, 0))
			_bone("arm%da_%s" % [i, q], Vector3(0.04 * sin(t * 0.8 + i * 1.7 + m), -m * 0.5 * reach, m * (0.06 * sin(t * 0.6 + i * 2.1) + 0.12 * o)))
			_bone("arm%db_%s" % [i, q], Vector3(0.05 * sin(t * 0.8 + i * 1.7 + m - 0.8), -m * 0.6 * reach, m * 0.08 * sin(t * 0.6 + i * 2.1 - 0.8)))
			_bone("palm%d_%s" % [i, q], Vector3(0.10 * sin(t * 1.1 + i), 0, 0.10 * sin(t * 0.9 + i * 1.3 + m)))
		for i in 5:
			var w := sin(t * 0.8 + i * 1.6 + (0.0 if m > 0 else 0.9))
			_bone("neck%da_%s" % [i, q], Vector3(0.05 * w + 0.25 * snap, 0.04 * sin(t * 0.5 + i), 0))
			_bone("neck%db_%s" % [i, q], Vector3(0.06 * sin(t * 0.8 + i * 1.6 - 0.8) - 0.10 * snap, 0, 0))
			_bone("beast%d_%s" % [i, q], Vector3(0.08 * sin(t * 0.8 + i * 1.6 - 1.4) - 0.15 * o, 0.10 * sin(t * 0.47 + i * 2.3), 0.06 * sin(t * 0.6 + i)))
	for i in 16:
		_bone("r%da" % i, Vector3(0.03 * sin(t * 0.6 + i), 0, 0.025 * cos(t * 0.5 + i * 1.7) + 0.03 * o * sin(t * 3.0 + i)))
		_bone("r%db" % i, Vector3(0.06 * sin(t * 0.8 + i - 0.8), 0, 0.06 * cos(t * 0.7 + i * 1.7 - 0.8)))
	for i in 10: _bone("husk%d" % i, Vector3(0.12 * sin(t * 1.1 + i * 1.3), 0, 0.12 * sin(t * 0.9 + i * 2.2)))
