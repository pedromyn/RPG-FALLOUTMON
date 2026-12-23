extends Node3D
## Vao, the second of the ten aspects: a cat's head on a colossus of steel and bone that tears the ground open with its hands, about sixty metres above it. Model: tools/sculpt/vao.py.
## It looks along +z, and its body goes on below the ground. Whoever drives it sets the values below and calls animate().

const Looks := preload("res://showcase/looks.gd")
const SIZE := 11.0           # metres for each unit of the model
const FINGERS := 5

var hand_l := Vector3.ZERO   # how far each hand is from where it holds the ground, in units. The left one is steel
var hand_r := Vector3.ZERO
var tilt_l := Vector3.ZERO   # how each hand is turned, in radians
var tilt_r := Vector3.ZERO
var grip_l := 0.0            # 1 a fist, -1 fingers spread wide
var grip_r := 0.0
var rise := 0.0              # how far the body has come up (or, below 0, gone down), in units
var lean := 0.0              # its body leant to the side, in radians
var sway := 0.0              # its head turned to the side, in radians
var bow := 0.0               # 1 with its head low over the ground
var fall := 0.0              # its body tipped forward, in radians, when its hands no longer hold it
var hiss := 0.0              # 1 with its mouth wide open
var open := 0.0              # 0 a beast, 1 its halves parted and its light laid bare
var asleep := false
var clock := 0.0
var bones: Skeleton3D
var skins: Array[ShaderMaterial] = []
var hot: Array = []          # what glows: [material, power while closed, power while open]
var inner: Array = []        # what shows only while it is open: [mesh, surface, material]
var rest := {}               # where each bone is in the model at rest
var none := Looks.shader("none.gdshader")

func _c(tint: String, shade: Color, more := {}, width := 0.0) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	var m := Looks.figure(p, width > 0.0, width)
	skins.append(m)
	return m

func _glow(tint: String, closed := 1.0, opened := 1.3) -> ShaderMaterial:
	var m := Looks.shader("glow.gdshader", {"tint": Color(tint)})
	hot.append([m, closed, opened])
	return m

func _materials() -> Dictionary:
	var hide := _c("4a3f86", Color(0.52, 0.48, 0.80), {"rim": 0.45}, 2.4)       # its own face, on the left
	var pale := _c("cfc0ee", Color(0.60, 0.54, 0.82))
	var rot := _c("7fa648", Color(0.44, 0.44, 0.66), {"rim": 0.3}, 2.4)         # the dead face, on the right
	var rot_pale := _c("c4d69a", Color(0.52, 0.50, 0.74))
	var flesh := _c("7a2f86", Color(0.50, 0.40, 0.66), {"gloss": 0.6})
	var steel := _c("7c43b4", Color(0.48, 0.42, 0.70), {"gloss": 0.5})
	var trim := _c("7fbf3f", Color(0.44, 0.50, 0.62))
	var gold := _c("b6cc48", Color(0.52, 0.50, 0.56), {"gloss": 0.8})
	var iron := _c("2c2a44", Color(0.52, 0.48, 0.72), {"gloss": 0.5})
	var claw := _c("e8e2f4", Color(0.58, 0.54, 0.78), {"gloss": 0.8}, 1.4)
	var mark := _glow("86f03c", 0.85, 1.35)
	var light := _glow("a4ff52", 0.95, 1.4)
	var spark := _glow("d4ff9a", 1.1, 1.6)
	var eye := _glow("e6ff8a", 1.0, 1.4)
	var slit := _c("1c1030", Color(0.6, 0.5, 0.7))
	var bone := _c("dfe2b8", Color(0.54, 0.46, 0.72), {"rim": 0.2}, 1.6)
	return {"hide": hide, "hide_n": hide, "hide_f": hide, "muzzle": pale, "jaw": pale, "fang": claw, "tooth": claw, "brow": _glow("7fd8f0", 0.72, 1.35), "maw": _glow("8cf03c", 0.8, 1.4), "nose": _c("e58aa8", Color(0.66, 0.46, 0.66), {"gloss": 0.5}),
		"inner": _c("b888c8", Color(0.60, 0.46, 0.74)), "tuft": pale, "orb": _c("1e1636", Color(0.5, 0.5, 0.7), {"gloss": 0.8}), "iris": _glow("35c4b0", 1.0, 1.2), "iris_b": eye, "pupil": slit, "glint": _glow("ffffff"), "lid": hide, "lid_b": hide,
		"third": eye, "third_p": slit, "eye": eye, "eye_p": slit, "core": _glow("eaffc4", 1.0, 1.35), "slit": slit, "ring_a": bone, "ring_b": steel, "heart": _glow("7be836", 0.9, 1.3),
		"skin": _c("86ad48", Color(0.46, 0.44, 0.66), {"rim": 0.25}, 1.4), "sinew": _c("8a3a86", Color(0.50, 0.40, 0.66), {"gloss": 0.5}), "slime": _c("9cf03a", Color(0.52, 0.66, 0.50), {"gloss": 1.0, "rim": 0.5}), "worn": _c("3a2a56", Color(0.54, 0.48, 0.74), {"gloss": 0.6}), "worn_rim": flesh, "bare": bone, "flesh": flesh, "rift": mark,
		"dead_hide": rot, "dead_muzzle": rot_pale, "dead_jaw": rot_pale, "dead_nose": flesh, "dead_inner": flesh, "dead_tuft": rot_pale, "dead_iris": light, "dead_lid_b": flesh, "grin": claw, "stitch": iron,
		"bone": bone, "crack": mark, "claw": _c("4a4066", Color(0.56, 0.50, 0.78), {"gloss": 0.7}, 1.4), "steel": steel, "steel_b": trim, "plate": _c("4b2f78", Color(0.50, 0.46, 0.74), {"gloss": 0.5}), "chrome": _c("d8dcec", Color(0.54, 0.52, 0.76), {"gloss": 0.9}), "gold": gold, "gold_b": gold, "iron": iron, "dark": iron, "cable": iron,
		"glow": _glow("b8ff5a", 1.1, 1.3), "road": _c("4a4460", Color(0.54, 0.50, 0.74)), "line": _c("ffe0a0", Color(0.7, 0.6, 0.7)), "spark": spark, "thread": light, "ray": light, "web": light, "lamp": _glow("ccff6a", 1.0, 1.4),
		"lock_a": _c("a04cc8", Color(0.60, 0.40, 0.60)), "lock_b": _c("6cc23c", Color(0.48, 0.52, 0.74)), "lock_c": _c("d4e06a", Color(0.66, 0.50, 0.56)), "lock_d": _c("c890d8", Color(0.58, 0.48, 0.74))}

func _ready() -> void:
	add_to_group("figures")
	scale = Vector3.ONE * SIZE
	var body: Node3D = load("res://showcase/vao.glb").instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	var looks := _materials()
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 3.0
		for s in m.mesh.get_surface_count():
			var part := m.mesh.surface_get_material(s).resource_name.trim_prefix("b_")
			m.set_surface_override_material(s, looks[part])
			if part in ["ray", "web", "lamp"]: inner.append([m, s, looks[part]])
	for b in bones.get_bone_count(): rest[bones.get_bone_name(b)] = bones.get_bone_global_rest(b).origin
	animate(0.0)

func flash(amount: float) -> void: for s in skins: s.set_shader_parameter("flash", amount)

func _bone(n: String, r := Vector3.ZERO, s := Vector3.ONE, move := Vector3.ZERO) -> void:
	var b := bones.find_bone(n)
	bones.set_bone_pose_rotation(b, Quaternion.from_euler(r))
	bones.set_bone_pose_scale(b, s)
	bones.set_bone_pose_position(b, bones.get_bone_rest(b).origin + move)

## Where a bone is in the world, for hits and dust.
func place(n: String, off := Vector3.ZERO) -> Vector3: return bones.global_transform * bones.get_bone_global_pose(bones.find_bone(n)) * off

func _turned(from: Vector3, to: Vector3) -> Basis: return Basis(Quaternion(from.normalized(), to.normalized()))

## Bends an arm so that its hand comes to `goal` (in the model), with the hand itself turned by `tilt` from how it lies at rest.
func _reach(s: String, goal: Vector3, tilt: Vector3) -> void:
	var half := "steel" if s == "l" else "bone"
	var sh: Vector3 = rest["arm_" + s]; var el: Vector3 = rest["fore_" + s]; var wr: Vector3 = rest["hand_" + s]
	var up := bones.get_bone_global_pose(bones.find_bone(half))
	var from: Vector3 = up * (sh - rest[half])
	var a := sh.distance_to(el); var b := el.distance_to(wr)
	var way := goal - from
	var far := clampf(way.length(), absf(a - b) + 0.05, a + b - 0.01)
	way = way.normalized()
	var along := (a * a - b * b + far * far) / (2.0 * far)
	var pole := (el - sh) - way * (el - sh).dot(way)
	var elbow := from + way * along + pole.normalized() * sqrt(maxf(0.0, a * a - along * along))
	var end := from + way * far
	var arm := _turned(el - sh, elbow - from)
	var fore := _turned(wr - el, end - elbow)
	bones.set_bone_pose_rotation(bones.find_bone("arm_" + s), (up.basis.inverse() * arm).get_rotation_quaternion())
	bones.set_bone_pose_rotation(bones.find_bone("fore_" + s), (arm.inverse() * fore).get_rotation_quaternion())
	bones.set_bone_pose_rotation(bones.find_bone("hand_" + s), (fore.inverse() * Basis.from_euler(tilt)).get_rotation_quaternion())

func _fingers(s: String, grip: float) -> void:
	for i in FINGERS:
		var way: Vector3 = rest["f%db_%s" % [i, s]] - rest["f%da_%s" % [i, s]]
		var axis := Vector3.UP.cross(Vector3(way.x, 0, way.z)).normalized()       # what a finger bends about
		for j in 3:
			var bend: float = grip * [0.55, 0.95, 0.50][j] if grip > 0.0 else grip * [0.55, 0.15, 0.5][j]
			bones.set_bone_pose_rotation(bones.find_bone("f%d%s_%s" % [i, "abc"[j], s]), Quaternion(axis, bend + 0.02 * sin(clock * 1.3 + i * 0.9)))

func animate(dt: float) -> void:
	clock += dt
	var t := clock
	var o := smoothstep(0.0, 1.0, open)
	var breath := sin(t * 0.9)
	_bone("root")
	_bone("body", Vector3(0.012 * breath + 0.10 * bow + fall, 0, lean + 0.012 * sin(t * 0.5)), Vector3.ONE, Vector3(0, rise + 0.035 * breath - 0.25 * bow + 0.25 * o, 0))
	_bone("steel", Vector3(0, 0.10 * o, -0.07 * o), Vector3.ONE, Vector3(0.72 * o, 0.02 * sin(t * 0.7) * o, 0))
	_bone("bone", Vector3(0, -0.10 * o, 0.07 * o), Vector3.ONE, Vector3(-0.72 * o, 0.02 * sin(t * 0.7 + 1.0) * o, 0))
	_bone("neck", Vector3(0.30 * bow - 0.25 * fall + 0.03 * sin(t * 0.7) - 0.10 * o, 0.45 * sway, 0), Vector3.ONE, Vector3(0, 0.16 * o, 0))
	_bone("head", Vector3(-0.10 * bow + 0.05 * sin(t * 0.7 - 0.6), 0.55 * sway + 0.06 * sin(t * 0.31), 0.04 * sin(t * 0.43)))
	_bone("jaw", Vector3(0.04 + 0.02 * breath + 0.62 * maxf(hiss, o), 0, 0))
	var shut := 1.0 if asleep or fmod(t, 6.1) < 0.18 and o < 0.5 else 0.0
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("ear_" + s, Vector3(-0.55 * maxf(hiss, 0.5 * o), 0.25 * m * maxf(0.0, sin(t * 0.8 + m)) * maxf(0.0, sin(t * 5.0)), -0.45 * m * maxf(hiss, 0.4 * o)))
		_bone("lid_" + s, Vector3(0.80 * shut - 0.20 * o, 0, 0))
		_bone("eye_" + s, Vector3.ZERO, Vector3.ONE * maxf(0.001, o))
	_bone("lock", Vector3(0.05 * sin(t * 0.9) + 1.4 * o, 0, 0.04 * sin(t * 0.7) + 0.9 * o), Vector3.ONE * maxf(0.001, 1.0 - smoothstep(0.5, 0.9, open)), Vector3(0, -2.2 * o * o, 0.5 * o))      # the lock that keeps its halves together breaks off
	_reach("l", rest["hand_l"] + hand_l, tilt_l)
	_reach("r", rest["hand_r"] + hand_r, tilt_r)
	_fingers("l", grip_l)
	_fingers("r", grip_r)
	_bone("third", Vector3.ZERO, Vector3(maxf(0.10, 1.15 * o), lerpf(0.75, 1.15, o), 1.0))
	var inside := Vector3.ONE * maxf(0.001, o)
	var bob := Vector3(0, 0.05 * sin(t * 1.1) * o, 0)
	_bone("core", Vector3(0.10 * sin(t * 0.5), 0.30 * sin(t * 0.4), 0), inside * (1.0 + 0.04 * sin(t * 2.4)), bob)
	_bone("ring_a", Vector3(t * 0.35, 0, 0), inside, bob)
	_bone("ring_b", Vector3(t * 0.35, 0, 0), inside, bob)
	_bone("halo", Vector3(0, 0, 0.10 * t), inside, bob)
	for l in inner: l[0].set_surface_override_material(l[1], l[2] if o > 0.02 else none)
	for h in hot: h[0].set_shader_parameter("power", lerpf(h[1], h[2], o) * (1.0 + 0.06 * sin(t * 2.0)))
