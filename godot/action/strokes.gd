extends RefCounted
## What makes a blow feel like one in an anime: the one who is hit trembles while the picture holds, the light on the fighters' faces, and the last blow of a fight in ink on paper.

const Looks := preload("res://showcase/looks.gd")
const APART := 6.0           # seconds between two pictures of the last blow
## The pictures of the last blow: until when, black paper, ink figures, lines, and how long the paper with the red sun stays. Three changes at most: more in a second can harm people who react to flashes.
const FRAMES := [[0.055, 0.0], [0.115, 1.0]]

var game
var sheet := MeshInstance3D.new()
var paint: ShaderMaterial
var lamp := SpotLight3D.new()
var shaken := {}             # who trembles: how hard
var age := -1.0              # seconds since the last blow; below 0 there is none
var long := 0.0
var rest := 0.0
var at := Vector3.ZERO
var stained: Array = []      # [material, its next pass before]
var tones: Array = []

func build() -> void:
	paint = ShaderMaterial.new()
	paint.shader = preload("res://action/paper.gdshader")
	paint.render_priority = 126
	sheet.mesh = QuadMesh.new()
	sheet.mesh.size = Vector2(2, 2)
	sheet.material_override = paint
	sheet.extra_cull_margin = 16384.0
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.position.z = -1.0
	sheet.visible = false
	game.cam.add_child(sheet)
	# from beside the camera, on people and monsters only: the sun stands behind them, and their faces must stay readable
	lamp.light_color = Color("ffd9b8")
	lamp.light_energy = 0.0
	lamp.spot_range = 13.0
	lamp.spot_angle = 34.0
	lamp.spot_attenuation = 0.6
	lamp.light_cull_mask = Looks.FACES
	lamp.position = Vector3(-0.9, 0.7, 0.0)
	game.cam.add_child(lamp)

func tremble(w, power: float) -> void:
	if w.get("body") and not w.get("giant"): shaken[w] = maxf(shaken.get(w, 0.0), power)

## Someone was beaten by you. grand: a trainer, a soldier or a strong one, for whom the picture stays longer.
func finish(w, grand: bool) -> void:
	if rest > 0.0 or game.trim.calm or game.giant and not game.giant.has_method("room"): return
	if game.wilds.any(func(o): return o != w and game.after_you(o) and o.alive()): return      # only the last one
	age = 0.0
	long = 0.62 if grand else 0.34
	rest = APART
	at = w.position + Vector3(0, w.middle(), 0)
	game.freeze(long)
	_stain([game.hero.body, game.partner.body, w.body])

func tick(real: float) -> void:
	rest = maxf(rest - real, 0.0)
	lamp.light_energy = lerpf(0.22, 0.50, game.wide)
	for w in shaken.keys():
		var gone: bool = not is_instance_valid(w)
		if gone or game.still <= 0.0:
			if not gone:
				w.body.position.x = 0.0
				w.body.position.z = 0.0
			shaken.erase(w)
			continue
		var far: float = 0.05 * shaken[w] * (1.0 if fmod(game.clock, 0.05) < 0.025 else -1.0)
		w.body.position.x = far
		w.body.position.z = far * 0.4
	if age < 0.0: return
	age += real
	if age >= long + 0.10:
		age = -1.0
		sheet.visible = false
		_clean()
		game.hud.modulate.a = 1.0
		return
	var k := FRAMES.filter(func(f): return age >= f[0]).size()
	var black: float = FRAMES[k][1] if k < FRAMES.size() else 0.0
	var on := age - FRAMES[-1][0]                       # since the paper lies there
	var show := 1.0 - smoothstep(long, long + 0.10, age)
	sheet.visible = true
	game.hud.modulate.a = 1.0 - show
	paint.set_shader_parameter("dark", black)
	paint.set_shader_parameter("rays", 1.0 if on < 0.0 else 0.0)
	paint.set_shader_parameter("red", 0.0 if on < 0.0 else 1.0 - pow(1.0 - minf(on / 0.10, 1.0), 3.0))
	paint.set_shader_parameter("cut", clampf(on / 0.09, 0.0, 1.0))
	paint.set_shader_parameter("show", show)
	if not game.cam.is_position_behind(at): paint.set_shader_parameter("at", game.cam.unproject_position(at) / Vector2(game.get_viewport().get_visible_rect().size))
	for t in tones: t.set_shader_parameter("tone", Color(0.93, 0.91, 0.86, show) if black > 0.5 else Color(0.02, 0.015, 0.03, show))

## Gives every part of the fighters one more pass, in ink.
func _stain(who: Array) -> void:
	_clean()
	var seen := {}
	for f in who:
		if f == null or not f.is_visible_in_tree(): continue
		for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or not m.is_visible_in_tree(): continue
			for s in m.mesh.get_surface_count():
				var p: Material = m.get_active_material(s)
				if p is not ShaderMaterial or seen.has(p): continue
				seen[p] = true
				var file: String = p.shader.resource_path.get_file()
				var tint = p.get_shader_parameter("tint")
				if file in ["none.gdshader", "outline.gdshader"] or tint is Color and tint.a < 0.1: continue
				var ink := ShaderMaterial.new()
				ink.shader = preload("res://action/shadow.gdshader")
				ink.render_priority = 127
				for k in ["tex", "cut", "cloth"]:
					var v = p.get_shader_parameter(k)
					if v != null and file == "toon.gdshader": ink.set_shader_parameter(k, v)
				var last: Material = p
				while last.next_pass: last = last.next_pass
				stained.append([last, null])
				last.next_pass = ink
				tones.append(ink)

func _clean() -> void:
	for s in stained: s[0].next_pass = s[1]
	stained.clear()
	tones.clear()
