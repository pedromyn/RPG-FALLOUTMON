extends "res://showcase/townkit.gd"
## The impossible city, the tenth and last, the one of the Crown, a design: the place is the boss. A porcelain head without a body, 200 m high, takes the nine other cities apart and makes its crown of them.
## The road to it is made of a piece of each city, in the order in which you came through them. It ends on the giant's open hand, which is the field for the fight; the other hand is about to set the next piece in the crown. One side of the face is broken, and behind it there is no head but a sky.
## You come from +Z. Road and palm are at y = 0; there is nothing beside them but cloud, 80 m below. The looks of the nine cities are asked from their own scripts, so what changes there changes here.

const HEAD := Vector3(0, -34, -168)
const PALM := Vector3(0, 0, -14)
const ROAD := 96.0                                   # z where the first piece of the road begins, seen from the hand
const LONG := 19.0
const CROWN := Vector3(0, 126, -176)                  # the middle of the crown
const LEAN := 0.15
## name, script, files, the colour of its street and of its rock, the kinds of its houses, half as wide as they are, their walls
const CITIES := [["cai", "cairo_town", ["cairo"], "e0b088", "c88c64", ["bayt_a", "bayt_d", "bayt_c", "bayt_b"], [4.7, 4.1, 5.3, 3.7], ["e0a878", "ecc090"]],
	["hon", "hongkong_town", ["hongkong"], "b08058", "6c8480", ["stilt_b", "stilt_a", "stilt_c", "stilt_b"], [5.2, 3.8, 4.4, 5.2], ["a87858", "88b8a4"]],
	["mex", "mexico_town", ["mexico"], "f0c8a4", "b87860", ["mex_a", "mex_b", "mex_d", "mex_c"], [4.7, 3.7, 4.1, 5.3], ["e84c7c", "2c6cc4", "f4b428", "3cac9c"]],
	["ber", "berlin_town", ["berlin"], "9c98a8", "78748c", ["row_a", "row_b", "row_c", "row_d"], [6.0, 6.0, 6.0, 6.0], ["e0c090", "d09c84"]],
	["kyo", "kyoto_town", ["kyoto"], "d8d0c8", "8c8a98", ["machi_a", "machi_b", "store", "machi_c"], [3.6, 5.0, 3.6, 4.0], ["fff4e2", "a87050"]],
	["fro", "frost_town", ["frost"], "e8f0fc", "8c84c4", ["cabin_a", "cabin_b", "cabin_d", "cabin_c"], [3.5, 4.2, 3.5, 5.0], ["b8443c", "3c6c8c", "d89a3c"]],
	["ist", "istanbul", ["eras"], "8c8494", "6c6478", ["med_a", "neo_a", "med_c", "neo_e"], [4.4, 5.0, 4.4, 5.6], ["f4dcb0", "ecc890"]],
	["cas", "castle_town", ["castle"], "bcb0a8", "5a5470", ["home_a", "home_d", "home_b", "home_e"], [4.0, 5.2, 4.5, 4.0], ["fff0d4", "f8d8c0"]],
	["sal", "salvador", ["salvador"], "d8c4b0", "a8684a", ["casa_a", "casa_c", "casa_b", "casa_e"], [3.0, 3.4, 4.0, 2.8], ["f6c844", "f0705c", "4fb4c4", "f39ab0"]]]
var shade := Color(0.56, 0.47, 0.74)

func ground(x: float, z: float) -> float:
	if Vector2(x - PALM.x, z - PALM.z).length() < 43.0 or absf(x) < 5.6 and z > PALM.z and z < ROAD + 9.0 * LONG: return 0.0
	return -80.0

func _hold(key: String, mat: Material, at: Transform3D) -> void:
	if visited: return super(key, mat, at)
	var k := [key, mat, floori(at.origin.x / 70.0), floori(at.origin.z / 70.0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)

func _ready() -> void:
	_air()
	_load(["crown"])
	_borrow()
	_looks()
	_giant()
	_crown()
	_road()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "rail", "dark", "leaf", "gold", "wood", "door", "bloom", "light", "seam", "gaze", "void", "red", "cloth", "stripe", "sign", "edge"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("ket_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("d88098")
	env.fog_depth_begin = 180.0
	env.fog_depth_end = 800.0
	env.fog_density = 0.35
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-36, -38, 0)
	sun.light_color = Color("fff0dc")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 170.0
	add_child(sun)
	var sea := MeshInstance3D.new(); sea.mesh = PlaneMesh.new(); sea.mesh.size = Vector2(5000, 5000); sea.position = Vector3(0, -80, 0); sea.material_override = Looks.shader("ket_cloud.gdshader"); add_child(sea)

## Asks every city for its parts and their materials; here their names begin with that of the city.
func _borrow() -> void:
	for c: Array in CITIES:
		var town = load(DIR + c[1] + ".gd").new(); town._load(c[2]); town._looks()
		for n: String in town.parts: parts[c[0] + ":" + n] = town.parts[n]
		for n: String in town.look: if town.parts.has(n) and town.look[n] is Material: look[c[0] + ":" + n] = town.look[n]
		town.free()
func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var skin := Looks.shader("ket_skin.gdshader"); var gold := _c("f4b840", Color(0.80, 0.56, 0.56), {"gloss": 0.9})
	look.merge({"visage": skin, "splinter": skin, "visage_void": Looks.shader("ket_void.gdshader"), "gaze": Looks.shader("ket_gaze.gdshader"), "palm": Looks.shader("ket_skin.gdshader", {"hurt": Vector3(0, 0, 0), "reach": 46.0, "cell": 15.0, "wide": 0.028}), "diadem": gold, "diadem_light": _glow("fff0b0", 1.3), "seam": _glow("ffd878", 1.25), "beam": gold}, true)

func _giant() -> void:
	put("visage", HEAD); put("gaze", HEAD); put("splinter", HEAD); put("palm", PALM)
	_hold_all("palm", Transform3D(Basis.from_euler(Vector3(0.16, -0.75, 0.12)) * Basis.from_scale(Vector3(-1, 1, 1)), Vector3(196, 62, -96)))      # the other hand, with the next piece on it
	_piece(1, Transform3D(Basis.from_euler(Vector3(0.16, -0.4, 0.12)), Vector3(196, 92, -96)), 0.72, false)
func _rock(at: Transform3D, i: int, city: Array) -> void:
	var what: String = "rock_" + "abc"[i % 3]; _hold(what, _c(city[4], shade), at); _hold(what + "_top", _c(city[3], shade), at)
func _home(city: Array, k: int, at: Transform3D, i: int) -> void:
	var kind: String = city[0] + ":" + city[5][k % 4]; var wall: Array = city[7]
	for n: String in parts:
		if n != kind and not n.begins_with(kind + "_"): continue
		var mat: Material = look.get(n)
		if mat == null or n == kind and not ":neo" in n: mat = _c(wall[i % wall.size()], shade)
		_hold(n, mat, at)
func _all(what: String, at: Transform3D) -> void: _hold_all(what, at)

## One point of the crown: a rock with some houses and that by which you know the city.
func _piece(i: int, at: Transform3D, size: float, whole := true) -> void:
	var city: Array = CITIES[i]; _rock(at * Transform3D(Basis.from_scale(Vector3(1.25, 0.55, 1.05) * size), Vector3.ZERO), i, city); var n := 0
	for a in ([-1.1, -0.45, 0.45, 1.1] if whole else [-1.5, -0.5, 0.5, 1.5, 2.6, 3.7]): _home(city, n, at * Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * 0.95 * size), Vector3(28.0 * sin(a) * 1.2, 0, 23.0 * cos(a)) * size), n + i); n += 1
	if not whole: return
	var big := func(k: float, x := 0.0, y := 0.0, z := 0.0, turn := 0.0) -> Transform3D: return at * Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * k), Vector3(x, y, z) * size)
	match city[0]:
		"cai": _all("cai:library", big.call(0.36, 0, -1, -4))
		"hon":
			for q in 8: _cube(big.call(0.60, (q % 2) * 24.0 - 12.0, 26.0 + (q / 2 % 2) * 24.0, (q / 4) * 24.0 - 16.0) * Transform3D(Basis(Vector3.UP, 0.35 if q / 2 % 2 else 0.0), Vector3.ZERO), q)
		"mex": _all("mex:pyramid", big.call(0.40, 0, 2, -8))
		"ber": _all("ber:judge", big.call(0.44, 0, 0, -8))
		"kyo": _all("kyo:pagoda", big.call(0.62, 0, 2, -6)); _all("kyo:pagodb", big.call(0.62, 2.0, 2.4, -5)); _all("kyo:mend", big.call(0.62, 0, 2, -6))
		"fro":
			for b in [["a", 0, -6, 1.15, 0.0], ["b", -17, -2, 0.8, 0.3], ["c", 18, 0, 0.85, -0.28], ["a", 4, 12, 0.45, -0.4]]: _all("fro:blade" + b[0], at * Transform3D(Basis(Vector3.BACK, b[4]) * Basis.from_scale(Vector3.ONE * b[3]), Vector3(b[1], -4, b[2])))
		"ist": _all("ist:med_half", big.call(1.0, -9, 2, -6)); _all("ist:neo_half", big.call(1.0, 9, 2, -6))
		"cas": _all("cas:castle", big.call(0.52, 0, 4, -6))
		"sal":
			var head := at * Transform3D(Basis(Vector3.RIGHT, 0.70) * Basis.from_scale(Vector3.ONE * 1.9), Vector3(0, 62, 0)); _all("sal:bloom", head)
			for ring in [["petal1", 9, 0.0, 30.0], ["petal2", 8, 0.3, 25.0], ["petal3", 6, 0.1, 17.0]]:
				var mat := Looks.shader("sal_bloom.gdshader", {"reach": ring[3], "sway": 0.4})
				for q: int in ring[1]: var a: float = ring[2] + q * TAU / ring[1]; _hold("sal:" + ring[0], mat, head * Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 4.0, -0.6 + 0.35 * (q % 2), cos(a) * 4.0)))
			_root([at * Vector3(0, -2, -10), at * Vector3(-4, 20, -14), at * Vector3(-2, 42, -14), at * Vector3(0, 60, -3)], 7.0, 0.8, look["sal:bloom_cup"])
func _cube(at: Transform3D, i: int) -> void:
	_all("hon:core", at); _all("hon:frame", at); var wall: Array = [["f0dcb4", "e8cc9c"], ["e07c64", "d06a58"], ["6cb49c", "5aa08c"], ["ecb048", "dc9c40"], ["68a0b8", "5890a8"]][i % 5]
	for d in 4:
		var what: String = "hon:flats_" + "abcd"[(i + d) % 4]
		for n: String in parts:
			if n.begins_with(what) and look.has(n): _hold(n, _c(wall[1 if "_wall" in n else 0], shade) if n == what or "_wall" in n else look[n], at * Transform3D(Basis(Vector3.UP, d * PI / 2), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, -20, 20)))
	if i / 2 % 2: _home(CITIES[1], i, at * Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3(0, 20, 0)), i)

func _crown() -> void:
	var tilt := Transform3D(Basis(Vector3.RIGHT, LEAN), CROWN); _hold_all("diadem", tilt * Transform3D(Basis.from_scale(Vector3(1.24, 1.5, 1.0)), Vector3(0, -6, 0)))
	var order := [4, 3, 2, 6, 7, 0, 1, 8, 5]            # Beauty in front, the others in turn on its left and right
	for k in 9:
		var a: float = [0.0, 0.62, 1.20, 1.85, 2.62][(k + 1) / 2] * (1.0 if k % 2 else -1.0); var out := Vector3(sin(a), 0, cos(a))
		_piece(order[k], tilt * Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.10), out * Vector3(150, 0, 108) + Vector3(0, 10.0 + (6.0 if k == 0 else 0.0), 0)), 1.0)
	for i in 34:                                             # what is on its way up there
		var t := (i + 0.5) / 34.0; var side := 1.0 if i % 2 else -1.0; var city: Array = CITIES[(i * 4) % 9]; var a := side * (0.35 + 1.5 * t); var r := lerpf(96.0, 168.0, sin(t * PI) * 0.8 + 0.2 * t)
		var at := Transform3D(Basis.from_euler(Vector3(0.5 * sin(i * 2.1), i * 1.3, 0.5 * cos(i * 1.7))), Vector3(r * sin(a) * (0.75 + 0.35 * sin(i * 1.9) * sin(i * 1.9)), lerpf(4.0, 170.0, t) + 9.0 * sin(i * 2.7), lerpf(100.0, -130.0, t) + 14.0 * cos(i * 3.1)))
		if absf(at.origin.x) < 34.0: at.origin.x = side * 40.0
		var size := 0.22 + 0.16 * absf(sin(i * 1.1)); _rock(at * Transform3D(Basis.from_scale(Vector3(size, size * 0.8, size)), Vector3.ZERO), i, city); _home(city, i, at, i)

func _road() -> void:
	for i in 9:
		var city: Array = CITIES[i]; var z := ROAD + (i + 0.5) * LONG; var pave := _c(city[3], shade)
		_box(Vector3(-6.3, -1.6, z - LONG / 2.0 + 0.45), Vector3(6.3, 0.0, z + LONG / 2.0 - 0.45), pave)
		for k in 5: _box(Vector3(-6.32, 0.0, z - LONG / 2.0 + 1.0 + k * 3.7), Vector3(6.32, 0.03, z - LONG / 2.0 + 1.25 + k * 3.7), _c(city[4], shade))
		_hold("seam", look["seam"], Transform3D(Basis(), Vector3(0, -0.06, z - LONG / 2.0)))
		for s: float in [-1.0, 1.0]:
			var tip := Transform3D(Basis(Vector3.BACK, s * (0.02 + 0.05 * (i % 3))) * Basis(Vector3.RIGHT, 0.04 * sin(i * 2.0 + s)), Vector3(s * 6.3, 0.0, z)); var x := 0.0
			_rock(tip * Transform3D(Basis.from_scale(Vector3(0.22, 0.42, 0.34)), Vector3(s * 5.2, -0.15, 0)), i + int(s), city)
			for k in 2:
				var j := (i + k * 2 + int(s > 0.0)) % 4; var w: float = city[6][j]; if k == 0: x = -w - 0.1
				else: x = w + 0.1
				_home(city, j, tip * Transform3D(Basis(Vector3.UP, -s * PI / 2) * (Basis.from_scale(Vector3(minf(1.0, 4.5 / w), 1, 1))), Vector3(s * 5.2, 0, x * minf(1.0, 4.5 / w))), i + k); placed.append([s * 11.5, z + x, -s * PI / 2, 4.4, 4.0, 0.0])
		_rock(Transform3D(Basis.from_scale(Vector3(0.24, 0.5, 0.30)), Vector3(0, -1.5, z)), i, city)
	for i in 24: var a := i * TAU / 24.0; _box(PALM + Vector3(32.0 * sin(a) - 0.5, 0.0, 32.0 * cos(a) - 0.5), PALM + Vector3(32.0 * sin(a) + 0.5, 0.06, 32.0 * cos(a) + 0.5), look["seam"])
