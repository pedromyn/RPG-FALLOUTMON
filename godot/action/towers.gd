extends "res://showcase/towers.gd"
## The apartment towers west of the plaza, as a place in the game: a yard, open homes to climb through and a garden on the roof.
## Several floors lie above each other here, so where you stand depends on how high you are: see `holds` and `stand`.

const Toon := preload("res://showcase/toon.gdshader")
const TOP := 4 * H                       # the garden on the roof
const BRAMBLES := Vector3(15.5, 6.6, 4.0)
const BOX := Rect2(-23, -21, 47, 40)
## On the ground, in the yard's coordinates: the yard round the foot of the fallen block, the homes at street level, and the way in from the plaza.
const YARD := [Rect2(-9.7, -7.4, 20.6, 25.0), Rect2(10.9, -7.4, 9.2, 10.4), Rect2(20.1, -7.4, 3.9, 25.0), Rect2(10.9, 15.4, 9.2, 2.2), Rect2(-13.6, 4.5, 4.4, 4.6), Rect2(-14.6, 4.6, 1.4, 0.8), Rect2(-9.7, -11.6, 2.4, 4.4), Rect2(23.4, -5.0, 5.0, 4.4),
	Rect2(-13.6, -11.6, 4.4, 3.2), Rect2(-13.6, -7.6, 4.4, 3.2), Rect2(-13.6, -3.6, 4.4, 3.2), Rect2(-13.6, 0.4, 4.4, 3.2)]
const WAY_IN := [Vector2(8, 17), Vector2(18, 26)]       # from the grove
## Higher up: low corner x, z, high corner x, z, height. Already as much smaller as you are wide, so nobody walks off an edge.
const DECKS := [[-19.4, 4.5, -17.6, 7.1, H], [-14.2, 3.4, -12.7, 7.1, 2 * H], [-13.6, -11.6, -10.3, 3.7, 2 * H], [-5.6, -11.5, 10.6, -8.4, 2 * H], [14.0, -19.6, 21.6, -10.1, 3 * H], [18.2, -10.2, 21.6, -8.4, 3 * H], [10.4, -19.6, 13.7, -8.0, TOP], [13.4, -19.6, 21.6, -12.4, TOP], [18.3, -12.5, 21.6, -8.4, TOP]]
## What stands on the ground: half its width and depth or its radius, and how tall it is.
const BLOCK := {"whale": [Vector2(1.5, 2.3), 2.2], "swing": [Vector2(1.7, 0.3), 2.2], "mail": [Vector2(0.9, 0.3), 1.5], "tree": [0.32, 3.0], "car": [Vector2(1.85, 0.78), 1.45], "bush": [Vector2(1.2, 0.6), 1.1], "bench": [Vector2(0.9, 0.3), 0.8], "pot": [0.3, 0.7],
	"boxbed": [Vector2(1.5, 0.6), 0.8], "cistern": [1.2, 3.0], "aerial": [0.15, 2.0], "sofa": [Vector2(1.0, 0.45), 0.9], "bed": [Vector2(0.6, 1.0), 0.7], "tub": [Vector2(0.85, 0.42), 0.7], "fridge": [0.38, 1.7], "cooker": [0.38, 1.0], "desk": [Vector2(0.7, 0.4), 0.8], "stool": [0.2, 0.5], "stand": [0.18, 1.5], "shelf": [Vector2(0.5, 0.2), 1.8], "telly": [0.35, 0.8]}

var world
var bushes: Array = []                   # the brambles across the ramp
var shut := {}                           # what they block
var cleared := false
var veils: Array = []

func build(in_world) -> void:
	world = in_world
	position = PLACE
	in_world.add_child(self)
	var at := Vector2(PLACE.x, PLACE.z)
	for r in YARD: world.land.append(Rect2(r.position + at, r.size))
	for i in 11:
		var p: Vector2 = WAY_IN[0].lerp(WAY_IN[1], i / 10.0) + at
		world.land.append(Rect2(p - Vector2(1.6, 1.6), Vector2(3.2, 3.2)))
	# walls. The blocks are closed towards the ground, and each floor has its own
	_wall(-18.2, -4, 4.1, 8.2, 0, 4 * H)
	_wall(8, -14, 14.1, 6.0, 0, 2 * H - 0.4)
	_wall(4, -16, 10.1, 3.9, 2 * H - 0.4, 4 * H)
	for z in [-8.0, -4.0, 0.0]:
		_wall(-12, z, 2.0, 0.12, 0, H)
		_wall(-13.35, z, 0.6, 0.1, 2 * H, 3 * H)
		_wall(-10.75, z, 0.65, 0.1, 2 * H, 3 * H)
	for k in 9: _wall(15.5, 14.6 - k * 1.5, 3.9, 0.75, maxf(0.0, k * 0.8 - 3.8), 0.2 + k * 0.8)      # the fallen block, a step at a time
	shut = {"p": Vector2(BRAMBLES.x, BRAMBLES.z) + at, "h": Vector2(3.9, 0.5), "a": 0.0, "low": 4.6, "tall": 8.6}
	world.solids.append(shut)
	_see_into()

func _wall(x: float, z: float, wide: float, deep: float, low: float, tall: float) -> void:
	world.solids.append({"p": Vector2(x + PLACE.x, z + PLACE.z), "h": Vector2(wide, deep), "a": 0.0, "low": low, "tall": tall, "big": maxf(5.5, maxf(wide, deep) + 1.5)})

func _guests() -> void: pass             # the game brings its own monsters
func _process(dt: float) -> void: if visible: animate(dt)

func _solid(what: String, p: Vector3, turn: float, size: float) -> void:
	var b: Array = BLOCK[what]
	var s := {"p": Vector2(p.x + PLACE.x, p.z + PLACE.z), "low": p.y - 0.3, "tall": p.y + b[1] * size}
	if b[0] is Vector2: s.merge({"h": b[0] * size, "a": -turn})
	else: s.r = b[0] * size
	world.solids.append(s)

func all_of(what: String, t: Transform3D, skin := "") -> void:
	super(what, t, skin)
	if BLOCK.has(what): _solid(what, t.origin, t.basis.get_euler().y, t.basis.get_scale().x)

func put(what: String, p: Vector3, turn := 0.0, size := 1.0) -> void:
	if what == "bush" and absf(p.x - BRAMBLES.x) < 4.0 and p.y > 4.0 and p.y < 9.0:      # the brambles can burn, so they are not part of the rest
		var m := MeshInstance3D.new()
		m.mesh = parts.bush
		m.material_override = look.bush
		m.transform = at(p, turn, size)
		add_child(m)
		bushes.append(m)
		return
	super(what, p, turn, size)
	if BLOCK.has(what): _solid(what, p, turn, size)

func lay(what: String, t: Transform3D, skin := "") -> void:
	if what == "parapet" and t.origin.distance_to(Vector3(12, TOP, -8)) < 0.5: return      # here the ramp arrives
	super(what, t, skin)

## The grass is only drawn from nearby.
func _many(mesh: Mesh, list: Array) -> void:
	super(mesh, list)
	if not list.is_empty(): get_child(-1).visibility_range_end = 42.0

## Hedges round the yard, so that you can see where it ends.
func _yard() -> void:
	super()
	var k := 0
	for e in [[-14.6, 10.0, -14.6, 18.6], [-14.0, 19.0, 4.4, 19.2], [6.2, 20.6, 10.4, 24.4], [13.6, 18.6, 18.6, 23.0], [20.4, 18.8, 24.8, 18.8], [25.0, 18.0, 25.0, 0.6], [25.0, -6.2, 25.0, -8.2]]:
		var a := Vector2(e[0], e[1])
		var b := Vector2(e[2], e[3])
		var n := maxi(1, roundi(a.distance_to(b) / 2.7))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			k += 1
			put("tree" if k % 5 == 3 else "bush", Vector3(p.x, 0, p.y), -(b - a).angle() + 0.12 * sin(k * 2.0), 1.15 + 0.12 * sin(k * 3.0))

# ---- floors ----
## The slopes: how far along p is, and how far to the side. They reach a step further at both ends.
func _slope(r: Array, p: Vector3) -> Vector3:
	var a := Vector2(r[0].x, r[0].z)
	var ab := Vector2(r[1].x, r[1].z) - a
	var long := ab.length()
	var dir := ab / long
	var d := Vector2(p.x, p.z) - a
	var along := clampf(d.dot(dir), -0.6, long + 0.6)
	var q := a + dir * along + dir.orthogonal() * clampf(d.dot(dir.orthogonal()), -r[2] + 0.2, r[2] - 0.2)
	return Vector3(q.x, lerpf(r[0].y, r[1].y, clampf(along / long, 0.0, 1.0)), q.y)

## The nearest place above the ground to stand on, no more than a step higher or lower. INF if there is none.
func _nearest(p: Vector3) -> Vector3:
	var best := Vector3.INF
	var gap := INF
	for r in RAMPS + DECKS:
		var q: Vector3 = _slope(r, p) if r.size() == 3 else Vector3(clampf(p.x, r[0], r[2]), r[4], clampf(p.z, r[1], r[3]))
		if absf(q.y - p.y) > 0.75: continue
		var d := Vector2(q.x - p.x, q.z - p.z).length() - 0.001 * q.y      # of two in the same place, the higher one
		if d < gap:
			gap = d
			best = q
	return best

## Is this place on one of the floors, or at the foot of the stairs or the ramp?
func holds(p: Vector3) -> bool:
	var l := p - PLACE
	if not BOX.has_point(Vector2(l.x, l.z)): return false
	if l.y > 0.05: return true
	var q := _nearest(l)
	return q != Vector3.INF and q.y > 0.0 and Vector2(q.x - l.x, q.z - l.z).length() < 0.01

func stand(p: Vector3) -> Vector3:
	var q := _nearest(p - PLACE)
	return p if q == Vector3.INF else q + PLACE

func place(x: float, y: float, z: float) -> Vector3: return PLACE + Vector3(x, y, z)
func hides(p: Vector3) -> bool:          # the high grass in the yard
	var l := Vector2(p.x - PLACE.x, p.z - PLACE.z)
	return visible and p.y < 1.0 and BOX.has_point(l) and sin(l.x * 0.45 + 1.0) * sin(l.y * 0.40) > 0.45 and off(l) > 3.0

# ---- the brambles ----
func at_brambles(p: Vector3) -> bool: return not cleared and p.distance_to(BRAMBLES + PLACE) < 6.0 and p.y > 2.5
func burn(fx = null) -> void:
	if cleared: return
	cleared = true
	world.solids.erase(shut)
	for m in bushes:
		if fx:
			fx.burst(PLACE + m.position + Vector3(0, 0.6, 0), Color("ff8a34"), 12)
			fx.puff(PLACE + m.position + Vector3(0, 0.4, 0), Color("8a7a78"), 0.4, 5)
		m.visible = false

# ---- seeing into the homes ----
const PEEK := "	vec3 to_hero = hero - CAMERA_POSITION_WORLD; vec3 to_here = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD;
	float deep = length(to_hero); float along = dot(to_here, to_hero) / deep;
	if (peek > 0.5 && along < deep - 0.55 && to_here.y + CAMERA_POSITION_WORLD.y > hero.y - 0.80) {
		float r = length(to_here - to_hero / deep * along) / (0.35 + 2.3 * along / deep);
		if (r < 0.80 + 0.35 * fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))))) { discard; }
	}
"
## What stands between the camera and you is left out in a soft round hole. Only the materials of this place get that.
func _see_into() -> void:
	var made := {}
	var all := {}
	for g in find_children("*", "GeometryInstance3D", true, false):
		var m: Material = g.material_override
		while m is ShaderMaterial:
			all[m] = true
			m = m.next_pass
	for m: ShaderMaterial in all:
		if not m.shader.resource_path.get_file() in ["toon.gdshader", "outline.gdshader", "wallpaper.gdshader"]: continue
		var from := m.shader
		if not made.has(from):
			made[from] = Shader.new()
			made[from].code = from.code.replace("void fragment() {", "uniform vec3 hero;\nuniform float peek = 0.0;\nvoid fragment() {\n" + PEEK)
		m.shader = made[from]
		veils.append(m)

func look_in(at: Vector3) -> void:
	var l := at - PLACE
	var near := visible and BOX.grow(4.0).has_point(Vector2(l.x, l.z))
	for m in veils:
		m.set_shader_parameter("peek", 1.0 if near else 0.0)
		if near: m.set_shader_parameter("hero", at)
