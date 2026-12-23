extends RefCounted
## Builds the anime materials.

const DIR := "res://showcase/"
## The game sets this when it draws less, for a simple laptop. See action/trim.gd.
static var light := false

static func shader(file: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + file)
	for k in p: m.set_shader_parameter(k, p[k])
	return m

static func toon(p := {}, ink := true, width := 1.6) -> ShaderMaterial:
	var m := shader("toon.gdshader", p)
	if ink:
		m.next_pass = shader("outline.gdshader", {"width": width})
		for k in ["cloth", "tex", "cut"]:
			if p.has(k): m.next_pass.set_shader_parameter(k, p[k])
	return m
