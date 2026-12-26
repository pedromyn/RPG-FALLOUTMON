extends "res://action/wild.gd"
## Mapinguard, the railway's last stoker. It swallowed the engines' fire to keep the town warm, and now it burns and is always hungry.
## Light the old engine and it can give the fire back, or put the fire out in a fight. The oven in its belly is its weak spot while the door stands open.

const BIG := 1.45
const PLACE := Vector2(13.0, -52.0)
const YARD := Rect2(-19.0, -73.0, 58.0, 24.5)      # it stays on the top terrace
const CONE := 0.62           # half as wide as its breath, in radians
const BREATH := 7.6          # how far that reaches
var friend := false
var ran := 0.0
var spat := 0.0              # until its breath burns you again
var before := ""
var town

func _ready() -> void:
	town = game.world.railway
	position = town.place(PLACE.x, PLACE.y)
	facing = -1.35
	lv = 0
	leash = 60.0
	might = 1.5
	super()
	body.scale = Vector3.ONE * BIG

func alive() -> bool: return super() and not friend
func height() -> float: return 4.7
func middle() -> float: return 1.7
func catchable() -> bool: return false
func open() -> bool: return move == "breath" and state in ["wind", "act", "stunned"]
func _there(p: Vector3) -> bool: return town.here(Vector2(p.x, p.z)) and p.y > 20.0 and YARD.has_point(Vector2(p.x - town.AT.x, p.z - town.AT.z))

func _senses() -> float:
	var hero = game.hero
	if friend or hero.state == "down" or hero.crouched or game.quest.stoking > 0.0 or not _there(hero.position): return 0.0
	var far := far_to(hero)
	return 0.0 if far > 9.0 else 0.35 + 0.08 * (9.0 - far)

func reset() -> void:
	if friend: return
	super()
	body.scale = Vector3.ONE * BIG
	ran = 0.0

## The old engine breathes again: it gives back the fire and stays beside it.
func give_back() -> void:
	_clear_marks()
	friend = true
	hp = kind.hp
	body.dizzy = false
	velocity = Vector3.ZERO
	home = town.place(2.6, -58.6)
	_enter("home")

func tick(dt: float) -> void:
	if friend and not out:
		if position.distance_squared_to(game.hero.position) > 3600.0: return
		timer += dt
		body.wind = 0.0
		body.strike = move_toward(body.strike, 0.0, dt)
		if position.distance_to(home) > 0.4 and timer > 1.6:
			_go(home, 1.8, dt)
			position = game.world.settle(position + velocity * dt, 0.8)[0]
		else: velocity = Vector3.ZERO
		if velocity == Vector3.ZERO and timer > 1.6: _face(town.TURNTABLE + town.AT, 1.0, dt)
		body.walk = velocity.length() / 1.8
		rotation.y = facing
		body.animate(dt)
		return
	if fighting():
		ran = 0.0 if _there(game.hero.position) else ran + dt
		if ran > 2.5:                          # it does not leave the engine alone for long
			_clear_marks()
			notice = 0.0
			ran = 0.0
			_enter("home")
			game.fx.number(position + Vector3(0, 4.0, 0), "...", Color("cfd6e0"))
	super(dt)
	if fighting() and not YARD.has_point(Vector2(position.x - town.AT.x, position.z - town.AT.z)):
		position.x = clampf(position.x, town.AT.x + YARD.position.x, town.AT.x + YARD.end.x)
		position.z = clampf(position.z, town.AT.z + YARD.position.y, town.AT.z + YARD.end.y)
		position.y = 25.0

func _wind_up(far: float) -> void:
	_enter("wind")
	count = 0
	spat = 0.0
	marks.clear()
	aim = _ahead()
	var could := ["coal", "breath"] if far > 4.6 else ["claws", "breath", "claws", "coal"]
	move = could.pick_random()
	if move == before and move != "claws": move = "claws" if far < 5.2 else ("coal" if before == "breath" else "breath")
	before = move
	match move:
		"claws":
			var ahead: Vector3 = (aim - position)
			ahead.y = 0
			marks = [game.fx.warn(position + ahead.normalized() * 2.3, 2.7, 0.95)]
		"breath": for k in 3: marks.append(game.fx.warn(_way(k), [1.3, 1.9, 2.5][k], 1.15, Vector3.ZERO, Color("ff9a2a")))
	game.sound({"claws": "attack_scrap", "breath": "tile_ignite", "coal": "attack_stone"}[move], -5.0, 0.55)
	game.claws.gather(self, {"claws": 0.95, "breath": 1.15, "coal": 0.65}[move])

## Where the breath will reach, from near to far.
func _way(k: int) -> Vector3:
	var d := aim - position
	d.y = 0
	return position + d.normalized() * [2.2, 4.3, 6.6][k]

func _winding(dt: float) -> void:
	_face(aim, 5.0, dt)
	if timer > {"claws": 0.95, "breath": 1.15, "coal": 0.65}[move]:
		_enter("act")
		body.strike = 1.0

func _done(_tired: bool) -> void:
	cooldown = kind.rest * (0.55 if hp < kind.hp * 0.5 else 1.0) + randf_range(0.0, 0.5)
	_enter("tired")

func _acting(dt: float) -> bool:
	var hero = game.hero
	match move:
		"claws":
			var many := 1 if hp > kind.hp * 0.5 else 2
			if count == 0 or count == 1 and many == 2 and timer > 0.75:
				count += 1
				var p := position + forward() * 2.3
				game.fx.ring(p + Vector3(0, 0.15, 0), Color("ffe2b0"), 2.8)
				game.fx.puff(p, Color("d9c79a"), 0.3, 8)
				game.sound("attack_scrap", -1.0, 0.7)
				game.shake(0.25)
				_hit_circle(p, 2.7, 27.0)
				if count < many:                               # and back with the other hand
					aim = _ahead()
					facing = atan2(aim.x - position.x, aim.z - position.z)
					body.strike = 0.0
					marks.append(game.fx.warn(position + forward() * 2.3, 2.7, 0.70))
				else: body.strike = 1.0
			if timer > 0.55 + 0.75 * (many - 1): _done(true)
		"breath":
			body.strike = 1.0
			spat -= dt
			_face(hero.position, 0.55, dt)                       # it turns after you, slowly
			if fmod(timer, 0.09) < dt:
				var way := forward().rotated(Vector3.UP, randf_range(-CONE, CONE) * 0.8)
				game.fx.burst(position + Vector3(0, 1.4, 0) + way * randf_range(1.6, BREATH - 1.0), Color("ffb04a") if randf() < 0.6 else Color("ff6a2a"), 5, 3.0, 0.16)
			if fmod(timer, 0.4) < dt: game.sound("tile_ignite", -5.0, randf_range(0.6, 0.8))
			var d: Vector3 = hero.position - position
			if absf(d.y) < 2.0:
				d.y = 0
				if spat <= 0.0 and d.length() < BREATH and absf(forward().angle_to(d)) < CONE and hero.hurt(13.0 * might, d.normalized() * 2.0): spat = 0.5
			if timer > 1.9: _done(true)
		"coal":
			var many := 3 if hp > kind.hp * 0.5 else 5
			if count < many and timer > count * 0.36:
				count += 1
				body.strike = 1.0
				var p: Vector3 = game.world.settle(hero.position + hero.velocity * randf_range(0.0, 0.7), 0.2)[0]
				marks.append(game.fx.warn(p, 1.4, 0.95, Vector3.ZERO, Color("ff9a2a")))
				game.fx.lob(position + forward().rotated(Vector3.UP, -0.9) * 1.6 + Vector3(0, 3.0, 0), p, 0.95, "oil")
				game.later(0.95, func():
					if state == "faint" or friend or out or not fighting(): return
					game.fx.burst(p + Vector3(0, 0.3, 0), Color("ffb04a"), 10)
					game.sound("tile_ignite", -6.0, 0.8)
					_hit_circle(p, 1.4, 17.0)
					game.burn(p, 0.85, 1.8, 7.0))
			if timer > many * 0.36 + 0.7: _done(true)
	return true

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	var front := push.length() > 0.0 and forward().dot(push.normalized()) < -0.3
	if open() and (front or how.type != ""):      # into the open oven
		damage *= 1.6
		how.crit = true
	how.stagger = how.stagger * 0.7 if open() and front else 0.0
	notice = maxf(notice, 0.6)              # too big for a sneak attack
	super(damage, push * 0.08, how)
	if state == "faint": game.quest.rail_end("beaten")
