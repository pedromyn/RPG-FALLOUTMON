extends "res://action/pocket.gd"
## Afã, on a planet with one throne: the king of nothing, who cannot stop. He runs right over you, over the edge of his world and comes up again on the other side.
## Three threads of his crown hold on to the ground. Break two and he stumbles, and then the Champion holds him: that is the only time anyone has ever touched him.

const PEGS := {"peg_l": Vector3(-16, 0, 1), "peg_m": Vector3(0, 0, -15), "peg_r": Vector3(16, 0, 1)}
const ARMS := {"l": ["arm0_l", "arm1_l", "hand_l"], "r": ["arm0_r", "arm1_r", "hand_r"]}
const PACE := 58.0           # metres in a second when he runs over you
const FROM := 1.5            # seconds until he starts
var threads := {}
var line := 0.0              # where he runs through
var edge := 1.0
var said := false

func who() -> Dictionary: return {"who": "afa", "body": "afa", "scale": 10.0, "home": Vector3(0, 0, -66), "life": 3200.0, "look": "stone", "tint": Color("ffc23c"), "mood": "throne",
	"name": "Afã", "full": "Afã, the king of nothing", "by": "the king of nothing", "aspect": "The crown", "open": "Afã, who still cannot stop", "of": "it will not come off",
	"seals": {"peg_l": 2.2, "peg_m": 2.2, "peg_r": 2.2}, "seal": "Thread of the crown", "type": "Stone", "hp": 200.0, "need": 2, "word": "The thread snaps!",
	"head": ["head", Vector3(0, 1.8, 0.6)], "core": ["head", Vector3(0, 1.8, 0.6)], "lean": 1.3, "falls": -15.0, "roams": true, "tall": 104.0, "start": Vector3(0, 0, 16), "wide": 4.4, "views": scenes(110.0, -66.0),
	"hint": "Three golden threads hold his crown to the ground. Break two, and the Champion can hold him.", "end": "Afã sits down"}

func moves() -> Dictionary: return {
	"run": {"wind": FROM, "act": 5.4, "tip": "He runs over you! Get out from under his feet.", "often": 2},
	"sword": {"wind": 1.6, "act": 1.9, "tip": "His sword clears one half of the ground, then the other. Change sides in between!", "often": 2},
	"points": {"wind": 1.1, "act": 2.5, "tip": "Points break off his crown and fall where you are going. Keep moving, and turn."},
	"fists": {"wind": 1.3, "act": 2.4, "tip": "He strikes the ground beside himself. Run, then roll through the ring!"},
	"orders": {"wind": 1.6, "act": 1.8, "tip": "He gives an order to nobody. Come close when the far ring burns, then get away."},
	"crown": {"wind": 3.0, "act": 1.1, "tip": "The crown burns! Only the three shadows are safe.", "late": true},
	"rush": {"wind": 1.5, "act": 2.4, "tip": "His cloak cuts across the ground, again and again. Step out of its lanes.", "late": true}}

func _ready() -> void:
	super._ready()
	friend("champion", "asc_champion", Vector3(5, 0, 19))
	for s in PEGS:
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.16
		m.mesh.bottom_radius = 0.10
		m.mesh.height = 1.0
		m.mesh.radial_segments = 6
		m.mesh.rings = 0
		m.material_override = shine("ffc23c", 1.3)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		add_child(m)
		threads[s] = m
	_throne()

## The only seat there is, at the edge of the ground.
func _throne() -> void:
	var n := Node3D.new()
	n.top_level = true
	add_child(n)
	n.global_position = Field.AT + Vector3(-30, -1.5, -38)
	n.rotation.y = 0.55
	var stone := paint("b7b1b4")
	for b in [[Vector3(15, 2, 13), Vector3(0, 1, 0)], [Vector3(11, 5, 9), Vector3(0, 4, 0)], [Vector3(11, 19, 2.4), Vector3(0, 13, -4)], [Vector3(2.2, 5, 9), Vector3(-4.6, 8, 0)], [Vector3(2.2, 5, 9), Vector3(4.6, 8, 0)]]: n.add_child(_box(b[0], b[1], stone))
	n.add_child(_box(Vector3(6.6, 1.2, 7), Vector3(0, 7, 0.4), paint("8a3040", Color(0.54, 0.40, 0.62))))
	for x in [-4.4, 0.0, 4.4]: n.add_child(_box(Vector3(1.5, 3.4 if x else 5.0, 1.5), Vector3(x, 24, -4), paint("f2ba4c", Color(0.76, 0.54, 0.54)), Vector3(0, PI / 4, 0)))

func seal_at(s: String) -> Vector3: return Field.AT + PEGS[s]

func prop(_s: String) -> Node3D:
	var n := Node3D.new()
	var gold := paint("f2ba4c", Color(0.76, 0.54, 0.54))
	n.add_child(_box(Vector3(2.4, 0.7, 2.4), Vector3(0, 0.35, 0), paint("8d8791"), Vector3(0, 0.4, 0)))
	n.add_child(_box(Vector3(1.1, 3.4, 1.1), Vector3(0, 1.9, 0), gold, Vector3(0, PI / 4, 0)))
	n.add_child(_box(Vector3(1.6, 0.5, 1.6), Vector3(0, 3.6, 0), gold, Vector3(0, PI / 4, 0)))
	return n

func _place() -> void:
	super._place()
	for s in threads:
		var a := seal_at(s) + Vector3(0, 3.8, 0)
		var b: Vector3 = body.place("crown", Vector3([-1.6, 0.0, 1.6][PEGS.keys().find(s)], 0, 0.6))
		threads[s].visible = props.has(s) and props[s].visible and state != "come"
		threads[s].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())) * Basis.from_scale(Vector3(1, a.distance_to(b), 1)), (a + b) * 0.5)

func begin(m: String) -> void:
	match m:
		"run":
			line = clampf(here().x, -24.0, 24.0)
			for k in 7:
				var z := -33.0 + k * 11.0
				var d := circle(Field.AT + Vector3(line + (7.0 if k % 2 == 0 else -7.0), 0, z), 8.0, FROM + (z - home.z) / PACE, 25.0)
				d.push = 11.0
		"sword":
			edge = 1.0 if here().x > 0.0 else -1.0
			for k in 2: fan(Field.AT + Vector3(0, 0, -44), (edge if k == 0 else -edge) * 0.62, 0.60, 6.0, 88.0, 1.6 + k * 0.95, 26.0, {"look": "gold"})
		"points": for k in (7 if not second else 10): then(m, k * 0.27, func():
			var p := ahead(0.55) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)))
			throw(body.place("crown"), p, 1.15, shard(2.2, "ffd45a", true), 14.0)
			circle(p, 3.4, 1.15, 15.0, {"look": "gold"}))
		"fists": for k in 2: then(m, k * 0.85 + 0.02, func():
			var p := ahead(0.35)
			blow(p, 7.0, 1.28, 24.0, "l" if k == 0 else "r")
			ripple(p, 7.0, 40.0, 15.0, 1.6))
		"orders":
			var p := ground(game.hero.position)
			circle(p, 24.0, 1.6, 24.0, {"hole": 7.0, "look": "gold"})
			circle(p, 8.0, 2.6, 24.0, {"look": "gold"})
			if second: circle(p, 24.0, 3.3, 20.0, {"hole": 9.0, "look": "gold"})
		"crown": flood(havens(), 3.0, 38.0, {"look": "light"})
		"rush": for k in 5: then(m, k * 0.42, func():
			var a := randf() * PI
			across(ahead(0.3), Vector3(sin(a), 0, cos(a)), 3.8, 1.35, 21.0))

func stroll(dt: float) -> void:
	if move == "run" and state in ["wind", "act"]: return
	position.x = near_to(position.x, Field.AT.x + 13.0 * sin(clock * 0.45), 2.5, dt)
	position.y = near_to(position.y, Field.AT.y, 6.0, dt)
	position.z = near_to(position.z, Field.AT.z + home.z, 3.0, dt)

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var swing_ := 0.0
	rest_(["l", "r"])
	if on: match move:
		"run":
			bow = 0.45
			var z := home.z - 10.0 * hump(t, 0.1, 1.1, 1.2, FROM) + maxf(t - FROM, 0.0) * PACE
			if z > 110.0: z -= 270.0      # over the edge, and up again on the far side
			if t > 5.0: z = lerpf(z, home.z, smoothstep(5.0, 6.8, t))
			if t > FROM + 176.0 / PACE: z = minf(z, home.z)
			position = Vector3(near_to(position.x, Field.AT.x + (line if z > home.z - 1.0 and t < 4.6 else 0.0), 5.0, dt), Field.AT.y - pow(maxf(absf(z) - 66.0, 0.0), 2.0) * 0.011, Field.AT.z + z)
			if t > FROM and t < FROM + 1.7 and fmod(t, 0.19) < dt: game.shake(0.4)
		"sword":
			var u := clampf((t - 1.42) / 0.3, 0.0, 1.0) if t < 2.2 else clampf((t - 2.38) / 0.3, 0.0, 1.0)
			var a := edge * (lerpf(1.25, 0.0, u) if t < 2.2 else lerpf(0.0, -1.25, u))
			lead("r", ARMS.r, Vector3(0, -0.4, 0), Field.AT + Vector3(sin(a) * 34.0, 12.0 + 26.0 * hump(t, 0.2, 0.9, 1.2, 1.55), -44.0 + cos(a) * 30.0), hump(t, 0.2, 1.1, 2.8, 3.4))
			swing_ = swing(t, 1.6, 1.0)
			if t > 1.4 and t < 2.75: trail("sword", Vector3(0, -0.5, 0), Vector3(0, -3.0, 1.0))
		"fists":
			bow = 0.8
			for b in blows: if clock - b[1] < b[3] + 1.2: strike(b[2], ARMS[b[2]], Vector3(0, -0.5, 0.2), b)
		"crown": bow = -0.3 * hump(t, 0.3, 1.5, 3.2, 4.0)
		"rush": swing_ = sin(t * 5.0)
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.swing = near_to(body.swing, swing_, 12.0, dt)
	body.slack = near_to(body.slack, low, 6.0, dt)
	body.stride = near_to(body.stride, 1.0 - low, 5.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
	for s in [["l", 1.0], ["r", -1.0]]: lead("grip" + s[0], ["reach0_" + s[0], "reach1_" + s[0], "grip_" + s[0]], Vector3.ZERO, Field.AT + Vector3(s[1] * 30.0, 3.0, -34.0), low, 0.0)      # out of your way
	_hold(dt)

## The Champion waits beside the threads, and holds him as soon as he stumbles.
func _hold(dt: float) -> void:
	var c: Node3D = friends.get("champion")
	if c == null: return
	var holds := state in ["fall", "down", "end", "done"]
	if not walks(c, Field.AT + Vector3(6.5, 0, FALLS + 4.0) if holds else Field.AT + Vector3(24.0 * sin(clock * 0.2 + 1.0), 0, 22.0), 15.0 if holds else 5.0, dt) or not holds:
		said = said and holds
		return
	c.global_rotation.y = lerp_angle(c.global_rotation.y, -PI * 0.75, 1.0 - exp(-9.0 * dt))
	game.fx.rope(c.global_position + Vector3(0, 1.4, 0), limbs[_target()].position + Vector3(0, 3.0, 0), Color("ff5a4a"))
	if not said and state == "down":
		said = true
		game.speak("The Champion", "I have him! I'm good at holding on. Go!", 3.5)
