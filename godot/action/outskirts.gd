extends "res://showcase/village_more.gd"
## Around the first village: the millside in the west, the monsters' green in the east and the tram station behind the spring.
## The approved design, with what is solid, the deck of the treehouse to climb to, and your own monsters on the green.

const DECK := 5.55 * 1.15                # height of the treehouse's deck
const LEAN := 0.35                       # how the tree is turned
## Places on the green for the monsters that wait with Tamsin: x, z, turn.
const SPOTS := [[27.4, -72.6, 0.2], [31.8, -72.8, -0.2], [22.0, -77.4, 0.4], [36.8, -73.0, -0.3], [34.6, -82.6, -0.8], [24.4, -87.8, 0.6], [36.2, -94.0, -0.5], [20.0, -71.4, 0.7]]
const PLATFORM := Rect2(-9.9, -141.5, 17.8, 3.9)

var world
var living: Array = []                   # which monsters are on the green now
var running := false                     # the stream, once the spring flows again
var crown: Array = []

func build(in_world) -> void:
	world = in_world
	in_world.add_child(self)
	for s in [["Stream", false], ["Trough", false]]: for m in find_children(s[0] + "*", "MeshInstance3D", false, false): m.visible = s[1]

func _solid(at: Vector3, turn: float, size: float, x: float, z: float, what, high: float, made := []) -> void:
	var p := at + Basis(Vector3.UP, turn) * Vector3(x, 0, z) * size
	var s := {"p": Vector2(p.x, p.z), "tall": high * size}
	if what is Vector2: s.merge({"h": what * size, "a": -turn})
	else: s.r = what * size
	if made: s.merge({"node": made, "gone": 0.0})
	world.solids.append(s)

func all_of(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := super(what, at, turn, size, more)
	match what:
		"mill":
			_solid(at, turn, 1.0, 4.05, 0.2, Vector2(0.75, 1.9), 3.4)
			_solid(at, turn, size, 0.1, 0.1, Vector2(2.45, 2.1), 6.0, made)
		"cottage", "taller": _solid(at, turn, size, 0, 0, Vector2(Village.SIZES[what].x, Village.SIZES[what].z), Village.SIZES[what].y, made)
		"forge":
			_solid(at, turn, size, -1.35, -1.0, Vector2(0.9, 0.8), 6.0)
			_solid(at, turn, size, 0, -1.85, Vector2(2.5, 0.12), 3.4, made)
			_solid(at, turn, size, 1.75, 0.95, Vector2(0.65, 0.38), 0.85)
			_solid(at, turn, size, 0.25, 0.35, 0.36, 1.0)
			for k in [-1, 1]: _solid(at, turn, size, 2.45 * k, 1.75, 0.16, 3.0)
		"green":
			for k in [-1, 1]:
				_solid(at, turn, size, 2.1 * k, 0, Vector2(0.14, 3.4), 2.6, made if k == 1 else [])
				_solid(at, turn, size, 1.4 * k, 3.4, Vector2(0.7, 0.14), 2.6)
			_solid(at, turn, size, 0, -3.4, Vector2(2.1, 0.14), 2.6)
		"den": _solid(at, turn, size, 0, -0.3, 1.6, 1.7)
		"hives": _solid(at, turn, size, 0, 0, Vector2(1.5, 0.45), 1.3)
		"tram": _solid(at, turn, size, 0, 0, Vector2(3.7, 1.2), 3.2, made)
		"stopper": _solid(at, turn, size, 0.3, 0, Vector2(0.6, 1.1), 1.1)
		"sacks": _solid(at, turn, size, 0, 0.2, 0.55, 0.8)
		"tree":
			_solid(at, turn, size, 0, 0, 1.7, 5.0)
			for i in 4: _solid(at, turn - 1.95 + i * 0.47, size, 0, 2.1, 0.7, 1.9)      # the lower steps
			for m in made: if m.mesh == parts.tree_crown: crown.append(m)
		"cabin": crown.append_array(made)
		"station": for x in [-4.6, 0.0, 4.6]: _solid(at, turn, size, x, -0.4, 0.14, 3.6)
	return made

func _made(what: String, x: float, z: float, turn := 0.0, size := 1.0) -> void:
	super(what, x, z, turn, size)
	if what == "crate": _solid(Vector3(x, 0, z), turn, size, 0, 0, 0.5, 0.8)
	if not Village.BLOCKS.has(what): return
	var b: Array = Village.BLOCKS[what]
	_solid(Vector3(x, 0, z), turn, size, 0, 0, b[0], b[1])

func put(names: Array, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := super(names, at, turn, size, more)
	if names.size() > 0:
		if names[0] == "trunk":
			_solid(at, turn, size, 0, 0, 0.32, 3.0, made)
			world.solids[-1].crown = size
		if names[0] == "trough" and made.size() > 1: made[1].name = "Trough%d" % at.z
		if names[0] == "bench" and at.y > 0.1: _solid(at, turn, size, 0, 0, Village.BLOCKS.bench[0], 0.9)
		if names[0] == "barrel" and at.y > 0.1: _solid(at, turn, size, 0, 0, 0.36, 1.3)
	return made

func _guests() -> void: pass             # your own monsters live here

## Who waits with Tamsin walks about on the green.
func home_for(box: Array, sizes: Dictionary) -> void:
	var now := box.slice(0, SPOTS.size())
	if now == living: return
	living = now.duplicate()
	for g in guests: g.queue_free()
	guests.clear()
	for i in now.size():
		var m := Monster.new()
		m.species = now[i]
		m.position = Vector3(SPOTS[i][0], 0, SPOTS[i][1])
		m.rotation.y = SPOTS[i][2]
		m.scale = Vector3.ONE * sizes[now[i]].size * 1.15
		add_child(m)
		guests.append(m)

## The spring feeds the stream, and the stream turns the mill.
func flow(on: bool) -> void:
	running = on
	for m in find_children("Stream*", "MeshInstance3D", false, false) + find_children("Trough*", "MeshInstance3D", false, false): m.visible = on

func live(dt: float, hero: Vector3) -> void:
	clock += dt
	if running: turns.rotation.x -= dt * 0.7
	for i in guests.size():
		var g: Node3D = guests[i]
		var d := hero - g.position
		if d.length() > 40.0: continue
		var near := d.length() < 4.0 and hero.y < 1.0
		g.walk = 0.0
		if near: g.rotation.y = lerp_angle(g.rotation.y, atan2(d.x, d.z), 1.0 - exp(-4.0 * dt))
		else:                                    # a small round, then a rest
			var spot := Vector3(SPOTS[i][0], 0, SPOTS[i][1])
			var t := fposmod(clock * 0.25 + i * 0.37, 2.0)
			var goal := spot + Vector3(sin(floorf(clock * 0.125 + i * 0.185) * 2.4 + i), 0, cos(floorf(clock * 0.125 + i * 0.185) * 2.4 + i)) * 1.0
			var way := goal - g.position
			if t < 1.0 and way.length() > 0.1:
				g.position += way.normalized() * minf(0.8 * dt, way.length())
				g.rotation.y = lerp_angle(g.rotation.y, atan2(way.x, way.z), 1.0 - exp(-5.0 * dt))
				g.walk = 0.7
		g.animate(dt)
	var up := hero.y > 3.0
	for m in crown: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if up and m.mesh == parts.tree_crown else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# ---- the treehouse -----------------------------------------------------
func _round(angle: float, far: float, y: float) -> Vector3: return TREE + Vector3(sin(angle + LEAN) * far, y, cos(angle + LEAN) * far)
func foot() -> Vector3: return _round(-2.42, 2.9, 0.0)
func top() -> Vector3: return _round(2.55, 3.5, DECK)
func on_deck(p: Vector3) -> bool: return p.y > 3.0 and Vector2(p.x - TREE.x, p.z - TREE.z).length() < 9.0

## The nearest place to stand on the deck: between trunk and rail, and outside the cabin.
func deck(p: Vector3, r: float) -> Array:
	var d := Vector2(p.x - TREE.x, p.z - TREE.z)
	var q := d.normalized() * clampf(d.length(), 1.35 + r, 4.35 - r) if d.length() > 0.01 else Vector2(0, -2.5)
	var l := q.rotated(LEAN)                 # in the cabin's directions
	var x := 1.75 + r
	if absf(l.x) < x and l.y > 1.0 - r:
		if x - absf(l.x) < l.y - 1.0 + r and q.length() < 4.0: l.x = x * (1.0 if l.x >= 0.0 else -1.0)
		else: l.y = 1.0 - r
		q = l.rotated(-LEAN)
		if q.length() < 1.35 + r or q.length() > 4.35 - r: q = Vector2(sin((1.0 if l.x >= 0.0 else -1.0) * 0.95 + LEAN), cos((1.0 if l.x >= 0.0 else -1.0) * 0.95 + LEAN)) * clampf(q.length(), 2.6, 4.35 - r)
	return [Vector3(TREE.x + q.x, DECK, TREE.z + q.y), q.distance_to(d) > 0.001]

## The platform of the station is a step up; its edge is sloped, so that nobody jumps.
static func height(p: Vector2) -> float:
	if not PLATFORM.grow(0.35).has_point(p): return 0.0
	var d := (p - PLATFORM.get_center()).abs() - PLATFORM.size * 0.5
	return 0.46 * clampf(1.0 - maxf(d.x, d.y) / 0.35, 0.0, 1.0)
