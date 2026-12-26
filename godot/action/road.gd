extends "res://showcase/tideline.gd"
## The road from the tram station to the seaside town, as a place in the game: sunflowers to hide in, flooded fields crossed on their banks and a
## sandbar. The approved layout uses its own coordinates; AT is where it stands in the world.

const AT := Vector3(8.5, 0, -170)
const START_Z := -144.0      # north of this line the ground belongs to the road
const MEADOW := Rect2(-29, -44, 47.5, 64.4)
const SUNFLOWERS := [Rect2(-25.6, -39.6, 17.6, 38.6), Rect2(8.4, -40.6, 7.6, 34.6)]
## The dry places you can get to; the others are only for show.
const REACHED := [0, 1, 2, 3, 6]
const SLOPE := Rect2(20.4, -51.0, 3.2, 60.0)       # the embankment the rails climb to the bridge
const SIDE := 1.2            # how far from the middle of the bridge you can walk
const LAST := 52.5           # where the last tram blocks the way over it
## What blocks the way: a radius or half sizes, and its height.
const BLOCK := {"pole": [0.18, 5.0], "scare": [0.3, 1.8], "trunk": [0.32, 3.0], "bush": [Vector2(1.25, 0.6), 1.15], "signal": [0.3, 5.0], "hives": [Vector2(1.5, 0.45), 1.3], "crate": [0.5, 0.8], "post": [0.12, 3.0],
	"pump": [0.95, 6.0], "rock": [0.85, 0.8], "palm": [0.28, 4.0], "rubble": [0.8, 0.4], "lamp": [0.18, 4.0], "boat": [Vector2(0.75, 1.6), 0.7]}

var world
var lanes: Array = []        # the path and the banks: {a, b, w}, on the map
var rects: Array = []
var stalks: Array = []       # the sunflowers: where each stands
var beds: Array[MultiMesh] = []
var bent := {}               # which lean out of the camera's way, and how far
var plots := {}              # the same flowers, by the square metre they stand on

func build(in_world) -> void:
	world = in_world
	position = AT
	ends = 26.0
	in_world.add_child(self)
	var o := Vector2(AT.x, AT.z)
	rects.append(Rect2(MEADOW.position + o, MEADOW.size))
	for i in REACHED:
		var s: Array = ISLES[i]
		var half := Vector2(s[2] - 1.0, s[3] - 1.0)
		rects.append(Rect2(Vector2(s[0], s[1]) - half + o, half * 2.0))
	rects.append(Rect2(SLOPE.position + o, SLOPE.size))
	rects.append(Rect2(Vector2(17.0, 6.0) + o, Vector2(6.6, 12.0)))      # from the meadow to its foot
	_lane(Vector2(-33, -71.5), Vector2(-33, -75), 1.4)                   # from the bank to the chest
	var line := way.tessellate_even_length(5, 3.0)
	for i in line.size() - 1: if line[i + 1].y < -40.0: _lane(line[i], line[i + 1], 2.0)
	for z in [-58.5, -71.5, -85.0]: _lane(Vector2(-41, z), Vector2(33, z), 0.5)
	for x in [-41.0, -24.0, 16.0, 33.0]: _lane(Vector2(x, -43), Vector2(x, -85.0), 0.5)
	_curve()
	# the fields' water fades out over the sea's, which begins a little earlier
	var paddy: ShaderMaterial = get_node("paddy").material_override
	paddy.set_shader_parameter("shore", -89.0 + AT.z)
	paddy.set_shader_parameter("past", 0.0)
	paddy.render_priority = 1
	get_node("sea").mesh.size.y += 14.0
	get_node("sea").position.z += 7.0

func _lane(a: Vector2, b: Vector2, w: float) -> void:
	var o := Vector2(AT.x, AT.z)
	lanes.append({"a": a + o, "b": b + o, "w": w})

## The rails turn from the station into the meadow.
func _curve() -> void:
	for i in 4:
		var a := (i + 0.5) / 4.0 * PI / 2
		all_of("rails", Vector3(22.7 + sin(a) * 7.8, 0, -150.4 + cos(a) * 7.8) - AT, a)

func _guests() -> void: pass             # the game brings its own monsters

## The land meets the meadow of the station in the south and the town's beach in the north.
func land(p: Vector2) -> Array:
	var d := super(p)
	if p.y > 8.0:
		d[0] = lerpf(d[0], 0.0, smoothstep(8.0, 22.0, p.y))
	if p.y < -144.0:
		var t := smoothstep(-145.0, -152.0, p.y)
		d[0] = lerpf(d[0], world.seaside.sand(p.x, p.y - SEASIDE.z) - 0.015, t)
		d[1] = lerpf(d[1], 0.0, t)
	return d

func height(p: Vector2) -> float: return maxf(land(p - Vector2(AT.x, AT.z))[0], -0.5)

func here(p: Vector2) -> bool: return p.y < START_Z and p.y > AT.z + SEASIDE.z + 16.0

## Among the sunflowers nobody sees you sneak.
func hides(p: Vector3) -> bool:
	var q := Vector2(p.x - AT.x, p.z - AT.z)
	return SUNFLOWERS.any(func(r): return r.has_point(q)) and way.get_closest_point(q).distance_to(q) > 2.7 and q.distance_to(Vector2(-12, -16)) > 2.4

func _solid(at: Vector3, turn: float, x: float, z: float, what, high: float, made := []) -> void:
	var p := at + AT + Basis(Vector3.UP, turn) * Vector3(x, 0, z)
	var s := {"p": Vector2(p.x, p.z), "tall": high}
	if high == 4.6: s.low = -2.0      # you can walk over the bridge's feet, on its deck
	if what is Vector2: s.merge({"h": what, "a": -turn})
	else: s.r = what
	if made: s.merge({"node": made, "gone": 0.0})
	world.solids.append(s)

func put(names: Array, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := super(names, at, turn, size, more)
	if names.is_empty() or at.y < -1.0 or at.y > 3.0: return made
	var what: String = names[0]
	match what:
		"viaduct": for k in [-1, 1]: _solid(at, turn, 3.5 * k, 0, Vector2(0.6, 1.85), 4.6, made)
		"broken": _solid(at, turn, -3.5, 0, Vector2(0.6, 1.85), 4.6, made)
		"stump": _solid(at, turn, 0, 0, Vector2(1.2, 1.8), 4.0, made)
		"tram": _solid(at, turn, 0, 0, Vector2(3.7, 1.2), 3.2, made)
		"diner": _solid(at, turn, 0, 1.1, Vector2(2.7, 1.0), 2.6, made)
		"crown": if world.solids[-1].has("node"):
			world.solids[-1].node.append_array(made)
			world.solids[-1].crown = size
	for b in [BLOCK.get(what), Village.BLOCKS.get(what)]:
		if b == null: continue
		_solid(at, turn, 0, 0, b[0] * size, b[1] * size, made if what in ["trunk", "bush", "palm", "scare"] else [])
		if what == "palm": world.solids[-1].crown = 0.62 * size
		break
	return made

func _many(mesh: Mesh, list: Array, mat: Material, far := 0.0, shade := false) -> void:
	if list.is_empty(): return
	super(mesh, list, mat, far, shade)
	var g: MultiMeshInstance3D = get_child(-1)
	if mat.shader.resource_path.ends_with("grass.gdshader"):
		if not mat in world.grasses: world.grasses.append(mat)
		if far == 0.0: g.visibility_range_end = 75.0
	if mesh != parts.sun and mesh != parts.sun_petals and mesh != parts.sun_heart: return
	beds.append(g.multimesh)
	if stalks: return
	for i in list.size():
		var p: Vector3 = list[i].origin
		stalks.append([list[i].translated(-g.position), p])
		var k := Vector2i(floori(p.x), floori(p.z))
		if not plots.has(k): plots[k] = []
		plots[k].append(i)

## Sunflowers between the camera and the hero lean to the side, as if you had brushed past them.
func part(eye: Vector3, to: Vector3, dt: float) -> void:
	var now := {}
	var along := Vector2(to.x - eye.x, to.z - eye.z).normalized()
	for i in 10:
		var p := eye.lerp(to, i / 9.0) - AT
		var c := Vector2i(floori(p.x), floori(p.z))
		for x in range(-1, 2):
			for z in range(-1, 2):
				for n in plots.get(c + Vector2i(x, z), []):
					var d := Vector2(stalks[n][1].x - p.x, stalks[n][1].z - p.z)
					if d.length() < 0.8 and not now.has(n): now[n] = 1.0 if along.cross(d) >= 0.0 else -1.0
	for n in now: if not bent.has(n): bent[n] = [0.0, now[n]]
	for n in bent.keys():
		var b: Array = bent[n]
		b[0] = move_toward(b[0], 1.0 if now.has(n) else 0.0, dt * 3.5)
		var way_out: Vector3 = Vector3(-along.y, 0, along.x) * b[1]
		var t: Transform3D = stalks[n][0]
		var lean := Basis(Vector3.UP.cross(way_out).normalized(), 1.15 * smoothstep(0.0, 1.0, b[0]))
		for m in beds: m.set_instance_transform(n, Transform3D(lean * t.basis, t.origin))
		if b[0] <= 0.0: bent.erase(n)

## How far along the bridge, and how far to its side.
func span(p: Vector3) -> Vector2:
	var d := Vector2(p.x - AT.x, p.z - AT.z) - START
	return Vector2(d.dot(along), along.cross(d))

## On top of the old railway bridge, and not under it.
func on_bridge(p: Vector3) -> bool:
	if p.y < 3.4: return false
	var s := span(p)
	return s.x > -1.0 and s.x < LAST + 3.0 and absf(s.y) < 3.0

## The nearest place to stand on it.
func bridge(p: Vector3, r: float) -> Array:
	var s := span(p)
	var q := Vector2(clampf(s.x, -1.0, LAST - r), clampf(s.y, -SIDE, SIDE))
	var at := START + along * q.x + along.orthogonal() * -q.y + Vector2(AT.x, AT.z)
	return [Vector3(at.x, DECK, at.y), q.distance_to(s) > 0.001]
