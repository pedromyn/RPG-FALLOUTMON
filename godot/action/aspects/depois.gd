extends "res://action/pocket.gd"
## Depois, whom Sachi lets in through the dead General: hatred of whatever is new. It wears her machine, and a cloak of darkness. It always strikes at what appeared last: a light, a spell, the attack of your monster.
## What it swallows burns inside it and shows through one of the three splinters of its armour, for a while. Only then can you break that one. Break two and it falls.

const SPLINTERS := {"splinter_l": Vector3(-17, 0, 1), "splinter_m": Vector3(0, 0, -15), "splinter_r": Vector3(17, 0, 1)}
const ARMS := {"l": ["arm0_l", "arm1_l", "hand_l"], "r": ["arm0_r", "arm1_r", "hand_r"]}
const GLOWS := 13.0          # seconds that one shows what was swallowed
const FRESH := 9.0           # seconds that something counts as new
var glow := {"splinter_l": 0.0, "splinter_m": GLOWS, "splinter_r": 0.0}
var hearts := {}
var baits: Array = []        # what is new: {p, node, born}
var next_ := 2.0             # until the next light comes up by itself
var charged := 1.0
var cast := 0.0
var edge := 1.0

func who() -> Dictionary: return {"who": "depois", "body": "depois", "scale": 11.0, "home": Vector3(0, 0, -84), "life": 3500.0, "look": "shade", "tint": Color("ff7a34"), "mood": "dark",
	"name": "Depois", "full": "Depois, who hates what is new", "by": "who hates what is new", "aspect": "The heart it swallowed", "open": "Depois, burning inside", "of": "all of it was new once",
	"seals": {"splinter_l": 2.4, "splinter_m": 2.4, "splinter_r": 2.4}, "seal": "Splinter of the machine", "type": "Scrap", "hp": 185.0, "need": 2, "word": "The splinter bursts!", "fist": 3.0,
	"head": ["head", Vector3(0, 0.4, 0.7)], "core": ["head", Vector3(0, 0.4, 0.7)], "lean": 1.3, "tall": 160.0, "start": Vector3(0, 0, 16), "wide": 4.6, "falls": -16.0, "views": scenes(165.0, -84.0),
	"hint": "It strikes at whatever appeared last. Let it swallow a light, and one of its splinters shows. Then break it.", "end": "Depois was new once, too"}

func moves() -> Dictionary: return {
	"stab": {"wind": 1.4, "act": 2.4, "tip": "Its glaive comes down on what is newest: a light, a spell, your monster's attack. Or on you.", "often": 2},
	"hands": {"wind": 1.2, "act": 2.6, "tip": "Hands of darkness reach for what is newest. Stay away from it, and let them have it.", "often": 2},
	"glaive": {"wind": 1.6, "act": 2.0, "tip": "Its glaive clears one half of the ground, then the other. Change sides in between!"},
	"cloak": {"wind": 1.7, "act": 2.6, "tip": "The darkness closes in from outside. Go to the middle, and out again when the middle goes dark."},
	"gates": {"wind": 1.6, "act": 1.9, "tip": "The leaves of its armour fall across the floor. Step out of their lanes."},
	"shards": {"wind": 1.0, "act": 2.8, "tip": "Darkness rains. Keep running, and change direction.", "late": true},
	"never": {"wind": 3.0, "act": 1.1, "tip": "Nothing new, ever again! Only beside the three lights are you safe.", "late": true}}

func seal_at(s: String) -> Vector3: return Field.AT + SPLINTERS[s]
func bare(s: String) -> bool: return glow[s] > 0.0
func _mend(all := false) -> void:
	super._mend(all)
	for s in glow: glow[s] = 0.0
	glow[glow.keys().pick_random()] = GLOWS

func prop(s: String) -> Node3D:
	var n := Node3D.new()
	var shell := paint("2d2b3a", Color(0.44, 0.40, 0.66))
	for k in 5:
		var a := k * TAU / 5.0
		n.add_child(_box(Vector3(1.5, 5.4 - 0.7 * (k % 3), 0.5), Vector3(sin(a) * 1.35, 2.3, cos(a) * 1.35), shell, Vector3(-0.22 * cos(a), a, 0.22 * sin(a))))
	var hot := shine("ff6a2a", 0.2)
	n.add_child(_box(Vector3(1.5, 3.8, 1.5), Vector3(0, 2.2, 0), hot, Vector3(0, 0.6, 0)))
	hearts[s] = hot
	return n

# ---- what is new ----
func fresh(p: Vector3) -> void:
	var n := Node3D.new()
	n.top_level = true
	add_child(n)
	n.global_position = floor_(p)
	n.add_child(_box(Vector3(0.14, 1.1, 0.14), Vector3(0, 0.55, 0), paint("8fd07a")))
	var ball := shard(0.95, "fff3b8", true)
	ball.position.y = 1.7
	n.add_child(ball)
	game.fx.ring(n.global_position + Vector3(0, 0.2, 0), Color("fff3b8"), 2.6)
	game.sound("confirm", -12.0, 1.7)
	baits.append({"p": n.global_position, "node": n, "born": clock})
func newest() -> Dictionary: return baits[-1] if not baits.is_empty() else {}
## What it strikes at.
func target(t: float) -> Vector3: return newest().p if not newest().is_empty() else ahead(t)
## A blow of it has landed: what was new there is gone, and burns in it now.
func swallow(p: Vector3, r: float) -> void:
	for b in baits.duplicate():
		if flat(b.p - p).length() > r + 0.5: continue
		game.fx.beam(b.p + Vector3(0, 1.5, 0), body.place("head"), Color("ffcf7a"), 0.7)
		b.node.queue_free()
		baits.erase(b)
		var dark := glow.keys().filter(func(s): return limbs[s].hp > 0.0)
		dark.sort_custom(func(a, c): return glow[a] < glow[c])
		if dark.is_empty(): continue
		glow[dark[0]] = GLOWS
		game.fx.ring(seal_at(dark[0]) + Vector3(0, 0.2, 0), me.tint, 5.0)
		game.fx.number(seal_at(dark[0]) + Vector3(0, 6.2, 0), "It burns inside!", me.tint, 1.3)
		_snd("tile_ignite", -3.0, 0.8)

func _news(dt: float) -> void:
	var now: float = game.partner.ready_part() if game.partner.species != "" else 1.0
	if charged >= 1.0 and now < 0.5: fresh(ground(game.partner.position))
	charged = now
	var most := 0.0
	for w in game.moves.waits.values(): most += w
	if most > cast + 1.0 and fighting(): fresh(ground(game.hero.position + game.hero.forward() * 3.0))
	cast = most
	for b in baits.duplicate(): if clock - b.born > FRESH or not fighting():
		b.node.queue_free()
		baits.erase(b)
	for b in baits: b.node.scale = Vector3.ONE * (minf((clock - b.born) * 3.0, 1.0) * (1.0 + 0.06 * sin(clock * 6.0)))
	if fighting():
		next_ -= dt
		if next_ <= 0.0:
			next_ = randf_range(4.5, 6.0)
			fresh(ground(game.hero.position + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(8.0, 13.0)))
	for s in glow:
		glow[s] = maxf(glow[s] - dt, 0.0)
		if hearts.has(s): hearts[s].set_shader_parameter("power", (1.25 + 0.2 * sin(clock * 5.0)) if glow[s] > 2.5 or fmod(clock, 0.3) < 0.15 and glow[s] > 0.0 else 0.2)

func begin(m: String) -> void:
	match m:
		"stab": for k in (2 if not second else 3): then(m, k * 0.85 + 0.02, func():
			var p := target(0.4)
			var d := blow(p, 6.5, 1.38, 25.0, "r")
			d.then = func(): swallow(p, 6.5))
		"hands": for k in (4 if not second else 6): then(m, k * 0.42 + 0.02, func():
			var p := ground(target(0.5) + (Vector3.ZERO if k % 2 == 0 else Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))))
			var d := circle(p, 4.4, 1.2, 18.0)
			d.then = func():
				_hand(p)
				swallow(p, 4.4))
		"glaive":
			edge = 1.0 if target(0.0).x > Field.AT.x else -1.0
			for k in 2:
				var side: float = edge if k == 0 else -edge
				var d := fan(Field.AT + Vector3(0, 0, -46), side * 0.62, 0.60, 6.0, 90.0, 1.6 + k * 1.0, 26.0)
				d.then = func(): for b in baits.duplicate(): if (b.p.x - Field.AT.x) * side > 0.0: swallow(b.p, 0.5)
		"cloak":
			for k in 2: circle(Field.AT, reach() + 2.0, 1.7 + k * 0.8, 23.0, {"hole": [25.0, 13.0][k]})
			circle(Field.AT, 15.0, 3.7, 23.0)
		"gates":
			var p := target(0.3)
			for k in (3 if not second else 5): then(m, k * 0.35 + 0.02, func():
				var a := randf() * PI
				var d := across(ground(p if k == 0 else ahead(0.3)), Vector3(sin(a), 0, cos(a)), 4.2, 1.45, 22.0)
				if k == 0: d.then = func(): swallow(p, 4.2))
		"shards": for k in 14: then(m, k * 0.19, func():
			var p := ahead(0.6) if k % 3 == 0 else ground(game.hero.position + Vector3(randfn(0, 9), 0, randfn(0, 9)))
			throw(p + Vector3(14, 60, -30), p, 1.15, shard(1.7, "1c1538"), 0.0)
			circle(p, 3.1, 1.15, 15.0))
		"never":
			var safe := havens()
			for s in safe: fresh(s[0])
			flood(safe, 3.0, 38.0)

## A hand of the cloak closes over what stood here.
func _hand(p: Vector3) -> void:
	var n := Node3D.new()
	var dark := shine("1c1538", 1.0)
	for k in 5:
		var a := k * TAU / 5.0
		n.add_child(_box(Vector3(0.7, 4.6, 0.7), Vector3(sin(a) * 2.6, 2.0, cos(a) * 2.6), dark, Vector3(-0.4 * cos(a), 0, 0.4 * sin(a))))
	game.fx._keep(n, 0.9, func(q, t):
		q.position = p + Vector3(0, lerpf(-4.0, 0.0, smoothstep(0.0, 0.15, t)) - 6.0 * smoothstep(0.6, 1.0, t), 0)
		q.scale = Vector3(lerpf(1.3, 0.35, smoothstep(0.1, 0.5, t)), 1.0, lerpf(1.3, 0.35, smoothstep(0.1, 0.5, t))))

func pose(t: float, dt: float) -> void:
	_news(dt)
	var on: bool = state in ["wind", "act"]
	var bow := 0.05
	var up := {"l": 0.0, "r": 0.0}
	var sweep := 0.0
	var tide := 0.0
	var step := 0.0
	rest_(["l", "r"])
	if on: match move:
		"stab":
			bow = 0.7
			step = 0.7
			for b in blows: if clock - b[1] < b[3] + 1.2: strike("r", ARMS.r, Vector3(0, -0.6, 1.2), b, 54.0, 9.0)
		"hands": tide = 0.5 * hump(t, 0.2, 1.0, 2.8, 3.8)
		"glaive":
			step = 0.6
			var first := t < 2.3
			var u := clampf((t - 1.42) / 0.3, 0.0, 1.0) if first else clampf((t - 2.42) / 0.3, 0.0, 1.0)
			var a := edge * (lerpf(1.25, 0.0, u) if first else lerpf(0.0, -1.25, u))
			lead("r", ARMS.r, Vector3(0, -0.4, 0), Field.AT + Vector3(sin(a) * 36.0, 14.0 + 26.0 * hump(t, 0.2, 0.9, 1.2, 1.55), -46.0 + cos(a) * 30.0), hump(t, 0.2, 1.1, 2.8, 3.5))
			sweep = swing(t, 1.6, 1.0)
			if t > 1.4 and t < 2.8: trail("bar", Vector3(0, 0, 0.5), Vector3(0, 0, 3.0))
		"cloak":
			tide = hump(t, 0.3, 2.2, 3.6, 4.3)
			up.l = 0.4 * tide
		"gates": up.l = hump(t, 0.2, 1.2, 1.6, 2.4)
		"shards": tide = 0.7 * hump(t, 0.2, 1.0, 3.0, 3.8)
		"never":
			tide = hump(t, 0.3, 2.6, 3.2, 4.1)
			up.l = tide
			up.r = 0.5 * tide
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 6.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 6.0, dt)
	body.sweep = near_to(body.sweep, sweep, 12.0, dt)
	body.tide = near_to(body.tide, tide, 4.0, dt)
	body.step_ = near_to(body.step_, step, 4.0, dt)
	body.lit = near_to(body.lit, maxf(low, 1.0 if glow.values().any(func(g): return g > 0.0) else 0.0), 5.0, dt)
	body.sway = near_to(body.sway, clampf((target(0.0).x - Field.AT.x) * 0.03, -1.0, 1.0) * (1.0 - low), 1.8, dt)
