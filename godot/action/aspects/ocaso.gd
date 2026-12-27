extends "res://action/last.gd"
## Ocaso, the last fight before "Destroy everything": a whale a kilometre long whose body is the universe. It came because you called it. It breaks worlds and halos over you, and it breathes in.
## Pieces of three broken worlds lie on the floor, and it lives on their embers. Put out two, and its heart, the last sun, sinks out of its mouth.

const COALS := {"coal_l": Vector3(16, 0, 2), "coal_m": Vector3(0, 0, -14), "coal_r": Vector3(-16, 0, 2)}
var pull := 0.0
var strip := 1.0
var hung := 4.3              # how many units lower it hangs than it was drawn
var down_at := Vector3(0, 0, -15)

func who() -> Dictionary: return {"who": "ocaso", "body": "ocaso", "scale": 45.0, "home": Vector3(0, 0, -345), "life": 4400.0, "look": "stone", "tint": Color("ff7a48"), "mood": "dusk",
	"name": "Ocaso", "full": "Ocaso, whom you called", "by": "whom you called", "aspect": "The last sun", "open": "Ocaso, with its throat open", "of": "in its throat",
	"seals": {"coal_l": 2.5, "coal_m": 2.5, "coal_r": 2.5}, "seal": "Piece of a broken world", "type": "Ember", "hp": 220.0, "need": 2, "word": "The ember goes out!",
	"head": ["sun", Vector3.ZERO], "core": ["sun", Vector3.ZERO], "lean": 0.0, "tall": 200.0, "start": Vector3(0, 0, 18), "wide": 4.6,
	"views": {"come": [Vector3(30, 2, 34), Vector3(18, 6, 60), Vector3(0, 60, -200), Vector3(0, 150, -300)], "split": [Vector3(-60, 40, 60), Vector3(-30, 70, 40), Vector3(0, 130, -260), Vector3(0, 120, -200)], "end": [Vector3(-26, 8, 42), Vector3(-18, 12, 40), Vector3(0, 12, -20), Vector3(0, 60, -100)]},
	"hint": "Three pieces of broken worlds still glow on the floor. Put out two of them.", "end": "Ocaso goes down"}

func moves() -> Dictionary: return {
	"world": {"wind": 1.6, "act": 2.0, "tip": "It breaks a world over you. Get far away, then watch where its pieces land.", "often": 2},
	"halos": {"wind": 1.4, "act": 1.8, "tip": "Broken halos cut across the floor. Step out of their lanes.", "often": 2},
	"breath": {"wind": 2.9, "act": 1.2, "tip": "It breathes in! Run away from its mouth, and do not stop."},
	"song": {"wind": 1.2, "act": 3.0, "tip": "It sings. Three rings come from its mouth: roll through each of them."},
	"fins": {"wind": 1.6, "act": 2.2, "tip": "Its fin sweeps the floor from one side to the other. Go to where it has already been."},
	"teeth": {"wind": 2.8, "act": 1.2, "tip": "Its teeth come down everywhere. Stand in a gap between them!", "late": true},
	"stars": {"wind": 1.0, "act": 3.0, "tip": "The stars fall. Keep running, and change direction.", "late": true},
	"spiral": {"wind": 1.5, "act": 2.6, "tip": "A galaxy turns on the floor. Run round with it, in the gap between its arms.", "late": true}}

func seal_at(s: String) -> Vector3: return Field.AT + COALS[s]

func pillars() -> Array: return COALS.keys().filter(func(s): return limbs[s].hp > 0.0).map(func(s): return [seal_at(s), 3.0]) if fighting() else []

## A piece of a world: a dark shell, broken open, over an ember.
func prop(s: String) -> Node3D: return _piece(2.3, hash(s))
func _piece(size: float, seed_: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var n := Node3D.new()
	var hot := MeshInstance3D.new()
	hot.mesh = SphereMesh.new()
	hot.mesh.radius = size * 0.72
	hot.mesh.height = size * 1.44
	hot.mesh.radial_segments = 14
	hot.mesh.rings = 7
	hot.material_override = Looks.shader("glow.gdshader", {"tint": Color("ff6a34"), "power": 1.25})
	n.add_child(hot)
	var shell := Looks.toon({"tint": Color("4c4a5e"), "shade": Color(0.48, 0.44, 0.66), "rim": 0.3}, false)
	for k in 7:
		var way := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = size * 0.62
		m.mesh.height = size * 0.9
		m.mesh.radial_segments = 6
		m.mesh.rings = 2
		m.material_override = shell
		m.transform = Transform3D(Basis(Quaternion(Vector3.UP, way)) * Basis.from_scale(Vector3(1.0, 0.45, 1.0)), way * size * 0.66)
		n.add_child(m)
	return n

func _matter(look: String, p: Vector3, size: float, d: Dictionary) -> void:
	super._matter(look, p, size, d)
	if look == "stone": game.fx.burst(p + Vector3(0, 0.5, 0), Color("ff7a48"), 9, 8.0, 0.14)

func begin(m: String) -> void:
	match m:
		"world":
			var p := ahead(0.4)
			throw(Field.AT + Vector3(randf_range(-40, 40), 130, -90), p, 1.58, _piece(7.0, randi()), 0.0)
			circle(p, 11.0, 1.58, 31.0)
			ripple(p, 10.0, 38.0, 15.0, 1.95)
			then(m, 1.6, func():
				for k in (5 if not second else 7):
					var q := ground(p + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / (5.0 if not second else 7.0) + 0.4) * randf_range(13.0, 19.0))
					throw(p + Vector3(0, 4, 0), q, 1.15, _piece(1.3, k), 9.0)
					circle(q, 4.0, 1.15, 17.0))
		"halos": for k in (3 if not second else 4): then(m, k * 0.45, func():
			var p := ahead(0.3)
			var a := randf() * PI
			var way := Vector3(sin(a), 0, cos(a))
			across(p, way, 3.8, 1.38, 24.0, {"look": "gold"})
			var halo := _halo(6.5)
			halo.rotation = Vector3(PI / 2, 0, 0)
			game.fx._keep(halo, 1.75, func(q, t):
				var u := clampf((t * 1.75 - 1.0) / 0.72, 0.0, 1.0)
				q.position = p + way * lerpf(-62.0, 62.0, u) + Vector3(0, 1.4 + 26.0 * (1.0 - smoothstep(0.0, 0.5, t)), 0)
				q.rotation = Vector3(0.12, t * 20.0, 0)))
		"breath": circle(Field.AT + Vector3(0, 0, -34), 41.0, 2.9, 38.0, {"look": "shade"})
		"song": for k in 3: ripple(Field.AT + Vector3(0, 0, -36), 4.0, 78.0, 18.0, 1.0 + k * (1.05 if not second else 0.85))
		"fins":
			strip = 1.0 if here().x > 0.0 else -1.0
			for k in 3: lane(Field.AT + Vector3(strip * (1 - k) * 25.0, 0, -40), Vector3(0, 0, 80), 12.6, 1.6 + k * 0.62, 26.0, {"push": 9.0, "look": "shade"})
		"teeth":
			var a := randf() * TAU
			var gaps := []
			for k in 3: gaps.append([ground(Field.AT + Vector3(sin(a + k * 2.1), 0, cos(a + k * 2.1)) * [9.0, 19.0, 28.0][k]), 5.0])
			flood(gaps, 2.8, 40.0)
			for k in 26:
				var p := ground(Field.AT + Vector3.FORWARD.rotated(Vector3.UP, k * 2.4) * reach() * sqrt((k + 0.5) / 26.0))
				if gaps.any(func(g): return flat(g[0] - p).length() < 7.0): continue
				var tooth := shard(3.4, "f6f0ea")
				tooth.scale = Vector3(1, 3.4, 1)
				game.fx._keep(tooth, 3.7, func(q, t): q.position = p + Vector3(0, lerpf(60.0, 3.0, pow(clampf((t * 3.7 - 1.9) / 0.9, 0.0, 1.0), 3.0)) - 24.0 * smoothstep(0.86, 1.0, t), 0))
		"stars": for k in 16: then(m, k * 0.17, func():
			var p := ahead(0.6) if k % 3 == 0 else ground(game.hero.position + Vector3(randfn(0, 9), 0, randfn(0, 9)))
			throw(p + Vector3(-18, 60, -30), p, 1.15, shard(1.4, "fff0e0", true), 0.0)
			circle(p, 3.0, 1.15, 15.0, {"look": "light"}))
		"spiral":
			var a := atan2(here().x, here().z) + 0.75
			for k in 12: for j in 3: fan(Field.AT, a + j * TAU / 3.0 + k * 0.19, 0.12, 5.0, reach() + 1.0, 1.5 + k * 0.17, 21.0, {"look": "light" if j == 0 else "shade"})

func _halo(r: float) -> Node3D:
	var n := Node3D.new()
	var paint := Looks.toon({"tint": Color("a8804c"), "shade": Color(0.60, 0.48, 0.60), "rim": 0.4}, false)
	for k in 13:                                           # a part of it is missing
		var t := k * 0.40
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(r * 0.42, 0.7, 0.7) if k % 2 == 0 else Vector3(r * 0.42, 0.7, 1.9)
		m.material_override = paint
		m.position = Vector3(sin(t), 0, cos(t)) * r
		m.rotation.y = t
		n.add_child(m)
	return n

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var gape := 0.0
	var turn := 0.0
	var burst := 0.0
	var lower := 0.0
	var draw := 0.0
	if on: match move:
		"world":
			burst = hump(t, 0.2, 1.0, 1.8, 3.4)
			bow = -0.3 * hump(t, 0.1, 0.9, 1.4, 1.7)
		"halos": turn = 0.7 * sin(t * 2.2)
		"breath":
			gape = hump(t, 0.1, 0.8, 2.9, 3.2)
			lower = 0.8 * gape
			draw = hump(t, 0.5, 1.2, 2.8, 2.9)
		"song": gape = 0.35 * hump(t, 0.2, 0.8, 3.4, 4.0)
		"fins":
			turn = strip * lerpf(1.0, -1.0, smoothstep(1.3, 3.0, t)) * hump(t, 0.2, 1.3, 3.0, 3.8)
		"teeth":
			gape = hump(t, 0.1, 1.4, 2.6, 2.8)
			lower = 1.4 * hump(t, 0.6, 2.7, 3.0, 4.0)
			bow = 0.7 * hump(t, 0.6, 2.7, 3.0, 4.0)
		"stars", "spiral":
			gape = 0.5 * hump(t, 0.1, 0.8, 3.0, 4.0)
			turn = 0.5 * sin(t * 1.6)
	pull = draw
	if draw > 0.0:                                         # it draws you towards its mouth, and dust with you
		for q in [game.hero, game.partner]: q.position = game.world.settle(q.position + (Field.AT + Vector3(0, 0, -44) - q.position).normalized() * Vector3(1, 0, 1) * draw * 3.2 * dt, 0.32)[0]
		if randf() < dt * 26.0:
			var p := ground(Field.AT + Vector3(randf_range(-34, 34), 0, randf_range(-10, 34))) + Vector3(0, randf_range(0.5, 5.0), 0)
			game.fx.beam(p, p + (Field.AT + Vector3(0, 40, -120) - p).normalized() * randf_range(6.0, 14.0), Color("f0d8d0"), 0.16)
	var falls := low if state != "split" else low
	gape = maxf(gape, falls)
	body.gape = near_to(body.gape, gape, 9.0, dt)
	body.bow = near_to(body.bow, bow + 0.25 * falls, 4.0, dt)
	body.turn = near_to(body.turn, turn, 4.0, dt)
	body.burst = near_to(body.burst, burst, 5.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.012, -0.4, 0.4), 1.2, dt)
	body.sink = near_to(body.sink, hung + lower + 0.9 * falls, 5.0, dt) if state != "come" or timer > dt * 1.5 else hung
	body.heart = lerpf(1.0, 0.075, falls)
	body.aims["sun"] = {"chain": ["sun"], "tip": ["sun", Vector3.ZERO], "to": Field.AT + down_at + Vector3(0, 3.4, 0), "much": falls, "slack": 9999.0}
	stage.floor_.set_shader_parameter("burn", maxf(burst, 0.6 if second else 0.0))

func _lie(dt: float) -> void: body.animate(dt)          # it does not lie down; only its heart does
