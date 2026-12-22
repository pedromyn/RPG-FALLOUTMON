extends Node3D
## Short-lived effects: ground warnings, sparks, puffs, numbers, shots and the blade's trail.

const Looks := preload("res://showcase/looks.gd")
var live: Array = []          # {node, age, life, step}
var trail := MeshInstance3D.new()
var cord := MeshInstance3D.new()
var held := 0.0
var ribbon: Array = []        # [base, tip, age]
var glow: StandardMaterial3D

func _ready() -> void:
	glow = StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.disable_fog = true
	trail.mesh = ImmediateMesh.new()
	trail.material_override = glow
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trail)
	cord.mesh = ImmediateMesh.new()
	cord.material_override = glow
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cord)

func _keep(n: Node3D, life: float, step: Callable) -> Dictionary:
	add_child(n)
	var e := {"node": n, "age": 0.0, "life": life, "step": step}
	live.append(e)
	step.call(n, 0.0)
	return e

func tick(dt: float) -> void:
	held -= dt
	cord.visible = held > 0.0
	for e in live.duplicate():
		e.age += dt
		if e.age >= e.life:
			e.node.queue_free()
			live.erase(e)
		else: e.step.call(e.node, e.age / e.life)
	for r in ribbon: r[2] += dt
	ribbon = ribbon.filter(func(r): return r[2] < 0.22)
	var im: ImmediateMesh = trail.mesh
	im.clear_surfaces()
	if ribbon.size() > 1:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for r in ribbon:
			var a: float = 1.0 - r[2] / 0.22
			im.surface_set_color(Color(r[3], a * 0.18))
			im.surface_add_vertex(r[0])
			im.surface_set_color(Color(r[3], a * 0.95))
			im.surface_add_vertex(r[1])
		im.surface_end()

## A glowing cord from the hand to a monster. Call it every step while it holds.
func rope(a: Vector3, b: Vector3, tint: Color) -> void:
	held = 0.08
	var im: ImmediateMesh = cord.mesh
	im.clear_surfaces()
	var ahead := (b - a).normalized()
	var beat := Time.get_ticks_msec() * 0.012
	for across in [Vector3.UP, ahead.cross(Vector3.UP).normalized()]:      # two crossed bands look round from any side
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for k in 25:
			var t := k / 24.0
			var bow := sin(t * PI)
			var p := a.lerp(b, t) + Vector3(0, bow * (0.30 + 0.05 * sin(beat + t * 14.0)), 0) + ahead.cross(Vector3.UP) * bow * 0.07 * sin(beat * 1.3 - t * 17.0)
			var w: float = 0.028 + 0.022 * maxf(0.0, sin(t * 26.0 - beat * 2.0))
			im.surface_set_color(tint)
			im.surface_add_vertex(p - across * w)
			im.surface_set_color(tint.lerp(Color.WHITE, 0.4))
			im.surface_add_vertex(p + across * w)
		im.surface_end()

func swing(base: Vector3, tip: Vector3, tint := Color(1.0, 0.97, 0.85)) -> void:
	ribbon.append([base, tip, 0.0, tint])

## Fills up over `time` seconds, on the ground. A lane starts at p and runs along `along`.
func warn(p: Vector3, size: float, time: float, along := Vector3.ZERO, tint := Color("ff4a2a")) -> Dictionary:
	var m := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://action/telegraph.gdshader")
	mat.set_shader_parameter("tint", tint)
	mat.render_priority = 2
	m.mesh = PlaneMesh.new()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if along != Vector3.ZERO:
		mat.set_shader_parameter("lane", true)
		m.mesh.size = Vector2(size * 2.0, along.length())
		m.position = p + along * 0.5
		m.rotation.y = atan2(-along.x, -along.z)
	else:
		m.mesh.size = Vector2.ONE * size * 2.0
		m.position = p
	m.position.y = 0.09
	return _keep(m, time, func(_n, t): mat.set_shader_parameter("fill", t))

func cancel(e) -> void:
	if e: e.life = 0.0

func number(p: Vector3, text: String, tint := Color.WHITE, size := 1.0) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.00085 * size
	l.font_size = 64
	l.outline_size = 20
	l.modulate = tint
	l.outline_modulate = Color("2a1420")
	l.render_priority = 5
	l.outline_render_priority = 4
	var side := randf_range(-0.3, 0.3)
	_keep(l, 0.8, func(n, t):
		n.position = p + Vector3(side * t, 0.9 * sqrt(t), 0)
		n.modulate.a = clampf((1.0 - t) * 3.0, 0, 1)
		n.outline_modulate.a = n.modulate.a)

func _ball(r: float, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = r
	m.mesh.height = r * 2.0
	m.mesh.radial_segments = 14
	m.mesh.rings = 7
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

## Sparks or droplets thrown out of a hit.
func burst(p: Vector3, tint: Color, count := 9, speed := 3.6, size := 0.07) -> void:
	var mat := Looks.shader("glow.gdshader", {"tint": tint, "power": 1.3})
	for i in count:
		var v := Vector3(randf_range(-1, 1), randf_range(0.1, 1.2), randf_range(-1, 1)).normalized() * speed * randf_range(0.5, 1.0)
		_keep(_ball(size * randf_range(0.6, 1.2), mat), randf_range(0.28, 0.5), func(n, t):
			n.position = p + v * t * 0.42 + Vector3(0, -1.6 * t * t, 0)
			n.scale = Vector3.ONE * maxf(1.0 - t, 0.01))

func puff(p: Vector3, tint := Color("efe2c8"), size := 0.28, count := 6) -> void:
	var mat := Looks.toon({"tint": tint, "shade": Color(0.75, 0.70, 0.82), "rim": 0.0}, false)
	for i in count:
		var a := i * TAU / count + randf()
		_keep(_ball(size * randf_range(0.6, 1.0), mat), randf_range(0.4, 0.65), func(n, t):
			n.position = p + Vector3(cos(a), 0.35 + 0.4 * t, sin(a)) * (0.15 + 0.75 * sqrt(t)) * (size / 0.28)
			n.scale = Vector3.ONE * maxf(sin(PI * minf(t + 0.25, 1.0)), 0.01))

## A beam of light that thins out.
func beam(a: Vector3, b: Vector3, tint: Color) -> void:
	for k in [[0.34, tint], [0.16, tint.lerp(Color.WHITE, 0.75)]]:
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = k[0]
		c.bottom_radius = k[0]
		c.height = a.distance_to(b)
		c.radial_segments = 12
		m.mesh = c
		m.material_override = Looks.shader("glow.gdshader", {"tint": k[1], "power": 1.3})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = (a + b) * 0.5
		m.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
		_keep(m, 0.34, func(n, t): n.scale = Vector3(1.0 - t * 0.98, 1, 1.0 - t * 0.98))

func ring(p: Vector3, tint: Color, size := 1.6) -> void:
	var m := MeshInstance3D.new()
	m.mesh = TorusMesh.new()
	m.mesh.inner_radius = 0.90
	m.mesh.outer_radius = 1.0
	m.material_override = Looks.shader("glow.gdshader", {"tint": tint, "power": 1.2})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_keep(m, 0.32, func(n, t):
		n.position = p
		n.scale = Vector3(1, 0.5 * (1.0 - t) + 0.02, 1) * maxf(size * sqrt(t), 0.02))

func bolt(p: Vector3) -> void:
	var mat := Looks.shader("glow.gdshader", {"tint": Color("ffe95a"), "power": 1.7})
	var at := p + Vector3(randf_range(-0.8, 0.8), 6.5, randf_range(-0.8, 0.8))
	while at.y > 0.05:
		var to := p.lerp(at, maxf(at.y - 0.9, 0.0) / at.y) if at.y > 0.9 else p
		to += Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35)) if to.y > 0.1 else Vector3.ZERO
		to.y = maxf(at.y - 0.9, 0.0)
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.07
		m.mesh.bottom_radius = 0.05
		m.mesh.height = at.distance_to(to) + 0.05
		m.mesh.radial_segments = 6
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var up := (at - to).normalized()
		var side := up.cross(Vector3.FORWARD).normalized()
		m.transform = Transform3D(Basis(side, up, side.cross(up)), (at + to) * 0.5)
		_keep(m, 0.2, func(n, t): n.visible = t < 0.35 or t > 0.5)
		at = to
	burst(p + Vector3(0, 0.1, 0), Color("ffe95a"), 8)
	ring(p + Vector3(0, 0.1, 0), Color("ffe95a"), 1.3)

func thorns(p: Vector3, size: float) -> void:
	var mat := Looks.toon({"tint": Color("6d8f3a"), "shade": Color(0.46, 0.50, 0.60)}, true, 1.2)
	for i in 11:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * size * sqrt((i + 0.5) / 11.0)
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.0
		m.mesh.bottom_radius = 0.13
		m.mesh.height = randf_range(0.8, 1.3)
		m.mesh.radial_segments = 7
		m.material_override = mat
		m.rotation = Vector3(o.z, 0, -o.x) * 0.45
		var tall: float = m.mesh.height
		_keep(m, 0.75, func(n, t): n.position = p + o + Vector3(0, tall * (minf(t * 9.0, 1.0) - maxf(t - 0.6, 0.0) * 2.5 - 0.5), 0))
