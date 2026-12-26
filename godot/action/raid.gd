extends Node3D
## The masked raiders attack the soldiers' camp at the wrecked ferry. Both sides fight each other in front of you.
## Nobody asks you to choose: the side you hit first becomes your enemy and the other one fights beside you.
## You can also walk past. Until it is settled, the raid waits for you.

const Monster := preload("res://showcase/monster.gd")
const Seaside := preload("res://action/seaside.gd")
const CENTER := Seaside.AT + Vector3(70.0, 0, -39.5)
const MEET := 42.0           # it starts when you are this near, so that you can watch from afar
const GONE := 54.0           # and waits for you again when you are this far
const STRAY := 24.0          # they do not chase you further from the camp than this
const SIDES := ["soldiers", "raiders"]
## kind, where they stand in the town's coordinates, and where they walk to on a quiet day.
const CREW := {"soldiers": [["conductor", 67.4, -38.4, 71.0, -39.6], ["postman", 69.4, -40.2, 70.6, -36.4], ["guard", 67.0, -41.2]],
	"raiders": [["stag", 63.6, -39.6], ["peacock", 65.6, -36.4], ["moth", 65.0, -43.0]]}
## The monsters the soldiers keep here: kind, place and how they are turned.
const HELD := [["cobblekit", 72.2, -33.8, 0.2], ["filamoth", 73.8, -33.2, -0.3], ["parcoil", 75.6, -33.6, -0.5], ["lunaleia", 77.0, -34.4, -0.9]]
const PRIZES := {"raiders": ["moss", "moss", "candy", "candy"], "soldiers": ["broth", "broth", "tea", "tea"]}

var game
var crew: Array = []
var held: Array = []         # the monsters in the camp, shown only
var end := ""                # how it was settled: raiders or soldiers (whom you helped), watched, alone
var trust := {"soldiers": 0, "raiders": 0}      # what each side thinks of you. The end of the game will ask for it
var on := false
var side := ""               # whom you help now
var cross := false           # you hit both sides, so both are after you
var fled := 0.0              # the freed monsters run, for this long
var scolded := false
var clock := 0.0

func build() -> void:
	for band in SIDES:
		for c in CREW[band]:
			var way := []
			for k in range(1, c.size(), 2): way.append(game.world.settle(Seaside.AT + Vector3(c[k], 0, c[k + 1]), 0.5)[0])
			game._wild(c[0], 7, way, 1.5 if band == "raiders" else -1.5)
			var w = game.wilds[-1]
			w.band = band
			crew.append(w)
	for h in HELD:
		var m := Monster.new()
		m.species = h[0]
		m.position = game.world.settle(Seaside.AT + Vector3(h[1], 0, h[2]), 0.4)[0]
		m.rotation.y = h[3]
		if h[0] == "lunaleia": m.scale = Vector3.ONE * 0.6
		m.clock = randf() * 3.0
		add_child(m)
		held.append(m)

func _of(band: String) -> Array: return crew.filter(func(w): return w.band == band)
static func other(band: String) -> String: return "raiders" if band == "soldiers" else "soldiers"

## Is this side after you?
func minds(band: String) -> bool:
	if not band in SIDES: return game.side.station.on        # the fight at the station
	if cross or end in ["watched", "alone"]: return true
	var with := side if end == "" else end
	if with == "": return not on
	return band != with

## They fight beside you, so your blows pass them by, unless you lock on to one.
func spares(w) -> bool: return (side != "" or end != "") and not minds(w.band) and game.locked != w

## You hit one of them. Returns whether the blow counts.
func struck(w) -> bool:
	if not w.band in SIDES: return true
	if minds(w.band): return true
	if end == "" and side == "":
		side = other(w.band)
		game.tell("The %s are after you now. The %s fight beside you!" % [w.band, side], 5.0)
		game.sound("round", -5.0)
		for c in crew: c.foe = null
		return true
	if spares(w): return false
	cross = true
	game.tell("Now the %s are after you too!" % w.band, 5.0)
	return true

## Whom this one can hit: everyone of the other side, and you if you are its enemy.
func targets(w) -> Array:
	if not w.band in SIDES: return game.side.station.targets(w)
	var all: Array = crew.filter(func(c): return c.band != w.band and c.alive()) if on else []
	if minds(w.band): all.append_array([game.hero, game.partner])
	return all

## How hard they hit each other. The fight does not end while you only watch, and those who help you stay on their feet.
func dent(w, damage: float) -> float:
	if not w.band in SIDES: return game.side.station.dent(w, damage)
	var least: float = w.kind.hp * (0.4 if side == "" else 0.25 if w.band == side else 0.0)
	return clampf(damage * 0.4, 0.0, maxf(w.hp - least, 0.0))

func _pick(w) -> void:
	var best = null
	var least := INF
	for o in crew:
		if not on or o.band == w.band or not o.alive(): continue
		var s: float = w.position.distance_to(o.position) + 3.0 * crew.filter(func(c): return c != w and c.foe == o).size()
		if s < least:
			least = s
			best = o
	var you: bool = minds(w.band) and game.hero.state != "down" and game.hero.position.distance_to(CENTER) < STRAY + 8.0
	if you and w.position.distance_to(game.hero.position) * 0.8 - 1.0 < least: best = null
	elif best == null: you = false
	w.foe = best
	if (best or you and on) and w.state in ["calm", "look", "home"]:
		w.notice = 1.0
		w._enter("chase")
		w.cooldown = randf_range(0.3, 1.6)
	elif best == null and not you and w.state == "chase":
		w.notice = 0.0
		w._enter("home")

func tick(dt: float) -> void:
	clock += dt
	var far: float = game.hero.position.distance_to(CENTER)
	_keep(dt, far)
	if far > 90.0: return
	if end != "":
		for w in crew:
			if w.state == "faint" and not w.visible: w.out = true
		if far > 46.0 and end in ["raiders", "alone"]: for w in crew: _away(w)
		if end == "watched" and not scolded:
			for w in crew:
				if w.alive() and w.fighting():
					scolded = true
					game.speak(w.kind.name, "You! You stood there and watched us!", 4.0)
					break
		return
	if not on:
		if far < MEET and not game.over: _begin()
		return
	if far > STRAY and side == "" and not cross and game.world.hill.here(Vector2(game.hero.position.x, game.hero.position.z)): return _settle("watched")
	if far > GONE: return rested()
	for w in crew:
		if w.foe and not w.foe.alive(): w.foe = null
		w.choice -= dt
		if w.choice <= 0.0 and w.alive() and not w.state in ["wind", "act", "stunned"]:
			w.choice = randf_range(1.2, 2.4)
			_pick(w)
	var down := SIDES.filter(func(b): return not _of(b).any(func(w): return w.alive()))
	if down.size() == 2: _settle("alone")
	elif down.size() == 1 and not cross: _settle(other(down[0]))

func _begin() -> void:
	on = true
	for w in crew: w.choice = 0.0
	game.tell("Masked raiders are attacking the soldiers' camp!", 6.0)
	game.sound("round", -9.0, 0.8)

func _settle(how: String) -> void:
	end = how
	on = false
	for w in crew:
		w.foe = null
		if w.alive() and w.state != "calm":
			w._clear_marks()
			w.notice = 0.0
			w._enter("home")
	if how in SIDES:
		trust[how] += 1
		trust[other(how)] -= 1
		var first = _near(how)
		game.later(1.7, func():
			if game.over: return
			talk(first)
			game.give_all(PRIZES[how]))
	elif how == "alone":
		for b in SIDES: trust[b] -= 1
		game.tell("Nobody is left standing but you. The monsters in the camp run for it.", 6.0)
	else:
		for w in _of("raiders"): _away(w)
		for w in _of("soldiers"): w.reset()
		game.tell("Behind you it goes quiet. The raiders carry off half of what they came for.", 6.0)
	if how in ["raiders", "alone"]: fled = 4.0
	else: _show()
	game.save()

func _near(band: String):
	var best = null
	for w in _of(band): if w.alive() and (best == null or w.position.distance_to(game.hero.position) < best.position.distance_to(game.hero.position)): best = w
	return best

func _away(w) -> void:
	w._clear_marks()
	w.out = true
	w.visible = false

## Which of the monsters are still in the camp.
func _show() -> void:
	for i in held.size(): held[i].visible = end in ["", "soldiers"] or end == "watched" and i % 2 == 0

func _keep(dt: float, far: float) -> void:
	visible = far < 70.0
	if not visible: return
	if fled > 0.0:
		fled -= dt
		for i in held.size():
			var m = held[i]
			var to: Vector3 = Seaside.AT + Vector3(58.0 + 2.0 * i, 0, -39.0) - m.position      # back over the rooftops into the town
			to.y = 0
			m.rotation.y = lerp_angle(m.rotation.y, atan2(to.x, to.z), 1.0 - exp(-7.0 * dt))
			m.position = game.world.settle(m.position + to.limit_length(4.6 * dt), 0.3)[0]
			m.walk = 1.8
			if fled <= 0.0:
				m.visible = false
				game.fx.puff(m.position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 8)
	for m in held: if m.visible: m.animate(dt)

# ---- talking to those you helped ----
func near():
	if not end in SIDES or cross: return null
	for w in _of(end): if w.alive() and game.hero.position.distance_to(w.position) < 2.6: return w
	return null

func talk(w) -> void:
	if w == null: return
	w.facing = atan2(game.hero.position.x - w.position.x, game.hero.position.z - w.position.z)
	var crab: String = game.quest.sea_ending
	match w.species:
		"stag": game.talk("The Stag", ["You fought for them. I didn't expect that, with one of your own at your side.", "These four were next for the workshop. You've seen what comes back from there.",
			"We don't keep teams. A wild thing that follows you forgets its way home. But yours stood up for others today. I'll think about that."])
		"peacock": game.talk("The Peacock", ["Did you see their faces? No, of course not. Nobody has.", "Leave the ferry to us. By tomorrow there won't be a uniform on this beach."])
		"moth": game.talk("The Moth", ["The old crab swims free because of you. We heard it from the cliffs, all night long." if crab == "freed" else "You put out the light in the bay. We haven't forgotten that. But today counts too." if crab == "beaten" else "There's another one, out in the bay, on two chains. It's too big for the three of us to carry.",
			"Go gently in the wild places. They were here before the city, and they'll be here after it."])
		"conductor": game.talk("Conductor", ["Order is restored. Your papers appear to be in order too.", "Those three open every door they find and call it freedom. Here the monsters are fed, counted and made useful.", "You may pass through this camp at any time. Kindly do not touch the monsters."])
		"postman": game.talk("Postman", ["Your help has been noted, stamped and filed in the city.", "The city writes to us every day. Well. We write to the city every day."])
		_: game.talk("Crossing guard", ["Look left. Look right. No raiders. You may cross."])

# ---- starting over, saving ----
## You rested, lost or went away: whatever is not settled starts again.
func rested() -> void:
	on = false
	side = ""
	cross = false
	for w in crew:
		w.foe = null
		w.reset()
	apply()

func apply() -> void:
	_show()
	for w in crew:
		if end in ["raiders", "alone"] or end != "" and w.band == "raiders": _away(w)

func keep() -> Dictionary: return {"end": end, "trust": trust, "scolded": scolded}
func load_from(d: Dictionary) -> void:
	end = d.get("end", "")
	scolded = d.get("scolded", false)
	for b in SIDES: trust[b] = int(d.get("trust", {}).get(b, 0))
	apply()
