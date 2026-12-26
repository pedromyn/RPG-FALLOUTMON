extends "res://action/leader.gd"
## The general of the Restorers, whose children were killed by people with magic. She fights with a sword of light, and the flying city fires where she points.
## cuts: three strokes and a line of light. lunge: a thrust that leaves a cut in the air; it closes a moment later. gates: doors of light shut where you go. volley: the city fires in lanes, then into the gaps between them.
## Second half. machines: two Ovigias, once. salute: the city's great weapon; only in the light of a doorway are you safe.

const Self := preload("res://action/wild.gd")
const LEADS_ := {"cuts": 0.55, "lunge": 0.75, "gates": 0.45, "volley": 1.30, "machines": 0.60, "salute": 3.0}
const STROKE := 0.36
const APART := 5.0           # between two lanes of the volley
const SAFE := 2.1            # how far the light of a doorway reaches
var crew: Array = []
var called_them := false
var doors: Array = []        # the columns of light you can stand in
var since := 0               # attacks since the last salute

func _ready() -> void:
	tint = Color("38a4ff")
	ink = Color("b03cf0")
	super()

func _leads() -> Dictionary: return LEADS_

func _choose(far: float) -> String:
	if second and not called_them: return "machines"
	since += 1
	if second and since > 4:
		since = 0
		return "salute"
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
		"machines": pass
	_sound({"cuts": "attack_scrap", "lunge": "attack_scrap", "salute": "round"}.get(move, "tile_volt"), -5.0, 0.8)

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
	_mark(heart, wide, LEADS_.salute, Vector3.ZERO, Color("ff5a5a"))
	for p in spots:
		_mark(p, SAFE, LEADS_.salute, Vector3.ZERO, Color("a8ffd8"))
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
					if second: for s in [-1.0, 1.0]:      # and two more across it
						var m := a.lerp(b, 0.5 + 0.25 * s)
						_mark(m - side * 6.0, 0.7, 1.1, side * 12.0)
						_then(1.1, func(): _cut(m - side * 6.0, m + side * 6.0, 0.7, 16.0))
			if timer > (1.5 if second else 1.1): _done(true)
		"gates":
			if count == 0:
				count = 1
				var run: Vector3 = game.hero.velocity
				run.y = 0
				var way := run.normalized() if run.length() > 1.0 else _way().rotated(Vector3.UP, PI / 2)
				for k in 7 if second else 5:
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
		"machines":
			if count == 0:
				count = 1
				called_them = true
				for s in [-1.0, 1.0]: _call(_inside(position + forward().rotated(Vector3.UP, s * PI / 2) * 4.0, 2.0))
			if timer > 0.8: _done(false)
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
			if timer > 1.3:                          # the city needs its breath, and so does she
				cooldown = 1.8
				_enter("stunned")
	return true

## A line of light that cuts from a to b.
func _cut(a: Vector3, b: Vector3, half: float, damage: float) -> void:
	_ray(a + Vector3(0, 0.7, 0), b + Vector3(0, 0.7, 0), half * 0.55)
	for k in 4: game.fx.burst(a.lerp(b, (k + 0.5) / 4.0) + Vector3(0, 0.8, 0), Color("d8f6ff"), 4, 4.0, 0.05)
	_sound("attack_volt", -5.0, 1.3)
	_shake(0.10)
	_line(a, b, half, damage)

func _call(p: Vector3) -> void:
	var w := Self.new()
	w.game = game
	w.species = "ovigia"
	w.lv = maxi(lv - 3, 1)
	w.leash = 200.0
	w.position = game.world.settle(p, 0.5)[0]
	w.route = [w.position]
	w.facing = facing
	game.add_child(w)
	w.might *= 0.5
	w.kind.hp *= 0.6
	w.hp = w.kind.hp
	game.wilds.append(w)
	crew.append(w)
	w.called = true
	w.wake()
	w.cooldown = randf_range(1.2, 2.4)
	_ray(w.position + Vector3(0, 24, 0), w.position, 0.9, tint, 0.8)
	game.fx.ring(w.position + Vector3(0, 0.2, 0), tint, 2.0)

func striking() -> bool: return state == "wind" and move == "cuts" and timer > LEADS_.cuts - 0.17
func _clear_marks() -> void:
	super()
	_shut()

func _turn() -> void:
	since = 2
	game.speak("The General", "All batteries. On my position.", 4.0)

func kneel() -> void:
	super()
	for w in crew: if w.alive(): w._faint()          # without her, the machines stand still
