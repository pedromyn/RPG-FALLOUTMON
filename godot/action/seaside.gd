extends "res://showcase/seatown.gd"
## The drowned seaside town as a place in the game: the approved layout, with what is solid, where you can walk and how high the ground is.
## The layout uses its own coordinates; AT is where it stands in the world.

const AT := Vector3(8.5, 0, -342)
const EDGE := -324.0         # north of this the ground belongs to the seaside
## Half sizes of what blocks the way, or a radius.
const BLOCK := {"narrow": Vector2(2.6, 2.5), "wide": Vector2(3.5, 2.6), "tower": 2.5, "tram": Vector2(3.6, 1.2), "hut": Vector2(1.0, 0.95), "parasol": 0.14, "lamp": 0.18, "palm": 0.28, "rock": 0.95, "pylon": 0.8, "bath": Vector2(5.5, 4.6), "stall": Vector2(1.6, 1.1), "ferry": Vector2(3.1, 8.6), "tent": Vector2(2.3, 2.0), "crate": 0.55, "banner": 0.16, "spire": 1.9, "coral": 0.5, "boat": Vector2(0.75, 1.6), "anchor": Vector2(1.0, 0.2)}
const TALL_OF := {"narrow": 9.0, "wide": 8.0, "tower": 18.0, "tram": 3.2, "hut": 2.6, "parasol": 2.0, "lamp": 4.0, "palm": 4.0, "rock": 0.9, "pylon": 6.0, "bath": 9.0, "stall": 2.6, "ferry": 6.0, "tent": 2.4, "crate": 0.9, "banner": 4.0, "spire": 6.0, "coral": 1.0, "boat": 0.7, "anchor": 2.0}
## Tall dune grass to hide in: x, z, radius, in the layout's coordinates.
const POSTS := [Vector3(-6.0, 0, -74.0), Vector3(24.0, 0, -74.0)]      # where the soldiers fastened the chains
const DUNES := [Vector3(-8.0, 13.0, 3.0), Vector3(8.6, 12.0, 2.8), Vector3(-6.8, -30.4, 1.9), Vector3(8.6, -28.6, 1.8), Vector3(-19.4, -11.0, 2.2), Vector3(-48.0, -30.6, 2.0), Vector3(-34.0, -35.4, 1.9), Vector3(-58.6, -38.4, 2.2), Vector3(66.0, -47.6, 2.6), Vector3(79.0, -33.6, 2.2), Vector3(64.0, -55.0, 2.6), Vector3(48.6, -73.0, 2.6)]

var world
var lanes: Array = []        # boardwalks, ramps and ridges: {a, b, w}
var chains := [[], []]       # the links of the chain on the west post and on the east post
var held := [Vector3(-7.6, 4.0, 2.0), Vector3(8.0, 4.0, 2.0)]      # where they hold the crab, from its middle
var lantern := OmniLight3D.new()
var bare := false            # what is put now is only for show

func build(in_world) -> void:
	world = in_world
	position = AT
	in_world.add_child(self)
	for s in SAND: if s.y != 24.0: world.land.append(Rect2(s.x - s.z + 0.9 + AT.x, s.y - s.w + 0.9 + AT.z, s.z * 2.0 - 1.8, s.w * 2.0 - 1.8))
	_lane(Vector3(65.0, 0, -58.0), Vector3(54.0, 0, -70.0), 1.7)      # the sandbar through the arch
	for k in [Vector2(-5.2, -1.3), Vector2(5.2, 1.2)]:                 # the arch's feet
		var p := Vector2(58.6, -67.0) + Vector2(k.x, 0).rotated(-(PI / 2 + 0.45))
		world.solids.append({"p": p + Vector2(AT.x, AT.z), "r": 1.5, "tall": 4.0})
	_dune_grass()

## The road brings its own sand up to here.
func ground(x: float, z: float) -> float: return sand(x, z) if z < 19.0 else -9.0
func sand(x: float, z: float) -> float: return super.ground(x, z)

## One sea for the road and the town: the road's reaches further, so this one goes.
func _ground() -> void:
	super()
	for m in get_children(): if m is MeshInstance3D and m.mesh is PlaneMesh: m.queue_free()

func _guardian() -> void: pass          # the game brings its own, pharnacle.gd

func _soldiers() -> void:
	super()
	# planks from the pier to both posts, for whoever wants to reach the chains
	_run(Vector2(-1.6, -63.4), Vector2(-4.7, -71.8))
	_run(Vector2(9.4, -63.4), Vector2(21.8, -72.2))
	_lane(Vector3(-1.8, 0.18, -61.0), Vector3(9.1, 0.18, -61.8), 0.6)      # the two halves of the pier touch
	_lane(Vector3(-5.2, 0.18, -71.6), Vector3(-3.6, 0.18, -71.0), 1.3)
	_lane(Vector3(20.6, 0.18, -71.6), Vector3(22.4, 0.18, -72.0), 1.3)

## The chains hang from the posts to wherever the crab is now.
func hold(crab) -> void:
	for k in 2:
		var a: Vector3 = POSTS[k] + Vector3(0, 6.6, 0)
		var b: Vector3 = crab.position - AT + crab.DEEP + held[k]
		var n: int = chains[k].size()
		for i in n:
			var t := (i + 0.5) / n
			var sag := func(u: float) -> Vector3: return a.lerp(b, u) - Vector3(0, 4.8 * u * (1.0 - u), 0)
			var m: MeshInstance3D = chains[k][i]
			m.look_at_from_position(to_global(sag.call(t)), to_global(sag.call(t + 0.02)), Vector3.UP)
			m.rotate_object_local(Vector3(0, 0, 1), PI / 2 if i % 2 else 0.0)
			m.scale = Vector3.ONE * 1.5

func snap(k: int) -> void: for m in chains[k]: m.visible = false

## The old light shines again.
func shine() -> void:
	lantern.light_color = Color("ffd98a")
	lantern.omni_range = 34.0
	lantern.light_energy = 2.2

func _sky() -> void:
	_far_city()
	for m in get_children(): if m is MeshInstance3D and m.position.x > 80.0: m.queue_free()      # the hill stands there

func _lane(a: Vector3, b: Vector3, w: float) -> void: lanes.append({"a": a + AT, "b": b + AT, "w": w})

func _run(a: Vector2, b: Vector2, ropes := true, wide := 1.0) -> void:
	super(a, b, ropes, wide)
	_lane(Vector3(a.x, 0.18, a.y), Vector3(b.x, 0.18, b.y), 1.25 * wide)

func _ramp(a: Vector3, b: Vector3, wide := 0.7, ropes := true) -> void:
	super(a, b, wide, ropes)
	_lane(a + Vector3(0, 0.14, 0), b + Vector3(0, 0.14, 0), 1.25 * wide)

func _afloat(what: String, x: float, z: float, turn: float, lift: float, size := 1.0, more := {}) -> void:
	bare = true
	super(what, x, z, turn, lift, size, more)
	bare = false

func post(k: int) -> Vector3: return POSTS[k] + AT

func put(what: String, at: Vector3, turn := 0.0, size := 1.0, more := {}) -> Array:
	var made := super(what, at, turn, size, more)
	if what == "link": chains[0 if at.x < 9.0 else 1].append(made[0])
	if bare or not BLOCK.has(what) or at.y < -5.0: return made
	var b = BLOCK[what]
	var s := {"p": Vector2(at.x + AT.x, at.z + AT.z), "tall": TALL_OF[what] * size, "node": made, "gone": 0.0}
	if b is Vector2: s.merge({"h": b * size, "a": -turn, "big": (b * size).length() + 1.0})
	else: s.r = b * size
	if what in ["parasol", "palm"]: s.crown = 0.62 * size
	world.solids.append(s)
	return made

## The height of the ground you stand on.
func height(p: Vector2) -> float:
	var best := maxf(ground(p.x - AT.x, p.y - AT.z), -0.5)
	for l in lanes:
		var a := Vector2(l.a.x, l.a.z)
		var ab := Vector2(l.b.x, l.b.z) - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if (a + ab * t).distance_to(p) <= l.w + 0.02: best = maxf(best, lerpf(l.a.y, l.b.y, t))
	return best

func _dune_grass() -> void:
	var mat := Looks.shader("grass.gdshader")
	world.grasses.append(mat)
	var blades: Mesh = world._blades(1.15, 0.026)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for t in DUNES:
		world.tall.append(Vector3(t.x + AT.x, t.y + AT.z, t.z))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = blades
		mm.instance_count = int(t.z * t.z * 62.0)
		for i in mm.instance_count:
			var a := rng.randf() * TAU
			var r: float = t.z * sqrt(rng.randf())
			var x: float = t.x + cos(a) * r
			var z: float = t.y + sin(a) * r
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.75, 1.1) * (1.0 - 0.45 * r / t.z), 1)), Vector3(x, ground(x, z), z) - Vector3(t.x, 0, t.y)))
			mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
		var g := MultiMeshInstance3D.new()
		g.multimesh = mm
		g.position = Vector3(t.x, 0, t.y)
		g.material_override = mat
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visibility_range_end = 60.0
		add_child(g)
