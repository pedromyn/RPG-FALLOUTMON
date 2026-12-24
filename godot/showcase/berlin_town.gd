extends "res://showcase/townkit.gd"
## The town of the judge (it was Berlin), a small one of its own, a design: a few blocks of old houses on a piece of ground cut out of the earth, hanging over a sea of storm clouds, and over them a judge of concrete 230 m high, blindfolded, who holds the scales in both hands and weighs the town block by block.
## Blocks are cut clean out of the ground, with their trees and lamps still on, and pulled up on chains; where they stood there are square pits. The judge is also the courthouse: a door between the folds of the robe, and lit windows all the way up.
## You come from +Z over the long bridge, through the gate with columns, to the wide court at the judge's feet. The town is flat at y = 0, but for the pits, which are DEEP. It ends at EDGE.

const JUDGE := Vector3(0, 0, -172)
const HANDS := [Vector3(-92, 178, -157), Vector3(92, 154, -157)]      # the rings the chains hang from
const PANS := [Vector3(-92, 92, -157), Vector3(92, 44, -157)]         # the right one is heavier
const EDGE := [-94.0, 94.0, -246.0, 112.0]                            # where the ground ends: x, then z
const COLS := [-69.0, -25.0, 25.0, 69.0]               # the blocks are 32 m wide, the streets 12, the avenue 18
const ROWS := [90.0, 46.0, 2.0, -42.0]
const PITS := [Vector2(25, 2), Vector2(-69, -42), Vector2(-25, -42), Vector2(69, 46)]
const DEEP := 46.0
## Blocks on their way up: which pit, where they hang, how they lean, from which hand.
const RISING := [[0, Vector3(29, 30, -4), Vector3(0.10, 0.12, -0.13), 1], [1, Vector3(-72, 52, -58), Vector3(-0.08, -0.2, 0.16), 0], [2, Vector3(-25, 8, -43), Vector3(0.05, 0.03, 0.06), 0]]
const WALLS := ["e0c090", "d8d0c0", "c0b890", "d09c84", "b8c0b8", "e4d4a8"]
var shade := Color(0.50, 0.49, 0.72)

func ground(x: float, z: float) -> float:
	for p: Vector2 in PITS: if maxf(absf(x - p.x), absf(z - p.y)) < 17.0: return -DEEP
	return 0.0

func _ready() -> void:
	_air()
	_load(["berlin", "castle", "salvador", "railtown", "props", "things"])
	_looks()
	_land()
	_town()
	_judge()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["glass", "lit", "trim", "door", "iron", "copper", "stone", "roof2", "glow", "bill"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("ber_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("584c6c")
	env.fog_depth_begin = 120.0
	env.fog_depth_end = 700.0
	env.fog_density = 0.55
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-36, -38, 0)
	sun.light_color = Color("ffd4a4")
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var gold := _c("e8a838", Color(0.74, 0.54, 0.56), {"gloss": 0.8}); var iron := _c("34344a", shade); var stone := _c("8c8894", shade); var copper := _c("5cb09c", Color(0.48, 0.56, 0.74))
	var kind := {"": _c("d8d0c0", shade), "trim": _c("ece4d4", Color(0.58, 0.56, 0.78)), "stone": stone, "glass": _c("40486c", shade, {"gloss": 0.5}), "lit": _glow("ffc060", 1.1), "door": _c("5c3834", shade), "roof": _c("565064", shade), "roof2": _c("6c8c88", shade), "copper": copper, "iron": iron, "dark": _c("2c2a3c", shade), "glow": _glow("ffd890", 1.5), "bill": _c("d8884c", shade), "gold": gold, "rim": gold, "in": _c("8c6440", shade)}
	for n: String in parts:
		for k: String in ["row_a", "row_b", "row_c", "row_d", "nook_a", "nook_b", "colgate", "dom", "tram", "gaslamp", "poster", "pan", "farblock"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	look.merge({"tram": _c("f0b428", shade), "tram_trim": _c("f4ecd8", shade), "poster": _c("8c8894", shade), "pan": _c("a87840", Color(0.52, 0.44, 0.60), {"gloss": 0.5}), "bigchain": _c("5c5468", shade, {"gloss": 0.5}),
		"judge": Looks.shader("ber_stone.gdshader"), "judge_skin": Looks.shader("ber_stone.gdshader", {"rooms": 0.0}), "judge_plinth": _c("8c8ca0", shade), "judge_trim": _c("b0acb8", shade), "judge_dark": _c("14121f", Color(0.6, 0.6, 0.8)), "judge_gold": gold,
		"oak_wood": _c("4c3838", shade), "oak_leaf": _c("a8a43c", Color(0.46, 0.46, 0.62)), "sign": _c("6c4a40", shade), "sign_paw": gold, "post": iron, "crate": _c("a87850", shade), "barrel": _c("8c6048", shade), "hoops": iron, "baskets": _c("b88850", shade), "beam": iron}, true)

func _land() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		for j in 12:
			for k in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: st.set_normal(Vector3.UP); st.add_vertex(Vector3(lerpf(EDGE[0], EDGE[1], (i + k[0]) / 8.0), 0, lerpf(EDGE[2], EDGE[3], (j + k[1]) / 12.0)))
	_mesh(st, Looks.shader("ber_ground.gdshader", {"pits": PackedVector2Array(PITS)}))
	var sea := MeshInstance3D.new(); sea.mesh = PlaneMesh.new(); sea.mesh.size = Vector2(3000, 3000); sea.position.y = -105.0; sea.material_override = Looks.shader("ber_mist.gdshader"); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sea)
	for i in 6:                                             # the piece of ground, torn off in square lumps, deepest in the middle and under the pits
		for j in 11:
			var w := Vector2((EDGE[1] - EDGE[0]) / 6.0, (EDGE[3] - EDGE[2]) / 11.0); var at := Vector2(EDGE[0] + w.x * (i + 0.5), EDGE[2] + w.y * (j + 0.5)); var deep := 15.0 + 17.0 * mini(mini(i, 5 - i), mini(j, 10 - j)) + 5.0 * ((i * 5 + j * 3) % 4)
			for p: Vector2 in PITS: if absf(at.x - p.x) < 17.0 + w.x / 2.0 and absf(at.y - p.y) < 17.0 + w.y / 2.0: deep = maxf(deep, DEEP + 3.0 + 4.0 * ((i + j) % 3))
			var lump := MeshInstance3D.new(); lump.mesh = BoxMesh.new(); lump.mesh.size = Vector3(w.x, deep, w.y); lump.position = Vector3(at.x, -deep / 2.0 - 0.03, at.y); lump.material_override = Looks.shader("ber_cut.gdshader", {"half_deep": deep / 2.0, "open_top": 1.0}); lump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lump)
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	for p: Vector2 in PITS:
		var hole := MeshInstance3D.new(); hole.mesh = BoxMesh.new(); hole.mesh.size = Vector3(34, DEEP, 34); hole.position = Vector3(p.x, -DEEP / 2.0 - 0.02, p.y); hole.material_override = Looks.shader("ber_cut.gdshader", {"inside": 1.0}); hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hole)
		for k in 4: var a := k * PI / 2; var out := Vector3(sin(a), 0, cos(a)); var along := Vector3(cos(a), 0, -sin(a)); for q in 7: var foot: Vector3 = Vector3(p.x, 0, p.y) + out * 17.4 + along * (-16.8 + q * 5.6); if q != 3: _beam(foot, foot + Vector3(0, 1.1, 0), 0.14, "e0b040"); if q < 6 and q != 3 and q != 2: _beam(foot + Vector3(0, 1.0, 0), foot + Vector3(0, 1.0, 0) + along * 5.6, 0.08, "e0b040")

func _hold_in(what: String, at: Transform3D, wall: Material) -> void:
	for n: String in parts:
		if (n == what or n.begins_with(what + "_")) and look.has(n): _hold(n, wall if n == what else look[n], at)
## A block of eight houses round a yard. at: the middle of its foot. cut: with the ground that came along.
func _block(at: Transform3D, i: int, cut := false, some := 8) -> void:
	for k in mini(some, 8):
		var turn := Basis(Vector3.UP, (k / 2) * PI / 2); var mid := k % 2 == 0; var kind: String = ["row_a", "row_c", "row_b", "row_d"][(i * 3 + k / 2 * 5 + i / 3) % 4] if mid else ["nook_a", "nook_b"][(i + k) % 3 % 2]
		var wall := _c("b05840" if kind == "row_c" else WALLS[(i * 5 + k * 3) % 6], shade)
		_hold_in(kind, at * Transform3D(turn, turn * Vector3(0.0 if mid else 11.0, 0.25, 11.0)), wall)
	_hold("oak_leaf", look["oak_leaf"], at * Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3.ZERO)); _hold("oak_wood", look["oak_wood"], at * Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3.ZERO))
	if cut:
		_hold("cube", _c("a8a4ac", shade), at * Transform3D(Basis.from_scale(Vector3(34.4, 0.5, 34.4)), Vector3(0, 0, 0)))
		_hold("cube", Looks.shader("ber_cut.gdshader"), at * Transform3D(Basis.from_scale(Vector3(33.6, 13, 33.6)), Vector3(0, -6.7, 0)))
		for k in 4: var c := Vector3([-16, 16, 16, -16][k], 0.2, [16, 16, -16, -16][k]); _hold_all("gaslamp", at * Transform3D(Basis(Vector3.UP, k), c))
func _town() -> void:
	var n := 0
	for z: float in ROWS:
		for x: float in COLS:
			n += 1
			if Vector2(x, z) in PITS: continue
			_block(Transform3D(Basis.IDENTITY, Vector3(x, 0, z)), n); placed.append([x, z, 0.0, 16.0, 16.0, 0.0])
	_bridge()
	for r in RISING:
		var at := Transform3D(Basis.from_euler(r[2]), r[1]); _block(at, 31 + r[0] * 7, true)
		for k in [[-15, 15], [15, 15], [15, -15], [-15, -15]]: _chain(at * Vector3(k[0], 0.5, k[1]), at * Vector3(0, 46, 0), 0.62)
		_chain(at * Vector3(0, 46, 0), HANDS[r[3]], 1.0)
	put("colgate", Vector3(0, 0, 68))
	put("tram", Vector3(4.6, 0.05, 52)); put("tram", Vector3(-4.6, 0.05, -30), 0.0)
	for s in [-1.0, 1.0]:
		for i in 12: var z := 107.0 - i * 15.0; if absf(z - 68.0) > 9.0: _on("gaslamp", s * 8.2, z, PI / 2); _on("gaslamp", s * 47.0, z, 0.0) if absf(absf(z - 24.0) - 22.0) > 18.0 and absf(z + 42.0) > 18.0 else null
		for z in [106.0, 82.0, 53.0]: _oak(s * 10.2, z, 0.62)
		for i in 6: _oak(s * (22.0 + i * 9.0), -66.0, 0.95)
		for i in 5: _on("gaslamp", s * (12.0 + i * 13.0), -71.0, 0.0, 1.2)
	for c in [[10.5, 24.0], [-10.5, 24.0], [-10.5, 68.0]]: _on("poster", c[0] * 1.6, c[1] - 4.8)
	for c in [["crate", -13.0, 27.0, 0.3], ["barrel", -14.6, 27.4, 0.0], ["hoops", -14.6, 27.4, 0.0], ["baskets", -15.8, 26.8, 1.0], ["crate", -17.4, 27.2, 0.8]]: _on(c[0], c[1], c[2], c[3], 1.2)
	put("sign", Vector3(-12.2, 3.2, 21.6), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-12.2, 0.0, 21.0))      # here monsters are exchanged
	for l in [[0, 5, 96, 24], [0, 5, 46, 24], [0, 5, 14, 24], [0, 5, -24, 24], [-20, 6, -70, 30], [20, 6, -70, 30], [47, 5, -20, 22], [-47, 5, -20, 22]]: _light(Vector3(l[0], l[1], l[2]), l[3], 0.6, "ffb060")
## The only way in: a bridge of stone out of the clouds, with lamps and the tram's rails.
func _bridge() -> void:
	var stone := _c("8c8894", shade); var dark := _c("6c6880", shade)
	for i in 12:
		var z: float = EDGE[3] + 12.0 + i * 24.0
		_box(Vector3(-9, -2.2, z - 12.0), Vector3(9, 0, z + 12.0), stone)
		for s in [-1.0, 1.0]: _box(Vector3(s * 8.7 - 0.4, 0, z - 12.0), Vector3(s * 8.7 + 0.4, 1.2, z + 12.0), dark); _on("gaslamp", s * 7.4, z, s * PI / 2)
		_box(Vector3(-7, -112, z + 9.0), Vector3(7, -2, z + 15.0), dark)
	for s in [-1.0, 1.0]:                                   # a rail along the town's edge
		_box(Vector3(s * 93.4 - 0.4, 0, EDGE[2]), Vector3(s * 93.4 + 0.4, 1.3, EDGE[3]), dark); _box(Vector3(minf(s * 9.0, s * 93.8), 0, EDGE[3] - 0.9), Vector3(maxf(s * 9.0, s * 93.8), 1.3, EDGE[3] - 0.1), dark)
func _oak(x: float, z: float, size: float) -> void: _on("oak", x, z, x + z, size)

func _chain(a: Vector3, b: Vector3, size: float) -> void:
	var way := b - a; var n := maxi(1, roundi(way.length() / (6.1 * size))); var y := way.normalized(); var x := (Vector3.UP.cross(y) if absf(y.y) < 0.97 else Vector3.RIGHT.cross(y)).normalized(); var turn := Basis(x, y, x.cross(y))
	for i in n: _hold("bigchain", look["bigchain"], Transform3D(turn * Basis(Vector3.UP, PI / 2 * (i % 2)) * Basis.from_scale(Vector3.ONE * size), a + way * (i + 0.5) / n))
func _judge() -> void:
	put("judge", JUDGE)
	for i in 2:
		var tilt := Transform3D(Basis(Vector3.BACK, [0.05, -0.04][i]), PANS[i]); _hold_all("pan", tilt)
		for k in 4: var a := PI / 4 + k * PI / 2; _chain(tilt * Vector3(44 * sin(a), 5, 44 * cos(a)), HANDS[i] - Vector3(0, 4, 0), 1.15)
	var low := Transform3D(Basis(Vector3.BACK, -0.04), PANS[1] + Vector3(0, -4, 0)); var high := Transform3D(Basis(Vector3.BACK, 0.05), PANS[0] + Vector3(0, -4, 0))
	_block(high * Transform3D(Basis(Vector3.UP, 0.4), Vector3(2, 11, 0)), 12, true)
	_hold_all("dom", low * Transform3D(Basis.from_euler(Vector3(0.05, -0.35, 0.09)) * Basis.from_scale(Vector3.ONE * 1.15), Vector3(-4, 3.5, 6)))
	for k in 9:                                             # houses heaped up around the cathedral
		var a := 0.4 + k * 0.72; var kind: String = ["row_a", "nook_a", "row_c", "row_b", "nook_b"][k % 5]
		_hold_in(kind, low * Transform3D(Basis.from_euler(Vector3(0.28 * cos(a * 2.0), a + 0.4 * sin(k * 2.0), 0.24 * sin(k * 1.7))), Vector3(29 * sin(a), 4.0 + 2.0 * (k % 2), 29 * cos(a))), _c("b05840" if kind == "row_c" else WALLS[k % 6], shade))
