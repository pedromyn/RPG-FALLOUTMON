extends "res://showcase/waykit.gd"
## The way from Salvador to Istanbul, a design: one root of the great white flower has leapt over the sea to the other city, and you walk on its back. On this road every step is an hour and every metre a year:
## it begins at noon, green and full of flowers; at the top of the highest arch the root turns to stone in the middle of its bloom; behind that it is a medieval bridge at sunset, and the sky is torn where Istanbul lies.
## You walk along -Z, from START to END. The root dives into two islands: z = 90 (fishermen, alive) and z = -90 (an old inn, stone). Sea at y = 0.
## The road's middle and height at z are `line(z)`, its half width is WIDE. `set_hour` changes sky and light; `hour_at(z)` says which hour a place has.

const START := 230.0
const END := -230.0
const WIDE := 4.4
const THICK := 8.6
const TURN := 6.0             # where the root turns to stone
const LIFE := Vector2(4, 90)
const INN := Vector2(-6, -90)
const PAINT := ["f6c844", "f0705c", "4fb4c4", "f39ab0", "8ccf8a", "f7934a", "fbf0dc", "b48ad8"]
const DOORS := ["2f7f74", "8c3a48", "2f5f9c", "3f7a40", "6a3f7c", "b5542f"]
const PINKS := [["d8407c", "ff9ac4"], ["d85a30", "ffb24a"], ["8a48c8", "cf9aff"], ["c83440", "ff7a6a"]]
const DECK := 25.5            # how high the road of Istanbul's gate and viaduct lies above their foot
## Other roots of the same flower, which loop out of the sea: thickness, points (x, y, z).
const LOOPS := [[5.4, [-70, -12, 236], [-62, 34, 206], [-44, 66, 160], [-52, 58, 104], [-84, 20, 66], [-96, -14, 48]], [4.6, [64, -12, 190], [52, 30, 168], [30, 58, 134], [-8, 66, 110], [-46, 44, 74], [-60, -12, 56]], [6.4, [120, -14, 214], [104, 52, 168], [92, 84, 104], [100, 66, 40], [122, 16, 10], [130, -14, -4]],
	[3.4, [36, -10, 62], [40, 18, 50], [34, 40, 30], [22, 46, 8], [30, 32, -22], [44, 8, -40], [48, -10, -48]], [6.0, [-110, -14, 40], [-98, 44, 10], [-70, 78, -36], [-62, 72, -84], [-88, 30, -124], [-98, -14, -140]], [5.0, [84, -12, -44], [72, 36, -76], [44, 64, -112], [40, 52, -152], [66, 14, -184], [74, -12, -196]], [5.6, [-170, -14, 150], [-150, 60, 100], [-154, 90, 30], [-170, 50, -40], [-180, -14, -70]]]

var env: Environment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var sea: ShaderMaterial
var glints: Array = []

func line(z: float) -> Vector3:
	var y := 9.0
	if z > 90.0 and z < START: y += 20.0 * (0.5 - 0.5 * cos((z - 90.0) / 140.0 * TAU))
	elif absf(z) <= 90.0: y += 26.0 * (0.5 + 0.5 * cos(z / 90.0 * PI))
	elif z < -90.0 and z > END: y += 18.0 * (0.5 - 0.5 * cos((-90.0 - z) / 140.0 * TAU))
	return Vector3(15.0 * sin(z * 0.0262) * smoothstep(START + 20.0, 150.0, z) * smoothstep(END - 10.0, -160.0, z), y, z)
func hour_at(z: float) -> float: return clampf((190.0 - z) / 350.0, 0.0, 1.0)
func set_hour(h: float) -> void:
	sky.set_shader_parameter("hour", h)
	var late := smoothstep(0.25, 0.85, h)
	sun.rotation_degrees = Vector3(lerpf(-48.0, -24.0, late), lerpf(40.0, 62.0, late), 0)
	sun.light_color = Color("fff0d4").lerp(Color("ffb878"), late)
	env.fog_light_color = Color("c4e6e0").lerp(Color("d8a08c"), late)
	for k in {"clear": 0, "mid": 1, "deep": 2, "haze": 3}: var i: int = {"clear": 0, "mid": 1, "deep": 2, "haze": 3}[k]; sea.set_shader_parameter(k, Color(["72e6d6", "2cb0c4", "1c78a8", "cce6e6"][i]).lerp(Color(["f0b890", "9c6c8c", "5c4a7c", "e8b498"][i]), late))

func _ready() -> void:
	_air()
	_load(["things", "props", "railtown"])
	_borrow("sal", "salvador", ["salvador", "railtown", "seatown", "seatown_more", "props", "things", "towers"])
	_borrow("ist", "istanbul", ["eras", "istanbul", "salvador", "things", "seatown", "props"])
	look.merge({"beam": _c("8a5a40", WOOD), "chest": _c("b8784c", WOOD)}, true)
	look["sal:horn_leaf"] = _c("6cb84e", Color(0.62, 0.72, 0.70)); look["sal:horn_stem"] = _c("7cb850", Color(0.62, 0.72, 0.70)); look["sal:fern"] = _c("78c450", Color(0.60, 0.70, 0.70)); look["sal:banana_leaf"] = _c("90d058", Color(0.60, 0.70, 0.70))
	_way()
	_loops()
	_isles()
	_alive()
	_bloom()
	_old()
	_behind()
	_before()
	_drifting()
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D and m.has_meta("what") and String(m.get_meta("what")).get_slice("_", String(m.get_meta("what")).get_slice_count("_") - 1) in ["glass", "trim", "door", "iron", "gold", "ivy", "bloom", "leaf2", "ridge", "wood", "in", "glow", "throat"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_hour(0.0)

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving: b[0].position.y = b[1] + 0.12 * sin(clock * 0.9 + b[2]); b[0].rotation.z = 0.035 * sin(clock * 0.7 + b[2])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky = Looks.shader("root_sky.gdshader", {"bow": 0.6})
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.40
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 120.0
	env.fog_depth_end = 620.0
	env.fog_density = 0.62
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)
	var m := MeshInstance3D.new(); m.mesh = PlaneMesh.new(); m.mesh.size = Vector2(4000, 4000); sea = Looks.shader("sea.gdshader"); m.material_override = sea; add_child(m)
	var bed := MeshInstance3D.new(); bed.mesh = m.mesh; bed.position.y = -9.0; bed.material_override = _c("2c6c88", Color(0.5, 0.5, 0.7)); add_child(bed)

## The root itself, with a flat back to walk on.
func _way() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var sides := 28; var rows := 240; var flat := 0.42
	for i in rows + 1:
		var z := lerpf(START + 26.0, END - 6.0, float(i) / rows); var a0 := ahead(z); var s := side(z); var up := s.cross(a0).normalized(); var r := THICK * (1.0 + 0.10 * sin(z * 0.11) + 0.05 * sin(z * 0.31)); var mid := line(z) - up * r * flat
		for j in sides + 1:
			var a := (j - sides / 2.0) * TAU / sides; var y := cos(a); var out := s * sin(a) + up * y; var lump := 1.0 + 0.05 * sin(a * 5.0 + z * 0.09) * smoothstep(0.35, -0.1, y); var p := mid + (s * sin(a) * 1.12 + up * minf(y, flat)) * r * lump
			if y > flat - 0.12: p += up * 0.55 * smoothstep(0.80, 0.98, absf(sin(a)))                                        # a low rim on both sides
			st.set_normal(up if y > flat + 0.06 else out); st.set_uv(Vector2((p - mid).dot(s) if y > flat else a * r, -z)); st.add_vertex(p)
	for i in rows:
		for j in sides:
			var a := i * (sides + 1) + j
			for k in [a, a + sides + 1, a + 1, a + 1, a + sides + 1, a + sides + 2]: st.add_index(k)
	_mesh(st, Looks.shader("root_way.gdshader", {"turn": TURN, "road": WIDE}))

func _loops() -> void:
	for i in LOOPS.size():
		var pts := []
		for k in range(1, LOOPS[i].size()): var p: Array = LOOPS[i][k]; pts.append(Vector3(p[0], p[1], p[2]))
		var thick: float = LOOPS[i][0]
		_tube(pts, func(t: float) -> float: return thick * (0.75 + 0.45 * sin(t * PI)), Looks.shader("root_way.gdshader", {"turn": TURN + 6.0 * sin(i * 2.0), "hue": 0.12 * (i % 3)}))
		for k in range(1, pts.size() - 1):                       # flowers and houses that the loops have carried off
			var p: Vector3 = pts[k]; var c: Array = PINKS[(i + k) % 4]; var living := p.z > TURN
			if (i + k) % 3 == 0:
				var lean := Vector3(0.12 * sin(k * 3.0), k * 1.9 + i, 0.16 * sin(i + k))
				if living: _all("sal:casa_" + "abcdf"[(i + k) % 5], Transform3D(Basis.from_euler(lean), p + Vector3(0, thick * 0.95, 0)), {"": _c(PAINT[(i * 3 + k) % 8], WALL), "_door": _c(DOORS[k % 6], WALL)})
				else: _all("ist:med_" + "abc"[(i + k) % 3], Transform3D(Basis.from_euler(lean), p + Vector3(0, thick * 0.95 - 2.9, 0)), {"": _c("f0d8b0", WALL)})
			elif living: for n in 3: var a := n * 2.1 + i; _all("sal:horn", Transform3D(Basis.from_euler(Vector3(0.5 * sin(a), a, 0.6 * cos(a))).scaled(Vector3.ONE * (3.0 + n)), p + Vector3(cos(a) * thick * 0.5, thick * 0.7, sin(a) * thick * 0.5)), {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})

func _height(mid: Vector2, reach: float, high: float) -> Callable:
	return func(x: float, z: float) -> float:
		var d := Vector2(x, z).distance_to(mid) / reach; var y := high * smoothstep(1.0, 0.45, d) - 7.0 * smoothstep(0.80, 1.02, d) + 1.1 * sin(x * 0.16) * sin(z * 0.19) * smoothstep(0.9, 0.5, d)
		var off := absf(x - line(z).x); return lerpf(minf(line(z).y - 0.35, high + 1.0), y, smoothstep(THICK - 1.0, THICK + 6.0, off)) if d < 0.8 else y
func _isles() -> void:
	_isle(LIFE, 54.0, _height(LIFE, 54.0, 8.2), Looks.shader("sal_ground.gdshader"))
	_isle(INN, 56.0, _height(INN, 56.0, 8.2), Looks.shader("sal_ground.gdshader", {"green": Vector3(1.12, 0.92, 0.72), "rock_dark": Vector3(0.46, 0.38, 0.42), "rock_light": Vector3(0.66, 0.56, 0.54)}))
	var land := _height(LIFE, 54.0, 8.2); var old := _height(INN, 56.0, 8.2); var rng := RandomNumberGenerator.new(); rng.seed = 5
	for h in [["b", -20, 104, 1.2, 0], ["c", -22, 92, 1.57, 1], ["f", -19, 80, 1.9, 2], ["d", 27, 100, -1.5, 3], ["a", 27, 88, -1.6, 5], ["b", 25, 76, -1.9, 4]]:
		var y: float = land.call(h[1], h[2]); put("sal:casa_" + h[0], Vector3(h[1], y - 0.3, h[2]), h[3], 1.0, {"": _c(PAINT[h[4]], WALL), "_door": _c(DOORS[h[4]], WALL)})
	for i in 90:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 44.0; var x := LIFE.x + r * cos(a); var z := LIFE.y + r * sin(a)
		if absf(x - line(z).x) < THICK + 4.0 or absf(x - 2.0) < 30.0 and absf(z - 90.0) < 18.0: continue
		var y: float = land.call(x, z); var s := rng.randf_range(0.9, 1.5); var c: Array = PINKS[i % 4]
		match i % 6:
			0, 1: put("sal:horn", Vector3(x, y, z), a, s * 3.4, {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})
			2: put("sal:palm", Vector3(x, y, z), a, s * 1.3)
			3: put("sal:banana", Vector3(x, y, z), a, s * 1.3)
			_: put("sal:jungle", Vector3(x, y, z), a, s); put("sal:jungle_leaf", Vector3(x, y, z), a, s, {"": _c(["3f9448", "58ac4a", "2f8456", "7cbc4a"][i / 6 % 4], LEAF)})
	for p in [[-13.5, 97, 1.5], [15.5, 84, -1.5]]: put("sal:stall", Vector3(p[0], land.call(p[0], p[1]), p[1]), p[2], 1.25)
	put("sal:sign", Vector3(16.4, land.call(16.4, 87.6) + 3.4, 87.6), -1.0, 2.2, {"_moon": null}); _beam(Vector3(16.4, land.call(16.4, 87.6) - 1.0, 86.9), Vector3(16.4, land.call(16.4, 87.6) + 3.7, 86.9), 0.22)
	_string(Vector3(-17.0, 17.0, 100), Vector3(24.0, 17.6, 98), false, 1.6); _string(Vector3(-19.0, 15.4, 90), Vector3(24.0, 14.6, 90), true, 1.3); _string(Vector3(-16.5, 18.2, 82), Vector3(22.0, 17.4, 78), false, 1.6)
	for b in [[66, 78, 0.6, "f04e4a", "fff4dc"], [-58, 116, -0.5, "2f8fb8", "ffc24a"], [70, 122, 2.2, "f2b640", "f6705c"], [-64, 60, 1.4, "3f9a6a", "fff4dc"]]:
		var n := Node3D.new(); n.position = Vector3(b[0], 0.0, b[1]); n.rotation.y = b[2]; add_child(n); put("sal:saveiro", Vector3.ZERO, 0, 1.6, {"": _c(b[3], WALL), "_sail": _c(b[4], Color(0.74, 0.68, 0.84))}, n); moving.append([n, 0.0, b[0] * 1.0])
	for h in [["a", -23, -78, 1.3], ["c", -25, -89, 1.57], ["c", -24, -101, 1.8], ["c", 14, -77, -1.3], ["a", 16, -103, -1.9]]: put("ist:med_" + h[0], Vector3(h[1], old.call(h[1], h[2]) - 3.4, h[2]), h[3], 1.0, {"": _c("f0d8b0", WALL)})
	put("ist:med_church", Vector3(24, old.call(24, -90) - 1.0, -90), -PI / 2, 0.75); put("ist:med_tower", Vector3(-38, 3, -108), 0.4, 0.8)
	for p in [[-15.5, -84, 1.5], [-15.0, -95, 1.6]]: put("ist:stall", Vector3(p[0], old.call(p[0], p[1]), p[1]), p[2], 1.25)
	for i in 60:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 46.0; var x := INN.x + r * cos(a); var z := INN.y + r * sin(a)
		if absf(x - line(z).x) < THICK + 4.0 or absf(x) < 34.0 and absf(z + 90.0) < 20.0: continue
		var y: float = old.call(x, z); put("sal:jungle", Vector3(x, y, z), a, 1.1); put("sal:jungle_leaf", Vector3(x, y, z), a, 1.2, {"": _c(["d88a34", "c8643a", "b8983c", "8c8a3c"][i % 4], Color(0.60, 0.46, 0.60))})

## What grows along the living half.
func _alive() -> void:
	for i in 46:
		var z := 226.0 - i * 4.6
		if z < TURN + 8.0: break
		var s := -1.0 if i % 2 else 1.0; var c: Array = PINKS[(i * 7 / 3) % 4]; var big := 1.3 + 2.4 * absf(sin(i * 1.7))
		if absf(z - 90.0) > 26.0 and z > 62.0: _by("sal:horn", z, s * (7.2 + 0.4 * sin(i)), s * 0.9, big, {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))}, -0.2)
		_by(["sal:fern", "sal:bush", "sal:banana"][i % 3], z + 1.6, -s * (6.6 + 0.6 * sin(i * 2.0)), i, 0.7 + 0.3 * absf(sin(i * 2.3)))
		if i % 4 == 1: _by("sal:lamp3", z, -s * 5.4, PI / 2, 1.0)
	for i in 9:                                                 # young shoots that curl over the road
		var z := 206.0 - i * 21.0
		if absf(z - 90.0) < 20.0 or z < 64.0: continue
		var s := -1.0 if i % 2 else 1.0; var pts := [by(z + 3, s * 8.4, -4.0), by(z + 1, s * 9.4, 4.0), by(z, s * 6.6, 10.5), by(z - 1, 0.0, 13.0 + i % 3), by(z - 2, -s * 5.0, 10.0), by(z - 1.4, -s * 4.0, 7.6), by(z - 1.0, -s * 1.8, 8.4)]
		_tube(pts, func(t: float) -> float: return lerpf(1.25, 0.22, t), Looks.shader("root_way.gdshader", {"turn": -500.0}), 9, 6)
		for k in 3: var p: Vector3 = (pts[2 + k] as Vector3); var c: Array = PINKS[(i + k) % 4]; _all("sal:horn", Transform3D(Basis.from_euler(Vector3(PI * 0.8, k * 1.7 + i, 0.3)).scaled(Vector3.ONE * 1.1), p), {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})

## The flower at the highest place. It was opening when the years caught up with it: its left half blooms, its right half is stone. You walk under it.
func _bloom() -> void:
	var foot := by(TURN - 8.0, 8.0, -4.0); var heart := by(TURN - 6.0, 1.0, 36.0)
	_tube([foot, by(TURN - 14.0, 17.0, 9.0), by(TURN - 20.0, 17.0, 24.0), by(TURN - 15.0, 8.0, 35.0), heart], func(t: float) -> float: return lerpf(4.4, 2.8, t), Looks.shader("root_way.gdshader", {"turn": TURN - 10.0}), 14, 8)
	var tilt := Basis.from_euler(Vector3(1.62, -0.05, 0.0)); var at := Transform3D(tilt.scaled(Vector3.ONE * 1.15), heart + tilt.y * 5.0)
	var rock := Looks.shader("root_way.gdshader", {"turn": 900.0});
	for n in ["bloom_heart", "bloom_thread", "bloom_glow", "bloom_cup"]: _hold("sal:" + n, look["sal:" + n], at)
	for ring in [["petal1", 9, 0.35, 30.0, 0.5], ["petal2", 8, 0.0, 25.0, 0.35], ["petal3", 6, 0.1, 17.0, 0.2]]:
		var mat := Looks.shader("sal_bloom.gdshader", {"reach": ring[3], "sway": ring[4]})
		for i: int in ring[1]:
			var a: float = ring[2] + i * TAU / ring[1]; var place := at * Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 4.0, -0.6 + 0.35 * (i % 2), cos(a) * 4.0)); var dead := (tilt * Vector3(sin(a), 0, cos(a))).x > 0.05
			if dead and (i * 5 + ring[1]) % 7 == 0: continue                      # a few stone petals have fallen
			var m := MeshInstance3D.new(); m.mesh = parts["sal:" + ring[0]]; m.material_override = rock if dead else mat; m.transform = place; add_child(m)
	for p in [[-12.0, -3.2, 0.5, 0.42], [-41.0, 4.0, -0.3, 0.36]]:                    # and lie across the rim of the road
		var m := MeshInstance3D.new(); m.mesh = parts["sal:petal3"]; m.material_override = rock; m.transform = Transform3D(Basis.from_euler(Vector3(0.4, p[2] * 3.0, 0.9)).scaled(Vector3.ONE * p[3] * 0.8), by(p[0], 8.4 * signf(p[1]), 0.3)); add_child(m)

## The road of stone: battlements, torches, gate towers, ribs of the dead shoots.
func _old() -> void:
	var stone := _c("c4ac90", Color(0.62, 0.50, 0.62)); var dark := _c("8c7870", Color(0.58, 0.48, 0.62))
	for i in 100:
		var z := -20.0 - i * 2.05
		if z < END + 4.0: break
		if absf(z + 90.0) < 24.0: continue
		for s: float in [-1.0, 1.0]:
			if sin(i * 0.7 + s * 2.0) * sin(i * 0.31) > 0.62: continue                 # gaps where it has crumbled
			var b := Basis(side(z), Vector3.UP, -ahead(z)); _hold_cube(b, by(z, s * 6.4, 0.55), Vector3(0.75, 1.3, 2.08), stone)
			if i % 2 == 0: _hold_cube(b, by(z, s * 6.4, 1.55), Vector3(0.75, 0.95, 1.15), stone)
		if i % 9 == 4:
			for s: float in [-1.0, 1.0]:
				_beam(by(z, s * 5.5, 0.2), by(z, s * 5.5, 3.2), 0.2, "4c4048"); _hold_cube(Basis(), by(z, s * 5.5, 3.3), Vector3(0.6, 0.35, 0.6), dark); _hold("sal:lamp3_glow", _glow("ffb050", 1.5), Transform3D(Basis().scaled(Vector3(0.28, 0.9, 0.9)), by(z, s * 5.5, 0.15)))
			_light(by(z, 0.0, 3.0), 15.0, 0.55, "ffb060")
	for z: float in [-46.0, -128.0, -196.0]:
		for s: float in [-1.0, 1.0]: put("ist:med_tower", by(z, s * 12.4, -4.0), turn(z), 0.72)
		var b := Basis(side(z), Vector3.UP, -ahead(z)); _hold_cube(b, by(z, 0, 13.6), Vector3(18.0, 3.2, 3.4), stone)
		for k in 7: _hold_cube(b, by(z, -7.5 + k * 2.5, 15.8), Vector3(1.4, 1.3, 3.4), stone)
		for k in 3: var m := _c(["a83c3c", "3c5c8c", "a83c3c"][k], Color(0.60, 0.46, 0.62)); _hold_cube(b * Basis(Vector3.RIGHT, 0.04), by(z + 1.9, -4.4 + k * 4.4, 9.6), Vector3(1.9, 6.0, 0.10), m)
	for i in 5:                                                 # shoots that died standing: they have become ribs of a vault
		var z := -18.0 - i * 5.0; var pts := []
		for k in 9: var a := lerpf(-0.25, PI + 0.25, k / 8.0); pts.append(by(z, cos(a) * 9.4, 1.0 + sin(a) * 13.5))
		_tube(pts, func(t: float) -> float: return 0.75 + 0.35 * cos(t * TAU), Looks.shader("root_way.gdshader", {"turn": 900.0}), 8, 3)

func _hold_cube(turned: Basis, at: Vector3, size: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, Transform3D(turned * Basis.from_scale(size), at))

## Salvador, seen from the road.
func _behind() -> void:
	var mid := Vector2(0, 400); var rng := RandomNumberGenerator.new(); rng.seed = 8
	var hill := func(x: float, z: float) -> float: var d := Vector2(x * 0.62, z - 400.0).length() / 128.0; return 62.0 * smoothstep(1.0, 0.1, d) + 5.0 * sin(x * 0.05) * sin(z * 0.06) * smoothstep(1.0, 0.6, d) - 6.0 * smoothstep(0.86, 1.0, d) + 3.0 * smoothstep(1.0, 0.86, d)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 60
	for i in n + 1: for j in n + 1: var x := lerpf(-220, 220, float(j) / n); var z := lerpf(268, 540, float(i) / n); st.set_color(Color(0, 0, 0, 0)); st.add_vertex(Vector3(x, hill.call(x, z), z))
	for i in n: for j in n: var a := i * (n + 1) + j; for k in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]: st.add_index(k)
	st.generate_normals(); _mesh(st, Looks.shader("sal_ground.gdshader"))
	for i in 420:
		var x := rng.randf_range(-190, 190); var z := rng.randf_range(276, 420); var y: float = hill.call(x, z)
		if y < 1.5 or Vector2(x, z - 392.0).length() < 14.0: continue
		var s := rng.randf_range(0.9, 1.4); var c: Array = PINKS[i % 4]
		if absf(x) < 74.0 and i % 5 < 3 and y < 46.0: put("sal:casa_" + "abcdf"[i % 5], Vector3(x, y - 1.0, z), PI + rng.randf_range(-0.2, 0.2), 1.0, {"": _c(PAINT[i % 8], WALL), "_door": _c(DOORS[i % 6], WALL)})
		elif i % 4 == 0: put("sal:horn", Vector3(x, y, z), PI + rng.randf_range(-0.7, 0.7), s * 5.5, {"": _c(c[0], Color(0.66, 0.48, 0.72)), "_in": _c(c[1], Color(0.78, 0.62, 0.70))})
		else: put("sal:jungle", Vector3(x, y, z), x, s * 1.6); put("sal:jungle_leaf", Vector3(x, y, z), z, s * 1.7, {"": _c(["3f9448", "58ac4a", "2f8456", "7cbc4a"][i % 4], LEAF)})
	var heart := Vector3(0, 128, 380); _tube([Vector3(0, 50, 396), Vector3(2, 76, 398), Vector3(1, 100, 394), heart], func(_t: float) -> float: return 6.0, look["sal:bloom_cup"], 12, 6)
	var at := Transform3D(Basis.from_euler(Vector3(-0.75, 0, 0)).scaled(Vector3.ONE * 2.0), heart)
	for k in ["bloom_heart", "bloom_thread", "bloom_glow", "bloom_cup"]: _hold("sal:" + k, look["sal:" + k], at)
	for ring in [["petal1", 9, 0.0, 30.0], ["petal2", 8, 0.3, 25.0], ["petal3", 6, 0.1, 17.0]]:
		for i: int in ring[1]: var a: float = ring[2] + i * TAU / ring[1]; _hold("sal:" + ring[0], Looks.shader("sal_bloom.gdshader", {"reach": ring[3], "sway": 0.0}) if not mixed.has(ring[0]) else mixed[ring[0]], at * Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 4.0, -0.6, cos(a) * 4.0)))

## Istanbul, seen from the road: its gate, the viaduct, and the split tower under the tear.
func _before() -> void:
	put("ist:med_gate", Vector3(0, 9.0 - DECK, END - 8.0), PI / 2, 1.0)
	for i in 9: put("ist:med_viaduct" if i != 8 else "ist:med_end", Vector3(0, 9.0 - DECK, END - 22.0 - i * 12.0), PI / 2 if i != 8 else -PI / 2)
	put("ist:med_half", Vector3(-34, 0, -520), 0.0, 2.6); put("ist:neo_half", Vector3(34, 0, -520), 0.0, 2.6)
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	for i in 60:
		var x := rng.randf_range(24, 250); var z := rng.randf_range(-560, -400) + absf(x) * 0.25
		if i % 2: put("ist:neo_" + ["tall", "big", "c", "tall"][i / 2 % 4], Vector3(x + 10.0, 2, z), i, rng.randf_range(0.8, 1.2))
		else: put("ist:med_" + ["tower", "c", "church", "a", "b", "tower"][i / 2 % 6], Vector3(-x, 6.0 + 6.0 * (i % 3), z), i, 1.3)
	_box(Vector3(-280, -8, -600), Vector3(-22, 6, -430), look["ist:med_viaduct"]); _box(Vector3(22, -8, -600), Vector3(280, 3, -430), look["ist:neo_pillar"])

func _drifting() -> void:
	for part in [[110.0, 0.0, 700, 0.10], [110.0, 1.0, 260, 0.8], [180.0, 1.0, 160, 0.8]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = QuadMesh.new(); mm.mesh.size = Vector2.ONE * part[3]; mm.instance_count = part[2]
		for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
		var air := MultiMeshInstance3D.new(); air.multimesh = mm; air.material_override = Looks.shader("sal_pollen.gdshader", {"fall": part[1]}); air.custom_aabb = AABB(Vector3(-60, -20, -60), Vector3(120, 80, 120)); air.position = Vector3(0, 16, part[0]); add_child(air)
