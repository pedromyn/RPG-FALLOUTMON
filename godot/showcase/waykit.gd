extends "res://showcase/townkit.gd"
## What the ways between the new cities share: they borrow parts and colours from the two cities they join, so what changes there changes here too. A part of Salvador is called "sal:casa_a".
## A way is given by `line(z)`, its middle and height for every z; you walk along -Z.

func line(z: float) -> Vector3: return Vector3(0, 0, z)
func ahead(z: float) -> Vector3: return (line(z - 0.5) - line(z + 0.5)).normalized()
func side(z: float) -> Vector3: return ahead(z).cross(Vector3.UP).normalized()                            # to the right of someone who walks
func turn(z: float) -> float: var a := ahead(z); return atan2(-a.x, -a.z)                                # so that a thing's front looks back along the way
## A place on the way: how far to the right and how high above it.
func by(z: float, right: float, up := 0.0) -> Vector3: return line(z) + side(z) * right + Vector3(0, up, 0)
func ground(x: float, z: float) -> float:
	var s := z
	for i in 4: s = z - (x - line(s).x) * ahead(s).x / minf(ahead(s).z, -0.2)
	return line(z).y if absf(s - z) > 30.0 else line(s).y

func _borrow(name: String, script: String, files: Array) -> void:
	var town = load(DIR + script + ".gd").new(); town._load(files); town._looks()
	for n: String in town.parts: parts[name + ":" + n] = town.parts[n]
	for n: String in town.look: if town.parts.has(n) and town.look[n] is Material: look[name + ":" + n] = town.look[n]
	town.free()
func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
## A thing in a place of any kind, its first part in a paint of its own.
func _all(what: String, at: Transform3D, more := {}) -> void:
	for n: String in parts:
		if n != what and not n.begins_with(what + "_"): continue
		var mat: Material = more.get(n.trim_prefix(what), look.get(n))
		if mat: _hold(n, mat, at)
## The same as `put`, on the way: z, how far to the right, its turn against the way.
func _by(what: String, z: float, right: float, around := 0.0, size := 1.0, more := {}, up := 0.0) -> void: put(what, by(z, right, up), turn(z) + around, size, more)

## A tube with metres in its UV: round it from its top, and along it. thick(t) gives its radius for t from 0 to 1.
func _tube(points: Array, thick: Callable, mat: Material, sides := 14, steps := 8) -> void:
	var st := SurfaceTool.new(); var n := points.size(); var rows := (n - 1) * steps + 1; var at := []; var u := Vector3.ZERO; var gone := 0.0
	for i in rows:
		var k := mini(i / steps, n - 2); var t := i / float(steps) - k
		at.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], t))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows:
		var along: Vector3 = (at[mini(i + 1, rows - 1)] - at[maxi(i - 1, 0)]).normalized()
		if i == 0: u = Vector3.UP.cross(along) if absf(along.y) < 0.9 else Vector3.RIGHT.cross(along)
		else: gone += (at[i] as Vector3).distance_to(at[i - 1])
		u = (u - along * u.dot(along)).normalized()
		var v := along.cross(u); var r: float = thick.call(float(i) / (rows - 1))
		for j in sides + 1:
			var a := j * TAU / sides; var out := v * cos(a) + u * sin(a)
			st.set_normal(out); st.set_uv(Vector2((a if j * 2 <= sides else a - TAU) * r, gone)); st.add_vertex(at[i] + out * r * (1.0 + 0.07 * sin(a * 3.0 + i * 0.3)))
	for i in rows - 1:
		for j in sides:
			var a := i * (sides + 1) + j
			for k in [a, a + sides + 1, a + 1, a + 1, a + sides + 1, a + sides + 2]: st.add_index(k)
	_mesh(st, mat)

## Round land in the sea: middle, how far it reaches, how high it is. height(x, z) may change that.
func _isle(mid: Vector2, reach: float, height: Callable, mat: Material) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rings := 26; var arcs := 56
	for i in rings + 1:
		for j in arcs + 1:
			var a := j * TAU / arcs; var r := reach * i / rings * (1.0 + 0.10 * sin(a * 3.0 + mid.x) + 0.06 * sin(a * 7.0 + mid.y)); var x := mid.x + r * cos(a); var z := mid.y + r * sin(a)
			st.set_color(Color(0, 0, 0, 0)); st.add_vertex(Vector3(x, height.call(x, z), z))
	for i in rings:
		for j in arcs:
			var a := i * (arcs + 1) + j
			for k in [a, a + arcs + 1, a + 1, a + 1, a + arcs + 1, a + arcs + 2]: st.add_index(k)
	st.generate_normals()
	_mesh(st, mat)
