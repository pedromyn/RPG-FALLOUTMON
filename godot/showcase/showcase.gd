extends Node3D
## Look test: the anime explorer and the five monsters, with anime shading.
## Drag to turn the camera, wheel to zoom, 1-4 for the explorer's moves, Space to make the monsters hop, Tab to look at the next one.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const Explorer := preload("res://showcase/explorer.gd")
const DIR := "res://showcase/"
const MOVES := ["Idle", "Jog_Fwd", "Sword_Attack", "Sword_Idle"]

var explorer := Explorer.new()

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
	add_child(explorer)
	explorer.position = Vector3(-0.42, 0, 0)
	explorer.rotation.y = 0.12
	explorer.player.animation_finished.connect(func(_n): explorer.play("Sword_Idle"))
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
	explorer.animate(dt)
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
		if e.keycode >= KEY_1 and e.keycode <= KEY_4: explorer.play(MOVES[e.keycode - KEY_1], 0.25)
		if e.keycode == KEY_TAB: focus(focused + 1)
		if e.keycode == KEY_SPACE:
			for i in monsters.size():
				if focused < 2 or focused == i + 2: monsters[i].hop = 1.4
