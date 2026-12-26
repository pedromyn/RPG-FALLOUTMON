extends "res://action/colossus.gd"
## Sentenca, Gevurah, in the pit of Severity: a beetle of concrete with a guillotine for jaws. It judges in halves and in rows: what is condemned is shown before it falls.

const LEGS := {"leg02_l": 2.4, "leg02_r": 2.4, "leg12_l": 2.4, "leg12_r": 2.4}
var line := Vector3.ZERO
var goes := 0.0

func who() -> Dictionary: return {"who": "sentenca", "body": "sentenca", "scale": 3.3, "home": Vector3(0, 0, -14), "life": 3200.0, "look": "stone", "tint": Color("ff9a3a"),
	"name": "Sentença", "full": "Sentença, the blade that walks", "by": "the blade that walks", "aspect": "Gevurah", "open": "Gevurah, the Severity", "of": "the Severity",
	"seals": LEGS, "seal": "Chain on its leg", "type": "Stone", "hp": 165.0, "need": 2, "word": "The chain breaks!",
	"head": ["head", Vector3(0, 0, 1.6)], "core": ["body", Vector3(0, 0.4, 2.0)], "lean": 0.10, "tall": 24.0, "start": Vector3(0, 0, 18),
	"hint": "Break the chains on two of its legs.", "end": "Sentença lowers its blade"}

func moves() -> Dictionary: return {
	"jaws": {"wind": 1.35, "act": 1.0, "tip": "The guillotine shuts before it. Go to its side.", "often": 2},
	"verdict": {"wind": 1.7, "act": 1.7, "tip": "One half is condemned, then the other. Cross over in time!"},
	"charge": {"wind": 1.4, "act": 1.4, "tip": "Get out of its way, to the side!", "near": 13.0},
	"rear": {"wind": 1.5, "act": 1.2, "tip": "It comes down with all its weight. Get away, then roll through the ring."},
	"rows": {"wind": 1.4, "act": 1.6, "tip": "The blades fall in rows, first these, then the ones between. Step over after the first."},
	"cell": {"wind": 1.4, "act": 2.6, "tip": "The walls of the cell close in. Go to the middle, and leave it last.", "late": true}}

func seal_at(s: String) -> Vector3:
	var p: Vector3 = body.place(s, Vector3(0, -0.3, 0))
	return Vector3(p.x, minf(p.y, 2.9) if body.rear < 0.3 else p.y, p.z)

func begin(m: String) -> void:
	goes = 0.0
	match m:
		"jaws":
			lane(position + forward() * 4.0, forward() * 26.0, 5.6, 1.35, 28.0)
			if second: lane(position + forward() * 4.0, forward().rotated(Vector3.UP, 0.7) * 40.0, 3.2, 2.0, 20.0, {"look": "light"}); lane(position + forward() * 4.0, forward().rotated(Vector3.UP, -0.7) * 40.0, 3.2, 2.0, 20.0, {"look": "light"})
		"verdict":
			var s := 1.0 if _in(game.hero.position).x > 0.0 else -1.0
			fan(position, facing + s * PI * 0.5, PI * 0.5, 1.0, 70.0, 1.7, 30.0)
			fan(position, facing - s * PI * 0.5, PI * 0.5, 1.0, 70.0, 3.1, 30.0)
		"charge":
			line = flat(game.hero.position - position).normalized()
			facing = atan2(line.x, line.z)
			lane(position, line * 44.0, 6.4, 1.5, 28.0)
		"rear":
			var p := position + forward() * 7.0
			circle(p, 10.0, 1.5, 27.0)
			ripple(p, 9.0, 38.0, 17.0, 1.9)
		"rows":
			var a := randf() * PI
			var over := Vector3.RIGHT.rotated(Vector3.UP, a)
			for k in range(-5, 6): across(Field.AT + over * k * 7.0, over.cross(Vector3.UP), 3.3, 1.4 + (1.15 if k % 2 != 0 else 0.0), 22.0)
		"cell":
			var p := ground(here() * 0.4 + Field.AT)
			for k in 3: circle(p, [34.0, 23.0, 13.0][k], 1.4 + 0.75 * k, 22.0, {"hole": [23.0, 13.0, 5.0][k]})
			circle(p, 5.0, 3.7, 26.0)

func stroll(dt: float) -> void:
	var speed := 0.0
	var to := flat(game.hero.position - position)
	if state == "walk":
		facing = rotate_toward(facing, atan2(to.x, to.z), dt * 0.55)
		if to.length() > 15.0 and flat(position + forward() - Field.AT).length() < roam: speed = 3.4
	if move == "charge" and state == "act":
		var was := goes
		goes = minf(28.0, to_edge()) * (1.0 - pow(1.0 - minf(timer / 1.0, 1.0), 2.4))
		position += line * maxf(goes - was, 0.0)
		body.pace += maxf(goes - was, 0.0) / 5.0
		if fmod(timer, 0.12) < dt and timer < 1.0: game.fx.puff(position - line * 5.0, Color("d9cba6"), 0.9, 5)
		game.shake(0.3 * (1.0 - minf(timer, 1.0)))
	position += forward() * speed * dt
	body.pace += speed * dt / 5.0
	body.stride = near_to(body.stride, 1.0 if speed > 0.0 or move == "charge" and state == "act" and timer < 1.0 else 0.0, 7.0, dt)

## How far it can go along its line before it leaves its ground.
func to_edge() -> float:
	var p := flat(from - Field.AT)
	var b := p.dot(line)
	return maxf(-b + sqrt(maxf(b * b - p.length_squared() + pow(reach() - 9.0, 2.0), 0.0)), 0.0)

func pose(t: float, dt: float) -> void:
	var bite := 0.0
	var rear := 0.0
	var rage := 0.0
	if state in ["wind", "act"]: match move:
		"jaws":
			bite = -swing(t, 1.35, 0.8, 0.10) * 1.1
			rear = -0.15 * swing(t, 1.35, 0.8)
			if t > 1.2 and t < 1.5: for s in ["l", "r"]: trail("jaw_" + s, Vector3(0, 0, 0.8), Vector3(0, 0, 3.2))
		"verdict":
			rage = hump(t, 0.2, 0.8, 2.8, 3.3)
			body.sway = near_to(body.sway, 0.8 * swing(t, 1.7, 1.0), 14.0, dt)
			bite = 0.6
		"charge": bite = 0.8 * hump(t, 0.2, 1.0, 2.2, 2.6)
		"rear": rear = smoothstep(0.1, 1.15, t) if t < 1.37 else 1.0 - pow(clampf((t - 1.37) / 0.13, 0.0, 1.0), 2.5)
		"rows", "cell":
			rage = hump(t, 0.2, 0.7, 2.4, 3.0)
			bite = -absf(sin(t * 5.0)) + 0.6
	if low > 0.0: bite = 0.9 * low
	if move != "verdict" or state == "walk": body.sway = near_to(body.sway, 0.0, 4.0, dt)
	body.bite = near_to(body.bite, bite, 30.0, dt)
	body.rear = near_to(body.rear, rear, 40.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)

func pillars() -> Array: return LEGS.keys().map(func(s): return [body.place(s), 1.8])
