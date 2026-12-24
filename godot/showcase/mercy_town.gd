extends "res://showcase/townkit.gd"
## The city of Mercy (Chesed), a design: a town of round houses with curled hats round a carousel 200 m high, which never stops turning and gives joy away.
## On its top sits a pearl that laughs. Out of the bowl under it run rivers of joy, right through the sky, with boats on them; what they brush against begins to float, houses and all, in bubbles.
## You come down the road from +Z to the round square before the carousel (SQUARE, open for a fight). All is flat at y = 0. The boats are the way up: `rivers` holds the course of each one.

const MIDDLE := Vector3(0, 0, -178)
const SQUARE := Vector3(0, 0, -66)
const RINGS := [160.0, 186.0, 222.0, 248.0, 284.0, 310.0]                      # rows of houses; the streets lie between them in pairs
const STOREYS := [[0.0, 70.0, 56.0], [56.0, 52.5, 46.0], [102.0, 39.5, 37.0], [139.0, 29.5, 28.0]]      # foot, radius, height
const PAINT := ["f59ac4", "b9a0f4", "88c4f8", "90e4cc", "fdeaf6", "8f9cf2", "f07cae", "cbb8fa", "a4dcf6"]
const HATS := [["7c5ce0", "f6a8d8"], ["e2559c", "ffd6ec"], ["3c94dc", "a8ecf0"], ["2caea0", "d0fbe8"], ["9a4cc8", "8fd8f8"], ["f0689c", "b8a4fa"]]
var shade := Color(0.70, 0.60, 0.88)
var rivers := []                                       # each a list of places, one about every 3 m
var turning: Array = []

func _ready() -> void:
	_air()
	_load(["mercy", "props", "things"])
	_looks()
	_land()
	_town()
	_carousel()
	_sky_rivers()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n in ["ball"] or n.get_slice("_", n.get_slice_count("_") - 1) in ["trim", "lit", "glass", "door", "swirl", "petal", "petal2", "petal3", "glow", "stem", "fruit", "bell", "leaf"] and not n.begins_with("sugar"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for t in turning: t[0].rotation.y = t[1] + clock * t[2]
	for b in moving: b[0].position.y = b[1] + b[2] * sin(clock * 0.8 + b[3])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("merc_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("dcc4f2")
	env.fog_depth_begin = 150.0
	env.fog_depth_end = 760.0
	env.fog_density = 0.55
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 34, 0)
	sun.light_color = Color("ffeaf2")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var leaf := Color(0.60, 0.58, 0.84); var gold := _c("f6c860", Color(0.84, 0.62, 0.66), {"gloss": 0.9}); var wood := _c("9a6a9c", shade)
	var kind := {"": _c("fdeaf6", shade), "hat": _c("7c5ce0", shade), "swirl": _c("f6a8d8", shade), "trim": _c("fff6fc", Color(0.80, 0.74, 0.94)), "lit": _glow("ffe6a8", 1.05), "glass": _c("5c68b8", shade, {"gloss": 0.5}), "door": _c("c0508c", shade), "wood": wood, "stem": _c("4cae98", leaf), "bell": _c("f58cc4", Color(0.86, 0.66, 0.88)), "glow": _glow("fff0b8", 1.15), "roof": _c("e2559c", shade), "fruit": _c("8f7cf0", shade), "soil": _c("9a78b4", shade), "grass": _c("84dcbc", leaf), "leaf": _c("5cc4a4", leaf), "petal": _c("f884bc", Color(0.86, 0.66, 0.88)), "petal2": _c("a48cf8", Color(0.80, 0.70, 0.92)), "petal3": _c("fffafd", Color(0.84, 0.76, 0.94))}
	for n: String in parts:
		for k: String in ["puff_a", "puff_b", "puff_c", "stack", "shell", "sugar_a", "sugar_b", "belllamp", "moonboat", "stall", "turf", "blooms"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	look.merge({"merry_deck": _c("fff2fa", shade), "merry_floor": _c("d8c4f8", shade), "merry_gold": gold, "merry_roof": _c("f0609c", shade), "merry_roof2": _c("fff4fb", shade), "merry_under": _c("e4d4ff", shade), "merry_wall": _c("c4acfc", shade), "merry_mirror": _c("a4ecf4", shade, {"gloss": 1.0}), "merry_glow": _glow("ffeeb0", 1.2),
		"petals_gold": gold, "petals_petal": _c("f9a0cc", shade), "petals_petal2": _c("c8b0fc", shade), "petals_inner": _c("ffe4f4", shade), "pearl": _c("fff2fb", Color(0.86, 0.76, 0.96), {"gloss": 0.5}), "pearl_dark": _c("5a3c8c", shade), "pearl_blush": _c("fc9cc8", shade), "pearl_tongue": _c("f4649c", shade),
		"sign": wood, "sign_paw": gold, "post": wood, "crate": _c("b088c4", shade), "barrel": _c("9c78b8", shade), "hoops": gold, "baskets": _c("d0a4d4", shade), "beam": _c("fff4fb", shade)}, true)
	var bodies := {"hare": "fff4fb", "whale": "6fb0f6", "swan": "c4a8fc"}
	for k in bodies: look.merge({k: _c(bodies[k], shade), k + "_trim": _c("fff4fb" if k != "hare" else "f9a0cc", shade), k + "_gold": gold, k + "_pole": gold, k + "_dark": _c("4a3478", shade)}, true)

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for j in 24:
			for k in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: st.set_normal(Vector3.UP); st.add_vertex(Vector3(-720.0 + 60.0 * (i + k[0]), 0, -900.0 + 60.0 * (j + k[1])))
	_mesh(st, Looks.shader("merc_ground.gdshader", {"middle": Vector2(MIDDLE.x, MIDDLE.z), "square": Vector2(SQUARE.x, SQUARE.z)}))

func _home(kind: String, at: Transform3D, i: int) -> void:
	var hat: Array = HATS[(i * 5 + i / 6) % 6]
	for n: String in parts:
		if n == kind: _hold(n, _c(PAINT[i % 9], shade), at)
		elif n.begins_with(kind + "_") and look.has(n): _hold(n, _c(hat[0], shade) if n.ends_with("_hat") else _c(hat[1], shade) if n.ends_with("_swirl") else look[n], at)
func _bubble(at: Vector3, size: float) -> void:
	if not parts.has("ball"): var b := SphereMesh.new(); b.radius = 1.0; b.height = 2.0; b.radial_segments = 24; b.rings = 12; parts["ball"] = b
	if not mixed.has("bubble"): mixed["bubble"] = Looks.shader("merc_bubble.gdshader")
	_hold("ball", mixed["bubble"], Transform3D(Basis.from_scale(Vector3.ONE * size), at))
## A house that joy has taken along, with its garden, in a bubble.
func _afloat(at: Vector3, turn: float, i: int, size := 1.0) -> void:
	var basis := Basis.from_euler(Vector3(0.12 * sin(i * 1.7), turn, 0.14 * cos(i * 2.3))) * Basis.from_scale(Vector3.ONE * size); var kind: String = ["puff_a", "shell", "puff_b", "puff_c"][i % 4]
	_home(kind, Transform3D(basis, at), i); _hold_all("turf", Transform3D(basis, at)); _hold_all("sugar_a", Transform3D(basis * Basis.from_scale(Vector3.ONE * 0.6), at + basis * Vector3(4.7, 0, -2.4))); _bubble(at + basis * Vector3(0, 4.6, 0), 12.6 * size)
func _town() -> void:
	var n := 0
	for row in RINGS.size():
		var r: float = RINGS[row]; var step := 14.2 / r; var out := -1.0 if row % 2 else 1.0
		for i in int(3.6 / step):
			var a := -1.8 + step * (i + 0.5); var x := r * sin(a); var z := MIDDLE.z + r * cos(a); n += 1
			if absf(x) < 22.0 or Vector2(x - SQUARE.x, z - SQUARE.z).length() < 47.0: continue
			var turn := a if out > 0.0 else a + PI; var size := 0.92 + 0.13 * ((n * 7) % 5); var kind: String = ["puff_a", "puff_c", "shell", "puff_b", "stack", "puff_a", "puff_b"][(n * 3 + row) % 7]
			if n % 9 == 4: _bubble(Vector3(x, 1.0, z), 3.2); continue                         # its house has left
			_home(kind, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * size), Vector3(x, 0, z)), n); placed.append([x, z, turn, 4.4 * size, 4.4 * size, 0.0])
			if n % 2: put("sugar_a" if n % 4 == 1 else "sugar_b", Vector3(x, 0, z) + Vector3(cos(a), 0, -sin(a)) * 7.2 - Vector3(sin(a), 0, cos(a)) * 3.0 * out, n, 0.8 + 0.1 * (n % 4), {"_leaf": _c(["fba4d0", "c4acfc", "9ce8d8", "fdd8ee"][n % 4], shade)})
	for s in [-1.0, 1.0]:                                      # both sides of the road
		for i in 11:
			var z := 134.0 - i * 15.0; n += 1; var kind: String = ["puff_c", "puff_a", "stack", "puff_b", "shell"][(i * 2 + int(s > 0.0) * 3) % 5]
			if z > -16.0: _home(kind, Transform3D(Basis(Vector3.UP, -s * PI / 2) * Basis.from_scale(Vector3.ONE * 1.12), Vector3(s * 21.5, 0, z)), n); placed.append([s * 21.5, z, 0.0, 5.0, 5.0, 0.0])
			if z > -30.0: _on("belllamp", s * 7.6, z + 7.5, PI if s > 0.0 else 0.0, 1.15)
			if i % 2 == 0 and z > -20.0: _on("blooms", s * 15.3, z + 7.0, i, 0.6)
			if i % 2 and z > -20.0: _on("sugar_a", s * 15.4, z + 7.4, i, 0.75, {"_leaf": _c("fba4d0" if s > 0.0 else "c4acfc", shade)})
		for i in 5: var a: float = s * (0.75 + i * 0.36); _on("stall", SQUARE.x + 34.0 * sin(a), SQUARE.z + 34.0 * cos(a), a + PI, 1.25, {"_roof": _c(["e2559c", "3c94dc", "8f5ce0", "2caea0", "f0689c"][i], shade)})
		for i in 4: var a: float = s * (0.40 + i * 0.75); _on("belllamp", SQUARE.x + 39.5 * sin(a), SQUARE.z + 39.5 * cos(a), a + PI / 2 + PI, 1.5)
	put("sign", Vector3(-20.4, 3.2, -37.5), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-20.4, 0, -38.1))      # here monsters are exchanged
	for f in [[-31, 21, 38, 0], [34, 30, 10, 1], [-46, 40, -18, 2], [58, 50, -40, 3], [-70, 62, -70, 4], [-27, 46, -40, 5], [30, 17, 74, 6], [-66, 26, 20, 7], [74, 24, 30, 9], [92, 72, -96, 8], [-104, 88, -110, 11], [-96, 36, -30, 10], [40, 74, -86, 12], [120, 40, -30, 13]]: _afloat(Vector3(f[0], f[1], f[2]), atan2(-f[0], 60.0 - f[2]), f[3], 1.0 + 0.1 * (f[3] % 4))
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 90: _bubble(Vector3(rng.randf_range(-130, 130), rng.randf_range(4, 120), rng.randf_range(-130, 120)), rng.randf_range(0.5, 2.2))

func _carousel() -> void:
	for k in STOREYS.size():
		var s: Array = STOREYS[k]; var y: float = s[0]; var r: float = s[1]; var tall: float = s[2]; var node := Node3D.new(); node.position = MIDDLE + Vector3(0, y, 0); add_child(node); turning.append([node, 0.2 * k, 0.05 * (1.0 if k % 2 == 0 else -1.0) * (1.0 + 0.3 * k)])
		put("merry", Vector3.ZERO, 0.0, 1.0, {"_roof": _c(["f0609c", "8c6cf0", "3ca4e4", "f0609c"][k], shade)}, node, [], Vector3(r, tall, r))
		var n: int = [14, 11, 9, 7][k]; var size: float = tall / 56.0 * 1.28
		for i in n:
			var a := i * TAU / n; var ride := Node3D.new(); ride.position = Vector3(0.76 * r * sin(a), 0.075 * tall, 0.76 * r * cos(a)); ride.rotation.y = a + PI / 2; node.add_child(ride)
			var kind: String = ["hare", "whale", "swan"][(i + k) % 3]; put(kind, Vector3(0, size * 2.0 * (i % 2), 0), 0.0, size * 0.80, {"": _c(["fff4fb", "f9a0cc", "6fb0f6", "b498fa", "8ce4cc"][(i * 2 + k) % 5], shade)}, ride)
	var top := MIDDLE + Vector3(0, 167, 0); put("petals", top, 0.0, 1.3)
	put("pearl", top + Vector3(0, 52, 0), 0.0, 1.75)
	for i in 3: _box(MIDDLE + Vector3(-9 - i, -1, 70.0), MIDDLE + Vector3(9 + i, 3.0 - i, 72.0 + i * 1.6), look["merry_deck"])

## A river through the sky. points: its course; wide: half its width.
func _river(points: Array, wide: float) -> Array:
	var line := []; var n := points.size()
	for k in n - 1:
		var steps := maxi(4, roundi((points[k] as Vector3).distance_to(points[k + 1]) / 3.0))
		for i in steps: line.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], float(i) / steps))
	line.append(points[n - 1]); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var gone := 0.0; var course := []
	for i in line.size():
		var along: Vector3 = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized(); var side := along.cross(Vector3.UP); side = side.normalized() if side.length() > 0.2 else Vector3.RIGHT; var up := side.cross(along).normalized(); gone += 0.0 if i == 0 else (line[i] as Vector3).distance_to(line[i - 1])
		var w := wide * (0.86 + 0.14 * sin(i * 0.23)); course.append(Transform3D(Basis(side, up, -along), line[i]))
		for j in 15: var a := j * TAU / 14.0; st.set_uv(Vector2(j / 14.0, gone)); st.set_normal(up); st.add_vertex(line[i] + side * cos(a) * w + up * sin(a) * w * 0.34)
	for i in line.size() - 1:
		for j in 14:
			var a := i * 15 + j
			for q in [a, a + 15, a + 1, a + 1, a + 15, a + 16]: st.add_index(q)
	_mesh(st, Looks.shader("merc_river.gdshader")); return course
func _sky_rivers() -> void:
	var high := 186.0
	var courses := [
		[Vector3(24, high, -150), Vector3(56, 200, -120), Vector3(84, 160, -62), Vector3(96, 104, -6), Vector3(72, 58, 36), Vector3(30, 44, 44), Vector3(-6, 52, 20), Vector3(-44, 74, 6), Vector3(-92, 78, 34), Vector3(-108, 46, 84), Vector3(-66, 24, 124), Vector3(-10.6, 7, 146), Vector3(-10.6, 0.2, 128)],
		[Vector3(-24, high, -150), Vector3(-60, 198, -128), Vector3(-104, 150, -92), Vector3(-132, 96, -40), Vector3(-104, 58, 0), Vector3(-58, 48, -24), Vector3(-44, 64, -62), Vector3(-76, 70, -92), Vector3(-116, 40, -70), Vector3(-122, 14, -20), Vector3(-112, 0, 10)],
		[Vector3(34, high, -170), Vector3(80, 188, -160), Vector3(140, 140, -130), Vector3(164, 88, -70), Vector3(136, 62, -10), Vector3(120, 66, 50), Vector3(86, 50, 96), Vector3(34, 26, 128), Vector3(10.6, 7, 146), Vector3(10.6, 0.2, 128)]]
	for c in courses: rivers.append(_river(c, 6.4))
	for k in rivers.size():
		for i in 7:                                            # boats, which stay upright even where it is steep
			var t: Transform3D = rivers[k][int((0.16 + 0.115 * i) * rivers[k].size())]; _home("moonboat", Transform3D(t.basis * Basis.from_scale(Vector3.ONE * 1.5), t.origin + t.basis.y * 1.6), i * 2 + k)
	for i in 8:                                                # the bowl runs over
		var a := (i + 0.5) * TAU / 8.0; if absf(wrapf(a, -PI, PI)) < 0.5: continue
		var d := Vector3(sin(a), 0, cos(a)); _river([MIDDLE + d * 34 + Vector3(0, 192, 0), MIDDLE + d * 42 + Vector3(0, 192, 0), MIDDLE + d * 50 + Vector3(0, 172, 0), MIDDLE + d * 66 + Vector3(0, 110, 0), MIDDLE + d * 80 + Vector3(0, 40, 0), MIDDLE + d * 90], 2.6)
