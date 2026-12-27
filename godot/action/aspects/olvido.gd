extends "res://action/pocket.gd"
## Olvido, in the house that never ends: the shape that forgetting took. What it touches loses its colour. Its marks on the floor fade before its blows land, so you have to remember where they were.
## Three things out of the engineer's house hold it here, and as long as they are white nothing can touch them. She and the only other creature in this place paint them; break two of those that have their colour back.

const THINGS := {"door": Vector3(-16, 0, 2), "kite": Vector3(0, 0, -15), "lamp": Vector3(16, 0, 2)}
const COLOURS := {"door": ["4f86c8", "f0c25a"], "kite": ["f0604a", "ffd45a"], "lamp": ["6fbf7a", "ffe6a0"]}
const HANDS := {"l": ["arm0_l", "arm1_l", "hand_l"], "r": ["arm0_r", "arm1_r", "hand_r"]}
const PALM := Vector3(0, -0.7, 0.3)
const PAINTS := 3.2          # seconds for one of them
var painted := {"door": 1.0, "kite": 0.0, "lamp": 0.0}
var paints := {}             # thing: its materials with colour
var works := {"engineer": "", "creature": ""}
var strip := 1.0

func who() -> Dictionary: return {"who": "olvido", "body": "olvido", "scale": 10.0, "home": Vector3(0, 0, -62), "life": 3000.0, "look": "cloth", "tint": Color("ffd890"), "mood": "blank",
	"name": "Olvido", "full": "Olvido, what nobody remembers", "by": "what nobody remembers", "aspect": "The blank face", "open": "Olvido, almost remembered", "of": "it had one, once",
	"seals": {"door": 2.4, "kite": 2.4, "lamp": 2.4}, "seal": "A thing from home", "type": "Scrap", "hp": 190.0, "need": 2, "word": "It lets go of it!",
	"head": ["head", Vector3(0, 0.3, 0.9)], "core": ["head", Vector3(0, 0.3, 0.9)], "lean": 1.35, "tall": 92.0, "start": Vector3(0, 0, 16), "wide": 4.4, "views": scenes(92.0, -62.0),
	"hint": "Wait until your friends have painted something, then break it. Two of them bring it down.", "end": "Olvido is remembered"}

func moves() -> Dictionary: return {
	"palms": {"wind": 1.3, "act": 2.7, "tip": "Its hands come down where you are. The marks fade: remember them, and keep going.", "often": 2},
	"wipe": {"wind": 1.6, "act": 2.2, "tip": "Its arm wipes the floor from one side to the other. Go to where it has already been."},
	"rooms": {"wind": 2.0, "act": 1.7, "tip": "It forgets every second room, and then the others. Remember which were marked!", "often": 2},
	"paper": {"wind": 1.0, "act": 2.6, "tip": "Blank pages fall where you are going. Change direction."},
	"steps": {"wind": 1.2, "act": 2.4, "tip": "It stamps, and the floor runs away in rings. Roll through them."},
	"blank": {"wind": 3.0, "act": 1.1, "tip": "It forgets the whole house. Remember where the green places were!", "late": true},
	"halls": {"wind": 1.7, "act": 1.9, "tip": "It forgets the way to you. Stand between the marks, then where the first ones were.", "late": true}}

func _ready() -> void:
	super._ready()
	friend("engineer", "res_engineer", Vector3(-13, 0, 5))
	friend("creature", "candelhart", Vector3(-9, 0, 9), true)

func seal_at(s: String) -> Vector3: return Field.AT + THINGS[s]
func bare(s: String) -> bool: return painted[s] >= 1.0
func _mend(all := false) -> void:
	super._mend(all)
	for s in painted: painted[s] = 0.0
	painted[["door", "kite", "lamp"].pick_random()] = 1.0

func prop(s: String) -> Node3D:
	var n := Node3D.new()
	var p := []
	for c in COLOURS[s] + ["f7f4ec"]: p.append(paint(c))
	match s:
		"door":
			for x in [-1.5, 1.5]: n.add_child(_box(Vector3(0.4, 5.2, 0.5), Vector3(x, 2.6, 0), p[2]))
			n.add_child(_box(Vector3(3.4, 0.4, 0.5), Vector3(0, 5.2, 0), p[2]))
			n.add_child(_box(Vector3(2.7, 5.0, 0.22), Vector3(0.5, 2.5, 0.9), p[0], Vector3(0, -0.75, 0)))
			n.add_child(_box(Vector3(0.3, 0.3, 0.5), Vector3(1.2, 2.4, 1.7), p[1]))
		"kite":
			n.add_child(_box(Vector3(0.16, 5.6, 0.16), Vector3(0, 2.8, 0), p[2], Vector3(0, 0, 0.12)))
			n.add_child(_box(Vector3(2.6, 2.6, 0.14), Vector3(0, 4.4, 0.1), p[0], Vector3(0, 0, PI / 4)))
			n.add_child(_box(Vector3(1.3, 1.3, 0.18), Vector3(0, 4.4, 0.1), p[1], Vector3(0, 0, PI / 4)))
			for k in 4: n.add_child(_box(Vector3(0.7, 0.35, 0.1), Vector3(0.3 * sin(k * 1.7), 2.1 - 0.5 * k, 0.1), p[k % 2], Vector3(0, 0, 0.5 * sin(k * 2.3))))
		"lamp":
			n.add_child(_box(Vector3(1.7, 0.4, 1.7), Vector3(0, 0.2, 0), p[2]))
			n.add_child(_box(Vector3(0.3, 4.0, 0.3), Vector3(0, 2.2, 0), p[2]))
			n.add_child(_box(Vector3(2.4, 1.7, 2.4), Vector3(0, 4.6, 0), p[0]))
			n.add_child(_box(Vector3(1.9, 0.2, 1.9), Vector3(0, 3.7, 0), p[1]))
	for k in 2: p[k].set_meta("tint", Color(COLOURS[s][k]))
	paints[s] = p.slice(0, 2)
	return n

## Its marks go before its blows come.
func _draw(d: Dictionary) -> Dictionary:
	if not d.get("forget", false): return super._draw(d)
	return super._draw(d.merged({"left": d.left * 0.52, "tint": Color("ff8a5a")}, true))

## The two who help you: each goes to a thing that is still white and gives it its colour back.
func _help(dt: float) -> void:
	for f in works:
		var one: Node3D = friends.get(f)
		if one == null: continue
		var s: String = works[f]
		if s == "" or painted[s] >= 1.0 or limbs[s].hp <= 0.0:
			s = ""
			for k in painted: if painted[k] < 1.0 and limbs[k].hp > 0.0 and not k in works.values(): s = k
			works[f] = s
		var to: Vector3 = seal_at(s) + Vector3(-1.6 if f == "engineer" else 1.6, 0, 2.6) if s != "" else Field.AT + Vector3(-22 if f == "engineer" else 22, 0, 16)
		if not walks(one, to, 7.5, dt) or s == "" or not fighting(): continue
		one.global_rotation.y = lerp_angle(one.global_rotation.y, PI, 1.0 - exp(-8.0 * dt))
		painted[s] = minf(painted[s] + dt / PAINTS, 1.0)
		if randf() < dt * 14.0: game.fx.burst(seal_at(s) + Vector3(randf_range(-1, 1), randf_range(0.6, 4.5), 0.6), Color(COLOURS[s][randi() % 2]), 3, 3.0, 0.12)
		if painted[s] >= 1.0:
			game.fx.ring(seal_at(s) + Vector3(0, 0.2, 0), Color(COLOURS[s][0]), 5.0)
			game.fx.number(seal_at(s) + Vector3(0, 6.0, 0), "It has its colour back!", Color(COLOURS[s][1]), 1.2)
			game.sound("confirm", -5.0, 1.3)
	for s in paints: for p in paints[s]: p.set_shader_parameter("tint", Color("f7f4ec").lerp(p.get_meta("tint"), smoothstep(0.0, 1.0, painted[s])))

func begin(m: String) -> void:
	match m:
		"palms": for k in (3 if not second else 4): then(m, k * 0.62 + 0.02, func():
			var p := ahead(0.4)
			blow(p, 6.0, 1.28, 22.0, "l" if p.x > Field.AT.x else "r", {"forget": second or k > 0}))
		"wipe":
			strip = 1.0 if here().x > 0.0 else -1.0
			for k in 3: lane(Field.AT + Vector3(strip * (1 - k) * 25.0, 0, -40), Vector3(0, 0, 80), 12.6, 1.6 + k * 0.55, 23.0, {"push": 10.0, "forget": k > 0})
		"rooms":
			var now := (floori((here().x + 34.0) / 17.0) + floori((here().z + 34.0) / 17.0)) % 2
			for x in 4: for z in 4: lane(Field.AT + Vector3(-25.5 + x * 17.0, 0, -34.0 + z * 17.0), Vector3(0, 0, 17.0), 8.5, 2.0 if (x + z) % 2 == now else 3.25, 24.0, {"forget": true})
		"paper": for k in (7 if not second else 10): then(m, k * 0.28, func():
			var p := ahead(0.55) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
			var page := _box(Vector3(2.6, 0.08, 3.4), Vector3.ZERO, paint("ffffff"))
			throw(p + Vector3(randf_range(-16, 16), 44, -14), p, 1.15, page, 1.0)
			circle(p, 3.3, 1.15, 14.0))
		"steps":
			for k in (2 if not second else 3): ripple(Field.AT + Vector3(-12 if k % 2 == 0 else 12, 0, -34), 4.0, 78.0, 18.0, 1.2 + k * 0.85)
		"blank": flood(havens(), 3.0, 36.0, {"forget": true})
		"halls":
			var o := Field.AT + Vector3(0, 0, -48)
			for k in 9: fan(o, lerpf(-1.0, 1.0, k / 8.0), 0.125, 8.0, 88.0, 1.7 if k % 2 == 0 else 2.95, 24.0, {"forget": true})

func pose(t: float, dt: float) -> void:
	_help(dt)
	var on: bool = state in ["wind", "act"]
	var bow := 0.15
	var up := {"l": 0.0, "r": 0.0}
	rest_(["l", "r"])
	if on: match move:
		"palms":
			bow = 0.75
			for b in blows: if clock - b[1] < b[3] + 1.2: strike(b[2], HANDS[b[2]], PALM, b)
		"wipe":
			bow = 0.9 * hump(t, 0.3, 1.4, 2.8, 3.6)
			var s := "l" if strip > 0.0 else "r"
			var u := clampf((t - 1.25) / 1.45, 0.0, 1.0)
			lead(s, HANDS[s], PALM, Field.AT + Vector3(strip * lerpf(34.0, -34.0, u), 3.0, -4.0 + 12.0 * sin(u * PI)), hump(t, 0.2, 1.2, 2.8, 3.6))
			if t > 1.25 and t < 2.75: trail(HANDS[s][2], PALM, PALM + Vector3(0, 0.9, 0.6))
		"rooms", "blank", "halls":
			up.l = hump(t, 0.2, 1.2, attacks[move].wind - 0.2, attacks[move].wind + 0.2)
			up.r = up.l
			bow = 0.8 * hump(t, attacks[move].wind - 0.2, attacks[move].wind, attacks[move].wind + 0.8, attacks[move].wind + 1.6)
		"paper": up.l = 0.6 * hump(t, 0.1, 0.8, 2.4, 3.2)
		"steps": bow = 0.3 + 0.2 * sin(t * 7.0)
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 7.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 7.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
