extends Node3D
## The drowned seaside town, a design for the second region: a beach, a boardwalk between sunken houses, a square of sand with a clock tower and a tram, and the lighthouse bay.
## You walk on y = 0 along -Z. The game builds it with action/seaside.gd.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
const SEA := -0.35           # the height of the water
const DOWN := -3.0           # how deep the old street lies
## Places of dry sand: x, z, half width, half depth.
const SAND := [Vector4(0, 9, 17, 11), Vector4(0, 24, 7.5, 12), Vector4(1, -34, 12.5, 7.5), Vector4(-19, -14, 5, 6), Vector4(-41, -33, 11, 8.5), Vector4(-61, -31, 10, 10), Vector4(72, -40, 12, 13), Vector4(50, -72, 10, 9), Vector4(64, -57, 4.5, 7)]
## Houses that went down to their roofs, east of the square: x, z, walls. You walk along their ridges, RIDGE above the water.
const SUNK := [[31.0, -33.0, "f7b7a0"], [40.0, -36.5, "9fd0e6"], [48.5, -32.0, "ffd58a"], [55.5, -37.0, "a9d8c4"]]
const RIDGE := 1.9
## kind, x, z, turn, lean, walls, shutters
const HOUSES := [
	["narrow", -7.0, -7.0, 1.52, 0.03, "ffd58a", "2f8f8a"], ["wide", -7.4, -13.4, 1.60, -0.02, "f7b7a0", "3f6fb0"], ["narrow", -7.1, -19.6, 1.55, 0.05, "a9d8c4", "d8573f"],
	["wide", 7.4, -8.2, -1.55, 0.03, "9fd0e6", "e88a3a"], ["narrow", 7.0, -14.8, -1.62, -0.05, "f59a86", "2f7f86"], ["narrow", 7.2, -20.4, -1.50, 0.03, "fff0cf", "3f8f5a"],
	["wide", 19.5, -28.0, -1.2, 0.07, "ffcf7a", "b8413a"], ["narrow", 20.5, -37.5, -1.75, -0.09, "b9c4ea", "d8573f"], ["narrow", -20.5, -41.5, 1.2, 0.10, "f7b7a0", "2f8f8a"], ["narrow", -16.5, -5.0, 1.3, 0.12, "9fd0e6", "e88a3a"],
	["wide", -22.0, -26.0, 1.5, -0.06, "fff0cf", "2f8f8a"], ["narrow", 17.0, -9.0, -1.4, 0.09, "a9d8c4", "b8413a"], ["narrow", 15.0, -19.5, -1.7, -0.07, "ffd58a", "3f6fb0"], ["wide", 27.0, -52.0, -0.9, 0.12, "f59a86", "2f7f86"], ["narrow", -28.0, -58.0, 0.9, -0.14, "a9d8c4", "d8573f"]]
const CLOTHS := ["f2543d", "ffc233", "3fb6a8", "fff4e0", "4a7fd0", "ff8fae"]

var parts := {}
var look := {}
var clock := 0.0
var floats: Array = []       # what bobs on the water: node, height, phase
var guardian: Node3D

func ground(x: float, z: float) -> float:
	var best := -9.0
	for s in SAND:
		var d := Vector2(maxf(absf(x - s.x) - s.z + 2.5, 0.0), maxf(absf(z - s.y) - s.w + 2.5, 0.0)).length() - 2.5
		best = maxf(best, -d - 0.7 * sin(x * 0.55 + z * 0.3) * sin(z * 0.45))
	var bed := -1.35 - 0.35 * sin(x * 0.21 + 1.0) * sin(z * 0.17) - 0.9 * smoothstep(-46.0, -64.0, z) - 0.9 * smoothstep(80.0, 96.0, absf(x)) - 0.7 * smoothstep(22.0, 28.0, x) * smoothstep(62.0, 56.0, x) * smoothstep(-50.0, -44.0, z)
	return lerpf(bed, 0.0, smoothstep(-5.0, 0.4, best))

func _ready() -> void:
	_sky()
	for file in ["seatown", "seatown_more"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_ground()
	for h in HOUSES:
		var made := put(h[0], Vector3(h[1], DOWN, h[2]), h[3], 1.0, {"": _c(h[5], WALL, {"moss": 0.0}), "_shutter": _c(h[6], WOOD)})
		for m in made: m.rotation.z = h[4]
	for m in put("tower", Vector3(-10.5, DOWN, -43.5), 0.35): m.rotation += Vector3(0.03, 0, -0.07)
	for m in put("tram", Vector3(9.4, -1.0, -37.2), 0.62): m.rotation += Vector3(0.10, 0, -0.13)
	_boards()
	_things()
	_market()
	_roofs()
	_wreck()
	_cove()
	_bunting()
	_soldiers()
	_guardian()

func _guardian() -> void:
	guardian = Monster.new()
	guardian.species = "pharnacle"
	guardian.position = Vector3(9.0, -3.0, -88.0)
	guardian.scale = Vector3.ONE * 4.6
	guardian.rotation.y = -0.18
	add_child(guardian)

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for f in floats:
		f[0].position.y = f[1] + 0.05 * sin(clock * 1.4 + f[2])
		f[0].rotation.x = 0.04 * sin(clock * 1.1 + f[2])
		f[0].rotation.z = 0.05 * sin(clock * 1.3 + f[2] * 2.0)
	if guardian: guardian.animate(dt)

func _sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("cfe6ea")
	env.fog_depth_begin = 26.0
	env.fog_depth_end = 190.0
	env.fog_density = 0.75
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 38, 0)
	sun.light_color = Color("fff4dc")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	_far_city()

func _far_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 26:                                  # the city that went under, along the horizon
		var far := MeshInstance3D.new()
		var box := BoxMesh.new()
		var tall := rng.randf_range(8, 34)
		box.size = Vector3(rng.randf_range(5, 11), tall, 4)
		far.mesh = box
		far.material_override = Looks.shader("skyline.gdshader", {"haze": Color("9fc4d2").lerp(Color("d8e4dc"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(box.size.x, tall)})
		var a := PI + (i - 13) * 0.135 + rng.randf_range(-0.05, 0.05)
		far.position = Vector3(sin(a), 0, cos(a)) * rng.randf_range(150, 185) + Vector3(0, tall * 0.40 - 2.0, -30)
		far.rotation = Vector3(0, a, rng.randf_range(-0.12, 0.12))
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		far.extra_cull_margin = 300.0      # drawn although it stands beyond what the game shows
		add_child(far)

const WALL := Color(0.62, 0.60, 0.82)
const WOOD := Color(0.54, 0.46, 0.64)
const IRON := Color(0.50, 0.48, 0.72)
func _c(tint: String, shade: Color, more := {}, ink := 1.6) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)

func _looks() -> void:
	var white := _c("fffaf0", Color(0.66, 0.66, 0.86))
	var pane := _c("3f7f98", Color(0.50, 0.56, 0.78), {"gloss": 1.0}, 0.0)
	var weed := _c("5f8f5c", Color(0.46, 0.56, 0.68), {}, 0.0)
	var clay := _c("e2703e", Color(0.58, 0.42, 0.60))
	var iron := _c("2f4256", IRON)
	var plank := _c("c69a68", Color(0.58, 0.48, 0.64))
	var post := _c("8a6448", WOOD)
	var lit := Looks.shader("glow.gdshader", {"tint": Color("ffe08a")})
	var red := _c("e8483c", Color(0.60, 0.40, 0.60), {}, 0.0)
	var brass := _c("e8b040", Color(0.64, 0.48, 0.52), {"gloss": 0.7})
	for k in ["narrow", "wide", "tower"]: look.merge({k + "_trim": white, k + "_glass": pane, k + "_roof": clay, k + "_stain": weed, k + "_rail": iron})
	look.merge({"wide_tile": _c("f6fbff", Color(0.66, 0.70, 0.90), {"gloss": 0.5}, 0.0), "wide_ink": _c("2f62c4", Color(0.50, 0.48, 0.76), {}, 0.0), "tower": _c("fbe3b4", WALL), "tower_face": _c("fffaf0", Color(0.70, 0.70, 0.86), {}, 0.0), "tower_ink": _c("2a3550", IRON, {}, 0.0), "tower_bell": brass, "tower_roof": _c("3fa08e", Color(0.44, 0.50, 0.70), {"gloss": 0.3}),
		"tram": _c("ffb52e", Color(0.66, 0.50, 0.58), {"gloss": 0.4}), "tram_top": _c("fff3d8", Color(0.66, 0.62, 0.80)), "tram_glass": pane, "tram_roof": _c("d9dfe2", Color(0.58, 0.60, 0.78)), "tram_trim": _c("3a3f55", IRON), "tram_band": _c("c8372f", Color(0.58, 0.38, 0.58), {}, 0.0), "tram_lamp": lit,
		"deck": plank, "deck_post": post, "ropes": _c("f0dcae", Color(0.64, 0.56, 0.68), {}, 1.0), "ropes_post": post, "boat_rim": white, "boat_oars": plank, "hut": _c("fffaf0", Color(0.66, 0.66, 0.86)), "hut_trim": white, "hut_door": _c("fff0cf", WALL), "parasol": _c("fffaf0", Color(0.70, 0.66, 0.84)), "parasol_band": red, "parasol_pole": white,
		"buoy": _c("e8483c", Color(0.60, 0.40, 0.60), {"gloss": 0.5}), "buoy_band": _c("fffaf0", Color(0.70, 0.68, 0.86), {}, 0.0), "buoy_lamp": lit, "buoy_top": iron, "lamp": iron, "lamp_glow": lit, "palm": _c("b98a5c", Color(0.56, 0.48, 0.64)), "palm_nuts": _c("8a5a34", WOOD), "palm_leaf": _c("5fb04a", Color(0.42, 0.54, 0.66), {}, 1.2), "rock": _c("a39a9c", Color(0.54, 0.52, 0.74), {"moss": 0.6}),
		"shell": _c("ffc8b8", Color(0.74, 0.60, 0.72)), "star": _c("ff7a4a", Color(0.68, 0.44, 0.60)), "anchor": _c("4a5870", IRON, {"moss": 0.3}), "pylon": _c("4a4f5e", Color(0.48, 0.46, 0.68), {"gloss": 0.3}), "pylon_flag": _c("7a2030", Color(0.52, 0.36, 0.56)), "pylon_ink": _c("f0dcae", Color(0.64, 0.56, 0.68), {}, 0.0), "bath": _c("fff3dc", WALL), "bath_wood": _c("7a4a3c", WOOD), "bath_roof": _c("35678c", Color(0.46, 0.46, 0.74), {"gloss": 0.3}), "bath_ridge": _c("f2ead8", Color(0.62, 0.62, 0.82)), "bath_glass": Looks.shader("glow.gdshader", {"tint": Color("ffd98a")}), "bath_cloth": red, "bath_sign": _c("fff6e4", Color(0.74, 0.62, 0.74), {}, 0.0), "bath_chim": _c("e07a5c", Color(0.60, 0.42, 0.62)), "bath_band": white, "bath_lamp": Looks.shader("glow.gdshader", {"tint": Color("ff9a5a")}), "bath_cap": iron,
		"stall_wood": plank, "stall_red": _c("f2543d", Color(0.62, 0.40, 0.60), {"gloss": 0.7}, 1.0), "stall_gold": _c("ffb52e", Color(0.68, 0.50, 0.56), {"gloss": 0.7}, 1.0), "stall_fish": _c("7fb4d8", Color(0.50, 0.54, 0.80), {"gloss": 0.9}, 1.0), "stall": _c("fffaf0", Color(0.70, 0.66, 0.84)),
		"ferry": _c("f7f4ec", Color(0.62, 0.62, 0.84)), "ferry_band": _c("2a5f9e", Color(0.46, 0.44, 0.74), {}, 0.0), "ferry_rust": _c("b5603a", Color(0.58, 0.42, 0.58), {}, 0.0), "ferry_cabin": _c("fff0cf", WALL), "ferry_glass": pane, "ferry_trim": _c("8a5a40", WOOD), "ferry_funnel": _c("e8483c", Color(0.60, 0.40, 0.60)), "ferry_top": _c("2f3a55", IRON, {}, 0.0), "ferry_mast": iron, "ferry_ring": red,
		"tent": _c("7d8468", Color(0.50, 0.50, 0.68)), "tent_band": _c("7a2030", Color(0.52, 0.36, 0.56), {}, 0.0), "tent_pole": post, "crate": _c("8a7a58", Color(0.54, 0.48, 0.64)), "banner": _c("7a2030", Color(0.52, 0.36, 0.56)), "banner_pole": iron, "banner_ink": _c("f0dcae", Color(0.64, 0.56, 0.68), {}, 0.0),
		"arch": _c("b9a59c", Color(0.54, 0.50, 0.76), {"moss": 0.5}, 2.2), "spire": _c("b9a59c", Color(0.54, 0.50, 0.76), {"moss": 0.5}, 2.2), "coral": _c("ff7f8a", Color(0.70, 0.44, 0.68)), "link": _c("5a5f6e", Color(0.48, 0.46, 0.68), {"gloss": 0.5})}, true)

## Puts every part of a thing in its place. more: other colours for some of its parts.
func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := []
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = more.get(n.trim_prefix(what), look.get(n))
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		add_child(m)
		made.append(m)
	return made

func _afloat(what: String, x: float, z: float, turn: float, lift: float, size := 1.0, more := {}) -> void:
	for m in put(what, Vector3(x, SEA + lift, z), turn, size, more): floats.append([m, SEA + lift, x + z])

func _ground() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 236; var nz := 160; var step := 0.85
	for j in nz + 1:
		for i in nx + 1:
			var x := (i - nx / 2.0) * step; var z := 26.0 - j * step
			var e := 0.2
			st.set_normal(Vector3(ground(x - e, z) - ground(x + e, z), 2.0 * e, ground(x, z - e) - ground(x, z + e)).normalized())
			st.add_vertex(Vector3(x, ground(x, z), z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]: st.add_index(k)
	var bed := MeshInstance3D.new()
	bed.mesh = st.commit()
	bed.material_override = Looks.shader("sand.gdshader", {"sea": SEA})
	(bed.material_override as ShaderMaterial).render_priority = 0
	add_child(bed)
	var sea := MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.mesh.size = Vector2(700, 700)
	sea.position = Vector3(0, SEA, -60)
	sea.material_override = Looks.shader("sea.gdshader")
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)

## A run of boardwalk from one place to another; ropes: on some of its length.
func _run(a: Vector2, b: Vector2, ropes := true, wide := 1.0) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 3.0))
	var turn := atan2(b.x - a.x, b.y - a.y)
	for i in n:
		var c := a.lerp(b, (i + 0.5) / n)
		var made := put("deck", Vector3(c.x, 0.05, c.y), turn)
		if ropes: made += put("ropes", Vector3(c.x, 0.05, c.y), turn)
		for m in made: m.scale = Vector3(wide, 1.0, a.distance_to(b) / n / 3.0)

func _boards() -> void:
	_run(Vector2(0, -0.5), Vector2(0, -27.5))
	_run(Vector2(-1.6, -10.4), Vector2(-4.2, -10.4), false, 0.7)
	_run(Vector2(1.6, -17.6), Vector2(4.4, -17.6), false, 0.7)
	_run(Vector2(2.0, -40.0), Vector2(3.4, -58.0))
	_run(Vector2(-1.8, -59.4), Vector2(9.0, -60.2), false, 1.0)
	_run(Vector2(-1.8, -62.6), Vector2(9.2, -63.4), false, 1.0)
	_run(Vector2(-12.6, -14.0), Vector2(-15.4, -14.0), false, 0.7)

func _things() -> void:
	for p in [[-12.0, 6.5, 0.4, 1.0], [-14.5, 12.0, 2.0, 1.15], [12.4, 4.6, 3.3, 1.05], [14.6, 11.0, 4.3, 0.95], [-10.0, -31.0, 1.0, 1.1], [12.0, -31.0, 3.6, 1.0], [-19.5, -13.5, 0.0, 1.05], [-21.5, -17.0, 4.0, 0.9], [-7.6, -37.5, 5.4, 0.85]]: put("palm", Vector3(p[0], ground(p[0], p[1]), p[1]), p[2], p[3])
	for p in [[-9.4, 3.2, 0.5, "4aa8d8"], [-6.6, 2.2, 0.35, "ff7a5c"], [9.6, 1.8, -0.4, "3fb68a"], [8.8, -29.8, -2.3, "f2a53d"]]: put("hut", Vector3(p[0], ground(p[0], p[1]), p[1]), p[2], 1.05, {"_band": _c(p[3], WALL, {}, 0.0)})
	for p in [[5.4, 6.4, 0.3], [-4.8, 8.2, 1.2], [-4.6, -31.4, 0.7]]: put("parasol", Vector3(p[0], ground(p[0], p[1]), p[1]), p[2], 1.05)
	for p in [[-4.5, -5.0, 0.3, "3f8fc8"], [3.9, -24.6, 2.5, "f2543d"], [-8.0, -50.0, 1.1, "ffc233"], [7.0, -52.0, 0.2, "3fb6a8"], [11.4, -62.0, 1.3, "f59a86"], [-11.6, -29.4, 0.6, "fff4e0"]]: _afloat("boat", p[0], p[1], p[2], -0.16, 1.0, {"": _c(p[3], WALL)})
	for m in put("boat", Vector3(6.6, 0.05, 3.4), 0.9, 1.0, {"": _c("ffc233", WALL)}): m.rotation.z = 0.16
	for p in [[-4.4, -47.0], [9.4, -49.0], [-2.6, -72.0], [19.0, -66.0]]: _afloat("buoy", p[0], p[1], p[0], 0.0, 1.1)
	for p in [[-2.1, -3.0, 1.57], [2.1, -12.5, -1.57], [-2.1, -23.4, 1.57], [4.0, -46.0, -1.45], [1.0, -52.0, 1.6]]: put("lamp", Vector3(p[0], -0.3, p[1]), p[2], 0.95)
	for p in [[-13.6, 1.0, 0.4, 1.2], [15.6, 2.0, 2.0, 1.4], [13.6, -39.4, 1.0, 1.1], [-12.6, -36.0, 3.0, 1.3], [-9.0, -55.0, 0.0, 1.8], [16.0, -57.0, 2.0, 2.2], [-20.0, -70.0, 1.0, 3.2], [30.0, -78.0, 0.5, 3.6], [-24.0, -9.4, 0.5, 1.4], [5.4, -4.6, 0.2, 0.9]]: put("rock", Vector3(p[0], maxf(ground(p[0], p[1]), -1.2), p[1]), p[2], p[3])
	for p in [[2.6, 6.0, 0.4], [-2.6, 9.6, 2.0], [3.4, 11.5, 1.0], [-3.0, -33.0, 0.0], [5.2, -30.6, 1.4]]: put("shell", Vector3(p[0], ground(p[0], p[1]) + 0.01, p[1]), p[2], 0.8)
	for p in [[-1.9, 5.6, 0.4], [4.2, 8.8, 1.0], [2.6, -36.4, 0.2]]: put("star", Vector3(p[0], ground(p[0], p[1]) + 0.03, p[1]), p[2], 0.8)
	for m in put("anchor", Vector3(-5.6, -0.35, -38.6), 0.7, 1.15): m.rotation.z = 0.28

func _on(what: String, x: float, z: float, turn: float, size := 1.0, more := {}) -> Array: return put(what, Vector3(x, ground(x, z), z), turn, size, more)

## A sloping run of planks between two places at any height.
func _ramp(a: Vector3, b: Vector3, wide := 0.7, ropes := true) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 3.0))
	for i in n:
		var c := a.lerp(b, (i + 0.5) / n)
		for m in put("deck", c, 0.0) + (put("ropes", c, 0.0) if ropes else []):
			m.basis = Basis.looking_at(a - b)
			m.scale = Vector3(wide, 1.0, a.distance_to(b) / n / 3.0)

## West of the square: a market on its own bank, and the bathhouse at the end of it.
func _market() -> void:
	_run(Vector2(-11.0, -33.0), Vector2(-31.5, -33.0))
	_run(Vector2(-19.0, -20.0), Vector2(-19.0, -31.6), true, 0.8)
	_run(Vector2(-50.0, -32.0), Vector2(-53.5, -32.0), true, 1.2)
	var i := 0
	for p in [[-35.5, -28.6, 0.10, "e8483c"], [-40.0, -28.2, -0.06, "2f9c94"], [-44.6, -28.8, 0.12, "ffb52e"], [-37.5, -38.0, 3.05, "4a7fd0"], [-42.5, -38.3, 3.2, "e8483c"]]:
		_on("stall", p[0], p[1], p[2], 1.0, {"_band": _c(p[3], Color(0.60, 0.44, 0.64), {}, 0.0)})
	for h in [["narrow", -37.0, -20.0, 0.05, 0.03, "a9d8c4", "d8573f"], ["wide", -43.8, -19.5, -0.04, -0.03, "f7b7a0", "3f6fb0"], ["narrow", -50.0, -20.5, 0.10, 0.04, "ffd58a", "2f8f8a"], ["wide", -38.0, -47.0, PI, 0.03, "9fd0e6", "e88a3a"], ["narrow", -45.2, -47.5, PI + 0.1, -0.05, "fff0cf", "3f8f5a"], ["narrow", -29.0, -46.0, 2.6, 0.08, "f59a86", "2f7f86"]]:
		for m in put(h[0], Vector3(h[1], DOWN, h[2]), h[3], 1.0, {"": _c(h[5], WALL, {"moss": 0.0}), "_shutter": _c(h[6], WOOD)}): m.rotation.z = h[4]
	_on("bath", -62.5, -31.5, PI / 2 - 0.06, 1.12)
	for p in [[-54.5, -24.6, 0.4, 1.1], [-55.6, -39.4, 2.0, 1.0], [-68.0, -23.0, 3.0, 1.2], [-33.0, -38.5, 4.0, 0.9], [-47.8, -37.4, 1.0, 1.0]]: _on("palm", p[0], p[1], p[2], p[3])
	for p in [[-31.0, -30.8, 1.57], [-40.0, -34.6, 0.2], [-52.0, -30.2, 0.0]]: put("lamp", Vector3(p[0], -0.1, p[1]), p[2], 0.95)
	for p in [[-54.5, -27.0, 1.8], [-54.8, -36.6, 1.4], [-70.0, -40.0, 2.4]]: _on("rock", p[0], p[1], p[2], p[2])
	for p in [[-26.0, -30.4, 1.3, "ffc233"], [-24.0, -36.0, 1.8, "3fb6a8"], [-46.0, -43.0, 1.4, "f2543d"]]: _afloat("boat", p[0], p[1], p[2], -0.16, 1.0, {"": _c(p[3], WALL)})

## East of the square: up a ramp and along the ridges of houses that went under.
func _roofs() -> void:
	_run(Vector2(13.0, -33.6), Vector2(23.0, -33.0))
	var last := Vector3(23.0, 0.05, -33.0)
	for k in SUNK.size():
		var h: Array = SUNK[k]
		var turn: float = PI / 2 + [0.05, -0.10, 0.12, 0.0][k]
		for m in put("narrow", Vector3(h[0], RIDGE - 10.62, h[1]), turn, 1.0, {"": _c(h[2], WALL, {"moss": 0.0})}): m.rotation.z = [0.02, -0.03, 0.03, -0.02][k]
		var along := Vector3(sin(turn), 0, cos(turn)) * 2.1
		var mid := Vector3(h[0], RIDGE + 0.12, h[1])
		_ramp(last, mid - along)
		_ramp(mid - along, mid + along, 0.8)
		last = mid + along
	_ramp(last, Vector3(62.5, 0.06, -39.0))
	put("lamp", Vector3(40.0, RIDGE - 0.4, -34.9), 3.1, 0.7)
	_on("hut", 24.4, -31.0, -1.2, 1.0, {"_band": _c("ff7a5c", WALL, {}, 0.0)}) if ground(24.4, -31.0) > SEA else null

## A ferry thrown onto a bank, where the soldiers have made their camp.
func _wreck() -> void:
	for m in put("ferry", Vector3(75.0, -0.9, -44.0), -0.55, 1.15): m.rotation += Vector3(-0.05, 0, 0.13)
	for p in [[66.5, -33.6, 0.5], [71.6, -31.2, 0.1], [77.4, -32.0, -0.4]]: _on("tent", p[0], p[1], p[2], 1.0)
	for p in [[64.0, -37.0, 1.35], [64.4, -41.6, 1.6]]: _on("banner", p[0], p[1], p[2] - 3.0, 1.0)
	for p in [[69.0, -34.4, 0.2, 0.0], [70.0, -34.8, 0.6, 0.0], [69.4, -34.5, 0.9, 0.95], [74.8, -34.6, 0.1, 0.0], [67.0, -42.6, 0.4, 0.0], [67.6, -43.6, 1.0, 0.0]]: put("crate", Vector3(p[0], ground(p[0], p[1]) + p[3], p[1]), p[2])
	for p in [[62.0, -31.0, 0.5], [82.0, -36.0, 1.0]]: put("pylon", Vector3(p[0], -2.6, p[1]), p[2], 1.0)
	for p in [[80.0, -30.0, 1.7], [82.0, -50.0, 2.6], [61.5, -46.5, 1.4]]: _on("rock", p[0], p[1], p[2], p[2])

## Behind the wreck a sandbar leads through an arch into a ring of rocks.
func _cove() -> void:
	_on("arch", 58.6, -67.0, PI / 2 + 0.45, 0.85)
	for p in [[61.0, -74.5, 0.3, 1.1], [57.5, -81.0, 1.0, 1.35], [50.0, -84.0, 2.0, 1.2], [42.5, -81.0, 3.0, 1.5], [38.0, -74.0, 4.0, 1.25], [39.0, -66.0, 5.0, 1.4], [45.0, -60.5, 0.6, 1.1], [52.5, -59.5, 1.7, 1.25]]: put("spire", Vector3(p[0], -0.6, p[1]), p[2], p[3])
	for p in [[44.0, -66.0, 0.2, 1.1, "ff7f8a"], [55.0, -77.6, 1.4, 1.3, "ffb04a"], [45.6, -78.0, 2.0, 1.2, "b58af0"], [56.6, -72.6, 2.6, 0.8, "ff7f8a"]]: _on("coral", p[0], p[1], p[2], p[3], {"": _c(p[4], Color(0.66, 0.46, 0.72))})
	for p in [[48.0, -68.0, 0.4], [52.4, -75.0, 2.0], [54.0, -69.6, 1.0]]: _on("shell", p[0], p[1], p[2], 1.3)
	_on("palm", 47.0, -79.0, 2.4, 0.9)

## Strings of little flags from house to house.
func _bunting() -> void:
	for s in [[Vector3(-4.4, 4.7, -7.0), Vector3(4.6, 4.1, -8.6)], [Vector3(-4.7, 4.2, -13.0), Vector3(4.5, 4.7, -14.8)], [Vector3(-4.6, 4.8, -19.6), Vector3(4.6, 4.7, -20.6)], [Vector3(4.6, 4.7, -20.8), Vector3(-7.6, 5.8, -41.6)], [Vector3(-36.4, 4.4, -22.6), Vector3(-37.6, 4.4, -44.2)], [Vector3(-43.6, 4.6, -22.2), Vector3(-45.0, 4.4, -45.0)]]:
		var a: Vector3 = s[0]; var b: Vector3 = s[1]
		var n := int(a.distance_to(b) / 0.52)
		var line := ImmediateMesh.new()
		var flags := []
		for k in CLOTHS.size(): flags.append(SurfaceTool.new()); flags[k].begin(Mesh.PRIMITIVE_TRIANGLES)
		var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 0.9 * 4.0 * t * (1.0 - t), 0)
		line.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in n * 2 + 1:
			var p: Vector3 = at.call(i / (n * 2.0))
			line.surface_add_vertex(p + Vector3(0, 0.012, 0)); line.surface_add_vertex(p - Vector3(0, 0.012, 0))
		line.surface_end()
		var side := (b - a).normalized()
		var out := side.cross(Vector3.UP).normalized()
		for i in n:
			var p: Vector3 = at.call((i + 0.5) / n)
			var st: SurfaceTool = flags[i % CLOTHS.size()]
			for v in [[p - side * 0.18, Vector2(0, 0)], [p + side * 0.18, Vector2(1, 0)], [p - Vector3(0, 0.44, 0), Vector2(0.5, 1)]]:
				st.set_normal(out); st.set_uv(v[1]); st.add_vertex(v[0])
		var rope := MeshInstance3D.new()
		rope.mesh = line
		rope.material_override = _c("4a3f55", WOOD, {}, 0.0)
		add_child(rope)
		for k in CLOTHS.size():
			if k >= n: continue
			var m := MeshInstance3D.new()
			m.mesh = flags[k].commit()
			m.material_override = _c(CLOTHS[k], Color(0.70, 0.64, 0.80), {"cloth": 0.10}, 0.0)
			add_child(m)

## The soldiers' posts in the bay, and the chains that hold the guardian there.
func _soldiers() -> void:
	for s in [[Vector3(-6.0, -1.0, -74.0), Vector3(1.4, 1.0, -86.0)], [Vector3(24.0, -1.0, -74.0), Vector3(17.0, 1.0, -86.0)]]:
		put("pylon", s[0], atan2(s[1].x - s[0].x, s[1].z - s[0].z), 1.25)
		var a: Vector3 = s[0] + Vector3(0, 7.6, 0)
		var n := int(a.distance_to(s[1]) / 0.98)
		for i in n:
			var t := (i + 0.5) / n
			var p := a.lerp(s[1], t) - Vector3(0, 1.2 * 4.0 * t * (1.0 - t), 0)
			var q := a.lerp(s[1], t + 0.02) - Vector3(0, 1.2 * 4.0 * (t + 0.02) * (0.98 - t), 0)
			for m in put("link", p, 0.0, 1.5):
				m.basis = Basis.looking_at(q - p)
				m.rotate_object_local(Vector3(0, 0, 1), PI / 2 if i % 2 else 0.0)
				m.scale = Vector3.ONE * 1.5
