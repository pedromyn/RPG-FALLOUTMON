extends "res://action/check/play.gd"
## Tries that the game is one whole: out of the dome with your own monsters and gear, saved in a city, loaded there again, and back home. Run from the repository root:
##   godot --headless --path godot --script action/check/world.gd
## With walk=salvador,kyoto (or walk=all) a scripted player walks the whole way of those places and fights what attacks it, and it prints who started what. skill is how often it dodges.
## It ends with the number of failed checks.

var FILE := "user://check_world%d.json" % OS.get_process_id()
const DT := 1.0 / 60.0
var bad := 0
var done := false

func _main() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	seed(int(options.seed))
	if options.has("walk"): await _walks(options)
	elif options.has("giants"): await _giants(options)
	else: await _whole()
	if not done: bad += 1
	print("%d failed" % bad)
	quit(bad)

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _game():
	var g = load("res://action/action.tscn").instantiate()
	g.file = FILE
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.begin(true)
	return g

func _pass(g, t: float) -> void: for i in int(t / DT): g.step(DT)

func _whole() -> void:
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	var g = await _game()
	for s in ["lunaleia", "candelhart"]: g.partner.join(s, 1000.0)
	g.give("axe")
	g.quest.passed = true
	g.quest.step = "thanked"
	g.quest.ending = "calmed"
	g.quest.sea = "done"
	g.quest.sea_ending = "beaten"
	g.quest.rail = "done"
	g.quest.rail_ending = "beaten"
	g.quest.city = "asked"
	g.quest.city_ending = "beaten"
	g.pack.add("bun")
	g.hero.position = g.world.Capital.START
	_pass(g, 0.3)
	g.hero.position = g.world.Capital.WAY
	_pass(g, 0.1)
	_is("shut before the dome breaks", g.usable() != "Walk out into the world", g.usable())
	g.won = true
	_pass(g, 0.1)
	_is("open after it", g.usable() == "Walk out into the world", g.usable())
	g.use()
	_is("you are in Salvador", g.abroad and g.giant.key == "salvador" and g.world.place != null)
	_pass(g, 1.0)
	_is("with your own monsters", g.partner.team == ["atrilebre", "lunaleia", "candelhart"], g.partner.team)
	_is("and your own weapons", g.hero.weapons == ["blade", "axe"], g.hero.weapons)
	_is("and your food", g.pack.count.get("bun", 0) == 1, g.pack.count)
	g.giant._open(0)
	var food: Dictionary = g.pack.count.duplicate()
	g.giant.go(1)
	_pass(g, 0.5)
	_is("food from a chest comes along", g.pack.count == food, [food, g.pack.count])
	_is("the next place is harder", g.giant.strength() == 11 and g.giant.places.values().all(func(p): return p[0].lv in [11, 12]))
	g.partner.xp["lunaleia"] = 3210.0
	g.save()
	g.queue_free()
	await process_frame
	g = await _game()
	_pass(g, 0.3)
	_is("loaded where you were", g.abroad and g.giant.key == "root_road", g.giant)
	_is("with what the monsters learned", g.partner.xp["lunaleia"] == 3210.0 and g.partner.level("lunaleia") > 10, g.partner.xp)
	_is("and the food", g.pack.count == food, g.pack.count)
	g.giant.go(-1)
	_is("the opened chest stays open", g.giant.chests[0][3])
	g.giant.go(1)
	g.set_out("mercy")
	_pass(g, 0.3)
	_is("Mercy is in it too", g.giant.species == "mercy" and g.partner.team.size() == 3)
	g.queue_free()
	await process_frame
	g = await _game()
	_pass(g, 0.3)
	_is("and can be loaded", g.giant and g.giant.species == "mercy")
	g.giant._go("blades_road", true)
	_is("and left", g.giant.key == "blades_road")
	g.hero.hurt(999.0, Vector3.ZERO)
	_pass(g, 0.5)
	g.wake_up()
	_is("after a fall you get up in the same place", g.giant.key == "blades_road" and g.hero.hp == 100.0 and g.abroad and g.file != "")
	g.hero.position = g.giant.fire + Vector3(1, 0, 0)
	for w in g.wilds: w.reset()
	_pass(g, 0.05)
	_is("the fire halfway", g.usable() == "Rest at the fire", g.usable())
	g.use()
	g.queue_free()
	await process_frame
	g = await _game()
	_is("where you go on", g.hero.position.distance_to(g.giant.fire) < 3.0, g.hero.position)
	g.set_out("salvador")
	_pass(g, 0.5)
	g.hero.position = g.world.place.start()
	_pass(g, 0.1)
	_is("the way home", g.usable() == "Go back to the soldiers' city", g.usable())
	g.use()
	_pass(g, 1.5)
	_is("leads to the gate", g.giant == null and not g.abroad and g.world.capital.here(Vector2(g.hero.position.x, g.hero.position.z)) and g.world.place == null and g.world.capital.visible, g.hero.position)
	g.queue_free()
	await process_frame
	g = await _game()
	_is("saved as at home", g.giant == null and "root_road" in g.Giants["journey"].far, g.Giants["journey"].far)
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	done = true

func _walks(o: Dictionary) -> void:
	for n in int(o.runs):
		var g = load("res://action/action.tscn").instantiate()
		g.file = ""
		root.add_child(g)
		await process_frame
		g.set_process(false)
		g.bot = func(x): return x._idle()
		g.begin(true)
		for s in ["parcoil", "candelhart", "cobblekit", "lunaleia"]: g.partner.join(s, 1000.0)
		g.give("diver")
		g.give("cleaver")
		for w in g.arms.styles.ALL: if not w in g.hero.weapons: g.hero.weapons.append(w)
		g.hero.equip("sword")
		for f in ["knot", "laces", "glass"]: g.hero.finds.append(f)
		g.hero.most = 5
		var J = g.Giants["journey"]
		for k in J.Places.ALL.keys() if o.walk == "all" else o.walk.split(","):
			for m in g.partner.team: g.partner.xp[m] = g.Dex.xp_for(mini(J.Places.ALL[k].level, 35))
			g.over = false
			g.set_out(k)
			var i := [0]
			var at: Array = g.giant.way
			var count := {"attacked": 0, "warned": 0, "quarrels": 0}
			var was := {}
			g.bot = func(x):
				if x.in_fight() or x.hero.in_reach(): return _fight(x)
				var j: Dictionary = x._idle()
				while i[0] < at.size() - 1 and Vector2(x.hero.position.x - at[i[0]].x, x.hero.position.z - at[i[0]].z).length() < 2.0: i[0] += 1
				j.move = (at[i[0]] - x.hero.position) * Vector3(1, 0, 1)
				j.move = j.move.normalized()
				if x.usable() in ["Ride the lift up to the castle"]: j.use = true
				return j
			var t := 0.0
			var hp := 100.0
			var last := 0
			var since := 0.0
			while not g.over and t < 900.0 and i[0] < at.size() - 1:
				g.step(DT)
				t += DT
				if g.hero.hp < hp - 0.5 and options.has("tell"): print("  %.1f s  %d -> %d  near %s" % [t, hp, g.hero.hp, g.wilds.filter(func(w): return w.alive() and w.position.distance_to(g.hero.position) < 9.0).map(func(w): return "%s %d %s" % [w.species, w.lv, w.state])])
				hp = g.hero.hp
				if i[0] != last or g.in_fight():
					last = i[0]
					since = t
				if t - since > 6.0:                       # the scripted player is no pathfinder: past what it hangs on
					i[0] += 1
					since = t
					g.hero.position = g.world.settle(at[mini(i[0], at.size() - 1)], 0.32)[0]
				for w in g.giant.places.values().map(func(x): return x[0]):
					var now := "feud" if w.feud else "warned" if w.patience > 0.0 else "attacked" if w.fighting() else ""
					if now != was.get(w, "") and now != "": count[{"feud": "quarrels"}.get(now, now)] += 1
					was[w] = now
			print("%s lv %d: %s after %d s, %d%% of the way, %d beaten of %d, %d health %d flasks, attacked %d, warned %d, quarrels %d" % [k, g.giant.strength(), "FELL" if g.over else "through", t, 100 * i[0] / (at.size() - 1), g.giant.beaten, g.giant.places.size(), g.hero.hp, g.hero.flasks, count.attacked, count.warned, count.quarrels / 2])
		g.queue_free()
		await process_frame
	done = true

## The giants in their cities: that both stand on open ground there, that you can walk to them, and that winning brings you back.
func _giants(o: Dictionary) -> void:
	for k in ["salvador", "istanbul", "castle", "svalbard", "kyoto", "severity", "hongkong", "cairo", "temple", "mercy"]:
		if o.giants != "all" and o.giants != k: continue
		var g = await _game()
		g.partner.join("lunaleia", 1000.0)
		g.set_out(k)
		var J = g.giant
		var aside: bool = k == "mercy"            # a place of its own kind
		var town: Vector3 = g.world.Willow.AT if aside else g.world.place.AT
		var spot: Vector3 = J.Arena.near(k) + town
		if not aside: _is(k + ": the way comes by", J.way.any(func(p): return p.distance_to(spot) < 40.0), J.way.map(func(p): return snappedf(p.distance_to(spot), 1.0)).min())
		g.hero.position = g.world.settle(spot + Vector3(3, 0, 3), 0.32)[0]
		for w in g.wilds: w.reset()
		_pass(g, 0.05)
		_is(k + ": you can wake it", g.usable().begins_with("Wake"), g.usable())
		g.use()
		_is(k + ": it stands in the city", g.giant.get("city") == k and g.abroad and (aside or g.world.place != null))
		_pass(g, 5.5)
		var F = g.giant.Field
		var free := 0
		for i in 48:
			var p: Vector3 = F.AT + Vector3(sin(i * TAU / 16), 0, cos(i * TAU / 16)) * [8.0, 16.0, 24.0][i / 16]
			if g.world.settle(p, 0.32)[0].distance_to(p) < 1.5: free += 1
		print("  %d of 48 places around it are open ground" % free)
		_is(k + ": you stand on its ground", absf(g.hero.position.y - F.AT.y) < 1.6, g.hero.position)
		g.giant.second = true
		g.giant.hp = 1.0
		g.giant._lose(5.0)
		_pass(g, 5.5)
		await process_frame
		await process_frame
		_pass(g, 0.5)
		_is(k + ": beaten, you are in the city again", g.giant.species == ("mercy" if aside else "journey") and g.giant.key == k and g.Giants["journey"].settled.size() > 0 and (aside or g.world.place.AT == g.world.place.FAR))
		_is(k + ": and it sleeps on", not g.usable().begins_with("Wake"), g.usable())
		for i in 12: if g.grove.mode == "":
			for w in g.wilds: w.reset()                # a monster that found you would make it wait
			_pass(g, 0.5)
		var aspect: String = g.tree.GIANTS[g.giant.Arena.about(k).who]
		_is(k + ": you are asked what becomes of its aspect", g.grove.mode == "fate" and g.grove.aspect == aspect, [g.grove.mode, g.grove.aspect, g.in_fight(), g.dark])
		var how := "destroyed" if k == "salvador" else "planted"
		g.grove.held = 1.0
		g.grove.at = 1 if how == "destroyed" else 0
		g.grove._pick()
		_is(k + ": the branch opens", g.tree.fate(aspect) == how and g.tree.open(aspect) and g.grove.mode == "")
		_is(k + ": it goes only if you destroy it", (g.giant.lair == null) == (how == "destroyed"))
		g.queue_free()
		await process_frame
		g = await _game()
		_is(k + ": saved", g.Giants["journey"].settled.size() > 0 and g.giant._giant() == "" and g.tree.fate(aspect) == how)
		g.queue_free()
		await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	done = true
