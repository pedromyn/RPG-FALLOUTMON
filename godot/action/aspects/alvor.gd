extends "res://action/pocket.gd"
## Alvor as he really is, before the last door: he holds it shut and cannot let go. He has one direction more than you, so one movement of his arrives at four moments, and what he does here he also does on the other side.
## Three corners of his cube stand on the floor. Break two and he folds down to you; later it is the cube inside the cube that comes out.

const CORNERS := {"corner_a": 0.0, "corner_b": 2.094, "corner_c": 4.189}
const LATTICE := Color("7ff0da")
var way := Vector3.RIGHT
var spun := 0.0

func who() -> Dictionary: return {"who": "alvor", "body": "alvor", "scale": 9.0, "home": Vector3(0, 0, -68), "life": 3500.0, "look": "light", "tint": Color("9ff5e2"), "mood": "door",
	"name": "Alvor", "full": "Alvor, who cannot let go", "by": "who cannot let go", "aspect": "The inner cube", "open": "Alvor, all of him", "of": "the part that was always somewhere else",
	"seals": {"corner_a": 2.4, "corner_b": 2.4, "corner_c": 2.4}, "seal": "Corner of the cube", "type": "Volt", "hp": 210.0, "need": 2, "word": "The corner comes undone!", "fist": 4.0,
	"head": ["head", Vector3(0, 2.4, 0.7)], "core": ["inner", Vector3.ZERO], "pull": true, "lean": 1.3, "tall": 100.0, "start": Vector3(0, 0, 16), "wide": 4.6, "views": scenes(110.0, -68.0),
	"hint": "Three corners of his cube move over the floor. Break two of them.", "end": "Alvor lets go"}

func moves() -> Dictionary: return {
	"hands": {"wind": 1.3, "act": 2.5, "tip": "One blow, at four moments. See which way it goes, and run the other way.", "often": 2},
	"mirror": {"wind": 1.3, "act": 2.5, "tip": "What he does here he does on the other side as well. Do not run through the middle.", "often": 2},
	"squares": {"wind": 1.8, "act": 1.8, "tip": "Every second square of the floor is somewhere else, and then the others. Step across a line in between."},
	"slices": {"wind": 1.7, "act": 1.9, "tip": "He cuts the floor into slices. Stand between them, then where the first ones were."},
	"threads": {"wind": 1.4, "act": 2.0, "tip": "Threads pull tight across the floor. Step out of each of them."},
	"moments": {"wind": 2.6, "act": 3.2, "tip": "Only one place is safe, and then the next. Run from one to the other!", "late": true},
	"turn": {"wind": 1.5, "act": 2.6, "tip": "The cube turns through itself. Run round with it, in the gap between its edges.", "late": true}}

func seal_at(s: String) -> Vector3:
	var a: float = CORNERS[s] + spun
	return round_at(a, 16.0 + 7.0 * sin(spun * 2.0 + CORNERS[s]))

func prop(_s: String) -> Node3D:
	var n := Node3D.new()
	var edge := shine("7ff0da", 1.2)
	var inner := paint("f3f1ec")
	for a in [-1.5, 1.5]: for b in [-1.5, 1.5]:
		n.add_child(_box(Vector3(3.2, 0.2, 0.2), Vector3(0, 2.2 + a, b), edge))
		n.add_child(_box(Vector3(0.2, 3.2, 0.2), Vector3(a, 2.2, b), edge))
		n.add_child(_box(Vector3(0.2, 0.2, 3.2), Vector3(a, 2.2 + b, 0), edge))
	n.add_child(_box(Vector3.ONE * 1.5, Vector3(0, 2.2, 0), inner))
	return n

func begin(m: String) -> void:
	match m:
		"hands":
			var a := randf() * TAU
			way = Vector3(sin(a), 0, cos(a))
			var s := "l" if way.x > 0.0 else "r"
			var p := ahead(0.35)
			for k in 4: blow(ground(p + way * (k - 1) * 8.0), 6.0, 1.3 + k * 0.32, 22.0, str(k) + s)
			if second: then(m, 1.0, func(): for k in 4: blow(ground(ahead(0.3) + way.rotated(Vector3.UP, PI / 2) * (k - 1) * 8.0), 5.0, 1.3 + k * 0.25, 20.0, ""))
		"mirror": for k in (4 if not second else 6): then(m, k * 0.42 + 0.02, func():
			var p := ahead(0.45)
			var q := Field.AT * 2.0 - p
			q.y = p.y
			for x in [p, q]:
				circle(x, 4.6, 1.25, 18.0)
				throw(x + Vector3(0, 60, 0), x, 1.25, shard(2.4, "bafcf0", true), 0.0)
			if second:
				var o := (p - Field.AT).rotated(Vector3.UP, PI / 2)
				for x in [Field.AT + o, Field.AT - o]: circle(x, 4.6, 1.25, 18.0))
		"squares":
			var now := int(maxf(absf(here().x), absf(here().z)) / 6.0) % 2
			for k in 7: frame(k * 6.0, k * 6.0 + 6.0, 1.8 if k % 2 == now else 3.0, 23.0)
		"slices":
			var a := randf() * PI
			way = Vector3(sin(a), 0, cos(a))
			var side := way.cross(Vector3.UP)
			var now := posmod(roundi((game.hero.position - Field.AT).dot(side) / 8.0), 2)
			for k in range(-4, 5): across(Field.AT + side * k * 8.0, way, 3.9, 1.7 if posmod(k, 2) == now else 2.95, 23.0, {"look": "water"})
		"threads": for k in (4 if not second else 6): then(m, k * 0.36, func():
			var a := randf() * PI
			across(ahead(0.3), Vector3(sin(a), 0, cos(a)), 2.8, 1.3, 20.0, {"look": "gold"}))
		"moments":
			var last := ground(game.hero.position)
			var a := randf() * TAU
			for k in 3:
				last = ground(last + Vector3(sin(a), 0, cos(a)) * 10.0)
				a += 1.4 if randf() < 0.5 else -1.4
				if flat(last - Field.AT).length() > 26.0: a = atan2(Field.AT.x - last.x, Field.AT.z - last.z)
				flood([[last, 5.4 - 0.3 * k]], 2.6 + k * 1.35, 30.0)
		"turn":
			var a := atan2(here().x, here().z) + 0.8
			for k in 12: for j in 4: fan(Field.AT, a + j * PI / 2 + k * 0.17, 0.10, 5.0, reach() + 1.0, 1.5 + k * 0.17, 20.0, {"look": "light" if j == 0 else "mist"})

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var apart := 0.0
	var up := {"l": 0.0, "r": 0.0}
	if fighting(): spun += dt * (0.10 if state == "walk" else 0.04)
	for k in 4: for s in "lr": if body.aims.has(str(k) + s): body.aims[str(k) + s].much = 0.0
	if on: match move:
		"hands":
			bow = 0.8
			for b in blows: if b[2] != "" and clock - b[1] < b[3] + 1.2: strike(b[2], ["arm%s_%s" % [b[2][0], b[2][1]], "hand%s_%s" % [b[2][0], b[2][1]]], Vector3(0, 0, 0.2), b, 40.0)
		"mirror":
			up.l = 0.6 + 0.4 * sin(t * 4.0)
			up.r = 0.6 - 0.4 * sin(t * 4.0)
		"squares", "slices":
			apart = hump(t, 0.3, 1.6, 2.4, 3.4)
			up.l = apart
			up.r = apart
		"threads": up.r = hump(t, 0.1, 0.9, 2.6, 3.3)
		"moments": bow = 0.5 * hump(t, 0.4, 2.4, 5.0, 5.8)
		"turn":
			body.turn4 += dt * 2.4 * hump(t, 0.4, 1.4, 3.2, 4.0)
			apart = 0.5 * hump(t, 0.4, 1.4, 3.2, 4.0)
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.apart = near_to(body.apart, maxf(apart, 0.7 * low), 5.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 6.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 6.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
	pull()
