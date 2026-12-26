extends "res://action/wild.gd"
## Basinback, asleep on the village's spring. It only wants water: come quietly, or it fights.

const BIG := 2.6
var friend := false          # calm again, and staying
var filling := 0.0           # 0..1 while your monster gives it water
var stomps := 0              # in a row
var fade := 0.0              # see-through while it stands between you and the camera
var veils: Array = []

func _ready() -> void:
	lv = 0
	leash = 13.0
	might = 1.35
	super()
	body.scale = Vector3.ONE * BIG
	var seen := {}
	for m in body.skins:
		for one in [m, m.next_pass]:
			if one == null or one in veils: continue      # several parts can share one material
			var from: Shader = one.shader
			if not seen.has(from):
				seen[from] = Shader.new()
				seen[from].code = from.code.replace("shader_type spatial;", "shader_type spatial;\n#define FADE")
			one.shader = seen[from]
			veils.append(one)

func veil(eye: Vector3, at: Vector3, dt: float) -> void:
	var c := position + Vector3(0, 1.6, 0)
	var line := at - eye
	var t := clampf((c - eye).dot(line) / line.length_squared(), 0.0, 1.0)
	var hidden := visible and t < 0.96 and (eye + line * t).distance_to(c) < 2.5
	var inside := visible and eye.distance_to(c) < 3.0             # it rolls over the camera: better not to see it than to see it from within
	fade = move_toward(fade, 1.0 if inside else (0.55 if hidden else 0.0), dt * (14.0 if inside else 4.0))
	for m in veils: m.set_shader_parameter("fade", fade)

func alive() -> bool: return super() and not friend
func height() -> float: return 4.3
func middle() -> float: return 1.3
func upset() -> bool: return alive() and not fighting()

func _senses() -> float:
	var hero = game.hero
	if friend or hero.state == "down" or game.quest.step == "none" and hero.position.distance_to(position) > 5.0: return 0.0
	var far := far_to(hero)
	if hero.crouched or filling > 0.0 or far > 7.0: return 0.0
	return 0.42 + 0.10 * (7.0 - far)

func reset() -> void:
	if friend: return
	super()
	body.scale = Vector3.ONE * BIG
	filling = 0.0

## The basin is full again: it makes room for the spring and stays as a friend.
func calm_down() -> void:
	_clear_marks()
	friend = true
	hp = kind.hp
	body.dizzy = false
	body.flow(true)
	body.hop = 1.4
	velocity = Vector3.ZERO
	home = position + Vector3(-6.4, 0, 1.6)
	_enter("home")

func tick(dt: float) -> void:
	if friend and not out:
		timer += dt
		body.wind = 0.0
		body.strike = 0.0
		if position.distance_to(home) > 0.3 and timer > 1.6:
			_go(home, 1.7, dt)
			position = game.world.settle(position + velocity * dt, 0.6)[0]
		else: velocity = Vector3.ZERO
		if velocity == Vector3.ZERO and timer > 1.6: facing = lerp_angle(facing, 0.5, 1.0 - exp(-1.5 * dt))
		body.walk = velocity.length() / 1.6
		rotation.y = facing
		body.animate(dt)
		return
	body.spin = move_toward(body.spin, 1.0 if state == "act" and move == "roll" else 0.0, dt * 6.0)
	super(dt)
	if state == "calm" and hp >= kind.hp: _face(position + Vector3(0, 0, 1), 1.0, dt)

func _wind_up(far: float) -> void:
	_enter("wind")
	count = 0
	marks.clear()
	aim = game.hero.position
	move = "stomp" if far < 3.9 and stomps < 2 else ["roll", "rocks"].pick_random()      # not only stomps for those who stay close
	stomps = stomps + 1 if move == "stomp" else 0
	match move:
		"stomp": marks = [game.fx.warn(position, 3.5, 1.0)]
		"roll": marks = [game.fx.warn(position, 1.45, 1.1, (aim - position).normalized() * 12.0)]
	game.sound("attack_stone", -8.0, 0.6)
	game.claws.gather(self, {"stomp": 1.0, "roll": 1.1, "rocks": 0.6}[move])

func _winding(dt: float) -> void:
	if move != "stomp": _face(aim, 5.0, dt)
	if timer > {"stomp": 1.0, "roll": 1.1, "rocks": 0.6}[move]:
		_enter("act")
		body.strike = 1.0

func _done(tired: bool) -> void:
	super(tired)
	if hp < kind.hp * 0.5: cooldown *= 0.6

func _acting(dt: float) -> bool:
	var hero = game.hero
	match move:
		"stomp":
			if count == 0:
				count = 1
				game.fx.ring(position + Vector3(0, 0.1, 0), Color("ffe2b0"), 3.7)
				for i in 5: game.fx.puff(position + Basis(Vector3.UP, i * TAU / 5.0) * Vector3(0, 0, 2.6), Color("d9c79a"), 0.3, 3)
				game.sound("attack_stone", -2.0, 0.7)
				game.shake(0.25)
				_hit_circle(position, 3.5, 34.0)
			if timer > 0.5: _done(true)
		"roll":
			velocity = forward() * 9.5
			if count == 0 and far_to(hero) < radius + 0.5:
				if hero.hurt(30.0, forward() * 6.0): count = 1
			if fmod(timer, 0.10) < dt: game.fx.puff(position, Color("d9c79a"), 0.26, 3)
			if touched and timer > 0.12:
				velocity = -forward() * 2.0
				cooldown = 3.2
				_enter("stunned")
				game.fx.number(position + Vector3(0, 3.2, 0), "Stunned!", Color("ffd45a"))
				game.sound("hit_super", -4.0, 0.6)
				game.shake(0.3)
			elif timer > 1.15: _done(true)
			return false
		"rocks":
			var many := 5 if hp < kind.hp * 0.5 else 3
			if count < many and timer > count * 0.45:
				count += 1
				body.strike = 0.6
				var p: Vector3 = game.world.settle(hero.position + hero.velocity * 0.35, 0.2)[0]
				p.y = 0
				marks.append(game.fx.warn(p, 1.5, 0.9))
				game.later(0.9, func():
					if state in ["faint", "stunned"] or friend: return
					game.fx.ring(p + Vector3(0, 0.1, 0), Color("e2d8c4"), 1.7)
					game.fx.burst(p + Vector3(0, 0.4, 0), Color("cdbfa4"), 12)
					game.sound("attack_stone", -6.0, randf_range(0.9, 1.1))
					_hit_circle(p, 1.5, 22.0))
			if timer > many * 0.45 + 0.8: _done(true)
	return true

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	how.stagger = how.stagger * 0.5 if how.stagger < 1.0 else how.stagger * 0.7     # it takes a lot to stop it
	if not fighting(): notice = 1.0       # too big for a sneak attack
	super(damage, push * 0.1, how)

func chance() -> float: return 1.0
func _give_up() -> void:
	super()
	game.quest.end("beaten")
