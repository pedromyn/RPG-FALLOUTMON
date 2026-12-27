extends SceneTree
## Saves a game for every ending, loads it again and compares. Run from the repository root:
##   godot --headless --path godot --script action/check/save.gd

const FILE := "user://check_save.json"

func _init() -> void:
	var bad := 0
	for how in ["", "calmed", "caught", "beaten"]:
		if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
		var g = await _game()
		for s in ["lunaleia", "cobblekit", "sodger", "reeleon", "filamoth"]: g.partner.join(s, 33.5)     # the last one waits with Tamsin
		g.partner.xp["atrilebre"] = 120.0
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
				"beaten":
					g.guardian.hurt(9999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
					g.guardian._give_up()              # nobody throws a line
			g.quest.talk("wenna")
			g.hero.position.z = -135.0
			g.quest.tick()
			g.quest.rook_sea()
			match how:                                # the seaside: untouched, freed, beaten
				"calmed":
					g.quest.break_chain(1)
					g.quest.break_chain(0)
				"caught": g.quest.break_chain(1)
				"beaten":
					g.crab.hurt(9999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
					g.quest.rook_sea()
			for k in {"calmed": [2, 0, 1], "caught": [1], "beaten": []}[how]: g.quest.take_coal(k)      # the mountain town: kindled, begun, beaten
			g.quest.rail = "told"
			if how == "calmed":
				g.quest.rail_end("kindled")
				g.quest.read_notice()
			elif how == "beaten": g.stoker.hurt(9999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
			if how == "caught": g.quest.meet_master()              # the soldiers' city: not seen, asked, the Stationmaster beaten
			elif how == "beaten":
				g.master.begin()
				g.master.hurt(99999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
			g.moves.start(g.moves.known()[-1])
			g.tree.shine(700.0)
			g.tree._sync()
			g.tree.settle("malkuth", "planted" if how == "calmed" else "destroyed")
			g.tree.take("trunk", 0)
			g.tree.take("malkuth", 0)
			if not g.tree.take("malkuth", 1): bad += 1
			g.tree.sway("concord", 2)
			g.give("flask")
			if how == "caught": g.give("scythe")
			g.world.towers.burn()
			g.raid._settle({"calmed": "raiders", "caught": "soldiers", "beaten": "watched"}[how])
			g.sleep()
		for i in 120: g.step(1 / 60.0)
		g.save()
		var before := _state(g)
		g.queue_free()
		await process_frame
		g = await _game()
		var after := _state(g)
		var fine: bool = before == after and g.quest.ending == how and g.guardian.visible == (how in ["", "calmed"]) and g.crab.visible == (how != "beaten") and g.crab.friend == (how == "calmed") and g.stoker.visible == (how != "beaten") and g.stoker.friend == (how == "calmed") and g.master.asked == (how == "caught") and g.master.beaten == (how == "beaten")
		print("%s: %s" % [how if how else "before the quest", "OK" if fine else "DIFFERENT\n%s\n%s" % [before, after]])
		if not fine: bad += 1
		g.queue_free()
		await process_frame
	# a save from before Tinhorn, Brollibat, Kilnip and Bottlenewt were replaced
	var g = await _game()
	for s in ["lunaleia", "reeleon"]: g.partner.join(s, 90.0)
	g.partner.box.append("parcoil")
	g.save()
	g.queue_free()
	await process_frame
	var old := FileAccess.get_file_as_string(FILE).replace("reeleon", "tinhorn").replace("parcoil", "brollibat").replace("atrilebre", "kilnip").replace("lunaleia", "bottlenewt")
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	var d: Dictionary = JSON.parse_string(old)      # and from before the seaside, asleep at the inn
	for k in ["sea", "sea_ending", "by_sea", "broken", "finds", "rail", "rail_ending", "coal", "move", "city", "city_ending"]: d.erase(k)
	d.camp = 2
	f.store_string(JSON.stringify(d))
	f.close()
	g = await _game()
	var kept: bool = g.partner.species == "atrilebre" and g.partner.has("lunaleia") and g.partner.xp.get("lunaleia", 0.0) == 90.0 and g.partner.has("reeleon") and g.partner.has("parcoil") and g.partner.xp.get("reeleon", 0.0) == 90.0 and g.camp == g.INN and g.quest.sea == "none"
	print("old monsters: %s" % ("OK" if kept else "LOST %s %s" % [g.partner.team, g.partner.box]))
	if not kept: bad += 1
	g.queue_free()
	await process_frame
	# a weapon of the cities outside the dome: taken, kept, and gone from its stand
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	g = await _game()
	g.set_out("salvador")
	var there: bool = g.giant.arms[0].gear.visible and not "bow" in g.hero.weapons
	g.hero.position = g.world.settle(g.giant.arms[0].position + Vector3(0.9, 0, 0.9), 0.32)[0]
	there = there and g.usable() == "Take the weapon"
	g.use()
	there = there and g.hero.weapon == "bow" and g.usable() != "Take the weapon"
	g.queue_free()
	await process_frame
	g = await _game()
	var had: bool = g.abroad and g.giant.key == "salvador" and "bow" in g.hero.weapons and not g.giant.arms[0].gear.visible and not g.giant.arms[0].beam.visible
	print("a weapon from its city: %s" % ("OK" if there and had else "LOST %s %s %s" % [there, had, g.hero.weapons]))
	if not (there and had): bad += 1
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
	g.begin(true)
	return g

func _state(g) -> String:
	return JSON.stringify([g.camp, g.partner.team, g.partner.box, g.partner.xp, g.partner.species, g.hero.weapon, g.hero.outfit, g.hero.weapons, g.hero.outfits, g.hero.most, g.hero.charm,
		g.opened.keys(), g.duel, g.quest.passed, g.quest.step, g.quest.ending, g.quest.learned, g.quest.met, g.quest.sea, g.quest.sea_ending, g.quest.by_sea, g.quest.broken, g.quest.rail, g.quest.rail_ending, g.quest.coal, g.quest.city, g.quest.city_ending, g.moves.known(), g.moves.ready, g.world.towers.cleared, g.raid.end, g.raid.trust, g.hero.finds, g.won, g.stats.caught, g.tree.fates, g.tree.taken, g.tree.points(), g.tree.light, g.tree.carried(), g.tree.swayed, g.vows.keep()])
