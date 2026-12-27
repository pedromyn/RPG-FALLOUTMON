extends "res://action/pocket.gd"
## YH, in the garden without a way out: the old world as people like to remember it. She cannot be tamed, and she does not want to hurt you; she wants you to stay. Her folded wings are the sky.
## Three golden gates keep the garden shut. Break two and she sinks down to close them again. When she is beaten the wings open, and there is wind.

const GATES := {"gate_l": Vector3(-24, 0, 0), "gate_m": Vector3(0, 0, -24), "gate_r": Vector3(24, 0, 0)}
const HANDS := {"l": ["arm0_l", "arm1_l", "hand_l"], "r": ["arm0_r", "arm1_r", "hand_r"]}
const EYES := [Vector3(-13, 0, -44), Vector3(13, 0, -44)]
var turn := 1.0

func who() -> Dictionary: return {"who": "yh", "body": "yh", "scale": 9.0, "home": Vector3(0, 0, -70), "life": 3300.0, "look": "light", "tint": Color("ffe7a6"), "mood": "garden",
	"name": "YH", "full": "YH, the world as it never was", "by": "the world as it never was", "aspect": "The drawn smile", "open": "YH, who will not let you go", "of": "somebody liked it that way",
	"seals": {"gate_l": 2.7, "gate_m": 2.7, "gate_r": 2.7}, "seal": "Golden gate", "type": "Bloom", "hp": 205.0, "need": 2, "word": "The gate breaks open!",
	"head": ["head", Vector3(0, 0.5, 0.8)], "core": ["head", Vector3(0, 0.5, 0.8)], "lean": 1.25, "tall": 90.0, "start": Vector3(0, 0, 16), "wide": 4.4, "views": scenes(105.0, -70.0),
	"hint": "Three golden gates keep the garden shut. Break two of them.", "end": "The wings open, and there is wind"}

func moves() -> Dictionary: return {
	"feathers": {"wind": 1.0, "act": 2.5, "tip": "The sky loses its feathers where you are going. Change direction.", "often": 2},
	"keep": {"wind": 1.5, "act": 2.2, "tip": "Her hands want to keep you. Get out from under them!", "often": 2},
	"beds": {"wind": 1.8, "act": 1.8, "tip": "Light grows along the paths, and then in the beds. Go from the grass to a path in between."},
	"moons": {"wind": 1.5, "act": 2.5, "tip": "Her eyes search for you from both sides. Run behind one of the beams, or roll through."},
	"lullaby": {"wind": 1.2, "act": 3.0, "tip": "She sings you to sleep. Roll through each ring."},
	"embrace": {"wind": 1.8, "act": 1.8, "tip": "Her wings close round you. Stay in the middle, then get out of it!", "late": true},
	"sky": {"wind": 3.0, "act": 1.1, "tip": "The whole sky comes down. Stand where no feather lies!", "late": true}}

func _ready() -> void:
	super._ready()
	friend("archmage", "con_archmage", Vector3(6, 0, 27))

func seal_at(s: String) -> Vector3: return Field.AT + GATES[s]

func prop(s: String) -> Node3D:
	var n := Node3D.new()
	var gold := paint("f4cc74", Color(0.80, 0.62, 0.62))
	for x in [-1.8, 1.8]:
		n.add_child(_box(Vector3(0.7, 5.4, 0.7), Vector3(x, 2.7, 0), paint("fdfaf2")))
		n.add_child(_box(Vector3(1.0, 1.0, 1.0), Vector3(x, 5.8, 0), gold, Vector3(0.6, 0.78, 0)))
	for k in 6: n.add_child(_box(Vector3(0.16, 4.2 + 0.7 * sin(k * PI / 5.0), 0.16), Vector3(-1.25 + k * 0.5, 2.2 + 0.35 * sin(k * PI / 5.0), 0), gold))
	for y in [0.8, 3.6]: n.add_child(_box(Vector3(3.2, 0.2, 0.2), Vector3(0, y, 0), gold))
	n.rotation.y = {"gate_l": PI / 2, "gate_m": 0.0, "gate_r": -PI / 2}[s]
	return n

func begin(m: String) -> void:
	match m:
		"feathers": for k in (7 if not second else 10): then(m, k * 0.28, func():
			var p := ahead(0.55) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
			var q := shard(3.4, "ffffff")
			q.scale = Vector3(0.35, 1.0, 0.12)
			throw(p + Vector3(randf_range(-20, 20), 56, -26), p, 1.15, q, 2.0)
			circle(p, 3.3, 1.15, 14.0))
		"keep": for k in (2 if not second else 3): then(m, k * 0.8 + 0.02, func():
			var p := ahead(0.35)
			blow(p, 7.0, 1.48, 21.0, "l" if k % 2 == 0 else "r")
			if second: circle(p, 15.0, 2.3, 18.0, {"hole": 9.0}))
		"beds":
			circle(Field.AT, 26.6, 1.8, 22.0, {"hole": 21.4})
			for w in [Vector3(1, 0, 0), Vector3(0, 0, 1)]: across(Field.AT, w, 2.6, 1.8, 22.0)
			for k in 4: fan(Field.AT, (k + 0.5) * PI / 2, 0.66, 4.0, 20.8, 3.0, 22.0, {"look": "gold"})
			circle(Field.AT, 38.0, 3.0, 22.0, {"hole": 28.0, "look": "gold"})
		"moons":
			turn = 1.0 if randf() < 0.5 else -1.0
			for e in 2: for k in 12:
				var way: float = (1.0 if e == 0 else -1.0) * lerpf(1.0, -0.7, k / 11.0)
				var o: Vector3 = Field.AT + EYES[e]
				var s: float = way
				fan(o, s, 0.07, 8.0, 92.0, 1.5 + k * 0.17, 20.0, {"look": "mist", "then": func(): if going("moons"): game.fx.beam(body.place("head", Vector3(-0.5 if e == 0 else 0.5, 0.6, 0.9)), o + Vector3(sin(s), 0, cos(s)) * 52.0, Color("dcecff"), 2.6)})
		"lullaby": for k in (3 if not second else 4): ripple(Field.AT + Vector3(0, 0, -36), 4.0, 78.0, 16.0, 1.1 + k * 0.85)
		"embrace":
			var p := ground(game.hero.position)
			circle(p, 60.0, 1.8, 26.0, {"hole": 6.5, "look": "cloth"})
			circle(p, 9.0, 3.0, 26.0)
		"sky": flood(havens(), 3.0, 36.0, {"look": "cloth"})

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var beat := 0.0
	var shut := 0.22 if state != "done" and state != "end" else 0.0
	var up := {"l": 0.0, "r": 0.0}
	rest_(["l", "r"])
	if on: match move:
		"feathers": beat = 0.35 * sin(t * 6.0)
		"keep":
			bow = 0.7
			for b in blows: if clock - b[1] < b[3] + 1.2: strike(b[2], HANDS[b[2]], Vector3(0, 0, 0.6), b, 38.0)
		"beds":
			up.l = hump(t, 0.2, 1.4, 2.0, 2.8)
			up.r = hump(t, 1.4, 2.6, 3.1, 3.6)
		"lullaby": bow = 0.15 + 0.12 * sin(t * 2.4)
		"embrace": shut = lerpf(0.22, 1.0, hump(t, 0.3, 1.8, 2.8, 3.6))
		"sky":
			shut = lerpf(0.22, 0.75, hump(t, 0.3, 2.2, 3.1, 4.0))
			up.l = hump(t, 0.3, 1.5, 2.8, 3.1)
			up.r = up.l
	if state == "end" and fmod(timer, 0.12) < dt and timer > 1.8:      # the wind comes in
		var p := ground(Field.AT + Vector3(randf_range(-30, 30), 0, randf_range(-30, 30))) + Vector3(0, randf_range(0.5, 9.0), 0)
		game.fx.beam(p, p + Vector3(randf_range(7, 13), 0.6, 2.0), Color("ffffff"), 0.14)
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.beat = near_to(body.beat, beat - (0.5 if state in ["end", "done"] else 0.0), 6.0, dt)
	body.close = near_to(body.close, shut * (1.0 - low), 4.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 6.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 6.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
	if friends.has("archmage"):
		var a: Node3D = friends.archmage
		if walks(a, Field.AT + Vector3(-20.0 * sin(clock * 0.15), 0, 29.0), 3.0, dt): pass
