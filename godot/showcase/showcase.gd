extends Node3D
## Look test: one anime character and one monster, with anime shading.
## Drag to turn the camera, wheel to zoom, 1-4 for the explorer's moves, Space to make Kilnip hop.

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

var kilnip: Node3D
var ks: Skeleton3D
var kface: ShaderMaterial
var fire_light: OmniLight3D
var hop := 0.0
var clock := 0.0

var cam := Camera3D.new()
var hint := Label.new()
var yaw := 0.25
var pitch := 0.07
var dist := 5.4
var look := Vector3(0.05, 1.0, 0.0)

func toon(p := {}, ink := true, width := 1.6) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + "toon.gdshader")
	for k in p: m.set_shader_parameter(k, p[k])
	if ink:
		var o := ShaderMaterial.new()
		o.shader = load(DIR + "outline.gdshader")
		o.set_shader_parameter("width", width)
		for k in ["cloth", "tex", "cut"]:
			if p.has(k): o.set_shader_parameter(k, p[k])
		m.next_pass = o
	return m

func shader(file: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + file)
	for k in p: m.set_shader_parameter(k, p[k])
	return m

func _ready() -> void:
	_world()
	_explorer()
	_kilnip()
	add_child(cam)
	cam.fov = 32
	hint.text = "Drag: turn   Wheel: zoom   1 idle   2 run   3 attack   4 ready   Space: make Kilnip hop"
	hint.position = Vector2(20, 14)
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_outline_color", Color("2a1c26"))
	hint.add_theme_constant_override("outline_size", 6)
	add_child(hint)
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
			m.set_surface_override_material(s, toon(p, ink, 1.3))
	# the outfit is sculpted for the same skeleton and binds to it by bone name
	var gear: Node = load(DIR + "explorer_gear.glb").instantiate()
	var hide := Color("8a4f2c")
	var steel := Color(0.52, 0.50, 0.66)
	var looks := {
		"scarf": toon({"tint": Color("e2572b"), "shade": Color(0.60, 0.36, 0.50)}),
		"tails": toon({"tint": Color("e2572b"), "shade": Color(0.60, 0.36, 0.50), "cloth": 0.22}),
		"coat": toon({"tint": Color("2f6f78"), "shade": Color(0.46, 0.46, 0.70), "cloth": 0.10}),
		"trim": toon({"tint": Color("ead9a8"), "cloth": 0.10}, false),
		"belt": toon({"tint": Color("7a4527")}), "pouches": toon({"tint": Color("a3683a")}), "leather": toon({"tint": hide}), "boot_l": toon({"tint": hide}), "boot_r": toon({"tint": hide}),
		"guard_l": toon({"tint": Color("b9bdb8"), "shade": steel}), "guard_r": toon({"tint": Color("b9bdb8"), "shade": steel}),
		"metal": toon({"tint": Color("b9bdb8"), "shade": steel, "gloss": 0.5}), "blade": toon({"tint": Color("c9d0d0"), "shade": steel, "gloss": 0.6}),
		"paint": toon({"tint": Color("f0b42a")}, false), "grip": toon({"tint": Color("5b3526")})}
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

func _kilnip() -> void:
	kilnip = load(DIR + "kilnip.glb").instantiate()
	add_child(kilnip)
	ks = kilnip.find_children("*", "Skeleton3D", true, false)[0]
	kface = toon({"tex": load(DIR + "kilnip_face.png"), "cut": 0.5, "uv_scale": Vector2(1, 1.0 / 3.0), "shade": Color(0.86, 0.80, 0.84), "rim": 0.0, "receive": 0.0}, false)
	var looks := {
		"clay": toon({"tint": Color("dd8a5c"), "shade": Color(0.66, 0.44, 0.50), "rim": 0.35}, true, 1.9),
		"glaze": toon({"tint": Color("8fd6b8"), "shade": Color(0.42, 0.56, 0.72), "gloss": 0.9, "rim": 0.5}, true, 1.5),
		"brick": toon({"tint": Color("8c4632"), "shade": Color(0.62, 0.42, 0.50)}, true, 1.2),
		"gold": toon({"tint": Color("ffd25a"), "shade": Color(0.80, 0.56, 0.40), "gloss": 0.8}, false),
		"claws": toon({"tint": Color("fbeed2")}, true, 1.0),
		"flame": shader("flame.gdshader"), "fire": shader("flame.gdshader", {"inside": true}), "face": kface}
	for m: MeshInstance3D in kilnip.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count(): m.set_surface_override_material(s, looks[m.mesh.surface_get_material(s).resource_name])
	fire_light = OmniLight3D.new()
	fire_light.light_color = Color("ff9440")
	fire_light.omni_range = 1.6
	fire_light.position = Vector3(0, 0.32, 0.55)
	kilnip.add_child(fire_light)

func _bone(n: String, r := Vector3.ZERO, s := Vector3.ONE, move := Vector3.ZERO) -> void:
	var b := ks.find_bone(n)
	ks.set_bone_pose_rotation(b, Quaternion.from_euler(r))
	ks.set_bone_pose_scale(b, s)
	ks.set_bone_pose_position(b, ks.get_bone_rest(b).origin + move)

func _pose_kilnip() -> void:
	var t := clock
	var b := sin(t * 2.6)
	var h := 0.0       # height of the hop
	var q := b * 0.018  # squash and stretch
	var arms := 0.10 * sin(t * 2.6 + 0.6)
	var happy := hop > 0.0
	if happy:
		var k := 1.4 - hop
		var u := fmod(k, 0.7) / 0.7
		if u < 0.2: q = -0.16 * sin(u / 0.2 * PI)
		elif u < 0.8:
			h = sin((u - 0.2) / 0.6 * PI) * 0.34
			q = 0.10 * cos((u - 0.2) / 0.6 * TAU)
			arms = 1.3 * sin((u - 0.2) / 0.6 * PI)
		else: q = -0.13 * sin((u - 0.8) / 0.2 * PI)
	_bone("root", Vector3.ZERO, Vector3(1 - q * 0.6, 1 + q, 1 - q * 0.6), Vector3(0, h, 0))
	_bone("body", Vector3(0, 0, 0.03 * sin(t * 1.3)))
	_bone("head", Vector3(0.03 * b, 0.10 * sin(t * 0.7), 0.07 * sin(t * 1.3 + 0.5)))
	_bone("arm_l", Vector3(0, 0, 0.12 + arms))
	_bone("arm_r", Vector3(0, 0, -0.12 - arms))
	_bone("leg_l", Vector3(-h * 1.4, 0, 0))
	_bone("leg_r", Vector3(h * 1.4, 0, 0))
	_bone("tail_1", Vector3(0, 0.35 * sin(t * 3.2), 0))
	_bone("tail_2", Vector3(0, 0.30 * sin(t * 3.2 - 0.8), 0))
	_bone("ear_l", Vector3(0, 0, 0.06 * sin(t * 5.0)))
	_bone("ear_r", Vector3(0, 0, -0.06 * sin(t * 5.0)))
	var frame := 2 if happy else (1 if fmod(t, 2.9) < 0.12 else 0)
	kface.set_shader_parameter("uv_offset", Vector2(0, frame / 3.0))
	fire_light.light_energy = 0.30 + 0.08 * sin(t * 11.0) + 0.05 * sin(t * 17.0)

func _world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = shader("sky.gdshader")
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
	ground.material_override = shader("ground.gdshader")
	add_child(ground)
	_grass()
	var ruins: Node = load(DIR + "ruins.glb").instantiate()
	var mesh: Mesh = ruins.find_children("*", "MeshInstance3D", true, false)[0].mesh
	var stone := toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72), "moss": 1.0, "rim": 0.0}, true, 1.6)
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
		var haze := shader("skyline.gdshader", {"haze": Color("9fb6c6").lerp(Color("e6cfb8"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(box.size.x, tall)})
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
		var s := rng.randf_range(0.6, 1.25) * clampf(0.10 + near * 0.55, 0.16, 1.15)
		if p.z > 1.2: s *= 0.7
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, s, 1)), p))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
	var g := MultiMeshInstance3D.new()
	g.multimesh = mm
	g.material_override = shader("grass.gdshader")
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)

func _process(dt: float) -> void:
	clock += dt
	hop = maxf(hop - dt, 0.0)
	player.advance(dt)
	_pose()
	_pose_kilnip()
	kilnip.position = Vector3(0.62, 0, 0.25)
	kilnip.rotation.y = -0.18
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
		if e.keycode == KEY_SPACE: hop = 1.4
