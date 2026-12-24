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

# ---- sky and light that change along the way
var env: Environment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var moods: Array = []         # [hour, turn of the sun, its colour, its strength, colour of the fog, where the fog begins and ends], in order

func _heaven(file: String, all: Array, reach := 130.0, haze := 0.6) -> void:
	moods = all
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky = Looks.shader(file)
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = haze
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = reach
	add_child(sun)
	set_hour(0.0)
## 0 where the way begins, 1 where it ends.
func set_hour(h: float) -> void:
	sky.set_shader_parameter("hour", h)
	var i := 0
	while i < moods.size() - 2 and h > moods[i + 1][0]: i += 1
	var a: Array = moods[i]; var b: Array = moods[i + 1]; var t := clampf(inverse_lerp(a[0], b[0], h), 0.0, 1.0)
	sun.rotation_degrees = (a[1] as Vector3).lerp(b[1], t)
	sun.light_color = Color(a[2]).lerp(Color(b[2]), t)
	sun.light_energy = lerpf(a[3], b[3], t)
	env.fog_light_color = Color(a[4]).lerp(Color(b[4]), t)
	env.fog_depth_begin = lerpf(a[5], b[5], t)
	env.fog_depth_end = lerpf(a[6], b[6], t)

## Land along the way from z to z: height(x, z) gives it, and `road` says how far from its middle the road reaches (below 0 there is none).
func _land(from: float, to: float, wide: float, height: Callable, mat: Material, road := 3.6, step := 3.0) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var rows := ceili((from - to) / step); var cols := 44
	for i in rows + 1:
		var z := lerpf(from, to, float(i) / rows); var mid := line(z).x
		for j in cols + 1:
			var u := j * 2.0 / cols - 1.0; var x := mid + signf(u) * wide * (0.16 * absf(u) + 0.84 * absf(u * u * u))
			st.set_color(Color(clampf(0.5 + 0.1 * (road - absf(x - mid)), 0.0, 1.0), 0, 0)); st.add_vertex(Vector3(x, height.call(x, z), z))
	for i in rows:
		for j in cols:
			var a := i * (cols + 1) + j
			for k in [a, a + cols + 1, a + 1, a + 1, a + cols + 1, a + cols + 2]: st.add_index(k)
	st.generate_normals()
	_mesh(st, mat)
func _soil(p: Dictionary) -> ShaderMaterial:
	var q := {}
	for k in p: q[k] = Color(p[k]) if p[k] is String else p[k]
	return Looks.shader("way_ground.gdshader", q)
func _cube(turned: Basis, at: Vector3, size: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, Transform3D(turned * Basis.from_scale(size), at))
## Small things drift through the air: pollen, petals, sparks, snow.
func _specks(at: Vector3, count: int, size: float, fall := 0.0) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = QuadMesh.new(); mm.mesh.size = Vector2.ONE * size; mm.instance_count = count
	for i in count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var air := MultiMeshInstance3D.new(); air.multimesh = mm; air.material_override = Looks.shader("sal_pollen.gdshader", {"fall": fall}); air.custom_aabb = AABB(Vector3(-60, -20, -60), Vector3(120, 90, 120)); air.position = at; add_child(air)
## Draws everything; what is small casts no shadow.
func _done() -> void:
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D and m.has_meta("what"):
			var n := String(m.get_meta("what")); if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "door", "iron", "gold", "ivy", "bloom", "ridge", "wood", "in", "glow", "throat", "lamp", "dark", "line", "band", "rope", "sign", "edge", "unit", "pipe", "shop", "stripe", "cloth", "rail", "sail"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving: b[0].position.y = b[1] + b[3] * sin(clock * 0.7 + b[2])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

## Heights along the way, level round each [z, height] for `flat` metres and smooth between; from the first z to the last.
func _levels(z: float, all: Array, flat := 0.0) -> float:
	for i in all.size() - 1:
		if z >= all[i + 1][0]: return lerpf(all[i][1], all[i + 1][1], smoothstep(all[i][0] - flat, all[i + 1][0] + flat, z))
	return all[-1][1]
## A sea of cloud, y metres high; its colours are those of the first and the last hour.
var clouds: ShaderMaterial
var clouds_of := []
func _cloud_sea(y: float, first: Array, last: Array) -> void:
	clouds = Looks.shader("way_cloud.gdshader"); clouds_of.assign([first, last])
	var m := MeshInstance3D.new(); m.mesh = PlaneMesh.new(); m.mesh.size = Vector2(4000, 4000); m.material_override = clouds; m.position.y = y; add_child(m)
func _tint_clouds(h: float) -> void:
	if clouds_of.is_empty(): return
	for i in 4: clouds.set_shader_parameter(["dark", "mid", "lit", "far"][i], Color(clouds_of[0][i]).lerp(Color(clouds_of[1][i]), h))
## A great chain between two places, in the castle's bronze.
func _chained(what: String, from: Vector3, to: Vector3, sag: float, size: float, long: float) -> void:
	var n := roundi(from.distance_to(to) / (long * size)); var at := func(t: float) -> Vector3: return from.lerp(to, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in n:
		var a: Vector3 = at.call(float(i) / n); var b: Vector3 = at.call((i + 1.0) / n); var y := (b - a).normalized(); var x := y.cross(Vector3.FORWARD).normalized()
		_hold(what, look[what], Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.UP, PI / 2 * (i % 2)) * Basis.from_scale(Vector3.ONE * size), (a + b) / 2.0))
## A band of cloth through the points, half as wide as `half`, that hangs a little in its middle; UV.y in metres.
func _band(points: Array, ups: Array, half: float, mat: Material, steps := 10, hang := 0.0) -> void:
	var n := points.size(); var rows := (n - 1) * steps + 1; var at := []; var up := []; var st := SurfaceTool.new(); var gone := 0.0
	for i in rows:
		var k := mini(i / steps, n - 2); var t := i / float(steps) - k
		at.append((points[k] as Vector3).cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, n - 1)], t)); up.append((ups[k] as Vector3).lerp(ups[k + 1], t).normalized())
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows:
		var along: Vector3 = (at[mini(i + 1, rows - 1)] - at[maxi(i - 1, 0)]).normalized(); var s: Vector3 = along.cross(up[i]).normalized(); var u := s.cross(along); if i: gone += (at[i] as Vector3).distance_to(at[i - 1])
		for j in 7: var v := j / 3.0 - 1.0; st.set_normal(u); st.set_uv(Vector2(j / 6.0, gone)); st.add_vertex(at[i] + s * half * v + u * (hang * (v * v - 0.35) + 0.03 * half * sin(gone * 0.3 + v * 4.0) * absf(v)))
	for i in rows - 1:
		for j in 6:
			var a := i * 7 + j
			for k in [a, a + 7, a + 1, a + 1, a + 7, a + 8]: st.add_index(k)
	_mesh(st, mat)
