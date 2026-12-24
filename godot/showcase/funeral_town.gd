extends "res://showcase/townkit.gd"
## The impossible city (Keter, the Crown), a design: a grey temple 450 m long and 136 m high inside, where the old world lies in state. Its towers lie on a bier under one sheet, its cars and buses have turned to stone, its street lamps burn as candles.
## Behind the bier the Crown hangs, broken in ten, round an empty circle of light: the source nobody can know. What the mourners let go of rises towards it.
## You come from +Z, up the steps and through the door (z = 100). The road down the middle (31 m wide) ends on the dry floor before the bier (SQUARE), which is open for a fight. Stairs in the aisles lead up to two rows of galleries (y = 26.4 and 54.4).

const BAYS := 12                                       # of 36 m each, from z = 90 down
const FIRST := 90.0
const BAY := 36.0
const BIER := Vector3(0, 0, -258)
const SQUARE := Vector3(0, 0, -192)
const SOURCE := Vector3(0, 94, -336)
var shade := Color(0.62, 0.63, 0.74)
var rising := []                                       # what is on its way to the light: node, turn, speed

func _ready() -> void:
	_air()
	_load(["funeral", "salvador", "railtown", "props", "things"])
	_looks()
	_land()
	_temple()
	_outside()
	_funeral()
	_mourners()
	_chapels()
	_rise()
	_ash()
	_draw_herd()
	for m in get_children():                           # only what stands on the floor throws a shadow
		if m is MultiMeshInstance3D and not String(m.get_meta("what")).get_slice("_", 0) in ["mourner", "oldcar", "oldbus", "votive", "vigil", "crate", "barrel", "post"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for r in rising: r[0].rotation = r[1] + Vector3(0.10, 0.16, 0.07) * clock * r[2]; r[0].position.y = r[3] + 1.6 * sin(clock * 0.3 + r[2] * 9.0)
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("fun_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("c3c5cc")
	env.fog_depth_begin = 50.0
	env.fog_depth_end = 620.0
	env.fog_density = 0.90
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, 38, 0)
	sun.light_color = Color("e8ebf4")
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _stone(tint: String, blocks := 1.0, more := {}) -> Material:
	var key := ["stone", tint, blocks, more]
	if not mixed.has(key):
		var p := {"tint": Color(tint), "blocks": blocks}; p.merge(more)
		mixed[key] = Looks.shader("fun_stone.gdshader", p)
	return mixed[key]
func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var flame := _glow("ffb45c", 1.5)
	for k: String in ["pillar", "ribs", "bay", "stair", "front", "buttress", "bier"]: look.merge({k: _stone("888b98"), k + "_trim": _stone("a3a6b1"), k + "_dark": _stone("393b46"), k + "_pale": _glow("dfe3ec", 1.0)}, true)
	for k: String in ["oldcar", "oldbus", "votive", "bell", "clock", "highrise_a", "highrise_b"]: look.merge({k: _stone("7d808c", 0.0), k + "_trim": _stone("aeb1ba", 0.0), k + "_dark": _stone("555763", 0.0), k + "_pale": _stone("c8cad0", 0.0), k + "_glow": flame}, true)
	for k: String in ["mourner_a", "mourner_b"]: look.merge({k: _stone("8e919d", 0.0), k + "_pale": _stone("dcdad4", 0.0)}, true)
	look["shroud"] = _stone("c6c8d0", 0.0, {"veil": 1.0})
	for i in 10: look.merge({"shard%d" % i: _stone("4a4c58", 0.0), "shard%d_trim" % i: _stone("666975", 0.0), "shard%d_dark" % i: _stone("34363f", 0.0)}, true)
	look.merge({"vigil": _c("8a7f86", shade, {"cloth": 0.05}), "vigil_trim": _c("6b6468", shade), "vigil_dark": _c("4e4a55", shade), "vigil_pale": _c("d8d2c8", shade), "vigil_glow": _glow("ffb45c", 1.5), "sign": _c("6b6468", shade), "sign_paw": _glow("ffc070", 1.2), "post": _c("5c5860", shade), "crate": _c("77727a", shade), "barrel": _c("6c6870", shade), "hoops": _c("50505a", shade), "beam": _stone("6c6f7c", 0.0)}, true)

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		for j in 20:
			for k in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var z: float = -760.0 + 60.0 * (j + k[1]); st.set_normal(Vector3.UP); st.add_vertex(Vector3(-600.0 + 60.0 * (i + k[0]), 0.0, z))
	_mesh(st, Looks.shader("fun_floor.gdshader"))

func _temple() -> void:
	for i in BAYS + 1:
		var z := FIRST - i * BAY
		for s: float in [-1.0, 1.0]:
			var turn := -s * PI / 2; put("pillar", Vector3(s * 40, 0, z), turn); placed.append([s * 40, z, 0.0, 7.0, 7.0, 0.0])
			if absf(z - BIER.z) > 50.0 or i == BAYS: put("ribs", Vector3(s * 40, 0, z), turn)
			if i < BAYS: put("bay", Vector3(s * 40, 0, z - BAY / 2), turn)
			put("buttress", Vector3(s * 84, 0, z), -turn)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rows := 20      # the vault between the ribs
	var at := func(t: float) -> Vector2: var u := minf(t, 2.0 - t); return Vector2((40.0 - 40.0 * (1.0 - cos(u * PI / 2))) * (-1.0 if t < 1.0 else 1.0), 100.0 + 37.0 * pow(sin(u * PI / 2), 0.9))
	var long := FIRST + 10.0; var back := FIRST - BAYS * BAY
	for i in rows:
		var a: Vector2 = at.call(i * 2.0 / rows); var b: Vector2 = at.call((i + 1) * 2.0 / rows); var n := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		for v in [[a, long], [b, long], [a, back], [b, long], [b, back], [a, back]]: st.set_normal(n); st.add_vertex(Vector3(v[0].x, v[0].y, v[1]))
	_mesh(st, _stone("6e717e", 1.0, {"broken": 1.0, "hole": Vector3(0, 136, BIER.z + 8.0)})).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wall := SurfaceTool.new(); wall.begin(Mesh.PRIMITIVE_TRIANGLES); var z := SOURCE.z - 6.0      # the end wall, with the round opening
	for i in 48:
		var a := i * TAU / 48; var b := (i + 1) * TAU / 48; var c := Vector3(sin(a), cos(a), 0); var d := Vector3(sin(b), cos(b), 0); var o := Vector3(0, SOURCE.y, z)
		var e := c * _to_edge(c); var f := d * _to_edge(d)
		for v in [o + c * 40, o + d * 40, o + e, o + d * 40, o + f, o + e]: wall.set_normal(Vector3(0, 0, 1)); wall.add_vertex(v)
	_mesh(wall, _stone("7a7d89")); var q := QuadMesh.new(); q.size = Vector2(80.6, 80.6); var disc := MeshInstance3D.new(); disc.mesh = q; disc.material_override = Looks.shader("fun_light.gdshader"); disc.position = Vector3(0, SOURCE.y, z - 1.0); add_child(disc)
	for i in BAYS:                                             # stairs up to the first galleries, turn about
		if i % 4 == 1: put("stair", Vector3(-62, -1.6, FIRST - i * BAY - BAY / 2), PI / 2)
		if i % 4 == 3: put("stair", Vector3(62, -1.6, FIRST - i * BAY - BAY / 2), PI / 2)

func _to_edge(d: Vector3) -> float: return minf(84.0 / maxf(absf(d.x), 0.01), (62.0 if d.y > 0.0 else SOURCE.y + 1.0) / maxf(absf(d.y), 0.01))
func _shaft(a: Vector3, b: Vector3, wide: Vector3, power: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [[a - wide, 0, 0], [a + wide, 1, 0], [b - wide * 1.25, 0, 1], [a + wide, 1, 0], [b + wide * 1.25, 1, 1], [b - wide * 1.25, 0, 1]]: st.set_uv(Vector2(v[1], v[2])); st.set_normal(Vector3.UP); st.add_vertex(v[0])
	_mesh(st, _beam_mat(power)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _beam_mat(power: float) -> Material:
	if not mixed.has(["shaft", power]): mixed[["shaft", power]] = Looks.shader("fun_beam.gdshader", {"power": power})
	return mixed[["shaft", power]]

func _outside() -> void:
	put("front", Vector3(0, 0, FIRST + 12.0))
	for s: float in [-1.0, 1.0]:                               # those who came too late: the last queue, on the ash
		for i in 16:
			var z := 160.0 + i * 11.0 + 2.0 * sin(i * 2.1 + s); put("oldbus" if (i * 3 + int(s)) % 5 == 0 else "oldcar", Vector3(s * (11.0 + 1.6 * sin(i * 1.7)), -0.25, z), PI + 0.16 * sin(i * 3.1 + s), 1.25)
			if i % 2 == 0: _on("votive", s * 6.4, z + 5.0, PI if s > 0.0 else 0.0)
		for i in 7: put("mourner_a" if i % 2 else "mourner_b", Vector3(s * (27.0 + 5.0 * i), -0.6, 168.0 + 19.0 * i), PI - s * 0.25, 1.5 + 0.35 * i)
		put("mourner_b", Vector3(s * 62, -1, 146), PI * 0.0 - s * 0.35, 5.2)

func _funeral() -> void:
	put("bier", BIER); put("shroud", BIER + Vector3(0, 13.4, 0))
	for t in [["a", -39, 14, 0.06, -0.10], ["b", 36, 20, -0.04, 0.12], ["a", 47, -14, 0.0, 0.07], ["b", -49, -12, 0.08, -0.05]]: _toss("highrise_" + t[0], BIER + Vector3(t[1], 12, t[2]), Vector3(t[3], t[1] * -0.006, t[4]))      # the sheet slid off these
	placed.append([0.0, BIER.z, 0.0, 78.0, 60.0, 0.0])
	for i in 10:                                               # the Crown, in ten pieces that have drifted apart
		var a := (i + 0.5) * TAU / 10; var off := Vector3(sin(a), cos(a), 0) * (1.0 + 2.2 * ((i * 7) % 4)) + Vector3(0, 0, 5.0 * ((i * 3) % 4)); var lean := Vector3(0.10 * sin(i * 2.3), 0.16 * cos(i * 1.7), 0.10 * sin(i * 4.1))
		_hold_all("shard%d" % i, Transform3D(Basis.from_euler(lean) * Basis.from_scale(Vector3.ONE * 0.86), SOURCE + Vector3(0, 0, 14) + off))
	for i in 5: var x := -34.0 + 17.0 * i; _shaft(Vector3(x * 0.8, 150, BIER.z + 4.0 + 6.0 * (i % 2)), Vector3(x * 1.1 + 8.0, 6, BIER.z + 40.0 + 8.0 * (i % 3)), Vector3(8.5, 0, 0), 0.20)
	for s: float in [-1.0, 1.0]:
		for i in 9: _on("votive", s * (6.0 + i * 4.0), BIER.z + 66.0, PI / 2 * 3.0, 0.7)
	put("bell", Vector3(0, 134, -92), 0.0, 0.9); _beam(Vector3(0, 133, -92), Vector3(0, 139, -92), 1.4, "50525e")

func _mourners() -> void:
	for s: float in [-1.0, 1.0]:                               # the procession, on both sides of the road, all towards the bier
		for i in 13:
			var z := 66.0 - i * 18.0; var size := 1.15 + 0.12 * ((i * 5) % 3)
			_on("mourner_a" if (i + int(s)) % 2 else "mourner_b", s * 20.5, z, PI + s * 0.10, size); placed.append([s * 20.5, z, 0.0, 5.0, 5.0, 0.0]); _candle(Vector3(s * 20.5, 0, z), PI + s * 0.10, size)
			_on("votive", s * 13.6, z - 9.0, PI if s > 0.0 else 0.0, 0.85)
			if i % 3 == 1: _light(Vector3(s * 17.0, 8.5, z - 5.0), 24.0, 1.5, "ff9c48")
		for i in 2:                                            # four that reach the vault keep watch at the corners
			var at := Vector3(s * 33.0, 5, BIER.z + 47.0) if i == 0 else Vector3(s * 58.0, 6, BIER.z - 34.0); var size := 3.4 if i == 0 else 5.6; var turn := atan2(-at.x, BIER.z - at.z); put("mourner_b" if i else "mourner_a", at, turn, size); _candle(at, turn, size)
func _candle(at: Vector3, turn: float, size: float) -> void:
	if not parts.has("flame"): var b := SphereMesh.new(); b.radius = 0.36; b.height = 1.5; b.radial_segments = 8; b.rings = 5; parts["flame"] = b
	_hold("flame", _glow("ffb45c", 1.5), Transform3D(Basis.from_scale(Vector3.ONE * size), at + Basis(Vector3.UP, turn) * Vector3(0, 9.9, 3.8) * size))

## The aisles: in each bay lies one thing the old world was fond of.
func _chapels() -> void:
	for i in BAYS:
		var z := FIRST - i * BAY - BAY / 2
		for s: float in [-1.0, 1.0]:
			var k := (i * 2 + int(s > 0.0)) % 5; var x := s * 62.0; var stairs: bool = (i % 4 == 1 and s < 0.0) or (i % 4 == 3 and s > 0.0)
			for j in 6: _on("votive", s * 50.0, z - 13.0 + j * 5.2, PI if s < 0.0 else 0.0, 0.42 + 0.1 * ((j * 3) % 4))
			if i % 2 == 0: _light(Vector3(s * 52.0, 4.0, z), 26.0, 1.5, "ff9c48")
			if stairs: continue
			match k:
				0, 3: put("oldbus", Vector3(x, 1.2, z), 0.2 * s, 1.5); _box(Vector3(x - 5, 0, z - 11), Vector3(x + 5, 1.2, z + 11), look["bier"])
				1:
					for j in 7: _toss("clock", Vector3(x + 5.0 * sin(j * 2.4), 2.2 + 1.5 * (j % 3), z + 9.0 * cos(j * 1.9)), Vector3(-0.5 + 0.3 * sin(j), -s * PI / 2 + 0.6 * cos(j * 2.0), j), {}, 0.6 + 0.12 * (j % 4))
				2:
					for j in 9: _toss("oldcar", Vector3(x + 3.6 * (j % 3 - 1), 0.2 + 2.1 * (j / 3), z + 3.0 * sin(j * 1.3)), Vector3(0.12 * sin(j * 2.0), 0.3 * cos(j * 1.7), 0.14 * sin(j * 3.0)), {}, 1.35)
				4: _toss("bell", Vector3(x, 8.0, z), Vector3(0, s * 0.6, 1.25), {}, 0.42)
	put("sign", Vector3(-45.0, 4.2, 44.0), 1.1, 1.7, {"_moon": null}); put("post", Vector3(-45.6, 0, 43.4), 0.0, 1.3)          # here monsters are exchanged
	for i in 3: _on("vigil", [-54.0, -52.0, -70.0][i], [32.0, 20.5, 46.0][i], PI / 2 + [0.25, -0.2, 0.0][i], 1.3); _on("crate", -46.0 - 3.0 * i, 21.0, i, 1.2)

func _rise() -> void:
	for i in 30:
		var t := (i + 0.5) / 30.0; var a := i * 2.4; var wide := lerpf(38.0, 20.0, t); var at := (BIER + Vector3(0, 66, 44)).lerp(SOURCE + Vector3(0, 0, 6), t) + Vector3(cos(a) * wide, sin(a) * wide * 0.45 + 16.0 * sin(t * PI), 0)
		var node := Node3D.new(); node.position = at; add_child(node); put(["oldcar", "clock", "votive", "oldcar", "oldbus", "votive", "oldcar"][i % 7], Vector3.ZERO, 0.0, lerpf(1.9, 0.7, t), {}, node); rising.append([node, Vector3(sin(i * 1.3), a, cos(i * 2.1)) * 0.7, 0.6 + 0.1 * (i % 5), at.y])
		for m in node.get_children(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _ash() -> void:
	var b := QuadMesh.new(); b.size = Vector2(0.16, 0.16); parts["flake"] = b; var rng := RandomNumberGenerator.new(); rng.seed = 3; var mat := _c("eceef2", Color.WHITE)
	for i in 1500: _hold("flake", mat, Transform3D(Basis.from_euler(Vector3(rng.randf() * 0.8, rng.randf() * 0.8, rng.randf() * TAU)) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.5, 1.7)), Vector3(rng.randf_range(-38, 38), rng.randf_range(0.5, 60), rng.randf_range(-230, 240))))
