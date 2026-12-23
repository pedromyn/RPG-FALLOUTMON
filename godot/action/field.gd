extends Node3D
## An open field, far from everything, where you try the fight with the first giant. Only grass, old walls at its edge and the drowned city behind.

const Looks := preload("res://showcase/looks.gd")
const AT := Vector3(-700, 0, 0)
const WIDE := 62.0           # how far you can walk from the middle
var rects: Array = []
var lanes: Array = [{"a": Vector2(AT.x - 0.5, AT.z), "b": Vector2(AT.x + 0.5, AT.z), "w": WIDE}]
var built := false

func here(p: Vector2) -> bool: return p.x < -450.0

func build(world) -> void:
	if built: return
	built = true
	position = AT
	for n in world.get_children(): if n is Node3D and n != world.sun: n.visible = false      # you leave by going back to the title, which builds everything anew
	world.add_child(self)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	ground.mesh.size = Vector2(460, 460)
	ground.material_override = Looks.shader("ground.gdshader")
	add_child(ground)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	_grass(world, rng)
	var stone := Looks.toon({"tint": Color("c9bba4"), "shade": Color(0.52, 0.52, 0.72), "moss": 1.0, "rim": 0.0}, true, 1.6)
	for i in 46:                                  # what is left of a town, all round
		var a := i * TAU / 46.0 + rng.randf_range(-0.05, 0.05)
		var m := MeshInstance3D.new()
		m.mesh = world.parts.get(["wall", "wall", "column", "rubble"][i % 4])
		m.material_override = stone
		m.position = Vector3(sin(a), 0, cos(a)) * rng.randf_range(WIDE + 3.0, WIDE + 9.0)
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
		far.material_override = Looks.shader("skyline.gdshader", {"haze": Color("9fb6c6").lerp(Color("d9dfe0"), rng.randf_range(0.2, 0.7)), "seed": rng.randf() * 50.0, "size": Vector2(far.mesh.size.x, tall)})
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
		if middle.length() > WIDE + 8.0: continue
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
