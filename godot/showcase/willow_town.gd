extends "res://showcase/townkit.gd"
## The city of Mercy (Chesed), second design: a lake town at night, among the roots of a willow of light 240 m high. The willow gives without end: from its branches drops of light fall on the town, and each drop that somebody catches turns into an animal of light. They swim through the air between the houses.
## You come over the long bridge from +Z to a round island (SQUARE, open for a fight), and from there up through the town: the lower shore, the canal, and three terraces to the hollow in the trunk. A stair winds round the trunk up to the houses in the branches.

const TREE := Vector3(0, 0, -190)
const SQUARE := Vector3(0, 3, 56)
const WIDE := 36.0
const LAND := [[192.0, 154.0, 3.0], [136.0, 98.0, 11.0], [98.0, 62.0, 20.0], [62.0, 0.0, 29.0]]      # each terrace: outer radius, inner radius, height
const WALLS := ["c8dce8", "9fc4d8", "e6eef0", "7fa8c8", "b4d4d0", "d8d4e8"]
const ROOFS := ["1f4470", "1c6070", "2c3a78", "18727a", "3c3470", "245a8c"]
var shade := Color(0.42, 0.57, 0.80)
var swimming := []                                      # animals: node, middle, radii, speed, offset

func _ready() -> void:
	_air()
	_load(["willow", "railtown", "props", "things"])
	_looks()
	_land()
	_tree()
	_town()
	_animals()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n in ["cube", "strand", "mote", "clump_a", "clump_b"] or n.get_slice("_", n.get_slice_count("_") - 1) in ["trim", "lit", "glow", "door", "fin", "eye", "wares"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func ground(x: float, z: float) -> float:
	if Vector2(x - SQUARE.x, z - SQUARE.z).length() < WIDE: return SQUARE.y
	var r := Vector2(x - TREE.x, z - TREE.z).length()
	if absf(x) < 7.0 and z > TREE.z:
		if r > 192.0: return SQUARE.y
		for k in 3: var edge: float = [136.0, 98.0, 62.0][k]; var low: float = [3.0, 11.0, 20.0][k]; var high: float = [11.0, 20.0, 29.0][k]; if r <= edge + 0.1 and r > edge - 12.0: return lerpf(low, high, (edge - r) / 12.0)
	for l: Array in LAND: if r <= l[0] and r > l[1]: return l[2]
	return 0.0

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for s in swimming:
		var a: float = s[4] + clock * s[3]; var mid: Vector3 = s[1]; var r: Vector3 = s[2]; var way := signf(s[3])
		s[0].position = mid + Vector3(sin(a) * r.x, sin(a * 2.0 + s[4]) * r.y, cos(a) * r.z); s[0].rotation = Vector3(-0.35 * cos(a * 2.0 + s[4]) * way * r.y / maxf(r.x, 1.0) * 2.0, atan2(cos(a) * r.x * way, -sin(a) * r.z * way), 0.12 * sin(a * 3.0))
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("wil_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("1c4a68")
	env.fog_depth_begin = 90.0
	env.fog_depth_end = 760.0
	env.fog_density = 0.62
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-46, 36, 0)
	moon.light_color = Color("bcd8ff")
	moon.light_energy = 0.85
	moon.shadow_enabled = true
	moon.shadow_blur = 0.7
	moon.directional_shadow_max_distance = 120.0
	add_child(moon)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var gold := _glow("ffd27a", 1.35); var wood := _c("3c4a74", shade)
	for k: String in ["home_a", "home_b", "home_c", "home_d", "home_e", "shop", "bridge", "budlamp", "reeds", "boat"]:
		look.merge({k: _c("c8dce8", shade), k + "_trim": wood, k + "_stone": _c("6488a8", shade), k + "_lit": _glow("ffc868", 1.1), k + "_glow": gold, k + "_door": _c("1f6e78", shade), k + "_roof": _c("1f4470", shade), k + "_wares": _c("6cc0b4", shade)}, true)
	look.merge({"budlamp": _c("2c6474", shade), "reeds": _c("2a8074", shade), "boat": _c("2c5a80", shade), "trunk": Looks.shader("wil_bark.gdshader"), "trunk_glow": _glow("ffe2a0", 1.5), "clump_a": _c("1c6470", shade), "clump_b": _c("2a8478", shade), "strand": Looks.shader("wil_strand.gdshader"), "root": Looks.shader("wil_bark.gdshader"), "beam": wood,
		"step": _c("7f9fbc", shade), "edge": _c("a9c8d8", shade), "sign": wood, "sign_paw": gold, "post": wood, "crate": _c("48648c", shade), "barrel": _c("3c5880", shade), "hoops": wood}, true)
	for k: String in ["koi", "ray"]: var c := Color("58d8cc") if k == "koi" else Color("5cb0f0"); look.merge({k: Looks.shader("wil_spirit.gdshader", {"tint": c}), k + "_fin": Looks.shader("wil_spirit.gdshader", {"tint": Color("ffd88c"), "fin": 1.0}), k + "_belly": Looks.shader("wil_spirit.gdshader", {"tint": Color("8ee8dc")}), k + "_eye": _c("0c2038", shade)}, true)

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [[-2400, -2400], [2400, -2400], [-2400, 2400], [2400, -2400], [2400, 2400], [-2400, 2400]]: st.set_normal(Vector3.UP); st.add_vertex(Vector3(v[0], 0, v[1]))
	_mesh(st, Looks.shader("wil_water.gdshader", {"tree": TREE + Vector3(0, 130, 0)})).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var disc := func(mid: Vector3, r1: float, r0: float, y: float, foot: float) -> void:
		var n := 120
		for i in n:
			var a := Vector3(sin(i * TAU / n), 0, cos(i * TAU / n)); var b := Vector3(sin((i + 1) * TAU / n), 0, cos((i + 1) * TAU / n)); var u := Vector3(mid.x, y, mid.z)
			for v in [u + a * r1, u + a * r0, u + b * r1, u + b * r1, u + a * r0, u + b * r0]: g.set_normal(Vector3.UP); g.add_vertex(v)
			for w: Array in [[r1, 1.0], [r0, -1.0]]:
				var d := Vector3(0, foot - y, 0); var r: float = w[0]; if r < 1.0: continue
				for v in [u + a * r, u + b * r, u + a * r + d, u + b * r, u + b * r + d, u + a * r + d]: g.set_normal((a + b).normalized() * w[1]); g.add_vertex(v)
	for l: Array in LAND: disc.call(TREE, l[0], l[1], l[2], -3.0)
	disc.call(SQUARE, WIDE, 0.0, SQUARE.y, -3.0)
	var ground_look := Looks.shader("wil_ground.gdshader", {"square": Vector3(SQUARE.x, SQUARE.z, WIDE)}); var m := _mesh(g, ground_look); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in [[0.0, SQUARE.z - WIDE + 1.0], [SQUARE.z + WIDE - 1.0, 330.0]]: _box(Vector3(-6.5, -3, s[0]), Vector3(6.5, SQUARE.y, s[1]), ground_look)      # the bridge road
	for s: float in [-1.0, 1.0]:
		for i in 22: var z := SQUARE.z + WIDE + 4.0 + i * 11.0; _on("budlamp", s * 5.8, z, -s * PI / 2 , 1.0); _box(Vector3(s * 6.4 - 0.2, SQUARE.y, z - 5.5), Vector3(s * 6.4 + 0.2, SQUARE.y + 0.9, z + 5.5), look["bridge_stone"])
		for i in 9: var a: float = s * (0.42 + i * 0.29); _on("budlamp", SQUARE.x + 33.5 * sin(a), SQUARE.z + 33.5 * cos(a), a + PI, 1.3)
	for k in 3:                                                # stairs from terrace to terrace
		var edge: float = [136.0, 98.0, 62.0][k]; var low: float = [3.0, 11.0, 20.0][k]; var high: float = [11.0, 20.0, 29.0][k]
		for i in 20: var y := lerpf(low, high, (i + 1) / 20.0); var z := TREE.z + edge + 12.0 - i * 0.6; _box(Vector3(-7, -2, z - 0.62), Vector3(7, y, z), look["step"]); _box(Vector3(-7.05, y - 0.12, z - 0.02), Vector3(7.05, y + 0.02, z + 0.06), look["edge"])
	for a: float in [0.0, 0.62, -0.62, 1.2, -1.2, 1.75, -1.75]: put("bridge", Vector3(145.0 * sin(a), 3.0, TREE.z + 145.0 * cos(a)), a, 1.0)

func _tree() -> void:
	put("trunk", TREE + Vector3(0, 29, 0), 0.0, 1.0); var top := TREE + Vector3(-2, 172, -3)
	for i in 11:                                               # roots, over the terraces and into the lake
		var a := 0.30 + i * (TAU - 0.60) / 10.0; var d := Vector3(sin(a), 0, cos(a)); var e := Vector3(cos(a), 0, -sin(a)) * (14.0 * sin(i * 2.3)); var long := 1.0 + 0.12 * sin(i * 1.9)
		_root([TREE + d * 14 + Vector3(0, 62, 0), TREE + d * 38 + Vector3(0, 40, 0), TREE + d * 74 * long + e + Vector3(0, 29, 0), TREE + d * 112 * long - e * 0.6 + Vector3(0, 21, 0), TREE + d * 150 * long + e + Vector3(0, 13, 0), TREE + d * 190 * long + Vector3(0, 5, 0), TREE + d * 226 * long + Vector3(0, -6, 0)], 8.0 + 1.6 * sin(i * 3.1), 0.32)
	var rng := RandomNumberGenerator.new(); rng.seed = 11
	for i in 13:                                               # boughs; the way from the square to the trunk stays open to the eye
		var a := 0.42 + i * (TAU - 0.84) / 12.0; var d := Vector3(sin(a), 0, cos(a)); var r := 112.0 + 14.0 * sin(i * 2.7); var h := 44.0 + 12.0 * cos(i * 1.9)
		var line := [top - Vector3(0, 16, 0), top + d * 26 + Vector3(0, 14, 0), top + d * r * 0.55 + Vector3(0, h, 0), top + d * r * 0.85 + Vector3(0, h * 0.72, 0), top + d * r * 1.06 + Vector3(0, h * 0.18, 0)]; _root(line, 7.0, 0.16)
		for j in 26:                                           # from each its own sheaf, with air in between
			var t := 0.34 + 0.70 * j / 25.0; var k := mini(int(t * 4.0), 3); var p: Vector3 = (line[k] as Vector3).lerp(line[k + 1], t * 4.0 - k) if t < 1.0 else line[4]
			var side := Vector3(cos(a), 0, -sin(a)) * rng.randf_range(-15, 15); p += side
			for q in 3:
				var foot := rng.randf_range(62, 128) * lerpf(0.55, 1.0, t); var at := p + Vector3(rng.randf_range(-4, 4), -1, rng.randf_range(-4, 4)); foot = minf(foot, at.y - 46.0)
				_hold("strand", look["strand"], Transform3D(Basis(Vector3.UP, rng.randf() * PI) * Basis.from_scale(Vector3(3.2, foot, 3.2)), at))
		if i % 2 == 0:                                          # houses that hang from the boughs like lanterns
			for j in 2:
				var p: Vector3 = (line[2] as Vector3).lerp(line[3], 0.2 + 0.9 * j); var y := 78.0 + 17.0 * ((i + j) % 3); var at := Vector3(p.x, y, p.z); var kind: String = ["home_a", "home_c", "home_e"][(i + j) % 3]; put(kind, at, a, 1.15, _paint(i * 3 + j)); _hold_cube(at - Vector3(0, 0.4, 0), a, Vector3(13, 1.2, 13)); _beam(at + Vector3(0, [18.0, 21.0, 27.0][(i + j) % 3], 0), Vector3(p.x, p.y - 2.0, p.z), 0.7, "3c4a74")
	for i in 330:                                              # the crown: one great cloud of leaves
		var u := sqrt((i + 0.5) / 330.0); var a := i * 2.39996; var r := 146.0 * u; var edge := 1.0 + 0.09 * sin(a * 6.0) + 0.05 * sin(a * 11.0); var y := 214.0 + 34.0 * sqrt(maxf(0.0, 1.0 - u * u)) + 6.0 * sin(i * 1.7) - 32.0 * u * u
		_toss("clump_b" if i % 3 == 0 else "clump_a", Vector3(TREE.x + r * edge * sin(a), y, TREE.z + r * edge * cos(a)), Vector3(0, i, 0), {}, 17.0 + 5.0 * sin(i * 2.9))
	if not parts.has("mote"): var b := SphereMesh.new(); b.radius = 0.5; b.height = 1.5; b.radial_segments = 6; b.rings = 3; parts["mote"] = b
	for i in 700: var a := rng.randf() * TAU; var r := 40.0 + 190.0 * sqrt(rng.randf()); _hold("mote", _glow("ffe2a0", 1.4), Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.18, 0.42)), Vector3(TREE.x + r * sin(a), rng.randf_range(8, 90), TREE.z + r * cos(a))))
	for i in 56:                                               # the stair round the trunk, and houses on it
		var a := 0.5 + i * 0.165; var r := 19.0 + 27.0 * exp(-i * 1.6 / 15.0); var p := TREE + Vector3(sin(a) * r, 33.0 + i * 1.6, cos(a) * r); _hold_cube(p, a, Vector3(6.0, 0.7, 5.0))
		if i % 11 == 6: put(["home_a", "home_c", "home_b"][i % 3], p + Vector3(sin(a), 0, cos(a)) * 6.0, a, 0.95, _paint(i)); _hold_cube(p + Vector3(sin(a), -0.05, cos(a)) * 6.0, a, Vector3(11.0, 1.0, 11.0))
func _hold_cube(at: Vector3, turn: float, size: Vector3) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", _c("3c4a74", shade), Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(size), at))

func _paint(i: int) -> Dictionary: return {"": _c(WALLS[(i * 5 + i / 7) % 6], shade), "_roof": _c(ROOFS[(i * 7 + i / 5) % 6], shade)}
func _town() -> void:
	var n := 0
	for row: Array in [[183.0, 1, 11.4], [163.0, -1, 11.4], [128.0, 1, 11.0], [107.0, -1, 11.4], [90.0, 1, 11.2], [71.0, -1, 12.0]]:
		var r: float = row[0]; var step: float = row[2] / r; var y := ground(r, TREE.z)
		for i in int(4.5 / step):
			var a := -2.25 + step * (i + 0.5); var x := r * sin(a); var z := TREE.z + r * cos(a); n += 1; if absf(x) < 19.0 or (n * 13) % 17 == 5: continue
			var kind: String = ["home_a", "home_d", "home_c", "home_b", "home_e", "home_a", "home_c", "home_b"][(n * 5 + n / 8) % 8]; var turn := a if row[1] > 0 else a + PI; var size := 0.98 + 0.06 * ((n * 7) % 4)
			put(kind, Vector3(x, y, z), turn + 0.05 * sin(n * 3.0), size, _paint(n)); placed.append([x, z, turn, 4.6 * size, 4.4 * size, y])
			if n % 4 == 1: var o: float = r + 8.0 * row[1]; if o < 191.0 and (o > 155.0 or o < 135.0): _on("budlamp", TREE.x + o * sin(a + step / 2), TREE.z + o * cos(a + step / 2), a, 1.0)
	for i in 34:
		var a := -1.7 + i * 0.103; var r := 145.0 + 3.0 * sin(i * 2.0) if i % 2 else 206.0 + 9.0 * sin(i * 1.7); if absf(r * sin(a)) < 12.0: continue
		put("boat", Vector3(r * sin(a), 0.1, TREE.z + r * cos(a)), a + PI / 2 + 0.2 * sin(i), 1.25); if i % 3 == 0: put("reeds", Vector3(196.0 * sin(a), 0, TREE.z + 196.0 * cos(a)), i, 1.4)
	for s: float in [-1.0, 1.0]:                               # the market round the square: here monsters are exchanged
		for i in 5: var a: float = s * (0.62 + i * 0.40); _on("shop", SQUARE.x + 29.0 * sin(a), SQUARE.z + 29.0 * cos(a), a + PI, 1.15, {"_roof": _c(ROOFS[(i * 2 + int(s > 0.0)) % 6], shade)})
		for i in 7: put("reeds", Vector3(s * (10.0 + 4.0 * (i % 3)), 0, SQUARE.z + WIDE + 8.0 + i * 13.0), i, 1.5); put("boat", Vector3(s * (22.0 + 9.0 * (i % 2)), 0.1, SQUARE.z + WIDE + 6.0 + i * 22.0), i * 1.3, 1.25)
	put("sign", Vector3(-15.0, 7.2, 34.5), 0.45, 2.0, {"_moon": null}); put("post", Vector3(-15.4, 3.0, 34.0), 0.0, 1.4)
	for i in 5: _light(Vector3([0, -30, 30, 0, 0][i], [44, 14, 14, 16, 9][i], [-150, 40, 40, -66, 56][i]), [80, 40, 40, 44, 46][i], 0.7, "ffc878")

func _swim(what: String, mid: Vector3, r: Vector3, speed: float, off: float, size: float) -> void:
	var node := Node3D.new(); add_child(node); put(what, Vector3.ZERO, 0.0, size, {}, node); swimming.append([node, mid, r, speed, off])
	for m in node.get_children(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _animals() -> void:
	_swim("ray", TREE + Vector3(0, 100, 30), Vector3(118, 10, 150), 0.05, -0.55, 1.5)
	_swim("ray", TREE + Vector3(10, 66, 60), Vector3(80, 8, 110), -0.06, 0.9, 0.9)
	for i in 34:
		var a := i * 2.4; var r := 60.0 + 34.0 * (i % 5); _swim("koi", TREE + Vector3(r * sin(a) * 0.5, 34.0 + 9.0 * (i % 4), 70.0 + 40.0 * cos(a)), Vector3(r * 0.6, 4.0, r * 0.55), (0.09 + 0.02 * (i % 3)) * (1.0 if i % 2 else -1.0), a, 0.55 + 0.25 * (i % 4))
	for i in 7: _swim("koi", SQUARE + Vector3(0, 7.0 + 2.0 * (i % 3), 0), Vector3(17.0 + 2.0 * (i % 4), 1.6, 17.0 + 2.0 * (i % 3)), 0.16, i * 0.42, 0.30 + 0.09 * (i % 3))
