extends "res://action/check/play.gd"
## A scripted player plays the opening: from the bottom of the well to the greenhouses, the Seed, the night, and out into the ruins. In between the game is closed and loaded again. Run from the repository root:
##   godot --headless --path godot --script action/check/opening.gd -- [skill=0.65] [seed=1]
## part=day goes only as far as the hollow, part=guard fights Garredoma (runs=3 skill=0.65 to balance it), part=night begins at the Seed; they can run side by side.
## With a screen, out=C:/pictures takes pictures on the way and counts triangles; light=1 in the light mode. It ends with the number of failed checks.

var FILE := "user://check_opening.json"
const Ways := preload("res://action/check/ways.gd")
const DT := 1.0 / 60.0
var bad := 0
var done := false
var g
var fell := 0

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _main() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	seed(int(options.seed))
	FILE = "user://check_opening%s.json" % options.get("part", "")
	RenderingServer.render_loop_enabled = not options.has("out")
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	var part: String = options.get("part", "")
	if part in ["", "day"]: await _day()
	if part in ["", "guard"]: await _guard()
	if part in ["", "night"]: await _night()
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	if not done: bad += 1
	print("%d failed" % bad)
	quit(bad)

func _open() -> void:
	if g:
		g.queue_free()
		await process_frame
	g = load("res://action/action.tscn").instantiate()
	g.file = FILE
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if options.has("light"): g.trim.set_light(true)
	g.begin()

func _pass(t: float) -> void: for i in int(t / DT): g.step(DT)
func _use() -> void:
	g.use()
	_pass(0.1)

## Pictures of what is on the screen now, if somebody asked for them.
func _look(name: String) -> void:
	if not options.has("out"): return
	RenderingServer.render_loop_enabled = true
	for k in 3:
		g.step(0.0001)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [options.out, name], 0.92)
	var r := root.get_viewport_rid()
	print("      %s: %d triangles, %d for shadows" % [name, RenderingServer.viewport_get_render_info(r, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), RenderingServer.viewport_get_render_info(r, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])
	RenderingServer.render_loop_enabled = false

## Walks there by itself and fights what attacks it. How many seconds it took, or -1. A fall starts the way anew.
func _walk(to: Vector3, near := 1.6) -> float:
	var place = g.world.place
	var line: Array = Ways._way(place.floor_, g.hero.position - place.AT, to - place.AT)
	if line.is_empty(): return -1.0
	var i := [0]
	g.bot = func(x):
		if x.in_fight() or x.hero.in_reach(): return _fight(x)
		var j: Dictionary = x._idle()
		while i[0] < line.size() - 1 and Vector2(x.hero.position.x - line[i[0]].x - place.AT.x, x.hero.position.z - line[i[0]].z).length() < 1.2: i[0] += 1
		j.move = ((line[i[0]] + place.AT - x.hero.position) * Vector3(1, 0, 1)).normalized()
		return j
	var t := 0.0
	while g.giant and g.hero.position.distance_to(to) > near and t < 240.0:
		g.step(DT)
		t += DT
		if g.over:
			fell += 1
			_pass(2.0)
			g.bot = null
			g.wake_up()
			return await _walk(to, near) if fell < 6 else -1.0
	g.bot = null
	return t if t < 240.0 else -1.0

func _day() -> void:
	done = false
	await _open()
	_is("a new game begins in the village", g.giant and g.giant.key == "home" and g.giant.chapter == "home")
	_is("with what you have at the start", g.partner.team == ["atrilebre"] and g.hero.weapons == ["blade"], [g.partner.team, g.hero.weapons])
	_pass(1.5)
	await _look("1-start")
	var o = g.giant
	_is("the gate is shut to you before you know why", _walk_gate(o) == "")
	g.hero.position = o.start()
	var t: float = await _walk(o.here.father, 2.0)
	_is("your father can be reached", t >= 0.0)
	_is("and talked to", g.usable() == "Talk to your father", g.usable())
	_use()
	await _look("2-father")
	_is("he sends you off", o.chapter == "told")
	while g.more_to_say(): _use()
	for who in ["potter", "carrier", "keeper"]:
		t = await _walk(o.here[who], 2.0)
		_is("%s after %d s" % [who, t], t >= 0.0 and g.usable() == o.LABEL[who], [g.usable(), g.hero.position])
		_use()
		if who == "carrier": await _look("3-stairs")
		while g.more_to_say(): _use()
	t = await _walk(o.here.watcher, 2.0)
	_is("watcher after %d s" % t, t >= 0.0 and g.usable() == o.LABEL.watcher, g.usable())
	await _look("4-street")
	g.hero.position = g.world.place.settle(o.AT + o.Home.at(PI * 0.80, 70.0, -8.0), 0.3)[0]
	_pass(0.1)
	_is("nobody gets past the ropes", g.hero.position.distance_to(o.here.watcher) < 3.0, g.hero.position)
	t = await _walk(g.world.place.goal(), 2.0)
	_is("the gate after %d s" % t, t >= 0.0 and g.usable() == "Walk to the hollow of the greenhouses", g.usable())
	await _look("5-gate")
	_use()
	o = g.giant
	_is("the hollow", o.key == "greens" and o.chapter == "greens" and g.abroad)
	_pass(1.0)
	await _look("6-hollow")
	g.hero.position = g.world.place.start()
	g.use()
	_pass(0.6)
	_is("and back home", g.giant.key == "home" and g.giant.chapter == "told" and g.hero.position.distance_to(g.world.place.goal()) < 6.0, g.hero.position)
	g.hero.position = g.world.place.goal()
	_use()
	o = g.giant
	for i in 5:
		var b: Vector4 = o.Green.BELLS[i]
		t = await _walk(o._stand(Vector3(b.x, 0, b.y)) if i < 4 else g.world.place.goal())
		o = g.giant
		_is("bell %d after %d s, %d health, fell %d times" % [i + 1, t, g.hero.hp, fell], t >= 0.0 and o.bell == i, o.bell)
		await _look("7-bell%d" % (i + 1))
	for k in o.chests.size(): _is("chest %d has a way to it" % (k + 1), not Ways._way(g.world.place.floor_, g.world.place.about.start, o.chests[k][0] - o.AT).is_empty())
	for m in o.HOMES: _is("%s has a home on the way" % m, not Ways._way(g.world.place.floor_, g.world.place.about.start, o._spot(m) - o.AT).is_empty(), o._spot(m))
	g.hero.position = o.chests[0][0] + Vector3(1.2, 0, 0)
	for w in g.wilds: w.reset()
	_use()
	_is("a chest gives food", g.pack.count.get("broth", 0) > 0 and o.chests[0][3], g.pack.count)
	g.save()
	done = true

func _guard() -> void:
	done = false
	var won := 0
	for run in int(options.get("runs", 1)):
		seed(int(options.seed) + run)
		await _open()
		g.Opening.load_from({"chapter": "greens", "bell": 4, "opened": [0]})
		g.try_giant("opening")
		var o = g.giant
		var k = o.keeper
		g.save()
		_pass(0.5)
		_is("it sleeps under the Seed", k.napping() and k.state == "calm" and not k.fighting())
		if run == 0: await _look("g1-asleep")
		g.hero.position = g.world.place.goal()
		_is("the Seed is out of reach while it is there", not o.lends().begins_with("Touch"), o.lends())
		g.hero.position = o._stand(Vector3(0, 0, -73))
		var t := 0.0
		var did := {}
		var last := ""
		var kept := {}
		g.bot = func(x): return _fight(x) if x.in_fight() else x._idle().merged({"move": ((k.position - x.hero.position) * Vector3(1, 0, 1)).normalized()}, true)
		while not k.friend and not g.over and t < 240.0:
			g.step(DT)
			t += DT
			if k.state == "wind" and last != "wind": did[k.move] = did.get(k.move, 0) + 1
			last = k.state
			if run == 0 and options.has("out"):
				for s in [["peck", "wind", 0.7], ["peck", "act", 0.05], ["peck", "act", 1.2], ["gust", "wind", 0.8], ["gust", "act", 0.5], ["rain", "act", 1.1], ["stamp", "wind", 0.8]]:
					var n := "g2-%s-%s-%s" % s
					if not kept.has(n) and k.move == s[0] and k.state == s[1] and k.timer >= s[2]:
						kept[n] = true
						await _look(n)
		g.bot = null
		print("      %s after %d s, %d health, %d flasks, it has %d of %d, %s" % ["won" if k.friend else "lost", t, g.hero.hp, g.hero.flasks, k.hp, k.kind.hp, did])
		if not k.friend: continue
		won += 1
		if run == 0: await _look("g3-beaten")
		_pass(12.0)
		_is("it lies down out of the way", k.body.asleep and k.position.distance_to(k.aside) < 1.5 and not g.in_fight(), k.position - o.AT)
		g.hero.position = g.world.place.goal()
		_is("now the Seed can be touched", o.lends() == "Touch the Seed", o.lends())
		if run == 0: await _look("g4-free")
		g.save()
		await _open()
		_is("and it is still so when you come back", g.giant.keeper.friend and g.giant.quiet and not g.in_fight())
	_is("won %d of %d" % [won, int(options.get("runs", 1))], won > 0)
	done = true

func _night() -> void:
	done = false
	if options.get("part") == "night":
		await _open()
		g.Opening.load_from({"chapter": "greens", "bell": 4, "opened": [0], "quiet": true})
		g.try_giant("opening")
	await _open()
	var t := 0.0
	var o = g.giant
	_is("loaded in the hollow, at the last bell", o.key == "greens" and o.bell == 4 and g.hero.position.distance_to(g.world.place.goal()) < 20.0 and g.abroad, g.hero.position)
	_is("with the chest open", o.chests[0][3] and not o.chests[1][3])
	g.hero.hurt(999.0, Vector3.ZERO)
	_pass(2.0)
	g.wake_up()
	o = g.giant
	_is("after a fall you get up there", o.key == "greens" and g.hero.hp == 100.0 and g.file != "")
	t = await _walk(g.world.place.goal())
	_is("the Seed", g.usable() == "Touch the Seed", g.usable())
	_use()
	_is("it comes down", o.filming())
	_pass(3.0)
	await _look("8-seed")
	_pass(1.6)
	await _look("8b-seed")
	_pass(1.0)
	await _look("8c-free")
	_pass(3.0)
	await _look("9-rain")
	_pass(3.5)
	o = g.giant
	_is("then it is night at home", o.key == "home_night" and o.chapter == "night" and o.film_ == "back", [o.key, o.film_])
	_pass(1.0)
	await _look("10-well")
	_pass(4.0)
	await _look("11-street")
	_pass(5.0)
	_is("and you walk yourself", not o.filming())
	await _look("12-night")
	await _open()
	o = g.giant
	_is("loaded in the night", o.key == "home_night" and o.chapter == "night")
	_pass(10.0)
	t = await _walk(o.here.father, 2.2)
	_is("your father waits", t >= 0.0 and g.usable() == "Talk to your father", g.usable())
	_use()
	for k in o.VERDICT.size():
		_is("line %d" % (k + 1), o.film_ == "verdict" and o.line == k, o.line)
		_pass(1.0)
		if k in [0, 2, 3, 5, 6]: await _look("13-line%d" % (k + 1))
		_use()
	_is("you have to go", o.chapter == "judged" and not o.filming() and g.pack.count.get("bun", 0) == 1, g.pack.count)
	await _look("14-judged")
	t = await _walk(g.world.place.goal(), 5.0)
	g.hero.position = g.world.place.goal()      # the last steps without the scripted player, because nothing is saved while it plays
	_pass(1.5)
	_is("into the ruins", g.giant == null and not g.abroad and g.world.place == null and g.hero.position.distance_to(Vector3(g.world.path_x(19.0), 0, 19.0)) < 2.0, g.hero.position)
	_is("where the light is theirs again", g.world.home.environment == g.world.air)
	await _look("15-ruins")
	await _open()
	_is("loaded there, the opening is over", g.giant == null and not g.abroad and g.Opening.chapter == "done" and g.pack.count.get("bun", 0) == 1, [g.giant, g.abroad, g.Opening.chapter, g.pack.count, g.saved.get("items")])
	g.queue_free()
	g = null
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	d.erase("opening")
	FileAccess.open(FILE, FileAccess.WRITE).store_string(JSON.stringify(d))
	await _open()
	_is("a game from before the opening goes on where it was", g.giant == null and g.Opening.chapter == "done")
	g.queue_free()
	await process_frame
	done = true

func _walk_gate(o) -> String:
	g.hero.position = g.world.place.goal()
	_pass(0.1)
	return g.usable()
