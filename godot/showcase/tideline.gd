extends Node3D
## The way from the first village to the drowned town, a design: a sunflower meadow beside the tram line, flooded fields crossed on their banks,
## and a sandbar under the broken viaduct that ends on the seaside beach. You walk along -Z from the village's station; the ground you walk on is y = 0.
## The seaside town (seatown.gd) begins at SEASIDE. The game builds it through action/road.gd.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const Village := preload("res://action/village.gd")
const DIR := "res://showcase/"
const SEA := -0.35
const SEASIDE := Vector3(0, 0, -172)
const PATH := [Vector2(3, 22), Vector2(2, -10), Vector2(5, -28), Vector2(0, -46), Vector2(-8, -60), Vector2(-9.4, -69.6), Vector2(3.4, -82.4), Vector2(8, -92), Vector2(4, -104), Vector2(8.4, -118), Vector2(2, -132), Vector2(0, -154)]
## The line climbs a bank of earth from RISE to START, then goes on along the viaduct, one bay every 8 m.
const RISE := Vector2(22, 6)
const START := Vector2(22, -50)
const DECK := 5.2
const BAYS := 7
## Dry places in the fields and the shallows: x, z, half width, half depth, how sandy
const ISLES := [[-15.5, -62.5, 8.5, 6.5, 0.0], [24, -73, 5, 5, 0.0], [-33, -76, 4.5, 4.5, 0.0], [9, -109, 9, 6, 1.0], [-15, -124, 6, 4.5, 1.0], [24, -130, 7, 5, 1.0], [0, -149, 19, 13, 1.0]]

var parts := {}
var look := {}
var clock := 0.0
var way := Curve2D.new()
var fans: Array = []
var floats: Array = []
var alive: Array = []
var along := Vector2(-52, -54).normalized()
var ends := 999.0                                  # where the country stops towards the village; the game has its own there

func _ready() -> void:
	for i in PATH.size():
		var t: Vector2 = (PATH[mini(i + 1, PATH.size() - 1)] - PATH[maxi(i - 1, 0)]) * 0.17
		way.add_point(PATH[i], -t, t)
	parts = Village.load_parts()
	for file in ["tideline", "village_more", "seatown", "seatown_more", "props"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_ground()
	_plants()
	_line()
	_meadow()
	_fields()
	_shallows()
	_guests()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for f in fans: f[0].rotation.z = clock * f[1]
	for f in floats:
		f[0].position.y = f[1] + 0.05 * sin(clock * 1.4 + f[2])
		f[0].rotation.x = 0.04 * sin(clock * 1.1 + f[2])
	for a in alive: a.animate(dt)

# ---- the land ----
func _bank(x: float, lo: float, hi: float) -> float: return smoothstep(lo, hi, x)
func _isle(p: Vector2) -> Vector2:                  # how high it lifts the ground, and how sandy it is
	var best := Vector2(-9, 0)
	for s in ISLES:
		var d := 2.4 - Vector2(maxf(absf(p.x - s[0]) - s[2] + 2.4, 0.0), maxf(absf(p.y - s[1]) - s[3] + 2.4, 0.0)).length() - 0.6 * sin(p.x * 0.6 + p.y * 0.35) * sin(p.y * 0.5)
		if d > best.x: best = Vector2(d, s[4])
	return best

## Height, how green, how trodden, how sandy.
func land(p: Vector2) -> Array:
	var wade := smoothstep(-94.0, -102.0, p.y + 2.5 * sin(p.x * 0.23))      # from fields to sea
	var off := way.get_closest_point(p).distance_to(p)
	var isle := _isle(p)
	var edge := p.y + 2.2 * sin(p.x * 0.31) + 1.2 * sin(p.x * 0.83)
	var meadow := smoothstep(-51.0, -47.0, edge)
	var walk := lerpf(2.3, 3.0 + 0.7 * sin(p.y * 0.4), wade)
	var dry := maxf(smoothstep(walk + 1.6, walk, off), smoothstep(-0.9, 0.5, isle.x))
	var bed := lerpf(-0.80, -1.45 - 0.3 * sin(p.x * 0.21) * sin(p.y * 0.17), wade)
	if wade < 1.0:                                 # the banks between the fields
		var b := minf(minf(absf(p.y + 58.5), absf(p.y + 71.5)), absf(p.y + 85.0))
		for x in [-41.0, -24.0, 16.0, 33.0, 50.0]: b = minf(b, absf(p.x - x))
		bed = lerpf(bed, maxf(bed, -0.10 - 1.3 * smoothstep(0.45, 1.25, b)), 1.0 - wade)
	var y := lerpf(bed, 0.0, maxf(dry, meadow))
	var hills := meadow * smoothstep(24.0, 46.0, p.x if p.x > 0 else -p.x + 6.0) * (2.4 + 1.6 * sin(p.x * 0.12) * sin(p.y * 0.10 + 1.0))
	y += hills
	var up := DECK * smoothstep(RISE.y, START.y, p.y) if p.y > START.y - 0.5 else maxf(0.0, DECK - (START.y - p.y) * 1.3)
	var bank := up - 0.15 - maxf(absf(p.x - RISE.x) - 1.9, 0.0) * 0.75
	y = maxf(y, bank)
	var sandy := maxf(wade, isle.y * smoothstep(-1.5, 0.0, isle.x)) if p.y < -90.0 else wade
	var green := (1.0 - wade) * (1.0 if y > -0.28 else 0.0)
	if p.y < -96.0 and p.y > -134.0: green = 0.66 * smoothstep(1.3, 2.8, isle.x)
	var trod := smoothstep(1.7, 0.7, off)
	if absf(p.x + 14.5) < 5.6 and absf(p.y + 62.6) < 4.2: trod = maxf(trod, 0.9)
	return [y, green, trod, sandy]

func _ground() -> void:
	const NX := 200
	const NZ := 300
	const STEP := 0.60
	var data := []
	for j in NZ + 1:
		for i in NX + 1: data.append(land(Vector2((i - NX / 2.0) * STEP, 26.0 - j * STEP)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in NZ + 1:
		for i in NX + 1:
			var at := func(a: int, b: int) -> float: return data[clampi(b, 0, NZ) * (NX + 1) + clampi(a, 0, NX)][0]
			var d: Array = data[j * (NX + 1) + i]
			st.set_normal(Vector3(at.call(i - 1, j) - at.call(i + 1, j), 2.0 * STEP, at.call(i, j + 1) * -1.0 + at.call(i, j - 1)).normalized())
			st.set_color(Color(d[1], d[2], d[3]))
			st.add_vertex(Vector3((i - NX / 2.0) * STEP, d[0], 26.0 - j * STEP))
	for j in NZ:
		for i in NX:
			var a := j * (NX + 1) + i
			for k in [a, a + NX + 1, a + 1, a + 1, a + NX + 1, a + NX + 2]: st.add_index(k)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = Looks.shader("coast.gdshader", {"sea": SEA})
	add_child(m)
	for w in [["paddy.gdshader", -44.0, -100.0, 1400.0], ["sea.gdshader", -100.0, -900.0, 1400.0]]:
		var water := MeshInstance3D.new()
		water.name = w[0].get_basename()
		water.mesh = PlaneMesh.new()
		water.mesh.size = Vector2(w[3], w[1] - w[2])
		water.position = Vector3(0, SEA, (w[1] + w[2]) / 2.0)
		water.material_override = Looks.shader(w[0])
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(water)
	# the country further off, coarse: meadow behind the shore, and the sea bed
	var far := SurfaceTool.new()
	far.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-60, 60):
		for j in range(-12, 24):
			var c := [Vector2(i, j), Vector2(i + 1, j), Vector2(i, j + 1), Vector2(i + 1, j + 1)].map(func(q): return q * 10.0 + Vector2(0, -84))
			if c[0].x >= -60.0 and c[1].x <= 60.0 and c[2].y <= 26.0 or c[2].y > ends: continue
			for k in [2, 0, 3, 3, 0, 1]:
				var q: Vector2 = c[k]
				var inland := smoothstep(-52.0, -40.0, q.y + 9.0 * sin(q.x * 0.05))
				var edge := smoothstep(60.0, 90.0, absf(q.x)) + smoothstep(26.0, 50.0, q.y)
				var y: float = lerpf(-1.4, 0.4 + minf(edge, 1.0) * (3.0 + 3.0 * sin(q.x * 0.045) * sin(q.y * 0.06 + 1.0)), inland)
				if ends < 100.0: y *= 1.0 - smoothstep(6.0, 24.0, q.y)
				if absf(q.x) <= 60.0: y = land(Vector2(q.x, minf(q.y, 26.0)))[0]
				elif is_equal_approx(absf(q.x), 60.0): y = land(q)[0]
				far.set_normal(Vector3.UP)
				far.set_color(Color(inland, 0, 1.0 - inland))
				far.add_vertex(Vector3(q.x, y - 0.03, q.y))
	var rest := MeshInstance3D.new()
	rest.mesh = far.commit()
	rest.material_override = m.material_override
	add_child(rest)

static func _blades(tall: float, wide: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.055
		var side := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * wide
		var tip := o * 2.6 + Vector3(0, tall * (0.6 + 0.1 * k), 0)
		var mid := o * 1.5 + Vector3(0, tip.y * 0.55, 0)
		for v in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.55], [o - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.add_vertex(v[0])
	return st.commit()

func _many(mesh: Mesh, list: Array, mat: Material, far := 0.0, shade := false) -> void:
	if list.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	var middle: Vector3 = list[list.size() / 2].origin
	for i in list.size():
		mm.set_instance_transform(i, list[i].translated(-middle))
		mm.set_instance_custom_data(i, Color(fposmod(i * 0.6180339, 1.0), 0, 0))
	var g := MultiMeshInstance3D.new()
	g.multimesh = mm
	g.position = middle
	g.material_override = mat
	g.visibility_range_end = far
	if not shade: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)

func _plants() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var low := _blades(0.34, 0.020)
	var high := _blades(1.0, 0.026)
	var grass := Looks.shader("grass.gdshader")
	var pale := Looks.shader("grass.gdshader")
	for cx in range(-7, 7):
		for cz in range(-20, 4):
			var short := []
			var rice := []
			var dune := []
			for i in (800 if absi(cx) < 5 else 260):
				var p := Vector2((cx + rng.randf()) * 7.0, (cz + rng.randf()) * 7.0)
				if p.y < -138.0: continue
				if p.y < -98.0 and i > 60: break
				var d := land(p)
				var turn := Basis(Vector3.UP, rng.randf() * TAU)
				if d[0] > -0.22 and d[1] > 0.5 and d[2] < 0.35 and p.y > -96.0: short.append(Transform3D(turn.scaled(Vector3(1, rng.randf_range(0.6, 1.3), 1)), Vector3(p.x, d[0] - 0.02, p.y)))
				elif p.y < -98.0 and d[1] > 0.5 and d[2] < 0.3: dune.append(Transform3D(turn.scaled(Vector3(1.4, rng.randf_range(0.6, 1.0), 1.4)), Vector3(p.x, d[0] - 0.02, p.y)))
			if cz < -7 and cz > -14 and (cx + cz * 3) % 4 != 0:        # rice, set out in rows
				for a in 12:
					for b in 9:
						var p := Vector2((cx + (a + 0.5) / 12.0) * 7.0, (cz + (b + 0.5) / 9.0) * 7.0) + Vector2(rng.randf_range(-0.06, 0.06), rng.randf_range(-0.06, 0.06))
						if p.y > -53.0 or p.y < -93.0 or (absf(p.x + 15.0) < 11.0 and absf(p.y + 62.0) < 9.0): continue
						if land(p)[0] < -0.62: rice.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.5, rng.randf_range(0.95, 1.2), 1.5)), Vector3(p.x, -0.52, p.y)))
			_many(low, short, grass, 60.0)
			_many(high, rice, grass)
			_many(high, dune, pale)

# ---- colours ----
const WALL := Color(0.62, 0.60, 0.82)
const WARM := Color(0.60, 0.48, 0.62)
const IRON := Color(0.50, 0.48, 0.72)
const LEAF := Color(0.44, 0.58, 0.62)
func _c(tint: String, shade: Color, more := {}, ink := 1.6) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)

func _looks() -> void:
	look = Village.looks()
	var stone := _c("d2b09a", Color(0.74, 0.64, 0.80), {"moss": 0.35}, 2.0)
	var trim := _c("ecd9bc", Color(0.76, 0.70, 0.86), {"moss": 0.30})
	var iron := _c("4a5064", IRON, {"gloss": 0.4}, 1.2)
	var wood := _c("a8744a", WARM)
	var rust := _c("8a5a4c", IRON, {"gloss": 0.3}, 1.0)
	var lit := Looks.shader("glow.gdshader", {"tint": Color("ffb45a"), "power": 1.0})
	var pane := _c("3f7f98", IRON, {"gloss": 1.0}, 0.0)
	var white := _c("fffaf0", Color(0.66, 0.66, 0.86), {}, 1.2)
	look.merge({"viaduct": stone, "viaduct_trim": trim, "broken": stone, "broken_trim": trim, "broken_iron": rust, "stump": stone, "stump_trim": trim,
		"diner": wood, "diner_seat": _c("e8483c", Color(0.60, 0.40, 0.60), {"gloss": 0.5}, 1.0), "diner_cloth": _c("fff4e0", Color(0.70, 0.66, 0.84)), "diner_band": _c("e8573c", Color(0.62, 0.42, 0.62), {}, 0.0), "diner_lamp": Looks.shader("glow.gdshader", {"tint": Color("ff6a3c"), "power": 0.9}), "paper": Looks.shader("glow.gdshader", {"tint": Color("ff7a48"), "power": 0.9}), "paper_cap": iron, "diner_iron": iron, "diner_bowl": _c("f4f7fb", Color(0.62, 0.66, 0.88), {"gloss": 0.6}, 1.0), "diner_soup": _c("f0a848", WARM, {}, 0.0), "diner_noren": _c("2f5f94", Color(0.48, 0.48, 0.74), {}, 1.0), "diner_ink": _c("fff4e0", WALL, {}, 0.0),
		"pump": _c("d8d2c4", Color(0.58, 0.58, 0.78), {}, 1.0), "pump_tail": _c("e8573c", Color(0.60, 0.42, 0.62)), "fan": _c("f4ecd8", Color(0.62, 0.62, 0.82), {}, 1.2), "fan_rim": iron,
		"signal": _c("3a4258", IRON, {}, 1.2), "signal_arm": _c("e8483c", Color(0.60, 0.40, 0.60)), "signal_band": white, "signal_lamp": Looks.shader("glow.gdshader", {"tint": Color("ff4a3a"), "power": 1.2}), "pole": _c("8a6650", WARM), "pole_cups": _c("8fd8d0", IRON, {"gloss": 0.8}, 0.8),
		"scare_wood": wood, "scare_coat": _c("2f4a7c", Color(0.46, 0.44, 0.72)), "scare_head": _c("e8cf9a", WARM, {}, 1.2), "scare_ink": _c("4a3040", WARM, {}, 0.0), "scare_cap": _c("2f4a7c", Color(0.46, 0.44, 0.72), {}, 1.2), "scare_brass": _c("ffc84a", WARM, {"gloss": 0.7}, 0.8),
		"sun": _c("6a9a3a", LEAF, {}, 1.0), "sun_petals": _c("ffc428", Color(0.78, 0.56, 0.44), {}, 1.0), "sun_heart": _c("7a4628", WARM, {}, 0.0), "reeds": _c("8aa848", LEAF, {}, 0.9), "reeds_top": _c("8a5434", WARM, {}, 0.9), "lotus": _c("4fa070", Color(0.42, 0.54, 0.68), {}, 1.1), "lotus_bloom": _c("ff9fc0", Color(0.78, 0.58, 0.80), {}, 1.0), "lotus_heart": _c("ffd860", WARM, {}, 0.0),
		"rails": rust, "rails_ties": _c("7a5238", WARM, {}, 1.2), "tram": _c("ffb52e", Color(0.66, 0.50, 0.58), {"gloss": 0.4}), "tram_top": _c("fff3d8", WALL), "tram_glass": pane, "tram_roof": _c("d9dfe2", IRON), "tram_trim": iron, "tram_band": _c("c8372f", WARM, {}, 0.0), "tram_lamp": lit,
		"trunk": _c("8a5f42", Color(0.56, 0.46, 0.60)), "crown": _c("8cb944", LEAF), "bush": _c("71a43c", LEAF), "berries": _c("f0563a", WARM), "rock": _c("a39a9c", Color(0.54, 0.52, 0.74), {"moss": 0.6}), "rubble": stone, "crate": _c("c08a4c", WARM), "hives": _c("f0c050", WARM), "hives_wood": wood,
		"deck": _c("c69a68", Color(0.58, 0.48, 0.64)), "deck_post": _c("8a6448", WARM), "ropes": _c("f0dcae", WALL, {}, 1.0), "ropes_post": _c("8a6448", WARM), "boat_rim": white, "boat_oars": wood, "boat": _c("3fb6a8", WALL), "palm": _c("b98a5c", WARM), "palm_nuts": _c("8a5a34", WARM), "palm_leaf": _c("5fb04a", Color(0.42, 0.54, 0.66), {}, 1.2),
		"buoy": _c("e8483c", Color(0.60, 0.40, 0.60), {"gloss": 0.5}), "buoy_band": white, "buoy_lamp": lit, "buoy_top": iron, "shell": _c("ffc8b8", WALL), "star": _c("ff7a4a", WARM), "lamp": iron, "lamp_glow": lit, "lantern_glow": lit}, true)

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
		add_child(m)
		made.append(m)
	return made
func all_of(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array: return put(parts.keys().filter(func(n): return n == what or n.begins_with(what + "_")), at, turn, size, more)
func _on(what: String, x: float, z: float, turn := 0.0, size := 1.0, sunk := 0.0) -> Array: return put(Village.MADE_OF.get(what, parts.keys().filter(func(n): return n == what or n.begins_with(what + "_"))), Vector3(x, land(Vector2(x, z))[0] - sunk, z), turn, size)
func _glow(at: Vector3, tint: String, far: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(tint)
	l.omni_range = far
	l.light_energy = 0.55
	l.position = at
	add_child(l)

# ---- what stands on it ----
func _line() -> void:
	var up := func(z: float) -> float: return DECK * smoothstep(RISE.y, START.y, z)
	for i in 25:
		var z := 24.5 - i * 3.0
		if z < START.y + 1.0: break
		for m in all_of("rails", Vector3(RISE.x, up.call(z) - 0.10, z), PI / 2): m.rotate_object_local(Vector3(0, 0, 1), atan2(up.call(z - 1.5) - up.call(z + 1.5), 3.0))
	var turn := atan2(-along.y, along.x)
	for i in BAYS + 1:
		var c := START + along * (4.0 + 8.0 * i)
		var at := Vector3(c.x, 0, c.y)
		all_of("viaduct" if i < BAYS else "broken", at, turn)
		if i < BAYS:
			for k in 3: put(["rails", "rails_ties"], at + Vector3(along.x, 0, along.y) * (k - 1) * 2.667 + Vector3(0, DECK, 0), turn, 0.889)
		if i in [1, 3, 5]: put(["shrub"], at + Vector3(0.6, DECK - 0.35, 1.0), i, 1.3)
	# the last tram, stopped where the bridge ends
	var e := START + along * (8.0 * BAYS + 0.6)
	for m in all_of("tram", Vector3(e.x, DECK + 0.02, e.y), turn): m.rotate_object_local(Vector3(0, 0, 1), -0.10)
	for i in 5:
		var c := START + along * (8.0 * BAYS + 16.0 + 8.6 * i)
		var made := all_of("stump", Vector3(c.x, -0.2 - 0.55 * i, c.y), turn + 0.1 * i, 1.0)
		for m in made: m.rotate_object_local(Vector3(0, 0, 1), [0.03, -0.10, 0.08, -0.16, 0.14][i])
	for m in all_of("viaduct", Vector3(-31.0, -3.6, -96.5), turn + 0.5): m.rotate_object_local(Vector3(1, 0, 0), 0.5)
	# telegraph poles beside the path, some leaning, and what is left of their wires
	var last := []
	for p in [[-6.0, 20.0, 0.0], [-7.4, 4.0, 0.03], [-6.4, -13.0, -0.04], [-5.0, -30.0, 0.02], [-10.5, -46.5, 0.09], [-22.5, -56.0, -0.05], [-25.6, -71.5, 0.14], [-22.0, -88.0, -0.08], [-14.0, -103.0, 0.16], [-7.0, -119.5, -0.12]]:
		var t: float = 0.012 * p[1]
		var base := Vector3(p[0], land(Vector2(p[0], p[1]))[0], p[1])
		var made := all_of("pole", base, t)
		for m in made: m.rotation.z = p[2]
		var ends := [made[0].transform * Vector3(-0.85, 6.32, 0), made[0].transform * Vector3(0.85, 6.32, 0)]
		if last and p[1] != -88.0: for k in 2: _wire(last[k], ends[k], 0.9)
		last = ends

func _wire(a: Vector3, b: Vector3, sag: float) -> void:
	var line := ImmediateMesh.new()
	line.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 17:
		var t := i / 16.0
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		line.surface_add_vertex(p + Vector3(0, 0.016, 0))
		line.surface_add_vertex(p - Vector3(0, 0.016, 0))
	line.surface_end()
	var m := MeshInstance3D.new()
	m.mesh = line
	m.material_override = _c("3a3548", WARM, {}, 0.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

func _meadow() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var list := []
	for area in [Rect2(-25, -39, 17, 38), Rect2(9, -40, 7, 34)]:
		for a in int(area.size.x / 1.25):
			for b in int(area.size.y / 1.15):
				var p: Vector2 = area.position + Vector2(a * 1.25, b * 1.15) + Vector2(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.2, 0.2))
				var d := land(p)
				if way.get_closest_point(p).distance_to(p) < 3.0 or d[0] > 0.8 or Vector2(p.x + 12.0, p.y + 16.0).length() < 2.6: continue
				list.append(Transform3D(Basis(Vector3.UP, 0.5 + rng.randf_range(-0.5, 0.5)).scaled(Vector3.ONE * rng.randf_range(0.85, 1.12)), Vector3(p.x, d[0], p.y)))
	for n in ["sun", "sun_petals", "sun_heart"]: _many(parts[n], list, look[n], 0.0, true)
	_on("scare", -12.0, -16.0, 1.1, 1.15)
	for p in [[-31.0, 8.0, 1.2], [-36.0, -14.0, 1.5], [-32.0, -34.0, 1.3], [33.0, 4.0, 1.3], [37.0, -20.0, 1.6], [31.0, -39.0, 1.1], [-44.0, -40.0, 1.4], [44.0, -44.0, 1.5], [-14.0, 12.0, 1.1]]: _on("trunk", p[0], p[1], p[0], p[2]); put(["crown"], Vector3(p[0], land(Vector2(p[0], p[1]))[0], p[1]), p[0], p[2])
	for p in [[-28.0, -2.0, 1.4], [-29.0, -24.0, 1.7], [28.6, -8.0, 1.5], [29.0, -28.0, 1.6], [16.0, 2.0, 1.1], [-8.6, -42.0, 1.0], [11.0, -45.0, 1.2]]: _on("bush", p[0], p[1], p[0], p[2])
	for p in [[5.4, -4.0, 1.7], [5.6, -6.2, 1.5], [7.4, -20.0, 1.3], [7.9, -22.2, 1.35], [-1.6, -36.0, 2.0]]: _on("fence", p[0], p[1], p[2])
	all_of("signal", Vector3(18.2, land(Vector2(18.2, -40.0))[0], -40.0), 0.0)
	_on("hives", -27.0, -12.0, 1.4)
	_on("bench", 0.2, -24.0, 1.45)

func _fields() -> void:
	var bar_ := Vector3(-18.0, 0, -62.8)              # an old tram that somebody turned into a noodle bar
	for m in all_of("tram", bar_, PI / 2, 1.0, {"tram": _c("4fa89a", Color(0.46, 0.54, 0.74), {"gloss": 0.4}), "tram_band": _c("fff3d8", WALL, {}, 0.0)}): m.position.y = -0.10
	all_of("diner", bar_ + Vector3(1.12, 0, 0), PI / 2, 1.0)
	_glow(bar_ + Vector3(2.8, 2.2, 0), "ffa050", 6.0)
	for p in [["crate", -15.6, -58.2, 0.3], ["crate", -14.6, -57.8, 0.9], ["barrel", -16.0, -67.2, 0.0], ["barrel", -15.2, -67.6, 0.0], ["bench", -11.6, -65.8, 1.3], ["pot", -16.4, -59.4, 0.0], ["table", -12.4, -60.0, 0.4]]: _on(p[0], p[1], p[2], p[3])
	var strings := [[Vector3(-16.8, 3.2, -59.4), Vector3(-9.8, 3.4, -57.0)], [Vector3(-16.8, 3.2, -66.4), Vector3(-11.4, 3.4, -68.6)]]
	for s in strings:
		var foot := Vector3(s[1].x, 0, s[1].z)
		put(["post"], foot, 0.0, 1.38)
		_wire(s[0], s[1], 0.5)
		for i in 4:
			var t := (i + 0.7) / 4.4
			all_of("paper", s[0].lerp(s[1], t) - Vector3(0, 0.5 * 4.0 * t * (1.0 - t), 0))
	for p in [[28.0, -78.5, 0.4, 1.0, 0.9], [-33.0, -76.0, 0.9, 1.1, 0.7], [36.0, -60.0, 0.2, 0.9, 0.8]]:
		var y: float = land(Vector2(p[0], p[1]))[0]
		put(["pump", "pump_tail"], Vector3(p[0], y, p[1]), p[2], p[3])
		var hub := Node3D.new()
		hub.position = Vector3(p[0], y + 7.5 * p[3], p[1]) + Vector3(sin(p[2]), 0, cos(p[2])) * 0.62 * p[3]
		hub.rotation.y = p[2]
		hub.scale = Vector3.ONE * p[3]
		var spin := Node3D.new()
		hub.add_child(spin)
		add_child(hub)
		for m in put(["fan", "fan_rim"], Vector3.ZERO): m.reparent(spin, false)
		fans.append([spin, p[4]])
	for p in [[-4.6, -52.5, 0.2, 1.1], [-13.4, -73.4, 1.0, 1.2], [-1.0, -61.5, 2.0, 1.0], [1.2, -65.0, 3.0, 1.2], [-4.0, -66.8, 4.0, 0.9], [9.6, -78.0, 0.5, 1.1], [-14.0, -79.0, 1.6, 1.2], [-8.0, -80.0, 2.3, 1.0], [12.4, -88.0, 3.0, 1.0], [4.0, -56.0, 0.0, 1.1], [-24.8, -66.0, 1.2, 1.2]]: all_of("lotus", Vector3(p[0], SEA - 0.02, p[1]), p[2], p[3])
	for p in [[-3.0, -50.5], [6.0, -51.5], [-12.6, -54.0], [-13.6, -71.6], [-4.6, -70.4], [4.8, -78.2], [-1.8, -84.0], [12.6, -84.0], [3.6, -92.0], [13.0, -95.6], [-22.8, -57.6], [-8.0, -88.0], [17.2, -66.0], [15.0, -59.6], [-6.2, -77.6]]: all_of("reeds", Vector3(p[0], maxf(land(Vector2(p[0], p[1]))[0], -0.45), p[1]), p[0], 1.0 + 0.12 * sin(p[1]))
	for m in all_of("boat", Vector3(-20.6, SEA - 0.12, -72.8), 1.2): floats.append([m, m.position.y, 1.0])
	_on("scare", 21.4, -58.9, -0.7, 1.05)

func _shallows() -> void:
	for p in [[-6.6, -100.0, 0.0, 1.6], [14.6, -103.0, 1.0, 1.9], [17.0, -112.0, 2.0, 1.3], [1.0, -113.0, 3.0, 1.0], [-19.0, -121.0, 0.4, 2.0], [27.0, -127.0, 1.0, 2.2], [-15.0, -142.0, 2.0, 2.0], [14.0, -141.0, 0.0, 1.5], [-7.0, -128.0, 1.0, 1.4]]: put(["rock"], Vector3(p[0], maxf(land(Vector2(p[0], p[1]))[0], -1.1), p[1]), p[2], p[3])
	for p in [[13.0, -110.5, 1.0, 0.95], [-13.6, -124.0, 0.0, 1.1], [24.0, -131.0, 3.0, 1.1], [11.5, -146.0, 3.4, 1.0], [-10.6, -143.0, 0.6, 1.1]]: _on("palm", p[0], p[1], p[2], p[3])
	for p in [[5.0, -100.5, 1.0], [7.6, -114.6, 0.3], [2.6, -128.0, 2.0], [-3.0, -142.0, 1.0]]: _on("shell", p[0], p[1], p[2], 1.0, -0.01)
	for p in [[6.2, -106.0, 0.4], [4.0, -138.0, 1.7]]: _on("star", p[0], p[1], p[2], 0.8, -0.03)
	for p in [[-5.0, -110.0, 0.8], [15.0, -122.0, 2.2]]:
		for m in all_of("boat", Vector3(p[0], SEA - 0.16, p[1]), p[2], 1.0, {"boat": _c("ffc233" if p[0] > 0 else "f2543d", WALL)}): floats.append([m, m.position.y, p[0]])
	for p in [[-4.0, -122.0], [16.0, -134.0]]: for m in all_of("buoy", Vector3(p[0], SEA, p[1]), p[0], 1.1): floats.append([m, SEA, p[1]])
	for p in [[9.8, -98.0, 0.4], [10.6, -100.0, 1.4], [-2.0, -97.4, 2.0]]: put(["rubble"], Vector3(p[0], land(Vector2(p[0], p[1]))[0], p[1]), p[2], 1.3)
	for p in [[4.6, -130.0, 0.4], [-2.8, -139.0, -1.4]]: all_of("lamp", Vector3(p[0], land(Vector2(p[0], p[1]))[0] - 0.1, p[1]), p[2], 0.95)

func _guests() -> void:
	for g in [["parcoil", 3.4, -19.0, 2.7, 0.95], ["cobblekit", -14.4, -60.8, 2.2, 0.95], ["reeleon", -14.6, -64.2, 0.9, 0.85], ["bottlenewt", 0.0, -57.0, -0.8, 1.0], ["boitawake", -4.6, -73.0, 0.9, 0.95], ["shenmira", 11.4, -107.6, -0.6, 1.25], ["beakerbill", 5.4, -122.4, 0.6, 0.9]]:
		var m := Monster.new()
		m.species = g[0]
		m.position = Vector3(g[1], maxf(land(Vector2(g[1], g[2]))[0], -0.62), g[2])
		m.rotation.y = g[3]
		m.scale = Vector3.ONE * g[4]
		add_child(m)
		alive.append(m)
