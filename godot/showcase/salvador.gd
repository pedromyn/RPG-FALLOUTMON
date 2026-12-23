extends Node3D
## Salvador, the first city outside the dome, a design: a harbour, a steep street of coloured houses, a square with a church, and a jungle that sings. The aspect Ladeira tore its great lift out and left a footprint in the upper town.
## A white flower taller than any tower breaks out of the square: its roots lift the church, carry houses off and run down the street to the sea.
## Every place you can walk has one height, `ground(x, z)`, except the broken footbridge. +Z is the sea. You arrive at the harbour.
##   y = 0  quay     y = 14  square, upper street and footprint     y = 22  the Concord's garden
## All that stands still is gathered in `herd` and drawn as MultiMeshes, one for each part, material and square cell.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
const HIGH := 14.0
const TOP := 22.0
const SHORE := 26.0           # z where the quay ends
const FOOT := 6.0             # z where the steep street begins; it reaches the square at HEAD
const HEAD := -52.0
const CELL := 28.0
const WALL := Color(0.62, 0.56, 0.80)
const LEAF := Color(0.40, 0.54, 0.64)
const WOOD := Color(0.56, 0.46, 0.64)
const PRINT := Vector2(52, -34)        # the footprint: its middle
const TOES := [[0.0, 0.0, 15.0, 12.5], [-11.5, -11.5, 5.2, 7.6], [-3.6, -16.5, 5.0, 8.2], [5.2, -16.0, 5.0, 8.0], [12.6, -10.0, 4.8, 7.0]]      # x, z, half its width and length
const GARDEN := Rect2(-56, -98, 29, 37)
const STEPS := Rect2(-28, -73, 14, 7)  # from the square up to the garden, climbing to the west
const PAINT := ["f6c844", "f0705c", "4fb4c4", "f39ab0", "8ccf8a", "f7934a", "fbf0dc", "b48ad8", "5f9ee0", "f2a0a0"]
const DOORS := ["2f7f74", "8c3a48", "2f5f9c", "3f7a40", "6a3f7c", "b5542f"]
## Houses that do not stand on the steep street: kind, x, z, turn, paint, doors.
## The great flower: where it breaks through, and where its heart is.
const CORE := Vector2(-4, -66)
const HEART := Vector3(-3, 68, -58)
## Its roots: thickness, then the points they pass through (x, height above the ground, z). They dive, and come up again.
const ROOTS := [[1.9, [-5, 1, -65], [-8, 5, -59], [-10.5, 3, -54], [-12, -2.5, -49]], [1.25, [-19, -3, -45], [-16, 5, -42], [-10, 7.5, -38.5], [-5, 4, -36], [-2, -3, -34]], [1.35, [-23, -3, -21], [-20, 5, -18], [-15, 8, -15], [-10, 5, -13], [-6, -3, -12]],
	[1.7, [0, 1, -64], [6, 5, -59], [13, 4.5, -55], [19, -2.5, -53]], [1.2, [23, -3, -52], [26, 6, -56], [28, 14.5, -61], [30, 13, -66], [32, -3, -71]], [1.7, [-9, 1, -67], [-15, 6, -67], [-21, 6, -68], [-27, 4, -72], [-32, -2.5, -74]],
	[2.0, [-6, 1, -69], [-12.5, 4, -73], [-15.5, 8, -80], [-13, 7, -89], [-8, -3, -97]], [1.8, [0, 1, -69], [7, 4, -72], [11, 8, -80], [9, 8, -90], [4, -3, -98]], [1.5, [32, -3, -44], [38, 6, -46], [44, 4, -42], [48, -3, -38]]]
## Roots that have carried something off: thickness, points (x, y, z), then what they hold, its foot, its lean and its paint.
const ARMS := [[1.5, [[-6, 13, -64], [-13, 22, -60], [-23, 24, -56], [-28, 30, -52]], "casa_b", Vector3(-24.5, 32.5, -49.5), Vector3(0.16, 0.3, -0.24), 1], [1.4, [[-1, 13, -63], [7, 25, -60], [17, 28, -58], [22.5, 34, -54]], "casa_f", Vector3(18.5, 36.5, -52.0), Vector3(-0.14, -0.3, 0.27), 0],
	[1.4, [[-7, 13, -69], [-17, 27, -73], [-26, 32, -74], [-32, 36, -69]], "casa_d", Vector3(-28.5, 39.5, -65.5), Vector3(0.20, 0.5, 0.18), 6], [1.3, [[-1, 13, -69], [9, 28, -72], [19, 35, -76], [26, 40, -72]], "casa_c", Vector3(22.5, 43.0, -68.5), Vector3(-0.1, -0.5, -0.3), 3]]
const HOUSES := [["casa_b", 32.0, 0.6, 0.0, 0, 0], ["casa_c", 39.2, 0.8, 0.0, 2, 1], ["casa_d", 45.9, 0.6, 0.0, 6, 2], ["casa_a", 51.9, 0.8, 0.0, 3, 0], ["casa_f", 57.3, 0.6, 0.0, 5, 3], ["casa_b", 63.8, 0.8, 0.0, 4, 1],
	["casa_f", 11.2, 0.8, 0.0, 7, 0], ["casa_c", 5.2, 1.0, 0.0, 0, 2], ["casa_b", -1.8, 1.4, 0.0, 8, 1], ["casa_a", -22.0, 1.0, 0.0, 5, 0], ["casa_d", -28.2, 0.6, 0.0, 6, 1], ["casa_c", -35.0, 0.8, 0.0, 1, 3], ["casa_b", -42.2, 0.6, 0.0, 2, 1], ["casa_f", -49.0, 0.8, 0.0, 3, 2],
	["casa_d", 14.4, -13.0, 1.571, 6, 4], ["casa_a", 14.6, -19.4, 1.571, 1, 0], ["casa_b", 14.4, -26.2, 1.571, 4, 1], ["casa_f", 14.6, -33.2, 1.571, 9, 2], ["casa_c", 14.6, -39.6, 1.571, 0, 3], ["casa_b", 29.8, -12.6, -1.571, 2, 5], ["casa_c", 29.6, -19.8, -1.571, 3, 0], ["casa_f", 29.6, -26.0, -1.571, 0, 2],
	["casa_b", 24.2, -61.6, 0.0, 8, 1], ["casa_a", 30.8, -61.4, 0.0, 0, 3], ["casa_d", 37.0, -61.6, 0.0, 6, 2], ["casa_c", 16.6, -69.4, -1.571, 4, 1], ["casa_f", 16.8, -76.0, -1.571, 5, 0],
	["casa_a", -21.4, -80.4, 1.571, 8, 1]]
const LAMPS := [[-15.0, 9.0], [-7.0, 9.0], [4.0, 23.6], [16.0, 23.6], [30.0, 23.6], [46.0, 23.6], [-20.0, 23.6], [-42.0, 23.6], [18.2, -9.0], [25.8, -9.0], [18.6, -23.0], [25.4, -30.0], [18.4, -43.0], [-15.4, -56.0], [-15.2, -77.0], [10.4, -72.0], [30.0, -56.8]]
const HORNS := [[-20.4, 5.0, 0.6, 0.9], [-4.6, 5.0, -0.4, 1.1], [18.0, -4.0, 0.2, 1.2], [27.0, -3.6, -0.3, 1.0], [35.0, -41.0, -0.9, 1.5], [37.2, -46.6, -0.6, 1.1], [-18.4, -64.0, 1.2, 1.25], [-17.8, -75.6, 1.0, 1.5], [8.0, -88.6, 0.2, 1.4], [28.6, -83.0, -0.7, 1.7], [12.4, -86.4, -0.1, 0.9], [-52.0, -66.0, 1.0, 1.6], [-51.0, -92.0, 0.9, 1.3], [66.0, -20.0, -1.3, 1.6], [69.0, -30.0, -1.4, 1.2], [36.4, -22.0, 1.2, 1.2], [-37.0, -8.0, 0.5, 1.6], [-40.0, -18.0, 0.7, 1.3], [-33.0, -45.0, 0.8, 1.6], [-26.4, -46.0, 0.8, 1.2]]
const BOATS := [[3.0, 36.0, 0.5, "f04e4a", "fff4dc", 1.0], [-14.0, 33.0, -0.35, "2f8fb8", "ffc24a", 1.05], [27.0, 41.0, 2.4, "f2b640", "f6705c", 1.1], [-36.0, 44.0, 0.9, "3f9a6a", "fff4dc", 1.15], [-62.0, 60.0, -1.0, "b0508c", "8fd0e0", 1.1], [12.0, 66.0, 1.9, "2f6f9c", "ffd98a", 1.1]]

var parts := {}
var look := {}
var mixed := {}               # materials made for one paint
var herd := {}                # [part, material, cell x, cell z] -> places
var placed := []              # what a body bumps into: x, z, turn, half width, half depth, height of its foot. The game reads it.
var clock := 0.0
var people: Array = []
var moving: Array = []        # boats, the little trains and what floats round the great flower
var giant: Node3D

func street(z: float) -> float: return -12.0 + 3.4 * sin((z - 4.0) * 0.075)      # the middle of the steep street
func print_at(x: float, z: float) -> float:                                       # 1 at the edge of the footprint, 0 in its middle
	var d := 9.0
	for t in TOES: d = minf(d, Vector2((x - PRINT.x - t[0]) / t[2], (z - PRINT.y - t[1]) / t[3]).length())
	var whole := Vector2((x - PRINT.x) / 18.5, (z - PRINT.y + 6.0) / 19.5).length()
	return minf(d, lerpf(0.90, 9.0, smoothstep(0.80, 1.0, whole)))      # low ridges between the toes
func core_at(x: float, z: float) -> float:                                        # 1 at the edge of the hole that the great flower tore
	var d := Vector2(x, z) - CORE; var a := d.angle()
	return d.length() / (8.0 + 1.3 * sin(a * 5.0) + 0.8 * sin(a * 11.0 + 1.0))
func inside(r: Rect2, x: float, z: float) -> float: return minf(minf(x - r.position.x, r.end.x - x), minf(z - r.position.y, r.end.y - z))      # metres from its edge
func ground(x: float, z: float) -> float:
	if STEPS.has_point(Vector2(x, z)): return lerpf(TOP, HIGH, clampf((x - STEPS.position.x - 1.0) / (STEPS.size.x - 2.0), 0.0, 1.0))
	var rough := 2.0 * sin(x * 0.21 + z * 0.13) + 1.5 * sin(x * 0.11 - z * 0.23 + 2.0)
	var slope := HIGH * clampf((FOOT - z) / (FOOT - HEAD), 0.0, 1.0)
	var cliff := HIGH * smoothstep(0.8, -0.8, z + 5.6 + 0.7 * sin(x * 0.3))
	var here := lerpf(slope, cliff, smoothstep(6.6, 8.2, x))
	here += (18.0 + 2.0 * rough) * smoothstep(-37.0, -74.0, x) * smoothstep(2.0, -16.0, z)
	here += (38.0 + 2.6 * rough + 5.0 * sin(x * 0.045 + 1.0)) * smoothstep(-100.0, -152.0, z) + (26.0 + 3.0 * rough) * smoothstep(74.0, 104.0, x) * smoothstep(6.0, -14.0, z)
	here = lerpf(here, TOP, smoothstep(-0.9, 0.9, inside(GARDEN, x, z)))
	var p := print_at(x, z)
	here += 1.1 * smoothstep(1.35, 1.06, p) * smoothstep(0.98, 1.06, p) - 7.5 * smoothstep(1.02, 0.80, p)
	var c := core_at(x, z)                                                       # the square bulges and breaks round the great flower
	here += (3.4 + 0.5 * sin(x * 1.7 + z * 1.1)) * smoothstep(1.7, 0.7, c)
	return lerpf(here, -5.0, smoothstep(SHORE, SHORE + 0.9, z))
## How far inside each paving: cobbles, waves, slabs, bare earth. See sal_ground.gdshader.
func paving(x: float, z: float) -> Color:
	var way := 5.0 - absf(x - street(z)) if z < FOOT + 1.0 and z > HEAD - 3.0 else -9.0
	way = maxf(way, maxf(inside(Rect2(18, -56, 8, 51), x, z), maxf(maxf(inside(Rect2(8, -58, 34, 9), x, z), inside(Rect2(24, -38, 13, 6), x, z)), inside(STEPS.grow(0.5), x, z))))
	way = maxf(way, inside(Rect2(-20, -56, 30, 7), x, z))
	var garden := inside(GARDEN.grow(-1.0), x, z)
	var walk := maxf(3.0 - absf(z + 69.5), 9.0 - Vector2(x + 41.5, z + 79.5).length())
	var bare := 1.5 - 6.0 * absf(print_at(x, z) - 1.1)
	return Color(0.5 + 0.1 * way, 0.5 + 0.1 * minf(inside(Rect2(-17.5, -79.5, 31, 23.5), x, z), 8.0 * core_at(x, z) - 8.0), 0.5 + 0.1 * maxf(inside(Rect2(-52, 2.6, 120, 24), x, z), minf(garden, walk)), 0.5 + 0.1 * maxf(maxf(bare, way + 1.2), 10.0 - 8.0 * core_at(x, z)))

func _ready() -> void:
	_sky()
	for file in ["salvador", "railtown", "seatown", "seatown_more", "props", "things", "towers"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_land()
	_cliffs()
	_houses()
	_harbour()
	_lift()
	_slope()
	_square()
	_garden()
	_footprint()
	_flower()
	_jungle()
	_drifting()
	_draw_herd()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving:
		if b[1] == "boat":
			b[0].position.y = -1.55 + 0.10 * sin(clock * 0.9 + b[2])
			b[0].rotation.z = 0.035 * sin(clock * 0.7 + b[2])
			b[0].rotation.x = 0.02 * sin(clock * 0.9 + b[2] + 1.0)
		elif b[1] == "slab": b[0].position.y = b[3] + 0.5 * sin(clock * 0.7 + b[2])
		else:
			var z := lerpf(2.0, HEAD + 6.0, 0.5 + 0.5 * sin(clock * 0.06 + b[2]))
			b[0].position = Vector3(b[3], ground(b[3], z) + 0.35, z)
	for p in people:
		if p.is_node_ready(): p.animate(dt)
	if giant and giant.is_node_ready(): giant.animate(dt)

func _sky() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("sal_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.40
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("c4e6e0")
	env.fog_depth_begin = 85.0
	env.fog_depth_end = 330.0
	env.fog_density = 0.62
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 40, 0)
	sun.light_color = Color("fff0d0")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _c(tint: String, shade: Color, more := {}) -> ShaderMaterial:
	var key := [tint, shade, more]
	if not mixed.has(key):
		var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
		p.merge(more, true)
		mixed[key] = Looks.toon(p)
	return mixed[key]

func _looks() -> void:
	var white := _c("fff6e6", Color(0.66, 0.64, 0.84))
	var stone := _c("c9b8a8", Color(0.58, 0.52, 0.72), {"moss": 0.45})
	var pale := _c("eadcc4", Color(0.62, 0.56, 0.74), {"moss": 0.2})
	var iron := _c("2f3348", Color(0.52, 0.50, 0.72), {"gloss": 0.3})
	var roof := _c("e0703f", Color(0.62, 0.42, 0.58))
	var ridge := _c("f09a62", Color(0.66, 0.46, 0.58))
	var gold := _c("f2b640", Color(0.70, 0.50, 0.50), {"gloss": 0.9})
	var pane := _c("35507c", Color(0.56, 0.58, 0.80), {"gloss": 0.7})
	var warm := Looks.shader("glow.gdshader", {"tint": Color("ffd68a"), "power": 1.1})
	var tile := Looks.shader("azulejo.gdshader")
	var dome := Looks.shader("azulejo.gdshader", {"tint": Color("3f86d8"), "paint": Color("fbf4e6"), "size": 1.0})
	var night := _c("33283f", Color(0.6, 0.55, 0.75))
	var bark := _c("8a6250", WOOD, {"moss": 0.6})
	var green := _c("4f9f48", LEAF)
	for k in ["a", "b", "c", "d", "e", "f"]:
		var n: String = "casa_" + k
		for p in {"_trim": white, "_stone": stone, "_glass": pane, "_iron": iron, "_roof": roof, "_ridge": ridge}.keys(): look[n + p] = {"_trim": white, "_stone": stone, "_glass": pane, "_iron": iron, "_roof": roof, "_ridge": ridge}[p]
	look.merge({"solar": white, "solar_trim": pale, "solar_stone": stone, "solar_glass": pane, "solar_iron": gold, "solar_roof": roof, "solar_ridge": ridge, "solar_door": _c("2f7f74", Color(0.46, 0.50, 0.70)),
		"church": _c("62b4e8", Color(0.56, 0.58, 0.86)), "church_trim": white, "church_stone": pale, "church_glass": warm, "church_door": _c("9c3a34", Color(0.54, 0.40, 0.58)), "church_gold": gold, "church_dark": night, "church_roof": roof, "church_ridge": ridge, "church_azul": dome,
		"market": _c("f7c64e", Color(0.68, 0.56, 0.62)), "market_trim": white, "market_stone": stone, "market_dark": night, "market_glass": pane, "market_roof": roof, "market_ridge": ridge, "market_gold": gold, "market_iron": iron, "market_awn": _c("e8543f", Color(0.62, 0.42, 0.60)), "market_awn2": white,
		"stump": pale, "stump_rib": white, "stump_stone": stone, "stump_dark": night, "stump_iron": _c("8a4a3a", WOOD), "stump_glass": pane, "stump_door": gold, "stump_trim": pale, "shard": pale, "shard_rib": white, "shard_dark": night, "shard_glass": pane, "shard_iron": _c("8a4a3a", WOOD),
		"footbridge": pale, "footbridge_rib": white, "footbridge_roof": roof, "footbridge_iron": _c("8a4a3a", WOOD), "fort": pale, "fort_trim": white, "fort_floor": stone, "fort_lamp": warm, "fort_azul": dome, "fort_glass": pane, "fort_door": _c("2f7f74", Color(0.46, 0.50, 0.70)),
		"bandstand_stone": pale, "bandstand_iron": _c("2f8f7c", Color(0.46, 0.54, 0.74)), "bandstand_trim": white, "bandstand_roof": _c("f0705c", Color(0.64, 0.44, 0.62)), "bandstand_gold": gold, "fountain": pale, "fountain_water": _c("8fe6e8", Color(0.72, 0.84, 0.96), {"gloss": 0.8}),
		"drum": _c("f04e4a", Color(0.62, 0.42, 0.60)), "drum_skin": _c("fbeccb", Color(0.68, 0.58, 0.72)), "drum_iron": gold, "drum_band": _c("ffd24a", Color(0.76, 0.58, 0.55)), "lamp3": iron, "lamp3_glow": warm,
		"saveiro_rim": white, "saveiro_band": white, "saveiro_deck": _c("c88a54", WOOD), "saveiro_mast": _c("9a6a44", WOOD), "saveiro_jib": _c("fff4dc", Color(0.74, 0.70, 0.86)),
		"tramcar": _c("fbf0dc", WALL), "tramcar_trim": iron, "tramcar_glass": pane, "tramcar_roof": _c("2f7f9c", Color(0.46, 0.50, 0.72)), "tramcar_iron": iron,
		"arcade": white, "arcade_trim": pale, "arcade_stone": stone, "arcade_roof": roof, "arcade_azul": tile, "aviary": gold, "aviary_stone": white, "aviary_grass": _c("8cc84e", LEAF), "aviary_lamp": warm,
		"clod": _c("a8684a", Color(0.56, 0.42, 0.60), {"moss": 0.35}), "root": _c("7f9a5a", Color(0.46, 0.50, 0.66), {"moss": 0.8}), "bloom_cup": _c("a4cc62", Color(0.50, 0.60, 0.66), {"moss": 0.25}), "bloom_leaf": _c("74bc56", LEAF), "bloom_heart": _c("ffc23c", Color(0.80, 0.56, 0.50)), "bloom_thread": _c("fff0b0", Color(0.80, 0.68, 0.72)), "bloom_glow": Looks.shader("glow.gdshader", {"tint": Color("ffdc70"), "power": 1.5}),
		"horn_stem": _c("5aa04c", LEAF), "horn_leaf": _c("3f8f4e", LEAF), "horn_throat": _c("6a2458", Color(0.6, 0.45, 0.70)), "horn_glow": Looks.shader("glow.gdshader", {"tint": Color("fff0a0"), "power": 1.3}), "banana_stem": _c("a8b45a", LEAF), "banana_leaf": _c("7cc44a", LEAF), "fern": _c("58ac4a", LEAF), "ivy": green, "ivy_stem": bark, "ivy_bloom": _c("ff8ab4", Color(0.72, 0.52, 0.72)),
		"lily": green, "lily_bloom": _c("ff9ac0", Color(0.76, 0.58, 0.76)), "giant": bark, "giant_leaf": _c("3f8f48", LEAF), "jungle": bark, "palm": _c("a07a58", WOOD), "palm_nuts": _c("d89a4a", WOOD), "palm_leaf": _c("5fb44c", LEAF), "bush": _c("4c9c48", LEAF), "rock": _c("a88478", Color(0.56, 0.48, 0.68), {"moss": 0.7}), "beam": _c("8a5a40", WOOD),
		"crag1": _c("c07a58", Color(0.56, 0.42, 0.60), {"moss": 0.95}), "stall": _c("c88a54", WOOD), "stall_band": white, "stall_wood": _c("9a6a44", WOOD), "stall_red": _c("f0705c", WALL), "stall_gold": gold, "stall_fish": _c("8fc4d8", WALL), "crate": _c("c88a54", WOOD), "barrel": _c("a8704a", WOOD), "hoops": iron, "sign": _c("8a5a40", WOOD), "sign_paw": gold, "post": iron,
		"pot": _c("d8764a", Color(0.62, 0.44, 0.60)), "shrub": green, "blooms": _c("ff7a9c", Color(0.70, 0.50, 0.70)), "baskets": _c("e0a860", WOOD), "track": _c("7a564a", WOOD), "track_rail": _c("9a9cb0", iron.get_shader_parameter("shade"), {"gloss": 0.8}), "track_bed": stone, "bench": _c("b8784c", WOOD)}, true)
	look["crag2"] = look["crag1"]; look["crag3"] = look["crag1"]

func _hold(key: String, mat: Material, at: Transform3D) -> void:
	var k := [key, mat, floori(at.origin.x / CELL), floori(at.origin.z / CELL)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)
## Puts every part of a thing in its place. more: other materials for some of its parts; without: parts to leave out. Things under a node of their own can move.
func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}, under: Node3D = null, without := [], stretch := Vector3.ONE) -> void:
	var place := Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(stretch * size), at)
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var part := n.trim_prefix(what)
		if part in without: continue
		var mat: Material = more.get(part, look.get(n))
		if mat == null: continue
		if under == null: _hold(n, mat, place); continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = mat
		m.transform = place
		under.add_child(m)
## The same for things that lean every way: lean holds turns round X, Y and Z.
func _toss(what: String, at: Vector3, lean: Vector3, more := {}) -> void:
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var mat: Material = more.get(n.trim_prefix(what), look.get(n))
		if mat: _hold(n, mat, Transform3D(Basis.from_euler(lean), at))
func _on(what: String, x: float, z: float, turn := 0.0, size := 1.0, more := {}) -> void: put(what, Vector3(x, ground(x, z), z), turn, size, more)
func _draw_herd() -> void:
	for k in herd:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = parts[k[0]]
		mm.instance_count = herd[k].size()
		for i in mm.instance_count: mm.set_instance_transform(i, herd[k][i])
		var all := MultiMeshInstance3D.new()
		all.multimesh = mm
		all.material_override = k[1]
		add_child(all)
func _mesh(st: SurfaceTool, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	add_child(m)
	return m
func _beam(a: Vector3, b: Vector3, thick: float, tint := "8a5a40", wide := -1.0) -> void:
	var y := b - a
	var x := (Vector3.UP.cross(y) if absf(y.normalized().y) < 0.98 else Vector3.RIGHT).normalized()
	_hold("beam", _c(tint, WOOD), Transform3D(Basis(x * (wide if wide > 0.0 else thick), y, x.cross(y.normalized()) * thick), (a + b) / 2.0))
func _box(low: Vector3, high: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
func _light(at: Vector3, reach: float, power := 0.6, tint := "ffc870") -> void:
	var o := OmniLight3D.new()
	o.position = at
	o.omni_range = reach
	o.light_energy = power
	o.light_color = Color(tint)
	add_child(o)

func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 0.65; var nx := ceili(230.0 / step); var nz := ceili(190.0 / step)
	var high := PackedFloat32Array()
	for j in nz + 1:
		for i in nx + 1: high.append(ground(-112.0 + i * step, 30.0 - j * step))
	for j in nz + 1:
		for i in nx + 1:
			var x := -112.0 + i * step; var z := 30.0 - j * step; var k := j * (nx + 1) + i
			st.set_normal(Vector3(high[k - 1 if i else k] - high[k + 1 if i < nx else k], 2.0 * step, high[k + nx + 1 if j < nz else k] - high[k - nx - 1 if j else k]).normalized())
			st.set_color(paving(x, z))
			st.add_vertex(Vector3(x, high[k], z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]: st.add_index(k)
	_mesh(st, Looks.shader("sal_ground.gdshader"))
	var sea := MeshInstance3D.new()
	sea.mesh = PlaneMesh.new()
	sea.mesh.size = Vector2(900, 620)
	sea.position = Vector3(0, -1.6, 325)
	sea.material_override = Looks.shader("sea.gdshader", {"clear": Color("7fe8d4"), "mid": Color("2fb8c0"), "deep": Color("1f7fae"), "haze": Color("b4e4e4")})
	add_child(sea)

func _cliffs() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var piece := func(x: float, y: float, z: float, turn: float, tall: float, wide := 1.0) -> void:
		put("crag%d" % rng.randi_range(1, 3), Vector3(x, y, z), turn + rng.randf_range(-0.12, 0.12), 1.0, {}, null, [], Vector3(wide * rng.randf_range(0.95, 1.12), tall / 8.0, 1.0))
		if rng.randf() < 0.6: put("ivy", Vector3(x, y + 0.1, z) + Basis(Vector3.UP, turn) * Vector3(rng.randf_range(-2, 2), 0, 2.0), turn, rng.randf_range(1.1, 1.7))
	var x := 12.0
	while x < 78.0:
		if absf(x - 22.0) > 2.0: piece.call(x, HIGH - 0.03, -7.2 - 0.7 * sin(x * 0.3), 0.0, HIGH + 1.0)
		x += 6.6
	piece.call(22.0, HIGH - 0.7, -7.0, 0.0, HIGH + 1.0)
	for z in [-10.0, -17.0, -24.0, -31.0, -38.0]: piece.call(9.4, HIGH - 0.05, z, -PI / 2, HIGH - ground(5.0, z) + 2.0)
	for z in [-63.0, -78.0, -85.0, -92.0]: piece.call(-28.2, TOP - 0.03, z, PI / 2, 9.4)
	for i in 5: piece.call(-31.0 - i * 6.0, TOP - 0.03, -62.3, 0.0, 10.0)
	for i in 14:                                               # the quay: a wall of stone against the sea
		_box(Vector3(-52 + i * 8.6, -5.0, SHORE - 0.6), Vector3(-52 + (i + 1) * 8.6, 0.06, SHORE + 0.9), look["casa_a_stone"])
		_box(Vector3(-52 + i * 8.6, 0.0, SHORE - 0.1), Vector3(-52 + (i + 1) * 8.6 - 0.05, 0.34, SHORE + 1.05), look["solar_trim"])
	for i in 13: _on("rock", -56.0 - i * 4.0, SHORE - 1.5 - i * 0.8 + 2.0 * sin(i * 2.0), i, 1.3 + 0.5 * sin(i * 1.7))
	for i in 9: put("rock", Vector3(72.0 + i * 4.5, -0.8, SHORE - 0.5 - 0.6 * i), i, 1.6)

func _house(kind: String, x: float, z: float, turn: float, paint: int, door: int) -> void:
	var half: float = {"casa_a": 2.5, "casa_b": 3.6, "casa_c": 3.1, "casa_d": 3.2, "casa_e": 2.2, "casa_f": 2.6}[kind]
	var b := Basis(Vector3.UP, turn); var y := -99.0
	for k in [-1.0, 0.0, 1.0]:
		var p := Vector3(x, 0, z) + b * Vector3(half * k * 0.8, 0, 3.3)
		y = maxf(y, ground(p.x, p.z))
	var coat: Material = look["arcade_azul"] if kind == "casa_d" and paint == 6 else _c(PAINT[paint], WALL)
	put(kind, Vector3(x, y, z), turn, 1.0, {"": coat, "_door": _c(DOORS[door], Color(0.48, 0.46, 0.68))})
	placed.append([x, z, turn, half, 3.0, y])
func _houses() -> void:
	for h in HOUSES: _house(h[0], h[1], h[2], h[3], h[4], h[5])
	var kinds := ["casa_c", "casa_a", "casa_b", "casa_f", "casa_e", "casa_d", "casa_c", "casa_b", "casa_a"]
	var wide := {"casa_a": 2.5, "casa_b": 3.6, "casa_c": 3.1, "casa_d": 3.2, "casa_e": 2.2, "casa_f": 2.6}
	for side in [-1, 1]:                                        # both sides of the steep street
		var z := -4.6 if side < 0 else -4.0
		for i in 8:
			var kind: String = kinds[(i + (4 if side > 0 else 0)) % kinds.size()]
			z -= wide[kind]
			if z < HEAD + 5.0: break
			var deep: float = {"casa_b": 3.2, "casa_d": 3.1, "casa_e": 2.6}.get(kind, 3.0)
			_house(kind, street(z) + side * (5.6 + deep), z, -side * PI / 2 + atan(3.4 * 0.075 * cos((z - 4.0) * 0.075)), 6 if kind == "casa_d" else (i * 3 + side + 3) % 10, i % 6)
			z -= wide[kind] + 0.35
	var n := 0
	for r in [[-9.0, -27.0, -38.0], [-19.5, -26.0, -40.0], [-30.0, -25.6, -40.0], [-40.5, -26.0, -36.0], [-13.0, 4.0, 7.0], [-24.0, 5.0, 7.0]]:      # those behind, which look out to the sea
		var x: float = r[1]
		while x > r[2] and x < 7.5:
			var kind: String = ["casa_a", "casa_e", "casa_c", "casa_f", "casa_b"][n % 5]
			_house(kind, x, r[0] + 0.8 * sin(n * 2.0), 0.06 * sin(n * 1.7), (n * 7 + 1) % 10, n % 6)
			x += -(wide[kind] * 2.0 + 1.4)
			n += 1
			if r[1] > 0.0: break

func _harbour() -> void:
	put("market", Vector3(-33.0, 0, 13.0))
	put("fort", Vector3(52.0, 0.2, 62.0))
	for b in [[49.0, 50.4], [56.0, 73.0], [64.0, 60.0], [40.0, 62.0]]: put("rock", Vector3(b[0], -1.6, b[1]), b[0], 2.0)
	put("palm", Vector3(47.5, 4.0, 58.5), 0.4, 1.1); put("palm", Vector3(58.0, 4.0, 67.0), 2.4, 0.9)
	for k in [[-5.0, 14.0], [40.0, 12.0]]:                       # landing stages
		for i in 7:
			var z := SHORE + 1.0 + i * 1.6
			_box(Vector3(k[0] - 1.6, 0.0, z), Vector3(k[0] + 1.6, 0.14, z + 1.5), look["saveiro_deck"])
			if i % 2 == 0: for s in [-1, 1]: _beam(Vector3(k[0] + s * 1.5, -5.0, z + 0.7), Vector3(k[0] + s * 1.5, 0.8, z + 0.7), 0.28)
	for b in BOATS:
		var boat := Node3D.new()
		add_child(boat)
		put("saveiro", Vector3.ZERO, 0.0, b[5], {"": _c(b[3], WALL), "_sail": _c(b[4], Color(0.74, 0.68, 0.84))}, boat)
		boat.position = Vector3(b[0], -1.55, b[1])
		boat.rotation.y = b[2]
		moving.append([boat, "boat", b[0]])
	for s in [[-14.0, 20.0, 2.9], [-7.6, 21.0, 3.3], [9.0, 19.8, 3.1], [33.0, 20.4, 3.2], [55.0, 19.8, 3.0]]: _on("stall", s[0], s[1], s[2])
	for s in [[-16.4, 19.0], [-10.8, 21.8], [6.4, 21.0], [35.8, 21.6], [36.6, 20.4], [-46.4, 21.0]]: _on("crate", s[0], s[1], s[0]); _on("barrel", s[0] + 1.1, s[1] + 0.5); _on("hoops", s[0] + 1.1, s[1] + 0.5); _on("baskets", s[0] - 1.2, s[1] + 0.4, s[1])
	for p in [[-3.0, 11.0, 1.1], [13.4, 13.6, 1.25], [38.0, 11.0, 1.2], [50.0, 13.0, 1.05], [62.0, 12.0, 1.3], [-19.4, 12.4, 1.2], [-47.6, 10.0, 1.3], [-56.0, 12.0, 1.4], [70.0, 14.0, 1.3]]: _on("palm", p[0], p[1], p[0] * 2.0, p[2])
	put("sign", Vector3(-20.6, 2.9, 18.0), 0.0, 1.4, {"_moon": null}); put("post", Vector3(-20.6, 0.4, 17.4))
	for l in LAMPS:
		_on("lamp3", l[0], l[1], l[0])

## What is left of the great lift: its foot on the quay, a piece of the shaft, and the footbridge that leads into the air.
func _lift() -> void:
	put("stump", Vector3(22.0, 0, 9.4))
	put("shard", Vector3(29.4, -0.35, 13.6), 0.25); put("shard", Vector3(20.0, -2.9, 33.0), 1.9)
	put("footbridge", Vector3(22.0, HIGH + 0.02, -6.4))
	put("ivy", Vector3(20.3, HIGH, 0.0), -PI / 2, 1.1); put("ivy", Vector3(22.0, 6.2, 12.2), 0.0, 1.05); put("ivy", Vector3(24.8, 6.6, 9.4), PI / 2, 1.0); put("ivy", Vector3(23.9, HIGH - 0.2, -2.0), PI / 2, 0.9)
	for r in [[18.0, 12.6, 0.7], [26.2, 10.6, 0.9], [25.0, 15.2, 0.6], [32.4, 11.0, 0.8]]: put("rock", Vector3(r[0], 0, r[1]), r[0], r[2], {"": look["stump"]})
	for f in [[10.4, 20.0], [24.0, 35.0]]: _rail(Vector3(f[0], HIGH, -6.0), Vector3(f[1], HIGH, -6.0))

## A white railing with coloured ribbons that people have tied to it for a wish.
func _rail(a: Vector3, b: Vector3) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 1.6)); var side := (b - a).normalized()
	for i in n + 1: _beam(a.lerp(b, float(i) / n) - Vector3(0, 0.3, 0), a.lerp(b, float(i) / n) + Vector3(0, 1.1, 0), 0.16, "fff6e6")
	for y in [0.55, 1.05]: _beam(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.09, "fff6e6")
	var strips := {}
	for i in int(a.distance_to(b) / 0.16):
		var k := i * 7 % 6
		if not strips.has(k): strips[k] = SurfaceTool.new(); strips[k].begin(Mesh.PRIMITIVE_TRIANGLES)
		var p := a + side * (i * 0.16 + 0.05) + Vector3(0, 1.08 if i % 3 else 0.58, 0.07 if i % 2 else -0.07); var l := 0.45 + 0.25 * absf(sin(i * 2.3))
		for v in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: strips[k].set_normal(Vector3.BACK); strips[k].set_uv(Vector2(i + v[0], v[1])); strips[k].add_vertex(p + side * 0.055 * v[0] - Vector3(0, l * v[1], 0))
	for k in strips: _mesh(strips[k], _c(["f04e4a", "ffd24a", "38a8c8", "5fb44c", "ff8ab4", "fff6e6"][k], Color(0.72, 0.64, 0.80), {"cloth": 0.16}))

## A string from a to b with little flags, or with washing.
func _string(a: Vector3, b: Vector3, washing := false, sag := 0.9) -> void:
	var n := roundi(a.distance_to(b) / (0.95 if washing else 0.42)); var tools := {}
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in 8: _beam(at.call(i / 8.0), at.call((i + 1) / 8.0), 0.03, "fff6e6")
	for i in n:
		var k := i % 4; var p: Vector3 = at.call((i + 0.1) / n); var q: Vector3 = at.call((i + 0.9) / n)
		if not tools.has(k): tools[k] = SurfaceTool.new(); tools[k].begin(Mesh.PRIMITIVE_TRIANGLES)
		var l := 0.8 + 0.35 * (i % 3) if washing else 0.5; var m := (p + q) / 2.0 - Vector3(0, l, 0)
		var tri := [[p, 0.0], [q, 0.0], [p - Vector3(0, l, 0), 1.0], [q, 0.0], [q - Vector3(0, l, 0), 1.0], [p - Vector3(0, l, 0), 1.0]] if washing else [[p, 0.0], [q, 0.0], [m, 1.0]]
		for v in tri: tools[k].set_normal((b - a).cross(Vector3.UP).normalized()); tools[k].set_uv(Vector2(i, v[1])); tools[k].add_vertex(v[0])
	for k in tools: _mesh(tools[k], _c((["fff6e6", "8fd0e0", "f6c844", "f39ab0"] if washing else ["f04e4a", "ffd24a", "38a8c8", "5fb44c"])[k], Color(0.70, 0.62, 0.80), {"cloth": 0.14}))

func _slope() -> void:
	for i in 9:                                                  # flags across the street
		var z := -7.5 - i * 5.0; var y := ground(street(z), z) + 6.0 + 0.6 * sin(i * 2.0)
		if i % 4 == 2: _string(Vector3(street(z) - 5.4, y, z), Vector3(street(z) + 5.4, y + 0.6, z - 1.5), true, 0.5)
		else: _string(Vector3(street(z) - 5.5, y, z), Vector3(street(z) + 5.5, y + 0.4, z - 2.0 + 4.0 * (i % 2)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 26:                                                 # pots, drums and ferns along the walls
		var z := -4.0 - i * 1.75; var s := -1.0 if i % 2 else 1.0; var x := street(z) + s * rng.randf_range(4.2, 4.7)
		match i % 5:
			0, 3: _on("pot", x, z, i); _on("shrub", x, z, i); _on("blooms", x, z, i)
			1: _on("fern", x, z, i, 0.8)
			2: _on("banana", x, z, i, 0.62)
			4: _on("drum", x, z, i, 0.85, {"": _c(PAINT[i % 10], WALL)})
	for x in [-23.6]:                                            # the little train that climbs beside the street
		for i in 18:
			var z := 3.0 - i * 3.0
			var a := Vector3(x, ground(x, z), z); var b := Vector3(x, ground(x, z - 3.0), z - 3.0)
			for s in [-0.85, 0.85]: _beam(a + Vector3(s, 0.30, 0), b + Vector3(s, 0.30, 0), 0.12, "9a9cb0")
			for k in 4: var p := a.lerp(b, (k + 0.5) / 4.0); _beam(p + Vector3(-1.3, 0.14, 0), p + Vector3(1.3, 0.14, 0), 0.22, "7a564a")
		var car := Node3D.new()
		add_child(car)
		put("tramcar", Vector3.ZERO, 0.0, 1.0, {"_band": _c("e8543f", Color(0.62, 0.42, 0.60))}, car)
		moving.append([car, "train", 2.4, x])

func _square() -> void:
	_toss("church", Vector3(-2.0, HIGH + 1.6, -83.0), Vector3(-0.07, 0.05, -0.13))
	for i in 16: _on("rock", -11.0 + i * 1.25, -76.0 - 1.3 * sin(i * 1.9), i, 1.3 + 0.5 * sin(i * 2.7), {"": look["clod"]})
	_toss("bandstand", Vector3(-17.5, HIGH + 7.4, -63.6), Vector3(0.1, 0.5, 0.34))
	_toss("fountain", Vector3(7.8, HIGH + 1.3, -66.5), Vector3(0.12, 0.0, -0.30))
	for i in 9: var a := i * 2.4; _toss("drum", Vector3(CORE.x + (11.0 + i % 3) * sin(a), HIGH + 4.0 + i * 1.9, CORE.y + (11.0 + i % 3) * cos(a)), Vector3(i, i * 2.0, i * 0.7), {"": _c(PAINT[[1, 2, 0, 4, 5, 7, 8, 9, 3][i]], WALL)})      # the drums still fly
	for s in [[8.8, -70.6, -1.2], [-15.0, -70.0, 1.4]]: _on("bench", s[0], s[1], s[2], 1.2)
	for p in [[11.4, -62.0], [11.6, -66.0], [-16.6, -62.6]]: _on("pot", p[0], p[1], 0.0, 1.5); _on("shrub", p[0], p[1], 0.0, 1.5); _on("blooms", p[0], p[1], 0.0, 1.5)
	for to in [Vector3(-18.6, 23.0, -80.0), Vector3(13.8, 21.5, -69.0), Vector3(13.6, 22.0, -76.0)]: _string(Vector3(CORE.x, HIGH + 11.0, CORE.y), to, false, 1.2)      # what is left of the flags
	_on("giant", 21.0, -92.0, 0.7, 1.12); put("giant_leaf", Vector3(21.0, ground(21.0, -92.0), -92.0), 0.7, 1.12)
	for i in 32: var y := HIGH + (i + 1) * 0.25; _box(Vector3(STEPS.position.x, HIGH - 0.6, STEPS.position.y), Vector3(STEPS.end.x - 1.0 - i * 12.0 / 32.0, y + 0.02, STEPS.end.y), look["solar_trim"])
	for z in [STEPS.position.y - 0.3, STEPS.end.y + 0.3]:
		for i in 7:
			var x := STEPS.end.x - 1.0 - i * 2.0; var y := HIGH + 1.4 + i * 1.333
			_box(Vector3(x - 2.0, HIGH - 0.5, z - 0.35), Vector3(x, y, z + 0.35), look["arcade_azul"]); _box(Vector3(x - 2.05, y, z - 0.45), Vector3(x + 0.05, y + 0.18, z + 0.45), look["solar_trim"])
			if i % 3 == 0: put("pot", Vector3(x - 1.0, y + 0.18, z), 0.0, 1.0); put("shrub", Vector3(x - 1.0, y + 0.18, z)); put("blooms", Vector3(x - 1.0, y + 0.18, z))

## The Concord's garden, white and quiet, with a golden cage as big as a house in the middle: the holy child lives in it.
func _garden() -> void:
	put("aviary", Vector3(-41.5, TOP, -79.5), PI / 2)
	put("palm", Vector3(-43.6, TOP + 0.7, -80.6), 1.0, 0.85); put("banana", Vector3(-41.0, TOP + 0.7, -83.0), 0.6, 0.9); put("horn", Vector3(-44.2, TOP + 0.6, -77.4), 1.6, 0.8, {"": _c("fff0c8", Color(0.74, 0.66, 0.84)), "_in": _c("ffd24a", Color(0.76, 0.58, 0.55))})
	put("swing", Vector3(-39.4, TOP + 0.8, -78.6), PI / 2, 1.0, {"": look["aviary"], "_seat": look["stall_red"], "_chain": look["aviary"]})
	put("solar", Vector3(-52.6, TOP, -79.5), PI / 2)
	for i in 6: put("arcade", Vector3(-48.6 + i * 3.4, TOP, -94.2))
	for i in 5: put("arcade", Vector3(-45.6 + i * 3.4, TOP, -64.2), PI)
	for i in 10:
		var a := i * TAU / 10.0 + 0.3; var p := Vector2(-41.5 + 10.4 * sin(a), -79.5 + 10.4 * cos(a))
		if absf(a - PI / 2) < 0.5: continue
		_on("bush", p.x, p.y, a, 0.8, {"": _c("7cc44a", LEAF)})
		if i % 2: _on("horn", p.x + 0.9, p.y + 0.7, a, 0.42, {"": _c("e8dcc0", Color(0.70, 0.64, 0.82)), "_in": _c("fff8ea", Color(0.78, 0.74, 0.88)), "_throat": look["aviary"]})
	for z in [-63.0, -91.0]: _on("palm", -32.0, z, z, 1.1)
	for z in [[-97.0, -74.0], [-65.0, -62.0]]: _rail(Vector3(-28.6, TOP, z[0]), Vector3(-28.6, TOP, z[1]))

## Where Ladeira set its foot: a hole with toes, houses broken at its edge, and a pool that is already full of life.
func _footprint() -> void:
	var pool := MeshInstance3D.new()
	pool.mesh = PlaneMesh.new()
	pool.mesh.size = Vector2(44, 46)
	pool.position = Vector3(PRINT.x, HIGH - 5.7, PRINT.y - 4.0)
	pool.material_override = Looks.shader("sea.gdshader", {"clear": Color("8ff0d8"), "mid": Color("38c0b4"), "deep": Color("1f8f9c"), "haze": Color("b4e4e4")})
	add_child(pool)
	for h in [["casa_c", 36.4, -23.6, -1.3, 0.10, -0.24, 0], ["casa_b", 47.0, -14.6, 0.2, -0.20, 0.06, 1], ["casa_a", 66.6, -47.0, -1.0, 0.12, 0.26, 4], ["casa_f", 58.0, -14.4, -0.2, -0.12, -0.10, 3]]:      # houses that lean into it
		var y := ground(h[1], h[2]) - 0.7
		placed.append([h[1], h[2], h[3], 3.4, 3.2, y])
		_toss(h[0], Vector3(h[1], y, h[2]), Vector3(h[4], h[3], h[5]), {"": _c(PAINT[h[6]], WALL, {"moss": 0.6}), "_door": look["casa_a_iron"]})
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var a := rng.randf() * TAU; var q := PRINT + Vector2(cos(a) * 15.0, sin(a) * 12.5) * rng.randf_range(0.90, 1.22)
		if print_at(q.x, q.y) < 0.86: continue
		if i % 4 == 0: _on("rock", q.x, q.y, a, rng.randf_range(0.5, 1.1), {"": _c("d8764a" if i % 8 else "fff6e6", WALL)})
		else: _on(["fern", "banana", "bush"][i % 3], q.x, q.y, a, rng.randf_range(0.8, 1.3))
	for i in 12: put("lily", Vector3(PRINT.x + 9.0 * sin(i * 2.4), HIGH - 5.62, PRINT.y - 2.0 + 8.0 * cos(i * 2.4 + 0.4)), i, 0.7 + 0.3 * sin(i * 1.3))

func _jungle() -> void:
	var tints := []
	for t in ["3f9448", "58ac4a", "2f8456", "7cbc4a"]: tints.append(_c(t, LEAF))
	var pinks := [["d8407c", "ff9ac4"], ["d85a30", "ffb24a"], ["8a48c8", "cf9aff"], ["c83440", "ff7a6a"]]
	for i in HORNS.size():
		var h: Array = HORNS[i]; var c: Array = pinks[i % 4]
		_on("horn", h[0], h[1], h[2], h[3] * 2.7, {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	var made := 0; var tries := 0
	while made < 620 and tries < 12000:
		tries += 1
		var x := rng.randf_range(-108, 116); var z := rng.randf_range(-156, 22)
		var town := x > -36.0 and x < 36.0 and z > -100.0 or z > -3.0 and x > -54.0 and x < 70.0 or inside(GARDEN.grow(2.0), x, z) > 0.0 or print_at(x, z) < 1.25 or x > 30.0 and x < 68.0 and z > -60.0
		if town: continue
		var y := ground(x, z)
		if y < 0.0: continue
		var size := rng.randf_range(0.85, 1.5)
		match rng.randi() % 8:
			0: put("palm", Vector3(x, y - 0.2, z), rng.randf() * TAU, size * 1.15)
			1: put("horn", Vector3(x, y, z), rng.randf_range(-0.8, 0.8), size * 3.6, {"": _c(pinks[made % 4][0], Color(0.66, 0.48, 0.72)), "_in": _c(pinks[made % 4][1], Color(0.78, 0.62, 0.70))})
			2: put("banana", Vector3(x, y, z), rng.randf() * TAU, size * 1.3)
			_: put("jungle", Vector3(x, y - 0.3, z), rng.randf() * TAU, size); put("jungle_leaf", Vector3(x, y - 0.3, z), made * 1.3, size, {"": tints[made % 4]})
		made += 1
	made = 0; tries = 0
	while made < 150 and tries < 5000:                          # what has grown between the houses
		tries += 1
		var x := rng.randf_range(-46, 40); var z := rng.randf_range(-98, 0)
		var c := paving(x, z)
		if maxf(c.r, maxf(c.g, c.b)) > 0.44 or print_at(x, z) < 1.1 or absf(x + 23.6) < 2.6 or inside(GARDEN, x, z) > 0.0 or absf(x + 2.0) < 12.0 and z < -72.0 and z > -99.0 or core_at(x, z) < 2.0: continue
		var free := true
		for p in placed: if Vector2(x - p[0], z - p[1]).length() < 4.3: free = false
		if not free: continue
		match made % 6:
			0: _on("jungle", x, z, x, 0.9); _on("jungle_leaf", x, z, z, 0.9, {"": tints[made % 4]})
			1: _on("palm", x, z, x, 1.1)
			2, 3: _on("banana", x, z, x, rng.randf_range(0.8, 1.2))
			_: _on("bush", x, z, x, rng.randf_range(0.7, 1.1))
		made += 1
	for i in placed.size():                                      # creepers on some of the walls
		if i % 3: continue
		var p: Array = placed[i]; var b := Basis(Vector3.UP, p[2])
		put("ivy", Vector3(p[0], p[5] + 6.3, p[1]) + b * Vector3(p[3] + 0.08, 0, 0.6), p[2] + PI / 2, 1.0); put("ivy", Vector3(p[0], p[5] + 6.5, p[1]) + b * Vector3(p[3] * 0.72, 0, p[4] + 0.12), p[2], 0.5)

## A smooth tube through the points, thick at its start and thin at its end.
func _root(points: Array, thick: float, end := 0.35, mat: Material = null) -> void:
	var st := SurfaceTool.new(); var n := points.size(); var rows := (n - 1) * 7 + 1; var u := Vector3.ZERO; var line := []
	for i in rows:
		var k := mini(i / 7, n - 2); var t := i / 7.0 - k
		line.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], t))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows:
		var along: Vector3 = (line[mini(i + 1, rows - 1)] - line[maxi(i - 1, 0)]).normalized()
		u = (Vector3.UP.cross(along) if absf(along.y) < 0.9 else Vector3.RIGHT.cross(along)) if i == 0 else u
		u = (u - along * u.dot(along)).normalized()
		var v := along.cross(u); var wide := thick * lerpf(1.0, end, float(i) / (rows - 1)) * (1.0 + 0.10 * sin(i * 1.3))
		for j in 13:
			var a := j * TAU / 12.0; var out := u * cos(a) + v * sin(a)
			st.set_normal(out); st.add_vertex(line[i] + out * wide * (1.0 + 0.09 * sin(a * 3.0 + i * 0.35)))
	for i in rows - 1:
		for j in 12:
			var a := i * 13 + j
			for k in [a, a + 13, a + 1, a + 1, a + 13, a + 14]: st.add_index(k)
	_mesh(st, mat if mat else look["root"])

## The great white flower and what it does to the town.
func _flower() -> void:
	var foot := Vector3(CORE.x, HIGH - 1.0, CORE.y)
	_root([foot, foot + Vector3(-1.5, 11, -2), foot + Vector3(-2.5, 26, -4.5), HEART + Vector3(-1.0, -17.0, -9.5), HEART - Basis(Vector3.RIGHT, 0.86).y * 5.0], 5.0, 0.9, look["bloom_cup"])
	for k in 4:                                                  # vines that climb round the stalk
		var turns := []
		for i in 12: var t := i / 11.0; var a := k * TAU / 4.0 + t * 5.0; var wide := lerpf(6.6, 4.8, t) ; turns.append(foot + Vector3(-2.5 * sin(t * 2.0) + wide * cos(a), -1.5 + t * (26.0 + 3.0 * k), -3.5 * sin(t * 1.8) + wide * sin(a)))
		_root(turns, 1.0, 0.3)
	var head := Node3D.new()
	head.position = HEART
	head.rotation = Vector3(0.86, 0.12, 0.0)
	head.scale = Vector3.ONE * 1.5
	add_child(head)
	put("bloom", Vector3.ZERO, 0.0, 1.0, {}, head)
	for ring in [["petal1", 9, 0.0, 30.0, 1.0], ["petal2", 8, 0.3, 25.0, 0.7], ["petal3", 6, 0.1, 17.0, 0.4]]:
		var mat := Looks.shader("sal_bloom.gdshader", {"reach": ring[3], "sway": ring[4]})
		for i: int in ring[1]:
			var a: float = ring[2] + i * TAU / ring[1]; var size := 1.0 + 0.09 * sin(i * 2.7 + ring[2])
			put(ring[0], Vector3(sin(a) * 4.0, -0.6 + 0.35 * (i % 2), cos(a) * 4.0), a, size, {"": mat}, head)
	_light(HEART + head.basis.y * 9.0, 50.0, 1.6, "ffd070"); _light(foot + Vector3(0, 9, 9), 16.0, 0.7, "ffe0a0")
	for r in ROOTS:
		var line := []
		for i in range(1, r.size()): line.append(Vector3(r[i][0], ground(r[i][0], r[i][2]) + r[i][1], r[i][2]))
		_root(line, r[0], 0.55)
		for i in [0, line.size() - 1]:                           # torn earth where it goes in and comes out
			if r[i + 1][1] < 0.0: for k in 7: var a: float = k * TAU / 7.0 + r[0]; var q: Vector2 = Vector2(line[i].x, line[i].z).lerp(Vector2(line[absi(i - 1)].x, line[absi(i - 1)].z), 0.3) + Vector2(cos(a), sin(a)) * r[0] * 1.6; _on("rock", q.x, q.y, a, 0.7 + 0.25 * sin(k * 2.0), {"": look["clod"]})
	for arm in ARMS:
		var line := []
		for p in arm[1]: line.append(Vector3(p[0], p[1], p[2]))
		var hold: Vector3 = arm[3]; var last: Vector3 = line[-1]; var from := atan2(last.x - hold.x, last.z - hold.z); var way := 1.0 if hold.x > 0.0 else -1.0
		for i in 9: var a := from + way * i * 0.8; line.append(hold + Basis.from_euler(arm[4]) * Vector3(sin(a) * 5.0, 0.2 + i * 0.85, cos(a) * 4.7))
		_root(line, arm[0], 0.25)
		_toss(arm[2], hold, arm[4], {"": look["arcade_azul"] if arm[5] == 6 else _c(PAINT[arm[5]], WALL), "_door": _c(DOORS[arm[5] % 6], Color(0.48, 0.46, 0.68))})
		for i in 5: var a := i * 1.3; _hold("rock", look["clod"], Transform3D(Basis.from_euler(Vector3(PI, a, 0)).scaled(Vector3.ONE * (2.3 - 0.2 * i)), hold + Vector3(1.7 * sin(a), -0.2, 1.5 * cos(a))))
	_root([Vector3(-10, -3, 9), Vector3(-9.5, 6, 11), Vector3(-1, 10.5, 14), Vector3(8.5, 11.6, 18), Vector3(14.6, 14, 20), Vector3(13.6, 17, 19), Vector3(10.6, 16, 17.5)], 1.6, 0.3)      # the one that reached the harbour, with a boat
	put("saveiro", Vector3(9.4, 13.3, 18.6), 0.9, 1.0, {"": _c("f04e4a", WALL), "_sail": _c("ffd98a", Color(0.74, 0.68, 0.84))})
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 44: _slab(rng, i)

## A piece of the square's paving that has broken loose. Its picture still fits the hole it came from.
func _slab(rng: RandomNumberGenerator, i: int) -> void:
	var a := i * 2.4 + rng.randf_range(-0.2, 0.2); var flies := i % 3 == 0; var out := rng.randf_range(7.5, 11.5)
	var home := Vector3(CORE.x + out * cos(a), 0, CORE.y + out * sin(a)); var wide := rng.randf_range(1.2, 2.6); var deep := rng.randf_range(0.5, 1.0)
	var st := SurfaceTool.new(); var rim := []
	for k in 6: var b := -k * TAU / 6.0; rim.append(home + Vector3(cos(b), 0, sin(b)) * wide * rng.randf_range(0.7, 1.1))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := func(p: Array, n: Vector3, c: Color) -> void:
		for v: Vector3 in p: st.set_normal(n); st.set_color(c); st.add_vertex(v)
	for k in 6:
		var p: Vector3 = rim[k]; var q: Vector3 = rim[(k + 1) % 6]; var low := Vector3(0, -deep, 0); var n := ((p + q) / 2.0 - home).normalized()
		tri.call([home, q, p], Vector3.UP, Color(0, 1, 0, 0)); tri.call([p, q, p + low], n, Color(0, 0, 0, 1)); tri.call([q, q + low, p + low], n, Color(0, 0, 0, 1)); tri.call([home + low * 1.8, p + low, q + low], Vector3.DOWN, Color(0, 0, 0, 1))
	var m := _mesh(st, Looks.shader("sal_ground.gdshader"))
	var to := Vector3(home.x, ground(home.x, home.z) + 0.6, home.z)
	if flies: to += Vector3(cos(a) * 3.0, rng.randf_range(4.0, 24.0), sin(a) * 3.0)
	var lean := Basis(Vector3(sin(a), 0, -cos(a)), rng.randf_range(0.25, 0.75) * (-1.0 if i % 2 else 1.0))
	m.transform = Transform3D(lean, to - lean * home)
	if flies: moving.append([m, "slab", i * 1.0, m.position.y])

## Pollen that the flowers sing out, and thin mist over the woods.
func _drifting() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.mesh.size = Vector2(0.09, 0.09)
	mm.instance_count = 700
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var air := MultiMeshInstance3D.new()
	air.multimesh = mm
	air.material_override = Looks.shader("sal_pollen.gdshader")
	air.custom_aabb = AABB(Vector3(-60, -5, -70), Vector3(120, 45, 110))
	air.position = Vector3(0, 0, -40)
	add_child(air)
	var petals := air.duplicate()
	petals.multimesh = mm.duplicate()
	petals.multimesh.mesh = QuadMesh.new()
	petals.multimesh.mesh.size = Vector2(0.75, 0.75)
	petals.multimesh.instance_count = 260
	for i in 260: petals.multimesh.set_instance_transform(i, Transform3D.IDENTITY)
	petals.material_override = Looks.shader("sal_pollen.gdshader", {"fall": 1.0})
	petals.position = Vector3(0, 6, -40)
	add_child(petals)

## The aspect asleep on the far side of the bay. Heavy, so only for pictures or where the bay is in view.
func add_giant() -> void:
	giant = load("res://showcase/ladeira.gd").new()
	giant.position = Vector3(-46, -1.0, 172)
	giant.rotation.y = 2.5
	giant.kneel = 1.0
	giant.asleep = true
	add_child(giant)
	var isle := MeshInstance3D.new()
	isle.mesh = SphereMesh.new()
	isle.position = Vector3(-46, -4.6, 176)
	isle.scale = Vector3(120, 9, 90)
	isle.material_override = _c("7cbc5a", LEAF, {"moss": 0.6})
	add_child(isle)

## Someone to look at: a person (hero, rook, olla ...) or a monster. y: where to stand when it is not on the ground.
func add_body(who: String, x: float, z: float, turn: float, size := 1.0, y := NAN) -> Node3D:
	var person := FileAccess.file_exists(DIR + who + "_body.glb") or ResourceLoader.exists(DIR + who + "_body.glb")
	var body: Node3D = (Person if person else Monster).new()
	if person: body.who = who
	else: body.species = who
	body.position = Vector3(x, ground(x, z) if is_nan(y) else y, z)
	body.rotation.y = turn
	body.scale = Vector3.ONE * size
	add_child(body)
	people.append(body)
	return body
