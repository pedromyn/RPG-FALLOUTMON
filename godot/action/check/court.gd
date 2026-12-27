extends "res://action/check/play.gd"
## The fights with the leaders of the three factions. Run from the repository root:
##   godot --headless --path godot --script action/check/court.gd                      tries the way there and back, each attack once, and the saved game
##   godot --headless --path godot --script action/check/court.gd -- fight=svalbard runs=3 skill=0.65      a scripted player fights the leader you reach from that city
## With a screen, add out=C:/pictures for pictures of every attack (only=svalbard for one leader, light=1 for the light mode). It ends with the number of failed checks.

const Places := preload("res://action/places.gd")
const DT := 1.0 / 60.0
var FILE := "user://check_court%d.json" % OS.get_process_id()
var bad := 0

func _main() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	if options.has("fight"): await _bouts()
	elif options.has("out"): await _pictures()
	else:
		await _story()
		await _attacks()
		print("%d failed" % bad)
	quit(bad)

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _pass(g, t: float) -> void: for i in int(t / DT): g.step(DT)

func _game(file := ""):
	var g = load("res://action/action.tscn").instantiate()
	g.file = file
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.begin(true)
	return g

func _cities() -> Array: return Places.COURTS.values().map(func(c): return c.from).filter(func(c): return not options.has("only") or options.only == c)

# ---- the way there and back ----
func _story() -> void:
	for city in _cities():
		if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
		var g = await _game(FILE)
		g.won = true
		for f in ["passed", "by_sea"]: g.quest.set(f, true)
		var J = g.Giants["journey"]
		J.led = []
		J.Garrison.fallen = []
		g.set_out(city)
		_pass(g, 0.3)
		for w in g.wilds: if not w in g.giant.post.guards: w.set("out", true)
		var at: Vector3 = g.giant._call_there()
		g.hero.safe = 9999.0
		g.hero.position = at
		_is(city + ": nobody calls while the post stands", not g.giant.summons)
		for w in g.giant.post.guards: w._faint()
		_pass(g, 8.0)
		g.hero.position = at
		_pass(g, 0.1)
		_is("they call once it has fallen", g.usable().begins_with("Answer the "), g.usable())
		var bag: Dictionary = g.pack.count.duplicate()
		g.use()
		var c = g.giant
		_is("you are in the court", c.species == "court" and g.abroad and g.world.place.key == Places.court_of(city), c.species)
		_is("the ground lies at height 0", absf(c.lord.position.y) < 0.4 and absf(g.hero.position.y) < 0.4, [c.lord.position, g.hero.position])
		_pass(g, 0.5)
		_is("you can go back at once", g.usable() == "Go back to " + Places.ALL[city].name, g.usable())
		_is("nobody fights yet", not g.in_fight())
		g.hero.position = c.lord.position + Vector3(0, 0, 3.0)
		_pass(g, 0.3)
		_is("they speak to you", g.more_to_say(), g.speech)
		while g.more_to_say(): g.use()
		_pass(g, 0.1)
		_is("you begin the fight", g.usable().begins_with("Fight the "), g.usable())
		g.use()
		_pass(g, 0.2)
		_is("the fight is on", g.in_fight() and c.lord.on)
		g.hero.position += Vector3(0, 0, 200)
		_pass(g, 0.2)
		_is("you cannot leave the square", Vector2(g.hero.position.x - 3000.0, g.hero.position.z).length() <= c.about.wide, g.hero.position)
		c.lord.hurt(99999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		_is("one blow does not skip the second half", c.lord.second and c.lord.alive() and c.lord.turning(), c.lord.hp)
		_pass(g, 6.0)
		g.hero.hp = 100.0
		while c.lord.alive(): c.lord.hurt(99999.0, Vector3.ZERO, {"type": "", "stagger": 0.0}) if not c.lord.turning() else g.step(DT)
		_pass(g, 3.0)
		_is("beaten: kneels and speaks", c.won and c.lord.beaten and c.lord.visible and g.more_to_say(), [c.won, c.lord.beaten, c.lord.visible])
		_is("nobody fights any more", not g.in_fight())
		while g.more_to_say(): g.use()
		_pass(g, 0.3)
		_is("it is remembered", c.side in J.led, J.led)
		_is("their people hold it against you", g.tree.swayed.values().min() <= -3, g.tree.swayed)
		_is("the vow knows it", g.vows.beaten.size() == 1, g.vows.beaten)
		_is("you can go", g.usable().begins_with("Go back to "), g.usable())
		g.use()
		_pass(g, 1.0)
		_is("you stand in the city again", g.giant.species == "journey" and g.giant.key == city and g.hero.position.distance_to(at) < 6.0, [g.giant.species, g.hero.position, at])
		_is("nobody calls a second time", not g.giant.summons and not g.usable().begins_with("Answer"))
		_is("with your food and the prize", g.pack.count.values().reduce(func(a, b): return a + b, 0) > bag.values().reduce(func(a, b): return a + b, 0))
		g.save()
		g.queue_free()
		await process_frame
		J.led = []
		g = await _game(FILE)
		_pass(g, 0.3)
		_is("saved and loaded", J.led.size() == 1 and g.giant.key == city, [J.led, g.giant.key])
		g.queue_free()
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))

# ---- each attack once ----
func _open(city: String):
	var g = await _game()
	g.try_giant("court", city)
	_pass(g, 0.2)
	for m in ["leossada", "medulustre", "trilobo", "jacorte"]: if not g.partner.has(m): g.partner.join(m, 1.0)
	g.giant._lead()
	return g

func _attacks() -> void:
	for city in _cities():
		var g = await _open(city)
		var l = g.giant.lord
		l.begin()
		for half in 2:
			_turned(l, half == 1)
			for m in l._leads():
				g.hero.hp = 100.0
				g.hero.safe = 0.0
				g.hero.state = "move"
				g.hero.velocity = Vector3.ZERO
				g.over = false
				g.partner.position = l.heart + Vector3(20, 0, 0)
				l.position = l.heart
				l._enter("chase")
				g.hero.position = l.heart + Vector3(0, 0, 2.4 if m in ["fists", "dare", "cuts", "staff", "quake"] else 3.6 if m in ["stomp", "coil"] else 6.0)
				if m == "choir": l.called_them = false
				_do(l, m)
				var t := 0.0
				while l.state in ["wind", "act"] and t < 9.0:
					g.step(DT)
					t += DT
				var hit: bool = g.hero.hp < 100.0
				_is("%s %s %s, %.1f s, %d damage" % [city, m, "later" if half else "first", t, 100 - g.hero.hp], t < 9.0 and (hit or m in ["dare", "blink", "choir", "sign"]), "too long" if t >= 9.0 else "it hit nothing")
				_pass(g, 1.2)
				if l.get("crew"): for w in l.crew: w.out = true
		g.queue_free()
		await process_frame

## Into the second half, or back.
func _turned(l, on: bool) -> void:
	l.second = on
	l._become(l.form if on else l.self_)

## Makes it begin this attack now.
func _do(l, m: String) -> void:
	l.before = ""
	l.foe = null
	l.choice = 9.0
	l._enter("wind")
	l.count = 0
	l.marks.clear()
	l.spots.clear()
	l.game.tricks.city.met.erase(l)
	l.aim = l._ahead()
	l.move = m
	l._show(l._way())

# ---- whole fights ----
func _bouts() -> void:
	var won := 0
	for i in int(options.runs):
		seed(int(options.seed) + i)
		seen.clear()
		var g = await _open(options.fight)
		g.bot = _intent
		g.hero.equip("plates")
		g.giant.lord.begin()
		var l = g.giant.lord
		var time := 0.0
		var half := 0.0
		var used := {}
		var last := ""
		var hurts := {}
		while l.on and not g.over and time < 400.0:
			var was: float = g.stats.hurt
			g.step(DT)
			if g.stats.hurt > was: hurts[l.move] = hurts.get(l.move, 0) + int(g.stats.hurt - was)
			time += DT
			if l.second and half == 0.0: half = time
			if l.state == "wind" and l.timer < DT * 1.5: used[l.move] = used.get(l.move, 0) + 1
			last = l.state
		if l.beaten: won += 1
		print("%s seed %d: %s after %d s (second half at %d), %d%% left of %d, you %d health, %d flasks, %d damage taken, %s, %s, hurt by %s" % [options.fight, int(options.seed) + i, "won" if l.beaten else "lost" if g.over else "STUCK in " + last, time, half, 100.0 * l.hp / l.kind.hp, l.kind.hp, g.hero.hp, g.hero.flasks, g.stats.hurt, g.hero.weapon, used, hurts])
		g.queue_free()
		await process_frame
	print("%s: %d of %s won" % [options.fight, won, options.runs])

## It gets off a mark on the ground just before it is full, reads the attacks that have a safe place, and rolls through waves.
func _intent(g) -> Dictionary:
	var i: Dictionary = super(g)
	var l = g.giant.lord
	var safe := Vector3.INF
	if l.state == "wind" and l.timer > 0.5:
		var away: Vector3 = (g.hero.position - l.position) * Vector3(1, 0, 1)
		if l.move in ["sweep", "reap"]: safe = l.position + away.normalized() * (l.radius + 0.7) if away.length() < 6.5 else l.position + away.normalized() * 13.0
		elif l.move in ["coil", "stomp"]: safe = l.position + away.normalized() * (8.0 if l.move == "coil" else 6.0)
		if l.move in ["coil", "stomp"] and away.length() > (7.2 if l.move == "coil" else 5.2): safe = Vector3.INF
		if l.move == "eclipse": safe = l.position + (g.hero.position - l.position).normalized() * 1.6
		elif l.move == "salute":
			for p in l.spots: if p.distance_to(g.hero.position) < safe.distance_to(g.hero.position): safe = p
	if safe != Vector3.INF:
		i = g._idle()
		if safe.distance_to(g.hero.position) > 0.8:
			i.move = _steer(g, safe)
			i.sprint = true
	elif l.state == "act" and l.move == "dare": i.attack = i.attack and randf() > float(options.skill)
	return i

func _dodge(g) -> Vector3:
	var h: Vector3 = g.hero.position
	for w in g.tricks.city.waves:
		var id := "wave" + str(w.node.get_instance_id())
		if not seen.has(id): seen[id] = randf() < float(options.skill)
		var d: Vector3 = h - w.p
		d.y = 0
		if seen[id] and d.length() > w.r and d.length() - w.r < 1.3:
			seen[id] = false
			return -d.normalized()
	for e in g.fx.live:
		if not e.node is MeshInstance3D or not e.node.mesh is PlaneMesh or not e.node.material_override is ShaderMaterial or not e.node.material_override.shader.resource_path.ends_with("telegraph.gdshader"): continue
		var left: float = e.life - e.age
		if left > 0.24 or left < 0.04 or e.node.mesh.size.x > 15.0: continue
		var p: Vector3 = e.node.global_transform.affine_inverse() * h
		var lane: bool = e.node.material_override.get_shader_parameter("lane") == true
		if lane and (absf(p.x) > e.node.mesh.size.x * 0.5 + 0.2 or absf(p.z) > e.node.mesh.size.y * 0.5) or not lane and Vector2(p.x, p.z).length() > e.node.mesh.size.x * 0.5 + 0.2: continue
		var id := "mark" + str(e.node.get_instance_id())
		if not seen.has(id): seen[id] = randf() < float(options.skill)
		if not seen[id]: continue
		seen[id] = false
		return e.node.global_basis.x * (1.0 if p.x > 0.0 else -1.0) if lane else (h - e.node.position + Vector3(0.01, 0, 0)).normalized()
	return Vector3.ZERO

# ---- pictures ----
func _pictures() -> void:
	root.size = Vector2i(int(options.get("w", "1120")), int(options.get("h", "630")))
	for city in _cities():
		var g = await _open(city)
		g.trim.choose(options.has("light"))
		var l = g.giant.lord
		g.hero.safe = 9999.0
		var n := 0
		var shots: Array = [["arrive", 0.6, false]]
		var leads: Dictionary = l.LEADS_.merged(l.LATER)
		if options.has("later"): leads = l.LATER
		for m in leads:
			shots.append([m, leads[m] * 0.8, false])
			shots.append([m, leads[m] + {"leap": 0.52, "sign": 1.52, "salute": 0.06, "plate": 0.7, "rain": 0.9, "gates": 1.0, "quake": 0.7, "lunge": 0.14, "rush": 0.3, "eclipse": 0.06, "volley": 0.05, "machines": 0.5, "choir": 0.6}.get(m, 0.10), true])
		for t in [0.9, 1.5, 2.6]: shots.append(["turn", t, true])
		for s in shots:
			if options.has("move") and not s[0] in options.move.split(","): continue
			g.hero.safe = 9999.0
			g.hero.state = "move"
			g.partner.position = l.heart + Vector3(6, 0, 5)
			l.velocity = Vector3.ZERO
			if s[0] != "arrive":
				if not l.on: l.begin()
				_turned(l, options.has("later") or not s[0] in l.LEADS_)
				if s[0] == "choir": l.called_them = false
				l.position = l.heart
				l._enter("chase")
				g.hero.position = l.heart + Vector3(0.6, 0, 3.4 if s[0] in ["fists", "dare", "cuts", "staff"] else 7.5)
				g.hero.facing = PI
				g.yaw = 0.35
				g.pitch = 0.22
				if s[0] == "turn":
					_turned(l, false)
					l.second = true
					l.move = "turn"
					l._enter("act")
					l._turn()
				else: _do(l, s[0])
			_pass(g, s[1] + (float(options.get("late", "0")) if s[2] else 0.0))
			g.hud.queue_redraw()
			for k in 3: await process_frame
			var info := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			await RenderingServer.frame_post_draw
			var file: String = "%s/%s_%02d_%s.jpg" % [options.out, city, n, s[0]]
			root.get_texture().get_image().save_jpg(file, 0.88)
			print(file, "  ", info / 1000, " thousand triangles")
			n += 1
		g.queue_free()
		await process_frame
