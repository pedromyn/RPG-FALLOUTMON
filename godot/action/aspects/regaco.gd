extends "res://action/colossus.gd"
## Regaco, Chesed, in the square of Mercy: a toad that gives without end. It leaps, sings and catches with its tongue; and it holds a light out to you as well, which really does heal. Its gifts are the only safe places when it gives too much.

var to_ := Vector3.ZERO
var tongue: MeshInstance3D
var lick := Vector3.ZERO
var gifts: Array = []        # [place, node, seconds left]

func who() -> Dictionary: return {"who": "regaco", "body": "regaco", "scale": 3.4, "home": Vector3(0, 0, -15), "life": 3200.0, "look": "water", "tint": Color("8fffd8"),
	"name": "Regaço", "full": "Regaço, who gives without end", "by": "who gives without end", "aspect": "Chesed", "open": "Chesed, the Mercy", "of": "the Mercy",
	"seals": {"hand_l": 2.6, "hand_r": 2.6}, "seal": "Its giving hand", "type": "Tide", "hp": 230.0, "need": 1, "word": "Its hand opens!",
	"head": ["head", Vector3(0, -0.3, 1.9)], "core": ["body", Vector3(0, 0.3, 2.4)], "lean": 0.12, "tall": 13.0, "start": Vector3(0, 0, 18),
	"hint": "Strike one of its hands. And take the light it holds out to you: it heals.", "end": "Regaço closes its eyes"}

func moves() -> Dictionary: return {
	"leap": {"wind": 1.5, "act": 1.4, "tip": "It leaps onto you. Run, then roll through the ring!", "often": 2},
	"tongue": {"wind": 1.2, "act": 1.0, "tip": "Its tongue shoots straight ahead. Step aside!", "near": 8.0},
	"song": {"wind": 1.3, "act": 2.2, "tip": "Its song goes outward in rings. Come closer behind each one."},
	"gift": {"wind": 1.0, "act": 1.0, "tip": "It holds out a light. Take it: it heals you."},
	"young": {"wind": 1.0, "act": 2.0, "tip": "Its young rain down. Keep moving."},
	"flood": {"wind": 2.7, "act": 0.9, "tip": "It gives too much, and everything drowns. Stand in one of its lights!", "late": true}}

func _ready() -> void:
	tongue = _glow(CylinderMesh.new(), Color("ff7aa0"), 0.9)
	tongue.material_override = Looks.toon({"tint": Color("ff7aa0"), "shade": Color(0.70, 0.44, 0.72), "gloss": 0.6}, false)
	tongue.mesh.top_radius = 1.0
	tongue.mesh.bottom_radius = 0.55
	tongue.mesh.height = 1.0
	tongue.visible = false
	super._ready()

func _tongue(a: Vector3, b: Vector3) -> void:
	var d := b - a
	tongue.visible = d.length() > 0.5
	if not tongue.visible: return
	var y := d.normalized()
	var x := y.cross(Vector3.UP).normalized()
	tongue.global_transform = Transform3D(Basis(x, y, x.cross(y)) * Basis.from_scale(Vector3(1, d.length(), 1)), (a + b) * 0.5)

func seal_at(s: String) -> Vector3:
	var p: Vector3 = body.place(s, Vector3(0, 0, 0.2))
	return Vector3(p.x, p.y - 1.5, p.z)

func give(p: Vector3) -> void:
	var n := shard(1.2, "8fffd8", true)
	game.fx.add_child(n)
	n.position = p + Vector3(0, 1.4, 0)
	gifts.append([p, n, 7.0])

func begin(m: String) -> void:
	match m:
		"leap":
			to_ = ground(Field.AT + here().limit_length(reach() - 8.0))
			circle(to_, 10.0, 1.95, 27.0)
			ripple(to_, 9.0, 40.0, 17.0, 2.35)
		"tongue":
			lick = flat(game.hero.position - position).normalized()
			facing = atan2(lick.x, lick.z)
			lane(position + lick * 6.0, lick * 34.0, 2.6, 1.2, 24.0)
			if second: for s in [0.5, -0.5]: lane(position + lick * 6.0, lick.rotated(Vector3.UP, s) * 34.0, 2.6, 1.85, 20.0)
		"song":
			for k in 4: circle(position, [13.0, 22.0, 31.0, 44.0][k], 1.3 + 0.55 * k, 19.0, {"hole": [0.0, 13.0, 22.0, 31.0][k]} if k > 0 else {})
		"gift": game.later(1.0, func(): if state in ["wind", "act"]: give(ground(position + forward() * 15.0)))
		"young": for k in 9: game.later(k * 0.2, func():
			if move != "young" or not state in ["wind", "act"]: return
			var p := ahead(0.5) if k % 3 == 0 else ground(game.hero.position + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10)))
			throw(body.place("body", Vector3(0, 1.6, -0.8)), p, 1.2, shard(1.3, "a8ffe0", true), 7.0)
			circle(p, 3.0, 1.2, 15.0))
		"flood":
			var a := randf() * TAU
			var safe := []
			for k in 3:
				var p := ground(Field.AT + Vector3(sin(a + k * TAU / 3.0), 0, cos(a + k * TAU / 3.0)) * 17.0)
				if flat(p - position).length() < 11.0: p = ground(position + flat(p - position).normalized() * 14.0)
				safe.append([p, 4.5])
				give(p)
			flood(safe, 2.7, 34.0)

func stroll(dt: float) -> void:
	if state == "walk":
		var to := flat(game.hero.position - position)
		facing = rotate_toward(facing, atan2(to.x, to.z), dt * 0.8)
	if move == "leap" and state in ["wind", "act"]:
		var t: float = timer + (1.5 if state == "act" else 0.0)
		var u := clampf((t - 1.2) / 0.75, 0.0, 1.0)
		if u > 0.0 and u <= 1.0:
			position = from.lerp(to_, smoothstep(0.0, 1.0, u))
			position.y = Field.AT.y + 13.0 * 4.0 * u * (1.0 - u) * 0.6
			var w := flat(to_ - from)
			if w.length() > 2.0: facing = rotate_toward(facing, atan2(w.x, w.z), dt * 4.0)
	else: position.y = Field.AT.y

func tick(dt: float) -> void:
	super.tick(dt)
	for g in gifts.duplicate():
		g[2] -= dt
		g[1].position.y = 1.4 + 0.25 * sin(clock * 3.0)
		g[1].rotation.y += dt * 2.0
		if flat(g[0] - game.hero.position).length() < 1.8 and game.hero.hp > 0.0 and not game.over:
			game.hero.hp = minf(game.hero.hp + 25.0, 100.0)
			game.fx.ring(g[0] + Vector3(0, 0.2, 0), me.tint, 3.0)
			game.fx.burst(game.hero.position + Vector3(0, 1.0, 0), me.tint, 16, 4.0, 0.10)
			game.sound("heal", -4.0)
			g[2] = 0.0
		if g[2] <= 0.0:
			g[1].queue_free()
			gifts.erase(g)

func leave() -> void:
	for g in gifts: g[1].queue_free()
	gifts.clear()
	super.leave()

func pose(t: float, dt: float) -> void:
	var gape := 0.0
	var give_ := 0.0
	var hop := 0.0
	var rage := 0.0
	if move != "tongue" or not state in ["wind", "act"]: tongue.visible = false
	if state in ["wind", "act"]: match move:
		"leap": hop = smoothstep(0.1, 1.0, t) if t < 1.2 else (-1.0 if t < 1.8 else 0.9 * (1.0 - smoothstep(1.95, 2.6, t)))
		"tongue":
			gape = 0.5 * hump(t, 0.2, 1.0, 1.1, 1.3)
			rage = 1.0
			hop = 0.5 * hump(t, 0.2, 1.0, 1.1, 1.3)
			var out := pow(clampf((t - 1.02) / 0.18, 0.0, 1.0), 2.0) * (1.0 - smoothstep(1.4, 1.75, t))
			if out > 0.02:
				var a: Vector3 = body.place("head", Vector3(0, -0.45, 1.9))
				_tongue(a, a.lerp(position + lick * 38.0 + Vector3(0, 0.8, 0), out))
			else: tongue.visible = false
		"song":
			gape = absf(sin((t - 0.2) * PI / 1.1)) if t > 0.2 else 0.0
			rage = 0.4
		"gift": give_ = hump(t, 0.1, 0.8, 1.4, 2.0)
		"young": hop = 0.4 * sin(t * 9.0)
		"flood":
			give_ = hump(t, 0.2, 1.6, 2.8, 3.5)
			gape = hump(t, 1.2, 2.4, 2.8, 3.4)
	body.gape = near_to(body.gape, gape, 14.0, dt)
	body.give = near_to(body.give, give_, 8.0, dt)
	body.hop = near_to(body.hop, hop, 24.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)

func pillars() -> Array: return [[position, 8.0]] if position.y < Field.AT.y + 1.0 else []
