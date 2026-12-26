extends Node3D
## The meadow, the grove, the scrapyard and the plaza: scenery, tall grass to hide in, and simple collision on flat ground.

const Looks := preload("res://showcase/looks.gd")
const Village := preload("res://action/village.gd")
const Outskirts := preload("res://action/outskirts.gd")
const Seaside := preload("res://action/seaside.gd")
const Road := preload("res://action/road.gd")
const Hill := preload("res://action/hill.gd")
const Towers := preload("res://action/towers.gd")
const Capital := preload("res://action/capital.gd")
const Railway := preload("res://action/railway.gd")
const Willow := preload("res://action/willow.gd")
const Place := preload("res://action/place.gd")
const Field := preload("res://action/field.gd")
const DIR := "res://showcase/"
## Where you can walk: these rectangles together. x, z, width, depth.
const SUN := Vector3(-27, 157, 0)      # low, and ahead of you: it stands behind the village, see dusk.gdshaderinc
const EVENING := Color("ffcfa0")
const LAND := [Rect2(-12.5, -24.5, 25, 46), Rect2(-17.5, -4.6, 6, 4.2), Rect2(-35, -17, 19, 22), Rect2(12, -7.4, 5.5, 3.6), Rect2(16, -23, 19, 21), Rect2(-3.6, -29, 7.4, 6), Rect2(-15, -61, 30, 33)]
const GROVE := Rect2(-35, -17, 19, 22)
const YARD := Rect2(16, -23, 19, 21)
const PLAZA := Rect2(-15, -61, 30, 33)
const TALL := [Vector3(-7.5, 13, 3.4), Vector3(-8.6, 7, 3.2), Vector3(-8.2, 1, 3.2), Vector3(-6.8, -4.6, 2.4), Vector3(8.0, 2.6, 3.0), Vector3(9.0, -3.2, 3.0), Vector3(8.8, -9.2, 3.2), Vector3(8.0, -15.5, 3.0), Vector3(-8.0, -12.0, 3.0),
	Vector3(-20.5, -8.5, 3.0), Vector3(-25.5, -13.5, 3.2), Vector3(-31.5, -5.5, 2.8), Vector3(-21, 2, 2.6), Vector3(20.5, -13.5, 2.8), Vector3(25.5, -19.5, 2.8), Vector3(-10.5, -51, 3.4), Vector3(11, -42, 3.2), Vector3(10, -54, 3.0)]
const PONDS := [Vector3(7.6, 11.6, 2.9), Vector3(-8.6, -37.0, 3.6)]  # x, z, radius
const SIDE_PATHS := [Vector4(0.4, -2.5, -24, -3.6), Vector4(-0.6, -5.6, 25, -10)]   # x, z to x, z
const CAMPS := [Vector3(-2.2, 0, 18.6), Vector3(3.0, 0, -31.0), Vector3(4.0, 0, -325.6), Vector3(-1.4, 0, -381.0), Vector3(-2.6, 0, -230.4), Vector3(157.7, 9.0, -371.4), Railway.AT + Vector3(-9.4, 0, 14.2), Railway.AT + Vector3(-1.0, 15, -33.4), Capital.AT + Vector3(-6.0, 0, 62.4), Capital.AT + Vector3(-13.4, 0, 8.6)]
const CHESTS := [[Vector3(-32.0, 0, -13.6), 0.9, "plates"], [Vector3(32.2, 0, -19.6), -0.8, "maul"], [Vector3(54.6, 0, -421.6), 0.5, "glass"], [Vector3(90.2, 0, -386.2), -0.6, "flask"], [Vector3(33.6, 0, -242.0), -1.2, "seeds"],
	[Vector3(12.4, 0, -57.6), -0.8, ["broth", "shell", "shell"]], [Vector3(-39.4, 0, -100.6), 0.8, ["bun", "bun", "tea"]], [Vector3(24.4, 0, -101.6), 0.0, ["sugar", "sugar", "moss"]], [Vector3(-25.4, 0, -244.4), 0.9, ["skewer", "skewer", "candy"]], [Vector3(-49.0, 0, -366.8), 0.6, ["broth", "tea", "tea"]], [Vector3(80.6, 0, -371.4), -0.6, ["candy", "candy", "shell"]], [Vector3(145.1, 3.2, -392.2), -0.8, ["tea", "tea", "moss"]], [Vector3(-25.6, 12.8, -60.6), 0.0, "herbs"],
	[Railway.AT + Vector3(-55.4, 7, -1.6), 0.9, ["broth", "candy", "shell"]], [Railway.AT + Vector3(39.6, 7, -5.4), -1.2, ["skewer", "skewer", "tea"]],
	[Railway.AT + Vector3(39.8, 15, -31.0), -1.5, ["broth", "sugar", "sugar"]], [Railway.AT + Vector3(-18.4, 25, -71.6), 0.6, "flask"],
	[Capital.AT + Vector3(12.6, 0, 69.6), -2.4, ["broth", "broth", "tea"]], [Capital.AT + Vector3(34.6, 0, 4.0), -1.57, ["candy", "candy", "sugar"]], [Capital.AT + Vector3(-34.6, 0, 1.0), 1.57, ["skewer", "skewer", "broth"]], [Capital.AT + Vector3(31.4, 0, -76.6), -0.8, ["broth", "tea", "shell", "shell"]],
	[Vector3(-5.0, 0, 10.5), 1.2, "fan"], [Vector3(-16.0, 0, -72.0), 0.4, "lantern"], [Vector3(8.0, 0, -194.5), -1.2, "vane"], [Vector3(-7.0, 0, -326.5), 1.2, "anchor"], [Vector3(147.5, 5.5, -383.5), 0.6, "globe"]]     # place, turn, what is inside

## kind, x, z, turn, size
const RUINS := [
	["wall", -2.6, 8.6, 0.25, 0.8], ["wall", 5.6, 6.6, -0.5, 0.8], ["column", -2.8, 14.6, 0.4, 1.0], ["column", 3.6, 15.4, 2.1, 0.9], ["rubble", 2.2, 9.4, 0.8, 0.9],
	["wall", -5.6, -1.6, 1.25, 0.75], ["column", 3.4, 0.4, 1.0, 1.0], ["column", -2.6, -3.0, 2.6, 0.8], ["column", 5.4, -6.6, 0.2, 1.1], ["wall", 1.8, -9.6, 0.1, 0.9], ["rubble", -3.4, -7.4, 2.0, 1.1],
	["column", -4.4, -10.6, 1.7, 1.0], ["column", 3.2, -16.2, 0.9, 1.1], ["wall", -5.4, -17.2, 0.6, 0.8], ["rubble", 5.6, -19.0, 0.3, 1.2],
	["wall", -13.6, 16, 1.57, 1.2], ["wall", -13.9, 4, 1.5, 1.3], ["wall", -13.5, -9, 1.62, 1.2], ["wall", -13.8, -20, 1.5, 1.2], ["wall", 13.7, 13, 1.6, 1.2], ["wall", 13.9, 1, 1.52, 1.3], ["wall", 13.5, -12, 1.6, 1.25], ["wall", 13.8, -22, 1.5, 1.1],
	["wall", -8.2, -26.2, 0.08, 1.25], ["wall", 8.4, -26.4, -0.1, 1.25], ["wall", -7.6, 24.0, 0.05, 1.1], ["wall", 7.2, 24.2, -0.06, 1.1],
	["wall", -27.6, -8.6, 0.7, 0.7], ["rubble", -29.4, 1.6, 0.4, 1.1], ["column", -33.6, -11.4, 0.5, 0.9], ["column", -30.6, -15.8, 1.5, 0.8],
	["column", -5.4, -38.6, 0.4, 1.2], ["column", 5.0, -38.4, 1.2, 1.1], ["column", -7.4, -44.6, 2.0, 1.0], ["column", 6.6, -45.0, 0.7, 1.25], ["column", -4.8, -50.2, 1.4, 1.15], ["column", 4.4, -50.4, 0.1, 1.0], ["wall", 10.6, -35.0, 0.9, 0.85], ["wall", -11.0, -44.6, 1.3, 0.8], ["rubble", 8.6, -49.0, 0.8, 1.2], ["rubble", -2.8, -33.4, 2.0, 0.9],
	["wall", -10.6, -62.4, 0.04, 1.2], ["wall", 10.6, -62.2, -0.05, 1.2], ["wall", -16.4, -34, 1.6, 1.15], ["wall", -16.6, -39.6, 1.53, 0.8], ["wall", -16.4, -55, 1.6, 1.25], ["wall", 16.4, -34, 1.54, 1.2], ["wall", 16.8, -45, 1.6, 1.3], ["wall", 16.4, -56, 1.55, 1.2]]
## The same for the props: trees, bushes, cars, pipes and crates.
const PROPS := [
	["tree", -23.4, -5.6, 0.3, 1.0], ["tree", -27.8, 0.4, 1.9, 1.15], ["tree", -30.4, -8.8, 3.1, 0.95], ["tree", -19.6, -13.6, 4.0, 1.1], ["bush", -25.2, -10.4, 0.5, 0.8], ["bush", -22.0, -1.2, 2.2, 0.7], ["tree", 9.4, -20.8, 1.0, 0.9], ["tree", -10.4, 18.4, 2.0, 1.0],
	["car", 22.6, -5.4, 0.35, 1.0], ["car", 28.4, -11.8, 2.3, 1.05], ["car", 21.4, -18.6, 1.2, 0.95], ["pipe", 25.4, -8.4, 0.2, 1.0], ["pipe", 31.6, -6.2, 1.4, 1.0], ["pipe", 29.4, -17.0, 0.1, 1.05], ["crate", 24.0, -14.8, 0.3, 1.0], ["crate", 24.9, -14.4, 0.9, 0.85], ["crate", 30.4, -20.6, 0.2, 1.0], ["crate", 33.6, -17.8, 0.6, 1.1], ["crate", 18.4, -9.0, 0.5, 0.9]]

var solids: Array = []        # {p, r} for round things, {p, h, a} for walls
var grasses: Array[ShaderMaterial] = []
var tufts: Array[MultiMeshInstance3D] = []
var beacon_light: OmniLight3D
var lamp: ShaderMaterial
var goal := Vector3(3.4, 0, -88.0)
var village := Village.new()
var seaside := Seaside.new()
var road := Road.new()
var hill := Hill.new()
var towers := Towers.new()
var railway := Railway.new()   # the mountain town behind the tunnel. Built when you first go there
var capital := Capital.new()   # the soldiers' city. It is heavy and far from everything, so it is only built when you go there
var willow := Willow.new()     # the city of Mercy. Built when you first go there
var place = null               # the city or the way of Acts 2 to 4 you are in
var field := Field.new()       # where you try the fight with the giant. Built when you first go there
var trim                      # says how far you see on this computer
var sight := 48.0             # nothing is drawn beyond this
var home := WorldEnvironment.new()      # the air you breathe
## Out of the hall through its side arches, and from the court to the station and on to the road.
const WAYS := [Rect2(-15.4, -72.3, 2.8, 7.4), Rect2(-15.4, -82.0, 2.8, 7.4), Rect2(-15.4, -91.7, 2.8, 7.4), Rect2(-15.4, -101.4, 2.8, 7.4), Rect2(12.6, -72.3, 2.8, 7.4), Rect2(12.6, -82.0, 2.8, 7.4), Rect2(12.6, -91.7, 2.8, 7.4), Rect2(12.6, -101.4, 2.8, 7.4), Rect2(3.9, -128.6, 7.0, 3.0), Rect2(9.3, -151.0, 4.4, 4.0)]
var outskirts := Outskirts.new()
var water: Node3D             # the sea, from the end of the fields on
var land: Array = LAND + Village.LAND + Outskirts.LAND + WAYS
var tall: Array = TALL.duplicate()
var air: Environment
var skies := [Looks.shader("dusk_sky.gdshader"), Looks.shader("rail_sky.gdshader")]      # the mountain has its own
var sun := DirectionalLight3D.new()
var fill := DirectionalLight3D.new()     # the evening sky behind you, which lifts what the low sun leaves dark
var lids: Array = []          # one for each chest
var parts := {}

static func _to_side(p: Vector3) -> float:
	var best := 99.0
	for s in SIDE_PATHS:
		var a := Vector2(s.x, s.y)
		var ab := Vector2(s.z, s.w) - a
		var q := Vector2(p.x, p.z) - a
		best = minf(best, (q - ab * clampf(q.dot(ab) / ab.length_squared(), 0.0, 1.0)).length())
	return best

## The nearest place you can stand to a point.
func on_land(p: Vector2) -> Vector2:
	var best := p
	var gap := INF
	var way = railway if railway.here(p) else road if road.here(p) else (hill if hill.here(p) else capital if capital.here(p) else field if field.here(p) else null)      # these have a path with places beside it
	for r in (land + way.rects if way else land):
		var q := p.clamp(r.position, r.end)
		if q.distance_squared_to(p) < gap:
			gap = q.distance_squared_to(p)
			best = q
	if way:
		for l in way.lanes:
			var ab: Vector2 = l.b - l.a
			var c: Vector2 = l.a + ab * clampf((p - l.a).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var q: Vector2 = c + (p - c).limit_length(l.w)
			if q.distance_squared_to(p) < gap:
				gap = q.distance_squared_to(p)
				best = q
	if p.y < Seaside.EDGE + 6.0:
		for l in seaside.lanes:
			var a := Vector2(l.a.x, l.a.z)
			var ab := Vector2(l.b.x, l.b.z) - a
			var c := a + ab * clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var q: Vector2 = c + (p - c).limit_length(l.w)
			if q.distance_squared_to(p) < gap:
				gap = q.distance_squared_to(p)
				best = q
	return best

## How high the ground is: flat, except on the road, in the seaside town and on the hill.
func height(p: Vector2) -> float: return place.height(p) if place and Place.here(p) else willow.height(p) if willow.here(p) else 0.0 if field.here(p) else railway.height(p) if railway.here(p) else capital.height(p) if capital.here(p) else hill.height(p) if hill.here(p) else seaside.height(p) if p.y < Seaside.EDGE else (road.height(p) if p.y < Road.START_Z else Outskirts.height(p) if p.y < -130.0 else 0.0)

static func path_x(z: float) -> float:
	return 2.2 * sin(z * 0.16 + 0.6)

## Moves a round body out of everything solid. The second result says whether it touched something.
func settle(p: Vector3, r: float) -> Array:
	if place and Place.here(Vector2(p.x, p.z)): return place.settle(p, r)
	if willow.here(Vector2(p.x, p.z)): return willow.settle(p, r)
	if outskirts.on_deck(p): return outskirts.deck(p, r)
	if road.on_bridge(p):
		var foot := road.SLOPE.has_point(Vector2(p.x - Road.AT.x, p.z - Road.AT.z))      # where the embankment ends you can still step to either
		if not foot: return road.bridge(p, r)
	var up := towers.holds(p)              # several floors: how high you are says which one
	var on := towers.stand(p) if up else p
	var q := Vector2(on.x, on.z) if up else on_land(Vector2(p.x, p.z))
	var hit := q.distance_to(Vector2(p.x, p.z)) > 0.001
	for s in solids:
		var near: float = s.get("big", 5.5)
		if absf(s.p.x - q.x) > near or absf(s.p.y - q.y) > near: continue
		if s.has("low") and (on.y > s.tall - 0.3 or on.y + 1.5 < s.low): continue
		if s.has("r"):
			var d: Vector2 = q - s.p
			var gap: float = r + s.r - d.length()
			if gap > 0.0:
				q += (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * gap
				hit = true
		else:
			var l: Vector2 = (q - s.p).rotated(-s.a)
			var c := Vector2(clampf(l.x, -s.h.x, s.h.x), clampf(l.y, -s.h.y, s.h.y))
			var d := l - c
			if d.length() < r:
				if d.length() > 0.001: l = c + d.normalized() * r
				else: l.y = (s.h.y + r) * (1.0 if l.y >= 0.0 else -1.0)
				q = l.rotated(s.a) + s.p
				hit = true
	if up: return [towers.stand(Vector3(q.x, on.y, q.y)), hit]
	return [Vector3(q.x, height(q), q.y), hit]

## How much of the way from a to b is free, 0 to 1. Low rubble does not block a view.
func clear(a: Vector3, b: Vector3, margin := 0.0) -> float:
	if place and Place.here(Vector2(a.x, a.z)): return place.clear(a, b, margin)
	var n := maxi(2, int(a.distance_to(b) / 0.2))
	var middle := Vector2(a.x + b.x, a.z + b.z) * 0.5
	var wide := a.distance_to(b) * 0.5 + 5.0
	var near := solids.filter(func(s): return s.p.distance_squared_to(middle) < wide * wide)
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		for s in near:
			if _inside(s, p, margin): return float(i - 1) / n
	return 1.0

func _inside(s: Dictionary, p: Vector3, margin: float) -> bool:
	if p.y > s.tall + margin or p.y < s.get("low", -9.0) - margin: return false
	if s.has("r"): return Vector2(p.x, p.z).distance_to(s.p) < s.r + margin
	var l: Vector2 = (Vector2(p.x, p.z) - s.p).rotated(-s.a)
	return absf(l.x) < s.h.x + margin and absf(l.y) < s.h.y + margin

## Ruins between the camera and the hero are left out of the picture, but keep their shadow.
func see_through(eye: Vector3, to: Vector3, dt: float) -> void:
	if place: return
	if road.here(Vector2(to.x, to.z)): road.part(eye, to, dt)
	for s in solids:
		if not s.has("node") or s.p.distance_squared_to(Vector2(eye.x, eye.z)) > 200.0: continue
		var blocks := false
		for i in 16:
			var p := eye.lerp(to, i / 17.0)
			blocks = blocks or _inside(s, p, 0.35) or (s.has("crown") and p.distance_to(Vector3(s.p.x, s.tall + 0.4 * s.crown, s.p.y)) < 2.3 * s.crown)
		s.gone = 0.3 if blocks else maxf(s.gone - dt, 0.0)
		for m in s.node: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if s.gone > 0.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func in_tall_grass(p: Vector3) -> bool:
	if place: return false
	for t in tall:
		if Vector2(p.x - t.x, p.z - t.y).length() < t.z - 0.2: return true
	return road.here(Vector2(p.x, p.z)) and road.hides(p) or towers.hides(p)

## The ink ends where the fog does.
func _mist(env: Environment) -> void: if Looks.ink: Looks.ink.set_shader_parameter("mist", Vector2(env.fog_depth_begin, env.fog_depth_end))

## Goes to a city or a way of places.gd, and leaves the one before.
func enter(key: String) -> void:
	if place: place.leave()
	for n in [willow, capital, railway]: n.visible = false      # they may not be built yet, and then have nothing to move
	place = Place.new(key)
	place.build(self)

func walker(p: Vector3) -> void:
	fill.visible = place == null and not willow.here(Vector2(p.x, p.z)) and not capital.here(Vector2(p.x, p.z)) and not railway.here(Vector2(p.x, p.z))
	if place:
		place.look(p)
		return
	willow.visible = willow.here(Vector2(p.x, p.z))
	if willow.visible:
		willow.build(self)
		for n in [seaside, road, hill, village, towers, outskirts, water, capital, railway, field]: n.visible = false
		home.environment = willow.night
		willow.night.glow_enabled = not trim.light
		sun.rotation_degrees = Vector3(-46, 36, 0)
		sun.light_color = Color("a0b8d9")
		sun.directional_shadow_max_distance = 24.0 if trim.light else 50.0
		sight = trim.sight(440.0)
		willow.night.fog_depth_begin = sight * 0.12
		willow.night.fog_depth_end = sight
		_mist(willow.night)
		return
	var afield: bool = field.here(Vector2(p.x, p.z))
	if afield:
		field.build(self)
		field.visible = field.stage == null
		if field.stage:
			for n in [seaside, road, hill, village, towers, outskirts, water, capital, railway]: n.visible = false
			field.stage.visible = true        # building the field hides whatever else is there
			field.stage.look(self)
			return
		for n in [seaside, road, hill, village, towers, outskirts, water, capital, railway]: n.visible = false
		home.environment = air
		sun.rotation_degrees = SUN
		sun.light_color = EVENING
		sun.directional_shadow_max_distance = 55.0 if trim.light else 90.0
		sight = trim.sight(170.0)
		air.fog_light_color = Color("e3a596")
		air.fog_depth_begin = sight * 0.30
		air.fog_depth_end = sight
		_mist(air)
		air.sky.sky_material = skies[0]
		return
	var there: bool = capital.here(Vector2(p.x, p.z))
	if there: capital.build(self)
	capital.visible = there
	home.environment = capital.evening if there else air
	var uphill: bool = railway.here(Vector2(p.x, p.z))
	if uphill: railway.build(self)
	railway.visible = uphill
	if uphill:
		for n in [seaside, road, hill, village, towers, outskirts, water]: n.visible = false
		sun.rotation_degrees = Vector3(-42, -38, 0)
		sight = trim.sight(66.0)
		var cold: bool = railway.mood == "beaten"
		air.fog_light_color = Color("cdd6e6") if cold else Color("f0dccb")
		air.fog_depth_begin = sight * 0.18
		air.fog_depth_end = sight
		_mist(air)
		air.sky.sky_material = skies[1]
		sun.light_color = Color("dfe6ff") if cold else Color("ffeacb")
		sun.directional_shadow_max_distance = 20.0 if trim.light else 42.0
		return
	sun.rotation_degrees = Capital.SUN if there else SUN
	if there:
		for n in [seaside, road, hill, village, towers, outskirts, water]: n.visible = false
		sun.light_color = capital.sunlight()
		sun.directional_shadow_max_distance = trim.sight(Capital.SHADE)
		sight = trim.sight(100.0)
		home.environment.fog_depth_begin = sight * 0.3
		home.environment.fog_depth_end = sight
		home.environment.fog_density = 1.0
		_mist(home.environment)
		capital.veil.look(true, p + Vector3(0, 1.0, 0))
		return
	var up := hill.far_up(Vector2(p.x, p.z))
	seaside.visible = p.z < -236.0 and up < 0.9
	road.visible = p.z < -112.0 and p.z > -400.0 and p.x < 60.0
	hill.visible = p.z < -330.0 and p.x > 20.0
	village.visible = p.z > -178.0
	towers.visible = p.z > -84.0
	towers.look_in(p + Vector3(0, 1.0, 0))
	outskirts.visible = p.z < -54.0 and p.z > -178.0
	water.visible = p.z < -112.0
	var t := smoothstep(-146.0, -176.0, p.z)      # the air is clearer out here
	air.fog_light_color = Color("eaa58c").lerp(Color("e8a99c"), smoothstep(-160.0, -270.0, p.z)).lerp(Color("eadccd"), up)
	sight = trim.sight(lerpf(lerpf(48.0, 72.0, t), 56.0, up))
	air.fog_depth_begin = sight * lerpf(0.22, 0.12, up)
	air.fog_depth_end = sight
	_mist(air)
	air.sky.sky_material = skies[1 if up > 0.5 else 0]
	sun.light_color = EVENING.lerp(Color("ffe6c4"), up)
	sun.directional_shadow_max_distance = 20.0 if trim.light else lerpf(34.0, 42.0, t)
	for g in grasses: g.set_shader_parameter("walker", p)

## Film colours: blue in the darks, warm in the lights.
func _film() -> GradientTexture1D:
	var t := GradientTexture1D.new()
	t.gradient = Gradient.new()
	t.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	t.gradient.colors = PackedColorArray([Color(0.018, 0.008, 0.035), Color(0.515, 0.497, 0.488), Color(1.0, 0.985, 0.94)])
	return t

func light_beacon() -> void:
	lamp.set_shader_parameter("tint", Color("ffd84a"))
	lamp.set_shader_parameter("power", 2.2)
	beacon_light.light_energy = 3.0

func _ready() -> void:
	_sky()
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(240, 244)
	ground.material_override = Looks.shader("ground.gdshader", {"path": 1.35, "side_a": SIDE_PATHS[0], "side_b": SIDE_PATHS[1], "plaza": Vector4(PLAZA.position.x, PLAZA.position.y, PLAZA.end.x, PLAZA.end.y), "hall": Vector4(Village.HALL.position.x, Village.HALL.position.y, Village.HALL.end.x, Village.HALL.end.y)})
	ground.position = Vector3(0, 0, -22)
	add_child(ground)
	for w in PONDS:
		var pond := MeshInstance3D.new()
		pond.mesh = PlaneMesh.new()
		pond.mesh.size = Vector2(w.z, w.z) * 2.3
		pond.position = Vector3(w.x, 0.02, w.y)
		pond.material_override = ShaderMaterial.new()
		pond.material_override.shader = load("res://action/water.gdshader")
		add_child(pond)
	_ruins()
	_props()
	_beacon()
	add_child(village)
	village.build(self)
	outskirts.build(self)
	seaside.build(self)
	road.build(self)
	hill.build(self)
	towers.build(self)
	water = road.get_node("sea")
	water.reparent(self)
	for m in seaside.find_children("*", "MeshInstance3D", true, false) + road.find_children("*", "MeshInstance3D", true, false) + hill.find_children("*", "MeshInstance3D", true, false) + outskirts.find_children("*", "MeshInstance3D", true, false) + towers.find_children("*", "GeometryInstance3D", true, false): m.lod_bias = 0.35      # all are large: simpler shapes from further away
	_plant()

func _sky() -> void:
	var env := Environment.new()
	air = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = skies[0]
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55      # only what is brighter than white: the sun, sparks and the edge of a cut
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.25
	env.adjustment_enabled = RenderingServer.get_rendering_device() != null      # OpenGL applies it once for every light
	env.adjustment_brightness = 0.88
	env.adjustment_contrast = 1.22
	env.adjustment_saturation = 1.12
	env.adjustment_color_correction = _film()
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("eaa58c")
	env.fog_depth_begin = 14.0
	env.fog_depth_end = 80.0
	env.fog_density = 1.0
	env.fog_sky_affect = 0.0
	home.environment = env
	add_child(home)
	sun.rotation_degrees = SUN
	sun.light_color = EVENING
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 34.0
	add_child(sun)
	fill.rotation_degrees = Vector3(-38, 18, 0)
	fill.light_color = Color("e8b4c4")
	fill.light_energy = 0.34
	add_child(fill)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:                                  # the drowned city, all round
		var far := MeshInstance3D.new()
		var box := BoxMesh.new()
		var tall := rng.randf_range(8, 30)
		box.size = Vector3(rng.randf_range(4, 9), tall, 4)
		far.mesh = box
		far.material_override = Looks.shader("skyline.gdshader", {"haze": Color("a87896").lerp(Color("e8a08c"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(box.size.x, tall)})
		var a := i * TAU / 40.0 + rng.randf_range(-0.06, 0.06)
		far.position = Vector3(sin(a), 0, cos(a) * 1.35) * rng.randf_range(84, 100) + Vector3(0, tall * 0.42, -52)
		far.rotation = Vector3(0, a, rng.randf_range(-0.08, 0.08))
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		far.extra_cull_margin = 200.0      # it is drawn although it stands beyond what you see
		if far.position.z > -140.0: add_child(far)      # open country begins there
		else: far.free()

func _load_parts() -> void:
	var scene: Node = load(DIR + "props.glb").instantiate()
	for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
	scene.free()

func _put(names: Array, at: Vector3, turn: float, size: float, looks: Dictionary, under: Node3D = null) -> Array:
	var made := []
	for n in names:
		var m := MeshInstance3D.new()
		m.mesh = parts.get(n)
		m.material_override = looks[n]
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		(under if under else self).add_child(m)
		made.append(m)
	return made

## A fire to rest at. What you cannot walk through of it is added to solids and given back.
func hearth(under: Node3D, p: Vector3) -> Dictionary:
	_put(["stones", "logs"], p, 0.0, 1.0, {"stones": Looks.toon({"tint": Color("b8aa9a"), "shade": Color(0.54, 0.52, 0.70), "rim": 0.0}, true, 1.6), "logs": Looks.toon({"tint": Color("8a5f42"), "shade": Color(0.56, 0.46, 0.60), "rim": 0.0}, true, 1.6)}, under)
	var flames := _put(["fire"], p, 0.0, 1.0, {"fire": Looks.shader("flame.gdshader")}, under)
	flames[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fire := OmniLight3D.new()
	fire.light_color = Color("ff9a40")
	fire.omni_range = 5.0
	fire.light_energy = 0.7
	fire.position = p + Vector3(0, 0.9, 0)
	under.add_child(fire)
	solids.append({"p": Vector2(p.x, p.z), "r": 0.62, "low": p.y - 0.5, "tall": p.y + 0.3, "flames": [flames[0], fire]})
	return solids[-1]

func _props() -> void:
	var c := func(tint: String, shade: Color, more := {}) -> ShaderMaterial:
		var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
		p.merge(more, true)
		return Looks.toon(p, true, 1.6)
	var leaf := Color(0.44, 0.58, 0.62)
	var wood := Color(0.56, 0.46, 0.60)
	var looks := {"trunk": c.call("8a5f42", wood), "crown": c.call("8cb944", leaf), "bush": c.call("71a43c", leaf), "berries": c.call("f0563a", wood), "car": c.call("7fb8ab", Color(0.48, 0.50, 0.68), {"moss": 0.8, "gloss": 0.2}), "car_glass": c.call("44586a", wood, {"gloss": 0.7}), "car_trim": c.call("8a6a5c", wood),
		"pipe": c.call("c0ab95", Color(0.54, 0.52, 0.70), {"moss": 0.7}), "crate": c.call("c08a4c", wood), "chest": c.call("3f8f86", Color(0.46, 0.48, 0.68), {"gloss": 0.3}), "lid": c.call("3f8f86", Color(0.46, 0.48, 0.68), {"gloss": 0.3}), "bands": c.call("e8b040", Color(0.62, 0.48, 0.52), {"gloss": 0.5}), "lid_bands": c.call("e8b040", Color(0.62, 0.48, 0.52), {"gloss": 0.5}), "lock": c.call("c9d0d0", wood, {"gloss": 0.5})}
	var place := func(what: String, x: float, z: float, turn: float, size: float) -> void:
		var at := Vector3(x, 0, z)
		var s := {"p": Vector2(x, z), "gone": 0.0}
		match what:
			"tree":
				s.merge({"r": 0.32 * size, "tall": 3.0 * size, "crown": size})
				s.node = _put(["trunk", "crown"], at, turn, size, looks)
			"bush":
				s.merge({"h": Vector2(1.25, 0.6) * size, "a": -turn, "tall": 1.15 * size})
				s.node = _put(["bush", "berries"] if fmod(turn * 7.0, 1.0) > 0.6 else ["bush"], at, turn, size, looks)
			"car":
				s.merge({"h": Vector2(1.85, 0.78) * size, "a": -turn, "tall": 1.45 * size})
				s.node = _put(["car", "car_glass", "car_trim"], at, turn, size, looks)
			"pipe":
				s.merge({"h": Vector2(1.38, 0.80) * size, "a": -turn, "tall": 1.5 * size})
				s.node = _put(["pipe"], at, turn, size, looks)
			"crate":
				s.merge({"h": Vector2(0.42, 0.42) * size, "a": -turn, "tall": 0.85 * size})
				s.node = _put(["crate"], at, turn, size, looks)
		solids.append(s)
	for p in PROPS: place.call(p[0], p[1], p[2], p[3], p[4])
	# hedges, trees and scrap close off the grove, the yard and the ways in
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var edge := func(ax: float, az: float, bx: float, bz: float, kinds: Array) -> void:
		var a := Vector2(ax, az)
		var b := Vector2(bx, bz)
		var n := maxi(1, roundi(a.distance_to(b) / 3.0))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n)
			var k: String = kinds[i % kinds.size()]
			place.call(k, p.x, p.y, -(b - a).angle() + rng.randf_range(-0.15, 0.15), rng.randf_range(1.1, 1.4) if k in ["bush", "tree"] else rng.randf_range(1.0, 1.15))
	var hedge := ["bush", "tree", "bush", "bush"]
	var scrap := ["pipe", "bush", "car", "bush", "crate", "pipe"]
	for e in [[-36.2, 5.6, -16, 5.9], [-36.0, -18.2, -27.0, -18.1], [-21.0, -18.1, -16, -18.0], [-36.2, -17, -36.2, 5], [-14.9, -17.5, -14.9, -5.6], [-14.9, 0.9, -14.9, 5.4]]: edge.call(e[0], e[1], e[2], e[3], hedge)
	for e in [[17.4, -0.8, 36, -0.8], [16, -24.2, 36, -24.2], [36.2, -23, 36.2, -2], [14.9, -23.5, 14.9, -8.5], [15.2, -2.9, 17.0, -1.2]]: edge.call(e[0], e[1], e[2], e[3], scrap)
	for e in [[-5.2, -26, -15, -27], [5.2, -26, 15, -27]]: edge.call(e[0], e[1], e[2], e[3], hedge)
	var court := Village.COURT
	for e in [[court.position.x - 1.2, -106, court.position.x - 1.2, court.position.y], [court.end.x + 1.2, -106, court.end.x + 1.2, court.position.y], [court.position.x, court.position.y - 1.2, 3.2, court.position.y - 1.2]]: edge.call(e[0], e[1], e[2], e[3], hedge)
	for ch in CHESTS:
		_put(["chest", "bands"], ch[0], ch[1], 1.1, looks)
		var lid := Node3D.new()
		lid.position = ch[0] + Basis(Vector3.UP, ch[1]) * Vector3(0, 0.48, -0.32) * 1.1
		lid.rotation.y = ch[1]
		lid.scale = Vector3.ONE * 1.1
		add_child(lid)
		_put(["lid", "lid_bands", "lock"], Vector3.ZERO, 0.0, 1.0, looks, lid)
		lids.append(lid)
		solids.append({"p": Vector2(ch[0].x, ch[0].z), "h": Vector2(0.57, 0.36), "a": -ch[1], "tall": ch[0].y + 0.8})
		if ch[0].y > 1.0: solids[-1].low = ch[0].y - 0.3
	for p in CAMPS:
		hearth(self, p)

func _ruins() -> void:
	_load_parts()
	var stone := Looks.toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72), "moss": 1.0, "rim": 0.0}, true, 1.6)
	for r in RUINS:
		var at := Vector2(r[1], r[2])
		match r[0]:
			"wall": solids.append({"p": at, "h": Vector2(3.35, 0.32) * r[4], "a": -r[3], "tall": 2.6 * r[4]})
			"column": solids.append({"p": at, "r": 0.46 * r[4], "tall": 2.2 * r[4]})
			_: solids.append({"p": at, "r": 0.85 * r[4], "tall": 0.4})
		var m := MeshInstance3D.new()
		m.mesh = parts.get(r[0])
		m.material_override = stone
		m.position = Vector3(r[1], 0, r[2])
		solids[-1].node = [m]
		solids[-1].gone = 0.0
		m.rotation.y = r[3]
		m.scale = Vector3.ONE * r[4]
		add_child(m)

func _beacon() -> void:
	var steel := Looks.toon({"tint": Color("a8563a"), "shade": Color(0.52, 0.46, 0.62), "gloss": 0.2})
	var add := func(mesh: PrimitiveMesh, p: Vector3, mat: Material, turn := Vector3.ZERO) -> void:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.material_override = mat
		m.position = goal + p
		m.rotation = turn
		add_child(m)
	var pole := func(r0: float, r1: float, tall: float) -> CylinderMesh:
		var c := CylinderMesh.new()
		c.bottom_radius = r0
		c.top_radius = r1
		c.height = tall
		return c
	add.call(pole.call(0.75, 0.62, 0.3), Vector3(0, 0.15, 0), Looks.toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72)}))
	add.call(pole.call(0.14, 0.09, 4.2), Vector3(0, 2.3, 0), steel)
	for i in 3:
		var a := i * TAU / 3.0
		add.call(pole.call(0.05, 0.04, 2.5), Vector3(sin(a) * 0.33, 1.4, cos(a) * 0.33), steel, Vector3(-0.24 * cos(a), 0, 0.24 * sin(a)))
	add.call(pole.call(0.42, 0.10, 0.34), Vector3(0, 4.15, 0), steel)
	var bulb := SphereMesh.new()
	bulb.radius = 0.30
	bulb.height = 0.60
	lamp = Looks.shader("glow.gdshader", {"tint": Color("6d6a72"), "power": 0.8})
	add.call(bulb, Vector3(0, 4.6, 0), lamp)
	beacon_light = OmniLight3D.new()
	beacon_light.light_color = Color("ffd060")
	beacon_light.omni_range = 12.0
	beacon_light.light_energy = 0.0
	beacon_light.position = goal + Vector3(0, 4.4, 0)
	add_child(beacon_light)
	solids.append({"p": Vector2(goal.x, goal.z), "r": 0.7, "tall": 0.4})

func _blades(tall: float, wide: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.07
		var side := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * wide
		var tip := o * 2.6 + Vector3(0, tall * (0.6 + 0.1 * k), 0)
		var mid := o * 1.5 + Vector3(0, tip.y * 0.55, 0)
		for v in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.55], [o - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.add_vertex(v[0])
	return st.commit()

func _plant() -> void:
	var low := _blades(0.32, 0.019)
	var high := _blades(1.15, 0.026)
	var mat := Looks.shader("grass.gdshader")
	grasses = [mat]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	const CELL := 7.0
	for cx in range(-6, 6):
		for cz in range(-22, 4):
			var cell := Rect2(cx * CELL, cz * CELL, CELL, CELL)
			if not land.any(func(r): return r.grow(3.5).intersects(cell)) or cell.end.x < -16.0 and cell.end.y < -17.0: continue      # the towers bring their own
			var short_ones: Array[Transform3D] = []
			var tall_ones: Array[Transform3D] = []
			for i in 1300:
				var p := Vector3((cx + rng.randf()) * CELL, 0, (cz + rng.randf()) * CELL)
				if p.z < Road.START_Z or Outskirts.bare(Vector2(p.x, p.z)): continue
				if PONDS.any(func(w): return Vector2(p.x - w.x, p.z - w.y).length() < w.z * 0.98): continue
				var paved := PLAZA.grow(-1.0).has_point(Vector2(p.x, p.z)) or (Village.HALL.grow(-1.5).has_point(Vector2(p.x, p.z)) and rng.randf() < 0.55 + 0.4 * smoothstep(1.0, 5.0, 13.5 - absf(p.x)))
				var patch := 9.0
				for t in TALL: patch = minf(patch, Vector2(p.x - t.x, p.z - t.y).length() - t.z)
				var off := minf(absf(p.x - path_x(p.z)), _to_side(p) + 0.25) - 1.3
				var turn := Basis(Vector3.UP, rng.randf() * TAU)
				if paved and patch > 0.0:              # only between the slabs
					var g := Vector2(fposmod(p.x, 1.6), fposmod(p.z, 1.6))
					if minf(g.x, g.y) > 0.16 or rng.randf() < 0.3: continue
				if patch < 0.0 and off > 0.0:
					if i % 2 == 0: tall_ones.append(Transform3D(turn.scaled(Vector3(1, rng.randf_range(0.75, 1.15) * clampf(0.5 - patch, 0.5, 1.0), 1)), p))
				elif off > 0.0 or rng.randf() < 0.05:
					short_ones.append(Transform3D(turn.scaled(Vector3(1, rng.randf_range(0.6, 1.25) * clampf(0.45 + off * 0.4, 0.45, 1.0), 1)), p))
			for pair in [[low, short_ones], [high, tall_ones]]:
				var list: Array[Transform3D] = pair[1]
				if list.is_empty(): continue
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.use_custom_data = true
				mm.mesh = pair[0]
				mm.instance_count = list.size()
				var middle := Vector3((cx + 0.5) * CELL, 0, (cz + 0.5) * CELL)
				for i in list.size():
					mm.set_instance_transform(i, list[i].translated(-middle))
					mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
				var g := MultiMeshInstance3D.new()
				g.multimesh = mm
				g.position = middle
				g.material_override = mat
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				g.visibility_range_end = 32.0
				add_child(g)
				tufts.append(g)

## How far feet go under in the ponds.
func sink(p: Vector3) -> float:
	var deep := 0.0
	for w in PONDS: deep = minf(deep, -0.16 * smoothstep(0.2, -0.5, Vector2(p.x - w.x, p.z - w.y).length() - w.z))
	return deep
