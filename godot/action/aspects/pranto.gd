extends "res://action/last.gd"
## Pranto, the last fight before "Make something new": everything the old world mourned and never buried, in one heap. It does not hate you; it wants you to stay with it. It throws itself at you, closes round you, and at the end only the lights of the three threads keep it off.
## It holds on to the floor with three roots. Tear out two, and the largest of them falls from the heap, down to you.

const ROOTS := {"root_l": Vector3(15, 0, -2), "root_m": Vector3(0, 0, -13), "root_r": Vector3(-15, 0, -2)}
const THROWN := [13, 21, 4, 11, 24]          # the figures that throw themselves at you
const HANDS := [0, 3, 6, 9, 12, 15, 18]      # the thick threads, which come up out of the floor
const THREADS := [Color("ff5a4a"), Color("7fd0ff"), Color("ffd45a")]
var goals: Array = []        # [place, when]
var eye_at := 0.0

func who() -> Dictionary: return {"who": "pranto", "body": "pranto", "scale": 12.0, "home": Vector3(0, 0, -100), "life": 4200.0, "look": "ink", "tint": Color("ffb84a"), "mood": "grief",
	"name": "Pranto", "full": "Pranto, all that was never buried", "by": "all that was never buried", "aspect": "The eye", "open": "Pranto, awake", "of": "that saw all of it",
	"seals": {"root_l": 1.9, "root_m": 1.9, "root_r": 1.9}, "seal": "Root of the heap", "type": "Bloom", "hp": 215.0, "need": 2, "word": "The root tears out!",
	"head": ["f46", Vector3(0, 7.2, 1.3)], "core": ["eye", Vector3(0, 0, 0.4)], "lean": 0.0, "tall": 130.0, "start": Vector3(0, 0, 18), "wide": 3.8,
	"views": {"come": [Vector3(-24, 2, 30), Vector3(-10, 5, 46), Vector3(0, 10, -60), Vector3(0, 74, -100)], "split": [Vector3(20, 34, -8), Vector3(6, 62, -14), Vector3(0, 80, -96), Vector3(2, 92, -92)], "end": [Vector3(24, 7, 34), Vector3(18, 9, 30), Vector3(0, 8, -20), Vector3(0, 12, -34)]},
	"hint": "It holds on to the floor with three roots. Tear out two of them.", "end": "Pranto has wept enough"}

func moves() -> Dictionary: return {
	"grasp": {"wind": 1.0, "act": 2.4, "tip": "Hands come up out of the floor where you are going. Keep moving, and turn.", "often": 2},
	"leap": {"wind": 1.5, "act": 2.4, "tip": "They throw themselves at you, one after the other. Do not stand still.", "often": 2},
	"wail": {"wind": 1.6, "act": 1.7, "tip": "It wails. Stand between the cries, then where the first ones were."},
	"palm": {"wind": 1.6, "act": 1.8, "tip": "The largest one reaches down for you. Run, then roll through the ring!"},
	"close": {"wind": 1.7, "act": 1.7, "tip": "They close round you. Stay in the middle, then get out of it!"},
	"gaze": {"wind": 1.4, "act": 2.6, "tip": "Its eye looks for you from one side to the other. Run ahead of it, or roll through.", "late": true},
	"burial": {"wind": 3.0, "act": 1.1, "tip": "It buries everything. Only the lights of your three threads keep it off!", "late": true}}

func seal_at(s: String) -> Vector3: return Field.AT + ROOTS[s]

func pillars() -> Array:
	var all := []
	if fighting(): for s in ROOTS: if limbs[s].hp > 0.0: all.append([seal_at(s), 2.4])
	var wide: float = {"grasp": 2.4, "leap": 5.0, "palm": 6.0}.get(move, 0.0) if state in ["wind", "act"] else 0.0
	if wide > 0.0: for g in goals: if clock - g[1] > 0.9 and clock - g[1] < 2.6: all.append([g[0], wide])
	return all

func prop(_s: String) -> Node3D:
	var n := Node3D.new()
	var bark := Looks.shader("scrawl.gdshader", {"tint": Color("4a3e48"), "much": 0.7, "size": 3.0})
	for k in 5:                                            # roots that go into the floor beside each other
		var at := Vector3(sin(k * 1.256) * 1.3, 0, cos(k * 1.256) * 1.3)
		var last := at + Vector3(0, -0.5, 0)
		for j in 5:
			var to := Vector3(at.x * (1.0 - 0.17 * j) + 0.3 * sin(j * 2.0 + k), 1.1 + j * 1.25, at.z * (1.0 - 0.17 * j) - 0.10 * j * j + 0.3 * cos(j * 1.7 + k))
			var m := MeshInstance3D.new()
			m.mesh = CylinderMesh.new()
			m.mesh.bottom_radius = 0.62 - 0.09 * j
			m.mesh.top_radius = 0.53 - 0.09 * j
			m.mesh.height = last.distance_to(to) + 0.15
			m.mesh.radial_segments = 7
			m.mesh.rings = 0
			m.material_override = bark
			m.transform = Transform3D(Basis(Quaternion(Vector3.UP, (to - last).normalized())), (last + to) * 0.5)
			n.add_child(m)
			last = to
	return n

func _matter(look: String, p: Vector3, size: float, d: Dictionary) -> void:
	if look != "ink": return super._matter(look, p, size, d)
	game.fx.burst(p + Vector3(0, 0.4, 0), Color("1a1622"), 12, 7.0, 0.18)
	game.fx.puddle(p, 1.6, size * 0.8, Color("1a1622"), Color(0.62, 0.58, 0.72))
	game.fx.burst(p + Vector3(0, 0.4, 0), Color("d8d4dc"), 6, 6.0, 0.14)

func begin(m: String) -> void:
	goals = []
	match m:
		"grasp": for k in (6 if not second else 7): then(m, k * 0.38, func():
			var p := ahead(0.6)
			goals.append([p, clock])
			circle(p, 3.6, 1.1, 18.0))
		"leap": for k in (3 if not second else 5): then(m, k * (0.62 if not second else 0.45) + 0.02, func():
			var p := ahead(0.4)
			goals.append([p, clock])
			circle(p, 5.4, 1.48, 24.0))
		"wail":
			var o := Field.AT + Vector3(0, 0, -48)
			for k in 9: fan(o, lerpf(-1.0, 1.0, k / 8.0), 0.125, 8.0, 88.0, 1.6 if k % 2 == 0 else 2.85, 24.0, {"look": "shade"})
		"palm":
			goals.append([ahead(0.35), clock])
			circle(goals[0][0], 8.5, 1.6, 29.0, {"look": "stone"})
			ripple(goals[0][0], 8.0, 38.0, 16.0, 2.0)
			if second: ripple(goals[0][0], 8.0, 38.0, 16.0, 2.65)
		"close":
			var p := ground(game.hero.position)
			circle(p, 17.0, 1.7, 27.0, {"hole": 5.0})
			circle(p, 6.0, 2.85, 27.0)
		"gaze":
			eye_at = -1.0 if here().x > 0.0 else 1.0
			var o := Field.AT + Vector3(0, 0, -52)
			for k in 13:
				var a := eye_at * lerpf(0.95, -0.95, k / 12.0)
				fan(o, a, 0.085, 10.0, 92.0, 1.4 + k * 0.17, 23.0, {"look": "light", "then": func(): if going("gaze"): game.fx.beam(body.place("eye", Vector3(0, 0, 0.6)), o + Vector3(sin(a), 0, cos(a)) * 52.0, me.tint, 3.4)})
		"burial":
			var a := randf() * TAU
			for k in 3:
				var p := ground(Field.AT + Vector3(sin(a + k * 2.1), 0, cos(a + k * 2.1)) * [10.0, 20.0, 28.0][k])
				goals.append([p, clock])
				var thread_ := shard(1.5, THREADS[k].to_html(false), true)
				game.fx._keep(thread_, 3.3, func(q, t): q.position = p + Vector3(0, 2.2 + 0.3 * sin(t * 12.0), 0))
			flood(goals.map(func(g): return [g[0], 5.2]), 3.0, 40.0)

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.12
	var heave := 0.0
	var beat := 0.0
	var arm := 0.0
	var gaze := clampf(here().x * 0.03, -1.0, 1.0)
	var rage := 0.0
	for i in HANDS: if body.aims.has("th%d" % i): body.aims["th%d" % i].much = 0.0
	for i in THROWN: if body.aims.has("f%d" % i): body.aims["f%d" % i].much = 0.0
	if on: match move:
		"grasp":
			heave = 0.4 * hump(t, 0.1, 0.8, 2.8, 3.4)
			for k in goals.size():
				var u: float = clock - goals[k][1]
				if u < 0.85 or u > 2.2: continue
				var up := hump(u, 0.95, 1.12, 1.5, 2.2)
				_to("th%d" % HANDS[k % 7], goals[k][0] + Vector3(4.0, 6.0 * up - 26.0 * (1.0 - up), 0), 1.0)
		"leap":
			heave = 0.8 * hump(t, 0.2, 0.9, 2.2, 3.4)
			for k in goals.size():
				var u: float = clock - goals[k][1]
				if u > 3.2: continue
				var home_: Vector3 = body.bones.global_transform * body.bones.get_bone_global_rest(body.bones.find_bone("f%d" % THROWN[k])).origin
				var k_ := clampf((u - 0.65) / 0.83, 0.0, 1.0)
				var back := smoothstep(2.1, 3.2, u)
				var p := home_.lerp(goals[k][0] + Vector3(0, -3.0, 0), k_) + Vector3(0, 34.0 * 4.0 * k_ * (1.0 - k_), 0)
				_to("f%d" % THROWN[k], p.lerp(goals[k][0] - Vector3(0, 34, 0), back), 1.0 if u > 0.65 else 0.0)
		"wail":
			bow = -0.25 * hump(t, 0.2, 1.4, 3.0, 3.4)
			rage = hump(t, 0.3, 1.4, 3.0, 3.4)
			beat = swing(t, 1.6, 0.8)
		"palm":
			bow = 0.75 * hump(t, 0.3, 1.5, 2.2, 3.2)
			arm = hump(t, 0.2, 1.1, 2.3, 3.3)
			var fall := pow(clampf((t - 1.2) / 0.4, 0.0, 1.0), 3.0)
			if not goals.is_empty(): body.aims["arm"] = {"chain": ["arm0_-1", "arm1_-1"], "tip": ["palm_-1", Vector3(0, -0.6, 0.4)], "to": goals[0][0] + Vector3(0, lerpf(34.0, 2.0, fall), 0), "much": arm, "slack": 90.0}
			if t > 1.25 and t < 1.7: trail("palm_-1", Vector3(-0.6, 0, 0.4), Vector3(0.6, 0, 0.4))
		"close":
			heave = hump(t, 0.3, 1.6, 2.6, 3.3)
			bow = 0.4 * heave
		"gaze": gaze = eye_at * lerpf(1.0, -1.0, clampf((t - 1.4) / 2.0, 0.0, 1.0))
		"burial":
			bow = 0.6 * hump(t, 1.2, 2.9, 3.3, 4.0)
			heave = hump(t, 0.6, 2.9, 3.2, 4.0)
			rage = heave
			beat = swing(t, 3.0, 0.9)
	if arm <= 0.0 and body.aims.has("arm"): body.aims.arm.much = 0.0
	body.bow = near_to(body.bow, lerpf(bow, 2.1 if not second else 1.0, low), 6.0 if low <= 0.0 else 30.0, dt)
	body.heave = near_to(body.heave, heave, 7.0, dt)
	body.sway = near_to(body.sway, gaze * (1.0 - low), 4.0, dt)
	body.beat = near_to(body.beat, beat * 0.6, 14.0, dt)
	body.reach = near_to(body.reach, heave, 4.0, dt)
	body.slide = _off() * low
	if state != "come" and state != "split": body.rage = near_to(body.rage, rage, 8.0, dt)

func _to(bone: String, p: Vector3, much: float) -> void: body.aims[bone] = {"chain": [bone], "tip": [bone, Vector3.ZERO], "to": p, "much": much, "slack": 999.0}

## How far the largest has to slide so that its face, or later its eye, lies before you.
func _off() -> Vector3:
	var want: Vector3 = (Field.AT + Vector3(0, SINK, -17) - position) / me.scale
	var at: Vector3 = body.bones.get_bone_global_rest(body.bones.find_bone("tall")).origin
	var tip: Vector3 = body.bones.get_bone_global_rest(body.bones.find_bone("eye" if second else "f46")).origin + (me.core[1] if second else me.head[1]) - at
	return want - at - Basis(Vector3.RIGHT, 0.55 * (1.0 if second else 2.1)) * tip
