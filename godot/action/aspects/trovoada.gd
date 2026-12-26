extends "res://action/colossus.gd"
## Trovoada, Binah, on the landing before Hong Kong: the dragon as dark as a thundercloud. Lightning, a breath that sweeps, and its whole long body.

var sweep := 1.0
var line := Vector3.ZERO
var out := 0.0               # how far it has dived along its line

func who() -> Dictionary: return {"who": "trovoada", "body": "trovoada", "scale": 3.7, "home": Vector3(0, 0, -19), "life": 3200.0, "look": "bolt", "tint": Color("8fd8ff"),
	"name": "Trovoada", "full": "Trovoada, the storm that remembers", "by": "the storm that remembers", "aspect": "Binah", "open": "Binah, the Understanding", "of": "the Understanding",
	"seals": {"spine8": 2.4, "spine10": 2.4, "spine12": 2.4}, "seal": "Knot of lightning", "type": "Volt", "hp": 175.0, "need": 2, "word": "The knot bursts!",
	"head": ["head", Vector3(0, -0.6, 1.4)], "core": ["head", Vector3(0, -0.6, 1.4)], "lean": 1.15, "tall": 38.0, "start": Vector3(0, 0, 18),
	"hint": "Lightning is knotted round its coils. Break two of the knots.", "end": "Trovoada lets the storm go"}

func moves() -> Dictionary: return {
	"bolts": {"wind": 1.0, "act": 2.3, "tip": "Lightning follows you. Keep running, and change direction.", "often": 2},
	"breath": {"wind": 1.5, "act": 2.0, "tip": "Its breath sweeps from one side to the other. Run the other way, through it."},
	"dive": {"wind": 1.6, "act": 1.8, "tip": "It dives along the line. Get out of its way, to the side!"},
	"coil": {"wind": 1.5, "act": 1.5, "tip": "It strikes the ground with its coils. Get away, then roll through the rings."},
	"wires": {"wind": 1.4, "act": 1.8, "tip": "Lightning jumps along the lines, then across them. Stand in a gap."},
	"cage": {"wind": 1.5, "act": 1.9, "tip": "A cage of lightning. Stay in the middle, then get out.", "late": true},
	"storm": {"wind": 1.4, "act": 3.0, "tip": "The eye of the storm is before it. Follow the ring that stays empty.", "late": true}}

func seal_at(s: String) -> Vector3:
	var p: Vector3 = body.place(s)
	return Vector3(p.x, 0.4, p.z) + forward() * 6.5

func begin(m: String) -> void:
	match m:
		"bolts": for k in (11 if second else 8): game.later(k * 0.24, func(): if move == "bolts" and state in ["wind", "act"]: circle(ahead(0.5) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8))), 3.2, 0.95, 16.0))
		"breath":
			sweep = 1.0 if randf() < 0.5 else -1.0
			for k in 7: fan(position, facing + sweep * (k - 3) * 0.36, 0.2, 5.0, 60.0, 1.5 + k * 0.17, 22.0)
		"dive":
			line = flat(game.hero.position - position).normalized()
			lane(position, line * 60.0, 5.0, 1.75, 28.0)
			if second: for s in [0.45, -0.45]: lane(position, line.rotated(Vector3.UP, s) * 60.0, 2.6, 2.4, 20.0)
		"coil":
			circle(position + forward() * 3.0, 17.0, 1.5, 24.0)
			for k in 2: ripple(position + forward() * 3.0, 15.0, 52.0, 16.0, 1.95 + 0.75 * k)
		"wires":
			var a := randf_range(-0.4, 0.4)
			for k in range(-3, 4):
				across(Field.AT + Vector3.RIGHT.rotated(Vector3.UP, a) * k * 9.0, Vector3.FORWARD.rotated(Vector3.UP, a), 2.0, 1.4, 20.0)
				across(Field.AT + Vector3.FORWARD.rotated(Vector3.UP, a) * k * 9.0, Vector3.RIGHT.rotated(Vector3.UP, a), 2.0, 2.4, 20.0)
		"cage":
			var o := ground(game.hero.position)
			circle(o, 16.0, 1.5, 24.0, {"hole": 4.5})
			circle(o, 5.5, 2.7, 26.0)
		"storm": for k in 4: circle(Field.AT, reach() + 1.0 if k % 2 == 0 else 14.0, 1.4 + 0.85 * k, 24.0, {"hole": 14.0} if k % 2 == 0 else {})

func stroll(dt: float) -> void: if state == "walk": facing = lerp_angle(facing, clampf(here().x * 0.012, -0.4, 0.4), dt * 0.7)

func pose(t: float, dt: float) -> void:
	var gape := 0.0
	var bow := 0.0
	var sway := clampf(_in(game.hero.position).x * 0.03, -0.8, 0.8)
	var wave := 1.0
	var quick := 5.0
	out = 0.0
	if state in ["wind", "act"]: match move:
		"bolts":
			gape = 0.5
			bow = -0.4
		"breath":
			gape = hump(t, 0.9, 1.4, 2.8, 3.2)
			bow = 0.7 * hump(t, 0.3, 1.2, 2.8, 3.4)
			sway = sweep * lerpf(-1.7, 1.7, clampf((t - 1.5) / 1.1, 0.0, 1.0)) * hump(t, 0.2, 1.2, 2.9, 3.4)
			quick = 14.0
			if t > 1.45 and t < 2.7:
				var a: Vector3 = body.place("jaw", Vector3(0, 0, 1.6))
				var way := facing + sweep * lerpf(-3.0, 3.0, clampf((t - 1.5) / 1.02, 0.0, 1.0)) * 0.36
				if fmod(t, 0.05) < dt: game.fx.beam(a, position + Vector3(sin(way), 0, cos(way)) * 36.0, me.tint, 2.4)
		"dive":
			gape = hump(t, 0.8, 1.4, 1.9, 2.4)
			bow = 0.5 * hump(t, 0.3, 1.2, 1.9, 2.6)
			sway = clampf(_in(position + line * 20.0).x * 0.05, -0.8, 0.8)
			out = swing(t, 1.75, 1.5, 0.4)
			wave = 1.0 + 3.0 * hump(t, 1.2, 1.6, 2.2, 3.0)
		"coil":
			out = -0.3 * hump(t, 0.2, 1.2, 1.36, 1.5)
			wave = 1.0 + 4.0 * hump(t, 0.8, 1.4, 1.7, 2.6)
		"wires", "cage", "storm":
			gape = hump(t, 0.3, 1.0, 2.6, 3.6)
			bow = -0.5 * gape
	body.gape = near_to(body.gape, gape, 14.0, dt)
	body.bow = near_to(body.bow, bow, 10.0, dt)
	body.sway = near_to(body.sway, sway, quick, dt)
	body.wave = near_to(body.wave, wave, 8.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, gape * 0.6, 8.0, dt)

## The dive leans the whole dragon forward and carries it along its line.
func _lie(dt: float) -> void:
	super._lie(dt)
	if low > 0.0 or is_zero_approx(out): return
	var way := Basis(Vector3.UP, -facing) * line if move == "dive" else Vector3.FORWARD * 0.0
	var on := maxf(out, 0.0)
	body.rotation.x = 0.95 * on + 0.18 * minf(out, 0.0)
	body.position = way * 12.0 * on + Vector3(0, 3.0 * -minf(out, 0.0) * (3.0 if move == "coil" else 0.5), 0)
	if move == "dive" and on > 0.3: trail("head", Vector3(-1.2, 0, 0.6), Vector3(1.2, 0, 0.6))
