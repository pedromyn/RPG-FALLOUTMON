extends SceneTree
## Tries the dash, the guard that breaks, and the two ways to spend aura. Run from the repository root:
##   godot --headless --path godot --script action/check/combat.gd
## With a screen, add -- out=C:/pictures/combat to take pictures as well.

var bad := 0
var g
var h
var hold := {}
var options := {}
var spot: Vector3

func _is(what: String, fine: bool, more = "") -> void:
	print("%s: %s" % [what, "OK" if fine else "FAILED %s" % more])
	if not fine: bad += 1

func _run(time: float) -> void: for i in roundi(time * 60.0): g.step(1 / 60.0)
func _press(what: Dictionary, time := 1 / 60.0) -> void:
	hold = what
	_run(1 / 60.0)
	hold = {}
	_run(time - 1 / 60.0)

func _picture(n: String) -> void:
	if not options.has("out"): return
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [options.out, n])

## A quiet enemy in front of you.
func _foe(species: String, lv: int, far := 2.0):
	for o in g.wilds: o.out = true
	g.still = 0.0
	g.owed = 0.0
	g.slow = 0.0
	h.state = "move"
	h.position = spot
	h.facing = PI
	h.velocity = Vector3.ZERO
	h.stamina = 100.0
	h.hp = 100.0
	h.edge = 0.0
	h.linked = 0.0
	h.breather = 0.0
	g.locked = null
	g.aura.clear()
	g._wild(species, lv, [spot + Vector3(0, 0, -far)], 0.0)
	var w = g.wilds[-1]
	w.kind.hp = 9000.0
	w.hp = 9000.0
	w.wake()
	w.cooldown = 99.0
	return w

func _init() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	root.size = Vector2i(1600, 900)
	seed(3)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	await _picture("title")
	g.set_process(false)
	g.bot = func(x):
		var i: Dictionary = x._idle()
		i.merge(hold, true)
		return i
	g.begin(true)
	h = g.hero
	spot = g.world.settle(Vector3(1.6, 0, 30.0), 0.32)[0]
	g.partner.reeling[g.partner.species] = 9999.0           # it must not help
	_run(0.3)

	print("--- the dash")
	var w = _foe("sodger", 1, 5.0)
	var right := Vector3(1, 0, 0)
	_press({"dash": true, "move": right}, 0.10)
	_is("it starts at once", h.state == "dash", h.state)
	await _picture("dash")
	_run(0.12)
	var far: float = h.position.distance_to(spot)
	_is("it carries you two to three and a half metres", far > 2.0 and far < 3.5, far)
	_is("and tires you a little", h.stamina < 90.0 and h.stamina > 75.0, h.stamina)
	_press({"dash": true})
	_is("without a direction there is none", h.state == "move", h.state)
	w = _foe("sodger", 1, 5.0)
	h.stamina = 5.0
	h.rest = 9.0
	_press({"dash": true, "move": right})
	_is("nor without stamina", h.state == "move", h.state)
	h.rest = 0.0
	w = _foe("sodger", 1)
	_press({"dash": true, "move": right})
	_is("a blow in its first moment is a perfect dodge", not h.hurt(10.0, Vector3.ZERO) and h.edge > 0.0 and g.aura.amount == 1000.0, g.aura.amount)
	w = _foe("sodger", 1, 5.0)
	_press({"dash": true, "move": right}, 0.18)
	_is("a blow at its end hits you", h.hurt(10.0, Vector3.ZERO) and h.hp < 100.0, h.hp)
	w = _foe("sodger", 1)
	_press({"attack": true}, 0.02)
	while w.hp == 9000.0 and h.state == "swing": _run(1 / 60.0)
	while g.still > 0.0: _run(1 / 60.0)
	_press({"dash": true, "move": right})
	_is("it cuts a swing short", h.state == "dash" and w.hp < 9000.0, h.state)
	var had: float = w.hp
	_press({"attack": true}, 0.14)
	_is("and the combo goes on after it", h.state == "swing" and h.combo == 1 and h.surge, [h.state, h.combo])
	_run(0.4)
	_is("its blow finds the enemy and wins aura", w.hp < had and g.aura.amount == 300.0, [w.hp, g.aura.amount])

	print("--- aura gets stale")
	w = _foe("sodger", 1)
	var won := []
	for i in 4:
		var was: float = g.aura.amount
		g.aura.gain(1000, "combo")
		won.append(g.aura.amount - was)
	_is("the same again is worth less", won == [1000.0, 600.0, 350.0, 200.0], won)
	var before: float = g.aura.amount
	g.aura.gain(1000, "dodge")
	_is("something else is worth all of it", g.aura.amount == before + 1000.0)

	print("--- the guard")
	w = _foe("sodger", 1)
	_is("weak monsters have none", not w.guarded())
	_is("the guardian has none either", not g.guardian.guarded() and not g.crab.guarded() and not g.master.guarded())
	w = _foe("cobblekit", 5)
	_is("strong ones have", w.guarded())
	_press({"attack": true}, 0.5)
	_is("a blow wears it", w.strain > 0.0 and w.strain < 20.0, w.strain)
	await _picture("guard")
	_run(6.0)
	_is("it recovers when you leave it", w.strain == 0.0, w.strain)
	w = _foe("cobblekit", 5)
	var time := 0.0
	hold = {"attack": true}
	while not w.broken and time < 30.0:
		w.position = h.position + h.forward() * 1.8
		w.cooldown = maxf(w.cooldown, 5.0)
		_run(1 / 60.0)
		time += 1 / 60.0
	hold = {}
	_is("only light blows break it in 3 to 12 seconds", time > 3.0 and time < 12.0, time)
	print("  it took %.1f s" % time)
	_is("it stands open", w.state == "stunned" and w.broken)
	_run(0.3)
	await _picture("broken")
	_run(3.4)
	_is("and closes again", not w.broken and w.state != "stunned", w.state)
	w = _foe("cobblekit", 5)
	w.wear(w.guard_size())
	var a0: float = w.hp
	w.hurt(100.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	_is("blows hurt it a quarter more", is_equal_approx(a0 - w.hp, 125.0), a0 - w.hp)

	print("--- the finishing blow")
	var done := []
	for open_ in [false, true]:
		w = _foe("cobblekit", 5, 3.6)
		if open_: w.wear(w.guard_size())
		_press({"finish": true})
		_is("not without aura", h.state == "move", h.state)
		g.aura.amount = 0.0
		g.aura.lately.clear()
		g.aura.gain(20000)
		_run(0.3)
		if open_: await _picture("ready")
		var was: float = w.hp
		_press({"finish": true}, 0.05)
		_is("it starts", h.state == "finish", h.state)
		_is("and nothing hurts you meanwhile", not h.hurt(50.0, Vector3.ZERO))
		var t := 0.0
		while w.hp == was and t < 4.0:
			_run(1 / 60.0)
			t += 1 / 60.0
		if open_: await _picture("finish")
		done.append(was - w.hp)
		_is("it lands, and takes the aura", w.hp < was and g.aura.amount < 1.0, [w.hp, g.aura.amount])
		_run(1.5)
		_is("you can move again", h.state == "move", h.state)
	_is("more than twice as much on a broken guard", done[1] > done[0] * 2.0, done)
	print("  damage: ", done)
	w = _foe("cobblekit", 5, 9.0)
	g.aura.gain(20000)
	_press({"finish": true}, 0.1)
	_is("too far away: nothing, and the aura stays", h.state == "move" and g.aura.ready())
	w = _foe("cobblekit", 5, 3.0)
	g.aura.gain(20000)
	_press({"finish": true}, 0.05)
	w.out = true
	w.hp = 0.0
	w.state = "faint"
	_run(2.0)
	_is("nobody there any more: the aura stays", g.aura.ready() and h.state == "move")
	_press({"aura": true}, 0.1)
	_is("aura mode when you ask for it", g.aura.on)

	print("--- every weapon")
	for arm in g.Dex.WEAPONS:
		if not arm in h.weapons: h.weapons.append(arm)
		w = _foe("cobblekit", 5)
		h.equip(arm)
		g.arms.fan = {}
		_press({"attack": true}, 0.15)
		_press({"dash": true, "move": right}, 0.05)
		_press({"attack": true}, 0.8)
		g.aura.amount = 0.0
		g.aura.gain(20000)
		var was: float = w.hp
		h.state = "move"
		w.position = h.position + Vector3(0, 0, -2.5)
		_press({"finish": true}, 1.0)
		var cut: bool = w.hp < was
		_run(2.0)
		_is("  %s" % arm, cut and h.state == "move", [w.hp, h.state])
	g.queue_free()
	await process_frame
	print("%d failed" % bad)
	quit(bad)
