extends "res://showcase/townkit.gd"
## Hong Kong, the eighth city, the one of Understanding, a design: a harbour village on stilts, and over it a cube of flats 200 m wide that hangs in the air and rearranges itself, like a puzzle that nobody has solved.
## Its layers turn, single pieces slide out over the village or come down on it. Down is another way on every piece, so houses stand on the walls and hang from the bellies: you find the way through only by looking at it from another side.
## All of it can be walked. The sky roads (ROADS: loose stones of the puzzle that hang in the air) lead from the landing over a fallen piece to the first quarter, on to the terrace of the golden hall, and up to the town on the roof. At a red path that runs over an edge (WALLS) down turns with you, and you walk on along the wall. Boats under lanterns go between the stops.
## You come over the long pier from +Z to the stone landing before the cube. The water is at y = 0. In the gap in the cube's front stands the hall that all of it turns around.

const PIER := 1.1
const LANDING := Rect2(-32, -48, 64, 54)             # open, for a fight
const SIZE := 40.0                                    # one piece
const CUBE := Vector3(0, 138, -165)                   # its middle; it is five pieces wide, high and deep
const TURN := [0.0, -0.20, 0.0, 0.0, 0.46]            # how far each layer has turned, from below
## Pieces that have slid out: which one (across, up, deep; 4 is the front) and by how much.
const SLID := {Vector3i(0, 3, 4): Vector3(0, 0, 34), Vector3i(3, 3, 4): Vector3(0, 0, 18), Vector3i(4, 2, 4): Vector3(30, 0, 0), Vector3i(1, 2, 4): Vector3(0, 0, 12), Vector3i(3, 0, 4): Vector3(0, -8, 30), Vector3i(0, 0, 4): Vector3(-22, 0, 6), Vector3i(0, 2, 2): Vector3(-34, 0, 0), Vector3i(4, 0, 2): Vector3(26, -6, 0)}
const GAP := [Vector3i(2, 2, 4), Vector3i(2, 2, 3), Vector3i(2, 3, 4), Vector3i(2, 3, 3), Vector3i(1, 0, 4), Vector3i(4, 3, 4)]      # and the ones that are gone
const FALLEN := [[Vector3(-58, 9, 24), Vector3(0.20, 0.5, 0.26)], [Vector3(76, 6, -14), Vector3(-0.16, -0.4, -0.30)], [Vector3(-104, 4, -70), Vector3(0.3, 0.2, -0.24)]]
const PAINT := [["f0dcb4", "e8cc9c", "f4e6c8"], ["e07c64", "d06a58", "e89480"], ["6cb49c", "5aa08c", "88c4ac"], ["ecb048", "dc9c40", "f0c06c"], ["f0dcb4", "e4c8a4", "f4e6c8"], ["68a0b8", "5890a8", "84b4c8"], ["e07c64", "e89480", "d06a58"]]      # one colour for each piece
## The ways up: each from stop to stop. The feet of whoever walks there are at these heights.
const ROADS := [
	[Vector3(25, 1.1, -33.3), Vector3(34, 1.6, -33), Vector3(44, 5, -14), Vector3(56, 16, 12), Vector3(80, 29, 8), Vector3(98, 42, -18), Vector3(90, 56, -48), Vector3(66, 68, -58), Vector3(58, 70.3, -57)],
	[Vector3(40, 70.3, -37), Vector3(44, 74, -18), Vector3(34, 86, 2), Vector3(12, 99, 2), Vector3(-4, 110, -14), Vector3(0, 117, -34), Vector3(0, 118.3, -42)],
	[Vector3(-13, 118.3, -54), Vector3(-26, 122, -40), Vector3(-42, 136, -22), Vector3(-34, 150, -10), Vector3(-20, 166, -8), Vector3(-26, 182, -14), Vector3(-44, 194, -30), Vector3(-61, 198.3, -44)],
	[Vector3(-98, 198.3, -58), Vector3(-116, 203, -54), Vector3(-134, 214, -72), Vector3(-130, 228, -98), Vector3(-108, 237, -112), Vector3(-90, 238.3, -121)]]
const TERRACE := Rect2(-15, -66, 30, 26)              # before the golden hall, at 118: x, z
const WALLS := {Vector3i(0, 3, 4): [0, 4], Vector3i(3, 0, 4): [0, 4], Vector3i(4, 2, 4): [0, 1]}      # sides of pieces with a red path: 0 front, 1 right, 4 top
var shade := Color(0.54, 0.58, 0.72)

func ground(x: float, z: float) -> float:
	if LANDING.has_point(Vector2(x, z)) or absf(x) < 4.2 and z > 5.0 and z < 156.0 or absf(absf(x) - 21.0) < 2.6 and z > 24.0 and z < 128.0: return PIER
	return -5.0

func _hold(key: String, mat: Material, at: Transform3D) -> void:      # the cube is far away, so its cells are larger
	if visited: return super(key, mat, at)
	var wide := 84.0 if at.origin.y > 22.0 else CELL; var k := [key, mat, floori(at.origin.x / wide), floori(at.origin.z / wide) + (1000 if wide > CELL else 0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)

func _ready() -> void:
	_air()
	_load(["hongkong", "castle", "salvador", "railtown", "props", "things"])
	_looks()
	_cube()
	_village()
	_ways()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "rail", "dark", "leaf", "bamboo", "gold", "cloth", "cloth2", "cloth3", "net", "deck", "band", "lamp"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sea := MeshInstance3D.new(); sea.mesh = PlaneMesh.new(); sea.mesh.size = Vector2(1800, 1800); sea.position = Vector3(0, 0, -100)
	sea.material_override = Looks.shader("hk_water.gdshader", {"cube": Vector3(CUBE.x, CUBE.z, 100.0)})
	add_child(sea)

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("hk_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("cfe0c4")
	env.fog_depth_begin = 110.0
	env.fog_depth_end = 700.0
	env.fog_density = 0.38
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -36, 0)
	sun.light_color = Color("fff0cc")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var gold := _c("f0b43c", Color(0.80, 0.60, 0.52), {"gloss": 0.9}); var red := _c("c83c30", shade); var wood := _c("6c4a40", shade)
	var kind := {"": _c("a87858", shade), "wall2": _c("d89484", shade), "wall3": _c("88b8a4", shade), "trim": _c("f0e4cc", shade), "glass": _c("3c5c68", shade, {"gloss": 0.5}), "lit": _glow("ffcc7c", 1.0), "rail": _c("4c6c6c", shade), "dark": _c("34343f", shade), "bamboo": _c("d8b05c", shade), "tin": _c("5c94a0", shade), "tin2": _c("b8684c", shade), "leaf": _c("5c9c4c", shade), "cloth": _c("e84c44", shade), "cloth2": _c("fff4e0", shade), "cloth3": _c("3c94a8", shade), "gold": gold, "plank": _c("b88858", shade), "net": _c("3c9c78", shade), "wood": wood, "red": red, "roof": _c("2c8c74", shade, {"gloss": 0.3}), "roof2": _c("e4b44c", shade), "lamp": _glow("ff5c38", 1.05), "stone": _c("b8b8a8", shade), "pole": _c("5c443c", shade), "tile": _c("54706c", shade), "band": _c("e8c46c", shade), "deck": _c("c89c68", shade), "cabin": _c("a8503c", shade), "sail": _c("d84430", shade), "mat": _c("d0a860", shade), "green": _c("2c8c74", shade)}
	for n: String in parts:
		for k: String in ["flats_a", "flats_b", "flats_c", "flats_d", "frame", "core", "belly", "scaffold", "skybridge", "shrine_a", "shrine_b", "crownhall", "stilt_a", "stilt_b", "stilt_c", "junk", "sampan", "paifang", "redlamps", "pier8"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	look.merge({"frame": _c("3c6864", shade), "core": _c("6c8480", shade), "belly": _c("4c5c64", shade), "scaffold": kind["bamboo"], "shrine_a": _c("e8d0a8", shade), "shrine_b": _c("d8a08c", shade), "crownhall": _c("f0d8a4", shade), "crownhall_roof": gold, "crownhall_stone": _c("e8e0c8", shade), "junk": _c("7c4838", shade), "sampan": _c("7c5040", shade), "pier8": _c("b08058", shade),
		"oak_wood": wood, "oak_leaf": _c("5c9c50", shade), "sign": wood, "sign_paw": gold, "post": wood, "crate": _c("b88858", WOOD), "barrel": _c("98684a", WOOD), "hoops": kind["dark"], "baskets": _c("c89858", WOOD), "beam": wood}, true)

# ---- the cube
func _cube() -> void:
	for x in 5:
		for y in 5:
			for z in 5:
				var id := Vector3i(x, y, z)
				if id in GAP or absi(x - 2) < 2 and absi(z - 2) < 2 and y > 0 and y < 4 and not id == Vector3i(2, 2, 2) and not id == Vector3i(2, 3, 2): continue
				var at: Transform3D = _slot(id); var open := []
				for d in 6:                              # +Z, +X, -Z, -X, up, down
					var step: Vector3i = [Vector3i(0, 0, 1), Vector3i(1, 0, 0), Vector3i(0, 0, -1), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0)][d]; var next := id + step
					var there := mini(next.x, mini(next.y, next.z)) >= 0 and maxi(next.x, maxi(next.y, next.z)) < 5
					if not there or next in GAP or SLID.has(next) or SLID.has(id) or d > 3 and TURN[next.y] != TURN[y]: open.append(d)
				_piece(at, open, x + 3 * y + 7 * z, WALLS.get(id, [4] if y == 4 and (x == 2 or z == 2) else []), PI / 2 if y == 4 and z == 2 and x != 2 else 0.0, id == Vector3i(2, 4, 2))
	_hold_all("crownhall", Transform3D(Basis.from_scale(Vector3.ONE * 1.72), _slot(Vector3i(2, 2, 4)).origin + Vector3(0, -20, 5)))
	_box(_slot(Vector3i(2, 2, 3)).origin + Vector3(-19.5, -19.5, -19.0), _slot(Vector3i(2, 3, 3)).origin + Vector3(19.5, 19.5, -18.0), _glow("ffd070", 1.15))      # the gap shines
	_light(_slot(Vector3i(2, 2, 4)).origin + Vector3(0, 20, 16), 70.0, 1.6, "ffc060")
	for i in FALLEN.size(): _piece(Transform3D(Basis.from_euler(FALLEN[i][1]), FALLEN[i][0]), [0, 1, 2, 3, 4], i * 3 + 1)
	for b in [[Vector3i(0, 3, 4), Vector3i(1, 2, 4)], [Vector3i(3, 3, 4), Vector3i(4, 2, 4)], [Vector3i(3, 0, 4), Vector3i(2, 1, 4)], [Vector3i(0, 0, 4), Vector3i(1, 1, 4)]]:
		var p := _slot(b[0]).origin + Vector3(0, -14, 14); var q := _slot(b[1]).origin + Vector3(0, 12, 22); var x := q - p; var side := x.cross(Vector3.UP).normalized()
		_hold_all("skybridge", Transform3D(Basis(x / SIZE, side.cross(x.normalized()) * -1.0 if side.cross(x.normalized()).y < 0.0 else side.cross(x.normalized()), side), (p + q) / 2.0))
func _slot(id: Vector3i) -> Transform3D:
	var spin := Basis(Vector3.UP, TURN[id.y]); return Transform3D(spin, CUBE + spin * (Vector3(id - Vector3i(2, 2, 2)) * SIZE + SLID.get(id, Vector3.ZERO)))
## One piece: open says which of its sides can be seen. Every third one has its down on another side.
func _piece(at: Transform3D, open: Array, i: int, walk := [], along := 0.0, bare := false) -> void:
	if open.is_empty(): return
	_hold("core", look["core"], at); _hold_all("frame", at)
	var tints: Array = PAINT[(i * 3 + i / 5) % 7]; var roll: float = [0.0, 0.0, PI / 2, 0.0, PI, 0.0, -PI / 2][i % 7]
	for d: int in open:
		if d in walk: _quarter(at * (Transform3D(Basis(Vector3.UP, d * PI / 2) * Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO) if d < 4 else Transform3D(Basis(Vector3.UP, along), Vector3.ZERO)) * Transform3D(Basis(), Vector3(0, 20, 0)), i, bare); continue
		if d < 4:
			var side := at * Transform3D(Basis(Vector3.UP, d * PI / 2) * Basis(Vector3.BACK, roll), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, -20, 20)); var what: String = "flats_" + ["a", "b", "c", "d"][(i + d) % 4]
			if (i + d) % 9 == 4 and d != 2:              # a wall that is someone's ground
				var wall := at * Transform3D(Basis(Vector3.UP, d * PI / 2) * Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, 20, 0)); _roofs(wall, i); continue
			for n: String in parts:
				if n.begins_with(what) and look.has(n): _hold(n, _c(tints[["", "wall2", "wall3"].find(n.trim_prefix(what).trim_prefix("_"))], shade) if n == what or "_wall" in n else _c(tints[2], shade) if n.ends_with("_trim") else look[n], side)
			if (i * 5 + d) % 11 == 3 and d != 2: _hold_all("scaffold", side)
		elif d == 4: _roofs(at * Transform3D(Basis(), Vector3(0, 20, 0)), i)
		else: _hold_all("belly", at * Transform3D(Basis(), Vector3(0, -20, 0)))
## A little quarter on a flat side of a piece, whichever way it looks.
func _roofs(at: Transform3D, i: int) -> void:
	for k in 5:
		var spot: Vector3 = [Vector3(-9, 0, -9), Vector3(9, 0, -8), Vector3(-10, 0, 8), Vector3(9, 0, 9), Vector3(0, 0, 0)][k]; var turn := ((i + k) % 4) * PI / 2; var what: String = ["shrine_b", "stilt_b", "shrine_a", "stilt_a", "oak"][(k + i) % 5]
		_hold_all(what, at * Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * (1.25 if what != "oak" else 2.2)), spot * 1.05 + Vector3(0, 0.2, 0)))

## A quarter to walk through: stone, a red path that runs over the edges, houses on both sides of it. Up is away from the piece. bare: a square instead.
func _quarter(at: Transform3D, i: int, bare := false) -> void:
	var slab := func(low: Vector3, high: Vector3, mat: Material) -> void: _hold("cube", mat, at * Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	var red := _c("e0503c", shade); var gold := _c("f0b43c", shade)
	slab.call(Vector3(-20, 0, -20), Vector3(20, 0.25, 20), _c("e4dcc4", shade)); slab.call(Vector3(-3.1, 0.2, -20.35), Vector3(3.1, 0.36, 20.35), red)
	for s in [-1.0, 1.0]: slab.call(Vector3(s * 3.4 - 0.25, 0.2, -20.4), Vector3(s * 3.4 + 0.25, 0.42, 20.4), gold); slab.call(Vector3(-3.6, -1.4, s * 20.3 - 0.15), Vector3(3.6, 0.4, s * 20.3 + 0.15), red)
	if bare:
		slab.call(Vector3(-20.35, 0.2, -3.1), Vector3(20.35, 0.36, 3.1), red)
		for k in 4: _hold_all("paifang", at * Transform3D(Basis(Vector3.UP, k * PI / 2), Vector3.ZERO) * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(0, 0.3, 19.0)))
		return
	for s: float in [-1.0, 1.0]:
		for k in 3: var what: String = ["stilt_a", "shrine_a", "oak", "shrine_b", "stilt_c"][(i + k * 2 + int(s > 0.0)) % 5]; _hold_all(what, at * Transform3D(Basis(Vector3.UP, -s * PI / 2) * Basis.from_scale(Vector3.ONE * (1.1 if what != "oak" else 1.5)), Vector3(s * 12.8, 0.3, -13.0 + 13.0 * k)))
		for k in 3: var foot := Vector3(s * 4.6, 0.2, -14.0 + 14.0 * k); slab.call(foot - Vector3(0.14, 0, 0.14), foot + Vector3(0.14, 4.6, 0.14), _c("c83c30", shade)); slab.call(foot + Vector3(minf(0.0, -s * 1.5), 4.4, -0.1), foot + Vector3(maxf(0.0, -s * 1.5), 4.65, 0.1), _c("c83c30", shade)); _hold_all("redlamps", at * Transform3D(Basis(), foot + Vector3(-s * 1.3, 3.5, 0)))

# ---- the ways up
func _ways() -> void:
	var stone := _c("ece4cc", shade); var under := _c("6c8c84", shade); var gold := _c("f0b43c", shade)
	for road: Array in ROADS:
		var line := []
		for k in road.size() - 1:
			var n := maxi(3, roundi((road[k] as Vector3).distance_to(road[k + 1]) / 2.5))
			for i in n: line.append((road[k] as Vector3).cubic_interpolate(road[k + 1], road[maxi(k - 1, 0)], road[mini(k + 2, road.size() - 1)], float(i) / n))
		line.append(road[-1])
		for i in line.size():
			var way: Vector3 = line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]; way.y = 0; var turn := Basis(Vector3.UP, atan2(way.x, way.z)); var at := Transform3D(turn, line[i])
			_hold("cube", stone, at * Transform3D(Basis.from_scale(Vector3(5.6, 0.5, 2.7)), Vector3(0, -0.25, 0))); _hold("cube", under, at * Transform3D(Basis.from_scale(Vector3(4.6, 0.9, 2.1)), Vector3(0, -0.95, 0)))
			for s: float in [-1.0, 1.0]:
				_hold("cube", gold, at * Transform3D(Basis.from_scale(Vector3(0.35, 0.62, 2.72)), Vector3(s * 2.75, -0.22, 0)))
				if i % 5 == 2: _hold("cube", _c("c83c30", shade), at * Transform3D(Basis.from_scale(Vector3(0.2, 3.4, 0.2)), Vector3(s * 2.7, 1.7, 0))); _hold_all("redlamps", at * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(s * 2.7, 3.3, 0)))
	var t := TERRACE; _box(Vector3(t.position.x, 114.5, t.position.y), Vector3(t.end.x, 118.3, t.end.y), stone); _box(Vector3(t.position.x + 2, 111.5, t.position.y), Vector3(t.end.x - 2, 114.5, t.end.y - 2), under)
	_box(Vector3(-3.1, 118.2, t.position.y), Vector3(3.1, 118.45, t.end.y), _c("e0503c", shade))
	for r in [[t.position.x, -4.0, t.end.y], [4.0, t.end.x, t.end.y]]: _box(Vector3(r[0], 118.3, r[2] - 0.5), Vector3(r[1], 119.4, r[2]), gold)
	for s: float in [-1.0, 1.0]: for k in 2: _lamps(Vector3(s * 5.0, 125.0, -63.0 + k * 9), Vector3(s * 14.6, 124.0, -63.0 + k * 9)); _beam(Vector3(s * 14.6, 118, -63.0 + k * 9), Vector3(s * 14.6, 124.4, -63.0 + k * 9), 0.25, "c83c30"); _beam(Vector3(s * 5.0, 118, -63.0 + k * 9), Vector3(s * 5.0, 125.4, -63.0 + k * 9), 0.25, "c83c30")
	for b in [[-24, 34, -8, 0.5, 1.6], [26, 58, 22, -0.8, 1.4], [70, 92, -30, 0.4, 1.7], [22, 126, -26, 1.2, 1.4], [-62, 116, -10, -0.5, 1.7], [-104, 172, -8, 0.9, 1.5], [-30, 214, 0, 2.0, 1.5], [104, 160, -40, -0.4, 1.8], [-128, 90, -60, 0.2, 1.6], [46, 206, -14, 0.8, 1.6]]: _ferry(Vector3(b[0], b[1], b[2]), b[3], b[4])
## A boat that hangs from lanterns and carries you between the stops.
func _ferry(at: Vector3, turn: float, size: float) -> void:
	var place := Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * size), at); _hold_all("sampan", place)
	for k in 3:
		var top: Vector3 = place * Vector3([-0.9, 0.9, 0.0][k], [7.0, 7.6, 9.6][k], [-1.6, -0.6, 1.4][k]); _hold("redlamps_lamp", look["redlamps_lamp"], Transform3D(Basis.from_scale(Vector3.ONE * 2.7 * size), top + Vector3(0, 5.4 * size, 0))); _beam(place * Vector3(0, 0.6, [-3.4, 0.0, 3.4][k]), top, 0.08, "4c3438")

# ---- the village
func _village() -> void:
	for i in 19: put("pier8", Vector3(0, 0, 10.0 + i * 8.0), PI / 2, 1.0, {}, null, [], Vector3(1, 1, 1.75))
	for s: float in [-1.0, 1.0]:
		for i in 13: put("pier8", Vector3(s * 21.0, 0, 28.0 + i * 8.0), PI / 2)
		for c in [[118.0], [74.0], [32.0]]: for k in 2: put("pier8", Vector3(s * (8.2 + k * 8.0), 0, c[0]), 0.0)
	var wide := {"stilt_a": 3.9, "stilt_b": 5.3, "stilt_c": 4.5}; var n := 0
	for s: float in [-1.0, 1.0]:
		for row in 4:
			var x: float = [9.6, 14.6, 29.0, 46.0][row]; var z := 126.0 - 3.0 * row
			while z > 12.0:
				n += 1; var kind: String = ["stilt_b", "stilt_a", "stilt_c", "stilt_b", "stilt_c"][(n * 2 + row) % 5]; var w: float = wide[kind]; z -= w; var free := true
				for c in [118.0, 74.0, 32.0]: free = free and (row > 1 or absf(z - c) > 3.0 + w)
				var near := 99.0; var from := Vector3.ZERO
				for f in FALLEN:
					if Vector2(s * x - f[0].x, z - f[0].z).length() < near: near = Vector2(s * x - f[0].x, z - f[0].z).length(); from = f[0]
				if free and near > 27.0 and row != 1:
					var face := -s * PI / 2; var at := Transform3D(Basis(Vector3.UP, face), Vector3(s * x, -0.1, z))
					if near < 46.0:                      # pushed over by the piece that came down
						var k := (46.0 - near) / 19.0; var away := Vector3(s * x - from.x, 0, z - from.z).normalized(); at = Transform3D(Basis(Vector3.UP.cross(away).normalized(), 0.34 * k) * at.basis, at.origin - Vector3(0, 1.4 * k, 0))
					var paint: Array = PAINT[n % 7]; var wall := _c(["a87858", "8c6450", paint[1], "b88c64", paint[2]][n % 5], shade)
					for p: String in parts: if (p == kind or p.begins_with(kind + "_")) and look.has(p): _hold(p, wall if p == kind else look[p], at)
					placed.append([s * x, z, face, w - 0.4, 4.0, at.origin.y])
				z -= w + (0.4 if n % 4 else 2.2)
	var rock := _c("b4b8a8", shade); var rim := _c("d8d4bc", shade); var l := LANDING
	_box(Vector3(l.position.x, -6, l.position.y), Vector3(l.end.x, PIER, l.end.y), Looks.shader("hk_ground.gdshader"))
	for s in 2: _box(Vector3([l.position.x, l.end.x][s] - 0.5, -6, l.position.y - 0.5), Vector3([l.position.x, l.end.x][s] + 0.5, PIER + 0.35, l.end.y + 0.5), rim)
	for r in [[l.position.x, l.end.x, l.position.y], [l.position.x, -7.0, l.end.y], [7.0, l.end.x, l.end.y]]: _box(Vector3(r[0], -6, r[2] - 0.5), Vector3(r[1], PIER + 0.35, r[2] + 0.5), rim)
	_box(Vector3(-460, -6.4, -640), Vector3(460, -6.0, 320), rock)
	put("paifang", Vector3(0, PIER, 128.0), 0.0, 0.62); put("paifang", Vector3(0, PIER, 7.6), 0.0, 1.0)
	for s: float in [-1.0, 1.0]:
		for i in 4: put("shrine_a", Vector3(s * 26.6, PIER, -39.0 + i * 11.5), -s * PI / 2, 0.72); put("redlamps", Vector3(s * 19.6, PIER + 4.6, -40.0 + i * 13.0)); _beam(Vector3(s * 19.6, PIER, -40.0 + i * 13.0), Vector3(s * 19.6, PIER + 5.6, -40.0 + i * 13.0), 0.14, "c83c30")
		for i in 2: put("oak", Vector3(s * 28.0, PIER, [-46.0, 3.0][i]), i, 1.0)
	for i in 8: _lamps(Vector3(-5.4, 5.6, 118.0 - i * 14.0), Vector3(5.4, 5.6, 115.0 - i * 14.0))
	put("sign", Vector3(-15.4, PIER + 3.2, 0.5), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-15.4, PIER, -0.1))      # here monsters are exchanged
	for c in [["crate", -22.6, 1.6, 0.3], ["barrel", -12.8, 2.2, 0.0], ["hoops", -12.8, 2.2, 0.0], ["baskets", -18.6, 0.4, 1.0], ["crate", 3.2, 96.0, 0.4], ["baskets", -3.2, 84.0, 0.4], ["barrel", 3.3, 62.0, 0.0], ["hoops", 3.3, 62.0, 0.0], ["crate", -3.2, 44.0, 0.8]]: _on(c[0], c[1], c[2], c[3], 1.2)
	for i in 26:
		var s := -1.0 if i % 2 else 1.0; put("sampan", Vector3(s * ([15.8, 25.2, 36.0, 42.0][i % 4] + 0.4 * sin(i * 3.0)), 0, 122.0 - i * 4.4), PI / 2 + 0.15 * sin(i * 5.0))
	for j in [[58, 74, 0.5, 1.1], [82, 38, -0.4, 1.3], [-84, 74, 2.7, 1.25], [66, 118, 0.2, 1.0], [-72, 122, 2.9, 1.0], [130, -30, 0.9, 1.5], [-140, -10, -2.4, 1.5], [44, -64, 1.3, 1.0], [-54, -96, 1.9, 1.1], [170, 70, -0.7, 1.4], [-170, 80, 2.2, 1.4], [20, -120, 1.5, 0.9]]: put("junk", Vector3(j[0], 0, j[1]), j[2], j[3])
func _lamps(a: Vector3, b: Vector3) -> void:
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 2.4 * t * (1.0 - t), 0)
	for k in 6: _beam(at.call(k / 6.0), at.call((k + 1) / 6.0), 0.04, "4c3438")
	for k in 5: put("redlamps", at.call((k + 0.5) / 5.0) - Vector3(0, 0.5, 0), 0.0, 0.62)
