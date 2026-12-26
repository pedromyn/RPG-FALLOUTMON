extends "res://action/check/play.gd"
## The scripted player battles every trainer, with a team like the one you would have there. Run from the repository root:
##   godot --headless --path godot --script action/check/bouts.gd -- [skill=0..1] [seed=1] [runs=3] [only=nilo_ruins]
## skill is how often it dodges. It never eats, and uses its three flasks.

const LEARNED := {"ruins": 90.0, "plaza": 160.0, "mill": 250.0, "green": 250.0, "road": 330.0, "sandbar": 400.0, "beach": 450.0, "square": 520.0, "tea": 560.0, "maples": 640.0, "rails": 760.0, "gate": 900.0, "street": 960.0}

func _init() -> void:
	options.merge({"runs": "3", "only": ""}, true)
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	for id in load("res://action/people.gd").ALL:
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
			g.begin()
			for w in g.wilds: if w != g.rival and w != g.crab and w.trainer == null: w.out = true
			g.partner.xp["atrilebre"] = LEARNED[id.get_slice("_", 1)]
			if not id in ["nilo_ruins", "lian_plaza"]:
				g.give("plates")
				g._let_in()
				g.duel = "won"
			var t = g.trainers.filter(func(x): return x.id == id)[0]
			g.hero.position = g.world.settle(t.position + Basis(Vector3.UP, t.turn) * Vector3(0, 0, 4.0), 0.32)[0]
			t.begin()
			var time := 0.0
			while g.bout and not g.over and time < 240.0:
				g.step(1 / 60.0)
				time += 1 / 60.0
			if t.beaten: won += 1
			text += "  %s after %d s, %d health, %d flasks" % ["won" if t.beaten else ("lost" if g.over else "STUCK"), time, g.hero.hp, g.hero.flasks]
			g.queue_free()
			await process_frame
		print("%s: %d of %s won.%s" % [id, won, options.runs, text])
	quit()
