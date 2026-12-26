extends Node3D
## How the seventeen monsters of the Act 2 cities, the first two of the game (Atrilebre, Lunaleia) and the two that lie (Matreira, Miragem) and the two omens (Unissono, Alvorada) fight, against you and beside you. tricks.gd hands over to this for everyone in ALL, and lends it its hands.
## The three Aberrations (Louvanoiva, Abutrono, Cabadalo) have one trick more, and each asks something else of you than to roll.

const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const TOWNS := {"City of flowers": ["sapatuba", "louvanoiva", "abeluz", "leossada", "hipojardim"], "Torn city": ["coruronda", "morcelata", "jacorte", "elefenda"],
	"Village under the castle": ["camaleobo", "abutrono", "medulustre"], "Village in the violet ice": ["morsorvete", "naufraguim", "cabadalo", "trilobo", "renaufragio"], "The first two": ["atrilebre", "lunaleia"], "The two that lie": ["matreira", "miragem"], "The two omens": ["unissono", "alvorada"]}
const ALL := ["sapatuba", "louvanoiva", "abeluz", "leossada", "hipojardim", "coruronda", "morcelata", "jacorte", "elefenda", "camaleobo", "abutrono", "medulustre", "morsorvete", "naufraguim", "cabadalo", "trilobo", "renaufragio", "atrilebre", "lunaleia", "matreira", "miragem", "unissono", "alvorada"]
const HELPERS := ["lunaleia", "alvorada", "sapatuba", "abeluz", "leossada", "hipojardim", "camaleobo", "morsorvete"]      # their special needs no enemy
## Seconds between the mark on the ground and the blow.
const LEAD := {"oompah": 0.75, "march": 0.60, "thorns": 0.65, "bouquet": 0.45, "vow": 0.55, "twirl": 0.70, "comb": 1.15, "pounce": 0.70, "roots": 0.90, "gate": 1.05, "breath": 0.50, "halberd": 0.85, "watch": 0.80, "clap": 0.65, "swoop": 0.75,
	"snap": 0.80, "pieces": 0.45, "stamp": 0.90, "trunk": 0.45, "tongue": 0.60, "juggle": 0.50, "peck": 0.70, "carpet": 0.85, "kneel": 1.30, "tentacles": 0.75, "ceiling": 0.45, "belly": 0.95, "scoops": 0.50, "sabre": 0.60, "hook": 0.70,
	"butt": 0.95, "toll": 0.80, "hush": 0.90, "bites": 0.65, "echo": 0.75, "hooves": 1.00, "aground": 1.00, "kick": 0.70, "zigzag": 0.75, "flop": 0.80, "spout": 0.45, "tide": 0.85, "choir": 0.80, "liars": 0.95, "nip": 0.60, "fade": 0.45, "falsemoon": 0.50, "embrace": 0.85, "applause": 0.45, "chord": 0.75, "gust": 0.75, "sunrise": 0.80, "noon": 1.25}
const NOISE := {"oompah": "step_tall", "march": "turn", "thorns": "attack_bloom", "bouquet": "step_tall", "vow": "hover", "twirl": "hover", "comb": "tile_volt", "pounce": "step_tall", "roots": "attack_bloom", "gate": "attack_stone", "breath": "tile_steam", "halberd": "attack_scrap", "watch": "tile_ignite", "clap": "attack_scrap", "swoop": "tile_steam",
	"snap": "attack_scrap", "pieces": "hover", "stamp": "attack_stone", "trunk": "hover", "tongue": "step_water", "juggle": "tile_ignite", "peck": "cancel", "carpet": "tile_ignite", "kneel": "confirm", "tentacles": "tile_ignite", "ceiling": "attack_scrap", "belly": "step_water", "scoops": "step_water", "sabre": "hover", "hook": "attack_scrap",
	"butt": "tile_volt", "toll": "tile_volt", "hush": "cancel", "bites": "step_water", "echo": "hover", "hooves": "attack_stone", "aground": "attack_tide", "kick": "step_tall", "zigzag": "tile_ignite", "flop": "step_water", "spout": "step_water", "tide": "attack_tide", "choir": "cancel", "liars": "step_tall", "nip": "step_tall", "fade": "hover", "falsemoon": "tile_volt", "embrace": "hover", "applause": "hover", "chord": "confirm", "gust": "hover", "sunrise": "tile_ignite", "noon": "tile_ignite"}
const TINT := {"sapatuba": Color("ff9a4a"), "abeluz": Color("ff8fc4"), "morcelata": Color("ffd45e"), "camaleobo": Color("ff9a3a"), "morsorvete": Color("cdb2f4"), "medulustre": Color("ffcf6a"), "renaufragio": Color("9fdcf2"), "atrilebre": Color("ff7a24"), "lunaleia": SEA, "unissono": GOLD, "alvorada": DAWN}
const VIOLET := Color("a98cf0")
const GOLD := Color("ffd870")
const DAWN := Color("ff9a8a")
const ICE := Color("8fd8f6")
const GHOST := Color("8ff0dc")
const SEA := Color("7fdcf2")
const FIRE := Color("ff9a2a")
const LEAF := Color("8fd05a")
const DAWNS := 0.15           # seconds between two rays of a sunrise
const REACH := 2.6           # how far Hipojardim's garden goes
const COURT := 7.5           # how far Abutrono's word carries

var game
var tricks                   # tricks.gd: strikes, poison, pulling
var met := {}                # monster: whom its attack has already met
var spots := {}              # monster: places it has picked
var waves: Array = []        # {node, p, r, far, by, damage, met}: rings of sound that run outwards
var snares: Array = []       # {p, size, left, next}: brambles that hold your feet
var gardens: Array = []      # {node, p, left}
var hush := {}               # {by, left}: do not move
var honey := 0.0             # seconds in which you heal
var beat := 0.0              # a second heart: you get up once
var crown := 0.0             # you wear the stolen crown
var crew := {}               # {left, next, power}: the drowned sailors
var wolf: Node3D             # a moment of Trilobo's that comes later
var lies: Array = []         # the two false Matreiras that run beside the real one

static func fights(kind: String) -> bool: return kind in ALL

# ---- against you --------------------------------------------------------
func wind_up(w, far: float, way: Vector3) -> void:
	var at: Vector3 = w.position
	var side: Vector3 = way.rotated(Vector3.UP, PI / 2) * w.side
	met.erase(w)
	match w.base:
		"sapatuba":
			w.move = "oompah" if far < 3.0 else "march"
			_mark(w, at + way * 1.3 if w.move == "oompah" else at, 1.9 if w.move == "oompah" else 1.0, FIRE)
		"louvanoiva":
			w.move = "thorns" if far < 3.0 else ("vow" if far < 8.0 and randf() < 0.45 else "bouquet")
			if w.move == "thorns": for k in 2: w.marks.append(game.fx.warn(at + way * 1.4 + side * [0.8, -0.8][k], 1.35, LEAD.thorns + 0.32 * k, Vector3.ZERO, LEAF))
			elif w.move == "vow": game.fx.number(at + Vector3(0, 2.4, 0), "Say yes", Color("fff0f4"), 1.1)
		"abeluz":
			w.move = "twirl" if far < 2.9 else "comb"
			if w.move == "twirl": _mark(w, at, 2.2, Color("ff8fc4"))
			else:                                  # seven cells of a comb, and one of them stays empty
				var turn := randf() * TAU
				var free := randi() % 6
				spots[w] = [w.aim]
				for k in 6: if k != free: spots[w].append(w.aim + Vector3.FORWARD.rotated(Vector3.UP, turn + k * TAU / 6.0) * 2.2)
				for p in spots[w]: _mark(w, p, 1.18, Color("ffc94a"))
		"leossada":
			w.move = "pounce" if far < 4.6 else "roots"
			if w.move == "pounce": _mark(w, w.aim, 1.6, Color("ff6a5a"))
			else: for k in 3: _lane_mark(w, at, way.rotated(Vector3.UP, 0.42 * (k - 1)) * 8.5, 0.75, LEAF)
		"hipojardim":
			w.move = "gate" if far < 3.2 else "breath"
			_mark(w, at + way * 1.6, 1.8, Color("ff4a2a"))
		"coruronda":
			w.move = "halberd" if far < 3.3 else "watch"
			if w.move == "halberd": _mark(w, at + way * 0.7, 2.5, Color("ff4a2a"))
			else: for k in 3: _lane_mark(w, at, way.rotated(Vector3.UP, 0.8 * (k - 1)) * 8.5, 0.5, Color("ffe27a"))
		"morcelata":
			w.move = "clap" if far < 2.8 else "swoop"
			if w.move == "clap": _mark(w, at + way * 1.2, 1.8, Color("ffe27a"))
			else:
				spots[w] = [at + way * tricks._reach(w, way, far + 3.0)]
				_lane_mark(w, at, spots[w][0] - at, 0.9, Color("ffe27a"))
		"jacorte":
			w.move = "snap" if far < 3.6 else "pieces"
			if w.move == "snap": _mark(w, at + way * 2.1, 1.6, VIOLET)
		"elefenda":
			w.move = "stamp" if far < 3.4 else "trunk"
			if w.move == "stamp": _mark(w, at + way * 0.9, 2.5, Color("ff4a2a"))
		"camaleobo":
			w.move = "tongue" if far < 4.8 else "juggle"
			if w.move == "tongue": _lane_mark(w, at, way * tricks._reach(w, way, 5.6), 0.5, Color("ff7a9a"))
		"abutrono":
			w.move = "peck" if far < 4.4 else ("kneel" if randf() < 0.5 else "carpet")
			if w.move == "peck": _mark(w, w.aim, 1.3, Color("ff4a2a"))
			elif w.move == "carpet": _lane_mark(w, at, way * tricks._reach(w, way, 9.0), 0.95, Color("e0344a"))
			else:
				_mark(w, at, COURT, Color("e0344a"))
				game.fx.number(at + Vector3(0, 2.6, 0), "KNEEL!", Color("ffc94a"), 1.6)
		"medulustre":
			w.move = "tentacles" if far < 3.0 else "ceiling"
			if w.move == "tentacles": _mark(w, at, 2.5, Color("ff8ad8"))
		"morsorvete":
			w.move = "belly" if far < 3.0 else "scoops"
			if w.move == "belly": _mark(w, at + way * 1.2, 2.1, ICE)
		"naufraguim":
			w.move = "sabre" if far < 3.1 else "hook"
			if w.move == "sabre": for k in 2: w.marks.append(game.fx.warn(at + way * (1.3 + 0.7 * k) + side * [0.5, -0.3][k], 1.3, LEAD.sabre + 0.34 * k, Vector3.ZERO, GHOST))
			else:                                  # it comes back from behind you
				spots[w] = [w.aim + way * 2.6]
				w.marks.append(game.fx.warn(spots[w][0], 0.7, LEAD.hook + 0.35, at - spots[w][0], GHOST))
		"cabadalo":
			w.move = "butt" if far < 2.8 and randf() < 0.65 else ("hush" if far < 9.0 and randf() < 0.45 else "toll")
			if w.move == "butt": _mark(w, at + way * 1.4, 1.65, Color("ffe27a"))
			elif w.move == "toll": _mark(w, at, 3.3, Color("ffe27a"))
			else: game.fx.number(at + Vector3(0, 2.6, 0), "Hush... be still", Color("cbb8ff"), 1.4)
		"trilobo":
			w.move = "bites" if far < 3.4 else "echo"
			if w.move == "bites": for k in 3: w.marks.append(game.fx.warn(at + way.rotated(Vector3.UP, [0.62, -0.62, 0.0][k] * w.side) * 1.9, 1.15, LEAD.bites + 0.30 * k, Vector3.ZERO, ICE))
			else:
				spots[w] = [at + way * tricks._reach(w, way, far + 2.0), at]
				_lane_mark(w, at, spots[w][0] - at, 0.8, ICE)
		"renaufragio":
			w.move = "hooves" if far < 4.2 else "aground"
			if w.move == "hooves": _mark(w, at + way * 1.9, 2.3, Color("ff4a2a"))
			else:
				spots[w] = [at + way * tricks._reach(w, way, maxf(far + 3.0, 9.0))]
				_lane_mark(w, at, spots[w][0] - at, 1.15, ICE)
		"atrilebre":
			w.move = "kick" if far < 2.6 else "zigzag"
			if w.move == "kick": _mark(w, at + way * 1.2, 1.5, Color("ff4a2a"))
			else:
				spots[w] = [at + way * tricks._reach(w, way, far + 2.5)]
				_lane_mark(w, at, spots[w][0] - at, 0.8, FIRE)
		"lunaleia":                                # what she does follows the water you see in her
			w.move = "flop" if far < 3.0 else ("tide" if randf() < (0.7 if w.body.tide() > 0.6 else 0.15) else "spout")
			if w.move != "spout": _mark(w, at, 2.4 if w.move == "flop" else 1.0, SEA)
		"unissono":
			w.move = "embrace" if far < 3.0 else ("chord" if randf() < 0.45 else "applause")
			if w.move == "embrace": _mark(w, at + way * 1.4, 1.9, GOLD)
			elif w.move == "chord": _mark(w, at, 1.0, GOLD)
		"alvorada":
			w.move = "gust" if far < 3.0 else ("noon" if far < 9.0 and randf() < 0.4 else "sunrise")
			if w.move == "gust": _mark(w, at, 2.6, DAWN)
			elif w.move == "noon":
				game.fx.number(at + Vector3(0, 2.6, 0), "Look away!", Color("ffe49a"), 1.4)
				game.fx.gather(func(): return w.position + Vector3(0, 1.3, 0), Color("fff0c0"), LEAD.noon)
			else:                                  # seven rays, one after the other, from one side of you to the other
				spots[w] = []
				for k in 7:
					spots[w].append(way.rotated(Vector3.UP, 0.27 * (k - 3) * w.side) * 9.0)
					w.marks.append(game.fx.warn(at, 0.62, LEAD.sunrise + DAWNS * k, spots[w][k], [Color("8a5ab0"), Color("f47c8e"), Color("ffaf80"), Color("ffd884"), Color("ffaf80"), Color("f47c8e"), Color("8a5ab0")][k]))
		"matreira":
			w.move = "choir" if far < 3.0 else "liars"
			if w.move == "choir": _mark(w, at, 2.5, FIRE)
			else:                                  # three of her run at you from three sides, and only the red lane is true
				var to: Vector3 = w.aim
				to.y = at.y
				spots[w] = []
				for k in 3:
					var a: Vector3 = game.world.settle(to + (at - to).rotated(Vector3.UP, [0.0, 2.1, -2.1][k]), 0.4)[0] if k > 0 else at
					var along := (to - a).normalized()
					spots[w].append([a, a + along * tricks._reach(w, along, a.distance_to(to) + 2.5)])
					w.marks.append(game.fx.warn(a, 0.8, LEAD.liars, spots[w][k][1] - a, Color("ff3a2a") if k == 0 else VIOLET))
		"miragem":
			w.move = "nip" if far < 2.8 else ("fade" if randf() < 0.5 else "falsemoon")
			if w.move == "nip": _mark(w, at + way * 1.3, 1.45, Color("ff4a2a"))
	w._sound(NOISE[w.move], -8.0, 0.75)

func _mark(w, p: Vector3, size: float, tint: Color) -> void: w.marks.append(game.fx.warn(p, size, LEAD[w.move], Vector3.ZERO, tint))
func _lane_mark(w, p: Vector3, along: Vector3, wide: float, tint: Color) -> void: w.marks.append(game.fx.warn(p, wide, LEAD[w.move], along, tint))

## Bites those in reach who were not bitten by this attack yet. Whoever rolls through is let go too.
func _once(w, near: Callable, damage: float, push: Vector3) -> Array:
	var list: Array = met.get_or_add(w, [])
	var hit := []
	for who in game.targets(w):
		if who in list or absf(who.position.y - w.position.y) > 2.8 or not near.call(who.position, 0.15 if who == game.hero else who.radius): continue
		list.append(who)
		if w._bite(who, damage * w.might, push): hit.append(who)
	return hit

static func _along(p: Vector3, a: Vector3, b: Vector3) -> float:      # how far p is from the line, on the ground
	return Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(a.x, a.z), Vector2(b.x, b.z)).distance_to(Vector2(p.x, p.z))

func _strip(w, a: Vector3, b: Vector3, wide: float, damage: float, push: Vector3) -> Array:
	met.erase(w)
	return _once(w, func(p, r): return _along(p, a, b) < wide + r, damage, push)

## It runs from `from` to `to` and takes along whoever stands in the way. Returns whether it has arrived.
func _run(w, u: float, to: Vector3, wide: float, damage: float, push := 5.0) -> bool:
	var was: Vector3 = w.position
	w.position = game.world.settle(w.from.lerp(to, clampf(u, 0.0, 1.0)), w.radius)[0]
	w.body.strike = maxf(w.body.strike, 0.6)
	var way: Vector3 = (to - w.from).normalized()
	_once(w, func(p, r): return _along(p, was, w.position + way * 0.4) < wide + r, damage, way * push)
	return u >= 1.0

func _way(w) -> Vector3:
	var d: Vector3 = w.aim - w.position
	d.y = 0
	return d.normalized() if d.length() > 0.05 else w.forward()

## One step of the attack w is making. Returns whether it stands still.
func acting(w, dt: float) -> bool:
	var prey = w.prey()
	var t: float = w.timer
	var once: bool = w.count == 0
	var fx = game.fx
	if once: w.count = 1
	match w.move:
		"oompah":                                  # the flower blows
			if once:
				var at: Vector3 = w.position + w.forward() * 1.3
				for k in 3: fx.ring(at + Vector3(0, 0.4 + 0.4 * k, 0), Color("ffc07a"), 1.9 - 0.3 * k)
				fx.burst(at + Vector3(0, 0.8, 0), Color("ff9a4a"), 14, 5.0)
				w._sound("attack_bloom", -3.0, 0.5)
				tricks._struck(w, at, 1.9, 17.0, 8.0)
			if t > 0.6: w._done(true)
		"march":                                   # two notes that run along the ground. Roll through them
			if w.count < 3 and t >= (w.count - 1) * 0.8:
				w.count += 1
				w.body.strike = 1.0
				ripple(w, 9.0, 13.0, Color("ffb04a"))
				w._sound("attack_bloom", -4.0, 0.45 + 0.1 * w.count)
			if t > 1.5: w._done(true)
		"thorns":                                  # left, right
			if w.count < 3 and t >= (w.count - 1) * 0.32:
				var at: Vector3 = w.position + w.forward() * 1.4 + w.forward().rotated(Vector3.UP, PI / 2) * w.side * [0.8, -0.8][w.count - 1]
				w.count += 1
				w.body.strike = 1.0
				fx.thorns(at, 1.1)
				w._sound("attack_scrap", -4.0, 1.5)
				tricks._struck(w, at, 1.35, 14.0)
			if t > 0.85: w._done(true)
		"bouquet":                                 # whoever catches it stays
			if once:
				var p: Vector3 = w.aim
				w.marks.append(fx.warn(p, 1.7, 0.9, Vector3.ZERO, LEAF))
				w.marks.append(_toss(_posy(), w.position + Vector3(0, 1.3, 0), p, 0.9))
				tricks._lands(w, 0.9, func():
					fx.burst(p + Vector3(0, 0.3, 0), Color("ff8fa4"), 14)
					w._sound("attack_bloom", -4.0, 0.8)
					tricks._struck(w, p, 1.7, 14.0, 0.5)
					snares.append({"p": p, "size": 1.7, "left": 3.5, "next": 0.0}))
			if t > 1.0: w._done(true)
		"vow": _vow(w, prey, t)
		"twirl":
			if once or w.count == 1 and t > 0.38:
				w.count += 0 if once else 1
				w.body.strike = 1.0
				met.erase(w)
				for k in 6: fx.star(w.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 6.0 + t) * 1.7 + Vector3(0, 0.9, 0), Color("ff9ad0") if k % 2 else Color("ffe27a"), 0.5)
				fx.ring(w.position + Vector3(0, 0.8, 0), Color("ffb6de"), 2.2)
				w._sound("attack_bloom", -6.0, 1.6)
				tricks._struck(w, w.position, 2.2, 11.0, 2.5)
			if t < 0.6: w.facing += TAU * dt / 0.3
			if t > 0.75: w._done(true)
		"comb":
			if once:
				for p in spots[w]:
					fx.ring(p + Vector3(0, 0.1, 0), Color("ffd45e"), 1.18)
					fx.burst(p + Vector3(0, 0.3, 0), Color("ffc94a"), 6, 4.0)
				w._sound("attack_volt", -5.0, 1.5)
				_once(w, func(p, r): return spots[w].any(func(c): return Vector2(c.x - p.x, c.z - p.z).length() < 1.18 + r * 0.5), 19.0, Vector3.ZERO)
			if t > 0.6: w._done(true)
		"pounce":
			var u := clampf(t / 0.36, 0.0, 1.0)
			w.position = game.world.settle(w.from.lerp(w.aim, u), w.radius)[0]
			w.body.position.y = sin(u * PI) * 1.6
			w.body.strike = maxf(w.body.strike, 0.7)
			if u >= 1.0:
				w.body.position.y = 0.0
				fx.ring(w.aim + Vector3(0, 0.1, 0), Color("ff7a5a"), 1.7)
				fx.burst(w.aim + Vector3(0, 0.5, 0), Color("ff5a4a"), 14)
				w._sound("attack_bloom", -3.0, 0.6)
				w._shake(0.12)
				tricks._struck(w, w.aim, 1.6, 20.0, 4.0)
				w._done(true)
		"roots":                                   # its roots run ahead of it
			while w.count < 7 and t >= (w.count - 1) * 0.09:
				var far: float = 1.4 * w.count
				for k in 3:
					var p: Vector3 = w.position + _way(w).rotated(Vector3.UP, 0.42 * (k - 1)) * far
					fx.thorns(p, 0.6)
					_once(w, func(q, r): return Vector2(q.x - p.x, q.z - p.z).length() < 0.95 + r, 17.0, _way(w) * 2.0)
				w._sound("attack_bloom", -8.0, 0.7 + 0.08 * w.count)
				w.count += 1
			if t > 0.95: w._done(true)
		"gate":                                    # the gate falls
			if once:
				var at: Vector3 = w.position + w.forward() * 1.6
				fx.ring(at + Vector3(0, 0.3, 0), Color("ffb0a0"), 1.9)
				fx.puff(at, Color("d9c79a"), 0.3, 8)
				fx.burst(at + Vector3(0, 0.5, 0), Color("ff8fa4"), 10)
				w._sound("attack_stone", -1.0, 0.55)
				w._shake(0.22)
				tricks._struck(w, at, 1.8, 28.0, 5.0)
			if t > 0.85: w._done(true)
		"breath": return _breath(w, t, dt)
		"halberd":
			if once:
				var at: Vector3 = w.position + w.forward() * 0.7
				fx.ring(at + Vector3(0, 0.8, 0), Color("ffe6a0"), 2.5)
				fx.ring(at + Vector3(0, 1.0, 0), Color("d8def0"), 2.2)
				w._sound("attack_scrap", -3.0, 0.7)
				tricks._struck(w, at, 2.5, 21.0, 5.0)
			if t < 0.3: w.facing += TAU * dt / 0.3
			if t > 0.65: w._done(true)
		"watch":                                   # its lantern goes round, from one side to the other
			if once:
				spots[w] = [_way(w)]
				w.marks.append(fx._keep(_shine(8.5), 1.4, func(n, u):
					n.position = w.position + Vector3(0, 0.75, 0)
					n.rotation.y = w.facing))
				w._sound("tile_volt", -4.0, 0.8)
			var u := clampf(t / 1.4, 0.0, 1.0)
			var way: Vector3 = spots[w][0].rotated(Vector3.UP, lerpf(-0.95, 0.95, u) * w.side)
			w.facing = atan2(way.x, way.z)
			w.body.strike = 0.4
			_once(w, func(p, r): return _along(p, w.position + way * 0.7, w.position + way * 8.5) < 0.28 + r, 19.0, way * 2.0)
			if u >= 1.0: w._done(true)
		"clap":
			if once:
				var at: Vector3 = w.position + w.forward() * 1.2
				fx.ring(at + Vector3(0, 0.9, 0), Color("ffe27a"), 1.8)
				fx.burst(at + Vector3(0, 0.9, 0), Color("ffd45e"), 14, 5.0)
				w._sound("attack_scrap", -2.0, 1.2)
				tricks._struck(w, at, 1.8, 18.0, 6.0)
			if t > 0.5: w._done(true)
		"swoop":                                   # there, and back again
			if w.count == 1:
				if _run(w, t / 0.5, spots[w][0], 0.9, 15.0):
					w.count = 2
					met.erase(w)
					var way: Vector3 = prey.position - w.position
					way.y = 0
					var far: float = way.length() + 3.0
					way = way.normalized()
					w.from = w.position
					spots[w] = [w.position + way * tricks._reach(w, way, far)]
					w.marks.append(fx.warn(w.position, 0.9, 0.65, spots[w][0] - w.position, Color("ffe27a")))
			elif t < 1.15: w._face(spots[w][0], 9.0, dt)
			elif _run(w, (t - 1.15) / 0.5, spots[w][0], 0.9, 15.0): w._done(true)
			if fmod(t, 0.06) < dt: fx.burst(w.position + Vector3(0, 0.6, 0), Color("ffb04a"), 2, 1.5, 0.09)
			w._sound("tile_steam", -12.0, 1.5) if once else null
		"snap":
			if once:
				var at: Vector3 = w.position + w.forward() * 2.1
				fx.ring(at + Vector3(0, 0.5, 0), VIOLET, 1.7)
				fx.burst(at + Vector3(0, 0.5, 0), Color("e8dcff"), 12)
				w._sound("attack_scrap", -1.0, 0.6)
				w._shake(0.14)
				tricks._struck(w, at, 1.6, 24.0, 4.0)
			if t > 0.7: w._done(true)
		"pieces":                                  # it bites where you are, five times. Do not stay
			if w.count < 6 and t >= (w.count - 1) * 0.42:
				w.count += 1
				w.body.strike = 0.5
				var p: Vector3 = game.world.settle(prey.position + prey.velocity * 0.15, 0.2)[0]
				w.marks.append(fx.warn(p, 1.15, 0.62, Vector3.ZERO, VIOLET))
				w.marks.append(_tear(p + Vector3(0, 0.06, 0), 0.9, 0.9, Vector3.UP))
				tricks._lands(w, 0.62, func():
					_jaws(p)
					w._sound("attack_scrap", -5.0, 1.0)
					tricks._struck(w, p, 1.15, 13.0, 1.5))
			if t > 2.6: w._done(true)
		"stamp":
			if once:
				var at: Vector3 = w.position + w.forward() * 0.9
				fx.ring(at + Vector3(0, 0.15, 0), Color("e2d8c4"), 2.6)
				fx.puff(at, Color("d9c79a"), 0.42, 10)
				w._sound("attack_stone", -1.0, 0.5)
				w._shake(0.26)
				tricks._struck(w, at, 2.5, 24.0, 5.0)
			if t > 0.8: w._done(true)
		"trunk":                                   # the sky opens beside you, three times
			if w.count < 4 and t >= (w.count - 1) * 0.62:
				var way: Vector3 = _way(w).rotated(Vector3.UP, w.side * [PI / 2, -PI / 2, PI][w.count - 1])
				w.count += 1
				w.body.strike = 0.6
				var a: Vector3 = prey.position - way * 2.8
				var b := a + way * 6.4
				w.marks.append(fx.warn(a, 0.7, 0.72, b - a, VIOLET))
				w.marks.append(_tear(a + Vector3(0, 0.9, 0), 1.15, 0.85, way))
				tricks._lands(w, 0.72, func():
					_arm(a + Vector3(0, 0.8, 0), way, 6.0)
					w._sound("attack_scrap", -3.0, 0.6)
					_strip(w, a, b, 0.7, 15.0, way * 5.0))
			if t > 2.3: w._done(true)
		"tongue":
			if once:
				var way := _way(w)
				var b: Vector3 = w.position + way * tricks._reach(w, way, 5.6)
				_reach_out(w.position + way * 0.4 + Vector3(0, 0.95, 0), b + Vector3(0, 0.7, 0), 0.09, 0.17, "ff7a9a")
				fx.burst(b + Vector3(0, 0.7, 0), Color("ff9ab4"), 8)
				w._sound("step_water", -1.0, 1.6)
				_strip(w, w.position, b, 0.5, 15.0, -way * 5.0)      # you come along
			if t > 0.45: w._done(true)
		"juggle":                                  # three burning crowns, and then he wants them back
			if once:
				var side: Vector3 = _way(w).rotated(Vector3.UP, PI / 2)
				for k in 3:
					var p: Vector3 = game.world.settle(w.aim + side * 2.3 * (k - 1), 0.2)[0]
					var time := 0.75 + 0.16 * k
					w.marks.append(fx.warn(p, 1.15, time, Vector3.ZERO, FIRE))
					w.marks.append(_toss(_crown(), w.position + Vector3(0, 1.5, 0), p, time))
					tricks._lands(w, time, func():
						var home: Vector3 = w.position
						fx.burst(p + Vector3(0, 0.3, 0), Color("ffb04a"), 9)
						fx.flame(p, 0.75, 1.0)
						w._sound("attack_ember", -8.0, 1.0 + 0.15 * k)
						tricks._struck(w, p, 1.15, 11.0, 1.0)
						w.marks.append(fx.warn(p, 0.6, 0.7, home - p, FIRE))
						tricks._lands(w, 0.7, func():
							w.marks.append(_toss(_crown(), p + Vector3(0, 0.6, 0), home + Vector3(0, 1.2, 0), 0.3, 0.0))
							fx.beam(p + Vector3(0, 0.6, 0), home + Vector3(0, 0.9, 0), FIRE, 0.4)
							w.body.strike = 0.4
							w._sound("attack_ember", -8.0, 1.5)
							_strip(w, p, home, 0.6, 11.0, (home - p).normalized() * 2.0)))
			if t > 1.95: w._done(true)
		"peck":                                    # the neck is much too long
			if once or w.count == 2 and t > 0.62:
				w.count += 1
				w.body.strike = 1.0
				var p: Vector3 = w.aim if once else spots[w][0]
				_reach_out(w.position + Vector3(0, 1.7, 0), p + Vector3(0, 0.25, 0), 0.17, 0.12, "e8a0a0")
				fx.ring(p + Vector3(0, 0.15, 0), Color("ffb08a"), 1.35)
				fx.puff(p, Color("d9c79a"), 0.2, 5)
				w._sound("attack_stone", -4.0, 1.2)
				tricks._struck(w, p, 1.3, 16.0, 2.0)
				if once:
					spots[w] = [prey.position]
					w.aim = prey.position
					w.marks.append(fx.warn(prey.position, 1.3, 0.62, Vector3.ZERO, Color("ff4a2a")))
			if t < 0.5: w._face(w.aim, 7.0, dt)
			if t > 1.0: w._done(true)
		"carpet":                                  # rolled out for you, and it burns
			if once:
				var way := _way(w)
				var far: float = tricks._reach(w, way, 9.0)
				fx.beam(w.position + way * 0.6 + Vector3(0, 0.1, 0), w.position + way * far + Vector3(0, 0.1, 0), Color("e0344a"), 2.4)
				w._sound("attack_ember", -2.0, 0.7)
				_strip(w, w.position + way * 0.6, w.position + way * far, 0.95, 17.0, way * 3.0)
				for k in int(far / 1.5): game.burn(w.position + way * (1.4 + 1.5 * k), 0.75, 2.6, 6.0 * w.might)
			if t > 0.8: w._done(true)
		"kneel":                                   # the fire goes over the heads of those who do
			if once:
				for k in 3: fx.ring(w.position + Vector3(0, 1.3 + 0.12 * k, 0), Color("ffb04a") if k % 2 else Color("ff5a3a"), COURT)
				w._sound("attack_ember", -1.0, 0.5)
				w._shake(0.18)
				if game.hero in game.targets(w) and game.hero.crouched and game.hero.position.distance_to(w.position) < COURT:
					met[w] = [game.hero]
					fx.number(game.hero.position + Vector3(0, 1.8, 0), "You knelt", Color("ffe27a"), 1.0)
				_once(w, func(p, r): return Vector2(p.x - w.position.x, p.z - w.position.z).length() < COURT + r * 0.5, 23.0, Vector3.ZERO)
			if t > 0.9: w._done(true)
		"tentacles":
			if once:
				for k in 8: fx.flame(w.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0) * 2.0, 0.5, 0.9)
				fx.ring(w.position + Vector3(0, 0.6, 0), Color("ffb0e0"), 2.5)
				w._sound("attack_ember", -4.0, 1.3)
				tricks._struck(w, w.position, 2.5, 19.0, 4.0)
			if t < 0.4: w.facing += TAU * dt / 0.4
			if t > 0.65: w._done(true)
		"ceiling": _ceiling(w, prey, t, dt)
		"belly":
			if once:
				var at: Vector3 = w.position + w.forward() * 1.2
				fx.ice(at, 2.0, 9)
				fx.ring(at + Vector3(0, 0.15, 0), ICE, 2.2)
				w._sound("attack_tide", -1.0, 0.5)
				w._shake(0.22)
				tricks._struck(w, at, 2.1, 23.0, 6.0)
			if t > 0.8: w._done(true)
		"scoops":                                  # strawberry, mint, violet. All of it slippery
			if once:
				var side: Vector3 = _way(w).rotated(Vector3.UP, PI / 2) * w.side
				for k in 3:
					var p: Vector3 = game.world.settle(w.aim + side * [0.0, 2.2, -2.2][k], 0.2)[0]
					var time := 0.75 + 0.22 * k
					w.marks.append(fx.warn(p, 1.3, time, Vector3.ZERO, ICE))
					w.marks.append(_toss(_scoop(["ff9fb4", "a9e6b4", "cdb2f4"][k]), w.position + Vector3(0, 1.2, 0), p, time))
					tricks._lands(w, time, func():
						w._sound("attack_tide", -7.0, 1.3)
						tricks._struck(w, p, 1.3, 11.0, 1.0)
						slippery(p, 1.5, 4.5))
			if t > 1.3: w._done(true)
		"sabre":
			if w.count < 3 and t >= (w.count - 1) * 0.34:
				var at: Vector3 = w.position + w.forward() * (1.3 + 0.7 * (w.count - 1)) + w.forward().rotated(Vector3.UP, PI / 2) * w.side * [0.5, -0.3][w.count - 1]
				w.count += 1
				w.body.strike = 1.0
				fx.ring(at + Vector3(0, 0.9, 0), GHOST, 1.35)
				w._sound("attack_neutral", -3.0, 1.4)
				tricks._struck(w, at, 1.3, 14.0)
			if t < 0.4: w.velocity = w.forward() * 1.2
			if t > 0.85: w._done(true)
			return t >= 0.4
		"hook":                                    # nobody holds it. It comes back by itself
			if once:
				var a: Vector3 = spots[w][0]
				w.marks.append(_toss(_claw(), w.position + Vector3(0, 1.6, 0), a + Vector3(0, 0.6, 0), 0.35))
				w._sound("attack_scrap", -6.0, 1.6)
				tricks._lands(w, 0.35, func():
					w.marks.append(_toss(_claw(), a + Vector3(0, 0.6, 0), w.position + Vector3(0, 0.9, 0), 0.32, 0.0))
					fx.beam(a + Vector3(0, 0.6, 0), w.position + Vector3(0, 0.8, 0), GHOST, 0.3)
					w._sound("attack_scrap", -3.0, 0.9)
					var hit := _strip(w, a, w.position, 0.7, 15.0, Vector3.ZERO)
					if hit: tricks.pull = {"who": hit[0], "by": w, "left": 0.45})
			if t > 1.0: w._done(true)
		"butt":
			if once:
				var at: Vector3 = w.position + w.forward() * 1.4
				for k in 2: fx.ring(at + Vector3(0, 0.8 + 0.4 * k, 0), Color("ffe27a"), 1.7 + 0.5 * k)
				w._sound("attack_volt", -1.0, 0.4)
				w._shake(0.2)
				tricks._struck(w, at, 1.65, 24.0, 7.0, func(who): if who == game.hero: tricks.slow = maxf(tricks.slow, 1.2))
			if t > 0.75: w._done(true)
		"toll":                                    # first near the bell, then away from it
			if once:
				fx.ring(w.position + Vector3(0, 0.3, 0), Color("ffe27a"), 3.3)
				w._sound("attack_volt", -2.0, 0.45)
				tricks._struck(w, w.position, 3.3, 18.0)
				w.marks.append(fx.warn(w.position, 7.5, 0.95, Vector3.ZERO, VIOLET, 3.3 / 7.5))
			if w.count == 1 and t > 0.95:
				w.count = 2
				w.body.strike = 1.0
				for k in 3: fx.ring(w.position + Vector3(0, 0.3, 0), VIOLET, 4.3 + 1.6 * k)
				w._sound("attack_volt", -2.0, 0.35)
				w._shake(0.14)
				_once(w, func(p, r):
					var d := Vector2(p.x - w.position.x, p.z - w.position.z).length()
					return d > 3.3 and d < 7.5 + r, 18.0, Vector3.ZERO)
			if t > 1.6: w._done(true)
		"hush":                                    # when the bell stops, whoever moves is heard
			if once:
				hush = {"by": w, "left": 1.7}
				w._sound("cancel", -2.0, 0.4)
			w.body.wind = 1.0
			if t > 2.0: w._done(true)
		"bites":                                   # one head after the other
			if w.count < 4 and t >= (w.count - 1) * 0.30:
				var at: Vector3 = w.position + _way(w).rotated(Vector3.UP, [0.62, -0.62, 0.0][w.count - 1] * w.side) * 1.9
				w.count += 1
				w.body.strike = 1.0
				fx.ice(at, 0.7, 5, 0.6)
				fx.burst(at + Vector3(0, 0.6, 0), ICE, 7)
				w._sound("attack_tide", -5.0, 0.8 + 0.2 * w.count)
				tricks._struck(w, at, 1.15, 13.0, 1.5)
			if t > 1.15: w._done(true)
		"echo":                                    # it leaps, and what it was a moment ago leaps after it
			if w.count == 1 and _run(w, t / 0.42, spots[w][0], 0.8, 15.0): w.count = 2
			if w.count in [2, 3] and t > 0.5 * (w.count - 1):
				w.count += 1
				_echo(w, spots[w][1], prey.position)
			if w.count >= 2: w._face(prey.position, 5.0, dt)
			if t > 2.1: w._done(true)
		"hooves":
			if once:
				var at: Vector3 = w.position + w.forward() * 1.9
				fx.ring(at + Vector3(0, 0.15, 0), ICE, 2.5)
				fx.ice(at, 2.1, 10)
				fx.puff(at, Color("e6eef8"), 0.4, 9)
				w._sound("attack_stone", 0.0, 0.45)
				w._shake(0.3)
				tricks._struck(w, at, 2.3, 27.0, 6.0)
			if t > 0.9: w._done(true)
		"aground":                                 # step aside and it is stuck
			var was: Vector3 = w.position
			if int(t / 0.13) != int((t - dt) / 0.13): slippery(was, 1.2, 3.0)
			if _run(w, t / 0.65, spots[w][0], 1.15, 25.0, 8.0):
				w._shake(0.28)
				w._sound("attack_stone", 0.0, 0.5)
				fx.ice(w.position + _way(w) * 0.8, 1.4, 9)
				if game.hero in met.get(w, []) or w.prey() != game.hero: w._done(true)
				else:
					fx.number(w.position + Vector3(0, 3.2, 0), "Run aground!", ICE, 1.2)
					w._clear_marks()
					w.cooldown = 1.8
					w._enter("stunned")
		"kick":                                    # both hind legs
			if once:
				var at: Vector3 = w.position + w.forward() * 1.2
				fx.ring(at + Vector3(0, 0.5, 0), FIRE, 1.5)
				fx.burst(at + Vector3(0, 0.5, 0), Color("ff9a4a"), 10, 5.0)
				w._sound("attack_scrap", -4.0, 1.3)
				tricks._struck(w, at, 1.5, 14.0, 6.0)
			if t > 0.45: w._done(true)
		"zigzag":                                  # past you three times, and each time it is hotter
			var lap: int = w.count
			var began := 0.86 * (lap - 1)
			if t < began: w._face(spots[w][0], 12.0, dt)
			elif _run(w, (t - began) / (0.42 - 0.06 * lap), spots[w][0], 0.8, 5.0 + 4.0 * lap):
				if lap == 3:
					fx.puff(w.position + Vector3(0, 0.3, 0), Color("ffd9b0"), 0.3, 6)      # out of breath
					w._done(true)
				else:
					w.count += 1
					met.erase(w)
					var way: Vector3 = prey.position - w.position
					way.y = 0
					var far: float = way.length() + 2.5
					way = way.normalized() if way.length() > 0.05 else w.forward()
					w.from = w.position
					spots[w] = [w.position + way * tricks._reach(w, way, far)]
					w.marks.append(fx.warn(w.position, 0.8, 0.86 * lap - t, spots[w][0] - w.position, FIRE))
					w._sound("tile_ignite", -10.0, 1.0 + 0.2 * lap)
			if t >= began and fmod(t, 0.06) < dt: fx.flame(w.position, 0.5, 0.5 + 0.25 * lap)
		"flop":                                    # the whole small whale
			if once:
				fx.ring(w.position + Vector3(0, 0.15, 0), SEA, 2.4)
				fx.burst(w.position + Vector3(0, 0.4, 0), SEA, 16, 5.0)
				w._sound("attack_tide", -5.0, 0.8)
				w._shake(0.10)
				tricks._struck(w, w.position, 2.4, 13.0, 6.0)
			w.body.position.y = -0.35 * sin(minf(t / 0.4, 1.0) * PI)
			if t > 0.6: w._done(true)
		"spout":                                   # three drops, where you are
			if w.count < 4 and t >= (w.count - 1) * 0.5:
				w.count += 1
				w.body.strike = 0.7
				var p: Vector3 = game.world.settle(prey.position + prey.velocity * 0.15, 0.2)[0]
				w.marks.append(fx.warn(p, 1.1, 0.75, Vector3.ZERO, SEA))
				w.marks.append(_toss(tricks._ball_of(0.20, "7fdcf2"), w.position + Vector3(0, 1.3, 0), p, 0.75))
				w._sound("step_water", -5.0, 1.3)
				tricks._lands(w, 0.75, func():
					fx.burst(p + Vector3(0, 0.2, 0), SEA, 10, 4.0)
					fx.ring(p + Vector3(0, 0.1, 0), SEA, 1.1)
					w._sound("attack_tide", -9.0, 1.3)
					tricks._struck(w, p, 1.1, 9.0, 2.0))
			if t > 1.9: w._done(true)
		"tide":                                    # her sea comes out for a moment. Roll through it
			if once:
				ripple(w, 9.0, 13.0, SEA)
				w._sound("attack_tide", -3.0, 0.7)
			if t > 1.1: w._done(true)
		"choir":                                   # all eight mouths at once, all round her
			if once:
				for k in 8: _jaws(w.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8.0) * 1.7, 0.45)
				w._sound("attack_scrap", -3.0, 1.2)
				w._shake(0.12)
				tricks._struck(w, w.position, 2.5, 17.0, 6.0)
			if t > 0.8: w._done(true)
		"liars":
			if once: for k in 2: _lie(spots[w][k + 1][0], spots[w][k + 1][1], k)
			if _run(w, t / 0.45, spots[w][0][1], 0.8, 19.0, 6.0):
				fx.puff(w.position, Color("ffb27a"), 0.3, 6)
				w._done(true)
		"nip":
			if once:
				var at: Vector3 = w.position + w.forward() * 1.3
				_jaws(at, 0.7)
				w._sound("attack_scrap", -5.0, 1.4)
				tricks._struck(w, at, 1.45, 14.0, 4.0)
			if t > 0.5: w._done(true)
		"fade":                                    # it was never there. It is behind you
			if once:
				w.absent = true
				w.body.visible = false
				w.velocity = Vector3.ZERO
				if game.locked == w: game.locked = null
				fx.puff(w.position + Vector3(0, 0.5, 0), Color("ffd9a8"), 0.5, 12)
				w._sound("hover", -4.0, 1.4)
			if w.count == 1 and t > 0.35:
				w.count = 2
				var away: Vector3 = prey.position - w.position
				away.y = 0
				spots[w] = [game.world.settle(prey.position + away.normalized() * 1.1, 0.4)[0], prey.position]
				w.marks.append(fx.warn(prey.position, 1.6, 0.80, Vector3.ZERO, Color("ff4a2a")))
			if w.count == 2 and t > 1.15:
				w.count = 3
				w.absent = false
				w.body.visible = true
				w.position = spots[w][0]
				w._face(spots[w][1], 100.0, 1.0)
				w.body.strike = 1.0
				fx.puff(w.position + Vector3(0, 0.5, 0), Color("ffd9a8"), 0.4, 8)
				_jaws(spots[w][1], 0.8)
				w._sound("attack_scrap", -3.0, 1.1)
				tricks._struck(w, spots[w][1], 1.6, 18.0, 5.0)
			if t > 1.8: w._done(true)
		"falsemoon":                               # it bounces after you, three times
			if once:
				w.body.empty = true
				spots[w] = [w.position + Vector3(0, 0.9, 0)]
			if w.count < 4 and t >= (w.count - 1) * 0.80:
				var from: Vector3 = spots[w][0]
				var p: Vector3 = game.world.settle(prey.position + prey.velocity * 0.2, 0.2)[0]
				spots[w][0] = p
				w.count += 1
				w.marks.append(fx.warn(p, 1.35, 0.78, Vector3.ZERO, Color("fff0b0")))
				w.marks.append(_toss(tricks._ball_of(0.34, "fff3c4"), from, p + Vector3(0, 0.2, 0), 0.78, 2.6))
				tricks._lands(w, 0.78, func():
					fx.ring(p + Vector3(0, 0.1, 0), Color("fff0b0"), 1.4)
					fx.burst(p + Vector3(0, 0.3, 0), Color("ffe9b8"), 9, 4.0)
					w._sound("tile_volt", -7.0, 1.4)
					tricks._struck(w, p, 1.35, 11.0, 3.0))
			if t > 2.7: w._done(true)
		"embrace":                                 # it wants to hold everybody
			if once:
				var at: Vector3 = w.position + w.forward() * 1.4
				fx.ring(at + Vector3(0, 0.8, 0), GOLD, 1.9)
				w._sound("attack_stone", -4.0, 1.2)
				tricks._struck(w, at, 1.9, 18.0, 4.0)
			if t > 0.9: w._done(true)
		"applause":                                # two of its hands clap where you are, three times
			if w.count <= 3 and t >= (w.count - 1) * 0.75:
				w.count += 1
				var p: Vector3 = game.world.settle(prey.position + prey.velocity * 0.2, 0.2)[0]
				w.marks.append(fx.warn(p, 1.45, 0.72, Vector3.ZERO, GOLD))
				_clap(p, _towards(w.position, p).rotated(Vector3.UP, PI / 2 + 0.5 * w.side * (w.count - 3)), 0.72)
				tricks._lands(w, 0.72, func():
					fx.ring(p + Vector3(0, 0.9, 0), GOLD, 1.5)
					fx.burst(p + Vector3(0, 0.9, 0), Color("fff0c0"), 9, 4.0)
					w._sound("attack_stone", -4.0, 1.5)
					tricks._struck(w, p, 1.45, 11.0, 2.0))
			if t > 2.7: w._done(true)
		"chord":                                   # three voices, one after the other, and all of them are his
			if w.count <= 3 and t >= (w.count - 1) * 0.65:
				w.count += 1
				w.body.strike = 1.0
				ripple(w, 9.0, 10.0, [GOLD, Color("ffb27a"), Color("fff6e0")][w.count - 2])
				w._sound("confirm", -3.0, [0.5, 0.63, 0.75][w.count - 2])
			if t > 2.2: w._done(true)
		"gust":
			if once:
				fx.puff(w.position + Vector3(0, 0.4, 0), Color("ffe0d0"), 0.5, 12)
				w._sound("attack_neutral", -2.0, 0.6)
				w._shake(0.12)
				tricks._struck(w, w.position, 2.6, 15.0, 9.0)
			if t > 0.9: w._done(true)
		"sunrise":
			if w.count <= 7 and t >= (w.count - 1) * DAWNS:
				var ray: Vector3 = spots[w][w.count - 1]
				w.count += 1
				w.body.strike = 0.8
				fx.beam(w.position + Vector3(0, 1.3, 0), w.position + ray + Vector3(0, 0.1, 0), Color("ffe49a"), 0.8)
				w._sound("tile_ignite", -6.0, 0.8 + 0.08 * w.count)
				_once(w, func(p, r): return _along(p, w.position, w.position + ray) < 0.62 + r, 16.0, ray.normalized() * 4.0)      # one ray is enough for one of you
			if t > 7 * DAWNS + 0.5: w._done(true)
		"noon":
			if once: _noon(w)
			if t > 1.1: w._done(true)
	return true

## The eyes on Alvorada's wings open. Whoever looks at them is blinded; whoever turns their back, rolls or stands behind something is not.
func _noon(w) -> void:
	var from: Vector3 = w.position + Vector3(0, 1.4, 0)
	game.fx.star(from, Color("fff6d8"), 1.6)
	game.fx.ring(from, Color("ffe49a"), 5.0)
	w._sound("confirm", 0.0, 0.45)
	for who in game.targets(w):
		var d: Vector3 = who.position - w.position
		if d.length() > 9.5 or game.world.clear(from, who.position + Vector3(0, 1.0, 0)) < 1.0: continue
		d.y = 0
		if who == game.hero and who.safe <= 0.0 and tricks._facing(who).dot(d.normalized()) > 0.25:
			game.fx.number(who.position + Vector3(0, 2.1, 0), "You looked away", Color("d8def0"), 0.9)
			continue
		if w._bite(who, 19.0 * w.might, d.normalized() * 3.0) and who == game.hero:
			tricks.slow = 2.2
			game.fx.number(who.position + Vector3(0, 2.3, 0), "Dazzled!", Color("fff0a8"), 0.9)

## Louvanoiva ties you to her. Strike her before she draws the ribbon in.
func _vow(w, prey, t: float) -> void:
	if w.count == 1:
		w.count = 2
		w._sound("confirm", -5.0, 0.6)
		if prey == game.hero: game.fx.number(prey.position + Vector3(0, 2.2, 0), "Tied!", Color("ffd0dc"), 1.0)
	if t < 2.7: game.fx.rope(w.position + Vector3(0, 1.2, 0), prey.position + Vector3(0, 1.0, 0), Color("ffe6ee") if t < 1.7 or fmod(t, 0.2) < 0.1 else Color("ff5a6a"))
	if w.count == 2 and t > 2.2:
		w.count = 3
		w._face(prey.position, 99.0, 1.0)
		tricks.pull = {"who": prey, "by": w, "left": 0.55}
		w.marks.append(game.fx.warn(w.position, 2.3, 0.75, Vector3.ZERO, Color("ff5a6a")))
		w._sound("step_tall", 0.0, 0.7)
	if w.count == 3 and t > 2.95:
		w.count = 4
		w.body.strike = 1.0
		game.fx.thorns(w.position + w.forward() * 1.2, 1.5)
		w._sound("attack_bloom", -1.0, 0.5)
		tricks._struck(w, w.position, 2.3, 24.0, 2.0, func(_who): w.hp = minf(w.hp + 25.0, w.kind.hp))      # the dress has eaten
	if t > 3.5: w._done(true)

## Something struck w. how can still be changed.
func struck(w, how: Dictionary) -> void:
	if w.move != "vow" or w.state != "act" or w.count > 2 or how.get("own_idea", false): return
	how.stagger = 2.2
	w.steady = 0.0
	game.fx.number(w.position + Vector3(0, 2.4, 0), "The ribbon tears!", Color("ffe27a"), 1.1)
	game.fx.burst(w.position + Vector3(0, 1.2, 0), Color("fff0f4"), 16)
	game.aura.gain(500)

## Hipojardim draws you in. Run, until it has to breathe out.
func _breath(w, t: float, dt: float) -> bool:
	var mouth: Vector3 = w.position + w.forward() * 1.6
	if t < 1.6:
		w.body.wind = 1.0
		w.body.strike = 0.0
		if w.count == 1:
			w.count = 2
			w.marks.append(game.fx.warn(mouth, 1.8, 1.95, Vector3.ZERO, Color("ff4a2a")))
		if fmod(t, 0.09) < dt:
			var p: Vector3 = mouth + w.forward().rotated(Vector3.UP, randf_range(-0.7, 0.7)) * randf_range(3.0, 6.0) + Vector3(0, randf_range(0.3, 1.4), 0)
			game.fx._keep(tricks._ball_of(0.07, ["ff8fa4", "8fd05a", "ffe27a"][randi() % 3]), 0.45, func(n, u): n.position = p.lerp(mouth + Vector3(0, 0.8, 0), u * u))
		if fmod(t, 0.5) < dt: w._sound("tile_steam", -9.0, 0.6)
		for who in game.targets(w):
			var d: Vector3 = mouth - who.position
			d.y = 0
			if d.length() < 8.5 and d.length() > 0.4 and absf(w.forward().angle_to(-d)) < 1.1 and who.get("safe") != null and who.safe <= 0.0: who.position = game.world.settle(who.position + d.normalized() * 3.4 * dt, 0.32)[0]
	elif t > 1.95 and w.count == 2:
		w.count = 3
		w.body.strike = 1.0
		game.fx.ring(mouth + Vector3(0, 0.3, 0), Color("ffb0a0"), 1.9)
		game.fx.burst(mouth + Vector3(0, 0.6, 0), Color("8fd05a"), 14)
		w._sound("attack_stone", -1.0, 0.6)
		w._shake(0.2)
		tricks._struck(w, mouth, 1.8, 25.0, 5.0)
	if t > 2.7: w._done(true)
	return true

## Medulustre goes up to the ceiling. Then it lets go again.
func _ceiling(w, prey, t: float, dt: float) -> void:
	if w.count == 1:
		w.count = 2
		w.tricked = true
		w.absent = true
		if game.locked == w: game.locked = null
		spots[w] = [game.fx.warn(w.position, 2.3, 2.3, Vector3.ZERO, Color("ffb03a"))]
		w.marks.append(spots[w][0])
		w._sound("step_tall", -3.0, 0.6)
	if t < 1.75:                                   # its shadow walks with you
		var d: Vector3 = prey.position - w.position
		d.y = 0
		w.position = game.world.settle(w.position + d.limit_length(5.4 * dt), w.radius)[0]
		if spots[w][0].age < spots[w][0].life: spots[w][0].node.position = w.position + Vector3(0, 0.09, 0)
	w.velocity = Vector3.ZERO
	w.body.visible = t < 0.45 or t > 1.95
	w.body.position.y = 11.0 * (t / 0.45 if t < 0.45 else 1.0 - clampf((t - 1.95) / 0.35, 0.0, 1.0))
	if w.count == 2 and t > 2.3:
		w.count = 3
		w.absent = false
		w.body.strike = 1.0
		w.body.position.y = 0.0
		game.fx.ring(w.position + Vector3(0, 0.15, 0), Color("ffd27a"), 2.5)
		game.fx.puff(w.position, Color("f4ecdc"), 0.4, 10)
		w._sound("attack_scrap", 0.0, 0.6)
		w._shake(0.3)
		tricks._struck(w, w.position, 2.3, 25.0, 5.0)
		for k in 5: game.burn(w.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 2.5, 0.45, 2.5, 6.0 * w.might)
	if t > 3.0: w._done(true)

## A frozen moment of the wolf leaps from where the first leap began.
func _echo(w, a: Vector3, at: Vector3) -> void:
	var way := at - a
	way.y = 0
	var b := a + way.normalized() * minf(way.length() + 1.5, 11.0)
	w.marks.append(game.fx.warn(a, 0.8, 0.65, b - a, VIOLET))
	game.fx.ice(a, 0.8, 5, 0.65)
	tricks._lands(w, 0.65, func():
		if wolf == null:
			wolf = Monster.new()
			wolf.species = "trilobo"
			add_child(wolf)
			var ice := Looks.shader("glow.gdshader", {"tint": Color("b49af0"), "power": 1.1})
			for m in wolf.find_children("*", "MeshInstance3D", true, false):
				m.material_override = ice
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wolf.visible = true
		wolf.rotation.y = atan2(way.x, way.z)
		wolf.strike = 1.0
		var n := Node3D.new()
		game.fx._keep(n, 0.4, func(_n, u):
			wolf.position = a.lerp(b, u) + Vector3(0, 0.7 * sin(u * PI), 0)
			wolf.scale = Vector3.ONE * (1.0 if u < 0.8 else maxf((1.0 - u) * 5.0, 0.01))
			wolf.animate(0.016)
			if u > 0.93: wolf.visible = false)
		w._sound("attack_tide", -4.0, 1.3)
		_strip(w, a, b, 0.8, 13.0, way.normalized() * 3.0)
		for k in 3: game.fx.ice(a.lerp(b, 0.3 + 0.3 * k), 0.5, 4))

## One of Matreira's tails runs at you in her shape. It goes up in smoke, and nobody is hurt.
func _lie(a: Vector3, b: Vector3, k: int) -> void:
	while lies.size() <= k:
		var m := Monster.new()
		m.species = "matreira"
		add_child(m)
		m.find_children("*", "MeshInstance3D", true, false).map(func(x): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		lies.append(m)
	var fox: Node3D = lies[k]
	fox.visible = true
	fox.rotation.y = atan2(b.x - a.x, b.z - a.z)
	fox.strike = 0.7
	game.fx._keep(Node3D.new(), 0.45, func(_n, u):
		fox.position = a.lerp(b, u)
		fox.animate(0.016)
		if u > 0.9 and fox.visible:
			fox.visible = false
			game.fx.puff(fox.position + Vector3(0, 0.5, 0), Color("cbb0ff"), 0.4, 9))

## A ring of sound that runs outwards from w.
func ripple(w, far: float, damage: float, tint: Color) -> void:
	var n := Node3D.new()
	for k in 2:
		var m := MeshInstance3D.new()
		m.mesh = TorusMesh.new()
		m.mesh.inner_radius = 0.93 + 0.03 * k
		m.mesh.outer_radius = 1.0
		m.mesh.rings = 48
		m.mesh.ring_segments = 8
		m.position.y = 0.25 + 0.45 * k
		m.material_override = Looks.shader("glow.gdshader", {"tint": tint, "power": 1.2})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)
	n.position = w.position
	add_child(n)
	waves.append({"node": n, "p": w.position, "r": 0.6, "far": far, "by": w, "damage": damage, "met": []})

func slippery(p: Vector3, size: float, time: float) -> void:
	game.fires.append({"p": p, "size": size, "left": time, "damage": 0.0, "slick": true})
	game.fx.puddle(p, time, size, Color("c4ecff"), Color(0.60, 0.68, 0.94))
	game.fx.ice(p, size * 0.9, 4, 0.7)

func drag() -> float: return 0.25 if snares.any(func(s): return _in(s)) and game.hero.safe <= 0.0 else 1.0
func _in(s: Dictionary) -> bool: return Vector2(s.p.x - game.hero.position.x, s.p.z - game.hero.position.z).length() < s.size

# ---- beside you -----------------------------------------------------------
func help(q) -> void:
	var fx = game.fx
	var hero = game.hero
	var target = q.target
	var power: float = q.might()
	var from: Vector3 = q.position + Vector3(0, 0.9, 0)
	if not q.big: return _own(q, target, from, power)
	match q.species:
		"sapatuba":                                # everybody plays along
			hero.stamina = 100.0
			for k in q.burst: if k != q.species: q.burst[k] = maxf(q.burst[k] - 8.0, 0.0)
			for k in 3: game.later(0.18 * k, func(): fx.ring(q.position + Vector3(0, 0.3, 0), Color("ffb04a"), 2.0 + 1.6 * k))
			fx.number(hero.position + Vector3(0, 2.2, 0), "Encore!", Color("ffc07a"), 1.0)
			game.sound("end_victory", -9.0, 1.3)
		"louvanoiva":
			q._hit(target, 20.0, 2.4)
			hero.heal(15.0 * q.punch())
			fx.thorns(target.position, target.radius + 0.6)
			game.sound("attack_bloom", -3.0, 0.6)
		"abeluz":
			honey = 8.0 * q.punch()
			for k in 5: fx.star(hero.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 0.9 + Vector3(0, 1.2, 0), Color("ff9ad0"), 0.5)
			game.sound("heal", -4.0, 1.4)
		"leossada":
			beat = 14.0 * q.punch()
			fx.number(hero.position + Vector3(0, 2.2, 0), "Two hearts", Color("ff8a7a"), 1.0)
			fx.ring(hero.position + Vector3(0, 0.9, 0), Color("ff6a5a"), 1.4)
			game.sound("heal", -4.0, 0.6)
		"hipojardim":
			var n := _garden()
			add_child(n)
			n.position = game.world.settle(hero.position, 0.3)[0]
			gardens.append({"node": n, "p": n.position, "left": 8.0 * q.punch()})
			fx.ring(n.position + Vector3(0, 0.1, 0), LEAF, REACH)
			game.sound("attack_bloom", -4.0, 1.2)
		"coruronda":                               # wool first, then iron
			q._hit(target, 17.0, 0.6)
			fx.bolt(target.position)
			game.sound("attack_volt", -5.0, 0.9)
			game.later(0.35, func():
				if not is_instance_valid(target) or not target.alive(): return
				q._strike(target, 17.0 * power * q.punch(), 1.4, "Scrap", false)
				fx.ring(target.position + Vector3(0, 0.8, 0), Color("d8def0"), 1.3)
				game.sound("attack_scrap", -3.0, 0.7))
		"morcelata":
			var ahead := Vector3(sin(q.facing), 0, cos(q.facing))
			fx.beam(from, from + ahead * 11.0, Color("ffb04a"), 0.9)
			for k in 6: fx.burst(q.position + ahead * (1.0 + 1.8 * k) + Vector3(0, 0.8, 0), Color("ffd45e"), 3)
			q._line(11.0, 0.9, 23.0, 1.4)
			game.sound("tile_steam", -2.0, 1.2)
		"jacorte":
			for k in 5: game.later(0.13 * k, func():
				if not is_instance_valid(target) or not target.alive(): return
				_jaws(target.position, 0.7)
				q._strike(target, 7.5 * power * q.punch(), 0.4 if k < 4 else 1.4, "Scrap", false, true)
				game.sound("attack_scrap", -6.0, 0.9 + 0.1 * k))
		"elefenda":                                # what stood over there stands here
			_tear(target.position + Vector3(0, 0.9, 0), 0.6, 0.9, _towards(q.position, target.position))
			if tricks.edible(target):
				target.position = game.world.settle(hero.position + hero.forward() * (1.3 + target.radius), target.radius)[0]
				_tear(target.position + Vector3(0, 0.9, 0), 0.6, 0.9, hero.forward())
			fx.puff(target.position, Color("cbb8ff"), 0.4, 9)
			q._hit(target, 18.0, 2.2)
			target.velocity = Vector3.ZERO
			game.sound("attack_scrap", -3.0, 0.5)
		"camaleobo":
			crown = 9.0 * q.punch()
			fx._keep(_crown(), crown, func(n, _u):
				n.visible = crown > 0.0 and hero.state != "down"
				n.position = hero.position + Vector3(0, 2.15 + 0.05 * sin(game.clock * 4.0), 0)
				n.rotation.y = game.clock * 1.5)
			fx.number(hero.position + Vector3(0, 2.5, 0), "All hail!", Color("ffc94a"), 1.0)
			game.sound("tile_ignite", -3.0, 1.2)
		"abutrono":
			fx.number(from + Vector3(0, 1.0, 0), "KNEEL!", Color("ffc94a"), 1.3)
			fx.ring(q.position + Vector3(0, 0.6, 0), FIRE, 7.0)
			for w in _near(q, 7.0): q._hit(w, 13.0, 1.7)
			game.sound("attack_ember", -2.0, 0.5)
		"medulustre":
			for w in _around(target, 5.5, 4):
				var p: Vector3 = w.position
				_toss(_candle(), p + Vector3(0, 6.0, 0), p, 0.35, 0.0)
				game.later(0.35, func():
					fx.flame(p, 0.8, 1.3)
					if is_instance_valid(w) and w.alive():
						q._strike(w, 15.0 * power * q.punch(), 1.0, "Ember", false)
						game.moves.alight[w] = 3.0)
			game.sound("tile_ignite", -3.0, 0.8)
		"morsorvete":
			hero.heal(20.0 * q.punch())
			var w = q._nearest(9.0, true)
			if w:
				fx.ice(w.position, w.radius + 0.4, 9, 1.2)
				q._hit(w, 9.0, 2.4)
			game.sound("attack_tide", -5.0, 1.3)
		"naufraguim":
			crew = {"left": 6.0, "next": 0.0, "power": power * q.punch(), "by": q}
			fx.number(from + Vector3(0, 0.8, 0), "All hands!", GHOST, 1.0)
			game.sound("hover", -2.0, 0.6)
		"cabadalo":
			for k in 3: game.later(0.55 * k, func():
				if not is_instance_valid(target) or not target.alive(): return
				fx.bolt(target.position)
				q._strike(target, [8.0, 12.0, 22.0][k] * power * q.punch(), [0.3, 0.3, 1.9][k], "Volt", false)
				game.sound("attack_volt", -3.0, 0.7 - 0.15 * k))
		"trilobo":
			for k in 3: game.later(0.12 * k, func(): fx.ring(q.position + Vector3(0, 0.6, 0), ICE, 2.5 + 2.0 * k))
			for w in _around(target, 7.0, 3):
				fx.ice(w.position, w.radius + 0.4, 8, 1.4)
				q._hit(w, 10.0, 2.3)
			game.sound("attack_tide", -3.0, 0.5)
		"renaufragio":
			var ahead := Vector3(sin(q.facing), 0, cos(q.facing))
			fx.wave(q.position, ahead, 11.0, 0.7)
			for k in 4: fx.ice(q.position + ahead * (2.0 + 2.5 * k), 0.9, 5, 0.9)
			q._line(11.0, 1.8, 27.0, 1.5)
			game.shake(0.16)
			game.sound("attack_tide", -1.0, 0.5)
		"atrilebre":                               # straight through them, and out on the other side
			var a: Vector3 = q.position
			var way := _towards(a, target.position)
			var b: Vector3 = a + way * tricks._reach(q, way, a.distance_to(target.position) + 2.5)
			var hot: float = q.body.heat
			for k in 6: game.later(0.045 * k, func():
				q.position = game.world.settle(a.lerp(b, (k + 1) / 6.0), 0.3)[0]
				fx.flame(q.position, 0.7, 0.9 + 0.6 * hot))
			for w in game.wilds:
				if not w.alive() or w != target and not game.after_you(w) or absf(w.position.y - a.y) > 2.8 or w != target and _along(w.position, a, b) > 0.9 + w.radius: continue
				q._hit(w, 18.0 + 12.0 * hot, 1.0)
				fx.burst(w.position + Vector3(0, w.middle(), 0), FIRE, 10, 5.0)
			game.sound("attack_ember", -4.0, 1.0 + 0.3 * hot)
		"lunaleia":
			var high: float = q.body.tide()
			hero.heal((25.0 + 15.0 * high) * q.punch())
			if high > 0.6: fx.number(from + Vector3(0, 0.8, 0), "High tide!", SEA, 1.0)
			for i in 10: fx.burst(hero.position + Vector3(randf_range(-0.8, 0.8), 2.2, randf_range(-0.8, 0.8)), SEA, 2, 1.5, 0.06)
			fx.ring(hero.position + Vector3(0, 0.1, 0), SEA, 1.4 + 0.8 * high)
			game.sound("attack_tide", -8.0, 1.1)

		"matreira":                                # they believe her, all of them
			fx.number(from + Vector3(0, 0.8, 0), "Trust me!", Color("ffb27a"), 1.0)
			for w in _around(target, 7.0, 3):
				_jaws(w.position, 0.6)
				q._hit(w, 11.0, 2.4)
			game.sound("confirm", -5.0, 0.7)
		"miragem":
			var there: Vector3 = target.position + _towards(q.position, target.position) * (target.radius + 0.8)
			fx.puff(q.position + Vector3(0, 0.5, 0), Color("ffd9a8"), 0.5, 10)
			q.position = game.world.settle(there, 0.3)[0]
			fx.puff(q.position + Vector3(0, 0.5, 0), Color("ffd9a8"), 0.4, 8)
			_jaws(target.position, 0.9)
			q._hit(target, 34.0, 1.6)
			game.sound("attack_scrap", -3.0, 0.8)

		"unissono":                                # the last clap leaves them deaf
			for k in 3: game.later(0.42 * k, func():
				if not is_instance_valid(target) or not target.alive(): return
				var p: Vector3 = target.position
				_clap(p, Vector3.RIGHT.rotated(Vector3.UP, k * 1.1), 0.30)
				game.later(0.30, func():
					fx.ring(p + Vector3(0, 0.9, 0), GOLD, 1.8)
					game.sound("attack_stone", -4.0, 1.3 + 0.15 * k)
					for w in game.wilds.filter(func(x): return x.alive() and (x == target or game.after_you(x)) and x.position.distance_to(p) < 2.4 + x.radius): q._strike(w, 13.0 * power * q.punch(), 1.7 if k == 2 else 0.4, "Stone", false)))
		"alvorada":                                # the first light of the day, for you
			hero.heal(20.0 * q.punch())
			fx.ring(hero.position + Vector3(0, 0.9, 0), Color("ffe49a"), 3.0)
			fx.star(q.position + Vector3(0, 1.3, 0), Color("fff0c0"), 1.2)
			for w in _near(hero, 7.0).slice(0, 4):
				fx.beam(from, w.position + Vector3(0, w.middle(), 0), Color("ffd884"), 0.5)
				fx.flame(w.position, 0.8, 1.0)
				q._hit(w, 12.0, 0.6)
			game.sound("heal", -4.0, 1.2)

## What it does without being asked.
func _own(q, target, from: Vector3, power: float) -> void:
	var fx = game.fx
	var p: Vector3 = target.position
	match q.species:
		"sapatuba", "abeluz", "morcelata", "morsorvete", "medulustre", "renaufragio":
			q._throw(12.0, 9.0, 0.15, 0.0)
			game.sound("step_water" if q.species == "morsorvete" else "attack_neutral", -12.0, 1.3)
		"camaleobo": tricks._own_lob(q, "coal", "Ember", Color("ffb04a"), 10.0 * power)
		"louvanoiva", "leossada", "hipojardim":
			fx.thorns(p, 0.7)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_bloom", -11.0, 1.3)
		"coruronda", "cabadalo":
			fx.bolt(p)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_volt", -12.0, 0.8)
		"jacorte", "elefenda", "matreira", "miragem":
			_jaws(p, 0.6)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_scrap", -11.0, 1.1)
		"abutrono":
			fx.flame(p, 0.6, 1.2)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_ember", -11.0, 0.9)
		"naufraguim":
			fx.beam(from, p + Vector3(0, target.middle(), 0), GHOST, 0.4)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_neutral", -11.0, 1.5)
		"atrilebre":                               # the more it has run, the harder it hits
			q._throw(10.0, 5.0 + 4.0 * q.body.heat, 0.11 + 0.05 * q.body.heat, 0.0)
			game.sound("attack_ember", -13.0, 1.25)
		"lunaleia":
			for k in 3: game.later(0.12 * k, func(): if is_instance_valid(q.target) and q.target.alive(): q._throw(12.0, 2.4 + 1.4 * q.body.tide(), 0.10 + 0.05 * q.body.tide(), 0.0))
			game.sound("attack_tide", -11.0, 1.1)
		"unissono":
			_clap(p, _towards(q.position, p).rotated(Vector3.UP, PI / 2), 0.2, 0.7)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_stone", -12.0, 1.5)
		"alvorada":
			fx.beam(from, p + Vector3(0, target.middle(), 0), Color("ffd884"), 0.4)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_ember", -12.0, 1.3)
		"trilobo":
			fx.ice(p, 0.6, 5, 0.6)
			q._hit(target, 9.0, 0.0)
			game.sound("attack_tide", -11.0, 1.4)

func _near(q, far: float) -> Array: return game.wilds.filter(func(w): return w.alive() and game.after_you(w) and w.position.distance_to(q.position) < far + w.radius)
func _around(target, far: float, many: int) -> Array:
	var list: Array = game.wilds.filter(func(w): return w.alive() and (w == target or game.after_you(w)) and w.position.distance_to(target.position) < far)
	list.sort_custom(func(a, b): return a.position.distance_to(target.position) < b.position.distance_to(target.position))
	return list.slice(0, many)
static func _towards(a: Vector3, b: Vector3) -> Vector3:
	var d := b - a
	d.y = 0
	return d.normalized() if d.length() > 0.05 else Vector3.BACK

## What your weapon's damage is multiplied by.
func might() -> float: return 1.35 if crown > 0.0 else 1.0
## You would fall now. Returns whether the second heart keeps you up.
func again() -> bool:
	if beat <= 0.0: return false
	beat = 0.0
	game.hero.hp = 30.0
	game.hero.safe = 1.5
	game.fx.number(game.hero.position + Vector3(0, 2.3, 0), "The second heart beats", Color("ff8a7a"), 1.2)
	game.fx.ring(game.hero.position + Vector3(0, 0.9, 0), Color("ff6a5a"), 2.4)
	game.sound("heal", -1.0, 0.6)
	return true

# ---- the loop -------------------------------------------------------------
func tick(dt: float) -> void:
	var h = game.hero
	for v in waves.duplicate():
		v.r += 6.5 * dt
		if v.r > v.far or not is_instance_valid(v.by) or not v.by.fighting():
			v.node.queue_free()
			waves.erase(v)
			continue
		v.node.scale = Vector3(v.r, 1.0, v.r)
		for who in game.targets(v.by):
			if who in v.met or absf(who.position.y - v.p.y) > 2.8: continue
			var d: Vector3 = who.position - v.p
			d.y = 0
			if absf(d.length() - v.r) > 0.35: continue
			v.met.append(who)                      # it has gone past you, however it went
			v.by._bite(who, v.damage * v.by.might, d.normalized() * 3.0)
	for s in snares.duplicate():
		s.left -= dt
		s.next -= dt
		if s.next <= 0.0:
			s.next = 0.6
			game.fx.thorns(s.p, s.size)
		if s.left <= 0.0: snares.erase(s)
	for g in gardens.duplicate():
		g.left -= dt
		g.node.scale = Vector3.ONE * clampf(minf(g.left * 3.0, 1.0), 0.01, 1.0)
		if g.left <= 0.0: tricks._drop(gardens, g)
		elif g.p.distance_to(h.position) < REACH: _mend(6.0, dt, LEAF)
	if honey > 0.0:
		honey -= dt
		_mend(4.0, dt, Color("ffc94a"))
	beat = maxf(beat - dt, 0.0)
	if beat > 0.0 and fmod(beat, 0.9) < dt: game.fx.ring(h.position + Vector3(0, 1.1, 0), Color("ff6a5a"), 0.7)
	crown = maxf(crown - dt, 0.0)
	if hush: _listen(dt)
	if crew: _crew(dt)

func _mend(rate: float, dt: float, tint: Color) -> void:
	var h = game.hero
	if h.state == "down" or game.over: return
	h.hp = minf(h.hp + rate * dt, 100.0)
	if fmod(game.clock, 0.4) < dt: game.fx.burst(h.position + Vector3(0, 0.6, 0), tint, 2, 1.2, 0.05)

## The bell has stopped. Whoever moves is heard.
func _listen(dt: float) -> void:
	var w = hush.by
	hush.left -= dt
	if not is_instance_valid(w) or w.state != "act" or hush.left <= 0.0:
		hush = {}
		return
	if hush.left > 1.35: return                    # time to come to a stop
	var prey = w.prey()
	if prey.position.distance_to(w.position) > 14.0: return
	if fmod(hush.left, 0.3) < dt: game.fx.ring(prey.position + Vector3(0, 0.1, 0), Color("cbb8ff"), 0.8)
	var still: bool = prey.velocity.length() < 0.9 and (prey != game.hero or prey.state in ["move", "hurt"])
	if still or prey == game.hero and prey.safe > 0.0: return
	game.fx.bolt(prey.position)
	game.fx.number(prey.position + Vector3(0, 2.3, 0), "It heard you", Color("cbb8ff"), 1.1)
	w._sound("attack_volt", 0.0, 0.5)
	w._bite(prey, 24.0 * w.might, Vector3.ZERO)
	hush = {}

func _crew(dt: float) -> void:
	crew.left -= dt
	crew.next -= dt
	var q = crew.by
	if crew.next <= 0.0:
		crew.next = 0.55
		var near: Array = _near(game.hero, 10.0)
		if near:
			var w = near[randi() % near.size()]
			var power: float = crew.power
			_toss(tricks._ball_of(0.16, "8ff0dc"), q.position + Vector3(randf_range(-0.6, 0.6), 1.4, randf_range(-0.6, 0.6)), w.position + Vector3(0, w.middle(), 0), 0.35, 0.6)
			game.later(0.35, func(): if is_instance_valid(w) and w.alive():
				game.fx.burst(w.position + Vector3(0, w.middle(), 0), GHOST, 6)
				q._strike(w, 7.5 * power, 0.3, "Tide", false))
	if crew.left <= 0.0: crew = {}

func clear() -> void:
	for v in waves: v.node.queue_free()
	for d in [met, spots, hush, crew]: d.clear()
	waves.clear()
	snares.clear()
	for g in gardens.duplicate(): tricks._drop(gardens, g)
	honey = 0.0
	beat = 0.0
	crown = 0.0
	if wolf: wolf.visible = false
	for m in lies: m.visible = false

# ---- small models ---------------------------------------------------------
## Throws n from a to b. It turns as it flies.
func _toss(n: Node3D, a: Vector3, b: Vector3, time: float, high := 1.9) -> Dictionary:
	return game.fx._keep(n, time, func(q, u):
		q.position = a.lerp(b, u) + Vector3(0, sin(u * PI) * high, 0)
		q.rotation = Vector3(u * 5.0, u * 7.0, 0))

func _crown() -> Node3D:
	var n := Node3D.new()
	tricks._part(n, tricks._tube(0.24, 0.20, 0.14), Vector3.ZERO, "ffc94a")
	for k in 5:
		var p := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 0.21
		tricks._part(n, tricks._tube(0.0, 0.07, 0.18), p + Vector3(0, 0.15, 0), "ffc94a")
		tricks._part(n, tricks._ball(0.05), p + Vector3(0, 0.27, 0), "ff8a2a", Color.WHITE)
	return n

func _posy() -> Node3D:
	var n := Node3D.new()
	tricks._part(n, tricks._tube(0.20, 0.05, 0.40), Vector3(0, -0.2, 0), "fff6f0")
	for k in 6: tricks._part(n, tricks._ball(0.11), Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * (0.15 if k < 5 else 0.0) + Vector3(0, 0.05 if k < 5 else 0.13, 0), "e0344a")
	return n

func _scoop(tint: String) -> Node3D:
	var n := Node3D.new()
	tricks._part(n, tricks._ball(0.25), Vector3.ZERO, tint)
	for k in 5: tricks._part(n, tricks._ball(0.09), Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 5.0) * 0.21 + Vector3(0, -0.12, 0), tint)
	return n

func _claw() -> Node3D:
	var n := Node3D.new()
	for k in 6: tricks._part(n, tricks._ball(0.075 - 0.007 * k), Vector3(sin(k * 0.75) * 0.22, 0.22 - 0.22 * cos(k * 0.75), 0), "ffc94a")
	tricks._part(n, tricks._tube(0.10, 0.13, 0.16), Vector3(0, -0.06, 0), "2c2a3c")
	return n

func _candle() -> Node3D:
	var n := Node3D.new()
	tricks._part(n, tricks._tube(0.10, 0.12, 0.55), Vector3.ZERO, "fff3dc")
	tricks._part(n, tricks._ball(0.10, 0.28), Vector3(0, 0.38, 0), "ffb04a", Color.WHITE)
	return n

func _garden() -> Node3D:
	var n := Node3D.new()
	tricks._part(n, tricks._tube(REACH * 0.97, REACH, 0.05), Vector3(0, 0.03, 0), "9fcf6a", Color(0.50, 0.62, 0.62))
	for k in 16:
		var p := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 16.0) * (REACH * (0.93 if k % 2 else 0.80))
		tricks._part(n, tricks._tube(0.02, 0.03, 0.3), p + Vector3(0, 0.18, 0), "4f8a3f")
		tricks._part(n, tricks._ball(0.10), p + Vector3(0, 0.36, 0), ["ff8fa4", "ffd45e", "cdb2f4", "ffffff"][k % 4])
	return n

## The light of a lantern, lying on its side.
func _shine(far: float) -> Node3D:
	var n := Node3D.new()
	var m: MeshInstance3D = tricks._part(n, tricks._tube(0.30, 0.10, far), Vector3(0, 0, far * 0.5), "ffe27a", Color.WHITE)
	m.rotation.x = PI / 2
	return n

## A hole in the air, or in the ground, that looks into the night of the other side.
func _tear(p: Vector3, time: float, size: float, way: Vector3) -> Dictionary:
	var n := Node3D.new()
	var rim: MeshInstance3D = tricks._part(n, tricks._tube(1.0, 1.0, 0.03), Vector3.ZERO, "a98cf0", Color.WHITE)
	rim.scale = Vector3(1.0, 1.0, 1.15)
	var dark: MeshInstance3D = tricks._part(n, tricks._tube(0.84, 0.84, 0.06), Vector3.ZERO, "0c0814", Color(0.9, 0.9, 1.0))
	dark.scale = Vector3(1.0, 1.0, 1.15)
	for k in 5: tricks._part(n, tricks._ball(0.035), Vector3(0.5 * sin(k * 2.3), 0.05, 0.6 * cos(k * 1.7)), "fff6d8", Color.WHITE)
	if way != Vector3.UP: n.quaternion = Quaternion(Vector3.UP, way)
	return game.fx._keep(n, time, func(q, u):
		q.position = p
		q.scale = Vector3.ONE * size * clampf(minf(u * 6.0, (1.0 - u) * 6.0), 0.01, 1.0))

## Two rows of teeth that close.
func _jaws(p: Vector3, size := 1.0) -> void:
	var n := Node3D.new()
	var rows := []
	for s in [-1.0, 1.0]:
		var row := Node3D.new()
		n.add_child(row)
		rows.append(row)
		tricks._part(row, tricks._block(Vector3(1.5, 0.16, 0.30)), Vector3(0, 0.08, 0), "6f9a4a")
		for k in 6: tricks._part(row, tricks._tube(0.0, 0.10, 0.34), Vector3(-0.62 + 0.25 * k, 0.32, 0), "fffaf0")
	n.rotation.y = randf() * TAU
	game.fx.burst(p + Vector3(0, 0.6, 0), VIOLET, 6)
	game.fx._keep(n, 0.42, func(q, u):
		q.position = p
		q.scale = Vector3.ONE * size * clampf((1.0 - u) * 5.0, 0.01, 1.0)
		var open := 1.15 * maxf(1.0 - u * 4.0, 0.0)
		for i in 2:
			rows[i].position = Vector3(0, 0.45, [-0.55, 0.55][i] * (0.2 + open))
			rows[i].rotation.x = [1.0, -1.0][i] * (0.9 - 0.5 * open))

## Two porcelain hands without arms come from both sides along `side` and meet at p after `time`.
func _clap(p: Vector3, side: Vector3, time: float, size := 1.0) -> void:
	for s in [-1.0, 1.0]:
		var n := Node3D.new()
		var palm: MeshInstance3D = tricks._part(n, tricks._ball(0.42), Vector3(0, 0, 0), "fff6ec", Color(0.80, 0.66, 0.76))
		palm.scale = Vector3(0.36, 1.0, 0.85)
		for k in 4:
			var finger: MeshInstance3D = tricks._part(n, tricks._ball(0.10, 0.62), Vector3(0, 0.58 - 0.05 * absf(k - 1.4), 0.27 - 0.18 * k), "fff6ec", Color(0.80, 0.66, 0.76))
			finger.rotation.x = 0.16 * (1.5 - k)
		var thumb: MeshInstance3D = tricks._part(n, tricks._ball(0.10, 0.50), Vector3(0, 0.12, 0.45), "fff6ec", Color(0.80, 0.66, 0.76))
		thumb.rotation.x = 0.8
		tricks._part(n, tricks._tube(0.36, 0.05, 0.75), Vector3(0, -0.62, 0), "fdf3e0", Color(0.76, 0.66, 0.80))
		tricks._part(n, tricks._tube(0.39, 0.37, 0.10), Vector3(0, -0.24, 0), "f0b440", Color(0.76, 0.52, 0.52))
		n.scale = Vector3.ONE * size
		n.rotation.y = atan2(side.x, side.z) - PI / 2
		game.fx._keep(n, time + 0.22, func(q, u):
			var x: float = clampf(u * (time + 0.22) / time, 0.0, 1.0)
			q.position = p + Vector3(0, 0.95, 0) + side * s * (0.16 + 2.4 * (1.0 - x * x * x)) * size
			q.scale = Vector3.ONE * size * clampf(minf(u * 8.0, (1.0 - u) * 8.0), 0.01, 1.0))

## Elefenda's trunk shoots out of a tear.
func _arm(p: Vector3, way: Vector3, far: float) -> void: _reach_out(p, p + way * far, 0.34, 0.19, "7f7fa0")

## Something long and soft shoots from a to b and back: a trunk, a tongue, a neck. How thick it is there, and at its tip.
func _reach_out(a: Vector3, b: Vector3, thick: float, tip: float, tint: String) -> void:
	var n := Node3D.new()
	var far := a.distance_to(b)
	var many := clampi(int(far / (minf(thick, tip) * 2.2)), 8, 26)
	for k in many + 1:
		var ball: MeshInstance3D = tricks._part(n, tricks._ball(lerpf(thick, tip, k / float(many))), Vector3(0, 0, far * k / many), tint, Color(0.62, 0.52, 0.72))
		ball.scale.z = 1.5
	n.position = a
	n.quaternion = Quaternion(Vector3.BACK, (b - a).normalized())
	game.fx._keep(n, 0.45, func(q, u): q.scale = Vector3(1, 1, maxf(sin(minf(u * 1.8, 1.0) * PI * 0.5) if u < 0.62 else (1.0 - u) / 0.38, 0.02)))
