extends Node3D
## What the first village grows by, a design: the millside to the west, the monsters' green to the east and the tram station behind the spring.
## Stands in the same coordinates as action/village.gd and is added beside it. The game builds it with action/outskirts.gd.

const Looks := preload("res://showcase/looks.gd")
const Village := preload("res://action/village.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
## New ground to walk on: x, z, width, depth. The first two open through the arches of the hall.
const LAND := [Rect2(-42, -104, 27, 40), Rect2(15, -104, 27, 40), Rect2(-14, -148, 28, 21)]
const STREAM := [Vector2(-25.4, -106.0), Vector2(-26.4, -96.0), Vector2(-25.8, -86.0), Vector2(-27.0, -76.0), Vector2(-25.6, -62.0)]
## x, z to x, z and half the width
const PATHS := [[-13, -68.8, -17, -69.6, 1.1], [-17, -69.6, -24, -79.6, 1.0], [-13, -80.0, -24, -80.0, 1.0], [-24, -80, -36, -80.6, 1.0], [-31, -80.6, -31.2, -87.6, 0.9], [-36, -80.6, -37.6, -92, 0.8], [-13, -97.6, -20, -95.4, 0.9], [-20, -95.4, -21.4, -81, 0.8],
	[13, -78.4, 24, -81.6, 1.1], [13, -97.6, 21.4, -96.6, 1.0], [21.4, -96.6, 24, -82, 0.9], [24, -81.6, 26, -71.0, 0.9], [24, -81.6, 36, -91, 0.8], [13, -68.8, 26, -70.6, 0.9], [26, -70.6, 39, -71.6, 1.0], [6.6, -124, 7.6, -134, 1.2]]
const YARD := Vector4(-15, -146.5, 15, -133.4)        # gravel round the station
## kind, x, z, turn
const HOUSES := [["taller", -38.6, -74.6, 1.2], ["cottage", -37.4, -96.4, 0.5], ["cottage", -19.0, -100.2, 0.35], ["cottage", 38.6, -98.0, -0.7]]
const DENS := [[29.4, -75.8, 0.12, 1.1, "79ad3f"], [34.4, -76.6, -0.10, 1.35, "94b83f"], [39.2, -76.4, -0.42, 1.0, "6aa04a"], [39.4, -85.6, -1.2, 1.05, "79ad3f"]]
const TREE := Vector3(29.6, 0, -84.6)
const MILL := Vector3(-31.0, 0, -90.4)
## Monsters the keeper looks after: species, x, z, turn, size
const GUESTS := [["parcoil", 27.4, -73.2, 0.2, 0.95], ["sodger", 31.8, -73.2, -0.2, 1.0], ["cobblekit", 22.0, -77.4, 0.4, 0.95], ["bottlenewt", 36.8, -73.4, -0.3, 1.0]]

var parts := {}
var look := {}
var clock := 0.0
var turns: Node3D
var guests: Array = []

func _ready() -> void:
	parts = Village.load_parts()
	look = Village.looks()
	for file in ["village_more", "seatown", "props"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_paths()
	_west()
	_east()
	_station()
	for h in HOUSES: all_of(h[0], Vector3(h[1], 0, h[2]), h[3])

func animate(dt: float) -> void:
	clock += dt
	if turns: turns.rotation.x = -clock * 0.7
	for g in guests: g.animate(dt)

func _c(tint: String, shade: Color, more := {}, ink := 1.6) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)

const WARM := Color(0.60, 0.50, 0.62)
const COOL := Color(0.52, 0.52, 0.72)
const LEAF := Color(0.44, 0.58, 0.62)
func _looks() -> void:
	for k in ["mill", "cabin"]:
		for n in ["wall", "stone", "wood", "roof", "door", "glass", "flowers", "petals", "tin"]: look[k + "_" + n] = look[("cottage" if k == "mill" else "taller") + "_" + n]
	look.mill_roof = _c("5c7fa0", Color(0.50, 0.46, 0.68), {"moss": 0.25})
	look.cabin_roof = _c("d06a34", Color(0.58, 0.44, 0.60), {"moss": 0.35})
	var wood := _c("9a6a44", WARM)
	var iron := _c("5a5f70", COOL, {"gloss": 0.4})
	var stone := _c("b8aa9a", COOL, {"moss": 0.5})
	var water := ShaderMaterial.new()
	water.shader = load("res://action/water.gdshader")
	var pane := func(c: Color) -> ShaderMaterial: return Looks.shader("glass.gdshader", {"tint": Color(c, 0.50), "ink": Color("4a5a60"), "shine": 0.5})
	look.merge({"wheel": wood, "trough": wood, "trough_water": _c("8fdcea", Color(0.6, 0.72, 0.86), {}, 0.0), "sacks": _c("e8d3a8", WARM), "forge": _c("7a4f35", WARM), "forge_roof": _c("6a6f86", Color(0.52, 0.46, 0.66), {"moss": 0.2}), "forge_stone": _c("b07a62", Color(0.56, 0.46, 0.62), {"moss": 0.2}), "forge_coals": Looks.shader("glow.gdshader", {"tint": Color("ff7a2a"), "power": 1.3}), "forge_iron": _c("8f98ac", COOL, {"gloss": 0.8}, 1.1), "forge_block": wood,
		"green_lead": _c("3f5a58", COOL, {"gloss": 0.3}, 1.0), "green_base": stone, "green_a": pane.call(Color("bff0e4")), "green_b": pane.call(Color("7fd0e8")), "green_c": pane.call(Color("ffd070")), "green_d": pane.call(Color("ff9ab0")),
		"den": _c("79ad3f", LEAF), "den_ring": stone, "den_door": _c("3f8f86", WARM), "den_dark": _c("2a2438", COOL, {}, 0.0), "den_flue": _c("c8683f", WARM), "den_blooms": _c("fff0b8", WARM, {}, 0.8), "hives": _c("f0c050", Color(0.66, 0.50, 0.50)), "hives_wood": wood,
		"tree": _c("8a5f42", Color(0.54, 0.44, 0.60)), "tree_crown": _c("86b83c", LEAF, {}, 2.0), "tree_deck": _c("b88a58", WARM), "tree_frame": wood, "station": stone, "station_edge": _c("ffd24a", WARM, {}, 0.0), "station_iron": _c("2f6a66", COOL, {"gloss": 0.4}, 1.2), "station_roof": _c("c8553a", Color(0.58, 0.42, 0.60), {"moss": 0.35}), "station_trim": _c("f4e8cc", WARM, {}, 1.2), "station_board": _c("2f5f94", Color(0.48, 0.48, 0.74)), "station_rim": _c("f4e8cc", WARM, {}, 1.0), "station_ink": _c("fff4dc", WARM, {}, 0.0),
		"rails": _c("8a6a5c", COOL, {"gloss": 0.4}, 1.0), "rails_ties": _c("7a5238", WARM, {}, 1.2), "stopper": wood, "stopper_band": _c("e8483c", WARM, {}, 0.0),
		"tram": _c("ffb52e", Color(0.66, 0.50, 0.58), {"gloss": 0.4}), "tram_top": _c("fff3d8", WARM), "tram_glass": _c("3f7f98", COOL, {"gloss": 1.0}, 0.0), "tram_roof": _c("d9dfe2", COOL), "tram_trim": iron, "tram_band": _c("c8372f", WARM, {}, 0.0), "tram_lamp": Looks.shader("glow.gdshader", {"tint": Color("ffe08a")}),
		"trunk": _c("8a5f42", Color(0.56, 0.46, 0.60)), "crown": _c("8cb944", LEAF), "bush": _c("71a43c", LEAF), "berries": _c("f0563a", WARM), "water": water, "crate": _c("c08a4c", WARM)}, true)

func put(names: Array, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := []
	for n in names:
		if not parts.has(n): continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = more.get(n, look.get(n))
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		if m.material_override.shader.resource_path.ends_with("glass.gdshader"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		made.append(m)
	return made
func all_of(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array: return put(parts.keys().filter(func(n): return n == what or n.begins_with(what + "_")), at, turn, size, more)
func _made(what: String, x: float, z: float, turn := 0.0, size := 1.0) -> void: put(Village.MADE_OF.get(what, [what]), Vector3(x, 0, z), turn, size)

func _paths() -> void:
	var runs := []
	var wide := []
	for p in PATHS:
		runs.append(Vector4(p[0], p[1], p[2], p[3]))
		wide.append(p[4])
	var m := MeshInstance3D.new()
	m.mesh = PlaneMesh.new()
	m.mesh.size = Vector2(92, 92)
	m.position = Vector3(0, 0.012, -106)
	m.material_override = Looks.shader("path.gdshader", {"runs": runs, "wide": wide, "count": runs.size(), "gravel": YARD})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	# the stream: a ribbon of water with stones along it
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := stream()
	for i in pts.size() - 1:
		var s: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[i]).orthogonal().normalized() * 1.45
		var e: Vector2 = (pts[mini(i + 2, pts.size() - 1)] - pts[i + 1]).orthogonal().normalized() * 1.45 if i < pts.size() - 2 else s
		for v in [pts[i] - s, pts[i] + s, pts[i + 1] + e, pts[i] - s, pts[i + 1] + e, pts[i + 1] - e]:
			st.set_normal(Vector3.UP)
			st.set_uv(v * 0.25)
			st.add_vertex(Vector3(v.x, 0.03, v.y))
		for k in [-1, 1]:
			var at: Vector2 = pts[i] + s * k * 1.10
			var stone := MeshInstance3D.new()
			stone.mesh = SphereMesh.new()
			stone.mesh.radius = 0.34 + 0.12 * sin(i * 2.3 + k)
			stone.mesh.height = stone.mesh.radius * 1.3
			stone.mesh.radial_segments = 9
			stone.mesh.rings = 4
			stone.position = Vector3(at.x, 0.05, at.y)
			stone.rotation.y = i * 1.7
			stone.material_override = look.den_ring
			add_child(stone)
	var water := MeshInstance3D.new()
	water.mesh = st.commit()
	water.name = "Stream"
	water.material_override = Looks.shader("stream.gdshader")
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

static func stream() -> Array:
	var curve := Curve2D.new()
	for i in STREAM.size():
		var t: Vector2 = (STREAM[mini(i + 1, STREAM.size() - 1)] - STREAM[maxi(i - 1, 0)]) * 0.18
		curve.add_point(STREAM[i], -t, t)
	var out := []
	for i in 45: out.append(curve.sample_baked(curve.get_baked_length() * i / 44.0))
	return out

func _west() -> void:
	all_of("mill", MILL, 0.0, 1.12)
	turns = Node3D.new()
	turns.position = MILL + Vector3(4.05, 1.55, 0.2)
	add_child(turns)
	for m in put(["wheel"], Vector3.ZERO): m.reparent(turns, false)
	for i in 4: put(["trough", "trough_water"], MILL + Vector3(4.05, 0, -2.6 - 3.0 * i))
	all_of("sacks", MILL + Vector3(1.6, 0, 3.2), 0.3)
	_made("barrel", MILL.x - 2.2, MILL.z + 2.9)
	for x in [-1.5, 1.5]: put(["deck", "deck_post"], Vector3(-26.4 + x, 0.16, -80.3), PI / 2, 1.0, {"deck": look.tree_deck, "deck_post": look.wheel})
	for z in [-1.7, 1.7]: put(["fence"], Vector3(-26.4, 0.10, -80.3 + z), 0.0, 1.15)
	all_of("forge", Vector3(-20.4, 0, -72.8), 1.15)
	_glow(Vector3(-21.2, 1.3, -71.2), "ff8a3a", 6.0)
	for p in [["barrel", -17.4, -76.0], ["crate", -23.0, -75.8]]: _made(p[0], p[1], p[2])
	for p in [["cabbage_bed", -34.2, -75.6, 0.1], ["pumpkin_bed", -34.0, -72.8, 0.0], ["cabbage_bed", -33.6, -98.6, 0.4], ["pumpkin_bed", -36.0, -86.0, 1.5], ["pumpkin_bed", -39.8, -86.2, 1.6], ["cabbage_bed", -38.0, -88.8, 0.0], ["hay", -33.0, -84.4, 0.4], ["hay", -34.2, -85.0, 1.2], ["bench", -22.8, -84.6, 1.4], ["pot", -36.9, -77.0, 0.0], ["pot", -21.2, -98.2, 0.0]]: _made(p[0], p[1], p[2], p[3] if p.size() > 3 else 0.0)
	_edge([[-42.5, -66, -42.5, -104], [-42, -104.6, -28, -104.6], [-22, -104.6, -15, -104.6], [-42, -64, -28.5, -64], [-22.5, -63.6, -17, -63.2]], 3)
	for p in [[-22.8, -91.6, 1.0], [-40.2, -80.6, 1.1], [-30.4, -68.6, 1.15]]: put(["trunk", "crown"], Vector3(p[0], 0, p[1]), p[0], p[2])

func _east() -> void:
	all_of("tree", TREE, 0.35, 1.15)
	all_of("cabin", TREE, 0.35, 1.15)
	for i in 5:
		var a := 0.35 + i * TAU / 5.0
		put(["lantern", "lantern_glow"], TREE + Vector3(sin(a) * 4.3, 5.55, cos(a) * 4.3), a, 1.5)
	_glow(TREE + Vector3(0.6, 4.6, 3.4), "ffb45a", 8.0)
	for d in DENS: all_of("den", Vector3(d[0], 0, d[1]), d[2], d[3], {"den": _c(d[4], LEAF), "den_door": _c(["3f8f86", "c8553a", "c9862f", "7a5a9a"][DENS.find(d)], WARM)})
	all_of("green", Vector3(21.6, 0, -92.0), -0.12, 1.15)
	for z in [-94.2, -91.6]:
		for x in [20.4, 22.8]: _made("pot", x, z, x, 1.0)
	_made("cabbage_bed", 26.4, -95.4, 0.1)
	_made("pumpkin_bed", 26.6, -98.4, 0.0)
	_made("pumpkin_bed", 30.2, -98.0, 0.1)
	all_of("hives", Vector3(33.6, 0, -96.4), 0.1)
	for p in [[17.6, -82.6, 0.2], [19.5, -83.0, 0.2], [19.0, -76.6, 0.2], [17.0, -76.4, 0.0], [30.0, -68.4, 0.05], [27.9, -68.3, 0.0], [25.8, -68.2, 0.0], [32.1, -68.5, 0.0], [34.2, -68.6, 0.0]]: _made("fence", p[0], p[1], p[2])
	for p in [[23.4, -73.6, 0.9], [35.2, -88.8, 2.3]]: _made("bench", p[0], p[1], p[2])
	for p in [[37.0, -82.4, 0.3], [32.0, -76.4, 1.2]]: _made("hay", p[0], p[1], p[2])
	_edge([[42.5, -66, 42.5, -104], [16, -104.6, 42, -104.6], [18, -63.6, 42, -63.8]], 8)
	_guests()

func _guests() -> void:
	for g in GUESTS:
		var m := Monster.new()
		m.species = g[0]
		m.position = Vector3(g[1], 0, g[2])
		m.rotation.y = g[3]
		m.scale = Vector3.ONE * g[4]
		add_child(m)
		guests.append(m)

## The old line to the sea. The tram waits until it can run again.
func _station() -> void:
	all_of("station", Vector3(-1.0, 0, -139.4), PI)
	for i in 14: all_of("rails", Vector3(-18.0 + i * 3.0, 0, -142.6))
	all_of("stopper", Vector3(-17.4, 0, -142.6))
	all_of("tram", Vector3(4.4, 0.16, -142.6), 0.0, 1.0)
	for p in [["bench", -3.4, -139.0, 0.0], ["barrel", 5.6, -138.4, 0.0], ["barrel", 6.4, -138.6, 0.0]]: put(Village.MADE_OF.get(p[0], [p[0]]), Vector3(p[1], 0.46, p[2]), p[3])
	for x in [-10.6, 9.6]: _made("pot", x, -136.8, x, 1.2)
	_edge([[-16.5, -130, -16.5, -140], [16.5, -130, 16.5, -140], [-14, -148.6, 8.4, -148.6], [14.6, -148.6, 22, -148.6], [-14, -129.4, 2.4, -129.4], [12.4, -129.4, 16, -129.4]], 13)
	_glow(Vector3(-1, 3.0, -139), "ffce7a", 7.0)

func _glow(at: Vector3, tint: String, far: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(tint)
	l.omni_range = far
	l.light_energy = 0.55
	l.position = at
	add_child(l)

## Hedges and trees along the outside.
func _edge(lines: Array, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for e in lines:
		var a := Vector2(e[0], e[1])
		var b := Vector2(e[2], e[3])
		var n := maxi(1, roundi(a.distance_to(b) / 3.0))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			put(["trunk", "crown"] if i % 4 == 1 else (["bush", "berries"] if i % 4 == 3 else ["bush"]), Vector3(p.x, 0, p.y), -(b - a).angle() + rng.randf_range(-0.15, 0.15), rng.randf_range(1.1, 1.45))

static var course: Array = []
## Whether grass is kept off here: the new paths, the stream and the floors.
static func bare(p: Vector2) -> bool:
	if p.y > -62.0 or p.y < -148.0 or absf(p.x) < 13.0 and p.y > -123.0: return false
	for r in PATHS: if Geometry2D.get_closest_point_to_segment(p, Vector2(r[0], r[1]), Vector2(r[2], r[3])).distance_to(p) < r[4] + 0.15: return true
	if p.x < -23.0 and p.x > -29.5:
		if course.is_empty(): course = stream()
		for q in course: if q.distance_to(p) < 1.7: return true
	return Rect2(19.1, -96.0, 5.0, 8.0).has_point(p) or Rect2(-23.5, -75.6, 6.4, 5.8).has_point(p) or Rect2(YARD.x, YARD.y, YARD.z - YARD.x, YARD.w - YARD.y).has_point(p)

## Takes the grass off them afterwards.
static func mow(world: Node) -> void:
	for t: MultiMeshInstance3D in world.tufts:
		var mm := t.multimesh
		for i in mm.instance_count:
			var x := mm.get_instance_transform(i)
			if bare(Vector2(x.origin.x + t.position.x, x.origin.z + t.position.z)): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), x.origin - Vector3(0, 3, 0)))
