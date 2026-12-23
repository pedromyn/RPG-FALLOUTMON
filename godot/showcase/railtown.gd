extends Node3D
## The mountain railway town, a design for the region after the seaside: a valley station and three terraces stacked up a cliff, beside a gorge.
## Every place you can walk has one height, `ground(x, z)`, except the bridges over the gorge. You arrive by tram at the bottom. The game builds on it in action/railway.gd.
##   y = 0   valley platform     y = 7   carriage street     y = 15  station square and viaduct     y = 25  the turntable and its old engine

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
const WALL := Color(0.64, 0.58, 0.78)
const WOOD := Color(0.56, 0.46, 0.62)
const IRON := Color(0.52, 0.48, 0.70)
const RED := Color(0.62, 0.42, 0.58)
const LEVELS := [0.0, 7.0, 15.0, 25.0]
const BED := -20.0            # the river at the bottom of the gorge
const LINE := -27.5           # z of the railway across the square and the viaduct
const TURNTABLE := Vector3(9, 25, -63)
## Stairs: low corner x, z and high corner x, z of the place they fill, the way they climb (+-1 along x, 2 for along -z), from level, to level, how much is landing.
const STAIRS := [[-16.0, 0.0, 2.2, 4.9, 1, 0, 1, 4.2], [7.0, -21.0, 26.0, -15.6, -1, 1, 2, 4.0], [-2.3, -54.0, 2.3, -36.0, 2, 2, 3, 0.0]]
## what, x, level, z, turn, walls, roof
const HOUSES := [["chalet", 2.6, 1, -16.6, 0.0, "f3dcb8", "4f7f86"], ["chalet", -16.5, 2, -41.0, 0.12, "f0c9a0", "8a4a44"], ["chalet", -8.6, 2, -42.2, -0.04, "e6e0cc", "4f7f86"], ["chalet", 28.6, 2, -41.5, -0.08, "f2d2a8", "5a5f8c"], ["chalet", 36.5, 2, -39.5, -0.25, "e8d8c0", "8a4a44"],
	["chalet", 30.0, 2, -18.4, 0.0, "f3dcb8", "8a4a44"], ["chalet", 12.5, 0, 3.7, 0.0, "e8d8c0", "5a5f8c"], ["chalet", 23.0, 0, 3.9, 0.05, "f0c9a0", "4f7f86"], ["chalet", 27.0, 3, -67.0, -0.35, "e6e0cc", "8a4a44"], ["chalet", -13.0, 3, -69.0, 0.35, "f2d2a8", "4f7f86"]]
## Carriages to live in: x, height above level 0, z, turn, body, panel.
const COACHES := [[-16.4, 7.0, -4.2, 0.0, "f4e2bc", "b8413a"], [11.2, 7.0, -4.2, 0.0, "f4e2bc", "2f7f78"], [20.9, 7.0, -4.2, 0.0, "f0d8a8", "3f5f9c"], [-15.4, 11.06, -4.4, 0.06, "f4e2bc", "d88a34"], [21.6, 11.06, -4.0, -0.05, "f4e2bc", "8a4a7c"],
	[-17.0, 7.0, -14.8, 0.0, "f0d8a8", "3f7f5a"], [-7.2, 7.0, -14.6, 0.0, "f4e2bc", "c8643a"], [34.6, 7.0, -13.9, 0.0, "f4e2bc", "b8413a"], [32.6, 7.0, -1.2, PI / 2, "f0d8a8", "2f7f78"], [-17.0, 15.0, -22.6, 0.0, "f4e2bc", "3f5f9c"]]
const MAPLES := [[-20.5, 9.0, 1.2, 0], [5.5, 5.4, 1.0, 1], [31.0, 6.4, 1.1, 2], [4.4, -11.6, 1.05, 0], [27.0, -10.6, 0.9, 1], [-21.4, -18.0, 0.95, 2], [-12.4, -33.8, 1.3, 0], [33.4, -33.6, 1.15, 2], [-20.8, -36.0, 1.1, 1], [23.8, -22.8, 0.9, 0], [5.4, -44.2, 1.0, 2], [-9.0, -58.0, 1.2, 0], [20.4, -54.0, 1.1, 1], [-50.0, -5.6, 1.1, 0], [-52.0, -14.0, 0.9, 2], [-50.6, -20.6, 1.0, 1], [38.0, -57.0, 1.0, 0], [-4.8, -76.0, 1.4, 2], [24.0, -76.5, 1.5, 0], [35.0, 16.8, 1.2, 1], [-6.0, 18.0, 1.3, 0], [9.0, 19.0, 1.0, 2]]
const LAMPS := [[-18.4, 6.0, 1.4], [4.6, 7.8, 0.0], [17.8, 7.8, 0.0], [-2.6, -6.6, 1.57], [6.0, -12.4, 0.0], [16.0, -7.0, 3.1], [-12.0, -12.2, 0.0], [27.4, -7.0, 3.1], [-3.2, -23.4, 0.0], [4.2, -24.2, 0.0], [-6.4, -35.2, 0.4], [4.0, -35.0, -0.4], [25.4, -31.4, 3.1], [-3.8, -56.0, 1.57], [3.8, -56.0, -1.57], [17.4, -58.0, -1.0], [-48.4, -10.0, 1.57]]
const LEAF := ["e2502c", "f2942e", "f6c244"]

var grain := 0.6              # how fine the ground is
var parts := {}
var look := {}
var clock := 0.0
var cabins: Array = []        # cable cars: node, its way as points, where on it, speed
var smoke: Array = []
var people: Array = []
var beams := {}
var boxes := {}

func edge(level: int, x: float) -> float:
	match level:
		1: return 1.2 * sin(x * 0.16 + 1.0)
		2: return -20.0 + 1.3 * sin(x * 0.13 + 2.2)
	return -46.0 + 1.5 * sin(x * 0.11 + 0.5)
func bank(z: float) -> float: return 1.2 * sin(z * 0.13) + 0.6 * sin(z * 0.31 + 1.0)      # how the sides of the gorge wander

func ground(x: float, z: float) -> float:
	for s in STAIRS:
		if x < s[0] or x > s[2] or z < s[1] or z > s[3]: continue
		var way: float = [0.0, (x - s[0]), -z + s[3], (s[2] - x)][s[4]]
		var long: float = (s[3] - s[1] if s[4] == 2 else s[2] - s[0]) - s[7]
		return lerpf(LEVELS[s[5]], LEVELS[s[6]], clampf(way / long, 0.0, 1.0))
	var here := 0.0
	for i in [1, 2, 3]: here += (LEVELS[i] - LEVELS[i - 1]) * smoothstep(0.7, -0.7, z - edge(i, x))
	var rough := 2.2 * sin(x * 0.21 + z * 0.13) + 1.6 * sin(x * 0.11 - z * 0.23 + 2.0)
	here += (48.0 + 5.0 * rough) * smoothstep(-77.0, -132.0, z)
	here -= 15.0 * smoothstep(22.0, 58.0, z)
	here += (34.0 + 3.0 * rough) * smoothstep(43.5, 66.0, x) * smoothstep(60.0, 10.0, z)
	var west := 7.0 + 8.0 * smoothstep(-16.4, -17.8, z) + 9.0 * smoothstep(-37.3, -38.7, z) - 26.0 * smoothstep(4.0, 16.0, z)
	west += (30.0 + 4.0 * rough) * smoothstep(-60.0, -84.0, x) + (40.0 + 4.0 * rough) * smoothstep(-62.0, -110.0, z)
	here = lerpf(here, west, smoothstep(-33.5, -34.5, x))
	var bed := lerpf(BED - 0.6, 23.2, smoothstep(-50.6, -52.0, z)) + (30.0 + 4.0 * rough) * smoothstep(-80.0, -120.0, z)
	return lerpf(here, bed, smoothstep(-23.6, -25.0, x + bank(z)) * smoothstep(-45.6, -44.2, x + bank(z + 20.0)))

func _ready() -> void:
	_sky()
	for file in ["railtown", "seatown", "props"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_ground()
	_cliffs()
	_stairs()
	_railway()
	_homes()
	_square()
	_summit()
	_guardian()
	_gorge()
	_cables()
	_trees()
	for tint in beams: _beams(tint)
	for tint in boxes: _boxes(tint)

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for c in cabins:
		var t: float = pingpong(c[2] + clock * c[3], 1.0) * (c[1].size() - 1)
		var i: int = mini(int(t), c[1].size() - 2)
		c[0].position = c[1][i].lerp(c[1][i + 1], t - i)
		c[0].rotation.x = 0.03 * sin(clock * 1.1 + c[2] * 9.0)
	for s in smoke:
		var t: float = fposmod(clock * 0.16 + s[2], 1.0)
		s[0].position = s[1] + Vector3(1.6 * t * t + 0.2 * sin(t * 9.0), 3.6 * t, -0.5 * t)
		s[0].scale = Vector3.ONE * s[3] * (0.25 + 0.95 * t) * smoothstep(1.0, 0.75, t)
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("rail_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.40
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("f0dccb")
	env.fog_depth_begin = 40.0
	env.fog_depth_end = 230.0
	env.fog_density = 0.72
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -38, 0)
	sun.light_color = Color("ffeacb")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _c(tint: String, shade: Color, more := {}, ink := 1.6) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)

func _looks() -> void:
	var lit := Looks.shader("glow.gdshader", {"tint": Color("ffd68a"), "power": 1.2})
	var warm := Looks.shader("glow.gdshader", {"tint": Color("f6bf72"), "power": 1.0})
	var iron := _c("3a4256", IRON, {"gloss": 0.3})
	var dark := _c("4a3438", WOOD)
	var timber := _c("6e4638", WOOD)
	var plank := _c("a8744c", WOOD)
	var stone := _c("b3a7a4", Color(0.58, 0.52, 0.70), {"moss": 0.35})
	var pale := _c("d8ccbc", Color(0.62, 0.56, 0.72), {"moss": 0.25})
	var cream := _c("fff3dc", Color(0.68, 0.62, 0.80))
	var gold := _c("eab04a", Color(0.68, 0.50, 0.54), {"gloss": 0.7})
	var red := _c("c8402f", RED)
	var ink := _c("2c2838", IRON, {}, 0.0)
	var slate := _c("5a7f86", Color(0.48, 0.48, 0.70))
	var rock := _c("a49698", Color(0.56, 0.50, 0.70), {"moss": 0.55}, 2.0)
	look = {"coach_line": _c("eab04a", Color(0.68, 0.50, 0.54), {}, 0.0), "coach_trim": timber, "coach_glass": warm, "coach_door": timber, "coach_roof": _c("6a6f80", Color(0.52, 0.50, 0.70), {"moss": 0.5}), "coach_vent": cream, "coach_iron": iron,
		"engine": _c("2f5f58", Color(0.44, 0.46, 0.68), {"gloss": 0.5}), "engine_gold": gold, "engine_iron": iron, "engine_wheel": red, "engine_rod": _c("b9bccb", IRON, {"gloss": 0.8}), "engine_coal": _c("2c2a36", IRON), "engine_lamp": lit, "engine_glass": warm, "engine_rope": _c("f0d8a0", Color(0.68, 0.56, 0.64)), "engine_paper": cream,
		"station": _c("f6e3c0", WALL), "station_stone": stone, "station_wood": timber, "station_trim": cream, "station_glass": warm, "station_bar": dark, "station_roof": _c("b8513c", RED), "station_ridge": gold, "station_face": _c("fffaf0", Color(0.72, 0.68, 0.84), {}, 0.0), "station_ink": ink, "shelter": iron, "shelter_roof": slate, "shelter_trim": cream,
		"chalet_stone": stone, "chalet_door": plank, "chalet_wood": timber, "chalet_rail": plank, "chalet_glass": warm, "chalet_bar": timber, "chalet_ridge": dark, "sigbox": _c("c8583c", RED), "sigbox_glass": warm, "sigbox_trim": cream, "sigbox_wood": timber, "sigbox_brace": timber, "sigbox_roof": slate,
		"siggate": red, "siggate_top": _c("2f2c3c", IRON), "siggate_foot": _c("2f2c3c", IRON), "siggate_arm": _c("e8543a", RED), "siggate_stripe": cream, "siggate_lamp": Looks.shader("glow.gdshader", {"tint": Color("7af0a8"), "power": 1.2}), "siggate_rope": _c("f0d8a0", Color(0.68, 0.56, 0.64)),
		"viaduct": stone, "viaduct_trim": pale, "portal": stone, "portal_trim": pale, "portal_in": _c("4a4254", Color(0.40, 0.38, 0.56), {}, 0.0), "portal_dark": Looks.shader("glow.gdshader", {"tint": Color("1c1826"), "power": 1.0}), "crag1": rock, "crag2": rock, "crag3": rock,
		"gondola": _c("f4e2bc", WALL), "gondola_glass": warm, "gondola_trim": gold, "gondola_iron": iron, "gondola_roof": cream, "maple": _c("6a4a44", WOOD), "pine": _c("5a4040", WOOD), "pine_leaf": _c("4f7a5c", Color(0.42, 0.50, 0.66), {}, 1.2),
		"tank": plank, "tank_iron": iron, "tank_wood": timber, "tank_roof": _c("b8513c", RED), "raillamp": iron, "raillamp_glow": lit, "clock": iron, "clock_face": _c("fffaf0", Color(0.72, 0.68, 0.84), {}, 0.0), "clock_ink": ink, "crossing": cream, "crossing_sign": cream, "crossing_plate": iron, "crossing_lamp": Looks.shader("glow.gdshader", {"tint": Color("ff5a3c"), "power": 1.2}), "crossing_bar": cream, "crossing_band": _c("d8402f", RED, {}, 0.0),
		"bags": plank, "bags_iron": iron, "bags_red": red, "bags_blue": _c("4a6fa8", IRON), "bags_gold": _c("eab04a", Color(0.68, 0.50, 0.54), {}, 0.0), "flowers": timber, "flowers_leaf": _c("6fa04a", Color(0.44, 0.54, 0.62), {}, 1.0), "flowers_petal": _c("ff8a9c", RED, {}, 0.0),
		"turn": pale, "turn_floor": stone, "turn_wood": plank, "turn_rail": iron, "puff": _c("fffaf2", Color(0.80, 0.76, 0.88), {}, 1.0), "track": _c("7a564a", WOOD, {}, 1.0), "track_rail": _c("9a9cb0", IRON, {"gloss": 0.8}, 1.0), "track_bed": _c("a89a94", Color(0.58, 0.52, 0.68), {}, 0.0),
		"tram": _c("ffb52e", Color(0.66, 0.50, 0.58), {"gloss": 0.4}), "tram_top": cream, "tram_glass": warm, "tram_roof": _c("d9dfe2", Color(0.58, 0.60, 0.78)), "tram_trim": iron, "tram_band": _c("c8372f", RED, {}, 0.0), "tram_lamp": lit, "bush": _c("c8823a", Color(0.60, 0.46, 0.60)), "rock": rock}

## Puts every part of a thing in its place. more: other colours for some of its parts; without: parts to leave out.
func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}, under: Node3D = null, without := []) -> Array:
	var made := []
	for n: String in parts:
		if (n != what and not n.begins_with(what + "_")) or n.trim_prefix(what) in without: continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = more.get(n.trim_prefix(what), look.get(n))
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		(under if under else self).add_child(m)
		made.append(m)
	return made
func _on(what: String, x: float, z: float, turn := 0.0, size := 1.0, more := {}) -> Array: return put(what, Vector3(x, ground(x, z), z), turn, size, more)

func _light(at: Vector3, reach: float, power := 0.8, tint := "ffb860") -> void:
	var o := OmniLight3D.new()
	o.position = at
	o.omni_range = reach
	o.light_energy = power
	o.light_color = Color(tint)
	add_child(o)

func _ground() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := grain; var nx := ceili(180.0 / step); var nz := ceili(198.0 / step)
	for j in nz + 1:
		for i in nx + 1:
			var x := -98.0 + i * step; var z := 62.0 - j * step
			var e := 0.3
			st.set_normal(Vector3(ground(x - e, z) - ground(x + e, z), 2.0 * e, ground(x, z - e) - ground(x, z + e)).normalized())
			st.add_vertex(Vector3(x, ground(x, z), z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]: st.add_index(k)
	var land := MeshInstance3D.new()
	land.mesh = st.commit()
	var paved := [Vector4(-20, 5, 40, 10), Vector4(-22, -12.4, 38, -6.2), Vector4(-2, -7, 5, 2), Vector4(-20, -26, 39, -22), Vector4(-20, -39, 39, -29), Vector4(-6, -56, 22, -50), Vector4(-2, -74, 20, -54), Vector4(-51, -12, -45, -8)]
	land.material_override = Looks.shader("rail_ground.gdshader", {"paved": paved, "count": paved.size()})
	add_child(land)

## Dresses the steps of the mountain with pieces of cliff.
func _cliffs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var piece := func(at: Vector3, turn: float, tall: float, wide := 1.0) -> void:
		for m in put("crag%d" % rng.randi_range(1, 3), at, turn + rng.randf_range(-0.10, 0.10)): m.scale = Vector3(wide * rng.randf_range(0.95, 1.1), tall / 8.0, 1.0)
	for i in [1, 2, 3]:
		var x := -19.5
		while x < 46.0:
			if not (i == 3 and absf(x) < 7.4): piece.call(Vector3(x, LEVELS[i] - 0.03, edge(i, x) - 1.2), 0.0, LEVELS[i] - LEVELS[i - 1] + 0.4)
			x += 7.0
	for s in [-1, 1]: piece.call(Vector3(s * 7.3, LEVELS[3] - 0.03, edge(3, s * 7.0) - 1.2), 0.0, 10.4, 0.95)
	var z := 24.0
	while z > -52.0:                                    # both sides of the gorge, in layers down to the river
		var here := -24.0 - bank(z); var there := -45.0 - bank(z + 20.0)
		for side in [[here + 1.4, -PI / 2, ground(here + 3.5, z)], [there - 1.4, PI / 2, ground(there - 3.0, z)]]:
			var y: float = side[2]
			var k := 0
			while y > BED:
				if absf(z - LINE) > 3.5 or y < 12.0: piece.call(Vector3(side[0] + (0.35 * k if side[1] > 0 else -0.35 * k), y - 0.04, z), side[1], 8.0)
				y -= 7.6
				k += 1
		z -= 6.6
	for x in [-43.0, -36.5, -29.5, -25.0]:                # the wall behind the waterfall
		for y in [23.4, 15.6, 7.8, 0.0, -7.8, -15.6]: piece.call(Vector3(x, y, -51.6 + 0.3 * sin(x + y)), 0.0, 8.2)
	for p in [[-62.0, 15.0, -8.0, PI / 2], [-62.0, 15.0, -1.0, PI / 2], [-62.5, 15.2, -15.0, PI / 2], [-50.0, 15.0, -17.6, 0.0], [-57.0, 15.0, -17.8, 0.0], [-49.5, 24.0, -38.6, 0.0], [-56.5, 24.0, -38.6, 0.0], [-63.0, 24.0, -38.0, 0.3], [-61.0, 23.0, -31.5, PI / 2], [-61.0, 23.0, -23.0, PI / 2]]: piece.call(Vector3(p[0], p[1], p[2]), p[3], 9.0)
	for x in [-62.0, -54.5, -47.5]: for y in [7.0, -0.8, -8.6]: piece.call(Vector3(x, y, 6.0 - 0.25 * (y - 7.0)), 0.0, 8.2)
	for p in [[45.6, 8.0, 5.0, -PI / 2], [45.6, 8.0, 19.0, -PI / 2], [45.8, 15.0, -9.0, -PI / 2], [45.6, 23.0, -20.0, -PI / 2], [45.6, 23.0, -35.0, -PI / 2], [46.0, 23.0, -42.0, -PI / 2], [46.4, 32.0, -52.0, -PI / 2], [46.4, 32.0, -60.0, -PI / 2], [46.4, 32.0, -68.0, -PI / 2]]: piece.call(Vector3(p[0], p[1], p[2]), p[3], 9.0)
	for i in 12: piece.call(Vector3(-22.0 + i * 6.4, 33.5 + 2.0 * sin(i * 1.7), -80.5 - 1.6 * sin(i * 2.3)), 0.0, 10.0)
	for p in [[-20, 14.6, 1.4], [27, 17.6, 1.6], [39, 16.6, 2.0], [-4, 21.8, 1.3], [-20.6, -30.6, 1.0], [-48, -4.4, 1.2], [-55, -5.0, 1.5]]: _on("rock", p[0], p[1], p[2], p[2])

## A square beam from a to b. All beams of one colour become a single mesh at the end.
func _beam(a: Vector3, b: Vector3, thick: float, tint := "7a4e3c", wide := -1.0) -> void:
	var y := b - a
	var x := (Vector3.UP.cross(y) if absf(y.normalized().y) < 0.98 else Vector3.RIGHT).normalized()
	var z := x.cross(y.normalized())
	if not beams.has(tint): beams[tint] = []
	beams[tint].append(Transform3D(Basis(x * (wide if wide > 0.0 else thick), y, z * thick), (a + b) / 2.0))
func _beams(tint: String) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = parts["beam"]
	mm.instance_count = beams[tint].size()
	for i in mm.instance_count: mm.set_instance_transform(i, beams[tint][i])
	var all := MultiMeshInstance3D.new()
	all.multimesh = mm
	all.material_override = _c(tint, WOOD, {}, 1.2)
	add_child(all)
const STONE := "a89c9c"
const SLAB := "cbbfb2"
func _box(low: Vector3, high: Vector3, tint: String) -> void:
	if not boxes.has(tint): boxes[tint] = []
	boxes[tint].append(Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
func _boxes(tint: String) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = boxes[tint].size()
	for i in mm.instance_count: mm.set_instance_transform(i, boxes[tint][i])
	var all := MultiMeshInstance3D.new()
	all.multimesh = mm
	all.material_override = Looks.shader("rail_wall.gdshader") if tint == STONE else _c(tint, Color(0.60, 0.54, 0.72), {}, 1.0)
	add_child(all)
## The stone side of a flight of stairs that climbs along x: a slab from z to z + 0.3, whose top follows the steps.
func _side(from: Vector2, to: Vector2, foot: float, z: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(from.x, foot, 0); var b := Vector3(to.x, foot, 0); var c := Vector3(to.x, to.y, 0); var d := Vector3(from.x, from.y, 0); var deep := Vector3(0, 0, 0.3)
	var up := Vector3(from.y - to.y, to.x - from.x, 0).normalized()
	if up.y < 0: up = -up
	for f in [[Vector3.BACK, a + deep, b + deep, c + deep, d + deep], [Vector3.FORWARD, a, b, c, d], [up, d, c, c + deep, d + deep], [Vector3(signf(from.x - to.x), 0, 0), a, d, d + deep, a + deep], [Vector3(signf(to.x - from.x), 0, 0), b, c, c + deep, b + deep]]:
		for k in ([1, 3, 2, 1, 4, 3] if (f[2] - f[1]).cross(f[3] - f[1]).dot(f[0]) > 0 else [1, 2, 3, 1, 3, 4]): st.set_normal(f[0]); st.add_vertex(f[k])
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.position.z = z
	m.material_override = Looks.shader("rail_wall.gdshader")
	add_child(m)

func _fence(a: Vector3, b: Vector3, tint := "7a4e3c") -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.0))
	for i in n + 1: _beam(a.lerp(b, float(i) / n) - Vector3(0, 0.2, 0), a.lerp(b, float(i) / n) + Vector3(0, 1.05, 0), 0.13, tint)
	for y in [0.52, 0.98]: _beam(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.085, tint)

func _stairs() -> void:
	for s in STAIRS:
		var low: float = LEVELS[s[5]]; var high: float = LEVELS[s[6]]
		var long: float = (s[3] - s[1] if s[4] == 2 else s[2] - s[0]) - s[7]
		var n := roundi((high - low) / 0.25)
		for i in n:
			var y := low + (high - low) * (i + 1.0) / n - 0.02
			var d0: float = long * i / n; var d1: float = long * (i + 1.0) / n
			match s[4]:
				1: _box(Vector3(s[0] + d0, low - 0.3, s[1]), Vector3(s[0] + d1 + 0.05, y, s[3]), SLAB if i % 2 else "c2b5aa")
				-1: _box(Vector3(s[2] - d1 - 0.05, low - 0.3, s[1]), Vector3(s[2] - d0, y, s[3]), SLAB if i % 2 else "c2b5aa")
				2: _box(Vector3(s[0], y - 1.4 if d1 > 11.0 else low - 0.3, s[3] - d1 - 0.05), Vector3(s[2], y, s[3] - d0), SLAB if i % 2 else "c2b5aa")
	for z in [2.0, 4.72]: _side(Vector2(-16.2, 0.25), Vector2(-2.0, 7.2), -1.0, z)
	for z in [-21.1, -15.82]: _side(Vector2(26.2, 7.25), Vector2(11.0, 15.2), 6.0, z)
	_box(Vector3(-2.0, -0.3, 0.0), Vector3(2.3, 6.99, 4.95), STONE)
	_box(Vector3(6.9, 6.7, -21.0), Vector3(11.1, 14.99, -15.5), STONE)
	for i in 7:                                          # the walls beside the great stairs: they step up with them
		var z0 := -36.0 - i * 2.57; var y := lerpf(15.0, 25.0, (i + 1) / 7.0) + 0.7
		for x in [-2.75, 2.75]:
			_box(Vector3(x - 0.45, 14.7, z0 - 2.57), Vector3(x + 0.45, y, z0), STONE)
			_box(Vector3(x - 0.55, y, z0 - 2.60), Vector3(x + 0.55, y + 0.18, z0 + 0.03), SLAB)
	for i in 5: put("siggate", Vector3(0, ground(0, -36.6 - i * 4.2) , -36.6 - i * 4.2), 0.0, 1.0)
	_fence(Vector3(-16.0, 0.0, 4.8), Vector3(-2.0, 7.0, 4.8)); _fence(Vector3(-2.0, 7.0, 4.8), Vector3(2.2, 7.0, 4.8)); _fence(Vector3(2.2, 7.0, 4.8), Vector3(2.2, 7.0, 0.8))
	_fence(Vector3(26.0, 7.0, -15.7), Vector3(11.0, 15.0, -15.7)); _fence(Vector3(11.0, 15.0, -15.7), Vector3(7.1, 15.0, -15.7)); _fence(Vector3(7.1, 15.0, -15.7), Vector3(7.1, 15.0, -20.0))
	for f in [[1, -21.0, -16.2, 0], [1, 3.4, 28.6, 0], [1, 36.6, 42.0, 0], [2, -21.0, 6.6, 0], [2, 11.6, 25.6, 0], [2, 34.4, 42.0, 0], [3, -21.0, -3.6, 0], [3, 3.6, 42.0, 0]]:      # railings along the edges
		var x: float = f[1]
		while x < f[2] - 0.5:
			var to := minf(x + 4.0, f[2])
			_fence(Vector3(x, LEVELS[f[0]], edge(f[0], x) - 0.9), Vector3(to, LEVELS[f[0]], edge(f[0], to) - 0.9))
			x = to

func _track(x0: float, x1: float, y: float, z: float) -> void:
	var n := roundi((x1 - x0) / 3.0)
	for i in n:
		for m in put("track", Vector3(x0 + (i + 0.5) * (x1 - x0) / n, y, z)): m.scale.x = (x1 - x0) / n / 3.0

func _railway() -> void:
	_track(-14.0, 44.5, 0.0, 12.0)
	_track(-54.0, 44.5, 15.02, LINE)
	_track(-21.5, -4.0, 7.0, -4.2); _track(6.0, 26.4, 7.0, -4.2); _track(-21.5, -2.0, 7.0, -14.7)
	for x in [-28.0, -36.0, -44.0]: put("viaduct", Vector3(x, 15.0, LINE))
	put("portal", Vector3(44.2, 0.0, 12.0), -PI / 2); put("portal", Vector3(44.2, 15.0, LINE), -PI / 2); put("portal", Vector3(-54.6, 15.0, LINE), PI / 2)
	put("engine", Vector3(-27.0, 15.04, LINE), 0.0, 1.0, {}, null, ["_rope", "_paper"])
	for x in [-38.4, -48.3]: _coach([x, 15.04, LINE, 0.0, "f4e2bc", "b8413a"])
	_puffs(Vector3(-23.8, 19.8, LINE), 1.15, 5)
	put("tram", Vector3(9.0, 0.16, 12.0), PI)                # the line from the seaside ends here
	_box(Vector3(-14.8, -0.2, 11.0), Vector3(-14.2, 1.3, 13.0), "c8402f")
	for x in [2.4, 17.6]: put("shelter", Vector3(x, 0.0, 8.0))
	put("clock", Vector3(9.8, 0.0, 7.4)); put("bags", Vector3(6.6, 0.0, 9.2), 0.3); put("tank", Vector3(-18.6, 0.0, 9.6), 0.6)
	for p in [[-1.6, -25.2, 0.0], [2.6, -30.0, PI]]: _on("crossing", p[0], p[1], p[2])

func _coach(c: Array) -> void:
	put("coach", Vector3(c[0], c[1], c[2]), c[3], 1.0, {"": _c(c[4], WALL), "_low": _c(c[5], RED, {}, 0.0)})

func _puffs(at: Vector3, size: float, n: int) -> void:
	for i in n:
		for m in put("puff", at, i * 1.3, size): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; smoke.append([m, at, float(i) / n, size])

func _pipe(x: float, y: float, z: float) -> void:
	_beam(Vector3(x, y, z), Vector3(x, y + 1.25, z), 0.22, "3a4256")
	_beam(Vector3(x, y + 1.25, z), Vector3(x, y + 1.40, z), 0.42, "3a4256")
	_puffs(Vector3(x, y + 1.7, z), 0.42, 3)

func _homes() -> void:
	for h in HOUSES: put(h[0], Vector3(h[1], LEVELS[h[2]], h[3]), h[4], 1.0, {"": _c(h[5], WALL), "_roof": _c(h[6], IRON)})
	for c in COACHES:
		_coach(c)
		var front := Vector3(sin(c[3]), 0, cos(c[3])) * 1.45; var along := Vector3(cos(c[3]), 0, -sin(c[3]))
		for s in ([-1, 1] if c[2] != LINE else []):
			for x in [-1.86, 0.62]: put("flowers", Vector3(c[0], c[1] + 1.50, c[2]) + along * x + front * s, c[3] + (PI if s < 0 else 0.0), 0.8)
	_pipe(-19.0, 10.9, -14.6); _pipe(13.4, 10.9, -4.2); _pipe(23.8, 14.9, -4.0); _pipe(36.4, 10.9, -13.9)
	for c in [[-15.4, -4.4], [21.6, -4.0]]:                 # posts, a floor and steps for the carriages on top
		for x in [-3.6, 0.0, 3.6]:
			for z in [-1.75, 1.75]: _beam(Vector3(c[0] + x, 7.0, c[1] + z), Vector3(c[0] + x, 11.0, c[1] + z), 0.22)
		_box(Vector3(c[0] - 4.9, 10.86, c[1] - 2.1), Vector3(c[0] + 4.9, 11.06, c[1] + 2.1), "a8744c")
		for i in 14: _box(Vector3(c[0] + 4.9 + i * 0.30, 10.7 - i * 0.27, c[1] - 1.9), Vector3(c[0] + 5.3 + i * 0.30, 10.80 - i * 0.27, c[1] - 0.8), "a8744c")
		for z in [-1.9, -0.8]: _beam(Vector3(c[0] + 4.9, 10.75, c[1] + z), Vector3(c[0] + 9.0, 7.0, c[1] + z), 0.16)
	for z in [-3.6, 0.0, 2.6]:                             # the carriage that looks out over the valley
		for x in [-1.1, 1.1]: _beam(Vector3(32.6 + x, 3.4 if z > 0 else 6.0, -1.0), Vector3(32.6 + x, 6.95, z), 0.24)
	_box(Vector3(30.6, 6.86, -6.0), Vector3(34.6, 7.02, 4.4), "a8744c")
	_fence(Vector3(30.7, 7.0, 0.4), Vector3(30.7, 7.0, 4.3)); _fence(Vector3(30.7, 7.0, 4.3), Vector3(34.5, 7.0, 4.3)); _fence(Vector3(34.5, 7.0, 4.3), Vector3(34.5, 7.0, 0.4))
	for x in [27.8, 30.0, 32.2]:                            # the house that stands on legs before the edge of the square
		_beam(Vector3(x, 7.0, -16.4), Vector3(x, 13.7, -16.4), 0.26); _beam(Vector3(x, 10.0, -18.8), Vector3(x, 13.7, -16.6), 0.18)
	var cloths := ["fff4e0", "f2a53d", "7fb4d8", "e8705a", "fff4e0", "9fc88a"]
	for w in [[Vector3(-8.0, 10.6, -3.8), Vector3(-7.0, 10.6, -13.4)], [Vector3(6.6, 10.4, -4.4), Vector3(4.8, 11.2, -13.8)], [Vector3(-13.6, 18.6, -23.9), Vector3(-9.4, 19.4, -39.0)]]:
		var n := 9                                            # washing over the street
		var at := func(t: float) -> Vector3: return w[0].lerp(w[1], t) - Vector3(0, 0.5 * 4.0 * t * (1.0 - t), 0)
		for i in 8: _beam(at.call(i / 8.0), at.call((i + 1) / 8.0), 0.03, "4a3438")
		for i in n:
			var p: Vector3 = at.call((i + 0.5) / n); var side: Vector3 = (w[1] - w[0]).normalized() * 0.34
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for v in [[-1, 0], [1, 0], [-1, 1], [1, 0], [1, 1], [-1, 1]]: st.set_normal(side.cross(Vector3.UP).normalized()); st.set_uv(Vector2(v[0] * 0.5 + 0.5, v[1])); st.add_vertex(p + side * v[0] - Vector3(0, v[1] * (0.7 + 0.25 * (i % 3)), 0))
			var m := MeshInstance3D.new()
			m.mesh = st.commit()
			m.material_override = _c(cloths[i % cloths.size()], Color(0.72, 0.66, 0.82), {"cloth": 0.10}, 0.0)
			add_child(m)
	for l in LAMPS:
		_on("raillamp", l[0], l[1], l[2])
		_light(Vector3(l[0] + 0.66 * sin(l[2]), ground(l[0], l[1]) + 2.9, l[1] + 0.66 * cos(l[2])), 5.5)

func _square() -> void:
	put("station", Vector3(14.5, 15.0, -39.8))
	for x in [8.6, 14.8, 21.0]: put("shelter", Vector3(x, 15.0, -32.2))
	put("clock", Vector3(-6.0, 15.0, -31.6), 0.3, 1.15); put("bags", Vector3(18.0, 15.0, -34.0), -0.4); put("bags", Vector3(6.2, 15.0, -33.8), 1.2)
	put("tank", Vector3(-20.0, 15.0, -30.6), 1.2)
	_light(Vector3(14.5, 17.4, -35.0), 9.0, 0.9)
	for t in [[-14.6, -34.8], [-10.2, -36.2], [-16.6, -31.4]]:      # tables under the maple
		_box(Vector3(t[0] - 0.6, 15.72, t[1] - 0.6), Vector3(t[0] + 0.6, 15.80, t[1] + 0.6), "a8744c"); _beam(Vector3(t[0], 15.0, t[1]), Vector3(t[0], 15.75, t[1]), 0.16)
		for s in [-1, 1]: _box(Vector3(t[0] + s * 1.05 - 0.22, 15.0, t[1] - 0.22), Vector3(t[0] + s * 1.05 + 0.22, 15.45, t[1] + 0.22), "c8583c")

## The top terrace: an engine that will never leave, kept like a shrine on its turntable.
func _summit() -> void:
	put("turn", TURNTABLE)
	for m in put("turn_wood", TURNTABLE) + put("turn_rail", TURNTABLE): m.rotation.y = 0.62
	put("engine", TURNTABLE + Vector3(0, 0.28, 0), 0.62 + PI, 1.18)
	put("maple", TURNTABLE + Vector3(-1.5, -0.2, -12.0), 0.7, 3.0, {"_leaf": _c(LEAF[0], Color(0.70, 0.42, 0.52))})
	put("sigbox", Vector3(-16.6, 25.0, -54.5), 0.2)
	put("tank", Vector3(30.4, 25.0, -57.0), 2.4)
	for i in 14:                                              # little lights set round the turntable
		var a := i * TAU / 14.0
		var p := TURNTABLE + Vector3(sin(a), 0, cos(a)) * 8.6
		if absf(a - PI) < 0.3: continue
		_box(p - Vector3(0.22, 0.1, 0.22), p + Vector3(0.22, 0.75, 0.22), STONE); _box(p + Vector3(-0.32, 1.05, -0.32), p + Vector3(0.32, 1.20, 0.32), SLAB)
		var glow := MeshInstance3D.new()
		glow.mesh = BoxMesh.new(); glow.mesh.size = Vector3(0.32, 0.32, 0.32)
		glow.position = p + Vector3(0, 0.90, 0)
		glow.material_override = look["raillamp_glow"]
		add_child(glow)

## The last stoker, between the stairs and the engine he cannot light again.
func _guardian() -> void:
	var boss: Node3D = add_body("mapinguard", 13.0, -52.0, -1.35, 1.45)
	boss.name = "Guardian"
	_light(boss.position + Vector3(-2.2, 1.8, 0.4), 7.0, 0.9, "ff9a4a")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 9:                                               # what he has gathered to burn
		var at := Vector3(17.6 + rng.randf_range(-1.6, 1.6), 25.0, -50.6 + rng.randf_range(-0.9, 0.9)); var a := rng.randf_range(-0.7, 0.7)
		_beam(at + Vector3(-1.3 * cos(a), 0.12 + 0.16 * (i / 3), -1.3 * sin(a)), at + Vector3(1.3 * cos(a), 0.14 + 0.16 * (i / 3), 1.3 * sin(a)), 0.24, "7a4e3c")

func _gorge() -> void:
	var river := MeshInstance3D.new()
	river.mesh = PlaneMesh.new()
	river.mesh.size = Vector2(60, 130)
	river.position = Vector3(-36, BED + 0.9, 14)
	river.material_override = Looks.shader("sea.gdshader", {"clear": Color("7fc8c0"), "mid": Color("4f9aa8"), "deep": Color("2f6f88"), "haze": Color("f0dccb")})
	add_child(river)
	for f in [[Vector3(-34.5, 23.6, -48.6), 7.0, 43.5], [Vector3(-41.2, 23.6, -48.9), 2.2, 43.5]]:
		var fall := MeshInstance3D.new()
		fall.mesh = PlaneMesh.new()
		fall.mesh.orientation = PlaneMesh.FACE_Z
		fall.mesh.size = Vector2(f[1], f[2])
		fall.position = f[0] - Vector3(0, f[2] / 2.0, 0)
		fall.material_override = Looks.shader("rail_fall.gdshader")
		add_child(fall)
	var brook := MeshInstance3D.new()                        # where the falls come from
	brook.mesh = PlaneMesh.new()
	brook.mesh.size = Vector2(9.5, 34)
	brook.position = Vector3(-35.6, 23.55, -65.4)
	brook.material_override = river.material_override
	add_child(brook)
	for i in 9:                                               # spray at its foot
		for m in put("puff", Vector3(-38.5 + i * 1.0, BED + 1.2 + 0.4 * (i % 2), -46.6 + 0.7 * (i % 3)), i, 1.5): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var a := Vector3(-22.6, 7.0, -9.6); var b := Vector3(-47.2, 7.0, -9.6)      # a bridge of planks and rope
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 1.9 * 4.0 * t * (1.0 - t), 0)
	for i in 60:
		var p: Vector3 = at.call((i + 0.5) / 60.0)
		if i in [21, 38]: continue
		_beam(p - Vector3(0, 0, 0.95), p + Vector3(0, 0, 0.95), 0.07, "a8744c", 0.33)
	for z in [-0.95, 0.95]:
		for i in 24:
			var p: Vector3 = at.call(i / 24.0) + Vector3(0, 0, z); var q: Vector3 = at.call((i + 1) / 24.0) + Vector3(0, 0, z)
			_beam(p, q, 0.07, "c8a878"); _beam(p + Vector3(0, 1.0, 0), q + Vector3(0, 1.0, 0), 0.06, "c8a878"); _beam(p, p + Vector3(0, 1.0, 0), 0.04, "c8a878")
		for x in [a, b]: _beam(x + Vector3(0, -0.6, z), x + Vector3(0, 1.5, z), 0.26)
	put("portal", Vector3(-60.6, 7.0, -10.0), PI / 2, 0.95)      # the line that was given up, with a carriage stuck in its mouth
	for m in put("coach", Vector3(-59.6, 6.92, -10.2), 0.0, 0.95, {"": _c("c9c0a4", WALL, {"moss": 0.8}), "_low": _c("6a7f6a", IRON, {}, 0.0)}): m.rotation = Vector3(0.05, 0.10, 0.03)
	_track(-55.0, -49.0, 7.0, -10.0)
	for s in [[-10.0, 190.0, 0.60, 0.0], [-14.5, 190.0, 0.80, 7.0], [-6.0, 190.0, 0.40, 15.0]]:      # mist in the gorge and over the valley
		var mist := MeshInstance3D.new()
		mist.mesh = PlaneMesh.new()
		mist.mesh.size = Vector2(s[1], 150)
		mist.position = Vector3(-14, s[0], 38)
		mist.material_override = Looks.shader("rail_mist.gdshader", {"thick": s[2], "seed": s[3]})
		add_child(mist)

## Cable cars: one line up the east side, one over the waterfall to the western lookout.
func _cables() -> void:
	var lines := [[[Vector3(40.0, 8.2, 7.0), Vector3(40.0, 23.4, -21.6), Vector3(40.0, 33.0, -56.0)], [["d8583c", 0.06], ["2f7f78", 0.62]]], [[Vector3(-19.4, 32.2, -58.0), Vector3(-37.0, 31.0, -52.0), Vector3(-54.0, 31.6, -46.2)], [["eab04a", 0.42]]]]
	for l in lines:
		var way: Array = l[0]
		var across: Vector3 = (way[1] - way[0]).cross(Vector3.UP).normalized() * 1.3
		for k in way.size():
			if l == lines[1] and k == 1: continue
			var foot := ground(way[k].x, way[k].z) - 0.3
			for s in [-1, 1]:
				_beam(Vector3(way[k].x, foot, way[k].z) + across * s * 1.5, way[k] + across * s * 0.5 + Vector3(0, 0.3, 0), 0.24, "3f5f6c")
				var n := int((way[k].y - foot) / 2.2)
				for i in n:
					var u := lerpf(foot, way[k].y, float(i) / n); var v := lerpf(foot, way[k].y, float(i + 1) / n)
					_beam(Vector3(way[k].x, u, way[k].z) + across * s * lerpf(1.5, 0.5, float(i) / n), Vector3(way[k].x, v, way[k].z) - across * s * lerpf(1.5, 0.5, float(i + 1) / n), 0.11, "3f5f6c")
			_beam(way[k] - across * 1.5 + Vector3(0, 0.35, 0), way[k] + across * 1.5 + Vector3(0, 0.35, 0), 0.28, "3f5f6c")
		for s in [-1, 1]:
			for k in way.size() - 1:
				for i in 8:
					var bow := func(t: float) -> Vector3: return way[k].lerp(way[k + 1], t) + across * s - Vector3(0, 1.6 * t * (1.0 - t), 0)
					_beam(bow.call(i / 8.0), bow.call((i + 1) / 8.0), 0.07, "2c2a36")
		for c in l[1]:
			var car := Node3D.new()
			add_child(car)
			put("gondola", Vector3.ZERO, atan2(across.x, across.z), 1.0, {"_low": _c(c[0], RED, {}, 0.0)}, car)
			var hung := []
			for p in way: hung.append(p + across * (1.0 if c == l[1][0] else -1.0))
			cabins.append([car, hung, c[1], 0.006])
	put("shelter", Vector3(38.6, 0.0, 7.6), PI / 2); put("shelter", Vector3(39.0, 25.0, -60.0), PI / 2)
	put("sigbox", Vector3(-56.6, 24.0, -48.6), 0.5, 1.05)
	_light(Vector3(-56.6, 30.0, -45.0), 8.0)

func _trees() -> void:
	var leaves := []
	for t in LEAF: leaves.append(_c(t, Color(0.70, 0.44, 0.52), {}, 1.3))
	for t in MAPLES: _on("maple", t[0], t[1], t[0] * 1.7, t[2], {"_leaf": leaves[t[3]]})
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	var made := 0; var tries := 0
	while made < 330 and tries < 9000:                         # woods on the slopes that nobody walks
		tries += 1
		var x := rng.randf_range(-94, 78); var z := rng.randf_range(-130, 58)
		var town := x > -47.5 and x < 44.0 and z > -79.0 and z < 21.0 or x > -61.0 and x < -44.0 and z > -50.0 and z < -2.0
		if town or (x > -48.0 and x < -20.0 and z > -60.0 and z < 62.0): continue
		var y := ground(x, z)
		if y < -17.0: continue
		var size := rng.randf_range(0.9, 1.7)
		if rng.randf() < 0.60: put("pine", Vector3(x, y - 0.2, z), rng.randf() * TAU, size * 1.15)
		else: put("maple", Vector3(x, y - 0.3, z), rng.randf() * TAU, size, {"_leaf": leaves[rng.randi() % 3]})
		made += 1
	for b in [[-21.4, 2.4], [18.0, 5.2], [28.4, 5.6], [-3.6, -17.6], [-21.0, -17.0], [38.4, -16.6], [22.4, -44.0], [-22.0, -44.0], [-20.0, -72.0], [36.0, -72.0], [32.0, -73.0], [-49.0, -34.0], [-52.0, -35.6], [-49.6, -15.0]]: _on("bush", b[0], b[1], b[0], 0.85)
	var bit := QuadMesh.new()
	bit.size = Vector2(0.13, 0.10)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bit
	mm.instance_count = 900
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var air := MultiMeshInstance3D.new()
	air.multimesh = mm
	air.material_override = Looks.shader("rail_leaves.gdshader")
	air.custom_aabb = AABB(Vector3(-40, -5, -45), Vector3(80, 50, 90))
	air.position = Vector3(8, 0, -26)
	add_child(air)

## Someone to look at: a person (hero, rook, olla ...) or a monster. y: where to stand on a bridge.
func add_body(who: String, x: float, z: float, turn: float, size := 1.0, y := NAN) -> Node3D:
	var person := who in ["hero", "rook", "olla", "tamsin", "wenna"]
	var body: Node3D = (Person if person else Monster).new()
	if person: body.who = who
	else: body.species = who
	body.position = Vector3(x, ground(x, z) if is_nan(y) else y, z)
	body.rotation.y = turn
	body.scale = Vector3.ONE * size
	add_child(body)
	people.append(body)
	return body
