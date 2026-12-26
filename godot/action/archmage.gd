extends "res://action/leader.gd"
## The archmage of the Concord, who speaks for the holy child and decides what it says. She keeps you away with stars.
## staff: round her. stars: from the open hand, three times. rain: stars fall where you go. sign: five stars round you, and then the lines between them. blink: she is gone, and stands behind you. eclipse: safe only close to her, and later the other way round.
## Second half: two singers come, once, and their hymn heals her a little.

const Self := preload("res://action/wild.gd")
const LEADS_ := {"staff": 0.65, "stars": 0.70, "rain": 0.40, "sign": 0.50, "blink": 0.30, "eclipse": 1.40, "choir": 0.60}
const LILAC := Color("b99cff")
const HOLE := 3.0
const DARK := 11.0
var crew: Array = []
var called_them := false
var blows := 0               # that she has taken since she last left
var rested := 0.0            # when she may leave again

func _ready() -> void:
	tint = Color("ffd87a")
	ink = Color("ffd23a")
	super()

func _leads() -> Dictionary: return LEADS_

func _choose(far: float) -> String:
	if second and not called_them: return "choir"
	var may: bool = game.clock > rested
	if blows >= 6 and may: return "blink"
	if far < 3.2: return ["staff", "staff", "blink" if may else "rain", "eclipse"].pick_random()
	return ["stars", "rain", "sign", "stars", "eclipse" if far < 9.0 else "sign"].pick_random()

func _show(way: Vector3) -> void:
	match move:
		"staff": _mark(position, 2.8, LEADS_.staff)
		"stars": for k in 7: _mark(position, 0.32, LEADS_.stars, way.rotated(Vector3.UP, 0.24 * (k - 3)) * 8.5)
		"eclipse":
			marks.append(game.fx.warn(position, DARK, LEADS_.eclipse, Vector3.ZERO, tint, HOLE / DARK))
			game.fx.number(position + Vector3(0, 2.8, 0), "Come closer...", Color("fff0c0"), 1.3)
	_sound({"staff": "turn", "eclipse": "tile_volt", "blink": "hover"}.get(move, "confirm"), -5.0, 0.8)

func _strike(_dt: float) -> bool:
	var fx = game.fx
	match move:
		"staff":
			var u := timer / 0.22
			if u < 1.0: _crescent(u, 2.8, 1.0, 1.0, tint, 6.0)
			if count == 0:
				count = 1
				for k in 6: fx.star(position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 6.0) * 2.3 + Vector3(0, 0.9, 0), tint, 0.7)
				_sound("attack_stone", -3.0, 1.3)
				_shake(0.14)
				_hit(position, 2.8, 20.0, 9.0)
			if timer > 0.5: _done(true)
		"stars":
			var many := 4 if second else 3
			if count < many and timer >= 0.42 * count:
				count += 1
				body.strike = 0.8
				aim = _ahead()
				facing = atan2(aim.x - position.x, aim.z - position.z)
				var n := 7 if count % 2 else 6
				for k in n: _spit(0.24 * (k - (n - 1) * 0.5), 11.5, 13.0, tint if count % 2 else LILAC, 0.20)
				fx.star(position + forward() * 0.7 + Vector3(0, 1.3, 0), tint, 1.3)
				_sound("attack_bloom", -6.0, 1.4 + 0.1 * count)
			if timer > 0.42 * many + 0.35: _done(true)
		"rain":
			var many := 8 if second else 6
			if count < many and timer >= 0.24 * count:
				count += 1
				var p := _inside(game.hero.position + game.hero.velocity * randf_range(0.2, 0.8))
				_mark(p, 1.5, 0.80, Vector3.ZERO, tint if count % 2 else LILAC)
				_then(0.80, func():
					_ray(p + Vector3(4, 14, 0), p, 0.42)
					_wall(p, 0.4, 1.5, 1.4)
					fx.star(p + Vector3(0, 0.6, 0), tint, 1.7)
					fx.ring(p + Vector3(0, 0.15, 0), tint, 1.5)
					_sound("attack_volt", -8.0, 1.5)
					_hit(p, 1.5, 15.0))
			if timer > 0.24 * many + 0.9: _done(true)
		"sign": _sign()
		"blink":
			if count == 0:
				count = 1
				blows = 0
				rested = game.clock + 8.0
				_gone()
				var h = game.hero
				var back := Vector3(sin(h.facing), 0, cos(h.facing)) * -7.0
				position = game.world.settle(_inside(h.position + back, 1.5), radius)[0]
				_gone()
				facing = atan2(h.position.x - position.x, h.position.z - position.z)
				aim = h.position
			if timer > 0.35:
				move = "stars"                        # and there they come already
				before = "stars"
				count = 0
				_enter("wind")
				_show(_way())
				timer = 0.15
		"eclipse":
			if count == 0:
				count = 1
				for k in 5: _wall(position, HOLE, HOLE + (DARK - HOLE) * (k + 1) / 5.0, 2.6 - 0.3 * k, tint, 0.45 + 0.08 * k)
				for k in 12: fx.star(position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 12.0) * (5.0 + 4.0 * (k % 2)) + Vector3(0, 0.6, 0), tint, 1.2)
				_dark(func(p, r): var d := Vector2(p.x - position.x, p.z - position.z).length(); return d > HOLE and d < DARK + r)
				if second:                            # and now the other way round
					_mark(position, HOLE + 1.2, 0.95, Vector3.ZERO, LILAC)
					fx.number(position + Vector3(0, 2.8, 0), "Not that close!", Color("e0d0ff"), 1.3)
			if second and count == 1 and timer > 0.95:
				count = 2
				_wall(position, 0.5, HOLE + 1.2, 3.4, LILAC, 0.6)
				_dark(func(p, r): return Vector2(p.x - position.x, p.z - position.z).length() < HOLE + 1.2 + r)
			if timer > (1.6 if second else 0.9): _done(true)
		"choir":
			if count == 0:
				count = 1
				called_them = true
				for s in [-1.0, 1.0]: _call(_inside(position + forward().rotated(Vector3.UP, s * PI / 2) * 5.0, 2.0))
			if timer > 0.8: _done(false)
	return true

func _dark(where: Callable) -> void:
	game.tricks.city.met.erase(self)
	game.tricks.city._once(self, where, 25.0, Vector3.ZERO)
	_sound("attack_volt", -1.0, 0.5)
	_shake(0.28)

## Five stars round you, then the lines between them: a star with a free place in its middle.
func _sign() -> void:
	var fx = game.fx
	if count == 0:
		count = 1
		var turn := randf() * TAU
		aim = game.hero.position
		for k in 5: spots.append(aim + Vector3.FORWARD.rotated(Vector3.UP, turn + k * TAU / 5.0) * 7.0)
	for k in 5: if count == k + 1 and timer >= 0.09 * k:
		count += 1
		fx.star(spots[k] + Vector3(0, 1.0, 0), tint, 1.6)
		_sound("hover", -6.0, 1.1 + 0.12 * k)
		_mark(spots[k], 0.65, 1.45 - 0.09 * k, spots[(k + 2) % 5] - spots[k])
	if count == 6 and timer >= 1.45:
		count = 7
		game.tricks.city.met.erase(self)
		body.strike = 1.0
		for k in 5:
			var a: Vector3 = spots[k]
			var b: Vector3 = spots[(k + 2) % 5]
			_ray(a + Vector3(0, 0.5, 0), b + Vector3(0, 0.5, 0), 0.5)
			game.tricks.city._once(self, func(p, r): return game.tricks.city._along(p, a, b) < 0.65 + r, 21.0, Vector3.ZERO)
		if second: _mark(aim, 2.6, 0.7, Vector3.ZERO, LILAC)      # do not stay in the middle
		_sound("attack_volt", -2.0, 1.1)
		_shake(0.2)
	if second and count == 7 and timer >= 2.15:
		count = 8
		_ray(aim + Vector3(0, 20, 0), aim, 2.0, LILAC, 0.6)
		_wall(aim, 0.8, 2.6, 3.0, LILAC, 0.6)
		fx.ring(aim + Vector3(0, 0.2, 0), LILAC, 2.6)
		_hit(aim, 2.6, 22.0)
		_shake(0.24)
	if timer > (2.6 if second else 1.95): _done(true)

func _gone() -> void:
	game.fx.puff(position + Vector3(0, 0.6, 0), Color("efe6ff"), 0.45, 12)
	for k in 5: game.fx.star(position + Vector3(randf_range(-0.7, 0.7), randf_range(0.4, 2.0), randf_range(-0.7, 0.7)), tint, 0.9)
	_sound("tile_steam", -4.0, 1.5)

func _call(p: Vector3) -> void:
	var w := Self.new()
	w.game = game
	w.species = "con_singer"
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
	w.cooldown = randf_range(1.4, 2.6)
	_ray(w.position + Vector3(0, 24, 0), w.position, 0.9, LILAC, 0.8)

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if alive() and not turning(): blows += 1
	super(damage, push, how)

func striking() -> bool: return state == "wind" and move == "staff" and timer > LEADS_.staff - 0.17

func _turn() -> void:
	blows = 0
	game.speak("The Archmage", "The child asks for silence. So sing!", 4.0)

func kneel() -> void:
	super()
	for w in crew: if w.alive(): w._faint()
