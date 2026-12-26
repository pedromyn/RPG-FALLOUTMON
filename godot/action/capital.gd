extends "res://showcase/city.gd"
## The soldiers' city, the last area, as a place in the game: what is solid, where you can walk, trams that wait for you, and its own evening.
## It stands far from everything else, and a tram from the mountain town takes you there. It is only built when you go there, but height() and the paths are known before.
## Its gate has a clock for each guardian. Those you have settled go, and with the third its doors open.

const Afar := preload("res://action/afar.gd")
const Veil := preload("res://action/veil.gd")
const Dome := preload("res://showcase/dome.gd")
const AT := Vector3(600, 0, 0)
const START := AT + Vector3(-1.0, 0, 62)
const STOP := AT + Vector3(10.0, 0, 64.4)         # where the tram back waits
const WAY := AT + Vector3(-1.0, 0, 70.0)          # where you walk out, once the dome is gone
const SHADE := 45.0          # how far shadows reach
## Flat parts of the houses. The plain blocks behind them throw nearly the same shadow for far less work.
const FLAT := ["twin", "bow", "plain", "shop", "entry", "corner", "cornerg", "cornercap", "mans", "stack", "cakes", "sets", "hats", "buckets", "timers", "dummylady", "dummyman", "dummywave", "dummysit", "cseat", "ctable", "planter", "bike", "pup"]
## Parts too small to be seen from afar.
const FINE := ["drape", "rod", "arm", "brass", "lamp", "belt", "hat", "shirt", "legs", "knob", "tub", "ball", "band", "bloom", "leaf", "pots", "room", "trim", "hand", "red", "dish", "off"]
const SPEED := 3.2           # of the trams
const FLOOR := [Rect2(-15, 45, 30, 27), Rect2(-11.7, -34, 23.4, 82), Rect2(-37, -4.1, 74, 16.2), Rect2(-33.7, -80.6, 67.4, 50.4)]
## Half the width and depth, or the radius, and how tall.
const BLOCK := {"lampost": [0.16, 5.0], "clip": [0.5, 3.0], "mast": [0.16, 7.0], "bobby": [0.17, 3.5], "kiosk": [1.3, 4.0], "booth": [Vector2(0.6, 0.6), 2.9], "letterbox": [0.3, 1.5], "halt": [Vector2(2.2, 0.35), 3.0], "bike": [Vector2(0.15, 0.8), 1.0], "planter": [0.62, 1.1],
	"pclock": [0.3, 5.0], "car": [Vector2(1.9, 0.9), 1.4], "ctable": [0.36, 0.9], "cseat": [0.22, 0.9], "dummyman": [0.26, 1.9], "dummylady": [0.3, 1.8], "dummywave": [0.28, 1.9], "pup": [0.24, 0.9], "trunk": [0.32, 3.0], "bush": [Vector2(1.2, 0.6), 1.1]}

var world
var rects: Array = []
var lanes: Array = []
var evening: Environment
var veil := Veil.new()
var boxes := {}
var gone: Array = []         # how far each tram has come
var pace: Array = []
var hull: Array = []         # the trams, as something solid
var half := Vector2(3.0, 1.1)

var built := false
var doors := {"p": Vector2(AT.x, AT.z + 43.6), "h": Vector2(8.0, 0.9), "a": 0.0, "tall": 9.0, "big": 12.0}      # solid while they are shut
var goal := 0.0              # how far the doors should be open
var broken := -1.0           # how far the dome has come down: -1 nobody knows of it, 1 it is gone for good
var dome: Node3D
var out: Node3D              # the light where the way leads out
var halted := false          # the trams stand still while you fight before the hall

func _init() -> void:
	for r in FLOOR: rects.append(Rect2(r.position + Vector2(AT.x, AT.z), r.size))

func build(in_world) -> void:
	if built: return
	built = true
	world = in_world
	position = AT
	world.add_child(self)
	evening = air()
	for k in ["adjustment_enabled", "adjustment_brightness", "adjustment_contrast", "adjustment_saturation"]: evening.set(k, world.air.get(k))
	_wall(0, -94, 22.5, 11.0, 18.0)          # the clock hall, and its steps
	_wall(0, -83.4, 15.5, 1.8, 1.0)
	_solid(FOUNT, 0.0, 5.0, 3.0)
	for s in [-1.0, 1.0]:
		_wall(10.4 * s, 44.4, 3.0, 2.9, 14.0)
		_wall(24.7 * s, 43.4, 12.0, 1.7, 11.0)
	for t in trams:
		var box := AABB()
		for m in t.get_children(): box = box.merge(m.mesh.get_aabb())
		half = Vector2(box.size.x, box.size.z) * 0.5 * TRAM
		gone.append(track.get_baked_length() * gone.size() / trams.size())
		pace.append(SPEED)
		hull.append({"p": Vector2.ZERO, "h": half, "a": 0.0, "tall": 3.4, "big": half.x + 2.0})
	world.solids.append_array(hull)
	world.solids.append(doors)
	veil.over(self)
	gate.opened = goal
	live(0.0, [])

## settled: which of the three guardians, in the order of the clocks. at_once: without the doors' slow swing.
func look_in(settled: Array, at_once := false) -> void:
	goal = 1.0 if settled.all(func(s): return s) else 0.0
	if not built: return
	for i in 3:
		if settled[i] and not gate.going[i]: gate.start(i)
		elif not settled[i] and gate.going[i]: gate.still(i)
	if at_once: gate.opened = goal

## The dome breaks, from 0 to 1. What was painted on it falls with it, and the real sky is behind.
func shatter(v: float) -> void:
	if not built or v == broken: return
	if broken < 0.0: evening.sky = Dome.sky()
	broken = v
	evening.fog_light_color = Dome.fog(v)
	if v >= 1.0 and out == null: out = load("res://action/journey.gd").lamp(self, WAY - AT, Color("ffe2a0"))
	if v >= 1.0:
		if dome: dome.queue_free()
		dome = null
		return
	if dome == null:
		dome = Dome.new()
		add_child(dome)
	dome.broken = v
## Moves the trams, one behind the other, as far from here as their loop allows.
func clear_way(from: Vector3) -> void:
	var long := track.get_baked_length()
	var gap := half.x * 2.0 + 4.0
	var best := -1.0
	var first := 0.0
	for k in 60:
		var near := INF
		for i in trams.size(): near = minf(near, track.sample_baked(fposmod(long * k / 60.0 + gap * i, long), true).distance_to(from))
		if near > best:
			best = near
			first = long * k / 60.0
	for i in trams.size(): gone[i] = fposmod(first + gap * i, long)
func sunlight() -> Color: return Dome.sun(maxf(broken, 0.0))

func here(p: Vector2) -> bool: return p.x > AT.x - 150.0
func height(p: Vector2) -> float:
	var l := p - Vector2(AT.x, AT.z)
	for r in PAVED: if l.x > r[0] and l.x < r[2] and l.y > r[1] and l.y < r[3]: return PAVE
	return 0.0

func _process(_dt: float) -> void: pass      # the game calls live()

# ---- what is solid ----
func _wall(x: float, z: float, wide: float, deep: float, tall: float) -> void: _solid(Vector3(x, 0, z), 0.0, Vector2(wide, deep), tall)
func _solid(p: Vector3, turn: float, what, tall: float) -> void:
	var s := {"p": Vector2(p.x + AT.x, p.z + AT.z), "tall": p.y + tall}
	if what is Vector2: s.merge({"h": what, "a": -turn, "big": maxf(5.5, what.length() + 1.5)})
	else: s.merge({"r": what, "big": maxf(5.5, what + 1.5)})
	world.solids.append(s)

func put(what: String, x: float, z: float, turn := 0.0, skin := "", y := PAVE, size := 1.0) -> void:
	super(what, x, z, turn, skin, y, size)
	if BLOCK.has(what): _solid(Vector3(x, y, z), turn, BLOCK[what][0] * size, BLOCK[what][1] * size)

func lay(what: String, t: Transform3D, skin := "") -> void:
	super(what, t, skin)
	if what in ["trunk", "bush"]: _solid(t.origin, t.basis.get_euler().y, BLOCK[what][0] * t.basis.get_scale().x, BLOCK[what][1])

## The plain blocks and the walls are boxes: one group of them for every colour and every 20 m, instead of one by one.
func block(low: Vector3, high: Vector3, t: Transform3D, m: Material) -> void:
	var at_ := t * Transform3D(Basis.from_scale(high - low), (low + high) / 2.0)
	var c := [m, Vector2i(floori(at_.origin.x / 20.0), floori(at_.origin.z / 20.0))]
	if not boxes.has(c): boxes[c] = []
	boxes[c].append(at_)

func words(text: String, t: Transform3D, size: float, m: Material) -> void:
	super(text, t, size, m)
	get_child(-1).visibility_range_end = 40.0

func _boxes() -> void:
	var one := BoxMesh.new()
	for c in boxes:
		var middle := Vector3((c[1].x + 0.5) * 20.0, 0, (c[1].y + 0.5) * 20.0)
		var g := MultiMeshInstance3D.new()
		g.multimesh = MultiMesh.new()
		g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		g.multimesh.mesh = one
		g.multimesh.instance_count = boxes[c].size()
		for i in boxes[c].size(): g.multimesh.set_instance_transform(i, Transform3D(boxes[c][i].basis, boxes[c][i].origin - middle))
		g.position = middle
		g.material_override = c[0]
		if c[0].shader.resource_path.ends_with("city_block.gdshader"): g.visibility_range_end = 500.0      # they keep their lit windows, so Afar must leave them alone
		add_child(g)

func _flush() -> void:
	super()
	_boxes()
	var flat := {}
	var fine := {}               # too small to be missed from far away
	for n in lots:
		if n.get_slice("_", 0) in FLAT: flat[parts[n]] = true
		if not n.begins_with("spire") and (n.get_slice("_", 1) in FINE or n in FINE): fine[parts[n]] = true
	for g in find_children("*", "MultiMeshInstance3D", true, false):
		g.lod_bias = 0.8
		if fine.has(g.multimesh.mesh): g.visibility_range_end = 38.0
		if flat.has(g.multimesh.mesh): g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Afar.bake(self, 22.0, 20.0, fine)

func house(p: Vector3, turn: float, floors: int, skin: String, ground: Array, up: Array, roof := "mans", deep := 8.0) -> void:
	super(p, turn, floors, skin, ground, up, roof, deep)
	var wide := 4.0 * ground.size()
	_solid(p + Basis(Vector3.UP, turn) * Vector3(wide / 2.0, 0, 0.2 - deep / 2.0), turn, Vector2(wide / 2.0, deep / 2.0 + 0.2), G + H * floors)

func round_corner(p: Vector3, floors: int, skin: String) -> void:
	super(p, floors, skin)
	_solid(p, 0.0, 2.5, G + H * floors)

## The tram that brought you, on what is left of its line.
func _wild() -> void:
	super()
	all_of("tram", Transform3D(Basis.from_scale(Vector3.ONE * TRAM), Vector3(9.4, 0.03, 67.4)))
	_solid(Vector3(9.4, 0, 67.4), 0.0, Vector2(3.4, 1.2), 3.4)
	for z in [-0.66, 0.66]: block(Vector3(4.0, 0.0, 67.4 + z - 0.05), Vector3(16.0, 0.10, 67.4 + z + 0.05), Transform3D(), look["steel"])

# ---- what moves ----
func _soldiers() -> void: pass      # the soldiers here are the game's own, see game.gd

## The trams wait for whoever stands before them, and for each other.
func live(dt: float, who: Array) -> void:
	clock += dt
	if gate.opened != goal: gate.opened = move_toward(gate.opened, goal, dt * 0.35)
	doors.p.y = AT.z + 43.6 if gate.opened < 0.6 else -9999.0
	var long := track.get_baked_length()
	for i in trams.size():
		var want := 0.0 if halted else SPEED
		var t: Transform3D = trams[i].transform.orthonormalized()
		for p in who:
			var l: Vector3 = t.affine_inverse() * (p - AT)
			if l.x > -half.x and l.x < half.x + 4.0 and absf(l.z) < half.y + 0.9: want = 0.0
		if fposmod(gone[(i + 1) % trams.size()] - gone[i], long) < half.x * 2.0 + 3.0: want = 0.0
		pace[i] = move_toward(pace[i], want, dt * (9.0 if want == 0.0 else 1.6))
		gone[i] = fposmod(gone[i] + pace[i] * dt, long)
		var s: float = gone[i]
		var way := track.sample_baked(fposmod(s + 2.4, long), true) - track.sample_baked(fposmod(s - 2.4, long), true)
		var turn := atan2(-way.z, way.x)
		var at_ := track.sample_baked(s, true)
		trams[i].transform = Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * TRAM), at_ + Vector3(0, 0.03, 0))
		hull[i].p = Vector2(at_.x + AT.x, at_.z + AT.z)
		hull[i].a = -turn
