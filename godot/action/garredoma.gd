extends "res://action/wild.gd"
## Garredoma, asleep under the Seed. It took the Seed for its egg and lets nobody near it. Beaten, it goes aside and lies down: it is not killed, and cannot be caught.
## It has four attacks, each drawn on the ground first. After the last peck its beak sticks in the ground, and its head can be hit.

const Limb := preload("res://action/limb.gd")
const NECK := 4.2            # how far before it the beak comes down
const ROOM := 17.0           # it stays this close to its nest
const LEAD := {"peck": 0.95, "stamp": 1.05, "gust": 1.15, "rain": 0.75}
const WIND := 9.0            # how far the wind of its wings goes
const STUCK := 1.9
const DROP := Color("8fe6ff")
var boss := true             # its name stands at the top of the screen
var nest: Vector3
var aside: Vector3           # where it lies down afterwards
var friend := false
var head := Limb.new()
var tough := 0.72            # its head takes more than its body
var before := ""
var blown := 0.0
var lifted := 0.0            # the Seed is pulled up, away from the fight

func _ready() -> void:
	species = "garredoma"
	lv = 0
	leash = 27.0
	naps = true
	position = nest
	super()
	head.setup(self, "head", "Garredoma", kind.type, kind.hp, 0.95)
	game.wilds.append(head)

func _notification(what: int) -> void: if what == NOTIFICATION_PREDELETE and is_instance_valid(head) and head.get_parent() == null: head.free()

func alive() -> bool: return super() and not friend
func height() -> float: return 8.6
func middle() -> float: return 1.5
func catchable() -> bool: return false
func may_be_caught() -> bool: return false
func rivals(_o) -> bool: return false
func worth() -> float: return 150.0      # it is met in the first hour
func open() -> bool: return head.on
func tired_out() -> bool: return hp < kind.hp * 0.5

func _senses() -> float:
	var hero = game.hero
	if friend or hero.state == "down": return 0.0
	var far := far_to(hero)
	return 0.0 if far > (6.0 if hero.crouched else 9.5) else 0.9

func wake() -> void:
	super()
	if timer == 0.0: cooldown = 1.5       # first it gets up
	game.shake(0.3)

func reset() -> void:
	if friend: return
	super()
	head.on = false

## Already beaten when you came here.
func lie_down() -> void:
	friend = true
	position = aside
	facing = 0.9
	_enter("home")

func tick(dt: float) -> void:
	lifted = move_toward(lifted, 5.0 if fighting() else 0.0, dt * 3.0)
	if friend: return _resting(dt)
	body.heat = 1.0 if state == "wind" and move == "gust" else 0.5 + 0.5 * cos(timer * 9.0) if state == "act" and move == "gust" else 0.3
	var down := _falling()                 # the beak is on the ground when the blow counts
	if down >= 0.0:
		body.strike = down
		drawn = minf(drawn, 1.0 - down)
	super(dt)
	if state == "calm":
		body.asleep = true
		_face(position + Vector3(0, 0, 1), 1.0, dt)
	var d := position - nest
	d.y = 0
	if fighting() and d.length() > ROOM: position = game.world.settle(nest + d.limit_length(ROOM), radius)[0]
	head.on = state == "act" and move == "peck" and count >= _pecks() and timer > 0.10 and alive()
	head.position = position + forward() * NECK
	head.hp = maxf(hp, 0.1)

func _resting(dt: float) -> void:
	head.on = false
	timer += dt
	body.wind = move_toward(body.wind, 0.0, dt * 2.0)
	body.strike = move_toward(body.strike, 0.0, dt * 2.0)
	var to := aside - position
	to.y = 0
	if to.length() > 0.5 and timer > 1.2 and timer < 14.0:
		_go(aside, 3.0, dt)
		position += velocity * dt                  # it steps over what lies in its way
		body.asleep = false
	else:
		velocity = Vector3.ZERO
		if timer > 1.2: body.asleep = true
	body.dizzy = timer < 1.2 and to.length() > 0.5
	body.walk = velocity.length() / 2.6
	body.flash(0.0)
	rotation.y = facing
	body.animate(dt)

func _pecks() -> int: return 3 if tired_out() else 2

## How far the beak has come down, 0 to 1, or -1 when it does not peck.
func _falling() -> float:
	if move != "peck" or not state in ["wind", "act"]: return -1.0
	if state == "act" and (count >= _pecks() or timer < 0.30): return 1.0
	var left: float = (LEAD.peck if state == "wind" else 0.92) - timer
	return clampf(1.0 - left / 0.16, 0.0, 1.0) if left < 0.16 else -1.0

func _wind_up(far: float) -> void:
	_enter("wind")
	count = 0
	blown = 0.0
	marks.clear()
	var could := ["stamp", "stamp", "peck", "gust"] if far < 3.3 else ["peck", "peck", "gust", "rain"] if far < 8.0 else ["rain"]
	if tired_out(): could.append("rain")
	move = could.pick_random()
	if move == before and move != "peck": move = "peck"
	before = move
	match move:
		"peck": _mark_peck(LEAD.peck)
		"stamp": marks = [game.fx.warn(position, 4.3, LEAD.stamp)]
		"gust":
			aim = game.hero.position
			for k in 3: marks.append(game.fx.warn(_way(k), [1.6, 2.2, 2.8][k], LEAD.gust, Vector3.ZERO, Color("9fe08a")))
	_sound({"peck": "attack_scrap", "stamp": "attack_stone", "gust": "turn", "rain": "step_water"}[move], -5.0, 0.55)
	voice("call", 0.0, {"peck": 1.0, "stamp": 0.85, "gust": 0.75, "rain": 1.2}[move])
	game.claws.gather(self, LEAD[move])

func _mark_peck(time: float) -> void:
	var d := _ahead() - position
	d.y = 0
	aim = game.world.settle(position + (d.normalized() if d.length() > 0.1 else forward()) * clampf(d.length(), 3.4, 7.4), 0.2)[0]
	marks.append(game.fx.warn(aim, 1.8, time))
func _way(k: int) -> Vector3:
	var d := aim - position
	d.y = 0
	return position + d.normalized() * [2.6, 5.0, 7.8][k]

## It turns to where it will peck, and steps so that the beak comes down there.
func _step_up(dt: float) -> void:
	_face(aim, 5.0, dt)
	var d := aim - position
	d.y = 0
	var gap := d.length() - NECK
	velocity = d.normalized() * clampf(gap * 5.0, -3.0, 5.0)

func _winding(dt: float) -> void:
	if move == "peck": _step_up(dt)
	elif move != "stamp": _face(aim if move == "gust" else game.hero.position, 4.0, dt)
	if timer > LEAD[move]:
		_enter("act")
		if move == "peck": _peck()

func _peck() -> void:
	count += 1
	body.strike = 1.0
	game.fx.ring(aim + Vector3(0, 0.12, 0), Color("ffe2b0"), 1.9)
	game.fx.puff(aim, Color("d9c79a"), 0.3, 8)
	_sound("attack_stone", -2.0, 0.9)
	_shake(0.28)
	_hit_circle(aim, 1.8, 21.0)
	if count >= _pecks(): game.fx.number(aim + Vector3(0, 2.4, 0), "Stuck!", Color("ffd45a"))

func _done(_tired: bool) -> void:
	cooldown = kind.rest * (0.6 if tired_out() else 1.0) + randf_range(0.0, 0.5)
	_enter("tired")

func _acting(dt: float) -> bool:
	var hero = game.hero
	match move:
		"peck":
			if count < _pecks():
				if timer < 0.30: body.strike = 1.0
				elif marks.size() <= count: _mark_peck(0.62)
				else: _step_up(dt)
				if timer > 0.92:
					timer = 0.0
					_peck()
				return timer < 0.30
			body.strike = 1.0
			if fmod(timer, 0.35) < dt: game.fx.puff(aim, Color("d9c79a"), 0.2, 3)      # it tugs at it
			if timer > STUCK: _done(true)
		"stamp":
			if count == 0:
				count = 1
				game.fx.ring(position + Vector3(0, 0.12, 0), Color("ffe2b0"), 4.4)
				for i in 6: game.fx.puff(position + Basis(Vector3.UP, i * TAU / 6.0) * Vector3(0, 0, 3.0), Color("d9c79a"), 0.3, 3)
				_sound("attack_stone", -1.0, 0.7)
				_shake(0.3)
				_hit_circle(position, 4.3, 18.0)
			if timer > 0.7: _done(true)
		"gust":
			blown -= dt
			if fmod(timer, 0.08) < dt:
				var way := forward().rotated(Vector3.UP, randf_range(-0.4, 0.4))
				game.fx.burst(position + Vector3(0, 1.2, 0) + way * randf_range(2.0, WIND), Color("9fe08a") if randf() < 0.6 else Color("e8fff0"), 4, 4.0, 0.10)
			if fmod(timer, 0.7) < dt: _sound("turn", -2.0, 0.5)
			var d: Vector3 = hero.position - position
			d.y = 0
			if d.length() < WIND + 0.6 and absf(forward().angle_to(d)) < 0.42:
				hero.velocity += d.normalized() * 14.0 * dt
				if blown <= 0.0 and hero.hurt(10.0 * might, d.normalized() * 6.0): blown = 0.6
			if timer > 1.4: _done(true)
		"rain":
			var many := 6 if tired_out() else 4
			if count < many and timer > count * 0.34:
				count += 1
				var p: Vector3 = game.world.settle(hero.position + hero.velocity * randf_range(0.0, 0.7), 0.2)[0]
				marks.append(game.fx.warn(p, 1.5, 1.0, Vector3.ZERO, DROP))
				game.fx.lob(position + forward() * 1.5 + Vector3(0, 7.4, 0), p, 1.0, "drop")
				game.later(1.0, func():
					if not is_instance_valid(self) or not fighting(): return
					game.fx.ring(p + Vector3(0, 0.1, 0), DROP, 1.6)
					game.fx.burst(p + Vector3(0, 0.3, 0), DROP, 12)
					game.sound("step_water", -3.0, 0.8)
					_hit_circle(p, 1.5, 15.0))
			if timer > many * 0.34 + 0.8: _done(true)
	return true

## A blow on the head, while it is stuck.
func struck(_part, damage: float) -> void:
	hp -= damage
	white = 0.45
	if randf() < 0.5: voice("hurt", -3.0)
	if hp <= 0.0:
		_faint()
		game.fell(self)
		game.partner.gain(worth())
		game.freeze(0.14)
		if game.locked == head: game.locked = null

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	how.stagger = 0.0                       # nothing stops it
	notice = maxf(notice, 0.6)              # too big for a sneak attack
	super(damage, push * 0.05, how)
	white = minf(white, 0.45)               # so much of it in white would blind you

## It has had enough.
func _faint() -> void:
	_clear_marks()
	hp = 0.0
	friend = true
	head.on = false
	_enter("home")
	voice("down")
	game.giant.yielded()
