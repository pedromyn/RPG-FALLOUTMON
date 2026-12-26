extends RefCounted
## Puts the fight with a giant into its city. The giants reckon from Field.AT, with the ground at height 0, so for the fight the whole city is moved until the middle of the giant's ground lies there.
## places.gd says it with "giant": who (a key of game.Giants), at (the middle of its ground, in the scene), wide (how far you can walk from there), and if needed roam (how far it walks itself), near (where you call it from), plates (ground that is only there for the fight) and clear (so far from the middle the giant has flattened everything; the plates are then the bare ground, where trunks and houses stood).

const Places := preload("res://action/places.gd")
const Place := preload("res://action/place.gd")
const Field := preload("res://action/field.gd")
const Looks := preload("res://showcase/looks.gd")
const Model := {"ladeira": "res://showcase/ladeira.gd", "vao": "res://showcase/vao.gd"}

static func about(key: String) -> Dictionary: return Places.ALL.get(key, {}).get("giant", {})
static func near(key: String) -> Vector3: return about(key).get("near", about(key).at)

static func open(game, key: String) -> void:
	var a := about(key)
	Place.AT = Place.FAR - a.at
	Field.AT = Place.FAR
	game.world.enter(key)
	var p = game.world.place
	p.ring = a.wide
	p.plates = a.get("plates", [])
	p.plate_y = a.at.y
	for b in p.folk: b.visible = false                  # they have run away
	p.folk = []
	if a.has("clear"): _trample(p, a.at, a.clear)
	else: for r in p.plates: _plate(p, r, a.at.y)
	var edge := MeshInstance3D.new()                    # where the fight ends
	edge.mesh = load("res://action/giant.gd")._wall()
	edge.scale = Vector3(a.wide, 2.2, a.wide)
	edge.position = a.at
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.albedo_color = Color("ffd45a", 0.16)
	edge.material_override = glow
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(edge)

static func close(game) -> void:
	if game.world.place: game.world.place.leave()
	Place.AT = Place.FAR
	Field.AT = Field.HERE

## Nothing is left standing around the middle.
static func _trample(place, at: Vector3, far: float) -> void:
	for g in place.town.find_children("*", "MultiMeshInstance3D", true, false):
		var mm: MultiMesh = g.multimesh
		var on: Transform3D = place.town.global_transform.affine_inverse() * g.global_transform
		for i in mm.instance_count:
			var t := mm.get_instance_transform(i)
			var p := on * t.origin
			if Vector2(p.x - at.x, p.z - at.z).length() < far and p.y > at.y - 2.0: mm.set_instance_transform(i, Transform3D(t.basis.scaled(Vector3.ONE * 0.0001), t.origin))
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var stones := MultiMeshInstance3D.new()             # what the houses were made of
	stones.multimesh = MultiMesh.new()
	stones.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	stones.multimesh.mesh = BoxMesh.new()
	stones.multimesh.instance_count = 90
	for i in 90:
		var a := rng.randf() * TAU
		var size := rng.randf_range(0.3, 1.3)
		var q := at + Vector3(sin(a), 0, cos(a)) * rng.randf_range(far * 0.86, far + 1.0)
		stones.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf())).scaled(Vector3(size * 1.4, size * 0.7, size)), place.floor_.search(q) if size > 0.5 else q))
	stones.material_override = Looks.toon({"tint": Color("d8a080"), "shade": Color(0.62, 0.50, 0.70), "rim": 0.0}, false)
	place.add_child(stones)

## Pieces of street that hang over the depth, side by side.
static func _plate(place, r: Rect2, y: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var at := []
	var x := r.position.x
	while x < r.end.x:
		var w := minf(rng.randf_range(4.5, 7.0), r.end.x - x)
		var z := r.position.y
		while z < r.end.y:
			var d := minf(rng.randf_range(4.0, 8.0), r.end.y - z)
			var deep := rng.randf_range(1.2, 4.5)
			at.append(Transform3D(Basis.from_scale(Vector3(w - 0.12, deep, d - 0.12)), Vector3(x + w * 0.5, y - deep * 0.5 - rng.randf() * 0.04, z + d * 0.5)))
			z += d
		x += w
	var g := MultiMeshInstance3D.new()
	g.multimesh = MultiMesh.new()
	g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	g.multimesh.use_colors = false
	g.multimesh.mesh = BoxMesh.new()
	g.multimesh.instance_count = at.size()
	for i in at.size(): g.multimesh.set_instance_transform(i, at[i])
	g.material_override = Looks.toon({"tint": Color("c4b496"), "shade": Color(0.52, 0.46, 0.70), "rim": 0.0}, false)
	place.add_child(g)

## It lies there asleep before you wake it, and again when it is over.
static func asleep(key: String) -> Node3D:
	var a := about(key)
	var b: Node3D = load(Model[a.who]).new()
	b.asleep = true
	if a.who == "ladeira": b.kneel = 1.0
	else:
		b.scale = Vector3.ONE * 8.0
		b.rise = -3.2
	b.position = a.at + (Vector3(0, 0, -34) if a.who == "vao" else Vector3.ZERO)
	return b
