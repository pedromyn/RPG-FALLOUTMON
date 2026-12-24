extends "res://showcase/townkit.gd"
## Cairo, the ninth city, the one of Wisdom, a design: a town in the desert at the foot of an open book 200 m high, which writes down all that happens and forgets nothing.
## It knows too much: ink runs out between its pages and has become the town's river, pages tear loose and come down over streets and houses, and the closed books it has filled lie in the sand like hills and pyramids.
## Round the old town lie four newer quarters, each with a landmark (PLACES): the hourglass that has a village on its sand, the inkwell with its quill, the lantern that keeps a star, and the book out of which a palace of paper unfolds. The west road (z = 66) and the ink that runs east (z = 88) lead to them.
## You come along the ink from +Z, through the gate and the market, to the square before the book. Streets are at y = 0; further out the sand rises over the houses. `ground(x, z)` gives its height.

const BOOK := Vector3(0, -6, -156)
const SQUARE := Rect2(-34, -50, 68, 58)              # open, for a fight
const INK := -0.7
const ROWS := [[15.2, 1], [24.6, -1], [40.0, 1], [49.4, -1], [66.0, 1], [84.0, 1], [102.0, -1], [120.0, 1]]      # x of the rows of houses, and whether they face the ink
## Middle, the radius of its open square, and how far its houses reach.
const PLACES := {"hours": [Vector2(-196, 0), 47.0, 92.0], "well": [Vector2(200, 6), 47.0, 92.0], "starlamp": [Vector2(-168, 158), 44.0, 88.0], "popup": [Vector2(178, 172), 82.0, 108.0]}
const TOMES := [[-122, -76, -0.9, 0.12, -0.20, 1.25, 0], [118, -86, 1.1, 0.14, 0.12, 1.2, 3], [-300, 80, 0.4, 0.10, 0.16, 1.5, 1], [312, 90, -0.5, -0.08, -0.14, 1.5, 2]]
var shade := Color(0.52, 0.47, 0.76)
var paper: Material

func ground(x: float, z: float) -> float:
	var a := absf(x); if a < 5.0 and (z > 8.0 or z < -50.0) and z > -150.0: return -3.0
	var level := 0.0
	for k: String in PLACES: level = maxf(level, 1.0 - smoothstep(PLACES[k][2] - 8.0, PLACES[k][2] + 34.0, Vector2(x, z).distance_to(PLACES[k][0])))
	if x < 0.0 and x > -200.0: level = maxf(level, 1.0 - smoothstep(12.0, 40.0, absf(z - 66.0)))
	if x > 0.0 and x < 200.0: level = maxf(level, 1.0 - smoothstep(14.0, 40.0, absf(z - 88.0)))
	if a < 35.0 and z > -50.0 and z < 150.0: return 0.0
	var wave := 0.5 + 0.5 * sin(x * 0.045 + 1.4 * sin(z * 0.021)) * cos(z * 0.034 + 0.6 * sin(x * 0.03)); var h := smoothstep(32.0, 110.0, a) * (3.0 + 13.0 * wave)
	h += smoothstep(-52.0, -120.0, z) * smoothstep(9.0, 46.0, a) * (6.0 + 8.0 * wave) * smoothstep(-260.0, -160.0, z) + smoothstep(150.0, 210.0, z) * 10.0 * wave
	return h * (1.0 - level) - 0.35 * (1.0 - smoothstep(32.0, 45.0, a)) * float(z > -52.0)

func _ready() -> void:
	_air()
	_load(["cairo", "cairo_more", "props", "things", "railtown"])
	_looks()
	_land()
	_library()
	_town()
	_places()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "dark", "gold", "stripe", "red", "dome", "roof", "inside", "edge", "shelf", "leaf", "pane", "pane2", "fall", "fold"] and not n.begins_with("library_edge"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("cai_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("d88c78")
	env.fog_depth_begin = 140.0
	env.fog_depth_end = 760.0
	env.fog_density = 0.5
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, 40, 0)
	sun.light_color = Color("ffd09c")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var gold := _c("f0b040", Color(0.80, 0.58, 0.52), {"gloss": 0.9}); paper = Looks.shader("cai_page.gdshader", {"loose": 1.0})
	var kind := {"": _c("e0a878", shade), "stripe": _c("b4624c", shade), "trim": _c("f4d8a8", shade), "wood": _c("6c4038", shade), "lit": _glow("ffbe60", 1.15), "dark": _c("3c2c48", shade), "roof": _c("c89068", shade), "cloth": _c("c83c38", shade), "dome": _c("2c8c98", shade, {"gloss": 0.5}), "gold": gold, "red": _c("b83c34", shade), "leaf": _c("5c8c4c", shade)}
	for n: String in parts:
		for k: String in ["bayt_a", "bayt_b", "bayt_c", "bayt_d", "bayt_e", "spire_a", "spire_b", "hall", "bab", "qantara", "souk_a", "souk_b", "fanoos", "datepalm", "tome", "cradle"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	var edge := _c("ecd4a4", shade)
	look.merge({"library_page": Looks.shader("cai_page.gdshader"), "library_edge": edge, "library_shelf": _c("c89c6c", shade), "library_lit": kind["lit"], "library_dark": kind["dark"], "library_cover": _c("24488c", shade, {"gloss": 0.3}), "library_inside": _c("a83440", shade), "library_gold": gold, "tome_edge": edge, "loose_a": paper, "loose_b": paper, "loose_c": paper, "drape": Looks.shader("cai_page.gdshader", {"loose": 2.0}), "spire_a": _c("f0c898", shade), "spire_b": _c("e8b888", shade), "hall": _c("ecc090", shade), "bab": _c("d89c70", shade),
		"hours": _c("ecc090", shade), "hours_glass": Looks.shader("cai_glass.gdshader"), "hours_sand": _c("f6d490", shade), "hours_fall": _glow("ffe0a0", 1.0), "hours_gold": gold, "hours_dome": kind["dome"], "hours_stripe": kind["stripe"], "well_cover": _c("2c5ca4", shade, {"gloss": 0.7}), "well_gold": gold, "well_lit": kind["lit"], "well_ink": _c("1c1c44", shade), "quill_trim": kind["trim"], "quill_feather": _c("2c9ca0", shade), "quill_feather2": _c("f8ecd0", shade),
		"starlamp_gold": gold, "starlamp_trim": kind["trim"], "starlamp_dome": kind["dome"], "starlamp_lit": kind["lit"], "starlamp_pane": _glow("ffc060", 1.0), "starlamp_pane2": _glow("f07c5c", 1.0), "popup_cover": _c("a83440", shade), "popup_edge": edge, "popup_page": _c("f6e8c8", Color(0.76, 0.68, 0.84)), "popup_blue": _c("3c78b8", Color(0.76, 0.68, 0.84)), "popup_coral": _c("ec7860", Color(0.76, 0.68, 0.84)), "popup_cream": _c("fdf0d4", Color(0.76, 0.68, 0.84)), "popup_leaf": _c("5ca894", Color(0.76, 0.68, 0.84)), "popup_gold": gold, "popup_trim": kind["trim"], "popup_lit": kind["lit"], "popup_fold": _c("dcc8a0", shade),
		"sign": kind["wood"], "sign_paw": gold, "post": kind["wood"], "crate": _c("a87850", WOOD), "barrel": _c("98684a", WOOD), "hoops": kind["dark"], "baskets": _c("c89858", WOOD), "beam": kind["wood"]}, true)

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var step := 5.0; var n := 161; var m := 121
	for j in m:
		for i in n: var x := (i - 80) * step; var z := 230.0 - j * step; st.set_normal(Vector3(ground(x - 2.0, z) - ground(x + 2.0, z), 4.0, ground(x, z - 2.0) - ground(x, z + 2.0)).normalized()); st.add_vertex(Vector3(x, (ground(x, z) if absf(x) > 7.0 else minf(ground(x, z), -3.0)) - (0.6 if absf(x) < 34.0 and z > -51.0 and z < 151.0 else 0.0), z))
	for j in m - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + n, a + 1, a + 1, a + n, a + n + 1]: st.add_index(k)
	_mesh(st, Looks.shader("cai_sand.gdshader"))
	var plane := MeshInstance3D.new(); plane.mesh = PlaneMesh.new(); plane.mesh.size = Vector2(3000, 3000); plane.position.y = -3.5; plane.material_override = Looks.shader("cai_sand.gdshader"); add_child(plane)
	var slab := Looks.shader("cai_sand.gdshader", {"paved": 1.0}); var rim := look["bab_trim"] as Material
	_box(Vector3(SQUARE.position.x, -4, SQUARE.position.y), Vector3(SQUARE.end.x, 0, SQUARE.end.y), slab)
	for s in [-1.0, 1.0]:
		_box(Vector3(minf(s * 5.0, s * 34.0), -4, 8), Vector3(maxf(s * 5.0, s * 34.0), 0, 150), slab)
		for r in [[8.0, 150.0], [-150.0, -50.0]]: _box(Vector3(minf(s * 4.7, s * 5.4), -4, r[0]), Vector3(maxf(s * 4.7, s * 5.4), 0.35, r[1]), rim)
	for z in [8.0, -50.0]: _box(Vector3(-5.4, -4, z - 0.4), Vector3(5.4, 0.7, z + 0.4), rim)
	var ink := Looks.shader("cai_ink.gdshader")
	for r in [[-152.0, -50.0], [8.0, 230.0]]: _sheet([[Vector3(-5, INK, r[0]), Vector3(5, INK, r[0])], [Vector3(-5, INK, r[1]), Vector3(5, INK, r[1])]], ink, 10.0, r[0])
	var fall := Looks.shader("cai_ink.gdshader", {"speed": 9.0}); var line := []                                      # it comes out between the pages
	for j in 25:
		var t := j / 24.0; var row := []; var wide := lerpf(4.0, 9.0, t) + 0.8 * sin(t * 9.0)
		for q in 9: var a := (q / 8.0 - 0.5) * 2.0; row.append(BOOK + Vector3(a * wide, lerpf(172.0, 5.0, t), 12.0 + 10.0 * t - 5.0 * a * a + 1.5 * sin(t * 7.0)))
		line.append(row)
	_sheet(line, fall, 12.0, 0.0)
	for k in 3:                                              # and boils up where it lands
		var ring := []
		for i in 5: var t := i / 4.0; var row := []; for q in 25: var a := q * TAU / 24.0; var r := lerpf(5.0 + 2.0 * k, 11.0 + 2.0 * k, t); row.append(Vector3(r * sin(a), (6.5 - 2.0 * k) * pow(1.0 - t, 1.5) * (1.0 + 0.3 * sin(a * 5.0 + k * 2.0)) - 0.8, -133.0 + r * cos(a) * 0.7)); ring.append(row)
		_sheet(ring, ink, 40.0, k * 11.0)
func _sheet(line: Array, mat: Material, wide: float, off: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n: int = line[0].size(); var gone := off
	for j in line.size():
		if j: gone += line[j][0].distance_to(line[j - 1][0])
		for i in n: st.set_uv(Vector2(wide * i / (n - 1.0) + off, gone)); st.set_normal(Vector3.UP); st.add_vertex(line[j][i])
	for j in line.size() - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + n, a + 1, a + 1, a + n, a + n + 1]: st.add_index(k)
	_mesh(st, mat).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _library() -> void:
	put("library", BOOK)
	for c in [[-40, 96, 0.0], [-74, 58, 0.0], [84, 118, 0.0], [46, 30, 0.0]]:                      # those who write
		var u := absf(c[0]) / 134.0; put("cradle", BOOK + Vector3(c[0], c[1], 34.0 * (1.0 - pow(1.0 - minf(u * 1.15, 1.0), 3.2)) * (1.0 - 0.45 * u) + 40.0 * pow(u, 2.2) + 3.0), -signf(c[0]) * 0.1)
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 46:                                             # the pages that have come loose, on their way over the town
		var t := (i + rng.randf()) / 46.0; var a := 0.5 + t * 5.4; var r := lerpf(96.0, 60.0, t); var at := Vector3(18.0 + r * cos(a) * 1.1, lerpf(168.0, 16.0, pow(t, 0.8)) + rng.randf_range(-9, 9), lerpf(-86.0, 26.0, t) + r * sin(a) * 0.55)
		if at.z < -104.0: at.z = -100.0
		_toss("loose_" + ["a", "b", "c"][i % 3], at, Vector3(rng.randf_range(0.2, 1.3), a + rng.randf_range(-0.6, 0.6), rng.randf_range(-0.7, 0.7)), {}, rng.randf_range(0.42, 0.80))
	for c in [[-24, -38, 0.06, 0.4], [25, 0, 0.1, -0.7], [-8.2, 96, 0.05, 0.1], [20, -44, 0.08, 1.2]]: _toss("loose_" + ["a", "b", "c", "a"][int(absf(c[0])) % 4], Vector3(c[0], 0.75, c[1]), Vector3(0, c[3], 0), {}, 0.30)
	for p in [[-265, -150, 3.3, 7, 0.3], [285, -210, 3.8, 7, -0.4], [-420, -330, 4.4, 7, 0.9], [150, -330, 3.2, 6, 0.1], [400, -40, 3.0, 6, 0.7]]:      # pyramids of the books that are full
		var y := ground(p[0], p[1]) - 9.0
		for k in int(p[3]): var size: float = p[2] * (1.0 - 0.125 * k); _tome(Transform3D(Basis(Vector3.UP, p[4] + (PI / 2 if k % 2 else 0.0) + 0.10 * sin(k * 2.4)) * Basis.from_scale(Vector3(size, size, size * 1.25)), Vector3(p[0], y, p[1])), k + int(p[2] * 3.0)); y += 12.0 * size
	for b in TOMES: _tome(Transform3D(Basis.from_euler(Vector3(b[3], b[2], b[4])) * Basis.from_scale(Vector3.ONE * b[5]), Vector3(b[0], ground(b[0], b[1]) - 2.0, b[1])), b[6])
func _tome(at: Transform3D, i: int) -> void:
	for n: String in parts:
		if n == "tome": _hold(n, _c(["a83440", "24608c", "2c7c60", "b86c2c"][i % 4], shade, {"gloss": 0.2}), at)
		elif n.begins_with("tome_") and look.has(n): _hold(n, look[n], at)

## Whether a house w wide on either side can stand there: off the squares, the roads and the great books.
func _free(x: float, z: float, w: float) -> bool:
	for k: String in PLACES: if Vector2(x, z).distance_to(PLACES[k][0]) < PLACES[k][1] + 6.0: return false
	if x < -36.0 and absf(z - 66.0) < w + 6.0 or x > 9.0 and absf(z - 88.0) < w + 8.0: return false
	for b in TOMES: if Vector2(x - b[0], z - b[1]).length() < 38.0 * b[5]: return false
	return true
func _places() -> void:
	var disc := CylinderMesh.new(); disc.top_radius = 1.0; disc.bottom_radius = 1.0; disc.height = 1.0; disc.radial_segments = 40; parts["disc"] = disc; var slab := Looks.shader("cai_sand.gdshader", {"paved": 1.0}); var rim: Material = look["bab_trim"]; var n := 0
	for k: String in PLACES:
		var c: Vector2 = PLACES[k][0]; var r: float = PLACES[k][1]
		if k != "popup": _hold("disc", slab, Transform3D(Basis.from_scale(Vector3(r, 1, r)), Vector3(c.x, -0.38, c.y)))
		for ring in 3:
			var far: float = r + 11.0 + [0.0, 9.6, 27.0][ring]; var count := int(TAU * far / 11.4)
			for i in count:
				var a := i * TAU / count; var x: float = c.x + far * sin(a); var z: float = c.y + far * cos(a); n += 1
				if absf(x) < 128.0 and z < 124.0 and z > -50.0 or absf(x) < 40.0 or not _free(x, z, 6.0) or n % 9 == 0 or ring == 2 and n % 4 == 0: continue
				var turn := a + (0.0 if ring == 1 else PI); var kind: String = ["bayt_a", "bayt_c", "bayt_e", "bayt_d", "bayt_b"][(n * 3 + ring) % 5]; var at := Transform3D(Basis(Vector3.UP, turn), Vector3(x, ground(x, z) - (0.6 if ring < 2 else 2.4), z)); _home(kind, at, n); placed.append([x, z, turn, 4.6, 4.0, at.origin.y])
				if n % 8 == 0: _hold_all("drape", at * Transform3D(Basis(), Vector3(0, {"bayt_a": 13.6, "bayt_b": 17.4, "bayt_c": 9.8, "bayt_d": 13.6, "bayt_e": 17.4}[kind] - 0.4, 0)))
		for i in 12:
			var a := i * TAU / 12.0 + 0.2; var x := c.x + (r - 5.0) * sin(a); var z := c.y + (r - 5.0) * cos(a); if not (absf(z - 66.0) > 9.0 and absf(z - 88.0) > 10.0): continue
			if i % 2: _on("datepalm", x, z, a, 1.2)
			else: _on(["souk_a", "souk_b"][i / 2 % 2], x, z, a + PI, 1.2, {"_cloth": _c(["2c7c98", "c83c38", "e8a03c", "f4e0b8"][i / 2 % 4], shade)})
	var spot := func(k: String, y := 0.0) -> Vector3: return Vector3(PLACES[k][0].x, y, PLACES[k][0].y)
	put("hours", spot.call("hours"), 0.4)                    # people live in there, on the sand that has already run through
	for i in 11: var a := i * 2.4; var d := 3.0 + 5.2 * sqrt(float(i)); if d > 6.0: _home(["bayt_c", "bayt_a", "bayt_d"][i % 3], Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * 0.62), spot.call("hours", 24.4 + 4.0 * maxf(0.0, 1.0 - d / 16.0)) + Vector3(d * sin(a), 0, d * cos(a))), i)
	put("well", spot.call("well"), 0.1); put("quill", spot.call("well", 30.0) + Vector3(-5, 0, 0), 0.35, 1.0)
	put("starlamp", spot.call("starlamp"))
	for i in 4: _hold("cube", _glow("fff4c8", 1.35), Transform3D(Basis.from_euler(Vector3(i * 0.7, i * 1.1, i * 0.5)) * Basis.from_scale(Vector3.ONE * 10.0), spot.call("starlamp", 38.0)))
	_light(spot.call("starlamp", 16.0), 60.0, 1.2, "ffb860")
	put("popup", spot.call("popup", 1.2), -1.15)
	var rng := RandomNumberGenerator.new(); rng.seed = 9
	for i in 150:                                            # palms wherever there is room
		var x := rng.randf_range(-290, 300); var z := rng.randf_range(-60, 225); if absf(x) < 44.0 or not _free(x, z, 3.0): continue
		var room := true
		for b in placed: if Vector2(x - b[0], z - b[1]).length() < 7.5: room = false; break
		if room: put("datepalm", Vector3(x, ground(x, z) - 0.3, z), i, rng.randf_range(0.8, 1.4))
	var ink := Looks.shader("cai_ink.gdshader"); var w: Vector2 = PLACES["well"][0]      # the ink that runs east: out of the pot, round it, and to the old river
	_sheet([[Vector3(5, 0.2, 91.5), Vector3(5, 0.2, 84.5)], [Vector3(w.x + 3.5, 0.2, 91.5), Vector3(w.x - 3.5, 0.2, 84.5)], [Vector3(w.x + 3.5, 0.2, w.y + 30), Vector3(w.x - 3.5, 0.2, w.y + 30)]], ink, 7.0, 0.0)
	for q in [[5.0, w.x - 3.5, 84.2], [5.0, w.x + 3.5, 91.8]]: _box(Vector3(q[0], -1, q[2] - 0.35), Vector3(q[1], 0.6, q[2] + 0.35), rim)
	for s in [-1.0, 1.0]: _box(Vector3(w.x + s * 3.8 - 0.35, -1, w.y + 38.0), Vector3(w.x + s * 3.8 + 0.35, 0.6, 88.0 - s * -3.8), rim)
	var ring := []
	for i in 2: var row := []; for q in 49: var a := q * TAU / 48.0; row.append(Vector3(w.x + [27.0, 38.0][i] * sin(a), 0.22, w.y + [27.0, 38.0][i] * cos(a))); ring.append(row)
	_sheet(ring, ink, 200.0, 0.0); var kerb := TorusMesh.new(); kerb.inner_radius = 37.6; kerb.outer_radius = 38.8; kerb.rings = 48; kerb.ring_segments = 6; parts["kerb"] = kerb; _hold("kerb", rim, Transform3D(Basis(), spot.call("well", 0.2)))
	for k in 5:                                              # and over its edge
		var a := k * TAU / 5.0 + 0.5; var line := []
		for j in 14: var t := j / 13.0; var row := []; for q in 5: var b := a + (q / 4.0 - 0.5) * (0.30 + 0.10 * sin(t * 6.0 + k)); var y := lerpf(43.6, 0.2, t); var rr := 18.8 if y > 38.0 else lerpf(30.8, 16.0, clampf((y - 23.0) / 15.0, 0.0, 1.0)); row.append(Vector3(w.x + rr * sin(b), y, w.y + rr * cos(b))); line.append(row)
		_sheet(line, Looks.shader("cai_ink.gdshader", {"speed": 6.0}), 6.0, k * 7.0)
	for x in [52.0, 96.0, 140.0]: put("qantara", Vector3(x, 0.1, 88.0), PI / 2, 0.86)
	for i in 14:                                             # lamps along both roads
		var x := (-42.0 - i * 9.6) if i < 13 else -42.0; _lamp_post(Vector3(x, 0, 66.0 + (4.4 if i % 2 else -4.4)))
	for i in 13: _lamp_post(Vector3(44.0 + i * 11.5, 0, 88.0 + (6.4 if i % 2 else -6.4)))
func _lamp_post(at: Vector3) -> void:
	_beam(at, at + Vector3(0, 5.6, 0), 0.2, "3c2c38"); _beam(at + Vector3(-0.8, 5.5, 0), at + Vector3(0.8, 5.5, 0), 0.14, "3c2c38")
	for s in [-1.0, 1.0]: put("fanoos", at + Vector3(s * 0.7, 5.4, 0), 0.0, 1.1)

func _home(kind: String, at: Transform3D, i: int) -> void:
	for n: String in parts:
		if n == kind: _hold(n, _c(["e0a878", "ecc090", "d49470", "e8b484", "f0cca0"][i % 5], shade), at)
		elif n == kind + "_cloth": _hold(n, _c(["c83c38", "2c7c98", "e8a03c", "f4e0b8"][i % 4], shade), at)
		elif n.begins_with(kind + "_") and look.has(n): _hold(n, look[n], at)
func _town() -> void:
	var wide := {"bayt_a": 4.75, "bayt_b": 3.75, "bayt_c": 5.35, "bayt_d": 4.15, "bayt_e": 5.15}; var tall := {"bayt_a": 13.6, "bayt_b": 17.4, "bayt_c": 9.8, "bayt_d": 13.6, "bayt_e": 17.4}; var n := 0
	for s: float in [-1.0, 1.0]:
		for row in ROWS.size():
			var x: float = ROWS[row][0]; var z := (118.0 if row < 2 else 222.0) - 4.0 * row + 6.0 * sin(row * 2.0 + s); n += 2
			while z > (14.0 if row < 2 else -44.0 + 5.0 * row):
				n += 1; var kind: String = ["bayt_a", "bayt_c", "bayt_e", "bayt_d", "bayt_b", "bayt_e", "bayt_c"][(n * 3 + row) % 7]; var w: float = wide[kind]; z -= w; var free := row > 1 or absf(z - 66.0) > w + 2.0
				if row < 5 and Vector2(s * x - 57.0, z - 40.0).length() < 21.0 or Vector2(s * x + 50.0, z - 76.0).length() < 9.0 or Vector2(s * x + 50.0, z + 24.0).length() < 9.0: free = false
				if row > 3 and n % 4 == 0 or row > 1 and not _free(s * x, z, w): free = false
				if free:
					var y := ground(s * x, z); var turn: float = -s * PI / 2 * ROWS[row][1]; if row > 3: turn += 0.5 * sin(n * 2.1)
					var at := Transform3D(Basis(Vector3.UP, turn), Vector3(s * x, y - (1.8 if row == 3 else 3.2 if row > 3 else 0.0), z)); _home(kind, at, n); placed.append([s * x, z, turn, w - 0.2, 4.0, at.origin.y])
					if n % 5 == 0: _hold_all("drape", at * Transform3D(Basis(Vector3.UP, 0.3 * sin(n)), Vector3(0, tall[kind] - 0.4, 0)))
				z -= w + (0.1 if n % 4 else 2.4)
	put("hall", Vector3(57, ground(57, 40), 40), -PI / 2, 1.25); put("spire_a", Vector3(-50, ground(-50, 76), 76), PI / 2, 1.1); put("spire_b", Vector3(-50, ground(-50, -24), -24), PI / 2); put("spire_a", Vector3(43, ground(43, 62), 62), -PI / 2); put("spire_b", Vector3(74, ground(74, -34), -34), 0.4, 1.2); put("spire_b", Vector3(-88, ground(-88, 20) - 5.0, 20), 0.4, 1.1)
	put("bab", Vector3(0, 0, 124))
	for z in [100.0, 66.0, 34.0]: put("qantara", Vector3(0, 0, z))
	for s: float in [-1.0, 1.0]:
		for i in 15:
			var z := 112.0 - i * 6.6; if absf(z - 66.0) < 4.0 or absf(z - 100.0) < 3.4 or absf(z - 34.0) < 3.4: continue
			if (i + int(s > 0.0)) % 3 == 0: _on("datepalm", s * 6.6, z, i * 1.3, 0.9)
			elif (i + int(s > 0.0)) % 3 == 1: _on(["souk_a", "souk_b"][i % 2], s * 6.6, z, s * PI / 2, 0.95, {"_cloth": _c(["2c7c98", "c83c38", "e8a03c", "f4e0b8"][(i + int(s)) % 4], shade)})
		for i in 5: _on("datepalm", s * 31.5, -46.0 + i * 12.5, i * 2.0 + s, 1.15); if i % 2: _on(["souk_b", "souk_a"][i / 3], s * 30.6, -52.0 + i * 12.5, -s * PI / 2, 1.1, {"_cloth": _c(["2c7c98", "c83c38"][i / 2 % 2], shade)})
	for i in 9:                                              # lamps over the ink
		var z := 116.0 - i * 12.0; var a := Vector3(-11.0, 8.4, z); var b := Vector3(11.0, 8.4, z - 2.0); var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 5.0 * t * (1.0 - t), 0)
		for k in 6: _beam(at.call(k / 6.0), at.call((k + 1) / 6.0), 0.04, "3c2c38")
		for k in 5: put("fanoos", at.call((k + 0.5) / 5.0), 0.0, 1.0)
		if i % 2 == 0: _light(Vector3(0, 5.6, z), 15.0, 0.5, "ffb050")
	put("sign", Vector3(-21.4, 3.2, 1.5), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-21.4, 0, 0.9))      # here monsters are exchanged
	for c in [["crate", -24.0, 2.6, 0.3], ["barrel", -18.8, 3.0, 0.0], ["hoops", -18.8, 3.0, 0.0], ["baskets", -25.4, 0.6, 1.0], ["crate", 9.4, 88.0, 0.4], ["baskets", -9.3, 80.0, 0.4], ["crate", -9.2, 52.0, 0.8]]: _on(c[0], c[1], c[2], c[3], 1.2)
