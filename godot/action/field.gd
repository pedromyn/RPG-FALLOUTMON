extends Node3D
## An open field, far from everything, where you try the fight with the first giant. Only grass, old walls at its edge and the drowned city behind.

const Looks := preload("res://showcase/looks.gd")
const HERE := Vector3(-700, 0, 0)
static var AT := HERE        # the middle of a giant's ground: here, or in its city, see arena.gd
const WIDE := 62.0           # how far you can walk from the middle
var rects: Array = []
var lanes: Array = [{"a": Vector2(AT.x - 0.5, AT.z), "b": Vector2(AT.x + 0.5, AT.z), "w": WIDE}]
var built := false
var stage = null              # the brink of a last fight, which stands in for the field: see brink.gd
var torn := false            # the field of the second giant: a chasm at its far side, out of which it climbs
const EDGE := -23.0          # where the chasm begins
const GAP := 24.0            # half its width
const DEEP := 52.0           # how far it runs

func here(p: Vector2) -> bool: return p.x < -450.0

func build(world) -> void:
	if built: return
	built = true
	position = AT
	for n in world.get_children(): if n is Node3D and n != world.sun: n.visible = false      # you leave by going back to the title, which builds everything anew
	world.add_child(self)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for r: Rect2 in ([Rect2(-230, EDGE, 460, 230 - EDGE), Rect2(-230, EDGE - DEEP, 230 - GAP, DEEP), Rect2(GAP, EDGE - DEEP, 230 - GAP, DEEP), Rect2(-230, -230, 460, 230 + EDGE - DEEP)] if torn else [Rect2(-230, -230, 460, 460)]):
		var ground := MeshInstance3D.new()
		ground.mesh = PlaneMesh.new()
		ground.mesh.size = r.size
		ground.position = Vector3(r.get_center().x, 0, r.get_center().y)
		ground.material_override = Looks.shader("ground.gdshader")
		add_child(ground)
	if torn: _chasm(rng)
	_grass(world, rng)
	var stone := Looks.toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72), "moss": 1.0, "rim": 0.0}, true, 1.6)
	for i in 46:                                  # what is left of a town, all round
		var a := i * TAU / 46.0 + rng.randf_range(-0.05, 0.05)
		var m := MeshInstance3D.new()
		m.mesh = world.parts.get(["wall", "wall", "column", "rubble"][i % 4])
		m.material_override = stone
		m.position = Vector3(sin(a), 0, cos(a)) * rng.randf_range(WIDE + 3.0, WIDE + 9.0)
		if torn and absf(m.position.x) < GAP + 6.0 and m.position.z < 0.0: m.position.z -= 30.0
		m.rotation.y = a + rng.randf_range(-0.4, 0.4)
		m.scale = Vector3.ONE * rng.randf_range(1.8, 3.4)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.lod_bias = 0.3
		add_child(m)
	for i in 44:
		var tall := rng.randf_range(12, 46)
		var far := MeshInstance3D.new()
		far.mesh = BoxMesh.new()
		far.mesh.size = Vector3(rng.randf_range(7, 15), tall, 6)
		far.material_override = Looks.shader("skyline.gdshader", {"haze": Color("a87896").lerp(Color("e3a596"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(far.mesh.size.x, tall)})
		var a := i * TAU / 44.0 + rng.randf_range(-0.06, 0.06)
		far.position = Vector3(sin(a), 0, cos(a)) * rng.randf_range(118, 150) + Vector3(0, tall * 0.42, 0)
		far.rotation = Vector3(0, a, rng.randf_range(-0.08, 0.08))
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		far.extra_cull_margin = 200.0
		add_child(far)

func _grass(world, rng: RandomNumberGenerator) -> void:
	const CELL := 11.0
	var blades: Mesh = world._blades(0.34, 0.024)
	var paint := Looks.shader("grass.gdshader")
	world.grasses.append(paint)
	for x in range(-6, 6): for z in range(-6, 6):
		var middle := Vector3((x + 0.5) * CELL, 0, (z + 0.5) * CELL)
		if middle.length() > WIDE + 8.0 or torn and absf(middle.x) < GAP + CELL * 0.5 + 0.5 and middle.z < EDGE + CELL * 0.5 + 0.5: continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = blades
		mm.instance_count = 1100
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.6, 1.3), 1)), Vector3(rng.randf() - 0.5, 0, rng.randf() - 0.5) * CELL))
			mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
		var g := MultiMeshInstance3D.new()
		g.multimesh = mm
		g.position = middle
		g.material_override = paint
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visibility_range_end = 18.0 if world.trim.light else 34.0
		world.tufts.append(g)
		if world.trim.light: mm.visible_instance_count = mm.instance_count * 2 / 5
		add_child(g)

## The walls of the chasm, its broken rim, the light far down and the cracks that run from it.
func _chasm(rng: RandomNumberGenerator) -> void:
	rects = [Rect2(AT.x - 42.0, AT.z + EDGE + 2.0, 84.0, 41.0)]
	for s in [-1.0, 1.0]: rects.append(Rect2(AT.x + (GAP + 2.0 if s > 0.0 else -42.0), AT.z + EDGE - 13.0, 40.0 - GAP, 18.0))
	lanes = []
	var rock := Looks.toon({"tint": Color("8d7f92"), "shade": Color(0.46, 0.44, 0.70), "rim": 0.0}, false)
	var lit := Looks.shader("glow.gdshader", {"tint": Color("8cff4a"), "power": 1.3})
	var dark := Looks.toon({"tint": Color("2a1c44"), "shade": Color(0.6, 0.5, 0.8)}, false)
	var box := BoxMesh.new()
	var stones := MultiMesh.new()
	stones.transform_format = MultiMesh.TRANSFORM_3D
	stones.mesh = box
	var at: Array[Transform3D] = []
	var add := func(p: Vector3, size: Vector3, turn := Vector3.ZERO) -> void: at.append(Transform3D(Basis.from_euler(turn) * Basis.from_scale(size), p))
	for k in 5:                                   # layers of rock, each a little further in
		var y := -4.0 - k * 8.0
		var g := GAP - k * 0.9 + 6.0
		add.call(Vector3(0, y, EDGE + 6.0 - k * 0.9), Vector3(GAP * 2.0 + 12.0, 7.9, 12.0))
		add.call(Vector3(0, y, EDGE - DEEP - 6.0), Vector3(GAP * 2.0 + 12.0, 7.9, 12.0))
		for s in [-1.0, 1.0]: add.call(Vector3(s * g, y, EDGE - DEEP * 0.5), Vector3(12.0, 7.9, DEEP + 10.0))
	for i in 70:                                  # the rim
		var u := rng.randf_range(-1.0, 1.0)
		var size := rng.randf_range(0.6, 2.2)
		var p := Vector3(u * GAP, 0, EDGE - rng.randf_range(0.0, 0.8)) if i % 2 == 0 else Vector3((GAP - rng.randf_range(0.0, 0.8)) * signf(u), 0, EDGE - absf(u) * DEEP)
		add.call(p, Vector3(size * 1.5, size * 0.5, size), Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3)))
	for i in 26:                                  # and what floats above it
		var size := rng.randf_range(0.8, 3.4)
		add.call(Vector3(rng.randf_range(14.0, 34.0) * (1.0 if i % 2 else -1.0), rng.randf_range(9.0, 34.0), EDGE - rng.randf_range(8.0, 50.0)), Vector3(size, size * 0.8, size * 1.2), Vector3(rng.randf() * TAU, rng.randf() * TAU, 0))
	stones.instance_count = at.size()
	for i in at.size(): stones.set_instance_transform(i, at[i])
	var all := MultiMeshInstance3D.new()
	all.multimesh = stones
	all.material_override = rock
	add_child(all)
	var glow := MeshInstance3D.new()
	glow.mesh = PlaneMesh.new()
	glow.mesh.size = Vector2(GAP * 2.0, DEEP)
	glow.position = Vector3(0, -36.0, EDGE - DEEP * 0.5)
	glow.material_override = lit
	add_child(glow)
	for i in 11:                                  # cracks
		var p := Vector2(rng.randf_range(-GAP, GAP), EDGE) if i < 7 else Vector2((GAP if i % 2 else -GAP), EDGE - rng.randf_range(2.0, 14.0))
		var way := Vector2(p.x * 0.02, 1.0).normalized() if i < 7 else Vector2(signf(p.x), rng.randf_range(-0.2, 0.5)).normalized()
		var pts: Array[Vector2] = [p]
		for k in rng.randi_range(5, 10):
			p += way.rotated(rng.randf_range(-0.7, 0.7)) * rng.randf_range(1.6, 3.4)
			pts.append(p)
		for k in 2:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for j in pts.size():
				var side := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized().orthogonal() * (0.75 if k == 0 else 0.32) * (1.0 - float(j) / (pts.size() - 1))
				for m in [-1.0, 1.0]:
					st.set_normal(Vector3.UP)
					st.add_vertex(Vector3(pts[j].x + side.x * m, 0.10 + 0.04 * k, pts[j].y + side.y * m))
			var crack := MeshInstance3D.new()
			crack.mesh = st.commit()
			crack.material_override = dark if k == 0 else lit
			crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(crack)
