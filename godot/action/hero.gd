extends Node3D
## The explorer you play: running, sneaking, dodging and the scrap blade.

const Explorer := preload("res://showcase/explorer.gd")
## Each swing plays a stretch of the library's sword move. Times are in that move.
const SWINGS := [
	{"from": 0.28, "hit": 0.39, "stop": 0.52, "end": 0.66, "speed": 1.25, "damage": 12.0, "lunge": 2.6, "push": 1.2},
	{"from": 0.70, "hit": 0.78, "stop": 0.93, "end": 1.02, "speed": 1.10, "damage": 12.0, "lunge": 2.4, "push": 1.2},
	{"from": 0.18, "hit": 0.39, "stop": 0.52, "end": 0.76, "speed": 1.10, "damage": 22.0, "lunge": 4.0, "push": 4.0}]
const HEAVY := {"from": 0.30, "hit": 0.38, "stop": 0.54, "end": 0.86, "speed": 1.0, "damage": 24.0, "lunge": 4.6, "push": 5.0}
const REACH := 2.35

var game
var body := Explorer.new()
var hp := 100.0
var stamina := 100.0
var flasks := 3
var state := "move"       # move, swing, charge, roll, hurt, heal, down
var timer := 0.0          # time in the state; for swings, time in the sword move
var facing := 0.0
var velocity := Vector3.ZERO
var crouched := false
var hidden := false
var swing := {}
var combo := 0
var queued := false
var struck: Array = []
var charge := 0.0
var rest := 0.0           # time until stamina comes back
var safe := 0.0           # cannot be hurt for this long
var edge := 0.0           # bonus time after a perfect dodge
var noise := 0.0          # how far away you can be heard
var step_in := 0.0

func _ready() -> void:
	add_child(body)

func forward() -> Vector3:
	return Vector3(sin(facing), 0, cos(facing))

func _turn(to: float, speed: float, dt: float) -> void:
	facing = rotate_toward(facing, to, speed * dt)

func _enter(s: String) -> void:
	state = s
	timer = 0.0

func _aim(want: Vector3) -> void:
	# swings go to the locked target, else to the closest monster roughly ahead
	var best = game.locked
	var score := 9.0
	if best == null:
		var dir := want if want.length() > 0.2 else forward()
		for w in game.wilds:
			if not w.alive(): continue
			var d: Vector3 = w.position - position
			d.y = 0
			var s: float = d.length() + 2.2 * absf(dir.angle_to(d))
			if d.length() < 4.6 and s < score:
				score = s
				best = w
	if best:
		var d: Vector3 = best.position - position
		facing = atan2(d.x, d.z)
	elif want.length() > 0.2: facing = atan2(want.x, want.z)

func _start_swing(s: Dictionary, want: Vector3) -> void:
	swing = s
	_enter("swing")
	timer = s.from
	queued = false
	struck.clear()
	crouched = false
	_aim(want)
	body.restart("Sword_Attack", 0.07, s.speed, s.from)
	game.sound("attack_neutral" if s != HEAVY else "attack_scrap", -9.0, randf_range(0.9, 1.15))

func _roll(want: Vector3) -> void:
	if stamina < 12.0: return
	stamina = maxf(stamina - 24.0, 0.0)
	rest = 0.55
	_enter("roll")
	crouched = false
	if want.length() > 0.2: facing = atan2(want.x, want.z)
	safe = 0.40
	body.restart("Roll", 0.05, 1.75, 0.14)
	game.sound("step_tall", -4.0)
	game.fx.puff(position, Color("d9cfa6"), 0.16, 4)

func tick(dt: float) -> void:
	var i: Dictionary = game.intent
	var want: Vector3 = i.move
	timer += dt * (swing.speed if state == "swing" else 1.0)
	safe = maxf(safe - dt, 0.0)
	edge = maxf(edge - dt, 0.0)
	rest = maxf(rest - dt, 0.0)
	if rest <= 0.0 and state != "charge": stamina = minf(stamina + 34.0 * dt, 100.0)
	var goal := Vector3.ZERO
	noise = 0.8
	match state:
		"move":
			if i.crouch: crouched = not crouched
			var running: bool = i.sprint and stamina > 0.0 and want.length() > 0.5
			if running:
				crouched = false
				stamina = maxf(stamina - 13.0 * dt, 0.0)
				rest = 0.4
			var speed := 2.1 if crouched else (6.6 if running else 4.7)
			goal = want * speed
			if want.length() > 0.1:
				_turn(atan2(want.x, want.z), 13.0, dt)
				noise = 1.0 if crouched else (6.5 if running else 4.0)
				noise *= want.length()
				if crouched: body.play("Crouch_Fwd", 0.2, 1.3)
				elif running: body.play("Sprint", 0.15, 1.0)
				elif want.length() < 0.55: body.play("Walk", 0.2, 1.5)
				else: body.play("Jog_Fwd", 0.15, 1.12)
				step_in -= dt * (0.6 if crouched else (1.5 if running else 1.0))
				if step_in <= 0.0:
					step_in = 0.36
					var grass := "step_tall" if game.world.in_tall_grass(position) else ("step_path" if absf(position.x - game.world.path_x(position.z)) < 1.3 else "step_grass")
					game.sound(grass, -20.0 if crouched else -12.0, randf_range(0.9, 1.1))
			else:
				body.play("Crouch_Idle" if crouched else ("Sword_Idle" if game.in_fight() else "Idle"), 0.25)
			if i.dodge: _roll(want)
			elif i.heavy and stamina > 8.0:
				_enter("charge")
				charge = 0.0
				crouched = false
				_aim(want)
				body.restart("Sword_Attack", 0.12, 1.6, 0.08)
			elif i.attack:
				combo = 0
				_start_swing(SWINGS[0], want)
			elif i.heal and flasks > 0 and hp < 100.0:
				_enter("heal")
				body.restart("Interact", 0.15, 1.6)
		"swing":
			var s := swing
			if timer < s.stop: goal = forward() * s.lunge * (1.0 if timer < s.hit + 0.06 else 0.35)
			if i.attack: queued = true
			noise = 5.0
			if timer >= s.hit - 0.06 and timer <= s.stop + 0.02:
				game.fx.swing(body.blade(0.1), body.blade(1.05), Color("ffd45a") if edge > 0.0 or s == HEAVY else Color(1.0, 0.97, 0.85))
			if timer >= s.hit and timer <= s.stop: _cut(s)
			if timer > s.stop:
				if i.dodge: _roll(want)
				elif queued and s != HEAVY and combo < 2:
					combo += 1
					_start_swing(SWINGS[combo], want)
				elif timer > s.end: _enter("move")
		"charge":
			charge = minf(charge + dt / 0.75, 1.0)
			body.player.speed_scale = 0.0 if body.player.current_animation_position >= 0.29 else 1.6
			goal = want * 1.4
			if game.locked or want.length() > 0.2: _aim(want)
			if charge >= 1.0 and timer < 90.0:
				timer = 90.0
				game.fx.burst(body.blade(0.9), Color("ffd45a"), 6, 2.0, 0.05)
				game.sound("tile_ignite", -10.0, 1.4)
			if i.dodge: _roll(want)
			elif not i.heavy_held:
				stamina = maxf(stamina - 22.0, 0.0)
				rest = 0.6
				_start_swing(HEAVY, want)
		"roll":
			goal = forward() * lerpf(9.4, 2.2, clampf(timer / 0.52, 0.0, 1.0))
			noise = 3.0
			if i.attack: queued = true
			if timer > 0.54:
				_enter("move")
				if queued:
					combo = 0
					_start_swing(SWINGS[0], want)
		"hurt":
			velocity = velocity.move_toward(Vector3.ZERO, 14.0 * dt)
			goal = velocity
			if timer > 0.34: _enter("move")
		"heal":
			goal = want * 1.2
			if i.dodge: _roll(want)
			elif timer > 0.75:
				flasks -= 1
				hp = minf(hp + 45.0, 100.0)
				game.fx.ring(position + Vector3(0, 0.2, 0), Color("8ff0a0"), 1.2)
				game.fx.number(position + Vector3(0, 1.9, 0), "+45", Color("9ff5a8"))
				game.sound("heal", -6.0)
				_enter("move")
		"down": pass
	velocity = velocity.lerp(goal, 1.0 - exp(-(16.0 if state != "roll" else 30.0) * dt)) if state != "hurt" else velocity
	var to := position + velocity * dt
	for w in game.wilds:                          # monsters are solid too, except while you roll
		if not w.alive() or state == "roll": continue
		var d: Vector3 = to - w.position
		d.y = 0
		var gap: float = 0.32 + w.radius - d.length()
		if gap > 0.0 and d.length() > 0.001: to += d.normalized() * gap
	position = game.world.settle(to, 0.32)[0]
	hidden = crouched and game.world.in_tall_grass(position)
	body.rotation.y = facing
	body.position.y = lerpf(body.position.y, game.world.sink(position), 1.0 - exp(-10.0 * dt))
	body.animate(dt)

func _cut(s: Dictionary) -> void:
	for w in game.wilds:
		if w in struck or not w.alive(): continue
		var d: Vector3 = w.position - position
		d.y = 0
		if d.length() > REACH + w.radius or absf(forward().angle_to(d)) > (1.75 if s == HEAVY or s == SWINGS[2] else 1.25): continue
		struck.append(w)
		var damage: float = s.damage
		var how := {"type": "", "stagger": 0.35 if s == SWINGS[2] else 0.0, "breaks": false}
		if s == HEAVY:
			damage += 22.0 * charge
			how.stagger = 0.5 + charge * 0.7
			how.breaks = charge > 0.75
		if edge > 0.0:
			damage *= 1.5
			how.crit = true
		w.hurt(damage, d.normalized() * s.push, how)
		game.freeze(0.11 if s == HEAVY or s == SWINGS[2] else 0.055)
		game.shake(0.16 if s == HEAVY else 0.07)

## Returns false when the blow is dodged.
func hurt(damage: float, push: Vector3) -> bool:
	if state == "down" or game.over: return false
	if safe > 0.0:
		if state == "roll" and edge <= 0.0:
			edge = 2.2
			stamina = minf(stamina + 30.0, 100.0)
			game.slow = 0.45
			game.fx.number(position + Vector3(0, 2.0, 0), "Perfect dodge!", Color("ffe27a"), 0.9)
			game.sound("confirm", -4.0, 1.3)
			game.stats.dodges += 1
		return false
	hp = maxf(hp - damage, 0.0)
	game.stats.hurt += damage
	game.fx.number(position + Vector3(0, 1.8, 0), str(roundi(damage)), Color("ff7a66"))
	game.fx.burst(position + Vector3(0, 1.1, 0), Color("ff6a4a"), 8)
	game.sound("hit_normal", -3.0, 0.8)
	game.freeze(0.07)
	game.shake(0.22)
	game.red = 1.0
	crouched = false
	queued = false
	velocity = push * 1.6
	safe = 0.75
	if hp <= 0.0:
		_enter("down")
		velocity = Vector3.ZERO
		body.restart("Death01", 0.1, 1.2)
		game.lose()
	else:
		_enter("hurt")
		body.restart("Hit_Chest", 0.05, 0.9)
	return true
