extends "res://showcase/waykit.gd"
## The tree of seasons, a part of the way from the castle's village to Svalbard: a tree 260 m high that stands in the clouds beside the snow globes. A living bough leads to it from the globe of spring and winds round its trunk:
## blossom below, red leaves in the middle, snow and violet ice at the top, from where a slide of ice runs down to Svalbard.
## This way of its own is given by line(CLIMB - d), d metres after the globe, so that everything made for a way works here too.

const CLIMB := 2000.0
const FOOT := Vector3(-165, 0, 60)                                   # the middle of the trunk
const ROUND := 46.0                                                  # from there to the middle of the way
const TOP := 113.0                                                   # how high it climbs
const TURNS := 840.0                                                 # degrees round the trunk
var trail := PackedVector3Array()                                    # the way, a place for every metre
var joins := 0.0                                                     # where it reaches the trunk, and where it leaves it
var leaves_at := 0.0
var here := 0.0

func _trace() -> void:
	var p := [Vector3(-34, 3, 156), Vector3(-44, 3, 156), Vector3(-86, 1, 149), Vector3(-126, 1.5, 122)]; var n := int(TURNS / 20.0); var a := p.size(); var b := a + n
	for i in n + 1: var t := -deg_to_rad(i * 20.0); p.append(FOOT + Vector3(sin(t) * ROUND, lerpf(3.0, TOP, float(i) / n), cos(t) * ROUND))
	var from: Vector3 = p[-1]; var to := Vector3(-16, 2.4, -238); for i in range(1, 9): var t := i / 8.0; p.append(from.lerp(to, t) + Vector3(0, (from.y - to.y) * (t - smoothstep(-0.12, 1.06, t)), 0))
	p.append(to + Vector3(14, 0, -22)); var gone := 0.0; var last: Vector3 = p[1]; trail.append(last)
	for k in range(1, p.size() - 1):
		if k == a: joins = gone
		if k == b: leaves_at = gone
		for i in 60:
			var q: Vector3 = (p[k] as Vector3).cubic_interpolate(p[k + 1], p[k - 1], p[mini(k + 2, p.size() - 1)], (i + 1) / 60.0); gone += q.distance_to(last); last = q
			if gone >= trail.size(): trail.append(q)
func climb(d: float) -> Vector3: var i := clampi(int(d), 0, trail.size() - 2); return trail[i].lerp(trail[i + 1], d - i)
func by(z: float, right: float, up := 0.0) -> Vector3: here = z; return super.by(z, right, up)
func ground(x: float, z: float) -> float: return line(here - 5.2).y if here > 900.0 else super.ground(x, z)
func full(d: float) -> float: return smoothstep(joins - 46.0, joins + 14.0, d) * smoothstep(leaves_at + 26.0, leaves_at - 16.0, d)      # how broad the way is: 1 round the trunk, 0 as a bough on its own
## Right is towards the trunk.
func shelf(d: float, right: float) -> float:
	var off := absf(right); var slide := smoothstep(leaves_at + 4.0, leaves_at + 40.0, d) * smoothstep(trail.size() - 4.0, trail.size() - 40.0, d)
	return climb(d).y - 0.05 + full(d) * (0.5 * sin(d * 0.21) * sin(right * 0.5) * smoothstep(4.5, 9.0, off) + 1.1 * smoothstep(12.0, 16.0, -right)) + slide * 2.0 * smoothstep(2.6, 5.0, off)

func _tree() -> void:
	var bark := Looks.shader("season_bark.gdshader"); var all := float(trail.size() - 1); var mid := (joins + leaves_at) / 2.0
	var spring := {"b1": "7cb84c", "b2": "90c454", "b3": "acd060"}; var autumn := {"b1": "d89840", "b2": "e4ac48", "b3": "c8803c"}; var stone := {"akind": 1, "bkind": 1, "climbs": true, "aroad": "e0c8a8", "broad": "c8a488", "arock": "8c5c44", "brock": "8c5c44"}
	var one := {"z0": 27.0, "z1": 45.0, "gloom": Vector3(0.60, 0.58, 0.72)}; one.merge(stone); for k in 3: one["a%d" % (k + 1)] = spring["b%d" % (k + 1)]
	one.merge(autumn)
	var two := {"z0": 68.0, "z1": 86.0, "gloom": Vector3(0.62, 0.60, 0.80), "broad": "a8b0d0", "aroad": "c8a488", "b1": "e4ecfa", "b2": "d4def4", "b3": "f4f8ff"}; two.merge(stone); for k in 3: two["a%d" % (k + 1)] = autumn["b%d" % (k + 1)]
	var ice := {"z0": 900.0, "z1": 800.0, "bkind": 0, "b1": "e4ecfa", "b2": "d4def4", "b3": "f4f8ff", "broad": "9cd0f8", "brock": "6c6494", "gloom": Vector3(0.54, 0.58, 0.86)}
	_shelf(0.0, mid, _soil(one)); _shelf(mid, leaves_at + 6.0, _soil(two)); _shelf(leaves_at + 6.0, all, _soil(ice)); _belly(0.0, leaves_at, bark); _belly(leaves_at, all, Looks.shader("season_bark.gdshader", {"cold0": -60.0, "cold1": -50.0})); _trunk(bark)
	_crown(bark)
	_street()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = QuadMesh.new(); mm.mesh.size = Vector2.ONE * 1.3; mm.instance_count = 2600; for i in 2600: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var air := MultiMeshInstance3D.new(); air.multimesh = mm; air.material_override = Looks.shader("season_fall.gdshader"); air.custom_aabb = AABB(Vector3(-130, -40, -130), Vector3(260, 240, 260)); air.position = FOOT; add_child(air)

func _shelf(from: float, to: float, mat: Material) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rows := ceili((to - from) / 2.5); var cols := 22
	for i in rows + 1:
		var d := lerpf(from, to, float(i) / rows); var f := full(d); var p := climb(d); var s := side(CLIMB - d)
		for j in cols + 1:
			var r := lerpf(lerpf(-5.2, -17.0, f), lerpf(5.2, 20.0, f), float(j) / cols); st.set_color(Color(clampf(0.5 + 0.1 * (3.4 - absf(r)), 0.0, 1.0), 0, 0)); st.add_vertex(Vector3(p.x + s.x * r, shelf(d, r), p.z + s.z * r))
	_net(st, rows, cols + 1, false); st.generate_normals(); _mesh(st, mat)
func _belly(from: float, to: float, mat: Material) -> void:                       # the wood under it, from its outer edge to the trunk
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rows := ceili((to - from) / 2.5)
	for i in rows + 1:
		var d := lerpf(from, to, float(i) / rows); var f := full(d); var p := climb(d); var s := side(CLIMB - d); var out := lerpf(5.2, 17.0, f); var inn := lerpf(5.2, 20.0, f); var lump := 1.0 + 0.12 * sin(d * 0.13) + 0.08 * sin(d * 0.37); var q := [Vector2(-out, shelf(d, -out) - p.y), Vector2(-out - 1.3, 0.2), Vector2(-out - 1.5, -1.8)]
		for k in 7: var a := k / 6.0 * PI * 0.94 + 0.1; q.append(Vector2(lerpf(-out, inn, 0.5 - 0.5 * cos(a)), -2.0 - lerpf(4.6, 9.0, f) * lump * sin(a) - f * 7.0 * k / 6.0))
		q.append(Vector2(inn + 1.0, 0.2)); q.append(Vector2(inn, shelf(d, inn) - p.y)); var gone := 0.0
		for j in q.size():
			if j: gone += (q[j] as Vector2).distance_to(q[j - 1])
			st.set_uv(Vector2(gone, d)); st.add_vertex(p + Vector3(s.x * q[j].x, q[j].y, s.z * q[j].x))
	_net(st, rows, 12, true); st.generate_normals(); _mesh(st, mat)
func _net(st: SurfaceTool, rows: int, wide: int, under: bool) -> void:
	for i in rows:
		for j in wide - 1:
			var a := i * wide + j
			for k in ([a, a + 1, a + wide, a + 1, a + wide + 1, a + wide] if under else [a, a + wide, a + 1, a + 1, a + wide, a + wide + 1]): st.add_index(k)
func _thick(y: float) -> float: return 31.0 - 9.0 * smoothstep(70.0, 150.0, y) - 13.0 * smoothstep(140.0, 200.0, y) + 46.0 * exp(-maxf(y + 62.0, 0.0) / 17.0)
func _trunk(mat: Material) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rows := 62; var arcs := 84
	for i in rows + 1:
		var y := lerpf(-66.0, 190.0, float(i) / rows); var r := _thick(y)
		for j in arcs + 1:
			var a := j * TAU / arcs; var t := a + y * 0.010; var f := 1.0 + (0.07 + 0.16 * exp(-maxf(y + 62.0, 0.0) / 24.0)) * sin(7.0 * t) + 0.05 * sin(12.0 * t + 1.3) + 0.03 * sin(19.0 * t - y * 0.03)
			st.set_uv(Vector2(a * 30.0, y)); st.add_vertex(FOOT + Vector3(r * f * sin(a), y, r * f * cos(a)))
	_net(st, rows, arcs + 1, true); st.generate_normals(); _mesh(st, mat)

## True where leaves would hang into the way.
func _clear(p: Vector3, r: float) -> bool:
	for i in range(0, trail.size(), 5):
		var q := trail[i]
		if p.y + r * 0.7 > q.y - 6.0 and p.y - r * 0.7 < q.y + 11.0 and Vector2(p.x - q.x, p.z - q.z).length() < r + (17.0 if i > joins and i < leaves_at else 7.0): return false
	return true
func _tuft(p: Vector3, r: float, k: int) -> void:
	if not _clear(p, r) or p.x > -52.0 and p.y < 74.0 + r: return
	var y := p.y + 8.0 * sin(k * 2.4); var g := Color(0.78, 0.66, 0.78); var tint: Material
	if y < 34.0: tint = _c(["ff9cc0", "ffbcd4", "f47ca8", "ffd8e4", "98cc58"][k % 5], g)
	elif y < 78.0: tint = _c(["e86c28", "d84430", "f8b438", "f08c30", "b83c38"][k % 5], Color(0.78, 0.60, 0.66))
	else: tint = _c(["f4f8ff", "dce6fc", "c4ccf4", "ffffff", "b4b4ec"][k % 5], Color(0.80, 0.82, 0.97))
	_hold("leaves", tint, Transform3D(Basis.from_euler(Vector3(0.2 * sin(k), k * 1.7, 0.2 * cos(k * 1.3))) * Basis.from_scale(Vector3(r, r * 0.82, r)), p))
func _crown(mat: Material) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 21; var k := 0; var gold := _c("f0b040", Color(0.86, 0.66, 0.60), {"gloss": 0.8})
	var boughs := []; var d := joins + 6.0
	while d < leaves_at - 14.0: var p := climb(d) - FOOT; boughs.append([atan2(p.x, p.z), p.y - 9.0, rng.randf_range(98.0, 128.0), rng.randf_range(12.0, 24.0)]); d += 31.0
	for i in 13: boughs.append([i * 2.399 + 0.4, 124.0 + i * 4.6, 104.0 - i * 5.4, 26.0 + 1.6 * i])
	for b in boughs:
		var out := Vector3(sin(b[0]), 0, cos(b[0])); var s := Vector3(out.z, 0, -out.x); var bend := rng.randf_range(-16.0, 16.0); var pts := []
		for j in 6: var t := j / 5.0; pts.append(FOOT + out * lerpf(16.0, b[2], t) + s * bend * t * t + Vector3(0, b[1] + b[3] * maxf(0.0, t - 0.42) * 1.7 * (1.4 - 0.4 * t) + (b[3] * 0.5 * t if b[1] > 120.0 else 0.0), 0))
		if (pts[5] as Vector3).x > -66.0 and b[1] < 80.0: for j in 6: pts[j] = pts[0] + (pts[j] - pts[0]) * 0.66
		_tube(pts, func(t: float) -> float: return lerpf(6.4, 1.0, t), mat, 10, 4)
		for j in 11:
			var t := lerpf(0.60, 1.06, j / 10.0); var u := minf(t, 0.999) * 5.0; var p: Vector3 = (pts[int(u)] as Vector3).lerp(pts[int(u) + 1], u - int(u)); var r := rng.randf_range(8.5, 15.0)
			_tuft(p + Vector3(rng.randf_range(-13, 13), rng.randf_range(-1, 11), rng.randf_range(-13, 13)), r, k); k += 1
		if k % 2 == 0: _fruit(pts[5] + Vector3(0, -17.0, 0), rng.randf_range(5.5, 8.5), pts[5], gold)
	for i in 85: var a := i * 2.399; var t := (i + 0.5) / 85.0; var r := 72.0 * sqrt(t); _tuft(FOOT + Vector3(r * sin(a), 214.0 - 46.0 * t * t + 5.0 * sin(i * 1.7), r * cos(a)), rng.randf_range(12.0, 18.0), k); k += 1
	for q in [[0.3, 126, 0.55, 0.75], [1.6, 118, 0.42, 0.95], [2.7, 128, 0.62, 0.70], [3.5, 116, 0.42, 1.0], [4.3, 130, 0.55, 0.8], [5.5, 122, 0.50, 0.9]]:       # violet ice breaks out of the top
		var out := Vector3(sin(q[0]), 0, cos(q[0])); var x := Vector3.UP.cross(out); _all("fro:blade" + "abc"[int(q[1]) % 3], Transform3D(Basis(x, q[3]).rotated(Vector3.UP, 0.0) * Basis(Vector3.UP, q[0]) * Basis.from_scale(Vector3.ONE * q[2]), FOOT + out * 14.0 + Vector3(0, q[1], 0)))
## A small snow globe that hangs from a bough like a fruit.
func _fruit(mid: Vector3, r: float, from: Vector3, gold: Material) -> void:
	if not _clear(mid, r + 2.0): return
	var ball := MeshInstance3D.new(); var m := SphereMesh.new(); m.radius = r; m.height = r * 2.0; m.radial_segments = 40; m.rings = 20; ball.mesh = m; ball.position = mid; ball.material_override = Looks.shader("globe_glass.gdshader", {"mid": mid, "reach": r, "door1": Vector3(0, -900, 0), "door2": Vector3(0, -900, 0), "door3": Vector3(0, -900, 0)}); add_child(ball)
	_cube(Basis(), (mid + Vector3(0, r, 0) + from) / 2.0, Vector3(0.35, from.y - mid.y - r, 0.35), gold); var disc := func(y: float, w: float, h: float, mat: Material) -> void: _hold("disc", mat, Transform3D(Basis.from_scale(Vector3(w, h, w)), mid + Vector3(0, y, 0)))
	disc.call(r, r * 0.34, 0.9, gold); disc.call(-r * 0.52, r * 0.84, r * 0.12, _c("ffffff" if mid.y > 74.0 else ("e4ac48" if mid.y > 34.0 else "90c454"), Color(0.6, 0.6, 0.8)))
	disc.call(-r * 0.72, r * 0.58, r * 0.34, _c("8c4c40", Color(0.6, 0.5, 0.7))); disc.call(-r * 0.90, r * 0.40, r * 0.08, gold)
	put("cas:home_a", mid - Vector3(0, r * 0.5, 0), mid.x, r * 0.085, {"": _c("fff0d8", Color(0.6, 0.5, 0.7)), "_roof": _c("c4583c", Color(0.6, 0.5, 0.7)), "_roof2": _c("a44434", Color(0.6, 0.5, 0.7))})

func _stand(what: String, d: float, right: float, around := 0.0, size := 1.0, more := {}, sunk := 0.3) -> void: var p := by(CLIMB - d, right); put(what, Vector3(p.x, shelf(d, right) - sunk, p.z), turn(CLIMB - d) + around, size, more)
func _street() -> void:                                          # who lives on it, and what grows there
	var g := Color(0.62, 0.52, 0.70); var homes := []; var i := 0; var d := joins + 26.0
	while d < leaves_at - 24.0:
		var y := climb(d).y; var s := 1.0 if i % 3 != 2 else -1.0; homes.append(d)
		if y < 74.0: _stand("cas:home_" + "abcde"[i % 5], d, 11.5 * s, -s * PI / 2, 0.86, {"": _c(["fff0d8", "f4dcb4", "f8d8c4"][i % 3], g), "_roof": _c(["c4583c", "d0703c", "5a7a9c"][i % 3], g), "_roof2": _c(["a44434", "b0582c", "48648a"][i % 3], g)}, 0.7)
		else: _stand("fro:cabin_" + "bdac"[i % 4], d, 11.5 * s, -s * PI / 2, 0.86, {"": _c(["b8443c", "3c6c8c", "d89a3c", "4c8468"][i % 4], Color(0.50, 0.52, 0.88))}, 0.5)
		if i % 4 == 1: _light(climb(d) + Vector3(0, 4, 0), 24.0, 0.7, "ffb860")
		i += 1; d += 27.0
	d = joins - 30.0; i = 0
	while d < leaves_at - 6.0:
		var y := climb(d).y + 6.0 * sin(i * 1.9); var free := true; for q: float in homes: if absf(d - q) < 8.5: free = false
		for s: float in [-1.0, 1.0]:
			if not free or full(d) < 0.9 or (i + int(s)) % 3 == 0: continue
			var right := s * (9.5 + 3.5 * absf(sin(i * 2.3)))
			if y < 78.0: _stand("cas:oak", d, right, i, 0.62 + 0.12 * (i % 4), {"_leaf": _c((["ffa8c4", "f888b0", "ffc4d4", "88c454"] if y < 34.0 else ["e87830", "d84c34", "f4b83c", "c85c38"])[i % 4], Color(0.68, 0.54, 0.70)), "_wood": look["beam"]})
			else: _stand("fro:fir", d, right, i, 0.7 + 0.15 * (i % 3))
		i += 1; d += 6.3
	d = 8.0; i = 0
	while d < leaves_at + 4.0:
		for s: float in [-1.0, 1.0]: _stand("fro:lamp3" if climb(d).y > 74.0 else "cas:lamp3", d, s * 4.4)
		d += 21.0
