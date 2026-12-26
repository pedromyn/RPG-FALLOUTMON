extends "res://action/colossus.gd"
## Perene, Netzach, in the village of the violet ice: the dead stag that never stopped walking. It goes round and round and you go with it. Opened, its past selves do everything once more after it.

const PAST := Color("a47aff")
var way := 1.0               # which way round it goes
var turn := 0.0              # where on its round
var line := Vector3.ZERO
var goes := 0.0

func who() -> Dictionary: return {"who": "perene", "body": "perene", "scale": 4.0, "home": Vector3(0, 0, -17), "life": 3000.0, "look": "ice", "tint": Color("c79bff"),
	"name": "Perene", "full": "Perene, who never stopped walking", "by": "who never stopped walking", "aspect": "Netzach", "open": "Netzach, the Eternity", "of": "the Eternity",
	"seals": {"fore_hoof_l": 2.0, "fore_hoof_r": 2.0, "hind_hoof_l": 2.0, "hind_hoof_r": 2.0}, "seal": "Ice on its hoof", "type": "Tide", "hp": 150.0, "need": 2, "word": "The ice breaks!",
	"head": ["head", Vector3(0, -0.2, 0.7)], "core": ["heart", Vector3(0, 0, 0.6)], "lean": 0.35, "tall": 40.0, "start": Vector3(0, 0, 19),
	"hint": "Walk with it, and break the ice on two of its hooves.", "end": "Perene stands still at last"}

func moves() -> Dictionary: return {
	"antlers": {"wind": 1.5, "act": 1.1, "tip": "Its antlers sweep before it. Run in between its legs.", "often": 2},
	"stomp": {"wind": 1.6, "act": 1.3, "tip": "It comes down on its forelegs. Get away, then roll through the ring."},
	"frost": {"wind": 1.2, "act": 1.4, "tip": "The ice runs in lines. Stand between them.", "near": 9.0},
	"charge": {"wind": 1.4, "act": 1.5, "tip": "Get out of its way, to the side!", "near": 12.0},
	"shake": {"wind": 1.0, "act": 1.9, "tip": "It shakes ice from its antlers. Keep moving."},
	"years": {"wind": 1.6, "act": 2.2, "tip": "A year goes round like the hand of a clock. Run ahead of it, or roll through.", "late": true}}

func seal_at(s: String) -> Vector3:
	var p: Vector3 = body.place(s, Vector3(0, -0.1, 0.1))
	return Vector3(p.x, minf(p.y - 0.6, 2.9), p.z)

func _ready() -> void:
	super._ready()
	turn = atan2(home.x, home.z)
	facing = turn + PI * 0.5

func start_line() -> Vector3: return position + forward() * 8.0

## Its past selves strike where it struck, a moment later.
func _threat(d: Dictionary) -> Dictionary:
	if second and not d.has("again") and move != "years":
		var e := d.duplicate()
		e.again = true
		e.left = d.left + 1.25
		e.tint = PAST
		e.damage = d.damage * 0.7
		game.later(0.35, func(): if state in ["wind", "act"]: super_threat(e))
	return super._threat(d)
func super_threat(e: Dictionary) -> void:
	e.left -= 0.35
	super._threat(e)

func begin(m: String) -> void:
	goes = 0.0
	match m:
		"antlers": fan(position + forward() * 4.0, facing, 1.25, 3.0, 24.0, 1.5, 24.0)
		"stomp":
			var p := position + forward() * 7.0
			circle(p, 9.0, 1.6, 26.0)
			ripple(p, 8.0, 36.0, 17.0, 2.0)
		"frost":
			var to := flat(game.hero.position - position).normalized()
			for k in 5: lane(position, to.rotated(Vector3.UP, [0.0, 0.42, -0.42, 0.84, -0.84][k]) * 52.0, 2.3, 1.2 + 0.16 * absi([0, 1, 1, 2, 2][k]), 20.0)
		"charge":
			line = flat(game.hero.position - position).normalized()
			facing = atan2(line.x, line.z)
			lane(position, line * 46.0, 5.0, 1.55, 28.0)
		"shake":
			for k in 8: game.later(k * 0.22, func():
				if move != "shake" or not state in ["wind", "act"]: return
				var p := ahead(0.5) if k % 2 == 0 else ground(game.hero.position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)))
				throw(body.place("ant_l" if k % 2 == 0 else "ant_r", Vector3(0, 1.5, 0)), p, 1.05, shard(1.6, "bd82f8"), 9.0)
				circle(p, 3.2, 1.05, 16.0))
		"years":
			var a := atan2(here().x, here().z) + PI * 0.5
			for k in 12: fan(Field.AT, a + k * TAU / 12.0, TAU / 25.0, 5.0, reach() + 1.0, 1.6 + k * 0.17, 20.0)

func stroll(dt: float) -> void:
	var speed := 3.4
	if state == "wind": speed = 1.2
	if state in ["wind", "act"] and move in ["stomp", "charge"]: speed = 0.0
	if move == "charge" and state == "act":
		var u := timer / 1.5
		speed = 0.0
		var was := goes
		goes = 32.0 * (1.0 - pow(1.0 - minf(u * 1.25, 1.0), 2.4))
		position += line * (goes - was)
		body.pace += (goes - was) / 9.0
		game.shake(0.3 * (1.0 - u))
		if fmod(timer, 0.12) < dt: game.fx.puff(position - line * 6.0, Color("e6e2ff"), 1.0, 5)
	elif state == "walk" or speed > 0.0:
		var p := position - Field.AT
		var far := clampf(roam, 12.0, 17.0)
		turn = atan2(p.x, p.z)
		var out := p.length() - far
		var want := turn + way * PI * 0.5 + way * clampf(out * 0.12, -0.9, 0.9)
		facing = rotate_toward(facing, want, dt * 0.75)
		position += forward() * speed * dt
	body.pace += speed * dt / 8.0
	body.stride = near_to(body.stride, clampf(speed / 3.0, 0.0, 1.0) if move != "charge" or state != "act" else 1.5, 5.0, dt)

func after(m: String) -> void: if m == "charge" and randf() < 0.6: way = -way

func pose(t: float, dt: float) -> void:
	var bow := 0.0
	var sway := 0.0
	var rear := 0.0
	var rage := 0.0
	if state in ["wind", "act"]: match move:
		"antlers":
			bow = hump(t, 0.0, 0.9, 1.9, 2.6)
			sway = way * 1.6 * swing(t, 1.5, 0.9, 0.34)
			rage = hump(t, 0.2, 0.6, 1.4, 1.8)
			if t > 1.16 and t < 1.62: for s in ["l", "r"]: trail("ant_" + s, Vector3(0, 0.6, 0.2), Vector3(1.9 if s == "l" else -1.9, 3.4, 0.4))
		"stomp": rear = smoothstep(0.1, 1.2, t) if t < 1.46 else 1.0 - pow(clampf((t - 1.46) / 0.14, 0.0, 1.0), 2.5)
		"frost":
			bow = 0.75 * swing(t, 1.2, 0.8)
			rage = hump(t, 0.4, 0.9, 1.6, 2.4)
		"charge": bow = 0.75 * hump(t, 0.1, 1.0, 2.2, 2.9)
		"shake":
			sway = 0.7 * sin(t * 13.0) * hump(t, 0.5, 0.9, 2.2, 2.8)
			rage = 0.8
		"years":
			rear = 0.5 * hump(t, 0.2, 1.2, 1.5, 1.7)
			rage = hump(t, 0.8, 1.4, 3.0, 3.8)
	if low > 0.0: bow = low * 0.8
	body.bow = near_to(body.bow, bow, 20.0, dt)
	body.sway = near_to(body.sway, sway, 26.0, dt)
	body.rear = near_to(body.rear, rear, 40.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)
	if not state in ["walk", "wind", "act"]: body.stride = near_to(body.stride, 0.0, 6.0, dt)

func pillars() -> Array: return ["fore_hoof_l", "fore_hoof_r", "hind_hoof_l", "hind_hoof_r"].map(func(s): return [body.place(s), 2.4])
