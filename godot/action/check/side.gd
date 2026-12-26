extends SceneTree
## Tries every side quest, trainer, den, chest and item without a screen, and saves in between. Run from the repository root:
##   godot --headless --path godot --script action/check/side.gd
## Prints one line for each check and ends with the number that failed.

const FILE := "user://check_side.json"
var bad := 0
var g

func _init() -> void:
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	seed(4)
	await _game()
	_places()
	_items()
	_quests()
	_station()
	for t in g.trainers: _battle(t, true)
	_battle(g.trainers[0], false)
	await _saving()
	print("%d failed" % bad)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	quit(bad)

func _game() -> void:
	g = load("res://action/action.tscn").instantiate()
	g.file = FILE
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.begin(true)

func _is(what: String, fine: bool, more = "") -> void:
	print("%s: %s" % [what, "OK" if fine else "FAILED " + str(more)])
	if not fine: bad += 1

func _run(seconds: float) -> void: for i in int(seconds * 60): g.step(1 / 60.0)

func _calm() -> void:                 # nobody disturbs the check
	for w in g.wilds: if w != g.rival and w != g.crab and w.trainer == null: w.out = true

func _go(p: Vector3) -> void:
	g.hero.position = g.world.settle(p, 0.32)[0]
	g.partner.position = g.hero.position + Vector3(0.8, 0, 0)

## Everything can be walked up to, and nothing stands inside something else.
func _places() -> void:
	for t in g.trainers:
		_is("place of " + t.id, t.position.distance_to(t.about.at + Vector3(0, t.position.y - t.about.at.y, 0)) < 0.05, t.position - t.about.at)
		_near(t.id, t.position, 2.8)
	for i in g.world.CHESTS.size(): _near("chest %d" % i, g.world.CHESTS[i][0], 1.9)
	for d in g.side.DENS: _near("den", d[0] + Basis(Vector3.UP, d[1]) * Vector3(0, 0, 1.9), 1.0)
	for q in g.side.QUESTS: if g.side.QUESTS[q].has("at"): _near("place of quest " + q, g.side.QUESTS[q].at, 1.0)
	# no two things you use may lie in each other's reach
	var spots := {}
	for t in g.trainers: spots[t.id] = [t.position, 2.8]
	for q in g.side.QUESTS: if g.side.QUESTS[q].has("at"): spots[q] = [g.side.QUESTS[q].at, 1.7]
	for i in g.world.CHESTS.size(): spots["chest %d" % i] = [g.world.CHESTS[i][0], 1.9]
	for i in g.world.CAMPS.size(): spots["camp %d" % i] = [g.world.CAMPS[i], 2.2]
	for i in g.side.DENS.size(): spots["den %d" % i] = [g.side.DENS[i][0] + Basis(Vector3.UP, g.side.DENS[i][1]) * Vector3(0, 0, 1.9), 1.9]
	for who in g.world.village.people: spots[who] = [g.world.village.people[who].position, 1.4]
	spots["rook"] = [g.quest.BEACH, 3.0]
	for a in spots: for b in spots: if a < b and spots[a][0].distance_to(spots[b][0]) < spots[a][1] + spots[b][1]: _is("%s and %s" % [a, b], false, "are %.1f m apart" % spots[a][0].distance_to(spots[b][0]))

func _near(what: String, p: Vector3, reach: float) -> void:
	var free := 0
	for k in 12:
		var q: Vector3 = p + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 12.0) * reach * 0.85
		var s: Vector3 = g.world.settle(q, 0.32)[0]
		if Vector2(s.x - p.x, s.z - p.z).length() < reach and s.distance_to(q) < 0.9: free += 1
	_is("room at " + what, free >= 3, "%d of 12 sides are free" % free)

func _items() -> void:
	_calm()
	g.hero.hp = 30.0
	g.give_all(["bun", "bun", "broth", "tea", "shell", "candy", "skewer"])
	_is("best food", g.pack.best_food() == "broth", g.pack.best_food())
	g.hero.hp = 70.0
	_is("no waste", g.pack.best_food() == "bun", g.pack.best_food())
	g.bot = func(_g): return _g._idle().merged({"eat": g.hero.state == "move" and g.hero.hp < 100.0}, true)
	_run(1.5)
	g.bot = null
	_is("eating", g.hero.hp == 100.0 and g.pack.count.bun == 1, [g.hero.hp, g.pack.count])
	g.open_bag(true)
	for i in 4:
		g.bag._open(["weapon", "outfit", "item", "find"][i])
		for k in g.bag._list().size(): g.bag.at = k
	g.bag._open("item")
	var had: int = g.pack.count.size()
	g.bag.at = g.bag._list().find(["item", "tea"])
	g.bag.pick()
	_is("tea from the bag", g.pack.on("tea") and g.pack.count.size() == had - 1, g.bag.hint)
	g.open_bag(false)
	for o in g.Dex.OUTFITS: g.give(o)
	for w in g.Dex.WEAPONS: g.give(w)
	_is("gear", g.hero.weapon == g.Dex.WEAPONS.keys()[-1] and g.hero.outfits.size() == g.Dex.OUTFITS.size())
	seed(1)
	var w = g.wilds[0]
	for i in 20: g.pack.leave(w)
	var many: int = g.pack.dropped.size()
	_is("things dropped", many > 2 and many < 14, many)
	_go(w.position)
	_run(1.5)
	_is("picking up", g.pack.dropped.size() < many, g.pack.dropped.size())

func _use(what: String) -> bool:
	if g.usable() != what:
		_is(what, false, "it offers \"%s\"" % g.usable())
		return false
	g.use()
	while g.more_to_say(): g.use()
	return true

func _quests() -> void:
	g.duel = "won"
	g._let_in()
	g.quest.step = "thanked"
	g.quest.ending = "calmed"
	var village = g.world.village.people
	_go(village.olla.position + Vector3(1.4, 0, 0))
	_use("Talk to Olla")
	_use("Talk to Olla")
	_is("Olla asks", g.side.step.get("light", "") == "open" and g.usable() == "Rest at the inn", g.usable())
	_go(g.side.QUESTS.light.at)
	_is("nothing to give yet", not g.usable().begins_with("Leave"), g.usable())
	g.partner.join("filamoth")
	_use("Leave Filamoth here")
	_is("asks again", g.partner.has("filamoth"))
	_use("Yes, leave Filamoth here for good")
	_run(2.0)
	_is("a light for the inn", g.side.done("light") and not g.partner.has("filamoth") and "quilt" in g.hero.outfits)
	_go(village.tamsin.position + Vector3(-1.4, 0, 0))
	_use("Talk to Tamsin")
	_use("Talk to Tamsin")
	for i in 3: g.fell(g.wilds.filter(func(w): return w.species == "reeleon")[0])
	_use("Talk to Tamsin")
	_run(2.0)
	_is("quiet nights", g.side.done("sleep") and "treats" in g.hero.finds and g.usable() == "Swap monsters", g.usable())
	_go(g.side.QUESTS.grill.at)
	_use("Read the letter")
	g.partner.join("barbotter")
	_use("Leave Barbotter here")
	_use("Yes, leave Barbotter here for good")
	_run(2.0)
	_is("the cold grill", g.side.done("grill") and "cleaver" in g.hero.weapons)
	_run(0.1)
	_go(g.quest.BEACH + Vector3(-1.6, 0, 0))
	_run(0.2)
	_use("Talk to Rook")
	_is("the sea comes first", g.quest.sea == "told", g.quest.sea)
	_use("Talk to Rook")
	for i in 4: g.fell(g.wilds.filter(func(w): return w.species == "sodger_ruined")[0])
	_use("Talk to Rook")
	_run(2.0)
	_is("let them rest", g.side.done("rest") and "tags" in g.hero.finds)
	for d in g.side.DENS:
		_go(d[0] + Basis(Vector3.UP, d[1]) * Vector3(0, 0, 1.9))
		_use("Swap monsters")
		_use("Swap monsters")
		_is("den opens", g.keeper and g.looking)
		g.partner.join("cobblekit")
		_is("swap at the den", g.partner.leave("cobblekit") and "cobblekit" in g.partner.box and g.partner.take("cobblekit"))
		g.open_bag(false)

## The tram behind the spring: its note, the fight for it, and the end of the bridge.
func _station() -> void:
	var s = g.side.station
	_calm()
	_near("the station's tram", s.DOOR, 2.2)
	g.hero.position = s.DOOR + Vector3(0, 0, 0.6)
	g.quest.step = "asked"
	_is("no tram before the spring runs", s.offer() == "", s.offer())
	g.quest.step = "thanked"
	_use("Read the note on the tram")
	_use("Ring the tram's bell")
	_run(3.0)
	_is("the bell wakes them", s._of("woken").all(func(w): return w.fighting()) and s._of("patrol").all(func(w): return w.out))
	g.rest()
	_is("resting ends the fight", not s.on and s.crew.all(func(w): return w.out and not w.visible) and g.usable() == "Ring the tram's bell", g.usable())
	g.use()
	var fought := {}
	for i in 60:                      # everyone against each other, while you only stand there
		g.hero.hp = 100.0
		_run(0.5)
		for w in s.crew: if w.foe: fought[w.band] = true
	_is("they fight each other", fought.size() == 2 and s.crew.any(func(w): return w.hp < w.kind.hp), fought)
	_is("but leave the end to you", s.crew.all(func(w): return w.alive()) or g.partner.xp.size() > 0)
	g.hero.position = s.DOOR + Vector3(0, 0, 60)
	_run(0.2)
	_is("walking away ends it", not s.on)
	g.hero.position = s.DOOR + Vector3(0, 0, 0.6)
	g.use()
	_run(10.0)
	for w in s.crew: w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	_run(11.0)                        # those you could catch lie there for a while
	_is("the tram runs", s.step == "won" and s.crew.all(func(w): return w.out), s.step)
	g.hero.position = s.DOOR + Vector3(0, 0, 0.6)
	_run(0.1)
	_use("Ride the tram to the bridge")
	_run(2.0)
	_is("the end of the bridge", g.hero.position.distance_to(s.LAST) < 4.0 and g.hero.position.y > 5.0, g.hero.position)
	g.hero.position = s.LAST
	_use("Search the last tram")
	_run(8.0)
	_is("the driver's bell", s.done() and "bell_brass" in g.hero.finds and g.pack.count.get("candy", 0) >= 2 and s.line() == "", g.hero.finds)
	g.partner.burst[g.partner.species] = 5.0
	s.fell()
	_is("the bell helps", g.partner.burst[g.partner.species] == 2.0)
	g.hero.position = s.LAST
	_use("Ring for the tram")
	_run(2.0)
	_is("back at the station", g.hero.position.distance_to(s.DOOR) < 1.5, g.hero.position)

## A battle, played by a hero who cannot fall, or who falls at once.
func _battle(t, win: bool) -> void:
	_calm()
	g.rest()
	_calm()
	_go(t.position + Basis(Vector3.UP, t.turn) * Vector3(0, 0, 1.9))
	_run(0.2)
	g.use()
	while g.more_to_say(): g.use()
	if not _use("Battle " + t.about.name): return
	var time := 0.0
	var met := {}
	while g.bout and time < 90.0:
		_run(0.5)
		time += 0.5
		for w in t.team: if w.fighting(): met[w.species] = true
		if win: g.hero.hp = 100.0
		if t.out < 0: continue
		var foe = t.fighter if t._up().is_empty() else t._up()[0]      # the trainer fights as well
		if foe == null: continue
		if win:
			foe.hurt(60.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		else:
			g.hero.safe = 0.0
			g.hero.shield = 0.0
			g.hero.hurt(500.0, Vector3.ZERO)
	_run(3.0)
	_go(t.position + Basis(Vector3.UP, t.turn) * Vector3(0, 0, 1.9))
	if win: _is("battle " + t.id, t.beaten and met.size() == t.team.size() and t.about.prize.all(func(p): return p in g.hero.weapons + g.hero.outfits + g.hero.finds or g.pack.count.has(p)), [met, t.beaten, time])
	else: _is("losing to " + t.id, not g.over and g.bout == null and g.hero.hp >= 50.0 and g.hero.state == "move", [g.over, g.hero.hp])
	_is("tired after " + t.id, not win or g.usable() == "Talk to " + t.about.name, g.usable())

func _state() -> String: return JSON.stringify([g.pack.count, g.side.station.keep(), g.side.step, g.side.count, g.trainers.map(func(t): return t.beaten), g.hero.weapons, g.hero.outfits, g.hero.finds, g.partner.team, g.partner.box, g.quest.met])

func _saving() -> void:
	g.save()
	var before := _state()
	g.queue_free()
	await process_frame
	await _game()
	_is("saving", before == _state() and g.side.living.size() == 2, "\n%s\n%s" % [before, _state()])
	g.queue_free()
	await process_frame
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	for k in ["items", "side", "trainers"]: d.erase(k)
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	await _game()
	_is("a save from before side quests", g.pack.count.is_empty() and g.side.step.is_empty() and g.side.station.step == "" and g.partner.team.size() > 0)
	g.queue_free()
	await process_frame
