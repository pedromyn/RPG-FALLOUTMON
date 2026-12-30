extends Node3D
## A flying ball of water or fire.

const Looks := preload("res://showcase/looks.gd")
var game
var velocity: Vector3
var damage := 0.0
var from_wild := false
var by = null            # the wild one that threw it
var size := 0.16
var life := 2.0
var tint := Color("5fd0ea")
var stagger := 0.0
var type := "Ember"
var blow := 0.0          # how hard the screen feels it: the hero's own spells
var look := ""           # "fire", "water" or a plain ball
var age := 0.0
var core: MeshInstance3D
var halo: MeshInstance3D
var flames: Array = []
var own_idea := false    # a partner's own attack, which never knocks a wild monster out

## A wild one's shot has only its colour to go by, and blue fire stays a plain ball.
func _look() -> String:
	if tint.r > 0.85 and tint.g < 0.76 and tint.b < 0.5 and (from_wild or type == "Ember"): return "fire"
	if tint.b > tint.r + 0.12 and tint.g > tint.r and (from_wild or type == "Tide"): return "water"
	return ""

func _ready() -> void:
	look = _look()
	if look == "fire": return _fire()
	if look == "water": return _water()
	for k in [1.0, 0.6]:
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = size * k
		m.mesh.height = size * 2.0 * k
		m.position = -velocity.normalized() * (0.0 if k == 1.0 else size * 1.2)
		m.material_override = Looks.shader("glow.gdshader", {"tint": tint if k == 1.0 else tint.lerp(Color.WHITE, 0.6), "power": 1.25})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)

func _fire() -> void:
	core = MeshInstance3D.new()
	core.mesh = SphereMesh.new()
	core.mesh.radius = size
	core.mesh.height = size * 2.0
	core.mesh.radial_segments = 16
	core.mesh.rings = 10
	var body := ShaderMaterial.new()
	body.shader = load("res://action/firecore.gdshader")
	core.material_override = body
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(core)
	for i in 4:
		var card := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(size * 1.7, size * 2.6)
		card.mesh = quad
		var mat := ShaderMaterial.new()
		mat.shader = load("res://action/fireball.gdshader")
		mat.set_shader_parameter("seed", float(i) * 1.7)
		card.material_override = mat
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		card.rotation.y = i * TAU / 4.0
		card.position = Vector3(0, size * 0.7, 0)
		add_child(card)
		flames.append(card)

func _water() -> void:
	core = MeshInstance3D.new()
	core.mesh = SphereMesh.new()
	core.mesh.radius = size
	core.mesh.height = size * 2.05
	core.mesh.radial_segments = 18
	core.mesh.rings = 10
	var mat := ShaderMaterial.new()
	mat.shader = load("res://action/waterball.gdshader")
	mat.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	core.material_override = mat
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(core)
	halo = _skin(size * 0.38, Color("e8fbff"), 1.35)
	halo.position = Vector3(-size * 0.28, size * 0.32, size * 0.22)
	add_child(halo)

func _skin(r: float, colour: Color, power: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = r
	m.mesh.height = r * 2.0
	m.mesh.radial_segments = 14
	m.mesh.rings = 7
	m.material_override = Looks.shader("glow.gdshader", {"tint": colour, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func _pose() -> void:
	if look == "": return
	if velocity.length() > 0.05 and absf(velocity.normalized().dot(Vector3.UP)) < 0.98: look_at(global_position + velocity, Vector3.UP)
	if look == "fire":
		core.scale = Vector3.ONE * (1.0 + 0.08 * sin(age * 22.0) + 0.04 * sin(age * 37.0))
		for i in flames.size():
			flames[i].scale = Vector3(1.0 + 0.08 * sin(age * 18.0 + i), 1.05 + 0.14 * sin(age * 15.0 + i * 1.3), 1.0)
			flames[i].rotation.z = 0.08 * sin(age * 11.0 + i)
		if randf() < 0.4: game.fx.spray(position + Vector3(0, size * 0.7, 0), velocity, "Ember", size * 0.24)
	else:
		var wobble := 0.08 * sin(age * 16.0)
		core.scale = Vector3(1.0 + wobble, 1.12 - 0.75 * wobble, 1.0 + wobble)
		game.fx.spray(position, velocity, "Tide", size * 0.38)

## Returns false when the ball is spent.
func tick(dt: float) -> bool:
	var was := position
	position += velocity * dt
	life -= dt
	age += dt
	_pose()
	var across: Vector3 = velocity.cross(game.cam.global_position - position).normalized() * size * 1.1      # a tail that always shows its width
	for k in 2: game.fx.swing(position + across * [1, -1][k], position, tint, self, 0.0, 1 + k)
	var low := 0.0
	if game.world.hill.here(Vector2(position.x, position.z)):      # it follows the slope
		low = game.world.height(Vector2(position.x, position.z))
		position.y += low - game.world.height(Vector2(was.x, was.z))
	var hit := life <= 0.0 or position.y < low + 0.05
	if from_wild:
		for who in game.targets(by):
			if hit or not _touches(who.position, 0.45): continue
			if who != game.hero: who.knock(damage, velocity.normalized() * 2.5)
			else:
				game.claws.by = by
				var felt: bool = who.hurt(damage, velocity.normalized() * 2.5)
				game.claws.by = null
				if not felt: return true
			hit = true
	else:
		for w in game.wilds:
			if not hit and w.alive() and _touches(w.position, w.radius):
				w.hurt(damage, velocity.normalized() * (1.0 + stagger * 3.0), {"type": type, "stagger": stagger, "own_idea": own_idea})
				if blow <= 0.0: game.claws.helped(w, velocity.normalized(), damage, not own_idea)
				else:
					game.impact(position, velocity.normalized(), blow, tint)
					game.aura.landed()
				hit = true
	if not hit and game.world.clear(was, position) < 1.0: hit = true
	if hit:
		game.fx.burst(position, tint, 7 + int(size * 30.0), 3.0, size * 0.45, {"fire": "Ember", "water": "Tide"}.get(look, "" if from_wild else type))
		if look == "water": game.fx.rain(position, tint, 0.45 + size, 8)
		if look == "fire": game.fx.puff(position, Color("94807a"), 0.10 + size * 0.6, 4)
	return not hit

func _touches(p: Vector3, r: float) -> bool:
	return Vector2(p.x - position.x, p.z - position.z).length() < r + size and position.y < p.y + 1.7 and position.y > p.y - 1.0
