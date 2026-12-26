extends "res://action/yard.gd"
## How the game begins, before the ruins: the hero's village in the well that runs dry, the hollow of the greenhouses where the Seed hangs, and the night in which the village sends the hero away.
## The Seed's roots drink the well and hold time still. Touched, it lets go of everything at once: the rain falls, the water comes home and the fire in the burnt street goes out. That shows the village what the hero has become.
## Its three places are Places.FIRST. It is part of your own game (`game.abroad` is set meanwhile) and answers the same calls as journey.gd. When it is over, game.leave_home puts you into the ruins.

const Places := preload("res://action/places.gd")
const Garredoma := preload("res://action/garredoma.gd")
const Journey := preload("res://action/journey.gd")
const Home := preload("res://showcase/home_town.gd")
const Green := preload("res://showcase/green_town.gd")
const AT := Vector3(3000, 0, 0)          # as place.gd
const REACH := 3.6
## home: nobody has told you anything yet. told: you are to go to the greenhouses. greens: you are there. night: you come back. judged: you have to leave. done: the opening is over.
static var chapter := "done"
static var bell := -1                    # the last of the five bells you came to: there you get up again
static var opened := []                  # chests
static var quiet := false               # Garredoma has let you pass
static var back := false                 # you came back out of the hollow

## Who lives in the hollow: where, how strong, and whether it sleeps.
const HOMES := {"lunaleia": [-37, 56, 1], "parcoil": [42, 30, 1, true], "sodger": [28, 44, 1], "filamoth": [-44, 0, 1], "filamoth.2": [-31, -9, 1], "reeleon": [38, -33, 2], "lunaleia.2": [27, -17, 2]}
const CHESTS := [Vector3(-43, 0, 68), Vector3(-49, 0, 11), Vector3(48, 0, -30)]
const GIFTS := [["broth", "sugar"], ["bun", "tea"], ["skewer", "broth"]]
const WHO := {"father": "Father", "potter": "The potter", "carrier": "The water carrier", "watcher": "The watcher", "keeper": "The gatekeeper"}
const LABEL := {"father": "Talk to your father", "potter": "Talk to the potter", "carrier": "Talk to the water carrier", "watcher": "Talk to the watcher", "keeper": "Talk to the gatekeeper"}
const SAYS := {
	"father": ["There you are. Look at the wall: this year's line is a whole arm lower than the last.", "This well has carried us since before my grandfather's time. It won't carry us through another summer.",
		"The old people say that something hangs in the hollow of the greenhouses, beyond the rim. It drinks, and it never gives anything back. They call it the Seed.",
		"I can't leave the well now, and nobody else dares to go. Find out what it is. Take Atrilebre and your blade, and come back to me."],
	"potter": ["I still make jars. There's just nothing left to put in them.", "Half the village lives in jars I couldn't sell. It's not a bad life, as long as nobody knocks."],
	"carrier": ["Ninety steps down for half a bucket, and ninety up again.", "When I was small, we sat on the second terrace and dangled our feet in the water."],
	"watcher": ["Not past the ropes. Somebody here had magic once, and nobody knew. Eleven houses, in one breath.", "That was eleven years ago, and it still hasn't finished burning. Your father pulled people out of there. You've seen his arm."],
	"keeper": ["Out there it's flat all the way to the sky, and the stars stand in rows, like nails in a board. I've never liked it.", "Follow the lamps, and you'll find the hollow."]}
const LATER := {"father": "Through the gate and along the lamps. And come back to me, whatever you find.", "keeper": "The gate is open. Follow the lamps to the hollow."}
## The night, line by line: who says it, and what he or she says.
const VERDICT := [
	["Father", "It rose all at once. We heard it come up through the stones, and we laughed, all of us."],
	["Father", "Then the fire went out in the street. It has stood there for eleven years. Only one thing can put it out, and that's the thing that lit it."],
	["The water carrier", "Look at the hand. It shines, as it did that night."],
	["You", "I only touched it. I did it for the well."],
	["Father", "I know. You have saved everybody who stands here. I say that first, so that they all hear it."],
	["Father", "But I made the law myself, with this arm still in bandages: whoever carries magic does not sleep inside the rim."],
	["The potter", "The bread is still warm. Take it. That much nobody can forbid me."],
	["Father", "So I say it, and nobody else will have to. You leave tonight, and you don't come back."],
	["Father", "This rope has let me down into the well for thirty years. I've cut it. Half of it is yours. Now go, before I have to say it twice."]]
const TOUCH := 11.6                      # seconds the scene of the Seed takes
const RETURN := 9.0                      # and the one of the full well

var key := ""
var place
var here := {}                           # who stands where
var chests: Array = []
var film_ := ""                          # touch, back, verdict: a scene in which the keys are not yours
var t := 0.0
var line := 0                            # of the verdict
var cut := -1
var said := {}                           # who has told you all of it
var seen_it := false
var last := Vector3.ZERO                 # where you stood before the ropes
var lamps: Array = []
var keeper = null                        # Garredoma, in the hollow

func _ready() -> void:
	species = "opening"
	key = {"home": "home", "told": "home", "greens": "greens"}.get(chapter, "home_night")
	game.dark = 1.0
	game.world.enter(key)
	place = game.world.place
	super()
	game.dark = 1.0
	game.toast = {}
	last = game.hero.position
	if key == "home":
		for who: String in place.town.folk: _person(who, place.town.folk[who].position)
		if chapter == "told": _lamp(place.goal())
		if chapter == "home": game.speak("You", "The bucket came up half empty again. Father should see this.", 6.0)
	elif key == "greens":
		for i in CHESTS.size(): chests.append(Journey.box_at(self, _stand(CHESTS[i]), place.start(), i in opened))
		_guard()
		if quiet: _lamp(place.goal())
		_lamp(place.start(), Color("5a9ab8"))
	else:
		_person("father", Vector3(0, 0, 92))
		for p in [Vector3(-3.6, 0, 91), Vector3(-4.7, 0, 92.6), Vector3(3.7, 0, 91.2), Vector3(4.8, 0, 92.4)]: _solid(p + AT)
		if chapter == "night": _film("back")
		else: _lamp(place.goal())
	if key != "home_night" and chapter != "home": game.tell(place.about.name, 4.0)
	_face(PI if key == "home_night" or key == "greens" or back else 0.0)
	back = false
	game.hero.safe = 2.0
	game.save()

func _face(turn: float) -> void:
	game.hero.facing = turn
	game.yaw = turn + PI
	game.partner.position = place.settle(game.hero.position + Basis(Vector3.UP, turn) * Vector3(1.2, 0, 0.3), 0.3)[0]
	game.partner.facing = turn

func _stand(p: Vector3) -> Vector3: return place.floor_.stand(p) + AT
func start() -> Vector3:
	if key == "greens" and bell >= 0:
		var b: Vector4 = Green.BELLS[bell]
		return _stand(Vector3(b.x, 0, b.y) if bell < 4 else Vector3(2, 0, -68))
	return place.goal() + Vector3(0, 0, -4) if back else place.start()

func _solid(p: Vector3) -> void: game.world.solids.append({"p": Vector2(p.x, p.z), "r": 0.38, "low": p.y - 0.3, "tall": p.y + 1.7})
func _person(who: String, p: Vector3) -> void:
	here[who] = p + AT
	_solid(p + AT)
func _lamp(at: Vector3, tint := Color("ffe2a0")) -> void: lamps.append(Journey.lamp(self, at, tint))

# ---- who lives in the hollow ----
func folk() -> Array: return HOMES.keys() if key == "greens" else []
func town() -> String: return place.about.name
func _spot(m: String) -> Vector3: return _stand(Vector3(HOMES[m][0], 0, HOMES[m][1]))
func _place(m: String) -> void:
	var w := Wild.new()
	w.game = game
	w.species = m.get_slice(".", 0)
	w.lv = HOMES[m][2]
	w.naps = HOMES[m].size() > 3
	w.temper = "bold" if m == "sodger" else "wary"
	var p := _spot(m)
	w.route = [p] if w.naps else [p, place.settle(p + Vector3(5, 0, 3), 0.5)[0], place.settle(p + Vector3(-3, 0, 6), 0.5)[0]]
	w.position = p
	w.facing = m.hash() % 6
	game.add_child(w)
	game.wilds.append(w)
	places[m] = [w, Journey.BACK]
func _again(m: String, dt: float) -> void:
	if places[m][1] == Journey.BACK: beaten += 1
	places[m][1] = maxf(places[m][1] - dt, 0.0)
	if places[m][1] > 0.0 or game.hero.position.distance_to(_spot(m)) < 45.0: return
	_remove(places[m][0])
	_place(m)

# ---- who sits under the Seed ----
func _guard() -> void:
	keeper = Garredoma.new()
	keeper.game = game
	keeper.nest = _stand(Vector3(Green.SEED.x, 0, Green.SEED.z))
	keeper.aside = _stand(Vector3(-17.5, 0, -91.0))
	game.add_child(keeper)
	game.wilds.append(keeper)
	if quiet: keeper.lie_down()

## It is beaten and goes aside.
func yielded() -> void:
	quiet = true
	_lamp(place.goal())
	game.speak("You", "It thought the Seed was its egg. All this time it only kept it warm.", 6.0)
	game.tell("Garredoma goes aside. The way to the Seed is free.", 6.0)
	game.save()

# ---- what goes on ----
func tick(dt: float) -> void:
	super(dt)
	var h = game.hero
	for i in lamps.size(): lamps[i].material_override.albedo_color.a = 0.24 + 0.08 * sin(game.clock * 1.6 + i)
	if film_ != "": return _roll(dt)
	if key == "home":                    # nobody goes into the street that stands still
		var p: Vector3 = h.position - AT
		var r := Vector2(p.x, p.z).length()
		if r > 50.4 and r < 84.5 and Home.still(atan2(p.x, p.z)) and p.y < -5.0:
			h.position = last
			h.velocity = Vector3.ZERO
			if game.toast.get("time", 0.0) <= 0.0: game.tell("The ropes keep you out of the street that stands still.", 3.0)
		else: last = h.position
	elif key == "greens":
		for i in range(bell + 1, 5):
			var b: Vector4 = Green.BELLS[i]
			if Vector2(h.position.x - AT.x - b.x, h.position.z - b.y).length() < b.z - 3.0:
				bell = i
				game.tell(["Under this bell the rain has hung in the air for years.", "Here the meadow hangs from the sky.", "The leaves fall upwards, back to their tree.", "Under this one it has never been day.", "The well's water climbs up to the last tree. At its tip hangs the Seed."][i], 6.0)
				game.save()
	if keeper and film_ == "":
		place.town.sunk = -keeper.lifted
		if not seen_it and not quiet and h.position.distance_to(keeper.nest) < 17.0:
			seen_it = true
			game.speak("You", "Something sleeps right under the Seed, as if it sat on an egg.", 4.5)
	if chapter == "judged" and h.position.distance_to(place.goal()) < REACH: _leave_home()
	if key == "home_night" and fmod(game.clock, 0.16) < dt: game.fx.burst(h.position + Basis(Vector3.UP, h.facing) * Vector3(-0.32, 0.86, 0.05), Color("ffd27a"), 1, 0.5, 0.05)

func _leave_home() -> void:
	chapter = "done"
	game.leave_home()

func _film(what: String) -> void:
	film_ = what
	t = 0.0
	line = 0
	cut = -1
	game.speech = {}
	game.toast = {}
	game.locked = null
	game.hero.velocity = Vector3.ZERO
	game.hero.safe = 60.0

## At a certain second of a scene, once.
func _at(second: float, dt: float) -> bool: return t >= second and t - dt < second
func _roll(dt: float) -> void:
	t += dt
	var h = game.hero
	if film_ == "touch":
		var town_ = place.town
		town_.sunk = 4.0 * smoothstep(0.4, 4.0, t)
		if _at(1.2, dt): game.speak("You", "It comes down to me, as if it had been waiting.", 2.8)
		if t > 4.3 and t < 5.6:          # it goes into the hand
			var k := clampf((t - 4.3) / 1.2, 0.0, 1.0)
			town_.turning.scale = Vector3.ONE * lerpf(1.0, 0.03, k * k)
			town_.sunk = lerpf(4.0, 6.2, k * k)
			town_.turning.position.z = lerpf(Green.SEED.z, h.position.z - 0.5, k * k)
		if _at(5.6, dt):
			town_.turning.visible = false
			town_.freed = 0.0
			game.flash = 1.0
			game.shake(0.5)
			game.fx.ring(h.position + Vector3(0, 1.0, 0), Color("ffe08a"), 7.0)
			game.fx.burst(h.position + Vector3(0, 1.1, 0), Color("ffd27a"), 30, 7.0, 0.14)
			game.sound("tile_ignite", -2.0, 0.6)
		if _at(7.4, dt):
			game.sound("step_water", 0.0, 0.7)
			game.speak("You", "Everything it had held let go at once. The rain fell, and the water ran home.", 4.2)
		game.dark = maxf(clampf(1.0 - absf(t - 7.0) / 0.45, 0.0, 1.0), smoothstep(TOUCH - 0.8, TOUCH - 0.1, t))
		if t >= TOUCH:
			chapter = "night"
			game.save()
			game.try_giant("opening")
	elif film_ == "back":
		if _at(0.8, dt): game.speak("You", "The water is back. It stands higher than any line on the wall.", 3.4)
		if _at(4.9, dt): game.speak("You", "And the street has stopped burning.", 3.2)
		game.dark = maxf(maxf(1.0 - t / 0.8, 0.0), maxf(1.0 - absf(t - 4.6) / 0.4, 1.0 - absf(t - RETURN) / 0.5))
		if t >= RETURN: _end()
	elif film_ == "verdict":
		h.position = _stand(Vector3(0.35, 0, 95.6))
		h.facing = PI
		game.partner.position = _stand(Vector3(-0.95, 0, 96.3))
		game.partner.facing = PI
		game.dark = maxf(1.0 - t / 0.6, 0.0)
		game.speech = {"who": VERDICT[line][0], "text": VERDICT[line][1], "time": 1.0, "rest": []}

func _next() -> void:
	if film_ == "back" and t > 0.6: t = maxf(t, RETURN - 0.5)
	if film_ != "verdict" or t < 0.4: return
	t = maxf(t, 0.61)
	line += 1
	game.sound("hover", -10.0)
	if line < VERDICT.size(): return
	line = 0
	chapter = "judged"
	game.pack.add("bun")
	_lamp(place.goal())
	_end()
	_face(0.0)
	game.save()

func _end() -> void:
	film_ = ""
	game.speech = {}
	game.hero.safe = 1.0
	game.yaw = game.hero.facing + PI

# ---- the use key ----
func _by() -> int:
	for i in chests.size(): if not chests[i][3] and game.hero.position.distance_to(chests[i][0]) < 1.9: return i
	return -1
func _near() -> String:
	for who: String in here: if game.hero.position.distance_to(here[who]) < 2.6: return who
	return ""
func hears(who: String) -> bool: return film_ != "" or who == "You" or _near() != "" and WHO[_near()] == who

func lends() -> String:
	if film_ != "" or game.in_fight(): return ""
	var p: Vector3 = game.hero.position
	if _by() >= 0: return "Open the chest"
	if _near() != "" and chapter != "judged": return LABEL[_near()]
	if key == "home" and chapter == "told" and p.distance_to(place.goal()) < REACH: return "Walk to the hollow of the greenhouses"
	if key == "greens" and quiet and p.distance_to(place.goal()) < REACH: return "Touch the Seed"
	if key == "greens" and p.distance_to(place.start()) < REACH: return "Go back to the village"
	return ""

func use() -> bool:
	if film_ != "":
		_next()
		return true
	if game.more_to_say(): return false
	var what := lends()
	match what:
		"": return false
		"Open the chest":
			var i := _by()
			opened.append(i)
			Journey.lift_lid(self, i, GIFTS[i])
			game.save()
		"Walk to the hollow of the greenhouses":
			chapter = "greens"
			bell = -1
			game.try_giant("opening")
		"Go back to the village":
			chapter = "told"
			back = true
			game.try_giant("opening")
		"Touch the Seed":
			game.hero.position = _stand(Vector3(-6, 0, -79))
			_face(PI)
			_film("touch")
		_: _talk(_near())
	return true

func _talk(who: String) -> void:
	game.hero.facing = atan2(here[who].x - game.hero.position.x, here[who].z - game.hero.position.z)
	if chapter == "night": return _film("verdict")
	if chapter == "told" and LATER.has(who): return game.speak(WHO[who], LATER[who], 6.0)
	game.talk(WHO[who], SAYS[who])
	if who == "father":
		chapter = "told"
		_lamp(place.goal())
		game.save()

# ---- the screen ----
## What to do next, and where.
func goal() -> Array:
	match chapter:
		"home": return ["Talk to your father, down by the water", here.father]
		"told": return ["Leave the village through the gate at the top", place.goal()]
		"greens":
			if keeper and keeper.fighting(): return ["Calm Garredoma", place.goal()]
			return ["Touch the Seed", place.goal()] if quiet else ["Follow the path through the glass bells to the Seed", place.goal()]
		"night": return ["Go home, to your father", here.father]
	return ["Leave the village", place.goal()]
func marks() -> Array:
	var l := []
	for who in here: l.append(["person", here[who], WHO[who]])
	if key == "greens": l.append(["on", place.start(), Places.FIRST.home.name])
	return l

func bars(hud) -> void:
	if keeper and keeper.fighting():
		hud.say(Vector2(hud.size.x * 0.5, 42), "Garredoma, who broods on the Seed", 24, hud.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		hud.bar(Rect2(hud.size.x * 0.5 - 260, 54, 520, 16), keeper.hp / keeper.kind.hp, Color("ffd45a") if keeper.open() else Color("e8543c"))
	var g := goal()
	hud.say(Vector2(hud.size.x - 34, 48), g[0], 22, hud.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	hud.say(Vector2(hud.size.x - 34, 76), "%d m" % roundi(game.hero.position.distance_to(g[1])), 22, Color("ffd45a"), HORIZONTAL_ALIGNMENT_RIGHT)

func tip() -> String:
	var near := ""
	for w in places.values().map(func(o): return o[0]):
		if w.out or w.position.distance_to(game.hero.position) > 10.0: continue
		if w.napping(): near = "It's asleep. Sneak (C) past it, or up to it for a sneak attack."
		elif game.after_you(w): return "Left click swings, Space rolls out of the way. E: Atrilebre's special." if beaten < 2 else game.TIPS.get(w.species, "")
		elif w.state == "down": near = "When a monster lies beaten, go up to it and throw your line (F)."
	if keeper and keeper.fighting(): near = "After its last peck the beak is stuck in the ground. Strike its head!"
	return near

func room() -> float: return 5.0 if keeper and keeper.fighting() else 0.0

func card(hud) -> void: hud._card("You were knocked out", [town(), "", "Every attack is drawn on the ground first: roll through it.", "You keep everything you found."], "R: get up again      B: back to the title")

func filming() -> bool: return film_ != ""
## During a scene only what is said stands on the screen, between two dark bars.
func title(hud) -> void:
	for y in [0.0, hud.size.y - 74.0]: hud.draw_rect(Rect2(0, y, hud.size.x, 74), Color("120d18"))
	if game.speech.get("time", 0.0) > 0.0: hud._speech(180.0)
	if film_ == "verdict": hud.say(Vector2(hud.size.x - 40, hud.size.y - 28), "F  go on", 20, Color("ffd45a"), HORIZONTAL_ALIGNMENT_RIGHT)

func film(cam: Camera3D, jolt: Vector3) -> void:
	var from := Vector3.ZERO
	var to := Vector3.ZERO
	var wide := 50.0
	if film_ == "touch":
		if t < 7.0:
			from = Vector3(-3.4 + 0.10 * t, 1.5, -73.6 + 0.10 * t)
			to = Vector3(-6.0, lerpf(4.6, 2.4, smoothstep(0.5, 4.5, t)), -82.0)
			wide = 62.0
		else:
			from = Vector3(-15 + 0.3 * t, 2.2, 75.0)
			to = Vector3(-32, 8.0, 58)
			wide = 70.0
	elif film_ == "back":
		if t < 4.6:
			from = Vector3(0.5 + 0.35 * t, -2.0, 74)
			to = Vector3(-6, -22, 10)
			wide = 74.0
		else:
			from = Vector3(-9 + 0.3 * (t - 4.6), -13.0, -47)
			to = Vector3(1.5, -11.0, -66)
			wide = 72.0
	else:
		var who: String = VERDICT[line][0]
		from = {"Father": Vector3(1.35, 1.72, 97.0), "You": Vector3(-1.3, 1.70, 92.2), "The water carrier": Vector3(-1.2, 1.55, 94.3), "The potter": Vector3(1.4, 1.55, 94.4)}[who]
		to = {"Father": Vector3(-0.05, 1.42, 92), "You": Vector3(0.35, 1.25, 95.6), "The water carrier": Vector3(-3.8, 1.30, 91), "The potter": Vector3(3.9, 1.30, 91.2)}[who]
		wide = 40.0
		if line in [0, 7]:               # everybody
			from = Vector3(2.0, 2.3, 101.6)
			to = Vector3(-0.2, 1.25, 92)
			wide = 46.0
	cam.fov = wide
	cam.far = 700.0
	cam.position = from + AT
	cam.look_at(to + AT + jolt * 0.2)

func leave() -> void:
	if keeper:
		_remove(keeper.head)
		_remove(keeper)
	game.world.place.leave()
	super()

# ---- what is remembered ----
func keep() -> Dictionary: return Journey.kept("")
static func kept() -> Dictionary: return {"chapter": chapter, "bell": bell, "opened": opened, "quiet": quiet}
## A new game has nothing yet and begins here. A game from before there was an opening has it behind it.
static func load_from(d: Dictionary) -> void:
	chapter = d.get("chapter", "home")
	bell = int(d.get("bell", -1))
	quiet = d.get("quiet", false)
	opened = d.get("opened", []).map(func(i): return int(i))
	back = false
