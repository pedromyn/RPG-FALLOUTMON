extends Node3D
## Overgrown apartment towers beside the first ruins, a design: a courtyard between blocks of flats, with monsters living in the empty homes.
## Coordinates here are the yard's own; PLACE puts it into the world (world.gd), between the plaza and the grove. Not used by the game yet.
## The climb: iron stairs at the end of block 4, through its open rooms (y = 6.4), over the plank bridge into block 7, up two stairs inside to the garden
## on the roof (y = 12.8). The third block has fallen against that roof: its front is a ramp back to the yard, shut half way by brambles.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const Village := preload("res://action/village.gd")
const DIR := "res://showcase/"
const PLACE := Vector3(-42, 0, -42)
const H := 3.2                # one storey
const B := 4.0                # one bay
const FOOT := Vector3(15.5, 0, 16)         # where the fallen block meets the ground, and how it leans
const LEAN := 0.4900
## Where you can walk, for the game: low corner x, z, high corner x, z, height. Ramps: from, to, half width.
const FLOORS := [[-14, -12, -10, 4, 6.4], [-6, -12, 14, -8, 6.4], [14, -20, 22, -8, 9.6], [10, -20, 22, -8, 12.8]]
const RAMPS := [[Vector3(-14, 0, 5.0), Vector3(-18, 3.2, 5.0), 0.7], [Vector3(-18, 3.2, 6.6), Vector3(-14, 6.4, 6.6), 0.7], [Vector3(-11, 6.4, -10), Vector3(-5, 6.4, -10), 0.7], [Vector3(10, 6.4, -10.8), Vector3(14, 9.6, -10.8), 0.7], [Vector3(18, 9.6, -9.0), Vector3(14, 12.8, -9.0), 0.7], [Vector3(15.5, 0, 16), Vector3(15.5, 12.8, -8), 3.6]]
const PATHS := [[Vector2(27, -3), Vector2(14, -2.5), Vector2(5, 1), Vector2(-3, 4), Vector2(-9, 6.4), Vector2(-13.4, 5.2)], [Vector2(18, 26), Vector2(8, 17), Vector2(2, 9), Vector2(-3, 4)]]

var parts := {}
var look := {}
var lots := {}                # part -> colours -> places
var clock := 0.0
var alive: Array = []
var grass: ShaderMaterial

func _ready() -> void:
	parts = Village.load_parts()
	for file in ["towers", "props"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_block_four()
	_block_seven()
	_fallen()
	_garden()
	_yard()
	_homes()
	_ivy()
	_flush()
	_ground()
	_guests()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for a in alive: a.animate(dt)

# ---- putting things down ----
func lay(what: String, t: Transform3D, skin := "") -> void:
	if not lots.has(what): lots[what] = {}
	if not lots[what].has(skin): lots[what][skin] = []
	lots[what][skin].append(t)
func at(p: Vector3, turn := 0.0, size := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), p)
func all_of(what: String, t: Transform3D, skin := "") -> void:
	for n: String in parts: if n == what or n.begins_with(what + "_"): lay(n, t, skin)
func _flush() -> void:
	for n in lots:
		for skin in lots[n]:
			var list: Array = lots[n][skin]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = parts[n]
			mm.instance_count = list.size()
			for i in list.size(): mm.set_instance_transform(i, list[i])
			var g := MultiMeshInstance3D.new()
			g.multimesh = mm
			g.material_override = look.get(n + "|" + skin, look.get(n)) if skin else look.get(n)
			add_child(g)

var papers := {}
## A wall inside, papered. way: the direction it runs in, 0 along x and 1 along z.
func paper(middle: Vector3, long: float, way: int, one: String, two: String, kind: int, tall := H - 0.3) -> void:
	var key := one + two + str(kind)
	if not papers.has(key): papers[key] = Looks.shader("wallpaper.gdshader", {"one": Color(one), "two": Color(two), "kind": kind})
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = Vector3(long, tall, 0.12) if way == 0 else Vector3(0.12, tall, long)
	m.position = middle + Vector3(0, tall / 2.0, 0)
	m.material_override = papers[key]
	add_child(m)

## Stacks a block of flats. there(f, i, j): is this bay built? wall(f, i, j, side): which piece of wall; side 0 south, 1 east, 2 north, 3 west.
func _block(x0: float, z0: float, nx: int, nz: int, floors: int, skin: String, there: Callable, wall: Callable, gone := []) -> void:
	for f in floors + 1:
		for i in nx:
			for j in nz:
				var c := Vector3(x0 + (i + 0.5) * B, f * H, z0 + (j + 0.5) * B)
				var here: bool = f < floors and there.call(f, i, j)
				var under: bool = f > 0 and there.call(f - 1, i, j)
				if (here or under) and not [f, i, j] in gone:
					var open := -1                   # a floor that ends in the air is torn on that side
					for s in 4:
						var n: Vector2i = Vector2i(i, j) + [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][s]
						var beside: bool = n.x >= 0 and n.y >= 0 and n.x < nx and n.y < nz and (f > 0 and there.call(f - 1, n.x, n.y) or f < floors and there.call(f, n.x, n.y))
						if not beside and n.x >= 0 and n.y >= 0 and n.x < nx and n.y < nz: open = s
					if open >= 0 and f > 0: all_of("torn", at(c, open * PI / 2), skin)
					else: lay("slab", at(c), skin)
				if not here: continue
				for s in 4:
					var n: Vector2i = Vector2i(i, j) + [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][s]
					var inside: bool = n.x >= 0 and n.y >= 0 and n.x < nx and n.y < nz
					if inside and there.call(f, n.x, n.y): continue
					var piece: String = "" if inside else wall.call(f, i, j, s)
					if piece: all_of(piece, at(c + Vector3([0, B / 2, 0, -B / 2][s], 0, [B / 2, 0, -B / 2, 0][s]), s * PI / 2), skin)

func _block_four() -> void:
	var there := func(f, i, j): return f < 3 or (f == 3 and j < 3) or (f == 4 and j < 2 and i < 2)
	_block(-22, -12, 3, 4, 5, "a", there, func(f, i, j, s):
		if s == 1: return ""                                    # its front has come off
		if s == 0: return "" if f == 2 and i == 2 else "edge" if f == 3 else "blank" if i == 1 else "win"
		if s == 2: return "hole" if f == 1 else "win"
		return "balc" if (f + j) % 2 == 0 else "win")
	for j in 4: if j > 1: all_of("edge", at(Vector3(-20 + 4 * (j - 2), 4 * H, -12 + 12), 0), "a")
	lay("no4", at(Vector3(-16, 3.4, 4.17), 0.0))
	for l in [[-16.0, 0.0, 5.0, PI], [-16.0, H, 6.6, 0.0]]: lay("flight", at(Vector3(l[0], l[1], l[2]), l[3]))
	lay("landing", at(Vector3(-18.8, H, 5.8)))
	lay("landing", at(Vector3(-13.2, 2 * H, 5.8)))
	lay("rail", at(Vector3(-19.6, H, 5.0), PI / 2)); lay("rail", at(Vector3(-19.6, H, 6.6), PI / 2)); lay("rail", at(Vector3(-18.8, H, 7.4))); lay("rail", at(Vector3(-13.2, 2 * H, 7.4))); lay("rail", at(Vector3(-12.4, 2 * H, 6.6), PI / 2)); lay("rail", at(Vector3(-12.4, 2 * H, 5.0), PI / 2))
	for y in [H, 2 * H]: for x in [-19.5, -12.5]: if y > H or x < -15: lay("leg", Transform3D(Basis.from_scale(Vector3(0.12, y, 0.12)), Vector3(x, y / 2, 7.3)))

func _block_seven() -> void:
	var tall := func(f, i, j): return f < 4 or (f == 4 and i < 3) or (f == 5 and i < 2 and not (i == 1 and j == 2))
	_block(-6, -20, 4, 3, 6, "b", tall, func(f, i, j, s):
		if s == 1: return "" if f < 4 else "hole"
		if s == 3: return "" if f == 2 and j == 2 else "blank" if j == 1 else "win"
		if s == 0: return "" if f == 0 and i == 1 else "hole" if f == 1 and i == 3 else "edge" if f == 5 else "balc" if (i + f) % 2 == 0 else "win"
		return "win" if i % 2 else "balc")
	lay("no7", at(Vector3(-6.17, 4 * H + 0.2, -14), -PI / 2))
	_block(10, -20, 3, 3, 4, "c", func(_f, _i, _j): return true, func(f, i, j, s):
		if s == 3: return ""
		if s == 0: return "" if f >= 2 else "hole" if i == 1 else "win"
		return "balc" if (i + j + f) % 2 == 0 else "win", [[3, 0, 2], [4, 1, 2]])
	all_of("bridge", at(Vector3(-8, 2 * H + 0.02, -10)))
	lay("flight", at(Vector3(12, 2 * H, -10.8), 0.0))
	lay("flight", at(Vector3(16, 3 * H, -9.0), PI))

func _fallen() -> void:
	var up := Vector3(0, sin(LEAN), -cos(LEAN))
	var out := Vector3(0, cos(LEAN), sin(LEAN))
	for k in 8:
		var s := FOOT + up * (1.4 + k * H)
		for i in 2: all_of("hole" if k == 3 and i == 1 else "balc" if k in [1, 6] and i == 0 else "win", Transform3D(Basis(Vector3.RIGHT, up, out), s + Vector3(-2 + 4 * i, 0, 0)), "d")
		all_of("win" if k % 3 == 1 else "blank", Transform3D(Basis(-out, up, Vector3.RIGHT), s + Vector3(4, 0, 0) - out * 2.0), "d")
		all_of("win" if k % 3 == 2 else "blank", Transform3D(Basis(out, up, Vector3.LEFT), s + Vector3(-4, 0, 0) - out * 2.0), "d")
		for i in 2: all_of("hole" if k == 5 and i == 0 else "win" if k % 2 == i else "blank", Transform3D(Basis(Vector3.LEFT, up, -out), s + Vector3(-2 + 4 * i, 0, 0) - out * 4.0), "d")      # its back, over the way in
	var core := MeshInstance3D.new()
	core.mesh = BoxMesh.new()
	core.mesh.size = Vector3(7.6, 23.6, 3.4)
	core.transform = Transform3D(Basis(Vector3.RIGHT, up, out), FOOT + up * 13.4 - out * 2.0)
	core.material_override = look["dark"]
	add_child(core)
	lay("no3", Transform3D(Basis(out, up, Vector3.LEFT), FOOT + up * (1.4 + 4 * H) + Vector3(-4.17, 0, 0) - out * 2.0))
	for p in [[11.2, 17.0, 0.4, 1.5], [19.8, 17.4, 2.0, 1.7], [14.0, 18.6, 1.0, 1.3], [17.6, 18.4, 3.0, 1.2], [20.6, 11.6, 0.8, 1.2], [10.4, 12.0, 2.6, 1.0]]: lay("rubble", at(Vector3(p[0], 0, p[1]), p[2], p[3]))
	for i in 7:                                       # brambles right across the ramp
		var p := FOOT + up * (13.6 + 0.5 * sin(i * 2.0)) + Vector3(-3.6 + 1.2 * i, 0, 0)
		put("bush", p - Vector3(0, 0.3, 0), i * 1.3, 0.95 + 0.15 * sin(i * 3.0))

func put(what: String, p: Vector3, turn := 0.0, size := 1.0) -> void:
	for n in {"tree": ["trunk", "crown"], "car": ["car", "car_glass", "car_trim"], "bush": ["bush"]}.merged(Village.MADE_OF).get(what, parts.keys().filter(func(k): return k == what or k.begins_with(what + "_"))): if parts.has(n): lay(n, at(p, turn, size))

## The garden on the roof, 12 m wide.
func _garden() -> void:
	const Y := 4 * H
	for i in 3:
		if i != 1: lay("parapet", at(Vector3(12 + 4 * i, Y, -8), 0.0), "c")
		lay("parapet", at(Vector3(12 + 4 * i, Y, -20), PI), "c")
		lay("parapet", at(Vector3(22, Y, -18 + 4 * i), PI / 2), "c")
	for p in [[11.4, -13.6, PI / 2], [17.2, -16.9, 0.0], [20.0, -12.4, PI / 2]]: all_of("boxbed", at(Vector3(p[0], Y, p[1]), p[2]))
	all_of("cistern", at(Vector3(20.2, Y, -18.2), 0.3, 0.95))
	all_of("aerial", at(Vector3(10.7, Y, -16.4), 0.5))
	all_of("sofa", at(Vector3(18.6, Y, -14.6), 0.5), "0")
	all_of("stool", at(Vector3(17.4, Y, -13.2), 0.0))
	all_of("telly", at(Vector3(19.2, Y, -11.4), PI + 0.4))
	_washing(Vector3(14.2, Y + 2.3, -19.4), Vector3(21.4, Y + 2.5, -15.6), 3, 0.25)
	for p in [Vector3(14.2, Y, -19.4), Vector3(21.4, Y, -15.6)]: lay("leg", Transform3D(Basis.from_scale(Vector3(0.09, 2.5, 0.09)), p + Vector3(0, 1.25, 0)))
	put("tree", Vector3(12.2, Y - 0.1, -18.4), 1.0, 0.78)
	for p in [[11.0, -9.0], [21.2, -9.2], [10.8, -11.2]]: put("pot", Vector3(p[0], Y, p[1]), p[0], 1.1)
	put("tree", Vector3(0.6, 5 * H - 0.1, -17.6), 2.0, 0.95)      # and one that nobody planted, in the open top floor
	put("bush", Vector3(5.0, 4 * H, -10.0), 0.4, 0.9)
	all_of("aerial", at(Vector3(-4.6, 6 * H, -18.0), 1.2, 1.2))

const CLOTHES := ["sheet", "shirt", "slacks", "socks", "shirt", "sheet", "slacks"]
const DYES := ["", "1", "2", "3"]
func _washing(a: Vector3, b: Vector3, seed_: int, sag := 0.5) -> void:
	var line := ImmediateMesh.new()
	line.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 17:
		var t := i / 16.0
		var p := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		line.surface_add_vertex(p + Vector3(0, 0.014, 0)); line.surface_add_vertex(p - Vector3(0, 0.014, 0))
	line.surface_end()
	var m := MeshInstance3D.new()
	m.mesh = line
	m.material_override = look["rope"]
	add_child(m)
	var n := int(a.distance_to(b) / 1.75)
	var turn := atan2(-(b.z - a.z), b.x - a.x)
	for i in n:
		if (i * 5 + seed_) % 7 == 3: continue
		var t := (i + 0.7) / (n + 0.4)
		lay(CLOTHES[(i + seed_) % 7], at(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0), turn, 1.15), DYES[(i * 3 + seed_) % 4])

func _yard() -> void:
	all_of("whale", at(Vector3(-4.6, 0, -2.0), 0.55, 1.15))
	all_of("swing", at(Vector3(4.8, 0, 9.4), 0.5, 1.1))
	all_of("mail", at(Vector3(-8.2, 0, 9.8), 2.5))
	_washing(Vector3(-10.2, 8.6, 1.5), Vector3(11.6, 7.6, 1.0), 0, 1.0)
	_washing(Vector3(-10.2, 9.0, -6.2), Vector3(2.0, 9.4, -8.2), 2, 0.6)
	_washing(Vector3(-10.2, 5.6, -3.0), Vector3(-2.0, 5.9, -8.2), 4, 0.4)
	for p in [[-8.4, 14.0, 0.6, 1.15], [8.6, -5.6, 2.0, 0.95], [-24.6, 9.0, 3.0, 1.3], [23.6, 4.0, 1.0, 1.2], [-1.0, 17.8, 4.0, 1.25], [23.4, -23.0, 0.2, 1.3], [-9.6, -22.6, 1.2, 1.2]]: put("tree", Vector3(p[0], 0, p[1]), p[2], p[3])
	for p in [[-9.2, -5.4, 0.3, 0.9], [2.8, -7.0, 1.0, 1.0], [9.4, 6.6, 2.0, 1.0], [-20.8, 9.6, 0.8, 1.1], [21.2, -5.6, 0.0, 1.1], [-14.2, 9.8, 2.2, 0.85]]: put("bush", Vector3(p[0], 0, p[1]), p[2], p[3])
	put("car", Vector3(6.4, 0, 14.8), 0.7, 1.0)
	for p in [[-6.6, 8.2, 1.0, 1.0], [7.2, -4.4, 0.2, 1.1], [-9.4, 1.4, 2.0, 1.2], [-0.4, -6.6, 0.7, 0.9]]: lay("rubble", at(Vector3(p[0], 0, p[1]), p[2], p[3]))
	put("bench", Vector3(-0.6, 0, 9.4), 2.7)

## The open rooms of block 4: back wall at x = -14, looking out over the yard. Floor, bay, wallpaper, furniture as [what, x, z, turn] from the room's middle.
const ROOMS := [
	[0, 0, "f3d9a8", "e8b46c", 0, [["tub", -1.0, 0.2, 1.57], ["stool", 0.7, 1.0, 0.0], ["fridge", -1.5, -1.4, 1.57]]], [0, 1, "bfd8c8", "8fb8a4", 2, [["cooker", -1.5, 0.6, 1.57], ["fridge", -1.5, 1.4, 1.57], ["desk", 0.2, -0.3, 0.3], ["stool", 0.9, 0.6, 0.0]]], [0, 2, "f0c4bc", "d98a86", 3, [["sofa", -1.3, 0.0, 1.57], ["stand", -1.4, 1.5, 0.0]]], [0, 3, "c9d3ea", "93a5d0", 1, [["bed", -0.7, -0.6, 1.57], ["shelf", -1.6, 1.3, 1.57]]],
	[1, 0, "f0c4bc", "d98a86", 1, [["bed", -0.8, 0.0, 1.57], ["stand", -1.5, 1.4, 0.0], ["stool", 0.8, -1.2, 0.0]]], [1, 1, "f6e2b0", "e0b45c", 3, [["sofa", -1.3, 0.2, 1.57], ["telly", 1.1, 0.3, -1.3], ["shelf", -1.6, -1.35, 1.57]]], [1, 2, "bcdcdc", "7cb4b8", 1, [["tub", -0.9, 0.5, 1.57], ["stool", 0.6, -0.9, 0.0]]], [1, 3, "d8c8e4", "a98cc4", 2, [["cooker", -1.5, -1.3, 1.57], ["desk", -0.4, 0.5, 0.0], ["stool", 0.6, 0.6, 0.0], ["stool", -1.4, 0.4, 0.0]]],
	[2, 0, "c4dcb4", "84ac74", 3, [["shelf", -1.6, 0.9, 1.57], ["stand", -1.5, -1.2, 0.0]]], [2, 1, "f0c4bc", "d98a86", 0, [["sofa", -1.4, 0.3, 1.57], ["frames", -1.9, 0.3, 1.57]]], [2, 2, "f6e2b0", "e0b45c", 2, [["fridge", -1.5, 1.2, 1.57], ["cooker", -1.5, 0.4, 1.57], ["shelf", -1.6, -1.1, 1.57]]], [2, 3, "c9d3ea", "93a5d0", 3, [["bed", -1.1, -0.7, 1.57], ["frames", -1.9, 1.2, 1.57]]],
	[3, 0, "d8c8e4", "a98cc4", 1, [["desk", -1.2, 0.0, 1.57], ["stool", -0.5, 0.0, 0.0], ["shelf", -1.6, 1.4, 1.57]]], [3, 1, "bcdcdc", "7cb4b8", 0, [["tub", -1.0, 0.0, 1.57], ["stand", -1.5, 1.5, 0.0]]]]
func _homes() -> void:
	for r in ROOMS:
		var c := Vector3(-12, r[0] * H, -10 + 4 * r[1])
		paper(c + Vector3(-1.95, 0, 0), 4.0, 1, r[2], r[3], r[4])
		if r[1] < 3:                                  # the wall to the next room; on the way through it has a door
			var z := c.z + 2.0
			if r[0] == 2:
				paper(Vector3(-13.35, c.y, z), 1.2, 0, r[2], r[3], r[4]); paper(Vector3(-10.75, c.y, z), 1.3, 0, r[2], r[3], r[4]); paper(Vector3(-12.05, c.y + 2.2, z), 1.5, 0, r[2], r[3], r[4], 0.7)
			elif r[0] < 3 or r[1] < 1: paper(Vector3(-12, c.y, z), 3.8, 0, r[2], r[3], r[4])
		for f in r[5]: all_of(f[0], at(c + Vector3(f[1], 0.0, f[2]), f[3]), str((r[0] + r[1]) % 3) if f[0] in ["sofa", "bed", "fridge"] else "")
	# the way through block 7
	for i in 4:
		var c := Vector3(-4 + 4 * i, 2 * H, -12)
		paper(c, 4.0, 0, ["f6e2b0", "bfd8c8", "f0c4bc", "c9d3ea"][i], ["e0b45c", "8fb8a4", "d98a86", "93a5d0"][i], [1, 0, 3, 2][i])
	for f in [["sofa", -3.6, -11.3, 0.0], ["shelf", -1.2, -11.7, 0.0], ["cooker", 0.6, -11.5, 0.0], ["fridge", 1.5, -11.5, 0.0], ["telly", 4.6, -11.5, 0.1], ["bed", 8.8, -11.0, 1.57], ["frames", 3.0, -11.9, 0.0], ["stand", 5.8, -11.4, 0.0]]: all_of(f[0], at(Vector3(f[1], 2 * H, f[2]), f[3]), "1" if f[0] in ["sofa", "bed", "fridge"] else "")

func _ivy() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for v in [[-10.0, 2 * H, -1.0, 1], [-10.0, 4 * H, -4.4, 1], [-10.0, 3 * H, 2.6, 1], [-10.0, H, -5.0, 1], [-10.0, 4 * H, -11.0, 1], [-21.0, 3 * H, 4.15, 0], [-18.6, 3 * H - 0.4, 4.15, 0], [-20.6, 2 * H - 0.6, 4.15, 0],
		[-4.6, 5 * H, -7.8, 0], [-2.8, 5 * H - 0.6, -7.8, 0], [-5.0, 4 * H - 0.6, -7.8, 0], [3.6, 4 * H + 0.4, -7.8, 0], [7.4, 4 * H, -7.8, 0], [9.0, 4 * H - 0.8, -7.8, 0], [8.2, 3 * H - 0.8, -7.8, 0], [1.0, 2 * H, -7.8, 0], [10.9, 4 * H, -7.8, 0], [21.0, 4 * H, -7.8, 0], [21.4, 3 * H + 0.4, -7.8, 0], [22.2, 4 * H, -11.0, 1], [22.2, 4 * H - 0.3, -15.0, 1], [22.2, 3 * H - 0.3, -12.6, 1]]:
		all_of("ivy", at(Vector3(v[0], v[1], v[2]), v[3] * PI / 2, rng.randf_range(0.95, 1.25)))
	for z in [-15.0, -12.4, -18.4]: all_of("ivy", at(Vector3(-6.2, 4 * H - 0.4 * absf(z + 15), z), -PI / 2, 1.2))
	var up := Vector3(0, sin(LEAN), -cos(LEAN))
	var out := Vector3(0, cos(LEAN), sin(LEAN))
	for k in 9:                                       # hanging from both edges of the fallen block, over the way in
		for s in [-1, 1]:
			if (k + s) % 3 == 0: continue
			all_of("ivy", at(FOOT + up * (6.0 + k * 2.3) + Vector3(4.15 * s, 0.1, 0), s * PI / 2, rng.randf_range(0.8, 1.2)))
	for k in 5: all_of("ivy", at(FOOT + up * (12.5 + k * 2.6) + Vector3(-3.0 + 1.6 * k, 0, 0) - out * 4.0, rng.randf() * 0.6, 0.62))

static func _blades(tall: float, wide: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.055
		var side := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * wide
		var tip := o * 2.6 + Vector3(0, tall * (0.6 + 0.1 * k), 0)
		var mid := o * 1.5 + Vector3(0, tip.y * 0.55, 0)
		for v in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.55], [o - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.add_vertex(v[0])
	return st.commit()
func off(p: Vector2) -> float:
	var best := 99.0
	for w in PATHS: for i in w.size() - 1: best = minf(best, Geometry2D.get_closest_point_to_segment(p, w[i], w[i + 1]).distance_to(p))
	return best
func _built(p: Vector2) -> bool: return Rect2(-22.4, -12.4, 12.8, 16.8).has_point(p) or Rect2(-6.4, -20.4, 28.8, 12.8).has_point(p) or Rect2(11.3, 14.0, 8.4, 3.0).has_point(p)
func _ground() -> void:
	var runs := []                                    # trodden earth, laid just over the world's ground
	var wide := []
	for w in PATHS:
		for k in w.size() - 1:
			runs.append(Vector4(w[k].x + PLACE.x, w[k].y + PLACE.z, w[k + 1].x + PLACE.x, w[k + 1].y + PLACE.z)); wide.append(1.45)
	for c in [Vector3(-4.6, -1.2, 3.4), Vector3(4.8, 9.4, 2.5)]: runs.append(Vector4(c.x + PLACE.x, c.y + PLACE.z, c.x + PLACE.x + 0.1, c.y + PLACE.z)); wide.append(c.z)
	var m := MeshInstance3D.new()
	m.mesh = PlaneMesh.new()
	m.mesh.size = Vector2(60, 56)
	m.position = Vector3(1, 0.015, 1)
	m.material_override = Looks.shader("path.gdshader", {"runs": runs, "wide": wide, "count": runs.size()})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	grass = Looks.shader("grass.gdshader")
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var low := _blades(0.34, 0.020)
	var high := _blades(0.95, 0.026)
	for cx in range(-5, 5):
		for cz in range(-5, 5):
			var a := []
			var b := []
			for i in 900:
				var p := Vector2((cx + rng.randf()) * 6.0, (cz + rng.randf()) * 6.0)
				var d := off(p)
				if d < 1.5 or _built(p) or p.distance_to(Vector2(-4.6, -1.0)) < 3.3 or p.distance_to(Vector2(4.8, 9.4)) < 2.4: continue
				var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.6, 1.3), 1)), Vector3(p.x, 0, p.y))
				if sin(p.x * 0.45 + 1.0) * sin(p.y * 0.40) > 0.45 and d > 3.0: b.append(t)
				else: a.append(t)
			for pair in [[low, a], [high, b]]: _many(pair[0], pair[1])
	var roof := []
	for i in 1500:                                    # grass between the beds on the roof, and on the open floors
		var p := Vector3(rng.randf_range(10.4, 21.6), 4 * H, rng.randf_range(-19.6, -8.4))
		if sin(p.x * 1.1) * sin(p.z * 0.9 + 1.0) > 0.1 and not (p.x > 14 and p.x < 18 and p.z > -12.0): roof.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.5, 1.1), 1)), p))
	_many(low, roof)
func _many(mesh: Mesh, list: Array) -> void:
	if list.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
		mm.set_instance_custom_data(i, Color(fposmod(i * 0.6180339, 1.0), 0, 0))
	var g := MultiMeshInstance3D.new()
	g.multimesh = mm
	g.material_override = grass
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)

# ---- colours ----
const WALL := Color(0.62, 0.58, 0.80)
const WARM := Color(0.60, 0.48, 0.62)
const IRON := Color(0.50, 0.48, 0.72)
const LEAF := Color(0.44, 0.58, 0.62)
func _c(tint: String, shade: Color, more := {}, ink := 1.4) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)
func _looks() -> void:
	look = Village.looks()
	var iron := _c("4a5064", IRON, {"gloss": 0.3}, 1.0)
	var rust := _c("9a5a44", IRON, {"gloss": 0.2}, 1.1)
	var wood := _c("a8744a", WARM)
	var dark := _c("6a4a3c", WARM)
	var cream := _c("fff3dc", WALL, {}, 1.1)
	var red := _c("e0503c", Color(0.62, 0.42, 0.58))
	var teal := _c("4fa89a", Color(0.46, 0.54, 0.74))
	var pane := _c("5f98a8", IRON, {"gloss": 1.0}, 0.0)
	var leaf := _c("6a9c3c", LEAF, {}, 1.2)
	for s in [["a", "eccfae", "e79a72"], ["b", "d5dccf", "7fb0a8"], ["c", "ecc4a4", "d8743c"], ["d", "dcd2c4", "c86a5c"]]:       # each block: its concrete, and the colour of its balconies
		for n in ["win", "balc", "hole", "blank", "edge", "slab", "torn", "parapet"]: look[n + "|" + s[0]] = _c(s[1], Color(0.70, 0.62, 0.78), {"moss": 0.30}, 1.8)
		look["balc_panel|" + s[0]] = _c(s[2], WALL)
	for s in [["0", "d8743c", "f2c14e"], ["1", "4f8f96", "e8705a"], ["2", "b85a7c", "7fb27a"]]:
		look["sofa|" + s[0]] = _c(s[1], WALL); look["sofa_pillow|" + s[0]] = _c(s[2], WALL, {}, 1.0); look["bed_quilt|" + s[0]] = _c(s[1], WALL, {}, 1.1); look["fridge|" + s[0]] = _c({"0": "a8d8cc", "1": "f4e6c4", "2": "f0b0a4"}[s[0]], WALL, {"gloss": 0.5})
	for n in ["sheet", "shirt", "slacks", "socks"]:
		for i in 4: look[n + ("|" + str(i) if i else "")] = _c([["fffaf0", "f7c8a8", "a8d4dc", "f4d878"], ["e8604a", "4f8fb0", "fff3dc", "f2b83c"], ["3f5f8c", "8a6a4c", "5f8f6c", "b85a5c"], ["f2b83c", "e8604a", "7fb8b0", "fffaf0"]][["sheet", "shirt", "slacks", "socks"].find(n)][i], WALL, {}, 1.0)
	look.merge({"win": cream, "win_frame": cream, "balc_frame": cream, "win_glass": pane, "balc_glass": pane, "win_curtain": _c("f4d9a0", WARM, {}, 0.8), "balc_rail": iron, "balc_panel": red, "hole_iron": rust, "torn_iron": rust,
		"flight": rust, "landing": rust, "rail": rust, "leg": rust, "bridge": wood, "bridge_rope": _c("e8d0a0", WARM, {}, 0.9), "rope": _c("4a4050", WARM, {}, 0.0), "dark": _c("4a4254", IRON, {}, 0.0), "rubble": _c("d2c2b0", WALL, {"moss": 0.3}),
		"sofa_leg": dark, "fridge_grip": red, "cooker": cream, "cooker_dark": iron, "tub": _c("fffaf0", WALL, {"gloss": 0.6}), "tub_iron": _c("e6b04a", WARM, {"gloss": 0.6}, 0.8), "tub_fill": leaf, "bed": wood, "bed_sheet": cream, "telly": _c("c8743c", WARM), "telly_glass": _c("3a4a5c", IRON, {"gloss": 1.0}, 0.0), "shelf": dark, "shelf_red": red, "shelf_blue": teal, "shelf_cream": _c("f2c14e", WARM, {}, 1.0),
		"stool": wood, "desk": wood, "stand": dark, "stand_shade": _c("f2c14e", WARM), "frames": dark, "frames_art": _c("8fc4c8", WALL, {}, 0.0), "ivy": leaf, "ivy_bloom": _c("fff3dc", WALL, {}, 0.6), "boxbed": wood, "boxbed_soil": _c("6a4a3c", WARM, {}, 0.0), "boxbed_leaf": _c("5f9a3c", LEAF, {}, 1.1), "boxbed_fruit": red, "boxbed_cane": _c("d8b070", WARM, {}, 0.8),
		"cistern": _c("b88458", WARM), "cistern_iron": iron, "cistern_roof": teal, "aerial": iron, "aerial_dish": cream, "swing": red, "swing_seat": wood, "swing_chain": iron, "whale": _c("5a9ac0", Color(0.48, 0.52, 0.76), {"moss": 0.25}, 1.8), "whale_slide": _c("ff9a8c", Color(0.66, 0.46, 0.60), {"gloss": 0.4}), "whale_eye": cream, "whale_pupil": _c("2a2430", WARM, {}, 0.0), "whale_spray": _c("d8f0f4", WALL, {}, 1.0),
		"mail": teal, "mail_doors": cream, "mail_slot": _c("3a3040", WARM, {}, 0.0), "no3": red, "no4": _c("e8604a", WALL, {}, 0.0), "no7": _c("4f8f96", WALL, {}, 0.0),
		"trunk": _c("8a5f42", WARM), "car": _c("7fb8ab", Color(0.48, 0.50, 0.68), {"moss": 0.8, "gloss": 0.2}), "car_glass": _c("44586a", WARM, {"gloss": 0.7}), "car_trim": iron, "crown": _c("8cb944", LEAF), "bush": _c("71a43c", LEAF)}, true)
	var beam := BoxMesh.new()
	parts["leg"] = beam

func _guests() -> void:      # monsters who moved in
	for g in [["parcoil", -11.4, 2 * H, -5.4, 1.5, 0.95], ["cobblekit", -12.6, H, -5.6, 1.5, 0.95], ["lunaleia", -12.6, 0.15, -9.8, 1.4, 0.55], ["lamperon", 19.6, 4 * H, -13.0, -2.4, 0.95], ["filamoth", 1.0, 2 * H, -9.6, 0.4, 0.9], ["reeleon", 1.6, 0.0, 5.0, 1.0, 0.95], ["atrilebre", -2.4, 0.0, 1.8, 0.4, 0.9]]:
		var m := Monster.new()
		m.species = g[0]
		m.position = Vector3(g[1], g[2], g[3])
		m.rotation.y = g[4]
		m.scale = Vector3.ONE * g[5]
		add_child(m)
		alive.append(m)
