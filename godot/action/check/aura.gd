extends SceneTree
## Tries the aura meter: what fills it, what costs some, and what aura mode does. Run from the repository root:
##   godot --headless --path godot --script action/check/aura.gd
## With a screen, add -- out=C:/pictures/aura to take pictures of it as well.

var bad := 0
var g

func _is(what: String, fine: bool, more = "") -> void:
	print("%s: %s" % [what, "OK" if fine else "FAILED %s" % more])
	if not fine: bad += 1

func _picture(n: String, options: Dictionary) -> void:
	if not options.has("out"): return
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [options.out, n])

func _init() -> void:
	var options := {}
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	root.size = Vector2i(1600, 900)
	seed(4)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var swing := {"on": false}
	g.bot = func(x):
		var i: Dictionary = x._idle()
		i.attack = swing.on
		return i
	g.begin(true)
	var a = g.aura
	var w = g.wilds[2]                                # the sodger asleep on the path, made too tough to fall
	for o in g.wilds: if o != w and o != g.rival: o.out = true
	w.kind.hp = 9000.0
	w.hp = 9000.0
	g.hero.position = g.world.settle(w.position + Vector3(0, 0, 1.7), 0.32)[0]
	g.hero.facing = PI
	g.yaw = 0.5
	g.world.walker(g.hero.position)
	g.partner.position = g.hero.position + Vector3(-1.6, 0, 0.4)
	for i in 5: g.step(1 / 60.0)
	_is("it starts empty", a.amount == 0.0 and a.rank() == "NPC", a.amount)

	swing.on = true
	var most := 0.0
	for i in 150:
		g.hero.safe = 1.0
		g.step(1 / 60.0)
		most = maxf(most, a.amount)
		if g.hero.combo == 2 and a.amount >= 1500.0: break
	_is("a sneak attack gives 500 and the whole combo 1000", most == 1500.0, most)
	await _picture("combo", options)
	swing.on = false

	var had: float = a.amount
	g.hero.state = "roll"
	g.hero.safe = 0.3
	g.hero.edge = 0.0
	g.hero.hurt(10.0, Vector3.ZERO)
	_is("a perfect dodge gives 1000", a.amount == had + 1000.0, a.amount)
	g.hero.state = "move"
	g.hero.safe = 0.0
	g.hero.hurt(10.0, Vector3.ZERO)
	_is("a hit costs 500", a.amount == had + 500.0, a.amount)
	_is("no aura mode yet", not a.on and a.might() == 1.0 and a.luck() == 1.0)
	for i in 6: g.step(1 / 60.0)
	await _picture("hit", options)

	a.gain(9000)
	_is("full: it waits for you", a.ready() and not a.on and a.might() == 1.0)
	g.hero.safe = 0.0
	g.hero.hurt(1.0, Vector3.ZERO)
	_is("and a hit does not take it", a.ready(), a.amount)
	g.hero.state = "move"
	a.begin()
	_is("aura mode starts when you ask", a.on and a.visible and a.might() > 1.0 and a.luck() > 1.0)
	var lucky: float = w.chance()
	a.on = false
	var plain: float = w.chance()
	a.on = true
	_is("it doubles the chance to catch, up to 95%", lucky == minf(plain * 2.0, 0.95) and lucky > plain, [plain, lucky])
	g.hero.hp = 100.0
	for i in 24: g.step(1 / 60.0)
	await _picture("mode-start", options)
	swing.on = true
	for i in 100: g.step(1 / 60.0)
	await _picture("mode-fight", options)
	swing.on = false
	w.out = true
	a._start()
	a.amount = a.FULL
	var time := 0.0
	while a.on and time < 30.0:
		g.step(1 / 60.0)
		time += 1 / 60.0
	_is("it runs out after %d seconds" % int(a.LASTS), absf(time - a.LASTS) < 0.5 and not a.visible and a.amount == 0.0, time)

	w.out = false
	for arm in ["lantern", "vane", "globe"]:                 # three spells in a row are a combo too
		a.clear()
		if not arm in g.hero.weapons: g.hero.weapons.append(arm)
		g.hero.equip(arm)
		w.reset()
		w.hp = 9000.0
		w.position = g.world.settle(g.hero.position + g.hero.forward() * 2.2, 0.5)[0]
		w.notice = 1.0
		w.wake()
		var top := 0.0
		swing.on = true
		for i in 240:
			g.hero.safe = 1.0
			g.hero.stamina = 100.0
			g.step(1 / 60.0)
			top = maxf(top, a.amount)
			if top >= 1000.0: break
		swing.on = false
		for i in 60:
			g.hero.safe = 1.0
			g.step(1 / 60.0)
		_is("three spells with the %s give 1000, once" % arm, a.amount == 1000.0, a.amount)

	a.gain(3000)
	g.rest()
	_is("a rest empties it", a.amount == 0.0)
	a.gain(20000)
	a.begin()
	g.lose()
	_is("a defeat ends it", a.amount == 0.0 and not a.on)
	g.queue_free()
	await process_frame
	print("%d failed" % bad)
	quit(bad)
