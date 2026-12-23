extends "res://showcase/townkit.gd"
## Las Vegas, the third city of Act 2, a design: night, neon and plenty in the desert, under the Ascendants. Hotels are shaped like what people come to play with.
## The arena is a roulette wheel a hundred metres wide that came off its axle: it hangs over the avenue, cuts the hotels beside it and pours out coins. A second city hangs upside down in the sky. It is false.
## You come from +Z along the avenue. The ground is `ground(x, z)`; the road that tears loose (`ROAD`) leads over the arena and up to the false city.

const HUB := Vector3(0, 74, -62)       # the middle of the wheel; it reaches 49 m to each side
const LEAN := 1.25                     # how far its upper side is turned towards the avenue
const SKY := 222.0                     # height of the false city's ground
const MIRROR := -84.0                  # the false city's z is this less z
const POOLS := [Rect2(-37, 4, 17, 42), Rect2(19.5, -34, 15, 40)]
const ROAD := [[-5, 0.3, -14, 0, 1, 0], [-20, 6, -34, 0.2, 1, 0], [-52, 26, -62, 0.45, 1, 0.1], [-50, 58, -104, 0.4, 0.9, 0.3], [4, 92, -122, 0, 0.8, 0.6], [58, 124, -92, -0.8, 0.5, 0.2], [50, 160, -44, -0.9, -0.1, 0], [10, 192, -34, -0.3, -0.9, 0], [-6, 221.5, -66, 0, -1, 0]]      # x, y, z and which way its upper side looks
const PINK := "ff2f9c"
const BLUE := "28c8ff"
const GOLD := "ffb838"
const LILAC := "9a4cff"
const GREEN := "3cff9a"

var wheel: Node3D
var ball: Node3D

func heap(x: float, z: float) -> float:                       # how deep the coins lie
	var here := 13.0 * exp(-pow(Vector2(x * 1.05, z + 60.0).length() / 17.0, 2.0)) + 4.5 * exp(-pow(Vector2(x - 6.0, (z + 36.0) * 0.7).length() / 10.0, 2.0)) + 2.0 * exp(-pow(Vector2(x + 7.0, (z + 12.0) * 0.6).length() / 7.0, 2.0))
	return maxf(0.0, here - 0.35)
func ground(x: float, z: float) -> float:
	var y := heap(x, z)
	for p: Rect2 in POOLS: y = lerpf(y, -1.9, smoothstep(0.0, 0.5, inside(p, x, z)))
	var out := maxf(absf(x) - 98.0, maxf(z - 74.0, -138.0 - z))
	return y + maxf(0.0, smoothstep(0.0, 34.0, out) * (5.0 + 4.0 * sin(x * 0.06 + z * 0.03) + 2.5 * sin(z * 0.09 - x * 0.04)))
func paving(x: float, z: float) -> Color:
	var pool := -9.0
	for p: Rect2 in POOLS: pool = maxf(pool, inside(p.grow(6.0), x, z))
	var cross := 5.0 - absf(z + 90.0) if absf(x) < 90.0 else -9.0
	return Color(0.5 + 0.1 * maxf(13.0 - absf(x) if z < 90.0 else -9.0, cross), 0.5 + 0.1 * minf(minf(44.0 - absf(x), 66.0 - z), z + 134.0), 0.5 + 0.25 * (heap(x, z) - 0.3), 0.5 + 0.1 * minf(pool, absf(x) - 18.0))

func _ready() -> void:
	_air()
	_load(["vegas", "istanbul", "salvador", "railtown", "seatown", "seatown_more", "props", "things"])
	_looks()
	_land()
	_hotels()
	_avenue()
	_arena()
	_rails()
	_draw_herd()
	_false_city()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	if wheel: wheel.rotation.y = clock * 0.10; ball.position = Vector3(37.0 * sin(-clock * 0.7), 5.4, 37.0 * cos(-clock * 0.7))
	for b in moving: b[0].position.y = b[1] + 1.2 * sin(clock * 0.5 + b[2]); b[0].rotation.z = b[3] + 0.12 * sin(clock * 0.4 + b[2])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("veg_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.75
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("5a2068")
	env.fog_depth_begin = 90.0
	env.fog_depth_end = 480.0
	env.fog_density = 0.6
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48, 32, 0)
	moon.light_color = Color("a8a0ff")
	moon.light_energy = 0.75
	moon.shadow_enabled = true
	moon.shadow_blur = 0.6
	moon.directional_shadow_max_distance = 90.0
	add_child(moon)

func _glow(tint: String, power := 1.35) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _tower(wall: String, lit: String, neon: String, more := {}) -> Material:
	var p := {"wall": Color(wall), "lit": Color(lit), "neon": Color(neon)}
	p.merge(more, true)
	return Looks.shader("tower.gdshader", p)
func _looks() -> void:
	var night := Color(0.46, 0.38, 0.78)
	var white := _c("c8b8e8", night); var dark := _c("2a2348", night); var gold := _c("ffc040", Color(0.80, 0.52, 0.42)); var red := _c("e0305c", Color(0.52, 0.30, 0.62), {"gloss": 0.7}); var iron := _c("3a3458", night, {"gloss": 0.4})
	var bulbs := Looks.shader("bulbs.gdshader"); var warm := _glow("ffd070", 1.1)
	look.merge({"curve": _tower("5a3a1c", "ffd070", GOLD, {"many": 0.72}), "curve_trim": gold, "curve_roof": dark, "curve_neon": _glow(GOLD), "twist": _tower("142a5c", "9fe8ff", BLUE, {"bands": 0.9}), "twist_torn": dark, "twist_iron": iron, "twist_neon": _glow(BLUE), "twist_roof": dark,
		"pyramid": _tower("120c2c", "c890ff", LILAC, {"many": 0.28, "pitch": Vector2(3.4, 2.6), "bands": 1.0}), "pyramid_neon": _glow(LILAC), "pyramid_trim": dark, "pyramid_gold": gold, "pyramid_door": warm,
		"cocktail": _tower("3c1440", "ffd070", PINK), "cocktail_trim": white, "cocktail_gold": gold, "cocktail_glass": _tower("1f6f8c", "d8ffff", "38ffe0", {"many": 0.42, "pitch": Vector2(4.2, 4.0), "bands": 0.6}), "cocktail_rim": white, "cocktail_in": _glow("48e8e0", 0.8), "cocktail_water": _glow("6cfff0", 0.95), "cocktail_neon": _glow(PINK), "cocktail_straw": _c("ff70b0", night), "cocktail_cherry": red, "cocktail_stem": _c("4c9a48", night), "cocktail_paper": _c("ffe0a0", Color(0.62, 0.48, 0.70)),
		"dice": _c("d8203c", Color(0.56, 0.28, 0.58)), "dice_rim": gold, "dice_pip": _glow("fff4d8", 1.3), "slots": _tower("4a1030", "ffd070", PINK), "slots_front": _c("b81f52", Color(0.50, 0.28, 0.62), {"gloss": 0.5}), "slots_trim": gold, "slots_dark": _c("1a1230", night), "slots_reel": _glow("fff0d8", 0.95), "slots_red": _glow("ff1f4c", 1.1), "slots_win": _glow("ffd23c", 1.5), "slots_bulbs": bulbs, "slots_gold": gold, "slots_door": warm,
		"front": _tower("3a1c50", "ffd070", BLUE, {"many": 0.6, "pitch": Vector2(2.6, 5.2)}), "front_trim": dark, "front_bulbs": bulbs, "front_lit": warm, "front_gold": gold, "front_door": warm, "wheel_under": _c("7a2438", Color(0.50, 0.32, 0.62), {"gloss": 0.4}), "wheel_trim": gold, "wheel_bulbs": Looks.shader("bulbs.gdshader", {"size": 1.4}), "wheel_seats": Looks.shader("veg_seats.gdshader"), "wheel_track": _c("8a4a2c", Color(0.66, 0.42, 0.56)), "wheel_gold": gold, "wheel_pocket": Looks.shader("veg_pocket.gdshader"), "wheel_cone": _c("a8542c", Color(0.66, 0.42, 0.56)), "wheel_ball": white,
		"ball": _c("fff8ff", Color(0.62, 0.58, 0.88), {"gloss": 0.9}), "coin": _c("ffd03c", Color(1.0, 0.78, 0.58)), "jackpot": _c("ffd03c", Color(1.0, 0.80, 0.62)), "jackpot_sign": _c("fff4b8", Color(1.0, 0.88, 0.75)), "lounger": _c("ffd8e8", night), "lounger_leg": white, "parasol": _c("ff5c9c", night), "parasol_stripe": white, "parasol_leg": white, "cactus": _c("2f7a5c", night), "palm": _c("8a5a6c", night), "palm_leaf": _c("2f9a6c", night), "palm_nuts": gold,
		"crag1": _c("6a2c4c", Color(0.46, 0.32, 0.70)), "stall": _c("a86a44", night), "stall_band": white, "stall_wood": _c("7a4a44", night), "stall_red": red, "stall_gold": gold, "stall_fish": white, "sign": _c("4a2a50", night), "sign_paw": _glow(GOLD), "post": gold, "beam": iron, "lamp3": gold, "lamp3_glow": _glow("fff0c0")}, true)
	for k in ["star", "crown", "heart"]: look.merge({"blade_" + k: dark, "blade_" + k + "_iron": iron, "blade_" + k + "_trim": gold, "blade_" + k + "_bulbs": bulbs})
	for k in ["h", "d", "c"]: var tint: String = {"h": "ff2a50", "d": "ff2a50", "c": "ffb020"}[k]; look.merge({"card_" + k: _c("f0e4ff", Color(0.56, 0.46, 0.84)), "card_" + k + "_sign": _glow(tint, 1.05), "card_" + k + "_neon": _glow(tint)})
	look["twisttop"] = look["twist"]
	for k in ["torn", "iron", "neon", "roof"]: look["twisttop_" + k] = look["twist_" + k]

func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := 1.0; var nx := 280; var nz := 300; var high := PackedFloat32Array()
	for j in nz + 1:
		for i in nx + 1: high.append(ground(-140.0 + i * step, 120.0 - j * step))
	for j in nz + 1:
		for i in nx + 1:
			var x := -140.0 + i * step; var z := 120.0 - j * step; var k := j * (nx + 1) + i
			st.set_normal(Vector3(high[k - 1 if i else k] - high[k + 1 if i < nx else k], 2.0 * step, high[k + nx + 1 if j < nz else k] - high[k - nx - 1 if j else k]).normalized())
			st.set_color(paving(x, z)); st.add_vertex(Vector3(x, high[k], z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]: st.add_index(k)
	_mesh(st, Looks.shader("veg_ground.gdshader"))
	for p: Rect2 in POOLS:
		var water := MeshInstance3D.new()
		water.mesh = PlaneMesh.new()
		water.mesh.size = p.size
		water.position = Vector3(p.get_center().x, -0.35, p.get_center().y)
		water.material_override = Looks.shader("sea.gdshader", {"clear": Color("7ffff0"), "mid": Color("30f0e8"), "deep": Color("18c0e0"), "haze": Color("30e0e8")})
		add_child(water)
		_light(Vector3(p.get_center().x, 4.0, p.get_center().y), 24.0, 1.3, "30e8ff")
		for k in 4: var a := [p.position, Vector2(p.end.x, p.position.y), p.end, Vector2(p.position.x, p.end.y)]; var b: Vector2 = a[k]; var c: Vector2 = a[(k + 1) % 4]; _root([Vector3(b.x, 0.12, b.y), Vector3(c.x, 0.12, c.y)], 0.16, 1.0, _glow([BLUE, PINK][k % 2]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 60:
		var a := rng.randf() * TAU; var x := 128.0 * sin(a) * rng.randf_range(0.86, 1.05); var z := -10.0 + 140.0 * cos(a) * rng.randf_range(0.8, 1.0)
		if absf(x) < 92.0 and z > -130.0 and z < 74.0 or absf(x) < 16.0: continue
		put("cactus", Vector3(x, ground(x, z), z), i, rng.randf_range(1.0, 2.4))
	for i in 15: var a := 1.15 + i * 0.29; put("crag1", Vector3(sin(a) * 210.0, 30.0 + 16.0 * sin(i * 2.0), -30.0 + cos(a) * 210.0), a + PI, 1.0, {}, null, [], Vector3(8.0, 6.0 + sin(i * 2.0), 8.0))

func _hotels() -> void:
	put("slots", Vector3(58, 0, 33), -PI / 2); put("cocktail", Vector3(57, 0, -15), 0.6); put("curve", Vector3(66, 0, -112), -PI / 2 + 0.5)
	put("pyramid", Vector3(-76, 0, 24), PI / 2); put("curve", Vector3(-68, 0, -114), PI / 2 - 0.5, 0.9, {"": _tower("14405a", "b0f8ff", BLUE, {"many": 0.65}), "_neon": _glow(BLUE)})
	put("twist", Vector3(47, 0, -62)); _toss("twisttop", Vector3(47 - 14.0, 6.0, -62), Vector3(0.10, 0.2, -0.30))      # cut in two by the wheel
	_toss("dice", Vector3(-42, 11.4, -22), Vector3(0.0, 0.35, 0.0)); _toss("dice", Vector3(-45, 35.2, -24), Vector3(0.05, 0.9, 0.06), {}); _toss("dice", Vector3(-40, 62.0, -20), Vector3(0.5, 0.4, 0.62), {"": _c("f0e8ff", Color(0.56, 0.46, 0.84)), "_pip": _glow("ff2a5c")})
	for k in [[-13, 0, 0], [13, 0, 1], [0, 37.0, 2]]:              # a house of cards, and the cards that fly off it
		for s in [-1.0, 1.0]: _hold_all("card_" + ["h", "d", "c"][k[2]], Transform3D(Basis(Vector3.UP, 0.0) * Basis(Vector3.RIGHT, -s * 0.30), Vector3(-66, k[1], -66 + k[0] + s * 11.4)))
	_hold_all("card_d", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(-66, 37.0, -85)))
	for i in 9:
		var node := Node3D.new(); var a := i * 0.7
		add_child(node)
		put("card_" + ["h", "c", "d"][i % 3], Vector3(0, -10, 0), a, 0.42, {}, node)
		node.position = Vector3(-58 + 11.0 * i * (1.0 if i % 2 else 0.55), 62 + 9.0 * (i % 5), -66 + 40.0 * cos(a)); node.rotation = Vector3(i, a, i * 0.8); moving.append([node, node.position.y, a, i * 0.8])
	for f in [[-27.0, -40.0, PI / 2], [27.0, -46.0, -PI / 2], [27.0, -76.0, -PI / 2], [-27.0, -72.0, PI / 2], [-27.0, -106.0, PI / 2], [27.0, -106.0, -PI / 2]]: put("front", Vector3(f[0], 0, f[1]), f[2], 0.9)
	for h in [[76, 0, -46, 70, 11], [88, 0, 8, 58, 10], [-88, 0, -34, 78, 12], [-92, 0, -72, 64, 10], [90, 0, -78, 84, 12], [30, 0, -132, 60, 11], [-28, 0, -134, 74, 12], [92, 0, 48, 46, 10], [-90, 0, 64, 40, 10]]:      # plain towers behind
		if not parts.has("cube"): parts["cube"] = BoxMesh.new()
		var m := MeshInstance3D.new(); m.mesh = BoxMesh.new(); m.mesh.size = Vector3(h[4] * 2.0, h[3], h[4] * 1.6); m.position = Vector3(h[0], h[3] / 2.0, h[2]); var tint: String = [PINK, BLUE, LILAC, GOLD][int(h[3]) % 4]; m.material_override = _tower("1c1440", "ffd890", tint); m.name = "Plain%d" % int(h[3]); add_child(m)
		_root([Vector3(h[0] - h[4], h[3], h[2] + h[4] * 0.8), Vector3(h[0] + h[4], h[3], h[2] + h[4] * 0.8)], 0.5, 1.0, _glow(tint))
	_hold_all("ball", Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3(-53, 25, 30)))      # a ball that left the wheel
	for i in 16: var a := i * TAU / 16.0; _hold("cube", look["pyramid_trim"], Transform3D(Basis.from_euler(Vector3(i, i * 2.0, i * 0.5)) * Basis.from_scale(Vector3(3.4, 2.6, 0.7)), Vector3(-53 + 2.0 * cos(a * 2.0), 24 + 9.5 * sin(a), 30 + 9.5 * cos(a))))
	var line := []
	for i in 9: var a := -PI / 2 - 0.5 + i * 0.125; line.append(Vector3(57 + 34.0 * sin(a), 86.6, -15 + 34.0 * cos(a)))
	_fall(line, Vector3(-1, 0, 0), 2.2, -0.4)                     # the glass runs over into the pool

func _avenue() -> void:
	var tints := [PINK, BLUE, GOLD, LILAC, GREEN]
	for i in 11:
		var z := 58.0 - i * 13.0
		for side: float in [-1.0, 1.0]:
			var kind: String = "blade_" + ["star", "crown", "heart"][(i + int(side > 0.0)) % 3]; var tint: String = tints[(i * 2 + int(side > 0.0)) % 5]
			if (i + int(side > 0.0)) % 2 == 0: put(kind, Vector3(side * 16.4, 0, z), 0.0, 0.62 if i % 3 else 0.95, {"_sign": _glow(tint), "_bar": _glow(tints[(i + 3) % 5], 1.1)})
			else: _on("palm", side * 16.6, z, i, 1.7); _root([Vector3(side * 16.6 + 1.0, 0.2, z), Vector3(side * 16.6 - 1.0, 0.2, z)], 0.2, 1.0, _glow(tint))
		if i < 5 and i % 2 == 0:                                   # arches of light across the road
			var arc := []
			for k in 9: var a := PI * k / 8.0; arc.append(Vector3(-15.0 * cos(a), 2.0 + 17.0 * sin(a), z - 6.0))
			for k in 3: _root(arc.map(func(p: Vector3) -> Vector3: return Vector3(p.x * (1.0 + 0.05 * k), p.y + 0.9 * k, p.z)), 0.26, 1.0, _glow(tints[(i + k) % 5]))
	for p: Rect2 in POOLS:
		for i in 7:
			var z := p.position.y + 3.0 + i * 5.6
			for x in [p.position.x - 2.6, p.end.x + 2.6]:
				var way := PI / 2 if x < p.position.x else -PI / 2
				if absf(x) < 17.8: continue
				put("lounger", Vector3(x, 0, z), way, 1.15); put("lounger", Vector3(x, 0, z + 1.6), way, 1.15); put("parasol", Vector3(x, 0, z + 0.8 + 1.7), 0.0, 1.1)
		for i in 3: _on("palm", p.get_center().x + (i - 1) * 6.0, p.position.y - 3.4, i, 1.5)
	for s in [[20.5, 20.0, -PI / 2], [20.5, 44.0, -PI / 2], [21.0, 32.0, -PI / 2]]: _on("stall", s[0], s[1], s[2], 1.3)
	put("sign", Vector3(18.6, 3.4, 32.0), PI / 2, 1.7, {"_moon": null}); put("post", Vector3(18.6, 0.4, 31.2), 0.0, 1.2)      # where monsters are exchanged
	for l in [[0, 8, 40, PINK], [0, 9, 6, BLUE], [0, 16, -40, GOLD], [36, 16, 34, "ff4a7c"], [-40, 14, -40, LILAC], [34, 14, -60, BLUE]]: _light(Vector3(l[0], l[1], l[2]), 34.0, 1.1, l[3])

func _arena() -> void:
	var frame := Node3D.new()
	frame.position = HUB; frame.rotation = Vector3(LEAN, 0, 0.10); frame.name = "Arena"
	add_child(frame)
	wheel = Node3D.new(); frame.add_child(wheel); put("wheel", Vector3.ZERO, 0.0, 1.0, {}, wheel)
	ball = Node3D.new(); frame.add_child(ball); put("ball", Vector3.ZERO, 0.0, 0.8, {}, ball)
	_light(HUB + Vector3(0, 16, 24), 60.0, 1.6, "ffc060")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = parts["coin"]
	mm.instance_count = 420
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var rain := MultiMeshInstance3D.new()
	rain.multimesh = mm
	rain.material_override = Looks.shader("veg_coins.gdshader")
	rain.custom_aabb = AABB(Vector3(-40, -80, -40), Vector3(80, 110, 90))
	rain.position = HUB + Vector3(0, 6, 10)
	add_child(rain)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 1500:
		var x := rng.randfn(0.0, 13.0); var z := -46.0 + rng.randfn(0.0, 19.0)
		if heap(x, z) < 0.05: continue
		var size := rng.randf_range(0.7, 1.5); _hold("coin", look["coin"], Transform3D(Basis.from_euler(Vector3(rng.randfn(0.0, 0.5), rng.randf() * TAU, rng.randfn(0.0, 0.5))) * Basis.from_scale(Vector3.ONE * size), Vector3(x, ground(x, z) + 0.1, z)))
	for c in [[8, -30, 9.0, 0.5], [-9, -46, 12.0, -0.4], [12, -56, 10.0, 0.3], [9.5, -11, 6.0, -0.7]]: _hold_all("jackpot", Transform3D(Basis.from_euler(Vector3(-0.35, c[3], c[3] * 0.6)) * Basis.from_scale(Vector3.ONE * c[2] / 10.0), Vector3(c[0], ground(c[0], c[1]) + c[2] * 0.35, c[1])))      # the jackpot: coins as big as a house
	var crown := []                                              # the Ascendants' sign over it all
	for q in [[-4.6, -3.6], [-5, 3], [-2.4, 0.2], [0, 4.4], [2.4, 0.2], [5, 3], [4.6, -3.6], [-4.6, -3.6]]: crown.append(Vector3(q[0] * 4.2, 141.0 + q[1] * 4.2, -48.0))
	for i in crown.size() - 1: _root([crown[i], crown[i + 1]], 1.3, 1.0, _glow(GOLD, 1.6))
	for b in [[-76, 52, 24, 0.0, 0.0, LILAC], [58, 92, -112, 0.3, 0.2, GOLD], [-68, 84, -114, -0.35, 0.1, BLUE], [30, 60, -132, 0.1, -0.3, PINK]]:      # searchlights
		var beam := MeshInstance3D.new()
		beam.mesh = CylinderMesh.new()
		beam.mesh.top_radius = 1.4; beam.mesh.bottom_radius = 9.0; beam.mesh.height = 130.0; beam.mesh.radial_segments = 24; beam.mesh.cap_top = false; beam.mesh.cap_bottom = false
		var turn := Basis.from_euler(Vector3(PI + b[4], 0, b[3]))
		beam.transform = Transform3D(turn, Vector3(b[0], b[1], b[2]) - turn * Vector3(0, 65.0, 0))
		beam.material_override = Looks.shader("ist_beam.gdshader", {"tint": Color(b[5])})
		add_child(beam)

func _rails() -> void:
	var at := []; var ups := []
	for r in ROAD: at.append(Vector3(r[0], r[1], r[2])); ups.append(Vector3(r[3], r[4], r[5]).normalized())
	var sides := _ribbon(at, ups, 6.5, Looks.shader("veg_road.gdshader"))
	for k in 2:
		var few := []
		for i in range(0, sides[k].size(), 4): few.append(sides[k][i])
		_root(few, 0.42, 1.0, _glow([PINK, BLUE][k]))
	var ride := [Vector3(24, 4, 52), Vector3(20, 26, 30), Vector3(17, 44, 14), Vector3(18, 34, -4), Vector3(17, 60, -28), Vector3(24, 80, -36), Vector3(20, 58, -4), Vector3(26, 60, 18), Vector3(30, 92, 24), Vector3(58, 100, 34), Vector3(86, 70, 22), Vector3(92, 30, 34), Vector3(80, 6, 56), Vector3(48, 3, 62), Vector3(24, 4, 52)]      # a ride that nobody stops
	for k in [-1.2, 1.2]: _root(ride.map(func(p: Vector3) -> Vector3: return p + Vector3(k, 0, 0)), 0.32, 1.0, _glow(GREEN if k < 0.0 else BLUE))
	_root(ride.map(func(p: Vector3) -> Vector3: return p - Vector3(0, 1.3, 0)), 0.55, 1.0, look["beam"])

## The city's false copy: the same hotels upside down, far above. It is turned, not mirrored, so that its faces keep their fronts.
func _false_city() -> void:
	var over := Node3D.new()
	over.transform = Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, SKY, MIRROR))
	var tall := ["slots", "cocktail", "curve", "twist", "pyramid", "dice", "card", "front", "blade"]
	for m in get_children():
		if m is MultiMeshInstance3D and m.has_meta("what") and String(m.get_meta("what")).get_slice("_", 0).trim_suffix("top") in tall or String(m.name).begins_with("Plain"):
			var twin: Node3D = m.duplicate()
			twin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			over.add_child(twin)
	add_child(over)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(330, 330)
	floor_.transform = Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, SKY, MIRROR + 32.0))
	floor_.material_override = Looks.shader("veg_false.gdshader")
	add_child(floor_)
