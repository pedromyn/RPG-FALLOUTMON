extends Node3D
## A city or a way of places.gd as a place in the game: its scene from showcase/, made lighter to draw, and the ground you can walk on.
## It lies far from everything else, and only the one you are in exists. In its own measure it stands where the scene put it, so a place in the scene plus AT is a place in the world.

const Places := preload("res://action/places.gd")
const Veil := preload("res://action/veil.gd")
const FAR := Vector3(3000, 0, 0)
static var AT := FAR             # other than that only during a giant's fight, see arena.gd
const NEAR := 46.0               # how far the parts of a house stay single
const SEEN := 60.0               # how far away people move
const SIGHT := 420.0
## Shaders that know no places of their own: they need not learn where the scene stands now.
const FREE := ["toon.gdshader", "outline.gdshader", "wallpaper.gdshader", "glow.gdshader", "far.gdshader", "ink.gdshader"]

var world
var key := ""
var about := {}
var town: Node3D                 # the scene
var floor_: Resource             # ground.gd
var env: Environment
var sun: DirectionalLight3D      # the scene's, which only says how the light is
var veil := Veil.new()
var level := 0.0                 # how high you are
var ends := Vector2.ZERO         # where the scene lets its fog begin and end
var first := 0                   # how many solid things belong to the rest of the world
var folk: Array = []
var hidden: Array = []            # the rest of the world
var kept: Array = []              # places in the scene around which nothing else is put
var ring := 0.0                  # how far from FAR you can walk, during a giant's fight
var plates: Array = []           # ground that is only there then: rectangles in the scene, all at plate_y
var plate_y := 0.0
var thin = null                   # whether the light mode is on

static func here(p: Vector2) -> bool: return p.x > 2000.0

func _init(k := "") -> void: key = k

func build(in_world) -> void:
	world = in_world
	about = Places.about(key)
	first = world.solids.size()
	position = AT
	world.add_child(self)
	for n in world.get_children():
		if n is Node3D and n != world.sun and n != self and n.visible:
			n.visible = false
			hidden.append(n)
	town = load("res://showcase/%s.gd" % about.scene).new()
	town.visited = true
	add_child(town)
	town.set_process(false)
	for n in town.find_children("*", "WorldEnvironment", true, false):
		env = n.environment
		town.remove_child(n)
		n.queue_free()
	for n in town.find_children("*", "DirectionalLight3D", true, false):
		sun = n
		sun.visible = false
	ends = Vector2(env.fog_depth_begin, env.fog_depth_end)
	folk = town.people.duplicate()
	floor_ = load("res://action/ground/%s.res" % key)
	if about.has("planks") or not about.has("paths"): _planks()
	veil.over(town)
	_move_shaders()
	world.trim.set_light(world.trim.light)      # takes the ink lines off the new things too

## Boards over the holes in a way, where check/ground.gd laid a bridge.
func _planks() -> void:
	var boards := []
	for i in range(0, floor_.bridges.size(), 2):
		var a: Vector3 = floor_.bridges[i]
		var b: Vector3 = floor_.bridges[i + 1]
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var n := maxi(1, roundi(a.distance_to(b) / 0.56))
		for k in n: boards.append(Transform3D(Basis(side * (2.5 + 0.3 * sin(k * 2.3 + i)), side.cross(along) * 0.12, along * 0.48).rotated(along, 0.03 * sin(k * 1.7)), a.lerp(b, (k + 0.5) / n) - Vector3(0, 0.05, 0)))
	if boards.is_empty(): return
	var g := MultiMeshInstance3D.new()
	g.multimesh = MultiMesh.new()
	g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	g.multimesh.mesh = BoxMesh.new()
	g.multimesh.instance_count = boards.size()
	for i in boards.size(): g.multimesh.set_instance_transform(i, boards[i])
	g.material_override = load("res://showcase/looks.gd").toon({"tint": Color(about.get("planks", "a87850")), "shade": Color(0.62, 0.52, 0.70)})
	town.add_child(g)

## Many shaders paint by where a point lies in the scene. They are told how far the scene has been moved.
func _move_shaders() -> void:
	var made := {}
	var done := {}
	var by := "vec3(%.1f, %.1f, %.1f)" % [AT.x, AT.y, AT.z]
	for g in town.find_children("*", "GeometryInstance3D", true, false):
		var m: Material = g.material_override
		while m is ShaderMaterial:
			if not done.has(m):
				done[m] = true
				var from: Shader = m.shader
				if from.resource_path != "" and not from.resource_path.get_file() in FREE:
					if not made.has(from):
						var code := from.code.replace("(MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz", "((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - %s)" % by).replace("CAMERA_POSITION_WORLD", "(CAMERA_POSITION_WORLD - %s)" % by)
						made[from] = from
						if code != from.code:
							made[from] = Shader.new()
							made[from].code = code
					m.shader = made[from]
			m = m.next_pass

func leave() -> void:
	world.place = null
	for n in hidden: if is_instance_valid(n): n.visible = true
	world.home.environment = world.air
	world.trim.set_light(world.trim.light)
	queue_free()

func start() -> Vector3: return floor_.stand(about.start) + AT
func goal() -> Vector3: return floor_.stand(about.goal) + AT

## Light and fog of the place you are in.
func look(at: Vector3) -> void:
	var p := at - AT
	level = at.y
	if town.has_method("set_hour"):
		town.set_hour(town.hour_at(p.z))
		ends = Vector2(env.fog_depth_begin, env.fog_depth_end)
	world.home.environment = env
	env.glow_enabled = not world.trim.light
	world.sun.rotation = sun.rotation
	world.sun.light_color = sun.light_color
	world.sun.light_energy = sun.light_energy * (0.6 if world.trim.compatible() else 1.0)
	if not world.trim.light: world.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	world.sun.directional_shadow_max_distance = 24.0 if world.trim.light else 50.0
	world.sight = world.trim.sight(SIGHT)
	env.fog_density = 1.0
	env.fog_depth_end = minf(ends.y, world.sight)
	env.fog_depth_begin = minf(ends.x, env.fog_depth_end * 0.4)
	env.fog_depth_curve = 1.6
	world._mist(env)
	if thin != world.trim.light:                  # in the light mode the houses become plain closer by
		thin = world.trim.light
		for g in town.get_children():
			if not g is GeometryInstance3D: continue
			if not g.has_meta("range"): g.set_meta("range", Vector2(g.visibility_range_begin, g.visibility_range_end))
			var r: Vector2 = g.get_meta("range") * (0.6 if thin else 1.0)
			g.visibility_range_begin = r.x
			g.visibility_range_end = r.y
	veil.look(true, at + Vector3(0, 1.0, 0))

func live(dt: float, at: Vector3) -> void:
	town.people = folk.filter(func(b): return b.global_position.distance_to(at) < SEEN)
	for b in folk: b.visible = b in town.people
	town.animate(dt)

# ---- where you can stand ----
## The floor under a place that is nearest to the height you are at.
func height(p: Vector2) -> float:
	var y: float = floor_.height(Vector3(p.x - AT.x, level, p.y - AT.z), 60.0)
	return level if is_nan(y) else y

## Moves a round body to where it can stand. The second result says whether something was in the way.
func settle(p: Vector3, r: float) -> Array:
	var to := p
	if ring > 0.0:
		var out := Vector2(p.x - FAR.x, p.z - FAR.z).limit_length(ring - r)
		to = Vector3(FAR.x + out.x, p.y, FAR.z + out.y)
	var on: Vector3 = _plate(to - AT) if not plates.is_empty() else floor_.stand(to - AT)
	for i in range(first, world.solids.size()):                    # chests, and people who wait for you
		var s: Dictionary = world.solids[i]
		if on.y > s.tall or on.y + 1.5 < s.get("low", -99.0): continue
		var d := Vector2(on.x + AT.x, on.z + AT.z) - Vector2(s.p)
		var wide: float = r + (s.r if s.has("r") else s.h.length() * 0.85)
		if d.length() >= wide: continue
		d = (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * wide
		on = floor_.stand(Vector3(s.p.x + d.x - AT.x, on.y, s.p.y + d.y - AT.z))
	on += AT
	return [on, Vector2(on.x - p.x, on.z - p.z).length() > 0.001]

## On one of the plates, or on the ground beside them.
func _plate(p: Vector3) -> Vector3:
	var on: Vector3 = floor_.stand(p)
	var best := Vector2(on.x - p.x, on.z - p.z).length()
	for r: Rect2 in plates:
		var q := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.z, r.position.y, r.end.y))
		var d := q.distance_to(Vector2(p.x, p.z))
		if d <= best:
			best = d
			on = Vector3(q.x, plate_y, q.y)
	return on

## The ground nearest to a place in the world, also outside the ring of a fight.
func settle_free(p: Vector3) -> Vector3: return floor_.stand(p - AT) + AT

## How much of the way from a to b is free, 0 to 1.
func clear(a: Vector3, b: Vector3, margin := 0.0) -> float:
	var n := maxi(2, int(a.distance_to(b) / 0.25))
	for i in range(1, n + 1): if floor_.solid(a.lerp(b, float(i) / n) - AT, margin): return float(i - 1) / n
	return 1.0

## Is there ground all around a place of the scene, so far away?
func open(p: Vector3, room: float) -> bool:
	for a in 8: if is_nan(floor_.level(floor_._at(p + Vector3(sin(a * TAU / 8.0), 0, cos(a * TAU / 8.0)) * room), p.y, 1.6)): return false
	return true

## Open places to put something: each at least `apart` from the others and from where you come in and leave, and not far from the way between those. The same ones each time.
func spots(count: int, apart: float, aside: float, seed_ := 1, room := 2.4) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var from := Vector2(about.start.x, about.start.z)
	var to := Vector2(about.goal.x, about.goal.z)
	var all := []
	var g = floor_
	for i in 6000:
		if all.size() >= count: break
		var x := rng.randi_range(3, g.wide - 4)
		var z := rng.randi_range(3, g.deep - 4)
		var k: int = z * g.wide + x
		if g.first[k + 1] == g.first[k]: continue
		var p := Vector3(g.corner.x + (x + 0.5) * g.cell, g.floors[g.first[k + 1] - 1], g.corner.y + (z + 0.5) * g.cell)
		var q := Vector2(p.x, p.z)
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q, from, to)) > aside or q.distance_to(from) < 20.0 or q.distance_to(to) < 12.0: continue
		if all.any(func(o): return o.distance_to(p) < apart) or kept.any(func(o): return o.distance_to(p) < 10.0): continue
		if open(p, room): all.append(p)
	if all.size() < count and apart > 7.0: return spots(count, apart * 0.75, aside, seed_, room)
	if all.size() < count and room > 1.5: return spots(count, 14.0, aside, seed_, room * 0.8)      # a narrow way; what stands there must still let you pass
	return all.map(func(p): return p + AT)
