extends "res://showcase/aspect.gd"
## Vitral, the third of the ten aspects (Hod): a cuttlefish of stained glass, about eighty metres long, that floats and drinks the light. Model: tools/sculpt/vitral.py.

var stare := Vector2.ZERO    # where its eyes look: to the side, up
var glasses: Array = []      # [material, which row]: light runs through them when it speaks

func _model() -> String: return "vitral"
func _size() -> float: return 11.0

func _materials() -> Dictionary:
	var skin := _c("4a2f6e", Color(0.50, 0.44, 0.78), {"rim": 0.5}, 2.2)
	var gold := _c("f0b040", Color(0.62, 0.46, 0.52), {"gloss": 0.9})
	var d := {"skin": skin, "lid": skin, "gold": gold, "lining": _glow("7a3fa8", 0.6, 0.9), "sucker": _c("f0b8d0", Color(0.66, 0.50, 0.74)), "orb": _c("fff0c8", Color(0.7, 0.6, 0.8), {"gloss": 0.8}), "iris": _glow("ffb52e", 1.0, 1.25), "iris_b": _glow("ff5a7a", 1.0, 1.2),
		"pupil": _c("1c0f33", Color(0.6, 0.5, 0.8), {"gloss": 0.6}), "glint": _glow("ffffff", 1.0, 1.0), "beak": _c("2a1a44", Color(0.5, 0.45, 0.75), {"gloss": 0.9}), "spark": _glow("ffe89a", 1.1, 1.5),
		"sun_a": _glow("fff0a8", 1.05, 1.4), "sun_b": _glow("ffb638", 1.0, 1.35), "sun_c": _glow("ff6a4a", 1.0, 1.3), "core": _glow("fffbe0", 1.1, 1.5), "core_b": _glow("ffd0ec", 1.1, 1.4), "core_c": _glow("b8f4ff", 1.1, 1.4), "ring": gold, "web": _glow("ffe08a", 1.0, 1.3), "lamp": _glow("fff6cc", 1.0, 1.5)}
	var i := 0
	for tint in ["ffcf5a", "ff8a4c", "e8467e", "a04ae0", "4a6cf0", "2cc4d8"]:
		d["glass_" + "abcdef"[i]] = _glow(tint, 0.86, 1.15)
		glasses.append([d["glass_" + "abcdef"[i]], i])
		i += 1
	return d

func _inside() -> Array: return ["web", "lamp", "core", "core_b", "core_c", "ring"]

func animate(dt: float) -> void:
	super(dt)
	for g in glasses: g[0].set_shader_parameter("power", (0.86 + 0.3 * open) * (1.0 + (0.10 + 0.30 * rage) * sin(clock * (1.6 + 4.0 * rage) - g[1] * 1.1)))

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root", Vector3(0.05 * sin(t * 0.37), 0.04 * sin(t * 0.29), 0.03 * sin(t * 0.43)), Vector3.ONE, Vector3(0, 0.12 * b, 0))
	_bone("body")
	_bone("head", Vector3(0.04 * sin(t * 0.8 - 0.8), 0.05 * sin(t * 0.5), 0), Vector3.ONE, Vector3(0, 0, 0.03 * b + 0.35 * o))
	for k in 6:
		var a := k * PI / 3.0                             # a petal opens away from the axis of the body
		var axis := Vector3(sin(a), -cos(a), 0)
		var i := bones.find_bone("petal%d" % k)
		bones.set_bone_pose_rotation(i, Quaternion(axis, -(0.012 * (1.0 + b) + o * (0.92 + 0.05 * sin(t * 1.1 + k)))))
		bones.set_bone_pose_position(i, bones.get_bone_rest(i).origin)
		bones.set_bone_pose_scale(i, Vector3.ONE * (1.0 + 0.35 * o))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		for i in 4: _bone("fin%d_%s" % [i, s], Vector3(0, 0, m * 0.26 * sin(t * 2.2 - i * 1.3)))
		_bone("eye_" + s, Vector3(-stare.y + 0.05 * sin(t * 0.9), stare.x * 0.6 + 0.10 * sin(t * 0.41), 0))
		_bone("lid_" + s, Vector3((0.75 if asleep or fmod(t, 5.3) < 0.16 else 0.0) - 0.16 * maxf(rage, o), 0, 0))
		for i in 4:
			for j in 5:
				var w := 0.10 + 0.03 * j
				_bone("arm%d%d_%s" % [i, j, s], Vector3(w * sin(t * 1.1 - j * 0.7 + i * 1.7) - 0.10 * rage * (1.0 if i < 2 else -0.6), m * w * cos(t * 0.9 - j * 0.6 + i), 0))
		for j in 5: _bone("long%d_%s" % [j, s], Vector3(0.09 * sin(t * 0.7 - j * 0.5), 0, m * 0.07 * cos(t * 0.8 - j * 0.6)))
	var inside := Vector3.ONE * maxf(0.001, o)
	_bone("core", Vector3(0, t * 0.5, 0.15 * sin(t)), inside * (1.0 + 0.05 * sin(t * 2.3)))
	for i in 3: _bone("ring%d" % i, Vector3(t * [0.3, -0.24, 0.2][i], t * [0.2, 0.26, -0.3][i], 0), inside)
	_bone("halo", Vector3(0, 0, 0.05 * sin(t * 0.3)), inside)
