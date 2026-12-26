extends RefCounted
## Keeps the game light. Figures far away leave the video memory, and on a weak graphics card the light mode draws less.

const FILE := "user://options.json"
const Looks := preload("res://showcase/looks.gd")
const NEAR := 1.15           # a figure comes back this many times further away than you can see
const FAR := 1.35            # and leaves again beyond this

var game
var light := false
var chosen := false          # you picked it yourself, with F2
var calm := false            # no black and white pictures on the last blow, with F3
var away := {}               # figure: what it wore
var slow := 0.0              # seconds of too few pictures

## Before the world is built.
func ready(g) -> void:
	game = g
	light = weak()
	if game.file == "" or not FileAccess.file_exists(FILE): return
	var o = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if o is Dictionary: calm = o.get("calm", false)
	if o is Dictionary and o.has("light"):
		light = o.light
		chosen = true

## Graphics built into the processor, or no graphics card at all.
static func weak() -> bool:
	return compatible() or RenderingServer.get_video_adapter_type() in [RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, RenderingDevice.DEVICE_TYPE_CPU]

static func compatible() -> bool: return RenderingServer.get_rendering_device() == null

func choose(on: bool) -> void:
	chosen = true
	set_light(on)
	keep()

func keep() -> void:
	if game.file == "": return
	var o := {"calm": calm}
	if chosen: o.light = light
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(o))

func set_light(on: bool) -> void:
	light = on
	Looks.light = on
	Looks.thin()
	var world = game.world
	var view: Viewport = game.get_viewport()
	view.msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_4X
	view.scaling_3d_scale = 0.75 if on else 1.0
	view.mesh_lod_threshold = 2.0 if on else 1.0
	RenderingServer.directional_shadow_atlas_set_size(2048 if on else 4096, true)
	world.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if on else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	# OpenGL adds a light with shadows on top of the finished colours, where the same light counts for far more
	world.sun.light_energy = 0.60 if compatible() else 1.0
	world.sun.shadow_normal_bias = 5.0 if on else 2.0      # one coarse map leaves stripes on slopes otherwise
	world.air.glow_enabled = not on
	for m in world.mirrors: m.set_shader_parameter("steps", 12 if on else 28)
	for t in world.tufts:
		t.visibility_range_end = 18.0 if on else 32.0
		t.multimesh.visible_instance_count = t.multimesh.instance_count * 2 / 5 if on else -1
	# anything in the scenery with an ink line of its own goes without it, which is a model drawn a second time; Looks.lens() still draws lines
	for m in world.find_children("*", "GeometryInstance3D", true, false):
		var paint: Material = m.material_override
		if paint == null: continue
		if on and paint.next_pass:
			paint.set_meta("ink", paint.next_pass)
			paint.next_pass = null
		elif not on and paint.has_meta("ink"):
			paint.next_pass = paint.get_meta("ink")
			paint.remove_meta("ink")

## How far you see: less in the light mode.
func sight(far: float) -> float: return far * (0.75 if light else 1.0)

func tick(dt: float) -> void:
	_doze()
	if light or chosen or game.bot or not game.started or game.paused: return
	slow = maxf(slow + (dt if Engine.get_frames_per_second() < 26.0 else -dt * 0.5), 0.0)
	if slow > 6.0:
		set_light(true)
		game.tell("The game was slow here, so it draws less now. F2 changes it back.", 6.0)

## Far figures give up their models. Those close by get theirs back at once, the others one at a time.
func _doze() -> void:
	var far: float = game.world.sight
	var patient := true
	for f in game.get_tree().get_nodes_in_group("figures"):
		var gap: float = f.global_position.distance_to(game.hero.position)
		if away.has(f):
			if gap < far * 0.8 or patient and gap < far * NEAR:
				patient = gap < far * 0.8 and patient
				_dress(f)
		elif gap > far * FAR: _strip(f)

func _strip(f: Node3D) -> void:
	var wore := []
	for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		if not m.mesh is ArrayMesh: continue
		var paint := []
		for i in m.mesh.get_surface_count(): paint.append(m.get_surface_override_material(i))
		wore.append([m, m.mesh, paint])
		m.mesh = null
	away[f] = wore

func _dress(f: Node3D) -> void:
	for w in away[f]:
		w[0].mesh = w[1]
		for i in w[2].size(): w[0].set_surface_override_material(i, w[2][i])
	away.erase(f)
