extends SceneTree
## Goes through the side quest of the lost brother, from the kite in Hong Kong to the nest and home again, once for each thing that can have become of Trovoada, and saves it on the way. Ends with the number of failed checks. Run from the repository root:
##   godot --headless --path godot --script action/check/lost.gd [-- only=calls]          (calls, sleeps, gone)

const FILE := "user://check_lost_%s.json"
const DT := 1.0 / 60.0
var bad := 0
var file := ""

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _game():
	var g = load("res://action/action.tscn").instantiate()
	g.file = file
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.begin(true)
	return g

func _pass(g, t: float) -> void:
	for i in int(t / DT):
		g.hero.hp = 100.0
		g.step(DT)

## Stands by one of the things of the quest and uses it.
func _use(g, what: String, says: String) -> void:
	var there: bool = g.giant.lost.things.has(what)
	_is("%s: %s is there" % [g.giant.key, what], there)
	if not there: return
	g.speech = {}
	g.hero.position = g.world.settle(g.giant.lost.things[what][1] + Vector3(1.0, 0, 0.6), 0.32)[0]
	for w in g.wilds: w.reset()
	_pass(g, 0.05)
	_is("  you can use it", g.usable() == says, g.usable())
	g.use()

func _to(g, k: String) -> void:
	g.set_out(k)
	_pass(g, 0.3)

func _init() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	for how in ["calls", "sleeps", "gone"]:
		if o.has("only") and o.only != how: continue
		file = FILE % how
		if FileAccess.file_exists(file): DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
		print("Trovoada: ", how)
		var g = await _game()
		g.partner.join("lunaleia", 1000.0)
		var J = g.Giants["journey"]
		if how != "calls": J.settled.append("trovoada")
		if how != "calls": g.tree.fates["binah"] = "destroyed" if how == "gone" else "planted"
		_to(g, "backs_road")
		_is("no scale before you know of it", not g.giant.lost.things.has("scale"))
		_to(g, "hongkong")
		_use(g, "kite", "Read what is written on the kite")
		_is("it says who speaks", g._hears() and g.more_to_say())
		_is("the list says what to do", g.side.lines().size() == 4, g.side.lines())
		_use(g, "scale", "Hold the scale to your ear")
		_to(g, "backs_road")
		_use(g, "scale", "Hold the scale to your ear")
		g.save()
		g.queue_free()
		await process_frame
		J.Lost.load_from({})
		g = await _game()
		_is("saved: two scales", J.Lost.step == "asked" and J.Lost.scales.size() == 2, [J.Lost.step, J.Lost.scales])
		_to(g, "backs_road")
		_is("each lies there once", not g.giant.lost.things.has("scale"))
		_to(g, "fleet_road")
		_use(g, "scale", "Hold the scale to your ear")
		_is("the kite calls you", J.Lost.step == "sky")
		_to(g, "hongkong")
		_use(g, "roof", "Hold on to the kite")
		_pass(g, 0.3)
		_is("you are in the nest", J.key == "nest" and g.giant.species == "journey" and g.world.place.key == "nest", J.key)
		_is("it is not on the journey", not "nest" in J.far)
		_is("chests and monsters", g.giant.chests.size() == 4 and g.giant.places.size() == 6, [g.giant.chests.size(), g.giant.places.size()])
		_is("the way leads up to him", g.giant.way.size() > 20)
		_use(g, "beds", "Look at the two hollows")
		g.speech = {}
		g.hero.position = g.world.settle(g.world.place.start() + Vector3(0.5, 0, 0), 0.32)[0]
		_pass(g, 0.05)
		_is("you can go down again", g.usable() == "Go back to Hong Kong", g.usable())
		g.use()
		_pass(g, 0.3)
		_is("and stand on the roof", J.key == "hongkong" and g.giant.lost.things.has("roof") and g.hero.position.distance_to(g.giant.lost.things.roof[1]) < 9.0)
		_use(g, "roof", "Hold on to the kite")
		_pass(g, 0.3)
		g.save()
		g.queue_free()
		await process_frame
		g = await _game()
		_is("saved: you are in the nest", J.key == "nest" and g.giant.species == "journey", J.key)
		g.hero.position = g.world.settle(J.Arena.near("nest") + g.world.place.AT, 0.32)[0]
		for w in g.wilds: w.reset()
		_pass(g, 0.05)
		_is("you can wake him", g.usable() == "Wake Nimbo", g.usable())
		g.use()
		_pass(g, 5.5)
		_is("he fights", g.giant.species == "nimbo" and g.giant.state in ["walk", "wind"], g.giant.get("state"))
		var F = g.giant.Field
		var free := 0
		for i in 48:
			var p: Vector3 = F.AT + Vector3(sin(i * TAU / 16), 0, cos(i * TAU / 16)) * [10.0, 20.0, 34.0][i / 16]
			if g.world.settle(p, 0.32)[0].distance_to(p) < 1.5: free += 1
		_is("open ground", free > 44, free)
		g.giant.second = true
		g.giant.hp = 1.0
		g.giant._lose(5.0)
		_pass(g, 5.5)
		for i in 2: await process_frame
		_pass(g, 0.3)
		_is("it is over, and he speaks", J.Lost.step == "home" and g.speech.get("who", "") == "Nimbo" and g.speech.rest.size() == J.Lost.END[how].size(), [J.Lost.step, g.speech])
		_is("nobody asks for an aspect", g.grove.mode == "")
		for w in g.wilds: w.reset()
		await create_timer(0.1).timeout
		_to(g, "hongkong")
		_is("he is with his brother, if there is one", (g.giant.lost.brother != null) == (how != "gone"))
		_is("nothing left to do", g.side.lines().is_empty() and g.giant.lost.things.is_empty())
		g.save()
		g.queue_free()
		await process_frame
		g = await _game()
		_is("saved: over", J.Lost.step == "home")
		g.queue_free()
		await process_frame
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("%d failed" % bad)
	quit(bad)
