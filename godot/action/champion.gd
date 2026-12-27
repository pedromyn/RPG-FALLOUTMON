extends "res://action/leader.gd"
## The champion of the Ascendants, who was born without magic and took his place by force. He fights with his hands, and alone.
## fists: three blows. leap: onto where you are. rush: with the shoulder, until he meets the edge. plate: he tears up the floor and throws it. dare: he lets you hit him, and answers.
## Second half: his arm has become every beast he beat. slam: the fist comes down twice, and sticks in the floor. sweep: the arm goes all the way round, over whoever stands close. bite: the mouth in it snaps, and feeds him. horns: bones break out of the ground in lines. quake: waves run from his fist. leap: three times.

const FIST := 0.40           # seconds between two blows of his
const FLY := 0.50
const LEADS_ := {"fists": 0.62, "leap": 0.70, "rush": 0.95, "plate": 0.70, "dare": 0.30}
const LATER := {"slam": 1.00, "sweep": 0.95, "bite": 0.95, "horns": 0.85, "quake": 0.95, "leap": 0.75}
const MANY := 3
const ARM := 7.5             # how far the arm reaches
const UNDER := 2.7           # and how close to him it passes over you
const DARE := 1.7            # how long he stands there
var answered := false
var dared := 0.0             # when he may dare you again

func _leads() -> Dictionary: return LATER if second else LEADS_
func _grown() -> Dictionary: return {"radius": 1.0, "tall": 4.4, "middle": 1.5, "near": 2.4, "far": 6.0, "speed": 3.0, "run": 6.0}

func _choose(far: float) -> String:
	var pick := _pick_one(far)
	if pick == "dare":
		if game.clock < dared: return "fists"
		dared = game.clock + 11.0
	return pick
func _pick_one(far: float) -> String:
	if second:
		if far < 3.6: return ["slam", "slam", "horns", "quake", "sweep", "leap"].pick_random()
		if far < ARM: return ["sweep", "sweep", "slam", "bite", "horns"].pick_random()
		return ["bite", "leap", "horns", "quake"].pick_random()
	if far < 3.4: return ["fists", "fists", "fists", "dare", "leap"].pick_random()
	return ["leap", "rush", "plate", "rush"].pick_random() if far > 5.0 else ["fists", "leap", "rush", "dare"].pick_random()

func _show(way: Vector3) -> void:
	match move:
		"fists": _mark(position + way * 1.4, 1.6, LEADS_.fists)
		"leap": _mark(_inside(aim), 2.7, _leads().leap + FLY)
		"rush": _mark(position, 1.0, LEADS_.rush, way * 15.0)
		"plate": for k in 2:
			spots.append(_inside(aim + way.rotated(Vector3.UP, PI / 2) * [0.0, 3.0][k]))
			_mark(spots[k], 1.8, LEADS_.plate + 0.25 * k + 0.75)
		"dare": game.fx.number(position + Vector3(0, 2.6, 0), "Come on. Hit me!", Color("ffd45a"), 1.2)
		"quake": _mark(position, 3.0, LATER.quake)
		"slam":
			spots = [_near(aim)]
			_mark(spots[0], 3.0, LATER.slam)
		"sweep": _ring(position, UNDER, ARM, LATER.sweep)
		"bite": _mark(position, 1.5, LATER.bite, _inside(position + way * 11.0) - position)
		"horns":
			for a in [0.0, 0.62, -0.62]: spots.append(way.rotated(Vector3.UP, a))
			for k in 3: _mark(position, 0.95, LATER.horns + 0.22 * k, spots[k] * 14.0)
	_sound({"fists": "attack_scrap", "dare": "turn"}.get(move, "attack_stone"), -6.0, 0.6)

## Where the fist can come down.
func _near(p: Vector3) -> Vector3:
	var d := p - position
	d.y = 0
	return _inside(position + (d if d.length() > 2.2 else _way() * 2.2).limit_length(ARM - 1.0))

func _winding(dt: float) -> void:
	super(dt)
	if state == "wind" and move == "slam": form.reach("asc_champion", spots[0] + Vector3(0, 6.5, 0), timer / 0.5)

## Left, right, left, and the last one from far back.
func _punch(k: int) -> void:
	body.struck = true
	body.person.restart("Punch_Cross" if k % 2 or k == MANY - 1 else "Punch_Jab", 0.06, 1.25, 0.10)
	body.person.pace = "cut"

func _strike(dt: float) -> bool:
	var fx = game.fx
	match move:
		"slam":
			var fall := 0.10
			var last := 0.95
			if count == 0 or timer > last - 0.02: form.reach("asc_champion", spots[-1], 1.0)
			else: form.reach("asc_champion", spots[-1] + Vector3(0, 5.5 * sin(clampf((timer - 0.25) / 0.7, 0.0, 1.0) * PI), 0), 1.0)
			if count == 0 and timer > fall:
				count = 1
				_pound(spots[0])
				spots.append(_near(_ahead()))
				_mark(spots[1], 3.0, last)
			if count == 1:
				_face(spots[1], 4.0, dt)
				if timer > last + fall:
					count = 2
					_pound(spots[1])
					game.tricks.city.ripple(self, 12.0, 14.0, Color("ff6a3a"))
			if count == 2 and timer > last + 0.35:
				fx.number(position + Vector3(0, 3.6, 0), "It's stuck!", Color("ffd45a"))
				cooldown = 1.9
				_enter("stunned")
		"sweep":
			_whirl(timer / 0.5, ARM, 1.2, Color("ff6a6a"))
			if count == 0 and timer > 0.10:
				count = 1
				_ring_hit(position, UNDER, ARM, 26.0, 9.0)
				_sound("attack_stone", -2.0, 0.6)
				_shake(0.3)
				for k in 10: fx.puff(position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 10.0) * ARM * 0.8, Color("cfd2da"), 0.3, 3)
			if timer > 1.0: _done(true)
		"bite":
			if count == 0:
				count = 1
				spots = [_inside(position + _way() * 9.0, 1.6)]
				_sound("attack_scrap", -1.0, 0.45)
			if count == 1:
				form.reach("asc_champion", position + forward() * 4.6 + Vector3(0, 1.0, 0), 1.0)
				if game.tricks.city._run(self, 1.0 - pow(1.0 - clampf(timer / 0.34, 0.0, 1.0), 2.0), spots[0], 1.5, 24.0, 7.0):
					count = 2
					_land_hard(position + forward() * 2.5, 2.0, 0.25)
					if _met():
						hp = minf(hp + kind.hp * 0.03, kind.hp * HALF)
						fx.number(position + Vector3(0, 3.6, 0), "It feeds!", Color("9ff5a8"), 1.2)
			if timer > (0.9 if _met() else 1.4): _done(true)
		"horns":
			while count < 3 and timer >= 0.22 * count:
				var way: Vector3 = spots[count]
				count += 1
				for i in 9:
					var p := _inside(position + way * (2.2 + 1.4 * i), 0.4)
					_then(0.025 * i, func(): _spike(p, 2.3 + 0.7 * (i % 3), 0.34, "efe3c8" if i % 2 else "d8c6a4"))
				_line(position, position + way * 14.0, 0.95, 20.0)
				_sound("attack_stone", -3.0, 1.2)
				_shake(0.18)
			if timer > 1.2: _done(true)
		"fists":
			var k := mini(int(timer / FIST), MANY - 1)
			var u := (timer - k * FIST) / 0.16
			if u < 1.0: _crescent(u, 1.9, 1.35, 1.0 if k % 2 else -1.0, Color("ffb36a"))
			if count <= k:
				count = k + 1
				_punch(k)
				var last := k == MANY - 1
				var p := position + forward() * 1.4
				fx.star(p + Vector3(0, 1.2, 0), Color("ffe2b0"), 1.9 if last else 1.1)
				if last: _land_hard(p, 2.2, 0.26)
				else:
					_sound("attack_scrap", -4.0, 0.7 + 0.1 * k)
					_shake(0.08)
				_hit(p, 2.1 if last else 1.6, 27.0 if last else 16.0, 9.0 if last else 3.0)
				if not last:                          # the next one goes where you are now
					aim = _ahead()
					facing = atan2(aim.x - position.x, aim.z - position.z)
					body.strike = 1.0
					_mark(position + forward() * 1.9, 2.1 if k == MANY - 2 else 1.6, FIST - 0.02)
			if count < MANY:
				body.strike = maxf(body.strike, 0.92)
				velocity = forward() * 2.4
			if timer > FIST * (MANY - 1) + 0.60: _done(true)
			return count >= MANY
		"leap":
			var t := clampf(timer / FLY, 0.0, 1.0)
			if count % 2 == 0:
				var to := _inside(aim)
				position = game.world.settle(from.lerp(to, t), radius)[0]
				body.position.y = 3.4 * sin(t * PI)
				if t >= 1.0:
					body.position.y = 0.0
					count += 1
					_land_hard(position, 2.7, 0.34)
					_hit(position, 2.7, 28.0, 7.0)
					game.tricks.city.ripple(self, 7.5, 13.0, Color("ffb36a"))
					if second and count < 5:          # and again, and again
						aim = _ahead()
						_mark(_inside(aim), 2.7, 0.42 + FLY)
			elif second and count < 5:
				_face(aim, 12.0, dt)
				if timer > FLY + 0.42:
					count += 1
					timer = 0.0
					from = position
			elif timer > FLY + 0.55: _done(true)
			return true
		"rush":
			velocity = forward() * lerpf(9.0, 19.0, clampf(timer / 0.25, 0.0, 1.0))
			body.strike = maxf(body.strike, 0.6)
			if fmod(timer, 0.07) < dt: fx.puff(position, Color("cfd2da"), 0.22, 4)
			game.tricks.city._once(self, func(p, r): return Vector2(p.x - position.x, p.z - position.z).length() < 1.2 + r, 26.0, forward() * 9.0)
			var edge: bool = Vector2(position.x - heart.x, position.z - heart.z).length() > wide - radius - 0.5
			if (touched and edge or edge) and timer > 0.10 and forward().dot(position - heart) > 0.0:
				velocity = -forward() * 3.0
				_clear_marks()
				_land_hard(position, 2.0, 0.3)
				fx.number(position + Vector3(0, 2.6, 0), "Stunned!", Color("ffd45a"))
				cooldown = 2.3
				_enter("stunned")
			elif timer > 0.90: _done(true)
			return false
		"plate":
			while count < spots.size() and timer >= 0.25 * count:
				var p: Vector3 = spots[count]
				count += 1
				body.strike = 1.0
				body.struck = false
				var n := Node3D.new()
				for k in 5:                       # a torn piece of the floor, still hot where it broke
					var at := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 0.36
					game.tricks._part(n, game.tricks._block(Vector3(0.62, 0.16 + 0.05 * (k % 3), 0.50)), at + Vector3(0, 0.04 * (k % 2), 0), "5a5f6b" if k % 2 else "747a88")
				game.tricks._part(n, game.tricks._block(Vector3(0.62, 0.12, 0.62)), Vector3(0, -0.12, 0), "ff7a3a")
				marks.append(game.tricks.city._toss(n, position + Vector3(0, 2.2, 0), p, 0.75, 3.0))
				_sound("step_tall", -3.0, 0.6)
				_then(0.75, func():
					_land_hard(p, 1.8, 0.16)
					fx.burst(p + Vector3(0, 0.3, 0), Color("9a9ea8"), 12, 6.0, 0.13)
					_hit(p, 1.8, 20.0, 5.0))
			if timer > 1.5: _done(true)
		"dare":                                    # taken() answers whoever cannot wait
			body.strike = 0.0
			body.wind = 0.6
			_face(game.hero.position, 6.0, dt)
			if answered:
				answered = false
				move = "fists"
				before = "dare"
				count = MANY - 1                   # straight to the hard one
				timer = FIST * count - 0.34
				aim = game.hero.position
				facing = atan2(aim.x - position.x, aim.z - position.z)
				body.strike = 1.0
				body.struck = false
				_mark(position + forward() * 1.4, 2.1, 0.34)
				return true
			if timer > DARE:                          # you did not fall for it
				fx.number(position + Vector3(0, 2.6, 0), "Smart.", Color("9ff5a8"), 1.0)
				cooldown = 1.9
				_enter("stunned")
		"quake":
			if count < 3 and timer >= 0.62 * count:
				count += 1
				body.strike = 1.0
				body.struck = false
				_land_hard(position, 3.0, 0.38)
				if count == 1: _hit(position, 3.0, 24.0, 8.0)
				game.tricks.city.ripple(self, 17.0, 17.0, Color("ff6a3a"))
			if timer > 1.9: _done(true)
	return true

func _pound(p: Vector3) -> void:
	_land_hard(p, 3.0, 0.45)
	for k in 6: _then(0.02 * k, func(): _spike(p + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 6.0 + 0.3) * 2.4, 1.1, 0.3, "8a8f9c", 0.6))
	_hit(p, 3.0, 28.0, 8.0)

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if state == "act" and move == "dare" and not answered:
		answered = true
		damage *= 0.35
		how.stagger = 0.0
		game.fx.number(position + Vector3(0, 2.6, 0), "Is that all?", Color("ff8a4a"), 1.2)
		_sound("hit_resist", -3.0, 0.8)
	super(damage, push, how)

func striking() -> bool: return state == "wind" and move == "fists" and timer > LEADS_.fists - 0.17

func _turn() -> void:
	answered = false
	game.speak("The Champion", "Every beast I beat, I ate. Now they want their turn.", 4.0)
	_land_hard(position, 4.0, 0.5)
