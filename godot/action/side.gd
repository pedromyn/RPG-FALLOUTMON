extends Node3D
## Side quests, and the dens where you can swap monsters outside the village.
## A quest asks for a monster of a kind (`give`), or for a number of them beaten or caught (`hunt`, `many`).

const Monster := preload("res://showcase/monster.gd")
const Dex := preload("res://action/dex.gd")
const Outskirts := preload("res://action/outskirts.gd")
const Seaside := preload("res://action/seaside.gd")
const Railway := preload("res://action/railway.gd")
const Capital := preload("res://action/capital.gd")
const Station := preload("res://action/station.gd")
## who: whom to talk to; "" is the letter at the place itself. at: where you leave the monster. stay: where it lives then, and how it is turned. up: how high.
const QUESTS := {
	"light": {"who": "olla", "give": "filamoth", "at": Vector3(-5.2, 0, -74.6), "stay": Vector3(-6.7, 0, -73.0), "turn": 1.3, "up": 0.0, "short": "A light for the inn: stand by Olla with a Filamoth out", "place": "by the inn's door"},
	"sleep": {"who": "tamsin", "hunt": ["reeleon"], "many": 3, "short": "Quiet nights: Reeleons chased off"},
	"grill": {"who": "", "give": "barbotter", "at": Vector3(-31.4, 0, -372.4), "stay": Vector3(-29.0, 0, -372.2), "turn": 0.0, "up": 0.45, "short": "The cold grill: bring a Barbotter to the market", "place": "at the market stall"},
	"warm": {"who": "", "give": "boilpup", "at": Railway.AT + Vector3(9.4, 7, -7.4), "stay": Railway.AT + Vector3(11.4, 7, -6.6), "turn": 0.0, "up": 0.0, "short": "Warm feet: bring a Boilpup to the green carriage", "place": "with the family in the carriage"},
	"signals": {"who": "", "hunt": ["lamperon", "ramophone"], "many": 4, "at": Railway.AT + Vector3(-7.2, 15, -30.4), "short": "Wrong signals: Lamperons and Ramophones chased off"},
	"song": {"who": "", "give": "ramophone", "at": Capital.AT + Vector3(-8.0, 0, 30.2), "stay": Capital.AT + Vector3(-9.0, 0, 31.6), "turn": 1.2, "up": 0.0, "short": "Another tune: bring a Ramophone to the tea room", "place": "at the tea room"},
	"rest": {"who": "rook", "hunt": ["sodger_ruined", "cobblekit_ruined", "lamperon_ruined"], "many": 4, "short": "Let them rest: ruined monsters stopped"}}
## The families of the mountain town do not open their doors, so they write.
const LETTERS := {
	"song": ["A letter under a cup, in a soldier's neat hand: \"I bring the guests their tea every evening. They never drink it. I know they're dummies. I bring it all the same.\"", "\"The radio has played one song since that day. If somebody had a Ramophone to spare, and it stayed here, I think I could bear the rest. Please don't tell the Stationmaster.\""],
	"warm": ["A letter in the carriage window: \"Our stove went out, and the baby's feet are cold. We don't dare go up and ask Mapinguard.\"", "\"A Boilpup would keep us all warm. It could sleep under the table and have the first pancake, every day. If you have one to spare, please bring it here.\"", "\"We'll leave something by the door. The family in the green carriage.\""],
	"signals": ["A letter pinned to the station clock: \"Something nests in our signals. Red means go now, and green means sing.\"", "\"It's the Lamperons, for the lamps, and the Ramophones, for the bells. Please chase off four of them before the trains come back. They will come back.\""]}
const PRIZES := {"song": ["candy", "candy", "broth", "broth"], "light": ["quilt", "bun", "bun"], "sleep": ["treats", "sugar"], "grill": ["cleaver", "broth"], "warm": ["flask", "broth"], "signals": ["candy", "candy", "sugar", "shell"], "rest": ["tags", "broth"]}
## Where monsters can be swapped besides Tamsin's own place: where, and how the den is turned. A new town adds its den here.
const DENS := [[Vector3(4.0, 0, -372.0), 0.0], [Railway.AT + Vector3(-9.0, 15, -24.6), PI], [Capital.AT + Vector3(-12.0, 0, 58.6), 1.2]]
var game
var step := {}               # quest -> open, done
var count := {}              # quest -> how many so far
var living := {}             # quest -> the monster that stays there
var sure := ""               # the quest you are about to give a monster for
var sure_time := 0.0
var clock := 0.0
var station := Station.new()    # the tram behind the spring

func build() -> void:
	station.game = game
	add_child(station)
	station.build()
	for d in DENS:
		var o = game.world.outskirts
		var turn: float = d[1]
		_put(o, "den", d[0], turn, 1.0, {"den": o._c("79ad3f", o.LEAF), "den_door": o._c("c8553a", o.WARM)})
		game.world.solids.append({"p": Vector2(d[0].x, d[0].z) + Vector2(0, -0.3).rotated(-turn), "r": 1.6, "tall": 1.7})
		var v = game.world.village
		var post: Vector3 = d[0] + Basis(Vector3.UP, turn) * Vector3(2.1, 0, 0.9)
		_put(v, "post", post, turn, 1.0)
		_put(v, "sign", post + Vector3(0, 2.42, 0) + Basis(Vector3.UP, turn) * Vector3(0, 0, 0.12), turn, 1.0, {}, ["sign", "sign_paw"])
		game.world.solids.append({"p": Vector2(post.x, post.z), "r": 0.1, "tall": 2.4})

## Copies a part of the village to somewhere else.
func _put(from, what: String, at: Vector3, turn: float, size := 1.0, more := {}, names := []) -> void:
	if names.is_empty(): names = from.parts.keys().filter(func(n): return n == what or n.begins_with(what + "_"))
	for n in names:
		var m := MeshInstance3D.new()
		m.mesh = from.parts[n]
		m.material_override = more.get(n, from.look[n])
		m.position = at
		m.rotation.y = turn
		m.scale = Vector3.ONE * size
		m.visibility_range_end = 90.0
		add_child(m)

func done(q: String) -> bool: return step.get(q, "") == "done"
func full(q: String) -> bool: return QUESTS[q].has("many") and count.get(q, 0) >= QUESTS[q].many

## Which quest this person wants to talk about now, or "".
func news(who: String) -> String:
	for q in QUESTS:
		if QUESTS[q].who != who or done(q): continue
		if step.has(q): return q if full(q) else ""
		if who == "rook": return q if game.quest.by_sea and game.quest.sea != "none" and not game.quest.rook_news() else ""
		return q if who in game.quest.met else ""
	return ""

func talk(who: String) -> void:
	var q := news(who)
	if step.has(q): return _finish(q)
	step[q] = "open"
	match q:
		"light": game.talk("Olla", ["Before you lie down: do you see how dark that corner by my door is? Guests walk straight past me at night.", "A Filamoth would be perfect. They glow, they love company, and I'd feed it honey every day. They fly in the scrapyard and in the grove.",
			"If you ever have one to spare, call it out and come to me. It would live here from then on, so be sure about it."])
		"sleep": game.talk("Tamsin", ["You go out there a lot, don't you? Then maybe you can help my little ones.", "Reeleons come over the wall at night and flash their torches at the dens. Nobody on the green has slept for days. They live in the scrapyard and by the old road.", "Chase off three of them, and I'll give you something from my own bag."])
		"rest": game.talk("Rook", ["There's one more thing, and I can't do it myself. The creatures at the posts and by the wreck.", "I stood guard when the army made the first ones. They can't rest. They fight until somebody stops them.", "Stop four of them for me, or take them with you, if you can stand it. Then I'll have something for you."])
	game.save()

## What the use key would do here, or "".
func offer() -> String:
	if station.offer() != "": return station.offer()
	for d in DENS: if game.hero.position.distance_to(d[0] + Basis(Vector3.UP, d[1]) * Vector3(0, 0, 1.9)) < 1.9: return "Swap monsters"
	for q in QUESTS: if QUESTS[q].who == "" and QUESTS[q].has("hunt") and not done(q) and game.hero.position.distance_to(QUESTS[q].at) < 1.9: return "Read the letter"
	for q in QUESTS:
		var a: Dictionary = QUESTS[q]
		if not a.has("give") or done(q): continue
		var asker: bool = a.who != "" and game.quest.near() == a.who and step.has(q) and game.partner.species == a.give      # or straight to whoever asked for it, when it stands beside you
		if game.hero.position.distance_to(a.at) > (2.2 if a.who else 1.7) and not asker: continue
		if not step.has(q): return "Read the letter" if a.who == "" else ""
		var name_of: String = Dex.MONSTERS[a.give].name
		if not game.partner.has(a.give): return "Read the letter" if a.who == "" else ""
		return ("Yes, leave %s here for good" if sure == q else "Leave %s here") % name_of
	return ""

## Returns whether it was something of ours.
func use(what: String) -> bool:
	if station.use(what): return true
	if what == "Swap monsters" and game.quest.near() == "":
		if not "den" in game.quest.met:
			game.quest.met.append("den")
			game.talk("You", ["A note hangs on the door: \"Every den of mine is joined to the green by a tunnel. Ring, and whoever you need comes running. Tamsin.\""])
		else: game.open_bag(true, true)
		return true
	if what == "Read the letter":
		var which := "grill"
		for q in LETTERS: if game.hero.position.distance_to(QUESTS[q].at) < 2.0: which = q
		step[which] = "open"
		if which != "grill":
			game.talk("You", LETTERS[which])
			game.save()
			return true
		game.talk("You", ["A letter is pinned to the stall: \"The sea put out my grill, and I had to go up the hill to stay with my sister.\"", "\"If you know a Barbotter that likes company, let it have the stall. It brings its own fire. My good cleaver is under the counter, for your trouble. The cook.\""])
		game.save()
		return true
	for q in QUESTS:
		if not QUESTS[q].has("give") or not what.ends_with("%s here" % Dex.MONSTERS[QUESTS[q].give].name) and not what.begins_with("Yes, leave " + Dex.MONSTERS[QUESTS[q].give].name): continue
		var kind: Dictionary = Dex.MONSTERS[QUESTS[q].give]
		if sure != q:
			sure = q
			sure_time = 6.0
			game.tell("%s would stay %s for good. Press again if you're sure." % [kind.name, QUESTS[q].place], 5.0)
			game.sound("hover", -8.0)
		else:
			sure = ""
			if not game.partner.give_away(QUESTS[q].give):
				game.tell("You need at least one monster with you.", 4.0)
				game.sound("invalid", -8.0)
				return true
			_settle_in(q)
			living[q].hop = 1.4
			game.fx.puff(living[q].position + Vector3(0, 0.4, 0), Color("fff3dc"), 0.34, 9)
			_finish(q)
		return true
	return false

func _settle_in(q: String) -> void:
	if living.has(q): return
	var a: Dictionary = QUESTS[q]
	var m := Monster.new()
	m.species = a.give
	m.position = a.stay
	m.position.y = game.world.height(Vector2(a.stay.x, a.stay.z)) + a.up
	m.rotation.y = a.turn
	m.scale = Vector3.ONE * Dex.MONSTERS[a.give].size * 1.1
	add_child(m)
	living[q] = m
	game.world.solids.append({"p": Vector2(a.stay.x, a.stay.z), "r": 0.4, "tall": 1.0})

func _finish(q: String) -> void:
	step[q] = "done"
	game.sound("end_victory", -5.0)
	match q:
		"light": game.speak("Olla", "Oh, look at it glow! It'll never be hungry here, I promise. Take this quilt; it kept me warm for ten winters. And there'll be a honey bun for you every morning.", 9.0)
		"sleep": game.speak("Tamsin", "They slept! All of them, all night! Here, these are my secret treats. Your monsters will learn faster with them.", 7.0)
		"grill": game.speak("You", "It lights its grill and starts to turn skewers at once. The cook's cleaver is under the counter, just as the letter said.", 8.0)
		"warm": game.speak("You", "It curls up under the carriage and begins to steam. Somebody laughs behind the curtain, and a bag appears by the door.", 8.0)
		"song": game.speak("You", "It climbs on the pavement and plays something slow. Behind the window, somebody in uniform puts down a tray and listens.", 8.0)
		"signals": game.speak("You", "All the signals turn green, and stay green. There's a box of sweets on the clock, with your name on it.", 8.0)
		"rest": game.speak("Rook", "Four of them. Thank you. This is the name tag I wore back then. I'd like it to do some good for once.", 7.0)
	game.later(1.5, func():
		game.give_all(PRIZES[q])
		game.save())
	game.save()

## A monster was beaten or caught.
func fell(w) -> void:
	station.fell()
	for q in QUESTS:
		if step.get(q, "") != "open" or not QUESTS[q].has("hunt") or full(q) or not w.species in QUESTS[q].hunt: continue
		count[q] = count.get(q, 0) + 1
		if full(q): game.tell({"sleep": "That was the third Reeleon. Tamsin will want to know.", "rest": "That was the fourth. Tell Rook on the beach."}.get(q, "That was the fourth. The signals are still."), 5.0)
		if full(q) and QUESTS[q].who == "": game.later(3.0, func(): if not done(q): _finish(q))

## Those you helped cook and care for you when you rest.
func rested(inn: bool) -> void:
	station.stop()
	if inn and done("light"): game.pack.add("bun")
	if done("warm") and game.world.railway.here(Vector2(game.hero.position.x, game.hero.position.z)): game.pack.add("broth")
	if done("grill") and game.hero.position.z < Seaside.EDGE: game.pack.add("skewer")

## Open quests, for the corner of the screen.
func lines() -> Array:
	if game.giant and game.giant.get("lost"): return game.giant.lost.lines()      # outside the dome
	var l := [station.line()] if station.line() != "" else []
	for q in QUESTS:
		if step.get(q, "") != "open": continue
		var a: Dictionary = QUESTS[q]
		if a.has("give"): l.append(a.short)
		elif full(q): l.append("%s: tell %s" % [a.short.get_slice(":", 0), a.who.capitalize()])
		else: l.append("%s %d of %d" % [a.short, count.get(q, 0), a.many])
	return l

func tick(dt: float) -> void:
	station.tick(dt)
	clock += dt
	sure_time -= dt
	if sure_time <= 0.0: sure = ""
	for q in living:
		var m: Node3D = living[q]
		var d: Vector3 = game.hero.position - m.position
		m.visible = d.length() < 60.0
		if d.length() > 40.0: continue
		m.rotation.y = lerp_angle(m.rotation.y, atan2(d.x, d.z) if d.length() < 4.5 else QUESTS[q].turn, 1.0 - exp(-4.0 * dt))
		if q == "grill": m.wind = maxf(sin(clock * 1.3), 0.0) * 0.5
		m.animate(dt)

func load_from(d: Dictionary) -> void:
	station.load_from(d.get("tram", {}))
	step = d.get("step", {}).duplicate()
	for q in d.get("count", {}): count[q] = int(d.count[q])
	for q in step: if step[q] == "done" and QUESTS[q].has("give"): _settle_in(q)
