extends Node3D
## Salvador, the first city outside the dome, a design: a harbour, a steep street of coloured houses, a square with a church, and a jungle that sings. The aspect Ladeira tore its great lift out and left a footprint in the upper town.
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
const HOUSES := [["casa_b", 32.0, 0.6, 0.0, 0, 0], ["casa_c", 39.2, 0.8, 0.0, 2, 1], ["casa_d", 45.9, 0.6, 0.0, 6, 2], ["casa_a", 51.9, 0.8, 0.0, 3, 0], ["casa_f", 57.3, 0.6, 0.0, 5, 3], ["casa_b", 63.8, 0.8, 0.0, 4, 1],
	["casa_f", 11.2, 0.8, 0.0, 7, 0], ["casa_c", 5.2, 1.0, 0.0, 0, 2], ["casa_b", -1.8, 1.4, 0.0, 8, 1], ["casa_a", -22.0, 1.0, 0.0, 5, 0], ["casa_d", -28.2, 0.6, 0.0, 6, 1], ["casa_c", -35.0, 0.8, 0.0, 1, 3], ["casa_b", -42.2, 0.6, 0.0, 2, 1], ["casa_f", -49.0, 0.8, 0.0, 3, 2],
	["casa_d", 14.4, -13.0, 1.571, 6, 4], ["casa_a", 14.6, -19.4, 1.571, 1, 0], ["casa_b", 14.4, -26.2, 1.571, 4, 1], ["casa_f", 14.6, -33.2, 1.571, 9, 2], ["casa_c", 14.6, -39.6, 1.571, 0, 3], ["casa_b", 29.8, -12.6, -1.571, 2, 5], ["casa_c", 29.6, -19.8, -1.571, 3, 0], ["casa_f", 29.6, -26.0, -1.571, 0, 2],
	["casa_c", 17.0, -61.5, 0.0, 1, 0], ["casa_b", 24.2, -61.6, 0.0, 8, 1], ["casa_a", 30.8, -61.4, 0.0, 0, 3], ["casa_d", 37.0, -61.6, 0.0, 6, 2], ["casa_c", 16.6, -69.4, -1.571, 4, 1], ["casa_f", 16.8, -76.0, -1.571, 5, 0],
	["casa_c", -21.6, -58.6, 1.571, 5, 2], ["casa_a", -21.4, -80.4, 1.571, 8, 1], ["casa_d", -21.2, -86.6, 1.571, 6, 0]]
const LAMPS := [[-15.0, 9.0], [-7.0, 9.0], [4.0, 23.6], [16.0, 23.6], [30.0, 23.6], [46.0, 23.6], [-20.0, 23.6], [-42.0, 23.6], [18.2, -9.0], [25.8, -9.0], [18.6, -23.0], [25.4, -30.0], [18.4, -43.0], [-15.4, -56.0], [8.8, -57.0], [-15.2, -77.0], [10.4, -72.0], [30.0, -56.8]]
const HORNS := [[-20.4, 5.0, 0.6, 0.9], [-4.6, 5.0, -0.4, 1.1], [18.0, -4.0, 0.2, 1.2], [27.0, -3.6, -0.3, 1.0], [35.0, -41.0, -0.9, 1.5], [37.2, -46.6, -0.6, 1.1], [-18.4, -64.0, 1.2, 1.25], [-17.8, -75.6, 1.0, 1.5], [8.0, -88.6, 0.2, 1.4], [28.6, -83.0, -0.7, 1.7], [12.4, -86.4, -0.1, 0.9], [-30.0, -64.4, 0.9, 1.2], [-52.0, -66.0, 1.0, 1.6], [-51.0, -92.0, 0.9, 1.3], [66.0, -20.0, -1.3, 1.6], [69.0, -30.0, -1.4, 1.2], [36.4, -22.0, 1.2, 1.2], [-37.0, -8.0, 0.5, 1.6], [-40.0, -18.0, 0.7, 1.3], [-33.0, -45.0, 0.8, 1.6], [6.6, -46.6, -1.0, 1.1], [-26.4, -46.0, 0.8, 1.2]]
const BOATS := [[3.0, 36.0, 0.5, "f04e4a", "fff4dc", 1.0], [-14.0, 33.0, -0.35, "2f8fb8", "ffc24a", 1.05], [27.0, 41.0, 2.4, "f2b640", "f6705c", 1.1], [-36.0, 44.0, 0.9, "3f9a6a", "fff4dc", 1.15], [-62.0, 60.0, -1.0, "b0508c", "8fd0e0", 1.1], [12.0, 66.0, 1.9, "2f6f9c", "ffd98a", 1.1]]

var parts := {}
var look := {}
var mixed := {}               # materials made for one paint
var herd := {}                # [part, material, cell x, cell z] -> places
var placed := []              # what a body bumps into: x, z, turn, half width, half depth, height of its foot. The game reads it.
var clock := 0.0
var people: Array = []
var moving: Array = []        # boats and the little trains
var giant: Node3D

func street(z: float) -> float: return -12.0 + 3.4 * sin((z - 4.0) * 0.075)      # the middle of the steep street
func print_at(x: float, z: float) -> float:                                       # 1 at the edge of the footprint, 0 in its middle
	var d := 9.0
	for t in TOES: d = minf(d, Vector2((x - PRINT.x - t[0]) / t[2], (z - PRINT.y - t[1]) / t[3]).length())
	var whole := Vector2((x - PRINT.x) / 18.5, (z - PRINT.y + 6.0) / 19.5).length()
	return minf(d, lerpf(0.90, 9.0, smoothstep(0.80, 1.0, whole)))      # low ridges between the toes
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
	return lerpf(here, -5.0, smoothstep(SHORE, SHORE + 0.9, z))
## How far inside each paving: cobbles, waves, slabs, bare earth. See sal_ground.gdshader.
func paving(x: float, z: float) -> Color:
	var way := 5.0 - absf(x - street(z)) if z < FOOT + 1.0 and z > HEAD - 3.0 else -9.0
	way = maxf(way, maxf(inside(Rect2(18, -56, 8, 51), x, z), maxf(maxf(inside(Rect2(8, -58, 34, 9), x, z), inside(Rect2(24, -38, 13, 6), x, z)), inside(STEPS.grow(0.5), x, z))))
	way = maxf(way, inside(Rect2(-20, -56, 30, 7), x, z))
	var garden := inside(GARDEN.grow(-1.0), x, z)
	var walk := maxf(3.0 - absf(z + 69.5), 9.0 - Vector2(x + 41.5, z + 79.5).length())
	var bare := 1.5 - 6.0 * absf(print_at(x, z) - 1.1)
	return Color(0.5 + 0.1 * way, 0.5 + 0.1 * inside(Rect2(-17.5, -79.5, 31, 23.5), x, z), 0.5 + 0.1 * maxf(inside(Rect2(-52, 2.6, 120, 24), x, z), minf(garden, walk)), 0.5 + 0.1 * maxf(bare, way + 1.2))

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
	put("church", Vector3(-2.0, HIGH, -80.0))
	put("bandstand", Vector3(-8.6, HIGH, -66.0), 0.5)
	put("fountain", Vector3(4.6, HIGH, -64.0))
	for i in 7: var a := 0.4 + i * 0.32; _on("drum", -8.6 + 5.6 * sin(a), -66.0 + 5.6 * cos(a), i, 1.0 if i % 2 else 0.8, {"": _c(PAINT[[1, 2, 0, 4, 5, 7, 8][i]], WALL)})
	for s in [[8.8, -70.6, -1.2], [-15.0, -70.0, 1.4]]: _on("bench", s[0], s[1], s[2], 1.2)
	for p in [[11.4, -62.0], [11.6, -66.0], [-16.6, -62.6]]: _on("pot", p[0], p[1], 0.0, 1.5); _on("shrub", p[0], p[1], 0.0, 1.5); _on("blooms", p[0], p[1], 0.0, 1.5)
	var mast := Vector3(-8.6, HIGH + 7.6, -66.0)                 # flags from the bandstand to the houses
	for to in [Vector3(-18.6, 21.0, -59.0), Vector3(13.8, 21.5, -69.0), Vector3(13.6, 21.0, -59.4), Vector3(-10.0, 23.0, -80.0)]: _string(mast, to, false, 1.2)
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
		var b := Basis.from_euler(Vector3(h[4], h[3], h[5]))
		var y := ground(h[1], h[2]) - 0.7
		placed.append([h[1], h[2], h[3], 3.4, 3.2, y])
		for n: String in parts:
			if n != h[0] and not n.begins_with(h[0] + "_"): continue
			_hold(n, _c(PAINT[h[6]], WALL, {"moss": 0.6}) if n == h[0] else look["casa_a_iron"] if n.ends_with("_door") else look[n], Transform3D(b, Vector3(h[1], y, h[2])))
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
		_on("horn", h[0], h[1], h[2], h[3], {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})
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
			1: put("horn", Vector3(x, y, z), rng.randf_range(-0.8, 0.8), size * 1.7, {"": _c(pinks[made % 4][0], Color(0.66, 0.48, 0.72)), "_in": _c(pinks[made % 4][1], Color(0.78, 0.62, 0.70))})
			2: put("banana", Vector3(x, y, z), rng.randf() * TAU, size * 1.3)
			_: put("jungle", Vector3(x, y - 0.3, z), rng.randf() * TAU, size); put("jungle_leaf", Vector3(x, y - 0.3, z), made * 1.3, size, {"": tints[made % 4]})
		made += 1
	made = 0; tries = 0
	while made < 150 and tries < 5000:                          # what has grown between the houses
		tries += 1
		var x := rng.randf_range(-46, 40); var z := rng.randf_range(-98, 0)
		var c := paving(x, z)
		if maxf(c.r, maxf(c.g, c.b)) > 0.44 or print_at(x, z) < 1.1 or absf(x + 23.6) < 2.6 or inside(GARDEN, x, z) > 0.0 or absf(x + 2.0) < 9.4 and z < -79.0 and z > -99.0: continue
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
