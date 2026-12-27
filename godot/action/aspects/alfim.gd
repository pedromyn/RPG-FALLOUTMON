extends "res://action/last.gd"
## Alfim, the last fight before Restore, Rule and Live together: the angel that is the end and the beginning, and owns the galaxy. Half of everything is morning and half is night, and there is always one half in which you can stand.
## Three of its small planets come down to go round you on the floor. Break two, and it falls into the water.

const MOONS := {"moon_a": [2, 1.0, 12.0], "moon_b": [0, 0.72, 20.0], "moon_c": [4, 0.76, 28.0]}      # planet, how large, how far from the middle
const BIG := {"l": 5, "r": 1}                # the two with rings, which it throws
const SHADES := [3, 6, 7]                    # those that stand before the eclipse
const PACE := 5.0            # metres in a second that they go round, less while it strikes
var round_ := 0.0            # how far the small ones have gone
var goal := {"l": Vector3.ZERO, "r": Vector3.ZERO}
var side := "l"
var shades: Array = []
var ways: Array = []         # where its two rings roll: [from, to]
var down_ := 0.0             # 1 the small ones are on the floor

func who() -> Dictionary: return {"who": "alfim", "body": "alfim", "scale": 12.0, "home": Vector3(0, 0, -124), "life": 3500.0, "look": "light", "tint": Color("ffe0a0"), "mood": "dawn",
	"name": "Alfim", "full": "Alfim, the end and the beginning", "by": "the end and the beginning", "aspect": "The eclipse", "open": "Alfim, with nothing before its face", "of": "what was behind the wings",
	"seals": {"moon_a": 2.6, "moon_b": 2.8, "moon_c": 2.7}, "seal": "Small planet", "type": "Volt", "hp": 165.0, "need": 2, "word": "The planet breaks!",
	"head": ["head", Vector3(0, 0.65, 0.5)], "core": ["orb", Vector3.ZERO], "lean": 1.12, "tall": 170.0, "start": Vector3(0, 0, 18), "wide": 4.6,
	"views": {"come": [Vector3(26, 2, 34), Vector3(14, 5, 52), Vector3(0, 20, -60), Vector3(0, 96, -120)], "split": [Vector3(-40, 30, 20), Vector3(-10, 60, 10), Vector3(0, 100, -124), Vector3(0, 122, -124)], "end": [Vector3(-26, 7, 40), Vector3(-20, 9, 36), Vector3(0, 8, -20), Vector3(0, 12, -30)]},
	"hint": "Three small planets go round you on the floor. Break two of them.", "end": "Alfim closes its wings"}

func moves() -> Dictionary: return {
	"feathers": {"wind": 1.0, "act": 2.5, "tip": "Feathers fall where you are going. Change direction.", "often": 2},
	"planet": {"wind": 1.6, "act": 1.9, "tip": "It drops a planet on you. Run, then roll through the ring!"},
	"halves": {"wind": 1.9, "act": 1.8, "tip": "One half of the floor burns, then the other. Cross the golden line in between!"},
	"ways": {"wind": 1.7, "act": 1.7, "tip": "The ways of its planets burn, first two, then the other two. Step from one into the next."},
	"beat": {"wind": 1.7, "act": 1.9, "tip": "Its wings beat down left and right. The middle stays free, but only for a moment."},
	"eclipse": {"wind": 3.0, "act": 1.1, "tip": "The eclipse! Stand in the shadow of one of its planets.", "late": true},
	"rings": {"wind": 1.6, "act": 2.4, "tip": "Its two rings roll over the floor. Get out of their lanes, twice.", "late": true}}

func seal_at(s: String) -> Vector3:
	var m: Array = MOONS[s]
	var a: float = round_ * PACE / m[2] * (1.0 if s != "moon_b" else -1.0) + m[2]
	return Field.AT + Vector3(sin(a) * m[2], 0, cos(a) * m[2])

func pillars() -> Array:
	var all := []
	if fighting(): for s in MOONS: if limbs[s].hp > 0.0: all.append([seal_at(s), me.seals[s] + 0.4])
	if going("planet"): for s in goal: if body.aims.get("p%d" % BIG[s], {}).get("much", 0.0) > 0.4: all.append([goal[s], 7.4])
	return all

func begin(m: String) -> void:
	match m:
		"feathers": for k in (7 if not second else 9): then(m, k * 0.30, func():
			var p := ahead(0.55) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
			var s := "l" if k % 2 == 0 else "r"
			throw(Field.AT + Vector3(28.0 if s == "l" else -28.0, 60, -40), p, 1.15, _feather(s), 2.0)
			circle(p, 3.3, 1.15, 14.0, {"look": "light" if s == "l" else "shade"}))
		"planet":
			side = "l" if randf() < 0.5 else "r"
			for k in (2 if second else 1): then(m, k * 1.15 + 0.02, func():
				var s := side if k == 0 else ("r" if side == "l" else "l")
				goal[s] = ahead(0.35)
				circle(goal[s], 9.0, 1.58, 26.0, {"look": "stone"})
				ripple(goal[s], 8.0, 38.0, 13.0, 2.0))
		"halves":
			var first := 1.0 if here().x > 0.0 else -1.0
			for k in 2:
				var x := first if k == 0 else -first
				fan(Field.AT, x * PI / 2, PI / 2, 0.0, reach() + 2.0, 1.9 + k * 1.35, 28.0, {"look": "shade" if x > 0.0 else "light"})
		"ways":
			var r := here().length()
			var now := clampi(int(r / 10.0), 0, 3)
			for k in 4:
				var d := circle(Field.AT, minf(k * 10.0 + 10.0, reach() + 1.0), 1.7 if k % 2 == now % 2 else 2.95, 24.0, {"hole": k * 10.0, "look": "gold"})
				d.push = 2.0
		"beat":
			for x in [-1.0, 1.0]: lane(Field.AT + Vector3(x * 24.0, 0, -40), Vector3(0, 0, 80), 15.0, 1.7, 26.0, {"push": 12.0, "look": "shade" if x > 0.0 else "light"})
			lane(Field.AT + Vector3(0, 0, -40), Vector3(0, 0, 80), 8.0, 2.75, 26.0)
		"eclipse":
			shades = []
			var a := randf() * TAU
			for k in 3: shades.append(ground(Field.AT + Vector3(sin(a + k * 2.1), 0, cos(a + k * 2.1)) * [11.0, 21.0, 29.0][k]))
			flood(shades.map(func(p): return [p, 5.2]), 3.0, 40.0, {"look": "light"})
		"rings":
			ways = []
			for k in 2: then(m, k * 1.2 + 0.02, func():
				var turn := randf() * PI
				for j in 2:
					var way := Vector3(sin(turn + j * PI / 2), 0, cos(turn + j * PI / 2))
					var p := ground(game.hero.position)
					across(p, way, 4.4, 1.58, 21.0, {"look": "gold"})
					ways.append([p - way * 60.0, p + way * 60.0, clock]))

func _feather(s: String) -> Node3D:
	var m := shard(3.2, "fff2d6" if s == "l" else "8a5ae0", true)
	m.scale = Vector3(0.35, 1.0, 0.12)
	return m

func pose(t: float, dt: float) -> void:
	var on := fighting()
	var bow := 0.10
	var beat := 0.0
	var part := 0.0
	var up := {"l": 0.0, "r": 0.0}
	var rage := 0.0
	if on: round_ += dt * (1.0 if state == "walk" else 0.35) * (1.25 if second else 1.0)
	down_ = move_toward(down_, 1.0 if on or state == "rise" else 0.0, dt * 0.8)
	for s in MOONS:                                        # the small planets on the floor
		var i: int = MOONS[s][0]
		var broken_: bool = limbs.has(s) and limbs[s].hp <= 0.0
		body.small[i] = move_toward(body.small.get(i, 1.0), 0.0 if broken_ and on else lerpf(1.0, MOONS[s][1], down_), dt * 2.5)
		body.aims[s] = {"chain": ["planet%d" % i], "tip": ["planet%d" % i, Vector3.ZERO], "to": seal_at(s) + Vector3(0, 2.4 + 60.0 * (1.0 - smoothstep(0.0, 1.0, down_)), 0), "much": smoothstep(0.0, 1.0, down_), "slack": 999.0}
	var led := {}
	if on and move != "" and state != "walk": match move:
		"feathers":
			beat = 0.5 * sin(t * 5.0)
			bow = 0.3
		"planet": for k in (2 if second else 1):
			var s := side if k == 0 else ("r" if side == "l" else "l")
			var u := t - k * 1.15
			if u <= 0.0: continue
			up[s] = hump(u, 0.0, 0.8, 1.6, 2.4)
			var fall := clampf((u - 0.95) / 0.65, 0.0, 1.0)
			led[BIG[s]] = [goal[s] + Vector3(0, lerpf(95.0, 5.0, fall * fall), lerpf(-50.0, 0.0, fall)), hump(u, 0.0, 0.8, 2.2, 3.2)]
			bow = 0.5 * hump(u, 0.3, 1.5, 1.8, 2.6)
		"halves":
			part = hump(t, 0.2, 1.5, 3.1, 3.7)
			up.l = hump(t, 0.2, 1.2, 1.9, 2.6) if threats.is_empty() or threats[0].turn > 0.0 else hump(t, 1.4, 2.6, 3.2, 3.7)
			up.r = hump(t, 1.4, 2.6, 3.2, 3.7) if threats.is_empty() or threats[0].turn > 0.0 else hump(t, 0.2, 1.2, 1.9, 2.6)
		"ways": part = hump(t, 0.2, 1.5, 2.9, 3.4)
		"beat":
			beat = swing(t, 1.7, 0.7) if t < 2.2 else 0.0
			bow = 0.5 * hump(t, 1.4, 1.75, 2.2, 3.0)
			if t > 1.5 and t < 1.85: for s in ["l", "r"]: trail("wing1_" + s, Vector3(1.0 if s == "l" else -1.0, 0, 0), Vector3(5.0 if s == "l" else -5.0, 0, 0))
			part = hump(t, 2.0, 2.7, 3.0, 3.6)
		"eclipse":
			rage = hump(t, 0.2, 1.6, 3.2, 4.0)
			part = rage
			beat = -0.6 * rage
			for k in 3: led[SHADES[k]] = [shades[k] + Vector3(0, 13.0, 0), hump(t, 0.1, 1.5, 3.1, 4.0)]
		"rings": for k in ways.size():
			var u: float = clock - ways[k][2]
			var s := "l" if k % 2 == 0 else "r"
			body.aims["ring_" + s] = {"chain": ["ring_" + s], "tip": ["ring_" + s, Vector3.ZERO], "to": (ways[k][0] as Vector3).lerp(ways[k][1], clampf((u - 1.25) / 0.75, 0.0, 1.0)) + Vector3(0, 24, 0), "much": hump(u, 0.3, 1.1, 2.0, 2.5), "slack": 999.0}
	if move != "rings" or not on: for s in ["l", "r"]: if body.aims.has("ring_" + s): body.aims["ring_" + s].much = move_toward(body.aims["ring_" + s].much, 0.0, dt * 2.0)
	for i in [1, 3, 5, 6, 7]:
		var a: Dictionary = body.aims.get("p%d" % i, {"chain": ["planet%d" % i], "tip": ["planet%d" % i, Vector3.ZERO], "to": Vector3.ZERO, "much": 0.0, "slack": 999.0})
		if led.has(i):
			a.to = led[i][0]
			a.much = led[i][1]
		else: a.much = move_toward(a.much, 0.0, dt * 1.5)
		body.aims["p%d" % i] = a
	body.near = low
	body.bow = near_to(body.bow, bow, 6.0, dt)
	body.beat = beat if absf(beat) > absf(body.beat) else near_to(body.beat, beat, 8.0, dt)
	body.part = near_to(body.part, part, 6.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 7.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 7.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 6.0, dt)
