extends "res://showcase/townkit.gd"
## The city of Severity, the sixth, a design: the home of the new power that wants to rule the world with its monsters. It has no landmark: the whole city is the landmark.
## Every building is a hooded giant of concrete with thousands of lit windows, and they all stand round one pit and look down into it. Some lean on swords as high as towers; others hold their robe open, and in it stands a smaller giant, and in that one a smaller still: houses inside houses.
## In the pit monsters are made to fight; those that wait hang over it in cages. You come down the street from +Z. The street is at y = 0, the floor of the pit at LOW.

const PIT := Vector3(0, 0, -60)
const LOW := -4.8
const ROOM := 31.0                                    # from the middle of the pit to its steps: open, for a fight
const RINGS := [[74.0, 11, 0.52, 0.0], [118.0, 13, 0.80, 0.5], [178.0, 15, 1.16, 0.0], [262.0, 18, 1.55, 0.5]]      # how far from the pit, how many giants, how large, how far turned
var shade := Color(0.50, 0.51, 0.62)

func ground(x: float, z: float) -> float:
	var r := Vector2(x - PIT.x, z - PIT.z).length(); return LOW if r < ROOM else (0.0 if r > 37.4 else LOW + 1.2 * ceilf((r - ROOM) / 1.6))

func _hold(key: String, mat: Material, at: Transform3D) -> void:
	if visited: return super(key, mat, at)
	var wide := 90.0 if at.basis.y.length() > 0.45 and at.origin.y < 1.0 and ("guard" in key or "farone" in key or "keeper" in key) else CELL; var k := [key, mat, floori(at.origin.x / wide), floori(at.origin.z / wide) + (1000 if wide > CELL else 0)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)

func _ready() -> void:
	_air()
	_load(["severity", "berlin", "props", "things", "railtown"])
	_looks()
	_land()
	_giants()
	_street()
	_chains()
	_draw_herd()
	for m in get_children():
		if not m is MultiMeshInstance3D: continue
		var n := String(m.get_meta("what"))
		if n.get_slice("_", n.get_slice_count("_") - 1) in ["lit", "trim", "dark", "glow", "slit", "fire", "mark", "stone", "floor"]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for b in moving: b[0].rotation = Vector3(0.05 * sin(clock * 0.8 + b[1]), b[2] + 0.2 * sin(clock * 0.3 + b[1]), 0.05 * cos(clock * 0.7 + b[1]))
	for p in people:
		if p.is_node_ready(): p.animate(dt)

func _air() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = Looks.shader("sev_sky.gdshader")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("4c4a50")
	env.fog_depth_begin = 90.0
	env.fog_depth_end = 520.0
	env.fog_density = 0.62
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -34, 0)
	sun.light_color = Color("e8e4e8")
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.shadow_blur = 0.6
	sun.directional_shadow_max_distance = 130.0
	add_child(sun)

func _glow(tint: String, power := 1.2) -> Material:
	if not mixed.has([tint, power]): mixed[[tint, power]] = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return mixed[[tint, power]]
func _looks() -> void:
	var iron := _c("30313c", shade, {"gloss": 0.5}); var rock := Looks.shader("sev_stone.gdshader")
	var kind := {"": rock, "trim": _c("d0ccc8", Color(0.74, 0.72, 0.78)), "dark": _c("15151e", shade), "slit": _glow("ff7a28", 1.7), "iron": iron, "steel": _c("a4aab8", shade, {"gloss": 1.0}), "skin": _c("74767f", shade), "lit": _glow("ffb856", 1.25), "floor": _glow("e08838", 0.75), "glow": _glow("ffd488", 1.5), "wall2": _c("b4b6be", Color(0.70, 0.70, 0.78)), "wall3": _c("7c7e88", Color(0.70, 0.70, 0.78)), "roof": _c("4a4c58", Color(0.66, 0.66, 0.76)), "stone": _c("5c5e68", shade), "fire": _glow("ff6a1c", 1.4), "mark": _glow("ff7a28", 1.3)}
	for n: String in parts:
		for k: String in ["guard_a", "guard_b", "guard_c", "keeper_a", "keeper_b", "keeper_c", "farone_a", "farone_b", "farone_c", "nest_a", "nest_b", "nest_c", "nest_d", "cage", "pit", "brazier", "warflag", "spike"]:
			var part := n.trim_prefix(k).trim_prefix("_")
			if (n == k or n.begins_with(k + "_")) and kind.has(part): look[n] = kind[part]
	for k in "abcd": look["nest_" + k] = _c("9a9ca6", Color(0.66, 0.67, 0.76))
	look.merge({"cage": iron, "pit": _c("5c5d66", shade), "spike": iron, "warflag": _c("22222c", shade), "bigchain": _c("50525e", shade, {"gloss": 0.7}), "sign": iron, "sign_paw": _glow("ffb856", 1.2), "post": iron, "crate": _c("6c625c", shade), "barrel": _c("5c5454", shade), "hoops": iron, "beam": iron}, true)

func _land() -> void:
	var g := MeshInstance3D.new(); g.mesh = PlaneMesh.new(); g.mesh.size = Vector2(1400, 1400); g.position = PIT; g.material_override = Looks.shader("sev_ground.gdshader"); add_child(g)
	var f := MeshInstance3D.new(); f.mesh = PlaneMesh.new(); f.mesh.size = Vector2(66, 66); f.position = PIT + Vector3(0, LOW, 0); f.material_override = Looks.shader("sev_ground.gdshader", {"low": 1.0}); add_child(f)
	put("pit", PIT)

## A giant that looks towards the pit or the street. Those that hold their robe open have others inside.
func _giant(at: Transform3D, size: float, i: int, open: bool, deep := 0) -> void:
	var big := at * Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO); _hold_all(("keeper_" if open else "guard_") + "abc"[i % 3], big)
	if not open: return
	if deep < 2 and size > 0.2: _giant(big * Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 3.0)), Vector3(0, 0.6, 2.0)), 0.50, i + 1, true, deep + 1)
	else: _hold_all("nest_" + "bd"[i % 2], big * Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3(0, 0.4, 2)))
func _giants() -> void:
	var n := 0
	for ring in RINGS:
		for k in int(ring[1]):
			n += 1; var a: float = (k + ring[3]) * TAU / ring[1]; if ring[0] < 100.0: a = 0.42 + (TAU - 0.84) * k / (ring[1] - 1.0)
			var at := Vector3(ring[0] * sin(a), 0, PIT.z + ring[0] * cos(a)); var half: float = 30.0 * ring[2]
			if absf(at.x) < half + 11.0 and at.z > 0.0: continue
			var size: float = ring[2] * (1.0 + 0.10 * sin(n * 2.3)); var turn := Transform3D(Basis(Vector3.UP, a + PI) * Basis(Vector3.RIGHT, 0.045), at)
			if ring[0] > 250.0: _hold_all("farone_" + "abc"[n % 3], turn * Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO))
			else: _giant(turn, size, n, k % 2 == (1 if ring[0] < 100.0 else 0))
			placed.append([at.x, at.z, a, half * 0.8, half * 0.8, 0.0])
	for s: float in [-1.0, 1.0]:                              # along the street
		for i in 5:
			var z := 34.0 + i * 31.0; var size := 0.50 + 0.10 * i + 0.05 * sin(i * 2.0 + s); var x := s * (13.0 + 27.0 * size); n += 1
			_giant(Transform3D(Basis(Vector3.UP, -s * PI / 2 - s * 0.10) * Basis(Vector3.RIGHT, 0.05), Vector3(x, 0, z)), size, i + int(s) + 2, (i + int(s > 0.0)) % 2 == 0); placed.append([x, z, 0.0, 20.0 * size, 24.0 * size, 0.0])

func _street() -> void:
	var wide := {"nest_a": 6.7, "nest_b": 5.7, "nest_c": 8.2, "nest_d": 4.6}
	for s: float in [-1.0, 1.0]:
		for i in 6:                                          # small houses between the feet
			var z := 18.5 + i * 31.0; var kind: String = ["nest_b", "nest_a", "nest_c", "nest_d"][(i + int(s > 0.0) * 2) % 4]; put(kind, Vector3(s * 16.0, 0, z), -s * PI / 2, 0.9); placed.append([s * 16.0, z, 0.0, 4.0, wide[kind], 0.0])
			_on("brazier", s * 9.6, z + 8.5); _on("spike", s * 8.6, z - 8.6, i); if i % 2 == 0: _on("spike", s * 7.0, z - 10.6, i + 2.0, 0.8)
			if i < 4: _light(Vector3(s * 8.6, 4.4, z + 8.5), 16.0, 0.7, "ff9040")
		for i in 9: var a := s * (0.34 + i * 0.33); _on("brazier", 41.6 * sin(a), PIT.z + 41.6 * cos(a), 0.0, 1.2)
		for i in 8:                                          # and round the pit
			var a := s * (0.58 + i * 0.335); var r := 53.0 + 4.0 * (i % 2); put("nest_" + "dabd"[i % 4], Vector3(r * sin(a), 0, PIT.z + r * cos(a)), a + PI, 0.72)
	for c in [[-15.0, 36.0], [18.0, 98.0]]: put("warflag", Vector3(c[0], 34.0 + absf(c[0]) * 0.4, c[1] - 14.0), 0.0, 1.2)
	for i in 7: var a := PI + (i - 3) * 0.50; put("warflag", Vector3(47.0 * sin(a), 27.0, PIT.z + 47.0 * cos(a)), a + PI, 0.95); _beam(Vector3(47.5 * sin(a), 0, PIT.z + 47.5 * cos(a)), Vector3(47.5 * sin(a), 28.0, PIT.z + 47.5 * cos(a)), 0.4, "30313c")
	put("sign", Vector3(-9.4, 3.2, 14.6), 0.5, 1.5, {"_moon": null}); put("post", Vector3(-9.4, 0.0, 14.0))      # here monsters are exchanged
	for c in [["crate", -10.4, 11.0, 0.3], ["crate", 10.6, 74.0, 0.8], ["barrel", 10.8, 45.0, 0.0], ["hoops", 10.8, 45.0, 0.0], ["crate", -10.8, 42.4, 0.6]]: _on(c[0], c[1], c[2], c[3], 1.3)
	for b in [[-88, 118, -120, 0.7], [96, 130, -96, -0.5], [-60, 70, 40, 1.4], [64, 84, 70, -1.7]]: _search(Vector3(b[0], b[1], b[2]), Vector3(30.0 * sin(b[3] * 3.0), 0, PIT.z + 30.0 * cos(b[3] * 2.0)))
func _search(a: Vector3, b: Vector3) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var y := (b - a); var x := y.cross(Vector3.UP).normalized(); var z := x.cross(y).normalized()
	for j in 2: for i in 21: var t := i * TAU / 20.0; var out := x * cos(t) + z * sin(t); st.set_normal(out); st.set_uv(Vector2(0, j)); st.add_vertex(a + y * j + out * [0.8, 9.0][j])
	for i in 20: for k in [i, i + 21, i + 1, i + 1, i + 21, i + 22]: st.add_index(k)
	_mesh(st, Looks.shader("sev_beam.gdshader")).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _chain(a: Vector3, b: Vector3, size: float, sag := 0.0) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / (6.1 * size))); var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
	for i in n:
		var p: Vector3 = at.call(float(i) / n); var q: Vector3 = at.call((i + 1.0) / n); var y := (q - p).normalized(); var x := (Vector3.UP.cross(y) if absf(y.y) < 0.97 else Vector3.RIGHT.cross(y)).normalized(); _hold("bigchain", look["bigchain"], Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.UP, PI / 2 * (i % 2)) * Basis.from_scale(Vector3.ONE * size), (p + q) / 2.0))
func _cage(at: Vector3, i: int, size: float, who := "") -> void:
	var node := Node3D.new(); node.position = at; add_child(node); moving.append([node, i * 1.7, i * 1.1]); put("cage", Vector3(0, -12.0 * size, 0), 0.0, size, {}, node)
	if who != "": var body := add_body(who, 0, 0, i, size * 1.5, 0.0); body.reparent(node, false); body.position = Vector3(0, -11.7 * size, 0)
func _chains() -> void:
	for i in 4:                                              # over the pit, from giant to giant
		var a := 0.55 + i * 0.78; var r := 66.0; var y := 47.0 + 5.0 * (i % 3); var p := PIT + Vector3(r * sin(a), y, r * cos(a)); var q := PIT + Vector3(-r * sin(a + 0.4), y + 4.0, -r * cos(a + 0.4)); _chain(p, q, 0.42, 9.0)
		for t in ([0.30, 0.72] if i % 2 else [0.45]): var c := p.lerp(q, t) - Vector3(0, 36.0 * t * (1.0 - t), 0); var low: float = 9.0 + 5.0 * ((i * 2 + int(t * 10.0)) % 3); _chain(c, c - Vector3(0, low, 0), 0.30); _cage(c - Vector3(0, low, 0), i, 0.95, ["kilnip", "", "sodger", "", "reeleon", ""][i] if t < 0.5 else "")
	for i in [0, 2, 4]: var z: float = 30.0 + i * 30.0; var y: float = 30.0 + 7.0 * i; _chain(Vector3(-16.0 - 3.0 * i, y, z), Vector3(16.0 + 3.0 * i, y + 5.0, z - 12.0), 0.36, 4.0); var x := 5.0 if i % 2 else -4.5; var top := Vector3(x, y - 1.6, z - 6.0 - x * 0.35); _chain(top, top - Vector3(0, 6.0 + 4.0 * i, 0), 0.28); _cage(top - Vector3(0, 6.0 + 4.0 * i, 0), i + 9, 0.85, "kilnip" if i == 1 else "")
