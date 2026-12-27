extends SceneTree
## Tries the Tree of skills: points, what can be taken when, what every skill and spell does, the choice after an aspect, trust, the two stories beside the journey, and the five endings. From the repository root:
##   godot --headless --path godot --script action/check/tree.gd [-- only=skills,spells,screen,vows,fires,boss,ends]
## With a screen, add out=C:/pictures for pictures. It ends with the number of failed checks.

const Magic := preload("res://action/tree.gd")
const DT := 1.0 / 60.0
var bad := 0
var g
var hold := {}
var out := ""

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])
func _run(t: float) -> void: for i in int(t / DT): g.step(DT)
func _press(k: String) -> void:
	hold = {k: true}
	g.step(DT)
	hold = {}
func _shot(n: String) -> void:
	if out == "": return
	g.hud.queue_redraw()
	g.grove.queue_redraw()
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.88)
	print("picture %s" % n)

func _init() -> void:
	seed(5)
	var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	out = o.get("out", "")
	if out: root.size = Vector2i(1600, 900)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = func(_g): return g._idle().merged(hold, true)
	g.begin(true)
	if o.has("light"): g.trim.set_light(o.light == "1")
	var only: Array = o.get("only", "skills,spells,screen,vows,fires,boss,ends").split(",")
	if "skills" in only: _skills()
	if "spells" in only: await _spells()
	if "screen" in only: await _screen()
	if "vows" in only: await _vows()
	if "fires" in only: await _fires()
	if "boss" in only: await _boss()
	if "ends" in only: await _ends(o.get("end", "restore,rule,live,new,destroy").split(","))
	print("%d failed" % bad)
	quit(bad)

func _all() -> void:
	for a in Magic.ASPECTS: g.tree.fates[a] = "planted"
	g.tree.light = 99000.0

func _skills() -> void:
	print("--- skills")
	var t = g.tree
	_is("you begin with no points", t.points() == 0 and not t.take("trunk", 0))
	t.shine(119.0)
	_is("a little light is no point yet", t.spare() == 0)
	t.shine(2.0)
	_is("enough of it is one", t.spare() == 1)
	_is("which buys something from the trunk", t.take("trunk", 0) and t.spare() == 0 and t.has("breath"))
	_is("a branch is shut before its aspect is settled", t.why_not("malkuth", 0).begins_with("This branch opens"))
	g.quest.ending = "calmed"
	t._sync()
	t._sync()
	_is("a guardian gives two points, once", t.spare() == 2, t.spare())
	t.settle("malkuth", "destroyed")
	_is("destroying gives three", t.spare() == 5, t.spare())
	_is("and strength", is_equal_approx(t.might(null), 1.03), t.might(null))
	_is("the second needs the first", not t.take("malkuth", 1) and t.take("malkuth", 0) and t.take("malkuth", 1))
	_is("its spell is on the button", g.moves.ready == "roots" and "roots" in t.carried())
	t.undo()
	_is("all points come back", t.spare() == 6 and not g.moves.ready == "roots", [t.spare(), g.moves.ready])
	_all()
	for b in Magic.SKILLS: for i in Magic.SKILLS[b].size(): if not t.take(b, i): _is("take %s %d" % [b, i], false, t.why_not(b, i))
	var ids := {}
	for b in Magic.SKILLS: for s in Magic.SKILLS[b]:
		ids[s.id] = true
		if s.has("spell") and not g.moves.ALL.has(s.id): _is("%s is described" % s.id, false)
	_is("all %d can be had" % ids.size(), t.taken.size() == ids.size() and ids.size() == 36, t.taken.size())
	_is("only four are on the button", t.carried().size() == 4, t.hand)
	# what they do
	var h = g.hero
	h.position = g.world.settle(Vector3(2.0, 0, 26.0), 0.32)[0]
	h.hp = 100.0
	h.hurt(20.0, Vector3.ZERO)
	_is("blows hurt less", absf(100.0 - h.hp - 18.0) < 0.1, h.hp)
	h.hp = 5.0
	h.safe = 0.0
	h.state = "move"
	h.hurt(50.0, Vector3.ZERO)
	_is("you stand up once more", h.hp == 40.0 and not g.over)
	_is("but not twice in a row", not t.stands_up())
	g.partner.reeling[g.partner.species] = 5.0
	h.hp = 20.0
	h.safe = 0.0
	h.state = "move"
	_press("heal")
	_run(1.2)
	_is("a flask heals more, and wakes your monster", h.hp >= 79.0 and g.partner.alive(), h.hp)
	_is("spells cost no stamina", t.cost(30.0) == 0.0)
	g.aura.clear()
	g.aura.gain(1000)
	_is("more aura", g.aura.amount == 1250.0, g.aura.amount)
	g.aura.clear()
	# trust
	t.fates.clear()
	_is("nobody is sure of you at first", t.stands("concord") == "wary" and t.stands("soldiers") == "wary")
	g.raid.trust.soldiers = 1
	var guard = g.wilds.filter(func(w): return w.species == "guard" and w.band == "")[0]
	_is("soldiers you helped let you pass", g.mood(guard) == 0.0)
	h.position = g.world.settle(guard.position + guard.forward() * 3.0, 0.32)[0]
	_run(3.0)
	_is("even close by", not guard.fighting(), guard.state)
	guard.hurt(5.0, Vector3.FORWARD, {"type": "Tide", "stagger": 0.0})
	_is("until you hit them", guard.fighting())
	guard.reset()
	g.raid.trust.soldiers = -1
	_is("enemies notice you sooner", g.mood(guard) == 1.5)
	g.raid.trust.soldiers = 0
	for a in ["yesod", "hod"]: t.fates[a] = "planted"
	_is("the Concord likes what you plant", t.stands("concord") == "friend")
	for a in ["yesod", "hod", "netzach"]: t.fates[a] = "destroyed"
	_is("the Ascendants like what you destroy", t.stands("ascendants") == "friend" and t.stands("concord") == "enemy")
	_is("nothing planted opens nothing", t.open_endings() == [], t.open_endings())
	for n in 11:                                          # whatever you decide, once all ten are settled the story can end
		for i in 10: t.fates[Magic.ASPECTS.keys()[i]] = "planted" if i < n else "destroyed"
		if t.open_endings().is_empty(): _is("%d planted opens an ending" % n, false)
	t.fates.clear()
	for a in Magic.ORDER: t.fates[a] = "planted"
	_is("three aspects open Restore", t.open_endings() == ["restore"], t.open_endings())
	_all()
	_is("four planted open Live together", t.open_endings() == ["restore", "live"], t.open_endings())
	for a in Magic.ASPECTS: t.fates[a] = "destroyed"
	_is("seven destroyed open Rule", t.open_endings() == ["rule"], t.open_endings())
	t.load_from({})
	g.quest.ending = ""

func _spells() -> void:
	print("--- spells")
	var t = g.tree
	var h = g.hero
	_all()
	for b in Magic.SKILLS: for i in 2: t.take(b, i)
	var spot: Vector3 = g.world.settle(Vector3(1.6, 0, 30.0), 0.32)[0]
	for m in t.spells():
		g.wake_up()
		g.spells.clear()
		h.position = spot
		h.facing = PI
		h.hp = 50.0
		h.stamina = 100.0
		h.safe = 0.0
		g.aura.clear()
		var foes := []
		for k in 3:
			g._wild("sodger", 1, [g.world.settle(spot + Vector3((k - 1) * 2.4, 0, -4.2 - 0.6 * absf(k - 1)), 0.4)[0]], 0.0)
			foes.append(g.wilds[-1])
			foes[-1].kind.hp = 900.0
			foes[-1].hp = 900.0
			foes[-1].wake()
			foes[-1].cooldown = 9.0
		g.partner.reeling[g.partner.species] = 30.0        # it must not help
		g.moves.waits.clear()
		g.moves.ready = m
		var was: Vector3 = h.position
		_press("move_")
		_is("%s can be cast" % m, h.act == m and h.state == "cast", h.state)
		_run(0.45)
		if m == "thread": _is("  it carries you", h.position.distance_to(was) > 5.0, h.position.distance_to(was))
		if m == "petals": _is("  your blows grow", g.spells.might() == 1.4)
		if m == "double": _is("  they go after your double", foes.filter(func(w): return w.prey() == g.spells.double).size() == 3)
		if m == "crown": _is("  aura mode", g.aura.on)
		if m == "open_hand": _is("  it heals, and wakes your monster", h.hp >= 74.0 and g.partner.alive(), h.hp)
		_run(0.35)
		await _shot("spell_" + m)
		var spread: float = foes[0].position.distance_to(foes[2].position)
		var lost: float = 0.0
		if m == "double":
			h.safe = 9.0
			h.position = spot + Vector3(0, 0, 9)
		_run(6.4 if m in ["double", "dawn"] else 1.0)
		for w in foes: lost += 900.0 - w.hp
		if m in ["roots", "sentence", "open_hand", "web", "pages", "double", "thread"]: _is("  it hurts them: %d" % lost, lost > 5.0)
		if m == "dawn": _is("  it heals", h.hp > 80.0, h.hp)
		if m == "web": _is("  it draws them together", spread < 3.9, spread)
		if m == "double": _is("  and it is gone", g.spells.double == null and foes.all(func(w): return w.prey() == h or w.prey() == g.partner or w.prey() in foes))
		_is("  ready again later", g.moves.waits[m] > 0.0)
		for w in foes:
			g.wilds.erase(w)
			w._clear_marks()
			w.queue_free()
		g.locked = null
		await process_frame

func _key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	g._unhandled_input(e)

func _screen() -> void:
	print("--- the screen")
	var t = g.tree
	g.wake_up()
	t.load_from({"light": 900.0, "fates": {"malkuth": "planted", "yesod": "destroyed"}, "taken": ["breath", "rooted", "roots"]})
	g.quest.ending = "calmed"
	g.quest.sea_ending = "beaten"
	_run(0.2)
	await _shot("play")
	_key(KEY_H)
	_is("H opens it", g.grove.mode == "tree")
	await _shot("tree_trunk")
	_key(KEY_DOWN)
	var had: int = t.spare()
	_key(KEY_ENTER)
	_is("Enter takes the one you are on", t.has("roller") and t.spare() == had - 1)
	_key(KEY_RIGHT)
	_is("right goes to the first branch", g.grove.branch == "malkuth")
	g.grove._go("yesod")
	await _shot("tree_branch")
	g.grove._go("gevurah")
	_key(KEY_ENTER)
	_is("it says why you cannot", g.grove.hint.begins_with("This branch opens"), g.grove.hint)
	await _shot("tree_shut")
	_key(KEY_H)
	_is("H closes it", g.grove.mode == "")
	t.ask("hod")
	_is("a beaten giant leaves you the choice", g.grove.mode == "fate")
	_key(KEY_ENTER)
	_is("which a hurried press does not make", g.grove.mode == "fate")
	for i in 60: g.grove.wait(DT)
	await _shot("fate")
	_key(KEY_ESCAPE)
	_is("and you cannot walk away from", g.grove.mode == "fate")
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	_is("destroy it", g.grove.mode == "" and t.fate("hod") == "destroyed")
	var asked := [0]
	t.ask("hod", func(): asked[0] += 1)
	_is("it is asked once only, and the game goes on", g.grove.mode == "" and asked[0] == 1)
	g.quest.ending = ""
	g.quest.sea_ending = ""

## Into a place of the journey, without what lives there.
func _go(k: String) -> void:
	g.Giants["journey"].key = k
	g.abroad = true
	g.try_giant("journey")
	for w in g.wilds: if w.get("trainer") == null and w.alive(): w.visible = false
	_run(0.6)
func _stand(p: Vector3) -> void:
	for w in g.wilds: if w.get("trainer") == null and w.alive() and w.fighting(): w.reset()
	g.locked = null
	g.hero.safe = 9.0
	g.hero.position = g.world.settle(p, 0.32)[0]
	_run(0.05)
## Next to somebody, where one has room to stand.
func _near(p: Vector3) -> void:
	for i in 12:
		_stand(p + Vector3(0, 0, 1.5).rotated(Vector3.UP, i * TAU / 12.0))
		if g.hero.position.distance_to(p) < 2.2 and g.vows.lends() != "": return
## Lets whoever speaks finish, and what follows begin. Says whether the game would have let them.
func _hear() -> bool:
	var heard: bool = g._hears()
	for i in 12: if g.more_to_say(): g.speech.text = g.speech.rest.pop_front()
	g.speech = {}
	_run(0.1)
	return heard
## Beats all who have come to stop you, and lets what follows happen.
func _win(what: String, many := 3) -> void:
	var V = g.vows
	_is("  %s: %d come, apart from each other, and against you only" % [what, many], V.crowd.size() == many and V.crowd.all(func(a): return V.crowd.all(func(b): return a == b or not a.rivals(b) and a.position.distance_to(b.position) > 0.8)), V.crowd.map(func(w): return [w.species, w.position]))
	_run(1.5)
	_is("  they attack", V.crowd.any(func(w): return w.fighting()), V.crowd.map(func(w): return w.state))
	var all: Array = V.crowd.duplicate()
	for w in all:
		w.hurt(99999.0, Vector3.FORWARD, {"type": "", "stagger": 0.0})
		if w.catchable(): w._give_up()                   # nobody throws a line
	for k in 12:                                         # it goes on once nobody else is after you either
		for w in g.wilds: if w.alive() and w.fighting() and not w in V.crowd: w.reset()
		_run(0.25)
		if V.crowd != all: break
	_run(0.2)
## Finds what was lost, and buries it.
func _bury(f: String) -> void:
	var V = g.vows
	var G = V.graves
	_go(G.OF[f].from)
	_is("  the %s lies in %s" % [G.OF[f].thing, g.giant.key], G.things.has(f))
	_stand(G.spots[f] + Vector3(0, 0, 0.8))
	await _shot("grave_find_" + f)
	_is("  you can pick it up", g.usable() == "Pick it up" and V.goal() == G.spots[f], g.usable())
	_press("use")
	_is("  you have it, and hear what is on it", G.state[f] == "have" and _hear())
	_go(G.OF[f].to)
	_stand(G.spots[f] + Vector3(0, 0, 1.2))
	_is("  you can bury it in %s" % g.giant.key, g.usable().begins_with("Bury "), g.usable())
	_press("use")
	if f == "ascendants":                               # run away, and they give up
		_stand(g.giant.place.goal())
		_run(1.6)
		_is("  who runs away has to begin again", V.crowd.is_empty() and G.state[f] == "have")
		_stand(G.spots[f] + Vector3(0, 0, 1.2))
		_press("use")
	await _shot("grave_fight_" + f)
	_win("at the grave")
	_is("  it is buried", G.state[f] == "laid", G.state)
	_stand(G.spots[f] + Vector3(0, 0, 1.6).rotated(Vector3.UP, 0.6))
	_hear()
	_is("  and something under the ground has noticed", g.speech.get("who") == "Something under the ground")
	await _shot("grave_" + f)
	g.speech = {}

func _vows() -> void:
	print("--- the three seeds and the fires")
	var V = g.vows
	var J = g.Giants["journey"]
	J.far = J.Places.ALL.keys()
	g.wake_up()
	for f in ["ascendants", "restorers", "concord"]:
		_go(V.FOLK[f].at)
		_is("%s: somebody waits in %s" % [f, J.key], V.folk.has(f))
		_near(V.folk[f].position)
		_is("  you can talk to them", g.usable() == "Talk to the " + V.FOLK[f].name, g.usable())
		await _shot("vow_" + f)
		_press("use")
		_is("  and they ask, and are heard to the end", V.asked.get(f) == "asked" and g.more_to_say() and _hear())
		_run(0.2)
		if f == "ascendants":
			for i in 3: V.won({})
			var had: int = V.fights
			g.rest()
			_is("  a rest begins it again", had == 3 and V.fights == 0)
			for i in 6: V.won({})
			g.speech = {}
			_press("use")
		if f == "restorers":
			_is("  three parts lie about", V.bits.size() == 3, V.bits.size())
			for i in V.bits.keys():
				_stand(V.bits[i].position - Vector3(0, 0.8, 0))
				_is("  one can be picked up", g.usable() == "Pick it up", g.usable())
				if i == 0: await _shot("vow_part")
				_press("use")
			_near(V.folk[f].position)
			_press("use")
		if f == "concord":
			g.hero.safe = 0.0
			for i in 3: V.struck()
			_is("  three blows put the light out", V.flame == 0)
			g.rest()
			_is("  a fire lights it again", V.flame == 3)
			_go("cairo")
			_is("  it came along", V.spark != null and V.spark.visible)
			for i in 12:
				_stand(g.giant.fire + Vector3(0, 0, 1.3).rotated(Vector3.UP, i * TAU / 12.0))
				if g.usable() == "Give the small light to the fire": break
			_is("  it can be given to the fire", g.usable() == "Give the small light to the fire", g.usable())
			await _shot("vow_light")
			_press("use")
		_is("  %s are helped" % f, V.asked[f] == "done" and g.tree.swayed.get(f, 0) >= 2, g.tree.swayed)
		_hear()
		_go("temple")
		_is("  no seed is planted before everybody is buried", V.lends() == "" and V.folk.is_empty())
		await _bury(f)
	var before: Dictionary = V.keep()
	V.load_from(JSON.parse_string(JSON.stringify(before)))
	_is("a saved game knows the graves", V.graves.all() and V.keep() == before)
	before.erase("graves")
	V.load_from(before)
	_is("an older one asks for them", V.graves.state.values() == ["told", "told", "told"], V.graves.state)
	for f in V.FOLK: V.graves.state[f] = "laid"
	_go("temple")
	_near(V.folk.restorers.position)
	_press("use")
	_is("the three have come, and thank you", V.folk.size() == 3 and _hear())
	await _shot("vow_gather")
	_stand(V.middle())
	_is("the seeds can be planted", g.usable() == "Plant the three seeds", g.usable())
	_press("use")
	_is("not at once", not V.planted)
	_hear()
	_win("the first who want the seeds")
	_win("the strongest")
	_is("something speaks from below", V.planted and _hear() and g.speech.get("who") == "Something under the ground", g.speech)
	await _shot("vow_below")
	_is("three stand there with you", V.making() and V.folk.size() == 3 and "new" in g.tree.open_endings())
	_run(1.2)
	g.speech = {}
	_stand(V.middle() + Vector3(0, 0, 6.5))
	await _shot("vow_planted")
	for f in V.folk: _is("  %s stands on the ground, in the open" % f, absf(V.folk[f].position.y - g.world.settle(V.folk[f].position, 0.1)[0].y) < 0.3, V.folk[f].position)
	V.beat("restorers")
	_is("a beaten leader ends that", not V.making() and not "new" in g.tree.open_endings())
	V.load_from({})
	g.tree.load_from({})

func _fires() -> void:
	print("--- the fires")
	var V = g.vows
	var Q = V.quiet
	g.Giants["journey"].far = g.Giants["journey"].Places.ALL.keys()
	g.wake_up()
	V.beat("restorers")
	for k in Q.HOLES:
		_go(k)
		_is("%s has a hole in the air" % k, Q.hole != null and g.giant.embers.flames[0].visible)
		_near(Q.hole.position - Vector3(0, 1.5, 0))
		_is("  you can listen", g.usable() == "Listen", g.usable())
		await _shot("vow_hole_" + k)
		_press("use")
		_is("  somebody from home stands at the fire", Q.memory != null and _hear())
		if k == "silk_road":
			V.load_from(JSON.parse_string(JSON.stringify(V.keep())))
			_go(k)
			_is("  also when you come back", Q.memory != null)
		_near(Q.memory.position)
		_is("  you can listen to them", g.usable() == "Listen to who stands there", g.usable())
		_press("use")
		await _shot("vow_memory_" + k)
		_is("  they are heard", _hear())
		_press("use")
		_is("  and let go", k in Q.freed and Q.memory == null)
		_near(Q.hole.position - Vector3(0, 1.5, 0))
		_is("  then you can reach for the fire", g.usable() == "Reach for the fire", g.usable())
		_press("use")
		_win("who live by it")
		_near(Q.hole.position - Vector3(0, 1.5, 0))
		_is("  and then put out the fire", g.usable() == "Put out the fire of this way", g.usable())
		_press("use")
		_run(1.6)
		_is("  it is out, and gives no rest", not g.giant.embers.flames[0].visible and k in V.dark and Q.hole == null)
		_stand(g.giant.fire + Vector3(1.4, 0, 0))
		_is("  not even beside it", g.usable() != "Rest at the fire", g.usable())
	_is("the leaders are missing", not V.ruin())
	V.beat("ascendants")
	V.beat("concord")
	_is("nothing ends before you have called", not V.ruin())
	_go("temple")
	_run(7.5)
	_is("the silence speaks of a leader", Q.echoed.size() >= 1 and g.speech.get("who") == "The silence", g.speech)
	g.speech = {}
	_stand(V.middle() + Vector3(0, 0, 4))
	_is("you can call", g.usable() == "Call it", g.usable())
	await _shot("vow_call")
	_press("use")
	_is("  it is heard to the end", _hear())
	_win("those who hoped")
	_stand(V.middle() + Vector3(0, 0, 4))
	_press("use")
	_win("the last of all three")
	_stand(V.middle() + Vector3(0, 0, 4))
	_press("use")
	_is("  it has heard you", Q.called and _hear())
	_is("now everything can end", V.ruin() and "destroy" in g.tree.open_endings())
	var kept: Dictionary = V.keep()
	V.load_from({})
	_is("a new game knows nothing of it", V.lines() == [] and not V.ruin())
	V.load_from(JSON.parse_string(JSON.stringify(kept)))
	_is("a saved one does", V.ruin() and V.dark.size() == 5)
	_go("silk_road")
	_is("and the fire stays out", not g.giant.embers.flames[0].visible)
	V.load_from({})
	g.tree.load_from({})

func _boss() -> void:
	print("--- the last fight before an ending")
	var J = g.Giants["journey"]
	J.settled = ["vigilia"]
	for how in Magic.ENDINGS:
		var who: String = J.Ending.BOSS[how]
		_go("temple")
		g.giant.finish(how)
		_is("%s: %s waits" % [how, who], g.giant.species == who and g.giant.city == "temple" and g.world.place == null, g.giant.species)
		_run(6.0)
		_is("  it fights, on the brink", g.giant.fighting() and g.world.field.stage != null and not g.world.field.visible, g.giant.state)
		_is("  what is saved is the city", g.giant.keep().at == "temple")
		g.over = true
		g.wake_up()
		_is("  after a defeat it begins again", g.giant.species == who and g.giant.state == "come" and J.choice == how)
		_run(6.0)
		g.giant.second = true
		g.giant._lose(99999.0)
		_is("  it can be beaten", g.giant.state == "end", g.giant.state)
		_run(7.0)
		await process_frame
		_is("  once won, the ending follows", g.giant.species == "journey" and g.giant.ending != null and g.giant.ending.how == how and J.choice == "")
		_is("  nothing of the brink stays behind", g.world.field.stage == null and g.world.field.lanes[0].w == g.world.Field.WIDE and g.world.place != null)
		_is("  and nobody new counts as settled", J.settled == ["vigilia"], J.settled)
	_go("temple")
	g.giant.finish("live")
	_go("temple")
	_is("leaving the fight forgets the choice", J.choice == "" and g.giant.ending == null)
	J.settled = []

func _ends(which: Array) -> void:
	print("--- the endings")
	var V = g.vows
	var J = g.Giants["journey"]
	J.key = "temple"
	J.far = ["salvador", "temple"]
	g.abroad = true
	g.partner.box = ["lunaleia", "atrilebre", "raposiris", "acendelume", "cabadalo"]
	g.try_giant("journey")
	var t = g.tree
	_run(1.0)
	g.hero.position = g.world.place.goal()
	_run(0.3)
	_is("not while Vigilia is awake", g.usable() != "Stand before the Source", g.usable())
	t.fates.keter = "planted"
	J.settled = ["vigilia"]
	g.try_giant("journey")
	_run(1.0)
	g.hero.position = g.world.place.goal()
	_run(0.3)
	_is("at the end you stand before the Source", g.usable() == "Stand before the Source", g.usable())
	for e in which:
		var i := 0
		t.fates.clear()
		for a in Magic.ASPECTS:
			t.fates[a] = "destroyed" if e == "rule" or e == "new" and i % 3 == 1 else "planted"
			i += 1
		V.load_from({"planted": true, "asked": {"ascendants": "done", "restorers": "done", "concord": "done"}} if e == "new" else {"beaten": V.FOLK.keys(), "dark": V.quiet.HOLES, "called": true} if e == "destroy" else {})
		_press("use")
		_is("the choice opens", g.grove.mode == "end")
		for k in 60: g.grove.wait(DT)
		if e == which[0]: await _shot("choice")
		g.grove.at = Magic.ENDINGS.keys().find(e)
		g.grove._pick()
		_is("%s: its last fight first" % e, g.giant.species == J.Ending.BOSS[e], g.giant.species)
		g.giant_down()
		_is("%s begins" % e, g.giant.ending != null)
		if g.giant.ending == null: continue
		_run(8.4)
		await _shot("end_%s_1" % e)
		_run(5.0)
		await _shot("end_%s_2" % e)
		_run(6.0)
		await _shot("end_%s_3" % e)
		var n: int = g.giant.ending.pages.size()
		if e == "live":
			while g.giant.ending.out < 0.0: g.step(DT)
			_is("live: you leave the world", not g.world.place.town.visible and g.hero.visible and not g.partner.visible)
			_run(1.6)
			await _shot("end_live_4")
			_run(12.0)
			await _shot("end_live_5")
			_run(4.0)
		else: _run(9.2 * n)
		_is("%s: %d pages, then the card" % [e, n], g.giant.ending == null or g.giant.ending.over)
		_run(3.0)
		_is("and you are back", g.giant.ending == null and g.partner.visible and g.world.place.town.visible and e in t.seen and g.world.place.env.background_mode == Environment.BG_SKY)
		_is("in reach of the Source", g.usable() == "Stand before the Source", [g.usable(), g.hero.position - g.world.place.AT])
		if g.usable() == "": _run(1.0)
		g.hero.position = g.world.place.goal()
		_run(0.2)
