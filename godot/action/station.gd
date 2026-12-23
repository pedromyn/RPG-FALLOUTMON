extends Node3D
## The 6:10 to the sea: the side quest of the tram station behind the village's spring, and what waits in the last tram at the end of the broken bridge.
## Once the spring runs, the tram there can go again. Its bell calls the wild monsters and the soldiers alike, and they fight each other and you.
## Afterwards the tram takes you to the end of the bridge and back. You can also walk there and take what you find without the quest.

const DOOR := Vector3(3.4, 0.46, -140.4)          # on the platform, before the tram
const CENTER := Vector3(0, 0, -137.0)
const STRAY := 32.0          # who goes further away than this gives up
## The end of the bridge. Its deck is not in world.height, so the height stands here.
const ALONG := Vector3(-0.694, 0, -0.720)         # the way the bridge runs
const LAST := Vector3(-4.2, 5.2, -256.0)          # before the last tram
const PRIZE := ["candy", "candy", "broth"]
const QUICK := 3.0           # the bell: so many seconds sooner is a special move ready
## Those the bell calls: who, level, and where they come from. The wild ones are there first.
const CREW := {"woken": [["sodger", 2, 12.4, -133.0], ["parcoil", 2, 12.6, -136.4], ["candelhart", 3, 9.6, -130.8]],
	"patrol": [["conductor", 2, -12.6, -134.6], ["postman", 2, -12.8, -138.0], ["guard", 2, -10.6, -132.0]]}
const LATER := 9.0           # and the soldiers this long after them

var game
var step := ""               # read, won
var found := false           # you took what lies in the last tram
var crew: Array = []
var on := false
var came := false            # the soldiers are there too
var time := 0.0
var told := false            # you heard the bell from the village

func build() -> void:
	for band in CREW:
		for c in CREW[band]:
			game._wild(c[0], c[1], [game.world.settle(Vector3(c[2], 0, c[3]), 0.5)[0]], -1.5 if band == "woken" else 1.5)
			var w = game.wilds[-1]
			w.band = band
			_away(w)
			crew.append(w)
	# a bench at the end of the bridge, to look at the sea from
	var side := Vector3(-ALONG.z, 0, ALONG.x)
	var at := LAST - ALONG * 2.0 - side * 1.45
	game.side._put(game.world.road, "bench", at, atan2(side.x, side.z), 1.0, {}, ["bench"])
	game.world.solids.append({"p": Vector2(at.x, at.z), "h": Vector2(0.85, 0.24), "a": -atan2(side.x, side.z), "tall": at.y + 0.5, "low": at.y - 0.3})

func ours(w) -> bool: return w in crew
func open() -> bool: return game.quest.step in ["ended", "thanked"]
func done() -> bool: return step == "won" and found

# ---- what you can do ----
func offer() -> String:
	if game.hero.position.distance_to(DOOR) < 2.2 and open() and not on: return {"": "Read the note on the tram", "read": "Ring the tram's bell", "won": "Ride the tram to the bridge"}[step]
	if game.hero.position.distance_to(LAST) < 2.2:
		if not found: return "Search the last tram"
		if step == "won": return "Ring for the tram"
	return ""

func use(what: String) -> bool:
	match what:
		"Read the note on the tram":
			step = "read"
			game.talk("You", ["A note behind the window: \"I drove the 6:10 to the sea, until the bridge broke in front of us. We all walked back here, and we stayed. My bell is still in that tram.\"",
				"\"This is the spare one. Its brakes need water from the spring. If that ever runs again, ring three times, and the tram wakes up.\"",
				"\"But be ready. Every wild thing around comes running when it hears that bell, and the soldiers know it, too. The driver.\""])
		"Ring the tram's bell": return _ring()
		"Ride the tram to the bridge":
			game.travel(LAST - ALONG * 3.0, atan2(ALONG.x, ALONG.z), "" if found else "The end of the line")
			game.sound("round", -8.0, 0.8)
		"Ring for the tram":
			game.travel(DOOR + Vector3(0, 0, 0.8), 0.0)
			game.sound("round", -8.0, 0.8)
		"Search the last tram": _search()
		_: return false
	game.save()
	return true

func _search() -> void:
	found = true
	game.sound("confirm", -2.0, 0.8)
	game.fx.ring(LAST + ALONG * 1.6 + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
	game.talk("You", ["The last tram stands with two wheels in the air. Its clock stopped at ten past six. Under the driver's seat are a logbook and a brass bell.",
		"The last page: \"Thirty-one passengers and a dog, all safe. If you came back for my bell, sit down for a moment first. You can see the whole sea from here.\""])
	game.later(1.2, func():
		game.give("bell_brass")
		game.save())
	if step == "won": _finish(5.5)

func _finish(wait: float) -> void:
	game.later(wait, func():
		game.give_all(PRIZE)
		game.save())

# ---- the fight ----
func _ring() -> bool:
	on = true
	came = false
	time = 0.0
	for k in 3: game.later(0.35 * k, func(): game.sound("round", -2.0, 1.5))
	game.shake(0.15)
	game.tell("The bell rings across the station. Something heard it!", 4.0)
	game.later(1.4, func(): if on: _send("woken"))
	return true

func _send(band: String) -> void:
	for w in _of(band):
		w.out = false
		w.reset()
		w.home = CENTER
		w.wake()
		_pick(w)
		w.choice = randf_range(1.2, 2.4)
		w.cooldown = randf_range(0.8, 2.0)
		w.body.set("hop", 1.2)
		game.fx.puff(w.position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 8)

func _of(band: String) -> Array: return crew.filter(func(w): return w.band == band)

func _away(w) -> void:
	w._clear_marks()
	w.foe = null
	w.out = true
	w.visible = false

## raid.gd passes on what it is asked about those of ours.
func targets(w) -> Array: return crew.filter(func(c): return c.band != w.band and c.alive()) + [game.hero, game.partner]
## They wear each other down, but the last blow is yours.
func dent(w, damage: float) -> float: return clampf(damage * 0.7, 0.0, maxf(w.hp - w.kind.hp * 0.2, 0.0))

## Whoever is nearest, and not already beset by others. At most two are after you, as long as there is somebody else to fight.
func _pick(w) -> void:
	var best = null
	var after: int = crew.filter(func(c): return c != w and c.alive() and c.foe == null).size()
	var least: float = INF if after >= 2 else w.position.distance_to(game.hero.position) + 2.0 * after
	for o in crew:
		if o.band == w.band or not o.alive(): continue
		var s: float = w.position.distance_to(o.position) + 3.0 * crew.filter(func(c): return c != w and c.foe == o).size()
		if s < least:
			least = s
			best = o
	if game.partner.alive() and w.position.distance_to(game.partner.position) + 3.0 * crew.filter(func(c): return c != w and c.foe == game.partner).size() < least: best = game.partner
	w.foe = best
	if w.state in ["calm", "look", "home"]:
		w.notice = 1.0
		w._enter("chase")
		w.cooldown = randf_range(0.3, 1.2)

func tick(dt: float) -> void:
	if not on:
		for w in crew: if not w.out and w.state == "faint" and not w.visible: w.out = true
		if not told and open() and step == "" and game.hero.position.distance_to(DOOR) < 60.0 and not game.in_fight() and game.speech.get("time", 0.0) <= 0.0 and game.toast.get("time", 0.0) <= 0.0:
			told = true
			game.sound("round", -10.0, 1.5)
			game.tell("Behind the spring, a tram bell rings once.", 5.0)
		return
	if game.over: return
	if game.hero.position.distance_to(CENTER) > STRAY:
		stop()
		game.tell("Behind you the bell falls silent. You can ring it again.", 5.0)
		return
	time += dt
	if not came and time > LATER:
		came = true
		_send("patrol")
		game.speak("Conductor", "This service is not in the timetable! Step away from the tram!", 4.0)
		game.sound("round", -5.0, 0.7)
	for w in crew:
		if not w.alive(): continue
		w.lost = 0.0
		if w.foe and not w.foe.alive(): w.foe = null
		w.choice -= dt
		if w.choice <= 0.0 and not w.state in ["wind", "act", "stunned"]:
			w.choice = randf_range(1.2, 2.4)
			_pick(w)
	if came and not crew.any(func(w): return w.alive()): _win()

func _win() -> void:
	on = false
	step = "won"
	game.sound("end_victory", -4.0)
	game.tell("The brakes hiss, and the lamps come on. The tram runs again!", 6.0)
	game.later(2.5, func(): if not game.over: game.speak("You", "Soldiers, this far inland. They wanted the tram, not you. It's ready to go to the bridge.", 6.0))
	if found: _finish(7.0)
	game.save()

func stop() -> void:
	on = false
	for w in crew: _away(w)

## You beat or caught one, whoever it was.
func fell() -> void:
	if not "bell_brass" in game.hero.finds: return
	for s in game.partner.burst: game.partner.burst[s] = maxf(game.partner.burst[s] - QUICK, 0.0)

func line() -> String:
	if done() or not open(): return ""
	return "The 6:10 to the sea: " + ("fight off everyone the bell called" if on else {"": "read the note on the tram behind the spring", "read": "ring the bell of the tram behind the spring", "won": "ride the tram to the end of the bridge"}[step])

func keep() -> Dictionary: return {"step": step, "found": found}
func load_from(d: Dictionary) -> void:
	step = d.get("step", "")
	found = d.get("found", false)
