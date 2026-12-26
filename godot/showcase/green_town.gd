extends "res://showcase/townkit.gd"
## The hollow of the greenhouses, where the village sends the hero: glass bells as big as hills, and under each of them a weather that has gone on without anybody. Plants grow from the ceilings downwards, rain hangs in the air.
## The path runs from +Z through the rain, the flowers, the falling leaves and the night to the last bell. Its glass is broken, and at the tip of a tree that grows upside down hangs the Seed. The nest below it is empty in this design: the monster that sleeps in it has not been designed yet.

const BELLS := [Vector4(-30, 62, 24, 0), Vector4(36, 38, 26, 1), Vector4(-36, 2, 22, 2), Vector4(34, -24, 24, 3), Vector4(-6, -84, 39, 4)]      # x, z, radius, weather
const ROAD := [Vector2(6, 130), Vector2(-8, 96), Vector2(-30, 62), Vector2(4, 48), Vector2(36, 38), Vector2(-2, 18), Vector2(-36, 2), Vector2(2, -18), Vector2(34, -24), Vector2(15, -46), Vector2(-3, -75)]
const OUT_AT := [3, 10, 2, 10]                             # at which twelfth of their ring the first four bells have a second door, through which the path goes on (greenhouses.py)
const GLASS := ["bfe8ff", "e6ffd8", "ffdcd8", "a9b4ff", "fff0c8"]
const OWN_SKY := {3: {"fill": 0.95, "tall": 30.4, "low": Color("3f4a9c"), "high": Color("0c1034")}, 4: {"fill": 0.84, "tall": 49.0, "low": Color("f0a088"), "high": Color("3a2a70")}}      # night, and a dusk that never ends
const SEED := Vector3(-6, 7.2, -84)

var shade := Color(0.58, 0.56, 0.78)
var dusk := Color(0.30, 0.32, 0.62)
var base := Vector3.ZERO
var turning: Node3D
var ribbons := []                                       # the water that climbs to the tree
var sunk := 0.0                                         # how far the Seed has come down (opening.gd)
var freed := -1.0                                       # seconds since somebody touched it: the rain falls, the water runs home. Below 0: it still holds everything
var rain := []                                          # the drops that hang in the air: node, its height

func _ready() -> void:
	_weather(); _load(["greens", "home"]); _looks(); _land()
	for b: Vector4 in BELLS: _bell(b)
	_outside(); _the_seed(); _draw_herd()
static func size_of(b: Vector4) -> float: return b.z / 24.0
func door(i: int) -> float:                             # each bell opens towards the way that leads to it, and the first four also towards where it goes on
	var b := BELLS[i] as Vector4; var middle := Vector2(b.x, b.y); var from: Vector2 = ROAD[1 + i * 2] - middle; var a := atan2(from.x, from.y)
	if i == 4: return a
	var to: Vector2 = ROAD[3 + i * 2] - middle; return a + wrapf(atan2(to.x, to.y) - a - OUT_AT[i] * TAU / 12.0, -PI, PI) / 2.0
## Is this direction from the middle of a bell one of its doors? Nothing stands there.
func opens(b: Vector4, a: float, wide := 0.34) -> bool: var i := int(b.w); return absf(wrapf(a - door(i), -PI, PI)) < wide or i < 4 and absf(wrapf(a - door(i) - OUT_AT[i] * TAU / 12.0, -PI, PI)) < wide
func ground(x: float, z: float) -> float:
	var r := Vector2(x * 1.15, z + 6.0).length(); var y := 0.7 * sin(x * 0.09) * cos(z * 0.08) + 0.4 * sin(x * 0.21 + z * 0.17); var flat := 1.0
	for b: Vector4 in BELLS: flat = minf(flat, smoothstep(b.z + 1.5, b.z + 11.0, Vector2(x - b.x, z - b.y).length()))
	var rise := smoothstep(128.0, 210.0, r) * (1.0 - 0.9 * smoothstep(0.24, 0.05, absf(atan2(x, z)))); return y * flat + rise * (34.0 + 12.0 * sin(atan2(x, z) * 7.0) + 6.0 * sin(atan2(x, z) * 17.0))

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	if turning: turning.rotation.y = clock * 0.12; turning.position.y = SEED.y - sunk + 0.12 * sin(clock * 0.9)
	if freed >= 0.0: _let_go(dt)
	for p in people: if p.is_node_ready(): p.animate(dt)
func _let_go(dt: float) -> void:
	if freed == 0.0:
		for g in find_children("*", "MultiMeshInstance3D", true, false): if String(g.get_meta("what", "")) == "drops": rain.append([g, g.position.y])
	freed += dt; for r in rain: r[0].position.y = r[1] - fmod(freed * 13.0, 11.5)      # two layers, so that the upper one follows without a gap
	for w: Node3D in ribbons: w.position.y = -12.0 * freed * freed; w.visible = freed < 2.2
func _weather() -> void:
	var env := Environment.new(); env.background_mode = Environment.BG_SKY; env.sky = Sky.new(); env.sky.sky_material = Looks.shader("poc_sky.gdshader", {"night": 0.0})
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_bloom = 0.03
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = Color("cfe0ee"); env.fog_depth_begin = 90.0; env.fog_depth_end = 420.0; env.fog_density = 0.6; env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 32, 0); sun.light_color = Color("fff0d8"); sun.shadow_enabled = true; sun.shadow_blur = 0.7; sun.directional_shadow_max_distance = 150.0; add_child(sun)
func _glow(tint: String, power := 1.1) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var stem := _c("4f8f7a", shade); var rib := _c("7fb8b0", shade, {"gloss": 0.4}); var foot := _c("d8d4ec", shade); var trim := _c("8f88b8", shade); var wood := _c("6a4a5c", shade); var leaf := _c("58ba88", shade, {"bias": 0.35})
	for k in ["cloche", "clochebig", "bell0", "bell1", "bell2", "bell3"]: look.merge({k + "_rib": rib, k + "_foot": foot})
	for k in ["hang_a", "hang_b", "hang_c"]: look.merge({k: stem, k + "_leaf": leaf, k + "_bloom": _c("f2a0c8", shade), k + "_heart": _glow("ffe08a")})
	look.merge({"curtain": stem, "curtain_leaf": leaf, "tree": _c("7a5a78", shade), "tree_crown": _c("d8485a", shade), "tree_crown2": _c("f58a5a", shade), "tree_leaf": wood, "treebig": _c("5a4a78", dusk), "treebig_crown": _c("3f6fa8", dusk), "treebig_crown2": _c("6fb0c8", dusk), "treebig_leaf": _c("8f7ac0", dusk),
		"curl_a": _c("5fb08a", shade), "curl_a_leaf": _c("8fd0a0", shade), "curl_b": _c("9a7ac0", shade), "curl_b_leaf": _c("c8a4e0", shade), "bush_a": _c("4fa88f", shade), "bush_a_b": _c("6fc09a", shade), "bush_a_dot": _c("ffe6f2", shade), "bush_b": _c("8f7ac8", shade), "bush_b_b": _c("a994dc", shade), "bush_b_dot": _c("ffd98a", shade), "grass": _c("4fae88", shade, {"bias": 0.9}), "grass_b": _c("a4dca4", shade, {"bias": 0.9}),
		"shroom": _c("8f94d8", dusk), "shroom_cap": _c("4f5ac0", dusk), "shroom_glow": _glow("5ff0ff", 1.15), "drops": _glow("c4f0ff", 1.0), "splash": _c("d8f6ff", shade), "leaves": _c("f0644f", shade), "leaves_b": _c("ffb46a", shade), "moon": _glow("fff4d0", 1.2),
		"seed": _c("4a2f5c", Color(0.52, 0.36, 0.62), {"gloss": 0.5}), "seed_light": _glow("ffc24a", 1.5), "seed_line": _glow("ffe9a8", 1.3), "seed_leaf": _glow("9ff0a0", 1.0), "seed_halo": _glow("ffe08a", 1.3), "nest": _c("a89a5c", dusk), "nest_b": _c("cfc07a", dusk),
		"boulder_a": _c("9f98c4", shade), "boulder_b": _c("c0b8dc", shade), "jarlamp_wood": wood, "jarlamp_trim": trim, "jarlamp_lit": _c("fff0c0", shade)})

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 150; var w := 520.0; var at := func(i: int, j: int) -> Vector3: var x := (float(i) / n - 0.5) * w; var z := (float(j) / n - 0.5) * w; return Vector3(x, ground(x, z), z)
	for i in n: for j in n:
		var c := [at.call(i, j), at.call(i + 1, j), at.call(i, j + 1), at.call(i + 1, j + 1)]
		for f in [[c[0], c[1], c[2]], [c[1], c[3], c[2]]]: var m: Vector3 = (f[1] - f[0]).cross(f[2] - f[0]).normalized(); for v in f: st.set_normal(m if m.y > 0.0 else -m); st.add_vertex(v)
	_mesh(st, Looks.shader("est_ground.gdshader", {"middle": base, "bells": BELLS.duplicate(), "road": PackedVector2Array(ROAD), "shade": shade}))
static func at(b: Vector4, a: float, r: float, y := 0.0) -> Vector3: return Vector3(b.x + sin(a) * r, y, b.y + cos(a) * r)
static func roof(b: Vector4, r: float) -> float:         # how high the glass is, r metres from the middle of its bell
	var k := size_of(b); var q := r / k; var line := [[24.4, 6.0], [23.6, 13.0], [20.6, 20.0], [14.6, 26.0], [7.4, 29.4], [0.0, 30.4]]
	for i in 5: if q >= line[i + 1][0]: return k * lerpf(line[i + 1][1], line[i][1], clampf((q - line[i + 1][0]) / (line[i][0] - line[i + 1][0]), 0.0, 1.0))
	return 30.0 * k
func _bell(b: Vector4) -> void:
	var i := int(b.w); var k := size_of(b); var what := "clochebig" if i == 4 else "bell%d" % i
	put(what, Vector3(b.x, 0, b.y), door(i), k, {"_glass": Looks.shader("est_glass.gdshader", {"tint": Color(GLASS[i]), "middle": base + Vector3(b.x, 0, b.y)}.merged(OWN_SKY.get(i, {})))})
	match i:
		0:      # rain that hangs in the air, over a floor of water
			for j in 9: put("drops", at(b, j * 2.4, 5.6 * sqrt(j)), j * 1.3, 1.0); put("drops", at(b, j * 2.4 + 0.6, 4.6 * sqrt(j), 11.5), j * 2.3, 1.0)
			for j in 26: var r := 4.0 * sqrt(j + 0.5); put("splash", at(b, j * 2.4 + 1.0, r, 0.03), j, 0.45 + 0.35 * fposmod(j * 0.37, 1.0))
			for j in 7: if not opens(b, j * 0.9 + 0.4): put("curl_b", at(b, j * 0.9 + 0.4, 19.0), j * 2.0, 1.0, {"": _c("3f8fa8", shade), "_leaf": _c("7fd0d8", shade)})
			for j in 5: var r := 13.0; put("hang_b", at(b, j * 1.26, r, roof(b, r) - 0.4), j, 1.3, {"_bloom": _c("8fd8f0", shade), "": _c("3f7f98", shade), "_leaf": _c("4fa8b8", shade)})
		1:      # a meadow of flowers that hang from the sky
			for j in 26: var r := 4.3 * sqrt(j + 0.4); put(["hang_a", "hang_b", "hang_c"][j % 3], at(b, j * 2.4, r, roof(b, r) - 0.4), j * 1.1, 1.35 + 0.25 * (j % 2), {"_bloom": _c(["f28ab8", "ffd06a", "fff2e0", "c89af0", "ff9a8a"][j % 5], shade)})
			for j in 12: var r := 20.0; put("curtain", at(b, j * 0.52 + 0.2, r, roof(b, r) - 0.4), j, 1.0)
			for j in 18: put("grass", at(b, j * 2.4, 5.2 * sqrt(j + 0.5)), j, 1.0); if j % 3 == 0 and not opens(b, j * 2.4 + 1.0): put("bush_a", at(b, j * 2.4 + 1.0, 20.0), j, 1.0)
		2:      # leaves that fall upwards, back to their tree
			put("tree", Vector3(b.x, roof(b, 0.0) - 0.8, b.y), 0.4, 1.15)
			for j in 7: put("leaves", at(b, j * 2.4, 6.0 * sqrt(j)), j, 1.0); put("leaves", at(b, j * 2.4 + 1.2, 5.0 * sqrt(j), 9.0), j * 1.7, 0.8)
			for j in 8: if not opens(b, j * 0.78 + 0.3): put("bush_b", at(b, j * 0.78 + 0.3, 18.0), j, 0.9, {"": _c("c8506a", shade), "_b": _c("f08a6a", shade)})
		3:      # it has always been night here
			put("moon", Vector3(b.x + 6, 20.5, b.y - 7), 0.0, 1.0); _light(Vector3(b.x, 15, b.y), 30.0, 0.55, "8fa8ff")
			for j in 17: var r := 5.0 * sqrt(j + 1.5); if not opens(b, j * 2.4, 0.38): put("shroom", at(b, j * 2.4, r), j, 0.8 + 0.5 * fposmod(j * 0.37, 1.0))
			for j in 40: _slab_star(at(b, j * 2.4, 3.3 * sqrt(j), roof(b, 3.3 * sqrt(j)) - 2.0 - 4.0 * fposmod(j * 0.61, 1.0)), 0.16 + 0.12 * fposmod(j * 0.43, 1.0))
			for j in 9: var r := 15.0; put("curtain", at(b, j * 0.7, r, roof(b, r) - 0.4), j, 0.9, {"": _c("3a3f7c", dusk), "_leaf": _c("5a62b8", dusk)})
		4: _last(b)
func _slab_star(p: Vector3, s: float) -> void:
	if not parts.has("star"): var o := SphereMesh.new(); o.radius = 0.5; o.height = 1.0; o.radial_segments = 4; o.rings = 1; parts["star"] = o
	_hold("star", _glow("fff4d0", 1.2), Transform3D(Basis.from_scale(Vector3(s, s * 2.2, s)), p))
## The last bell: the tree upside down, with the Seed at its tip.
func _last(b: Vector4) -> void:
	put("treebig", Vector3(b.x, 46.5, b.y), 0.3, 1.0)
	for j in 15: var a := j * 2.4; if absf(wrapf(a - door(4), -PI, PI)) > 0.3: put("shroom", at(b, a, 24.0 + 8.0 * fposmod(j * 0.37, 1.0)), j, 0.7 + 0.5 * fposmod(j * 0.61, 1.0), {"_glow": _glow("ffd27a", 1.1), "_cap": _c("6a4a90", dusk)})
	for j in 16: var r := 27.0 + 5.0 * (j % 2); put("curtain" if j % 3 else "hang_c", at(b, j * 0.39 + 0.1, r, roof(b, r) - 0.6), j, 1.7, {"": _c("4a4a80", dusk), "_leaf": _c("5f8fc0", dusk), "_bloom": _c("c8b0f0", dusk)})
	for j in 20: var a := j * 2.4 + 0.5; put("grass", at(b, a, 13.0 + 5.0 * sqrt(j) * 0.9), j, 1.3, {"": _c("5f78a8", dusk, {"bias": 0.9}), "_b": _c("8fb0d0", dusk, {"bias": 0.9})})
	put("nest", Vector3(b.x, 0, b.y), 0.0, 1.0)
	for j in 12: _slab_star(at(b, j * 2.4, 3.0 + 1.6 * sqrt(j), 3.0 + 7.0 * fposmod(j * 0.61, 1.0)), 0.14)
func _the_seed() -> void:
	turning = Node3D.new(); turning.position = SEED; add_child(turning); put("seed", Vector3.ZERO, 0.0, 1.8, {}, turning)
	var tip := SEED + Vector3(0, 3.3, 0)                 # three thin roots hold it
	for j in 5: var a := j * TAU / 5.0; _root([Vector3(SEED.x + 0.6 * sin(a), 46.5 - 23.5, SEED.z + 0.6 * cos(a)), Vector3(SEED.x + 2.2 * sin(a + 0.6), 17.5, SEED.z + 2.2 * cos(a + 0.6)), Vector3(SEED.x + 1.1 * sin(a + 1.6), 12.0, SEED.z + 1.1 * cos(a + 1.6)), tip + Vector3(0.25 * sin(a + 2.2), 0.4, 0.25 * cos(a + 2.2))], 0.42, 0.18, _c("5a4a78", dusk))
	for j in 6:                                            # the water of the well rises out of the ground, up to the tree that feeds the Seed
		var a := j * TAU / 6.0 + 0.5; var p := func(r: float, y: float, turn: float) -> Vector3: return Vector3(SEED.x + sin(a + turn) * r, y, SEED.z + cos(a + turn) * r)
		_root([p.call(14.5, -0.2, 0.0), p.call(13.8, 5.0, 0.10), p.call(12.6, 11.0, 0.35), p.call(10.0, 17.0, 0.65), p.call(6.0, 23.0, 1.0), p.call(1.8, 29.0, 1.4)], 0.42, 0.35, _glow("6fe4ff", 1.05)); ribbons.append(get_child(-1)); put("splash", p.call(14.5, 0.05, 0.0), j, 1.6); put("drops", p.call(13.4, 1.0, 0.15), j, 0.42); put("drops", p.call(10.5, 11.5, 0.55), j * 2.0, 0.42)
	_light(SEED, 30.0, 1.5, "ffc860")
func _outside() -> void:
	var n := 0
	for i in 420:
		var a := i * 2.39996; var r := 8.4 * sqrt(float(i)) + 4.0; var x := sin(a) * r; var z := cos(a) * r - 6.0
		if BELLS.any(func(b): return Vector2(x - b.x, z - b.y).length() < b.z + 4.5) or _road(x, z) < 6.0: continue
		n += 1
		if n % 9 == 0: _on("curl_a" if n % 2 else "curl_b", x, z, n * 1.7, 1.0 + 0.5 * fposmod(n * 0.31, 1.0))
		elif n % 9 == 4: put("cloche", Vector3(x, ground(x, z) - 0.2, z), n, 0.09 + 0.09 * fposmod(n * 0.29, 1.0), {"_glass": Looks.shader("est_glass.gdshader", {"tint": Color(GLASS[n % 5]), "middle": base + Vector3(x, 0, z)})}); _on("bush_b" if n % 2 else "bush_a", x, z, n, 0.7)      # small bells over single plants
		elif n % 3 == 0: _on("bush_a" if n % 5 else "bush_b", x, z, n, 1.0 + 0.8 * fposmod(n * 0.43, 1.0))
		elif n % 7 == 0: _on("boulder_a" if n % 2 else "boulder_b", x, z, n, 1.0 + fposmod(n * 0.53, 1.0))
		else: _on("grass", x, z, n, 1.1)
	for i in 8: var p: Vector2 = ROAD[0].lerp(ROAD[1], i / 7.0); if i % 2: _on("jarlamp", p.x + 4.2, p.y, -PI / 2.0, 1.0)
func _road(x: float, z: float) -> float:
	var d := 99.0
	for i in ROAD.size() - 1: d = minf(d, Geometry2D.get_closest_point_to_segment(Vector2(x, z), ROAD[i], ROAD[i + 1]).distance_to(Vector2(x, z)))
	return d
