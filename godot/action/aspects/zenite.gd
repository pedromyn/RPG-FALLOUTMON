extends "res://action/pocket.gd"
## Zênite, whom Sachi lets in through the dead Archmage: all the magic she kept in, with wings. The light of its stones says which one it uses, and it changes with every attack.
## Three crystals on the floor keep its shell shut, and they are of the magic that it uses just now: strike them with what beats it. Break two and it falls. When its breast is open it mixes two at a time.

const CRYSTALS := {"crystal_l": Vector3(-17, 0, 1), "crystal_m": Vector3(0, 0, -15), "crystal_r": Vector3(17, 0, 1)}
const TYPES := ["Ember", "Tide", "Bloom", "Volt"]
const LOOKS := ["fire", "ice", "leaf", "bolt"]
const NECK := ["neck0", "neck1", "head"]
const PAWS := {"l": ["fore0_l", "fore1_l", "fore2_l"], "r": ["fore0_r", "fore1_r", "fore2_r"]}
var magic := 0
var other := 1
var glass := {}
var turn := 1.0
var spots: Array = []

func who() -> Dictionary: return {"who": "zenite", "body": "zenite", "scale": 11.0, "home": Vector3(0, 0, -108), "life": 3700.0, "look": "light", "tint": Color("ff6a3a"), "mood": "magic",
	"name": "Zênite", "full": "Zênite, every magic at once", "by": "every magic at once", "aspect": "The open breast", "open": "Zênite, unbound", "of": "what she never let out",
	"seals": {"crystal_l": 2.5, "crystal_m": 2.5, "crystal_r": 2.5}, "seal": "Crystal", "type": "Ember", "hp": 200.0, "need": 2, "fist": 4.0, "short": 3.5, "word": "The crystal shatters!",
	"head": ["head", Vector3(0, -0.6, 3.6)], "core": ["core", Vector3.ZERO], "pull": true, "pulled": 6.5, "lean": 0.32, "tall": 130.0, "start": Vector3(0, 0, 16), "wide": 5.0, "falls": -14.0, "views": scenes(150.0, -100.0),
	"hint": "Its crystals are of the magic it uses. Strike them with a type that beats it, and break two.", "end": "Zênite goes out, one colour at a time"}

func moves() -> Dictionary: return {
	"flames": {"wind": 1.5, "act": 2.6, "tip": "It breathes fire from one side to the other. Run ahead of it, or roll through.", "often": 2, "magic": 0},
	"tide": {"wind": 1.2, "act": 2.8, "tip": "Water comes in rings, and ice breaks up where you stand. Roll through, then move on.", "often": 2, "magic": 1},
	"thorns": {"wind": 1.4, "act": 2.4, "tip": "Thorns grow across the floor towards you. Step out of their lanes.", "often": 2, "magic": 2},
	"storm": {"wind": 1.0, "act": 2.8, "tip": "Lightning follows you. Do not stop, and do not run in a circle.", "often": 2, "magic": 3},
	"claws": {"wind": 1.4, "act": 2.3, "tip": "Its claws come down on you, one after the other."},
	"wings": {"wind": 1.7, "act": 2.0, "tip": "Its wings beat down left and right, and then the middle. Change over in between!"},
	"both": {"wind": 1.9, "act": 2.3, "tip": "Two magics at once! Each takes one half of the floor, and then they change places.", "late": true},
	"all": {"wind": 3.0, "act": 1.1, "tip": "Every magic at once! Only the three gaps are safe.", "late": true}}

func seal_at(s: String) -> Vector3: return Field.AT + CRYSTALS[s]
func prop(s: String) -> Node3D:
	var n := Node3D.new()
	var light := shine("ff6a3a", 1.1)
	glass[s] = light
	for k in 6:
		var tall_: float = [5.2, 3.4, 2.8, 3.8, 2.4, 3.0][k]
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.0
		m.mesh.bottom_radius = 0.75 if k == 0 else 0.5
		m.mesh.height = tall_
		m.mesh.radial_segments = 5
		m.mesh.rings = 0
		m.material_override = light if k % 2 == 0 else paint("3c3264", Color(0.46, 0.38, 0.70))
		var a := k * 1.25
		var out := 0.0 if k == 0 else 1.1
		m.position = Vector3(sin(a) * out, tall_ * 0.46, cos(a) * out)
		m.rotation = Vector3(0.35 * cos(a) * signf(out), 0, -0.35 * sin(a) * signf(out))
		n.add_child(m)
	return n

func _matter(look: String, p: Vector3, size: float, d: Dictionary) -> void:
	match look:
		"fire":
			game.fx.flame(p, 0.5 + 0.1 * size, 1.3)
			game.fx.burst(p + Vector3(0, 0.4, 0), Color("ffb04a"), 9, 6.0, 0.13)
		"leaf":
			game.fx.burst(p + Vector3(0, 0.4, 0), Color("86d870"), 12, 7.0, 0.14)
			var thorn := shard(1.2 + 0.2 * size, "4c8a4a")
			thorn.scale = Vector3(0.6, 2.0, 0.6)
			game.fx._keep(thorn, 1.1, func(q, t): q.position = p + Vector3(0, lerpf(-3.0, 1.0, smoothstep(0.0, 0.12, t)) - 4.0 * smoothstep(0.7, 1.0, t), 0))
		_: super._matter(look, p, size, d)

func _use(k: int) -> void:
	magic = k
	body.magic = k
	me.tint = Color(body.KINDS[k])
	me.look = LOOKS[k]
	for s in seals: limbs[s].kind.type = TYPES[k]
	limbs.head.kind.type = TYPES[k]

func _show(d: Dictionary) -> void:                # colossus.gd only knows the sounds of its own kinds of matter
	var was: String = d.look
	if not was in ["fire", "leaf"]: return super._show(d)
	d.look = "stone" if was == "leaf" else "light"
	super._show(d)
	for k in 3:
		var p: Vector3 = d.p
		match d.kind:
			"circle": p = d.p + Vector3.FORWARD.rotated(Vector3.UP, k * 2.1) * d.r * 0.5
			"lane": p = ground(d.p + d.along * (0.25 + 0.25 * k))
			"fan": p = ground(d.p + Vector3(sin(d.turn), 0, cos(d.turn)) * lerpf(d.r0, d.r, 0.45 + 0.2 * k))
			"flood": p = ground(Field.AT + Vector3(randf_range(-30, 30), 0, randf_range(-30, 30)))
		_matter(was, p, 3.0, d)

func begin(m: String) -> void:
	if attacks[m].has("magic"): _use(attacks[m].magic)
	elif m in ["claws", "wings"]: _use((magic + randi_range(1, 3)) % 4)
	match m:
		"flames":
			turn = -1.0 if here().x > 0.0 else 1.0
			var o := Field.AT + Vector3(0, 0, -50)
			for k in 13:
				var a := turn * lerpf(0.95, -0.95, k / 12.0)
				fan(o, a, 0.085, 10.0, 92.0, 1.5 + k * 0.16, 22.0, {"look": "fire", "then": func(): if going("flames"): game.fx.beam(body.place("jaw", Vector3(0, 0, 1.2)), o + Vector3(sin(a), 0, cos(a)) * 52.0, Color("ffb04a"), 3.0)})
			if second: ripple(o, 10.0, 90.0, 15.0, 3.0)
		"tide":
			for k in (2 if not second else 3): ripple(Field.AT + Vector3(0, 0, -34), 4.0, 78.0, 17.0, 1.2 + k * 1.0)
			for k in 4: then(m, 0.5 + k * 0.6, func(): circle(ahead(0.4), 4.2, 1.1, 16.0, {"look": "ice"}))
		"thorns": for k in (4 if not second else 6): then(m, k * 0.36 + 0.02, func():
			var a := randf() * PI
			across(ahead(0.3), Vector3(sin(a), 0, cos(a)), 3.4, 1.35, 20.0, {"look": "leaf"}))
		"storm": for k in (12 if not second else 16): then(m, k * 0.2, func():
			var p := ahead(0.5) if k % 2 == 0 else ground(game.hero.position + Vector3(randfn(0, 8), 0, randfn(0, 8)))
			circle(p, 3.0, 1.0, 15.0, {"look": "bolt"}))
		"claws": for k in (2 if not second else 3): then(m, k * 0.8 + 0.02, func():
			var p := ahead(0.35)
			blow(p, 7.0, 1.38, 24.0, "l" if k % 2 == 0 else "r")
			ripple(p, 7.0, 40.0, 14.0, 1.7))
		"wings":
			for x in [-1.0, 1.0]: lane(Field.AT + Vector3(x * 25.0, 0, -40), Vector3(0, 0, 80), 15.5, 1.7, 26.0, {"push": 12.0})
			lane(Field.AT + Vector3(0, 0, -40), Vector3(0, 0, 80), 9.0, 2.9, 26.0)
		"both":
			_use(randi() % 4)
			other = (magic + randi_range(1, 3)) % 4
			var first := 1.0 if here().x > 0.0 else -1.0
			for k in 2:
				fan(Field.AT, (first if k == 0 else -first) * PI / 2, PI / 2, 0.0, reach() + 2.0, 1.9 + k * 1.3, 27.0, {"look": LOOKS[magic if k == 0 else other]})
				for j in 3: circle(round_at(randf() * TAU, randf_range(6.0, 30.0)), 5.0, 1.9 + (1 - k) * 1.3, 17.0, {"look": LOOKS[other if k == 0 else magic]})
		"all": flood(havens(), 3.0, 39.0)

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var beat := 0.0
	var gape := 0.1
	rest_(["l", "r", "neck"])
	if on: match move:
		"flames":
			gape = hump(t, 0.4, 1.4, 3.5, 4.0)
			var a := turn * lerpf(0.95, -0.95, clampf((t - 1.5) / 1.92, 0.0, 1.0))
			lead("neck", NECK, Vector3(0, 0, 1.0), Field.AT + Vector3(sin(a) * 26.0, 34.0, -50.0), hump(t, 0.4, 1.4, 3.5, 4.1), 20.0)
		"tide": gape = 0.6 * hump(t, 0.2, 1.0, 3.0, 3.8)
		"storm": beat = 0.35 * sin(t * 7.0)
		"claws":
			bow = 0.8
			for b in blows: if clock - b[1] < b[3] + 1.2: strike(b[2], PAWS[b[2]], Vector3(0, -1.6, 2.4), b, 44.0, 1.0)
		"wings":
			beat = swing(t, 1.7, 0.8)
			bow = 0.5 * hump(t, 1.3, 1.7, 3.0, 3.7)
		"both":
			beat = 0.7 * sin(t * 2.6)
			gape = 0.8
			if fmod(t, 0.4) < dt: body.magic = other if body.magic == magic else magic
		"all":
			beat = -0.6 * hump(t, 0.4, 2.6, 2.85, 3.0)
			gape = hump(t, 0.6, 2.4, 3.2, 4.0)
			body.magic = int(t * 7.0) % 4
	elif body.magic != magic: body.magic = magic
	for s in glass: glass[s].set_shader_parameter("tint", body.shown)
	stage.floor_.set_shader_parameter("glow", body.shown)
	stage.floor_.set_shader_parameter("burn", 1.0 if second else 0.3)
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.beat = near_to(body.beat, beat, 9.0, dt)
	body.gape = near_to(body.gape, maxf(gape, 0.5 * low), 9.0, dt)
	body.bare = near_to(body.bare, 1.0 if second and low > 0.0 else (0.35 if second else 0.0), 5.0, dt)
	body.shrunk = near_to(body.shrunk, low if second else 0.0, 6.0, dt)
	pull()
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0) * (1.0 - low), 1.5, dt)

func tip() -> String:
	if state == "walk" and not game.over: return "It uses %s now. Strike the crystals with what beats it." % TYPES[magic]
	return super.tip()
