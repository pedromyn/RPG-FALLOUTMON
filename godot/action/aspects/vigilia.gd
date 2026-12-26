extends "res://action/colossus.gd"
## Vigilia, Keter, on the dry floor of the impossible city: the sheet that was laid over the dead, stood up with nothing under it. Slow, and everything it does covers half the floor. Opened, it shows the ten lights of the Tree; only in them are you safe.

const TREE := [Vector2(0, 26), Vector2(-9, 20), Vector2(9, 20), Vector2(-9, 8), Vector2(9, 8), Vector2(0, 3), Vector2(-9, -5), Vector2(9, -5), Vector2(0, -8), Vector2(0, -17)]
var goal := {"l": Vector3.ZERO, "r": Vector3.ZERO}
var side := "l"
var lamps: Array = []

func who() -> Dictionary: return {"who": "vigilia", "body": "vigilia", "scale": 5.2, "home": Vector3(0, 0, -27), "life": 3600.0, "look": "cloth", "tint": Color("fff0d0"),
	"name": "Vigília", "full": "Vigília, with nothing under the sheet", "by": "with nothing under the sheet", "aspect": "Keter", "open": "Keter, the Crown", "of": "the Crown",
	"seals": {"pin_l": 1.8, "pin_m": 1.8, "pin_r": 1.8}, "seal": "Nail in the sheet", "type": "Scrap", "hp": 190.0, "need": 2, "word": "The nail comes out!",
	"head": ["head", Vector3(0, 0, 0.6)], "core": ["tree", Vector3(0, 0.6, 0.6)], "lean": 0.9, "tall": 50.0, "start": Vector3(0, 0, 18),
	"hint": "Its sheet is nailed to the floor. Pull out two of the nails.", "end": "Vigília lies down again"}

func moves() -> Dictionary: return {
	"palm": {"wind": 1.45, "act": 2.0, "tip": "Its hand comes down where you stand. Run, then roll through the ring!", "often": 2},
	"sweep": {"wind": 1.6, "act": 1.9, "tip": "It wipes the floor, one hand after the other. Get to a strip it has already wiped."},
	"candles": {"wind": 1.0, "act": 2.4, "tip": "The candles fall where you are going. Change direction."},
	"crown": {"wind": 1.7, "act": 1.2, "tip": "Its crown comes down around you. Find the gap, or stay in the middle."},
	"clap": {"wind": 1.7, "act": 1.0, "tip": "Both hands close from the sides. Leave the middle, forward or back."},
	"tree": {"wind": 2.9, "act": 1.0, "tip": "The Tree lights up on the floor. Stand in one of its lights!", "late": true},
	"night": {"wind": 1.5, "act": 2.4, "tip": "The night goes round. Run ahead of it, or roll through.", "late": true}}

func seal_at(s: String) -> Vector3: return _out({"pin_l": Vector3(8.5, 0, 17), "pin_m": Vector3(0, 0, 18.5), "pin_r": Vector3(-8.5, 0, 17)}[s])

func begin(m: String) -> void:
	match m:
		"palm":
			side = "l" if _in(game.hero.position).x > 0.0 else "r"
			for k in (2 if second else 1): game.later(k * 1.1, func():
				if move != "palm" or not state in ["wind", "act"]: return
				var s := side if k == 0 else ("r" if side == "l" else "l")
				goal[s] = ahead(0.3)
				circle(goal[s], 7.5, 1.45, 27.0)
				ripple(goal[s], 7.0, 34.0, 16.0, 1.85))
		"sweep":
			side = "l" if randf() < 0.5 else "r"
			var z := clampf(here().z, -8.0, 20.0)
			goal.l = Field.AT + Vector3(0, 0, z)
			goal.r = Field.AT + Vector3(0, 0, z + (12.0 if z < 6.0 else -12.0))
			across(goal.l, Vector3.RIGHT, 6.2, 1.6, 24.0)
			across(goal.r, Vector3.RIGHT, 6.2, 2.7, 24.0)
		"candles": for k in 9: game.later(k * 0.27, func():
			if move != "candles" or not state in ["wind", "act"]: return
			var p := ahead(0.55)
			throw(body.place("crown", Vector3(0, 0.5, 0)), p, 1.1, shard(1.1, "ffc864", true), 3.0)
			circle(p, 3.4, 1.1, 16.0, {"look": "light"}))
		"crown":
			var o := ground(game.hero.position)
			var gap := randi() % 9
			for k in 9: if k != gap:
				var p := o + Vector3(sin(k * TAU / 9.0), 0, cos(k * TAU / 9.0)) * 10.0
				throw(body.place("crown%d" % (k if k != 2 else 1)), p, 1.7, shard(2.6, "fff6e0"), 5.0)
				circle(p, 3.9, 1.7, 20.0, {"look": "stone"})
			circle(o, 5.0, 2.7, 24.0, {"look": "light"})
		"clap":
			goal.l = ground(game.hero.position)
			goal.r = goal.l
			across(goal.l, Vector3.RIGHT, 5.0, 1.7, 28.0)
		"tree":
			lamps = range(10)
			lamps.shuffle()
			lamps = lamps.slice(0, 4)
			for k in 10: game.fx.ring(ground(Field.AT + Vector3(TREE[k].x, 0, TREE[k].y)) + Vector3(0, 0.2, 0), me.tint, 3.0)
			flood(lamps.map(func(k): return [ground(Field.AT + Vector3(TREE[k].x, 0, TREE[k].y)), 4.4]), 2.9, 36.0, {"look": "light"})
		"night":
			var a := atan2(here().x, here().z) - PI * 0.6
			for k in 14: fan(Field.AT, a - k * TAU / 12.0, TAU / 25.0, 4.0, reach() + 1.0, 1.5 + k * 0.16, 20.0, {"look": "shade"})

func stroll(dt: float) -> void: facing = lerp_angle(facing, clampf(here().x * 0.008, -0.25, 0.25), dt * 0.5)

func pose(t: float, dt: float) -> void:
	var bow := 0.0
	var on := {"l": 0.0, "r": 0.0}
	var to := {"l": goal.l, "r": goal.r}
	var up := {"l": 0.0, "r": 0.0}
	var grip := 0.0
	var shatter := 0.0
	var rage := 0.0
	if state in ["wind", "act"]: match move:
		"palm":
			for k in (2 if second else 1):
				var s := side if k == 0 else ("r" if side == "l" else "l")
				var u := t - k * 1.1
				if u > 0.0 and u < 2.6:
					on[s] = hump(u, 0.2, 1.0, 1.8, 2.6)
					to[s] = goal[s] + Vector3(0, 22.0 * (1.0 - pow(clampf((u - 1.2) / 0.25, 0.0, 1.0), 3.0)) + 1.0, 0)
					if u > 1.2 and u < 1.55: trail("hand_" + s, Vector3(-0.6, 0, 1.2), Vector3(0.6, 0, 1.2))
			bow = 0.6 * hump(t, 0.4, 1.4, 1.9, 2.8)
		"sweep":
			for k in 2:
				var s := "l" if k == 0 else "r"
				var m := 1.0 if s == "l" else -1.0
				var u := t - k * 1.1
				if u > 0.0 and u < 2.6:
					on[s] = hump(u, 0.1, 0.9, 2.0, 2.6)
					to[s] = goal[s] + Vector3(m * lerpf(30.0, -20.0, pow(clampf((u - 1.35) / 0.5, 0.0, 1.0), 1.6)), 1.4, 0)
					if u > 1.35 and u < 1.9: trail("hand_" + s, Vector3(0, 0, 0.2), Vector3(0, 0, 2.0))
			bow = 0.7 * hump(t, 0.4, 1.4, 2.6, 3.4)
		"clap":
			for s in ["l", "r"]:
				var m := 1.0 if s == "l" else -1.0
				on[s] = hump(t, 0.1, 1.1, 2.0, 2.7)
				to[s] = goal[s] + Vector3(m * lerpf(26.0, 3.0, pow(clampf((t - 1.45) / 0.25, 0.0, 1.0), 2.5)), 3.0, 0)
				if t > 1.45 and t < 1.8: trail("hand_" + s, Vector3(0, -0.4, 1.0), Vector3(0, 0.6, 1.6))
			bow = 0.5 * hump(t, 0.3, 1.2, 1.9, 2.7)
		"candles": rage = hump(t, 0.1, 0.6, 2.8, 3.4)
		"crown": shatter = hump(t, 0.2, 0.9, 2.3, 2.9)
		"tree", "night":
			for s in ["l", "r"]: up[s] = hump(t, 0.2, 1.4, 2.8, 3.6)
			rage = up.l
	grip = clampf(maxf(on.l, on.r) * 0.3, 0.0, 1.0)
	body.bow = near_to(body.bow, bow, 9.0, dt)
	body.lift_l = near_to(body.lift_l, up.l, 7.0, dt)
	body.lift_r = near_to(body.lift_r, up.r, 7.0, dt)
	body.grip = near_to(body.grip, grip, 8.0, dt)
	body.shatter = near_to(body.shatter, shatter, 10.0, dt)
	body.sway = near_to(body.sway, clampf(_in(game.hero.position).x * 0.02, -0.7, 0.7), 1.5, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)
	for s in ["l", "r"]: body.aims[s] = {"chain": ["arm0_" + s, "arm1_" + s, "hand_" + s], "tip": ["hand_" + s, Vector3(0, -0.3, 1.0)], "to": to[s], "much": on[s], "slack": 9.0}
