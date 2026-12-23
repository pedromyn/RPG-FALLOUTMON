extends "res://showcase/townkit.gd"
## Svalbard, the fourth city of Act 2, the one of Eternity, a design: a village of plank houses under snow, and behind it violet ice that grew out of the sea to 200 m and does not stop growing. What it touches stays as it was in that moment, for ever.
## It crawls up the streets, lifts houses, splits them, and holds the pieces in the air. The night does not end. A cave leads into its heart, to a hall where plants of the lost world are kept in clear ice.
## You come through the wooden gate at +Z and walk down to the harbour. The ground is `ground(x, z)`; the cave's floor is at FLOOR, its middle at HALL.

const FLOOR := -1.5
const HALL := Vector3(0, FLOOR, -152)
const SHORE := -21.0
const FIRE := Vector2(0, -8)
## The ways the ice took through the village, from the harbour up.
const VEINS := [[Vector2(20, -30), Vector2(30, -9), Vector2(38, 12), Vector2(52, 30), Vector2(47, 50)], [Vector2(-14, -30), Vector2(-25, -4), Vector2(-33, 22), Vector2(-52, 36), Vector2(-46, 57)], [Vector2(56, -30), Vector2(67, 0), Vector2(63, 27)], [Vector2(-52, -30), Vector2(-59, 2), Vector2(-66, 24)], [Vector2(31, -7), Vector2(17, 3), Vector2(14, 24), Vector2(19, 41)], [Vector2(-28, 8), Vector2(-15, 16), Vector2(-14, 38)]]
const ROWS := [8.0, 32.0, 56.0]                           # the streets that run across the slope
const PAINT := ["b8443c", "d89a3c", "3c6c8c", "e8dcc8", "4c8468", "a03c44", "c8743c"]

var broken := {}
var shade := Color(0.50, 0.52, 0.88)

func ground(x: float, z: float) -> float:
	var y := 11.0 * smoothstep(-14.0, 74.0, z)
	var out := maxf(absf(x) - 78.0, z - 84.0) - 30.0 * smoothstep(12.0, 5.0, absf(x)) * smoothstep(70.0, 90.0, z)
	var peak := 0.55 + 0.45 * sin(x * 0.045 + z * 0.03) + 0.35 * sin(x * 0.11 - z * 0.09 + 1.0) + 0.16 * sin(x * 0.29 + z * 0.23)
	y += 74.0 * smoothstep(0.0, 120.0, out) * peak + 5.0 * smoothstep(0.0, 14.0, out)
	return lerpf(y, FLOOR - 0.1, smoothstep(SHORE + 0.4, SHORE - 0.4, z + 0.5 * sin(x * 0.4)))
## How far something is from the ice, in metres.
func cold(x: float, z: float) -> float:
	var best := 99.0; var p := Vector2(x, z)
	for v: Array in VEINS: for i in v.size() - 1: best = minf(best, (Geometry2D.get_closest_point_to_segment(p, v[i], v[i + 1]) - p).length())
	return best
func way(x: float, z: float) -> float:
	var best := 4.2 - absf(x) if z > -30.0 and z < 130.0 else -9.0
	for r: float in ROWS: best = maxf(best, minf(3.2 - absf(z - r), 70.0 - absf(x)))
	best = maxf(best, maxf(15.0 - (Vector2(x, z) - FIRE).length(), minf(z - SHORE, minf(-13.0 - z, 72.0 - absf(x)))))
	return maxf(best, 3.4 - absf(x) if z < SHORE and z > -90.0 else -9.0)
func paving(x: float, z: float) -> Color: return Color(0.5 + 0.1 * way(x, z), 0.5 + 0.1 * (SHORE - z + 0.5 * sin(x * 0.4)) if way(x, z) < 0.0 or z > SHORE else 0.2, 0.5 + 0.1 * maxf(4.2 - cold(x, z), -36.0 - z - 0.09 * absf(x)), 0)

func _ready() -> void:
	_air()
	_load(["frost", "salvador", "railtown", "props", "things"])
	_looks()
	_land()
	_village()
	_harbour()
	_ice()
	_hall()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "line", "trim", "gold", "ice", "rope", "door", "shard"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("fro_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.06
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("4a5a98")
	env.fog_depth_begin = 110.0
	env.fog_depth_end = 620.0
	env.fog_density = 0.55
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-42, 28, 0)
	moon.light_color = Color("c4d8ff")
	moon.light_energy = 1.0
	moon.shadow_enabled = true
	moon.shadow_blur = 0.6
	moon.directional_shadow_max_distance = 110.0
	add_child(moon)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var snow := _c("eef5ff", Color(0.60, 0.68, 0.96)); var trim := _c("f4f0ea", Color(0.60, 0.62, 0.90)); var wood := _c("6c4a40", shade); var dark := _c("3c2c38", shade); var stone := _c("8c8ca0", shade); var gold := _c("ffbe48", Color(0.84, 0.62, 0.60), {"gloss": 0.8}); var lit := _glow("ffc058", 1.2)
	var ice := Looks.shader("fro_ice.gdshader", {"tall": 9.0}); var ice_in := Looks.shader("fro_ice.gdshader", {"tall": 52.0, "hall": 1.0}); var icicle := _c("dcccff", Color(0.70, 0.62, 0.96), {"gloss": 0.8})
	look.merge({"mound": Looks.shader("fro_ice.gdshader", {"tall": 85.0}), "cave_wall": ice_in, "cave_tunnel": ice_in, "cave_rib": _c("a880f0", Color(0.62, 0.52, 0.92), {"gloss": 0.5}), "cave_fang": icicle, "cave_floor": Looks.shader("fro_ground.gdshader", {"hall": true}), "shard": _glow("d9b4ff", 0.95),
		"case_foot": _c("4c5478", shade), "case_gold": gold, "case_ice": Looks.shader("fro_clear.gdshader"),
		"stave": _c("5c3c38", shade), "stave_stone": stone, "stave_trim": _c("80584a", shade), "stave_glass": lit, "stave_snow": snow, "stave_roof": dark, "stave_ice": icicle, "stave_gold": gold, "stave_door": _c("a03c34", shade), "stave_wood": wood,
		"ship": _c("6c3c38", shade), "ship_band": _c("c89a50", shade), "ship_trim": _c("4c3438", shade), "ship_glass": lit, "ship_deck": _c("a07858", shade), "ship_sail": _c("d8dcee", Color(0.62, 0.66, 0.92)), "ship_rope": _c("b0b8d0", shade),
		"beacon": trim, "beacon_stone": stone, "beacon_band": _c("c8403c", shade), "beacon_trim": dark, "beacon_lamp": _glow("ffe08c", 1.9), "beacon_snow": snow, "beacon_gold": gold, "beacon_glass": lit,
		"pier": _c("8c6a58", shade), "pier_line": wood, "pier_snow": snow, "rack_wood": wood, "rack_fish": _c("b8c4d8", shade), "rack_snow": snow, "sledge_wood": wood, "sledge_pack": _c("c8743c", shade), "sledge_pack2": _c("3c6c8c", shade), "sledge_snow": snow,
		"fire_wood": wood, "fire_stone": stone, "fire_flame": _glow("ff8a28", 1.5), "fire_core": _glow("ffdc6c", 1.7), "fir_wood": wood, "fir_leaf": _c("2c5a5c", shade), "fir_snow": snow, "arch_wood": wood, "arch_stone": stone, "arch_trim": _c("c8403c", shade), "arch_snow": snow, "arch_roof": dark, "arch_ice": icicle, "post": dark, "sign": wood, "sign_paw": gold, "lamp3": dark, "lamp3_glow": _glow("ffcf78", 1.6), "beam": wood,
		"fern": _c("5cb04c", Color(0.66, 0.80, 0.82)), "banana_stem": _c("7ca050", Color(0.66, 0.80, 0.82)), "banana_leaf": _c("5cb850", Color(0.66, 0.80, 0.82)), "lily": _c("58b06c", Color(0.66, 0.80, 0.82)), "lily_bloom": _c("ff8cb8", Color(0.80, 0.74, 0.90)), "palm": wood}, true)
	for k in "abc": look["blade" + k] = Looks.shader("fro_ice.gdshader", {"tall": 92.0}); look["spike" + k] = ice; look["bloom" + k] = ice
	for k in [["house", "cabin_b"], ["church", "stave"], ["tower", "beacon"], ["hulk", "ship"]]: broken[k[0]] = k[1]
	for k in "abcd": var n: String = "cabin_" + k; look.merge({n: trim, n + "_line": _c("3a2c44", shade), n + "_trim": trim, n + "_glass": lit, n + "_door": _c("3c5c74", shade), n + "_wood": wood, n + "_stone": stone, n + "_snow": snow, n + "_roof": dark, n + "_ice": icicle})
	for n: String in parts:                                 # broken things look like the whole ones
		for k: String in broken:
			if n.get_slice("_", 0) in [k + "a", k + "b"]: look[n] = look[broken[k] + n.substr(k.length() + 1)]

func _axis(from: float, to: float, fine: float) -> PackedFloat32Array:      # a net, fine near the village and coarse in the hills
	var all := PackedFloat32Array(); var at := from
	while at < to: all.append(at); at += 1.0 + maxf(0.0, absf(at) - fine) * 0.045
	all.append(to)
	return all
func _land() -> void:
	var xs := _axis(-330, 330, 80.0); var zs := _axis(-120, 300, 92.0); var n := xs.size(); var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in zs:
		for x in xs: st.set_normal(Vector3(ground(x - 0.5, z) - ground(x + 0.5, z), 1.0, ground(x, z - 0.5) - ground(x, z + 0.5)).normalized()); st.set_color(paving(x, z)); st.add_vertex(Vector3(x, ground(x, z), z))
	for j in zs.size() - 1:
		for i in n - 1:
			var a := j * n + i
			for k in [a, a + 1, a + n, a + 1, a + n + 1, a + n]: st.add_index(k)
	_mesh(st, Looks.shader("fro_ground.gdshader"))

func _free_at(x: float, z: float) -> bool:
	if absf(x) < 8.4: return false
	if (Vector2(x, z) - FIRE).length() < 19.0: return false
	return not Rect2(-44, 8, 24, 32).has_point(Vector2(x, z))      # the church
func _home(k: String, at: Transform3D, i: int) -> void:
	for n: String in parts:
		if n == k: _hold(n, _c(PAINT[i % 7], shade), at)
		elif n.begins_with(k + "_") and look.has(n): _hold(n, look[n], at)
## A house near the ice is split and held apart by it, or pushed out of the ground.
func _struck(kind: String, at: Transform3D, i: int, d: float) -> void:
	var y := Vector3(0, 1, 0)
	if d < 3.4:
		var up := 1.0 + 0.7 * (i % 4); var o := at.origin
		_home("housea", at * Transform3D(Basis.from_euler(Vector3(0.08, 0.1, 0.24)), Vector3(-1.1, 0.4, 0)), i)
		_home("houseb", at * Transform3D(Basis.from_euler(Vector3(-0.1, -0.15, -0.34)), Vector3(1.9, up, 0.4)), i)
		_grow("bloom", o - y, i, 1.25 + 0.12 * (i % 4))
		_grow("spike", o + at.basis * Vector3(2.6, -1, 1.0), i + 1, 0.75, Vector3(0.1, i, -0.3))
	else:
		var up := 0.8 + 0.9 * (i % 4); var s := 1.0 if i % 2 else -1.0
		_home("cabin_" + kind, at * Transform3D(Basis.from_euler(Vector3(0.10 * (i % 3 - 1), 0.0, s * (0.14 + 0.05 * (i % 3)))), y * up), i)
		for k in 4: _grow("spike", at * Vector3([-2.6, 2.6, 0.5, -1.4][k], -1.2, [2.6, 1.6, -2.8, 0.4][k]), i + k, 0.42 + 0.10 * ((i + k) % 3), Vector3(0.25 * cos(k * 1.6), i + k, 0.25 * sin(k * 1.6)))
func _grow(what: String, at: Vector3, i: int, size: float, lean := Vector3.ZERO) -> void: _toss(what + "abc"[posmod(i, 3)], at, lean if lean != Vector3.ZERO else Vector3(0, i * 1.7, 0), {}, size)
func _village() -> void:
	var half := {"a": 3.9, "b": 4.3, "c": 5.1, "d": 3.7}; var n := 0
	for r: float in ROWS:
		for side: float in [-1.0, 1.0]:
			for s: float in [-1.0, 1.0]:
				var x := 8.6
				while x < 68.0:
					var kind: String = "badcabcd"[(n * 5 + int(r)) % 8]; x += half[kind]; var z := r + side * 7.6
					if _free_at(s * x, z):
						var y := ground(s * x, z); var turn := PI if side > 0.0 else 0.0; var at := Transform3D(Basis(Vector3.UP, turn), Vector3(s * x, y, z)); var d := cold(s * x, z)
						if d < 6.2: _struck(kind, at, n, d)
						else: _home("cabin_" + kind, at, n)
						placed.append([s * x, z, turn, half[kind] - 0.8, 3.2, y])
					x += half[kind] + 0.5 * (n % 3); n += 1
	var church := Transform3D(Basis(Vector3.UP, 0.55 + PI / 2) * Basis.from_scale(Vector3.ONE * 1.15), Vector3(-32, ground(-32, 24), 24))      # its tower was pushed off and hangs above the nave
	_hold_all("churcha", church)
	_hold_all("churchb", church * Transform3D(Basis.from_euler(Vector3(0.16, 0.2, 0.26)), Vector3(4.6, 5.0, 1.0)))
	for k in 7: _grow("spike", church * Vector3([0.0, 1.2, -1.2, 5.4, -6.0, 3.0, -2.4][k], [8.0, 9.5, 9.0, -1.0, -1.0, 6.0, 5.0][k], [0.4, 1.4, -1.5, 8.0, -7.0, -4.0, 5.0][k]), k, [2.1, 1.7, 1.5, 1.5, 1.3, 1.2, 1.1][k], Vector3([0.05, 0.2, -0.24, 0.3, -0.4, -0.5, 0.45][k], k, [-0.1, -0.25, 0.2, -0.3, 0.35, -0.3, 0.3][k]))
	_on("fire", FIRE.x, FIRE.y, 0.0, 1.5)
	put("arch", Vector3(0, ground(0, 82), 82))
	for i in 14: for s in [-1.0, 1.0]: _on("lamp3", s * 4.9, 76.0 - i * 5.6, s, 1.05) if i < 13 else null
	for i in 40: var x := -66.0 + (i / 3) * 10.6; var z: float = ROWS[i % 3] + 3.5; if absf(x) > 9.0 and _free_at(x, z) and cold(x, z) > 4.0: _on("lamp3", x, z, i, 1.0)
	for i in 9: var a := i * TAU / 9.0 + 0.2; if absf(sin(a)) > 0.35: _on("lamp3", FIRE.x + sin(a) * 14.0, FIRE.y + cos(a) * 11.0, a, 1.1)
	for s in [[-22, -9, 1.2], [-15, -17.5, 0.1], [17, -17.5, -0.1], [-24, -15.5, 0.6]]: _stall(s[0], s[1], s[2])
	put("sign", Vector3(-17.5, 2.9, -11.9), 0.0, 1.4, {"_moon": null}); _on("post", -17.5, -12.5, 0.0)                   # here monsters are exchanged
	for s in [[-9.5, -16, 0.4], [-34, -13, 0.1], [-46, -14.5, -0.1], [30, 23.6, 0.2], [58, -13, 0.1]]: _on("rack", s[0], s[1], s[2], 1.1)
	for s in [[5.5, 0.5, 0.8], [-6.5, 25, 2.8], [7, 47, -0.4], [-5.6, 62, 1.6], [12, -13, 2.0]]: _on("sledge", s[0], s[1], s[2], 1.2)
	for i in 7: _string(Vector3(-5, ground(0, 14.0 + i * 8.0) + 6.2, 14.0 + i * 8.0), Vector3(5, ground(0, 16.0 + i * 8.0) + 6.2, 15.0 + i * 8.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 420:
		var x := rng.randf_range(-190, 190); var z := rng.randf_range(-8, 210)
		if absf(x) < 74.0 and z < 76.0 or absf(x) < 9.0 or absf(x) < 30.0 and z > 100.0 or ground(x, z) > 62.0: continue
		_on("fir", x, z, i, rng.randf_range(0.9, 2.3))
	for i in 26: var x := rng.randf_range(-70, 70); var z: float = [20.0, 44.0, 69.0][i % 3]; if absf(x) > 10.0 and _free_at(x, z) and cold(x, z) > 5.0: _on("fir", x, z, i, rng.randf_range(0.6, 0.9))
	for l in [[0, 4, -8, 34, 1.5], [0, 9, 20, 18, 0.8], [0, 11, 42, 18, 0.8], [0, 14, 64, 18, 0.8], [-30, 9, 30, 18, 0.7], [-46, 7, 8, 20, 0.7], [30, 8, 32, 20, 0.7], [-48, 11, 56, 20, 0.6], [46, 11, 56, 20, 0.6]]: _light(Vector3(l[0], l[1], l[2]), l[3], l[4], "ff9c48")
func _stall(x: float, z: float, turn: float) -> void:
	var at := Transform3D(Basis(Vector3.UP, turn), Vector3(x, ground(x, z), z)); var cloth := _c(["c8403c", "3c7ca0", "d89a3c"][absi(int(x)) % 3], shade); var wood := _c("6c4a40", shade); var snow := _c("eef5ff", Color(0.60, 0.68, 0.96))
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	for b in [[0, 0.95, 0, 3.0, 0.12, 1.1, wood], [0, 0.5, 0.5, 3.0, 0.9, 0.08, wood], [-1.5, 1.3, 0.7, 0.12, 2.6, 0.12, wood], [1.5, 1.3, 0.7, 0.12, 2.6, 0.12, wood], [-1.5, 1.4, -0.7, 0.12, 2.9, 0.12, wood], [1.5, 1.4, -0.7, 0.12, 2.9, 0.12, wood]]: _hold("cube", b[6], at * Transform3D(Basis.from_scale(Vector3(b[3], b[4], b[5])), Vector3(b[0], b[1], b[2])))
	_hold("cube", cloth, at * Transform3D(Basis(Vector3.RIGHT, 0.2) * Basis.from_scale(Vector3(3.4, 0.08, 2.1)), Vector3(0, 2.75, 0))); _hold("cube", snow, at * Transform3D(Basis(Vector3.RIGHT, 0.2) * Basis.from_scale(Vector3(3.2, 0.22, 1.7)), Vector3(0, 2.9, -0.1)))
	for k in 7: _hold("cube", _c(["b8c4d8", "e8803c", "d8c070"][k % 3], shade), at * Transform3D(Basis(Vector3.UP, k) * Basis.from_scale(Vector3(0.4, 0.26, 0.4)), Vector3(-1.2 + 0.4 * k, 1.14, 0.0)))

func _harbour() -> void:
	for x in [-34.0, 27.0]: for i in 5: put("pier", Vector3(x, 0.4, SHORE - 3.0 - i * 8.0))
	var tower := Transform3D(Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3.ONE * 1.25), Vector3(64, -1.0, -34))
	_hold_all("towera", tower)
	_hold_all("towerb", tower * Transform3D(Basis.from_euler(Vector3(0.18, 0.0, 0.34)), Vector3(6.5, 5.5, 2.0)))
	for k in 6: _grow("spike", tower * Vector3([0.0, -1.6, 1.8, 5.0, -5.0, 1.0][k], [10.0, 11.0, 10.0, -2.0, -2.0, -2.0][k], [0.0, 1.0, -1.0, 2.0, -2.0, 6.0][k]), k, [1.7, 1.2, 1.3, 2.2, 1.7, 1.5][k], Vector3([0.0, 0.35, -0.25, 0.15, -0.3, 0.4][k], k, [-0.25, 0.3, -0.4, -0.2, 0.3, 0.1][k]))
	_hold_all("hulka", Transform3D(Basis.from_euler(Vector3(-0.24, 2.7, -0.12)) * Basis.from_scale(Vector3.ONE * 0.85), Vector3(21, 1.5, -44)))      # broken over a crystal
	_hold_all("hulkb", Transform3D(Basis.from_euler(Vector3(-0.62, 2.9, 0.2)) * Basis.from_scale(Vector3.ONE * 0.85), Vector3(27, 7.5, -50)))
	_grow("bloom", Vector3(23, -2.0, -48), 1, 2.0)
	_toss("ship", Vector3(-46, 0.2, -40), Vector3(0.12, 0.25, 0.2), {}, 0.85)
	for i in 5: _grow("spike", Vector3(-54 + i * 4.0, -2, -36 - 3.0 * (i % 2)), i, 0.9 + 0.25 * (i % 3), Vector3(0.3, i, 0.2 * (i - 2)))
	for i in 6: for s in [-1.0, 1.0]: put("lamp3", Vector3(s * 4.4, FLOOR, -29.0 - i * 10.5), s, 1.1)
	for l in [[0, 4, -40, 26, 0.6, "ffb060"], [0, 5, -78, 34, 1.0, "ffb060"], [64, 30, -34, 40, 1.0, "ffd890"]]: _light(Vector3(l[0], l[1], l[2]), l[3], l[4], l[5])
	var light := MeshInstance3D.new()                          # the lamp still shines, over the village and into the sky
	light.mesh = CylinderMesh.new()
	light.mesh.top_radius = 11.0; light.mesh.bottom_radius = 1.4; light.mesh.height = 120.0; light.mesh.radial_segments = 28; light.mesh.cap_top = false; light.mesh.cap_bottom = false
	var y := Vector3(-0.80, 0.36, 0.30).normalized(); var x := y.cross(Vector3.UP).normalized()
	light.transform = Transform3D(Basis(x, y, x.cross(y)), tower * Vector3(-1.0, 30.0, 5.5) + y * 60.0)
	light.material_override = Looks.shader("ist_beam.gdshader", {"tint": Color("ffd890")})
	add_child(light)

func _ice() -> void:
	_hold_all("mound", Transform3D.IDENTITY)
	for b in [[2, -146, 0.12, 1.75, 0.05, 50], [-47, -112, 0.75, 1.70, 0.30, -4], [50, -108, -0.35, 2.05, -0.30, -4], [-76, -92, 0.15, 2.0, 0.42, -4], [80, -92, -1.1, 1.35, -0.12, -4], [-104, -62, 0.9, 1.15, 0.12, -4], [106, -64, -0.55, 1.70, -0.45, -4], [-124, -30, 0.7, 1.25, 0.45, -4], [128, -30, -1.2, 0.95, -0.2, -4], [-17, -168, -0.6, 1.5, 0.42, 46], [21, -160, 0.7, 1.35, -0.42, 46], [-54, -56, 1.1, 0.55, 0.3, -4], [50, -68, -1.0, 0.72, -0.1, -4]]:
		_toss("blade" + "abc"[absi(int(b[0])) % 3], Vector3(b[0], b[5], b[1]), Vector3(0, b[2], b[4]), {}, b[3])
	_toss("ship", Vector3(-46, 33, -52), Vector3(-0.5, 0.9, 0.35), {}, 0.95)      # carried up by it
	_toss("ship", Vector3(45, 62, -74), Vector3(0.4, -0.6, -0.4), {}, 0.95)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 90:                                             # thickets at the feet of the great ones
		var a := rng.randf_range(-1.3, 1.3); var r := rng.randf_range(84.0, 150.0); var x := r * sin(a) * 1.05; var z := 10.0 - r * cos(a)
		if absf(x) < 13.0 and z > -100.0 or Vector2(x - HALL.x, z - HALL.z).length() < 54.0: continue
		_grow("bloom" if i % 3 else "spike", Vector3(x, -3, z), i, rng.randf_range(1.0, 2.4) * (1.6 if i % 3 == 0 else 1.0), Vector3(rng.randf_range(-0.1, 0.35), rng.randf() * 6.0, rng.randf_range(-0.2, 0.2)))
	var n := 0
	for v: Array in VEINS:                                   # and what crawls through the village
		var way_long := 0.0; var gone := 0.0
		for i in v.size() - 1: way_long += (v[i + 1] - v[i]).length()
		for i in v.size() - 1:
			var part: float = (v[i + 1] - v[i]).length(); var t := 0.0
			while t < part:
				var f := (gone + t) / way_long; var p: Vector2 = v[i].lerp(v[i + 1], t / part) + Vector2(rng.randf_range(-2.8, 2.8), rng.randf_range(-2.8, 2.8)); var big := rng.randf_range(0.28, 0.62) * (1.25 - 0.7 * f) * (2.1 if n % 6 == 0 else 1.0)
				if absf(p.x) > 6.0 + 5.0 * big: _grow("bloom" if n % 3 else "spike", Vector3(p.x, ground(p.x, p.y) - 0.5, p.y), n, big, Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * 6.0, rng.randf_range(-0.2, 0.2)))
				t += 1.7; n += 1
			gone += part
	for i in 60: var a := i * 2.399; var x := 76.0 * sin(a) * sqrt(i / 60.0); var z := -58.0 + 30.0 * cos(a) * sqrt(i / 60.0); if absf(x) > 8.0: _grow("bloom", Vector3(x, -2.2, z), i, 0.25 + 0.12 * (i % 5))
	for s in [[-6.6, 81.2, 0.42], [6.9, 83.4, 0.30], [-7.2, 84.4, 0.25], [6.4, 52.0, 0.22], [-6.2, 33.0, 0.25], [9.5, -19.0, 0.5]]: _grow("bloom", Vector3(s[0], ground(s[0], s[1]) - 0.3, s[1]), int(s[1]), s[2])
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	for i in 620:                                            # splinters and planks that stay where they flew
		var v: Array = VEINS[i % 6]; var k := rng.randi_range(0, v.size() - 2); var p: Vector2 = v[k].lerp(v[k + 1], rng.randf()) + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7)); var at := Vector3(p.x, ground(p.x, p.y) + 5.0 + 17.0 * pow(rng.randf(), 1.6), p.y); var turn := Basis.from_euler(Vector3(rng.randf(), rng.randf(), rng.randf()) * 6.0)
		if i % 3 == 0 and p.y > -20.0: _hold("cube", _c([PAINT[i % 7], "6c4a40"][i % 2], shade), Transform3D(turn * Basis.from_scale(Vector3(rng.randf_range(0.8, 2.6), 0.10, 0.34)), at))
		else: _hold("shard", look["shard"], Transform3D(turn * Basis.from_scale(Vector3.ONE * (0.3 + 0.9 * pow(rng.randf(), 3.0))), at))
	for l in [[30, 5, -9, 22], [38, 7, 12, 22], [-25, 5, -4, 22], [-33, 10, 22, 26], [15, 6, 14, 20], [-15, 7, 27, 18], [23, 8, -48, 36], [0, 10, -92, 40]]: _light(Vector3(l[0], l[1], l[2]), l[3], 1.0, "b45cff")

func _hall() -> void:
	_hold_all("cave", Transform3D.IDENTITY)
	for i in 10:                                             # plants of the world before, each in its own block
		var a := TAU * (i + 0.5) / 10.0; var at := HALL + Vector3(sin(a) * 18.5, 0, cos(a) * 18.5)
		if i == 0 or i == 9: at = HALL + Vector3(12.0 if i == 0 else -12.0, 0, 21.0)
		put("case", at, a, 1.5)
		put(["fern", "banana", "lily"][i % 3], at + Vector3(0, 2.0, 0), a, [1.5, 0.9, 1.5][i % 3])
		_light(at + Vector3(0, 5.0, 0), 13.0, 0.9, ["7cffb0", "ffd070", "ff9cd0"][i % 3])
	for l in [[0, 18, 0, 46, 0.8, "b070ff"], [0, 6, 34, 20, 0.8, "ffb060"], [0, 6, 50, 20, 0.7, "ffb060"]]: _light(HALL + Vector3(l[0], l[1], l[2]), l[3], l[4], l[5])
	_toss("ship", HALL + Vector3(-5, 24, -22), Vector3(0.42, 0.5, 0.30), {}, 0.85)      # it hangs in the ice at the back
	for s in [-1.0, 1.0]: put("lamp3", HALL + Vector3(s * 4.0, 0, 27), 0.0, 1.0); put("lamp3", HALL + Vector3(s * 4.0, 0, 46), 0.0, 1.0)
