extends SceneTree
## Saves a game for every ending, loads it again and compares. Run from the repository root:
##   godot --headless --path godot --script action/check/save.gd

const FILE := "user://check_save.json"

func _init() -> void:
	var bad := 0
	for how in ["", "calmed", "caught", "beaten"]:
		if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
		var g = await _game()
		for s in ["bottlenewt", "cobblekit", "sodger", "reeleon", "filamoth"]: g.partner.join(s, 33.5)     # the last one waits with Tamsin
		g.partner.xp["kilnip"] = 120.0
		if how != "":
			g.give("plates")
			g.duel = "won"
			g._let_in()
			g.quest.talk("wenna")
			match how:
				"calmed":
					g.guardian.calm_down()
					g.quest.end("calmed")
				"caught": g.catch_it(g.guardian)
				"beaten": g.guardian.hurt(9999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
			g.sleep()
		for i in 120: g.step(1 / 60.0)
		g.save()
		var before := _state(g)
		g.queue_free()
		await process_frame
		g = await _game()
		var after := _state(g)
		var fine: bool = before == after and g.quest.ending == how and g.guardian.visible == (how in ["", "calmed"])
		print("%s: %s" % [how if how else "before the quest", "OK" if fine else "DIFFERENT\n%s\n%s" % [before, after]])
		if not fine: bad += 1
		g.queue_free()
		await process_frame
	# a save from before Tinhorn and Brollibat were replaced
	var g = await _game()
	for s in ["bottlenewt", "reeleon"]: g.partner.join(s, 90.0)
	g.partner.box.append("parcoil")
	g.save()
	g.queue_free()
	await process_frame
	var old := FileAccess.get_file_as_string(FILE).replace("reeleon", "tinhorn").replace("parcoil", "brollibat")
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string(old)
	f.close()
	g = await _game()
	var kept: bool = g.partner.has("reeleon") and g.partner.has("parcoil") and g.partner.xp.get("reeleon", 0.0) == 90.0
	print("old monsters: %s" % ("OK" if kept else "LOST %s %s" % [g.partner.team, g.partner.box]))
	if not kept: bad += 1
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	quit(bad)

func _game():
	var g = load("res://action/action.tscn").instantiate()
	g.file = FILE
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.begin()
	return g

func _state(g) -> String:
	return JSON.stringify([g.camp, g.partner.team, g.partner.box, g.partner.xp, g.partner.species, g.hero.weapon, g.hero.outfit, g.hero.weapons, g.hero.outfits, g.hero.most, g.hero.charm,
		g.opened.keys(), g.duel, g.quest.passed, g.quest.step, g.quest.ending, g.quest.learned, g.quest.met, g.won, g.stats.caught])
