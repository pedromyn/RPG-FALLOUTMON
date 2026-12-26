extends "res://showcase/townkit.gd"
## The home of the Ascendants, a design: a city of grey steel that climbs. Its districts hang in the air on shells of armour, one above the other, in a spiral round nothing but a shaft of light: whoever is stronger lives higher.
## Below lies a harbour on a sea of liquid metal, with one street between stacked houses. Towers stand on the districts and hang from them; some districts have tipped over, and there the walls are the ground (as in Hong Kong).
## All of it is linked by roads in the air (`roads`: the feet of whoever walks there are at these heights). On the highest plate, inside a ring of horns, the champion waits. You come through the jaw of the gate from +Z.

const DECK := 3.0                                     # the height of the street and the square
const SQUARE := Vector3(0, DECK, -22)                 # open, for a fight, 27 m to each side
const SHAFT := Vector3(0, 0, -178)
const GROWN := 1.3                                    # how much larger the districts are than their model
const TOP := 11                                       # the champion's plate
var shade := Color(0.60, 0.61, 0.70)
var plates := []                                      # each: where it is, how it lies, its size
var roads := []

func ground(x: float, z: float) -> float: return DECK if absf(x) < 34.0 and z > 6.0 and z < 160.0 or Vector2(x - SQUARE.x, z - SQUARE.z).length() < 30.0 else -4.0
func _hold(key: String, mat: Material, at: Transform3D) -> void:      # what hangs far away is gathered in larger cells
	var wide := 90.0 if at.origin.y > 14.0 and at.origin.z < 0.0 else CELL; var k := [key, mat, floori(at.origin.x / wide), floori(at.origin.z / wide) + (1000 if wide > CELL else 0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)

func _ready() -> void:
	_air()
	_load(["steelcity", "props", "things", "railtown"])
	_looks()
	_districts()
	_harbour()
	_street()
	_far()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["lit", "glass", "trim", "seam", "holo", "rail", "glow", "core", "deck"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sea := MeshInstance3D.new(); sea.mesh = PlaneMesh.new(); sea.mesh.size = Vector2(7000, 7000); sea.position = Vector3(0, 0, -200); sea.material_override = Looks.shader("asc_sea.gdshader", {"shaft": Vector2(SHAFT.x, SHAFT.z)}); add_child(sea)

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving:
		if b[1] == "climb": b[0].position.y = b[2] + fposmod(b[3] + clock * b[4], b[5]); b[0].rotation = Vector3(b[3] * 0.3, clock * 0.2 + b[3], b[3])
		else: b[0].position = b[2] + Vector3(0, 0.8 * sin(clock * 0.6 + b[3]), 0)
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("asc_sky.gdshader", {"hole": Vector3(SHAFT.x, 420, SHAFT.z)})
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("7c818e")
	env.fog_depth_begin = 150.0
	env.fog_depth_end = 900.0
	env.fog_density = 0.72
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color("f4f4fa")
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _steel(tint: String, rooms := 0.0) -> Material:
	if not mixed.has([tint, rooms, 0]): mixed[[tint, rooms, 0]] = Looks.shader("asc_steel.gdshader", {"tint": Color(tint), "rooms": rooms})
	return mixed[[tint, rooms, 0]]
func _looks() -> void:
	var kind := {"": _steel("a9adb6"), "wall2": _steel("7e828d"), "trim": _steel("d3d6dc"), "plum": _steel("8a4a62"), "dark": _c("2b2c36", shade), "deck": Looks.shader("asc_deck.gdshader"), "seam": _glow("ff2a3c", 1.25), "core": _glow("ff4a44", 1.35), "lit": _glow("ffdca8", 1.0), "glass": _c("474c5a", shade, {"gloss": 0.6}), "rail": _c("5c606c", shade), "bone": _c("e6dcc6", Color(0.72, 0.62, 0.68)), "glow": _glow("fff0e4", 1.4), "holo": Looks.shader("asc_holo.gdshader")}
	for n: String in parts:
		for k: String in ["plate_a", "plate_b", "claw_a", "claw_b", "drums_a", "drums_b", "twist_a", "twist_b", "pods_a", "pods_b", "slabs_a", "house_a", "house_b", "house_c", "house_d", "gate", "horn", "lamp", "lift", "ship", "holo_a", "holo_b", "shard"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = _steel(["a9adb6", "7e828d"][int(part == "wall2")], 0.62) if part in ["", "wall2"] and k.get_slice("_", 0) in ["claw", "drums", "twist", "slabs"] else kind[part]
	look.merge({"sign": kind["wall2"], "sign_paw": _glow("ffb856", 1.2), "post": kind["wall2"], "beam": kind["wall2"], "crate": _c("6c7080", shade), "barrel": _c("8a3a4c", shade), "hoops": kind["trim"]}, true)

# ---- what hangs in the air
func _slab(at: Transform3D, low: Vector3, high: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, at * Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
func _at(turn: float, x: float, y: float, z: float, size := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * size), Vector3(x, y, z))
## A district: towers round a way through it, and others that hang from its belly. gate: which way the road leaves, as an angle.
func _district(at: Transform3D, big: bool, i: int, bare := false) -> void:
	_hold_all("plate_a" if big else "plate_b", at); var r := 30.0 if big else 22.0
	if bare: return
	var tall := ["claw_a", "pods_a", "drums_a", "twist_a", "slabs_a", "claw_b", "pods_b", "drums_b", "twist_b"]
	for k in (6 if big else 4):
		var n := 6 if big else 4; var a := (k + 0.5) * TAU / n + 0.12 * sin(i * 2.0 + k); var q := r * 0.60; var size: float = [0.62, 0.50, 0.56, 0.66, 0.48, 0.58][(k * 5 + i) % 6] * (1.0 if big else 0.86)
		_hold_all(tall[(i * 4 + k * 2) % 9], at * _at(a + PI, q * sin(a), 0, q * cos(a), size))
	for k in (7 if big else 5):                           # small ones between them
		var a := k * TAU / (7 if big else 5) + i; var q := r * 0.82; _hold_all("house_" + "abcd"[(k + i) % 4], at * _at(a + PI, q * sin(a), 0, q * cos(a), 0.86))
	for k in (4 if big else 3):                           # and those that hang
		var a := k * TAU / (4 if big else 3) + i * 0.7; var q := r * 0.42; _hold_all(tall[(i * 2 + k * 5) % 9], at * Transform3D(Basis(Vector3.RIGHT, PI), Vector3(q * sin(a), -r * 0.22, q * cos(a))) * _at(a, 0, 0, 0, 0.42 + 0.10 * sin(k * 2.0 + i)))
func _districts() -> void:
	for i in TOP + 1:
		var a := 0.85 + i * 0.74; var r := 122.0 - 1.5 * i + 9.0 * sin(i * 1.9); var y := 24.0 + i * 15.0; var big := i % 3 != 1; var at := Vector3(SHAFT.x + r * sin(a), y, SHAFT.z + r * cos(a))
		if i == TOP: at = SHAFT + Vector3(0, y + 22.0, 58); big = true
		plates.append([at, big]); _district(_at(i * 0.4, at.x, at.y, at.z, 1.0 if i == TOP else GROWN), big, i, i == TOP)
	var top: Vector3 = plates[TOP][0]                      # the champion's plate: horns that close over it
	for k in 10: var a := (k + 0.5) * TAU / 10.0; _hold_all("horn", _at(a, top.x + 28.4 * sin(a), top.y, top.z + 28.4 * cos(a), 0.62))
	var disc := MeshInstance3D.new(); disc.mesh = CylinderMesh.new(); disc.mesh.top_radius = 25.0; disc.mesh.bottom_radius = 25.0; disc.mesh.height = 0.3; disc.position = top + Vector3(0, 0.05, 0); disc.material_override = Looks.shader("asc_deck.gdshader", {"mark": Vector4(top.x, top.z, 25.0, 1.0)}); add_child(disc)
	# districts that have tipped over: their towers grow sideways, and a road leads on along the wall
	for t in [[Vector3(-196, 118, -150), Vector3(0, 0, -1.25), 3], [Vector3(190, 176, -190), Vector3(0.35, 0, 1.45), 5], [Vector3(-150, 236, -250), Vector3(0.9, 0.2, -0.6), 7], [Vector3(168, 62, -96), Vector3(-0.35, 0.3, 0.75), 2]]: _district(Transform3D(Basis.from_euler(t[1]) * Basis.from_scale(Vector3.ONE * 1.15), t[0]), t[2] % 2 == 1, t[2])
	var first: Vector3 = plates[0][0]; var from := SQUARE + Vector3(27.5, 0, -8); roads.append([from, from + Vector3(12, 1.5, -8), first + Vector3(-42, -5, 34), first + Vector3(-27, 0.2, 27)])
	for i in TOP:
		var p: Vector3 = plates[i][0]; var q: Vector3 = plates[i + 1][0]; var way := Vector3(q.x - p.x, 0, q.z - p.z).normalized(); var a := p + way * (29.0 if plates[i][1] else 21.0) * GROWN + Vector3(0, 0.2, 0); var b := q - way * (29.0 if plates[i + 1][1] else 21.0) * (GROWN if i + 1 < TOP else 1.0) + Vector3(0, 0.2, 0); var out := Vector3((a.x + b.x) / 2.0 - SHAFT.x, 0, (a.z + b.z) / 2.0 - SHAFT.z).normalized()
		roads.append([a, a.lerp(b, 0.33) + out * 9.0, a.lerp(b, 0.67) + out * 9.0, b])
	for road in roads: _road(road)
	_shaft()
	for s in [[-70, 92, -60, 0.7, 1.0], [84, 120, -84, -0.9, 1.3], [40, 46, 34, 2.4, 0.9], [-120, 190, -120, 1.9, 1.6], [130, 230, -150, -2.2, 1.5], [-46, 34, 66, -2.7, 0.8], [6, 150, -90, 1.2, 1.1], [-170, 60, -60, 0.9, 1.4]]:
		var node := Node3D.new(); node.position = Vector3(s[0], s[1], s[2]); node.rotation.y = s[3]; add_child(node); moving.append([node, "float", node.position, s[0]]); put("ship", Vector3.ZERO, 0.0, s[4], {}, node)
## A road of plates that hang in the air one behind the other, edged with light.
func _road(road: Array) -> void:
	var line := []
	for k in road.size() - 1:
		var n := maxi(3, roundi((road[k] as Vector3).distance_to(road[k + 1]) / 2.6))
		for i in n: line.append((road[k] as Vector3).cubic_interpolate(road[k + 1], road[maxi(k - 1, 0)], road[mini(k + 2, road.size() - 1)], float(i) / n))
	line.append(road[-1])
	for i in line.size():
		var way: Vector3 = line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]; way.y = 0; var at := Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), line[i])
		_slab(at, Vector3(-2.8, -0.5, -1.25), Vector3(2.8, 0, 1.25), look["house_a_wall2"]); _slab(at, Vector3(-2.0, -1.2, -0.9), Vector3(2.0, -0.5, 0.9), look["house_a_dark"])
		for s: float in [-1.0, 1.0]: _slab(at, Vector3(s * 2.75 - 0.2, -0.6, -1.27), Vector3(s * 2.75 + 0.2, 0.22, 1.27), look["house_a_trim"]); _slab(at, Vector3(s * 2.98 - 0.05, -0.35, -1.0), Vector3(s * 2.98 + 0.05, -0.1, 1.0), look["house_a_seam"])
		if i % 7 == 3: _hold_all("lamp", at * _at(PI / 2, -2.7, 0, 0, 0.8)); _hold_all("lamp", at * _at(-PI / 2, 2.7, 0, 0, 0.8))
func _shaft() -> void:
	for k in 2:
		var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = [16.0, 34.0][k]; c.bottom_radius = [6.0, 12.0][k]; c.height = 460.0; c.radial_segments = 32; c.cap_top = false; c.cap_bottom = false; m.mesh = c; m.position = SHAFT + Vector3(0, 230, 0); m.material_override = Looks.shader("asc_shaft.gdshader", {"power": [0.30, 0.10][k]}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	for i in 34:                                          # scrap and lifts that climb in it
		var node := Node3D.new(); var a := i * 2.4; var r := 11.0 + 9.0 * absf(sin(i * 1.7)); node.position = SHAFT + Vector3(r * sin(a), 0, r * cos(a)); add_child(node); moving.append([node, "climb", 6.0, i * 37.0, 3.0 + i % 3, 300.0]); put("shard" if i % 3 else "lift", Vector3.ZERO, 0.0, 1.5 + 0.5 * (i % 4) if i % 3 else 1.6, {}, node)

# ---- the harbour and its street
func _harbour() -> void:
	var steel: Material = look["house_a_wall2"]; var trim: Material = look["house_a_trim"]; var seam: Material = look["house_a_seam"]
	_box(Vector3(-34, -4, 6), Vector3(34, DECK, 160), look["plate_a_deck"]); _box(Vector3(-35, -4, 6), Vector3(-34, DECK + 0.5, 160), trim); _box(Vector3(34, -4, 6), Vector3(35, DECK + 0.5, 160), trim)
	for s: float in [-1.0, 1.0]: _box(Vector3(s * 35.1 - 0.1, DECK - 1.2, 6), Vector3(s * 35.1 + 0.1, DECK - 0.8, 160), seam); _box(Vector3(s * 6.9 - 0.09, DECK, 12), Vector3(s * 6.9 + 0.09, DECK + 0.05, 158), seam)
	var at := Transform3D(Basis.from_scale(Vector3(1.10, 0.5, 1.10)), SQUARE); _hold_all("plate_a", at)
	var disc := MeshInstance3D.new(); disc.mesh = CylinderMesh.new(); disc.mesh.top_radius = 30.0; disc.mesh.bottom_radius = 30.0; disc.mesh.height = 0.2; disc.mesh.radial_segments = 10; disc.position = SQUARE + Vector3(0, -0.04, 0); disc.material_override = Looks.shader("asc_deck.gdshader", {"mark": Vector4(SQUARE.x, SQUARE.z, 30.0, 1.0)}); add_child(disc)
	for k in 9: var a := PI + (k - 4) * 0.50; if absf(a - PI) > 0.2 and absf(k - 2.0) > 0.5: _hold_all("horn", _at(a, SQUARE.x + 31.5 * sin(a), SQUARE.y, SQUARE.z + 31.5 * cos(a), 0.36))
	_box(Vector3(-8, 0.4, 160), Vector3(8, DECK, 340), look["plate_a_deck"])
	for s: float in [-1.0, 1.0]:                          # the long pier
		_box(Vector3(s * 8.4 - 0.5, 0.0, 160), Vector3(s * 8.4 + 0.5, DECK + 0.5, 340), trim); _box(Vector3(s * 7.4 - 0.09, DECK, 160), Vector3(s * 7.4 + 0.09, DECK + 0.05, 340), seam)
		for i in 12: put("lamp", Vector3(s * 7.6, DECK, 168.0 + i * 14.0), -s * PI / 2)
	put("gate", Vector3(0, DECK, 12)); put("gate", Vector3(0, DECK, 150), 0.0, 0.86)
	for s: float in [-1.0, 1.0]:                          # towers that stand in the sea on both sides
		for i in 9:
			var x := s * (54.0 + 24.0 * (i % 3) + 5.0 * sin(i * 2.0)); var z := 130.0 - i * 16.0; put(["pods_b", "claw_a", "drums_a", "slabs_a", "pods_a", "twist_a", "claw_b"][(i * 2 + int(s > 0.0) * 3) % 7], Vector3(x, 1.0, z), -s * PI / 2, 0.62 + 0.10 * (i % 3)); _box(Vector3(x - 8, -3, z - 8), Vector3(x + 8, 1.0, z + 8), steel); _box(Vector3(x - 8.1, 0.2, z - 8.1), Vector3(x + 8.1, 0.5, z + 8.1), seam)
			if i % 2 == 0: _road([Vector3(s * 35.0, DECK, z + 4), Vector3(s * 40.0, DECK - 0.4, z + 3), Vector3(x - s * 8.0, 1.1, z)])
func _street() -> void:
	var wide := {"house_a": 5.4, "house_b": 6.6, "house_c": 4.5, "house_d": 6.0}
	for s: float in [-1.0, 1.0]:
		for row in 2:
			var z := 140.0 - row * 4.0; var n := row * 2 + int(s > 0.0)
			while z > 26.0:
				n += 1; var kind: String = "house_" + "bacdbca"[(n * 3 + row) % 7]; var w: float = wide[kind]; z -= w; var x: float = s * [13.6, 26.4][row]; put(kind, Vector3(x, DECK, z), -s * PI / 2, 1.0 if row == 0 else 1.25, {}, null, [], Vector3(1, 1, 1)); placed.append([x, z, -s * PI / 2, w, 4.8, DECK])
				if row == 0:
					if n % 2: put("holo_a", Vector3(s * 8.4, DECK + 5.8, z + w * 0.7), 0.0, 1.1); _beam(Vector3(s * 8.4, DECK + 12.6, z + w * 0.7), Vector3(s * 10.6, DECK + 12.6, z + w * 0.7), 0.16, "5c606c")
					else: put("holo_b", Vector3(s * 9.3, DECK + 5.2, z), -s * PI / 2, 0.95)
				z -= w * (1.0 if row == 0 else 1.25) + (0.4 if n % 3 else 3.4)
		for i in 9: put("lamp", Vector3(s * 7.4, DECK, 136.0 - i * 13.5), -s * PI / 2, 1.0)
		for i in 4: _light(Vector3(s * 6.6, DECK + 6.0, 122.5 - i * 27.0), 15.0, 0.6, "ffe0cc")
	for i in 6:                                           # over the street: bridges and cables
		var z := 128.0 - i * 19.0; var y := DECK + 13.0 + 3.4 * (i % 3)
		if i % 2: _box(Vector3(-10.5, y, z - 1.6), Vector3(10.5, y + 0.5, z + 1.6), look["house_a"]); _box(Vector3(-10.5, y + 0.5, z - 1.7), Vector3(10.5, y + 1.6, z - 1.5), look["house_a_trim"]); _box(Vector3(-10.5, y + 0.5, z + 1.5), Vector3(10.5, y + 1.6, z + 1.7), look["house_a_trim"]); _box(Vector3(-10.5, y - 0.15, z + 1.2), Vector3(10.5, y, z + 1.5), look["house_a_seam"]); put("holo_b", Vector3(0, y - 2.6, z + 1.9), 0.0, 1.0)
		else: for k in 3: _beam(Vector3(-10, y + k, z + k), Vector3(10, y + 2.0 - k * 1.4, z - 2.0 + k), 0.07, "3c3e4a")
	put("sign", Vector3(-19.4, DECK + 3.2, 3.0), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-19.4, DECK, 2.4))      # here monsters are exchanged
	for c in [["crate", -8.6, 96.0, 0.3], ["crate", 8.7, 58.0, 0.8], ["barrel", 8.4, 109.0, 0.0], ["hoops", 8.4, 109.0, 0.0], ["crate", -8.5, 40.0, 0.6], ["barrel", -8.9, 66.0, 0.0], ["hoops", -8.9, 66.0, 0.0]]: _on(c[0], c[1], c[2], c[3], 1.2)

## The rest of the city, which goes on until the haze takes it.
func _far() -> void:
	var tall := ["claw_a", "drums_a", "slabs_a", "twist_a", "claw_b", "drums_b"]
	for i in 46:
		var a := i * 2.399; var r := 270.0 + 9.0 * i; var x := SHAFT.x + r * sin(a); var z := SHAFT.z + r * cos(a)
		if z > 60.0 and absf(x) < 150.0: continue
		put(tall[i % 6], Vector3(x, 0, z), a + PI, 1.5 + 0.35 * (i * 7 % 5))
		if i % 4 == 0: _hold_all("plate_a", _at(a, x * 0.94, 90.0 + 26.0 * (i % 5), z, 1.4)); for k in 3: _hold_all(tall[(i + k) % 6], _at(a + k * 2.1, x * 0.94 + 20.0 * sin(k * 2.1), 90.0 + 26.0 * (i % 5), z + 20.0 * cos(k * 2.1), 1.0))
