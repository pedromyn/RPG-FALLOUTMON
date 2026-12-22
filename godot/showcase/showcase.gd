extends Node3D
## Look test: the anime explorer and the five monsters, with anime shading.
## Drag to turn the camera, wheel to zoom, 1-4 for the explorer's moves, Space to make the monsters hop, Tab to look at the next one.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
const FINGERS := {"f_index": "Index", "f_middle": "Middle", "f_ring": "Ring", "f_pinky": "Little", "thumb": "Thumb"}
const FACING := Quaternion(0, 1, 0, 0)  # the character faces -Z, the animation library +Z
const MOVES := ["Idle", "Jog_Fwd", "Sword_Attack", "Sword_Idle"]

var hero: Skeleton3D
var moves: Skeleton3D
var player: AnimationPlayer
var face: MeshInstance3D
var links: Array = []
var hips_ratio := 1.0
var hips_rest: Vector3
var hair: Array = []

var monsters: Array[Monster] = []
var focused := 0
var clock := 0.0

var cam := Camera3D.new()
var hint := Label.new()
var yaw := 0.10
var pitch := 0.07
var dist := 6.9
var look := Vector3(0.1, 0.95, 0.0)

func _ready() -> void:
	_monsters()
	_world()
	_explorer()
	add_child(cam)
	cam.fov = 32
	hint.text = "Drag: turn   Wheel: zoom   1 idle   2 run   3 attack   4 ready   Space: hop   Tab: next character"
	hint.position = Vector2(20, 14)
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_outline_color", Color("2a1c26"))
	hint.add_theme_constant_override("outline_size", 6)
	add_child(hint)
	focus(0)
	_process(0.0)

func _explorer() -> void:
	var body: Node3D = load(DIR + "explorer_body.glb").instantiate()
	add_child(body)
	body.position = Vector3(-0.42, 0, 0)
	body.rotation.y = PI + 0.12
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
	play(0)
	player.advance(1.0)  # skip the blend out of the T-pose

func play(i: int) -> void:
	player.play(MOVES[i], 0.25)
	if not player.animation_finished.is_connected(_rest): player.animation_finished.connect(_rest)

func _rest(_n: StringName) -> void:
	player.play("Sword_Idle", 0.25)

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

func _monsters() -> void:
	for m in [["kilnip", 0.62, 0.25, -0.18], ["tinhorn", -1.50, 0.20, 0.25], ["bottlenewt", -2.55, 0.05, 0.40], ["sodger", 1.66, 0.10, -0.25], ["filamoth", 2.85, -0.05, -0.35]]:
		var n := Monster.new()
		n.species = m[0]
		n.position = Vector3(m[1], 0, m[2])
		n.rotation.y = m[3]
		n.clock = monsters.size() * 1.37
		add_child(n)
		monsters.append(n)

## Turns the camera to the whole group (0), the explorer (1) or one monster (2 and up).
func focus(i: int) -> void:
	focused = i % (monsters.size() + 2)
	if focused == 0:
		look = Vector3(0.1, 0.95, 0.0)
		dist = 6.9
	elif focused == 1:
		look = Vector3(-0.42, 1.0, 0.0)
		dist = 3.9
	else:
		look = monsters[focused - 2].position + Vector3(0, 1.0 if focused == 6 else 0.62, 0)
		dist = 3.2

func _world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("e9d5bd")
	env.fog_depth_begin = 7.0
	env.fog_depth_end = 60.0
	env.fog_density = 0.85
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 48, 0)
	sun.light_color = Color("fff1d6")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 26.0
	add_child(sun)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(160, 160)
	ground.material_override = Looks.shader("ground.gdshader")
	add_child(ground)
	_grass()
	var ruins: Node = load(DIR + "ruins.glb").instantiate()
	var mesh: Mesh = ruins.find_children("*", "MeshInstance3D", true, false)[0].mesh
	var stone := Looks.toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72), "moss": 1.0, "rim": 0.0}, true, 1.6)
	for r in [["wall", -2.6, -5.6, 0.18, 1.0], ["wall", 5.4, -7.4, -0.35, 1.15], ["column", 1.75, -3.3, 0.4, 1.0], ["column", 3.6, -4.0, 2.1, 0.8], ["column", -5.4, -3.2, 1.2, 1.1],
			["rubble", 2.8, -2.2, 0.5, 0.8], ["rubble", -2.3, -3.4, 2.0, 1.0], ["rubble", 4.6, -5.4, 1.0, 1.4]]:
		var m := MeshInstance3D.new()
		m.mesh = _surface(mesh, r[0])
		m.material_override = stone
		m.position = Vector3(r[1], 0, r[2])
		m.rotation.y = r[3]
		m.scale = Vector3.ONE * r[4]
		add_child(m)
	ruins.free()
	# drowned skyline far behind
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 26:
		var far := MeshInstance3D.new()
		var box := BoxMesh.new()
		var tall := rng.randf_range(5, 19)
		box.size = Vector3(rng.randf_range(2.5, 6), tall, 3)
		far.mesh = box
		var haze := Looks.shader("skyline.gdshader", {"haze": Color("9fb6c6").lerp(Color("e6cfb8"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(box.size.x, tall)})
		far.material_override = haze
		var z := rng.randf_range(-75, -52)
		far.position = Vector3(rng.randf_range(-48, 48), tall * 0.4, z)
		far.rotation.z = rng.randf_range(-0.09, 0.09)
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(far)

func _surface(mesh: Mesh, n: String) -> ArrayMesh:
	for s in mesh.get_surface_count():
		if mesh.surface_get_material(s).resource_name == n:
			var a := mesh.surface_get_arrays(s)
			a[Mesh.ARRAY_BONES] = null
			a[Mesh.ARRAY_WEIGHTS] = null
			var out := ArrayMesh.new()
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			return out
	return null

func _grass() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.05
		var side := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * 0.013
		var tip := o * 2.6 + Vector3(0, 0.20 + 0.035 * k, 0)
		var mid := o * 1.5 + Vector3(0, tip.y * 0.55, 0)
		for v in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.55], [o - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.add_vertex(v[0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = st.commit()
	mm.instance_count = 16000
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in mm.instance_count:
		var p := Vector3(rng.randf_range(-9, 9), 0, rng.randf_range(-9.5, 4.0))
		var near := minf(Vector2(p.x + 0.42, p.z).length(), Vector2(p.x - 0.62, p.z - 0.25).length())
		for m in monsters: near = minf(near, Vector2(p.x - m.position.x, p.z - m.position.z).length())
		var s := rng.randf_range(0.6, 1.25) * clampf(0.10 + near * 0.55, 0.16, 1.15)
		if p.z > 1.2: s *= 0.7
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, s, 1)), p))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
	var g := MultiMeshInstance3D.new()
	g.multimesh = mm
	g.material_override = Looks.shader("grass.gdshader")
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)

func _process(dt: float) -> void:
	clock += dt
	player.advance(dt)
	_pose()
	for m in monsters: m.animate(dt)
	cam.position = look + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	cam.look_at(look)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		yaw -= e.relative.x * 0.006
		pitch = clampf(pitch + e.relative.y * 0.004, -0.05, 0.9)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: dist = maxf(dist * 0.92, 1.6)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: dist = minf(dist * 1.08, 9.0)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode >= KEY_1 and e.keycode <= KEY_4: play(e.keycode - KEY_1)
		if e.keycode == KEY_TAB: focus(focused + 1)
		if e.keycode == KEY_SPACE:
			for i in monsters.size():
				if focused < 2 or focused == i + 2: monsters[i].hop = 1.4
