extends SceneTree
## Tries what the six beings of the two stories leave you (gifts.gd): each can be cast and does what it says. It ends with the number of failed checks.
##   godot --headless --path godot --script action/check/gifts.gd
var g; var bad := 0
func _is(what, ok, more = ""): 
	print("ok  " if ok else "BAD ", what, " ", more); bad += 0 if ok else 1
func run(t): for k in int(t*60): g.step(1/60.0)
func cast(m):
	g.hero.state = "move"; g.hero.stamina = 100.0; g.moves.waits.clear(); g.moves.ready = m
	var ok = g.moves.cast(); g.hero.timer = 0.0; run(0.6); return ok
func _init():
	g = load("res://action/action.tscn").instantiate(); g.file = ""; root.add_child(g)
	await process_frame
	g.set_process(false); g.bot = func(x): return x._idle()
	g.vows.slain = ["restorers","ascendants","concord","oco","depois","zenite"]
	g.begin(true); run(0.5)
	_is("six are known", g.gifts.known().size() == 6, g.moves.known())
	for w in g.wilds: if w.alive(): w.position += Vector3(300,0,0)
	g._wild("sodger", 9, [g.hero.position + Vector3(0,0,2.2)], 0.0)
	var w = g.wilds[-1]; w.hp = 9000.0; w.wake(); run(0.1)
	for m in g.gifts.known(): 
		w.position = g.hero.position + Vector3(0,0,2.2); w.velocity = Vector3.ZERO
		g.hero.hp = 100.0; g.hero.safe = 0.0
		_is(m + " can be cast", cast(m) and g.gifts.left.get(m,0.0) > 0.0)
		var hp = g.hero.hp; var his = w.hp
		if m == "shelter" or m == "devour":
			g.hero.safe = 0.0; g.gifts.left[m] = 1.0; g.hero.hurt(20.0, Vector3.ZERO)
			_is("  it keeps the blow off", g.hero.hp == hp)
			g.hero.safe = 9.0; run(1.3); _is("  and gives it back", w.hp < his, his - w.hp)
		if m == "remember":
			g.gifts.landed(w, 40.0, {"type": ""}); run(0.8); _is("  the echo comes", w.hp < his, his - w.hp)
		if m == "second_wind":
			g.gifts.dodged(); _is("  a dodge", g.gifts.keen == 1.6); g.gifts.might()
		if m == "blind_spot":
			_is("  they look elsewhere", g.gifts.shadow != null and w.foe == g.gifts.shadow and g.gifts.keen == 1.8)
			g.gifts.might(); _is("  until you strike", g.gifts.shadow == null and w.foe == null)
		if m == "prism": _is("  right type", g.Dex.power(g.gifts.kind(w, ""), w.kind.type) > 1.0, [g.gifts.kind(w,""), w.kind.type])
		g.gifts.clear()
	print(bad, " failed")
	quit(mini(bad, 1))
