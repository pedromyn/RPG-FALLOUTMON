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
var own_idea := false    # a partner's own attack, which never knocks a wild monster out

func _ready() -> void:
	for k in [1.0, 0.6]:
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = size * k
		m.mesh.height = size * 2.0 * k
		m.position = -velocity.normalized() * (0.0 if k == 1.0 else size * 1.2)
		m.material_override = Looks.shader("glow.gdshader", {"tint": tint if k == 1.0 else tint.lerp(Color.WHITE, 0.6), "power": 1.25})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)

## Returns false when the ball is spent.
func tick(dt: float) -> bool:
	var was := position
	position += velocity * dt
	life -= dt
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
	if hit: game.fx.burst(position, tint, 7 + int(size * 30.0), 3.0, size * 0.45)
	return not hit

func _touches(p: Vector3, r: float) -> bool:
	return Vector2(p.x - position.x, p.z - position.z).length() < r + size and position.y < p.y + 1.7 and position.y > p.y - 1.0
