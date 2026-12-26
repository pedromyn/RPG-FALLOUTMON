extends "res://action/wild.gd"
## The Stationmaster, who keeps every clock in the soldiers' city at ten past six. He waits before the clock hall and fights with the minute hand of its tower.
## His blows: the hand from above, a long thrust, twelve o'clock (a hand that sweeps round him: roll through it), and the hours that strike one after another.
## Twice he turns his own clock back and heals. A heavy blow stops that.

const Capital := preload("res://action/capital.gd")
const Looks := preload("res://showcase/looks.gd")
const PLACE := Vector3(0, 0, -74.0)
const YARD := Rect2(-31.0, -79.5, 62.0, 47.0)      # the square before the hall
const DIAL := 7.5            # how far the sweeping hand reaches
const LAP := 2.7             # seconds for once round
var on := false              # you fight
var asked := false
var greeted := false
var beaten := false
var before := ""
var turned := 0              # how often he has turned his clock back
var hand: Node3D             # what sweeps round him
var passed := []             # which of the hands has gone over you
var start_at := 0.0
var spots := []              # where the hours strike

func _ready() -> void:
	position = Capital.AT + PLACE
	facing = 0.0
	leash = 80.0
	lv = 0
	might = 1.0
	super()
	body.fall = "Fixing_Kneeling"
	hand = Node3D.new()
	hand.top_level = true
	add_child(hand)
	for k in 2:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(0.34, 0.10, DIAL)
		m.position = Vector3(0, 0, DIAL * 0.5)
		m.material_override = Looks.shader("glow.gdshader", {"tint": Color("ffd45a"), "power": 1.5})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pivot := Node3D.new()
		pivot.rotation.y = PI * k
		pivot.add_child(m)
		hand.add_child(pivot)
	hand.visible = false

func alive() -> bool: return on and super()
func fighting() -> bool: return on and super()
func height() -> float: return 2.2
func catchable() -> bool: return false
func _senses() -> float: return 0.0
func _there(p: Vector3) -> bool: return YARD.grow(3.0).has_point(Vector2(p.x - Capital.AT.x, p.z - Capital.AT.z))

func begin() -> void:
	on = true
	hp = kind.hp
	turned = 0
	cooldown = 1.0
	notice = 1.0
	last_seen = game.hero.position
	_enter("chase")

func reset() -> void:
	if beaten: return
	super()
	on = false
	hand.visible = false

## He kneels before the hall from now on.
func kneel() -> void:
	beaten = true
	on = false
	position = home
	facing = 0.0
	body.down = true

func tick(dt: float) -> void:
	var hero = game.hero
	var far := far_to(hero)
	if not on:
		if absf(hero.position.x - position.x) > 90.0: return
		if not beaten and far < 12.0:
			_face(hero.position, 2.5, dt)
			if not greeted and not game.over:
				greeted = true
				game.speak("Stationmaster", "Ten past six. You're exactly on time. Here, everybody is.", 5.0)
		body.walk = 0.0
		body.wind = 0.0
		body.strike = 0.0
		body.down = beaten
		rotation.y = facing
		body.animate(dt)
		return
	if game.hero.state != "down" and not _there(hero.position):
		reset()
		game.speak("Stationmaster", "Leaving already? Then we'll begin again. We have all the time in the world.", 5.0)
		return
	if state in ["stunned", "faint"]: hand.visible = false
	super(dt)
	if state == "faint" and timer > 1.2: kneel()

func _wind_up(far: float) -> void:
	_enter("wind")
	count = 0
	marks.clear()
	spots.clear()
	passed = [false, false]
	aim = _ahead()
	var ahead := aim - position
	ahead.y = 0
	ahead = ahead.normalized()
	if turned < 2 and hp < kind.hp * [0.62, 0.30][turned]:
		turned += 1
		move = "rewind"
	else:
		var could := ["thrust", "hours", "dial"] if far > 4.0 else ["cleave", "dial", "cleave", "thrust"]
		could = could.filter(func(m): return m != before)
		move = could.pick_random()
	before = move
	match move:
		"cleave": marks = [game.fx.warn(position + ahead * 1.9, 2.1, 0.85)]
		"thrust": marks = [game.fx.warn(position, 0.7, 0.90, ahead * 9.0)]
		"dial": marks = [game.fx.warn(position, DIAL, 1.0, Vector3.ZERO, Color("ffd45a"))]
		"hours": for k in _many():
			spots.append(aim + Basis(Vector3.UP, -TAU * k / _many()) * Vector3(0, 0, -2.3) if k < _many() - 1 else aim)
			marks.append(game.fx.warn(spots[k], 1.3, 0.95 + 0.20 * k, Vector3.ZERO, Color("ffd45a")))
		"rewind":
			game.fx.number(position + Vector3(0, 2.5, 0), "Turns back his clock!", Color("ffd45a"), 1.1)
	_sound({"cleave": "attack_scrap", "thrust": "attack_scrap", "dial": "round", "hours": "round", "rewind": "turn"}[move], -5.0, 0.7)
	if move != "rewind": game.claws.gather(self, 0.85)

func _many() -> int: return 7

func _winding(dt: float) -> void:
	if move == "rewind":                                  # until something heavy stops him
		hp = minf(hp + kind.hp * 0.045 * dt, kind.hp)
		if fmod(timer, 0.5) < dt:
			game.fx.ring(position + Vector3(0, 0.2, 0), Color("ffd45a"), 1.8)
			_sound("hover", -9.0, 1.4)
		if timer > 3.4: _done(false)
		return
	_face(aim, 7.0, dt)
	if timer > {"cleave": 0.85, "thrust": 0.90, "dial": 1.0, "hours": 0.55}[move]:
		_enter("act")
		from = position
		body.strike = 1.0
		if move == "dial":
			hand.visible = true
			hand.position = position + Vector3(0, 0.35, 0)
			start_at = facing + PI                            # it comes from behind him
			hand.get_child(1).visible = _angry()

func _angry() -> bool: return hp < kind.hp * 0.5

func _done(_tired: bool) -> void:
	hand.visible = false
	cooldown = kind.rest * (0.55 if _angry() else 1.0) + randf_range(0.0, 0.5)
	_enter("tired")

func _acting(dt: float) -> bool:
	var hero = game.hero
	match move:
		"cleave":
			var many := 3 if _angry() else 2
			if count < many and timer >= count * 0.62:
				count += 1
				var p := position + forward() * 1.9
				game.fx.ring(p + Vector3(0, 0.12, 0), Color("ffe2b0"), 2.1)
				game.fx.puff(p, Color("e9dcc8"), 0.26, 7)
				_sound("attack_stone", -3.0, 0.9)
				_shake(0.16)
				_hit_circle(p, 2.1, 24.0)
				if count < many:
					aim = _ahead()
					facing = atan2(aim.x - position.x, aim.z - position.z)
					body.struck = false
					marks.append(game.fx.warn(position + forward() * 1.9, 2.1, 0.60))
			body.strike = maxf(body.strike, 0.95 if count < many else body.strike)
			if timer > 0.62 * (many - 1) + 0.55: _done(true)
		"thrust":
			velocity = forward() * lerpf(22.0, 0.0, clampf(timer / 0.42, 0.0, 1.0))
			if count == 0 and timer < 0.42:
				var d: Vector3 = hero.position - position
				if absf(d.y) < 2.0 and Vector2(d.x, d.z).length() < 1.25 and hero.hurt(27.0 * might, forward() * 5.0): count = 1
			if timer > 0.8: _done(true)
			return false
		"dial":
			body.strike = 0.8
			var turn := TAU * timer / LAP
			hand.rotation.y = start_at - turn
			if fmod(timer, LAP / 12.0) < dt: _sound("hover", -4.0, 0.8)
			var d: Vector3 = hero.position - position
			d.y = 0
			for k in 2 if _angry() else 1:
				var way := Vector3(0, 0, 1).rotated(Vector3.UP, hand.rotation.y + PI * k)
				var beside := absf(way.cross(d).y)
				if way.dot(d) > 0.4 and d.length() < DIAL and beside < 0.45 and not passed[k] and hero.hurt(21.0 * might, way.rotated(Vector3.UP, -PI / 2) * 4.0): passed[k] = true
			if timer > LAP: _done(true)
		"hours":
			while count < spots.size() and timer > 0.40 + 0.20 * count:
				var p: Vector3 = spots[count]
				count += 1
				game.fx.ring(p + Vector3(0, 0.1, 0), Color("ffd45a"), 1.3)
				game.fx.burst(p + Vector3(0, 0.3, 0), Color("ffe9a0"), 8)
				_sound("hit_normal", -6.0, 0.6 + 0.08 * count)
				_hit_circle(p, 1.3, 17.0)
			if timer > 0.40 + 0.20 * spots.size() + 0.3: _done(true)
	return true

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if not alive(): return
	if move == "rewind" and state == "wind":
		if how.stagger < 0.5 and how.type == "": how.stagger = 0.0
		else:
			how.stagger = 1.5
			game.fx.number(position + Vector3(0, 2.5, 0), "Stopped!", Color("9ff5a8"), 1.2)
	else: how.stagger *= 0.6
	super(damage, push * 0.4, how)
	if state == "faint":
		on = true                                             # until he kneels
		game.quest.city_end()
	elif state == "stunned": hand.visible = false
