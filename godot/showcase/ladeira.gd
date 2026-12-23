extends Node3D
## Ladeira, the first of the ten aspects: a tapir with a steep old quarter on its back, more than thirty metres tall. Model: tools/sculpt/ladeira.py.
## It looks along +z. Whoever drives it sets the values below and calls animate().

const Looks := preload("res://showcase/looks.gd")
const SIZE := 8.0            # metres for each unit of the model
const LAYERS := {"lay_a": 0.55, "lay_b": -0.38, "lay_c": 0.27, "lay_d": -0.20}      # how fast each layer of earth turns

var walk := 0.0      # 0 standing, 1 walking
var steps := 0.0     # where it is in its stride
var stamp := 0.0     # 1 with its left forefoot raised high; let it drop to 0 for the stamp
var hoof := 1.0      # which forefoot it stamps with: 1 the left, -1 the right
var sway := 0.0      # its head turned to the side, in radians
var kneel := 0.0     # 1 on its knees, with its head on the ground
var reach := 0.0     # 1 with the core come down before its head; only while it is open
var bow := 0.0       # 1 with its head down and its trunk along the ground
var open := 0.0      # 0 a beast, 1 the hill split and the core laid bare
var asleep := false
var clock := 0.0
var bones: Skeleton3D
var skins: Array[ShaderMaterial] = []
var hot: Array = []          # what glows: [material, tint, how much while it is closed]
var inner: Array = []        # what shows only while it is open: [mesh, surface, material]
var stream: Array = []
var none := Looks.shader("none.gdshader")

func _c(tint: String, shade: Color, more := {}, width := 0.0) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	var m := Looks.figure(p, width > 0.0, width)
	skins.append(m)
	return m

func _glow(tint: String, closed := 1.0) -> ShaderMaterial:
	var m := Looks.shader("glow.gdshader", {"tint": Color(tint)})
	hot.append([m, Color(tint), closed])
	return m

func _materials() -> Dictionary:
	var hide := _c("6d4a5c", Color(0.64, 0.56, 0.86), {"rim": 0.35}, 2.4)
	var cream := _c("f3dfc0", Color(0.64, 0.54, 0.70))
	var nail := _c("4a3850", Color(0.62, 0.55, 0.82), {"gloss": 0.4}, 1.6)
	var rock := _c("a8765a", Color(0.56, 0.44, 0.62))
	var turf := _c("7fb648", Color(0.42, 0.56, 0.62))
	var leaf := _c("4f9a46", Color(0.40, 0.52, 0.62))
	var vein := _glow("ffc66a", 0.0)
	var gold := _c("f2b640", Color(0.68, 0.48, 0.48), {"gloss": 0.9})
	var white := _c("fbf4e6", Color(0.64, 0.62, 0.82))
	var out := {"hide": hide, "hide_b": hide, "hide_c": cream, "cheek": cream, "hide_d": hide, "hide_e": hide, "hide_f": hide, "nail": nail, "nail_b": nail, "inner": _c("d98f8c", Color(0.66, 0.46, 0.62)), "rim": cream, "saddle": cream, "wave": _c("3a3048", Color(0.52, 0.46, 0.70)), "dash": cream, "dash_b": cream,
		"orb": _c("2a1c2c", Color(0.5, 0.5, 0.7), {"gloss": 0.8}), "iris": _c("c9742a", Color(0.70, 0.56, 0.62), {"receive": 0.0}), "iris_b": _c("ffc24a", Color(0.78, 0.62, 0.60), {"receive": 0.0}), "pupil": _c("1a1018", Color(0.6, 0.5, 0.7)), "glint": Looks.shader("glow.gdshader", {"tint": Color.WHITE, "power": 1.0}), "lid": hide, "lid_b": hide,
		"tusk": _c("fbeccb", Color(0.66, 0.54, 0.68), {"gloss": 0.5}, 1.6), "collar": rock, "mane": _c("8cc04a", Color(0.42, 0.56, 0.60), {}, 1.4), "rock_l": rock, "rock_r": rock, "turf_l": turf, "turf_r": turf, "vein_l": vein, "vein_r": vein, "bush": leaf, "crown": leaf, "bole": _c("7a5442", Color(0.54, 0.44, 0.60)), "vine": _c("3f7a40", Color(0.42, 0.50, 0.64)), "leaf": _c("67ac48", Color(0.42, 0.56, 0.62)), "falls": _c("eafbff", Color(0.74, 0.86, 0.97)),
		"core": _glow("fff0c0"), "slit": _c("3a1c4a", Color(0.7, 0.6, 0.8)), "cube": gold, "lamp": _glow("ffd870"), "halo": gold, "crack": _glow("ffb850", 0.0), "well": _glow("ffd890", 0.0),
		"lay_a": _c("d8764a", Color(0.60, 0.42, 0.58)), "lay_b": _c("8a5648", Color(0.54, 0.42, 0.60)), "lay_c": _c("efd2a0", Color(0.66, 0.54, 0.68)), "lay_d": turf,
		"b_trim": white, "b_deco": white, "b_rib": _c("e2cda8", Color(0.62, 0.56, 0.74)), "b_lit": _glow("ffd67c"), "b_dark": _c("3c4a6c", Color(0.52, 0.50, 0.74), {"gloss": 0.5}), "b_roof": _c("e07544", Color(0.62, 0.42, 0.58)), "b_ridge": _c("f3a06c", Color(0.66, 0.46, 0.58)), "b_door_a": _c("2f7f74", Color(0.46, 0.50, 0.70)), "b_door_b": _c("8c3a48", Color(0.54, 0.40, 0.58)), "b_iron": _c("2e2c40", Color(0.5, 0.48, 0.7)), "b_stone": _c("d8c8ae", Color(0.60, 0.54, 0.72)), "b_azul": _c("3f78c8", Color(0.48, 0.46, 0.78), {"gloss": 0.7}), "b_azul_b": _c("3f78c8", Color(0.48, 0.46, 0.78)), "b_gold": gold,
		"b_bark": _c("9a7452", Color(0.56, 0.48, 0.62)), "b_palm_a": _c("5fae4c", Color(0.42, 0.56, 0.62)), "b_palm_b": _c("8cc850", Color(0.46, 0.60, 0.60)), "b_flag_a": _c("f04e4a", Color(0.7, 0.5, 0.6)), "b_flag_b": _c("ffd24a", Color(0.8, 0.6, 0.55)), "b_flag_c": _c("38a8c8", Color(0.55, 0.6, 0.8))}
	var paint := {"a": "f6c844", "b": "f0705c", "c": "4fb4c4", "d": "f39ab0", "e": "8ccf8a", "f": "f7934a", "g": "fbf4e6"}
	for k in paint: out["b_wall_" + k] = _c(paint[k], Color(0.62, 0.52, 0.74))
	return out

func _ready() -> void:
	add_to_group("figures")
	scale = Vector3.ONE * SIZE
	var body: Node3D = load("res://showcase/ladeira.glb").instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	var looks := _materials()
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 2.0
		for s in m.mesh.get_surface_count():
			var part := m.mesh.surface_get_material(s).resource_name
			m.set_surface_override_material(s, looks[part])
			if part == "falls": stream = [m, s, looks[part]]
			if part in ["crack", "well", "vein_l", "vein_r"]: inner.append([m, s, looks[part]])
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
	var breath := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3(0.012 * breath - 0.05 * stamp + 0.05 * bow + 0.24 * kneel, 0, 0.025 * sin(steps) * go - 0.05 * stamp * hoof), Vector3.ONE, Vector3(0, 0.012 * breath + 0.03 * absf(cos(steps)) * go - 0.10 * bow - 0.62 * kneel, 0))
	_bone("head", Vector3(0.03 * sin(t * 0.8 - 0.5) + 0.42 * bow - 0.22 * stamp - 0.18 * open * (1.0 - kneel) + 0.10 * kneel, 0.06 * sin(t * 0.35) * (1.0 - bow) * (1.0 - kneel) + sway, 0.02 * sin(t * 0.5)))
	_bone("jaw", Vector3(0.03 + 0.03 * sin(t * 0.8) + 0.30 * open * (1.0 - kneel), 0, 0))
	_bone("nose_a", Vector3(0.06 * sin(t * 0.9) - 0.35 * bow - 0.30 * stamp - 0.35 * open, 0.10 * sin(t * 0.6), 0))
	_bone("nose_b", Vector3(0.10 * sin(t * 0.9 - 0.8) - 0.70 * bow - 0.45 * stamp - 0.5 * open, 0.14 * sin(t * 0.6 - 0.7), 0))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("ear_" + s, Vector3(0, 0.12 * m * sin(t * 1.1), 0.20 * m * maxf(0.0, sin(t * 0.9 + m)) * maxf(0.0, sin(t * 7.0)) - 0.35 * m * open))
		var shut := 1.0 if asleep or kneel > 0.6 and open < 0.5 or fmod(t, 5.3) < 0.22 else 0.0
		_bone("lid_" + s, Vector3((0.75 * shut - 0.30 * open), 0, 0))
		for k in ["fore", "hind"]:
			var u := steps + (0.0 if s == "l" else PI) + (0.0 if k == "fore" else PI * 0.5)      # one foot after the other
			var lift := maxf(0.0, cos(u)) * go
			var up := stamp if k == "fore" and m == hoof else 0.0
			var fold := kneel * (1.0 if k == "fore" else 0.62)
			_bone(k + "_" + s, Vector3(-0.24 * sin(u) * go - 0.22 * lift - 1.05 * up - 0.05 * bow - 0.95 * fold - 0.24 * kneel, 0, 0))
			_bone(k + "_low_" + s, Vector3(0.40 * lift + 1.15 * up + 1.75 * fold, 0, 0))
	_bone("tail_1", Vector3(0, 0.3 * sin(t * 1.3), 0))
	var o := smoothstep(0.0, 1.0, open)
	_bone("hill_l", Vector3(0.05 * o, 0, -0.42 * o), Vector3.ONE, Vector3(0.95, 0.30 + 0.05 * sin(t * 0.7), 0) * o)
	_bone("hill_r", Vector3(0.05 * o, 0, 0.42 * o), Vector3.ONE, Vector3(-0.95, 0.30 + 0.05 * sin(t * 0.7 + 1.0), 0) * o)
	var inside := Vector3.ONE * maxf(0.001, o) * lerpf(1.0, 0.55, reach)
	var high := Vector3(0, 1.05 * o + 0.06 * sin(t * 1.0) * o, 0)
	if reach > 0.0:                    # in a bow over its head and down to the ground
		var b := bones.find_bone("body")
		var down: Vector3 = (bones.get_bone_global_pose(b).affine_inverse() * Vector3(0, 0.42, 3.75)) - bones.get_bone_rest(bones.find_bone("core")).origin
		high = high.lerp(down, smoothstep(0.0, 1.0, reach)) + Vector3(0, 0.9 * sin(reach * PI), 0)
	_bone("core", Vector3(0.10 * sin(t * 0.4), 0.25 * sin(t * 0.5), 0), inside * lerpf(1.0, 1.25, reach), high)
	_bone("halo", Vector3(0, 0, t * 0.15), inside * 1.25, high)
	for k in LAYERS: _bone(k, Vector3(0.10 * sin(t * 0.3 + LAYERS[k] * 9.0), t * LAYERS[k], 0), inside, high)
	stream[0].set_surface_override_material(stream[1], none if o > 0.02 else stream[2])      # the stream dries up when the hill moves
	for l in inner: l[0].set_surface_override_material(l[1], l[2] if o > 0.02 else none)
	for h in hot: if h[2] == 0.0: h[0].set_shader_parameter("power", (1.2 + 0.15 * sin(t * 2.0)) * o)
