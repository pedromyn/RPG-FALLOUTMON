extends Node3D
## How the nine workers of Act 2 fight (those of its cities are in city_tricks.gd): each has a blow for close by and one from afar, and a special for when it is yours.
## Postigo and Fotocorvo, the two Aberrations, have one trick more. wild.gd and partner.gd hand over to this for everyone in ALL.
## It also keeps what these attacks leave behind: poison, puddles, small lobsters, hats, lamps, and a copy of you.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const City := preload("res://action/city_tricks.gd")
const Ranks := preload("res://action/ranks.gd")      # the grunts of the three factions
const WORKERS := ["tabuleira", "varalti", "mordogosta", "guaxinistro", "acendelume", "ratola", "raposiris", "postigo", "fotocorvo"]
const ALL := WORKERS + City.ALL + Ranks.ALL
const LENDERS := ["tabuleira", "guaxinistro", "acendelume", "ratola", "raposiris"]      # their special needs no enemy
const HELPERS := LENDERS + City.HELPERS
## Seconds between the mark on the ground and the blow.
const LEAD := {"tray": 0.75, "oil": 0.55, "whip": 0.80, "line": 0.90, "claw": 1.05, "dish": 0.70, "coat": 0.75, "vials": 0.50, "scarf": 0.80, "street": 0.45, "mitt": 0.65, "hats": 0.45,
	"bound": 0.65, "colours": 0.80, "hands": 0.90, "stairs": 0.60, "knock": 0.40, "legs": 0.60, "photo": 1.00}
const NOISE := {"tray": "attack_scrap", "oil": "tile_ignite", "whip": "step_water", "line": "hover", "claw": "attack_stone", "dish": "hover", "coat": "step_tall", "vials": "step_water", "scarf": "tile_ignite", "street": "tile_volt",
	"mitt": "attack_scrap", "hats": "hover", "bound": "step_tall", "colours": "step_water", "hands": "attack_stone", "stairs": "attack_stone", "knock": "cancel", "legs": "attack_scrap", "photo": "hover"}
const PASTEL := [Color("ff9fb4"), Color("ffc49a"), Color("ffeb9c"), Color("a9e6b4"), Color("9fcdf6"), Color("cdb2f4")]
const TINT := {"varalti": Color("7fdcf2"), "mordogosta": Color("ff7a52"), "ratola": Color("ff8ad8"), "raposiris": Color("cdb2f4")}
const POISON := Color("9be84a")
const HIDE := 3.0            # Ratola sits in the hat this long
const SWALLOW := 4.0
const LIT := 3.2             # how far the light of Acendelume's lamp reaches

var game
var sick := 0.0              # you are poisoned for this long
var slow := 0.0              # you were caught in the picture, and walk slowly
var ill := {}                # enemy: [seconds left, damage each second]
var wet := {}                # enemy: seconds left in which lightning hurts it more
var pools: Array = []        # {p, size, left, by}: poison on the ground
var small: Array = []        # {node, p, facing, left, by}: the dish of the day
var hats: Array = []         # {node, p, by, full}
var lamps: Array = []        # {node, p, left}
var inside := {}             # enemy: seconds until Postigo gives it back
var pull := {}               # {who, by, left}: on its way along the washing line
var line := {}               # {a, b, left}: the line itself
var copy: Node3D
var copying := 0.0
var city := City.new()
var ranks := Ranks.new()

func _ready() -> void:
	city.game = game
	city.tricks = self
	add_child(city)
	ranks.game = game
	ranks.tricks = self
	add_child(ranks)

## Seconds between the mark on the ground and the blow.
func lead(move: String) -> float: return LEAD[move] if LEAD.has(move) else City.LEAD[move] if City.LEAD.has(move) else Ranks.LEAD[move]

static func fights(kind: String) -> bool: return kind in ALL

# ---- against you --------------------------------------------------------
func wind_up(w, far: float) -> void:
	var to: Vector3 = w.aim - w.position
	to.y = 0
	var way: Vector3 = to.normalized() if to.length() > 0.05 else w.forward()
	var at: Vector3 = w.position
	if City.fights(w.base): return city.wind_up(w, far, way)
	if Ranks.fights(w.base): return ranks.wind_up(w, far, way)
	match w.base:
		"tabuleira":
			w.move = "tray" if far < 2.9 else "oil"
			if w.move == "tray": _mark(w, at + way * 0.8, 2.1)
		"varalti":
			w.move = "whip" if far < 3.3 else "line"
			if w.move == "whip": _mark(w, at + way * 1.5, 2.0, Vector3.ZERO, Color("36b8e6"))
			else: _mark(w, at, 0.55, way * _reach(w, way, 9.0), Color("36b8e6"))
		"mordogosta":
			w.move = "claw" if far < 3.2 else "dish"
			if w.move == "claw": _mark(w, at + way * 1.5, 1.6)
		"guaxinistro":
			w.move = "coat" if far < 2.9 else "vials"
			if w.move == "coat": _mark(w, at + way * 1.0, 1.9, Vector3.ZERO, POISON)
		"acendelume":
			w.move = "scarf" if far < 3.0 else "street"
			if w.move == "scarf": _mark(w, at, 2.6, Vector3.ZERO, Color("ff9a2a"))
		"ratola":
			w.move = "mitt" if far < 3.0 and randf() < 0.65 else "hats"
			if w.move == "mitt": _mark(w, at + way * 1.5, 1.5, Vector3.ZERO, Color("ff6fd0"))
		"raposiris":
			w.move = "bound" if far < 4.6 else "colours"
			if w.move == "bound": _mark(w, w.aim, 1.5, Vector3.ZERO, Color("a98cf0"))
			else: for k in 6: w.marks.append(game.fx.warn(at, 0.42, LEAD.colours + 0.15 * k, _band(way, k) * 9.0, PASTEL[k]))
		"postigo":
			w.move = "hands" if far < 3.4 else ("knock" if randf() < 0.45 else "stairs")
			if w.move == "hands": _mark(w, at + way * 1.8, 1.75, Vector3.ZERO, Color("a98cf0"))
		"fotocorvo":
			w.move = "legs" if far < 2.9 else "photo"
			if w.move == "legs": for k in 2: w.marks.append(game.fx.warn(at + way * (1.2 + 0.9 * k), 1.15, LEAD.legs + 0.38 * k))
			else: for k in 3: w.marks.append(game.fx.warn(at, 0.95, LEAD.photo, way.rotated(Vector3.UP, 0.42 * (k - 1)) * 7.5, Color("fff0a8")))
	w._sound(NOISE[w.move], -9.0, 0.8)

func _mark(w, p: Vector3, size: float, along := Vector3.ZERO, tint := Color("ff4a2a")) -> void: w.marks.append(game.fx.warn(p, size, LEAD[w.move], along, tint))
func _band(way: Vector3, k: int) -> Vector3: return way.rotated(Vector3.UP, 0.29 * (k - 2))
func _reach(w, way: Vector3, far: float) -> float: return far * maxf(game.world.clear(w.position + Vector3(0, 0.6, 0), w.position + way * far + Vector3(0, 0.6, 0)), 0.15)

## Hits everyone in a circle and says whom.
func _struck(w, p: Vector3, size: float, damage: float, push := 3.0) -> Array:
	var hit := []
	for who in game.targets(w):
		var d: Vector3 = who.position - p
		if absf(d.y) > 2.8: continue
		d.y = 0
		if d.length() < size + (0.15 if who == game.hero else who.radius) and w._bite(who, damage * w.might, d.normalized() * push): hit.append(who)
	return hit

func _strip(w, way: Vector3, far: float, wide: float, damage: float, push := 3.0) -> Array:
	var hit := []
	for who in game.targets(w):
		var d: Vector3 = who.position - w.position
		if absf(d.y) > 2.8: continue
		d.y = 0
		var along := d.dot(way)
		if along > 0.0 and along < far and (d - way * along).length() < wide + (0.15 if who == game.hero else who.radius) and w._bite(who, damage * w.might, way * push): hit.append(who)
	return hit

## One step of the attack w is making. Returns whether it stands still.
func acting(w, dt: float) -> bool:
	if City.fights(w.base): return city.acting(w, dt)
	if Ranks.fights(w.base): return ranks.acting(w, dt)
	var prey = w.prey()
	var t: float = w.timer
	var once: bool = w.count == 0
	var fx = game.fx
	match w.move:
		"tray":                                    # once round with the hot tray
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 0.8
				fx.ring(at + Vector3(0, 0.8, 0), Color("ffc07a"), 2.1)
				for k in 5: fx.burst(at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 1.3 + Vector3(0, 0.7, 0), Color("ff9a3a"), 3, 2.0, 0.08)
				w._sound("attack_scrap", -4.0, 0.9)
				_struck(w, at, 2.1, 19.0, 4.5)
			if t < 0.35: w.facing += TAU * dt / 0.35
			if t > 0.55: w._done(true)
		"oil":                                     # it burns on where it lands
			if once:
				w.count = 1
				var p: Vector3 = w.aim
				w.marks.append(fx.warn(p, 1.55, 0.85, Vector3.ZERO, Color("ff9a2a")))
				w.marks.append(fx.lob(w.position + Vector3(0, 1.3, 0), p, 0.85, "coal"))
				_lands(w, 0.85, func():
					fx.burst(p + Vector3(0, 0.3, 0), Color("ffb04a"), 12)
					w._sound("attack_ember", -5.0, 0.9)
					_struck(w, p, 1.55, 13.0)
					game.burn(p, 1.45, 4.0, 6.0 * w.might, "oil"))
			if t > 0.9: w._done(true)
		"whip":                                    # wet cloth, all along the line
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 1.5
				fx.ring(at + Vector3(0, 0.8, 0), Color("bfefff"), 2.0)
				fx.burst(at + Vector3(0, 0.8, 0), Color("9fdcf2"), 14)
				w._sound("attack_tide", -5.0, 1.2)
				_struck(w, at, 2.0, 18.0, 4.0)
			if t > 0.5: w._done(true)
		"line":                                    # the washing line runs out, and brings you back
			if once:
				w.count = 1
				var way: Vector3 = (w.aim - w.position).normalized()
				var far := _reach(w, way, 9.0)
				line = {"a": w, "b": w.position + way * far, "left": 0.35}
				w._sound("attack_scrap", -6.0, 1.5)
				var hit := _strip(w, way, far, 0.55, 9.0, 0.0)
				if hit:
					pull = {"who": hit[0], "by": w, "left": 0.6}
					line.b = hit[0]
					line.left = 0.6
					if hit[0] == game.hero: fx.number(game.hero.position + Vector3(0, 2.1, 0), "Hooked!", Color("bfefff"), 0.9)
			if t > 0.75: w._done(pull.is_empty())
		"claw":
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 1.5
				fx.ring(at + Vector3(0, 0.5, 0), Color("ffb08a"), 1.7)
				fx.puff(at, Color("d9c79a"), 0.26, 7)
				w._sound("attack_stone", -2.0, 0.7)
				w._shake(0.18)
				_struck(w, at, 1.6, 29.0, 6.0)
			if t > 0.8: w._done(true)
		"dish":                                    # three of them, and they are pleased to meet you
			if w.count < 3 and t > w.count * 0.22:
				w.count += 1
				w.body.strike = 0.6
				_serve(w, w.facing + [0.0, 0.8, -0.8][w.count - 1])
				w._sound("turn", -7.0, 1.4 + 0.15 * w.count)
			if t > 0.9: w._done(true)
		"coat":
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 1.0
				fx.ring(at + Vector3(0, 0.7, 0), Color("c8f58a"), 1.9)
				fx.burst(at + Vector3(0, 0.8, 0), POISON, 12)
				w._sound("attack_bloom", -5.0, 0.8)
				for who in _struck(w, at, 1.9, 15.0): poison(who)
			if t > 0.5: w._done(true)
		"vials":
			if once:
				w.count = 1
				var side: Vector3 = (w.aim - w.position).normalized().rotated(Vector3.UP, PI / 2)
				for k in 2:
					var p: Vector3 = game.world.settle(w.aim + side * [0.0, 2.3 * w.side][k], 0.2)[0]
					var time := 0.75 + 0.25 * k
					w.marks.append(fx.warn(p, 1.25, time, Vector3.ZERO, POISON))
					w.marks.append(fx.lob(w.position + Vector3(0, 1.3, 0), p, time, "flask"))
					_lands(w, time, func():
						fx.burst(p + Vector3(0, 0.3, 0), POISON, 10)
						w._sound("attack_tide", -8.0, 1.5)
						for who in _struck(w, p, 1.25, 8.0): poison(who)
						spill(p, 1.3, 4.0, w))
			if t > 0.9: w._done(true)
		"scarf":                                   # round he goes, with his wings on fire
			if once:
				w.count = 1
				fx.ring(w.position + Vector3(0, 0.9, 0), Color("ffc24a"), 2.7)
				for k in 9: fx.flame(w.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 9.0) * 2.1, 0.45, 1.3)
				w._sound("attack_ember", -5.0, 1.1)
				_struck(w, w.position, 2.6, 19.0, 4.0)
			if t < 0.4: w.facing += TAU * dt / 0.4
			if t > 0.6: w._done(true)
		"street":                                  # three lamps go on in a row. The first one out is the way through
			if once:
				w.count = 1
				var side: Vector3 = (w.aim - w.position).normalized().rotated(Vector3.UP, PI / 2) * w.side
				for k in 3:
					var p: Vector3 = game.world.settle(w.aim + side * 2.1 * (k - 1), 0.2)[0]
					var time := 0.85 + 0.45 * k
					w.marks.append(fx.warn(p, 1.7, time, Vector3.ZERO, Color("ffb03a")))
					w.marks.append(_glow(p, time))
					_lands(w, time, func():
						w.body.strike = 0.6
						fx.bolt(p)
						fx.ring(p + Vector3(0, 0.15, 0), Color("ffd27a"), 1.7)
						w._sound("attack_volt", -7.0, 0.9 + 0.12 * k)
						_struck(w, p, 1.7, 15.0))
			if t > 1.9: w._done(true)
		"mitt":
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 1.5
				fx.ring(at + Vector3(0, 0.9, 0), Color("ffc0ec"), 1.6)
				fx.burst(at + Vector3(0, 0.9, 0), Color("ff8ad8"), 10)
				w._sound("hit_normal", -3.0, 0.8)
				_struck(w, at, 1.5, 16.0, 8.0)
			if t > 0.45: w._done(true)
		"hats": _hats(w, t, dt)
		"bound":
			var u := clampf(t / 0.38, 0.0, 1.0)
			w.position = game.world.settle(w.from.lerp(w.aim, u), w.radius)[0]
			w.body.position.y = sin(u * PI) * 1.4
			w.body.strike = maxf(w.body.strike, 0.7)
			if u >= 1.0:
				w.body.position.y = 0.0
				for k in 3: fx.ring(w.aim + Vector3(0, 0.1 + 0.12 * k, 0), PASTEL[k * 2], 1.6 - 0.25 * k)
				w._sound("attack_tide", -6.0, 1.3)
				_struck(w, w.aim, 1.5, 17.0)
				w._done(true)
		"colours":                                 # one band of colour after the other, from its right to its left
			while w.count < 6 and t > w.count * 0.15:
				var way: Vector3 = _band((w.aim - w.position).normalized(), w.count)
				var far := _reach(w, way, 9.0)
				fx.beam(w.position + way * 0.6 + Vector3(0, 0.45, 0), w.position + way * far + Vector3(0, 0.45, 0), PASTEL[w.count], 1.1)
				_strip(w, way, far, 0.42, 13.0)
				w._sound("attack_tide", -10.0, 1.0 + 0.12 * w.count)
				w.count += 1
				w.body.strike = 0.5
			if t > 1.2: w._done(true)
		"hands":                                   # what they take hold of comes closer
			if once:
				w.count = 1
				var at: Vector3 = w.position + w.forward() * 1.8
				fx.ring(at + Vector3(0, 0.9, 0), Color("cbb8ff"), 1.8)
				fx.burst(at + Vector3(0, 0.8, 0), Color("efe6ff"), 10)
				w._sound("attack_stone", -3.0, 0.5)
				var hit := _struck(w, at, 1.75, 21.0, 0.0)
				if hit: pull = {"who": hit[0], "by": w, "left": 0.35}
				if game.hero in hit: slow = maxf(slow, 1.0)
			if t > 0.7: w._done(true)
		"stairs":                                  # its steps come down in a row, towards you and past you
			if once:
				w.count = 1
				var way: Vector3 = (w.aim - w.position).normalized()
				for k in 5:
					var p: Vector3 = w.position + way * (1.9 + 1.75 * k)
					var time := 0.55 + 0.24 * k
					w.marks.append(fx.warn(p, 1.15, time, Vector3.ZERO, Color("a98cf0")))
					w.marks.append(_step(p, time))
					_lands(w, time, func():
						fx.puff(p, Color("cfc6dc"), 0.28, 6)
						w._sound("attack_stone", -6.0, 0.7 + 0.06 * k)
						w._shake(0.08)
						_struck(w, p, 1.15, 17.0))
			if t > 1.9: w._done(true)
		"knock": _knock(w, prey, t)
		"legs":
			if w.count < 2 and t > w.count * 0.38:
				var at: Vector3 = w.position + w.forward() * (1.2 + 0.5 * w.count)
				w.count += 1
				w.body.strike = 1.0
				fx.ring(at + Vector3(0, 0.3, 0), Color("d8def0"), 1.2)
				w._sound("attack_scrap", -5.0, 0.8 + 0.15 * w.count)
				_struck(w, at, 1.15, 14.0)
			if t < 0.45: w.velocity = w.forward() * 1.9
			if t > 0.85: w._done(true)
			return t >= 0.45
		"photo":
			if once:
				w.count = 1
				_photo(w)
			if t > 0.7: w._done(true)
	return true

## What was thrown lands, unless its owner was stopped meanwhile.
func _lands(w, time: float, what: Callable) -> void:
	game.later(time, func(): if is_instance_valid(w) and not w.out and not w.state in ["faint", "stunned", "down", "calm", "home"]: what.call())

## Out of sight for a moment, and back. Called whenever the attack ends, whatever ended it.
func back(w) -> void:
	w.tricked = false
	w.absent = false
	w.body.visible = true
	for h in hats.duplicate(): if h.by == w: _drop(hats, h)

# ---- Ratola: three hats, one rat ----------------------------------------
func _hats(w, t: float, dt: float) -> void:
	if w.count == 0:
		w.count = 1
		w.tricked = true
		w.body.visible = false
		w.velocity = Vector3.ZERO
		if game.locked == w: game.locked = null
		game.fx.puff(w.position + Vector3(0, 0.4, 0), Color("ffd6f2"), 0.45, 10)
		w._sound("tile_steam", -5.0, 1.4)
		var turn := randf() * TAU
		for k in 3:
			var p: Vector3 = game.world.settle(w.prey().position + Vector3.FORWARD.rotated(Vector3.UP, turn + k * TAU / 3.0) * 3.4, w.radius)[0]
			var n := _hat()
			add_child(n)
			n.position = p
			hats.append({"node": n, "p": p, "by": w, "full": k == 0})
			game.fx.puff(p + Vector3(0, 0.2, 0), Color("ffd6f2"), 0.3, 6)
			if k == 0: w.position = p
	var last := HIDE - 0.95
	for h in hats:
		if h.by != w: continue
		var to: Vector3 = w.prey().position - h.p
		to.y = 0
		if t < last and t > 0.4 and to.length() > 1.4: h.p += to.normalized() * 1.3 * dt      # they come closer when nobody hits them
		if h.full: w.position = h.p
		h.node.position = h.p
		h.node.rotation.z = 0.16 * sin(t * 34.0) if h.full and fmod(t, 0.9) > 0.35 else 0.0      # it cannot keep quite still
		if w.count == 1 and t > last: w.marks.append(game.fx.warn(h.p, 1.6, 0.95, Vector3.ZERO, Color("ff6fd0")))
	if w.count == 1 and t > last: w.count = 2
	if t < HIDE: return
	for h in hats.filter(func(h): return h.by == w): _bang(w, h.p, 15.0)
	w._done(true)

func _bang(w, p: Vector3, damage: float) -> void:
	game.fx.bolt(p)
	game.fx.burst(p + Vector3(0, 0.5, 0), Color("ff8ad8"), 14)
	w._sound("attack_volt", -6.0, 1.2)
	_struck(w, p, 1.6, damage)

## Something hit w. how can still be changed.
func struck(w, how: Dictionary) -> void:
	if City.fights(w.base): city.struck(w, how)
	elif w.tricked and w.base == "ratola": found(w, how)

## You hit the right one.
func found(w, how: Dictionary) -> void:
	how.stagger = 2.4
	w.steady = 0.0
	game.fx.number(w.position + Vector3(0, 2.0, 0), "Found it!", Color("ffe27a"), 1.1)
	game.aura.gain(500)

# ---- Postigo: someone is at the door -------------------------------------
func _knock(w, prey, t: float) -> void:
	if w.count == 0:
		w.count = 1
		w.tricked = true
		w.absent = true
		w.body.visible = false
		w.velocity = Vector3.ZERO
		if game.locked == w: game.locked = null
		game.fx.puff(w.position + Vector3(0, 0.6, 0), Color("6a5a8a"), 0.5, 10)
		w._sound("attack_stone", -6.0, 0.5)
	if w.count < 4 and t > 0.55 * w.count:         # each one a little further round, the last right behind you
		var p: Vector3 = prey.position - _facing(prey).rotated(Vector3.UP, [2.0, 1.0, 0.0][w.count - 1] * w.side) * 2.0
		game.fx.number(p + Vector3(0, 1.5, 0), "knock", Color("cbb8ff"), 0.9 + 0.15 * w.count)
		w._sound("hit_resist", -2.0, 0.62)
		w.count += 1
		if w.count == 4:
			w.position = game.world.settle(p, w.radius)[0]
			w._face(prey.position, 99.0, 1.0)
			w.aim = prey.position
			w.marks.append(game.fx.warn(w.position + w.forward() * 1.5, 1.8, 0.75, Vector3.ZERO, Color("a98cf0")))
	elif w.count == 4 and t > 2.0:
		w.count = 5
		w.absent = false
		w.body.visible = true
		w.body.wind = 1.0
		game.fx.puff(w.position + Vector3(0, 0.4, 0), Color("6a5a8a"), 0.4, 8)
	elif w.count == 5 and t > 2.4:
		w.count = 6
		w.body.strike = 1.0
		var at: Vector3 = w.position + w.forward() * 1.5
		game.fx.ring(at + Vector3(0, 0.9, 0), Color("cbb8ff"), 1.9)
		w._sound("attack_stone", -2.0, 0.5)
		w._shake(0.14)
		if game.hero in _struck(w, at, 1.8, 23.0, 1.0): slow = maxf(slow, 0.8)
	elif t > 2.9: w._done(true)

static func _facing(who) -> Vector3: return Vector3(sin(who.facing), 0, cos(who.facing))

# ---- Fotocorvo: hold still -----------------------------------------------
func _photo(w) -> void:
	var from: Vector3 = w.position + Vector3(0, 1.4, 0) + w.forward() * 0.5
	game.fx.star(from, Color("fff6d8"), 1.1)
	for k in 5: game.fx.puff(w.position + w.forward().rotated(Vector3.UP, 0.25 * (k - 2)) * 3.0 + Vector3(0, 0.8, 0), Color("fff8e4"), 0.24, 3)
	w._sound("confirm", -2.0, 0.7)
	for who in game.targets(w):
		var d: Vector3 = who.position - w.position
		if absf(d.y) > 2.8: continue
		d.y = 0
		if d.length() > 7.6 or d.length() > 1.0 and w.forward().angle_to(d) > 0.54 or game.world.clear(from, who.position + Vector3(0, 1.0, 0)) < 1.0: continue
		if who != game.hero:
			w._bite(who, 12.0 * w.might, d.normalized() * 2.0)
			continue
		if who.safe > 0.0:                         # rolled out of the picture
			who.hurt(1.0, Vector3.ZERO)
			continue
		_expose(w)
		if _facing(who).dot(d.normalized()) > 0.25:      # your back is to it: it has no face to keep
			game.fx.number(who.position + Vector3(0, 2.1, 0), "You looked away", Color("d8def0"), 0.9)
			continue
		if who.shield <= 0.0 and w._bite(who, 8.0 * w.might, d.normalized() * 2.0):
			slow = 2.6
			game.fx.number(who.position + Vector3(0, 2.3, 0), "Caught on film!", Color("fff0a8"), 0.9)

## The picture comes out: you, without eyes, about to do what you did last.
func _expose(w) -> void:
	var h = game.hero
	if copying > 0.0: return
	if copy == null:
		copy = Person.new()
		add_child(copy)
		copy.weapon = "blade"
		var ink := Looks.shader("glow.gdshader", {"tint": Color("1d1830"), "power": 1.0})
		for m in copy.find_children("*", "MeshInstance3D", true, false):
			m.material_override = ink
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p: Vector3 = h.position
	copy.position = p
	copy.rotation.y = h.facing
	copy.visible = true
	copy.play("Idle", 0.0)
	copying = 2.0
	game.later(0.7, func():
		if copying <= 0.0: return
		var to: Vector3 = h.position - p
		if to.length() < 5.0: copy.rotation.y = atan2(to.x, to.z)
		var at := p + Vector3(sin(copy.rotation.y), 0, cos(copy.rotation.y)) * 0.9
		w.marks.append(game.fx.warn(at, 1.9, 0.75, Vector3.ZERO, Color("6a5a8a")))
		_lands(w, 0.75, func():
			copy.restart("Sword_Attack", 0.05, 1.2, 0.28)
			game.fx.ring(at + Vector3(0, 0.9, 0), Color("8a7ab8"), 1.9)
			w._sound("attack_neutral", -3.0, 0.6)
			_struck(w, at, 1.9, 16.0)))

# ---- the dish of the day --------------------------------------------------
func _serve(w, turn: float) -> void:
	var n := _mini()
	add_child(n)
	var p: Vector3 = w.position + Vector3(sin(turn), 0, cos(turn)) * 0.8
	n.position = p
	small.append({"node": n, "p": p, "facing": turn, "left": 5.0, "by": w})
	game.fx.puff(p, Color("fff3dc"), 0.16, 4)

func _run(m: Dictionary, dt: float) -> void:
	m.left -= dt
	if not is_instance_valid(m.by) or not m.by.fighting() or m.left <= 0.0: return _pop(m)
	var prey = m.by.prey()
	var d: Vector3 = prey.position - m.p
	d.y = 0
	m.facing = rotate_toward(m.facing, atan2(d.x, d.z), 3.4 * dt)
	m.p = game.world.settle(m.p + Vector3(sin(m.facing), 0, cos(m.facing)) * 5.0 * dt, 0.2)[0]
	m.node.position = m.p + Vector3(0, 0.08 * absf(sin(m.left * 17.0)), 0)
	m.node.rotation = Vector3(0, m.facing, 0.18 * sin(m.left * 17.0))
	if _swatted(m.p): return _pop(m)
	if d.length() < 0.7:
		m.by._bite(prey, 9.0 * m.by.might, d.normalized() * 2.0)
		_pop(m)

func _pop(m: Dictionary) -> void:
	game.fx.burst(m.p + Vector3(0, 0.2, 0), Color("ff7a52"), 7, 2.4, 0.06)
	game.sound("hit_normal", -10.0, 1.7)
	_drop(small, m)

func _drop(from: Array, e: Dictionary) -> void:
	e.node.queue_free()
	from.erase(e)

## Your swing or your spell is where this stands.
func _swatted(p: Vector3) -> bool:
	var h = game.hero
	var d: Vector3 = p - h.position
	d.y = 0
	if h.state == "swing" and h.timer >= h.swing.get("hit", 0.0) and h.timer <= h.swing.get("stop", 9.0) and d.length() < 2.2 + maxf(h.tool().reach, 0.0) and (d.length() < 0.5 or absf(h.forward().angle_to(d)) < 1.3): return true
	for s in game.shots: if not s.from_wild and Vector2(s.position.x - p.x, s.position.z - p.z).length() < 0.6 + s.size: return true
	return false

# ---- poison ---------------------------------------------------------------
func poison(who) -> void:
	if who == game.hero:
		if sick <= 0.0: game.fx.number(who.position + Vector3(0, 2.2, 0), "Poisoned!", POISON, 1.0)
		sick = 5.0
	elif who != game.partner and who.has_method("hurt"): ill[who] = [4.0, 3.0]

func spill(p: Vector3, size: float, time: float, by) -> void:
	pools.append({"p": p, "size": size, "left": time, "by": by})
	game.fx.puddle(p, time, size)

# ---- beside you -----------------------------------------------------------
## The partner q attacks: by its own idea, or with its special.
func help(q) -> void:
	if City.fights(q.species): return city.help(q)
	var fx = game.fx
	var hero = game.hero
	var target = q.target
	var power: float = q.might()
	var from: Vector3 = q.position + Vector3(0, 0.9, 0)
	match q.species:
		"tabuleira":
			if q.big:
				hero.heal(20.0 * q.punch())
				game.moves.hot = maxf(game.moves.hot, 8.0)
				fx.lob(from, hero.position + Vector3(0, 1.0, 0), 0.35, "coal")
				fx.number(hero.position + Vector3(0, 2.3, 0), "Your weapon burns!", Color("ffb04a"), 0.9)
				game.sound("tile_ignite", -4.0)
			else: _own_lob(q, "coal", "Ember", Color("ffb04a"), 10.0 * power)
		"varalti":
			if q.big:
				_wrap(target, 2.6 * q.punch())
				wet[target] = 7.0
				q._hit(target, 12.0, 2.4)
				game.sound("attack_tide", -5.0, 0.8)
			else:
				q._throw(12.0, 9.0, 0.15, 0.0)
				game.sound("attack_tide", -11.0, 1.2)
		"mordogosta":
			if q.big:
				var near: Array = game.wilds.filter(func(w): return w.alive() and (w == target or game.after_you(w)) and w.position.distance_to(target.position) < 8.0)
				near.sort_custom(func(a, b): return a.position.distance_to(target.position) < b.position.distance_to(target.position))
				for w in near.slice(0, 3):
					q._hit(w, 10.0, 2.4)
					for k in 3: _cling(w, k)
				game.sound("turn", -3.0, 1.5)
			else:
				q._throw(11.0, 9.0, 0.15, 0.0)
				game.sound("attack_scrap", -11.0, 1.4)
		"guaxinistro":
			if q.big:
				fx.ring(q.position + Vector3(0, 0.3, 0), POISON, 6.0)
				for k in 10: fx.puff(q.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 10.0) * 3.4, Color("c4f08a"), 0.4, 3)
				for w in game.wilds: if w.alive() and game.after_you(w) and w.position.distance_to(q.position) < 6.5 + w.radius:
					q._hit(w, 6.0, 0.4)
					ill[w] = [6.0, 6.0 * power * q.punch()]
				game.sound("attack_bloom", -4.0, 0.7)
			else: _own_lob(q, "flask", "Bloom", POISON, 9.0 * power)
		"acendelume":
			if q.big:
				var n := _lamp()
				add_child(n)
				n.position = game.world.settle(hero.position + hero.forward() * 0.9, 0.3)[0]
				lamps.append({"node": n, "p": n.position, "left": 9.0 * q.punch()})
				fx.ring(n.position + Vector3(0, 0.1, 0), Color("ffd27a"), LIT)
				game.sound("tile_ignite", -4.0, 1.3)
			else:
				fx.bolt(target.position)
				q._hit(target, 9.0, 0.0)
				game.sound("attack_volt", -11.0, 1.2)
		"ratola":
			if not q.big:
				q._throw(12.0, 9.0, 0.15, 0.0)
				game.sound("attack_volt", -12.0, 1.5)
				return
			var near = q._nearest(11.0, true)
			var luck := randi() % (3 if near else 2)
			fx.puff(from, Color("ffd6f2"), 0.4, 10)
			fx.number(q.position + Vector3(0, 2.0, 0), ["A rabbit's foot!", "A borrowed heart!", "Ta-da!"][luck], Color("ffc0ec"), 1.0)
			match luck:
				0: hero.shield = 8.0 * q.punch()
				1: hero.heal(35.0 * q.punch())
				2: for w in game.wilds: if w.alive() and (w == near or game.after_you(w)) and w.position.distance_to(near.position) < 2.6 + w.radius:
					fx.bolt(w.position)
					q._hit(w, 34.0, 1.5, true)
			game.sound("confirm", -3.0, 1.4)
		"raposiris":
			if q.big:
				hero.shield = 9.0 * q.punch()
				game.aura.gain(1500)
				for k in 6: fx.ring(hero.position + Vector3(0, 0.15 + 0.3 * k, 0), PASTEL[k], 1.5 - 0.08 * k)
				game.sound("heal", -3.0, 1.2)
			else:
				fx.beam(from, target.position + Vector3(0, target.middle(), 0), PASTEL[randi() % 6], 0.5)
				q._hit(target, 9.0, 0.0)
				game.sound("attack_tide", -11.0, 1.4)
		"postigo":
			if q.big:
				if edible(target):
					inside[target] = SWALLOW
					target.absent = true
					target.visible = false
					target._clear_marks()
					target._enter("stunned")
					target.cooldown = SWALLOW + 1.4
					if game.locked == target: game.locked = null
					fx.puff(target.position + Vector3(0, 0.6, 0), Color("6a5a8a"), 0.5, 12)
					fx.number(target.position + Vector3(0, 1.8, 0), "Gone!", Color("cbb8ff"), 1.1)
				else: q._hit(target, 34.0, 2.0, true)      # too big for the door, or somebody is waiting for it
				game.sound("attack_stone", -2.0, 0.5)
			else:
				var p: Vector3 = target.position
				_step(p, 0.4)
				game.later(0.4, func():
					fx.puff(p, Color("cfc6dc"), 0.2, 4)
					for w in game.wilds: if w.alive() and w.position.distance_to(p) < 1.1 + w.radius: q._strike(w, 10.0 * power, 0.0, "Stone", true))
				game.sound("attack_stone", -11.0, 0.9)
		"fotocorvo":
			if q.big:
				fx.star(from, Color("fff6d8"), 1.1)
				_frame(target, 3.4 * q.punch())
				q._hit(target, 9.0, 3.4)
				game.sound("confirm", -2.0, 0.7)
			else:
				fx.star(target.position + Vector3(0, target.middle(), 0), Color("fff0a8"), 0.7)
				q._hit(target, 9.0, 0.0)
				game.sound("hover", -8.0, 1.4)

func _own_lob(q, what: String, type: String, tint: Color, damage: float) -> void:
	var at: Vector3 = q.target.position
	game.fx.lob(q.position + Vector3(0, 0.9, 0), at, 0.45, what)
	game.sound("step_tall", -12.0, 1.2)
	game.later(0.45, func():
		game.fx.burst(at + Vector3(0, 0.3, 0), tint, 7)
		for w in game.wilds: if w.alive() and w.position.distance_to(at) < 1.2 + w.radius: q._strike(w, damage, 0.0, type, true))

## Postigo swallows only what nobody is counting on: no guardians, people, trainers' monsters or raiders.
func edible(w) -> bool: return w.get("absent") != null and w.lv > 0 and not w.soldier and w.trainer == null and w.band == "" and w.ghost_of == null and w.radius < 1.0

func _give_back(w) -> void:
	inside.erase(w)
	if not is_instance_valid(w): return
	w.absent = false
	w.visible = not w.out
	if w.out or w.state != "stunned": return
	var q = game.partner
	if w.position.distance_to(game.hero.position) > 12.0 and q.species == "postigo": w.position = game.world.settle(q.position + _facing(q) * 1.6, w.radius)[0]
	game.fx.puff(w.position + Vector3(0, 0.5, 0), Color("6a5a8a"), 0.45, 10)
	q._strike(w, 34.0 * q.might() * (1.4 if q.level("postigo") >= 5 else 1.0), 1.2, "Stone", false)

## What a hit of this type on w is multiplied by.
func soaked(w, type: String) -> float: return 1.5 if type == "Volt" and wet.has(w) else 1.0
func drag() -> float: return minf(0.5 if slow > 0.0 else 1.0, city.drag())

# ---- the loop -------------------------------------------------------------
func tick(dt: float) -> void:
	city.tick(dt)
	var h = game.hero
	slow = maxf(slow - dt, 0.0)
	if slow > 0.0 and fmod(slow, 0.3) < dt: game.fx.burst(h.position + Vector3(0, 0.3, 0), Color("d8def0"), 2, 1.0, 0.05)
	for p in pools.duplicate():
		p.left -= dt
		if p.left <= 0.0: pools.erase(p)
		elif sick < 4.4 and h.safe <= 0.0 and h.state != "down" and Vector2(p.p.x - h.position.x, p.p.z - h.position.z).length() < p.size: poison(h)
	if sick > 0.0:
		var was := sick
		sick = maxf(sick - dt, 0.0)
		if h.state == "down" or game.over: sick = 0.0
		elif ceilf(was) != ceilf(sick):                 # it never kills you by itself
			var bite := minf(3.0, h.hp - 1.0)
			if bite > 0.0:
				h.hp -= bite
				game.stats.hurt += bite
				game.fx.number(h.position + Vector3(0, 1.8, 0), str(ceili(bite)), POISON, 0.8)
				game.fx.burst(h.position + Vector3(0, 1.1, 0), POISON, 3, 1.4, 0.06)
	for w in ill.keys():
		if not is_instance_valid(w) or not w.alive():
			ill.erase(w)
			continue
		var was: float = ill[w][0]
		ill[w][0] = was - dt
		if ceilf(was) != ceilf(ill[w][0]):
			game.fx.burst(w.position + Vector3(0, w.middle(), 0), POISON, 4, 1.6, 0.08)
			w.hurt(ill[w][1], Vector3.ZERO, {"type": "Bloom", "stagger": 0.0, "own_idea": true})
		if ill.has(w) and ill[w][0] <= 0.0: ill.erase(w)
	for w in wet.keys():
		wet[w] -= dt
		if wet[w] <= 0.0 or not is_instance_valid(w) or not w.alive(): wet.erase(w)
	for w in inside.keys():
		inside[w] -= dt
		if inside[w] <= 0.0 or not is_instance_valid(w): _give_back(w)
	for m in small.duplicate(): _run(m, dt)
	for t in hats.duplicate():
		if not is_instance_valid(t.by) or not t.by.tricked: _drop(hats, t)
		elif not t.full and _swatted(t.p):              # the wrong one
			game.fx.number(t.p + Vector3(0, 1.4, 0), "Empty!", Color("ffc0ec"), 1.0)
			_bang(t.by, t.p, 9.0)
			_drop(hats, t)
	for l in lamps.duplicate():
		l.left -= dt
		l.node.scale = Vector3.ONE * clampf(l.left * 3.0, 0.01, 1.0)
		if l.left <= 0.0: _drop(lamps, l)
		elif l.p.distance_to(h.position) < LIT:
			h.stamina = minf(h.stamina + 26.0 * dt, 100.0)
			if fmod(l.left, 0.5) < dt: game.fx.burst(h.position + Vector3(0, 0.4, 0), Color("ffd27a"), 2, 1.4, 0.05)
	if copying > 0.0:
		copying -= dt
		copy.animate(dt)
		if copying <= 0.0:
			copy.visible = false
			game.fx.puff(copy.position + Vector3(0, 0.8, 0), Color("3a3252"), 0.4, 8)
	if pull:
		pull.left -= dt
		var who = pull.who
		if pull.left <= 0.0 or not is_instance_valid(pull.by) or not pull.by.fighting(): pull = {}
		else:
			var d: Vector3 = pull.by.position - who.position
			d.y = 0
			if d.length() > pull.by.radius + 1.0: who.position = game.world.settle(who.position + d.normalized() * minf(13.0 * dt, d.length() - 1.0), 0.32)[0]
	if line:
		line.left -= dt
		if line.left <= 0.0 or not is_instance_valid(line.a) or line.b is Object and not is_instance_valid(line.b): line = {}
		else: game.fx.rope(line.a.position + Vector3(0, 1.1, 0), (line.b if line.b is Vector3 else line.b.position) + Vector3(0, 0.8, 0), Color("f4f0e0"))

## Nothing of a fight is left lying about.
func clear() -> void:
	city.clear()
	ranks.clear()
	sick = 0.0
	slow = 0.0
	for w in inside.keys(): _give_back(w)
	for d in [ill, wet, pull, line]: d.clear()
	pools.clear()
	for a in [small, hats, lamps]: for e in a.duplicate(): _drop(a, e)
	copying = 0.0
	if copy: copy.visible = false

# ---- small models ---------------------------------------------------------
func _part(n: Node3D, mesh: Mesh, p: Vector3, tint: String, shade := Color(0.52, 0.46, 0.72)) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = p
	m.material_override = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": 1.3}) if shade == Color.WHITE else Looks.toon({"tint": Color(tint), "shade": shade}, false)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	return m

static func _tube(top: float, low: float, tall: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = low
	c.height = tall
	c.radial_segments = 20
	c.rings = 1
	return c

static func _ball(r: float, tall := 0.0) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = tall if tall > 0.0 else r * 2.0
	s.radial_segments = 14
	s.rings = 8
	return s

func _ball_of(r: float, tint: String) -> Node3D:
	var n := Node3D.new()
	_part(n, _ball(r), Vector3.ZERO, tint, Color.WHITE)
	return n

static func _block(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

func _hat() -> Node3D:
	var n := Node3D.new()
	_part(n, _tube(0.62, 0.62, 0.05), Vector3(0, 0.03, 0), "4b3f78")
	_part(n, _tube(0.46, 0.38, 0.85), Vector3(0, 0.46, 0), "4b3f78")
	_part(n, _tube(0.405, 0.395, 0.14), Vector3(0, 0.15, 0), "e0567c")
	_part(n, _tube(0.635, 0.635, 0.025), Vector3(0, 0.03, 0), "ffc94a")
	for k in 7: _part(n, _ball(0.05), Vector3.FORWARD.rotated(Vector3.UP, k * 2.4) * 0.41 + Vector3(0, 0.32 + 0.08 * k, 0), "ffc94a")
	_part(n, _tube(0.47, 0.47, 0.04), Vector3(0, 0.88, 0), "ffc94a")
	return n

func _mini() -> Node3D:
	var n := Node3D.new()
	var red := Color(0.70, 0.42, 0.56)
	for k in 4: _part(n, _ball(0.15 - 0.022 * k), Vector3(0, 0.16, 0.10 - 0.15 * k), "ff6a48", red)
	for s in [-1.0, 1.0]:
		_part(n, _ball(0.10, 0.15), Vector3(0.19 * s, 0.20, 0.30), "ff6a48", red)
		_part(n, _ball(0.045), Vector3(0.07 * s, 0.32, 0.18), "ffffff")
		_part(n, _ball(0.022), Vector3(0.07 * s, 0.325, 0.22), "1d1830")
		var bow := _part(n, _tube(0.0, 0.07, 0.10), Vector3(0.05 * s, 0.17, 0.25), "4b3f78")
		bow.rotation.z = PI / 2 * s
	return n

func _lamp() -> Node3D:
	var n := Node3D.new()
	_part(n, _tube(0.05, 0.07, 1.9), Vector3(0, 0.95, 0), "352c5a")
	_part(n, _tube(0.15, 0.22, 0.12), Vector3(0, 0.06, 0), "352c5a")
	_part(n, _ball(0.20), Vector3(0, 2.05, 0), "ffcf6a", Color.WHITE)
	_part(n, _tube(0.05, 0.27, 0.16), Vector3(0, 2.28, 0), "352c5a")
	var l := OmniLight3D.new()
	l.position.y = 2.0
	l.light_color = Color("ffcf7a")
	l.light_energy = 1.6
	l.omni_range = LIT + 1.0
	n.add_child(l)
	return n

## A lamp that is about to go on.
func _glow(p: Vector3, time: float) -> Dictionary:
	var n := Node3D.new()
	_part(n, _ball(0.16), Vector3.ZERO, "ffcf6a", Color.WHITE)
	return game.fx._keep(n, time, func(q, t):
		q.position = p + Vector3(0, 0.3 + 1.5 * t, 0)
		q.scale = Vector3.ONE * (0.4 + 1.1 * t))

## One of Postigo's steps on its way down.
func _step(p: Vector3, time: float) -> Dictionary:
	var n := Node3D.new()
	_part(n, _block(Vector3(1.15, 0.22, 0.52)), Vector3.ZERO, "b9aecb")
	_part(n, _block(Vector3(1.22, 0.06, 0.59)), Vector3(0, 0.13, 0), "6a5a8a")
	n.rotation.y = randf() * TAU
	return game.fx._keep(n, time + 0.25, func(q, t):
		var u: float = t * (time + 0.25) / time
		q.position = p + Vector3(0, 0.13 + 3.6 * maxf(1.0 - u * u, 0.0), 0)
		q.scale = Vector3.ONE * clampf(minf(u * 5.0, (1.25 - u) * 6.0), 0.01, 1.0))

## Wet washing over its head.
func _wrap(w, time: float) -> void:
	var n := Node3D.new()
	var size: float = w.radius + 0.35
	var tall: float = minf(w.height() * 0.8, 1.9)
	_part(n, _tube(size * 0.55, size * 1.1, tall), Vector3(0, tall * 0.5, 0), "eef6ff", Color(0.62, 0.70, 0.92))
	_part(n, _ball(size * 0.56), Vector3(0, tall, 0), "eef6ff", Color(0.62, 0.70, 0.92))
	for k in 2: _part(n, _tube(size * (0.72 + 0.25 * k), size * (0.80 + 0.25 * k), 0.08), Vector3(0, tall * (0.62 - 0.38 * k), 0), "7fb8e8", Color(0.50, 0.58, 0.86))
	game.fx._keep(n, time, func(q, t):
		if not is_instance_valid(w): return
		q.visible = w.state == "stunned"
		q.position = w.position
		q.rotation = Vector3(0.06 * sin(t * time * 13.0), 0, 0.06 * cos(t * time * 11.0))
		q.scale = Vector3.ONE * minf(t * time * 8.0 + 0.01, 1.0))

## One of the small lobsters, holding on to a foot.
func _cling(w, k: int) -> void:
	game.fx._keep(_mini(), 2.4, func(q, t):
		if not is_instance_valid(w): return
		var a := k * TAU / 3.0 + 0.3
		q.visible = w.state == "stunned"
		q.position = w.position + Vector3(sin(a), 0, cos(a)) * (w.radius + 0.22) + Vector3(0, 0.05 * absf(sin(t * 40.0 + k)), 0)
		q.rotation.y = a + PI)

## The white edge of a picture around it.
func _frame(w, time: float) -> void:
	var n := Node3D.new()
	var wide: float = w.radius + 0.55
	var tall: float = w.height() * 0.5 + 0.1
	for s in [-1.0, 1.0]:
		_part(n, _block(Vector3(0.12, tall * 2.0 + 0.12, 0.04)), Vector3(wide * s, 0, 0), "fff8e4", Color.WHITE)
		_part(n, _block(Vector3(wide * 2.0, 0.12 if s > 0.0 else 0.34, 0.04)), Vector3(0, tall * s, 0), "fff8e4", Color.WHITE)
	game.fx._keep(n, time, func(q, t):
		if not is_instance_valid(w): return
		q.visible = w.state == "stunned"
		q.position = w.position + Vector3(0, tall + 0.1, 0)
		q.rotation.y = game.yaw
		q.scale = Vector3.ONE * minf(t * time * 7.0 + 0.01, 1.0))
