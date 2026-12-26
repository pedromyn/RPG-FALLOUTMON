extends "res://showcase/townkit.gd"
## The home of the Concord, a design: an academy of magic on islands that float above a sea of clouds, before a halo as high as a mountain that broke long ago.
## You land at the gate (+Z) in a boat folded from a page. The court in the middle is open for a fight. A bridge of books leads to the library, whose roof is a book too; students sleep under wizards' hats, and share the meadow with the monsters. One island hangs upside down.
## The founder is hidden until Act 4: nothing here shows them.

const ISLES := {                                      # middle, radius, shape, kind of ground (see con_deck.gdshader), how far it is paved
	"court": [Vector3(0, 100, 0), 46.0, "isle_a", 0, 31.0],
	"gate": [Vector3(0, 88, 94), 24.0, "isle_c", 1, 13.0],
	"library": [Vector3(0, 114, -114), 44.0, "isle_b", 1, 30.0],
	"towers": [Vector3(-104, 112, -34), 30.0, "isle_c", 1, 10.0],
	"dorms": [Vector3(-84, 95, 62), 32.0, "isle_c", 1, 8.0],
	"meadow": [Vector3(106, 94, -8), 42.0, "isle_b", 2, 0.0],
	"choir": [Vector3(92, 126, -112), 28.0, "isle_c", 1, 22.0],
	"observatory": [Vector3(-88, 140, -132), 24.0, "isle_c", 1, 13.0]}
const COURT := Vector3(0, 100, 0)                     # open for a fight, 28 m to each side
const TURNED := Vector3(30, 214, -46)                 # the island that hangs upside down
const POND := Vector3(116, 94, 12)
const SUN := Vector3(0.62, 0.52, 0.58)
var pale := Color(0.72, 0.62, 0.86)
var turf := Color(0.50, 0.54, 0.76)

func ground(x: float, z: float) -> float:
	for k in ISLES: if Vector2(x - ISLES[k][0].x, z - ISLES[k][0].z).length() < ISLES[k][1]: return ISLES[k][0].y
	return 40.0
func _hold(key: String, mat: Material, at: Transform3D) -> void:
	var k := [key, mat, floori(at.origin.x / 48.0), floori(at.origin.z / 48.0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)
func _at(turn: float, p: Vector3, size := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3.ONE * size), p)
## On an island: a is the angle and r the distance from its middle; turn 0 looks outwards.
func _on_isle(what: String, isle: String, a: float, r: float, turn := 0.0, size := 1.0) -> void: _hold_all("con_" + what, _at(a + turn, ISLES[isle][0] + Vector3(r * sin(a), 0, r * cos(a)), size))
func _apart(a: float, b: float) -> float: return absf(angle_difference(a, b))
func _toward(a: String, b: String) -> float: var d: Vector3 = ISLES[b][0] - ISLES[a][0]; return atan2(d.x, d.z)
func _free(isle: String, a: float, r: float, gap := 5.0) -> bool:      # no path runs there
	for w: float in doors[isle]: if _apart(a, w) < PI / 2 and absf(sin(angle_difference(a, w))) * r < gap: return false
	return true
func _h(i: int, k: int) -> float: return fposmod(sin(i * 127.1 + k * 311.7) * 43758.5453, 1.0)

const BRIDGES := [["gate", "court", "stone"], ["court", "library", "books"], ["court", "towers", "stone"], ["court", "dorms", "stone"], ["court", "meadow", "stone"], ["meadow", "choir", "steps"], ["library", "choir", "stone"], ["library", "observatory", "stone"], ["towers", "observatory", "steps"]]
var doors := {}

func _ready() -> void:
	_air()
	_load(["academy"])
	_looks()
	for k in ISLES: doors[k] = []
	for b in BRIDGES: doors[b[0]].append(_toward(b[0], b[1])); doors[b[1]].append(_toward(b[1], b[0]))
	for k in ISLES: _isle(k)
	for b in BRIDGES: _bridge(b[0], b[1], b[2])
	_court()
	_gate()
	_library()
	_towers()
	_dorms()
	_meadow()
	_choir()
	_observatory()
	_turned()
	_clouds()
	_flocks()
	_draw_herd()
	for m in get_children():
		if m is MultiMeshInstance3D:
			var what := String(m.get_meta("what")); var part := what.get_slice("_", what.get_slice_count("_") - 1)
			if what.begins_with("con_cloud") or what.begins_with("con_halo") or part in ["lit", "glass", "glow", "line", "deck", "crystal", "gem", "water"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving:
		if b[1] == "turn": b[0].rotation.y = b[2] + clock * b[3]
		elif b[1] == "flap": b[0].position.y = b[2] + b[3] * sin(clock * 1.3 + b[2]); b[0].rotation.z = 0.35 * sin(clock * 2.1 + b[2])
		elif b[1] == "sail": b[0].position = b[2] + Vector3(6.0 * sin(clock * 0.1 + b[3]), 1.0 * sin(clock * 0.5 + b[3]), 6.0 * cos(clock * 0.1 + b[3])); b[0].rotation.z = 0.06 * sin(clock * 0.6 + b[3])
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("con_sky.gdshader", {"sun": Vector3(0.62, 0.22, 0.58)})
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.05
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("e9bccb")
	env.fog_depth_begin = 150.0
	env.fog_depth_end = 900.0
	env.fog_density = 0.55
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.look_at_from_position(SUN, Vector3.ZERO)
	sun.light_color = Color("fff0d4")
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 180.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var kind := {"": _c("fdf1e2", pale), "stone": _c("d9cbe0", pale), "gold": _c("f2b84c", Color(0.72, 0.46, 0.52), {"gloss": 0.6}), "pipe": _c("ffdf96", Color(0.76, 0.52, 0.58), {"gloss": 0.7}), "roof": _c("5a4aa6", Color(0.56, 0.48, 0.80)), "roof2": _c("3a2f70", Color(0.6, 0.5, 0.8)), "roof3": _c("8a6cc4", Color(0.58, 0.50, 0.80)), "wood": _c("9a6248", WOOD), "bark": _c("8a6470", WOOD), "dark": _c("3c2e58", pale),
		"glass": _c("7f9ad8", pale, {"gloss": 0.6}), "lit": _glow("ffdf94", 1.0), "glow": _glow("ffe9a4", 1.25), "crystal": _glow("b79cff", 1.1), "gem": _glow("ffd98a", 1.1), "page": _c("fff6e2", Color(0.86, 0.76, 0.86)), "line": _c("d2b48e", pale), "cover": _c("5a4aa6", Color(0.56, 0.48, 0.80)), "ribbon": _c("d8506a", Color(0.62, 0.42, 0.62)),
		"rock": _c("b9a0c8", Color(0.70, 0.60, 0.86)), "grass": _c("6fae78", turf), "leaf": _c("6cb585", turf), "leaf2": _c("9ccf8a", turf), "blossom": _c("f7a8c4", Color(0.74, 0.52, 0.76)), "blossom2": _c("ffd0dc", Color(0.76, 0.58, 0.78)), "water": _c("8fd4f2", pale, {"gloss": 0.7}),
		"b1": _c("d8506a", pale), "b2": _c("3f8fc0", pale), "b3": _c("f0b652", pale), "b4": _c("4aa383", pale), "b5": _c("7a5cc0", pale)}
	var cloud := Looks.shader("con_cloud.gdshader", {"sun": SUN})
	for n: String in parts:
		if n.begins_with("con_cloud"): look[n] = cloud; continue
		var part := n.get_slice("_", n.get_slice_count("_") - 1); look[n] = kind.get(part, kind[""])

func _isle(k: String) -> void:
	var c: Vector3 = ISLES[k][0]; var r: float = ISLES[k][1]; var ways := PackedFloat32Array([9, 9, 9, 9, 9, 9]); var name_: String = "con_" + ISLES[k][2]
	for i in doors[k].size(): ways[i] = doors[k][i]
	var paving := Looks.shader("con_deck.gdshader", {"middle": Vector4(c.x, c.y, c.z, r), "kind": ISLES[k][3], "paved": ISLES[k][4], "ways": ways}); var s := r / (30.0 if ISLES[k][2] == "isle_c" else 46.0)
	for n: String in parts: if n == name_ or n.begins_with(name_ + "_"): _hold(n, paving if n.ends_with("_deck") else look[n], _at(_h(int(r), 2) * TAU, c, s))

func _slab(at: Transform3D, low: Vector3, high: Vector3, mat: Material) -> void:
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	_hold("cube", mat, at * Transform3D(Basis.from_scale(high - low), (low + high) / 2.0))
## An arched way between two islands: of stone, of shut books, or of steps of light.
func _bridge(from: String, to: String, kind: String) -> void:
	var a: Vector3 = ISLES[from][0]; var b: Vector3 = ISLES[to][0]; var way := Vector3(b.x - a.x, 0, b.z - a.z).normalized(); var p: Vector3 = a + way * (ISLES[from][1] * 0.965); var q: Vector3 = b - way * (ISLES[to][1] * 0.965); var line := []; var stone := kind == "stone"; var n := 16 if stone else maxi(6, roundi(p.distance_to(q) / (3.2 if kind == "books" else 1.9)))
	for i in n + 1: var t := float(i) / n; line.append(p.lerp(q, smoothstep(0.0, 1.0, t) if stone else t) + Vector3(0, (3.0 if stone else 2.0) * sin(t * PI), 0))
	for i in n:
		var u: Vector3 = line[i]; var v: Vector3 = line[i + 1]; var l := u.distance_to(v); var mid := (u + v) / 2.0; var level := Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), mid)
		if kind == "books": _hold_all("con_tome", level * _at(0.10 * (_h(i, 4) - 0.5), Vector3(0.5 * (_h(i, 3) - 0.5), 0.0, 0), 1.0)); continue
		if kind == "steps": _hold_all("con_step", level); continue
		var at := Transform3D(Basis.looking_at(v - u, Vector3.UP), mid); var hang := 0.8 + minf(6.5, p.distance_to(q) * 0.11) * pow(absf(i + 0.5 - n / 2.0) / (n / 2.0), 2.2)
		_slab(at, Vector3(-3.0, -0.5, -l / 2 - 0.03), Vector3(3.0, 0.06, l / 2 + 0.03), look["con_gate_stone"]); _slab(at, Vector3(-2.5, -hang, -l / 2 - 0.03), Vector3(2.5, -0.5, l / 2 + 0.03), look["con_gate"])
		for s: float in [-1.0, 1.0]: _slab(at, Vector3(s * 3.0 - 0.22, -0.7, -l / 2 - 0.04), Vector3(s * 3.0 + 0.22, 0.95, l / 2 + 0.04), look["con_gate"]); _slab(at, Vector3(s * 3.0 - 0.28, 0.95, -l / 2 - 0.04), Vector3(s * 3.0 + 0.28, 1.08, l / 2 + 0.04), look["con_gate_gold"])
		if i % 4 == 2: for s: float in [-1.0, 1.0]: _hold_all("con_lamp", level * _at(PI / 2 * s, Vector3(s * 2.6, 0.0, 0)))

# ---- the islands
func _court() -> void:
	for i in 12: var a := i * TAU / 12.0 + 0.26; if _free("court", a, 33.0): _on_isle("lamp", "court", a, 32.4, 0.0, 1.35)
	for i in 26:
		var a := i * TAU / 26.0 + 0.1
		if _free("court", a, 40.0, 6.0): _on_isle("tree_a" if i % 3 else "tree_b", "court", a, 38.5 + 2.6 * (_h(i, 1) - 0.5), 0.0, 1.0 + 0.45 * _h(i, 2)); _on_isle("flowers_a" if i % 2 else "flowers_b", "court", a + 0.10, 35.2)
		if i % 2 and _free("court", a, 35.0, 6.0): _on_isle("bench", "court", a, 34.4, PI)
	for s: float in [-1.0, 1.0]: _on_isle("beacon_b", "court", PI - s * 0.30, 40.0, PI, 0.72)      # two small lights before the bridge of books
	var node := Node3D.new(); node.position = Vector3(0, 142, -196); add_child(node); put("con_halo", Vector3.ZERO, 0.0, 1.0, {}, node)      # the great halo, behind everything
	for m in node.get_children(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _gate() -> void:
	_on_isle("gate", "gate", 0.0, 13.0, 0.0, 1.0)
	for s: float in [-1.0, 1.0]:
		_on_isle("cottage_b", "gate", s * 1.75, 16.0, PI, 0.95); _on_isle("lamp", "gate", s * 0.62, 15.0); _on_isle("tree_a", "gate", s * 2.35, 18.0, 0.0, 1.3); _on_isle("tree_b", "gate", s * 1.15, 19.0, 0.0, 1.1)
	_slab(_at(0, ISLES["gate"][0]), Vector3(-3.4, -0.7, 20), Vector3(3.4, 0.05, 36), look["con_lamp_wood"]); for z in [24.0, 30.0, 35.4]: for s: float in [-1.0, 1.0]: _slab(_at(0, ISLES["gate"][0]), Vector3(s * 3.2 - 0.25, -3.0, z - 0.25), Vector3(s * 3.2 + 0.25, 1.1, z + 0.25), look["con_gate_gold"])
	for b in [[Vector3(8.5, 86.6, 124), 1.5, 0.0], [Vector3(-9.0, 86.6, 127), 1.7, 2.0], [Vector3(-46, 72, 168), 0.7, 1.0], [Vector3(52, 70, 150), 2.4, 3.0], [Vector3(150, 74, 70), 0.3, 4.0], [Vector3(-168, 78, 40), 2.0, 5.0]]:
		var node := Node3D.new(); node.position = b[0]; node.rotation.y = b[1]; add_child(node); put("con_boat", Vector3.ZERO, 0.0, 1.0, {}, node)
		if absf(b[0].x) > 20.0: moving.append([node, "sail", b[0], b[2]])
func _library() -> void:
	var c: Vector3 = ISLES["library"][0]
	_hold_all("con_library", _at(0, c + Vector3(0, 0, -12)))
	_on_isle("stacks", "library", -1.75, 31.0, PI * 0.8, 0.92)
	for s: float in [-1.0, 1.0]: _on_isle("lamp", "library", s * 0.55, 20.0, 0.0, 1.4); _on_isle("fountain", "library", s * 0.95, 24.0)
	for i in 30: var a := i * TAU / 30.0; if _free("library", a, 39.0, 6.0) and _apart(a, -1.75) > 0.3: _on_isle("tree_b" if i % 3 else "tree_a", "library", a, 38.6, 0.0, 1.0 + 0.4 * _h(i, 6))
	_light(c + Vector3(0, 9, -10), 22.0, 0.5)
func _towers() -> void:
	_on_isle("beacon_a", "towers", -1.7, 12.0, PI, 1.25); _on_isle("beacon_b", "towers", 0.35, 18.0, PI, 1.1); _on_isle("beacon_b", "towers", 2.75, 17.0, PI, 0.86)
	_on_isle("hall_b", "towers", -0.75, 18.0, PI, 0.9)
	for i in 14: var a := i * TAU / 14.0 + 0.2; if _free("towers", a, 25.0): _on_isle("tree_a" if i % 2 else "tree_b", "towers", a, 25.8, 0.0, 1.0 + 0.3 * _h(i, 8))
	var top: Vector3 = ISLES["towers"][0] + Vector3(12.0 * sin(-1.7), 63.0, 12.0 * cos(-1.7)); var lamp := Node3D.new(); lamp.position = top; add_child(lamp); moving.append([lamp, "turn", 0.6, 0.12])
	for s in 2:                                           # its two beams go round over the clouds
		var m := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = 2.0; q.bottom_radius = 20.0; q.height = 210.0; q.radial_segments = 24; q.cap_top = false; q.cap_bottom = false; m.mesh = q; m.basis = Basis(Vector3.UP, s * PI) * Basis(Vector3.RIGHT, -PI / 2 - 0.05); m.position = m.basis * Vector3(0, -105, 0); m.material_override = Looks.shader("con_ray.gdshader", {"power": 0.26}); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lamp.add_child(m)
func _dorms() -> void:
	var n := 0
	for ring in [[14.5, 5], [25.0, 10]]:
		for i in ring[1]:
			var a: float = (i + 0.5) * TAU / ring[1] + 0.15; n += 1
			if _free("dorms", a, ring[0], 6.5): _on_isle("cottage_" + ["a", "b", "c"][n % 3], "dorms", a, ring[0] + 1.2 * (_h(n, 1) - 0.5), PI + 0.5 * (_h(n, 2) - 0.5), 1.0 + 0.18 * _h(n, 3))
			if _free("dorms", a + 0.32, ring[0]): _on_isle(["tree_a", "flowers_a", "lamp"][n % 3], "dorms", a + 0.30, ring[0] + 1.0)
	_on_isle("fountain", "dorms", 0.0, 0.0, 0.0, 0.8)
func _meadow() -> void:
	var c: Vector3 = ISLES["meadow"][0]
	_hold_all("con_oldtree", _at(-1.2, c + Vector3(-4, 0, -16)))
	for i in 3: var m := MeshInstance3D.new(); m.mesh = CylinderMesh.new(); m.mesh.top_radius = [10.4, 9.8, 9.2][i]; m.mesh.bottom_radius = m.mesh.top_radius; m.mesh.height = 0.08; m.mesh.radial_segments = 40; m.position = POND + Vector3(0, 0.03 + 0.03 * i, 0); m.scale = Vector3(1.15, 1, 0.9); m.material_override = [look["con_gate_stone"], _c("5fb4dc", pale), look["con_fountain_water"]][i]; add_child(m)
	var out := Vector3(0.62, 0, 0.78).normalized(); var side := Vector3(out.z, 0, -out.x); var edge: Vector3 = c + out * 41.0; var start := POND + out * 8.0; var run := edge - start; run.y = 0.0
	_slab(Transform3D(Basis.looking_at(run, Vector3.UP), (start + edge) / 2.0), Vector3(-3.0, -0.2, -run.length() / 2 - 2.6), Vector3(3.0, 0.10, run.length() / 2), look["con_fountain_water"])      # the brook, and where it falls into the clouds
	var line := []
	for i in 9: line.append(edge + out * 2.5 + side * (i - 4) * 0.75 + Vector3(0, 0.1, 0))
	_fall(line, out, 5.0, 38.0)
	for i in 3: _hold_all("con_cloud_" + ["a", "b", "c"][i], _at(i * 2.0, Vector3(edge.x, 41.0, edge.z) + out * (4.0 + i * 5.0) + side * (i - 1) * 9.0, 0.9))
	for i in 34:
		var a := i * TAU / 34.0; var p: Vector3 = c + Vector3(37.0 * sin(a), 0, 37.0 * cos(a))
		if _free("meadow", a, 37.0) and Vector2(p.x - edge.x, p.z - edge.z).length() > 9.0 and i % 4 != 3: _on_isle("tree_b" if i % 2 else "tree_a", "meadow", a, 37.0 + 2.0 * (_h(i, 3) - 0.5), 0.0, 1.1 + 0.7 * _h(i, 4))
	for i in 30: var a := _h(i, 5) * TAU; var r := 8.0 + 26.0 * _h(i, 6); if _free("meadow", a, r, 4.0) and (c + Vector3(r * sin(a), 0, r * cos(a))).distance_to(POND) > 13.0: _on_isle("flowers_a" if i % 2 else "flowers_b", "meadow", a, r, 0.0, 1.2)
	for p in [Vector3(-17, 0, 8), Vector3(12, 0, -14), Vector3(-15, 0, -25)]: _hold_all("con_nest", _at(p.x, c + p, 1.3))
func _choir() -> void:
	var c: Vector3 = ISLES["choir"][0]; var face := lerp_angle(_toward("choir", "library"), _toward("choir", "meadow"), 0.5)
	_hold_all("con_choir", _at(face, c))
	for s: float in [-1.0, 1.0]: _on_isle("lamp", "choir", face + s * 0.9, 19.0, 0.0, 1.4)
	for i in 9: var a := face + PI + (i - 4) * 0.34; _on_isle("tree_a" if i % 2 else "tree_b", "choir", a, 25.6, 0.0, 1.1)
func _observatory() -> void:
	var c: Vector3 = ISLES["observatory"][0]; _hold_all("con_observatory", _at(_toward("observatory", "library"), c, 1.1))
	var node := Node3D.new(); node.position = c + Vector3(0, 31, 0); node.rotation = Vector3(0.3, 0, 0.2); add_child(node); var spin := Node3D.new(); node.add_child(spin); put("con_sphere", Vector3.ZERO, 0.0, 1.3, {}, spin); moving.append([spin, "turn", 0.0, 0.16])
	for i in 14: var a := i * TAU / 14.0; if _free("observatory", a, 20.0, 6.0): _on_isle("tree_a" if i % 2 else "lamp", "observatory", a, 19.6, 0.0, 1.15)
## The island that nobody has turned round: its towers hang down over the court, and the steps that lead to it turn over halfway.
func _turned() -> void:
	var over := Transform3D(Basis(Vector3.BACK, PI), TURNED); var s := 22.0 / 30.0
	for n: String in parts: if n.begins_with("con_isle_c"): _hold(n, Looks.shader("con_deck.gdshader", {"middle": Vector4(TURNED.x, TURNED.y, TURNED.z, 22.0), "kind": 1, "paved": 7.0, "ways": PackedFloat32Array([0.4, 9, 9, 9, 9, 9])}) if n.ends_with("_deck") else look[n], over * _at(1.0, Vector3.ZERO, s))
	_hold_all("con_beacon_b", over * _at(0.5, Vector3(2, 0, -4), 0.8)); _hold_all("con_hall_a", over * _at(0.3, Vector3(-9, 0, 7), 0.72)); _hold_all("con_cottage_a", over * _at(2.0, Vector3(11, 0, 5))); _hold_all("con_cottage_c", over * _at(-1.0, Vector3(9, 0, -12)))
	for i in 12: var a := i * TAU / 12.0; _hold_all("con_tree_a" if i % 2 else "con_tree_b", over * _at(a, Vector3(18.2 * sin(a), 0, 18.2 * cos(a)), 1.0 + 0.3 * _h(i, 9)))
	var a0: Vector3 = ISLES["library"][0] + Vector3(27, 0.4, 20); var n := 64
	for i in n:
		var t := (i + 0.5) / n; var ang := 0.6 + t * 4.4; var r := lerpf(0.0, 15.0, sin(t * PI)); var p := a0.lerp(TURNED + Vector3(-8, -0.4, 19), t) + Vector3(r * cos(ang), 0, r * sin(ang)); var ang2 := ang + 0.1; var q := a0.lerp(TURNED + Vector3(-8, -0.4, 19), t + 0.02) + Vector3(r * cos(ang2), 0, r * sin(ang2)); var d := q - p; d.y = 0.0
		_hold_all("con_step", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.BACK, PI * smoothstep(0.42, 0.62, t)), p))

# ---- the air
func _clouds() -> void:
	var sea := MeshInstance3D.new(); sea.mesh = PlaneMesh.new(); sea.mesh.size = Vector2(1300, 1300); sea.mesh.subdivide_width = 210; sea.mesh.subdivide_depth = 210; sea.position = Vector3(0, 14, 0); sea.material_override = Looks.shader("con_sea.gdshader", {"sun": SUN}); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sea.extra_cull_margin = 60.0; add_child(sea)
	var far := MeshInstance3D.new(); far.mesh = PlaneMesh.new(); far.mesh.size = Vector2(9000, 9000); far.mesh.subdivide_width = 60; far.mesh.subdivide_depth = 60; far.position = Vector3(0, 4, 0); far.material_override = sea.material_override; far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(far)
	for k in ISLES:                                       # each island has gathered some round its foot
		var c: Vector3 = ISLES[k][0]; var r: float = ISLES[k][1]
		for i in 5: var a := i * TAU / 5.0 + _h(int(r), i) * 1.1; _hold_all("con_cloud_" + ["a", "b", "c"][i % 3], _at(a * 2.0, c + Vector3(r * 0.95 * sin(a), -r * (0.62 + 0.35 * _h(i, int(r))), r * 0.95 * cos(a)), 0.9 + 0.7 * _h(i, 3)))
	for i in 74:                                          # and the rest drifts, tall far away
		var a := i * 2.39996; var r := 190.0 + 520.0 * pow(_h(i, 1), 1.3); var up := 38.0 + 46.0 * _h(i, 2) * (1.0 if i % 4 else 2.2); _hold_all("con_cloud_" + ["a", "b", "c"][i % 3], _at(_h(i, 3) * TAU, Vector3(r * sin(a), up, r * cos(a) - 40.0), 1.6 + 3.2 * _h(i, 4) * r / 420.0))
	for i in 11: var a := i * 2.4 + 0.5; var r := 74.0 + 74.0 * _h(i, 7); _hold_all("con_islet_" + ("a" if i % 2 else "b"), _at(a, Vector3(r * sin(a), 128.0 + 48.0 * _h(i, 8), r * cos(a) - 30.0), 0.5 + 0.5 * _h(i, 9))); _hold_all("con_tree_a" if i % 2 else "con_lamp", _at(a, Vector3(r * sin(a), 128.0 + 48.0 * _h(i, 8), r * cos(a) - 30.0), 1.0))
func _flocks() -> void:                                 # books that have learnt to fly
	for f in [[Vector3(0, 128, -84), 17.0, 13, 0.16], [Vector3(-6, 112, 4), 25.0, 9, -0.11], [Vector3(-29, 134, -120), 11.0, 10, 0.24], [Vector3(88, 118, -6), 24.0, 7, 0.10]]:
		var root := Node3D.new(); root.position = f[0]; add_child(root); moving.append([root, "turn", 0.0, f[3]])
		for i in f[2]: var node := Node3D.new(); var a: float = i * TAU / f[2] + 0.5 * _h(i, 1); var r: float = f[1] * (0.75 + 0.5 * _h(i, 2)); node.position = Vector3(r * sin(a), 7.0 * (_h(i, 3) - 0.5), r * cos(a)); node.rotation.y = a + PI / 2; root.add_child(node); put("con_book", Vector3.ZERO, PI / 2, 0.9 + 0.8 * _h(i, 4), {"_cover": _c(["8a6cc4", "e0607a", "4f9fd0", "f2b84c"][i % 4], Color(0.86, 0.78, 0.92))}, node); moving.append([node, "flap", node.position.y, 0.8])
