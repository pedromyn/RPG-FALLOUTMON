extends "res://showcase/townkit.gd"
## Istanbul, the second city of Act 2, a design. The ground tore from the sea to the hills and the two banks drift apart: the sea pours into the gap, houses float off, and thousands of cables hold on.
## In the middle a lamp of coloured glass as big as a hill hangs from what is left of the great bridge. It is cracked, and its light runs out into the deep.
## +Z is the sea, X leads from bank to bank. Every place you can walk has one height, `ground(x, z)`, except the hanging footbridge (`BRIDGE`) and the bridges.
##   y = 3  both quays     then five terraces of 4.5 m each, with stairs at STAIRS

const SHORE := 44.0                    # z where the banks end and the open sea begins
const NORTH := -132.0
const QUAY := 14.0                     # how wide the quays are
const STEP := 11.0                     # how deep a terrace is; it is 4.5 m high
const STAIRS := [-9.0, -60.0]          # z of the streets that climb straight up
const LAMP := Vector3(0, 64, -34)      # the great lamp: its middle; it reaches 32 m to each side
const BRIDGE := 14.0                   # z of the old stone bridge and the footbridge in its gap
const HALL := Vector2(25, -88)         # where the torn hall stands, on both sides
const PYLON := 47.0
const DEEP := -66.0
const PAINT := ["c8503c", "e8a24a", "3f8f9c", "f2d9b0", "7f5fa8", "d87f8c", "5f9f7c", "f4efe2", "a8483f", "4f78b8"]
const DOORS := ["2f5f6c", "7c3a40", "3f4f8c", "4c6a3c", "5c3a28"]
## Pieces of the city that float in the gap: x, y, z, turn, size, what stands on them.
const ISLES := [[-13, 9, -8, 0.4, 0.8, "ev_a"], [12, 17, 4, -0.9, 0.9, "ev_c"], [-9, 26, 20, 1.2, 0.7, "cypress"], [15, 30, 24, -0.5, 0.95, "ev_b"], [-15, 22, -58, 0.8, 1.0, "ev_c"], [10, 6, -52, -0.6, 0.8, "ev_a"], [4, 30, -80, 0.2, 1.1, "ev_b"], [-12, 46, -92, 0.9, 0.9, "ev_a"], [16, 58, -86, -1.0, 0.8, "cypress"], [-34, 78, 2, 0.6, 0.9, "ev_c"], [38, 84, -10, -0.7, 1.0, "ev_a"], [30, 104, -58, -0.4, 0.8, "ev_c"], [-32, 98, -62, 0.8, 0.8, "cypress"]]
## Lamps on bent poles that look over the roofs: x, z, how high, size.
const LAMPS := [[-44, 22, 17, 4.2], [-58, -14, 19, 5.0], [-72, 30, 20, 5.5], [-70, -52, 22, 6.0], [-46, -58, 15, 3.6], [-92, 4, 22, 6.5], [-88, -84, 26, 7.5], [62, 26, 19, 5.0], [70, -16, 21, 6.0], [48, -52, 16, 4.0], [76, -56, 23, 6.5], [92, 18, 22, 6.5], [90, -90, 26, 7.5], [44, 32, 15, 3.4]]

var big: Node3D                         # the great lamp

func edge(side: float, z: float) -> float:                    # how far from the middle a bank ends
	var e := 25.0 + 2.6 * sin(z * 0.11 + side) + 1.5 * sin(z * 0.31 + side * 2.0) + 0.5 * sin(z * 0.9 + side * 5.0)
	return lerpf(e, HALL.x, smoothstep(30.0, 22.0, absf(z - HALL.y)))
func ground(x: float, z: float) -> float:
	var side := 1.0 if x > 0.0 else -1.0; var s := absf(x) - edge(side, z)
	var q := (s - QUAY) / STEP; var k := clampf(q, 0.0, 5.0)
	var y := 3.0 + 4.5 * minf(floorf(k) + smoothstep(0.80, 0.98, k - floorf(k)), 5.0)
	for at in STAIRS: y = lerpf(y, 3.0 + 4.5 * k, smoothstep(4.2, 3.4, absf(z - at)))
	var rough := 1.6 * sin(x * 0.13 + z * 0.09) + 1.2 * sin(x * 0.07 - z * 0.17)
	y += (12.0 + 3.0 * rough) * smoothstep(5.2, 8.0, q) + (16.0 + 3.0 * rough) * smoothstep(-100.0, -128.0, z) * smoothstep(1.0, 16.0, s)
	y = lerpf(y, 3.0, smoothstep(27.0, 23.5, Vector2(absf(x) - HALL.x, z - HALL.y).length()))
	y = lerpf(y, -4.0, smoothstep(SHORE, SHORE + 1.0, z))
	if s < 0.0: y = lerpf(y, DEEP - 6.0, pow(smoothstep(0.0, -7.0, s), 0.55 + 0.2 * sin(z * 0.5)))
	return y
## How far inside each paving: cobbles, waves (none here), slabs, bare earth. See sal_ground.gdshader.
func paving(x: float, z: float) -> Color:
	var s := absf(x) - edge(1.0 if x > 0.0 else -1.0, z); var q := (s - QUAY) / STEP; var way := -9.0
	for at in STAIRS: way = maxf(way, 3.4 - absf(z - at) if q > -0.1 and q < 5.2 else -9.0)
	if q > 0.0 and q < 5.0: way = maxf(way, (0.24 - absf((q - floorf(q)) - 0.16)) * STEP)
	var quay := minf(minf(s - 0.7, QUAY - s), SHORE - z)
	quay = maxf(quay, minf(s - 0.4, 26.0 - Vector2(absf(x) - HALL.x, z - HALL.y).length()))
	return Color(0.5 + 0.1 * way, 0.0, 0.5 + 0.1 * quay, 0.5 + 0.1 * maxf(way + 1.0, 1.2 - absf(s)))

func _ready() -> void:
	_air()
	_load(["istanbul", "salvador", "railtown", "seatown", "seatown_more", "props", "things", "towers"])
	_looks()
	_land()
	_houses()
	_quays()
	_bridges()
	_lamp()
	_cables()
	_floating()
	_draw_herd()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	if big: big.rotation = Vector3(0.05 * sin(clock * 0.23), 0.10 * sin(clock * 0.11), 0.07 + 0.045 * sin(clock * 0.31))
	for b in moving:
		match b[1]:
			"boat": b[0].position.y = b[2] + 0.10 * sin(clock * 0.9 + b[3]); b[0].rotation.z = 0.03 * sin(clock * 0.7 + b[3])
			"cable":                                             # a ferry that rides a cable from bank to bank
				var x: float = b[4] * sin(clock * 0.05 + b[3])
				b[0].position = Vector3(x, _sag(b[2], x) - 13.0, b[5])
				b[0].rotation.z = 0.05 * sin(clock * 0.8 + b[3])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("ist_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("b86a86")
	env.fog_depth_begin = 120.0
	env.fog_depth_end = 520.0
	env.fog_density = 0.62
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32, -34, 0)
	sun.light_color = Color("ffc890")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _looks() -> void:
	var white := _c("fff2dc", Color(0.60, 0.54, 0.80))
	var stone := _c("c0aaa4", Color(0.52, 0.46, 0.70), {"moss": 0.15})
	var iron := _c("34344c", Color(0.52, 0.48, 0.72), {"gloss": 0.3})
	var roof := _c("b8543c", Color(0.56, 0.38, 0.60))
	var ridge := _c("d07850", Color(0.60, 0.42, 0.60))
	var gold := _c("f2b640", Color(0.70, 0.48, 0.52), {"gloss": 0.9})
	var warm := Looks.shader("glow.gdshader", {"tint": Color("ffc060"), "power": 1.1})
	var night := _c("3a2a44", Color(0.6, 0.55, 0.75))
	var steel := _c("a8404c", Color(0.52, 0.38, 0.62), {"gloss": 0.4})
	var rock := _c("8a5f78", Color(0.50, 0.42, 0.72))
	var lead := _c("5f8fa0", Color(0.50, 0.48, 0.74), {"gloss": 0.4})
	var glass := Looks.shader("lantern.gdshader")
	for k in ["a", "b", "c", "d"]:
		var n: String = "ev_" + k
		look.merge({n + "_trim": white, n + "_stone": stone, n + "_glass": warm, n + "_roof": roof, n + "_ridge": ridge})
	look.merge({"watch": _c("d8bca0", Color(0.56, 0.48, 0.72)), "watch_trim": white, "watch_roof": _c("4f7088", Color(0.48, 0.46, 0.72)), "watch_gold": gold, "watch_iron": iron, "watch_glass": warm, "watch_door": night,
		"hall": _c("e8cfae", Color(0.58, 0.48, 0.72)), "hall_trim": white, "hall_stone": stone, "hall_dome": lead, "hall_rib": gold, "hall_gold": gold, "hall_in": _c("e07a50", Color(0.66, 0.46, 0.64)), "hall_azul": Looks.shader("azulejo.gdshader", {"tint": Color("1f6fa8"), "paint": Color("ffd88a"), "size": 2.4}), "hall_cut": rock, "hall_floor": Looks.shader("azulejo.gdshader", {"tint": Color("f2dcb8"), "paint": Color("c0503c"), "size": 2.0}), "hall_glass": warm, "hall_shop": warm,
		"ferry": white, "ferry_hull": _c("2f4468", Color(0.50, 0.48, 0.74)), "ferry_trim": _c("f0c078", WOOD), "ferry_deck": _c("b8784c", WOOD), "ferry_band": _c("e04a3c", Color(0.60, 0.40, 0.60)), "ferry_glass": warm, "ferry_iron": iron, "ferry_funnel": _c("ffb838", Color(0.70, 0.50, 0.56)), "ferry_ring": _c("e04a3c", WALL),
		"pylon": steel, "pylon_trim": _c("d86a5c", Color(0.56, 0.42, 0.62)), "pylon_stone": stone, "pylon_gold": gold, "pylon_lit": warm, "deck": steel, "deck_road": _c("5c5470", Color(0.54, 0.50, 0.74)), "deck_line": _c("ffe0a0", WALL), "deck_trim": _c("d8c4b8", WALL), "deck_iron": iron,
		"lantern_glass": glass, "lantern_brass": gold, "greatlamp_brass": gold, "greatlamp_core": Looks.shader("glow.gdshader", {"tint": Color("fff0b8"), "power": 2.2}), "greatlamp_glass": Looks.shader("lantern.gdshader", {"panels": 12.0, "rows": 4.0, "grain": 13.0, "crack": 0.30, "power": 1.05}),
		"isle": rock, "isle_top": _c("a89a7c", Color(0.54, 0.48, 0.72), {"moss": 0.4}), "arch": stone, "arch_trim": white, "cypress": _c("3f7a58", LEAF), "cypress_wood": _c("7a5648", WOOD), "plank": _c("b07a50", WOOD), "plank_iron": iron,
		"lamp3": iron, "lamp3_glow": warm, "rock": rock, "beam": iron, "bush": _c("5a8a50", LEAF), "stall": _c("c88a54", WOOD), "stall_band": white, "stall_wood": _c("9a6a44", WOOD), "stall_red": _c("e8604c", WALL), "stall_gold": gold, "stall_fish": _c("8fc4d8", WALL), "crate": _c("c88a54", WOOD), "barrel": _c("a8704a", WOOD), "hoops": iron, "baskets": _c("e0a860", WOOD), "bench": _c("b8784c", WOOD), "sign": _c("8a5a40", WOOD), "sign_paw": gold, "post": iron, "pot": _c("3f8f9c", WALL), "shrub": _c("5a9a54", LEAF), "blooms": _c("ff6a7c", WALL),
		"saveiro_rim": white, "saveiro_band": white, "saveiro_deck": _c("c88a54", WOOD), "saveiro_mast": _c("9a6a44", WOOD), "saveiro_jib": white}, true)

func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 0.8
	for side: float in [-1.0, 1.0]:                             # each bank by itself, from its edge outwards
		var nx := 128; var nz := ceili((SHORE + 2.0 - NORTH) / step); var first := int(side > 0.0) * (nx + 1) * (nz + 1); var at := PackedVector3Array()
		for j in nz + 1:
			for i in nx + 1:
				var z := SHORE + 2.0 - j * step; var s := -8.0 + i * step if i < 60 else 40.0 + (i - 60) * 0.95 ; var x := side * (edge(side, z) + s)
				at.append(Vector3(x, ground(x, z), z))
		for j in nz + 1:
			for i in nx + 1:
				var k := j * (nx + 1) + i; var u := at[mini(i + 1, nx) + j * (nx + 1)] - at[maxi(i - 1, 0) + j * (nx + 1)]; var v := at[i + mini(j + 1, nz) * (nx + 1)] - at[i + maxi(j - 1, 0) * (nx + 1)]
				st.set_normal((u.cross(v) * side).normalized()); st.set_color(paving(at[k].x, at[k].z)); st.add_vertex(at[k])
		for j in nz:
			for i in nx:
				var a := first + j * (nx + 1) + i; var quad := [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]
				if side < 0.0: quad.reverse()
				for k in quad: st.add_index(k)
	_mesh(st, Looks.shader("sal_ground.gdshader", {"rock_dark": Vector3(0.36, 0.22, 0.42), "rock_light": Vector3(0.66, 0.40, 0.52), "green": Vector3(0.95, 0.62, 1.05), "ember": 1.6}))
	var deep := MeshInstance3D.new()
	deep.mesh = PlaneMesh.new()
	deep.mesh.size = Vector2(120, 420)
	deep.position = Vector3(0, DEEP, -110)
	deep.material_override = Looks.shader("ist_abyss.gdshader")
	add_child(deep)
	var sea := Looks.shader("sea.gdshader", {"clear": Color("8fd0d8"), "mid": Color("3f80b0"), "deep": Color("38508f"), "haze": Color("c07a90")})
	var water := MeshInstance3D.new()
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(900, 500)
	water.position = Vector3(0, 0, SHORE + 1.0 + 250.0)
	water.material_override = sea
	add_child(water)
	var lip := func(x: float) -> float: return SHORE - 1.0 - 12.0 * pow(absf(x) / 28.0, 2.0) + 0.8 * sin(x * 0.9)       # a horseshoe, like all great falls
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_normal(Vector3.UP)
	for i in 58:
		var a := i - 29.0; var b := a + 1.0
		for p in [[a, 0], [b, 0], [a, 1], [b, 0], [b, 1], [a, 1]]: st.add_vertex(Vector3(p[0], 0.0, SHORE + 1.0 if p[1] else lip.call(p[0])))
	_mesh(st, sea)
	var line := []
	for i in 59: line.append(Vector3(i - 29.0, 0.0, lip.call(i - 29.0)))
	_fall(line, Vector3(0, 0, -1), 3.4)
	for f in [[-1.0, 28.0, 3.0], [-1.0, -22.0, 4.2], [-1.0, -50.0, 2.4], [-1.0, -118.0, 6.0], [1.0, 22.0, 2.6], [1.0, -14.0, 3.6], [1.0, -46.0, 4.4], [1.0, -120.0, 5.0]]:      # the city's own water, over the quay's edge
		line = []
		for i in 5: var z: float = f[1] + (i / 4.0 - 0.5) * f[2]; line.append(Vector3(f[0] * (edge(f[0], z) - 0.2), 2.7, z))
		_fall(line, Vector3(-f[0], 0, 0), 1.6)

## A sheet of water that falls from a line; out: which way it leaps, by far metres.
func _fall(line: Array, out: Vector3, far: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := line.size(); var rows := 14; var tall: float = line[0].y - DEEP
	st.set_normal(out)
	for j in rows + 1:
		for i in n:
			var t := float(j) / rows; st.set_uv(Vector2(line[i].x + line[i].z, t * t * tall)); st.add_vertex(line[i] + out * far * t + Vector3(0, -t * t * tall, 0))
	for j in rows:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + n, a + 1, a + 1, a + n, a + n + 1]: st.add_index(k)
	_mesh(st, Looks.shader("ist_fall.gdshader", {"tall": tall}))

func _free(x: float, z: float, room: float) -> bool:          # is there place for a house beside what stands there already
	for c in [[46.0, 4.0, 9.0], [PYLON, -25.0, 7.0], [PYLON, -43.0, 7.0], [-PYLON, -25.0, 7.0], [-PYLON, -43.0, 7.0], [HALL.x, HALL.y, 25.0], [-HALL.x, HALL.y, 25.0]]:
		if Vector2(x - c[0], z - c[1]).length() < c[2] + room: return false
	for at in STAIRS: if absf(z - at) < 3.6 + room: return false
	return true
func _houses() -> void:
	var wide := {"ev_a": 2.5, "ev_b": 3.3, "ev_c": 2.2, "ev_d": 4.6}; var n := 0
	for side: float in [-1.0, 1.0]:
		for k in 5:
			var z := SHORE - 3.0 - k * 1.7
			while z > -122.0:
				var kind: String = ["ev_a", "ev_c", "ev_b", "ev_a", "ev_d", "ev_c", "ev_b"][(n * 5 + k) % 7]; var w: float = wide[kind]
				z -= w; var x := side * (edge(side, z) + QUAY + STEP * k + 5.7)
				if _free(x, z, w): _house(kind, Vector3(x, 3.0 + 4.5 * k, z), Vector3(0, -side * PI / 2 + 0.05 * sin(n * 3.0), 0.0), n)
				elif kind != "ev_c" and _free(x, z + w - 2.2, 2.2): _house("ev_c", Vector3(x, 3.0 + 4.5 * k, z + w - 2.2), Vector3(0, -side * PI / 2, 0), n)
				z -= w + (0.5 if n % 4 else 2.4); n += 1
		for e in [[34.0, 0.16], [-22.0, 0.24], [-52.0, 0.13]]:     # those at the very edge, about to go
			var x := side * (edge(side, e[0] + side * 3.0) + 1.6)
			_house("ev_b" if side > 0 else "ev_d", Vector3(x, 2.6, e[0] + side * 3.0), Vector3(0.05, -side * PI / 2, 0) , n, e[1] * side); n += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 260:                                                # cypresses on the hills and between the houses
		var x := rng.randf_range(-118, 118); var z := rng.randf_range(NORTH + 2.0, 40.0); var s := absf(x) - edge(signf(x), z)
		if s < QUAY + STEP * 5.0 + 4.0 and z > -108.0 or s < 4.0 or not _free(x, z, 1.0): continue
		put("cypress", Vector3(x, ground(x, z) - 0.2, z), i, rng.randf_range(0.8, 1.5))
func _house(kind: String, at: Vector3, lean: Vector3, n: int, tip := 0.0) -> void:
	var b := Basis(Vector3.BACK, tip) * Basis.from_euler(lean)
	_toss(kind, at, b.get_euler(), {"": _c(PAINT[(n * 7 + 2) % 10], WALL), "_door": _c(DOORS[n % 5], Color(0.48, 0.46, 0.68))})
	if tip == 0.0: placed.append([at.x, at.z, lean.y, {"ev_a": 2.5, "ev_b": 3.3, "ev_c": 2.2, "ev_d": 4.6}[kind], 3.0, at.y])

func _quays() -> void:
	_hold_all("watch", Transform3D(Basis(Vector3.BACK, 0.13) * Basis(Vector3.UP, -PI / 2), Vector3(46, 6.5, 4)))
	put("hall", Vector3(-HALL.x, 3.0, HALL.y)); put("hall", Vector3(HALL.x, 3.0, HALL.y), PI)
	for side: float in [-1.0, 1.0]:
		for i in 18:
			var z := 40.0 - i * 9.0
			if absf(z - HALL.y) > 24.0: _lamp3(side, z)
			if absf(z - HALL.y) < 25.0 or i % 2: continue
			var x := side * (edge(side, z) + 9.0)
			_on("stall", x, z - 3.0, -side * PI / 2); _on("crate", x + side, z - 6.0, z); _on("barrel", x, z - 7.2); _on("hoops", x, z - 7.2); _on("baskets", x - side, z - 5.6, z)
		for z in [-74.0, -102.0]: put("stall", Vector3(side * 34.0, 3.35, z), -side * PI / 2 + 0.4)
	put("sign", Vector3(-27.6, 6.2, -72.0), PI / 2 - 0.7, 1.6, {"_moon": null}); put("post", Vector3(-27.6, 3.4, -72.6))
	for b in [[-34.0, 66.0, 0.7], [30.0, 84.0, -2.2], [70.0, 60.0, 1.8]]: _boat("ferry", Vector3(b[0], 0.35, b[1]), b[2])
	for b in [[-14.0, 74.0, 2.9], [52.0, 100.0, 0.4], [-70.0, 88.0, 1.2]]: _boat("saveiro", Vector3(b[0], 0.0, b[1]), b[2])
func _hold_all(what: String, at: Transform3D) -> void:
	for n: String in parts:
		if (n == what or n.begins_with(what + "_")) and look.has(n): _hold(n, look[n], at)
func _lamp3(side: float, z: float) -> void: _on("lamp3", side * (edge(side, z) + 1.8), z, PI / 2)
func _boat(what: String, at: Vector3, turn: float) -> void:
	var boat := Node3D.new()
	add_child(boat)
	put(what, Vector3.ZERO, turn, 1.0, {} if what == "ferry" else {"": _c("e0604c", WALL), "_sail": _c("ffd08a", Color(0.74, 0.62, 0.80))}, boat)
	boat.position = at
	moving.append([boat, "boat", at.y, at.x])

func _bridges() -> void:
	for side: float in [-1.0, 1.0]:
		put("pylon", Vector3(side * PYLON, 8.0, LAMP.z))
		for i in 13: put("deck", Vector3(side * (31.0 + i * 6.0), 38.0, LAMP.z))
		var x := side * 28.0; var y := 38.0; var tip := 0.0
		for i in 5:                                              # the broken end hangs down into the gap
			tip += 0.30; x -= side * 3.0 * (cos(tip) + cos(tip - 0.30)) * (0.5 if i == 0 else 1.0); y -= 3.0 * (sin(tip) + sin(tip - 0.30))
			_hold_all("deck", Transform3D(Basis(Vector3.BACK, side * tip) * Basis(Vector3.RIGHT, 0.06 * i * side), Vector3(x + side * 3.0, y, LAMP.z + 0.3 * i)))
		put("arch", Vector3(side * (edge(side, BRIDGE) - 3.4), 3.0, BRIDGE)); _hold_all("arch", Transform3D(Basis(Vector3.BACK, side * 0.10), Vector3(side * (edge(side, BRIDGE) - 12.0), 2.5, BRIDGE)))
	for i in 9: _hold_all("deck", Transform3D(Basis.from_euler(Vector3(i * 1.7, i * 0.9, i * 2.3)), Vector3(16.0 * sin(i * 2.4), 12.0 + 6.0 * (i % 4), LAMP.z + 24.0 * cos(i * 2.4))))
	var from := -(edge(-1.0, BRIDGE) - 16.0); var to := edge(1.0, BRIDGE) - 16.0; var n := ceili((to - from) / 1.05)
	for i in n + 1: var t := float(i) / n; _hold_all("plank", Transform3D(Basis(Vector3.BACK, 0.2 * (t - 0.5)) * Basis(Vector3.RIGHT, 0.05 * sin(i * 2.0)), Vector3(lerpf(from, to, t), hang(t), BRIDGE)))
	for z in [-1.5, 1.5]:
		for i in 12: var a := i / 12.0; var b := (i + 1) / 12.0; _beam(Vector3(lerpf(from, to, a), hang(a) + 1.1, BRIDGE + z), Vector3(lerpf(from, to, b), hang(b) + 1.1, BRIDGE + z), 0.07, "8a6a50")
func hang(t: float) -> float: return 2.4 - 1.6 * 4.0 * t * (1.0 - t)      # height of the footbridge, t from bank to bank

func _sag(c: Array, x: float) -> float:                       # height of a cable [left, right, sag] at x
	var t := clampf((x - c[0].x) / (c[1].x - c[0].x), 0.0, 1.0); return lerpf(c[0].y, c[1].y, t) - c[2] * 4.0 * t * (1.0 - t)
func _cable(a: Vector3, b: Vector3, sag: float, thick := 0.14, tint := "3a3448") -> void:
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	var n := 10 if sag > 1.0 else 1
	for i in n: _beam(at.call(float(i) / n), at.call((i + 1.0) / n), thick, tint)

func _lamp() -> void:
	big = Node3D.new()
	big.position = LAMP + Vector3(0, 51, 0)                      # it swings from here
	add_child(big)
	put("greatlamp", Vector3(0, -51, 0), -0.25, 32.0, {}, big)
	for i in 9:                                                  # chain
		var link := MeshInstance3D.new()
		link.mesh = TorusMesh.new()
		link.mesh.inner_radius = 0.7; link.mesh.outer_radius = 1.25; link.mesh.rings = 14; link.mesh.ring_segments = 8
		link.material_override = look["lantern_brass"]
		link.transform = Transform3D(Basis(Vector3.UP, PI / 2 * (i % 2)) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3(1, 1, 1.5)), Vector3(0, 4.0 - i * 2.4, 0))
		big.add_child(link)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var glow := ["ff3a3a", "2f7fff", "ffb020", "20d0c0", "a050ff"].map(func(t: String) -> Material: return Looks.shader("glow.gdshader", {"tint": Color(t), "power": 1.1}))
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	for i in 70:                                                 # pieces of its glass, falling out of the crack
		var t := i / 70.0; var y := LAMP.y - 8.0 - 85.0 * t * t; var a := rng.randf_range(-1.0, 1.0); var far := 24.0 + 9.0 * t + rng.randf_range(-6, 8)
		_hold("cube", glow[i % 5], Transform3D(Basis.from_euler(Vector3(rng.randf() * 6.0, rng.randf() * 6.0, rng.randf() * 6.0)) * Basis.from_scale(Vector3(rng.randf_range(0.6, 2.6), rng.randf_range(0.6, 2.2), 0.14)), Vector3(far * sin(a), y, LAMP.z + far * cos(a))))
	var beam := MeshInstance3D.new()
	beam.mesh = CylinderMesh.new()
	beam.mesh.top_radius = 7.0; beam.mesh.bottom_radius = 17.0; beam.mesh.height = LAMP.y - 26.0 - DEEP; beam.mesh.radial_segments = 40; beam.mesh.cap_top = false; beam.mesh.cap_bottom = false
	beam.position = Vector3(0, (LAMP.y - 26.0 + DEEP) / 2.0, LAMP.z)
	beam.material_override = Looks.shader("ist_beam.gdshader")
	add_child(beam)
	_light(LAMP + Vector3(0, -34, 10), 75.0, 1.5, "ffa050")
	_light(Vector3(-HALL.x - 7.0, 13, HALL.y), 26.0, 0.9); _light(Vector3(HALL.x + 7.0, 13, HALL.y), 26.0, 0.9)
	for l in LAMPS:
		var foot := Vector3(l[0], ground(l[0], l[1]) - 0.5, l[1]); var way := -signf(l[0]); var size: float = l[3]
		_root([foot, foot + Vector3(-way * 1.0, l[2] * 0.55, 0), foot + Vector3(way * 0.5, l[2] + size, 0), foot + Vector3(way * size * 0.9, l[2] + size * 1.45, 0), foot + Vector3(way * size * 1.5, l[2] + size * 1.0, 0)], 0.10 * size, 0.5, look["lantern_brass"])
		_toss("lantern", foot + Vector3(way * size * 1.5, l[2] - size * 0.75, 0), Vector3(0, l[0], 0.05 * way), {}, size)

func _cables() -> void:
	for z in [-6.0, 6.0]:                                        # the main cables of the great bridge
		var top := 139.0; var line := []
		for i in 9: var t := i / 8.0; line.append(Vector3(lerpf(-PYLON, PYLON, t), top - 21.0 * 4.0 * t * (1.0 - t), LAMP.z + z * (1.0 - 0.8 * sin(PI * t))))
		_root(line, 0.62, 1.0, look["deck_iron"])
		for side: float in [-1.0, 1.0]:
			line = []
			for i in 5: var t := i / 4.0; line.append(Vector3(side * lerpf(PYLON, 122.0, t), top - 100.0 * t - 34.0 * t * (1.0 - t), LAMP.z + z))
			_root(line, 0.62, 1.0, look["deck_iron"])
			for i in 8: var x := PYLON + 6.0 + i * 6.0; var t := (x - PYLON) / 75.0; _beam(Vector3(side * x, top - 100.0 * t - 34.0 * t * (1.0 - t), LAMP.z + z), Vector3(side * x, 38.5, LAMP.z + z * 0.85), 0.16, "3a3448")
			for i in 3: _beam(Vector3(side * (PYLON - 6.0 * (i + 1)), top - 84.0 * (i + 1) * 6.0 / 94.0 * (1.0 - (i + 1) * 6.0 / 94.0), LAMP.z + z), Vector3(side * (PYLON - 6.0 * (i + 1)), 38.5, LAMP.z + z * 0.85), 0.16, "3a3448")
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 23:                                                 # and all the others, with which people hold the banks together
		var z := 36.0 - i * 6.8; var a := Vector3(-(edge(-1.0, z) + rng.randf_range(12.0, 40.0)), 0, z + rng.randf_range(-6, 6)); var b := Vector3(edge(1.0, z) + rng.randf_range(12.0, 40.0), 0, z + rng.randf_range(-6, 6))
		a.y = ground(a.x, a.z) + rng.randf_range(7.0, 12.0); b.y = ground(b.x, b.z) + rng.randf_range(7.0, 12.0); var sag := rng.randf_range(1.5, 8.0)
		_cable(a, b, sag, rng.randf_range(0.07, 0.14))
		if i % 3 == 1: continue
		for k in 3:
			var x := rng.randf_range(-20, 20); var size := rng.randf_range(0.9, 2.6); var t := (x - a.x) / (b.x - a.x); var y := _sag([a, b, sag], x)
			_toss("lantern", Vector3(x, y - 1.75 * size, lerpf(a.z, b.z, t)), Vector3(0.05, i + k, 0.06 * sin(i * 3.0 + k)), {}, size)
	for i in 10:                                                 # ropes from the great lamp to the hills
		var a := i * TAU / 10.0 + 0.3; var side := signf(cos(a)); var x := side * (62.0 + 9.0 * (i % 3)); var z := clampf(LAMP.z + 62.0 * sin(a), -105.0, 30.0)
		_cable(LAMP + Vector3(12.0 * cos(a), 27.0, 12.0 * sin(a)), Vector3(x, ground(x, z) + 1.0, z), 3.0, 0.30, "5a4048")
	for c in [[4.0, 31.0, 34.0, 0.4], [26.0, 47.0, 44.0, 2.6], [-72.0, 40.0, 36.0, 4.4]]:      # ferries that ride cables now
		var line := [Vector3(-60.0, c[1] + 6.0, c[0]), Vector3(60.0, c[2] + 6.0, c[0]), 7.0]
		_cable(line[0], line[1], line[2], 0.34)
		for side in 2: _beam(Vector3(line[side].x, ground(line[side].x, c[0]) - 1.0, c[0]), line[side] + Vector3(0, 1.5, 0), 1.0, "a8404c")
		var boat := Node3D.new()
		add_child(boat)
		put("ferry", Vector3.ZERO, PI / 2, 1.0, {}, boat)
		moving.append([boat, "cable", line, c[3], 24.0, c[0]])

func _floating() -> void:
	for i in ISLES.size():
		var s: Array = ISLES[i]; var at := Vector3(s[0], s[1], s[2]); var lean := Vector3(0.10 * sin(i * 2.0), s[3], 0.12 * cos(i * 3.0)); var b := Basis.from_euler(lean)
		_toss("isle", at, lean, {}, s[4])
		if s[5] == "cypress": for k in 3: _toss("cypress", at + b * Vector3(1.8 * sin(k * 2.1), 0, 1.8 * cos(k * 2.1)) * s[4], lean, {}, 0.6 + 0.2 * k)
		else: _toss(s[5], at + b * Vector3(0, 0, -0.6), lean, {"": _c(PAINT[(i * 3 + 1) % 10], WALL), "_door": _c(DOORS[i % 5], Color(0.48, 0.46, 0.68)), "_stone": null}); _toss("lamp3", at + b * Vector3(2.8, 0, 3.4) * s[4], lean)
		var side := signf(s[0]); var x := side * (edge(side, s[2]) + 10.0)
		if at.y < 70.0: _cable(at + b * Vector3(4.0 * side, -0.4, 0) * s[4], Vector3(x, ground(x, s[2]) + 3.0, s[2] + 4.0), 2.0, 0.12, "8a6a50")
	_hold_all("ferry", Transform3D(Basis.from_euler(Vector3(0.62, PI + 0.3, 0.16)), Vector3(9.0, -1.2, SHORE - 5.5)))      # one that goes over the falls
	for x in [-26.5, 27.5]: _cable(Vector3(9.0, 3.0, SHORE - 3.0), Vector3(x, 4.0, SHORE - 8.0), 0.5, 0.2, "8a6a50")
	for side: float in [-1.0, 1.0]:                              # something very large looks up from the deep
		var eye := MeshInstance3D.new()
		eye.mesh = SphereMesh.new()
		eye.transform = Transform3D(Basis(Vector3.RIGHT, -0.75) * Basis(Vector3.BACK, side * 0.28) * Basis.from_scale(Vector3(15.0, 8.6, 4.0)), Vector3(side * 9.0, -50, -12))
		eye.material_override = Looks.shader("ist_eye.gdshader")
		add_child(eye)
	var mm := MultiMesh.new()                                    # sparks that rise from the deep
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.mesh.size = Vector2(0.16, 0.16)
	mm.instance_count = 700
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var air := MultiMeshInstance3D.new()
	air.multimesh = mm
	air.material_override = Looks.shader("sal_pollen.gdshader")
	air.custom_aabb = AABB(Vector3(-60, -5, -70), Vector3(120, 45, 140))
	air.position = Vector3(0, 0, -20)
	add_child(air)
