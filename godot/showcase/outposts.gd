extends Node3D
## A small post of one of the three factions, to put into a city: who is "asc" (Ascendants), "res" (Restorers) or "con" (the Concord).
## outposts.place(town, "salvador") puts all of a city's posts, flags and guards into its scene, to look at. In the game action/garrison.gd calls put_up() and brings guards who fight.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const CLOTH := Vector2(2.4, 4.6)
const SIGNS := ["asc", "res", "con"]
const HANGS := {"asc": [6.86, 0.24, 0.98], "res": [7.24, 0.16, 1.10], "con": [7.06, 0.16, 1.10]}      # on a mast: how high the cloth starts, how far before it, and how wide it is
const JUTS := {"asc": [-0.18, 0.44, 0.98], "res": [0.03, 0.44, 1.10], "con": [0.08, 0.44, 1.10]}      # the same on a wall
const GUARDS := {"asc": ["asc_common", "asc_brute", "asc_seer"], "res": ["res_common", "res_elite", "res_engineer"], "con": ["con_common", "con_veiled", "con_singer"]}
static var parts := {}
var mats := {}                # each has its own, because the game changes their shaders
var cloths: Array = []
var solid: Array = []         # what you bump into: place, radius

func _paint(who: String, part: String) -> Material:
	if mats.has(who + part): return mats[who + part]
	var steel := func(t: String): return Looks.shader("asc_steel.gdshader", {"tint": Color(t)})
	var glow := func(t: String, p: float): return Looks.shader("glow.gdshader", {"tint": Color(t), "power": p})
	var flat := func(t: String, s: Color, more := {}): return Looks.toon({"tint": Color(t), "shade": s, "rim": 0.0}.merged(more))
	var cool := Color(0.62, 0.60, 0.74); var white := Color(0.74, 0.77, 0.90); var warm := Color(0.68, 0.60, 0.78); var m: Material
	match who:
		"asc": m = {"": steel.call("a9adb6"), "wall2": steel.call("7e828d"), "trim": steel.call("d3d6dc"), "seam": glow.call("ff2a3c", 1.25), "core": glow.call("ff4a44", 1.35), "bone": flat.call("e6dcc6", Color(0.72, 0.62, 0.68)), "cord": flat.call("5a2c38", cool), "dark": flat.call("2b2c36", cool)}[part]
		"res": m = {"": flat.call("f6f3f0", white), "trim": flat.call("ffffff", white), "glow": glow.call("7fdcff", 1.15), "sky": glow.call("d8f6ff", 1.05), "line": flat.call("5b86d6", white), "glass": flat.call("86a8d8", white, {"gloss": 0.6}), "leaf": flat.call("7fb58c", Color(0.55, 0.66, 0.74)), "flower": flat.call("ffffff", white), "veil": Looks.shader("res_glass.gdshader")}[part]
		_: m = {"": flat.call("f3e9da", warm), "stone": flat.call("c9c0d6", warm), "gold": flat.call("e2b458", Color(0.76, 0.58, 0.56), {"gloss": 0.6}), "glow": glow.call("ffe9a8", 1.2), "sky": glow.call("fff2c8", 1.05), "lit": glow.call("ffd98a", 1.0), "roof": flat.call("4a4596", warm), "roof2": flat.call("2f2b66", warm), "wood": flat.call("7a5670", warm), "cord": flat.call("f3e9da", warm), "page": flat.call("fff6e2", warm), "line": flat.call("8d7fb0", warm),
			"b1": flat.call("8a3f6a", warm), "b2": flat.call("4a4596", warm), "b3": flat.call("3f7f92", warm), "b4": flat.call("c98a4a", warm), "b5": flat.call("6d9a78", warm)}[part]
	mats[who + part] = m
	return m

## One thing of a post: hut, mast, bracket, barrier or light.
func thing(who: String, what: String, at := Vector3.ZERO, turn := 0.0, size := 1.0) -> Node3D:
	if parts.is_empty():
		var scene: Node = load("res://showcase/outposts.glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
		scene.free()
	var root := Node3D.new(); root.position = at; root.rotation.y = turn; root.scale = Vector3.ONE * size; add_child(root)
	for x: float in [-1.3, 0.0, 1.3] if what == "barrier" else [0.0]: solid.append([at + Basis(Vector3.UP, turn) * Vector3(x, 0, 0) * size, {"hut": 1.95, "mast": 0.40, "barrier": 0.60, "light": 0.35}.get(what, 0.0)])
	var key := "post_%s_%s" % [who, what]
	for n: String in parts:
		if n != key and not n.begins_with(key + "_"): continue
		var m := MeshInstance3D.new(); m.mesh = parts[n]; m.material_override = _paint(who, n.trim_prefix(key).trim_prefix("_")); root.add_child(m)
	return root
func _cloth(under: Node3D, who: String, hang: Array, wind: float, long := 1.0) -> void:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); var size := Vector2(CLOTH.x, CLOTH.y * long)
	q.size = size; q.subdivide_width = 16; q.subdivide_depth = 30; q.orientation = PlaneMesh.FACE_Z; q.center_offset = Vector3(0, -size.y / 2.0, 0); m.mesh = q
	m.position = Vector3(0, hang[0], hang[1]); m.scale = Vector3(hang[2], hang[2], 1); m.extra_cull_margin = 0.8
	m.material_override = Looks.shader("flag.gdshader", {"who": SIGNS.find(who), "size": size, "wind": wind}); under.add_child(m); cloths.append(m)
## A flag on its mast, some 8 m high.
func flag(who: String, at: Vector3, turn := 0.0, size := 1.0) -> void: _cloth(thing(who, "mast", at, turn, size), who, HANGS[who], 1.0)
## A flag on a wall; at is where its bar meets the wall.
func banner(who: String, at: Vector3, turn := 0.0, size := 1.0, long := 1.0) -> void: _cloth(thing(who, "bracket", at, turn, size), who, JUTS[who], 0.45, long)
## A whole post, about 14 m wide: hut, two flags, two lights and barriers. road: how wide a street runs through its middle; then the hut stands beside the street and the flags on both sides of it.
## heights: gives the ground under a place, where it is not flat. Returns where its guards stand: [who, place, turn].
func post(who: String, at: Vector3, turn := 0.0, road := 0.0, heights := Callable()) -> Array:
	var b := Transform3D(Basis(Vector3.UP, turn), at); var on := func(x: float, z: float) -> Vector3: return heights.call(b * Vector3(x, 0, z)) if heights.is_valid() else b * Vector3(x, 0, z)
	var g: Array = GUARDS[who]; var w := road / 2.0; var guards := []
	if road <= 0.0:
		for t in [["hut", 0.0, 0.0, 0.0], ["light", -2.9, 2.2, 0.0], ["light", 2.9, 2.2, 0.0], ["barrier", -5.3, 2.5, 0.2], ["barrier", 5.3, 2.5, -0.2]]: thing(who, t[0], on.call(t[1], t[2]), turn + t[3])
		for s: float in [-1.0, 1.0]: flag(who, on.call(s * 3.7, -0.3), turn - s * 0.12)
		guards = [[g[0], -1.75, 2.7, 0.1], [g[1], 1.8, 2.8, -0.15], [g[2], 4.6, 0.9, -0.35]]
	else:
		thing(who, "hut", on.call(w + 2.4, -0.6), turn - 0.35); thing(who, "light", on.call(-w - 0.3, 1.4), turn); thing(who, "barrier", on.call(-w - 2.4, 0.9), turn + 0.12); thing(who, "light", on.call(w + 0.4, 2.0), turn)
		for s: float in [-1.0, 1.0]: flag(who, on.call(s * (w + 0.5) - (0.9 if s < 0.0 else 0.0), -1.2 if s < 0.0 else -3.4), turn - s * 0.10)
		guards = [[g[0], w - 0.75, 2.3, -0.35], [g[1], -w + 0.85, 1.9, 0.25], [g[2], -w - 1.7, -0.5, 0.35]]
	return guards.map(func(e): return [e[0], on.call(e[1], e[2]), turn + e[3]])

## Which faction holds a city, and where its posts and wall flags are: [place, turn, width of the street or 0], [place, turn, size, length of the cloth]. Nobody holds the impossible city.
const HELD := {
	"salvador": {"who": "asc", "posts": [[Vector3(8, 0, 9), 0.0, 0.0]], "walls": [[Vector3(0, 8.6, 5.4), 0.0, 1.1, 1.0], [Vector3(18, 8.6, 2.3), 0.0, 1.1, 1.0]]},
	"istanbul": {"who": "asc", "posts": [[Vector3(-35, 3, 14), 0.0, 5.0]], "walls": [[Vector3(-30, 21, -29.3), 0.0, 2.6, 1.0]]},
	"castle_town": {"who": "asc", "posts": [[Vector3(0, 0, 47), 0.0, 5.0]]},
	"frost_town": {"who": "asc", "posts": [[Vector3(0, 9, 51), 0.0, 5.0]]},
	"kyoto_town": {"who": "res", "posts": [[Vector3(0, 0, 60), 0.0, 7.0]], "walls": [[Vector3(15.95, 6.4, 78), -PI / 2, 1.0, 1.0], [Vector3(-15.95, 6.4, 78), PI / 2, 1.0, 1.0], [Vector3(16.35, 6.4, 50), -PI / 2, 1.0, 1.0], [Vector3(-16.35, 6.4, 50), PI / 2, 1.0, 1.0]]},
	"berlin_town": {"who": "res", "posts": [[Vector3(0, 0, 128), 0.0, 6.0]], "walls": [[Vector3(9.0, 12.5, 130), -PI / 2, 1.4, 1.0], [Vector3(-9.0, 12.5, 130), PI / 2, 1.4, 1.0], [Vector3(9.0, 12.5, 96.6), -PI / 2, 1.4, 1.0], [Vector3(-9.0, 12.5, 96.6), PI / 2, 1.4, 1.0]]},
	"severity_town": {"who": "res", "posts": [[Vector3(2, 0, 64), 0.0, 6.0]], "walls": [[Vector3(-8.9, 14, 60), PI / 2, 1.7, 1.2], [Vector3(-12.3, 14, 50), PI / 2, 1.7, 1.2], [Vector3(20.3, 14, 50), -PI / 2, 1.7, 1.2]]},
	"willow_town": {"who": "res", "posts": [[Vector3(0, 3, 24), 0.0, 7.0]]},
	"hongkong_town": {"who": "con", "posts": [[Vector3(0, 1.1, 118.4), 0.0, 5.0]], "walls": [[Vector3(-5, 7.2, 128.6), 0.0, 0.75, 1.0], [Vector3(5, 7.2, 128.6), 0.0, 0.75, 1.0]]},
	"cairo_town": {"who": "con", "posts": [[Vector3(20, 0, 131), 0.0, 0.0]], "walls": [[Vector3(4.6, 17, 127), 0.0, 1.7, 1.0], [Vector3(36, 10.5, 121), -PI / 2, 1.3, 1.0], [Vector3(36, 10.5, 131), -PI / 2, 1.3, 1.0]]},
}
## All posts and flags of a city. heights as above. Returns the guards: [who, place, turn].
func put_up(city: String, heights := Callable()) -> Array:
	var e: Dictionary = HELD[city]; var guards := []
	for p: Array in e.posts:
		guards.append_array(post(e.who, p[0], p[1], p[2], heights))
		if e.who == "res":
			var m: Vector3 = Transform3D(Basis(Vector3.UP, p[1]), p[0]) * Vector3(-p[2] / 2.0 - 3.6, 0, -1.6)
			if heights.is_valid(): m = heights.call(m)
			guards.append(["ovigia", m, p[1] + 0.4])
	for w: Array in e.get("walls", []): banner(e.who, w[0], w[1], w[2], w[3])
	return guards
## The same with guards who only stand there.
static func place(town: Node3D, city: String, heights := Callable()) -> Node3D:
	var all = load("res://showcase/outposts.gd").new(); town.add_child(all)
	for g: Array in all.put_up(city, heights): town.add_body(g[0], g[1].x, g[1].z, g[2], 1.0, g[1].y)
	return all
