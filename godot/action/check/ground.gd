extends SceneTree
## Works out where you can walk in a place of places.gd, from all its triangles, and writes it to action/ground/. Run it again after the look of a place has changed. It needs a screen and the small program in tools/ground:
##   g++ -O2 -std=c++17 -pthread -o ground tools/ground/ground.cpp
##   godot --path godot --script action/check/ground.gd -- place=salvador tool=C:/somewhere/ground [map=C:/pictures]
## map draws what it found: light where it is high, red where a wall is.

const Places := preload("res://action/places.gd")
const Ground := preload("res://action/ground.gd")
## By the names of their shaders: what you can neither stand on nor bump into, and what is water.
const AIR := ["sal_pollen", "season_fall", "way_cloud", "globe_glass", "ist_beam", "ist_fall", "ist_sign", "ist_eye", "fun_beam", "fun_light", "sev_beam", "mex_fall", "rail_fall", "rail_mist", "blaze", "flame", "skyline", "wil_strand", "merc_bubble", "sal_bloom", "cai_glass", "way_koi", "poc_still"]
const WATER := ["sea", "way_water", "hk_water", "wil_water", "ist_abyss", "mex_water", "merc_river", "stream", "kyo_wave", "poc_water"]
## By the last word of a part's name: leaves and small things you walk through.
const SOFT := ["leaf", "leaf2", "leaves", "ivy", "bloom", "blooms", "fern", "bush", "bush1", "shrub", "grass", "horn", "in", "throat", "awn", "awn2", "sail", "jib", "cloth", "strand", "mote", "reeds", "lily", "stem", "banana"]

## By the first word: what hangs in the air of the greenhouses, and what grows from their ceilings.
const THIN := ["drops", "splash", "leaves", "grass", "flame", "shards", "hang", "curtain", "star", "moon", "seed", "nest", "kite", "string"]

func _init() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	var about: Dictionary = Places.of(o.place)
	var town = load("res://showcase/%s.gd" % about.scene).new()
	root.add_child(town)
	town.set_process(false)
	await process_frame
	var cell := 0.4
	var room: Rect2 = about.room
	var w := ceili(room.size.x / cell)
	var d := ceili(room.size.y / cell)
	var meshes := {}
	var order := []
	var groups := []
	for g in town.find_children("*", "GeometryInstance3D", true, false):
		var kind := _kind(g)
		if kind < 0 or not (g is MeshInstance3D or g is MultiMeshInstance3D): continue
		if town.people.any(func(p): return p.is_ancestor_of(g)): continue
		var mesh: Mesh = g.mesh if g is MeshInstance3D else g.multimesh.mesh
		if mesh == null: continue
		if not meshes.has(mesh):
			meshes[mesh] = order.size()
			order.append(mesh)
		var places := [g.global_transform]
		if g is MultiMeshInstance3D: places = range(g.multimesh.instance_count).map(func(i): return g.global_transform * g.multimesh.get_instance_transform(i))
		groups.append([meshes[mesh], kind, places])
	var f := FileAccess.open("user://ground.in", FileAccess.WRITE)
	for x in [cell, room.position.x, room.position.y]: f.store_float(x)
	f.store_32(w)
	f.store_32(d)
	var starts: Array = [about.start] + about.get("links", []).map(func(l): return l[1])
	f.store_32(starts.size())
	for v: Vector3 in starts: for x in [v.x, v.y, v.z]: f.store_float(x)
	var way := _way(town, about)
	f.store_32(way.size())
	for v: Vector3 in way: for x in [v.x, v.y, v.z]: f.store_float(x)
	f.store_32(order.size())
	for m: Mesh in order:
		var all := m.get_faces()
		f.store_32(all.size() / 3)
		f.store_buffer(all.to_byte_array())
	f.store_32(groups.size())
	for g in groups:
		f.store_32(g[0])
		f.store_32(g[1])
		f.store_32(g[2].size())
		for t: Transform3D in g[2]: for v: Vector3 in [t.basis.x, t.basis.y, t.basis.z, t.origin]: for x in [v.x, v.y, v.z]: f.store_float(x)
	f.close()
	var said := []
	var bad := OS.execute(o.tool, [ProjectSettings.globalize_path("user://ground.in"), ProjectSettings.globalize_path("user://ground.out")], said, true)
	print(o.place, ": ", "".join(said).strip_edges())
	if bad:
		quit(bad)
		return
	var made := Ground.new()
	made.cell = cell
	made.corner = room.position
	made.wide = w
	made.deep = d
	var data := FileAccess.get_file_as_bytes("user://ground.out")
	var n := (w * d + 1) * 4
	made.first = data.slice(0, n).to_int32_array()
	made.floors = data.slice(n, n + made.first[-1] * 4).to_float32_array()
	made.walls = data.slice(n + made.first[-1] * 4, n + made.first[-1] * 4 + w * d)
	var many := data.slice(-4).to_int32_array()[0]
	made.low = data.slice(-8 - many * 24, -4 - many * 24).to_float32_array()[0]
	var ends := data.slice(-4 - many * 24, -4).to_float32_array() if many else PackedFloat32Array()
	for i in many * 2: made.bridges.append(Vector3(ends[i * 3], ends[i * 3 + 1], ends[i * 3 + 2]))
	DirAccess.make_dir_recursive_absolute("res://action/ground")
	ResourceSaver.save(made, "res://action/ground/%s.res" % o.place, ResourceSaver.FLAG_COMPRESS)
	var end: Vector3 = made.search(about.goal)
	print("    the way goes on at ", about.goal, ", you can come as near as ", end)
	if o.has("map"): _map(made, about, o.map + "/%s.png" % o.place)
	quit()

## The way through it in small steps. A way between cities knows its own (`line`), a city can name one in places.gd (`path`).
func _way(town: Node3D, about: Dictionary) -> Array:
	var way := []
	if town.has_method("line"):
		for i in int((about.start.z - about.goal.z) / 0.4): way.append(town.line(about.start.z - i * 0.4))
	for p: Array in about.get("paths", []):
		for i in p.size() - 1: for k in ceili(p[i].distance_to(p[i + 1]) / 0.4): way.append(p[i].move_toward(p[i + 1], k * 0.4))
	return way

func _kind(g: GeometryInstance3D) -> int:
	var m := g.material_override as ShaderMaterial
	var from := m.shader.resource_path.get_file().get_basename() if m and m.shader else ""
	if from in AIR: return -1
	if from in WATER: return 1
	var what := String(g.get_meta("what", ""))
	if what.get_slice("_", 0) in THIN: return -1
	return -1 if what.get_slice("_", what.get_slice_count("_") - 1) in SOFT or what.get_slice(":", 1) in SOFT else 0

func _map(g, about: Dictionary, to: String) -> void:
	var most := 0.0
	for y in g.floors: most = maxf(most, y)
	var i := Image.create(g.wide, g.deep, false, Image.FORMAT_RGB8)
	for z in g.deep: for x in g.wide:
		var k: int = z * g.wide + x
		if g.first[k + 1] > g.first[k]:
			var t: float = (g.floors[g.first[k + 1] - 1] - g.low) / maxf(most - g.low, 1.0)
			i.set_pixel(x, z, Color.from_hsv(0.62 - 0.5 * t, 0.7, 0.55 + 0.45 * t))
		elif g.walls[k]: i.set_pixel(x, z, Color(0.12 + g.walls[k] / 400.0, 0.08, 0.08))
	for p: Vector3 in [about.start, about.goal]: i.fill_rect(Rect2i(int((p.x - g.corner.x) / g.cell) - 3, int((p.z - g.corner.y) / g.cell) - 3, 7, 7), Color.WHITE if p == about.start else Color.YELLOW)
	i.save_png(to)
