extends "res://action/colossus.gd"
## Rascunho, Chokhmah, on the square of Cairo: a snail of ink that writes with two pens. Its lines come alive when the figure is finished. Opened, it knows by heart what it wrote and writes it again.

var tips := {"l": Vector3.ZERO, "r": Vector3.ZERO}       # where its pens are
var goal := {"l": Vector3.ZERO, "r": Vector3.ZERO}
var draft: Array = []        # the figure it is writing: [seconds until it goes there, l, r]
var wrote: Array = []        # the last figure, from where you stood
var origin := Vector3.ZERO

func who() -> Dictionary: return {"who": "rascunho", "body": "rascunho", "scale": 4.0, "home": Vector3(0, 0, -20), "life": 3200.0, "look": "ink", "tint": Color("ffd98a"),
	"name": "Rascunho", "full": "Rascunho, the first draft of the world", "by": "the first draft of the world", "aspect": "Chokhmah", "open": "Chokhmah, the Wisdom", "of": "the Wisdom",
	"seals": {"pen_l": 1.6, "pen_r": 1.6}, "seal": "Its pen", "type": "Tide", "hp": 160.0, "need": 1, "word": "The pen breaks!",
	"head": ["head", Vector3(0, 0, 0.8)], "core": ["head", Vector3(0, 0.2, 1.4)], "lean": 0.12, "tall": 30.0, "start": Vector3(0, 0, 18),
	"hint": "Its pens never leave the ground. Break one of them.", "end": "Rascunho puts down its pens"}

func moves() -> Dictionary: return {
	"cross": {"wind": 1.4, "act": 1.0, "tip": "It crosses you out. Leave the lines before they are finished.", "often": 2},
	"ring": {"wind": 1.6, "act": 1.7, "tip": "It draws a circle round you. Stay in it, then get out."},
	"triangle": {"wind": 1.7, "act": 1.6, "tip": "Three lines, and then what they enclose. Get out of the figure."},
	"blots": {"wind": 1.0, "act": 1.9, "tip": "It shakes ink from its pens. Keep moving."},
	"text": {"wind": 1.3, "act": 2.6, "tip": "It writes line by line, towards itself. Step over onto a line that is already written.", "often": 1},
	"again": {"wind": 1.4, "act": 1.8, "tip": "It writes the last figure once more, twice as large. Get out of the lines.", "late": true},
	"point": {"wind": 2.4, "act": 1.0, "tip": "Everything goes back to the first point. Get right up to it!", "late": true}}

func _ready() -> void:
	super._ready()
	for s in tips:
		tips[s] = position + Vector3(9.0 if s == "l" else -9.0, 0, 21)
		goal[s] = tips[s]

func seal_at(s: String) -> Vector3: return tips[s.right(1)]

func _figure(m: String, o: Vector3, big: float, wait: float, tint := RED) -> void:
	var more := {"tint": tint}
	match m:
		"cross": for s in [0.75, -0.75]: across(o, Vector3.FORWARD.rotated(Vector3.UP, s), 2.7 * big, wait, 22.0, more)
		"ring":
			circle(o, 13.0 * big, wait, 20.0, {"hole": 6.5 * big}.merged(more))
			circle(o, 6.5 * big, wait + 1.15, 24.0, more)
		"triangle":
			var c := [0, 1, 2].map(func(k): return o + Vector3(sin(k * TAU / 3.0), 0, cos(k * TAU / 3.0)) * 13.0 * big)
			for k in 3: lane(c[k], c[(k + 1) % 3] - c[k], 1.7, wait, 18.0, more)
			circle(o, 6.0 * big, wait + 1.0, 26.0, more)

func begin(m: String) -> void:
	origin = ground(game.hero.position)
	match m:
		"cross", "ring", "triangle":
			_figure(m, origin, 1.0, attacks[m].wind)
			wrote = [m]
		"blots": for k in 9: game.later(k * 0.2, func():
			if move != "blots" or not state in ["wind", "act"]: return
			var p := ahead(0.5) if k % 2 == 0 else ground(game.hero.position + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10)))
			throw(tips.l if k % 2 == 0 else tips.r, p, 1.05, shard(1.5, "2c3a94"), 5.0)
			circle(p, 3.2, 1.05, 16.0))
		"text": for k in 7: across(Field.AT + Vector3(0, 0, 27.0 - k * 7.4), Vector3.RIGHT, 3.4, 1.3 + k * 0.36, 21.0)
		"again":
			var f: String = wrote[0] if wrote.size() > 0 else "cross"
			_figure(f, origin, 1.45, 1.4, Color("8a6aff"))
			if f == "cross": for s in [0.0, PI * 0.5]: across(origin, Vector3.FORWARD.rotated(Vector3.UP, s), 2.7, 2.2, 22.0, {"tint": Color("8a6aff")})
		"point": circle(position + forward() * 4.0, 90.0, 2.4, 34.0, {"hole": 17.0, "look": "light"})

func stroll(dt: float) -> void:
	if state == "walk": facing = lerp_angle(facing, clampf(atan2(game.hero.position.x - position.x, game.hero.position.z - position.z), -0.35, 0.35), dt * 0.6)
	body.crawl = 0.4

func pose(t: float, dt: float) -> void:
	var writing: bool = state in ["wind", "act"] and move in ["cross", "ring", "triangle", "text", "again"]
	var hide := 0.0
	var rage := 0.0
	var quick := 9.0
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		if writing:
			var a := t * 5.0
			var u := clampf(t / attacks[move].wind, 0.0, 1.0)
			var kind_: String = move if move != "again" else (wrote[0] if wrote.size() > 0 else "cross")
			match kind_:
				"cross": goal[s] = origin + Vector3.FORWARD.rotated(Vector3.UP, 0.75 * m) * lerpf(-14.0, 14.0, u)
				"ring": goal[s] = origin + Vector3(sin(a + m * PI * 0.5), 0, cos(a + m * PI * 0.5)) * 9.0
				"triangle": goal[s] = origin + Vector3(sin(u * TAU / 2.0 * m), 0, cos(u * TAU / 2.0 * m)) * 12.0
				"text": goal[s] = Field.AT + Vector3(m * 9.0 + 8.0 * sin(t * 9.0), 0, clampf(27.0 - (t - 0.6) * 20.0, 0.0, 24.0))
			quick = 30.0
		elif state == "walk":
			var c := _out(Vector3(m * 8.0, 0, 20.0))
			goal[s] = c + Vector3(sin(clock * 0.8 + m) * 3.0, 0, cos(clock * 0.7 + m) * 2.5)
		goal[s] = Field.AT + flat(goal[s] - Field.AT).limit_length(reach() - 3.0)
		goal[s] = position + flat(goal[s] - position).limit_length(33.0)
		var was: Vector3 = tips[s]
		tips[s] = tips[s].move_toward(goal[s], quick * dt)
		if writing and fmod(clock + 0.04 * m, 0.09) < dt and was.distance_to(tips[s]) > 0.02: game.fx.puddle(tips[s], 1.4, 0.7, Color("2c3a94"), Color(0.42, 0.42, 0.80))
		if writing: trail("pen2_" + s, Vector3(0, -0.9, 0.35), Vector3(0, 0.0, 0.05))
		body.aims[s] = {"chain": ["pen0_" + s, "pen1_" + s, "pen2_" + s], "tip": ["pen2_" + s, Vector3(0, -0.9, 0.35)], "to": tips[s] + Vector3(0, 0.3, 0), "much": 1.0 - low if state != "come" else smoothstep(2.0, 4.0, timer), "slack": 5.0}
	if state in ["wind", "act"]:
		if move == "point": hide = hump(t, 0.3, 1.8, 2.3, 2.5)
		if move == "blots": rage = 1.0
	body.dip = near_to(body.dip, 0.75 if writing else 0.45, 5.0, dt)
	body.tuck = near_to(body.tuck, hide, 16.0, dt)
	body.sway = near_to(body.sway, clampf(_in(game.hero.position).x * 0.03, -0.7, 0.7), 2.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)
