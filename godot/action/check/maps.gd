extends SceneTree
## Draws the ground of the places before the journey for the map (action/map.gd): what you can walk on, what stands there and where water is. Run it again after one of them changed. From the repository root:
##   godot --headless --path godot --script action/check/maps.gd -- only=outside,railway
## The cities and ways of the journey need nothing: the map reads action/ground/ itself.

const Map := preload("res://action/map.gd")
const SIDE := 4.0            # of the squares the solid things are sorted into

func _init() -> void:
	var options := {}
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var game = load("res://action/action.tscn").instantiate()
	game.file = ""
	root.add_child(game)
	await process_frame
	game.set_process(false)
	for n: String in Map.AREAS:
		if options.has("only") and not n in options.only.split(","): continue
		_draw(game.world, n)
	quit()

func _draw(world, n: String) -> void:
	var about: Dictionary = Map.AREAS[n]
	match n:
		"railway": world.railway.build(world)
		"capital": world.capital.build(world)
		"mercy": world.willow.build(world)
	var squares := {}
	for s in world.solids:
		var big: float = s.r if s.has("r") else s.h.length()
		for x in range(floori((s.p.x - big) / SIDE), floori((s.p.x + big) / SIDE) + 1): for z in range(floori((s.p.y - big) / SIDE), floori((s.p.y + big) / SIDE) + 1):
			if not squares.has(Vector2i(x, z)): squares[Vector2i(x, z)] = []
			squares[Vector2i(x, z)].append(s)
	var r: Rect2 = about.room
	var wide := int(r.size.x / about.cell)
	var deep := int(r.size.y / about.cell)
	var image := Image.create(wide, deep, false, Image.FORMAT_RG8)
	for j in deep:
		for i in wide:
			var p := r.position + Vector2(i + 0.5, j + 0.5) * float(about.cell)
			var y: float = world.height(p)
			image.set_pixel(i, j, Color(_kind(world, n, p, y, squares.get(Vector2i(floori(p.x / SIDE), floori(p.y / SIDE)), [])) / 255.0, clampf(y * Map.STEEP + Map.LOW, 0, 255) / 255.0, 0))
	ResourceSaver.save(image, "res://action/ground/map_%s.res" % n, ResourceSaver.FLAG_COMPRESS)
	print(n, " ", wide, " x ", deep)

func _kind(world, n: String, p: Vector2, y: float, near: Array) -> int:
	var at := Vector3(p.x, y, p.y)
	for s in near: if s.tall > y + 0.7 and s.get("low", -9.0) < y + 1.6 and world._inside(s, at + Vector3(0, 0.8, 0), 0.0): return Map.WALL
	if n == "mercy": return Map.GROUND if Vector2(world.willow._stand(at - world.Willow.AT).x + world.Willow.AT.x - p.x, world.willow._stand(at - world.Willow.AT).z + world.Willow.AT.z - p.y).length() < 0.3 else Map.WATER
	if world.on_land(p).distance_to(p) > 0.3: return Map.WATER if n == "outside" and y < -0.3 else Map.WILD
	if world.PONDS.any(func(w): return Vector2(p.x - w.x, p.y - w.y).length() < w.z): return Map.WATER
	if n == "outside":
		if world.in_tall_grass(at): return Map.GRASS
		if p.y > -62.0 and p.x > -6.0 and p.x < 6.0 and absf(p.x - world.path_x(p.y)) < 1.3 or p.y > -30.0 and world._to_side(at) < 1.1: return Map.PATH
		for way in [world.road, world.hill]:
			if not way.here(p): continue
			for l in way.lanes: if Geometry2D.get_closest_point_to_segment(p, l.a, l.b).distance_to(p) < minf(l.w, 1.6): return Map.PATH
		for l in world.seaside.lanes: if Geometry2D.get_closest_point_to_segment(p, Vector2(l.a.x, l.a.z), Vector2(l.b.x, l.b.z)).distance_to(p) < l.w: return Map.PATH
	return Map.GROUND
