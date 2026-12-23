extends "res://showcase/railtown.gd"
## The mountain railway town as a place in the game: what is solid, where you can walk, the coal, the notice, and how the town changes with its guardian.
## It lies behind the tunnel, far from everything else, and is only built when you first walk through. Heights and places are known before that.

const AT := Vector3(0, 0, 700)
const MOUTH := AT + Vector3(42.4, 0, 12.0)       # where the tunnel lets you out
const START := AT + Vector3(39.6, 0, 12.0)
const NOTICE := AT + Vector3(28.6, 0, 9.2)
const TRAM := AT + Vector3(9.0, 0, 14.6)        # where you get on for the soldiers' city
const COAL := [AT + Vector3(-54.6, 7, -9.0), AT + Vector3(39.4, 7, -13.4), AT + Vector3(-18.6, 15, -25.0)]
const LIFTS := [AT + Vector3(38.6, 0, 9.4), AT + Vector3(37.0, 25, -60.0)]      # the cable car, below and above
const BRIDGE := [-47.2, -22.6, -9.6]             # from x to x, at z
const NEAR := 62.0           # woods further than this from every path are never seen
## Half the width and depth, or the radius, and how tall. The third is where its middle is.
const BLOCK := {"coach": [Vector2(4.7, 1.45), 4.0], "chalet": [Vector2(2.95, 2.7), 9.0], "station": [Vector2(7.1, 3.5), 11.0], "engine": [Vector2(5.4, 1.4), 3.6, -0.85], "sigbox": [Vector2(1.9, 1.9), 8.0], "tank": [1.7, 7.0],
	"raillamp": [0.16, 3.7], "clock": [0.42, 4.4], "crossing": [0.22, 3.1], "bags": [Vector2(1.25, 0.5), 1.4], "maple": [0.36, 3.0], "pine": [0.3, 4.0], "tram": [Vector2(4.3, 1.3), 3.6], "rock": [0.85, 0.9], "bush": [Vector2(1.2, 0.6), 1.1], "shelter": [Vector2(2.3, 0.25), 3.6]}

var world
var built := false
var rects: Array = []
var lanes: Array = []
var heaps: Array = []        # the coal
var fire := OmniLight3D.new()        # in the old engine
var blaze: MeshInstance3D
var lamps: Array = []
var alone := {}              # parts that are drawn one by one
var mood := ""               # "", kindled, beaten
var made_ := false           # the scenery is standing, and nothing more becomes solid
var old_smoke: Array = []    # of the engine on the turntable

func _init() -> void:
	grain = 0.8
	_floor()

# ---- where you can walk, in the world's coordinates ----
func _rect(x0: float, z0: float, x1: float, z1: float) -> void: rects.append(Rect2(x0 + AT.x, z0 + AT.z, x1 - x0, z1 - z0))
func _floor() -> void:
	_rect(-19.0, 5.9, 42.8, 16.0)                      # the valley platform
	_rect(-18.6, 2.5, -16.2, 6.4)
	_rect(-17.0, 2.5, 1.9, 4.5)                        # the first stairs and their landing
	_rect(-1.7, -3.0, 1.9, 4.5)
	var x := -20.8
	while x < 41.0:                                    # the terraces follow their edges
		var low := func(k: int) -> float: return minf(edge(k, x), edge(k, x + 2.0))
		var high := func(k: int) -> float: return maxf(edge(k, x), edge(k, x + 2.0))
		_rect(x, -14.4 if x > 4.5 and x < 27.0 else high.call(2) + 1.9, x + 2.0, low.call(1) - 1.35)
		_rect(x, high.call(3) + 1.9, x + 2.0, low.call(2) - 1.35)
		_rect(x, -74.0, x + 2.0, low.call(3) - 1.35)
		x += 2.0
	_rect(11.0, -20.2, 28.0, -16.2)                    # the stairs to the square
	_rect(7.6, -20.2, 11.4, -16.2)
	_rect(7.6, -23.0, 10.6, -16.4)
	_rect(-1.9, -56.0, 1.9, -34.0)                     # the great stairs
	_rect(-48.4, -10.35, -20.0, -8.85)                 # the bridge
	_rect(-57.0, -14.0, -47.8, 0.5)

func here(p: Vector2) -> bool: return p.y > 450.0
func height(p: Vector2) -> float:
	var x := p.x - AT.x
	var z := p.y - AT.z
	if x > BRIDGE[0] and x < BRIDGE[1] + 2.6 and absf(z - BRIDGE[2]) < 1.3:
		var t := maxf(BRIDGE[1] - x, 0.0) / (BRIDGE[1] - BRIDGE[0])
		return 7.0 - 7.6 * t * (1.0 - t)
	return ground(x, z)
func place(x: float, z: float) -> Vector3: return Vector3(x + AT.x, height(Vector2(x + AT.x, z + AT.z)), z + AT.z)

# ---- building it ----
func build(in_world) -> void:
	if built: return
	built = true
	world = in_world
	position = AT
	world.add_child(self)
	for x in [-2.75, 2.75]: _solid(Vector3(x, 15, -45.0), 0.0, Vector2(0.45, 9.0), 11.0)
	for s in [[-15.4, -4.4], [21.6, -4.0]]: _solid(Vector3(s[0] + 7.1, 7, s[1] - 1.35), 0.0, Vector2(2.2, 0.6), 3.0)
	for x in [27.8, 30.0, 32.2]: _solid(Vector3(x, 7, -16.4), 0.0, 0.2, 6.0)
	for t in [[-14.6, -34.8], [-10.2, -36.2], [-16.6, -31.4]]: _solid(Vector3(t[0], 15, t[1]), 0.0, 0.7, 0.8)
	for i in 14:
		var a := i * TAU / 14.0
		if absf(a - PI) >= 0.3: _solid(TURNTABLE + Vector3(sin(a), 0, cos(a)) * 8.6, 0.0, 0.34, 1.2)
	_solid(Vector3(17.6, 25, -50.6), 0.0, Vector2(2.6, 1.0), 0.7)
	_solid(Vector3(-14.5, 0, 12.0), 0.0, Vector2(0.4, 1.1), 1.3)
	for p in COAL: heaps.append(_heap(p - AT))
	_engine_fire()
	made_ = true
	animate(0.0)
	_batch()
	look_in(mood)
	world.trim.set_light(world.trim.light)

func _sky() -> void: pass                # the world's own sky and sun
func _process(_dt: float) -> void: pass  # the game calls live()

func _solid(p: Vector3, turn: float, what, tall: float) -> void:
	var s := {"p": Vector2(p.x + AT.x, p.z + AT.z), "tall": p.y + tall}
	if what is Vector2: s.merge({"h": what, "a": -turn, "big": maxf(5.5, what.length() + 1.5)})
	else: s.r = what
	if p.y > ground(p.x, p.z) + 2.0: s.low = p.y
	world.solids.append(s)

func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}, under: Node3D = null, without := []) -> Array:
	var made := super(what, at, turn, size, more, under, without)
	if BLOCK.has(what) and under == null and not made_ and _close(at, 8.0):
		var b: Array = BLOCK[what]
		_solid(at + Basis(Vector3.UP, turn) * Vector3(b[2] if b.size() > 2 else 0.0, 0, 0) * size, turn, b[0] * size, b[1] * size)
		_hides(made)
		if what == "maple": world.solids[-1].crown = size
	if what == "siggate" and not made_:        # the beams over the great stairs
		_solid(at, turn, Vector2(3.3, 0.35), 5.2)
		world.solids[-1].low = at.y + 2.1
		_hides(made)
	return made

## What stands between you and the camera is left out of the picture.
func _hides(made: Array) -> void:
	world.solids[-1].merge({"node": made, "gone": 0.0})
	for m in made: alone[m] = true

## Is this near a place where you can walk?
func _close(at: Vector3, far: float) -> bool:
	return at.x > -57.0 - far and at.x < 43.0 + far and at.z > -74.0 - far and at.z < 16.0 + far

func _light(at: Vector3, reach: float, power := 0.8, tint := "ffb860") -> void:
	super(at, reach, power, tint)
	var o: OmniLight3D = get_child(-1)
	o.distance_fade_enabled = true
	o.distance_fade_begin = 18.0
	o.distance_fade_length = 8.0
	lamps.append([o, power])

## The game brings the guardian itself. Only what it gathered lies here.
func _guardian() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 9:
		var at := Vector3(17.6 + rng.randf_range(-1.6, 1.6), 25.0, -50.6 + rng.randf_range(-0.9, 0.9)); var a := rng.randf_range(-0.7, 0.7)
		_beam(at + Vector3(-1.3 * cos(a), 0.12 + 0.16 * (i / 3), -1.3 * sin(a)), at + Vector3(1.3 * cos(a), 0.14 + 0.16 * (i / 3), 1.3 * sin(a)), 0.24, "7a4e3c")

func _heap(p: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = p
	for m in put("engine_coal", Vector3(5.0, -1.95, 0) * 0.8, 0.0, 0.8, {}, n): m.scale.y = 0.62; m.position.y = -1.95 * 0.62
	_solid(p, 0.0, Vector2(1.0, 0.8), 0.6)
	return n

## The old engine's place in the world, and whether you stand beside it.
func by_engine(p: Vector3) -> bool:
	var l := (p - AT - TURNTABLE).rotated(Vector3.UP, -(0.62 + PI))
	return absf(l.x + 1.0) < 5.4 * 1.18 + 1.3 and absf(l.z) < 1.4 * 1.18 + 1.5 and absf(l.y) < 2.0

func _engine_fire() -> void:
	var turn := Basis(Vector3.UP, 0.62 + PI)
	fire.position = TURNTABLE + turn * Vector3(-3.0, 2.6, 0)
	fire.light_color = Color("ff9a40")
	fire.omni_range = 9.0
	add_child(fire)
	blaze = MeshInstance3D.new()                       # its lamp
	blaze.mesh = SphereMesh.new()
	blaze.mesh.radius = 0.42
	blaze.mesh.height = 0.84
	blaze.position = TURNTABLE + Vector3(0, 0.28, 0) + turn * Vector3(4.35, 4.1, 0)
	blaze.material_override = Looks.shader("glow.gdshader", {"tint": Color("ffe9a0"), "power": 1.6})
	blaze.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blaze)
	var n := smoke.size()
	_puffs(TURNTABLE + turn * Vector3(3.6, 5.6, 0), 0.95, 5)
	old_smoke = smoke.slice(n)

## Everything that stands still and looks the same becomes one thing to draw for each part of the town.
func _batch() -> void:
	var moving := {}
	for s in smoke: moving[s[0]] = true
	moving[blaze] = true
	moving.merge(alone)
	for m in alone: m.lod_bias = 0.6
	var lots := {}
	for m in get_children():
		if not m is MeshInstance3D or moving.has(m) or not m.mesh is ArrayMesh or m.mesh.get_aabb().size.x > 80.0: continue
		if not _close(m.position, NEAR):
			m.free()
			continue
		var key := [m.mesh, m.material_override, m.cast_shadow, floori(m.position.x / 26.0), floori(m.position.z / 26.0)]
		if not lots.has(key): lots[key] = []
		lots[key].append(m)
	for key in lots:
		if lots[key].size() < 2: continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = key[0]
		mm.instance_count = lots[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, lots[key][i].transform)
			lots[key][i].free()
		var all := MultiMeshInstance3D.new()
		all.multimesh = mm
		all.material_override = key[1]
		all.cast_shadow = key[2]
		all.lod_bias = 0.7
		add_child(all)

## Fences, bridges and posts are thousands of beams: plain boxes, in pieces of the town, so that only those you see are drawn.
func _beams(tint: String) -> void: _lots(beams[tint], _c(tint, WOOD, {}, 1.2))
func _boxes(tint: String) -> void: _lots(boxes[tint], Looks.shader("rail_wall.gdshader") if tint == STONE else _c(tint, Color(0.60, 0.54, 0.72), {}, 1.0))
func _lots(all: Array, paint: Material) -> void:
	var cells := {}
	for t in all:
		var cell := Vector2i(floori(t.origin.x / 26.0), floori(t.origin.z / 26.0))
		if not cells.has(cell): cells[cell] = []
		cells[cell].append(t)
	var box := BoxMesh.new()
	for cell in cells:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = box
		mm.instance_count = cells[cell].size()
		for i in mm.instance_count: mm.set_instance_transform(i, cells[cell][i])
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		m.material_override = paint
		add_child(m)

func _ground() -> void:
	super()
	get_child(-1).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # the rocks on its steps do

# ---- what changes ----
## The town after its guardian: warm and awake, or cold.
func look_in(how: String) -> void:
	mood = how
	if not built: return
	var cold := how == "beaten"
	var warm := how == "kindled"
	for l in lamps: l[0].light_energy = l[1] * (0.0 if cold else 1.0) * (0.34 if world.trim.compatible() else 1.0)
	look["coach_glass"].set_shader_parameter("tint", Color("6f7f9c") if cold else Color("ffcf80") if warm else Color("f6bf72"))
	look["raillamp_glow"].set_shader_parameter("tint", Color("8a94a8") if cold else Color("ffd68a"))
	for s in smoke: s[0].visible = warm or not cold and not s in old_smoke
	fire.visible = warm
	blaze.visible = warm

func take(k: int) -> void: if built: heaps[k].visible = false

func live(dt: float) -> void:
	var all := cabins
	if mood != "kindled": cabins = []      # without a fire nothing pulls the cable
	animate(dt)
	cabins = all
	if fire.visible: fire.light_energy = (1.0 + 0.25 * sin(clock * 9.0) * sin(clock * 5.3)) * (0.5 if world.trim.compatible() else 1.0)
