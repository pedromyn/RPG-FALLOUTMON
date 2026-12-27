extends "res://action/pocket.gd"
## Oco, whom Sachi lets in through the dead Champion: hunger with nothing round it but bones. Dozens of eyes jostle behind its ribs, and it only strikes at what they see.
## Three of them have rolled out on to the floor. Close one and it goes blind on that side: as long as you stand there it strikes where it saw you last. Close two and it falls.

const LOOSE := {"eye_l": Vector3(-20, 0, 2), "eye_m": Vector3(0, 0, -16), "eye_r": Vector3(20, 0, 2)}
const SIDE := 7.5            # how far from the middle its sides begin
const NECK := ["neck0", "neck1", "head"]
const RUSH := 105.0
var shades := {}             # the blind ground: eye: mesh
var saw := Vector3.ZERO
var line := 0.0
var aimed := Vector3.ZERO

func who() -> Dictionary: return {"who": "oco", "body": "oco", "scale": 13.0, "home": Vector3(0, 0, -112), "life": 3300.0, "look": "stone", "tint": Color("ff5a42"), "mood": "bones",
	"name": "Oco", "full": "Oco, the hunger", "by": "the hunger", "aspect": "The largest eye", "open": "Oco, with its ribs open", "of": "it never closed until now",
	"seals": {"eye_l": 2.6, "eye_m": 2.6, "eye_r": 2.6}, "seal": "Rolling eye", "type": "Stone", "hp": 195.0, "need": 2, "word": "The eye closes!", "fist": 4.0, "short": 3.0,
	"head": ["head", Vector3(0, -1.6, 4.2)], "core": ["eye1", Vector3.ZERO], "pull": true, "pulled": 6.0, "lean": 0.5, "tall": 145.0, "start": Vector3(0, 0, 16), "wide": 5.0, "falls": -14.0, "roams": true, "views": scenes(150.0, -90.0),
	"hint": "Close one of its three eyes on the floor, and it no longer sees that side. Close two and it falls.", "end": "Oco is full"}

func moves() -> Dictionary: return {
	"bite": {"wind": 1.5, "act": 2.5, "tip": "It bites where it sees you. Run, or stand on the side where it is blind.", "often": 2},
	"stare": {"wind": 1.2, "act": 2.7, "tip": "All its eyes look at you, and what they see burns. Keep moving sideways.", "often": 2},
	"tail": {"wind": 1.6, "act": 2.2, "tip": "Its tail comes round over the whole floor. Go to where it has already been."},
	"stamp": {"wind": 1.2, "act": 2.5, "tip": "It stamps. Roll through each ring."},
	"spill": {"wind": 1.0, "act": 2.7, "tip": "Eyes fall out of its ribs. Do not be where they burst."},
	"charge": {"wind": 1.6, "act": 4.6, "tip": "It charges! Get out of its way.", "late": true},
	"feast": {"wind": 3.0, "act": 1.1, "tip": "It eats everything it sees. Stand in one of the three shadows!", "late": true}}

func _ready() -> void:
	super._ready()
	for s in LOOSE:
		var m := MeshInstance3D.new()
		m.mesh = PlaneMesh.new()
		m.mesh.size = Vector2(SIDE * 2.0 if s == "eye_m" else 30.0, 72.0)
		var p := StandardMaterial3D.new()
		p.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		p.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		p.albedo_color = Color(0.30, 0.62, 0.80, 0.0)
		m.material_override = p
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		add_child(m)
		m.global_position = Field.AT + Vector3({"eye_l": -22.5, "eye_m": 0.0, "eye_r": 22.5}[s], 0.05, 0)
		shades[s] = m

func seal_at(s: String) -> Vector3: return Field.AT + LOOSE[s]

func prop(_s: String) -> Node3D:
	var n := Node3D.new()
	var ball := MeshInstance3D.new()
	ball.mesh = SphereMesh.new()
	ball.mesh.radius = 2.1
	ball.mesh.height = 4.2
	ball.mesh.radial_segments = 20
	ball.mesh.rings = 10
	ball.material_override = paint("a5141f", Color(0.52, 0.30, 0.46))
	ball.position.y = 2.0
	n.add_child(ball)
	for k in 2:
		var ring := MeshInstance3D.new()
		ring.mesh = SphereMesh.new()
		ring.mesh.radius = [1.25, 0.62][k]
		ring.mesh.height = [1.1, 0.9][k]
		ring.mesh.radial_segments = 18
		ring.mesh.rings = 6
		ring.material_override = shine("ff4a32", 1.15) if k == 0 else paint("14060c")
		ring.rotation.x = PI / 2
		ring.position = Vector3(0, 0, [1.75, 2.05][k])
		ball.add_child(ring)
	for k in 5: n.add_child(_box(Vector3(0.5, 0.4, 2.4), Vector3(sin(k * 1.3) * 1.6, 0.2, -1.6 - 0.5 * cos(k * 2.0)), paint("b3222e", Color(0.52, 0.28, 0.46)), Vector3(0, k * 1.3 - 2.0, 0)))
	n.set_meta("ball", ball)
	return n

## Which eye watches this place.
func watched(p: Vector3) -> String:
	var x := p.x - Field.AT.x
	return "eye_m" if absf(x) < SIDE else ("eye_l" if x < 0.0 else "eye_r")
func sees(p: Vector3) -> bool: return broken == 0 or limbs[watched(p)].hp > 0.0
## Where it believes you will be.
func eye(t: float) -> Vector3: return ahead(t) if sees(game.hero.position) else saw

func begin(m: String) -> void:
	match m:
		"bite": for k in (2 if not second else 3): then(m, k * 0.95 + 0.02, func():
			var p := eye(0.4)
			blow(p, 8.5, 1.48, 27.0, "head")
			if second: ripple(p, 8.0, 40.0, 15.0, 1.75))
		"stare": for k in (4 if not second else 6): then(m, k * 0.42 + 0.02, func():
			var o := Field.AT + Vector3(0, 0, -50)
			var p := eye(0.5) - o
			var a := atan2(p.x, p.z)
			for j in [-1, 0, 1]: fan(o, a + j * 0.34, 0.075, 8.0, 92.0, 1.2, 18.0, {"look": "light", "then": func(): if going("stare"): game.fx.beam(body.place("eye%d" % randi_range(0, 9)), o + Vector3(sin(a + j * 0.34), 0, cos(a + j * 0.34)) * randf_range(44.0, 66.0), me.tint, 2.0)}))
		"tail": for k in 3: lane(Field.AT + Vector3(-40, 0, (k - 1) * 25.0), Vector3(80, 0, 0), 12.6, 1.6 + k * 0.55, 24.0, {"push": 9.0})
		"stamp": for k in (2 if not second else 3): ripple(Field.AT + Vector3(-14 if k % 2 == 0 else 14, 0, -36), 4.0, 80.0, 18.0, 1.2 + k * 0.8)
		"spill": for k in (6 if not second else 9): then(m, k * 0.3, func():
			var p := eye(0.55) if k % 3 != 2 else ground(eye(0.0) + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)))
			throw(body.place("eye%d" % (k * 3)), p, 1.2, shard(2.6, "ff4a32", true), 10.0)
			circle(p, 3.8, 1.2, 16.0))
		"charge":
			line = clampf(eye(0.3).x - Field.AT.x, -24.0, 24.0)
			lane(Field.AT + Vector3(line, 0, -40), Vector3(0, 0, 80), 10.5, 1.6 + 0.85, 32.0, {"push": 14.0})
			then(m, 1.9, func():
				for x in [-1.0, 1.0]: for k in 4: circle(Field.AT + Vector3(line + x * 17.0, 0, -27.0 + k * 18.0), 6.5, 1.1 + k * 0.1, 17.0))
		"feast": flood(havens(), 3.0, 38.0, {"look": "shade"})

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.0
	var gape := 0.25
	var stride := 0.0
	rest_(["head", "tail"])
	if sees(game.hero.position): saw = ground(game.hero.position)
	if on: match move:
		"bite":
			bow = 0.5
			gape = 0.9
			for b in blows: if clock - b[1] < b[3] + 1.2:
				strike("head", NECK, Vector3(0, -1.7, 4.3), b, 60.0, 1.0)
				if clock - b[1] > b[3] and clock - b[1] < b[3] + 0.5: gape = 0.0
		"stare": bow = -0.2
		"tail":
			var u := clampf((t - 1.2) / 1.5, 0.0, 1.0)
			lead("tail", ["tail0", "tail1", "tail2", "tail3"], Vector3(1.0, 0, -2.0), Field.AT + Vector3(lerpf(40.0, -40.0, u), 4.0, lerpf(-34.0, 30.0, u)), hump(t, 0.2, 1.2, 2.8, 3.7))
			bow = 0.3
		"stamp":
			stride = 1.0
			bow = 0.2
		"spill": gape = 0.6
		"charge":
			stride = 1.6
			bow = 0.35
			gape = 0.8
			var z := home.z - 16.0 * hump(t, 0.2, 1.3, 1.4, 1.6) + maxf(t - 1.6, 0.0) * RUSH
			if z > 130.0: z = lerpf(home.z - 130.0, home.z, smoothstep(4.0, 6.0, t))
			position = Vector3(near_to(position.x, Field.AT.x + (line if t < 3.9 else 0.0), 5.0, dt), Field.AT.y, Field.AT.z + z)
			if t > 1.6 and t < 3.6 and fmod(t, 0.22) < dt: game.shake(0.45)
		"feast": gape = 0.25 + 0.75 * hump(t, 0.3, 2.0, 2.95, 3.0)
	if state in ["split", "fall"]: gape = 0.8
	body.bow = near_to(body.bow, bow, 5.0, dt)
	body.gape = near_to(body.gape, gape, 14.0, dt)
	body.stride = near_to(body.stride, stride, 5.0, dt)
	body.sway = near_to(body.sway, clampf((saw.x - Field.AT.x) * 0.03, -1.0, 1.0) * (1.0 - low), 1.5, dt)
	body.gaze = body.gaze.lerp(Vector2(clampf((saw.x - Field.AT.x) * 0.05, -1.0, 1.0), -0.6), 1.0 - exp(-4.0 * dt))
	pull()
	var names := LOOSE.keys()
	for i in body.EYES: body.shut[i] = near_to(body.shut.get(i, 0.0), 1.0 if limbs.has(names[i % 3]) and limbs[names[i % 3]].hp <= 0.0 and fighting() else 0.0, 5.0, dt)
	for s in shades:
		var blind: bool = limbs[s].hp <= 0.0 and fighting()
		var c: Color = shades[s].material_override.albedo_color
		c.a = near_to(c.a, 0.20 if blind else 0.0, 4.0, dt)
		shades[s].material_override.albedo_color = c
		shades[s].visible = c.a > 0.01
		if props.has(s):
			var to := saw - seal_at(s)
			props[s].rotation.y = lerp_angle(props[s].rotation.y, atan2(to.x, to.z), 1.0 - exp(-3.0 * dt))
			props[s].get_meta("ball").position.y = 2.0 + 0.12 * sin(clock * 3.0 + hash(s) % 7)

func tip() -> String:
	if fighting() and broken > 0 and not sees(game.hero.position) and state == "walk": return "It cannot see you here."
	return super.tip()
