extends RefCounted
## Makes a town light to draw. Close by, every kind of part stays a group of its own; further off, all parts of a piece of the town become one mesh, drawn in one go.

const Looks := preload("res://showcase/looks.gd")
const EDGE := 0.30           # how much coarser a part may get from afar, in metres
const PLAIN := 1300          # corners. A part with fewer stays as it is: window panes would swell

## parts: the MultiMeshInstance3Ds of the town, laid out in square cells of this size around each one's position. near: how far the single parts are drawn. skip: meshes too small to be seen from there. plants: meshes that may become far coarser, as nobody sees the edges of a leaf.
static func bake(town: Node3D, near: float, cell: float, skip := {}, plants := {}) -> void:
	if DisplayServer.get_name() == "headless": return      # there is nothing to draw, and the meshes are empty
	var paint := Looks.shader("far.gdshader")
	var cells := {}
	for g: MultiMeshInstance3D in town.find_children("*", "MultiMeshInstance3D", true, false):
		var m := g.material_override as ShaderMaterial
		if m == null or g.get_parent() != town or g.visibility_range_end > 0.0 and not skip.has(g.multimesh.mesh): continue
		var what := m.shader.resource_path.get_file()
		if not what in ["toon.gdshader", "glow.gdshader"] or m.get_shader_parameter("tex") or m.get_shader_parameter("cloth") or m.get_shader_parameter("cut"): continue
		if not cells.has(g.position): cells[g.position] = []
		cells[g.position].append(g)
	var small := {}
	for at: Vector3 in cells:
		var box := AABB(Vector3(-cell / 2.0, 0, -cell / 2.0), Vector3(cell, 1, cell))
		for g in cells[at]: box = box.merge(g.get_aabb())
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for g in cells[at]:
			g.custom_aabb = box                                     # so that all of them come and go at the same distance
			g.visibility_range_end = near
			if skip.has(g.multimesh.mesh): continue
			var key := [g.multimesh.mesh, g.material_override]
			if not small.has(key): small[key] = _small(key[0], key[1], plants.has(key[0]))
			for i in g.multimesh.instance_count: st.append_from(small[key], 0, g.multimesh.get_instance_transform(i))
		var far := MeshInstance3D.new()
		far.mesh = st.commit()
		far.position = at
		far.set_meta("afar", true)
		far.material_override = paint
		far.custom_aabb = box
		far.visibility_range_begin = near
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		town.add_child(far)

## The same mesh with fewer triangles, for what stands about by the hundred. It may differ by `edge` metres; small meshes stay as they are.
static func lean(mesh: Mesh, edge := 0.09) -> Mesh:
	if DisplayServer.get_name() == "headless" or not mesh is ArrayMesh or mesh.get_surface_count() != 1 or mesh.surface_get_array_index_len(0) < 3 * PLAIN: return mesh
	var from := mesh.surface_get_arrays(0)
	var maker := ImporterMesh.new()
	maker.add_surface(Mesh.PRIMITIVE_TRIANGLES, from)
	maker.generate_lods(60.0, 60.0, [])
	var out := maker.get_surface_arrays(0)
	var coarser := {}                                                 # Godot picks these by itself further away
	for k in maker.get_surface_lod_count(0):
		if maker.get_surface_lod_size(0, k) <= edge: out[Mesh.ARRAY_INDEX] = maker.get_surface_lod_indices(0, k)
		else: coarser[maker.get_surface_lod_size(0, k)] = maker.get_surface_lod_indices(0, k)
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], coarser)
	made.resource_name = mesh.resource_name
	return made

static func _small(mesh: Mesh, paint: ShaderMaterial, plant := false) -> ArrayMesh:
	var from := mesh.surface_get_arrays(0)
	var index: PackedInt32Array = from[Mesh.ARRAY_INDEX]
	var bare := []
	bare.resize(Mesh.ARRAY_MAX)
	for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]: bare[k] = from[k]
	var maker := ImporterMesh.new()
	maker.add_surface(Mesh.PRIMITIVE_TRIANGLES, bare)
	maker.generate_lods(180.0 if plant else 60.0, 60.0, [])
	from = maker.get_surface_arrays(0)                                # it may have added corners
	for k in maker.get_surface_lod_count(0) if index.size() > (600 if plant else PLAIN) else 0:                          # from fine to coarse. The coarsest that will do
		if maker.get_surface_lod_size(0, k) <= (0.45 if plant else EDGE) and maker.get_surface_lod_indices(0, k).size() > 180: index = maker.get_surface_lod_indices(0, k)
	var glow := 0.0
	var tint: Color
	var shade := Color(0.62, 0.55, 0.72)
	if paint.shader.resource_path.ends_with("glow.gdshader"):
		var p = paint.get_shader_parameter("power")
		glow = p if p != null else 1.3
	else:
		var s = paint.get_shader_parameter("shade")
		if s != null: shade = s
	var t = paint.get_shader_parameter("tint")
	tint = t if t != null else Color.WHITE
	var new := {}
	var old: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var turned: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
	var spots := PackedVector3Array()
	var normals := PackedVector3Array()
	for i in index.size():
		if not new.has(index[i]):
			new[index[i]] = spots.size()
			spots.append(old[index[i]])
			normals.append(turned[index[i]])
		index[i] = new[index[i]]
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	var colours := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	colours.resize(spots.size())
	uv.resize(spots.size())
	uv2.resize(spots.size())
	colours.fill(tint)
	uv.fill(Vector2(shade.r, shade.g))
	uv2.fill(Vector2(shade.b, glow))
	out[Mesh.ARRAY_VERTEX] = spots
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colours
	out[Mesh.ARRAY_TEX_UV] = uv
	out[Mesh.ARRAY_TEX_UV2] = uv2
	out[Mesh.ARRAY_INDEX] = index
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return made
