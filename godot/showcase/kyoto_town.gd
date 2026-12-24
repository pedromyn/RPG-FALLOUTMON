extends "res://showcase/townkit.gd"
## Kyoto, the fifth city, the one of Beauty, a design: a wooden town with a garden of raked sand, and in the garden a pagoda 200 m high that broke in two and was mended with gold.
## The garden wants everything to be beautiful: its sand rises in waves, breaks over the streets, and sets the houses down again like stones, each with its raked rings. What it breaks it mends with gold. The town is the same on both sides, but for a few people.
## You come through the great gate at +Z and walk down to the red gates that lead over the sand. The town is flat at y = 0; `ground(x, z)` gives the hills and the canal. The sand between the waves and the pagoda is wide and open.

const PAGODA := Vector3(0, 6, -150)
const SEA := 101.0                         # how far the open sand reaches from the pagoda's middle
const STREETS := [0.0, 30.0, 60.0]         # x of the streets that run down to the sand, on either side
const ACROSS := [4.0, 62.0]                # z of the streets across
const CANAL := 34.0
const GATE := 84.0
## Houses that the sand carried off: what, x, z, how they lean, how deep they sank. On both sides.
const CAUGHT := [["machi_b", 34, -92, 0.24, 1.2], ["machi_c", 62, -112, -0.30, 2.0], ["store", 66, -152, 0.20, 1.4], ["machi_a", 55, -188, -0.22, 1.0], ["machi_c", 24, -212, 0.18, 1.2]]
const STONES := [[19, -84, 0.8], [47, -98, 0.7], [49, -118, 1.0], [60, -132, 1.3], [56, -166, 1.6], [68, -172, 0.8], [40, -204, 1.1]]
var shade := Color(0.66, 0.58, 0.74)

func ground(x: float, z: float) -> float:
	var y := -2.6 * smoothstep(4.6, 4.3, absf(z - CANAL)) * smoothstep(118.0, 112.0, absf(x))
	var out := maxf(absf(x) - 84.0 - 30.0 * smoothstep(-20.0, -90.0, z), maxf(z - 108.0 - 30.0 * smoothstep(34.0, 12.0, absf(x)), -z - 262.0))
	return y + 62.0 * smoothstep(0.0, 130.0, out) * (0.62 + 0.38 * cos(x * 0.045) * cos(z * 0.05) + 0.16 * cos(x * 0.13) * sin(z * 0.11))
func far(x: float, z: float) -> float: return Vector2(x, z - PAGODA.z).length()
## How far a place lies inside the sand, in metres: the round garden, and what ran up the streets.
func sandy(x: float, z: float) -> float:
	var best := 124.0 - far(x, z) + 3.0 * sin(absf(x) * 0.31)
	for s: float in STREETS: if s > 0.0: best = maxf(best, minf(7.0 - 0.16 * (z + 30.0) - absf(absf(x) - s + 2.0 * sin(z * 0.2)), 26.0 - z))
	return best
func way(x: float, z: float) -> float:
	var best := 6.0 - absf(x)
	for s: float in STREETS: best = maxf(best, 3.6 - absf(absf(x) - s))
	for a: float in ACROSS: best = maxf(best, 3.6 - absf(z - a))
	best = maxf(best, 3.0 - absf(absf(z - CANAL) - 7.4))
	return minf(maxf(best, 13.0 - Vector2(x, z - 62.0).length()), minf(78.0 - absf(x) if absf(x) > 8.0 else 99.0, 150.0 - z))

func _ready() -> void:
	_air()
	_load(["kyoto", "castle", "salvador", "railtown", "props", "things"])
	_looks()
	_land()
	_town()
	_garden()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lamp", "gold", "wood", "dark", "cloth", "roof2", "trim", "moss", "deck"] or n in ["mend", "petal"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("kyo_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("f0c8a0")
	env.fog_depth_begin = 160.0
	env.fog_depth_end = 720.0
	env.fog_density = 0.5
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 34, 0)
	sun.light_color = Color("ffe2b8")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _mended(tint: String, dark: Color, cell: float, wide: float) -> Material:
	var key := ["mended", tint, dark, cell, wide]
	if not mixed.has(key): mixed[key] = Looks.shader("kyo_mended.gdshader", {"tint": Color(tint), "shade": dark, "cell": cell, "wide": wide})
	return mixed[key]
func _looks() -> void:
	var red := _c("d8402c", Color(0.66, 0.42, 0.52)); var gold := _c("f0b030", Color(0.86, 0.62, 0.52), {"gloss": 0.9}); var white := _c("fff4e2", Color(0.74, 0.68, 0.84)); var wood := _c("5c3430", shade); var tile := _c("5a6880", shade); var tile2 := _c("414c66", shade); var stone := _c("b4aca8", shade); var dark := _c("33262e", shade); var paper := _glow("ffd894", 1.05)
	var kind := {"": white, "wood": wood, "stone": stone, "roof": tile, "roof2": tile2, "glass": paper, "lamp": _glow("ff7a3a", 1.25), "cloth": _c("33508c", shade), "dark": dark, "red": red, "gold": gold, "trim": _c("d8ccc0", shade), "moss": _c("7c9a3c", Color(0.52, 0.60, 0.62)), "leaf": _c("3c7a54", Color(0.46, 0.56, 0.66)), "deck": _c("b4704c", shade)}
	for n: String in parts:
		for k: String in ["machi_a", "machi_b", "machi_c", "machi_d", "store", "sanmon", "torii", "lantern", "redbridge", "pine", "umbrella", "fence", "pagoda", "pagodb"]:
			var part := n.trim_prefix(k).trim_prefix("_"); if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	for k in "abc": look["rock" + k] = _mended("8c8a98", shade, 2.6, 0.10); look["rock" + k + "_moss"] = kind["moss"]
	for k in ["pagoda", "pagodb"]: look.merge({k: _mended("fff2dc", Color(0.76, 0.66, 0.80), 17.0, 0.5), k + "_stone": _mended("a8a0a8", shade, 13.0, 0.40), k + "_roof": _mended("46586c", shade, 19.0, 0.46), k + "_roof2": _c("37445a", shade), k + "_glass": _glow("ffc068", 1.0)}, true)
	look.merge({"mend": _glow("ffb52e", 1.2), "lantern": stone, "oak_wood": wood, "sign": wood, "sign_paw": gold, "post": wood, "crate": _c("b88858", WOOD), "barrel": _c("98684a", WOOD), "hoops": dark, "baskets": _c("c89858", WOOD), "beam": wood}, true)

func _axis(from: float, to: float, low: float, high: float) -> PackedFloat32Array:      # a net, fine in the town and coarse in the hills
	var all := PackedFloat32Array(); var at := from
	while at < to: all.append(at); at += 1.0 + maxf(0.0, maxf(low - at, at - high)) * 0.05
	all.append(to)
	return all
func _land() -> void:
	var xs := _axis(-300, 300, -84.0, 84.0); var zs := _axis(-400, 320, -72.0, 100.0); var n := xs.size(); var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in zs:
		for x in xs: st.set_normal(Vector3(ground(x - 0.5, z) - ground(x + 0.5, z), 1.0, ground(x, z - 0.5) - ground(x, z + 0.5)).normalized()); st.set_color(Color(0.5 + 0.1 * way(x, z), 0.5 + 0.1 * sandy(x, z), 0)); st.add_vertex(Vector3(x, ground(x, z), z))
	for j in zs.size() - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + 1, a + n, a + 1, a + n + 1, a + n]: st.add_index(k)
	var isles := PackedVector3Array()                         # around these the sand is raked in rings
	for s in [-1.0, 1.0]:
		for c in CAUGHT: isles.append(Vector3(s * c[1], c[2], 11.0))
		for r in STONES: isles.append(Vector3(s * r[0], r[1], 4.0 + 4.0 * r[2]))
	_mesh(st, Looks.shader("kyo_ground.gdshader", {"isles": isles, "many": isles.size(), "heart": Vector2(PAGODA.x, PAGODA.z)}))
	var water := MeshInstance3D.new()
	water.mesh = PlaneMesh.new()
	water.mesh.size = Vector2(228, 9.0)
	water.position = Vector3(0, -1.1, CANAL)
	water.material_override = Looks.shader("sea.gdshader", {"clear": Color("8fd8d0"), "mid": Color("4ca8b4"), "deep": Color("3c88a4"), "haze": Color("f0c8a0")})
	add_child(water)

func _home(kind: String, at: Transform3D, i: int, gold := false) -> void:
	var cloth: String = ["33508c", "b8342c", "4c7a4c", "7a3c6c"][i % 4]; var wall: String = ["fff4e2", "f0dcb4", "f6e8d0"][i % 3]
	for n: String in parts:
		if n != kind and not n.begins_with(kind + "_"): continue
		var mat: Material = look[n]
		if n == kind: mat = _mended(wall, Color(0.74, 0.68, 0.84), 3.4, 0.08) if gold else _c(wall, Color(0.74, 0.68, 0.84))
		elif n.ends_with("_cloth"): mat = _c(cloth, shade)
		elif n.ends_with("_roof") and gold: mat = _mended("5a6880", shade, 4.2, 0.09)
		_hold(n, mat, at)
func _town() -> void:
	var wide := {"machi_a": 3.3, "machi_b": 4.8, "machi_c": 4.0, "machi_d": 3.8, "store": 3.8}; var n := 0
	for street: float in STREETS:
		for side: float in ([1.0] if street == 0.0 else [-1.0, 1.0]):
			var x: float = street + side * ((6.0 if street == 0.0 else 3.6) + 5.8); var z := -27.0; n = int(street) + int(side)
			while z < 104.0:
				var kind: String = ["machi_b", "machi_a", "machi_c", "machi_a", "machi_b", "machi_d", "machi_c", "store"][posmod(n * 3, 8)]; var w: float = wide[kind]; z += w; n += 1
				var clear := absf(z - CANAL) > 10.8 + w
				for a: float in ACROSS: clear = clear and absf(z - a) > 3.4 + w
				if street == 0.0: clear = clear and absf(z - GATE) > 6.5 + w and absf(z - 62.0) > 12.0 + w
				if clear:
					for s: float in [-1.0, 1.0]:                # what stands on one side stands on the other
						var turn: float = -side * s * PI / 2; var sunk := z < 0.0; var at := Transform3D(Basis(Vector3.UP, turn), Vector3(s * x, ground(s * x, z), z))
						if sunk: at = Transform3D(Basis(Vector3.BACK, -s * 0.10 * sin(n * 2.1)) * Basis(Vector3.RIGHT, 0.20 + 0.08 * sin(n)) * at.basis, at.origin - Vector3(0, 0.6 + 0.5 * absf(sin(n)), 0))
						_home(kind, at, n, sunk); placed.append([s * x, z, turn, w - 0.5, 4.2, at.origin.y])
				z += w + 0.25
	put("sanmon", Vector3(0, 0, GATE))
	for s in [-1.0, 1.0]:
		for i in 5: put("fence", Vector3(s * (16.0 + i * 6.0), 0, GATE))
		for x: float in STREETS: put("redbridge", Vector3(s * x, 0, CANAL)) if x > 0.0 else null
		for z in [76.0, 53.0, 46.0, 22.0, 14.0, -4.0, -12.0]: _on("lantern", s * 5.0, z, 0.0, 1.15)
		for z in [72.0, 52.0, 24.5, -4.0]: _tree(s * 7.6, z, n + int(z), 0.72)
		for z in [27.6, 40.4]: for i in 5: _tree(s * (17.0 + i * 15.0), z, i + 3, 0.8)
		_on("umbrella", s * 9.2, 57.0, s * PI / 2 * -1.0, 1.1); _on("umbrella", s * 9.4, 66.5, -s * 1.3, 1.1)
		for i in 5: _light(Vector3(s * 4.0, 3.2, 72.0 - i * 22.0), 13.0, 0.5, "ff9a50")
	put("redbridge", Vector3(0, 0, CANAL), 0.0, 1.0, {}, null, [], Vector3(1.5, 1.0, 1.0))
	put("sign", Vector3(-7.6, 3.4, 56.4), 0.6, 1.5, {"_moon": null}); put("post", Vector3(-7.6, 0.0, 55.8))      # here monsters are exchanged
	for c in [["crate", 8.6, 69.5, 0.3], ["barrel", -9.0, 69.0, 0.0], ["hoops", -9.0, 69.0, 0.0], ["baskets", 9.8, 55.0, 1.0], ["crate", -9.4, 54.2, 0.8]]: _on(c[0], c[1], c[2], c[3], 1.2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 420:                                                # the hills in autumn
		var x := rng.randf_range(70, 230); var z := rng.randf_range(-300, 190); if ground(x, z) < 2.0 or ground(x, z) > 60.0: continue
		var size := rng.randf_range(1.3, 2.9)
		for s in [-1.0, 1.0]:
			if i % 4 == 0: _on("pine", s * x, z, i, size * 0.9)
			else: _tree(s * x, z, i, size)
func _tree(x: float, z: float, i: int, size: float) -> void: put("oak", Vector3(x, ground(x, z), z), i * 1.7, size, {"_leaf": _c(["d8342c", "e8622c", "c42438", "f09a34"][posmod(i, 4)], Color(0.66, 0.42, 0.56))})

func _garden() -> void:
	var tilt := Transform3D(Basis(Vector3.BACK, -0.050) * Basis(Vector3.RIGHT, 0.012), PAGODA + Vector3(4.6, 1.0, 1.6))      # the piece that slid off
	put("pagoda", PAGODA); put("mend", PAGODA); _hold_all("pagodb", tilt)
	var size := [0.9, 0.98, 1.08, 1.22, 1.45, 1.85, 2.5, 3.6]; var at := [-19.0, -26.0, -33.0, -40.5, -48.5, -57.5, -69.0, -84.0]
	for i in 8: put("torii", Vector3(0, 0, at[i]), 0.0, size[i])
	for i in 22: _box(Vector3(-2.1 + 0.12 * sin(i * 3.0), -0.3, -16.0 - i * 3.6), Vector3(2.1 + 0.12 * sin(i * 5.0), 0.22, -13.0 - i * 3.6), _c("cfc4c0", shade))
	for s: float in [-1.0, 1.0]:
		for i in CAUGHT.size():
			var c: Array = CAUGHT[i]; _home(c[0], Transform3D(Basis(Vector3.BACK, s * c[3]) * Basis(Vector3.RIGHT, 0.14 * sin(i * 2.0)) * Basis(Vector3.UP, s * (0.4 + i)), Vector3(s * c[1], -c[4], c[2])), i, true)
			placed.append([s * c[1], c[2], s * (0.4 + i), 4.0, 4.0, 0.0])
		for i in STONES.size(): var r: Array = STONES[i]; put("rock" + "abc"[i % 3], Vector3(s * r[0], -0.3, r[1]), s * i * 1.3, r[2] * 1.5)
		put("pine", Vector3(s * 46, 0.0, -106), s, 1.2); put("pine", Vector3(s * 68, 0.0, -134), s, 1.5)
		for w in [[0.115, 0.62, 108.0, 43.0], [0.56, 1.02, 110.0, 35.0], [0.94, 1.44, 107.0, 42.0], [1.38, 1.86, 110.0, 32.0], [1.80, 2.4, 106.0, 30.0], [0.16, 0.34, 128.0, 13.0], [0.43, 0.60, 141.0, 8.0]]: _wave(s, w[0], w[1], w[2], w[3])
		_home("machi_c", Transform3D(Basis(Vector3.BACK, -s * 0.55) * Basis(Vector3.RIGHT, 0.5), Vector3(s * 38, 42.5, -49)), 3, true)      # borne on the crests
		_home("machi_a", Transform3D(Basis(Vector3.BACK, s * 0.35) * Basis(Vector3.RIGHT, 0.7), Vector3(s * 77, 34.0, -74)), 1, true)
		_toss("redbridge", Vector3(s * 24, 36.0, -48.0), Vector3(0.5, s * 1.0, s * 0.3))
## A wave of sand that stands still, between two angles of the round garden (0 looks at the town), about to break outwards.
func _wave(side: float, from: float, to: float, r: float, tall: float) -> void:
	var prof := [[-1.25, 0.0], [-0.95, 0.09], [-0.68, 0.27], [-0.44, 0.52], [-0.22, 0.80], [0.0, 0.98], [0.30, 1.0], [0.56, 0.90], [0.74, 0.70], [0.78, 0.50], [0.60, 0.66], [0.38, 0.74], [0.16, 0.66], [0.02, 0.46], [0.0, 0.24], [0.12, 0.06], [0.34, -0.04]]
	var n := maxi(24, int((to - from) * r / 0.8)); var m := prof.size(); var P := []; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n + 1:
		var t := float(i) / n; var a := lerpf(from, to, t); var h := tall * pow(sin(PI * pow(t, 0.8)), 0.62) * (1.0 + 0.05 * sin(a * 40.0)) + 0.02; var claw := 0.75 + 0.5 * absf(fposmod(i * 0.23, 1.0) - 0.5) * 2.0 + 0.16 * sin(i * 1.9); var row := []
		for j in m:
			var q: Array = prof[j]; var f := exp(-pow((j - 9.0) / 1.3, 2.0)); var rr: float = r + h * (q[0] * 0.9 + 0.16 * f * (claw - 0.7)); var y: float = h * (q[1] - 0.20 * f * (claw - 0.7)) - 0.15
			row.append(Vector3(side * rr * sin(a), y, PAGODA.z + rr * cos(a)))
		P.append(row)
	for i in n + 1:
		for j in m:
			var u: Vector3 = P[mini(i + 1, n)][j] - P[maxi(i - 1, 0)][j]; var v: Vector3 = P[i][mini(j + 1, m - 1)] - P[i][maxi(j - 1, 0)]
			st.set_normal((v.cross(u) * side).normalized()); st.set_uv(Vector2(lerpf(from, to, float(i) / n) * r, float(j) / (m - 1))); st.add_vertex(P[i][j])
	for i in n:
		for j in m - 1:
			var a := i * m + j; var q := [a, a + 1, a + m, a + 1, a + m + 1, a + m]
			if side > 0.0: q.reverse()
			for k in q: st.add_index(k)
	_mesh(st, Looks.shader("kyo_wave.gdshader"))
