extends Node3D
## Short-lived effects: ground warnings, sparks, puffs, numbers, shots and the blade's trail.

const Words := preload("res://action/words.gd")
const Looks := preload("res://showcase/looks.gd")
var world                    # to lay marks on a slope
var live: Array = []          # {node, age, life, step}
var trail := MeshInstance3D.new()
var cord := MeshInstance3D.new()
var held := 0.0
var ribbons := {}             # who swings: [base, tip, age, tint]
const LINGER := 0.25          # seconds
var glow: StandardMaterial3D
const SHAPE := {"": 0, "Ember": 1, "Tide": 2, "Volt": 3, "Bloom": 4, "Stone": 5, "Scrap": 3}
const CAP := 420
var motes: Array = []         # flying particles, drawn as cards that face the camera
var shine := MultiMeshInstance3D.new()
var cards := MultiMeshInstance3D.new()

func _ready() -> void:
	glow = StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.disable_fog = true
	trail.mesh = ImmediateMesh.new()
	trail.material_override = ShaderMaterial.new()
	trail.material_override.shader = preload("res://action/slash.gdshader")
	trail.material_override.render_priority = 3
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trail)
	cord.mesh = ImmediateMesh.new()
	cord.material_override = glow
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cord)
	_motes(shine, true)
	_motes(cards, false)

func _motes(n: MultiMeshInstance3D, lit: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = CAP
	mm.visible_instance_count = 0
	n.multimesh = mm
	var mat := ShaderMaterial.new()
	mat.shader = load("res://action/mote.gdshader")
	mat.set_shader_parameter("glow", lit)
	mat.render_priority = 3
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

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
	var im: ImmediateMesh = trail.mesh
	im.clear_surfaces()
	for who in ribbons.keys():
		for r in ribbons[who]: r[2] += dt
		ribbons[who] = ribbons[who].filter(func(r): return r[2] < LINGER)
		if ribbons[who].is_empty(): ribbons.erase(who)
		elif ribbons[who].size() > 1: _crescent(im, ribbons[who])
	_step_motes(dt)
	_draw_motes()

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

## The light behind a blade, from hilt to tip. Call it every step of the cut; `who` keeps the blades of two fighters apart, `strand` those of one.
func swing(base: Vector3, tip: Vector3, tint := Color("2f8cff"), who = null, age := 0.0, strand := 0, wide := 0.95) -> void:
	var id := Vector2i(hash(who.get_instance_id()) if who else 0, strand)
	if ribbons.has(id) and ribbons[id][-1][2] > 0.08: ribbons.erase(id)      # the next swing begins its own
	if not ribbons.has(id): ribbons[id] = []
	ribbons[id].append([base, tip, age, tint, wide])

## A moon of light: widest just behind the blade, and drawn to a point where the cut began.
func _crescent(im: ImmediateMesh, r: Array) -> void:
	const FINE := 6
	var last := (r.size() - 1) * FINE
	var ways := [0.0]                                         # how far the tip had come at each step
	for k in range(1, r.size()): ways.append(ways[-1] + r[k][1].distance_to(r[k - 1][1]))
	if ways[-1] < 0.05: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in last + 1:
		var k := mini(i / FINE, r.size() - 2)
		var t := float(i - k * FINE) / FINE
		var a: Array = r[maxi(k - 1, 0)]
		var b: Array = r[k]
		var c: Array = r[k + 1]
		var d: Array = r[mini(k + 2, r.size() - 1)]
		var tip: Vector3 = b[1].cubic_interpolate(c[1], a[1], d[1], t)
		var hilt: Vector3 = b[0].cubic_interpolate(c[0], a[0], d[0], t)
		var along: float = lerpf(ways[k], ways[k + 1], t) / ways[-1]      # 0 where the cut began, 1 at the blade
		var wide: float = b[4] * sin(PI * pow(along, 1.35) * 0.80)
		var left := 1.0 - lerpf(b[2], c[2], t) / LINGER
		for side in 2:
			im.surface_set_color(Color(b[3], left))
			im.surface_set_uv(Vector2(along, side))
			im.surface_add_vertex(tip.lerp(hilt, wide) if side == 0 else tip)
	im.surface_end()

## Motes of light that run together at a place, which may move.
func gather(at: Callable, tint: Color, time: float) -> void:
	var mat := Looks.shader("glow.gdshader", {"tint": tint, "power": 1.6})
	for i in 7:
		var o := Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1)).normalized() * randf_range(0.7, 1.2)
		var late := randf_range(0.0, 0.45)
		_keep(_ball(randf_range(0.035, 0.06), mat), maxf(time - 0.08, 0.1), func(n, t):
			var u := clampf((t - late) / (1.0 - late), 0.0, 1.0)
			n.position = at.call() + o.rotated(Vector3.UP, u * 1.6) * (1.0 - u * u)
			n.scale = Vector3.ONE * maxf(sin(u * PI) * 1.2, 0.01))

## The ground gives way where something heavy came down: stones fly up and a ring of light runs out.
func crack(p: Vector3, size: float, tint: Color) -> void:
	ring(p + Vector3(0, 0.10, 0), tint.lerp(Color.WHITE, 0.4), size * 1.1)
	var mat := Looks.toon({"tint": Color("b7a184"), "shade": Color(0.55, 0.46, 0.64), "rim": 0.0}, false)
	for i in 8:
		var a := i * TAU / 8.0 + randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(0.16, 0.12, 0.13) * randf_range(0.6, 1.4)
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var high := randf_range(0.5, 1.1)
		_keep(m, randf_range(0.40, 0.55), func(n, t):
			n.position = p + out * size * (0.45 + 0.6 * t) + Vector3(0, 4.0 * high * t * (1.0 - t), 0)
			n.rotation = Vector3(t * 7.0, a, t * 5.0)
			n.scale = Vector3.ONE * (1.0 - t * t * 0.9))

## Two blades meet: a flash, streaks to both sides and a ring that stands upright.
func clash(p: Vector3, way: Vector3) -> void:
	star(p, Color("fff0c0"), 2.6)
	star(p, Color("6fb8ff"), 1.7)
	burst(p, Color("ffc24a"), 22, 9.0, 0.045)
	var side := way.cross(Vector3.UP).normalized()
	for i in 14:
		var to := (side * randf_range(-1, 1) + Vector3.UP * randf_range(-0.5, 1.0)).normalized()
		var from := p + to * 0.25
		beam(from, from + to * randf_range(0.7, 1.9), Color("ffe9b0"), 0.07)

## Fills up over `time` seconds, on the ground. A lane starts at p and runs along `along`.
func warn(p: Vector3, size: float, time: float, along := Vector3.ZERO, tint := Color("ff4a2a"), hole := 0.0) -> Dictionary:
	var m := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://action/telegraph.gdshader")
	mat.set_shader_parameter("tint", tint)
	mat.set_shader_parameter("hole", hole)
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
	m.position.y = p.y + 0.09
	if world and world.hill.here(Vector2(p.x, p.z)): _lay(m)
	return _keep(m, time, func(_n, t): mat.set_shader_parameter("fill", t))

## On a slope the mark lies on the ground.
func _lay(m: MeshInstance3D) -> void:
	var turn := Basis(Vector3.UP, m.rotation.y)
	var at := func(v: Vector3) -> Vector3: return Vector3(v.x, world.height(Vector2(v.x, v.z)), v.z)
	var half: Vector2 = m.mesh.size * 0.5
	var z: Vector3 = at.call(m.position + turn.z * half.y) - at.call(m.position - turn.z * half.y)
	var x: Vector3 = at.call(m.position + turn.x * half.x * 0.6) - at.call(m.position - turn.x * half.x * 0.6)
	m.position = at.call(m.position) + Vector3(0, 0.12, 0)
	m.basis = Basis(x.normalized(), z.cross(x).normalized(), z.normalized()).orthonormalized()

func cancel(e) -> void:
	if e: e.life = 0.0

func number(p: Vector3, text: String, tint := Color.WHITE, size := 1.0) -> void:
	var l := Label3D.new()
	l.text = Words.t(text)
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

## Sparks, embers, drops or chips thrown out of a hit.
func burst(p: Vector3, tint: Color, count := 9, speed := 3.6, size := 0.07, kind := "") -> void:
	kind = _kind(tint, kind)
	var n := count + (6 if kind in ["Ember", "Tide", "Volt"] else 2)
	for i in n:
		var v := Vector3(randf_range(-1, 1), randf_range(0.15, 1.3), randf_range(-1, 1)).normalized() * speed * randf_range(0.45, 1.05)
		_emit(p, v, tint, kind, size * randf_range(1.6, 2.8), randf_range(0.32, 0.7))
	if kind == "Ember":
		for i in 7: _emit(p, Vector3(randf_range(-0.5, 0.5), randf_range(1.4, 2.8), randf_range(-0.5, 0.5)), Color("ff7a24"), "Ember", size * 2.2, randf_range(0.38, 0.62))
		puff(p, Color("94807a"), size * 1.3, 4)
	elif kind == "Tide":
		for i in 6: _emit(p + Vector3(0, 0.1, 0), Vector3(randf_range(-1.4, 1.4), randf_range(1.8, 3.4), randf_range(-1.4, 1.4)), Color("d8f6ff"), "Tide", size * 2.4, 0.5)
	elif kind == "Volt":
		star(p, Color("fff4a8"), 1.4)
		for i in 8: _emit(p, Vector3(randf_range(-1, 1), randf_range(-0.2, 1.2), randf_range(-1, 1)).normalized() * speed * 1.4, Color("fff7b0"), "Volt", size * 2.2, 0.22)

func puff(p: Vector3, tint := Color("efe2c8"), size := 0.28, count := 6) -> void:
	for i in count:
		var a := i * TAU / count + randf()
		var v := Vector3(cos(a), 0.45 + randf() * 0.4, sin(a)) * (0.6 + size)
		_emit(p, v, tint, "", size * randf_range(0.6, 0.95), randf_range(0.45, 0.75), true)

## A short spray that follows a flying shot. Call it while the shot lives.
func spray(p: Vector3, along: Vector3, kind: String, size := 0.12) -> void:
	var back := -along.normalized() if along.length() > 0.01 else Vector3.BACK
	if kind == "Ember":
		for i in 2: _emit(p + back * size * 1.6 + Vector3(randf_range(-size, size), size * 0.8, randf_range(-size, size)), back * 0.5 + Vector3(randf_range(-0.2, 0.2), randf_range(0.9, 1.8), randf_range(-0.2, 0.2)), Color("ff7a24") if i == 0 else Color("ffc056"), "Ember", size * randf_range(0.7, 1.15), randf_range(0.22, 0.38))
		if randf() < 0.4: _emit(p + back * size, Vector3(randf_range(-0.2, 0.2), 0.7, randf_range(-0.2, 0.2)), Color("94807a"), "", size * 1.3, 0.4, true)
	elif kind == "Tide":
		_emit(p + back * size * 0.6, back * 0.4 + Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.5), randf_range(-0.4, 0.4)), Color("7fdcf2"), "Tide", size * randf_range(1.2, 2.0), randf_range(0.3, 0.5))
	else:
		_emit(p, back * 0.5, Color("fff0c0"), kind, size, 0.22)

## Rain over a patch of ground, for heals and fountains.
func rain(p: Vector3, tint: Color, reach := 0.9, count := 16) -> void:
	for i in count:
		var o := Vector3(randf_range(-reach, reach), randf_range(1.6, 2.6), randf_range(-reach, reach))
		_emit(p + o, Vector3(randf_range(-0.2, 0.2), randf_range(-2.4, -1.2), randf_range(-0.2, 0.2)), tint, "Tide", randf_range(0.12, 0.20), randf_range(0.5, 0.8))
	ring(p + Vector3(0, 0.1, 0), tint, reach * 1.8)

## A beam of light that thins out.
func beam(a: Vector3, b: Vector3, tint: Color, wide := 1.0) -> void:
	for k in [[0.34 * wide, tint], [0.16 * wide, tint.lerp(Color.WHITE, 0.75)]]:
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

## A blow lands: a short star of light that faces you.
func star(p: Vector3, tint: Color, size: float) -> void:
	var m := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://action/star.gdshader")
	mat.set_shader_parameter("tint", tint)
	mat.render_priority = 4
	m.mesh = QuadMesh.new()
	m.mesh.size = Vector2.ONE * 2.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = p
	mat.set_shader_parameter("turn", randf() * TAU)
	_keep(m, 0.18, func(n, t):
		n.scale = Vector3.ONE * size * (0.55 + 0.75 * sqrt(t))
		mat.set_shader_parameter("fade", 1.0 - t * t))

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
		m.mesh.top_radius = 0.12
		m.mesh.bottom_radius = 0.08
		m.mesh.height = at.distance_to(to) + 0.05
		m.mesh.radial_segments = 6
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var up := (at - to).normalized()
		var side := up.cross(Vector3.FORWARD).normalized()
		m.transform = Transform3D(Basis(side, up, side.cross(up)), (at + to) * 0.5)
		_keep(m, 0.22, func(n, t): n.visible = t < 0.28 or (t > 0.42 and t < 0.62) or t > 0.78)
		if randf() < 0.55:
			var fork := to + Vector3(randf_range(-0.7, 0.7), randf_range(-0.2, 0.35), randf_range(-0.7, 0.7))
			var f := MeshInstance3D.new()
			f.mesh = CylinderMesh.new()
			f.mesh.top_radius = 0.05
			f.mesh.bottom_radius = 0.03
			f.mesh.height = to.distance_to(fork) + 0.04
			f.mesh.radial_segments = 5
			f.material_override = mat
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var fu := (fork - to).normalized()
			var fs := fu.cross(Vector3.FORWARD).normalized()
			if fs.length() < 0.1: fs = fu.cross(Vector3.RIGHT).normalized()
			f.transform = Transform3D(Basis(fs, fu, fs.cross(fu)), (fork + to) * 0.5)
			_keep(f, 0.16, func(n, t): n.visible = t < 0.55)
		_emit((at + to) * 0.5, Vector3(randf_range(-1.5, 1.5), randf_range(-0.4, 1.2), randf_range(-1.5, 1.5)), Color("fff4a0"), "Volt", 0.16, 0.2)
		at = to
	star(p + Vector3(0, 0.4, 0), Color("fff6c0"), 1.7)
	burst(p + Vector3(0, 0.1, 0), Color("ffe95a"), 10, 4.2, 0.07, "Volt")
	ring(p + Vector3(0, 0.1, 0), Color("ffe95a"), 1.3)

## A drawn flame that stands on the ground.
func fire(size: float, blue: bool) -> Node3D:
	var mat := Looks.shader("blaze.gdshader", {"deep": Color("2f5cff"), "mid": Color("4fc4ff"), "hot": Color("e6ffff")}) if blue else Looks.shader("blaze.gdshader")
	var n := Node3D.new()
	for k in [[Vector3.ZERO, 1.0], [Vector3(0.17, 0, 0.07), 0.62], [Vector3(-0.15, 0, 0.10), 0.5]]:
		var low := _ball(0.17 * size * k[1], mat)
		low.position = k[0] * size + Vector3(0, 0.15 * size * k[1], 0)
		n.add_child(low)
		var tip := MeshInstance3D.new()
		tip.mesh = CylinderMesh.new()
		tip.mesh.top_radius = 0.0
		tip.mesh.bottom_radius = 0.155 * size * k[1]
		tip.mesh.height = 0.55 * size * k[1]
		tip.mesh.radial_segments = 10
		tip.mesh.rings = 3
		tip.material_override = mat
		tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tip.position = k[0] * size + Vector3(0, 0.48 * size * k[1], 0)
		n.add_child(tip)
	return n

func flame(p: Vector3, life: float, size := 1.0, blue := false) -> void:
	var turn := randf() * TAU
	_keep(fire(size, blue), life, func(n, t):
		n.position = p
		n.rotation.y = turn
		n.scale = Vector3.ONE * clampf(minf(t * life * 8.0, (1.0 - t) * life * 4.0), 0.01, 1.0) * (1.0 + 0.08 * sin(t * life * 22.0 + turn)))

## A puddle of Beakerbill's brew.
func puddle(p: Vector3, life: float, size: float, tint := Color("7fe04a"), shade := Color(0.42, 0.66, 0.62)) -> void:
	var m := MeshInstance3D.new()
	m.mesh = CylinderMesh.new()
	m.mesh.top_radius = 0.94
	m.mesh.bottom_radius = 1.0
	m.mesh.height = 0.05
	m.material_override = Looks.toon({"tint": tint, "shade": shade, "gloss": 1.0}, false)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_keep(m, life, func(n, t):
		n.position = p + Vector3(0, 0.06, 0)
		n.scale = Vector3(1, 1, 1) * maxf(size * minf(minf(t * life * 6.0, (1.0 - t) * life * 2.0), 1.0), 0.01))

## A wave that rolls along the ground.
func wave(p: Vector3, along: Vector3, far: float, time: float) -> Dictionary:
	var n := Node3D.new()
	for k in [[0.62, 2.9, "3fa8d8", Vector3.ZERO], [0.40, 2.7, "8fe0f2", Vector3(0, 0.36, 0.16)], [0.20, 2.8, "ffffff", Vector3(0, 0.68, 0.30)]]:
		var m := MeshInstance3D.new()
		m.mesh = CapsuleMesh.new()
		m.mesh.radius = k[0]
		m.mesh.height = k[1] + k[0]
		m.rotation.z = PI / 2
		m.position = k[3]
		m.material_override = Looks.toon({"tint": Color(k[2]), "shade": Color(0.56, 0.66, 0.86), "gloss": 0.6}, false)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)
	n.rotation.y = atan2(along.x, along.z)
	return _keep(n, time, func(q, t):
		q.position = p + along * far * t
		q.scale = Vector3(1, maxf(minf(t * 6.0, (1.0 - t) * 5.0), 0.02) if t < 0.16 or t > 0.8 else 1.0, 1))

## Something thrown in a bow from a to b: a parcel with a ribbon, or a flask of brew.
func lob(a: Vector3, b: Vector3, time: float, what := "parcel") -> Dictionary:
	var n := Node3D.new()
	if what != "parcel": n.add_child(_ball(0.17 if what == "flask" else 0.3, Looks.shader("glow.gdshader", {"tint": Color("8fff5a") if what == "flask" else Color("8fe6ff") if what == "drop" else Color("ff9a3a"), "power": 1.2})))
	else: for k in [[Vector3(0.36, 0.30, 0.36), Color("c98f58")], [Vector3(0.375, 0.315, 0.08), Color("e0567c")], [Vector3(0.08, 0.315, 0.375), Color("e0567c")]]:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = k[0]
		m.material_override = Looks.toon({"tint": k[1], "shade": Color(0.66, 0.50, 0.62)}, k[0].x == 0.36, 1.2)
		n.add_child(m)
	return _keep(n, time, func(q, t):
		q.position = a.lerp(b, t) + Vector3(0, sin(t * PI) * 1.9, 0)
		q.rotation = Vector3(t * 5.0, t * 3.0, 0))

## A film reel that spins out to b and comes back, with the film running behind it.
func reel(a: Vector3, b: Vector3, time: float) -> Dictionary:
	var n := Node3D.new()
	var disc := Node3D.new()
	n.add_child(disc)
	var tin := Looks.toon({"tint": Color("c4ccda"), "shade": Color(0.5, 0.5, 0.68), "gloss": 0.8}, true, 1.2)
	var dark := Looks.toon({"tint": Color("2a2132"), "shade": Color(0.5, 0.42, 0.66), "rim": 0.0}, false)
	for k in [[0.40, 0.10, tin, Vector3.ZERO], [0.30, 0.14, dark, Vector3.ZERO], [0.11, 0.18, tin, Vector3.ZERO], [0.07, 0.18, tin, Vector3(0.2, 0, 0)], [0.07, 0.18, tin, Vector3(-0.1, 0, 0.17)], [0.07, 0.18, tin, Vector3(-0.1, 0, -0.17)]]:
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = k[0]
		m.mesh.bottom_radius = k[0]
		m.mesh.height = k[1]
		m.mesh.radial_segments = 20
		m.material_override = k[2]
		m.position = k[3]
		disc.add_child(m)
	var film := MeshInstance3D.new()
	film.mesh = BoxMesh.new()
	film.mesh.size = Vector3(0.02, 0.13, 1.0)
	film.material_override = dark
	n.add_child(film)
	n.rotation.y = atan2(b.x - a.x, b.z - a.z)
	return _keep(n, time, func(q, t):
		var far: float = a.distance_to(b) * (1.0 - absf(1.0 - t * 2.0))
		q.position = a
		disc.position = Vector3(0, 0, far)
		disc.rotation.y = t * 30.0
		film.position = Vector3(0, 0, far * 0.5)
		film.scale = Vector3(1, 1, maxf(far, 0.01)))

## A cone of light from above that follows a monster.
func spot(w, time: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = CylinderMesh.new()
	m.mesh.top_radius = 0.12
	m.mesh.bottom_radius = w.radius + 0.7
	m.mesh.height = 5.0
	m.mesh.cap_bottom = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(1.0, 0.93, 0.6, 0.20)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_keep(m, time, func(n, t):
		n.position = w.position + Vector3(0, 2.5, 0)
		n.visible = w.alive() and (t < 0.85 or fmod(t * time, 0.2) < 0.12))

## Splinters of ice that stand in the ground around a place.
func ice(p: Vector3, size: float, many: int, time := 0.8) -> void:
	var mat := Looks.toon({"tint": Color("bfeeff"), "shade": Color(0.62, 0.74, 0.96), "gloss": 0.9}, true, 1.2)
	for i in many:
		var a := i * TAU / many + randf_range(-0.15, 0.15)
		var o := Vector3(cos(a), 0, sin(a)) * size * randf_range(0.8, 1.0)
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.0
		m.mesh.bottom_radius = randf_range(0.10, 0.19)
		m.mesh.height = randf_range(0.6, 1.2)
		m.mesh.radial_segments = 5
		m.material_override = mat
		m.rotation = Vector3(sin(a), a, -cos(a)) * Vector3(0.4, 1, 0.4)
		var tall: float = m.mesh.height
		_keep(m, time, func(n, t): n.position = p + o + Vector3(0, tall * (minf(t * time * 12.0, 1.0) - maxf(t - 0.8, 0.0) * 5.0 - 0.6), 0))

func thorns(p: Vector3, size: float) -> void:
	var mat := Looks.toon({"tint": Color("6d8f3a"), "shade": Color(0.46, 0.50, 0.60)}, true, 1.2)
	var many := clampi(int(size * 7.0), 11, 26)
	for i in many:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * size * sqrt((i + 0.5) / many)
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.0
		m.mesh.bottom_radius = 0.13
		m.mesh.height = randf_range(0.8, 1.3)
		m.mesh.radial_segments = 7
		m.material_override = mat
		m.rotation = Vector3(o.z, 0, -o.x) / size * 0.6
		var tall: float = m.mesh.height
		_keep(m, 0.75, func(n, t): n.position = p + o + Vector3(0, tall * (minf(t * 9.0, 1.0) - maxf(t - 0.6, 0.0) * 2.5 - 0.5), 0))
	burst(p + Vector3(0, 0.3, 0), Color("86c24a"), 8, 2.4, 0.08, "Bloom")
	puff(p, Color("cfe8a0"), 0.22, 4)

func _kind(tint: Color, kind: String) -> String:
	if kind != "": return kind
	if tint.b > tint.r + 0.12 and tint.b > tint.g - 0.05: return "Tide"
	if tint.g > tint.r + 0.08 and tint.g > tint.b: return "Bloom"
	if tint.r > 0.85 and tint.g > 0.72 and tint.b < 0.55: return "Volt"
	if tint.r > tint.b + 0.25 and tint.r > 0.7: return "Ember"
	if tint.r > 0.55 and tint.b > 0.55 and tint.g < 0.6: return "Scrap"
	if maxf(tint.r, maxf(tint.g, tint.b)) - minf(tint.r, minf(tint.g, tint.b)) < 0.18: return ""
	return "Stone" if tint.r > 0.55 else ""

func _emit(p: Vector3, v: Vector3, tint: Color, kind: String, size: float, life: float, dust := false) -> void:
	if motes.size() >= CAP: motes.pop_front()
	var shape: int = 0 if dust else int(SHAPE.get(kind, 0))
	var lit := (not dust) and kind in ["Ember", "Volt", ""]
	var grav := 1.2 if dust else (7.5 if kind in ["Tide", "Stone", "Scrap"] else (-1.6 if kind == "Ember" else 2.2))
	if kind == "Bloom": grav = 1.4
	motes.append({"p": p, "v": v, "tint": tint, "size": size, "life": life, "age": 0.0, "shape": shape, "lit": lit, "grav": grav, "spin": randf() * TAU, "dust": dust, "kind": kind, "low": 0.04 if p.y > 0.0 and p.y < 4.0 else p.y - 1.2})

func _step_motes(dt: float) -> void:
	var keep: Array = []
	for m in motes:
		m.age += dt
		if m.age >= m.life: continue
		m.v.y -= m.grav * dt
		if m.kind == "Bloom" or m.dust: m.v.x += sin(m.age * 9.0 + m.spin) * dt * 1.4
		if m.kind == "Ember": m.v += Vector3(sin(m.age * 14.0 + m.spin), 0.8, cos(m.age * 11.0 + m.spin)) * dt
		if m.kind == "Volt": m.p += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.04
		m.p += m.v * dt
		if m.p.y < m.low and m.kind in ["Tide", "Stone", "Scrap"]:
			m.p.y = m.low
			m.v.y = absf(m.v.y) * 0.28
			m.v.x *= 0.6
			m.v.z *= 0.6
		keep.append(m)
	motes = keep

func _draw_motes() -> void:
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	var face := cam.global_transform.basis if cam else Basis.IDENTITY
	var lit_i := 0
	var card_i := 0
	for m in motes:
		var t: float = m.age / m.life
		var fade: float = 1.0 - t * t
		var grow: float = m.size * 2.2 * (1.0 + t * (1.8 if m.dust else 0.15)) * (1.0 - t * (0.15 if m.dust else 0.55))
		var tall: float = grow * (1.35 if m.shape == 1 else (1.35 if m.shape == 3 else 1.0))
		var wide: float = grow * (0.55 if m.shape == 3 else (0.85 if m.shape == 2 else 1.0))
		var basis := Basis(face.x * wide, face.y * tall, face.z * grow)
		if m.shape == 3:
			var side := Vector3(m.v.x, 0, m.v.z)
			if side.length() > 0.05: basis = basis.rotated(face.z, atan2(m.v.x, m.v.y) * 0.35)
		elif m.shape == 4: basis = basis.rotated(face.z, m.spin + m.age * 6.0)
		var xf := Transform3D(basis, m.p)
		var col := Color(m.tint.srgb_to_linear(), fade * (0.6 if m.dust else 1.0))      # the engine does not convert these colours itself
		var custom := Color(m.shape / 5.0, t, m.spin, 0)
		if m.lit and lit_i < CAP:
			shine.multimesh.set_instance_transform(lit_i, xf)
			shine.multimesh.set_instance_color(lit_i, col)
			shine.multimesh.set_instance_custom_data(lit_i, custom)
			lit_i += 1
		elif (not m.lit) and card_i < CAP:
			cards.multimesh.set_instance_transform(card_i, xf)
			cards.multimesh.set_instance_color(card_i, col)
			cards.multimesh.set_instance_custom_data(card_i, custom)
			card_i += 1
	shine.multimesh.visible_instance_count = lit_i
	cards.multimesh.visible_instance_count = card_i
