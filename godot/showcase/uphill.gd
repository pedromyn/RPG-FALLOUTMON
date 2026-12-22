extends Node3D
## The way from the drowned town up to the mountain railway town, a design: a cove below the tram's wooden trestle, steps of tea climbing the hill
## with the sea behind you, then bamboo in the mist and maples, up to the tunnel that opens in the mountain town.
## You walk along -Z, from y = 0 to y = TOP. The soldiers' camp of the seaside town (seatown.gd) lies behind the start: see SEASIDE. The game builds it through action/hill.gd.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const Village := preload("res://action/village.gd")
const DIR := "res://showcase/"
const SEA := -0.35
const TOP := 24.0
const TUNNEL := Vector3(0, TOP, -134)      # its mouth faces +Z. The other end is the mouth at (44.2, 0, 12) of railtown.gd
const SEASIDE := Vector3(40, 0, 108)       # where seatown.gd lies, turned by PI / 2: its beach leads here from the ferry camp
const PATH := [Vector2(1, 30), Vector2(2, 10), Vector2(8, -6), Vector2(1, -17), Vector2(-7, -27), Vector2(5, -38), Vector2(14, -48), Vector2(4, -60), Vector2(-4, -71), Vector2(5, -83), Vector2(9, -96), Vector2(6, -110), Vector2(4.6, -121), Vector2(1.5, -132)]
const LINE := [Vector3(-22, 4.4, 60), Vector3(-20, 5.4, 16), Vector3(-21, 8.6, -20), Vector3(-19, 13.2, -52), Vector3(-15, 18.4, -84), Vector3(-6, 23.0, -108), Vector3(0, 24.0, -124), Vector3(0, 24.0, -140)]
const STEP := 1.6                          # height of one step of tea

var parts := {}
var look := {}
var clock := 0.0
var way := Curve2D.new()
var line := Curve3D.new()
var flat := Curve2D.new()
var alive: Array = []
var floats: Array = []
var fish: Array = []
var env: Environment
var sun: DirectionalLight3D
var skies := []
var ends := 999.0                          # where the country stops towards the seaside town; the game has its own there

func _ready() -> void:
	for i in PATH.size():
		var t: Vector2 = (PATH[mini(i + 1, PATH.size() - 1)] - PATH[maxi(i - 1, 0)]) * 0.17
		way.add_point(PATH[i], -t, t)
	for i in LINE.size():
		var t: Vector3 = (LINE[mini(i + 1, LINE.size() - 1)] - LINE[maxi(i - 1, 0)]) * 0.17
		line.add_point(LINE[i], -t, t)
		flat.add_point(Vector2(LINE[i].x, LINE[i].z), -Vector2(t.x, t.z), Vector2(t.x, t.z))
	parts = Village.load_parts()
	for file in ["uphill", "railtown", "tideline", "village_more", "seatown", "seatown_more", "props"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
	_sky()
	_looks()
	_ground()
	_line()
	_cove()
	_tea()
	_wood()
	_mouth()
	_guests()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for f in floats:
		f[0].position.y = f[1] + 0.05 * sin(clock * 1.4 + f[2])
		f[0].rotation.x = 0.04 * sin(clock * 1.1 + f[2])
	for f in fish: f[0].rotation.y = f[1] + 0.22 * sin(clock * 1.3 + f[2]) + 0.08 * sin(clock * 3.1 + f[2])
	for a in alive: a.animate(dt)

## The air on the way up. 0: the sea's blue morning, 1: the mountain's mist. The sky changes under the trees, where nobody sees it.
func air(t: float) -> void:
	env.sky.sky_material = skies[0 if t < 0.5 else 1]
	env.fog_light_color = Color("cfe6ea").lerp(Color("eadccd"), t)
	env.fog_depth_begin = lerpf(40.0, 9.0, t)
	env.fog_depth_end = lerpf(260.0, 105.0, t)
	sun.light_color = Color("fff4dc").lerp(Color("ffe6c4"), t)

# ---- the land ----
func rise(p: Vector2) -> float:                      # the hill without its steps
	var s := -p.y + 1.6 * sin(p.x * 0.09) + 0.9 * sin(p.x * 0.23 + 1.0)
	var up := 2.0 * smoothstep(-6.0, 16.0, s) + 0.236 * maxf(s - 16.0, 0.0)
	return minf(up, TOP) - 0.35 * maxf(0.0, 3.0 - absf(up - TOP))
func off(p: Vector2) -> float: return way.get_closest_point(p).distance_to(p)

## Height, how sandy, how trodden, how autumnal, how wooded.
func land(p: Vector2) -> Array:
	var s := -p.y
	var tilt := 0.075 * p.x * smoothstep(10.0, 24.0, s) * smoothstep(104.0, 84.0, s)
	var base := maxf(rise(p) + tilt, 0.0)
	var tea := smoothstep(17.0, 20.0, s) * smoothstep(82.0, 77.0, s)
	var f := fposmod(base / STEP, 1.0)
	var steps := STEP * (floorf(base / STEP) + smoothstep(0.80, 0.95, f))
	var d := off(p)
	var y := lerpf(base, steps, tea * smoothstep(1.7, 2.9, d))
	var wild := 1.0 - smoothstep(2.0, 6.0, d)
	y += (1.0 - tea) * (1.0 - wild) * smoothstep(0.0, 14.0, s) * (0.5 * sin(p.x * 0.5 + p.y * 0.3) * sin(p.y * 0.4) + 0.4)
	y += smoothstep(15.0, 34.0, p.x + 2.0 * sin(p.y * 0.2)) * smoothstep(70.0, 96.0, s) * 13.0      # the wood lies in a fold of the mountain
	y += smoothstep(26.0, 60.0, p.x) * smoothstep(-4.0, 30.0, s) * (9.0 + 4.0 * sin(p.y * 0.07))
	y += smoothstep(-137.0, -152.0, p.y) * 34.0 + smoothstep(-133.0, -139.0, p.y) * smoothstep(4.0, 9.0, absf(p.x)) * 9.0
	var shore := p.x + 2.6 * sin(p.y * 0.16) + 1.3 * sin(p.y * 0.41)
	var brink := lerpf(-13.0, -31.0, smoothstep(2.0, 26.0, s))
	var out := smoothstep(brink, brink - lerpf(6.0, 13.0, smoothstep(4.0, 40.0, s)), shore)
	y = lerpf(y, -1.7 - 4.0 * smoothstep(-6.0, -22.0, shore - brink), out)
	if s > 84.0:                                       # the bank that carries the last of the line
		var q := line.get_closest_point(Vector3(p.x, y, p.y))
		var away := Vector2(q.x - p.x, q.z - p.y).length()
		var want := q.y - 0.32
		if away < 9.0 and s > 98.0: y = lerpf(y, want, smoothstep(5.0, 2.2, away) * smoothstep(98.0, 106.0, s))
	var sandy := maxf(smoothstep(4.0, -4.0, s), out * smoothstep(0.6, -0.2, y))
	var trod := smoothstep(1.7, 0.7, d) * (1.0 if s > 2.0 else 0.0)
	for r in ROOM: trod = maxf(trod, smoothstep(r[2], r[2] - 0.8, p.distance_to(Vector2(r[0], r[1]))))
	var wooded := smoothstep(76.0, 84.0, s)
	return [y, sandy, trod, smoothstep(100.0, 116.0, s + 0.25 * p.x), wooded]
const ROOM := [[12.6, -44.0, 3.0], [-9.4, -29.6, 2.6], [10.6, -101.0, 2.2]]      # trodden ground around the tea stall, the drying hut and the travellers
func high(x: float, z: float) -> float: return land(Vector2(x, z))[0]

func _sky() -> void:
	skies = [Looks.shader("sky.gdshader"), Looks.shader("rail_sky.gdshader")]
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.38
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 0.78
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 38, 0)
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	air(0.0)

func _ground() -> void:
	const NX := 190
	const NZ := 300
	const CELL := 0.62
	var data := []
	for j in NZ + 1:
		for i in NX + 1: data.append(land(Vector2((i - NX / 2.0) * CELL, 32.0 - j * CELL)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in NZ + 1:
		for i in NX + 1:
			var at := func(a: int, b: int) -> float: return data[clampi(b, 0, NZ) * (NX + 1) + clampi(a, 0, NX)][0]
			var d: Array = data[j * (NX + 1) + i]
			st.set_normal(Vector3(at.call(i - 1, j) - at.call(i + 1, j), 2.0 * CELL, at.call(i, j - 1) * -1.0 + at.call(i, j + 1)).normalized())
			st.set_color(Color(d[1], d[2], d[3], d[4]))
			st.add_vertex(Vector3((i - NX / 2.0) * CELL, d[0], 32.0 - j * CELL))
	for j in NZ:
		for i in NX:
			var a := j * (NX + 1) + i
			for k in [a, a + NX + 1, a + 1, a + 1, a + NX + 1, a + NX + 2]: st.add_index(k)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = Looks.shader("uphill_ground.gdshader", {"sea": SEA})
	add_child(m)
	# further off, coarse: the hills go on to the right, the mountain behind the tunnel, and the sea bed to the left
	var far := SurfaceTool.new()
	far.begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs := range(14).map(func(i): return -57.5 - 14.0 * i) as Array
	xs.reverse()
	xs += range(1, 9).map(func(i): return -57.5 + 115.0 * i / 8.0) + range(1, 14).map(func(i): return 57.5 + 12.0 * i)
	var zs := range(12).map(func(i): return 31.0 - 184.0 * i / 11.0) + range(1, 14).map(func(i): return -153.0 - 12.0 * i)
	var spot := func(x: float, z: float) -> Vector3:
		var y := high(clampf(x, -57.5, 57.5), maxf(z, -153.0)) - 0.5
		var d := maxf(maxf(x - 57.5, 0.0), -153.0 - z)
		return Vector3(x, y + (0.42 + 0.20 * sin(x * 0.043) * sin(z * 0.037 + 1.0) + 0.10 * sin(x * 0.11 + z * 0.09)) * minf(d, 90.0) * smoothstep(-60.0, 10.0, x + 0.4 * minf(z + 153.0, 0.0) * -1.0) * (1.0 - smoothstep(ends - 60.0, ends, z)), z)
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			if xs[i] >= -58.0 and xs[i + 1] <= 58.0 and zs[j + 1] >= -153.5: continue
			var c := [spot.call(xs[i], zs[j]), spot.call(xs[i + 1], zs[j]), spot.call(xs[i], zs[j + 1]), spot.call(xs[i + 1], zs[j + 1])]
			for k in [[0, 2, 1], [1, 2, 3]]:
				var n: Vector3 = (c[k[1]] - c[k[0]]).cross(c[k[2]] - c[k[0]]).normalized()
				for v in k:
					far.set_normal(n if n.y > 0.0 else -n)
					far.set_color(Color(1.0 if c[v].y < -0.3 else 0.0, 0, smoothstep(90.0, 130.0, -c[v].z), smoothstep(70.0, 90.0, -c[v].z)))
					far.add_vertex(c[v])
	var rest := MeshInstance3D.new()
	rest.mesh = far.commit()
	rest.material_override = m.material_override
	add_child(rest)
	var water := MeshInstance3D.new()
	water.name = "sea"
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(1500, 1500)
	water.position = Vector3(-300, SEA, 100)
	water.material_override = Looks.shader("sea.gdshader")
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

func _many(names: Array, list: Array, more := {}, far := 0.0, shade := true) -> void:
	if list.is_empty(): return
	var middle: Vector3 = list[list.size() / 2].origin
	for n in names:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = n if n is Mesh else parts[n]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i].translated(-middle))
			mm.set_instance_custom_data(i, Color(fposmod(i * 0.6180339, 1.0), 0, 0))
		var g := MultiMeshInstance3D.new()
		g.multimesh = mm
		g.position = middle
		g.material_override = more.get(n, look.get(n)) if not n is Mesh else more["mat"]
		g.visibility_range_end = far
		if not shade: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
func named(what: String) -> Array: return parts.keys().filter(func(n): return n == what or n.begins_with(what + "_"))
func _spot(x: float, z: float, turn: float, size := 1.0, sunk := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), Vector3(x, high(x, z) - sunk, z))

# ---- colours ----
const WALL := Color(0.62, 0.60, 0.82)
const WARM := Color(0.60, 0.48, 0.62)
const IRON := Color(0.50, 0.48, 0.72)
const LEAF := Color(0.44, 0.58, 0.62)
const RED := Color(0.62, 0.42, 0.58)
func _c(tint: String, shade: Color, more := {}, ink := 1.6) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)

func _looks() -> void:
	look = Village.looks()
	var stone := _c("a9a3a0", Color(0.56, 0.54, 0.74), {"moss": 0.45}, 1.4)
	var iron := _c("3a4256", IRON, {"gloss": 0.3}, 1.0)
	var wood := _c("9a6a48", WARM)
	var dark := _c("5e4238", WARM)
	var cream := _c("fff3dc", WALL, {}, 1.0)
	var red := _c("e0483a", RED)
	var lit := Looks.shader("glow.gdshader", {"tint": Color("ffcf7a"), "power": 1.2})
	var rock := _c("a39a9c", Color(0.54, 0.52, 0.74), {"moss": 0.55}, 2.0)
	var pane := _c("3f7f98", IRON, {"gloss": 1.0}, 0.0)
	look.merge({"tea": _c("4f8a35", Color(0.42, 0.56, 0.60), {}, 1.2), "tea_tips": _c("b4d24a", LEAF, {}, 0.7),
		"dry": dark, "dry_roof": _c("c9a45c", Color(0.62, 0.52, 0.64), {"moss": 0.25}, 1.8), "dry_tie": _c("7a5236", WARM), "dry_trays": _c("d8b070", WARM, {}, 1.0), "dry_leaf": _c("5f8a3c", LEAF, {}, 0.8),
		"stop": wood, "stop_cloth": red, "stop_umbrella": _c("e8432f", RED, {}, 1.4), "stop_ring": cream, "stop_pole": dark, "stop_cups": _c("e6efe2", Color(0.58, 0.66, 0.82), {"gloss": 0.5}, 0.9), "stop_dango": _c("f7c8cf", RED, {}, 0.8), "stop_stick": dark,
		"fish": wood, "fish_a": _c("33456f", IRON, {}, 1.2), "fish_b": _c("e2503a", RED, {}, 1.2), "fish_c": _c("3f9f96", Color(0.44, 0.54, 0.72), {}, 1.2), "fish_scales": _c("fff3dc", WALL, {}, 0.0), "fish_eye": _c("fffaf0", WALL, {}, 0.0), "fish_pupil": _c("2a2430", WARM, {}, 0.0),
		"bamboo": _c("8fb04c", LEAF, {}, 1.2), "bamboo_leaf": _c("7cab46", LEAF, {}, 1.0), "toro": stone, "toro_fire": lit, "jizo": _c("bdb6b0", Color(0.58, 0.56, 0.74), {"moss": 0.35}, 1.3), "jizo_scarf": _c("dc3f34", RED, {}, 1.2), "jizo_hat": _c("dcb874", WARM, {}, 1.2), "jizo_case": _c("9a5c3a", WARM, {}, 1.2), "jizo_iron": _c("e6b04a", WARM, {"gloss": 0.6}, 0.8),
		"trestle": _c("7d5644", WARM, {"moss": 0.2}, 1.6), "boom": iron, "boom_arm": cream, "boom_band": _c("e0483a", RED, {}, 0.0), "track": _c("7a564a", WARM, {}, 1.0), "track_rail": _c("9a9cb0", IRON, {"gloss": 0.8}, 1.0), "track_bed": _c("a89a94", Color(0.58, 0.52, 0.68), {}, 0.0),
		"portal": stone, "portal_trim": _c("d8ccbc", Color(0.62, 0.56, 0.72), {"moss": 0.25}), "portal_in": _c("4a4254", Color(0.40, 0.38, 0.56), {}, 0.0), "portal_dark": Looks.shader("glow.gdshader", {"tint": Color("1c1826"), "power": 1.0}), "crag1": rock, "crag2": rock, "crag3": rock, "rock": rock,
		"maple": _c("6a4a44", WARM), "maple_leaf": _c("e2502c", Color(0.70, 0.44, 0.52), {}, 1.3), "pine": _c("6a4a42", WARM), "pine_leaf": _c("4a7a5a", Color(0.42, 0.50, 0.66), {}, 1.2), "raillamp": iron, "raillamp_glow": lit, "lamp": iron, "lamp_glow": lit,
		"tram": _c("d9623c", Color(0.62, 0.44, 0.58), {"gloss": 0.4}), "tram_top": cream, "tram_glass": pane, "tram_roof": _c("d9dfe2", IRON), "tram_trim": iron, "tram_band": cream, "tram_lamp": lit, "signal": iron, "signal_arm": red, "signal_band": cream, "signal_lamp": Looks.shader("glow.gdshader", {"tint": Color("7af0a8"), "power": 1.2}),
		"boat_rim": cream, "boat_oars": wood, "boat": _c("3fb6a8", WALL), "palm": _c("b98a5c", WARM), "palm_nuts": _c("8a5a34", WARM), "palm_leaf": _c("5fb04a", Color(0.42, 0.54, 0.66), {}, 1.2), "shell": _c("ffc8b8", WALL), "ropes": cream, "ropes_post": wood,
		"bush": _c("71a43c", LEAF), "trunk": _c("8a5f42", WARM), "crown": _c("8cb944", LEAF), "crate": _c("c08a4c", WARM), "bags": wood, "bags_iron": iron, "bags_red": red, "bags_blue": _c("4a6fa8", IRON), "bags_gold": _c("eab04a", WARM, {}, 0.0)}, true)

func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := []
	for n in Village.MADE_OF.get(what, named(what)):
		if not parts.has(n): continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = more.get(n, look.get(n))
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		add_child(m)
		made.append(m)
	return made
func _on(what: String, x: float, z: float, turn := 0.0, size := 1.0, more := {}) -> Array: return put(what, Vector3(x, high(x, z), z), turn, size, more)
func _light(at: Vector3, reach: float, power := 0.7, tint := "ffb860") -> void:
	var o := OmniLight3D.new()
	o.position = at
	o.omni_range = reach
	o.light_energy = power
	o.light_color = Color(tint)
	add_child(o)

# ---- the line ----
func _along(at: float) -> Transform3D:                # on the rails: X runs uphill
	var a := line.sample_baked(at)
	var x := (line.sample_baked(at + 0.5) - line.sample_baked(maxf(at - 0.5, 0.0))).normalized()
	var z := x.cross(Vector3.UP).normalized()
	return Transform3D(Basis(x, z.cross(x), z), a)
func _line() -> void:
	var rails := []
	var bents := []
	var long := line.get_baked_length()
	var at := 1.5
	while at < long - 1.0:
		var t := _along(at)
		rails.append(t.scaled_local(Vector3(1.0, 1, 0.9)))
		at += 3.0
	at = 2.0
	while at < long:
		var t := _along(at)
		if t.origin.y - high(t.origin.x, t.origin.z) > 0.9:
			var level := Basis(Vector3(t.basis.x.x, 0, t.basis.x.z).normalized(), Vector3.UP, t.basis.z)      # its legs stand straight
			bents.append(Transform3D(Basis(t.basis.x, Vector3.UP, t.basis.z) if true else level, t.origin - Vector3(0, 0.02, 0)))
		at += 4.0
	_many(["track", "track_rail"], rails)
	_many(["trestle"], bents)
	for m in put("tram", Vector3.ZERO):              # the little mountain tram, on its way up
		m.transform = _along(92.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0.12, 0))

# ---- the cove ----
func _cove() -> void:
	for p in [[-3.4, 6.0, 0.5, 1.15, 0.0], [6.6, 2.4, 0.3, 1.0, 2.0], [-6.5, -4.0, 0.7, 1.25, 4.0]]:
		var y := high(p[0], p[1])
		for m in put("fish", Vector3(p[0], y, p[1]), 0.0, p[3]):
			if m.mesh == parts["fish"]: continue
			fish.append([m, p[2], p[4]])
	for p in [[-12, 12, 1.0, 2.0], [-15, 3, 2.2, 2.6], [-11, -6, 0.3, 1.9], [12, 16, 1.0, 1.5], [15, 4, 3.0, 2.3], [17, -5, 2.0, 2.8], [-17, -12, 1.2, 2.4], [-24, 6, 0.4, 2.4], [-28, -14, 0.9, 3.0], [22, 12, 0.7, 2.6]]: put("rock", Vector3(p[0], maxf(high(p[0], p[1]), -1.0), p[1]), p[2], p[3])
	for p in [[9.6, 11.0, 0.4, 1.05], [-8.6, 15.0, 2.0, 1.1], [13.0, -1.6, 4.0, 1.15]]: _on("palm", p[0], p[1], p[2], p[3])
	for p in [[-13.0, 18.0, 0.7, "f2543d"], [-16.5, 9.0, 1.9, "ffc233"]]:
		for m in put("boat", Vector3(p[0], SEA - 0.14, p[1]), p[2], 1.0, {"boat": _c(p[3], WALL)}): floats.append([m, m.position.y, p[0]])
	for p in [[4.8, 8.4, 0.3], [5.8, 7.8, 1.1], [5.0, 7.4, 2.0]]: _on("crate", p[0], p[1], p[2])
	for p in [[-1.4, 12.6, 0.6], [3.6, 16.0, 2.0], [-4.4, 17.4, 1.2]]: _on("shell", p[0], p[1], p[2])
	put("signal", Vector3(-17.6, high(-17.6, -9.0), -9.0), 0.0)

# ---- the tea ----
func _tea() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var rows := {}
	for i in range(-15, 24):
		var x := i * 2.02
		for k in range(1, 12):
			for f in [0.17, 0.40, 0.63]:
				var want: float = (k + f) * STEP
				var z := -18.0                        # walk uphill until the hill is that high
				while z > -80.0:
					var p := Vector2(x, z)
					if rise(p) + 0.075 * x * smoothstep(10.0, 24.0, -z) * smoothstep(104.0, 84.0, -z) >= want: break
					z -= 0.12
				if z <= -78.5 or z > -19.5: continue
				var p := Vector2(x, z)
				if off(p) < 2.7 or flat.get_closest_point(p).distance_to(p) < 2.6: continue
				var out := false
				for r in ROOM: if p.distance_to(Vector2(r[0], r[1])) < r[2] + 1.9: out = true
				var h := high(x, z)
				if out or absf(h - k * STEP) > 0.35 or x > 34.0: continue
				var bend := atan2(1.6 * 0.09 * cos(x * 0.09) + 0.9 * 0.23 * cos(x * 0.23 + 1.0) + 0.32, 1.0)
				var cell := Vector2i(floori(x / 20.0), floori(z / 20.0))
				if not rows.has(cell): rows[cell] = []
				rows[cell].append(Transform3D(Basis(Vector3.UP, -bend + rng.randf_range(-0.03, 0.03)).scaled(Vector3(1.02, rng.randf_range(0.86, 1.05), 0.92)), Vector3(x, h, z)))
	for c in rows: _many(["tea", "tea_tips"], rows[c])
	_on("dry", -10.6, -31.2, 0.75, 1.0)
	_on("stop", 12.9, -44.4, -1.15, 1.1)
	for p in [[-6.9, -31.6, 0.4], [-7.4, -32.6, 1.2]]: _on("crate", p[0], p[1], p[2], 0.9)
	for p in [[20.0, -30.0, 1.6], [24.5, -56.0, 1.8], [-10.4, -62.0, 1.3], [30.0, -40.0, 1.9], [-14.4, -44.0, 1.1], [18.6, -70.0, 1.6]]: _on("trunk", p[0], p[1], p[0], p[2]); _on("crown", p[0], p[1], p[0], p[2])
	for p in [[3.8, -19.2, 0.6], [-9.6, -23.8, 0.2], [8.8, -37.0, 0.0], [10.2, -54.8, 0.0], [-6.8, -67.0, 0.0]]: _on("toro", p[0], p[1], p[2], 0.95)
	for p in [[16.4, -48.6, 0.5, 0.9]]:              # one more string of fish, up where the wind is
		for m in _on("fish", p[0], p[1], 0.0, p[3]): if m.mesh != parts["fish"]: fish.append([m, p[2], 1.0])

# ---- the wood ----
func _wood() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var canes := []
	var pines := []
	var maples := [[], [], []]
	var tries := 0
	while tries < 1500:
		tries += 1
		var p := Vector2(rng.randf_range(-34, 42), rng.randf_range(-150, -79))
		var d := off(p)
		if d < 3.4 or flat.get_closest_point(p).distance_to(p) < 3.6 or p.distance_to(Vector2(10.6, -101)) < 4.2 or (p.y < -124.0 and absf(p.x) < 9.0): continue
		var y := high(p.x, p.y)
		if y < 8.0: continue
		var near := false
		var autumn := smoothstep(-99.0, -116.0, p.y - 0.25 * p.x)
		var kind := 0 if rng.randf() > autumn and d < 17.0 else 1 if rng.randf() < 0.42 else 2
		var gap: float = [1.9, 4.2, 4.0][kind]
		for list in [canes, pines] + maples:
			for t in list: if Vector2(t.origin.x, t.origin.z).distance_to(p) < gap: near = true; break
			if near: break
		if near or (kind > 0 and d < 5.0): continue
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.25) * (1.25 if kind == 1 else 1.0)), Vector3(p.x, y - 0.15, p.y))
		if kind == 0: canes.append(t)
		elif kind == 1: pines.append(t)
		else: maples[rng.randi() % 3].append(t)
	for z in 4:                                       # in blocks, so that what you can't see is not drawn
		var here := func(t: Transform3D) -> bool: return int(clampf((-79.0 - t.origin.z) / 18.0, 0, 3)) == z
		_many(["bamboo", "bamboo_leaf"], canes.filter(here))
		_many(["pine", "pine_leaf"], pines.filter(here))
		for i in 3: _many(["maple", "maple_leaf"], maples[i].filter(here), {"maple_leaf": _c(["e2502c", "f2942e", "f6c244"][i], Color(0.70, 0.44, 0.52), {}, 1.3)})
	# the travellers of stone, who wait for a tram with their suitcases packed
	for i in 7:
		var a := -0.95 + 0.33 * i
		var p := Vector2(11.9 - 0.10 * (i - 3) * (i - 3), -97.0 - 1.35 * i)
		_on("jizo", p.x, p.y, -PI / 2 + 0.16 * sin(i * 2.4), [1.0, 0.86, 1.1, 0.78, 1.02, 0.9, 0.7][i])
	for p in [[3.0, -87.4, 1.0], [12.0, -93.4, 1.05], [11.2, -108.2, 1.0], [2.6, -112.6, 1.0], [7.8, -119.6, 1.05]]:
		_on("toro", p[0], p[1], 0.3, p[2])
		_light(Vector3(p[0], high(p[0], p[1]) + 1.5, p[1]), 6.0, 0.8)
	for p in [[2.4, -90.0, 0.0, 1.5], [13.6, -88.4, 1.0, 1.9], [3.4, -104.8, 2.0, 1.3], [-8.0, -96.0, 1.6, 2.2], [12.6, -116.0, 0.5, 2.0]]: _on("rock", p[0], p[1], p[2], p[3])
	for s in [[TOP - 6.0, 0.75, 0.0, -34.0], [TOP + 0.9, 0.42, 5.0, 4.0]]:
		var mist := MeshInstance3D.new()
		mist.mesh = PlaneMesh.new()
		mist.mesh.size = Vector2(90, 100)
		mist.position = Vector3(s[3], s[0], -118)
		mist.material_override = Looks.shader("rail_mist.gdshader", {"thick": s[1], "seed": s[2]})
		add_child(mist)
	var bit := QuadMesh.new()
	bit.size = Vector2(0.13, 0.10)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bit
	mm.instance_count = 420
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var falling := MultiMeshInstance3D.new()
	falling.multimesh = mm
	falling.material_override = Looks.shader("rail_leaves.gdshader", {"size": Vector3(34, 14, 40)})
	falling.custom_aabb = AABB(Vector3(-20, -2, -22), Vector3(40, 20, 44))
	falling.position = Vector3(4, TOP - 1.0, -118)
	add_child(falling)

# ---- the tunnel ----
func _mouth() -> void:
	put("portal", TUNNEL)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for p in [[-8.6, 9.0, -135.0, 1.1], [8.6, 9.0, -135.0, 1.1], [-15.0, 10.0, -134.0, 1.3], [15.0, 11.0, -134.0, 1.4], [0.0, 15.5, -138.5, 1.0], [-7.4, 17.0, -139.0, 1.1], [7.4, 17.0, -139.0, 1.1], [-21.5, 10.0, -131.0, 1.4], [21.5, 14.0, -131.0, 1.6]]: put("crag%d" % rng.randi_range(1, 3), Vector3(p[0], TOP + p[1], p[2]), rng.randf_range(-0.2, 0.2), p[3])
	put("boom", Vector3(4.4, TOP - 0.1, -117.6), 0.25)
	put("signal", Vector3(-4.6, high(-4.6, -119.0), -119.0), 0.0)
	for p in [[4.8, -128.6, -PI / 2], [-4.4, -127.0, PI / 2]]:
		_on("raillamp", p[0], p[1], p[2])
		_light(Vector3(p[0], TOP + 2.6, p[1]), 8.0, 0.9)

func _guests() -> void:
	for g in [["bottlenewt", -0.9, 8.6, 0.5, 1.0], ["umisento", 14.9, -42.4, -1.2, 0.95], ["parcoil", -6.6, -29.0, 1.5, 0.95], ["reeleon", 0.6, -66.4, 0.6, 0.9], ["candelhart", 6.2, -99.6, 0.9, 1.0], ["cobblekit", 9.6, -106.0, -0.9, 0.9]]:
		var m := Monster.new()
		m.species = g[0]
		m.position = Vector3(g[1], high(g[1], g[2]), g[2])
		m.rotation.y = g[3]
		m.scale = Vector3.ONE * g[4]
		add_child(m)
		alive.append(m)
