extends "res://action/colossus.gd"
## Primor, Tiferet, over the roofs of Kyoto: the crane of mended porcelain with two heads. Whatever it does on one side it does on the other: the danger is always the same left and right.

var goals: Array = []        # where each pair of pecks goes: {l, r}
var axis := 0.0              # the line it is the same on both sides of

func who() -> Dictionary: return {"who": "primor", "body": "primor", "scale": 4.2, "home": Vector3(0, 0, -15), "life": 3000.0, "look": "gold", "tint": Color("ffcf52"),
	"name": "Primor", "full": "Primor, mended with gold", "by": "mended with gold", "aspect": "Tiferet", "open": "Tiferet, the Beauty", "of": "the Beauty",
	"seals": {"foot_l": 2.3, "foot_r": 2.3}, "seal": "Gold seam on its leg", "type": "Stone", "hp": 210.0, "need": 1, "word": "The seam comes open!",
	"head": ["neck4_l", Vector3(-0.6, 0, 0.3)], "core": ["core", Vector3.ZERO], "lean": 1.0, "tall": 40.0, "start": Vector3(0, 0, 18),
	"hint": "Its legs are held together with gold. Break one seam.", "end": "Primor folds its wings"}

func moves() -> Dictionary: return {
	"pecks": {"wind": 1.15, "act": 2.0, "tip": "One beak comes for you, the other for the same place on its other side.", "often": 2},
	"wings": {"wind": 1.5, "act": 1.8, "tip": "Both wings strike the sides. Stand before it, then go to a side."},
	"shards": {"wind": 1.2, "act": 2.0, "tip": "Porcelain falls the same on both sides. Keep moving."},
	"stand": {"wind": 1.5, "act": 1.2, "tip": "It drops onto its foot. Get away from its legs, then roll through the ring."},
	"rays": {"wind": 1.7, "act": 1.7, "tip": "First the rays burn, then the gaps between them. Change places!", "late": true},
	"mirror": {"wind": 2.5, "act": 0.9, "tip": "Only two places stay whole, one on each side. Run to one!", "late": true}}

func seal_at(s: String) -> Vector3: return body.place(s, Vector3(0, 0, 0.2))

func other(p: Vector3) -> Vector3:
	var q: Vector3 = Basis(Vector3.UP, -axis) * (p - position)
	return ground(position + Basis(Vector3.UP, axis) * Vector3(-q.x, 0, q.z))
func both(p: Vector3, r: float, left: float, damage: float) -> void:
	circle(p, r, left, damage)
	if other(p).distance_to(p) > r * 0.8: circle(other(p), r, left, damage)

func begin(m: String) -> void:
	axis = facing
	match m:
		"pecks":
			goals = []
			for k in 3: game.later(k * 0.62, func():
				if move != "pecks" or not state in ["wind", "act"]: return
				var p := ahead(0.45)
				var mine := "l" if (Basis(Vector3.UP, -axis) * (p - position)).x > 0.0 else "r"
				goals.append({mine: p, "r" if mine == "l" else "l": other(p)})
				both(p, 4.0, 1.15, 21.0))
		"wings":
			for s in [1.0, -1.0]: fan(position, facing + s * 1.15, 0.78, 4.0, 40.0, 1.5, 23.0)
			fan(position, facing, 0.37, 4.0, 40.0, 2.55, 23.0)
		"shards": for k in 7: game.later(k * 0.26, func():
			if move != "shards" or not state in ["wind", "act"]: return
			var p := ahead(0.5) if k % 2 == 0 else ground(game.hero.position + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10)))
			for q in [p, other(p)]: throw(body.place("wing_l", Vector3(0, 1, 0)), q, 1.2, shard(1.5, "fbf6ee"), 8.0)
			both(p, 3.3, 1.2, 16.0))
		"stand":
			circle(position, 10.5, 1.5, 25.0)
			ripple(position, 9.0, 42.0, 17.0, 1.95)
			if second: ripple(position, 9.0, 42.0, 17.0, 2.6)
		"rays":
			for k in 8:
				fan(position + forward() * 2.0, facing + k * TAU / 8.0, TAU / 32.0, 3.0, 60.0, 1.7, 24.0, {"look": "light"})
				fan(position + forward() * 2.0, facing + (k + 0.5) * TAU / 8.0, TAU / 32.0, 3.0, 60.0, 2.8, 24.0, {"look": "light"})
		"mirror":
			var q: Vector3 = Basis(Vector3.UP, -axis) * (game.hero.position - position)
			var p := position + Basis(Vector3.UP, axis) * Vector3((9.0 + randf() * 7.0) * (1.0 if q.x > 0.0 else -1.0), 0, clampf(q.z + randf_range(-9, 9), 8.0, 30.0))
			p = ground(p)
			flood([[p, 5.0], [other(p), 5.0]], 2.5, 34.0, {"look": "light"})

func stroll(dt: float) -> void:
	var to := flat(game.hero.position - position)
	if state == "walk":
		facing = rotate_toward(facing, atan2(to.x, to.z), dt * 0.5)
		if to.length() > 21.0 and flat(position + forward() * dt - Field.AT).length() < roam: position += forward() * 2.6 * dt

func pose(t: float, dt: float) -> void:
	var fan_ := 0.55 + 0.1 * sin(clock)
	var beat := 0.0
	var strike := 0.0
	var lift := 0.25 * hump(fmod(clock, 5.0), 0.5, 1.2, 2.6, 3.2) if state == "walk" else 0.0
	var rage := 0.0
	var hold := 0.0
	var high := 0.0
	var now := -1
	if state in ["wind", "act"]: match move:
		"pecks":
			hold = hump(t, 0.45, 0.95, 2.6, 3.1)
			low = 0.62 * hold                         # it bends down to where its beaks reach
			if goals.size() > 0: now = clampi(int((t - 0.62) / 0.62), 0, goals.size() - 1)
			var u := t - maxi(now, 0) * 0.62
			high = 11.0 * (1.0 - pow(clampf((u - 0.95) / 0.2, 0.0, 1.0), 3.0)) if u < 1.15 else 0.0
			rage = hump(t, 0.2, 0.6, 2.4, 3.0)
			if hold > 0.7 and high < 9.0: for s in ["l", "r"]: trail("beak_" + s, Vector3(0, 0, 0.2), Vector3(0, 0, 1.3))
		"wings":
			fan_ = 1.0
			beat = swing(t, 1.5, 0.5, 0.2) if t < 2.0 else swing(t - 1.3, 1.25, 0.8, 0.2)
			if t > 1.25 and t < 1.7 or t > 2.3 and t < 2.7: for s in ["l", "r"]: trail("blade6_" + s, Vector3(0, 0.6, 0), Vector3(0, 3.2, 0))
		"shards":
			fan_ = 1.0
			beat = 0.5 * sin(t * 12.0) * hump(t, 0.2, 0.6, 2.4, 3.0)
		"stand":
			lift = smoothstep(0.1, 1.1, t) if t < 1.38 else 1.0 - pow(clampf((t - 1.38) / 0.12, 0.0, 1.0), 2.5)
			fan_ = 1.0
		"rays", "mirror":
			fan_ = 1.0
			beat = -0.6 * hump(t, 0.2, 1.4, 1.8 if move == "rays" else 2.4, 3.2)
			rage = hump(t, 0.6, 1.4, 2.6, 3.2)
	if low > 0.0: fan_ = 1.0 - 0.6 * low
	body.fan = near_to(body.fan, fan_, 7.0, dt)
	body.beat = near_to(body.beat, beat, 26.0, dt)
	body.strike = near_to(body.strike, strike, 26.0, dt)
	body.lift = near_to(body.lift, lift, 30.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)
	for s in ["l", "r"]: body.aims[s] = {"chain": ["neck0_" + s, "neck1_" + s, "neck2_" + s, "neck3_" + s, "neck4_" + s], "tip": ["beak_" + s, Vector3(0, 0, 1.0)], "to": goals[now][s] + Vector3(0, high + 0.4, 0) if now >= 0 else Vector3.ZERO, "much": hold if now >= 0 else 0.0, "slack": 8.0}

func pillars() -> Array: return ["shank_l", "shank_r"].map(func(s): return [body.place(s), 2.0])
