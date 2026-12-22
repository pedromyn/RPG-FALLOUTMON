extends "res://showcase/uphill.gd"
## The way from the soldiers' camp up to the mountains, as a place in the game: a cove, steps of tea, bamboo, maples and a tunnel that is still shut.
## The approved layout uses its own coordinates, in which you walk along -Z. In the world you walk along +X: see `inside` and `outside`.

const AT := Vector3(116.5, 0, -382)
const EAST := 91.5           # east of this line the ground belongs to the hill, on the soldiers' side of the town
const GATE := Vector3(0, TOP, -130.5)      # as far as you get for now
const BLOCK := {"rock": [0.85, 0.9], "palm": [0.28, 4.0], "crate": [Vector2(0.42, 0.42), 0.85], "toro": [0.45, 2.0], "jizo": [0.42, 1.1], "trunk": [0.32, 3.0], "dry": [Vector2(2.2, 1.6), 3.4], "stop": [Vector2(1.5, 0.9), 2.6], "raillamp": [0.18, 3.6], "signal": [0.3, 5.0], "boat": [Vector2(0.75, 1.6), 0.7]}

var world
var lanes: Array = []        # the path and the places beside it: {a, b, w}, on the map
var rects: Array = []

static func outside(p: Vector2) -> Vector2: return Vector2(AT.x - p.y, AT.z + p.x)
static func inside(p: Vector2) -> Vector2: return Vector2(p.y - AT.z, AT.x - p.x)

func build(in_world) -> void:
	world = in_world
	ends = 31.0
	position = AT
	rotation.y = -PI / 2
	in_world.add_child(self)
	for c in get_children():
		if c.name == "sea": c.queue_free()      # the world has one sea for everything
		elif c is MeshInstance3D and c.position.y > TOP and c.position.y < TOP + 1.0 and c.mesh is PlaneMesh: c.queue_free()      # mist at knee height is a hard line across the trees from here
	var a := outside(Vector2(-7.0, 32.0))
	var b := outside(Vector2(9.0, 0.0))
	rects.append(Rect2(a, b - a))
	var line_ := way.tessellate_even_length(5, 3.0)
	for i in line_.size() - 1: if line_[i + 1].y > GATE.z: _lane(line_[i], line_[i + 1], 2.3 if line_[i].y > -82.0 else 4.2)
	for r in ROOM: _lane(way.get_closest_point(Vector2(r[0], r[1])), Vector2(r[0], r[1]), r[2] - 0.3)

func _lane(a: Vector2, b: Vector2, w: float) -> void: lanes.append({"a": outside(a), "b": outside(b), "w": w})

func here(p: Vector2) -> bool: return p.x > EAST and p.y < -330.0
func height(p: Vector2) -> float: return maxf(land(inside(p))[0], -0.5)
## How far up you are: 0 by the sea, 1 under the maples. The sky changes among the bamboo.
func far_up(p: Vector2) -> float: return smoothstep(78.0, 100.0, p.x - AT.x) if here(p) else 0.0
func place(x: float, z: float) -> Vector3:
	var p := outside(Vector2(x, z))
	return Vector3(p.x, height(p), p.y)

## The cove meets the sand of the soldiers' camp and sinks into the sea beside it.
func land(p: Vector2) -> Array:
	var d := super(p)
	if p.y > 8.0:
		var by_camp := smoothstep(18.0, 12.0, absf(p.x))
		d[0] = lerpf(d[0], -1.9, smoothstep(10.0, 24.0, p.y) * (1.0 - by_camp)) - 0.02 * smoothstep(8.0, 16.0, p.y)
	return d

func _process(dt: float) -> void: if is_visible_in_tree(): animate(dt)
func _sky() -> void: pass                # the world's own sky and sun
func air(_t: float) -> void: pass
func _guests() -> void: pass             # the game brings its own monsters

func _solid(at: Vector3, turn: float, x: float, z: float, what, high_: float, made := []) -> void:
	var l := at + Basis(Vector3.UP, turn) * Vector3(x, 0, z)
	var s := {"p": outside(Vector2(l.x, l.z)), "tall": at.y + high_}
	if what is Vector2: s.merge({"h": what, "a": -(turn - PI / 2)})
	else: s.r = what
	if made: s.merge({"node": made, "gone": 0.0})
	world.solids.append(s)

func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := super(what, at, turn, size, more)
	if at == Vector3.ZERO: return made
	if what == "portal": for k in [-1, 1]: _solid(at, turn, 3.6 * k, 0, Vector2(1.2, 1.0), 6.0)
	if what == "fish": _solid(at, turn, 0, 0, 0.16, 5.0)
	if what == "crown" and world.solids[-1].has("node"):
		world.solids[-1].node.append_array(made)
		world.solids[-1].crown = size
	if BLOCK.has(what): _solid(at, turn, 0, 0, BLOCK[what][0] * size, BLOCK[what][1] * size, made if what in ["trunk", "dry", "stop", "palm"] else [])
	return made

## The stems beside the path are solid.
func _many(names: Array, list: Array, more := {}, far := 0.0, shade := true) -> void:
	super(names, list, more, far, shade)
	if not names[0] in ["bamboo", "pine", "maple"]: return
	for t: Transform3D in list:
		if off(Vector2(t.origin.x, t.origin.z)) < 7.0: _solid(t.origin, 0.0, 0, 0, 0.16 if names[0] == "bamboo" else 0.34, 4.0)
