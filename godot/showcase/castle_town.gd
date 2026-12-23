extends "res://showcase/townkit.gd"
## The third city of Act 2, the one of Splendour, a design: a big village of timber houses, and over it a castle on a floating rock, where the Ascendants live.
## The castle takes the sun away. The village lies in its shadow and gets one patch of light, through a golden window in the rock. Four chains hold the castle down; one of them pulls the village up, house by house.
## The castle can be entered: a golden lift rides from the square to its gate, then come the outer court, stairs to the garden court (17 up), stairs to the terrace (36 up) and the great hall, an arena 42 m wide and 57 m long. `_up` turns the castle's own metres into places in the world.
## You come through the gate at +Z. The ground is `ground(x, z)`; the village is round, WALL_R metres to its wall. Layer 1 is what the sun shines on, layer 2 what lies in the shadow.

const KEEP := Vector3(0, 92, -142)          # the middle of the castle, at the top of its rock
const BIG := 2.2
const DEEP := 1.3                          # the rock under it is flatter than the castle is big
const WALL_R := 72.0
const SPOT := Vector2(0, 3)                # the patch of sun in the square
const WAYS := [0.0, 1.95, -1.75, PI]       # the streets that lead out of the square, as angles from +Z
const BECK := [Vector2(56, -7), Vector2(64, 6), Vector2(72, 13), Vector2(84, 17), Vector2(112, 40), Vector2(150, 52), Vector2(260, 100)]      # the stream that the castle's waterfall feeds
const HOLE := Vector3(-41, 9.5, 27)        # where the chain tore the ground out: x, half width, z
const PLASTER := ["fff0d4", "ffe2b4", "f8d8c0", "f0ead8", "ffd49a", "e8dcc8"]
const TILES := [["c4583c", "a44434"], ["b0503e", "8e3c36"], ["d07444", "b05a38"], ["9c5a4c", "7e443e"]]

var sails: Array = []
var wheel: Node3D
var lift: Node3D
var shade := Color(0.68, 0.63, 0.86)

func beck(x: float, z: float) -> float:                   # metres to the middle of the stream
	var d := Vector2(x, z).distance_to(BECK[0]) - 4.5; var p := Vector2(x, z)
	for i in BECK.size() - 1: d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, BECK[i], BECK[i + 1])))
	return d
func ground(x: float, z: float) -> float:
	var r := Vector2(x, z).length(); var d := beck(x, z)
	var out := smoothstep(WALL_R + 8.0, WALL_R + 110.0, r)
	var y := 5.0 * smoothstep(-14.0, -66.0, z) * (1.0 - smoothstep(80.0, 120.0, r)) + out * (15.0 + 13.0 * sin(x * 0.022 + 1.0) + 11.0 * cos(z * 0.025 + x * 0.01)) * smoothstep(8.0, 60.0, d) * smoothstep(6.0, 40.0, absf(x) + maxf(0.0, -z) * 9.0)
	y = lerpf(-2.8, y, smoothstep(2.6, 4.4, d))
	var hole := Vector2((x - HOLE.x) / HOLE.y, (z - HOLE.z) / HOLE.y).length() + 0.08 * sin(atan2(x - HOLE.x, z - HOLE.z) * 7.0)
	return y - 6.0 * smoothstep(1.05, 0.72, hole)
func way(x: float, z: float) -> float:                    # how far inside a street
	var p := Vector2(x, z); var r := p.length(); var best := 3.6 - absf(r - 41.0) if r < 60.0 else -9.0
	best = maxf(best, 3.0 - absf(r - 63.5))
	for a: float in WAYS:
		var d := Vector2(sin(a), cos(a)); var along := p.dot(d)
		if along > 0.0 and r < WALL_R + (60.0 if a == 0.0 else 2.0): best = maxf(best, (4.4 if a == 0.0 else 3.2) - absf(p.dot(d.orthogonal())))
	return best
func paving(x: float, z: float) -> Color:
	var r := Vector2(x, z).length()
	return Color(0.5 + 0.1 * maxf(way(x, z), 22.0 - r), 0.5 + 0.1 * (18.0 - (Vector2(x, z) - SPOT).length()), 0.5 + 0.1 * minf(minf(r - WALL_R - 16.0, beck(x, z) - 14.0), absf(x) - 14.0 if z > 0.0 else 9.0), 0.5 + 0.1 * maxf(minf(way(x, z) + 1.6, 9.0), WALL_R - r))

func _ready() -> void:
	_air()
	_load(["castle", "salvador", "railtown"])
	_looks()
	_land()
	_streets()
	_wall()
	_fields()
	_castle()
	_wards()
	_chains()
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D and (m.get_meta("what").get_slice("_", 2 if m.get_meta("what").begins_with("home") else 1) in ["glass", "wood", "door", "leaf", "bloom", "trim", "gold", "dark"]): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # small things cast none
		if m is MultiMeshInstance3D: m.layers = 1 if _in_sun(m.get_meta("what"), m.multimesh.get_instance_transform(0).origin) else 2

func _in_sun(what: String, at: Vector3) -> bool: return at.y > 30.0 or Vector2(at.x / 168.0, (at.z + 72.0) / 158.0).length() > 1.0 or what.begins_with("chain") and at.y > 22.0
func add_body(who: String, x: float, z: float, turn: float, size := 1.0, y := NAN) -> Node3D:
	var body := super(who, x, z, turn, size, y)
	if y > 30.0 or Vector2(x / 168.0, (z + 72.0) / 158.0).length() > 1.0 or Vector2(x, z).distance_to(SPOT) < 14.0: return body
	for m in body.find_children("*", "VisualInstance3D", true, false): m.layers = 2
	return body

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	if lift: lift.position.y = lerpf(0.9, KEEP.y - 0.1, smoothstep(0.15, 0.85, 0.5 - 0.5 * cos(clock * 0.25)))
	for s in sails: s.rotation.z = -clock * 0.5
	if wheel: wheel.rotation.z = -clock * 0.6
	for b in moving: b[0].position.y = b[1] + 0.5 * sin(clock * 0.5 + b[2])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("sal_sky.gdshader", {"bow": 0.0, "low": Vector3(1.0, 0.90, 0.74), "mid": Vector3(0.56, 0.82, 0.92), "high": Vector3(0.18, 0.48, 0.84), "cloud_lit": Vector3(1.0, 0.97, 0.88), "cloud_dark": Vector3(0.86, 0.80, 0.90)})
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("cfe0ea")
	env.fog_depth_begin = 230.0
	env.fog_depth_end = 900.0
	env.fog_density = 0.4
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	for l in [["fff0cc", 1.25, Vector3(-38, -36, 0), 1, 480.0], ["b4c4ff", 0.80, Vector3(-58, 34, 0), 2, 100.0]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[2]
		sun.light_color = Color(l[0])
		sun.light_energy = l[1]
		sun.light_cull_mask = l[3]
		sun.shadow_enabled = true
		sun.shadow_blur = 0.6
		sun.directional_shadow_max_distance = l[4]
		add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var high := Color(0.66, 0.62, 0.84)      # shades in the sun, up at the castle
	var night := Color(0.68, 0.63, 0.80); var black := _c("645c84", night); var trim := _c("948ab0", night); var gold := _c("ffb83c", Color(0.92, 0.70, 0.56), {"gloss": 0.8}); var slate := _c("3a3058", Color(0.68, 0.62, 0.82)); var slate2 := _c("4a3e6a", Color(0.68, 0.62, 0.82)); var ember := _glow("ffb048", 1.15)
	var pane := _c("5a86b8", Color(0.62, 0.62, 0.84), {"gloss": 0.7}); var stone := _c("b8a8a4", shade); var pale := _c("e0d0c0", shade); var wood := _c("6a4638", shade); var lit := _glow("ffc860", 1.05); var dark := _c("1c1838", high)
	look.merge({"castle": black, "castle_trim": trim, "castle_roof": slate, "castle_roof2": slate2, "castle_gold": gold, "castle_banner": _c("9c1c40", Color(0.76, 0.62, 0.80)), "castle_glass": ember, "castle_dark": dark, "castle_yard": Looks.shader("cas_ward.gdshader"), "castle_step": _c("8a80a4", night), "castle_wood": _c("5a4050", high),
		"throne_floor": Looks.shader("cas_ward.gdshader", {"inside": true}), "throne_carpet": _c("8c1c3c", Color(0.78, 0.66, 0.84)), "throne_wall": _c("5c5080", night), "throne_pillar": _c("7a6ea0", night), "throne_trim": _c("988cb8", night), "throne_vault": _c("38305c", Color(0.70, 0.64, 0.92)), "throne_gold": gold, "throne_step": _c("8a7cac", night), "throne_pane": Looks.shader("cas_pane.gdshader"), "throne_glass": Looks.shader("cas_pane.gdshader"), "throne_banner": _c("7a1c44", Color(0.76, 0.62, 0.86)), "throne_flame": _glow("ffd070", 1.8), "lift_gold": gold, "lift_wood": _c("8a5a40", high),
		"rock": _c("7a6a80", Color(0.58, 0.50, 0.78)), "rock_green": look["castle_yard"] if look.has("castle_yard") else Looks.shader("cas_ward.gdshader"), "lens_gold": gold, "lens_glass": _glow("fff0b0", 1.5), "clod": _c("9a7060", Color(0.60, 0.52, 0.78)), "clod_green": _c("7cb04a", shade), "chain": _c("c89a50", Color(0.56, 0.46, 0.66), {"gloss": 0.6}),
		"church": pale, "church_trim": _c("f4e8d8", shade), "church_roof": _c("5a6a8c", shade), "church_roof2": _c("48567a", shade), "church_gold": gold, "church_glass": lit, "church_dark": _c("3a3858", shade), "church_door": wood,
		"windmill": _c("fff0d8", high), "windmill_stone": _c("c0b0a8", high), "windmill_wood": _c("8a5a40", high), "windmill_roof": _c("c4583c", high), "windmill_roof2": _c("a44434", high), "windmill_gold": gold, "windmill_glass": pane, "sails_wood": _c("8a5a40", high), "sails": _c("fff6e4", high), "waterwheel_wood": wood,
		"stake": stone, "stake_trim": pale, "stake_gold": gold, "stake_glass": lit, "stake_dark": wood, "fountain": pale, "fountain_water": _c("8fe0f0", Color(0.80, 0.84, 0.95)), "bridge": stone, "bridge_trim": pale, "lamp3": _c("4a4058", shade), "lamp3_glow": _glow("ffd890", 1.4),
		"oak_leaf": _c("68a848", Color(0.44, 0.52, 0.66)), "oak_wood": wood, "beam": wood}, true)
	for k in ["townwall", "walltower", "towngate"]: look.merge({k: stone, k + "_trim": pale, k + "_dark": _c("4a4664", shade), k + "_glass": lit, k + "_roof": _c("b0503e", shade), k + "_roof2": _c("8e3c36", shade), k + "_gold": gold})
	for k in "abcde": var n: String = "home_" + k; look.merge({n: pale, n + "_wood": wood, n + "_stone": stone, n + "_foot": stone, n + "_trim": pale, n + "_glass": lit, n + "_door": _c("4a7a8c", shade), n + "_leaf": _c("5a9a48", shade), n + "_bloom": _c("ff6a7a", shade), n + "_awn": _c("e85a4a", shade), n + "_roof": wood, n + "_roof2": wood})
	look["root"] = _c("f4e4d0", Color(0.62, 0.54, 0.78))

func _axis() -> PackedFloat32Array:                      # a net that is fine in the village and coarse in the hills
	var half := [0.0]; var step := 1.0
	while half[-1] < 300.0:
		if half[-1] > 88.0: step *= 1.09
		half.append(half[-1] + step)
	var all := PackedFloat32Array()
	for i in range(half.size() - 1, 0, -1): all.append(-half[i])
	for x in half: all.append(x)
	return all
func _land() -> void:
	var xs := _axis(); var n := xs.size(); var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in xs:
		for x in xs:
			st.set_normal(Vector3(ground(x - 0.5, z) - ground(x + 0.5, z), 1.0, ground(x, z - 0.5) - ground(x, z + 0.5)).normalized())
			st.set_color(paving(x, z)); st.add_vertex(Vector3(x, ground(x, z), z))
	for j in n - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + 1, a + n, a + 1, a + n + 1, a + n]: st.add_index(k)
	var land := _mesh(st, Looks.shader("cas_ground.gdshader", {"spot": Vector4(SPOT.x, SPOT.y, 15.0, 15.0), "gloom": Vector4(0, -72, 168, 158)}))
	land.layers = 3
	var sea := Looks.shader("sea.gdshader", {"clear": Color("8fe0e8"), "mid": Color("58b8d8"), "deep": Color("3c8cc0"), "haze": Color("8fd0e0")}); var at := []; var ups := []
	for b in BECK: at.append(Vector3(b.x, -1.0, b.y)); ups.append(Vector3.UP)
	_ribbon(at, ups, 5.0, sea)
	var pool := MeshInstance3D.new()
	pool.mesh = PlaneMesh.new()
	pool.mesh.size = Vector2(19, 19)
	pool.position = Vector3(BECK[0].x, -1.02, BECK[0].y)
	pool.material_override = sea
	add_child(pool)

func _free_at(x: float, z: float, wide: float) -> bool:
	if beck(x, z) < 5.0 + wide * 0.6: return false
	if Vector2(x - HOLE.x, z - HOLE.z).length() < HOLE.y + wide * 0.6: return false
	if Rect2(-55, -9, 42, 20).has_point(Vector2(x, z)): return false                       # the church
	for s in [Vector2(46, 44)]: if s.distance_to(Vector2(x, z)) < 10.0: return false       # the chain's anchor
	for a: float in WAYS:
		var d := Vector2(sin(a), cos(a)); var p := Vector2(x, z)
		if p.dot(d) > 0.0 and absf(p.dot(d.orthogonal())) < (4.6 if a == 0.0 else 3.4) + wide * 0.75: return false
	return true
func _home(kind: String, at: Vector3, turn: float, i: int, under: Node3D = null) -> void:
	var tile: Array = TILES[(i * 7 + 1) % 4]
	put("home_" + kind, at, turn, 1.0, {"": _c(PLASTER[(i * 5) % 6], shade), "_foot": null if under and under.has_meta("aloft") else look["home_a_stone"], "_roof": _c(tile[0], shade), "_roof2": _c(tile[1], shade), "_door": _c(["4a7a8c", "a8483c", "5a8a50", "c8883c"][i % 4], shade), "_awn": _c(["e85a4a", "4a8ac0", "f0b040"][i % 3], shade), "_bloom": _c(["ff6a7a", "ffd050", "ff9ad0"][i % 3], shade)}, under)
func _streets() -> void:
	var half := {"a": 3.4, "b": 4.1, "c": 3.6, "d": 5.0, "e": 3.6}; var n := 0
	for ring in [[26.5, PI, "bdbab"], [33.2, 0.0, "acebc"], [48.6, PI, "bacdeca"], [56.0, 0.0, "eacebad"]]:      # rows of houses back to back between the round streets
		var a := 0.05
		while a < TAU - 0.05:
			var kind: String = ring[2][(n * 3 + n / 4) % ring[2].length()]; var w: float = half[kind]; var turn: float = (w + 0.25) / ring[0]
			var x: float = sin(a + turn) * ring[0]; var z: float = cos(a + turn) * ring[0]
			if _free_at(x, z, w * 2.0): _home(kind, Vector3(x, ground(x, z), z), a + turn + ring[1], n); placed.append([x, z, a + turn + ring[1], w, 3.6, ground(x, z)]); a += turn * 2.0
			else: a += 1.2 / ring[0]
			n += 1
	put("church", Vector3(-29, 0, 1), PI / 2 + 0.05)
	_on("fountain", SPOT.x, SPOT.y, 0.0, 1.5)
	for i in 14:                                             # lamps round the square and down the main street
		var a := i * TAU / 14.0 + 0.2; _on("lamp3", sin(a) * 19.4, cos(a) * 19.4 + 0.5, a, 1.1)
	for i in 9: for s in [-1.0, 1.0]: _on("lamp3", s * 4.6, 26.0 + i * 5.4, s, 1.05)
	for i in 26: var a := i * 2.399; var r := 41.0 if i % 2 else 63.5; var x := sin(a) * (r + 3.4); var z := cos(a) * (r + 3.4); if _free_at(x, z, 0.0) and way(x, z) < 0.5: _on("lamp3", x, z, a, 1.0)
	for i in 9: var a := 0.55 + i * 0.62; if absf(sin(a)) > 0.3: _stall(sin(a) * 13.0 + SPOT.x, cos(a) * 13.0 + SPOT.y, a + PI, i)
	for i in 40: var a := i * 2.399 + 0.4; var r := 66.6 + 2.2 * sin(i * 3.0); var x := sin(a) * r; var z := cos(a) * r; if beck(x, z) > 6.0 and way(x, z) < 0.0: _on("oak", x, z, i, 0.75 + 0.1 * (i % 4))
	for i in 6: _string(Vector3(-4.8, 6.6, 27.0 + i * 7.0), Vector3(4.8, 6.6, 28.5 + i * 7.0), i % 3 == 2)
	for b in [[1.36, 41.0], [1.44, 63.5]]:                   # where the round streets cross the stream
		var best: float = b[0]
		for i in 200: var a: float = 1.0 + i * 0.006; if beck(sin(a) * b[1], cos(a) * b[1]) < beck(sin(best) * b[1], cos(best) * b[1]): best = a
		put("bridge", Vector3(sin(best) * b[1], 0.1, cos(best) * b[1]), best, 1.1)
	wheel = Node3D.new(); var house := Node3D.new(); house.position = Vector3(56.0, 0, 13.6); house.rotation.y = -0.78 + PI; add_child(house)
	_home("d", Vector3.ZERO, 0.0, 3, house); house.add_child(wheel); wheel.position = Vector3(0, 1.0, 5.0); put("waterwheel", Vector3.ZERO, 0.0, 1.0, {}, wheel)
	for m in house.find_children("*", "MeshInstance3D", true, false): m.layers = 2
	for l in [[0, 9, 3, 30, 1.0], [0, 6, 34, 16, 0.6], [0, 6, 52, 16, 0.6], [-30, 6, -28, 18, 0.5], [30, 6, 28, 18, 0.5], [22, 6, -34, 18, 0.5], [-16, 6, 38, 14, 0.5]]: _light(Vector3(l[0], l[1], l[2]), l[3], l[4], "ffbe68")
func _stall(x: float, z: float, turn: float, i: int) -> void:
	var y := ground(x, z); var at := Transform3D(Basis(Vector3.UP, turn), Vector3(x, y, z)); var cloth := _c(["e85a4a", "4a90c8", "f0b040", "68a858"][i % 4], shade); var pale := _c("fff2dc", shade); var wood := _c("7a5040", shade)
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	for b in [[0, 0.5, 0, 2.6, 0.12, 1.0, wood], [-1.3, 1.2, 0.6, 0.1, 2.4, 0.1, wood], [1.3, 1.2, 0.6, 0.1, 2.4, 0.1, wood], [-1.3, 1.3, -0.6, 0.1, 2.6, 0.1, wood], [1.3, 1.3, -0.6, 0.1, 2.6, 0.1, wood], [0, 0.3, 0.46, 2.6, 0.6, 0.06, wood]]: _hold("cube", b[6], at * Transform3D(Basis.from_scale(Vector3(b[3], b[4], b[5])), Vector3(b[0], b[1] + (0.4 if b[4] < 0.2 else 0.0), b[2])))
	for k in 6: _hold("cube", cloth if k % 2 else pale, at * Transform3D(Basis(Vector3.RIGHT, 0.22) * Basis.from_scale(Vector3(0.5, 0.05, 1.9)), Vector3(-1.25 + 0.5 * k, 2.6, 0.1)))
	for k in 8: _hold("cube", _c(["e8483c", "f0a030", "70b040", "f0d060"][(k + i) % 4], shade), at * Transform3D(Basis(Vector3.UP, k) * Basis.from_scale(Vector3(0.4, 0.26, 0.4)), Vector3(-1.05 + 0.3 * k, 1.08, 0.12 * (k % 2))))

func _wall() -> void:
	var n := 44
	for i in n:
		var a := i * TAU / n; var x := sin(a) * WALL_R; var z := cos(a) * WALL_R
		if i == 0: continue
		if beck(x, z) < 5.5: continue
		if i == 1 or i == n - 1: x += 0.6 * signf(x)
		put("townwall", Vector3(x, ground(x, z), z), a, 1.0, {}, null, [], Vector3(1.03, 1.0, 1.0))
		if i % 4 == 2: put("walltower", Vector3(sin(a + PI / n) * WALL_R, ground(x, z), cos(a + PI / n) * WALL_R), a)
	put("towngate", Vector3(0, 0, WALL_R), 0.0)

func _fields() -> void:
	for w in [[-98, 58, 0.7, 1.5], [104, 78, -0.6, 1.4], [-128, 6, 1.1, 1.6], [56, 128, -0.3, 1.3]]:
		var at := Vector3(w[0], ground(w[0], w[1]) - 0.3, w[1])
		put("windmill", at, w[2], w[3])
		var turn := Node3D.new(); turn.transform = Transform3D(Basis(Vector3.UP, w[2]) * Basis.from_scale(Vector3.ONE * w[3]), at + Basis(Vector3.UP, w[2]) * Vector3(0, 14.5, 4.4) * w[3]); add_child(turn)
		var blades := Node3D.new(); turn.add_child(blades); put("sails", Vector3.ZERO, 0.0, 1.0, {}, blades); sails.append(blades)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	for i in 260:
		var a := rng.randf() * TAU; var r := rng.randf_range(WALL_R + 18.0, 230.0); var x := sin(a) * r; var z := cos(a) * r
		if beck(x, z) < 7.0 or absf(x) < 8.0 and z > 0.0: continue
		_on("oak", x, z, i, rng.randf_range(0.9, 1.7), {"_leaf": _c(["7cb84c", "68a848", "a8c050", "f0b048"][i % 4], Color(0.46, 0.54, 0.66)), "_wood": _c("8a5a40", WOOD)})

func _up(p: Vector3) -> Vector3: return KEEP + Vector3(p.x * BIG, p.y * (BIG if p.y > 0.0 else DEEP), p.z * BIG)      # a place of the castle in the world
func _castle() -> void:
	var at := Transform3D(Basis.from_scale(Vector3.ONE * BIG), KEEP)
	_hold_all("castle", at)
	_hold_all("throne", at)
	_hold_all("rock", Transform3D(Basis.from_scale(Vector3(BIG, DEEP, BIG)), KEEP))
	for f in [[0, 222, -26, 26.0, 10.0, "ffb83c"], [10.5, 64, 51, 14.0, 5.5, "c0284c"], [-10.5, 64, 51, 14.0, 5.5, "c0284c"], [21, 157, -21, 16.0, 6.4, "c0284c"], [-21, 141, -21, 16.0, 6.4, "c0284c"], [11, 125, 9, 12.0, 5.0, "ffb83c"], [-11, 125, 9, 12.0, 5.0, "ffb83c"]]:      # flags
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var p := _up(Vector3(f[0], f[1], f[2]))
		for v in [[0, 0, 0], [0, 1, 0], [1, 0.5, 1]]: st.set_normal(Vector3(0, 0, 1)); st.set_uv(Vector2(v[1], v[2])); st.add_vertex(p + Vector3(v[0] * f[3], v[1] * f[4], 0))
		_mesh(st, _c(f[5], Color(0.70, 0.60, 0.80), {"cloth": 2.0}))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for f in [[0.415, 7.0, -1.0], [-0.95, 7.0, 0.0], [1.25, 6.0, 0.0]]:      # moats that run over the edge
		var line := []; var out := Vector3(sin(f[0]), 0, cos(f[0])); var side := Vector3(out.z, 0, -out.x); var foot := _up(out * 63.5)
		for i in 7: line.append(foot + side * (i - 3.0) * f[1] / 3.0 + Vector3(0, 0.5, 0))
		if f[2] < 0.0: var mid := Vector3(BECK[0].x, foot.y, BECK[0].y); out = mid - foot; out.y = 0.0; _fall(line, out, 1.0, -1.0)
		else: _fall(line, out, 3.0, 2.0)
	for i in 13:                                             # roots of the great tree still hold the rock
		var a := i * 2.399 + 0.5; var r := 24.0 + 30.0 * fmod(i * 0.618, 1.0); var y := -12.0 - 30.0 * (1.0 - pow(r / 64.0, 1.6)); var o := Vector3(sin(a), 0, cos(a)); var s := Vector3(o.z, 0, -o.x)
		_root([_up(o * (r + 9.0) + Vector3(0, y + 14.0, 0)), _up(o * (r + 5.0) + Vector3(0, y + 2.0, 0)), _up(o * (r - 3.0) + s * 5.0 + Vector3(0, y - 7.0, 0)), _up(o * (r - 2.0) + s * 2.0 + Vector3(0, y - 15.0, 0)), _up(o * (r - 7.0) - s * 4.0 + Vector3(0, y - 21.0 - i % 5, 0))], 2.6, 0.12)
	var eye := Vector3(0, 56, -28); var aim := (Vector3(SPOT.x, 0, SPOT.y) - eye).normalized(); var turn := Basis(Vector3.RIGHT, atan2(-aim.z, -aim.y))      # the window that lets the light down
	_hold_all("lens", Transform3D(turn, eye))
	var beam := MeshInstance3D.new()
	beam.mesh = CylinderMesh.new()
	beam.mesh.top_radius = 8.4; beam.mesh.bottom_radius = 14.0; beam.mesh.height = eye.distance_to(Vector3(SPOT.x, 0, SPOT.y)); beam.mesh.radial_segments = 40; beam.mesh.cap_top = false; beam.mesh.cap_bottom = false
	beam.transform = Transform3D(turn, eye + aim * beam.mesh.height / 2.0)
	beam.material_override = Looks.shader("ist_beam.gdshader", {"tint": Color("ffd070")})
	add_child(beam)

## What stands in the castle's courts, in the castle's own metres (`_up`). People keep their size there.
func _wards() -> void:
	lift = Node3D.new(); lift.position = Vector3(0, 0.9, KEEP.z + 70.4 * BIG); add_child(lift); put("lift", Vector3.ZERO, PI, 1.0, {}, lift)
	for s in [-1.0, 1.0]: _beam(_up(Vector3(s * 0.75, 13, 70.4)), Vector3(s * 0.4, 8.0, lift.position.z), 0.10, "c89a50")      # the ropes
	var cool := Color(0.60, 0.54, 0.84); var lamp := {"": _c("ffb83c", Color(0.92, 0.70, 0.56)), "_glow": _glow("ffc870", 1.5)}
	for s in [-1.0, 1.0]:
		for i in 6: put("lamp3", _up(Vector3(s * 5.6, 0.45, 47.0 - i * 2.6)), 0.0, 1.5, lamp) if i < 3 else null
		for i in 9:                                              # dark cypresses and lamps along the outer court
			var a := 0.34 + i * 0.13; put("oak", _up(Vector3(s * sin(a) * 47.2, 0.4, -5.0 + cos(a) * 47.2)), i, 1.7, {"_leaf": _c("4c5a8c" if i % 2 else "7a4c84", cool), "_wood": _c("4a3a50", cool)}) if i < 7 else null
		for i in 7: var a := 0.30 + i * 0.16; put("lamp3", _up(Vector3(s * sin(a) * 31.6, 17.0, -10.0 + cos(a) * 31.6)), a * s, 1.5, lamp); put("oak", _up(Vector3(s * sin(a + 0.08) * 33.4, 16.9, -10.0 + cos(a + 0.08) * 33.4)), i, 1.25, {"_leaf": _c("7a4c84" if i % 2 else "a04c6c", cool), "_wood": _c("4a3a50", cool)})
		for i in 3: put("lamp3", _up(Vector3(s * (5.4 + i * 3.2), 36.0, 13.2 - i * 1.0)), 0.0, 1.7, lamp)
	put("fountain", _up(Vector3(0, 17.0, 23.6)), 0.0, 2.2, {"": _c("8a80a4", cool), "_water": _glow("ffc870", 1.1)})
	for l in [[0, 8, 40, 60, 0.7], [0, 24, 23, 60, 0.7], [0, 42, 13, 50, 0.9], [0, 45, 2, 62, 1.0], [0, 45, -12, 62, 1.1]]: _light(_up(Vector3(l[0], l[1], l[2])), l[3], l[4], "ffb060")

func _chain(from: Vector3, to: Vector3, sag: float, size := 1.25) -> void:
	var n := roundi(from.distance_to(to) / (4.75 * size)); var at := func(t: float) -> Vector3: return from.lerp(to, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in n:
		var a: Vector3 = at.call(float(i) / n); var b: Vector3 = at.call((i + 1.0) / n); var y := (b - a).normalized(); var x := y.cross(Vector3.FORWARD).normalized()
		_hold("chain", look["chain"], Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.UP, PI / 2 * (i % 2)) * Basis.from_scale(Vector3.ONE * size), (a + b) / 2.0))
func _chains() -> void:
	put("stake", Vector3(46, 0, 44), 0.0)
	_chain(_up(Vector3(43, -8, 42)), Vector3(46, 16, 44), 1.0)
	for s in [-1.0, 1.0]: put("stake", Vector3(s * 112, ground(s * 112, -46), -46), 0.0, 1.2); _chain(_up(Vector3(s * 56, -8, 12)), Vector3(s * 112, ground(s * 112, -46) + 19, -46), 1.5)
	var spots := [[Vector3(HOLE.x + 2.0, 19.0, HOLE.z - 2.0), 0.72, Vector3(0.10, 0.3, -0.16), "ab"], [Vector3(-60, 40.0, 14), 0.60, Vector3(-0.16, 1.2, 0.20), "c"], [Vector3(-33, 50.0, 34), 0.46, Vector3(0.24, 2.0, 0.15), "e"]]      # what the fourth chain tore out
	for i in spots.size():
		var s: Array = spots[i]; var node := Node3D.new(); node.set_meta("aloft", true)
		node.position = s[0]; node.rotation = s[2]
		add_child(node)
		put("clod", Vector3.ZERO, 0.0, s[1], {}, node)
		for k in String(s[3]).length(): _home(s[3][k], Vector3(-4.4 + 8.4 * k if s[3].length() > 1 else 0.0, 0, 0.5), 0.0, i * 3 + k, node)
		put("oak", Vector3(0.4 if i == 0 else 3.6, 0, -5.0 * s[1]), i, 0.8, {}, node)
		for m in node.find_children("*", "MeshInstance3D", true, false): m.layers = 1 if i else 2
		moving.append([node, node.position.y, i * 2.0])
	_chain(_up(Vector3(-46, -8, 38)), spots[0][0] + Vector3(-1, 9.0, -3), 0.5)
	for i in 22: var a := i * 2.399; var r := 5.0 + 0.5 * i; put("clod", Vector3(HOLE.x + sin(a) * r, 5.0 + fmod(i * 7.3, 30.0), HOLE.z + cos(a) * r), a, 0.05 + 0.03 * (i % 3))
