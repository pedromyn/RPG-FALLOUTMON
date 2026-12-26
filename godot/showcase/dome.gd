extends MeshInstance3D
## The dome that keeps the world of the demo at one moment. Nobody sees it until the Stationmaster falls: then it cracks from above the clock hall and comes down, and the real sky is behind it.
## Set `broken` from 0 (whole) to 1 (gone). It needs `sky()` behind it, and `sun()` gives the light that goes with the moment.
const Looks := preload("res://showcase/looks.gd")
const WIDE := 330.0
const MIDDLE := Vector3(0, -40, -40)
@export var splinters := Vector3(0, 0, -62)       # the small pieces rain around here
var broken := 0.0:
	set(v):
		broken = v
		if material_override: material_override.set_shader_parameter("broken", v)

static func sky() -> Sky:
	var s := Sky.new()
	s.sky_material = Looks.shader("open_sky.gdshader")
	return s
static func sun(how_broken: float) -> Color: return Color("ffdcae").lerp(Color("c9d6ff"), smoothstep(0.35, 0.95, how_broken))
static func fog(how_broken: float) -> Color: return Color("f6bfa6").lerp(Color("a99ac8"), smoothstep(0.35, 0.95, how_broken))

func _ready() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 610
	var faces := _ball(3, dice)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for f: Array in faces:
		if (f[0] + f[1] + f[2]).y < -0.1: continue
		var p: Array[Vector3] = [f[0] * WIDE + MIDDLE, f[1] * WIDE + MIDDLE, f[2] * WIDE + MIDDLE]
		if dice.randf() < 0.55:      # some panes are three splinters held together
			var u := dice.randf_range(0.22, 0.45)
			var v := dice.randf_range(0.22, 0.40)
			var m := p[0] * u + p[1] * v + p[2] * (1.0 - u - v)
			for i in 3: _pane(st, p[i], p[(i + 1) % 3], m, dice.randf(), false)
		else: _pane(st, p[0], p[1], p[2], dice.randf(), false)
	for i in 420:
		var c := splinters + Vector3(dice.randf_range(-24, 24), dice.randf_range(8, 62), dice.randf_range(-26, 26))
		var s := dice.randf_range(0.12, 0.55)
		var a := Vector3(dice.randfn(), dice.randfn(), dice.randfn()).normalized()
		var b := a.cross(Vector3(dice.randfn(), dice.randfn(), dice.randfn())).normalized()
		_pane(st, c + a * s, c + (b - a * 0.6) * s * 0.7, c - (b * 0.8 + a * 0.5) * s, dice.randf(), true)
	mesh = st.commit()
	custom_aabb = AABB(Vector3(-WIDE, -WIDE * 2, -WIDE) + MIDDLE, Vector3(2, 3.2, 2) * WIDE)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = Looks.shader("dome.gdshader", {"middle": MIDDLE, "broken": broken})

func _pane(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, chance: float, small: bool) -> void:
	var mid := (a + b + c) / 3.0
	var twice := (b - a).cross(c - a).length()
	var high := Vector3(twice / maxf((c - b).length(), 0.01), twice / maxf((c - a).length(), 0.01), twice / maxf((b - a).length(), 0.01))      # how far each corner is from the edge across
	for i in 3:
		st.set_custom(0, Color(mid.x, mid.y, mid.z, chance))
		st.set_uv([Vector2(1, 0), Vector2(0, 1), Vector2(0, 0)][i])
		st.set_uv2(Vector2(high.x, high.y))
		st.set_color(Color(1.0 if small else 0.0, clampf(high.z / 100.0, 0.0, 1.0), 0))
		st.add_vertex([a, b, c][i])

## A ball of triangles whose corners are pushed about a little, so that no two panes are alike.
func _ball(times: int, dice: RandomNumberGenerator) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var c: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var faces: Array = []
	for f: Array in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		faces.append([c[f[0]].normalized(), c[f[1]].normalized(), c[f[2]].normalized()])
	for i in times:
		var more: Array = []
		for f: Array in faces:
			var ab: Vector3 = (f[0] + f[1]).normalized()
			var bc: Vector3 = (f[1] + f[2]).normalized()
			var ca: Vector3 = (f[2] + f[0]).normalized()
			more.append_array([[f[0], ab, ca], [ab, f[1], bc], [ca, bc, f[2]], [ab, bc, ca]])
		faces = more
	var moved := {}
	for f: Array in faces:
		for i in 3:
			var key := (f[i] as Vector3).snapped(Vector3.ONE * 0.001)
			if not moved.has(key): moved[key] = (f[i] + Vector3(dice.randfn(), dice.randfn(), dice.randfn()) * 0.028).normalized()
			f[i] = moved[key]
	return faces
