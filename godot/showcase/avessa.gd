extends "res://showcase/aspect.gd"
## Avessa, the old Tree upside down, about a hundred metres high with its roots. Model: tools/sculpt/avessa.py.

var bow := 0.0               # 1 its sawn end low
var sway := 0.0              # it looks to the side
var look := Vector2.ZERO     # where its eye turns
var lift_l := 0.0            # 1 its foremost leg of one side raised high
var lift_r := 0.0

func _model() -> String: return "avessa"
func _inside() -> Array: return ["fire"]

func _materials() -> Dictionary:
	return {"bark": _c("4a3a4c", Color(0.52, 0.46, 0.70), {"rim": 0.25}, 2.4), "bark_b": _c("342838", Color(0.56, 0.48, 0.72), {}, 1.6), "root": _c("d8cbb8", Color(0.62, 0.54, 0.70), {"rim": 0.3}, 2.2), "wood": _c("f0d6a4", Color(0.74, 0.56, 0.62), {}, 1.6), "wood_b": _c("d8b07a", Color(0.70, 0.54, 0.62)), "ring": _c("a8683c", Color(0.68, 0.52, 0.62)), "pit": _c("2a1a26", Color(0.7, 0.6, 0.8)), "husk": _c("8a7a78", Color(0.60, 0.54, 0.70), {}, 1.4),
		"iris": _glow("ffa02c", 1.15, 1.5), "pupil": _c("2a1220", Color(0.8, 0.7, 0.8)), "fire": _glow("ff7a1c", 1.1, 1.7)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3(0.02 * b + 0.30 * bow - 0.06 * o, 0.30 * sway, 0.02 * sin(t * 0.5)), Vector3.ONE, Vector3(0, 0.08 * b - 0.8 * bow, 0))
	_bone("eye", Vector3(0.06 * sin(t * 0.6) - 0.3 * look.y, 0.08 * sin(t * 0.43) + 0.3 * look.x, 0), Vector3.ONE * (1.0 + 0.25 * o), Vector3(0, 0, 0.15 * o))
	for k in 7:
		var a: float = [0.475, 1.35, 2.25, 3.175, 4.075, 4.975, 5.817][k]      # the middle of each wedge, clockwise from the top
		var i := bones.find_bone("petal%d" % k)
		bones.set_bone_pose_rotation(i, Quaternion(Vector3(cos(a), -sin(a), 0).normalized(), -(0.95 * o + 0.06 * o * sin(t * 2.0 + k))))
	for s in [["l", 1.0], ["r", -1.0]]:
		var up := lift_l if s[0] == "l" else lift_r
		for i in 3:
			var f := maxf(0.0, sin(t * 0.7 + i * 2.1 + s[1])) * 0.05 + (up if i == 0 else 0.0)
			_bone("leg%da_%s" % [i, s[0]], Vector3(-0.35 * f, 0, s[1] * (0.45 * f - 0.02 * b)))
			_bone("leg%db_%s" % [i, s[0]], Vector3(-0.25 * f, 0, s[1] * (0.25 * f + 0.03 * b)))
			_bone("leg%dc_%s" % [i, s[0]], Vector3(-0.3 * f, 0, 0))
	for i in 15:
		_bone("r%da" % i, Vector3(0.04 * sin(t * 0.6 + i), 0, 0.04 * cos(t * 0.5 + i * 1.7) + 0.04 * o * sin(t * 3.0 + i)))
		_bone("r%db" % i, Vector3(0.09 * sin(t * 0.8 + i - 0.8), 0, 0.09 * cos(t * 0.7 + i * 1.7 - 0.8)))
	for i in range(2, 10): _bone("husk%d" % i, Vector3(0.12 * sin(t * 1.1 + i * 1.3), 0, 0.12 * sin(t * 0.9 + i * 2.2)))
