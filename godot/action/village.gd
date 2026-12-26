extends Node3D
## The village under the arches: the ruined hall, its houses and gardens, and the spring behind it.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const DIR := "res://showcase/"
## Where you can walk: the gate, the hall, the way through its far end and the court of the spring. x, z, width, depth.
const LAND := [Rect2(-1.9, -66, 3.8, 6), Rect2(-13.1, -101.8, 26.2, 37), Rect2(-2.2, -106, 4.4, 5), Rect2(-13.5, -127, 27, 22.4)]
const HALL := Rect2(-14.4, -103, 28.8, 40)
const COURT := Rect2(-13.5, -127, 27, 22.4)
const GATE := Vector3(0, 0, -63)
const SPRING := Vector3(0, 0, -124.6)
const BAYS := [-68.6, -78.3, -88.0, -97.7]
const LONG := 1.08           # the bays are stretched a little to fill the hall
## kind, x, z, turn: every house faces the lane
const HOUSES := [["cottage", 9.6, -69.4, -1.62], ["inn", -9.4, -78.4, 1.57], ["tank", 9.4, -79.2, -1.25], ["taller", -9.9, -88.6, 1.62], ["cottage", 9.9, -89.4, -1.52], ["cottage", -9.7, -97.4, 1.70], ["taller", 9.8, -98.2, -1.72]]
const SIZES := {"cottage": Vector3(1.85, 3.4, 1.45), "taller": Vector3(1.55, 4.1, 1.45), "inn": Vector3(2.85, 5.6, 1.9), "tank": Vector3(1.8, 4.2, 1.8)}
## kind, x, z, turn, size
const THINGS := [["cabbage_bed", -7.4, -67.0, 0.05, 1.0], ["pumpkin_bed", -7.6, -69.4, -0.04, 1.0], ["cabbage_bed", -10.6, -67.2, 0.02, 1.0], ["pumpkin_bed", 6.6, -100.0, 0.1, 1.0], ["cabbage_bed", -6.4, -100.2, -0.06, 1.0],
	["pot", -7.0, -76.2, 0.0, 1.0], ["pot", -7.0, -80.6, 1.0, 1.0], ["pot", 7.6, -67.3, 2.0, 0.9], ["pot", -7.7, -87.0, 0.5, 0.9], ["pot", 7.7, -91.4, 0.3, 1.0], ["pot", -2.7, -65.6, 0.3, 1.2], ["pot", 2.7, -65.6, 1.3, 1.2], ["pot", 7.8, -96.2, 0.3, 0.9],
	["barrel", -7.3, -74.9, 0.0, 1.0], ["barrel", -7.6, -74.0, 0.6, 0.9], ["barrel", 8.2, -71.9, 0.0, 1.0], ["barrel", -8.0, -99.8, 0.0, 1.0], ["barrel", 5.0, -84.0, 0.0, 0.95],
	["table", -5.6, -82.6, 0.0, 1.0], ["bench", -5.6, -83.7, 0.0, 0.9], ["bench", -5.6, -81.5, 3.1, 0.9], ["bench", 5.4, -92.4, -2.7, 1.0], ["bench", -3.9, -92.3, 2.4, 1.0], ["stall", 6.6, -85.2, -1.35, 1.0],
	["fence", 6.4, -83.0, 0.05, 1.0], ["fence", 8.4, -83.1, 0.05, 1.0], ["fence", 10.4, -83.2, 0.05, 1.0], ["fence", 6.4, -76.0, -0.1, 1.0], ["fence", 8.4, -75.8, -0.1, 1.0], ["fence", 10.4, -75.6, -0.1, 1.0], ["hay", 9.8, -82.2, 0.4, 1.0], ["hay", 10.9, -76.6, 1.2, 1.1], ["hay", 8.6, -76.6, -0.3, 0.9],
	["fence", -6.0, -70.9, 0.0, 1.0], ["fence", -8.0, -70.9, 0.0, 1.0], ["fence", 7.6, -101.4, 0.0, 1.0]]
const BLOCKS := {"cabbage_bed": [Vector2(1.2, 0.68), 0.5], "pumpkin_bed": [Vector2(1.2, 0.68), 0.8], "pot": [0.34, 0.8], "barrel": [0.36, 0.9], "table": [0.62, 0.75], "bench": [Vector2(0.85, 0.24), 0.45], "stall": [Vector2(1.2, 0.55), 1.0], "fence": [Vector2(1.0, 0.08), 0.8], "hay": [Vector2(0.52, 0.44), 0.85]}
const MADE_OF := {"cabbage_bed": ["bed", "soil", "cabbages"], "pumpkin_bed": ["bed", "soil", "pumpkins", "vines"], "pot": ["pot", "shrub", "blooms"], "barrel": ["barrel", "hoops"], "stall": ["stall", "awning", "produce", "baskets"]}
## Strings of lanterns and washing lines: from, to, how far they sag.
const STRINGS := [[Vector3(-12.9, 5.2, -73.4), Vector3(12.9, 5.0, -73.4), 1.3], [Vector3(-12.9, 5.0, -83.1), Vector3(12.9, 5.2, -83.1), 1.4], [Vector3(-12.9, 5.2, -92.9), Vector3(12.9, 5.0, -92.9), 1.3], [Vector3(-7.2, 4.4, -80.9), Vector3(3.4, 4.0, -88.0), 0.8], [Vector3(3.4, 4.0, -88.0), Vector3(-8.2, 3.6, -88.6), 0.7]]
const WASHING := [[Vector3(-12.0, 2.45, -71.6), Vector3(-5.4, 2.45, -72.3)], [Vector3(4.6, 2.45, -95.0), Vector3(10.6, 2.45, -94.2)]]
## who, x, z, turn
const PEOPLE := [["olla", -6.0, -78.4, 1.35], ["tamsin", 5.9, -79.6, -1.3], ["wenna", 3.0, -101.0, 0.1]]

## The rack with the Act 2 weapons, until the towns they belong to are built. It faces the lane.
const RACK := Vector3(5.4, 0, -71.7)
const ON_RACK := ["sword", "fire", "ice", "volt", "leaf", "rock", "scythe"]

var rack := Node3D.new()     # the weapons on it
var world
var parts := {}
var look := {}
var people := {}
var barrier: Array = []      # the fence Rook keeps across the gate
var water: Array = []        # shown once the spring runs again
var clock := 0.0

func build(in_world) -> void:
	world = in_world
	parts = load_parts()
	look = looks()
	_hall()
	for h in HOUSES:
		var names: Array = parts.keys().filter(func(n): return n == h[0] or n.begins_with(h[0] + "_"))
		var made := _put(names, Vector3(h[1], 0, h[2]), h[3])
		var size: Vector3 = SIZES[h[0]]
		_solid({"p": Vector2(h[1], h[2]), "h": Vector2(size.x, size.z), "a": -h[3], "tall": size.y} if h[0] != "tank" else {"p": Vector2(h[1], h[2]), "r": size.x, "tall": size.y}, made)
	for t in THINGS:
		var made := _put(MADE_OF.get(t[0], [t[0]]), Vector3(t[1], 0, t[2]), t[3], t[4])
		var b: Array = BLOCKS[t[0]]
		var s := {"p": Vector2(t[1], t[2]), "tall": b[1] * t[4]}
		if b[0] is Vector2: s.merge({"h": b[0] * t[4], "a": -t[3]})
		else: s.r = b[0] * t[4]
		_solid(s, made if t[0] == "stall" else [])
	_rack()
	_sign("sign_moon", Vector3(-7.35, 3.05, -76.2), 0.0)
	_sign("sign_paw", Vector3(6.4, 2.42, -76.9), -0.35, true)
	_close()
	_spring()
	flow(false)
	for s in STRINGS: _lanterns(s[0], s[1], s[2])
	for w in WASHING: _washing(w[0], w[1])
	for p in PEOPLE:
		var body := Person.new()
		body.who = p[0]
		body.position = Vector3(p[1], 0, p[2])
		body.rotation.y = p[3]
		add_child(body)
		people[p[0]] = body
		_solid({"p": Vector2(p[1], p[2]), "r": 0.34, "tall": 1.0})

func _rack() -> void:
	var Held := preload("res://showcase/held.gd")
	if Held.looks.is_empty(): Held.looks = Held.Arms.materials()
	var wood: Material = Looks.toon({"tint": Color("8a5a38"), "shade": Color(0.56, 0.44, 0.62)})
	var stand := Node3D.new()
	stand.position = RACK
	stand.rotation.y = -PI / 2                     # its front, +z, looks across the lane
	add_child(stand)
	for b in [[Vector3(-1.75, 0.65, 0), Vector3(0.12, 1.3, 0.12)], [Vector3(1.75, 0.65, 0), Vector3(0.12, 1.3, 0.12)], [Vector3(0, 1.12, 0), Vector3(3.7, 0.09, 0.09)], [Vector3(0, 0.12, 0.16), Vector3(3.6, 0.12, 0.34)], [Vector3(-1.75, 0.06, 0), Vector3(0.14, 0.12, 0.8)], [Vector3(1.75, 0.06, 0), Vector3(0.14, 0.12, 0.8)]]:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = b[1]
		m.position = b[0]
		m.material_override = wood
		stand.add_child(m)
	stand.add_child(rack)
	for k in ON_RACK.size():
		var gear: Node = load("res://showcase/arms_%s.glb" % ON_RACK[k]).instantiate()
		var whole: Mesh = gear.find_children("*", "MeshInstance3D", true, false)[0].mesh
		gear.free()
		var m := MeshInstance3D.new()
		m.mesh = Held.part(whole, func(n): return not n.begins_with("shield"), Held.Arms.GRIP)
		var low := -m.mesh.get_aabb().end.z                     # the end of its hilt stands on the board
		m.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.14), Vector3(-1.5 + 0.5 * k, 0.19 - low, 0.27))
		m.visibility_range_end = 30.0
		rack.add_child(m)
	_solid({"p": Vector2(RACK.x, RACK.z), "h": Vector2(0.3, 1.85), "a": 0.0, "tall": 1.3})

func _solid(s: Dictionary, made := []) -> void:
	if not made.is_empty(): s.merge({"node": made, "gone": 0.0})
	world.solids.append(s)

func _put(names: Array, at: Vector3, turn := 0.0, size := 1.0, under: Node3D = null) -> Array:
	var made := []
	for n in names:
		var m := MeshInstance3D.new()
		m.mesh = parts[n]
		m.material_override = look[n]
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		(under if under else self).add_child(m)
		made.append(m)
	return made

func _hall() -> void:
	var gate := _put(["gate"], GATE)
	for s in [-1, 1]: _solid({"p": Vector2(s * 4.95, GATE.z), "h": Vector2(2.65, 0.9), "a": 0.0, "tall": 6.0}, gate)
	for i in BAYS.size():
		for s in [-1, 1]:
			var broken: bool = [i, s] in [[1, 1], [3, -1]]
			var made := _put(["bay_broken" if broken else "bay"], Vector3(s * 14.5, 0, BAYS[i]), -s * PI / 2)
			made[0].scale = Vector3(LONG, 1, 1)
			for e in [-1, 1]: _solid({"p": Vector2(s * 14.5, BAYS[i] + e * 4.4 * LONG), "h": Vector2(1.3, 0.95), "a": 0.0, "tall": 5.4}, made)
			if (i + s) % 2 == 0 and not broken: _put(["ivy"], Vector3(s * 13.75, 10.3, BAYS[i] + 1.4), -s * PI / 2, 1.25)
	for r in [["rib", -73.4], ["rib_broken", -83.1], ["rib", -92.9]]: _put([r[0]], Vector3(0, 0, r[1]), 0.0, 1.07)
	var rose := _put(["rose"], Vector3(0, 0, -103))
	for x in [[-4.6, 0.55, 2.2], [4.6, 0.55, 2.2], [-11.4, 3.1, 0.9], [11.4, 3.1, 0.9]]: _solid({"p": Vector2(x[0] * 0.97, -103), "h": Vector2(x[1] if x[1] > 1 else 1.0, 0.95), "a": 0.0, "tall": 5.5}, rose)
	for x in [-6.6, 6.6]: _solid({"p": Vector2(x, -103), "h": Vector2(1.8, 0.5), "a": 0.0, "tall": 0.8})      # the side doors are blocked by a low wall
	_put(["spring"], SPRING)
	_solid({"p": Vector2(SPRING.x, SPRING.z), "r": 2.95, "tall": 0.7})
	_solid({"p": Vector2(SPRING.x, SPRING.z - 2.75), "h": Vector2(1.6, 0.6), "a": 0.0, "tall": 4.0})

## Fences across the gate until Rook lets you in.
func _close() -> void:
	for x in [-1.05, 1.05]: barrier.append_array(_put(["fence"], Vector3(x, 0, GATE.z + 0.2), 0.0, 1.05))
	world.solids.append({"p": Vector2(0, GATE.z + 0.2), "h": Vector2(2.4, 0.25), "a": 0.0, "tall": 1.0, "gate": true})

func open_gate() -> void:
	if barrier.is_empty(): return
	world.solids = world.solids.filter(func(s): return not s.has("gate"))
	for i in 2:
		barrier[i].position = Vector3([-2.15, 2.15][i], 0, GATE.z - 1.3)
		barrier[i].rotation.y = PI / 2
	barrier.clear()

## Water falls from the stone face into the basin.
func _spring() -> void:
	var pool := MeshInstance3D.new()
	pool.mesh = PlaneMesh.new()
	pool.mesh.size = Vector2(4.7, 4.7) * 1.15
	pool.position = SPRING + Vector3(0, 0.40, 0)
	pool.material_override = ShaderMaterial.new()
	pool.material_override.shader = load("res://action/water.gdshader")
	add_child(pool)
	water.append(pool)
	for k in [[0.15, "bff0f8", 1.0], [0.08, "f2feff", 1.1]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 12:
			var ends := []
			for t in [i / 12.0, (i + 1) / 12.0]:
				var c := SPRING + Vector3(0, 1.92 - 1.50 * t * t, -2.15 + 0.85 * t)
				ends.append([c - Vector3(k[0] * (1.0 + t), 0, 0), c + Vector3(k[0] * (1.0 + t), 0, 0), c + Vector3(0, 0.04, k[0] * 0.9)])
			for v in [[0, 0], [0, 2], [1, 0], [1, 0], [0, 2], [1, 2], [0, 2], [0, 1], [1, 2], [1, 2], [0, 1], [1, 1]]: st.add_vertex(ends[v[0]][v[1]])
		var fall := MeshInstance3D.new()
		fall.mesh = st.commit()
		var look_of := Looks.shader("glow.gdshader", {"tint": Color(k[1]), "power": k[2]})
		look_of.shader = look_of.shader.duplicate()
		look_of.shader.code = look_of.shader.code.replace("render_mode unshaded", "render_mode cull_disabled, unshaded")
		fall.material_override = look_of
		fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fall)
		water.append(fall)

func flow(on: bool) -> void:
	for w in water: w.visible = on
	world.outskirts.flow(on)

func _sign(face: String, at: Vector3, turn: float, on_post := false) -> void:
	_put(["sign", face], at, turn)
	if on_post:
		_put(["post"], Vector3(at.x, 0, at.z) - Basis(Vector3.UP, turn + PI / 2) * Vector3(0, 0, 0.36), turn + PI / 2, 1.0)
		_solid({"p": Vector2(at.x, at.z) - Vector2(cos(turn), -sin(turn)) * 0.36, "r": 0.1, "tall": 2.4})
	else: _rope(at + Vector3(-0.75, 0.06, 0), at + Vector3(0.6, 0.06, 0), 0.0, 0.03)

func _rope(a: Vector3, b: Vector3, sag: float, thick := 0.018) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 1 if sag == 0.0 else 14
	for i in n:
		var p := hang(a, b, sag, float(i) / n)
		var q := hang(a, b, sag, float(i + 1) / n)
		var side := (q - p).cross(Vector3.UP).normalized() * thick
		for k in [[side, Vector3.UP * thick], [Vector3.UP * thick, -side], [-side, Vector3.DOWN * thick], [Vector3.DOWN * thick, side]]:
			for v in [p + k[0], q + k[0], q + k[1], p + k[0], q + k[1], p + k[1]]: st.add_vertex(v)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = Looks.shader("glow.gdshader", {"tint": Color("4a3434"), "power": 0.8})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

static func hang(a: Vector3, b: Vector3, sag: float, t: float) -> Vector3: return a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)

func _lanterns(a: Vector3, b: Vector3, sag: float) -> void:
	_rope(a, b, sag)
	var n := roundi(a.distance_to(b) / 2.7)
	for i in range(1, n):
		var made := _put(["lantern", "lantern_glow"], hang(a, b, sag, float(i) / n), i * 1.3, 1.25 if i % 2 else 1.0)
		made[1].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.light_color = Color("ffb45a")
	light.omni_range = 8.0
	light.light_energy = 0.55
	light.position = hang(a, b, sag, 0.5) + Vector3.DOWN * 0.6
	add_child(light)

## Shirts, sheets and socks on a line between two posts.
func _washing(a: Vector3, b: Vector3) -> void:
	for p in [a, b]:
		_put(["post"], Vector3(p.x, 0, p.z), 0.4)
		_solid({"p": Vector2(p.x, p.z), "r": 0.1, "tall": 2.4})
	_rope(a, b, 0.16)
	var along := (b - a).normalized()
	var far := a.distance_to(b)
	var t := 0.45
	var i := 0
	var cloths := [["f6efe0", 1.25, 1.15], ["e8705a", 0.62, 0.72], ["7fb8c8", 0.85, 1.0], ["f2c25a", 0.45, 0.5], ["f6efe0", 1.05, 1.2], ["8fae6a", 0.7, 0.8]]
	while t < far - 0.6:
		var c: Array = cloths[i % cloths.size()]
		var wide: float = minf(c[1], far - 0.4 - t)
		var m := MeshInstance3D.new()
		m.mesh = _cloth(wide, c[2])
		m.material_override = Looks.toon({"tint": Color(c[0]), "shade": Color(0.58, 0.52, 0.70), "rim": 0.0, "cloth": 0.16}, false)
		m.position = hang(a, b, 0.16, (t + wide * 0.5) / far)
		m.rotation.y = -atan2(along.z, along.x)
		add_child(m)
		t += wide + 0.16
		i += 1

func _cloth(wide: float, long: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y in 6:
		for x in 6:
			for v in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var u := Vector2(x + v[0], y + v[1]) / 6.0
				st.set_uv(Vector2(u.x, u.y * long))
				st.set_normal(Vector3(0, 0, 1))
				st.add_vertex(Vector3((u.x - 0.5) * wide, -u.y * long, 0.02 * sin(u.x * 9.0) * u.y))
	return st.commit()

## The people breathe and look at you when you are close.
func animate(dt: float, hero: Vector3) -> void:
	for who in people:
		var p: Node3D = people[who]
		var d := hero - p.position
		if d.length() > 45.0: continue
		var rest: float = PEOPLE.filter(func(x): return x[0] == who)[0][3]
		p.rotation.y = lerp_angle(p.rotation.y, atan2(d.x, d.z) if d.length() < 4.5 else rest, 1.0 - exp(-dt * 4.0))
		p.animate(dt)

static func load_parts() -> Dictionary:
	var parts := {}
	for file in ["hall", "houses", "things"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
		scene.free()
	return parts

## The colours of every part.
static func looks() -> Dictionary:
	var c := func(tint: String, shade: Color, more := {}) -> ShaderMaterial:
		var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
		p.merge(more, true)
		return Looks.toon(p, true, 1.6)
	var warm := Color(0.60, 0.50, 0.62)
	var cool := Color(0.52, 0.52, 0.72)
	var leaf := Color(0.44, 0.58, 0.62)
	var stone: ShaderMaterial = c.call("cbbda6", cool, {"moss": 0.9})
	var glow := Looks.shader("glow.gdshader", {"tint": Color("ffcf6e"), "power": 1.15})
	var all := {}
	for n in ["bay", "bay_broken", "rib", "rib_broken", "gate", "rose", "spring"]: all[n] = stone
	all.ivy = c.call("7fae3e", leaf)
	var kinds := {
		"cottage": ["f0e2c2", "7a4f35", "c8553a", "3f8f86", "ff8fa0"], "taller": ["e6d3b0", "6d4a3a", "4f8391", "c9862f", "ffd35a"], "inn": ["f4e8cc", "6b4230", "d06a34", "b83f3a", "fff0d8"]}
	for k in kinds:
		var t: Array = kinds[k]
		all[k + "_wall"] = c.call(t[0], warm)
		all[k + "_stone"] = c.call("b8aa9a", cool, {"moss": 0.6})
		all[k + "_wood"] = c.call(t[1], warm)
		all[k + "_roof"] = c.call(t[2], Color(0.58, 0.44, 0.60), {"moss": 0.25})
		all[k + "_door"] = c.call(t[3], warm)
		all[k + "_glass"] = glow
		all[k + "_flowers"] = c.call("6fa040", leaf)
		all[k + "_petals"] = c.call(t[4], warm)
		all[k + "_tin"] = c.call("9fb0ae", cool, {"gloss": 0.3})
	all.merge({"tank": c.call("d9a441", Color(0.58, 0.46, 0.56), {"gloss": 0.2, "moss": 0.35}), "tank_wood": c.call("6b4230", warm), "tank_leaf": c.call("3f8f86", warm), "tank_roof": c.call("8a5f7c", Color(0.52, 0.42, 0.62), {"moss": 0.25}),
		"lantern": c.call("4a3a3a", warm), "lantern_glow": Looks.shader("glow.gdshader", {"tint": Color("ffc45a"), "power": 1.35}), "bed": c.call("9a6a44", warm), "soil": c.call("6a4a38", warm), "cabbages": c.call("a4cc5a", leaf), "pumpkins": c.call("f08a2c", Color(0.66, 0.44, 0.50)), "vines": c.call("6f9a3c", leaf),
		"bench": c.call("a06f45", warm), "table": c.call("a87a4c", warm), "barrel": c.call("9a6540", warm), "hoops": c.call("6f6a70", cool, {"gloss": 0.3}), "fence": c.call("b08a5c", warm), "pot": c.call("c8683f", warm), "shrub": c.call("7cab42", leaf), "blooms": c.call("f4a8c0", warm), "post": c.call("7a5238", warm),
		"sign": c.call("8a5c3a", warm), "sign_moon": c.call("ffe29a", warm), "sign_paw": c.call("ffe29a", warm), "stall": c.call("a87a4c", warm), "awning": c.call("e8dcc0", warm), "produce": c.call("e8503a", warm), "baskets": c.call("c9a05a", warm), "hay": c.call("e6c25a", Color(0.64, 0.52, 0.52))})
	return all
