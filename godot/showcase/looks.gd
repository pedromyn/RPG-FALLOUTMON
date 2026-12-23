extends RefCounted
## Builds the anime materials.

static var light := false      # for weak graphics cards; set before the world is built
const DIR := "res://showcase/"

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
	if light:
		ink.set_shader_parameter("fine", false)
		ink.set_shader_parameter("corners", 0.0)
	m.material_override = ink
	ink.render_priority = -100      # under grass, water and effects
	m.extra_cull_margin = 16384.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.z = -1.0
	return m
