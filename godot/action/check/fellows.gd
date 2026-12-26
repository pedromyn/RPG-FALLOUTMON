extends "res://action/check/play.gd"
## The scripted player battles the eight trainers of Act 2 on their test field. Run from the repository root:
##   godot --headless --path godot --script action/check/fellows.gd -- [skill=0..1] [seed=1] [runs=1] [only=cael]
## It ends with the number of failed checks. Losing a battle is not a failure; getting stuck is.

const People := preload("res://action/people.gd")
var bad := 0

func _is(what: String, good: bool, got = "") -> void:
	if good: return
	bad += 1
	print("FAILED: %s (%s)" % [what, got])

func _init() -> void:
	options.merge({"runs": "1", "only": ""}, true)
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	for id in People.ACT2:
		if options.only != "" and id != options.only: continue
		var won := 0
		var text := ""
		for i in int(options.runs):
			seed(int(options.seed) + i)
			seen.clear()
			var g = load("res://action/action.tscn").instantiate()
			g.file = ""
			root.add_child(g)
			await process_frame
			g.set_process(false)
			g.bot = _intent
			g.Giants.fellows.half = People.ACT2.keys().find(id) / 4
			g.try_giant("fellows")
			var old: int = People.ALL.size()
			_is("four stand there", g.giant.four.size() == 4 and g.trainers.size() == old + 4, g.trainers.size())
			var t = g.trainers.filter(func(x): return x.id == id)[0]
			_is("place of " + id, t.position.distance_to(t.about.at) < 0.05, t.position)
			g.hero.position = g.world.settle(t.position + Basis(Vector3.UP, t.turn) * Vector3(0, 0, 2.4), 0.32)[0]
			_is("you can talk", g.usable() == "Talk to " + t.about.name, g.usable())
			t.begin()
			_is("their team", t.team.size() == 3 and t.team.all(func(w): return w.species in t.about.team))
			var time := 0.0
			while g.bout and not g.over and time < 300.0:
				g.step(1 / 60.0)
				time += 1 / 60.0
			_is("%s comes to an end" % id, time < 300.0, time)
			if t.beaten: won += 1
			text += "  %s after %d s, %d health, %d flasks" % ["won" if t.beaten else "lost", time, g.hero.hp, g.hero.flasks]
			for k in 720: g.step(1 / 60.0)
			_is("fresh again after " + id, t.fresh and g.bout == null and not g.over and g.hero.hp == 100.0, [t.fresh, g.bout, g.over, g.hero.hp])
			var solids: int = g.world.solids.size()
			g.giant.onward()
			_is("the other four", g.giant.four.size() == 4 and g.trainers.size() == old + 4 and not id in g.giant.four.map(func(x): return x.id) and g.world.solids.size() == solids, [g.trainers.size(), g.world.solids.size(), solids])
			g.queue_free()
			await process_frame
		print("%s: %d of %s won.%s" % [id, won, options.runs, text])
	print("%d checks failed" % bad)
	quit()
