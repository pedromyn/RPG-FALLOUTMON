extends Node3D
## The anime explorer: the dressed VRoid sample, moved by the Quaternius animation library.

const Looks := preload("res://showcase/looks.gd")
const DIR := "res://showcase/"
const FINGERS := {"f_index": "Index", "f_middle": "Middle", "f_ring": "Ring", "f_pinky": "Little", "thumb": "Thumb"}
const FACING := Quaternion(0, 1, 0, 0)  # the character faces -Z, the animation library +Z

var clock := 0.0
var hero: Skeleton3D
var moves: Skeleton3D
var player: AnimationPlayer
var face: MeshInstance3D
var hand := -1
var links: Array = []
var hips_ratio := 1.0
var hips_rest: Vector3
var hair: Array = []

func _ready() -> void:
	var body: Node3D = load(DIR + "explorer_body.glb").instantiate()
	add_child(body)
	body.rotation.y = PI  # face +Z, like the monsters
	hero = body.find_child("Skeleton3D", true, false)
	var skin := Color(1, 0.97, 0.95)
	var skin_shade := Color(0.80, 0.56, 0.55)
	for m: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
		if m.name.begins_with("Face"): face = m
		for s in m.mesh.get_surface_count():
			var old: BaseMaterial3D = m.mesh.surface_get_material(s)
			var n := old.resource_name
			var p := {"tex": old.albedo_texture, "cut": 0.45}
			var ink := true
			if "HAIR_02" in n: p.merge({"tint": Color("6f8f98"), "shade": Color(0.50, 0.52, 0.72), "rim": 0.5}, true)
			elif "HAIR" in n: p.merge({"tint": Color("e6e4dc"), "shade": Color(0.56, 0.60, 0.76), "rim": 0.5, "bias": 0.1}, true)
			elif "Face_00_SKIN" in n: p.merge({"tint": skin, "shade": Color(0.88, 0.68, 0.66), "receive": 0.0, "bias": 0.35, "rim": 0.0, "edge": 0.12}, true)
			elif "SKIN" in n: p.merge({"tint": skin, "shade": skin_shade}, true)
			elif "Tops" in n: p.merge({"tex": load(DIR + "explorer_top.png")}, true)
			elif "Bottoms" in n: p.merge({"tex": load(DIR + "explorer_trousers.png")}, true)
			elif "Shoes" in n: p.merge({"tex": load(DIR + "explorer_boots.png")}, true)
			elif "AccessoryNeck" in n: p.merge({"tint": Color(0, 0, 0, 0)}, true)
			else:
				ink = false
				p.merge({"shade": Color(0.9, 0.88, 0.92), "rim": 0.0, "receive": 0.0, "cut": 0.3}, true)
				if "Iris" in n: p["tex"] = load(DIR + "explorer_iris.png")
				if "Brow" in n: p["tint"] = Color("5a5a62")
				if "Eyelash" in n or "Eyeline" in n: p["tint"] = Color("3a2226")
				if "EyeExtra" in n: p["tint"] = Color(0, 0, 0, 0)
			m.set_surface_override_material(s, Looks.toon(p, ink, 1.3))
	# the outfit is sculpted for the same skeleton and binds to it by bone name
	var gear: Node = load(DIR + "explorer_gear.glb").instantiate()
	var hide := Color("8a4f2c")
	var steel := Color(0.52, 0.50, 0.66)
	var looks := {
		"scarf": Looks.toon({"tint": Color("e2572b"), "shade": Color(0.60, 0.36, 0.50)}),
		"tails": Looks.toon({"tint": Color("e2572b"), "shade": Color(0.60, 0.36, 0.50), "cloth": 0.22}),
		"coat": Looks.toon({"tint": Color("2f6f78"), "shade": Color(0.46, 0.46, 0.70), "cloth": 0.10}),
		"trim": Looks.toon({"tint": Color("ead9a8"), "cloth": 0.10}, false),
		"belt": Looks.toon({"tint": Color("7a4527")}), "pouches": Looks.toon({"tint": Color("a3683a")}), "leather": Looks.toon({"tint": hide}), "boot_l": Looks.toon({"tint": hide}), "boot_r": Looks.toon({"tint": hide}),
		"guard_l": Looks.toon({"tint": Color("b9bdb8"), "shade": steel}), "guard_r": Looks.toon({"tint": Color("b9bdb8"), "shade": steel}),
		"metal": Looks.toon({"tint": Color("b9bdb8"), "shade": steel, "gloss": 0.5}), "blade": Looks.toon({"tint": Color("c9d0d0"), "shade": steel, "gloss": 0.6}),
		"paint": Looks.toon({"tint": Color("f0b42a")}, false), "grip": Looks.toon({"tint": Color("5b3526")})}
	for m: MeshInstance3D in gear.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count(): m.set_surface_override_material(s, looks[m.mesh.surface_get_material(s).resource_name])
		m.get_parent().remove_child(m)
		m.owner = null
		hero.add_child(m)
		m.skeleton = NodePath("..")
	gear.free()
	# a second, hidden skeleton plays the animation library and the explorer copies it
	var lib: Node3D = load(DIR + "AnimationLibrary_Godot_Standard.gltf").instantiate()
	add_child(lib)
	lib.visible = false
	moves = lib.find_children("*", "Skeleton3D", true, false)[0]
	player = lib.find_children("*", "AnimationPlayer", true, false)[0]
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("A_TPose")
	player.advance(0)
	var pairs := {"hips": "C_Hips", "spine.001": "C_Spine", "spine.002": "C_Chest", "spine.003": "C_UpperChest", "neck": "C_Neck", "head": "C_Head"}
	for side in ["L", "R"]:
		var limbs := {"shoulder": "Shoulder", "upper_arm": "UpperArm", "forearm": "LowerArm", "hand": "Hand", "thigh": "UpperLeg", "shin": "LowerLeg", "foot": "Foot", "toe": "ToeBase"}
		for a in limbs: pairs["%s.%s" % [a, side]] = "%s_%s" % [side, limbs[a]]
		for a in FINGERS:
			for i in [1, 2, 3]: pairs["%s.0%d.%s" % [a, i, side]] = "%s_%s%d" % [side, FINGERS[a], i]
	for a: String in pairs:
		var from := moves.find_bone("DEF-" + a)
		if from < 0: from = moves.find_bone("DEF-" + a.replace(".", "_"))
		var to := hero.find_bone("J_Bip_" + pairs[a])
		if from < 0 or to < 0:
			push_warning("no bone for " + a)
			continue
		links.append([from, to, moves.get_bone_global_pose(from).basis.get_rotation_quaternion().inverse()])
	links.sort_custom(func(x, y): return x[1] < y[1])
	hips_rest = moves.get_bone_global_pose(links[0][0]).origin
	hips_ratio = hero.get_bone_global_rest(links[0][1]).origin.y / hips_rest.y
	for b in hero.get_bone_count():
		if "HairJoint" in hero.get_bone_name(b): hair.append(b)
	for i in hero.get_bone_count():
		if hero.get_bone_name(i) == "J_Bip_R_Hand": hand = i
	play("Idle", 0.0)
	animate(0.0)

func _pose() -> void:
	var globals := {}
	for l in links:
		var g: Quaternion = moves.get_bone_global_pose(l[0]).basis.get_rotation_quaternion() * l[2]
		g = FACING * g * FACING.inverse()
		globals[l[1]] = g
		var p := hero.get_bone_parent(l[1])
		while p >= 0 and not globals.has(p): p = hero.get_bone_parent(p)
		hero.set_bone_pose_rotation(l[1], (globals[p].inverse() if p >= 0 else Quaternion.IDENTITY) * g)
	var d: Vector3 = moves.get_bone_global_pose(links[0][0]).origin - hips_rest
	hero.set_bone_pose_position(links[0][1], hero.get_bone_rest(links[0][1]).origin + FACING * d * hips_ratio)
	for i in hair.size():
		hero.set_bone_pose_rotation(hair[i], Quaternion(Vector3.RIGHT, sin(clock * 2.1 + i) * 0.035) * Quaternion(Vector3.BACK, sin(clock * 1.6 + i * 0.7) * 0.035))
	var blink := 1.0 if fmod(clock + 1.0, 3.7) < 0.13 else 0.0
	face.set_blend_shape_value(10, blink)
	face.set_blend_shape_value(0, 0.35)

## Plays a move from the library, blending from the current one. Asking for the move already playing changes nothing but its speed.
func play(move: String, blend := 0.18, speed := 1.0) -> void:
	if player.current_animation == move: player.speed_scale = speed
	else:
		player.speed_scale = speed
		player.play(move, blend)

## Plays a move from its start, even if it is already playing.
func restart(move: String, blend := 0.08, speed := 1.0, from := 0.0) -> void:
	player.stop(true)
	player.speed_scale = speed
	player.play(move, blend)
	player.seek(from, true)

func animate(dt: float) -> void:
	clock += dt
	player.advance(dt)
	_pose()

## Where a point on the blade is now: 0 at the guard, 1 at the tip.
func blade(t: float) -> Vector3:
	return hero.global_transform * hero.get_bone_global_pose(hand) * Vector3(0.09, -0.02, -0.12 - 0.80 * t)
