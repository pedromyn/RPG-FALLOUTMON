extends Node3D
## Kilnip follows you, spits cinders on its own and throws a big one when you ask.

const Monster := preload("res://showcase/monster.gd")
const Shot := preload("res://action/shot.gd")
const WAIT := 7.0

var game
var body := Monster.new()
var facing := 0.0
var spit := 1.5
var burst := 0.0         # time until the big one is ready
var aiming := 0.0
var big := false
var target

func _ready() -> void:
	body.species = "kilnip"
	add_child(body)
	body.scale = Vector3.ONE * 0.78

func ask() -> void:
	if burst > 0.0 or aiming > 0.0: return
	target = game.locked if game.locked else _nearest(11.0, false)
	if target == null:
		game.sound("invalid", -10.0)
		return
	big = true
	aiming = 0.45
	burst = WAIT
	game.sound("tile_ignite", -6.0)

func _nearest(reach: float, only_fighting: bool):
	var best = null
	for w in game.wilds:
		if not w.alive() or (only_fighting and not w.fighting()): continue
		var d: float = w.position.distance_to(position)
		if d < reach and game.world.clear(position + Vector3(0, 0.8, 0), w.position + Vector3(0, 0.8, 0)) >= 1.0:
			reach = d
			best = w
	return best

func tick(dt: float) -> void:
	var hero = game.hero
	burst = maxf(burst - dt, 0.0)
	spit -= dt
	var to: Vector3 = hero.position + Basis(Vector3.UP, hero.facing) * Vector3(1.35, 0, -0.35) - position
	to.y = 0
	var speed := clampf((to.length() - 0.35) * 2.6, 0.0, 7.0)
	if to.length() > 14.0:                         # never left behind
		position = hero.position - hero.forward()
		game.fx.puff(position)
	if aiming > 0.0:
		speed = 0.0
		aiming -= dt
		if target == null or not target.alive(): aiming = 0.0
		else:
			var d: Vector3 = target.position - position
			facing = lerp_angle(facing, atan2(d.x, d.z), 1.0 - exp(-14.0 * dt))
			body.wind = move_toward(body.wind, 1.0, dt * 5.0)
			if aiming <= 0.0: _fire()
	else:
		body.wind = move_toward(body.wind, 0.0, dt * 6.0)
		if speed > 0.1: facing = lerp_angle(facing, atan2(to.x, to.z), 1.0 - exp(-10.0 * dt))
		elif not game.in_fight(): facing = lerp_angle(facing, hero.facing, 1.0 - exp(-3.0 * dt))
		if spit <= 0.0 and not hero.crouched and not game.over:
			target = _nearest(8.0, true)
			spit = 0.4
			if target:
				big = false
				aiming = 0.3
				spit = 2.8
	body.strike = move_toward(body.strike, 0.0, dt * 4.0)
	body.walk = clampf(speed / 3.0, 0.0, 1.8)
	position = game.world.settle(position + to.normalized() * minf(speed * dt, to.length()), 0.3)[0]
	rotation.y = facing
	body.position.y = lerpf(body.position.y, game.world.sink(position), 1.0 - exp(-10.0 * dt))
	body.animate(dt)

func _fire() -> void:
	body.strike = 1.0
	body.wind = 0.0
	var s := Shot.new()
	s.game = game
	s.position = position + Vector3(0, 0.75, 0) + Vector3(sin(facing), 0, cos(facing)) * 0.35
	var aim: Vector3 = target.position + Vector3(0, target.middle(), 0) - s.position
	s.velocity = aim.normalized() * (12.0 if big else 10.0)
	s.damage = 26.0 if big else 7.0
	s.stagger = 1.0 if big else 0.0
	s.size = 0.32 if big else 0.13
	s.tint = Color("ff7a24")
	game.shots.append(s)
	game.add_child(s)
	game.sound("attack_ember", -5.0 if big else -13.0, 0.85 if big else 1.25)
