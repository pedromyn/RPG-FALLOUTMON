extends "res://showcase/townkit.gd"
## Istanbul, the second city of Act 2, a design: the place where what was and what will be touch. The ground tore from the sea to the hills. West of the gap lie the ruins of the old city, east of it the ruins of the one that is still to come.
## Both halves reach for each other: a bridge that is an aqueduct on one side and a white blade on the other, a dome of which each age holds one half, houses that are both at once. Nothing is lit; nobody has kept the lamps.
## +Z is the sea, X leads from bank to bank, the past is at -X. Every place you can walk has one height, `ground(x, z)`, except the footbridge (`BRIDGE`) and the great bridge.
##   y = 3  both quays     then five terraces of 4.5 m each, with stairs at STAIRS; y = 12 in the dome

const SHORE := 44.0                    # z where the banks end and the open sea begins
const NORTH := -300.0
const QUAY := 14.0                     # how wide the quays are
const STEP := 11.0                     # how deep a terrace is; it is 4.5 m high
const STAIRS := [-9.0, -60.0]          # z of the streets that climb straight up
const BRIDGE := 14.0                   # z of the footbridge
const HALL := Vector2(25, -88)         # two open squares, one on each side
const DOME := Vector3(30, 12, -204)    # the middle of each half of the dome
const PYLON := 47.0
const SPAN := -34.0                    # z of the great bridge
const DEEP := -66.0
const WIDE := {"old_a": 3.9, "old_b": 4.9, "old_c": 3.5, "old_d": 4.5, "new_a": 4.3, "new_b": 4.7, "new_c": 5.4, "new_d": 3.9, "new_pod": 5.6, "mix_a": 4.3, "mix_b": 4.9}
## Pieces of the city that float in the gap: x, y, z, turn, size, what stands on them.
const ISLES := [[-13, 11, -8, 0.4, 0.95, "old_c"], [13, 19, 4, -0.9, 1.0, "new_pod"], [-13, 30, 24, 0.5, 1.1, "mix_a"], [15, 34, 20, -0.5, 0.95, "new_d"], [-15, 22, -62, 0.8, 1.1, "old_a"], [10, 9, -54, -0.6, 1.0, "mix_a"], [-15, 40, -48, 0.2, 1.0, "mix_b"], [-19, 58, -66, 0.9, 1.2, "old_c"], [20, 66, -60, -1.0, 1.2, "new_a"], [0, 76, -30, 0.3, 1.5, "mix_b"]]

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
	y = lerpf(y, 12.0, smoothstep(112.0, 96.0, Vector2(absf(x) - DOME.x, z - DOME.z).length()))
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
	_load(["eras", "istanbul", "salvador", "railtown", "seatown", "seatown_more", "props", "things"])
	_looks()
	_land()
	_houses()
	_quays()
	_bridges()
	_dome()
	_floating()
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D and String(m.get_meta("what")).get_slice("_", String(m.get_meta("what")).get_slice_count("_") - 1) in ["ivy", "in", "trim", "floor", "rib", "plate"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving:
		if b[1] == "boat": b[0].position.y = b[2] + 0.10 * sin(clock * 0.9 + b[3]); b[0].rotation.z = 0.03 * sin(clock * 0.7 + b[3])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("ist_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("a8a4ac")
	env.fog_depth_begin = 130.0
	env.fog_depth_end = 640.0
	env.fog_density = 0.55
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -30, 0)
	sun.light_color = Color("fff0dc")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _looks() -> void:
	var stone := _c("d4a878", Color(0.60, 0.44, 0.56), {}); var trim := _c("f0d2a0", Color(0.64, 0.48, 0.58)); var white := _c("eef3f8", Color(0.54, 0.64, 0.86)); var iron := _c("3c4454", Color(0.52, 0.52, 0.72), {"gloss": 0.3}); var rock := _c("7c6a78", Color(0.50, 0.44, 0.70))
	var age := {"old": stone, "old_trim": trim, "old_in": _c("8c5a48", Color(0.54, 0.40, 0.56)), "old_tile": _c("4c9484", Color(0.46, 0.46, 0.66), {"moss": 0.25}), "old_ivy": _c("6f9c3a", Color(0.44, 0.52, 0.52)),
		"new": white, "new_dark": _c("22344e", Color(0.50, 0.58, 0.80), {"gloss": 0.9}), "new_floor": _c("93a8bc", Color(0.52, 0.60, 0.82)), "new_rib": _c("586c84", Color(0.50, 0.56, 0.78))}
	for n: String in parts:
		var era := n.get_slice("_", 0)
		if era in ["old", "new"]: look[n] = age.get(era + "_" + n.get_slice("_", 2) if n.get_slice_count("_") > 2 else era, age[era])
		elif era == "mix":
			var at := n.find("old"); if at < 0: at = n.find("new")
			look[n] = age[n.substr(at)]
	look.merge({"isle": rock, "isle_top": _c("a89a7c", Color(0.54, 0.48, 0.72), {"moss": 0.4}), "arch": stone, "arch_trim": trim, "cypress": _c("4c7c4c", Color(0.44, 0.50, 0.58)), "cypress_wood": _c("7a5648", WOOD), "plank": _c("a87a54", WOOD), "plank_iron": iron,
		"ferry": white, "ferry_hull": _c("2f4468", Color(0.50, 0.48, 0.74)), "ferry_trim": _c("c8a070", WOOD), "ferry_deck": _c("a87850", WOOD), "ferry_band": _c("a84a44", Color(0.60, 0.40, 0.60)), "ferry_glass": age["new_dark"], "ferry_iron": iron, "ferry_funnel": _c("c89048", WALL), "ferry_ring": _c("a84a44", WALL),
		"beam": iron, "stall": _c("b88858", WOOD), "stall_band": _c("f0e4d0", WALL), "stall_wood": _c("8c6448", WOOD), "stall_red": _c("c8604c", WALL), "stall_gold": trim, "stall_fish": _c("8fb0c0", WALL), "crate": _c("b88858", WOOD), "barrel": _c("98684a", WOOD), "hoops": iron, "baskets": _c("c89858", WOOD), "sign": _c("8a5a40", WOOD), "sign_paw": _c("f2b640", Color(0.70, 0.48, 0.52)), "post": iron,
		"saveiro_rim": trim, "saveiro_band": trim, "saveiro_deck": _c("b88858", WOOD), "saveiro_mast": _c("8c6448", WOOD), "saveiro_jib": _c("f0e4d0", WALL)}, true)

func _land() -> void:
	var zs := PackedFloat32Array(); var at_z := SHORE + 2.0
	while at_z > NORTH: zs.append(at_z); at_z -= 0.8 if at_z > -100.0 else 2.0
	var st := SurfaceTool.new(); var nx := 128; var nz := zs.size() - 1
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:                             # each bank by itself, from its edge outwards
		var first := int(side > 0.0) * (nx + 1) * (nz + 1); var at := PackedVector3Array()
		for z in zs:
			for i in nx + 1: var s := -8.0 + i * 0.8 if i < 60 else 40.0 + (i - 60) * 0.95; var x := side * (edge(side, z) + s); at.append(Vector3(x, ground(x, z), z))
		for j in nz + 1:
			for i in nx + 1:
				var k := j * (nx + 1) + i; var u := at[mini(i + 1, nx) + j * (nx + 1)] - at[maxi(i - 1, 0) + j * (nx + 1)]; var v := at[i + mini(j + 1, nz) * (nx + 1)] - at[i + maxi(j - 1, 0) * (nx + 1)]
				st.set_normal((u.cross(v) * side).normalized()); st.set_color(paving(at[k].x, at[k].z)); st.add_vertex(at[k])
		for j in nz:
			for i in nx:
				var a := first + j * (nx + 1) + i; var quad := [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]
				if side < 0.0: quad.reverse()
				for k in quad: st.add_index(k)
	_mesh(st, Looks.shader("ist_ground.gdshader"))
	var deep := MeshInstance3D.new()
	deep.mesh = PlaneMesh.new()
	deep.mesh.size = Vector2(170, 900)
	deep.position = Vector3(0, DEEP, -330)
	deep.material_override = Looks.shader("ist_abyss.gdshader")
	add_child(deep)
	var sea := Looks.shader("sea.gdshader", {"clear": Color("9cc4c4"), "mid": Color("4c86a0"), "deep": Color("34567c"), "haze": Color("a89aa0")})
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
	_fall(line, Vector3(0, 0, -1), 3.4, DEEP)
	for f in [[-1.0, 28.0, 3.0], [-1.0, -22.0, 4.2], [-1.0, -50.0, 2.4], [-1.0, -118.0, 6.0], [1.0, 22.0, 2.6], [1.0, -14.0, 3.6], [1.0, -46.0, 4.4], [1.0, -120.0, 5.0]]:      # the city's own water, over the quay's edge
		line = []
		for i in 5: var z: float = f[1] + (i / 4.0 - 0.5) * f[2]; line.append(Vector3(f[0] * (edge(f[0], z) - 0.2), 2.7, z))
		_fall(line, Vector3(-f[0], 0, 0), 1.6, DEEP)

func _free(x: float, z: float, room: float) -> bool:          # is there place for a house beside what stands there already
	for c in [[PYLON, SPAN, 13.0], [HALL.x, HALL.y, 25.0]]:
		if Vector2(absf(x) - c[0], z - c[1]).length() < c[2] + room: return false
	if absf(z - SPAN) < 5.0 + room or Vector2(absf(x) - DOME.x, z - DOME.z).length() < 95.0 + room: return false
	for at in STAIRS: if absf(z - at) < 3.6 + room: return false
	for c in GREAT: if Vector2(x - c[1], z - c[2]).length() < c[3] + room: return false
	return true
## The tallest ones: what, x, z, how much room.
const GREAT := [["old_spire", -58, 30, 5.0], ["old_spire", -84, -4, 5.0], ["old_spire", -72, -76, 5.0], ["new_big", 66, 26, 11.0], ["new_big", 88, -10, 11.0], ["new_big", 104, -62, 11.0]]
func _houses() -> void:
	var n := 0
	for g in GREAT: _on(g[0], g[1], g[2], n * 1.3, 1.0 + 0.12 * (n % 3)); placed.append([g[1], g[2], 0.0, g[3] - 1.0, g[3] - 1.0, ground(g[1], g[2])]); n += 1
	for h in [[0, 24.0, 15.0, 0.12], [1, 40.0, 13.0, -0.1], [2, 30.0, 18.0, 0.16]]: _toss("new_hoop", Vector3(GREAT[3 + h[0]][1], ground(GREAT[3 + h[0]][1], GREAT[3 + h[0]][2]) + h[1], GREAT[3 + h[0]][2]), Vector3(h[3], h[0], 0.14), {}, h[2])
	for side: float in [-1.0, 1.0]:
		for k in 5:
			var z := SHORE - 4.0 - k * 1.7
			while z > -128.0:
				var kind: String = (["old_a", "old_c", "old_b", "old_a", "old_d", "old_c", "old_b"] if side < 0.0 else ["new_a", "new_d", "new_b", "new_pod", "new_a", "new_c", "new_b"])[(n * 5 + k) % 7]
				if n % 19 == 7: kind = "new_d" if side < 0.0 else "old_c"      # one that has lost its way
				var w: float = WIDE[kind]; z -= w; var x := side * (edge(side, z) + QUAY + STEP * k + 5.7)
				if _free(x, z, w):
					if n % 6 == 4: _gone(side, x, z, n)
					else: _house(kind, Vector3(x, 3.0 + 4.5 * k, z), Vector3(0, -side * PI / 2 + 0.05 * sin(n * 3.0), 0.0), n)
				z -= w + (0.4 if n % 4 else 2.0); n += 1
		for e in [[34.0, 0.14], [-19.0, 0.20], [-52.0, 0.12]]:     # those at the very edge are of both ages
			var z: float = e[0] + side * 2.0; _house("mix_b" if e[0] < 0.0 else "mix_a", Vector3(side * (edge(side, z) + 3.4), 2.8, z), Vector3(0.04, 0.0, 0.0), n, e[1] * side); n += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 420:                                                # cypresses in the old city, plates that fell from the new one
		var x := rng.randf_range(-126, 126); var z := rng.randf_range(NORTH + 20.0, 40.0); var s := absf(x) - edge(signf(x), z)
		if s < 4.0 or not _free(x, z, 1.0) or s < QUAY + STEP * 5.0 + 4.0 and z > -122.0 and i % 3: continue
		if x < 0.0: put("cypress", Vector3(x, ground(x, z) - 0.2, z), i, rng.randf_range(0.8, 1.7))
		else: _toss("new_plate", Vector3(x, ground(x, z) + 0.6, z), Vector3(rng.randf_range(-0.9, 0.9), i, rng.randf_range(-0.9, 0.9)), {}, rng.randf_range(1.0, 3.4))
## Where a house stood there are columns now, or plates.
func _gone(side: float, x: float, z: float, n: int) -> void:
	for i in 4:
		var p := Vector3(x + 2.4 * (i % 2 * 2 - 1), 0, z + 2.4 * (i / 2 * 2 - 1)); p.y = ground(p.x, p.z)
		if side < 0.0: put("old_column" if (n + i) % 3 else "old_stub", p, n, 0.62)
		else: _toss("new_plate", p + Vector3(0, 0.5 + 0.4 * i, 0), Vector3(0.3 * i, n, 0.5), {}, 2.2)
func _house(kind: String, at: Vector3, lean: Vector3, n: int, tip := 0.0) -> void:
	_toss(kind, at, (Basis(Vector3.BACK, tip) * Basis.from_euler(lean)).get_euler())
	if tip == 0.0: placed.append([at.x, at.z, lean.y, WIDE[kind] - 0.6, 3.2, at.y])

func _quays() -> void:
	for i in 17:                                                 # a colonnade along the old quay; along the new one, what was a wall
		var z := 40.0 - i * 7.0
		if absf(z - BRIDGE) < 5.0 or absf(z - 30.0) < 5.0 or absf(z + 19.0) < 6.0 or absf(z + 54.0) < 6.0: continue
		if absf(z - HALL.y) > 26.0: _on(["old_column", "old_stub", "old_column", "old_column", "old_stub"][i % 5], -(edge(-1.0, z) + 2.4), z, i, 0.9)
		if absf(z - HALL.y) > 26.0: _toss("new_plate", Vector3(edge(1.0, z) + 2.0, 4.2, z), Vector3(0, 0.1 * sin(i * 2.0), PI / 2 + 0.25 * sin(i * 1.7)), {}, 2.3)
	for i in 14:                                                 # and round both squares
		var a := i * TAU / 14.0; var x := HALL.x + 21.0 * cos(a); var z := HALL.y + 21.0 * sin(a)
		if x < edge(1.0, z) + 3.0: continue
		put("old_column" if i % 3 else "old_stub", Vector3(-x, 3.0, z), i, 1.3); _hold_all("new_hoop", Transform3D(Basis.from_euler(Vector3(PI / 2, -a, 0.5 * i)) * Basis.from_scale(Vector3.ONE * 4.6), Vector3(x, 4.5, z)))
	for side: float in [-1.0, 1.0]:
		for i in 8:
			var z := 36.0 - i * 18.0
			if absf(z - HALL.y) < 27.0: continue
			var x := side * (edge(side, z) + 9.0)
			_on("stall", x, z - 3.0, -side * PI / 2); _on("crate", x + side, z - 6.0, z); _on("barrel", x, z - 7.2); _on("hoops", x, z - 7.2); _on("baskets", x - side, z - 5.6, z)
		for z in [-74.0, -102.0]: put("stall", Vector3(side * 34.0, 3.05, z), -side * PI / 2 + 0.4)
	put("sign", Vector3(-31.0, 5.9, -72.0), PI / 2 - 0.7, 1.6, {"_moon": null}); put("post", Vector3(-31.0, 3.1, -72.6))
	for b in [[-34.0, 66.0, 0.7], [-14.0, 82.0, 2.9], [52.0, 100.0, 0.4], [-70.0, 88.0, 1.2]]: _boat("saveiro", Vector3(b[0], 0.0, b[1]), b[2])
func _boat(what: String, at: Vector3, turn: float) -> void:
	var boat := Node3D.new()
	add_child(boat)
	put(what, Vector3.ZERO, turn, 1.0, {} if what == "ferry" else {"": _c("a85848", WALL), "_sail": _c("ecd8b4", Color(0.66, 0.60, 0.76))}, boat)
	boat.position = at
	moving.append([boat, "boat", at.y, at.x])

func _bridges() -> void:
	put("old_gate", Vector3(-PYLON, 0, SPAN)); put("new_needle", Vector3(PYLON, 0, SPAN))
	put("old_stump", Vector3(-19.5, 0, SPAN)); put("old_arches", Vector3(-31.5, 0, SPAN))
	for i in 5: put("old_arches", Vector3(-62.5 - 12.0 * i, 0, SPAN))
	for i in 9: put("new_deck", Vector3(25.0 + 12.0 * i, 0, SPAN))
	var tip := 0.0; var x := 19.0; var y := 38.0
	for i in 2: tip += 0.36; x -= 6.0 * cos(tip); y -= 6.0 * sin(tip); _hold_all("new_deck", Transform3D(Basis(Vector3.BACK, tip) * Basis(Vector3.RIGHT, 0.14 * (i + 1)), Vector3(x, y, SPAN)) * Transform3D(Basis(), Vector3(0, -38, 0))); x -= 6.0 * cos(tip) + 1.2; y -= 6.0 * sin(tip)
	for i in 6:                                                  # its stays; some have let go
		for s: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var from := Vector3(PYLON, 116.0 - 9.0 * i, SPAN + z * (2.6 + 0.6 * i)); var far := 70.0 - 11.0 * i
				if s < 0.0: far = minf(far, 27.0 - 4.0 * i)
				if (i + int(z) + int(s)) % 5 == 3: _beam(from, from + Vector3(s * 3.0, -46.0, z * 4.0), 0.2, "586c84")
				else: _beam(from, Vector3(PYLON + s * far, 38.6, SPAN + z * 4.9), 0.2, "586c84")
	_drift(Vector3(-13, 37, SPAN), Vector3(15, 35, SPAN), 9.0, 190, 1.1, 3)      # and what is between the two
	put("arch", Vector3(-(edge(-1.0, BRIDGE) - 3.4), 3.0, BRIDGE)); _hold_all("arch", Transform3D(Basis(Vector3.BACK, -0.10), Vector3(-(edge(-1.0, BRIDGE) - 12.0), 2.5, BRIDGE)))
	put("new_deck", Vector3(edge(1.0, BRIDGE) - 4.0, -35.0, BRIDGE), 0.0, 1.0, {}, null, ["_rib"])
	var from := -(edge(-1.0, BRIDGE) - 16.0); var to := edge(1.0, BRIDGE) - 9.6; var n := ceili((to - from) / 1.05)
	for i in n + 1: var t := float(i) / n; _hold_all("plank", Transform3D(Basis(Vector3.BACK, 0.2 * (t - 0.5)) * Basis(Vector3.RIGHT, 0.05 * sin(i * 2.0)), Vector3(lerpf(from, to, t), hang(t), BRIDGE)))
	for z in [-1.5, 1.5]:
		for i in 12: var a := i / 12.0; var b := (i + 1) / 12.0; _beam(Vector3(lerpf(from, to, a), hang(a) + 1.1, BRIDGE + z), Vector3(lerpf(from, to, b), hang(b) + 1.1, BRIDGE + z), 0.07, "8a6a50")
func hang(t: float) -> float: return 2.4 - 1.6 * 4.0 * t * (1.0 - t)      # height of the footbridge, t from bank to bank
## Pieces that hang in the air from a to b: stones that turn into white plates on their way.
func _drift(a: Vector3, b: Vector3, wide: float, many: int, size: float, dice: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = dice
	for i in many:
		var t := rng.randf(); var r := wide * sqrt(rng.randf()) * (0.55 + 0.9 * sin(PI * t)); var w := rng.randf() * TAU; var big := size * (0.4 + 1.5 * pow(rng.randf(), 2.5)); var late := t + rng.randf_range(-0.22, 0.22) > 0.5
		_toss("new_plate" if late else "old_block", a.lerp(b, t) + Vector3(0, r * sin(w) - 5.0 * sin(PI * t), r * cos(w)), Vector3(rng.randf(), rng.randf(), rng.randf()) * 6.0, {}, big * (1.0 if late else 1.25))

func _dome() -> void:
	put("mix_dome_l", Vector3(-DOME.x, DOME.y, DOME.z), 0.0, 1.38); put("mix_dome_r", DOME, 0.0, 1.38)
	for h in [[80.0, 20.0], [115.0, 10.0], [150.0, 2.0]]: _drift(Vector3(-DOME.x - 2.0, h[0], DOME.z + h[1]), Vector3(DOME.x + 6.0, h[0] + 4.0, DOME.z + h[1]), 20.0, 100, 3.2, int(h[0]))
	_on("old_spire", -122, -128, 0.4, 1.35)

func _floating() -> void:
	for i in ISLES.size():
		var s: Array = ISLES[i]; var at := Vector3(s[0], s[1], s[2]); var lean := Vector3(0.10 * sin(i * 2.0), s[3], 0.12 * cos(i * 3.0)); var b := Basis.from_euler(lean)
		_toss("isle", at, lean, {}, s[4]); _toss(s[5], at + b * Vector3(0, 0, -0.4), lean, {}, 0.92 * s[4] / 1.1)
		for k in 7: var a := k * 2.4 + i; var r: float = (6.0 + k) * s[4]; _toss("new_plate" if s[0] + k > 3 else "old_block", at + Vector3(r * sin(a), -3.0 - 1.4 * k, r * cos(a) * 0.6), Vector3(a, k, i), {}, 0.5 + 0.2 * (k % 4))
	_hold_all("ferry", Transform3D(Basis.from_euler(Vector3(0.62, PI + 0.3, 0.16)), Vector3(9.0, -1.2, SHORE - 5.5)))      # one that goes over the falls
	for x in [-26.5, 27.5]: _beam(Vector3(9.0, 3.0, SHORE - 3.0), Vector3(x, 4.0, SHORE - 8.0), 0.2, "8a6a50")
