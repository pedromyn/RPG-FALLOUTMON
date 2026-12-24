extends "res://showcase/season_tree.gd"
## The way from the village under the castle to Svalbard, a design: four snow globes as big as a quarter of a town stand in a row over the clouds, and the way goes through them. Each keeps one moment for ever:
## petals that do not land, leaves that do not fall, the first snow; the last one has been broken open by the violet ice, and winter runs out of it. The tree of seasons (season_tree.gd) stands beside them.
## You walk along -Z, from START to END. `GLOBES` are z of the middle, x and what is kept in it; the floor of each is at `line(z).y`.

const START := 230.0
const END := -230.0
const REACH := 47.0                                                  # radius of the glass
const DEEP := 11.0                                                   # how far the floor lies below its middle
const FLOOR := 45.7                                                  # radius of the floor
const GLOBES := [[151, 5], [50, -7], [-51, 6], [-152, -4]]
const LEVELS := [[215, 0], [198, 3], [106, 3], [95, 6], [5, 6], [-6, 9], [-96, 9], [-107, 6], [-198, 6], [-215, 2]]
const SOIL := [{"b1": "7cb84c", "b2": "90c454", "b3": "acd060", "broad": "e0c8a8", "brock": "9a7060", "bkind": 1}, {"b1": "d89840", "b2": "e4ac48", "b3": "c8803c", "broad": "c8a488", "brock": "8c6458", "bkind": 1}, {"b1": "e4ecfa", "b2": "d4def4", "b3": "f4f8ff", "broad": "a8b0d0", "brock": "7c80a8", "bkind": 1, "gloom": Vector3(0.56, 0.60, 0.84)}, {"b1": "dce4fc", "b2": "c8d0f4", "b3": "f0f4ff", "broad": "9498c8", "brock": "6c5c9c", "bkind": 2, "gloom": Vector3(0.52, 0.54, 0.84)}]
const WOODS := ["b8704c", "8c4c40", "5c6494", "4c4478"]

func line(z: float) -> Vector3:
	if z > 900.0: return climb(CLIMB - z)
	return Vector3(_levels(z, [[222, 0], [200, 5], [106, 5], [94, -7], [6, -7], [-6, 6], [-96, 6], [-108, -4], [-198, -4], [-220, 0]]) + 7.0 * _bend(z), _levels(z, LEVELS), z)
func _bend(z: float) -> float:
	for g in GLOBES: if absf(z - g[0]) < 44.0: return sin((z - g[0]) / 44.0 * PI) * (1.0 if g[1] > 0 else -1.0)
	return 0.0
func hour_at(z: float) -> float:
	if z > 900.0: return 0.06 + 0.88 * smoothstep(0.0, 1.0, (CLIMB - z) / trail.size())
	return 0.03 + 0.97 * clampf((190.0 - z) / 350.0, 0.0, 1.0)
func set_hour(h: float) -> void: super.set_hour(h); _tint_clouds(h)
func _mid(i: int) -> Vector3: return Vector3(GLOBES[i][1], _levels(GLOBES[i][0], LEVELS) + DEEP, GLOBES[i][0])
const LANE := 156.0                                                   # z of the lane from the first globe to the tree
func _off(x: float, z: float, i: int) -> float: var off := absf(x - line(z).x); return minf(off, absf(z - LANE)) if i == 0 and x < line(z).x else off      # metres from the middle of a road
func high(x: float, z: float, i: int) -> float:
	var d := Vector2(x - GLOBES[i][1], z - GLOBES[i][0]).length() / FLOOR; var off := _off(x, z, i); var rim := smoothstep(1.0, 0.82, d)
	return _levels(GLOBES[i][0], LEVELS) - 0.05 + (6.5 * smoothstep(9.0, 30.0, off) * (0.7 + 0.3 * sin(x * 0.12 + z * 0.10 + i)) + 0.5 * sin(x * 0.2) * sin(z * 0.23) * smoothstep(5.0, 9.0, off)) * rim

func _ready() -> void:
	_heaven("march_sky.gdshader", [[0.0, Vector3(-46, 40, 0), "fff4dc", 1.0, "cfe0ea", 200, 800], [0.38, Vector3(-32, 50, 0), "ffdcb0", 1.0, "e0c4c0", 170, 740], [0.7, Vector3(-34, 40, 0), "ccc8f8", 0.95, "7c80b8", 140, 680], [1.0, Vector3(-42, 28, 0), "c4d8ff", 0.95, "4a5a98", 110, 620]])
	_cloud_sea(-58.0, ["a8bce0", "d0def4", "ffffff", "dceaf4"], ["2c3470", "44509c", "7c84cc", "4a5a98"])
	_trace(); _load(["railtown", "wayside"]); look["beam"] = _c("8a5a40", WOOD); parts["cube"] = BoxMesh.new(); parts["disc"] = CylinderMesh.new(); parts["disc"].top_radius = 1.0; parts["disc"].bottom_radius = 1.0; parts["disc"].height = 1.0; parts["disc"].radial_segments = 28
	_borrow("cas", "castle_town", ["castle", "salvador", "railtown", "props", "things"]); _borrow("fro", "frost_town", ["frost", "salvador", "railtown", "props", "things"]); _borrow("kyo", "kyoto_town", ["kyoto", "castle", "salvador", "railtown", "props", "things"])
	for i in 4: _globe(_mid(i), REACH, WOODS[i], i)
	_doors()
	_spring()
	_autumn()
	_first_snow()
	_broken()
	_others()
	_tree()
	_ends()
	_done()
	set_hour(0.03)

func _drum(at: Vector3, low: float, up: float, r0: float, r1: float, mat: Material) -> void:
	var key := "drum%.3f" % (r1 / r0); if not parts.has(key): var c := CylinderMesh.new(); c.bottom_radius = 1.0; c.top_radius = r1 / r0; c.height = 1.0; c.radial_segments = 56; c.rings = 1; parts[key] = c
	_hold(key, mat, Transform3D(Basis.from_scale(Vector3(r0, up - low, r0)), Vector3(at.x, (low + up) / 2.0, at.z)))
## A globe on its turned stand. i: which of the four it is, or -1.
func _globe(mid: Vector3, r: float, wood: String, i: int) -> void:
	var s := r / REACH; var y := mid.y - DEEP * s; var g := Color(0.60, 0.50, 0.70); var w := _c(wood, g); var w2 := _c(Color(wood).darkened(0.22).to_html(false), g); var gold := _c("f0b040", Color(0.86, 0.66, 0.60), {"gloss": 0.8}); var f := FLOOR * s
	for q in [[-1.8, -0.75, 1.0, 1.0, gold], [-4.6, -1.8, 1.05, 1.02, w], [-5.6, -4.6, 1.08, 1.08, gold], [-13.0, -5.6, 0.84, 1.03, w2], [-14.2, -13.0, 0.88, 0.88, gold], [-23.0, -14.2, 0.62, 0.84, w], [-24.0, -23.0, 0.66, 0.66, gold], [-52.0, -24.0, 0.80, 0.50, w2], [-90.0, -52.0, 1.0, 0.80, w]]: _drum(Vector3(mid.x, 0, mid.z), y + q[0] * s, y + q[1] * s, q[2] * f, q[3] * f, q[4])
	for k in 28: var a := k * TAU / 28.0; _hold("cube", gold, Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI / 4) * Basis.from_scale(Vector3(1.5, 1.5, 0.5) * s), Vector3(mid.x + f * 1.045 * sin(a), y - 2.7 * s, mid.z + f * 1.045 * cos(a))))
	var ball := MeshInstance3D.new(); var m := SphereMesh.new(); m.radius = r; m.height = r * 2.0; m.radial_segments = 96; m.rings = 48; ball.mesh = m; ball.position = mid
	var p := {"mid": mid, "reach": r, "foot": y - 1.0 * s, "door1": Vector3(0, -900, 0), "door2": Vector3(0, -900, 0), "door3": Vector3(0, -900, 0)}
	if i >= 0: p.door1 = line(mid.z + 45.4) + Vector3(0, 1.6, 0); p.door2 = line(mid.z - 45.4) + Vector3(0, 1.6, 0); p.door3 = Vector3(-40.1, 4.6, LANE) if i == 0 else p.door3; p["broken"] = 0.62 if i == 3 else 0.0
	ball.material_override = Looks.shader("globe_glass.gdshader", p); add_child(ball)
	if i < 0: return
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rings := 30; var arcs := 72      # its floor
	for j in rings + 1: for k in arcs + 1: var a := k * TAU / arcs; var x := mid.x + f * j / rings * sin(a); var z := mid.z + f * j / rings * cos(a); st.set_color(Color(clampf(0.5 + 0.1 * (3.4 - _off(x, z, i)), 0.0, 1.0), 0, 0)); st.add_vertex(Vector3(x, high(x, z, i), z))
	for j in rings: for k in arcs: var a := j * (arcs + 1) + k; for v in [a, a + 1, a + arcs + 1, a + 1, a + arcs + 2, a + arcs + 1]: st.add_index(v)
	st.generate_normals(); var soil: Dictionary = SOIL[i].duplicate(); soil.merge({"z0": 900.0, "z1": 800.0}); _mesh(st, _soil(soil))
func _doors() -> void:                                          # golden arches in the glass, and bridges between
	var gold := _c("f0b040", Color(0.86, 0.66, 0.60), {"gloss": 0.8})
	for i in 4:
		for e: float in [-1.0, 1.0]:
			var z: float = GLOBES[i][0] + e * 45.4; var p := line(z) + Vector3(0, 1.6, 0); var pts := []; for k in 17: var a := lerpf(-0.42, PI + 0.42, k / 16.0); pts.append(p + Vector3(cos(a) * 6.1, sin(a) * 6.1, 0))
			_tube(pts, func(_t: float) -> float: return 0.55, gold, 8, 2); for k in 3: _hold("cube", gold, Transform3D(Basis(Vector3.BACK, PI / 4) * Basis.from_scale(Vector3(1.4, 1.4, 1.4) * (1.0 if k == 1 else 0.7)), p + Vector3((k - 1) * 3.0, 6.3 - 0.9 * absf(k - 1.0), 0)))
	var lane := []; for k in 17: var a := lerpf(-0.42, PI + 0.42, k / 16.0); lane.append(Vector3(-40.1, 4.6 + sin(a) * 6.1, LANE + cos(a) * 6.1))
	_tube(lane, func(_t: float) -> float: return 0.55, gold, 8, 2)
	for q in [[222.0, 194.0], [108.0, 93.0], [7.0, -8.0], [-94.0, -109.0], [-195.0, -224.0]]:
		var z: float = q[0]; var i := 0
		while z > q[1]:
			var a := (line(z - 0.4) - line(z + 0.4)).normalized(); var s := a.cross(Vector3.UP).normalized(); _cube(Basis(s, s.cross(a), -a), line(z) + Vector3(0, -0.12, 0), Vector3(6.4, 0.3, 1.02), _c(["b07858", "9c6850", "bc8864"][i % 3], Color(0.60, 0.50, 0.68)))
			for e: float in [-1.0, 1.0]: _cube(Basis(s, s.cross(a), -a), by(z, e * 3.2, 1.2), Vector3(0.18, 0.18, 1.1), gold); if i % 4 == 0: _cube(Basis(s, s.cross(a), -a), by(z, e * 3.2, 0.5), Vector3(0.26, 1.7, 0.26), gold)
			z -= 0.98; i += 1

## Whatever was in the air when the moment was caught.
func _caught(i: int, count: int, tints: Array, size: float) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 60 + i; var mid := _mid(i)
	for k in count:
		var a := rng.randf() * TAU; var r := 42.0 * sqrt(rng.randf()); var top := sqrt(maxf(0.0, 44.0 * 44.0 - r * r)); var y := rng.randf_range(-DEEP + 1.5, top); var p := mid + Vector3(r * sin(a), y, r * cos(a)); if absf(p.x - line(p.z).x) < 3.0 and y < -DEEP + 6.0: continue
		var s := size * rng.randf_range(0.6, 1.5); _hold("cube", tints[k % tints.size()], Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * 6.0) * Basis.from_scale(Vector3(s, s * 0.12, s * 0.7)), p))
func _place(i: int, what: String, right: float, z: float, around := 0.0, s := 1.0, more := {}) -> void: var x := by(z, right).x; put(what, Vector3(x, high(x, z, i) - 0.25, z), turn(z) + around, s, more)
func _grove(i: int, count: int, what: Callable) -> void:
	for k in count:
		var a := k * 2.399 + i; var r := 11.0 + 31.0 * sqrt(fmod(k * 0.618, 1.0)); var x: float = GLOBES[i][1] + r * sin(a); var z: float = GLOBES[i][0] + r * cos(a); if i == 0 and x < 0.0 and absf(z - LANE) < 8.0: continue
		if absf(x - line(z).x) > 18.5 or absf(x - line(z).x) > 7.5 and k % 5 == 0 and absf(z - GLOBES[i][0]) > 24.0: what.call(Vector3(x, high(x, z, i) - 0.2, z), k)
func _house(i: int, kind: String, right: float, z: float, tone: int) -> void:
	_place(i, "cas:home_" + kind, right, z, -signf(right) * PI / 2, 0.92, {"": _c(["fff0d8", "f4dcb4", "f8d8c4"][tone % 3], WALL), "_roof": _c(["c4583c", "d0703c", "5a7a9c"][tone % 3], WALL), "_roof2": _c(["a44434", "b0582c", "48648a"][tone % 3], WALL)})

func _spring() -> void:
	for h in [["a", -11, 166, 0], ["b", 12, 160, 1], ["c", -12, 146, 2], ["e", 11.5, 140, 0]]: _house(0, h[0], h[1], h[2], h[3])
	var at := Vector3(32, high(32, 166, 0) - 0.3, 166); put("cas:windmill", at, -0.9, 1.1); _all("cas:sails", Transform3D(Basis(Vector3.UP, -0.9) * Basis.from_scale(Vector3.ONE * 1.1), at + Basis(Vector3.UP, -0.9) * Vector3(0, 14.5, 4.4) * 1.1) * Transform3D(Basis(Vector3.BACK, 0.4), Vector3.ZERO))
	_grove(0, 70, func(p: Vector3, k: int) -> void: put("cas:oak", p, k, 0.8 + 0.2 * (k % 4), {"_leaf": _c(["ffa8c4", "ffc4d4", "f888b0", "88c454"][k % 4], Color(0.70, 0.58, 0.72)), "_wood": look["beam"]}))
	for k in 60: var a := k * 2.399; var r := 7.0 + 0.55 * k; var x := 5.0 + r * sin(a); var z := 151.0 + r * cos(a); if absf(x - line(z).x) > 4.5: _hold("cas:oak_leaf", _c(["ff7a9a", "ffe070", "ffffff", "8cc450"][k % 4], Color(0.62, 0.58, 0.72)), Transform3D(Basis().scaled(Vector3.ONE * (0.12 + 0.05 * (k % 3))), Vector3(x, high(x, z, 0) - 0.3, z)))
	_caught(0, 520, [_c("ff9cc0", Color(0.8, 0.7, 0.8)), _c("ffd4e0", Color(0.8, 0.7, 0.8)), _c("ffffff", Color(0.8, 0.7, 0.8))], 0.5)
	for z: float in [186, 170, 154, 138, 122]: for s: float in [-1.0, 1.0]: _place(0, "cas:lamp3", s * 4.4, z)
func _autumn() -> void:
	_place(1, "cas:church", -20, 40, 1.4, 0.62); for h in [["d", 12, 64, 1], ["a", 11.5, 46, 0], ["b", -12, 68, 1], ["c", 12, 28, 2]]: _house(1, h[0], h[1], h[2], h[3])
	_grove(1, 74, func(p: Vector3, k: int) -> void: put("cas:oak", p, k, 0.9 + 0.2 * (k % 4), {"_leaf": _c(["e87830", "d84c34", "f4b83c", "c85c38"][k % 4], Color(0.62, 0.46, 0.60)), "_wood": look["beam"]}))
	_caught(1, 560, [_c("f08030", Color(0.74, 0.56, 0.62)), _c("e04c34", Color(0.74, 0.56, 0.62)), _c("ffc848", Color(0.78, 0.62, 0.62))], 0.62)
	for z: float in [84, 68, 52, 36, 20]: for s: float in [-1.0, 1.0]: _place(1, "cas:lamp3", s * 4.4, z)
	_light(line(50) + Vector3(0, 5, 0), 30.0, 0.7, "ffb860")
func _first_snow() -> void:
	for h in [["b", -12, -34, "b8443c"], ["d", 12, -40, "3c6c8c"], ["a", -11, -54, "d89a3c"], ["c", 12.5, -60, "e8dcc8"], ["a", 11, -78, "4c8468"]]: _place(2, "fro:cabin_" + h[0], h[1], h[2], -signf(h[1]) * PI / 2, 0.95, {"": _c(h[3], Color(0.50, 0.52, 0.88))})
	_grove(2, 66, func(p: Vector3, k: int) -> void: put("fro:fir", p, k, 0.9 + 0.25 * (k % 4)))
	_caught(2, 900, [_c("ffffff", Color(0.8, 0.84, 1.0))], 0.34)
	_place(2, "fro:fire", 7.0, -68); _light(line(-68) + Vector3(7, 3, 0), 26.0, 1.2, "ff9c48")
	for z: float in [-18, -34, -50, -66, -82]: for s: float in [-1.0, 1.0]: _place(2, "fro:lamp3", s * 4.4, z, s)
	for q in [[27, -84, 0.7], [31, -76, 0.9], [-30, -88, 0.6]]: _toss("fro:bloomb", Vector3(q[0], high(q[0], q[1], 2) - 0.5, q[1]), Vector3(0, q[0], 0), {}, q[2])      # it has begun
func _broken() -> void:
	var mid := _mid(3)
	for h in [["b", -12, -134, "b8443c"], ["c", 13, -140, "e8dcc8"], ["a", -13, -166, "3c6c8c"], ["d", 12, -172, "d89a3c"]]: var x := by(h[2], h[1]).x; _all("fro:cabin_" + h[0], Transform3D(Basis.from_euler(Vector3(0.14 * sin(h[2]), turn(h[2]) - signf(h[1]) * PI / 2, 0.2 * cos(h[2]))), Vector3(x, high(x, h[2], 3) + 0.9 + 1.6 * absf(sin(h[2])), h[2])), {"": _c(h[3], Color(0.50, 0.52, 0.88))}); for k in 3: _toss("fro:spike" + "abc"[k], Vector3(x + 2.5 * sin(k * 2.1), high(x, h[2], 3) - 1.0, h[2] + 2.5 * cos(k * 2.1)), Vector3(0.2 * sin(k), k, 0.2 * cos(k)), {}, 0.6)
	_grove(3, 66, func(p: Vector3, k: int) -> void:
		if k % 3 == 0: put("fro:fir", p, k, 1.1)
		else: _toss("fro:" + ("bloom" if k % 3 == 1 else "spike") + "abc"[k % 3], p - Vector3(0, 0.6, 0), Vector3(0.12 * sin(k), k, 0.12 * cos(k)), {}, 0.5 + 0.35 * (k % 4)))
	for b in [[-26, -10, 0.35, 0.80, -0.30, 0.10], [27, -14, -0.5, 0.92, 0.32, 0.0], [-18, -32, 0.1, 0.72, -0.16, -0.25], [30, 12, -1.0, 0.62, 0.40, 0.1], [-33, 16, 1.0, 0.58, -0.42, 0.1]]: _toss("fro:blade" + "abc"[absi(int(b[0])) % 3], mid + Vector3(b[0], -DEEP - 5.0, b[1]), Vector3(b[5], b[2], -b[4]), {}, b[3])
	var rng := RandomNumberGenerator.new(); rng.seed = 8; var glass := Looks.shader("glow.gdshader", {"tint": Color("d4e8ff"), "power": 0.95})
	parts["shardlet"] = PrismMesh.new(); parts["shardlet"].size = Vector3(1.0, 1.4, 0.05)
	for k in 170:
		var d := Vector3(rng.randfn(), absf(rng.randfn()) + 0.2, rng.randfn()).normalized(); var p := mid + d * (REACH + 1.0 + 34.0 * pow(rng.randf(), 2.0))
		if absf(p.x - line(p.z).x) < 6.0 and p.y < mid.y: continue
		_hold("shardlet", glass, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * 6.0).scaled(Vector3.ONE * rng.randf_range(0.6, 4.2)), p))      # the pieces hang where they flew
	_caught(3, 700, [_c("ffffff", Color(0.8, 0.84, 1.0))], 0.34); for l in [[-14, -20], [16, 4], [-12, 22]]: _light(mid + Vector3(l[0], -5, l[1]), 28.0, 1.0, "b45cff")
	for z: float in [-120, -136, -152, -168, -184]: for s: float in [-1.0, 1.0]: _place(3, "fro:lamp3", s * 4.4, z, s)

## More globes all round, small and large, each with something in it.
func _others() -> void:
	for q in [[-120, -14, 250, 24, 0], [92, -6, 128, 27, 1], [-300, -10, -60, 29, 2], [84, 34, 44, 20, 3], [-320, 20, 60, 21, 4], [98, 4, -44, 30, 5], [-250, 0, -130, 28, 6], [88, 36, -128, 22, 5], [-150, 24, -250, 23, 6], [150, 20, 90, 34, 0], [-270, 0, 200, 36, 1], [158, 34, -100, 36, 6], [-165, 10, -150, 34, 5]]:
		var r: float = q[3]; var mid := Vector3(q[0], q[1], q[2]); var s := r / REACH; var y := mid.y - DEEP * s; _globe(mid, r, WOODS[clampi(int(2.0 - q[2] / 70.0), 0, 3)], -1); var cold: bool = q[2] < 0; _drum(mid, y - 1.8 * s, y + 0.25, FLOOR * s * 0.99, FLOOR * s * 0.99, _c("e8f0ff" if cold else "8cbc50", Color(0.58, 0.60, 0.80)))
		var o := Vector3(mid.x, y + 0.2, mid.z)
		match int(q[4]):
			0: var at := o; put("cas:windmill", at, signf(-q[0]) * PI / 2, 1.0); _all("cas:sails", Transform3D(Basis(Vector3.UP, signf(-q[0]) * PI / 2), at + Basis(Vector3.UP, signf(-q[0]) * PI / 2) * Vector3(0, 14.5, 4.4)))
			1: put("cas:church", o, 0.6, 0.62)
			2: _all("cas:castle", Transform3D(Basis().scaled(Vector3.ONE * 0.14), o + Vector3(0, 1.2, 0)))
			3: for k in 3: put("cas:home_" + "abc"[k], o + Vector3(8.0 * sin(k * 2.1), 0, 8.0 * cos(k * 2.1)), k * 2.1, 0.8, {"": _c("fff0d8", WALL), "_roof": _c("c4583c", WALL), "_roof2": _c("a44434", WALL)})
			4: put("fro:stave", o, 0.5, 0.6)
			5: _toss("fro:ship", o + Vector3(0, 1.5, 0), Vector3(0.06, 0.8, 0.12), {}, 0.72)
			6: put("fro:beacon", o, 0.4, 0.86)
		for k in 9:
			var a := k * 0.7 + r; var p := o + Vector3(sin(a), 0, cos(a)) * r * 0.74
			if cold: put("fro:fir", p, k, 0.8)
			else: put("cas:oak", p, k, 0.8, {"_leaf": _c(["7cb84c", "f0a038", "ffa8c4"][k % 3], Color(0.56, 0.54, 0.66)), "_wood": look["beam"]})
		for k in 60: var a := k * 2.399; var t := r * 0.86 * sqrt(fmod(k * 0.618, 1.0)); _hold("cube", _c("ffffff" if cold else ["ffb0c8", "ffc048"][k % 2], Color(0.8, 0.8, 0.9)), Transform3D(Basis.from_euler(Vector3(k, k * 2.0, k * 3.0)) * Basis.from_scale(Vector3(0.6, 0.1, 0.4)), mid + Vector3(t * sin(a), (r * 0.8 - t * 0.5) * fmod(k * 0.382, 1.0), t * cos(a))))

func _ends() -> void:
	_box(Vector3(-130, -62, START - 10.0), Vector3(130, -0.05, START + 150), _c("7cb04a", Color(0.60, 0.54, 0.76))); _cube(Basis(), Vector3(0, 0.0, START + 2.0), Vector3(7, 0.1, 26), _c("d8c4b0", Color(0.60, 0.54, 0.76)))
	put("cas:towngate", Vector3(0, 0, START + 10.0), PI); for i in 11: for s: float in [-1.0, 1.0]: put("cas:townwall", Vector3(s * (16.0 + i * 10.6), 0, START + 10.0), PI)
	for i in 50: put("cas:home_" + "abcde"[i % 5], Vector3(-110.0 + 220.0 * fmod(i * 0.618, 1.0), 0, 256 + 60.0 * fmod(i * 0.382, 1.0)), i, 1.0, {"": _c(["fff0d8", "f4dcb4", "f8d8c4"][i % 3], WALL), "_roof": _c(["c4583c", "d0703c", "5a7a9c"][i % 3], WALL), "_roof2": _c("a44434", WALL)})
	var keep := Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.35), Vector3(20, 120, 520)); _all("cas:castle", keep); _all("cas:rock", keep)
	var snow := {"z0": 900.0, "z1": 800.0, "b1": "eef5ff", "b2": "e0eafc", "b3": "f8fbff", "broad": "a8b4d8", "brock": "6c6494", "gloom": Vector3(0.52, 0.55, 0.84)}; var land := func(x: float, z: float) -> float: return 1.9 + 30.0 * smoothstep(20.0, 130.0, absf(x)) * (0.65 + 0.35 * sin(x * 0.05 + z * 0.04)) * smoothstep(-226.0, -280.0, z) - 66.0 * smoothstep(-226.0, -214.0, z + 4.0 * sin(x * 0.12))
	_land(-206.0, -470.0, 220.0, land, _soil(snow), 3.6); put("fro:arch", Vector3(0, 2.0, END - 6.0), 0.0, 1.2)
	for i in 26: var s := 1.0 if i % 2 else -1.0; var z := END - 18.0 - (i / 4) * 13.0; var x := s * (10.0 + 11.0 * (i / 2 % 4)); put("fro:cabin_" + "badc"[i % 4], Vector3(x, land.call(x, z) - 0.2, z), -s * PI / 2, 1.0, {"": _c(["b8443c", "d89a3c", "3c6c8c", "e8dcc8", "4c8468"][i % 5], Color(0.50, 0.52, 0.88))})
	for b in [[2, -420, 0.12, 2.2, 0.05], [-60, -400, 0.75, 2.0, 0.30], [64, -396, -0.35, 2.3, -0.30], [-120, -380, 0.15, 2.1, 0.42], [124, -384, -1.1, 1.8, -0.2], [-22, -440, -0.6, 2.3, 0.3], [30, -436, 0.7, 2.1, -0.3]]: _toss("fro:blade" + "abc"[absi(int(b[0])) % 3], Vector3(b[0], -6, b[1]), Vector3(0, b[2], b[4]), {}, b[3])
