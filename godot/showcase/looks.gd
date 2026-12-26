extends RefCounted
## Builds the anime materials.

const DIR := "res://showcase/"
## The game sets this when it draws less, for a simple laptop. See action/trim.gd.
static var light := false

static func shader(file: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + file)
	for k in p: m.set_shader_parameter(k, p[k])
	if file == "grass.gdshader": m.render_priority = -50      # after the ink, before water and effects
	return m

## For scenery. Its outlines come from the ink over the whole picture, see lens().
static func toon(p := {}, _ink := true, _width := 1.6) -> ShaderMaterial: return shader("toon.gdshader", p)

## For people, monsters and what they carry: a line of their own around them, so that they stand out from the scenery.
static func figure(p := {}, lined := true, width := 1.6) -> ShaderMaterial:
	var m := shader("toon.gdshader", p)
	if lined:
		m.next_pass = shader("outline.gdshader", {"width": width})
		for k in ["cloth", "tex", "cut"]:
			if p.has(k): m.next_pass.set_shader_parameter(k, p[k])
	return m

## The ink over the picture: outlines and shade in corners. Add it to the camera, and tell `ink` where the fog begins and ends ("mist").
static var ink: ShaderMaterial
static func lens(p := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = QuadMesh.new()
	m.mesh.size = Vector2(2, 2)
	ink = shader("ink.gdshader", p)
	thin()
	m.material_override = ink
	ink.render_priority = -100      # under grass, water and effects
	m.extra_cull_margin = 16384.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.z = -1.0
	return m

## Less ink work for weak graphics: harder lines, and no shade in corners.
static func thin() -> void:
	if ink == null: return
	ink.set_shader_parameter("fine", not light)
	ink.set_shader_parameter("corners", 0.0 if light else 0.55)

## The layer of people and monsters, for the light that is only for them.
const FACES := 1 << 9
static func face(n: Node) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false): m.layers |= FACES

## Tells what a person's things are made of: whatever is polished is metal, and whatever hangs is cloth.
static func stuff(all: Array) -> void:
	for m in all:
		if not m is ShaderMaterial or not m.shader.resource_path.ends_with("toon.gdshader"): continue
		var shine = m.get_shader_parameter("gloss")
		if shine != null and shine >= 0.5: m.set_shader_parameter("metal", 1.0)
		elif m.get_shader_parameter("cloth"): m.set_shader_parameter("weave", 1.0)
