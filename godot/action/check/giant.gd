extends SceneTree
## A scripted player fights the giant, without a screen and faster than real time. Run from the repository root:
##   godot --headless --path godot --script action/check/giant.gd -- [who=ladeira|vao|penumbra|perene|primor|sentenca|regaco|rascunho|vigilia|trovoada|alfim|pranto|ocaso|olvido|afa|yh|alvor|oco|depois|zenite|sachi] [skill=0..1] [seed=1] [runs=1] [city=salvador|istanbul|castle|...]
## skill is how often it gets out of the way. It prints one line for each run: WON or LOST, the time, what the giant had left and which attacks it made.

var options := {"who": "ladeira", "skill": "0.8", "seed": "1", "runs": "1", "city": ""}
var seen := {}
var roll := false
var used := {}
var hits := {}

func _init() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = _intent
	for i in int(options.runs):
		seed(int(options.seed) + i)
		used.clear()
		seen.clear()
		hits.clear()
		if options.city != "": g.Giants["journey"].key = options.city
		g.try_giant(options.who, options.city)
		var t := 0.0
		var last := ""
		var hp := 100.0
		var b = g.giant
		if options.city != "":                    # what you have about when you come there
			b._kit()
			for m in g.partner.team: g.partner.xp[m] = 1250.0 if options.city in ["salvador", "istanbul"] else g.Dex.xp_for(b.Arena.town(options.city).level)
			g.hero.flasks = 5
		while not g.over and t < 900.0 and b.state != "done":
			g.step(1.0 / 60.0)
			t += 1.0 / 60.0
			var now: String = b.move if b.state in ["wind", "act"] else b.state
			if now != last: used[now] = used.get(now, 0) + 1
			last = now
			if g.hero.hp < hp: hits[now] = hits.get(now, 0) + 1
			hp = g.hero.hp
		print("%s  seed %d  %d:%02d  giant %d%%  hero %d  flasks %d  falls %d  %s  hit during %s" % ["WON" if b.state == "done" else "LOST", int(options.seed) + i, int(b.stats.time) / 60, int(b.stats.time) % 60, roundi(b.hp / b.life * 100), g.hero.hp, g.hero.flasks, b.stats.falls, used, hits])
	quit()

func _intent(g) -> Dictionary:
	var i: Dictionary = g._idle()
	var b = g.giant
	var h = g.hero
	var skill := float(options.skill)
	var best = null
	for l in b.limbs.values(): if l.on and l.position.y < b.Field.AT.y + 1.0 and (best == null or l.position.distance_to(h.position) < best.position.distance_to(h.position)): best = l
	var away := Vector3.ZERO
	var key := "%s%d" % [b.move, int((b.clock - b.timer) * 10)]
	if b.get("threats") != null:
		away = _flee(b, h, i, skill)
	elif b.state in ["wind", "act"]:
		if not seen.has(key): seen[key] = randf() < skill
		if seen[key]:
			var l: Vector3 = b._in(h.position)
			if options.who == "vao":
				var c: Vector3 = b.Field.AT + b.goal.get(b.side, Vector3.ZERO)
				match b.move:
					"slam": if b.state == "wind" and b.timer > 0.65 and Vector2(h.position.x - c.x, h.position.z - c.z).length() < 9.5:
						away = h.position - c + Vector3(0.1, 0, 0)
						i.dodge = b.timer > 2.1 and h.state == "move"
					"clench": if b.state == "wind" and Vector2(h.position.x - c.x, h.position.z - c.z).length() < 10.5: away = h.position - c + Vector3(0.1, 0, 0)
					"rake", "clap": if absf(h.position.z - c.z) < 8.6 and (b.state == "wind" or b.timer < 0.7): away = Vector3(0, 0, 1.0 if h.position.z - b.Field.AT.z < 4.0 else -1.0)
					"slime", "links": away = Vector3(cos(b.clock * 0.9), 0, sin(b.clock * 0.9))
			else: match b.move:
				"sweep": if l.z > 9.0: away = b.position - h.position
				"charge": away = Basis(Vector3.UP, b.facing) * Vector3(signf(l.x + 0.01), 0, 0) if absf(l.x) < 9.0 and l.z > -4.0 else Vector3.ZERO
				"drop": away = h.position - b.position if Vector2(l.x, l.z).length() < 12.0 and b.state == "wind" else Vector3.ZERO
				"stamp":
					var p: Vector3 = b.aim + Basis(Vector3.UP, b.facing) * (b.FEET["fore_l" if b.body.hoof > 0.0 else "fore_r"])
					if b.state == "wind" and h.position.distance_to(p) < 8.5: away = h.position - p
				"houses", "lamps": away = (h.position - b.position).normalized().cross(Vector3.UP) + (b.position - h.position).normalized() * 0.4
	var quake: Vector3 = b.Field.AT + Vector3(0, 0, -10) if options.who == "vao" else b.position
	if b.state == "rise" and b.get("threats") == null and h.position.distance_to(quake) < 14.0: away = h.position - quake
	for w in b.waves:
		var gap: float = Vector2(h.position.x - w.p.x, h.position.z - w.p.z).length() - w.r
		if gap > 0.0 and gap < 2.6 and h.state == "move" and randf() < skill * 0.5:
			i.dodge = true
			i.move = (w.p - h.position).normalized()
			return i
	if h.hp < 45.0 and h.flasks > 0 and h.state == "move" and away == Vector3.ZERO:
		i.heal = true
		return i
	if away != Vector3.ZERO:
		away.y = 0
		i.move = away.normalized()
		i.sprint = true
	elif best:
		var d: Vector3 = best.position - h.position
		d.y = 0
		if d.length() > best.radius + 1.0:
			i.move = d.normalized()
			i.sprint = d.length() > 8.0
		else:
			i.attack = fmod(g.clock, 0.2) < 0.02
			i.move = d.normalized() * 0.3
	if g.partner.ready_part() >= 1.0 and fmod(g.clock, 1.0) < 0.02: i.partner = true
	return i

## Out of whatever is about to land where it stands: the nearest place that nothing hits soon.
func _flee(b, h, i: Dictionary, skill: float) -> Vector3:
	var soon := []
	for d in b.threats:
		var id: int = d.get_or_add("id", randi())
		if not seen.has(id): seen[id] = randf() < skill
		if seen[id] and d.left < 1.7: soon.append(d)
	if not soon.any(func(d): return b.inside(d, h.position, 0.9)): return Vector3.ZERO
	var best := Vector3.ZERO
	var cost := INF
	for r in [2.0, 4.0, 6.5, 9.0, 12.0, 16.0, 21.0]: for k in 16:
		var way := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 16.0)
		var p: Vector3 = h.position + way * r
		if b.flat(p - b.Field.AT).length() > b.reach(): continue
		var c: float = r
		for d in soon: if b.inside(d, p, 0.9): c += 40.0 / (0.3 + d.left)
		if c < cost:
			cost = c
			best = way
	var first := INF
	for d in soon: if b.inside(d, h.position, 0.3): first = minf(first, d.left)
	if first < 0.22 and h.state == "move": i.dodge = true
	return best
