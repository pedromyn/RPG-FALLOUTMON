extends Node3D
## One of the Act 2 weapons, or of the swords of Acts 3 and 4, in a character's hands: both hands' parts, the bow's string and arrow, and the chain with its spiked ball.

const Looks := preload("res://showcase/looks.gd")
const Arms := preload("res://showcase/arms_act2.gd")
const Late := preload("res://showcase/arms_late.gd")
const Hands := preload("res://showcase/hands.gd")
const LONG := 1.15           # how long the chain hangs

static var looks := {}       # shared: the hero is the only one who carries them
var weapon := ""
var hero: Skeleton3D
var pieces := {}             # hand: what it holds
var stretch := 1.0           # how much longer the leaf blade is just now
var drawn := 0.0             # how far the bow is drawn
var strings: Array = []
var arrow: MeshInstance3D
var links: MultiMeshInstance3D
var ball: MeshInstance3D
var head := Vector3.ZERO     # where the ball is, in the world
var speed := Vector3.ZERO
var drive = null             # where it is made to be; without it, it hangs

static func learn() -> void:
	if not looks.is_empty(): return
	looks = Arms.materials()
	Looks.stuff(looks.values())
	looks.merge(Late.materials())

func take(what: String, body: Skeleton3D) -> void:
	weapon = what
	hero = body
	learn()
	var gear: Node = load("res://showcase/arms_%s.glb" % what).instantiate()
	var whole: Mesh = gear.find_children("*", "MeshInstance3D", true, false)[0].mesh
	gear.free()
	for s in ["R", "L"]:
		var m := part(whole, func(n): return _side(n) == s and not n in ["bow_string", "star_link", "star_ball", "star_spike"] and not n.begins_with("arrow"), Arms.GRIP * Hands.side(s))
		if m: pieces[s] = _add(m)
	if what == "bow":
		arrow = _add(part(whole, func(n): return n.begins_with("arrow"), Arms.GRIP))
		for k in 2:
			var line := CylinderMesh.new()
			line.top_radius = 0.004
			line.bottom_radius = 0.004
			line.height = 1.0
			line.radial_segments = 5
			line.material = looks.bow_string
			strings.append(_add(line))
	if what == "star":
		ball = _add(part(whole, func(n): return n in ["star_ball", "star_spike"], Arms.GRIP))
		ball.top_level = true
		links = MultiMeshInstance3D.new()
		links.top_level = true
		links.multimesh = MultiMesh.new()
		links.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		links.multimesh.mesh = part(whole, func(n): return n == "star_link", Arms.GRIP)
		links.multimesh.instance_count = 110
		links.custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0)
		add_child(links)
		head = global_position + Vector3(0, 0.6, 0)

func _side(n: String) -> String: return "L" if n.ends_with("_left") or n.begins_with("shield") or n.begins_with("bow") else "R"

func _add(m: Mesh) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	add_child(n)
	return n

## Those surfaces of a model whose names fit, with the grip at zero and no bones.
static func part(whole: Mesh, fits: Callable, grip: Vector3) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in whole.get_surface_count():
		var n: String = whole.surface_get_material(s).resource_name
		if not fits.call(n): continue
		var a := whole.surface_get_arrays(s)
		a[Mesh.ARRAY_BONES] = null
		a[Mesh.ARRAY_WEIGHTS] = null
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in v.size(): v[i] -= grip
		a[Mesh.ARRAY_VERTEX] = v
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(out.get_surface_count() - 1, looks[n])
	return out if out.get_surface_count() else null

## A point on the weapon: 0 at the hand, 1 at its tip.
func along(t: float, s: String, long: float) -> Vector3:
	if ball:
		var way := (head - hero.global_transform * Hands.place(hero, "R").origin).normalized()
		return head + way * lerpf(-0.45, 0.22, t)
	return hero.global_transform * Hands.place(hero, s) * Vector3(0, 0, -(0.10 + long * t) * stretch)

func animate(dt: float) -> void:
	for s in pieces: pieces[s].transform = global_transform.affine_inverse() * hero.global_transform * Hands.place(hero, s) * Transform3D(Basis.from_scale(Vector3(1, 1, stretch)), Vector3.ZERO)
	if strings: _string()
	if ball: _swing(dt)

func _string() -> void:
	var bow: Transform3D = pieces.L.transform
	var pull: Transform3D = global_transform.affine_inverse() * hero.global_transform * Hands.place(hero, "R")
	var nock := (bow * Vector3(0.323, 0, 0)).lerp(pull.origin, smoothstep(0.0, 0.3, drawn))
	arrow.visible = drawn > 0.05
	arrow.transform = pull
	for k in 2:
		var a: Vector3 = bow * Vector3(0.323, 0, 0.8 if k else -0.8)
		var way := nock - a
		strings[k].transform = Transform3D(Basis(Quaternion(Vector3.UP, way.normalized())) * Basis.from_scale(Vector3(1, way.length(), 1)), (a + nock) * 0.5)

func _swing(dt: float) -> void:
	var tip: Vector3 = hero.global_transform * Hands.place(hero, "R") * Vector3(0, 0, -0.21)
	var floor_: float = hero.global_position.y + 0.20
	if head.distance_to(tip) > 14.0: head = tip      # you were somewhere else a moment ago
	var was := head
	if drive != null: head = head.lerp(drive, 1.0 - exp(-40.0 * dt))
	else:
		speed = (speed + Vector3(0, -14.0 * dt, 0)) * exp(-1.6 * dt)
		head += speed * dt
		var d := head - tip
		if d.length() > LONG: head = tip + d.normalized() * lerpf(d.length(), LONG, 1.0 - exp(-25.0 * dt))
		if head.y < floor_:
			head.y = floor_
			speed *= exp(-7.0 * dt)
	if dt > 0.0: speed = ((head - was) / dt).limit_length(14.0)
	var far := tip.distance_to(head)
	var slack := sqrt(maxf(LONG * LONG - far * far, 0.0)) * 0.42
	var lag := (-speed * 0.018 * minf(far, 2.0)).limit_length(0.45) if drive != null else Vector3.ZERO
	var line := func(t: float) -> Vector3:
		var p := tip.lerp(head, t) + (Vector3(0, -slack, 0) + lag) * sin(PI * t)
		p.y = maxf(p.y, floor_ - 0.17)
		return p
	var long := 0.0
	for k in 12: long += line.call(k / 12.0).distance_to(line.call((k + 1) / 12.0))
	var many := clampi(int(maxf(long - 0.17, 0.0) / 0.088), 1, links.multimesh.instance_count)
	links.multimesh.visible_instance_count = many
	var share := maxf(long - 0.17, 0.05) / maxf(long, 0.06)
	links.global_transform = Transform3D(Basis.IDENTITY, tip)
	for k in many:
		var at: Vector3 = line.call((k + 0.5) / many * share)
		var way: Vector3 = line.call((k + 1.0) / many * share) - line.call(float(k) / many * share)
		links.multimesh.set_instance_transform(k, Transform3D(_look(way).rotated(way.normalized(), PI * 0.5 * (k % 2) + 0.35) if way.length() > 0.001 else Basis.IDENTITY, at - tip))
	var last: Vector3 = head - line.call(share)
	ball.global_transform = Transform3D(_look(last), head - last.normalized() * 0.185)

static func _look(way: Vector3) -> Basis:
	if way.length() < 0.001: return Basis.IDENTITY
	return Basis.looking_at(way, Vector3.UP if absf(way.normalized().y) < 0.95 else Vector3.RIGHT)
