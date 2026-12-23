extends SceneTree
## Draws the hero with each of the Act 2 weapons in hand. It needs a screen:
##   godot --path godot --script showcase/arms_act2_hands.gd -- out=C:/pictures [only=fire]
## The hero's stance comes from the animation library, the arms from the positions in POSES.

const Looks := preload("res://showcase/looks.gd")
const Arms := preload("res://showcase/arms_act2.gd")
const Person := preload("res://showcase/person.gd")
const PAPER := {"sword": "c3d6ea", "star": "d2cfe2", "fire": "f3cdb8", "ice": "cfe6f2", "volt": "f0e4b4", "leaf": "c8e4bc", "rock": "e2d5c2", "bow": "bfe0c0", "knife": "c3d6ea", "scythe": "d5e4ee"}
const HAND := Vector3(0.616, 1.533, -0.029)
## Seen from the hero: x to the right, y up, z behind. For each hand: where it holds, where the weapon points, where the back of the hand points, where the elbow goes.
const POSES := {
	"sword": {"move": "Sword_Idle", "at": 0.2, "turn": 26.0, "R": [Vector3(0.48, 1.56, -0.08), Vector3(0.12, 0.90, 0.25), Vector3(0.35, 0.1, -0.9), Vector3(1, -0.5, 0.5)], "L": [Vector3(-0.14, 1.22, -0.44), Vector3(0.05, 1, 0.0), Vector3(-0.15, 0.05, -1), Vector3(-1, -0.6, 0.1)]},
	"star": {"move": "Sword_Attack", "at": 0.36, "turn": 20.0, "R": [Vector3(0.40, 1.68, -0.18), Vector3(0.2, 0.95, -0.2), Vector3(0.6, 0.0, 0.8), Vector3(1, -0.4, 0.3)]},
	"fire": {"move": "Sword_Attack", "at": 0.44, "turn": 30.0, "R": [Vector3(0.34, 1.30, -0.50), Vector3(-0.35, 0.75, -0.55), Vector3(0.3, 0.3, -0.9), Vector3(1, -0.4, 0.3)]},
	"ice": {"move": "Sword_Idle", "at": 0.2, "turn": 24.0, "R": [Vector3(0.24, 1.02, -0.42), Vector3(-0.80, 0.42, -0.35), Vector3(0.1, 0.4, -0.9), Vector3(1, -0.4, 0.4)]},
	"volt": {"move": "Sword_Attack", "at": 0.36, "turn": 20.0, "R": [Vector3(0.42, 1.58, -0.16), Vector3(-0.75, 0.70, -0.05), Vector3(0.2, 0.0, -1), Vector3(1, -0.4, 0.3)]},
	"leaf": {"move": "Sword_Idle", "at": 0.2, "turn": 24.0, "R": [Vector3(0.36, 1.12, -0.30), Vector3(0.50, 0.85, -0.10), Vector3(0.2, 0.0, -1), Vector3(1, -0.5, 0.3)]},
	"rock": {"move": "Sword_Idle", "at": 0.2, "turn": 24.0, "two": -0.12, "R": [Vector3(0.16, 1.08, -0.30), Vector3(0.62, 0.78, -0.05), Vector3(0.25, -0.1, -0.95), Vector3(1, -0.5, 0.2)]},
	"bow": {"move": "Sword_Idle", "at": 0.2, "turn": 62.0, "R": [Vector3(0.14, 1.33, -0.10), Vector3(-0.40, 0.0, -0.92), Vector3(0.1, 1, 0), Vector3(1, 0.1, 0.6)], "L": [Vector3(-0.14, 1.33, -0.62), Vector3(0.06, 1, -0.05), Vector3(-0.9, 0.1, 0.4), Vector3(-0.6, -1, 0)]},
	"knife": {"move": "Sword_Attack", "at": 0.44, "turn": 24.0, "R": [Vector3(0.42, 1.72, -0.12), Vector3(-0.15, 0.95, -0.35), Vector3(0.5, 0.1, 0.8), Vector3(1, -0.4, 0.3)], "L": [Vector3(-0.42, 1.10, -0.42), Vector3(-0.55, 0.30, -0.8), Vector3(-0.6, 0.7, 0), Vector3(-1, -0.4, 0.2)]},
	"scythe": {"move": "Sword_Idle", "at": 0.2, "turn": 24.0, "two": -0.34, "R": [Vector3(0.26, 1.24, -0.30), Vector3(0.42, 0.90, -0.05), Vector3(0.2, -0.1, -0.95), Vector3(1, -0.2, 0.4)]}}

var hero: Skeleton3D
var body

func _init() -> void:
	var out := "."
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = a.substr(5)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_hdr_threshold = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 40, 0)
	sun.light_color = Color("fff1d6")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 12.0
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	ground.mesh = CylinderMesh.new()
	ground.mesh.top_radius = 6.0
	ground.mesh.bottom_radius = 6.0
	ground.mesh.height = 0.06
	ground.position.y = -0.03
	root.add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 28.0
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.55, 5.6), Vector3(0, 1.18, 0))
	body = Person.new()
	root.add_child(body)
	await process_frame
	hero = body.hero
	var looks := Arms.materials()
	for w in Arms.ALL:
		if only and w != only: continue
		env.background_color = Color(PAPER[w])
		ground.material_override = Looks.toon({"tint": Color(PAPER[w]).lightened(0.35), "shade": Color(0.62, 0.62, 0.80), "rim": 0.0})
		var props := _pose(w, looks)
		for k in 4: await process_frame
		root.get_texture().get_image().save_png("%s/hand_%s.png" % [out, w])
		for p in props: p.queue_free()
	quit()

func _aim_bone(bone: int, to: Quaternion) -> void:
	hero.set_bone_pose_rotation(bone, hero.get_bone_global_pose(hero.get_bone_parent(bone)).basis.get_rotation_quaternion().inverse() * to)

func _turned(point: Vector3, back: Vector3) -> Basis:
	var z := -point.normalized()
	var y := (back - z * back.dot(z)).normalized()
	return Basis(y.cross(z), y, z)

## Bends an arm so that the hand holds the weapon at `at`.
func _arm(side: String, at: Vector3, hold: Basis, elbow: Vector3) -> void:
	var m := 1.0 if side == "R" else -1.0
	var up := hero.find_bone("J_Bip_%s_UpperArm" % side)
	var low := hero.find_bone("J_Bip_%s_LowerArm" % side)
	var hand := hero.find_bone("J_Bip_%s_Hand" % side)
	var a := hero.get_bone_global_rest(up).origin.distance_to(hero.get_bone_global_rest(low).origin)
	var b := hero.get_bone_global_rest(low).origin.distance_to(hero.get_bone_global_rest(hand).origin)
	var wrist := at - hold * ((Arms.GRIP - HAND) * Vector3(m, 1, 1))
	var from := hero.get_bone_global_pose(up).origin
	var d := wrist - from
	var far := clampf(d.length(), 0.05, (a + b) * 0.995)
	if d.length() > a + b: print(side, " cannot reach by ", d.length() - a - b)
	d = d.normalized()
	var pole := (elbow - d * elbow.dot(d)).normalized()
	var along := (a * a - b * b + far * far) / (2.0 * far)
	var knee := from + d * along + pole * sqrt(maxf(a * a - along * along, 0.0))
	var hinge := d.cross(pole).normalized()
	for part in [[up, knee - from], [low, from + d * far - knee]]:
		var x: Vector3 = part[1].normalized() * m
		_aim_bone(part[0], Basis(x, hinge.cross(x) * 1.0, hinge).orthonormalized().get_rotation_quaternion())
	_aim_bone(hand, hold.get_rotation_quaternion())

## Closes the left hand like the right one.
func _fist() -> void:
	for f in ["Index", "Middle", "Ring", "Little", "Thumb"]:
		for k in [1, 2, 3]:
			var q := hero.get_bone_pose_rotation(hero.find_bone("J_Bip_R_%s%d" % [f, k]))
			hero.set_bone_pose_rotation(hero.find_bone("J_Bip_L_%s%d" % [f, k]), Quaternion(q.x, -q.y, -q.z, q.w))

func _in_hand(side: String, n: Node3D) -> Node3D:
	var off := (Arms.GRIP - HAND) * Vector3(1.0 if side == "R" else -1.0, 1, 1)
	hero.add_child(n)
	n.transform = hero.get_bone_global_pose(hero.find_bone("J_Bip_%s_Hand" % side)) * Transform3D(Basis.IDENTITY, off)
	return n

func _pose(w: String, looks: Dictionary) -> Array:
	var p: Dictionary = POSES[w]
	body.hold(false)
	body.rotation.y = deg_to_rad(p.turn)
	body.restart(p.move, 0.0, 1.0, p.at)
	body.animate(0.0)
	var out := []
	for side in ["R", "L"]:
		if not p.has(side): continue
		var h: Array = p[side]
		_arm(side, h[0], _turned(h[1], h[2]), h[3])
	if p.has("two"):                      # the left hand holds the same shaft, further along
		var h: Array = p.R
		var t := _turned(h[1], h[2])
		_arm("L", h[0] + h[1].normalized() * float(p.two), Basis(t.x, t.y, t.z), Vector3(-1, -0.6, 0))
	if p.has("L") or p.has("two"): _fist()
	match w:
		"bow":
			var bow := _in_hand("L", Arms.piece(w, ["bow_stave", "bow_rings", "bow_cloth", "bow_gourd", "bow_mark", "bow_vine", "bow_leaf", "bow_petal", "bow_heart"], true, looks))
			out = [bow, _in_hand("R", Arms.piece(w, ["arrow"], false, looks))]
			for z in [-0.80, 0.80]:       # the drawn string
				var a: Vector3 = bow.transform * Vector3(0.323, 0, z)
				var b: Vector3 = out[1].transform * Vector3.ZERO
				var s := MeshInstance3D.new()
				s.mesh = CylinderMesh.new()
				s.mesh.top_radius = 0.004
				s.mesh.bottom_radius = 0.004
				s.mesh.height = a.distance_to(b)
				s.material_override = looks.bow_string
				hero.add_child(s)
				s.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)
				out.append(s)
		"knife": out = [_in_hand("R", Arms.piece(w, [w], false, looks)), _in_hand("L", Arms.piece(w, [w], true, looks))]
		"sword": out = [_in_hand("R", Arms.piece(w, ["sword"], false, looks)), _in_hand("L", Arms.piece(w, ["shield"], true, looks))]
		"star":
			var grip := _in_hand("R", Arms.piece(w, ["star_grip", "star_iron"], false, looks))
			var top: Vector3 = grip.transform * Vector3(0, 0, -0.22)
			var line := Arms.chain(PackedVector3Array([top, top + Vector3(0.08, 0.22, 0.02), top + Vector3(-0.12, 0.42, -0.06), top + Vector3(-0.50, 0.36, -0.25), top + Vector3(-0.85, 0.02, -0.45), top + Vector3(-1.05, -0.42, -0.60)]), looks, Vector3.FORWARD)
			hero.add_child(line)
			out = [grip, line]
		_: out = [_in_hand("R", Arms.piece(w, [w], false, looks))]
	return out
