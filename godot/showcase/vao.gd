extends Node3D
## Vao, the second of the ten aspects: a cat in two halves that only a bridge holds together, more than fifty metres tall. Model: tools/sculpt/vao.py.
## It looks along +z. Whoever drives it sets the values below and calls animate().

const Looks := preload("res://showcase/looks.gd")
const SIZE := 11.0           # metres for each unit of the model
const TAIL := 6

var walk := 0.0      # 0 standing, 1 walking
var steps := 0.0     # where it is in its stride
var swipe := 0.0     # 1 with a forepaw raised high; let it drop to 0 for the blow
var paw := 1.0       # which forepaw: 1 the left, -1 the right
var sway := 0.0      # its head turned to the side, in radians
var bow := 0.0       # 1 with its chest low and its head near the ground, ready to spring
var apart := 0.0     # how far its halves stand from each other, in units; the bridge stretches with them
var twist := 0.0     # the halves turned against each other, in radians
var hiss := 0.0      # 1 with its mouth wide open
var open := 0.0      # 0 a beast, 1 torn wide with its light laid bare
var asleep := false
var clock := 0.0
var bones: Skeleton3D
var skins: Array[ShaderMaterial] = []
var hot: Array = []          # what glows: [material, power while closed, power while open]
var inner: Array = []        # what shows only while it is open: [mesh, surface, material]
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
	var hide := _c("4a3f86", Color(0.52, 0.48, 0.80), {"rim": 0.45}, 2.4)
	var pale := _c("cfc0ee", Color(0.60, 0.54, 0.82))
	var steel := _c("c2464a", Color(0.54, 0.38, 0.62), {"gloss": 0.4})
	var trim := _c("e0705c", Color(0.56, 0.42, 0.62))
	var gold := _c("f2b640", Color(0.68, 0.48, 0.52), {"gloss": 0.9})
	var iron := _c("2c2a44", Color(0.52, 0.48, 0.72), {"gloss": 0.5})
	var claw := _c("e8e2f4", Color(0.58, 0.54, 0.78), {"gloss": 0.8}, 1.4)
	var mark := _glow("7fd8f0", 0.72, 1.35)
	var light := _glow("a8f4ff", 0.95, 1.5)
	var spark := _glow("d8fbff", 1.1, 1.6)
	var eye := _glow("e6ff8a", 1.0, 1.4)
	var slit := _c("1c1030", Color(0.6, 0.5, 0.7))
	return {"hide": hide, "hide_b": hide, "hide_c": hide, "hide_d": hide, "hide_e": hide, "hide_f": hide, "hide_g": hide, "sock": pale, "sock_b": pale, "muzzle": pale, "jaw": pale, "claw": claw, "claw_r": claw, "claw_b": claw, "claw_br": claw, "fang": claw, "tooth": claw,
		"well": _glow("4fb8ee", 0.9, 1.3), "well_b": _glow("4fb8ee", 0.9, 1.3), "rib": steel, "mark": mark, "mark_b": mark, "mark_c": mark, "mark_d": mark, "brow": mark, "maw": _glow("5fd0f4", 0.7, 1.4), "nose": _c("e58aa8", Color(0.66, 0.46, 0.66), {"gloss": 0.5}),
		"inner": _c("b888c8", Color(0.60, 0.46, 0.74)), "tuft": pale, "orb": _c("1e1636", Color(0.5, 0.5, 0.7), {"gloss": 0.8}), "iris": _glow("35c4b0", 1.0, 1.2), "iris_b": eye, "pupil": slit, "glint": _glow("ffffff"), "lid": hide, "lid_b": hide,
		"third": eye, "third_p": slit, "peek": eye, "peek_b": eye, "peek_p": slit, "peek_q": slit, "core": _glow("effcff", 1.0, 1.35), "slit": slit, "ring_a": gold, "ring_b": gold,
		"b_steel": steel, "b_steel_b": trim, "b_gold": gold, "b_gold_b": gold, "b_glow": _glow("ffd890", 1.1, 1.3), "b_road": _c("5c5470", Color(0.54, 0.50, 0.74)), "b_line": _c("ffe0a0", Color(0.7, 0.6, 0.7)), "b_iron": iron, "b_dark": iron, "b_cable": iron, "b_spark": spark, "b_thread": light, "b_ray": light, "b_web": light, "b_lamp": _glow("ffe08a", 1.0, 1.4),
		"b_car_a": _c("f2c84a", Color(0.64, 0.50, 0.60)), "b_car_b": _c("58b0a8", Color(0.48, 0.52, 0.72)), "b_car_c": _c("f4ece0", Color(0.62, 0.58, 0.80)),
		"b_lock_a": _c("e8604c", Color(0.60, 0.40, 0.60)), "b_lock_b": _c("48b0b8", Color(0.48, 0.52, 0.74)), "b_lock_c": _c("f0c850", Color(0.66, 0.50, 0.56)), "b_lock_d": _c("c890d8", Color(0.58, 0.48, 0.74))}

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
			var part := m.mesh.surface_get_material(s).resource_name
			m.set_surface_override_material(s, looks[part])
			if part.begins_with("peek") or part in ["b_ray", "b_web", "b_lamp"]: inner.append([m, s, looks[part]])
	animate(0.0)

func flash(amount: float) -> void: for s in skins: s.set_shader_parameter("flash", amount)

func _bone(n: String, r := Vector3.ZERO, s := Vector3.ONE, move := Vector3.ZERO) -> void:
	var b := bones.find_bone(n)
	bones.set_bone_pose_rotation(b, Quaternion.from_euler(r))
	bones.set_bone_pose_scale(b, s)
	bones.set_bone_pose_position(b, bones.get_bone_rest(b).origin + move)

## Where a bone is in the world, for hits and dust.
func place(n: String, off := Vector3.ZERO) -> Vector3: return bones.global_transform * bones.get_bone_global_pose(bones.find_bone(n)) * off

func animate(dt: float) -> void:
	clock += dt
	var t := clock
	var go := minf(walk, 1.0)
	var o := smoothstep(0.0, 1.0, open)
	var breath := sin(t * 0.9)
	var wide := apart + 1.05 * o + 0.03 * sin(t * 0.6)      # the halves never stand quite still
	_bone("root")
	var low := 0.75 * bow
	_bone("chest", Vector3(0.02 * breath + 0.10 * bow - 0.10 * swipe - 0.10 * o, 0.5 * twist, 0.03 * sin(steps) * go + 0.03 * sin(t * 0.5) + 0.05 * o), Vector3.ONE, Vector3(0.05 * o, 0.015 * breath - low + 0.10 * swipe + 0.03 * absf(cos(steps)) * go, wide))
	_bone("hips", Vector3(-0.015 * breath - 0.03 * bow + 0.06 * o, -0.5 * twist, 0.03 * sin(steps + 2.0) * go - 0.03 * sin(t * 0.5 + 1.0) - 0.05 * o), Vector3.ONE, Vector3(-0.05 * o, 0.012 * sin(t * 0.9 + 1.0) + 0.03 * absf(cos(steps + 1.2)) * go, -wide))
	_bone("neck", Vector3(0.30 * bow - 0.10 * swipe + 0.03 * sin(t * 0.7) - 0.05 * o, 0.45 * sway, 0))
	_bone("head", Vector3(-0.25 * bow + 0.05 * sin(t * 0.7 - 0.6) + 0.06 * o, 0.55 * sway + 0.07 * sin(t * 0.31), 0.05 * sin(t * 0.43)), Vector3.ONE * 1.16)
	_bone("jaw", Vector3(0.04 + 0.02 * breath + 0.62 * maxf(hiss, o), 0, 0))
	var shut := 1.0 if asleep or fmod(t, 6.1) < 0.18 and o < 0.5 else 0.0
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("ear_" + s, Vector3(-0.55 * maxf(hiss, 0.5 * o), 0.25 * m * maxf(0.0, sin(t * 0.8 + m)) * maxf(0.0, sin(t * 5.0)), -0.45 * m * maxf(hiss, 0.4 * o)))
		_bone("lid_" + s, Vector3(0.80 * shut - 0.20 * o, 0, 0))
		var u := steps + (0.0 if s == "l" else PI)
		var up := swipe if m == paw else 0.0
		var lift := maxf(0.0, cos(u)) * go
		_bone("fore_" + s, Vector3(-0.34 * sin(u) * go - 0.25 * lift - 1.45 * up - 0.95 * bow, 0, 0.20 * m * up))
		_bone("fore_low_" + s, Vector3(0.55 * lift + 0.75 * up + 1.45 * bow, 0, 0))
		_bone("fore_paw_" + s, Vector3(-0.20 * lift + 0.55 * up - 0.60 * bow, 0, 0))
		u += 1.3
		lift = maxf(0.0, cos(u)) * go
		_bone("hind_" + s, Vector3(-0.30 * sin(u) * go - 0.25 * lift, 0, 0))
		_bone("hind_low_" + s, Vector3(0.45 * lift, 0, 0))
		_bone("hind_paw_" + s, Vector3(-0.25 * lift, 0, 0))
	for i in TAIL: _bone("tail_%d" % (i + 1), Vector3(0.05 * sin(t * 0.8 - i * 0.7), 0, (0.10 + 0.05 * o) * sin(t * 0.7 - i * 0.8)))
	_bone("third", Vector3.ZERO, Vector3(maxf(0.10, 1.15 * o), lerpf(0.75, 1.15, o), 1.0))
	var inside := Vector3.ONE * maxf(0.001, 1.2 * o)
	var high := Vector3(0, 0.30 * o + 0.06 * sin(t * 1.1) * o, 0)
	_bone("core", Vector3(0.12 * sin(t * 0.5), 0.35 * sin(t * 0.4), 0), inside * (1.0 + 0.04 * sin(t * 2.4)), high)
	_bone("ring_a", Vector3(t * 0.35, 0, 0), inside, high)
	_bone("ring_b", Vector3(PI / 2 + t * 0.35, 0, 0) - Vector3(PI / 2, 0, 0), inside, high)
	_bone("halo", Vector3(0, 0.25 * t, 0), inside * 1.25, high)
	for l in inner: l[0].set_surface_override_material(l[1], l[2] if o > 0.02 else none)
	for h in hot: h[0].set_shader_parameter("power", lerpf(h[1], h[2], o) * (1.0 + 0.06 * sin(t * 2.0)))
