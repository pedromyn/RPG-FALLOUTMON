extends Node3D
## What the giant aspects after Vao share: their materials, their skeleton, and the way they open. Each has a script of its own that builds on this one.
## They look along +z. Whoever drives one sets the values below and calls animate().

const Looks := preload("res://showcase/looks.gd")

var open := 0.0              # 0 a beast, 1 opened, with its light laid bare
var rage := 0.0              # 1 threatening
var asleep := false
var clock := 0.0
var bones: Skeleton3D
var skins: Array[ShaderMaterial] = []
var hot: Array = []          # what glows: [material, power while closed, power while open]
var inner: Array = []        # what shows only while it is open: [mesh, surface, material]
var aims: Dictionary = {}    # limbs that are led to a place: name: {chain: [bones, the shoulder first], tip: [bone, offset], to: place in the world, much: 0 to 1, slack: how far the last bone may still be pulled}
var none := Looks.shader("none.gdshader")

# ---- each of them says these for itself
func _model() -> String: return ""
func _size() -> float: return 10.0                 # metres for each unit of the model
func _materials() -> Dictionary: return {}
func _inside() -> Array: return ["web", "lamp"]    # materials that only show while it is open
func _move(_t: float, _o: float) -> void: pass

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

func _ready() -> void:
	add_to_group("figures")
	scale = Vector3.ONE * _size()
	var body: Node3D = load("res://showcase/%s.glb" % _model()).instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	var looks := _materials()
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 3.0
		for s in m.mesh.get_surface_count():
			var part := m.mesh.surface_get_material(s).resource_name
			if not looks.has(part): push_error("%s has no material for %s" % [_model(), part]); continue
			m.set_surface_override_material(s, looks[part])
			if part in _inside(): inner.append([m, s, looks[part]])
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
	var o := smoothstep(0.0, 1.0, open)
	_move(clock, o)
	for a in aims.values(): if a.much > 0.0: _lead(a)
	for l in inner: l[0].set_surface_override_material(l[1], l[2] if o > 0.02 else none)
	for h in hot: h[0].set_shader_parameter("power", lerpf(h[1], h[2], o) * (1.0 + 0.05 * sin(clock * 2.0)))

func _pose(i: int) -> Transform3D: return bones.get_bone_global_pose(i)

## Bends a limb until its tip is where it should be: each joint from the last to the first turns the tip towards that place, a few times over.
func _lead(a: Dictionary) -> void:
	var tip := bones.find_bone(a.tip[0])
	var chain: Array = a.chain.map(func(n): return bones.find_bone(n))
	var want: Vector3 = (_pose(tip) * (a.tip[1] as Vector3)).lerp(bones.global_transform.affine_inverse() * (a.to as Vector3), a.much)
	for turn in 6:
		for k in range(chain.size() - 1, -1, -1):
			var b: int = chain[k]
			var g := _pose(b)
			var now: Vector3 = _pose(tip) * (a.tip[1] as Vector3) - g.origin
			var to := want - g.origin
			if now.length() < 0.01 or to.length() < 0.01: continue
			var q := Quaternion(now.normalized(), to.normalized())
			var up := bones.get_bone_parent(b)
			var over: Quaternion = _pose(up).basis.get_rotation_quaternion() if up >= 0 else Quaternion.IDENTITY
			bones.set_bone_pose_rotation(b, over.inverse() * Quaternion.IDENTITY.slerp(q, 0.7) * g.basis.get_rotation_quaternion())
	var last: int = chain[-1]
	var left: Vector3 = (want - _pose(tip) * (a.tip[1] as Vector3)).limit_length(a.get("slack", 0.0))
	if left.length() > 0.001: bones.set_bone_pose_position(last, bones.get_bone_pose_position(last) + _pose(bones.get_bone_parent(last)).basis.inverse() * left)
