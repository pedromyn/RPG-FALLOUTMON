extends RefCounted
## What makes a blow feel like one in an anime: the one who is hit trembles while the picture holds, the light on the fighters' faces, and thin streaks at the rim of the screen for the heaviest blows.

const Looks := preload("res://showcase/looks.gd")
const APART := 1.5           # seconds between two such effects
const LONG := 0.22           # how long the streaks take to fade

var game
var sheet := MeshInstance3D.new()
var paint: ShaderMaterial
var lamp := SpotLight3D.new()
var shaken := {}             # who trembles: how hard
var age := -1.0              # seconds since the blow; below 0 there is none
var rest := 0.0
var at := Vector3.ZERO

func build() -> void:
	paint = ShaderMaterial.new()
	paint.shader = preload("res://action/streaks.gdshader")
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
	if w.get("body") and not w.get("giant"): shaken[w] = [maxf(shaken[w][0] if shaken.has(w) else 0.0, power), 0.06]

## A heavy blow lands at p: streaks at the rim of the screen point at it for a moment. The owner wants it subtle: never cover the middle.
func frame(p: Vector3) -> void:
	if rest > 0.0 or game.trim.calm: return
	age = 0.0
	rest = APART
	at = p
	paint.set_shader_parameter("seed", randf() * 50.0)
	tick(0.0)

func tick(real: float) -> void:
	rest = maxf(rest - real, 0.0)
	lamp.light_energy = lerpf(0.22, 0.50, game.wide)
	for w in shaken.keys():
		var gone: bool = not is_instance_valid(w)
		if gone or shaken[w][1] <= 0.0 and game.still <= 0.0:
			if not gone:
				w.body.position.x = 0.0
				w.body.position.z = 0.0
			shaken.erase(w)
			continue
		shaken[w][1] -= real
		var far: float = 0.05 * shaken[w][0] * (1.0 if fmod(game.clock, 0.05) < 0.025 else -1.0)
		w.body.position.x = far
		w.body.position.z = far * 0.4
	if age < 0.0: return
	age += real
	sheet.visible = age < LONG
	if age >= LONG:
		age = -1.0
		return
	paint.set_shader_parameter("show", pow(1.0 - age / LONG, 1.5))
	if not game.cam.is_position_behind(at): paint.set_shader_parameter("at", game.cam.unproject_position(at) / Vector2(game.get_viewport().get_visible_rect().size))
