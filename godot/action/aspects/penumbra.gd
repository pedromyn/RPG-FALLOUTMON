extends "res://action/colossus.gd"
## Penumbra, Hod, before the village under the castle: the shadow of a small golden fox. The shadow strikes; only the fox can be hurt, and it runs from you.

var run_to := Vector3(0, 0, 8)     # where the fox goes, from the middle
var at := Vector3(0, 0, -6)
var side := "l"
var goal := {"l": Vector3.ZERO, "r": Vector3.ZERO}
var much := {"l": 0.0, "r": 0.0}

func who() -> Dictionary: return {"who": "penumbra", "body": "penumbra", "scale": 4.6, "home": Vector3(0, 0, -24), "life": 2900.0, "look": "shade", "tint": Color("ffcf4a"),
	"name": "Penumbra", "full": "Penumbra, the shadow of a small fox", "by": "the shadow of a small fox", "aspect": "Hod", "open": "Hod, the Splendour", "of": "the Splendour",
	"seals": {"fox": 1.7}, "seal": "The little fox", "type": "", "hp": 330.0, "need": 1, "word": "You caught the fox!",
	"head": ["head", Vector3(0, 0, 0.9)], "core": ["chest", Vector3(0, 0.3, 0.9)], "lean": 0.75, "tall": 46.0, "start": Vector3(0, 0, 18),
	"hint": "Its shadow cannot be hurt. Chase the little golden fox that casts it.", "end": "Penumbra curls up"}

func moves() -> Dictionary: return {
	"claw": {"wind": 1.25, "act": 1.7, "tip": "Its paw comes down where you stand. Run!", "often": 2},
	"rake": {"wind": 1.35, "act": 1.1, "tip": "The paw sweeps across. Run forward or back, not to the side."},
	"bite": {"wind": 1.5, "act": 1.2, "tip": "Its jaws come down before it. Keep away from its middle."},
	"grasp": {"wind": 1.5, "act": 1.0, "tip": "Both paws close. Get out of the ring they make."},
	"dark": {"wind": 2.6, "act": 0.9, "tip": "It puts out every light. Run into the light of the little fox!", "late": true},
	"many": {"wind": 1.0, "act": 2.6, "tip": "Shadows of paws follow you. Keep running.", "late": true}}

func seal_at(_s: String) -> Vector3: return Field.AT + at

func begin(m: String) -> void:
	match m:
		"claw":
			side = "l" if _in(game.hero.position).x > 0.0 else "r"
			for k in (3 if second else 2):
				game.later(k * 0.75, func():
					if move != "claw" or not state in ["wind", "act"]: return
					var s := side if k % 2 == 0 else ("r" if side == "l" else "l")
					goal[s] = ahead(0.5)
					circle(goal[s], 6.2, 1.25, 22.0))
		"rake":
			side = "l" if randf() < 0.5 else "r"
			goal[side] = Vector3(0, 0, ground(game.hero.position).z)
			across(Vector3(Field.AT.x, 0, goal[side].z), Vector3.RIGHT, 4.6, 1.35, 22.0)
		"bite":
			var p := position + forward() * 17.0
			circle(p, 11.0, 1.5, 26.0)
			ripple(p, 10.0, 38.0, 16.0, 1.9)
		"grasp":
			goal.l = ground(game.hero.position)
			goal.r = goal.l
			circle(goal.l, 10.5, 1.5, 24.0, {"hole": 4.2})
			circle(goal.l, 4.2, 2.3, 20.0)
		"dark":
			run_to = here().normalized().rotated(Vector3.UP, 2.0) * 14.0
			at = at.move_toward(run_to, 12.0)
			run_to = at
			flood([[Field.AT + at, 7.0]], 2.6, 34.0)
		"many": for k in 9: game.later(k * 0.28, func(): if move == "many" and state in ["wind", "act"]: circle(ahead(0.45), 3.4, 0.95, 15.0))

func stroll(dt: float) -> void:
	facing = lerp_angle(facing, clampf(here().x * 0.012, -0.45, 0.45), dt)
	# the fox runs before you, but tires: while the shadow strikes, it sits still
	var gap := flat(here() - at).length()
	var tired: bool = state != "walk" or fmod(clock, 7.0) > 4.6
	if gap < 7.0 and not tired and (flat(run_to - at).length() < 1.5 or flat(run_to - here()).length() < 7.0):
		run_to = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(8.0, reach() * 0.62)
		if flat(run_to - here()).length() < 9.0: run_to = -run_to
	var was := at
	if not tired: at = at.move_toward(run_to, 7.6 * dt)
	var step := flat(at - was)
	body.scurry = move_toward(body.scurry, 1.0 if step.length() > 0.001 else 0.0, dt * 6.0)
	body.turned = lerp_angle(body.turned, atan2(step.x, step.z) - facing if step.length() > 0.001 else atan2(here().x - at.x, here().z - at.z) - facing, dt * 8.0)

func pose(t: float, dt: float) -> void:
	body.dart = Basis(Vector3.UP, -facing) * (Field.AT + at - position) / me.scale - Vector3(0, 0, 3.0)
	var bow := 0.0
	var gape := 0.0
	var on := {"l": 0.0, "r": 0.0}
	var to := {"l": goal.l, "r": goal.r}
	if state in ["wind", "act"]: match move:
		"claw":
			for k in (3 if second else 2):
				var s := side if k % 2 == 0 else ("r" if side == "l" else "l")
				var u := t - k * 0.75
				if u > 0.25 and u < 1.95:
					on[s] = hump(u, 0.25, 0.8, 1.5, 1.95)
					to[s] = goal[s] + Vector3(0, 17.0 * (1.0 - pow(clampf((u - 1.05) / 0.2, 0.0, 1.0), 3.0)) + 1.5, 0)
					if u > 1.0 and u < 1.35: trail("hand_" + s, Vector3(0, -0.6, 0.6), Vector3(0, 0.8, 0.2))
			bow = 0.35 * hump(t, 0.4, 1.2, 1.6, 2.6)
		"rake":
			var m := 1.0 if side == "l" else -1.0
			var u := pow(clampf((t - 1.2) / 0.35, 0.0, 1.0), 2.0)
			on[side] = hump(t, 0.1, 0.8, 1.75, 2.4)
			to[side] = Vector3(Field.AT.x + m * lerpf(26.0, -18.0, u), 1.6 + 3.0 * (1.0 - hump(t, 0.7, 1.2, 1.6, 1.9)), goal[side].z)
			if t > 1.2 and t < 1.6: trail("hand_" + side, Vector3(0, -0.8, 0.8), Vector3(0, 0.8, 0.0))
			body.sway = near_to(body.sway, -m * 0.7 * swing(t, 1.35), 12.0, dt)
		"bite":
			bow = 0.5 * swing(t, 1.5, 1.1, 0.2)
			low = 0.92 * maxf(swing(t, 1.5, 1.1, 0.2), 0.0)
			gape = 1.0 - smoothstep(1.42, 1.5, t) if t < 1.7 else 0.0
		"grasp":
			for s in ["l", "r"]:
				var m := 1.0 if s == "l" else -1.0
				on[s] = hump(t, 0.1, 0.9, 2.3, 2.5)
				to[s] = goal[s] + Vector3(m * lerpf(16.0, 3.0, pow(clampf((t - 1.25) / 0.25, 0.0, 1.0), 2.0)), 2.0, 0)
				if t > 1.25 and t < 1.6: trail("hand_" + s, Vector3(0, -0.7, 0.7), Vector3(0, 0.8, 0.0))
			gape = hump(t, 1.4, 1.6, 2.0, 2.4)
		"dark":
			for s in ["l", "r"]:
				on[s] = hump(t, 0.2, 1.4, 2.7, 3.4)
				to[s] = _out(Vector3((1.0 if s == "l" else -1.0) * lerpf(26.0, 6.0, pow(clampf((t - 2.3) / 0.3, 0.0, 1.0), 2.0)), 30.0 - 16.0 * smoothstep(2.3, 2.6, t), 16.0))
			gape = hump(t, 0.4, 1.2, 2.6, 3.0)
			body.rage = gape
		"many": bow = 0.25 * sin(t * 6.0) * hump(t, 0.0, 0.5, 3.0, 3.6)
	body.bow = near_to(body.bow, bow, 26.0, dt)
	body.gape = near_to(body.gape, gape, 22.0, dt)
	if move != "rake" or state == "walk": body.sway = near_to(body.sway, clampf(_in(Field.AT + at).x * 0.02, -0.5, 0.5) if state == "walk" else 0.0, 3.0, dt)
	if state in ["fall", "end", "split"]: body.rage = near_to(body.rage, 0.0, 5.0, dt)
	for s in ["l", "r"]:
		much[s] = on[s]
		body.aims[s] = {"chain": ["arm0_" + s, "arm1_" + s, "hand_" + s], "tip": ["hand_" + s, Vector3(0, -0.5, 0.5)], "to": to[s], "much": on[s], "slack": 9.0}

func _enter(s: String) -> void:
	super._enter(s)
	if s == "rise": run_to = Vector3(0, 0, 12).rotated(Vector3.UP, randf() * TAU)

## Shown at the fox: it is alive as long as the shadow is.
func _split() -> void:
	super._split()
	run_to = Vector3(0, 0, 6)
