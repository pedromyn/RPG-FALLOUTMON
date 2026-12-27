extends Node3D
## The brink, behind the Source: where the last fight before each ending is (last.gd). A floor without an end and a sky, in a mood for each of them, with a few broken things round it. It lies where the open field does and stands in for it while the fight lasts, see world.walker.

const Looks := preload("res://showcase/looks.gd")
const Field := preload("res://action/field.gd")
const Arena := preload("res://action/arena.gd")
const WIDE := 38.0           # how far you can walk from the middle
const SIGHT := 1500.0
## sun: how it stands and its colour. fog: colour, where it begins and where it ends.
const MOODS := {
	"dawn": {"number": 0, "sun": [Vector3(-38, -28, 0), Color("fff0dc"), 1.0], "fog": [Color("a88cb8"), 200.0, 1500.0], "stones": ["e8bc62", "7a5ac0"]},
	"grief": {"number": 1, "sun": [Vector3(-44, 32, 0), Color("e6e2ea"), 0.95], "fog": [Color("6a6470"), 90.0, 700.0], "stones": ["6e6a74", "4a4450"]},
	"dusk": {"number": 2, "sun": [Vector3(-34, 40, 0), Color("ffdcc8"), 1.0], "fog": [Color("e8b0a0"), 300.0, 2600.0], "stones": ["55505e", "8a6a52"]},
	# the places of the two stories beside the journey (pocket.gd)
	"blank": {"number": 3, "sun": [Vector3(-46, 30, 0), Color("fffaf0"), 0.95], "fog": [Color("e8e6e4"), 80.0, 600.0], "stones": ["e6e2dc", "c9c6cc"], "posts": true},
	"throne": {"number": 4, "sun": [Vector3(-34, -36, 0), Color("fff0d0"), 1.0], "fog": [Color("2a2448"), 300.0, 2600.0], "stones": ["8d8791", "6e2a34"], "none": true},
	"garden": {"number": 5, "sun": [Vector3(-42, 34, 0), Color("fff6dc"), 1.0], "fog": [Color("cfe4ff"), 160.0, 1200.0], "stones": ["fdfaf2", "f0cf86"]},
	"door": {"number": 6, "sun": [Vector3(-40, -30, 0), Color("f0fffa"), 1.0], "fog": [Color("2c5668"), 240.0, 1800.0], "stones": ["d8f2ea", "5a88a0"]},
	"unwritten": {"number": 7, "sun": [Vector3(-36, 34, 0), Color("ffe6da"), 1.0], "fog": [Color("d88c9c"), 260.0, 2200.0], "stones": ["fff0dc", "b8506a"]},
	"bones": {"number": 8, "sun": [Vector3(-32, -34, 0), Color("ffd8c4"), 1.0], "fog": [Color("4c1a28"), 110.0, 900.0], "stones": ["e8dcc8", "b8a48e"], "posts": true},
	"dark": {"number": 9, "sun": [Vector3(-40, 28, 0), Color("cfd0ff"), 0.95], "fog": [Color("1c1834"), 160.0, 1400.0], "stones": ["3a3850", "55506e"], "posts": true},
	"magic": {"number": 10, "sun": [Vector3(-38, -26, 0), Color("ece6ff"), 1.0], "fog": [Color("2c2352"), 260.0, 2000.0], "stones": ["7a68c0", "3c3264"], "posts": true}}

var mood := "dawn"
var env: Environment
var floor_: ShaderMaterial

func build(world) -> void:
	var m: Dictionary = MOODS[mood]
	position = Field.HERE
	world.field.stage = self
	world.field.lanes[0].w = WIDE
	world.add_child(self)
	env = world.air.duplicate()
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("brink_sky.gdshader", {"mood": m.number})
	env.background_mode = Environment.BG_SKY
	env.fog_light_color = m.fog[0]
	env.fog_sky_affect = 0.0
	floor_ = Looks.shader("brink_ground.gdshader", {"mood": m.number, "middle": Field.HERE})
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2.ONE * SIGHT * 2.2
	if mood == "throne":                                   # a planet, and a small one
		ground.mesh.size = Vector2.ONE * 280.0
		ground.mesh.subdivide_width = 56
		ground.mesh.subdivide_depth = 56
	ground.material_override = floor_
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)
	Arena._edge(self, position, WIDE)
	_ruins(m)

func close(world) -> void:
	world.field.stage = null
	world.field.lanes[0].w = Field.WIDE
	queue_free()

## The air of it. Called instead of what the field would do.
func look(world) -> void:
	var m: Dictionary = MOODS[mood]
	world.home.environment = env
	env.glow_enabled = not world.trim.light
	world.sun.rotation_degrees = m.sun[0]
	world.sun.light_color = m.sun[1]
	world.sun.light_energy = m.sun[2] * (0.6 if world.trim.compatible() else 1.0)
	world.sun.directional_shadow_max_distance = 40.0 if world.trim.light else 80.0
	world.sight = world.trim.sight(SIGHT)
	env.fog_depth_begin = m.fog[1]
	env.fog_depth_end = m.fog[2]
	world._mist(env)

## What stood here once: pieces of rings and of floors, half sunk, all in two meshes.
func _ruins(m: Dictionary) -> void:
	if m.has("none"): return
	var posts: bool = mood == "grief" or m.has("posts")
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for k in 2:
		var at: Array[Transform3D] = []
		for i in 30 if posts else 11:
			var a := rng.randf() * TAU
			if absf(wrapf(a - PI, -PI, PI)) < 0.55: continue                       # the giant stands there
			var r := rng.randf_range(WIDE + 8.0, WIDE + 70.0)
			var p := Vector3(sin(a) * r, 0, cos(a) * r)
			if posts:                                                    # posts that stand like people who wait
				at.append(Transform3D(Basis.from_euler(Vector3(rng.randfn(0, 0.12), rng.randf() * TAU, rng.randfn(0, 0.12))) * Basis.from_scale(Vector3(0.5, rng.randf_range(2.0, 9.0), 0.5)), p))
			else:                                                                  # an arc of a ring, in short pieces
				var big := rng.randf_range(5.0, 17.0)
				var on := Basis.from_euler(Vector3(rng.randfn(0, 0.35), rng.randf() * TAU, rng.randfn(0, 0.2)))
				var from := rng.randf_range(-1.7, -0.3)
				var many := rng.randi_range(9, 20)
				for j in many:
					var t := from + j * 0.16
					at.append(Transform3D(on * Basis(Vector3.BACK, -t) * Basis.from_scale(Vector3(big * 0.168, big * 0.10, big * 0.10)), p + on * Vector3(sin(t), cos(t) - 0.35, 0) * big))
		var g := MultiMeshInstance3D.new()
		g.multimesh = MultiMesh.new()
		g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		g.multimesh.mesh = BoxMesh.new()
		g.multimesh.instance_count = at.size()
		for i in at.size(): g.multimesh.set_instance_transform(i, at[i])
		g.material_override = Looks.toon({"tint": Color(m.stones[k]), "shade": Color(0.56, 0.48, 0.74), "rim": 0.0}, false)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
