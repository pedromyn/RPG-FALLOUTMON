extends Node3D
## Your active monster. It follows you, attacks on its own and uses its special when you ask.

const Monster := preload("res://showcase/monster.gd")
const Shot := preload("res://action/shot.gd")
const Dex := preload("res://action/dex.gd")

var game
var species := ""
var team: Array = []       # species you have, in the order you met them
var bodies := {}
var body
var kind: Dictionary
var facing := 0.0
var spit := 1.5
var burst := {}            # species -> time until its special is ready
var aiming := 0.0
var big := false
var target
var dash := 0.0            # Tinhorn's run-up
var struck: Array = []
var swap := 0.0

func join(new_one: String) -> void:
	team.append(new_one)
	burst[new_one] = 0.0
	var b := Monster.new()
	b.species = new_one
	b.scale = Vector3.ONE * Dex.MONSTERS[new_one].size
	b.visible = false
	add_child(b)
	bodies[new_one] = b
	if species == "": call_out(new_one)

## Only one monster is out at a time.
func call_out(which: String) -> bool:
	if which == species or not which in team or swap > 0.0: return false
	if body:
		body.visible = false
		game.fx.puff(position + Vector3(0, 0.2, 0), Color("fff3dc"), 0.3, 8)
		swap = 1.0
	species = which
	kind = Dex.MONSTERS[which]
	body = bodies[which]
	body.visible = true
	body.hop = 0.7
	aiming = 0.0
	dash = 0.0
	spit = 1.2
	game.sound("turn", -8.0, 1.3)
	return true

func ready_part() -> float:
	return 1.0 - burst[species] / kind.wait

func ask() -> void:
	if burst[species] > 0.0 or aiming > 0.0 or dash > 0.0: return
	if species in ["bottlenewt", "sodger"]: target = null     # these help you, no enemy needed
	else:
		target = game.locked if game.locked else _nearest(11.0, false)
		if target == null:
			game.sound("invalid", -10.0)
			return
	big = true
	aiming = 0.45
	burst[species] = kind.wait
	game.sound("tile_ignite" if species == "kilnip" else "confirm", -6.0)

func _nearest(reach: float, own_idea: bool):
	var best = null
	for w in game.wilds:
		if not w.alive() or (own_idea and (not w.fighting() or w.catchable())): continue   # it leaves the ones you can catch to you
		var d: float = w.position.distance_to(position)
		if d < reach and game.world.clear(position + Vector3(0, 0.8, 0), w.position + Vector3(0, 0.8, 0)) >= 1.0:
			reach = d
			best = w
	return best

func tick(dt: float) -> void:
	var hero = game.hero
	for k in burst: burst[k] = maxf(burst[k] - dt, 0.0)
	swap = maxf(swap - dt, 0.0)
	spit -= dt
	var to: Vector3 = hero.position + Basis(Vector3.UP, hero.facing) * Vector3(1.35, 0, -0.35) - position
	to.y = 0
	var speed := clampf((to.length() - 0.35) * 2.6, 0.0, 7.0)
	if to.length() > 14.0:                         # never left behind
		position = hero.position - hero.forward()
		game.fx.puff(position)
	if dash > 0.0:
		_dash(dt)
		speed = 0.0
	elif aiming > 0.0:
		speed = 0.0
		aiming -= dt
		if target != null and not target.alive(): aiming = 0.0
		else:
			if target != null:
				var d: Vector3 = target.position - position
				facing = lerp_angle(facing, atan2(d.x, d.z), 1.0 - exp(-14.0 * dt))
			body.wind = move_toward(body.wind, 1.0, dt * 5.0)
			if aiming <= 0.0: _act()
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
				spit = kind.rest
	body.strike = move_toward(body.strike, 0.0, dt * 4.0)
	body.walk = 1.8 if dash > 0.0 else clampf(speed / 3.0, 0.0, 1.8)
	position = game.world.settle(position + to.normalized() * minf(speed * dt, to.length()), 0.3)[0]
	rotation.y = facing
	body.position.y = lerpf(body.position.y, game.world.sink(position) if species != "filamoth" else 0.0, 1.0 - exp(-10.0 * dt))
	body.animate(dt)

func _hit(w, damage: float, stagger: float) -> void:
	var d: Vector3 = w.position - position
	d.y = 0
	w.hurt(damage, d.normalized() * (1.0 + stagger * 2.0), {"type": kind.type, "stagger": stagger, "own_idea": not big})

func _throw(speed: float, damage: float, size: float, stagger: float) -> void:
	var s := Shot.new()
	s.game = game
	s.position = position + Vector3(0, 0.75, 0) + Vector3(sin(facing), 0, cos(facing)) * 0.35
	s.velocity = (target.position + Vector3(0, target.middle(), 0) - s.position).normalized() * speed
	s.damage = damage
	s.stagger = stagger
	s.size = size
	s.type = kind.type
	s.own_idea = not big
	s.tint = Color("ff7a24") if species == "kilnip" else Color("5fd0ea")
	game.shots.append(s)
	game.add_child(s)

func _act() -> void:
	body.strike = 1.0
	body.wind = 0.0
	match species:
		"kilnip":
			if big: _throw(12.0, 26.0, 0.32, 1.0)
			else: _throw(10.0, 7.0, 0.13, 0.0)
			game.sound("attack_ember", -5.0 if big else -13.0, 0.85 if big else 1.25)
		"bottlenewt":
			if big:
				game.hero.heal(35.0)
				for i in 10: game.fx.burst(game.hero.position + Vector3(randf_range(-0.8, 0.8), 2.2, randf_range(-0.8, 0.8)), Color("7fdcf2"), 2, 1.5, 0.06)
				game.fx.ring(game.hero.position + Vector3(0, 0.1, 0), Color("7fdcf2"), 1.6)
			else:
				for i in 3: game.later(i * 0.12, func(): if target and target.alive(): _throw(12.0, 3.0, 0.12, 0.0))
			game.sound("attack_tide", -8.0, 1.1)
		"sodger":
			if big:
				game.hero.shield = 8.0
				game.fx.ring(game.hero.position + Vector3(0, 0.1, 0), Color("a8e07a"), 1.6)
				game.fx.number(game.hero.position + Vector3(0, 1.9, 0), "Turf wall", Color("b8f07a"), 0.9)
			else:
				var at: Vector3 = target.position
				game.fx.thorns(at, 0.9)
				for w in game.wilds:
					if w.alive() and w.position.distance_to(at) < 1.0 + w.radius: _hit(w, 9.0, 0.0)
			game.sound("attack_bloom", -8.0, 1.1)
		"tinhorn":
			dash = 0.8 if big else 0.6
			struck.clear()
			game.sound("attack_scrap", -8.0, 1.1)
		"filamoth":
			var hits := [target]
			if big:
				for w in game.wilds:
					if hits.size() < 4 and w != target and w.fighting() and w.position.distance_to(target.position) < 9.0: hits.append(w)
			for w in hits:
				game.fx.bolt(w.position)
				_hit(w, 20.0 if big else 8.0, 0.8 if big else 0.0)
			game.sound("attack_volt", -8.0, 1.1)

func _dash(dt: float) -> void:
	dash -= dt
	if target and target.alive() and not target in struck:
		var d: Vector3 = target.position - position
		facing = rotate_toward(facing, atan2(d.x, d.z), 4.0 * dt)
	position += Vector3(sin(facing), 0, cos(facing)) * 12.0 * dt
	for w in game.wilds:
		if w.alive() and not w in struck and Vector2(w.position.x - position.x, w.position.z - position.z).length() < w.radius + 0.55:
			struck.append(w)
			_hit(w, 22.0 if big else 10.0, 1.7 if big else 0.0)
			if big: game.shake(0.12)
			else: dash = 0.0
