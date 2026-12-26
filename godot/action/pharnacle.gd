extends "res://action/wild.gd"
## Pharnacle, the lighthouse crab, chained in the bay by the soldiers. It holds back the sea for them.
## Break the chains on the two posts, quietly, or fight it from the end of the pier.
## `position` is its face, on the height of the pier, so that everything that aims at it finds it. The body stands deeper and further out.

const BIG := 4.6
const DEEP := Vector3(0, -3.0, -5.2)
const FAR := -82.8           # where its face is while it rests, in the layout's coordinates
const NEAR := -68.4          # and when it fights at the pier
const PIER := Rect2(-9.0, -76.5, 36.0, 19.0)     # it minds who walks here
var friend := false
var at: Vector3              # the layout's corner
var gone := 0.0              # 0..1 while it sinks or leaves
var ran := 0.0

func _ready() -> void:
	at = game.world.Seaside.AT
	position = at + Vector3(9.0, 0, FAR)
	lv = 0
	super()
	body.position = DEEP
	body.scale = Vector3.ONE * BIG
	body.rotation.y = -0.18

func alive() -> bool: return super() and not friend
func height() -> float: return 7.0
func middle() -> float: return 2.2
func catchable() -> bool: return false
func _there(p: Vector3) -> bool: return PIER.has_point(Vector2(p.x - at.x, p.z - at.z))

func _senses() -> float:
	var hero = game.hero
	if friend or hero.state == "down" or not _there(hero.position) or hero.crouched: return 0.0
	if game.wilds.any(func(w): return w != self and w.fighting()): return 0.0      # you are busy with the soldiers' creatures: it likes that
	return 0.40 * (0.6 if game.quest.broken.size() > 0 else 1.0)

func reset() -> void:
	if friend or out: return
	super()
	body.position = DEEP
	body.scale = Vector3.ONE * BIG
	ran = 0.0
	game.world.seaside.hold(self)

func wake() -> void:
	notice = 1.0
	cooldown = 1.6
	ran = 0.0
	_enter("chase")
	game.stats.seen[self] = true
	game.sound("attack_stone", -2.0, 0.45)
	game.shake(0.3)

func set_free() -> void:
	_clear_marks()
	friend = true
	hp = kind.hp
	body.hop = 1.0
	_enter("home")

func tick(dt: float) -> void:
	if out: return
	timer += dt
	var hero = game.hero
	var goal := Vector3(9.0, 0, FAR)
	match state:
		"calm", "look", "home":
			if friend: goal = Vector3(15.0, 0, FAR + 4.0)
			var s := _senses()
			notice = clampf(notice + (s if s > 0.0 else -0.3) * dt, 0.0, 1.0)
			if notice >= 1.0: wake()
			elif not friend: hp = minf(hp + 60.0 * dt, kind.hp)
		"faint":
			gone = minf(gone + dt / 4.0, 1.0)
			goal = position - at
			body.position.y = DEEP.y - 24.0 * gone * gone
			body.rotation.z = 0.35 * gone
			if fmod(timer, 0.35) < dt: game.fx.burst(position + Vector3(randf_range(-4, 4), 0.3, -3.0), Color("bfefff"), 8, 3.0, 0.14)
			if gone >= 1.0:
				out = true
				visible = false
		_:
			goal = Vector3(clampf(hero.position.x - at.x - 1.0, -1.0, 9.0), 0, NEAR)
			if _there(hero.position): ran = 0.0
			else: ran += dt
			if ran > 1.5:                      # you left the pier: it goes back to its place
				_clear_marks()
				notice = 0.0
				_enter("home")
	if state != "faint":
		var speed := 6.5 if absf(position.z - at.z - goal.z) > 0.5 else (0.0 if state in ["wind", "act", "stunned"] else 2.4)
		var was := position
		position = position.move_toward(at + goal, speed * dt)
		velocity = (position - was) / maxf(dt, 0.001)
		if velocity.length() > 0.1: game.world.seaside.hold(self)
	var close := absf(position.z - at.z - NEAR) < 1.0
	match state:
		"chase":
			cooldown -= dt
			if close and cooldown <= 0.0: _wind_up(far_to(hero))
		"wind": _winding(dt)
		"act": _acting(dt)
		"tired": if timer > 0.6: _enter("chase")
		"stunned":
			if timer > cooldown:
				cooldown = 0.6
				_enter("chase")
	body.dizzy = state == "stunned"
	body.wind = move_toward(body.wind, 1.0 if state == "wind" else 0.0, dt * 4.0)
	body.strike = move_toward(body.strike, 1.0 if state == "stunned" and move == "claw" else 0.0, dt * 2.5)
	body.walk = clampf(velocity.length() / 3.0, 0.0, 1.5)
	var turn := -0.18
	if fighting() and move == "claw" and state in ["wind", "act", "stunned"]:      # the big claw points at the mark
		var d := aim - position - Vector3(0, 0, DEEP.z)
		turn = clampf(atan2(d.x, d.z) - 0.52, -1.1, 0.4)
	elif fighting(): turn = clampf(atan2(hero.position.x - position.x, 8.0), -0.4, 0.4)
	body.rotation.y = lerp_angle(body.rotation.y, turn, 1.0 - exp(-5.0 * dt))
	white = maxf(white - dt * 7.0, 0.0)
	body.flash(white)
	body.animate(dt)

func _wind_up(_far: float) -> void:
	_enter("wind")
	count = 0
	marks.clear()
	aim = _ahead()
	var before := move
	while move == before: move = ["claw", "claws", "surge", "oil"].pick_random()
	if move == "claws": move = "claw"
	match move:
		"claw": marks = [game.fx.warn(aim, 2.1, 1.15)]
		"surge":                                   # a wave along the pier, from the side with more room
			side = 1.0 if aim.x - at.x < 4.0 else -1.0
			from = Vector3(at.x + (13.0 if side > 0.0 else -5.0), aim.y, clampf(aim.z, at.z - 63.4, at.z - 59.6))
			marks = [game.fx.warn(from, 1.35, 1.25, Vector3(-side, 0, 0) * 17.0, Color("36b8e6"))]
	game.sound("step_water" if move == "surge" else "attack_stone", -6.0, 0.55)
	game.claws.gather(self, {"claw": 1.15, "surge": 1.25, "oil": 0.6}[move])

func _winding(_dt: float) -> void:
	if timer > {"claw": 1.15, "surge": 1.25, "oil": 0.6}[move]:
		_enter("act")
		body.strike = 1.0

func _done(_tired: bool) -> void:
	cooldown = kind.rest * (0.55 if hp < kind.hp * 0.5 else 1.0) + randf_range(0.0, 0.5)
	_enter("tired")

func _acting(_dt: float) -> bool:
	var hero = game.hero
	match move:
		"claw":
			game.fx.ring(aim + Vector3(0, 0.1, 0), Color("ffe2b0"), 2.3)
			game.fx.burst(aim + Vector3(0, 0.4, 0), Color("bfefff"), 16)
			game.sound("attack_stone", -1.0, 0.65)
			game.shake(0.3)
			_hit_circle(aim, 2.1, 38.0)
			cooldown = 1.5 if hp > kind.hp * 0.5 else 1.1
			_enter("stunned")                          # the claw is stuck in the planks
		"surge":
			var ahead := Vector3(-side, 0, 0)
			if count == 0:
				count = 1
				marks.append(game.fx.wave(from, ahead, 17.0, 1.2))
				game.sound("attack_tide", -2.0, 0.6)
			var d: Vector3 = hero.position - from
			d.y = 0
			var along := d.dot(ahead)
			if count == 1 and absf(along - 17.0 * timer / 1.2) < 0.85 and (d - ahead * along).length() < 1.45:
				if hero.hurt(24.0, ahead * 6.0): count = 2
			if timer > 1.3: _done(true)
		"oil":
			var many := 3 if hp > kind.hp * 0.5 else 5
			if count < many and timer > count * 0.4:
				count += 1
				var p: Vector3 = game.world.settle(hero.position + hero.velocity * randf_range(0.0, 0.6), 0.2)[0]
				marks.append(game.fx.warn(p, 1.25, 0.95, Vector3.ZERO, Color("ff9a2a")))
				game.fx.lob(position + Vector3(-3.0, 3.0, 2.0), p, 0.95, "oil")
				game.later(0.95, func():
					if state == "faint" or friend or out or not fighting(): return
					game.fx.burst(p + Vector3(0, 0.3, 0), Color("ffb04a"), 10)
					game.sound("tile_ignite", -6.0, 0.8)
					_hit_circle(p, 1.25, 17.0)
					game.burn(p, 0.8, 1.5, 7.0))
			if timer > many * 0.4 + 0.8: _done(true)
	return true

func hurt(damage: float, _push: Vector3, how: Dictionary) -> void:
	if state == "stunned": damage *= 1.25
	how.stagger = 0.0                       # nothing you carry can stop it
	notice = maxf(notice, 0.6)              # nor can you surprise it
	super(damage, Vector3.ZERO, how)
	if state == "faint": game.quest.sea_end("beaten")
