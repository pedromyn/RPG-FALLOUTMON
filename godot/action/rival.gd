extends Node3D
## Rook guards the way into the village. You must duel him and his Lunaleia; win or lose, he lets you through.

const Person := preload("res://showcase/person.gd")
var game
var body := Person.new()
var species := "rook"
var kind := {"name": "Rook", "type": "", "hp": 560.0}
var hp := 560.0
var radius := 0.35
var state := "calm"          # calm, chase, rush, wind, act, roll, drink, tired, stunned, faint
var timer := 0.0
var facing := 0.0
var home: Vector3
var velocity := Vector3.ZERO
var notice := 0.0
var lost := 0.0
var cooldown := 1.0
var move := ""
var count := 0
var aim: Vector3
var from: Vector3
var marks: Array = []
var side := 1.0
var safe := 0.0
var nimble := 0.0            # time until he may roll again
var seen_swing := false
var drinks := 1
var taken := 0               # blows in a row; after three he gets out of there
var since := 9.0
var greeted := false
var pet                      # his monster

func _ready() -> void:
	home = position
	body.who = "rook"
	body.weapon = "axe"
	add_child(body)

func alive() -> bool: return game.duel == "on" and state != "faint"
func fighting() -> bool: return alive()
func napping() -> bool: return false
func catchable() -> bool: return false
func middle() -> float: return 1.0
func height() -> float: return 1.95
func forward() -> Vector3: return Vector3(sin(facing), 0, cos(facing))

func _enter(s: String) -> void:
	state = s
	timer = 0.0

func begin() -> void:
	hp = kind.hp
	drinks = 1
	cooldown = 1.2
	_enter("chase")
	pet.out = false
	pet.home = home
	pet.hp = pet.kind.hp
	pet.wake()

func stop() -> void:
	_clear_marks()
	body.position.y = 0.0
	velocity = Vector3.ZERO
	_enter("calm")
	pet.reset()
	pet.position = position + Vector3(1.3, 0, 0)
	pet.out = true

func reset() -> void:
	position = home
	hp = kind.hp
	stop()

func _face(p: Vector3, speed: float, dt: float) -> void:
	facing = rotate_toward(facing, atan2(p.x - position.x, p.z - position.z), speed * dt)

func tick(dt: float) -> void:
	timer += dt
	safe = maxf(safe - dt, 0.0)
	nimble = maxf(nimble - dt, 0.0)
	since += dt
	var hero = game.hero
	var to: Vector3 = hero.position - position
	to.y = 0
	var far := to.length()
	var goal := Vector3.ZERO
	match state:
		"calm":
			if far < 8.0: _face(hero.position, 3.0, dt)
			if far < 9.0 and not greeted and not game.over and not game.quest.passed:
				greeted = true
				game.speak("Rook", "Stop right there, stranger. Nobody goes into the village just like that.", 4.0)
			body.play("Idle_Talking" if game.speech.get("who", "") == "Rook" and game.speech.time > 0.0 else "Idle", 0.3)
		"chase":
			cooldown -= dt
			_face(hero.position, 8.0, dt)
			if timer > 1.6:
				timer = 0.0
				side = -side
			var round := to.normalized().cross(Vector3.UP) * side
			if far > 5.5: goal = to.normalized() * 4.6
			elif far < 3.0: goal = -to.normalized() * 2.4 + round
			else: goal = round * 2.2
			body.play("Jog_Fwd" if goal.length() > 3.0 else "Walk", 0.2, 1.1 if goal.length() > 3.0 else 1.6)
			_maybe_roll(far, to)
			if state == "chase" and hero.state != "down":
				if hp < kind.hp * 0.45 and drinks > 0 and far > 3.4:
					_enter("drink")
					body.restart("Interact", 0.15, 1.2)
				elif cooldown <= 0.0 and game.may_attack(self):
					if far > 3.4 and randf() < 0.75: _leap()
					else: _enter("rush")
		"rush":
			_face(hero.position, 10.0, dt)
			goal = to.normalized() * 6.2
			body.play("Sprint", 0.12)
			if far < 2.0:
				count = 0
				_ready_swing()
			elif timer > 1.4: _enter("chase")
		"wind":
			if move == "swing":
				if timer > 0.50:
					_enter("act")
					body.player.speed_scale = 1.25
					body.since = 0.0
					body.pace = "cut"
			else:
				_face(aim, 9.0, dt)
				if timer > 0.80:
					_enter("act")
					from = position
					body.restart("Sword_Attack", 0.08, 0.9, 0.10)
					game.sound("attack_scrap", -6.0, 0.9)
		"act":
			if move == "swing":
				if timer < 0.22: goal = forward() * 2.6
				if timer < 0.20: game.fx.swing(body.blade(0.2), body.blade(1.1), Color("ff4a3a"), self)
				if timer > 0.10 and count % 2 == 0:
					count += 1
					_land(aim, 1.55, 24.0)
				if timer > 0.42:
					if count < 3 and far < 3.4:
						count += 1
						_face(hero.position, 60.0, dt)
						_ready_swing()
					else: _rest(0.45)
			else:
				var t := clampf(timer / 0.38, 0.0, 1.0)
				position = from.lerp(aim, t)
				body.position.y = sin(t * PI) * 1.7
				if t >= 1.0:
					body.position.y = 0.0
					game.fx.ring(aim + Vector3(0, 0.1, 0), Color("ffe2b0"), 2.0)
					game.fx.puff(aim, Color("d9c79a"), 0.26, 8)
					game.sound("attack_stone", -4.0)
					game.shake(0.14)
					_land(aim, 1.9, 36.0)
					_rest(0.6)
		"roll":
			goal = forward() * lerpf(9.0, 2.0, clampf(timer / 0.5, 0.0, 1.0))
			if timer > 0.52: _enter("chase")
		"drink":
			if timer > 1.0:
				drinks -= 1
				hp = minf(hp + 70.0, kind.hp)
				game.fx.number(position + Vector3(0, 1.8, 0), "+70", Color("9ff5a8"))
				game.sound("heal", -8.0)
				_enter("chase")
		"tired":
			body.play("Sword_Idle", 0.25)
			if timer > cooldown:
				cooldown = randf_range(0.1, 0.5)
				_enter("chase")
		"stunned":
			velocity = velocity.move_toward(Vector3.ZERO, 12.0 * dt)
			if timer > cooldown:
				cooldown = 0.6
				_enter("chase")
		"faint":
			if timer > 2.6: _enter("calm")
	if state != "stunned": velocity = velocity.lerp(goal, 1.0 - exp(-14.0 * dt))
	if state != "act" or move == "swing": position = game.world.settle(position + velocity * dt, radius)[0]
	rotation.y = facing
	body.animate(dt)

func _rest(t: float) -> void:
	cooldown = t
	_enter("tired")

func _ready_swing() -> void:
	move = "swing"
	_enter("wind")
	var back := count > 0
	body.restart("Sword_Attack", 0.12, 0.55 if not back else 0.3, 0.10 if not back else 0.60)
	body.pace = "draw"
	aim = position + forward() * 1.35
	marks = [game.fx.warn(aim, 1.55, 0.60)]

func _leap() -> void:
	move = "leap"
	_enter("wind")
	aim = game.world.settle(game.hero.position, radius)[0]
	marks = [game.fx.warn(aim, 1.9, 1.18)]
	body.restart("Crouch_Idle", 0.15)
	game.sound("turn", -6.0, 0.7)

func _maybe_roll(far: float, to: Vector3) -> void:
	var swinging: bool = game.hero.state == "swing"
	if swinging and not seen_swing and far < 3.2 and nimble <= 0.0 and randf() < 0.40:
		_roll_off(to)
	seen_swing = swinging

func _roll_off(to: Vector3) -> void:
	_clear_marks()
	body.position.y = 0.0
	facing = atan2(to.x, to.z) + PI + randf_range(-0.9, 0.9)
	safe = 0.55
	nimble = 2.2
	taken = 0
	cooldown = 0.1
	_enter("roll")
	body.restart("Roll", 0.05, 1.75, 0.14)

func _land(p: Vector3, size: float, damage: float) -> void:
	var d: Vector3 = game.hero.position - p
	d.y = 0
	if d.length() < size + 0.15: game.hero.hurt(damage, d.normalized() * 3.5)

## Whether his axe is coming down just now, so that a blade can meet it.
func striking() -> bool: return move == "swing" and (state == "wind" and timer > 0.34 or state == "act" and timer < 0.10)
## It was met: the blow is void.
func parried(push: Vector3) -> void:
	_clear_marks()
	velocity = push
	cooldown = 0.5
	_enter("stunned")
	body.restart("Hit_Chest", 0.05, 0.8)

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if not alive() or safe > 0.0: return
	damage *= game.lit(self)
	hp -= damage
	velocity += push
	taken = taken + 1 if since < 1.6 else 1
	since = 0.0
	game.fx.number(position + Vector3(0, 1.8, 0), str(roundi(damage)), Color("ffe27a") if how.get("crit", false) else Color.WHITE)
	game.fx.burst(position + Vector3(0, 1.1, 0), Color("fff0c0"))
	game.sound("hit_normal", -5.0, randf_range(0.92, 1.1))
	if hp <= 0.0:
		_clear_marks()
		body.position.y = 0.0
		velocity = Vector3.ZERO
		body.restart("Fixing_Kneeling", 0.25, 0.6)
		_enter("faint")
		game.freeze(0.16)
		game.strokes.finish(self, true)
		game.end_duel()
	elif taken >= 3 and state != "act":
		_roll_off(game.hero.position - position)
	elif how.stagger >= 0.5 or state == "drink":
		_clear_marks()
		body.position.y = 0.0
		cooldown = maxf(how.stagger * 0.8, 0.4)
		_enter("stunned")
		body.restart("Hit_Chest", 0.05, 0.6)

func _clear_marks() -> void:
	for m in marks: game.fx.cancel(m)
	marks.clear()
