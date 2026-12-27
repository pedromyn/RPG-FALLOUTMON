extends "res://showcase/leader_form.gd"
## The Champion's second form: the arm that beat every beast has become all of them. Model: tools/sculpt/fist.py.

const REST := 0.07           # the least it is raised, or its nails sink into the floor
var lift := 0.0              # 1 the arm raised over his head
var swing := 0.0             # -1 to 1 across
var grip := 0.0              # 1 a fist

func _init() -> void: body = 1.55
func _who() -> String: return "asc_champion"
func _model() -> String: return "fist"

func _materials() -> Dictionary:
	return {"flesh": _c("b8485a", Color(0.58, 0.34, 0.56), {"rim": 0.35, "gloss": 0.25}, 1.8), "skin": _c("eab98f", Color(0.80, 0.56, 0.58), {"rim": 0.3}, 1.8), "gum": _c("6a1c38", Color(0.52, 0.32, 0.56), {"gloss": 0.4}, 1.0), "tongue": _c("e0708a", Color(0.70, 0.44, 0.62), {"gloss": 0.5}, 1.2), "root": _c("a63f55", Color(0.58, 0.34, 0.56), {"rim": 0.3}, 1.2),
		"tooth": _c("f4ead2", Color(0.72, 0.58, 0.66), {}, 1.0), "nail": _c("3a3340", Color(0.54, 0.48, 0.70), {"gloss": 0.5}, 1.2), "nail_b": _c("544a58", Color(0.54, 0.48, 0.70), {"gloss": 0.5}, 1.2), "skull": _c("e6dcc4", Color(0.70, 0.58, 0.66), {}, 1.5), "socket": _c("2a1020", Color(0.5, 0.4, 0.6)), "horn": _c("c9b99c", Color(0.64, 0.52, 0.62), {}, 1.4),
		"eye": _glow("ffc23a", 1.0, 1.4), "iris": _c("c4561c", Color(0.7, 0.5, 0.5)), "slit": _c("1c0c16", Color(0.8, 0.8, 0.9)), "lid": _c("8a2f48", Color(0.56, 0.34, 0.56), {}, 1.2), "plate": _c("9aa0ae", Color(0.50, 0.50, 0.66), {"gloss": 0.7, "metal": 1.0}, 1.6), "edge": _c("5c606e", Color(0.50, 0.48, 0.64), {"gloss": 0.5}, 1.0), "light": _glow("ff3a44", 1.2, 1.7), "cable": _c("2a2b33", Color(0.54, 0.50, 0.68), {"gloss": 0.3}, 1.0)}

func _dress() -> void: _fold("R_UpperArm")

func _move(t: float, o: float) -> void:
	var b := sin(t * 1.4)
	var up := maxf(lift, REST)
	var c := _carried(anchor)
	var i := bones.find_bone("breast")
	bones.set_bone_pose_position(i, c * bones.get_bone_rest(i).origin)
	bones.set_bone_pose_rotation(i, Quaternion.IDENTITY.slerp(c.basis.get_rotation_quaternion(), 0.35))
	_bone("arm0", Vector3(-0.9 * up, 0.5 * swing, 0.02 * b - 0.35 * up), Vector3.ONE * (1.0 + 0.012 * b))
	_bone("arm1", Vector3(-1.1 * up, 0.35 * swing, 0.015 * sin(t * 1.4 - 0.6)), Vector3.ONE * (1.0 + 0.015 * sin(t * 1.4 - 0.8)))
	_bone("hand", Vector3(0.6 * up, 0, 0))
	for k in 5:
		_bone("f%da" % k, Vector3(0.7 * grip + 0.03 * sin(t * 1.1 + k), 0, 0))
		_bone("f%db" % k, Vector3(1.0 * grip + 0.04 * sin(t * 1.1 + k - 0.6), 0, 0))
	for k in 7:
		var blink := 1.0 - 0.9 * smoothstep(0.985, 1.0, sin(t * 0.8 + k * 2.3))
		_bone("eye%d" % k, Vector3(0.12 * sin(t * 0.7 + k * 1.9), 0.20 * sin(t * 0.5 + k * 2.7), 0), Vector3(1, blink, 1))
	for k in 4: _bone("skull%d" % k, Vector3(0.05 * sin(t * 1.4 + k), 0.04 * sin(t * 0.9 + k * 2.0), 0))
