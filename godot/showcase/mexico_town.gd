extends "res://showcase/townkit.gd"
## Mexico City, the seventh city, the one of Mercy, a design: a painted town in the lake that came back. In the middle a stepped pyramid 200 m high gives water out of a golden bowl, and never stops.
## It gives to everyone and asks for nothing, and it is too much: the streets became canals, houses tear loose and drift, the church went down to its windows. The people live on boats and floating gardens, and the lake is full of flowers.
## You come over the stone causeway from +Z to the square before the pyramid. The water is at y = 0. `ground(x, z)`: the causeway and the square are at ROAD, the wooden docks before the houses at DOCK, all the rest is lake bed.

const ROAD := 1.2
const DOCK := 0.9
const PYRAMID := Vector3(0, 0, -178)
const SQUARE := Rect2(-34, -78, 68, 54)              # open, for a fight
const CROSS := [68.0, 20.0]                           # z of the canals across, each with its bridges
const ROWS := [[21.6, 4], [48.0, 3], [76.0, 3], [104.0, 2]]      # x of the rows of houses
## Where the jets from the bowl come down, on either side: x, z.
const JETS := [Vector2(58, -8), Vector2(118, -66), Vector2(90, 62)]
const PAINT := ["e84c7c", "2c6cc4", "f4b428", "f07838", "3cac9c", "c43c4c", "8c5cb8", "f4e0b8", "68b0dc"]
var shade := Color(0.64, 0.54, 0.78)

func ground(x: float, z: float) -> float:
	if absf(x) < 5.6 and z > SQUARE.end.y - 1.0 and z < 180.0 or SQUARE.has_point(Vector2(x, z)): return ROAD
	if absf(absf(x) - 15.8) < 1.7 and z > -20.0 and z < 124.0: return DOCK
	return -4.0

func _ready() -> void:
	_air()
	_load(["mexico", "castle", "salvador", "railtown", "props", "things"])
	_looks()
	_stone()
	_town()
	_pyramid()
	_water()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "wood", "bloom", "bloom2", "bloom3", "gold", "leaf", "soil", "floor", "water", "band", "table", "bench"] and n != "pyramid_trim": m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving: b[0].position.y = b[2] + 0.08 * sin(clock * 0.9 + b[3]); b[0].rotation.z = 0.025 * sin(clock * 0.7 + b[3])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("mex_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("c8dce0")
	env.fog_depth_begin = 150.0
	env.fog_depth_end = 800.0
	env.fog_density = 0.45
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 32, 0)
	sun.light_color = Color("fff0d0")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var leaf := Color(0.44, 0.56, 0.62); var petal := Color(0.80, 0.56, 0.62); var gold := _c("f4b428", Color(0.86, 0.62, 0.50), {"gloss": 0.9})
	var kind := {"": _c("f4e0b8", shade), "trim": _c("fff2da", Color(0.74, 0.66, 0.84)), "base": _c("a85848", shade), "glass": _c("3c5474", shade, {"gloss": 0.5}), "lit": _glow("ffd488", 1.0), "wood": _c("7a4838", shade), "roof": _c("d87c50", shade), "dark": _c("4a3448", shade), "bloom": _c("ff9018", petal), "bloom2": _c("e8387c", petal), "bloom3": _c("ffd83c", petal), "leaf": _c("5c9c3c", leaf), "iron": _c("3c3048", shade), "tile": _c("f0b83c", shade, {"gloss": 0.5}), "gold": gold, "deck": _c("c08c58", shade), "post": _c("fff2da", shade), "bench": _c("e8b04c", shade), "table": _c("c87848", shade), "band": _c("fff2da", shade), "arch": _c("f4c434", shade), "soil": _c("6c4838", shade)}
	for n: String in parts:
		for k: String in ["mex_a", "mex_b", "mex_c", "mex_d", "mex_e", "templo", "punt", "bed", "willow", "arco", "dock", "stand"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	var stone := Looks.shader("mex_stone.gdshader")
	look.merge({"templo": _c("f0a090", shade), "arco": _c("c8a890", shade), "dock": _c("b88858", shade), "stand_roof": _c("e8387c", shade), "pyramid": stone, "pyramid_trim": _c("e4c8a0", shade), "pyramid_panel": _c("b8483c", shade), "pyramid_stair": _c("8c98b0", shade), "pyramid_floor": _c("b0a878", shade), "pyramid_gold": gold, "pyramid_dark": _c("2c2438", shade), "pyramid_jade": _c("2cac94", shade, {"gloss": 0.8}), "pyramid_water": Looks.shader("mex_fall.gdshader", {"flat_": 1.0}),
		"oak_wood": kind["wood"], "oak_leaf": _c("7cb03c", leaf), "sign": kind["wood"], "sign_paw": gold, "post": kind["wood"], "crate": _c("b88858", WOOD), "barrel": _c("98684a", WOOD), "hoops": kind["iron"], "baskets": _c("c89858", WOOD), "beam": kind["wood"]}, true)

func _stone() -> void:                                       # the causeway and the square
	var mat := Looks.shader("mex_ground.gdshader"); var rim := _c("d8b898", shade)
	for r: Rect2 in [Rect2(-5.6, SQUARE.end.y, 11.2, 156.0), SQUARE]:
		_box(Vector3(r.position.x, -4, r.position.y), Vector3(r.end.x, ROAD, r.end.y), mat)
		for s in [0, 1]: _box(Vector3([r.position.x, r.end.x][s] - 0.35, -4, r.position.y), Vector3([r.position.x, r.end.x][s] + 0.35, ROAD + 0.28, r.end.y), rim)
	for s in [-1.0, 1.0]: _box(Vector3(minf(s * 5.6, s * 34.3), -4, SQUARE.end.y - 0.35), Vector3(maxf(s * 5.6, s * 34.3), ROAD + 0.28, SQUARE.end.y + 0.35), rim)
	_box(Vector3(-420, -4.4, -620), Vector3(420, -4.0, 320), _c("6c9c8c", shade))

func _home(kind: String, at: Transform3D, i: int) -> void:
	for n: String in parts:
		if n == kind: _hold(n, _c(PAINT[i % 9], shade), at)
		elif n.begins_with(kind + "_") and look.has(n): _hold(n, look[n], at)
func _town() -> void:
	var wide := {"mex_a": 4.7, "mex_b": 3.7, "mex_c": 5.3, "mex_d": 4.1, "mex_e": 3.3}; var n := 0
	for s: float in [-1.0, 1.0]:
		for row in ROWS.size():
			var x: float = ROWS[row][0]; var z := 128.0 - 5.0 * row; n += 3
			while z > -26.0:
				var kind: String = ["mex_c", "mex_b", "mex_a", "mex_d", "mex_e", "mex_a", "mex_d", "mex_b"][(n * 3 + row) % 8]; var w: float = wide[kind]; z -= w; n += 1
				var open := true
				for c: float in CROSS: open = open and absf(z - c) > 6.0 + w
				var pull := 99.0
				for j: Vector2 in JETS: pull = minf(pull, Vector2(x - j.x, z - j.y).length())
				if open and pull > 9.0:
					var at := Transform3D(Basis(Vector3.UP, -s * PI / 2), Vector3(s * x, 0, z))
					if pull < 27.0:                     # torn loose by the water, on the way round it
						var k := (27.0 - pull) / 18.0; at = Transform3D(Basis(Vector3.BACK, s * (0.12 + 0.26 * k) * (1.0 if n % 2 else -0.8)) * Basis(Vector3.RIGHT, 0.24 * k * sin(n * 1.7)) * Basis(Vector3.UP, -s * PI / 2 + 0.9 * k * sin(n)), Vector3(s * x, 1.6 * k * sin(n * 2.3) + 0.8, z))
					elif row > 1 and n % 3 == 0: at = Transform3D(Basis(Vector3.BACK, 0.08 * sin(n * 1.3)) * at.basis, at.origin - Vector3(0, 1.5 + (n % 4) * 0.7, 0))
					_home(kind, at, n); placed.append([s * x, z, -s * PI / 2, w - 0.2, 4.0, at.origin.y])
				z -= w + (0.15 if n % 4 else 1.6)
		for i in 24:
			var z := -17.0 + i * 5.95
			if absf(z - CROSS[0]) > 6.0 and absf(z - CROSS[1]) > 6.0: put("dock", Vector3(s * 15.8, 0, z), s * PI / 2)
		for c: float in CROSS: put("arco", Vector3(s * 10.6, 0, c + 9.0), 0.0, 1.0, {}, null, [], Vector3(0.80, 1, 1)); put("arco", Vector3(s * 15.8, 0, c), PI / 2, 1.0, {}, null, [], Vector3(0.95, 0.9, 0.8))
	_hold_all("templo", Transform3D(Basis.from_euler(Vector3(-0.06, 0.7, 0.10)) * Basis.from_scale(Vector3.ONE * 1.7), Vector3(-62, -4.5, -50)))      # the church, with water up to its windows
	for i in 34:                                             # boats in the canals
		var side := -1.0 if i % 2 else 1.0; var lane: float = [10.6, 34.0, 62.0, 10.6][i % 4]; var z := 116.0 - i * 4.1; if lane < 12.0 and (absf(z - CROSS[0] - 9.0) < 8.0 or absf(z - CROSS[1] - 9.0) < 8.0): continue
		_punt(Vector3(side * (lane + 0.5 * sin(i * 3.0)), 0, z), (0.0 if i % 3 else PI) + 0.1 * sin(i * 5.0), i)
	for b in [[44, -40, 0.7], [52, -60, 1.4], [40, -92, 2.2], [-42, -84, 0.6], [-96, -30, 1.2], [70, -84, 0.2], [-30, -96, 1.7], [18, -90, 1.3], [-14, -88, 1.9], [84, 20, 0.5], [-88, 14, 2.6]]: _punt(Vector3(b[0], 0, b[1]), b[2], int(absf(b[0])))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 70:                                             # floating gardens, out on the lake
		var x := rng.randf_range(-210, 210); var z := rng.randf_range(-190, 150); if absf(x) < 118.0 and z > -34.0 or absf(x) < 100.0 and z < -30.0 and not (absf(x) > 46.0 and absf(x) < 88.0 and z > -78.0 and z < -66.0): continue
		var turn := rng.randf() * PI; if i % 2 == 0: put("bed", Vector3(x, 0, z), turn)
		else: put("bed", Vector3(x, 0, z), turn, 1.0, {"_bloom": null, "_bloom2": null, "_leaf": null})
		for k in 4: put("willow", Vector3(x, 0.4, z) + Basis(Vector3.UP, turn) * Vector3([-6, -2, 2.5, 6][k], 0, [2.4, -2.4, 2.4, -2.4][k]), k, rng.randf_range(0.8, 1.4))
	for b in [[43, -34, 0.2], [47, -72, 1.5], [-45, -20, 0.1], [-40, -88, 0.1]]: put("bed", Vector3(b[0], 0, b[1]), b[2])
	for s in [-1.0, 1.0]:
		for i in 5: put("stand", Vector3(s * 30.5, ROAD, -71.0 + i * 8.6), -s * PI / 2, 1.1, {"_roof": _c(["e8387c", "2c8cc4", "f07838", "3cac6c", "8c5cb8"][(i + int(s) + 1) % 5], shade)})
		for i in 9: var z := 118.0 - i * 14.5; if absf(z - CROSS[0] - 9.0) > 4.0 and absf(z - CROSS[1] - 9.0) > 4.0: put("stand", Vector3(s * 4.3, ROAD, z), -s * PI / 2, 0.82, {"_roof": _c(["2c8cc4", "e8387c", "3cac6c", "f07838"][i % 4], shade)}) if i % 2 == int(s > 0.0) else put("oak", Vector3(s * 4.6, ROAD, z), i, 0.55)
	put("sign", Vector3(-27.4, ROAD + 3.2, -31.5), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-27.4, ROAD, -32.1))      # here monsters are exchanged
	for c in [["crate", -29.8, -30.0, 0.3], ["barrel", -31.4, -29.0, 0.0], ["hoops", -31.4, -29.0, 0.0], ["baskets", -25.8, -29.4, 1.0], ["crate", 29.0, -30.4, 0.8]]: _on(c[0], c[1], c[2], c[3], 1.2)
	for i in 9: var z := 112.0 - i * 13.0; _banner(Vector3(-17.4, 7.8, z), Vector3(17.4, 7.8, z - 3.0), i)
	for s in [-1.0, 1.0]: for i in 4: _banner(Vector3(s * 26.0, 9.0, 104.0 - i * 27.0), Vector3(s * 44.0, 9.0, 101.0 - i * 27.0), i + 2)
func _punt(at: Vector3, turn: float, i: int) -> void:
	put("punt", at, turn, 1.0, {"": _c(PAINT[(i * 4) % 9], shade), "_roof": _c(PAINT[(i * 4 + 3) % 9], shade), "_arch": _c(PAINT[(i * 4 + 2) % 9], shade), "_band": _c(PAINT[(i * 4 + 7) % 9], shade)})
## Cut paper on a string over the street.
func _banner(a: Vector3, b: Vector3, i: int) -> void:
	var n := roundi(a.distance_to(b) / 1.5); var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 5.6 * t * (1.0 - t), 0)
	for k in 10: _beam(at.call(k / 10.0), at.call((k + 1) / 10.0), 0.035, "fff6e6")
	for k in n:
		var p: Vector3 = at.call((k + 0.08) / n); var q: Vector3 = at.call((k + 0.92) / n); var x := q - p; var y := Vector3(0, 0.95, 0)
		if not parts.has("sheet"): parts["sheet"] = QuadMesh.new()
		_hold("sheet", _paper((i * 2 + k) % 5), Transform3D(Basis(x, y, x.cross(y).normalized()), (p + q) / 2.0 - Vector3(0, 0.5, 0)))
func _paper(k: int) -> Material:
	if not mixed.has(["paper", k]): mixed[["paper", k]] = Looks.shader("mex_paper.gdshader", {"tint": Color(["ff3c84", "2cb4d8", "ffb01c", "54bc4c", "a45cd8"][k])})
	return mixed[["paper", k]]

func _pyramid() -> void:
	put("pyramid", PYRAMID)
	var fall := Looks.shader("mex_fall.gdshader"); fall.render_priority = 1
	for i in 7:                                              # the water stairs on all four sides
		var r := 82.0 - 9.5 * i; var y0 := 20.0 * i; var top := r - 4.0
		for t in 4:
			var turn := Basis(Vector3.UP, t * PI / 2); var line := []
			var steps := [Vector2(top - 5.6, y0 + 20.7), Vector2(top + 0.4, y0 + 20.5), Vector2(top + 2.6, y0 + 16.0), Vector2(r + 2.4, y0 + 8.0), Vector2(r + 5.6, y0 + 0.9), Vector2(r + 7.0, y0 + 0.5)]
			for p in steps: line.append([PYRAMID + turn * Vector3(-11.4, p.y, p.x), PYRAMID + turn * Vector3(11.4, p.y, p.x)])
			_sheet(line, fall, 23.0, 140.0 - y0)
	for k in 8:                                              # the bowl runs over
		var mid := PI / 8 + k * PI / 4; var line := []
		for j in 15: var t := j / 14.0; var row := []; for q in 9: var a := mid + (q / 8.0 - 0.5) * (0.46 - 0.10 * t); var r := 39.4 + 9.0 * sqrt(t); row.append(PYRAMID + Vector3(r * sin(a), 196.4 - 115.0 * t * t, r * cos(a))); line.append(row)
		_sheet(line, fall, 18.0, k * 31.0)
	for s in [-1.0, 1.0]:                                    # and throws its water over the town
		for j: Vector2 in JETS:
			var end := Vector3(s * j.x, 0, j.y); var dir := Vector3(end.x - PYRAMID.x, 0, end.z - PYRAMID.z); var far := dir.length(); dir /= far; var start := PYRAMID + dir * 34.0; var side := dir.cross(Vector3.UP); var line := []
			for i in 41:
				var t := i / 40.0; var at := start.lerp(end, t); at.y = 193.0 + 150.0 * t - 343.0 * t * t; var wide := lerpf(2.6, 6.4, t); var slope := Vector3(dir.x, (150.0 - 686.0 * t) / (far - 34.0), dir.z).normalized(); var up := side.cross(slope).normalized(); var row := []
				for q in 11: var a := q * TAU / 10.0; row.append(at + side * cos(a) * wide + up * sin(a) * wide * 0.6)
				line.append(row)
			_sheet(line, fall, 20.0, j.x)
	for i in 60:                                             # green on the terraces
		var a := i * 2.399; var k := i % 6; var r := 82.0 - 9.5 * k - 6.8; var q := 1.0 if i % 3 else -1.0; var along := (0.30 + 0.62 * absf(sin(i * 7.7))) * r; if along < 17.0: along = 19.0
		var turn := Basis(Vector3.UP, (i % 4) * PI / 2); put("oak", PYRAMID + turn * Vector3(q * along, 20.0 * k + 20.0, r), a, 1.0 + 0.5 * absf(sin(a)))
## Water that hangs or falls: rows of points from its start to its end. wide: metres across.
func _sheet(line: Array, mat: Material, wide: float, off: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n: int = line[0].size(); var gone := off
	for j in line.size():
		if j: gone += line[j][0].distance_to(line[j - 1][0])
		for i in n: st.set_uv(Vector2(wide * i / (n - 1.0) + off, gone)); st.set_normal(Vector3.UP); st.add_vertex(line[j][i])
	for j in line.size() - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + n, a + 1, a + 1, a + n, a + n + 1]: st.add_index(k)
	_mesh(st, mat)
func _water() -> void:
	var lake := MeshInstance3D.new(); lake.mesh = PlaneMesh.new(); lake.mesh.size = Vector2(1600, 1600); lake.position = Vector3(0, 0, -100); var jets := PackedVector2Array()
	for j: Vector2 in JETS: jets.append(j); jets.append(Vector2(-j.x, j.y))
	lake.material_override = Looks.shader("mex_water.gdshader", {"jets": jets, "spring": Vector2(PYRAMID.x, PYRAMID.z)})
	add_child(lake)
	for j: Vector2 in jets:                                  # where a jet comes down the lake boils up
		for k in 2:
			var line := []
			for i in 6: var t := i / 5.0; var row := []; for q in 37: var a := q * TAU / 36.0; var r := lerpf(5.0, 14.0 - 4.0 * k, t) + 0.8 * sin(a * 5.0 + k); row.append(Vector3(j.x + r * sin(a), (3.0 + 3.5 * k) * pow(1.0 - t, 1.6) * (1.0 + 0.22 * sin(a * 7.0 + k * 2.0)) - 0.2, j.y + r * cos(a))); line.append(row)
			_sheet(line, Looks.shader("mex_fall.gdshader", {"foam": 1.0}), 60.0, k * 9.0)
