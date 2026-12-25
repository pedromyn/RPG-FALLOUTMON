extends "res://showcase/townkit.gd"
## The home of the Restorers, a design: a white city that walks. Six round pieces of a perfect old-world town go one behind the other like a procession, more than a hundred metres up on giant legs, and arched bridges join them.
## Below are the ruins of the real old world, which they tread flat; where a foot has stood the ground is clean again. Every house is the same as its neighbour. The only colours are those of one house under glass: the general's own, as it was on the day her children left.
## It walks towards +Z. You come in through the gate at the front, by a lift of light. The square in the middle is open for a fight.

const PLATES := {                                     # middle, radius, what is on it (see res_deck.gdshader), where its legs are (degrees, 0 is the front)
	"heart": [Vector3(0, 124, -66), 66.0, 0, [34, -34, 102, -102]],
	"avenue": [Vector3(0, 118, 66), 50.0, 1, [40, -40, 112, -112]],
	"garden": [Vector3(-118, 132, -20), 44.0, 2, [-5, -80, -155]],
	"villas": [Vector3(120, 110, -20), 46.0, 3, [5, 80, 155]],
	"spires": [Vector3(-86, 150, -152), 36.0, 4, [-55, -135, 140]],
	"spires2": [Vector3(94, 138, -152), 38.0, 4, [55, 135, -140]]}
const SQUARE := Vector3(0, 124, -46)                  # open for a fight, 28 m to each side
const HOUSE := Vector3(0, 126, -108)                  # the general's
const STRIDE := 118.0
const FAT := 1.4                                      # how much thicker the legs are than their model
var white := Color(0.70, 0.70, 0.92)
var tall_grass := Color(0.46, 0.60, 0.72)
var feet := []                                        # where each one stands, and how high it is lifted

func ground(x: float, z: float) -> float:
	if Vector2(x - HOUSE.x, z - HOUSE.z).length() < 20.0: return HOUSE.y
	for k in PLATES: if Vector2(x - PLATES[k][0].x, z - PLATES[k][0].z).length() < PLATES[k][1]: return PLATES[k][0].y
	return 0.0
func _hold(key: String, mat: Material, at: Transform3D) -> void:      # what is large or far is gathered in larger cells
	var wide := 160.0 if at.origin.y < 60.0 else 48.0; var k := [key, mat, floori(at.origin.x / wide), floori(at.origin.z / wide) + (1000 if wide > 100.0 else 0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)
func _at(turn: float, x: float, y: float, z: float, size := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * size), Vector3(x, y, z))
## The same, on a plate: a is the angle and r the distance from its middle; turn 0 looks outwards.
func _on_plate(what: String, plate: String, a: float, r: float, turn := 0.0, size := 1.0, up := 0.0) -> void: _hold_all("res_" + what, _spot(plate, a, r, turn, size, up))
func _spot(plate: String, a: float, r: float, turn := 0.0, size := 1.0, up := 0.0) -> Transform3D: var c: Vector3 = PLATES[plate][0]; return _at(a + turn, c.x + r * sin(a), c.y + up, c.z + r * cos(a), size)
func _apart(a: float, b: float) -> float: return absf(angle_difference(a, b))

func _ready() -> void:
	_air()
	_load(["whitecity"])
	_looks()
	for k in PLATES: _plate(k)
	_bridges()
	_heart()
	_avenue()
	_garden()
	_villas()
	_spires()
	_below()
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D and String(m.get_meta("what")).get_slice("_", String(m.get_meta("what")).get_slice_count("_") - 1) in ["lit", "glass", "glow", "lamp", "line", "pane", "flower", "shut", "path", "lawn", "deck"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving:
		if b[1] == "turn": b[0].rotation.y = clock * b[3]
		elif b[1] == "tram": b[0].position.z = b[2].z + 8.0 * sin(clock * 0.25)
		else: b[0].position = b[2] + Vector3(0, b[3] * sin(clock * 0.5), 0)
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("res_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.05
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("c9a89c")
	env.fog_depth_begin = 320.0
	env.fog_depth_end = 1300.0
	env.fog_density = 0.85
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -52, 0)
	sun.light_color = Color("fff4e2")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 190.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var kind := {"": _c("f6f3f0", white), "trim": _c("ffffff", white), "dark": _c("565f86", white), "deck": _c("ece8e6", white), "glow": _glow("7fdcff", 1.15), "lamp": _glow("fff0c4", 1.05), "line": _c("5b86d6", white), "metal": _c("c3c9da", white, {"gloss": 0.5}), "glass": _c("86a8d8", white, {"gloss": 0.6}), "lit": _glow("ffecc0", 1.0), "leaf": _c("7fb58c", tall_grass), "flower": _c("ffffff", white), "lawn": _c("a9d3a0", tall_grass), "path": _c("f2eee8", white), "bark": _c("8d8496", white), "roof": _c("aebbd8", white), "shut": _c("cfdaf0", white), "water": _c("8fdcf0", white, {"gloss": 0.6}), "fall": _c("bdeeff", white), "pane": Looks.shader("res_glass.gdshader")}
	var worn := {"": _c("b09a92", Color(0.58, 0.46, 0.60)), "floor": _c("94807c", Color(0.56, 0.46, 0.60)), "dark": _c("4a3c48", Color(0.6, 0.5, 0.6)), "rust": _c("b0623e", Color(0.58, 0.40, 0.52))}
	var home := {"stone": "f2dfc0", "cream": "fff4de", "red": "e0584c", "wood": "a9714e", "gold": "f4bc46", "green": "4f9f66", "brick": "bb6a50", "grass": "74bd54", "dirt": "d3ab7c", "tree2": "8cc850", "tree": "5dab4a", "rope": "dcc498", "flowerc": "f78fb4", "sky": "7cc8f2"}
	for n: String in parts:
		if not n.begins_with("res_"): continue
		var bits := n.split("_"); var part := bits[-1]
		if bits[1] == "home": look[n] = _glow("ffd68a", 1.05) if part == "warm" else _c(home.get(part, "ffffff"), Color(0.80, 0.64, 0.68))
		elif bits[1] in ["ruin", "rubble"]: look[n] = worn.get(part, worn[""])
		else: look[n] = kind.get(part, kind[""])

# ---- what walks
func _slab(at: Transform3D, low: Vector3, high: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, at * Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
func _along(a: Vector3, b: Vector3, length: float, out: Vector3, thick := 1.0) -> Transform3D:      # something drawn upwards and length long, laid from a to b
	var y := (b - a) / length; var x := y.normalized().cross(out).normalized(); return Transform3D(Basis(x * thick, y, x.cross(y.normalized()) * thick), a)
func _plate(k: String) -> void:
	var c: Vector3 = PLATES[k][0]; var r: float = PLATES[k][1]; var s := r / 50.0; var legs: Array = PLATES[k][3]; var paving := Looks.shader("res_deck.gdshader", {"middle": Vector4(c.x, c.y, c.z, r), "kind": PLATES[k][2]})
	for n: String in parts: if n.begins_with("res_deck"): _hold(n, paving if n == "res_deck_deck" else look[n], _at(0, c.x, c.y, c.z, s))
	for i in legs.size():                                 # some stand, some swing forward: [how high the foot is, how far ahead]
		var a := deg_to_rad(legs[i]); var out := Vector3(sin(a), 0, cos(a)); var step: Array = [[0.0, -26.0], [40.0, 24.0], [0.0, 20.0], [16.0, -14.0], [0.0, 4.0]][(i * 2 + PLATES.keys().find(k)) % 5]; var lift: float = step[0]
		var hip := c + out * (r + 1.5) + Vector3(0, -4.5, 0); var stand := c + out * (r * 1.25 + 26.0) + Vector3(0, 0, step[1]); stand.y = lift
		var knee := c + out * (r + 22.0) + Vector3(0, 30.0 + lift * 0.3, step[1] * 0.35 + lift * 0.25); var ankle := stand + Basis(Vector3.RIGHT, 0.010 * lift) * Vector3(0, 20.0 * FAT, 0)
		_hold_all("res_thigh", _along(hip, knee, 60.0, out, FAT)); _hold_all("res_shin", _along(knee, ankle, 132.0, out, FAT)); _hold_all("res_foot", Transform3D(Basis(Vector3.RIGHT, 0.010 * lift) * Basis(Vector3.UP, a) * Basis.from_scale(Vector3.ONE * FAT), stand)); feet.append([stand, lift])
## An arched bridge between two plates.
func _bridges() -> void:
	for pair in [["avenue", "heart"], ["garden", "heart"], ["villas", "heart"], ["spires", "heart"], ["spires2", "heart"]]:
		var a: Vector3 = PLATES[pair[0]][0]; var b: Vector3 = PLATES[pair[1]][0]; var way := Vector3(b.x - a.x, 0, b.z - a.z).normalized(); var p: Vector3 = a + way * (PLATES[pair[0]][1] - 1.0); var q: Vector3 = b - way * (PLATES[pair[1]][1] - 1.0); var n := 18; var line := []
		for i in n + 1: var t := float(i) / n; line.append(p.lerp(q, smoothstep(0.0, 1.0, t)) + Vector3(0, 2.6 * sin(t * PI), 0))
		for i in n:
			var u: Vector3 = line[i]; var v: Vector3 = line[i + 1]; var l := u.distance_to(v); var at := Transform3D(Basis.looking_at(v - u, Vector3.UP), (u + v) / 2.0); var hang := 0.8 + 5.0 * pow(absf(float(i) + 0.5 - n / 2.0) / (n / 2.0), 2.2)
			_slab(at, Vector3(-4.2, -0.5, -l / 2 - 0.03), Vector3(4.2, 0.06, l / 2 + 0.03), look["res_house_a_path"] if look.has("res_house_a_path") else look["res_villa_path"]); _slab(at, Vector3(-3.6, -hang, -l / 2 - 0.03), Vector3(3.6, -0.5, l / 2 + 0.03), look["res_deck"])
			for s: float in [-1.0, 1.0]: _slab(at, Vector3(s * 4.2 - 0.25, -0.7, -l / 2 - 0.04), Vector3(s * 4.2 + 0.25, 1.1, l / 2 + 0.04), look["res_house_a_trim"]); _slab(at, Vector3(s * 4.48 - 0.05, -0.35, -l / 2), Vector3(s * 4.48 + 0.05, -0.15, l / 2), look["res_deck_glow"])
			if i % 6 == 3: for s: float in [-1.0, 1.0]: _hold_all("res_lamp", Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), (u + v) / 2.0) * _at(0, s * 3.6, 0, 0))

# ---- what is on it
const DOORS := [0.0, -1.202, 1.202, -2.365, 2.319]    # where the heart's bridges leave
func _heart() -> void:
	var c: Vector3 = PLATES["heart"][0]
	for i in 26:                                          # the colonnade round the square
		var a := i * TAU / 26.0; var p := SQUARE + Vector3(32.8 * sin(a), 0, 32.8 * cos(a)); var skip := _apart(a, PI) < 0.32
		for d: float in DOORS: skip = skip or _apart(atan2(p.x - c.x, p.z - c.z), d) < 0.13 and p.distance_to(c) > 20.0
		if not skip: _hold_all("res_arcade", _at(a + PI, p.x, p.y, p.z))
	for i in 40:                                          # houses with their backs to the edge
		var a := i * TAU / 40.0; var skip := _apart(a, PI) < 0.62 or _apart(a, 0.0) < 0.5
		for d: float in DOORS: skip = skip or _apart(a, d) < 0.17
		if not skip: _on_plate("house_b" if i % 2 else "house_a", "heart", a, 56.5, PI)
	# the terrace, and the house as it was
	for k in 3: var m := MeshInstance3D.new(); m.mesh = CylinderMesh.new(); m.mesh.top_radius = 23.0 - k * 1.2; m.mesh.bottom_radius = m.mesh.top_radius; m.mesh.height = 0.66; m.mesh.radial_segments = 48; m.position = Vector3(HOUSE.x, c.y + 0.33 + k * 0.66, HOUSE.z); m.material_override = look["res_house_a_trim"]; add_child(m)
	_hold_all("res_home", _at(0, HOUSE.x, HOUSE.y, HOUSE.z)); _hold_all("res_dome", _at(0, HOUSE.x, HOUSE.y, HOUSE.z))
	for s: float in [-1.0, 1.0]: for k in 3: _hold_all("res_topiary_b", _at(0, s * (7.0 + k * 5.0), c.y, HOUSE.z + 25.0 - k * 1.5)); _hold_all("res_lamp", _at(0, s * 4.0, c.y, HOUSE.z + 26.0 - k * 0.1)) if k == 0 else null
	var ring := Node3D.new(); ring.position = c + Vector3(0, 92, 0); ring.rotation = Vector3(0.10, 0, 0.05); add_child(ring); var spin := Node3D.new(); ring.add_child(spin); moving.append([spin, "turn", Vector3.ZERO, 0.02]); put("res_halo", Vector3.ZERO, 0.0, 0.92, {}, spin)
func _avenue() -> void:
	var c: Vector3 = PLATES["avenue"][0]
	for s: float in [-1.0, 1.0]:
		for i in 10:
			var z := c.z - 38.7 + i * 8.6
			if Vector2(19.0, z - c.z).length() < 44.0: _hold_all("res_house_b" if i % 2 else "res_house_a", _at(-s * PI / 2, s * 14.6, c.y, z))
			if Vector2(31.0, z - c.z).length() < 42.0: _hold_all("res_house_a" if i % 2 else "res_house_c", _at(s * PI / 2, s * 25.0, c.y, z))
			if i < 9: _hold_all("res_lamp" if i % 2 else "res_topiary_a", _at(0, s * 7.3, c.y, z + 4.3, 1.0 if i % 2 else 0.72))
			if i % 3 == 1: _hold_all("res_bench", _at(-s * PI / 2, s * 7.6, c.y, z + 1.6))
	for i in 46: var a := i * TAU / 46.0; if absf(sin(a) * 47.5) > 9.0: _on_plate("hedge", "avenue", a, 47.6, 0.0, 1.3)
	_hold_all("res_gate", _at(0, 0, c.y, c.z + 47.0))
	var node := Node3D.new(); node.position = c + Vector3(2.2, 0.12, -36); add_child(node); moving.append([node, "tram", node.position, 0.0]); put("res_tram", Vector3.ZERO, 0.0, 1.0, {}, node)
	var two := Node3D.new(); two.position = c + Vector3(-2.2, 0.12, 14); add_child(two); moving.append([two, "tram", two.position, 0.0]); put("res_tram", Vector3.ZERO, PI, 1.0, {}, two)
	for k in 2:                                           # the lift: a beam of light before the gate, and the step that rises in it
		var m := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = 5.0 + 1.2 * k; q.bottom_radius = 7.0 + 3.0 * k; q.height = c.y; q.radial_segments = 32; q.cap_top = false; q.cap_bottom = false; m.mesh = q; m.position = Vector3(0, c.y / 2.0, c.z + 60.0); m.material_override = Looks.shader("res_beam.gdshader", {"power": [0.42, 0.18][k]}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	_slab(_at(0, 0, c.y, c.z + 55.0), Vector3(-4.5, -0.6, -6), Vector3(4.5, 0.0, 10), look["res_house_a_trim"])
func _garden() -> void:
	_hold_all("res_fountain", _spot("garden", 0, 0, 0, 1.5))
	for ring in [[15.0, 22, 4], [24.0, 34, 4], [39.5, 58, 5]]:
		for i in ring[1]:
			var a: float = (i + 0.5) * TAU / ring[1]; var way: float = absf(fposmod(a + 0.4 + PI / 4.0, PI / 2.0) - PI / 4.0) * ring[0]
			if way > 3.4: _on_plate("hedge", "garden", a, ring[0], 0.0, 1.08)
	for i in 4:
		var a := i * PI / 2.0 - 0.4
		_on_plate("topiary_c", "garden", a, 24.0, 0.0, 1.25)
		for s: float in [-1.0, 1.0]: _on_plate("lamp", "garden", a + s * 0.19, 19.5); _on_plate("bench", "garden", a + s * 0.42, 13.0, PI)
		for k in 3: _on_plate("topiary_b" if k == 1 else "topiary_a", "garden", a + PI / 4.0 + (k - 1) * 0.42, 31.5, 0.0, 1.2 if k == 1 else 1.0)
func _villas() -> void:
	for i in 14: if _apart(i * TAU / 14.0, -1.9417) > 0.2: _on_plate("villa", "villas", i * TAU / 14.0, 36.0, PI)
	for i in 3: _on_plate("villa", "villas", i * TAU / 3.0 + 0.4, 9.6)
	for i in 14: if _apart((i + 0.5) * TAU / 14.0, -1.9417) > 0.2: _on_plate("lamp", "villas", (i + 0.5) * TAU / 14.0, 25.2)
func _spires() -> void:
	for k in ["spires", "spires2"]:
		var b: Vector3 = PLATES["heart"][0] - PLATES[k][0]; var to := atan2(b.x, b.z)
		_on_plate("spire_c", k, to + PI, 6.0, PI, 1.12 if k == "spires" else 0.96)
		for i in 5: var a := to + PI + (i - 2) * 0.86; _on_plate("spire_a" if i % 2 else "spire_b", k, a, 25.0, PI, 0.95 if i % 2 else 1.05)
		for i in 34: var a := i * TAU / 34.0; if _apart(a, to) > 0.22: _on_plate("hedge", k, a, PLATES[k][1] - 2.6, 0.0, 1.4)
		for s: float in [-1.0, 1.0]: _on_plate("topiary_b", k, to + s * 0.5, 20.0, 0.0, 1.1); _on_plate("lamp", k, to + s * 0.24, 24.0)

# ---- what it treads on
func _h(i: int, k: int) -> float: return fposmod(sin(i * 127.1 + k * 311.7) * 43758.5453, 1.0)
func _below() -> void:
	var sand := MeshInstance3D.new(); sand.mesh = PlaneMesh.new(); sand.mesh.size = Vector2(7000, 7000); sand.position = Vector3(0, -0.1, 0); sand.material_override = Looks.shader("res_waste.gdshader"); add_child(sand)
	var clean := []
	for f in feet:
		var p: Vector3 = f[0]
		if f[1] < 1.0: for k in 3: _hold_all("res_rubble", _at(k * 2.1 + p.x, p.x + 12.0 * sin(k * 2.1), -0.4, p.z + 12.0 * cos(k * 2.1), 0.7 + 0.2 * k))
		for k in 7:
			var q := Vector3(p.x + 3.0 * sin(k * 3.0 + p.x), 0, p.z - STRIDE * (k + 1) + 6.0 * sin(k * 1.7 + p.z)); if clean.any(func(o: Vector3) -> bool: return o.distance_to(q) < 38.0): continue
			clean.append(q); _hold_all("res_patch", _at(k * 1.3 + p.x, q.x, 0.1, q.z, 1.7))
	var kinds := ["ruin_a", "ruin_b", "ruin_c", "ruin_b"]; var n := 0
	for gx in range(-13, 14):                             # the old streets, still in rows
		for gz in range(-20, 17):
			n += 1; var x := gx * 38.0 + 8.0 * (_h(n, 1) - 0.5); var z := gz * 40.0 + 10.0 * (_h(n, 2) - 0.5); var free := _h(n, 3) > 0.22
			for q: Vector3 in clean: free = free and Vector2(q.x - x, q.z - z).length() > 34.0
			for f in feet: free = free and Vector2(f[0].x - x, f[0].z - z).length() > 34.0
			if absf(x) < 30.0 and z > 60.0: free = false      # the way to the lift
			var trod := absf(x) < 190.0 and z < 40.0 and _h(n, 4) > 0.35      # the city has been here
			if free: _hold_all("res_rubble" if trod else "res_" + kinds[int(_h(n, 5) * 4.0)], _at(roundf(_h(n, 6) * 4.0) * PI / 2 + 0.2 * (_h(n, 7) - 0.5), x, 0, z, 0.95 + 0.35 * _h(n, 8)))
