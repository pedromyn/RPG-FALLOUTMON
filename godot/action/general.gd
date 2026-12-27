extends "res://action/leader.gd"
## The general of the Restorers, whose children were killed by people with magic. She fights with a sword of light, and the flying city fires where she points.
## cuts: three strokes and a line of light. lunge: a thrust that leaves a cut in the air; it closes a moment later. gates: doors of light shut where you go. volley: the city fires in lanes, then into the gaps between them.
## Second half: she shuts herself into her war machine. cleave: the great sword comes down twice. reap: it goes round, over whoever stands at its feet. blades: six of them fall where you go, and fly back to her. charge: behind the shield, right across the square. stomp: at its feet.
## volley, and salute: the city's great weapon; only in the light of a doorway are you safe. After a charge and a salute the hatch opens, and there she is.

const LEADS_ := {"cuts": 0.55, "lunge": 0.75, "gates": 0.45, "volley": 1.30}
const LATER := {"cleave": 1.00, "reap": 1.05, "blades": 0.70, "charge": 1.05, "stomp": 0.75, "volley": 1.30, "salute": 3.0}
const SWORD := 10.0          # how far the great sword reaches
const FEET := 3.9            # and how close to the feet it passes over you
const STROKE := 0.36
const APART := 5.0           # between two lanes of the volley
const SAFE := 2.1            # how far the light of a doorway reaches
var doors: Array = []        # the columns of light you can stand in
var since := 0               # attacks since the last salute

func _ready() -> void:
	tint = Color("38a4ff")
	ink = Color("b03cf0")
	super()

func _leads() -> Dictionary: return LATER if second else LEADS_
func _grown() -> Dictionary: return {"radius": 1.9, "tall": 6.0, "middle": 1.6, "near": 3.4, "far": 8.0, "speed": 2.8, "run": 5.4}

func _choose(far: float) -> String:
	since += 1
	if second:
		if since > 5:
			since = 0
			return "salute"
		if far < FEET + 0.6: return ["stomp", "stomp", "cleave", "blades", "charge"].pick_random()
		if far < SWORD: return ["reap", "cleave", "cleave", "charge", "blades"].pick_random()
		return ["charge", "blades", "volley", "cleave"].pick_random()
	if far < 3.4: return ["cuts", "cuts", "cuts", "gates", "lunge"].pick_random()
	return ["lunge", "gates", "volley", "lunge"].pick_random()

func _show(way: Vector3) -> void:
	match move:
		"cuts": _mark(position + way * 1.2, 2.2, LEADS_.cuts)
		"lunge": _mark(position, 0.8, LEADS_.lunge, _to(way) - position)
		"volley":
			spots = [way.rotated(Vector3.UP, [0.0, PI / 2][randi() % 2])]
			_lanes(0.0, LEADS_.volley)
		"salute": _doorways()
		"cleave": _mark(position, 1.6, LATER.cleave, way * 14.0)
		"reap": _ring(position, FEET, SWORD, LATER.reap)
		"charge": _mark(position, 2.3, LATER.charge, _far(way) - position)
		"stomp": _mark(position, 4.4, LATER.stomp)
	_sound({"cuts": "attack_scrap", "lunge": "attack_scrap", "salute": "round"}.get(move, "tile_volt"), -5.0, 0.8)

## To the far end of the square.
func _far(way: Vector3) -> Vector3:
	var d := position - heart
	d.y = 0
	var b := d.dot(way)
	return position + way * maxf(sqrt(maxf(b * b - d.length_squared() + pow(wide - 2.4, 2.0), 0.0)) - b, 3.0)

func _to(way: Vector3) -> Vector3: return _inside(position + way * 11.0, 0.8)

## Lanes side by side over the whole square, moved aside by `by` lanes. Whoever stands where you aim is always in one.
func _lane(k: int, by: float) -> Array:
	var along: Vector3 = spots[0]
	var side := along.rotated(Vector3.UP, PI / 2)
	var off := side.dot(aim - heart)
	off = fposmod(off, APART) + (k - 5 + by) * APART
	if absf(off) > wide - 1.0: return []
	var half := sqrt(wide * wide - off * off)
	return [heart + side * off - along * half, heart + side * off + along * half]
func _lanes(by: float, time: float) -> void:
	for k in 11:
		var l := _lane(k, by)
		if l: _mark(l[0], 1.25, time, l[1] - l[0])
func _fire(by: float) -> void:
	for k in 11:
		var l := _lane(k, by)
		if l.is_empty(): continue
		for i in 4:                               # from the sky, all along the lane
			var p: Vector3 = (l[0] as Vector3).lerp(l[1], (i + 0.5) / 4.0)
			if p.distance_to(game.hero.position) > 3.0: _ray(p + Vector3(0, 30, 0), p, 0.55)
		_ray(l[0] + Vector3(0, 0.25, 0), l[1] + Vector3(0, 0.25, 0), 1.1)
		_line(l[0], l[1], 1.25, 20.0, 0.0)
	_sound("attack_volt", 0.0, 0.6)
	_shake(0.32)

func _doorways() -> void:
	spots.clear()
	var h: Vector3 = game.hero.position
	var turn := randf() * TAU
	for k in 3: spots.append(_inside(h + Vector3.FORWARD.rotated(Vector3.UP, turn + k * TAU / 3.0) * [5.5, 8.0, 9.5][k], 2.5))
	_mark(heart, wide, LATER.salute, Vector3.ZERO, Color("ff5a5a"))
	for p in spots:
		_mark(p, SAFE, LATER.salute, Vector3.ZERO, Color("a8ffd8"))
		var c: MeshInstance3D = load("res://action/journey.gd").lamp(self, Vector3.ZERO, Color("a8ffd8"))
		c.top_level = true
		c.position = p + Vector3(0, 30, 0)
		c.scale = Vector3(1.4, 1, 1.4)
		doors.append(c)
	game.speak("The General", "Fire on this square. All of it.", 3.0)
	game.tell("Get into the light of a doorway!", 3.0)

func _shut() -> void:
	for c in doors: c.queue_free()
	doors.clear()

func _strike(dt: float) -> bool:
	var fx = game.fx
	match move:
		"cleave":
			if count == 0 and timer > 0.09:
				count = 1
				_split(forward())
				aim = _ahead()
				spots = [_way()]
				_mark(position, 1.6, 0.85, spots[0] * 14.0)
			if count == 1:
				_face(position + spots[0] * 5.0, 9.0, dt)
				form.hold({"raise": 1.0} if timer > 0.40 and timer < 0.84 else {"chop": 1.0})
				if timer > 0.94:
					count = 2
					_split(spots[0])
			if timer > 1.7: _done(true)
		"reap":
			_whirl(timer / 0.55, SWORD, 1.6, Color("6fd0ff"))
			if count == 0 and timer > 0.10:
				count = 1
				_ring_hit(position, FEET, SWORD, 25.0, 8.0)
				_wall(position, FEET, SWORD, 1.6)
				_sound("attack_volt", -2.0, 0.7)
				_shake(0.3)
			if timer > 1.1: _done(true)
		"blades":
			if count < 6 and timer >= 0.24 * count:
				count += 1
				var p := _inside(game.hero.position + game.hero.velocity * (0.55 if count % 2 else 0.0))
				spots.append(p)
				_mark(p, 1.5, 0.90)
				_then(0.90, func():
					_ray(p + Vector3(0, 16, 0), p, 0.35)
					_blade(p)
					_land_hard(p, 1.4, 0.12)
					_hit(p, 1.5, 17.0))
			if count == 6 and timer > 2.45:
				count = 7
				for p in spots: _mark(p, 0.65, 0.80, position - p)
			if count == 7 and timer > 3.25:
				count = 8
				for p in spots: _ray(p + Vector3(0, 0.8, 0), position + Vector3(0, 0.8, 0), 0.4)
				game.tricks.city.met.erase(self)
				var all: Array = spots.duplicate()
				var me := position
				game.tricks.city._once(self, func(q, r): return all.any(func(p): return game.tricks.city._along(q, p, me) < 0.65 + r), 17.0, Vector3.ZERO)
				_sound("attack_volt", -2.0, 1.2)
				_shake(0.2)
			if timer > 3.7: _done(true)
		"charge":
			if count == 0:
				count = 1
				spots = [_far(_way())]
				_sound("attack_volt", -1.0, 0.45)
			if fmod(timer, 0.05) < dt: _ray(position - forward() * 1.5 + Vector3(0, 6.5, 0), position - forward() * 5.0 + Vector3(0, 5.2, 0), 0.7, tint, 0.25)
			if count == 1 and game.tricks.city._run(self, pow(clampf(timer / clampf(from.distance_to(spots[0]) / 34.0, 0.25, 1.2), 0.0, 1.0), 1.4), spots[0], 2.3, 28.0, 10.0):
				count = 2
				timer = 0.0
				_land_hard(position, 3.4, 0.5)
				_wall(position, 1.0, 5.0, 2.4)
			if count == 2 and timer > 0.45: _open(2.6)
			return false if count == 1 else true
		"stomp":
			if count == 0 and timer > 0.06:
				count = 1
				_land_hard(position, 4.4, 0.45)
				_hit(position, 4.4, 22.0, 9.0)
				game.tricks.city.ripple(self, 15.0, 15.0, tint)
			if timer > 0.95: _done(true)
		"cuts":
			var k := mini(int(timer / STROKE), 2)
			var u := (timer - k * STROKE) / 0.15
			if u < 1.0: _crescent(u, 2.7, 1.15, 1.0 if k % 2 else -1.0, Color("4ab4ff"), 3.0)
			if count <= k:
				count = k + 1
				_sound("attack_scrap", -4.0, 1.2 + 0.12 * k)
				_hit(position + forward() * 1.2, 2.2, 15.0, 3.0)
				aim = _ahead()
				facing = atan2(aim.x - position.x, aim.z - position.z)
				if k < 2:
					_mark(position + forward() * 1.7, 2.2, STROKE - 0.02)
					body.strike = 1.0
					body.struck = false
				else: _mark(position, 0.7, 0.42, _to(forward()) - position)
			if k < 2:
				body.strike = maxf(body.strike, 0.92)
				velocity = forward() * 3.0
			if count == 3 and timer > STROKE * 2 + 0.42:      # what is left of the last stroke flies on
				count = 4
				body.strike = 1.0
				body.struck = false
				_cut(position, _to(forward()), 0.7, 19.0)
			if timer > STROKE * 2 + 0.95: _done(true)
			return k >= 2
		"lunge":
			if count == 0:
				count = 1
				spots = [position, _to(_way())]
				_sound("attack_scrap", -2.0, 1.4)
			if count == 1:
				fx.swing(position + Vector3(0, 0.9, 0), position + forward() * 1.8 + Vector3(0, 1.1, 0), Color("4ab4ff"), self)
				if game.tricks.city._run(self, 1.0 - pow(1.0 - clampf(timer / 0.24, 0.0, 1.0), 2.0), spots[1], 0.8, 22.0, 6.0):
					count = 2
					var a: Vector3 = spots[0]
					var b: Vector3 = spots[1]
					var side := (b - a).normalized().rotated(Vector3.UP, PI / 2)
					_mark(a, 1.3, 0.75, b - a)
					_then(0.75, func(): _cut(a, b, 1.3, 18.0))
			if timer > 1.1: _done(true)
		"gates":
			if count == 0:
				count = 1
				var run: Vector3 = game.hero.velocity
				run.y = 0
				var way := run.normalized() if run.length() > 1.0 else _way().rotated(Vector3.UP, PI / 2)
				for k in 5:
					var p := _inside(aim + way * (1.9 * (k - 1)))
					var time := 0.60 + 0.20 * k
					_mark(p, 1.45, time)
					_then(time, func():
						for s in [-1.0, 1.0]: _ray(p + way.rotated(Vector3.UP, PI / 2) * s, p + way.rotated(Vector3.UP, PI / 2) * s + Vector3(0, 3.4, 0), 0.24)
						_wall(p, 1.0, 1.45, 2.4)
						fx.ring(p + Vector3(0, 0.15, 0), Color("d8f6ff"), 1.45)
						_sound("attack_volt", -7.0, 1.0 + 0.08 * k)
						_hit(p, 1.45, 17.0))
			if timer > 1.7: _done(true)
		"volley":
			if count == 0:
				count = 1
				_fire(0.0)
				_lanes(0.5, 0.95)
			if count == 1 and timer > 0.95:
				count = 2
				body.strike = 1.0
				body.struck = false
				_fire(0.5)
			if timer > 1.5: _done(true)
		"salute":
			if count == 0:
				count = 1
				var h = game.hero
				for i in 30:
					var p := _inside(heart + Vector3.FORWARD.rotated(Vector3.UP, i * 2.399) * wide * sqrt((i + 0.5) / 30.0))
					if not spots.any(func(q): return q.distance_to(p) < SAFE + 2.0):
						if p.distance_to(h.position) > 4.0: _ray(p + Vector3(0, 40, 0), p, 1.7, Color("ff6a5a") if i % 3 else Color("ffb0a0"), 0.8)
						_wall(p, 0.6, 3.6, 2.6, Color("ff8a6a"), 0.7)
				game.flash = maxf(game.flash, 0.8)
				_sound("attack_stone", 1.0, 0.4)
				_sound("attack_volt", 0.0, 0.4)
				_shake(0.8)
				if not spots.any(func(q): return Vector2(q.x - h.position.x, q.z - h.position.z).length() < SAFE + 0.3): h.hurt(34.0 * might, Vector3.ZERO)
				_shut()
			if timer > 1.3: _open(2.8)               # the city needs its breath, and so does she
	return true

## The machine has to cool down: the hatch opens, and you can get at her.
func _open(time: float) -> void:
	game.fx.number(position + Vector3(0, 4.4, 0), "The hatch is open!", Color("ffd45a"), 1.4)
	_sound("tile_steam", -2.0, 0.7)
	game.fx.puff(position + forward() * 1.6 + Vector3(0, 3.0, 0), Color("eef6ff"), 0.6, 12)
	cooldown = time
	_enter("stunned")

## The great sword comes down along a line.
func _split(way: Vector3) -> void:
	_ray(position + way * 2.0 + Vector3(0, 0.6, 0), position + way * 14.0 + Vector3(0, 0.3, 0), 1.3)
	for k in 5: _wall(position + way * (3.0 + 2.5 * k), 0.4, 1.7, 2.4, tint, 0.4)
	_line(position, position + way * 14.0, 1.6, 27.0, 6.0)
	_sound("attack_stone", -1.0, 0.7)
	_sound("attack_volt", -4.0, 0.8)
	_shake(0.45)
	game.freeze(0.04)

## One of its blades, stuck in the ground until it flies back.
func _blade(p: Vector3) -> void:
	var n := Node3D.new()
	game.tricks._part(n, game.tricks._block(Vector3(0.62, 3.2, 0.16)), Vector3(0, 1.5, 0), "f4f6fc")
	game.tricks._part(n, game.tricks._block(Vector3(0.26, 2.6, 0.20)), Vector3(0, 1.5, 0), "3a56a0")
	n.rotation = Vector3(randf_range(-0.2, 0.2), randf() * TAU, randf_range(-0.2, 0.2))
	var to := self
	game.fx._keep(n, 3.25 - timer + 0.12, func(q, t): q.position = p.lerp(to.position + Vector3(0, 5, 0), smoothstep(0.93, 1.0, t)) if is_instance_valid(to) else p)

## A line of light that cuts from a to b.
func _cut(a: Vector3, b: Vector3, half: float, damage: float) -> void:
	_ray(a + Vector3(0, 0.7, 0), b + Vector3(0, 0.7, 0), half * 0.55)
	for k in 4: game.fx.burst(a.lerp(b, (k + 0.5) / 4.0) + Vector3(0, 0.8, 0), Color("d8f6ff"), 4, 4.0, 0.05)
	_sound("attack_volt", -5.0, 1.3)
	_shake(0.10)
	_line(a, b, half, damage)

func striking() -> bool: return state == "wind" and move == "cuts" and timer > LEADS_.cuts - 0.17
func _clear_marks() -> void:
	super()
	_shut()

func _turn() -> void:
	since = 2
	game.speak("The General", "Close the gate. Nobody takes anything from me again.", 4.0)
