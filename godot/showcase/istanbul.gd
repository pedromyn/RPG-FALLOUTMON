extends "res://showcase/townkit.gd"
## Istanbul, the second city of Act 2, a design: the ground tore, and two ages look at each other over the gap. West of it (-X) lies a medieval town in ruins, in an evening that is always golden. East of it lies a town of steel and signs, in ruins too, where it is always night.
## Everything leads to the great tower at the end of the gap: its left half is a cathedral keep, its right half a skyscraper, 260 m high, torn from top to foot like the sky behind it.
## +Z is the sea. Every place you can walk has one height, `ground(x, z)`, except the footbridge (`BRIDGE`) and the great bridge, whose road is at ROAD and meets the highest terraces.
##   y = 3  both quays, both squares and the foot of the tower     then five terraces of 4.5 m each, with stairs at STAIRS
## Layer 1 is what the evening sun shines on, layer 2 what lies in the night.

const SHORE := 44.0                    # z where the banks end and the open sea begins
const NORTH := -250.0
const QUAY := 14.0                     # how wide the quays are
const STEP := 11.0                     # how deep a terrace is; it is 4.5 m high
const STAIRS := [-9.0, -60.0]          # z of the streets that climb straight up
const BRIDGE := 14.0                   # z of the footbridge
const HALL := Vector2(25, -88)         # two open squares, one on each side
const TOWER := Vector3(17, 3, -156)    # the middle of each half of the tower
const PYLON := 47.0                    # x of the gatehouse and of the gantry on the great bridge
const SPAN := -34.0                    # z of the great bridge
const ROAD := 25.5
const DEEP := -66.0
const WIDE := {"home_a": 3.4, "home_b": 4.1, "home_c": 3.6, "home_d": 5.0, "home_e": 3.6, "med_a": 3.6, "med_b": 4.3, "med_c": 3.8, "neo_a": 4.8, "neo_b": 5.4, "neo_c": 4.6, "neo_d": 5.0, "neo_e": 5.4, "neo_f": 5.0}
## The large ones: what, x, z, turn, how much room.
const GREAT := [["med_church", -66, 20, 1.57, 13.0], ["med_tower", -46, -62, 0.0, 5.5], ["med_tower", -92, -8, 1.0, 5.5], ["med_stump", -78, -50, 2.0, 5.5], ["med_tower", -90, -84, 2.6, 5.5], ["neo_big", 74, 22, -1.57, 11.0], ["neo_tall", 94, -8, -1.57, 10.0], ["neo_big", 98, -62, -1.57, 11.0], ["neo_tall", 72, -90, -1.57, 10.0]]
const PLASTER := ["f4dcb0", "ecc890", "e8c8a0", "e4d4b8", "f0c884"]
const TILES := [["b4583c", "94443a"], ["a04c3c", "803a38"], ["8c5a50", "704640"]]

var dusk := Color(0.64, 0.50, 0.66)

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
	y = lerpf(y, 3.0, smoothstep(74.0, 58.0, Vector2(absf(x) - TOWER.x, z - TOWER.z).length()))
	y = lerpf(y, -4.0, smoothstep(SHORE, SHORE + 1.0, z))
	if s < 0.0: y = lerpf(y, DEEP - 6.0, pow(smoothstep(0.0, -7.0, s), 0.55 + 0.2 * sin(z * 0.5)))
	return y
## How far inside each paving: cobbles, waves (none here), slabs, bare earth. See sal_ground.gdshader.
func paving(x: float, z: float) -> Color:
	var s := absf(x) - edge(1.0 if x > 0.0 else -1.0, z); var q := (s - QUAY) / STEP; var way := -9.0
	for at in STAIRS: way = maxf(way, 3.4 - absf(z - at) if q > -0.1 and q < 5.2 else -9.0)
	if q > 0.0 and q < 5.0: way = maxf(way, (0.24 - absf((q - floorf(q)) - 0.16)) * STEP)
	var quay := minf(minf(s - 0.7, QUAY - s), SHORE - z)
	quay = maxf(quay, minf(s - 0.4, maxf(26.0 - Vector2(absf(x) - HALL.x, z - HALL.y).length(), 56.0 - Vector2(absf(x) - TOWER.x, z - TOWER.z).length())))
	return Color(0.5 + 0.1 * way, 0.0, 0.5 + 0.1 * quay, 0.5 + 0.1 * maxf(way + 1.0, 1.2 - absf(s)))

func _ready() -> void:
	_air()
	_load(["eras", "castle", "istanbul", "salvador", "railtown", "seatown", "seatown_more", "props", "things"])
	_looks()
	_land()
	_houses()
	_quays()
	_bridges()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what")); var last := n.get_slice("_", n.get_slice_count("_") - 1)
		m.layers = 2 if m.multimesh.get_instance_transform(0).origin.x > 0.0 else 1
		if m.layers == 2 or last in ["glass", "wood", "door", "leaf", "bloom", "trim", "gold", "dark", "ivy", "floor"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # the night casts none

func add_body(who: String, x: float, z: float, turn: float, size := 1.0, y := NAN) -> Node3D:
	var body := super(who, x, z, turn, size, y)
	if x > 0.0: for m in body.find_children("*", "VisualInstance3D", true, false): m.layers = 2
	return body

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
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("7a5a78")
	env.fog_depth_begin = 150.0
	env.fog_depth_end = 700.0
	env.fog_density = 0.45
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	for l in [["ffd8a0", 1.1, Vector3(-34, -40, 0), 1], ["6a70ff", 0.42, Vector3(-46, -28, 0), 2]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[2]
		sun.light_color = Color(l[0])
		sun.light_energy = l[1]
		sun.light_cull_mask = l[3]
		sun.shadow_enabled = l[3] == 1
		sun.shadow_blur = 0.6
		sun.directional_shadow_max_distance = 130.0
		add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var stone := _c("b09c8c", dusk); var pale := _c("d8c4a4", dusk); var wood := _c("6a4638", dusk); var roof := _c("5c4a5c", dusk); var roof2 := _c("4a3c50", dusk); var pane := _c("3c3448", Color(0.64, 0.58, 0.80)); var leaf := _c("6c9438", Color(0.44, 0.50, 0.54)); var gold := _c("d8a040", dusk, {"gloss": 0.7})
	var night := Color(0.50, 0.46, 0.80); var steel := _c("23233a", night, {"gloss": 0.3}); var iron := _c("3c4454", Color(0.52, 0.52, 0.72))
	var facade := Looks.shader("ist_facade.gdshader"); var sign_ := Looks.shader("ist_sign.gdshader")
	var age := {"med": stone, "med_trim": pale, "med_stone": stone, "med_foot": stone, "med_wood": wood, "med_roof": roof, "med_roof2": roof2, "med_glass": pane, "med_dark": _c("3a3040", dusk), "med_door": _c("70483c", dusk), "med_gold": gold, "med_ivy": leaf, "med_leaf": leaf, "med_floor": _c("8a7468", dusk), "med_banner": _c("a83c3c", dusk), "med_awn": _c("a85848", dusk), "med_bloom": leaf,
		"neo": facade, "neo_trim": steel, "neo_unit": _c("40425e", night), "neo_pipe": _c("6a4458", night), "neo_floor": _c("6c6488", night), "neo_road": _c("2a2a40", night), "neo_sign": sign_, "neo_shop": sign_, "neo_edge": _glow("ff3a90", 1.25)}
	for n: String in parts:
		var era := n.get_slice("_", 0)
		if era in ["med", "neo"]: look[n] = age[era if n.get_slice_count("_") < 3 else era + "_" + n.get_slice("_", 2)]
	for k in ["neo_deck", "neo_end", "neo_pillar", "neo_gate", "neo_pole"]: look[k] = steel
	for k in ["neo_deck_edge", "neo_end_edge", "neo_pole_edge", "neo_b_edge", "neo_c_edge", "neo_tall_edge"]: if parts.has(k): look[k] = _glow("2cd4e4", 1.15)
	look["neo_crate"] = _c("a83c58", night); look["neo_crate_trim"] = _c("8a2c4c", night)
	for k in "abcde": var n: String = "home_" + k; look.merge({n: pale, n + "_wood": wood, n + "_stone": stone, n + "_foot": stone, n + "_trim": pale, n + "_glass": pane, n + "_door": age["med_door"], n + "_leaf": leaf, n + "_bloom": leaf, n + "_awn": age["med_awn"], n + "_roof": roof, n + "_roof2": roof2})
	look.merge({"arch": stone, "arch_trim": pale, "oak_leaf": _c("8c9a3c", Color(0.50, 0.46, 0.52)), "oak_wood": wood, "plank": _c("a87a54", WOOD), "plank_iron": iron, "beam": iron,
		"stall": _c("b88858", WOOD), "stall_band": _c("f0e4d0", WALL), "stall_wood": _c("8c6448", WOOD), "stall_red": _c("c8604c", WALL), "stall_gold": pale, "stall_fish": _c("8fb0c0", WALL), "crate": _c("b88858", WOOD), "barrel": _c("98684a", WOOD), "hoops": iron, "baskets": _c("c89858", WOOD), "sign": _c("8a5a40", WOOD), "sign_paw": gold, "post": iron,
		"saveiro_rim": pale, "saveiro_band": pale, "saveiro_deck": _c("b88858", WOOD), "saveiro_mast": _c("8c6448", WOOD), "saveiro_jib": _c("f0e4d0", WALL)}, true)

func _land() -> void:
	var zs := PackedFloat32Array(); var at_z := SHORE + 2.0
	while at_z > NORTH: zs.append(at_z); at_z -= 0.8 if at_z > -100.0 else 2.0
	var st := SurfaceTool.new(); var nx := 128; var nz := zs.size() - 1
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:                             # each bank by itself, from its edge outwards
		var first := int(side > 0.0) * (nx + 1) * (nz + 1); var at := PackedVector3Array()
		for z in zs:
			for i in nx + 1: var s := -8.0 + i * 0.8 if i < 60 else 40.0 + (i - 60) * 2.1; var x := side * (edge(side, z) + s); at.append(Vector3(x, ground(x, z), z))
		for j in nz + 1:
			for i in nx + 1:
				var k := j * (nx + 1) + i; var u := at[mini(i + 1, nx) + j * (nx + 1)] - at[maxi(i - 1, 0) + j * (nx + 1)]; var v := at[i + mini(j + 1, nz) * (nx + 1)] - at[i + maxi(j - 1, 0) * (nx + 1)]
				st.set_normal((u.cross(v) * side).normalized()); st.set_color(paving(at[k].x, at[k].z)); st.add_vertex(at[k])
		for j in nz:
			for i in nx:
				var a := first + j * (nx + 1) + i; var quad := [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]
				if side < 0.0: quad.reverse()
				for k in quad: st.add_index(k)
	_mesh(st, Looks.shader("ist_ground.gdshader")).layers = 3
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
	if absf(z - SPAN) < 5.0 + room or Vector2(absf(x) - HALL.x, z - HALL.y).length() < 25.0 + room or Vector2(absf(x) - PYLON, (z - SPAN) * 0.6).length() < 7.0 + room or Vector2(absf(x) - TOWER.x, z - TOWER.z).length() < 58.0 + room: return false
	for at in STAIRS: if absf(z - at) < 3.6 + room: return false
	for c in GREAT: if Vector2(x - c[1], z - c[2]).length() < c[4] + room * 0.8: return false
	return true
func _houses() -> void:
	var n := 0
	for g in GREAT: _on(g[0], g[1], g[2], g[3]); placed.append([g[1], g[2], g[3], g[4] - 1.5, g[4] - 1.5, ground(g[1], g[2])])
	for side: float in [-1.0, 1.0]:
		for k in 5:
			var z := (SHORE - 7.0 if side < 0.0 else SHORE - 3.0) - k * 1.7
			while z > -128.0:
				var row: Array = ["home_a", "med_b", "home_c", "home_b", "med_a", "home_d", "med_c", "home_e"] if side < 0.0 else [["neo_d", "neo_f", "neo_a"], ["neo_a", "neo_b", "neo_f"], ["neo_b", "neo_c", "neo_e"], ["neo_c", "neo_e", "neo_b"], ["neo_c", "neo_b", "neo_c"]][k]
				var kind: String = row[(n * 3 + k) % row.size()]; var w: float = WIDE[kind]; z -= w; var x := side * (edge(side, z) + QUAY + STEP * k + 5.7)
				if _free(x, z, w): _house(kind, Vector3(x, 3.0 + 4.5 * k, z), Vector3(0, -side * PI / 2 + (0.05 * sin(n * 3.0) if side < 0.0 else 0.0), 0.0), n)
				z -= w + (0.3 if n % 4 else 2.0); n += 1
		for e in [[32.0, 0.13], [-20.0, 0.19]]:                   # those at the very edge, about to go
			_house("med_b" if side < 0.0 else "neo_f", Vector3(side * (edge(side, e[0]) + 2.6), 2.4, e[0]), Vector3(0.04, -side * PI / 2, 0.0), n, e[1] * side); n += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 460:                                                # the wood takes the old hills back
		var x := rng.randf_range(-200, -26); var z := rng.randf_range(NORTH + 20.0, 38.0); var s := absf(x) - edge(-1.0, z)
		if s < QUAY + 1.0 or not _free(x, z, 1.5) or s < QUAY + STEP * 5.0 + 3.0 and z > -122.0 and i % 4: continue
		_on("oak", x, z, i, rng.randf_range(0.9, 1.9))
	for i in 170:                                                # and more towers stand on the others
		var x := rng.randf_range(100, 195); var z := rng.randf_range(NORTH + 40.0, 36.0)
		if _free(x, z, 6.0) and (i % 2 or z < -110.0): _on(["neo_c", "neo_b", "neo_tall", "neo_e", "neo_big"][i % 5], x, z, -PI / 2)
func _house(kind: String, at: Vector3, lean: Vector3, n: int, tip := 0.0) -> void:
	var tile: Array = TILES[n % 3]; var more := {}
	if not kind.begins_with("neo"): more = {"": _c(PLASTER[(n * 3) % 5], dusk), "_roof": _c(tile[0], dusk), "_roof2": _c(tile[1], dusk)}
	_toss(kind, at, (Basis(Vector3.BACK, tip) * Basis.from_euler(lean)).get_euler(), more)
	if tip == 0.0: placed.append([at.x, at.z, lean.y, WIDE[kind] - 0.6, 3.2, at.y])

func _quays() -> void:
	for i in 8:                                                  # the old town's wall looks at the sea
		var x := -36.0 - i * 12.0; put("med_gap" if i in [2, 5] else "med_wall", Vector3(x, ground(x, 41.0), 41.0))
		if i % 2 == 0: put("med_stump" if i == 4 else "med_tower", Vector3(x + 6.0, ground(x + 6.0, 39.0) - 3.0, 39.0), i, 0.8)
	for side: float in [-1.0, 1.0]:
		for i in 7:
			var z := 27.0 - i * 18.0
			if absf(z - HALL.y) < 27.0 or absf(z - SPAN) < 9.0: continue
			var x := side * (edge(side, z) + 10.0)
			if side < 0.0: _on("stall", x, z - 3.0, PI / 2); _on("crate", x - 1.0, z - 6.0, z); _on("barrel", x, z - 7.2); _on("hoops", x, z - 7.2); _on("baskets", x + 1.0, z - 5.6, z)
			elif i % 2: _on("neo_crate", x + 2.0, z - 3.0, 0.1 * i + PI / 2); if i % 4 == 1: put("neo_crate", Vector3(x + 2.3, 5.6, z - 2.6), PI / 2 + 0.2)
	for z in [-74.0, -102.0]: put("stall", Vector3(-34.0, 3.05, z), PI / 2 + 0.4)
	put("sign", Vector3(-31.0, 5.9, -72.0), PI / 2 - 0.7, 1.6, {"_moon": null}); put("post", Vector3(-31.0, 3.1, -72.6))
	for i in 15: var z := 38.0 - i * 10.0; if absf(z - BRIDGE) > 4.0: _on("neo_pole", edge(1.0, z) + 1.6, z, PI / 2)
	for x in [42.0, 62.0, 82.0]: for at in STAIRS: _on("neo_pole", x, at + 3.8, PI)
	for i in 16:                                                 # wires over the streets of the night
		var x := 42.0 + i * 3.6; var y := ground(x, STAIRS[i % 2]) + 9.0 + 5.0 * (i % 3); _beam(Vector3(x, y, STAIRS[i % 2] - 5.0), Vector3(x + 2.0 * sin(i), y - 1.0, STAIRS[i % 2] + 5.0), 0.09, "1c1c2c")
	for l in [[33, 5, 22, "ff3a90"], [34, 5, -12, "2cd4e4"], [34, 5, -62, "ff3a90"], [36, 6, -92, "2cd4e4"], [52, 13, -9, "ff3a90"], [74, 22, -9, "2cd4e4"]]: _light(Vector3(l[0], l[1], l[2]), 26.0, 1.3, l[3])
	for b in [[-44.0, 62.0, 0.7], [-70.0, 84.0, 1.2]]: _boat("saveiro", Vector3(b[0], 0.0, b[1]), b[2])
func _boat(what: String, at: Vector3, turn: float) -> void:
	var boat := Node3D.new()
	add_child(boat)
	put(what, Vector3.ZERO, turn, 1.0, {} if what == "ferry" else {"": _c("a85848", WALL), "_sail": _c("ecd8b4", Color(0.66, 0.60, 0.76))}, boat)
	boat.position = at
	moving.append([boat, "boat", at.y, at.x])

func _bridges() -> void:
	put("med_gate", Vector3(-PYLON, 0, SPAN)); put("neo_gate", Vector3(PYLON, 0, SPAN))
	put("med_end", Vector3(-23, 0, SPAN)); put("neo_end", Vector3(23, 0, SPAN)); put("neo_pillar", Vector3(29.5, 0, SPAN))
	for x in [35.0, 47.0, 59.0, 71.0, 83.0, 95.0]: put("med_viaduct", Vector3(-x, 0, SPAN)) if x != 47.0 else null; put("neo_deck", Vector3(x, 0, SPAN)); if x != 47.0: put("neo_pillar", Vector3(x, 0, SPAN))
	_hold_all("neo_end", Transform3D(Basis(Vector3.BACK, 0.95) * Basis(Vector3.RIGHT, 0.12), Vector3(17.0, 17.5, SPAN)) * Transform3D(Basis(), Vector3(0, -ROAD, 0)))      # a piece that still hangs on
	put("med_half", Vector3(-TOWER.x, TOWER.y, TOWER.z), 0.0, 2.2); put("neo_half", TOWER, 0.0, 2.2)
	put("arch", Vector3(-(edge(-1.0, BRIDGE) - 3.4), 3.0, BRIDGE)); _hold_all("arch", Transform3D(Basis(Vector3.BACK, -0.10), Vector3(-(edge(-1.0, BRIDGE) - 12.0), 2.5, BRIDGE)))
	put("neo_deck", Vector3(edge(1.0, BRIDGE) - 4.0, 3.0 - ROAD, BRIDGE))
	var from := -(edge(-1.0, BRIDGE) - 16.0); var to := edge(1.0, BRIDGE) - 9.6; var n := ceili((to - from) / 1.05)
	for i in n + 1: var t := float(i) / n; _hold_all("plank", Transform3D(Basis(Vector3.BACK, 0.2 * (t - 0.5)) * Basis(Vector3.RIGHT, 0.05 * sin(i * 2.0)), Vector3(lerpf(from, to, t), hang(t), BRIDGE)))
	for z in [-1.5, 1.5]:
		for i in 12: var a := i / 12.0; var b := (i + 1) / 12.0; _beam(Vector3(lerpf(from, to, a), hang(a) + 1.1, BRIDGE + z), Vector3(lerpf(from, to, b), hang(b) + 1.1, BRIDGE + z), 0.07, "8a6a50")
func hang(t: float) -> float: return 2.4 - 1.6 * 4.0 * t * (1.0 - t)      # height of the footbridge, t from bank to bank
