extends Node3D
## How the grunts of the three factions fight: each has a blow for close by and one from afar. tricks.gd hands over to this for everyone in ALL and lends it its hands; city_tricks.gd lends rings and runs.
## The Ascendants hunt you, the Restorers fence you in with light, the Concord fights as a choir.

const ALL := ["asc_common", "asc_seer", "asc_brute", "res_common", "res_engineer", "res_elite", "ovigia", "con_common", "con_singer", "con_veiled"]
## Seconds between the mark on the ground and the blow.
const LEAD := {"rake": 0.60, "haul": 0.85, "stalks": 0.80, "gaze": 0.80, "gore": 1.00, "stomp": 0.95, "lance": 0.70, "pierce": 0.90, "pulse": 0.75, "doors": 0.50, "bash": 0.75, "halves": 0.95, "stab": 0.60, "scan": 0.90,
	"tome": 0.65, "sparks": 0.60, "chorus": 0.80, "hymn": 0.70, "eclipse": 1.15, "starfall": 0.50}
const NOISE := {"rake": "attack_scrap", "haul": "step_tall", "stalks": "hover", "gaze": "tile_ignite", "gore": "attack_stone", "stomp": "attack_stone", "lance": "attack_scrap", "pierce": "tile_volt", "pulse": "tile_volt", "doors": "confirm", "bash": "attack_scrap", "halves": "tile_volt",
	"stab": "attack_scrap", "scan": "hover", "tome": "turn", "sparks": "hover", "chorus": "confirm", "hymn": "confirm", "eclipse": "tile_volt", "starfall": "hover"}
const RED := Color("ff3a44")
const BLUE := Color("5cc8ff")
const GOLD := Color("ffd87a")
const HOLE := 1.9            # so near to the veiled one the eclipse does not reach
const HALO := 6.0

var game
var tricks
var spots := {}              # who: places it has picked

static func fights(kind: String) -> bool: return kind in ALL

func wind_up(w, far: float, way: Vector3) -> void:
	var at: Vector3 = w.position
	var side := way.rotated(Vector3.UP, PI / 2) * float(w.side)
	tricks.city.met.erase(w)
	match w.base:
		"asc_common":
			w.move = "rake" if far < 2.9 else "haul"
			if w.move == "rake": for k in 2: _mark(w, at + way * (1.2 + 0.7 * k) + side * [0.4, -0.4][k], 1.35, RED, 0.34 * k)
			else: _lane(w, way * _reach(w, way, minf(far + 1.5, 8.0)), 0.7, RED)
		"asc_seer":
			w.move = "stalks" if far < 2.8 else "gaze"
			if w.move == "stalks": _mark(w, at, 2.4, RED)
			else: for k in 4: _lane(w, _look(way, k) * 9.0, 0.45, RED, 0.20 * k)
		"asc_brute":
			w.move = "stomp" if far < 3.4 else "gore"
			if w.move == "stomp": _mark(w, at, 2.6, RED)
			else: _lane(w, way * _reach(w, way, 10.0), 0.95, RED)
		"res_common":
			w.move = "lance" if far < 3.0 else "pierce"
			if w.move == "lance": _mark(w, at + way * 1.1, 2.1, BLUE)
			else: _lane(w, way * _reach(w, way, 10.0), 0.55, BLUE)
		"res_engineer":
			w.move = "pulse" if far < 2.8 else "doors"
			if w.move == "pulse": _mark(w, at, 2.3, BLUE)
		"res_elite":
			w.move = "bash" if far < 2.8 else "halves"
			if w.move == "bash": _mark(w, at + way * 1.3, 1.7, BLUE)
			else: for k in 3: w.marks.append(game.fx.warn(at + _beside(way, k), 0.62, LEAD.halves + (0.55 if k == 2 else 0.0), way * 9.0, BLUE))
		"ovigia":
			w.move = "stab" if far < 2.4 else "scan"
			if w.move == "stab": _mark(w, at, 1.9, BLUE)
			else: _lane(w, way * _reach(w, way, 9.0), 0.40, BLUE)
		"con_common":
			w.move = "tome" if far < 2.8 else "sparks"
			if w.move == "tome": _mark(w, at + way * 1.2, 1.8, GOLD)
		"con_singer":
			w.move = "chorus" if far < 3.0 else "hymn"
			_mark(w, at, 2.5 if w.move == "chorus" else 1.0, GOLD)
		"con_veiled":
			w.move = "eclipse" if far < 4.5 else "starfall"
			if w.move == "eclipse":
				w.marks.append(game.fx.warn(at, HALO, LEAD.eclipse, Vector3.ZERO, GOLD, HOLE / HALO))
				game.fx.number(at + Vector3(0, 2.6, 0), "Come closer...", Color("fff0c0"), 1.2)
	w._sound(NOISE[w.move], -8.0, 0.8)

func _mark(w, p: Vector3, size: float, tint: Color, later := 0.0) -> void: w.marks.append(game.fx.warn(p, size, LEAD[w.move] + later, Vector3.ZERO, tint))
func _lane(w, along: Vector3, wide: float, tint: Color, later := 0.0) -> void: w.marks.append(game.fx.warn(w.position, wide, LEAD[w.move] + later, along, tint))
func _reach(w, way: Vector3, far: float) -> float: return tricks._reach(w, way, far)
## Where each of the seer's four eyes looks: from one side to the other. The second looks straight at you.
static func _look(way: Vector3, k: int) -> Vector3: return way.rotated(Vector3.UP, 0.30 * (k - 1))
## The two halves of the gate close beside you, then what is left in the middle.
static func _beside(way: Vector3, k: int) -> Vector3: return way.rotated(Vector3.UP, PI / 2) * [1.35, -1.35, 0.0][k]

func acting(w, dt: float) -> bool:
	var t: float = w.timer
	var once: bool = w.count == 0
	var fx = game.fx
	var at: Vector3 = w.position
	var ahead: Vector3 = w.forward()
	if once: w.count = 1
	match w.move:
		"rake":                                    # the beast's claw, left and right
			if w.count < 3 and t >= (w.count - 1) * 0.34:
				var p: Vector3 = at + ahead * (1.2 + 0.4 * (w.count - 1))
				w.count += 1
				w.body.strike = 1.0
				for k in 3: fx.swing(p + ahead * (0.25 * k) - ahead.rotated(Vector3.UP, PI / 2) + Vector3(0, 0.7 + 0.25 * k, 0), p + ahead * (0.25 * k) + ahead.rotated(Vector3.UP, PI / 2) + Vector3(0, 1.0 + 0.25 * k, 0), RED)
				fx.ring(p + Vector3(0, 0.8, 0), RED, 1.35)
				w._sound("attack_scrap", -5.0, 0.8 + 0.1 * w.count)
				tricks._struck(w, p, 1.4, 14.0)
			if t < 0.4: w.velocity = ahead * 2.2
			if t > 0.75: w._done(true)
			return t >= 0.4
		"haul":                                    # the arm goes first, and he follows it
			if once:
				spots[w] = at + tricks.city._way(w) * _reach(w, tricks.city._way(w), minf(w.from.distance_to(w.aim) + 1.5, 8.0))
				w._sound("attack_bloom", -4.0, 0.6)
			if tricks.city._run(w, t / 0.38, spots[w], 0.75, 18.0):
				fx.puff(w.position, Color("cfd2da"), 0.24, 5)
				w._done(true)
		"stalks":
			if once:
				for k in 4: fx.burst(at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 4.0) * 1.7 + Vector3(0, 1.0, 0), RED, 4)
				fx.ring(at + Vector3(0, 0.9, 0), RED, 2.4)
				w._sound("attack_scrap", -5.0, 1.3)
				tricks._struck(w, at, 2.4, 16.0, 7.0)
			if t < 0.35: w.facing += TAU * dt / 0.35
			if t > 0.55: w._done(true)
		"gaze":                                    # one eye after the other
			while w.count < 5 and t >= (w.count - 1) * 0.20:
				var way := _look(tricks.city._way(w), w.count - 1)
				var far := _reach(w, way, 9.0)
				w.count += 1
				w.body.strike = 0.6
				fx.beam(at + Vector3(0, 1.5, 0) + way * 0.4, at + way * far + Vector3(0, 0.3, 0), RED, 0.6)
				w._sound("attack_ember", -9.0, 1.2 + 0.1 * w.count)
				tricks._strip(w, way, far, 0.45, 13.0)
			if t > 1.0: w._done(true)
		"gore":                                    # head down. If it meets a wall, it hurts itself
			w.velocity = ahead * 12.5
			w.body.strike = maxf(w.body.strike, 0.6)
			tricks.city._once(w, func(p, r): return Vector2(p.x - w.position.x, p.z - w.position.z).length() < 0.95 + r, 24.0, ahead * 8.0)
			if w.touched and t > 0.08:
				w.velocity = -ahead * 3.0
				w._clear_marks()
				w.cooldown = 2.2
				w._enter("stunned")
				fx.number(at + Vector3(0, 2.6, 0), "Stunned!", Color("ffd45a"))
				w._sound("hit_super", -4.0, 0.6)
				w._shake(0.16)
			elif t > 0.78: w._done(true)
			return false
		"stomp":
			if once:
				fx.puff(at, Color("b8bcc8"), 0.34, 10)
				fx.ring(at + Vector3(0, 0.2, 0), RED, 2.6)
				w._sound("attack_stone", -1.0, 0.6)
				w._shake(0.2)
				tricks._struck(w, at, 2.6, 22.0, 6.0)
				tricks.city.ripple(w, 8.0, 12.0, RED)
			if t > 0.9: w._done(true)
		"lance":
			if once:
				fx.ring(at + ahead * 1.1 + Vector3(0, 0.9, 0), BLUE, 2.1)
				w._sound("attack_scrap", -5.0, 1.3)
				tricks._struck(w, at + ahead * 1.1, 2.1, 17.0, 4.0)
			if t > 0.45: w._done(true)
		"pierce":
			if once:
				var way: Vector3 = tricks.city._way(w)
				var far := _reach(w, way, 10.0)
				fx.beam(at + Vector3(0, 1.1, 0) + way * 0.6, at + Vector3(0, 0.9, 0) + way * far, BLUE, 1.0)
				w._sound("attack_volt", -5.0, 1.2)
				tricks._strip(w, way, far, 0.55, 20.0, 5.0)
			if t > 0.6: w._done(true)
		"pulse":                                   # off you go
			if once:
				for k in 3: fx.ring(at + Vector3(0, 0.3 + 0.5 * k, 0), BLUE, 2.3)
				w._sound("attack_volt", -5.0, 0.7)
				tricks._struck(w, at, 2.3, 12.0, 12.0)
			if t > 0.5: w._done(true)
		"doors":                                   # three doors of light shut, the last one where you were going
			if once:
				var side: Vector3 = tricks.city._way(w).rotated(Vector3.UP, PI / 2) * float(w.side)
				for k in 3:
					var p: Vector3 = game.world.settle(w.aim + side * [0.0, 2.2, -2.2][k], 0.2)[0]
					var time := 0.75 + 0.35 * k
					w.marks.append(fx.warn(p, 1.35, time, Vector3.ZERO, BLUE))
					tricks._lands(w, time, func():
						w.body.strike = 0.6
						fx.beam(p, p + Vector3(0, 3.2, 0), BLUE, 2.4)
						fx.ring(p + Vector3(0, 0.15, 0), Color("d8f6ff"), 1.35)
						w._sound("attack_volt", -8.0, 1.0 + 0.15 * k)
						tricks._struck(w, p, 1.35, 15.0))
			if t > 1.6: w._done(true)
		"bash":
			if once:
				fx.ring(at + ahead * 1.3 + Vector3(0, 1.0, 0), Color("d8f6ff"), 1.7)
				w._sound("hit_super", -5.0, 0.7)
				w._shake(0.14)
				tricks._struck(w, at + ahead * 1.3, 1.7, 23.0, 9.0)
			if t > 0.55: w._done(true)
		"halves":
			if once or w.count == 1 and t >= 0.55:
				var way: Vector3 = tricks.city._way(w)
				for k in [0, 1] if once else [2]:
					var a := at + _beside(way, k)
					fx.beam(a + Vector3(0, 0.9, 0), a + way * 9.0 + Vector3(0, 0.9, 0), BLUE, 1.5)
					tricks.city._strip(w, a, a + way * 9.0, 0.62, 18.0, way * 5.0)
				if not once: w.count = 2
				w.body.strike = 1.0
				w._sound("attack_volt", -4.0, 0.6 if once else 0.9)
			if t > 1.0: w._done(true)
		"stab":
			if once:
				fx.ring(at + Vector3(0, 0.3, 0), Color("d8f6ff"), 1.9)
				w._sound("attack_scrap", -5.0, 1.5)
				tricks._struck(w, at, 1.9, 14.0, 4.0)
			if t > 0.4: w._done(true)
		"scan":                                    # once, and once more where you went
			if once or w.count == 2 and t >= 0.70:
				w.count += 1
				var way: Vector3 = tricks.city._way(w)
				var far := _reach(w, way, 9.0)
				fx.beam(at + Vector3(0, 0.8, 0) + way * 0.5, at + Vector3(0, 0.6, 0) + way * far, BLUE, 0.7)
				w._sound("attack_volt", -7.0, 1.5)
				tricks._strip(w, way, far, 0.40, 14.0)
				if once:
					w.aim = w._ahead()
					way = tricks.city._way(w)
					w.marks.append(fx.warn(at, 0.40, 0.70, way * _reach(w, way, 9.0), BLUE))
			if w.count == 2: w._face(w.aim, 9.0, dt)
			if t > 1.1: w._done(true)
		"tome":                                    # it is a heavy book
			if once:
				fx.ring(at + ahead * 1.2 + Vector3(0, 0.4, 0), GOLD, 1.8)
				for k in 4: fx.star(at + ahead * 1.2 + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 4.0) + Vector3(0, 0.8, 0), GOLD, 0.5)
				w._sound("attack_stone", -6.0, 1.3)
				tricks._struck(w, at + ahead * 1.2, 1.8, 17.0, 4.0)
			if t > 0.5: w._done(true)
		"sparks":                                  # five stars from the open page, then four through the gaps
			if once or w.count == 1 and t >= 0.45:
				if not once: w.count = 2
				for k in 5 if once else 4: w._spit(0.26 * (k - (2.0 if once else 1.5)), 11.0, 12.0, GOLD, 0.17)
				w.body.strike = 0.8
				fx.star(at + ahead * 0.6 + Vector3(0, 1.2, 0), GOLD, 0.9)
				w._sound("attack_bloom", -8.0, 1.7)
			if t > 0.9: w._done(true)
		"chorus":                                  # so loud that your legs give way
			if once:
				for k in 3: fx.ring(at + Vector3(0, 0.4 + 0.5 * k, 0), Color("e6d2ff"), 2.5 - 0.3 * k)
				w._sound("attack_bloom", -4.0, 1.4)
				tricks._struck(w, at, 2.5, 13.0, 5.0, func(who): if who == game.hero: tricks.slow = maxf(tricks.slow, 1.2))
			if t > 0.6: w._done(true)
		"hymn":                                    # it hurts you, and heals her own
			if w.count < 3 and t >= (w.count - 1) * 0.75:
				w.count += 1
				w.body.strike = 1.0
				tricks.city.ripple(w, 9.0, 12.0, Color("e6d2ff"))
				w._sound("attack_bloom", -5.0, 1.1 + 0.12 * w.count)
				for o in game.wilds:
					if not o.alive() or not o.get("kind") or o.kind.get("side") != "con" or o.position.distance_to(at) > 10.0 or o.hp >= o.kind.hp: continue
					var more := roundf(minf(o.kind.hp * (0.05 if o.get("heart") == null else 0.012), o.kind.hp - o.hp))
					o.hp += more
					fx.number(o.position + Vector3(0, 2.0, 0), "+%d" % more, Color("a8f0b0"), 0.9)
			if t > 1.5: w._done(true)
		"eclipse":                                 # only beside the veiled one are you safe
			if once:
				for k in 12: fx.beam(at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 12.0) * HOLE + Vector3(0, 0.4, 0), at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 12.0) * HALO + Vector3(0, 0.4, 0), GOLD, 0.8)
				fx.ring(at + Vector3(0, 1.8, 0), Color("fff0c0"), HALO)
				w._sound("attack_volt", -3.0, 0.5)
				w._shake(0.16)
				tricks.city._once(w, func(p, r): var d := Vector2(p.x - at.x, p.z - at.z).length(); return d > HOLE and d < HALO + r, 21.0, Vector3.ZERO)
			if t > 0.9: w._done(true)
		"starfall":                                # a star of four points falls round you, then the one turned halfway
			if once:
				var way: Vector3 = tricks.city._way(w)
				for k in 9:
					var out := Vector3.ZERO if k == 0 else way.rotated(Vector3.UP, (k - 1) * PI / 2 + (PI / 4 if k > 4 else 0.0)) * 2.3
					var p: Vector3 = game.world.settle(w.aim + out, 0.2)[0]
					var time := 0.85 if k < 5 else 1.45
					w.marks.append(fx.warn(p, 1.05, time, Vector3.ZERO, GOLD))
					tricks._lands(w, time, func():
						fx.beam(p + Vector3(0, 5.0, 0), p, GOLD, 0.8)
						fx.star(p + Vector3(0, 0.5, 0), GOLD, 1.0)
						if k % 4 == 1: w._sound("attack_volt", -7.0, 1.4)
						tricks._struck(w, p, 1.05, 14.0))
			if t > 1.7: w._done(true)
	return true

func clear() -> void: spots.clear()
