extends "res://showcase/townkit.gd"
## Poco Fundo, the hero's home: a village on the terraces inside a giant well that is running dry. Everybody lives in clay jars, because everything here is made to keep water.
## On the walls a line is painted for every year the water sank. Across from the gate lies the street that stands still: years ago somebody's magic broke loose there, and the explosion never ended. Nobody goes near it.
## You leave through the ring at +Z. night: the evening of the banishment, after the hero brought the water back.

const RIM := 84.0
const TIERS := [[84.0, 67.0, -8.0], [67.0, 51.0, -16.0], [51.0, 36.0, -24.0], [36.0, 0.0, -30.0]]      # outer radius, inner radius, height
const WAYS := [0.0, 1.25, -1.25]                       # the directions in which stairs go down; 0 is the gate's
const STILL := Vector2(2.42, 3.86)                     # the angles between which the street stands still
const DEEP := 10.0                                     # how far a flight of stairs reaches inwards
const CLAY := ["7fc4bc", "4f7fc0", "f1ead8", "8f78b8", "e58f78", "a9d4c8"]
const PAINT := ["fff6e0", "f4c95c", "3f6fb4", "f7e6ff", "fff6e0", "3a7f94"]
const TIN := ["5b6ea8", "c86a7c", "3f8f94", "8a6fae", "e0a45c", "5f86b0"]
const SAILS := ["fff0dc", "f29a86", "7fd0d0", "b79ae0", "f7cf78", "9fd8c0"]

var night := false
var shade := Color(0.56, 0.54, 0.76)
var base := Vector3.ZERO
var level := -29.4                                      # the water
var pool := 9.0
var walkers := []

func _ready() -> void:
	if night: shade = Color(0.14, 0.17, 0.36); level = -25.6; pool = 36.0
	_weather()
	_build()
func _build() -> void:
	_load(["home", "props", "things"])
	_looks()
	_land()
	_stairs()
	_homes()
	_still()
	_things()
	_crowd()
	_draw_herd()
## In the game some of them are about by day, and talk to you (opening.gd). home_night.gd has its own.
const FOLK := {"father": ["home_father", 0.10, 13.5, 0.10, {}], "potter": ["home_potter", 0.17, 40.0, 2.6, {}], "carrier": ["home_carrier", -0.055, 53.6, 2.2, {}],
	"watcher": ["home_potter", 2.30, 73.0, -1.2, {"mantle": "8f78b8", "coat": "4f7fc0", "scarf": "e58f78"}], "keeper": ["home_carrier", -0.055, 91.0, 0.4, {"mantle": "b79ae0", "tail": "4f7fc0", "gown": "5a4f7e", "scarf": "e58f78"}]}      # model, angle, radius, turn, colours
var folk := {}
func _crowd() -> void:
	if not visited: return
	for who: String in FOLK: var f: Array = FOLK[who]; var p := at(f[1], f[2]); folk[who] = add_body(f[0], p.x, p.z, f[3]); recolour(folk[who], f[4])
## Dresses a villager in other colours.
func recolour(body: Node3D, tints: Dictionary) -> void:
	for p: Array in body.parts:
		if not tints.has(p[2]): continue
		var m: ShaderMaterial = p[3].duplicate(); m.set_shader_parameter("tint", Color(tints[p[2]])); (p[0] as MeshInstance3D).set_surface_override_material(p[1], m)

static func half(way: float) -> float: return 4.2 if way == 0.0 else 3.0
static func on_way(way: float, x: float, z: float) -> Vector2: return Vector2(x, z).rotated(way)
static func at(a: float, r: float, y := 0.0) -> Vector3: return Vector3(sin(a) * r, y, cos(a) * r)
static func top_of(i: int) -> float: return 0.0 if i == 0 else TIERS[i - 1][2]
func ground(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	if r > RIM: return _plain(x, z)
	for way: float in WAYS:
		var l := on_way(way, x, z)
		if absf(l.x) > half(way) or l.y < 0.0: continue
		for i in 4: if l.y <= TIERS[i][0] and l.y > TIERS[i][0] - DEEP: return lerpf(TIERS[i][2], top_of(i), (l.y - TIERS[i][0] + DEEP) / DEEP)
	for t: Array in TIERS: if r > t[1]: return t[2]
	return TIERS[3][2]
func _plain(x: float, z: float) -> float:              # flat near the well, then mesas; a road leads out at +Z
	var r := Vector2(x, z).length(); var a := atan2(x, z); var far := smoothstep(150.0, 330.0, r)
	var n := sin(x * 0.021 + 1.7) * cos(z * 0.017 - 0.4) + 0.6 * sin(x * 0.043 - z * 0.031) + 0.4 * sin(z * 0.071 + x * 0.05); var step := floorf(maxf(0.0, n * 2.2 + 1.2)) + smoothstep(0.75, 1.0, fposmod(maxf(0.0, n * 2.2 + 1.2), 1.0))
	return far * (step * 15.0 * smoothstep(0.10, 0.34, absf(a)) + 4.0 * sin(r * 0.02))

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for m: Array in moving: m[0].rotation.z = 0.05 * sin(clock * 1.1 + m[1]); m[0].rotation.x = 0.03 * sin(clock * 0.8 + m[1] * 2.0)
	for p in people: if p.is_node_ready(): p.animate(dt)

func air() -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("poc_sky.gdshader", {"night": 1.0 if night else 0.0})
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.6 if night else 0.4
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("26305c") if night else Color("cfd4ec")
	env.fog_depth_begin = 90.0
	env.fog_depth_end = 700.0
	env.fog_density = 0.75
	env.fog_sky_affect = 0.0
	return env
func _weather() -> void:
	var we := WorldEnvironment.new()
	we.environment = air()
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 28, 0)
	sun.light_color = Color("9fb4ff") if night else Color("fff0d8")
	sun.light_energy = 0.38 if night else 1.0
	sun.shadow_enabled = true
	sun.shadow_blur = 0.7
	sun.directional_shadow_max_distance = 170.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var wood := _c("6a4a5c", shade); var trim := _c("8f88b8", shade); var dark := _c("3a2630", shade); var lit: Material = _glow("ffc05a", 1.15) if night else _c("5a4a56", shade, {"gloss": 0.6})
	for i in 2:
		for k: String in ["jar_a", "jar_b", "jar_c", "jar_d"]: var n := k + str(i + 1); look.merge({n: _c(CLAY[0], shade), n + "_trim": _c("e8dcc8", shade), n + "_band": _c(PAINT[0], shade), n + "_door": _c("6a4034", shade), n + "_bar": wood, n + "_lit": lit, n + "_step": _c("b9b4d0", shade), n + "_roof": _c(TIN[0], shade, {"gloss": 0.3}), n + "_patch": _c("d98f4a", shade), n + "_pipe": _c("8f8a8c", shade, {"gloss": 0.3})}, true)
	for k: String in ["burst_a", "burst_b", "burst_c", "burst_d"]: look.merge({k: _c("4a3a5e", shade), k + "_hot": _glow("ff7a3a", 0.95), k + "_roof": _c("5a5a68", shade)}, true)
	for k: String in ["ruin_a", "ruin_b", "ruin_c", "ruin_d"]: look.merge({k: _c("5a4a72", shade), k + "_hot": _c("7a4a5c", shade), k + "_roof": _c("6a6f8c", shade)}, true)
	look.merge({"flame_a": Looks.shader("poc_still.gdshader", {"tall": 9.0}), "flame_b": Looks.shader("poc_still.gdshader", {"tall": 5.0}), "flame_c": Looks.shader("poc_still.gdshader", {"tall": 14.0}), "shards": _c("4a3a5e", shade), "shards_spark": _glow("ffb04a", 1.3)}, true)
	for k: String in ["pots_a", "pots_b"]: look.merge({k: _c("7fc4bc", shade), k + "_b": _c("f1ead8", shade), k + "_dark": dark}, true)
	look.merge({"jarlamp_wood": wood, "jarlamp_trim": trim, "jarlamp_lit": _glow("ffcf6a", 1.35) if night else _c("fff0c0", shade), "gatering": _c("8f9fd0", shade), "gatering_b": _c("7fb8c8", shade), "gatering_c": _c("a8a4d8", shade), "gatering_dark": _c("3a3f6a", shade), "gatering_wedge": _c("d4d0ea", shade), "gatering_band": _c("2f8f94", shade, {"gloss": 0.3}), "gatering_line": _c("e8fbff", shade), "gatering_wood": wood, "gatering_bell": _c("f7d27a", shade), "gatering_trim": trim,
		"liftwheel": _c("8fd0c8", shade), "liftwheel_wood": wood, "bucket_wood": wood, "bucket_trim": _c("8f8a8c", shade), "bucket_dark": dark, "stalks": trim, "stalks_earth": _c("6a5470", shade), "stalks_dry": _c("d9b45a", shade), "mast_wood": wood, "mast_trim": _c("3f8fa8", shade),
		"cistern": _c("f1ead8", shade), "cistern_band": _c("3f8fa8", shade), "cistern_dark": _c("2f6f8c", shade), "cistern_wood": wood, "cistern_trim": trim, "boulder_a": _c("9f98c4", shade), "boulder_b": _c("c0b8dc", shade)}, true)
func _paint(i: int) -> Dictionary: return {"": _c(CLAY[(i * 5 + i / 7) % 6], shade), "_band": _c(PAINT[(i * 5 + i / 4) % 6], shade), "_roof": _c(TIN[(i * 7 + i / 5) % 6], shade, {"gloss": 0.3}), "_patch": _c(TIN[(i * 7 + i / 5 + 2) % 6], shade)}

func _land() -> void:
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 160
	for i in n:
		var a := i * TAU / n; var b := (i + 1) * TAU / n
		for k in 4:
			var t: Array = TIERS[k]; var y: float = t[2]; var y1 := top_of(k)
			for v in [at(a, t[0], y), at(a, t[1], y), at(b, t[0], y), at(b, t[0], y), at(a, t[1], y), at(b, t[1], y)]: g.set_normal(Vector3.UP); g.add_vertex(v)
			for w in 3:                                    # the wall, a little uneven
				var u0 := lerpf(y, y1, w / 3.0); var u1 := lerpf(y, y1, (w + 1) / 3.0); var f := func(q: float, u: float) -> Vector3: return at(q, t[0] + 0.35 * sin(q * 23.0 + u * 0.8) * (0.0 if u >= y1 - 0.01 or u <= y + 0.01 else 1.0), u)
				var c := [f.call(a, u0), f.call(b, u0), f.call(a, u1), f.call(b, u1)]
				for v in [c[0], c[1], c[2], c[1], c[3], c[2]]: g.set_normal(-at((a + b) / 2.0, 1.0)); g.add_vertex(v)
	_mesh(g, Looks.shader("poc_ground.gdshader", {"middle": base, "rim": RIM, "water": base.y + level, "shine": 1.0 if night else 0.0, "shade": shade}))
	var p := SurfaceTool.new(); p.begin(Mesh.PRIMITIVE_TRIANGLES); var rings := [RIM, 88.0, 100.0, 120.0]; var r := 120.0
	while r < 900.0: r *= 1.05; rings.append(r)
	for j in rings.size() - 1:
		for i in n:
			var c := []
			for q in [[i, j], [i, j + 1], [i + 1, j], [i + 1, j + 1]]: var v := at(q[0] * TAU / n, rings[q[1]]); v.y = _plain(v.x, v.z) if q[1] > 0 else 0.0; c.append(v)
			for f in [[c[0], c[2], c[1]], [c[2], c[3], c[1]]]: var m: Vector3 = (f[1] - f[0]).cross(f[2] - f[0]).normalized(); for v in f: p.set_normal(m if m.y > 0.0 else -m); p.add_vertex(v)
	_mesh(p, Looks.shader("poc_ground.gdshader", {"middle": base, "rim": RIM, "shade": shade, "dim": 0.62 if night else 1.0})).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var disc := SurfaceTool.new(); disc.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64: for v in [Vector3.ZERO, at((i + 1) * TAU / 64, pool), at(i * TAU / 64, pool)]: disc.set_normal(Vector3.UP); disc.add_vertex(v + Vector3(0, level, 0))
	_mesh(disc, Looks.shader("poc_water.gdshader", {"middle": base, "size": pool, "shine": 1.0 if night else 0.0})).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 90: var a := i * 2.4; var q := 96.0 + 7.0 * sqrt(i * 3.0) + 9.0 * sin(i * 1.3); if absf(wrapf(a, -PI, PI)) * q > 14.0: _on("boulder_a" if i % 2 else "boulder_b", sin(a) * q, cos(a) * q, i, 0.7 + 1.3 * absf(sin(i * 2.1)))
	for i in 96: var a := i * TAU / 96; if minf(absf(wrapf(a, -PI, PI)) * RIM - 5.0, 99.0) > 0.0 and WAYS.all(func(w): return absf(wrapf(a - w, -PI, PI)) * RIM > half(w) + 1.0): put("boulder_a" if i % 3 else "boulder_b", at(a, RIM + 1.0), i * 1.7, 0.75 + 0.25 * sin(i * 2.0))      # the kerb

func _slab(p: Vector3, turn: float, size: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(size), p))
func _stairs() -> void:
	var stone := _c("c4c0dc", shade); var edge := _c("f0ecfa", shade); var side := _c("8f88b8", shade)
	for way: float in WAYS:
		for i in 4:
			var r1: float = TIERS[i][0]; var y0: float = TIERS[i][2]; var y1 := top_of(i); var n := 20 if i < 3 else 15; var d := DEEP / n; var w := half(way) * 2.0
			for k in n: var y := lerpf(y0, y1, (k + 1.0) / n); var r := r1 - DEEP + d * (k + 0.5); _slab(at(way, r, (y + y0 - 0.5) / 2.0), way, Vector3(w, y - y0 + 0.5, d), stone); _slab(at(way, r - d * 0.5, y - 0.05), way, Vector3(w + 0.05, 0.12, 0.09), edge)
			for s: float in [-1.0, 1.0]:                    # a wall on either side, with a jar at its foot
				var o := Vector3(cos(way), 0, -sin(way)) * s * (half(way) + 0.3); _slab(at(way, r1 - DEEP - 0.3, y0 + 0.6) + o, way, Vector3(1.0, 1.3, 1.0), side); put("jar_d1", at(way, r1 - DEEP - 0.3, y0 + 1.2) + o, way, 0.17, _paint(i + int(s)))
				for k in 10: var y := lerpf(y0, y1, (k + 0.5) / 10.0); _slab(at(way, r1 - DEEP + (k + 0.5) * DEEP / 10.0, (y + y0) / 2.0 + 0.45) + o, way, Vector3(0.6, y - y0 + 0.9, DEEP / 10.0), side)

func _free(a: float, r: float, wide: float) -> bool: return WAYS.all(func(w): return absf(wrapf(a - w, -PI, PI)) * r > half(w) + wide) 
static func still(a: float) -> bool: var b := fposmod(a, TAU); return b > STILL.x and b < STILL.y
func _homes() -> void:
	var n := 0
	for t: Array in [[0, 5.6, 9.4], [1, 5.6, 9.6], [2, 5.4, 9.8]]:
		var r: float = TIERS[t[0]][0] - t[1]; var y: float = TIERS[t[0]][2]; var many := int(TAU * r / t[2])
		for i in many:
			var a := i * TAU / many + 0.02 * sin(i * 3.0); n += 1; var kind: String = ["jar_a", "jar_d", "jar_c", "jar_b", "jar_a", "jar_b", "jar_d"][(n * 3 + n / 5) % 7]; var size := 0.95 + 0.07 * ((n * 7) % 4)
			if not _free(a, r, 4.6 * size): continue
			if still(a) and t[0] < 2: continue
			put(kind + str(1 + n % 2), at(a, r, y), a + PI + 0.12 * sin(n * 2.0), size, _paint(n)); placed.append([sin(a) * r, cos(a) * r, a, 4.2 * size, 4.2 * size, y])
			if n % 3 == 0: put("jarlamp", at(a + 0.5 * TAU / many, r - 1.5, y), a + PI, 1.0)
			if n % 4 == 1: put("pots_a" if n % 8 == 1 else "pots_b", at(a + 0.5 * TAU / many, r + 1.4, y), n, 1.0)
			if n % 5 == 2 and t[0] < 3: var b := a + TAU / many; if _free(b, r, 4.6) and not still(b): _string(at(a + 0.05, r - 1.0, y + 6.2), at(b - 0.05, r - 1.0, y + 5.6), n % 2 == 0, 0.6)

## The street that stands still.
func _still() -> void:
	if night: _spent(); return
	var y1: float = TIERS[0][2]; var y2: float = TIERS[1][2]; var kinds := ["burst_a", "burst_c", "burst_b", "burst_d", "burst_a"]
	put("flame_c", at(PI, 73, y1), 0.4, 1.7); put("shards", at(PI, 71, y1 + 9), 0.0, 3.0); put("shards", at(PI, 66, y1 + 2), 1.0, 4.2)
	for i in 5: var a := PI + (i - 2) * 0.25; if i != 2: put(kinds[i], at(a, 78.0, y1), a + PI, 1.0); put("flame_a" if i % 2 else "flame_b", at(a, 78.0, y1), i, 1.0); put("shards", at(a, 74.0, y1 + 3), i, 1.1)
	for i in 5: var a := PI + (i - 2) * 0.27; put(kinds[(i + 2) % 5], at(a, 61.0, y2), a + PI, 0.95); put("flame_b" if i % 2 else "flame_a", at(a, 61.0, y2), i + 3.0, 0.85); put("shards", at(a, 58.0, y2 + 4), i * 2.0, 1.0)
	for i in 26: var a := STILL.x + 0.05 + 1.34 * fposmod(i * 0.618, 1.0); var r := 56.0 + 26.0 * fposmod(i * 0.37, 1.0); put("boulder_b", at(a, r, ground(sin(a) * r, cos(a) * r) + 2.0 + 13.0 * fposmod(i * 0.71, 1.0)), i, 0.35 + 0.5 * fposmod(i * 0.29, 1.0), {"": _c("4a3a5e", shade)})
	for i in 4: _light(at(PI + (i - 1.5) * 0.35, 70.0, y1 + 3.0), 26.0, 1.5 if night else 0.6, "ff8a4a")
	for t in [[TIERS[0], 68.5], [TIERS[1], 52.5], [TIERS[0], 0.0], [TIERS[1], 0.0]]:      # ropes hung with rags keep people out
		for end: float in ([STILL.x, STILL.y] if t[1] == 0.0 else [0.0]):
			var y: float = t[0][2]
			if t[1] == 0.0: for k in 4: var p := at(end, lerpf(t[0][0] - 1.5, t[0][1] + 0.8, k / 3.0), y); _beam(p - Vector3(0, 0.3, 0), p + Vector3(0, 2.4, 0), 0.16, "5a3a3a"); if k < 3: var q := at(end, lerpf(t[0][0] - 1.5, t[0][1] + 0.8, (k + 1) / 3.0), y); _rags(p + Vector3(0, 2.2, 0), q + Vector3(0, 2.2, 0)); _rags(p + Vector3(0, 1.2, 0), q + Vector3(0, 1.2, 0))
## The same street once the water is back: time runs on, the fire has gone out, and for the first time people have gone in and left lights there.
func _spent() -> void:
	var y1: float = TIERS[0][2]; var y2: float = TIERS[1][2]; var kinds := ["ruin_a", "ruin_c", "ruin_b", "ruin_d", "ruin_a"]
	for i in 5: put(kinds[i], at(PI + (i - 2) * 0.25, 77.0, y1), i * 1.3, 1.0); put(kinds[(i + 2) % 5], at(PI + (i - 2) * 0.27, 61.0, y2), i * 1.9, 0.95)
	for i in 44: var a := PI + (i - 21.5) * 0.031; var up := i % 3 == 0; var r := (69.6 if up else 53.9) + 1.5 * fposmod(i * 0.618, 1.0); put("jarlamp", at(a, r, y1 if up else y2), a + i * 1.3, 0.24 + 0.14 * fposmod(i * 0.37, 1.0))
	for i in 5: _light(at(PI + (i - 2) * 0.27, 56.5, y2 + 1.6), 10.0, 1.1); _light(at(PI + (i - 2) * 0.25, 72.0, y1 + 1.6), 10.0, 0.9)
func _rags(a: Vector3, b: Vector3) -> void:
	for i in 6: var u := a.lerp(b, i / 6.0) - Vector3(0, 0.25 * sin(i / 6.0 * PI), 0); var v := a.lerp(b, (i + 1) / 6.0) - Vector3(0, 0.25 * sin((i + 1) / 6.0 * PI), 0); _beam(u, v, 0.05, "f0e0c4"); _slab((u + v) / 2.0 - Vector3(0, 0.3, 0), atan2(b.x - a.x, b.z - a.z) + PI / 2.0, Vector3(0.26, 0.6, 0.03), _c(["b8323e", "f0e0c4", "b8323e"][i % 3], shade))

## Cloths that catch the dew, and the line down which it runs into the jars.
func _sail(a: Vector3, b: Vector3, c: Vector3, tint: String) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 8; var f := func(i: int, j: int) -> Vector3: var u := float(i) / n; var v := float(j) / n; var p := a * (1.0 - u) + b.lerp(c, v / maxf(u, 0.001) if u > 0.0 else 0.0) * u; var e := minf(minf(1.0 - u, v), u - v); return p - Vector3(0, 9.0 * maxf(e, 0.0), 0)
	for i in n: for j in i + 1:
		var q := [[f.call(i, j), f.call(i + 1, j), f.call(i + 1, j + 1)]]; if j < i: q.append([f.call(i, j), f.call(i + 1, j + 1), f.call(i, j + 1)])
		for t in q: var m: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized(); for v in t: st.set_normal(m if m.y > 0.0 else -m); st.add_vertex(v)
	_mesh(st, _c(tint, shade.lerp(Color.WHITE, 0.0 if night else 0.35))); _beam(a, b, 0.06, "f7ead0"); _beam(b, c, 0.06, "f7ead0"); _beam(c, a, 0.06, "f7ead0")
## The way in is a small piece of the village: the well's stones, and jar houses that lean on them.
func _gate() -> void:
	put("gatering", Vector3(0, 0, 97.0), 0.0, 1.0); _light(Vector3(0, 5, 100), 16.0, 0.7)
	put("jar_c1", Vector3(-0.4, 9.0, 97.0), 0.10, 0.62, _paint(4)); put("jar_d1", Vector3(4.6, 9.0, 97.0), -0.2, 0.40, _paint(2)); put("pots_a", Vector3(-4.9, 9.0, 97.0), 1.0, 0.7)
	for h: Array in [["jar_b1", -10.6, 98.2, 0.25, 1.28, 1], ["jar_a2", 10.9, 97.6, -0.25, 1.22, 9], ["jar_d2", -17.4, 95.8, 0.35, 1.0, 12], ["jar_c2", 18.6, 95.6, -0.35, 0.95, 6], ["jar_a1", -25.0, 92.4, 0.45, 0.85, 3], ["jar_d1", 26.4, 91.6, -0.4, 0.9, 11]]: put(h[0], Vector3(h[1], 0, h[2]), h[3], h[4], _paint(h[5]))
	for s: float in [-1.0, 1.0]: put("pots_b" if s > 0.0 else "pots_a", Vector3(s * 6.6, 0, 100.6), s, 1.1); put("jarlamp", Vector3(s * 4.9, 0, 100.6), -s * PI / 2.0, 0.9); put("stalks", Vector3(s * 15.0, 0, 100.4), s, 1.0)
	_string(Vector3(-7.0, 9.6, 99.0), Vector3(-15.8, 7.4, 98.0), true, 0.5); _string(Vector3(7.0, 9.6, 99.0), Vector3(17.6, 5.4, 97.6), false, 0.7)
	put("mast", Vector3(-6.4, 6.0, 95.6), 0.0, 0.9); put("mast", Vector3(6.4, 6.0, 95.6), 0.0, 0.9); _sail(Vector3(0, 10.6, 90.0), Vector3(-6.4, 14.6, 95.6), Vector3(6.4, 14.6, 95.6), SAILS[1])
func _things() -> void:
	_gate()
	for s: float in [-1.0, 1.0]: for i in 5: _on("jarlamp", s * 5.2, 112.0 + i * 13.0, -s * PI / 2.0, 1.1)
	for i in 9:                                            # masts on the rim, sails between them
		var a := 0.52 + i * 0.655; if still(a) or still(a + 0.32): continue
		var p := at(a, RIM + 3.0); var q := at(a + 0.32, RIM + 3.0); put("mast", p, i, 1.0); put("mast", q, i + 1.0, 1.0); var low := at(a + 0.16, RIM - 15.0, 1.6); _sail(low, p + Vector3(0, 8.6, 0), q + Vector3(0, 8.6, 0), SAILS[i % 6]); _beam(low, at(a + 0.16, RIM - 14.6, TIERS[0][2] + 1.2), 0.04, "9fe0ea"); put("jar_d1", at(a + 0.16, RIM - 14.6, TIERS[0][2]), i, 0.26, _paint(i + 3))
		for k in 5: _slab(low.lerp(at(a + 0.16, RIM - 14.6, TIERS[0][2] + 1.2), (k + 0.5) / 5.0), k, Vector3(0.10, 0.22, 0.10), _glow("9ff0ff", 0.9))
	put("liftwheel", at(0.62, 59.5, TIERS[2][2] + 8.0), 0.62 + PI / 2.0, 1.0); put("cistern", at(-0.62, 60.0, TIERS[1][2]), PI - 0.62, 1.0)
	for i in 14:                                           # buckets on long ropes over the bottom
		var a := i * TAU / 14 + 0.2; if still(a): continue
		var r := 48.0 + 2.0 * sin(i * 2.0); var y: float = TIERS[2][2] + 6.0 + 3.0 * sin(i * 1.7); var top := at(a, 53.0, TIERS[1][2] + 3.4); _beam(at(a, 53.5, TIERS[1][2] - 0.2), top, 0.16, "6a4a5c"); _beam(top, at(a, r, TIERS[1][2] + 4.0), 0.14, "6a4a5c"); _beam(at(a, r, TIERS[1][2] + 4.0), at(a, r, y), 0.04, "f0e0c4"); put("bucket", at(a, r, y), a, 1.0)
	for i in 34: var t: Array = TIERS[i % 3]; var a := i * 2.4 + 0.3; var r: float = t[1] + 1.6; if _free(a, r, 2.0) and not still(a): put("stalks" if i % 3 else "pots_a", at(a, r, t[2]), i, 0.9)
	for i in 3: var t: Array = TIERS[i]; for k in int(t[1] * TAU / 2.0): var a: float = k * 2.0 / t[1]; if _free(a, t[1], 0.6): _slab(at(a, t[1] + 0.35, t[2] + 0.28), a, Vector3(1.8, 0.56, 0.6), _c("b0a8d0" if k % 4 else "3f8fa8", shade))      # low kerbs, each fourth stone blue
	if not night:                                            # the Seed's roots have come through the walls and drink what is left
		for i in 6: var a := 0.55 + i * 1.02; var w := 0.10 * sin(i * 2.0); _root([at(a, 37.0, -25.6 - 0.5 * (i % 2)), at(a + w, 33.0, -27.2), at(a + 0.12, 24.0, -29.3), at(a - 0.10, 15.0, -29.4), at(a + 0.08, 8.0, -29.2), at(a, 5.5, -30.2)], 0.95, 0.35, _c("5a3f6e", shade)); _root([at(a, 36.4, -24.7 - 0.5 * (i % 2)), at(a + w, 33.0, -26.3), at(a + 0.12, 24.0, -28.5), at(a - 0.10, 15.0, -28.75), at(a + 0.08, 8.0, -28.7), at(a, 5.6, -29.3)], 0.17, 0.8, _glow("7fecff", 1.1))
	if not night: for i in 22: var a := i * 2.4; var r := 11.0 + 23.0 * fposmod(i * 0.618, 1.0); if _free(a, r, 1.5): put(["pots_a", "pots_b", "boulder_b"][i % 3], at(a, r, TIERS[3][2]), i, 0.8)
	if night: _light(Vector3(0, level + 9.0, 0), 62.0, 1.7, "58e6ff"); for i in 6: _light(at(0.35 + i * 0.55 if i < 3 else -0.35 - (i - 3) * 0.55, 76.0, -3.0), 17.0, 0.7)
