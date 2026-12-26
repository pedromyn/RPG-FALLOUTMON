extends Node3D
## What the big towns of Act 2 share: placing parts, tubes, strings of flags and people. A town extends this and gives `ground`, `look` and what stands where.
## All that stands still is gathered in `herd` and drawn as MultiMeshes, one for each part, material and square cell.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const Monster := preload("res://showcase/monster.gd")
const DIR := "res://showcase/"
const CELL := 28.0
const BLOCK := 48.0          # the same in the game, where all of a cell becomes one mesh from afar
const GREEN := ["leaf", "jungle", "palm", "bush", "tree", "pine", "maple", "fern", "banana", "bamboo", "shrub"]
const TINY := ["door", "wares", "fish", "sign", "glass2", "bands"]      # parts too small to be missed from afar
const WALL := Color(0.62, 0.56, 0.80)      # the shades of walls, leaves and wood
const LEAF := Color(0.40, 0.54, 0.64)
const WOOD := Color(0.56, 0.46, 0.64)

var visited := false          # the game shows this scene as a place you can walk in: see action/place.gd
var parts := {}
var look := {}
var mixed := {}               # materials made for one paint
var herd := {}                # [part, material, cell x, cell z] -> places
var placed := []              # what a body bumps into: x, z, turn, half width, half depth, height of its foot. The game reads it.
var clock := 0.0
var people: Array = []
var moving: Array = []        # what `animate` moves: a node, its kind and its own numbers

func ground(_x: float, _z: float) -> float: return 0.0
func inside(r: Rect2, x: float, z: float) -> float: return minf(minf(x - r.position.x, r.end.x - x), minf(z - r.position.y, r.end.y - z))      # metres from its edge

func _load(files: Array) -> void:
	for file: String in files:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			if not parts.has(String(m.name)): parts[String(m.name)] = m.mesh
		scene.free()
func _c(tint: String, shade: Color, more := {}) -> ShaderMaterial:
	var key := [tint, shade, more]
	if not mixed.has(key):
		var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
		p.merge(more, true)
		mixed[key] = Looks.toon(p)
	return mixed[key]

func _hold(key: String, mat: Material, at: Transform3D) -> void:
	var size := BLOCK if visited else CELL
	var k := [key, mat, floori(at.origin.x / size), floori(at.origin.z / size)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)
## Puts every part of a thing in its place. more: other materials for some of its parts; without: parts to leave out. Things under a node of their own can move.
func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}, under: Node3D = null, without := [], stretch := Vector3.ONE) -> void:
	var place := Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(stretch * size), at)
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var part := n.trim_prefix(what)
		if part in without: continue
		var mat: Material = more.get(part, look.get(n))
		if mat == null: continue
		if under == null: _hold(n, mat, place); continue
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = mat
		m.transform = place
		under.add_child(m)
## The same for things that lean every way: lean holds turns round X, Y and Z.
func _toss(what: String, at: Vector3, lean: Vector3, more := {}, size := 1.0) -> void:
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var mat: Material = more.get(n.trim_prefix(what), look.get(n))
		if mat: _hold(n, mat, Transform3D(Basis.from_euler(lean) * Basis.from_scale(Vector3.ONE * size), at))
## A whole thing in a place of any kind, in its own colours.
func _hold_all(what: String, at: Transform3D) -> void:
	for n: String in parts:
		if (n == what or n.begins_with(what + "_")) and look.has(n): _hold(n, look[n], at)
func _on(what: String, x: float, z: float, turn := 0.0, size := 1.0, more := {}) -> void: put(what, Vector3(x, ground(x, z), z), turn, size, more)
func _draw_herd() -> void:
	if visited:
		_draw_light()
		return
	for k in herd:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = parts[k[0]]
		mm.instance_count = herd[k].size()
		for i in mm.instance_count: mm.set_instance_transform(i, herd[k][i])
		var all := MultiMeshInstance3D.new()
		all.multimesh = mm
		all.material_override = k[1]
		all.set_meta("what", k[0])
		add_child(all)
## As above, but each cell stands round its own middle, and is one plain mesh from afar.
func _draw_light() -> void:
	var count := {}
	for k in herd: count[k[0]] = count.get(k[0], 0) + herd[k].size()
	for n in count: if count[n] >= 6: parts[n] = load("res://action/afar.gd").lean(parts[n])
	var fine := {}; var plants := {}
	for n: String in parts: if n.get_slice("_", n.get_slice_count("_") - 1) in TINY: fine[parts[n]] = true
	for n: String in parts: if GREEN.any(func(g): return g in n): plants[parts[n]] = true
	for k in herd:
		var middle := Vector3((k[2] + 0.5) * BLOCK, 0, (k[3] + 0.5) * BLOCK)
		var g := MultiMeshInstance3D.new()
		g.multimesh = MultiMesh.new()
		g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		g.multimesh.mesh = parts[k[0]]
		g.multimesh.instance_count = herd[k].size()
		for i in herd[k].size(): g.multimesh.set_instance_transform(i, Transform3D(herd[k][i].basis, herd[k][i].origin - middle))
		g.position = middle
		g.material_override = k[1]
		g.set_meta("what", k[0])
		if fine.has(parts[k[0]]): g.visibility_range_end = 46.0
		add_child(g)
	herd.clear()
	load("res://action/afar.gd").bake(self, 46.0 + BLOCK * 0.5, BLOCK, fine, plants)
func _mesh(st: SurfaceTool, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	add_child(m)
	return m
func _beam(a: Vector3, b: Vector3, thick: float, tint := "8a5a40", wide := -1.0) -> void:
	var y := b - a
	var x := (Vector3.UP.cross(y) if absf(y.normalized().y) < 0.98 else Vector3.RIGHT).normalized()
	_hold("beam", _c(tint, WOOD), Transform3D(Basis(x * (wide if wide > 0.0 else thick), y, x.cross(y.normalized()) * thick), (a + b) / 2.0))
func _box(low: Vector3, high: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
func _light(at: Vector3, reach: float, power := 0.6, tint := "ffc870") -> void:
	if visited: return           # lamps that light a whole street are too much for a laptop
	var o := OmniLight3D.new()
	o.position = at
	o.omni_range = reach
	o.light_energy = power
	o.light_color = Color(tint)
	add_child(o)

## A string from a to b with little flags, or with washing.
func _string(a: Vector3, b: Vector3, washing := false, sag := 0.9) -> void:
	var n := roundi(a.distance_to(b) / (0.95 if washing else 0.42)); var tools := {}
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in 8: _beam(at.call(i / 8.0), at.call((i + 1) / 8.0), 0.03, "fff6e6")
	for i in n:
		var k := i % 4; var p: Vector3 = at.call((i + 0.1) / n); var q: Vector3 = at.call((i + 0.9) / n)
		if not tools.has(k): tools[k] = SurfaceTool.new(); tools[k].begin(Mesh.PRIMITIVE_TRIANGLES)
		var l := 0.8 + 0.35 * (i % 3) if washing else 0.5; var m := (p + q) / 2.0 - Vector3(0, l, 0)
		var tri := [[p, 0.0], [q, 0.0], [p - Vector3(0, l, 0), 1.0], [q, 0.0], [q - Vector3(0, l, 0), 1.0], [p - Vector3(0, l, 0), 1.0]] if washing else [[p, 0.0], [q, 0.0], [m, 1.0]]
		for v in tri: tools[k].set_normal((b - a).cross(Vector3.UP).normalized()); tools[k].set_uv(Vector2(i, v[1])); tools[k].add_vertex(v[0])
	for k in tools: _mesh(tools[k], _c((["fff6e6", "8fd0e0", "f6c844", "f39ab0"] if washing else ["f04e4a", "ffd24a", "38a8c8", "5fb44c"])[k], Color(0.70, 0.62, 0.80), {"cloth": 0.14}))

## A smooth tube through the points, thick at its start and thin at its end.
func _root(points: Array, thick: float, end := 0.35, mat: Material = null) -> void:
	var st := SurfaceTool.new(); var n := points.size(); var rows := (n - 1) * 7 + 1; var u := Vector3.ZERO; var line := []
	for i in rows:
		var k := mini(i / 7, n - 2); var t := i / 7.0 - k
		line.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], t))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows:
		var along: Vector3 = (line[mini(i + 1, rows - 1)] - line[maxi(i - 1, 0)]).normalized()
		u = (Vector3.UP.cross(along) if absf(along.y) < 0.9 else Vector3.RIGHT.cross(along)) if i == 0 else u
		u = (u - along * u.dot(along)).normalized()
		var v := along.cross(u); var wide := thick * lerpf(1.0, end, float(i) / (rows - 1)) * (1.0 + 0.10 * sin(i * 1.3))
		for j in 13:
			var a := j * TAU / 12.0; var out := u * cos(a) + v * sin(a)
			st.set_normal(out); st.add_vertex(line[i] + out * wide * (1.0 + 0.09 * sin(a * 3.0 + i * 0.35)))
	for i in rows - 1:
		for j in 12:
			var a := i * 13 + j
			for k in [a, a + 13, a + 1, a + 1, a + 13, a + 14]: st.add_index(k)
	_mesh(st, mat if mat else look["root"])

## A sheet of water that falls from a line; out: which way it leaps, by far metres; low: how high its foot is.
func _fall(line: Array, out: Vector3, far: float, low: float) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := line.size(); var rows := 14; var tall: float = line[0].y - low
	st.set_normal(out)
	for j in rows + 1:
		for i in n:
			var t := float(j) / rows; st.set_uv(Vector2(line[i].x + line[i].z, t * t * tall)); st.add_vertex(line[i] + out * far * t + Vector3(0, -t * t * tall, 0))
	for j in rows:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + n, a + 1, a + 1, a + n, a + n + 1]: st.add_index(k)
	_mesh(st, Looks.shader("ist_fall.gdshader", {"tall": tall}))

## Something flat that shines: a road or a band through the points, with its upper side towards ups.
func _ribbon(points: Array, ups: Array, wide: float, mat: Material) -> Array:
	var n := points.size(); var rows := (n - 1) * 10 + 1; var line := []; var st := SurfaceTool.new()
	for i in rows:
		var k := mini(i / 10, n - 2); var t := i / 10.0 - k
		line.append([(points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], t), ((ups[k] as Vector3).lerp(ups[k + 1], t)).normalized()])
	st.begin(Mesh.PRIMITIVE_TRIANGLES); var sides := [[], []]
	for i in rows:
		var along: Vector3 = (line[mini(i + 1, rows - 1)][0] - line[maxi(i - 1, 0)][0]).normalized(); var side: Vector3 = along.cross(line[i][1]).normalized(); var up := side.cross(along)
		for k in 2: var p: Vector3 = line[i][0] + side * wide * (k * 2 - 1); st.set_normal(up); st.set_uv(Vector2(k, i)); st.add_vertex(p); sides[k].append(p + up * 0.5)
	for i in rows - 1:
		for k in [i * 2, i * 2 + 2, i * 2 + 1, i * 2 + 1, i * 2 + 2, i * 2 + 3]: st.add_index(k)
	_mesh(st, mat)
	return sides                                                 # the two edges

## Someone to look at: a person (hero, rook, olla ...) or a monster. y: where to stand when it is not on the ground.
func add_body(who: String, x: float, z: float, turn: float, size := 1.0, y := NAN) -> Node3D:
	var person := FileAccess.file_exists(DIR + who + "_body.glb") or ResourceLoader.exists(DIR + who + "_body.glb")
	var body: Node3D = (Person if person else Monster).new()
	if person: body.who = who
	else: body.species = who
	body.position = Vector3(x, ground(x, z) if is_nan(y) else y, z)
	body.rotation.y = turn
	body.scale = Vector3.ONE * size
	add_child(body)
	people.append(body)
	return body
