extends SceneTree
## A scripted player that plays the whole game, without a screen and faster than real time. Run from the repository root:
##   godot --headless --path godot --script action/check/play.gd -- [ending=calmed|caught|beaten] [skill=0..1] [seed=1] [runs=1] [from=start|gate|tram|sea|hill|town|city] [rail=kindled|beaten] [sea=freed|beaten] [style=fight|run]
## skill is how often it dodges. style=run sprints past everything to the gate, which should not work. It prints one line for each run. STUCK means it got no further for 4 minutes of game time.

const LEGS := [["hunt", "lunaleia", Vector3(4.5, 0, 10)], ["go", Vector3(0.5, 0, 8)], ["hunt", "sodger", Vector3(2, 0, 3.2)], ["go", Vector3(0.4, 0, -2.5)],
	["go", Vector3(-12, 0, -2.7)], ["go", Vector3(-20, 0, -4.2)], ["go", Vector3(-26, 0, -7)], ["use", "Open the chest", Vector3(-32, 0, -13.6)], ["go", Vector3(-26, 0, -7)], ["go", Vector3(-19, 0, -4)], ["go", Vector3(-13, 0, -2.7)],
	["go", Vector3(-0.6, 0, -4.5)], ["go", Vector3(12, 0, -5.6)], ["go", Vector3(19, 0, -7)], ["go", Vector3(26, 0, -11)], ["use", "Open the chest", Vector3(32.2, 0, -19.6)], ["go", Vector3(26, 0, -12)], ["go", Vector3(18, 0, -6.6)], ["go", Vector3(12, 0, -5.6)],
	["go", Vector3(0, 0, -5.6)], ["go", Vector3(-0.5, 0, -12)], ["go", Vector3(0.5, 0, -26)], ["use", "Rest at the camp", Vector3(3, 0, -31)], ["hunt", "cobblekit", Vector3(3.6, 0, -40.6)],
	["use", "Accept the duel", Vector3(1.1, 0, -60.4)], ["passed"], ["go", Vector3(0, 0, -61)], ["go", Vector3(0, 0, -66)], ["go", Vector3(-2.5, 0, -77)],
	["use", "Talk to Olla", Vector3(-6, 0, -78.4)], ["use", "Rest at the inn", Vector3(-6, 0, -78.4)], ["go", Vector3(3, 0, -80)], ["use", "Talk to Tamsin", Vector3(5.9, 0, -79.6)],
	["go", Vector3(0, 0, -86)], ["go", Vector3(1, 0, -97)], ["use", "Talk to Wenna", Vector3(3, 0, -101)], ["listen"], ["go", Vector3(0, 0, -103)], ["go", Vector3(0, 0, -108)], ["guardian"], ["wait"],
	["go", Vector3(0, 0, -108)], ["go", Vector3(0, 0, -103)], ["go", Vector3(1.5, 0, -99)], ["use", "Talk to Wenna", Vector3(3, 0, -101)], ["listen"], ["go", Vector3(0, 0, -103)], ["go", Vector3(0, 0, -108)],
	["shore"], ["go", Vector3(6.6, 0, -122)], ["go", Vector3(7.2, 0, -132)], ["go", Vector3(11.5, 0, -138)], ["go", Vector3(11.5, 0, -150)], ["go", Vector3(11.5, 0, -152)], ["go", Vector3(10.5, 0, -180)], ["go", Vector3(13.5, 0, -198)], ["go", Vector3(8.5, 0, -216)], ["go", Vector3(1.5, 0, -228)], ["use", "Rest at the camp", Vector3(-2.6, 0, -230.4)], ["go", Vector3(-0.9, 0, -239.6)], ["go", Vector3(11.9, 0, -252.4)], ["go", Vector3(16.5, 0, -262)], ["go", Vector3(12.5, 0, -274)], ["go", Vector3(16.9, 0, -288)], ["go", Vector3(10.5, 0, -302)], ["go", Vector3(8.5, 0, -320)], ["use", "Talk to Rook", Vector3(12.6, 0, -328.4)], ["listen"], ["use", "Rest at the camp", Vector3(4, 0, -325.6)], ["go", Vector3(8.5, 0, -340)], ["go", Vector3(8.5, 0, -356)], ["go", Vector3(8.5, 0, -370)],
	["use", "Rest at the camp", Vector3(-0.2, 0, -380.2)], ["go", Vector3(10.6, 0, -382.5)], ["go", Vector3(11.8, 0, -398)]]
const FREE := [["sneak", Vector3(9, 0, -404.6)], ["sneak", Vector3(6.6, 0, -405.4)], ["sneak", Vector3(4.2, 0, -412.6)], ["use", "Break the chain", Vector3(3.6, 0, -414)], ["sneak", Vector3(6.6, 0, -405.4)], ["sneak", Vector3(17.6, 0, -405.4)], ["sneak", Vector3(29.4, 0, -413.6)], ["use", "Break the chain", Vector3(30.6, 0, -414)],
	["go", Vector3(17.6, 0, -405.4)], ["go", Vector3(11.8, 0, -403.6)]]
const FIGHT := [["crab", Vector3(12, 0, -403.4)]]
const BACK := [["go", Vector3(11.8, 0, -398)], ["go", Vector3(10.6, 0, -382.5)], ["go", Vector3(8.5, 0, -370)], ["go", Vector3(8.5, 0, -356)], ["go", Vector3(8.5, 0, -340)], ["use", "Talk to Rook", Vector3(12.6, 0, -328.4)], ["listen"], ["wait_"], ["top"]]

## Only the way up, from the soldiers' camp to the tunnel, in the coordinates of its layout.
const UP := [Vector2(1, 28), Vector2(2, 10), Vector2(8, -6), Vector2(1, -17), Vector2(-7, -27), Vector2(5, -38), Vector2(14, -48), Vector2(4, -60), Vector2(-4, -71), Vector2(5, -83), Vector2(8, -96), Vector2(6, -110), Vector2(4, -121), Vector2(1, -129)]

## The mountain town, in the coordinates of its layout: x, height, z. From the platform to the coal, up to the engine and back to the notice.
const TOWN := [["use", "Read the notice", [28.6, 0, 9.2]], ["listen"], ["go", [6, 0, 9.6]], ["go", [-15, 0, 7.2]], ["go", [-17.2, 0, 5.4]], ["go", [-16.4, 0, 3.5]], ["go", [-1, 7, 3.5]], ["go", [0, 7, -2.6]], ["go", [1, 7, -9.6]], ["go", [14, 7, -9.6]], ["go", [28, 7, -9.4]], ["go", [36, 7, -11.6]],
	["use", "Take a load of coal", [39.4, 7, -13.4]], ["go", [28, 7, -9.4]], ["go", [1, 7, -9.6]], ["go", [-20, 7, -9.6]], ["go", [-34, 5, -9.6]], ["go", [-47.4, 7, -9.6]], ["use", "Take a load of coal", [-54.6, 7, -9.0]], ["go", [-47.8, 7, -9.6]], ["go", [-34, 5, -9.6]], ["go", [-20, 7, -9.6]], ["go", [1, 7, -9.6]], ["go", [14, 7, -9.6]],
	["go", [27.4, 7, -13.0]], ["go", [27.2, 7, -18.2]], ["go", [9.4, 15, -18.2]], ["go", [9.0, 15, -23.4]], ["go", [-4, 15, -28]], ["go", [-13, 15, -28.4]], ["use", "Take a load of coal", [-18.6, 15, -25.0]], ["go", [-13, 15, -28.4]], ["go", [-4.6, 15, -28.4]], ["use", "Rest at the camp", [-1.0, 15, -33.4]], ["go", [1.0, 15, -35.6]], ["go", [0, 16, -37.6]], ["go", [0, 24, -53]]]
const KINDLE := [["sneak", [2.4, 25, -57.4]], ["stoke"], ["go", [2, 25, -56]], ["go", [22, 25, -52.4]], ["go", [34, 25, -58]], ["use", "Take the cable car", [37.0, 25, -60.0]], ["go", [33, 0, 9.8]]]
const DUEL := [["stoker"], ["go", [2, 25, -56]], ["go", [0, 24, -53]], ["go", [0, 16, -37.6]], ["go", [1.0, 15, -35.6]], ["go", [3, 15, -30]], ["go", [9.0, 15, -23.4]], ["go", [9.4, 15, -18.2]], ["go", [27.2, 7, -18.2]], ["go", [27.4, 7, -13.0]], ["go", [14, 7, -9.6]], ["go", [1, 7, -9.6]], ["go", [0, 7, -2.6]], ["go", [-1, 7, 3.5]], ["go", [-16.4, 0, 3.5]], ["go", [-17.2, 0, 5.4]], ["go", [-15, 0, 7.2]], ["go", [6, 0, 9.6]]]

## The soldiers' city, in the coordinates of its layout: from the tram through the gate to the hall.
const CITY := [["go", [0, 0, 58]], ["go", [0, 0, 48]], ["go", [4.6, 0, 40]], ["go", [5, 0, 30]], ["go", [0, 0, 14]], ["go", [0, 0, 5]], ["use", "Rest at the camp", [-13.4, 0, 8.6]], ["go", [0, 0, 4]], ["go", [0, 0, -14]], ["go", [0, 0, -30]], ["go", [-9, 0, -40]], ["go", [-14, 0, -54]], ["go", [-8, 0, -68]],
	["use", "Talk to the Stationmaster", [0, 0, -74]], ["listen"], ["use", "Fight the Stationmaster", [0, 0, -74]], ["wait_", 1], ["listen"], ["wait_", 2]]
func _city() -> Array: return CITY.map(func(l): return l.map(func(x): return Vector3(x[0], x[1], x[2]) + load("res://action/capital.gd").AT if x is Array else x))

func _town() -> Array:
	return (TOWN + (KINDLE if options.rail == "kindled" else DUEL) + [["use", "Read the notice", [28.6, 0, 9.2]], ["listen"]]).map(func(l): return l.map(func(x): return Vector3(x[0], x[1], x[2]) + load("res://action/railway.gd").AT if x is Array else x))

static func _up(p: Vector2) -> Array: return ["go", Vector3(116.5 - p.y, 0, p.x - 382.0)]

var options := {"ending": "calmed", "skill": "0.65", "seed": "1", "runs": "1", "from": "start", "style": "fight", "sea": "", "rail": ""}
var legs := []
var leg := 0
var stuck := 0
var turning := 0
var way := Vector3.ZERO
var was := Vector3.INF
var seen := {}          # attacks it has decided about: dodge or not

func _init() -> void: _main()

func _main() -> void:
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	if options.sea == "": options.sea = "freed" if options.ending == "calmed" else "beaten"
	legs = LEGS + (FREE if options.sea == "freed" else FIGHT) + BACK
	if options.rail == "": options.rail = "kindled" if options.ending == "calmed" else "beaten"
	var climb: Array = legs.slice(0, legs.find(["shore"]) + 1) + UP.slice(0, 6).map(_up) + [["use", "Rest at the camp", Vector3(156.6, 8.8, -373.0)]] + UP.slice(6).map(_up) + [["top"]]
	if options.from == "hill": legs = climb
	if options.from == "town": legs = _town() + [["top"]]
	if options.from == "city": legs = [["use", "Ride the tram to the soldiers' city", load("res://action/railway.gd").TRAM]] + _city()
	if options.from == "tram":              # the side quest at the station behind the spring
		var s := load("res://action/station.gd")
		legs = [["go", Vector3(6.6, 0, -122)], ["go", Vector3(7.2, 0, -132)], ["go", Vector3(3, 0, -135)], ["use", "Read the note on the tram", s.DOOR], ["listen"], ["use", "Ring the tram's bell", s.DOOR], ["tram"], ["use", "Ride the tram to the bridge", s.DOOR], ["use", "Search the last tram", s.LAST], ["listen"], ["top"]]
	for i in int(options.runs): await _run(int(options.seed) + i)
	quit()

func _run(number: int) -> void:
	seed(number)
	leg = 0
	stuck = 0
	turning = 0
	seen.clear()
	var g = load("res://action/action.tscn").instantiate()
	g.file = ""                     # never touch a real save
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = _intent
	g.begin(true)
	if options.from in ["gate", "sea", "hill", "tram"]:
		for s in ["lunaleia", "cobblekit"]: g.partner.join(s, 80.0)
		g.partner.xp["atrilebre"] = 250.0
		g.give("plates")
		g.give("axe")
		g.duel = "won"
		g._let_in()
		g.hero.position = Vector3(0, 0, -58)
		while options.from != "tram" and legs[leg][0] != "passed": leg += 1
	if options.from in ["town", "city"]:
		for s in ["parcoil", "candelhart"]: g.partner.join(s, 600.0)
		for s in ["atrilebre", "lunaleia", "cobblekit"]: g.partner.xp[s] = 700.0
		g.quest.passed = true
		g.quest.step = "thanked"
		g.quest.ending = "calmed"
		g.quest.sea = "done"
		g.quest.sea_ending = options.sea
		g.guardian.calm_down()
		g.moves.start("guard")
		g.hero.most = 5
		g.hero.flasks = 5
		for f in ["knot", "laces", "glass"]: g.hero.finds.append(f)
		g.give("diver")
		g.hero.position = g.world.railway.START
		if options.from == "city":
			g.quest.rail = "done"
			g.quest.rail_ending = options.rail
			if options.rail == "kindled": g.stoker.give_back()
			else: g.stoker.out = true
			for s in g.partner.xp: g.partner.xp[s] = 1000.0
			g.hero.position = g.world.railway.TRAM + Vector3(-3, 0, 0)
	if options.from in ["sea", "hill", "tram"]:
		for s in ["parcoil", "candelhart"]: g.partner.join(s, 250.0)
		g.partner.xp["atrilebre"] = 420.0
		g.quest.step = "thanked"
		g.quest.ending = "calmed"
		g.guardian.calm_down()
		g.hero.most = 4
		g.hero.flasks = 4
		g.hero.position = Vector3(0, 0, -106)
		while options.from != "tram" and legs[leg][0] != "shore": leg += 1
		if options.from == "hill": g.hero.position = Vector3(86, 0, -381)
	var steps := 0
	var since := [leg, 0.0]
	while (not g.over or g.falling) and not g.won and steps < 60 * 1200 and not (options.style == "run" and g.quest.passed):
		g.step(1 / 60.0)
		steps += 1
		if since[0] != leg: since = [leg, g.stats.time]
		elif g.stats.time - since[1] > 240.0: break
	print("seed %d: %s after %d s, %d health and %d flasks left, %d damage taken, duel %s, ending %s %s, %d knocked out, level %d, team %s, at %s" % [number, "WON" if g.won or g.duel == "won" and options.style == "run" else ("LOST" if g.over and not g.won else "STUCK"),
		g.stats.time, g.hero.hp, g.hero.flasks, g.stats.hurt, g.duel, g.quest.ending, g.quest.sea_ending + " " + g.quest.rail_ending, g.stats.beaten, g.partner.level(), g.partner.team, g.hero.position.round()])
	g.queue_free()
	await process_frame

func _tap(g) -> bool: return int(g.clock * 60) % 30 == 0

func _intent(g) -> Dictionary:
	if options.style == "run" and g.duel != "on": return _run_past(g)
	if g.in_fight() or g.hero.in_reach() and not (options.ending == "beaten" and g.hero.in_reach() == g.guardian): return _fight(g)
	var i: Dictionary = g._idle()
	if leg >= legs.size(): return i
	var l: Array = legs[leg]
	var hero = g.hero
	var next := false
	match l[0]:
		"go":
			i.move = _steer(g, l[1])
			next = Vector2(hero.position.x, hero.position.z).distance_to(Vector2(l[1].x, l[1].z)) < 1.3
		"shore": next = true
		"tram": next = g.side.station.step == "won"
		"top": g.won = true             # as far as this run goes
		"wait_": next = g.quest.city_ending != "" and l[1] == 1 if options.from == "city" else g.quest.sea == "done"
		"sneak":
			i.crouch = not hero.crouched and hero.state == "move" and int(g.clock * 60) % 20 == 0
			i.move = _steer(g, l[1])
			next = hero.position.distance_to(l[1]) < 1.0 or g.quest.sea_ending == "beaten" and l in FREE
		"crab":
			if hero.crouched: i.crouch = int(g.clock * 60) % 20 == 0
			elif hero.position.distance_to(l[1]) > 1.0: i.move = _steer(g, l[1])
			next = g.quest.sea_ending != ""
		"stoke":
			next = g.quest.rail_ending != ""
			if g.quest.stoking > 0.0 or next: pass
			elif g.partner.kind.type != "Ember": i.swap = g.partner.team.find("atrilebre")
			elif g.usable().begins_with("Light the engine"): i.use = _tap(g)
			else:
				i.crouch = not hero.crouched and hero.state == "move" and int(g.clock * 60) % 20 == 0
				i.move = _steer(g, g.world.railway.TURNTABLE + g.world.railway.AT)
		"stoker":
			next = g.quest.rail_ending != ""
			if hero.crouched: i.crouch = int(g.clock * 60) % 20 == 0
			elif not next: i.move = _steer(g, g.stoker.position)
		"hunt":
			var prey = g.wilds.filter(func(w): return w != g.rival and w.species == l[1] and not w.trainer and w.alive() and w.position.distance_to(l[2]) < 14.0)
			next = prey.is_empty() or g.partner.has(l[1])
			if not next: i.move = _steer(g, prey[0].position)
		"use":
			var offer: String = g.usable()
			if l[1] == "Break the chain" and g.quest.sea_ending == "beaten":      # it came to a fight after all
				leg += 1
				return i
			if offer != "" and hero.state == "move" and hero.position.distance_to(l[2]) < 3.0:
				i.use = _tap(g)
				next = i.use and offer == l[1]
			else: i.move = _steer(g, l[2])
		"listen":
			i.use = g.more_to_say() and _tap(g)
			next = not g.more_to_say()
		"passed": next = g.quest.passed and g.duel != "on"
		"wait": next = g.quest.step == "ended"
		"guardian":
			next = g.quest.step != "asked"
			if next: pass
			elif options.ending == "calmed": _calm(g, i)
			else:
				i.move = _steer(g, g.guardian.position)
				i.attack = hero.position.distance_to(g.guardian.position) < 3.4
	if next: leg += 1
	return i

## Straight along the path to Rook. It rolls when it is out of breath and never fights back.
func _run_past(g) -> Dictionary:
	var i: Dictionary = g._idle()
	var z: float = g.hero.position.z - 4.0
	var goal := Vector3(g.world.path_x(z), 0, z) if z > -56.0 else Vector3(1.1, 0, -58.4)
	i.move = _steer(g, goal)
	i.sprint = true
	i.dodge = g.in_fight() and g.hero.stamina < 30.0 and g.hero.stamina > 14.0
	i.use = g.usable() in ["Talk to Rook", "Go on", "Accept the duel"] and _tap(g)
	return i

func _calm(g, i: Dictionary) -> void:
	if not g.hero.crouched and g.hero.state == "move": i.crouch = int(g.clock * 60) % 20 == 0
	if not g.partner.team.any(func(m): return g.Dex.MONSTERS[m].type == "Tide"):      # every throw at the Lunaleias failed; a player rests, and they are back in the meadow
		print("no Tide monster caught on the way: it gets a Lunaleia")
		if g.partner.team.size() >= g.Dex.TEAM: g.partner.team.pop_back()
		g.partner.join("lunaleia", 80.0)
	if g.partner.kind.type != "Tide":
		for k in g.partner.team.size(): if g.Dex.MONSTERS[g.partner.team[k]].type == "Tide": i.swap = k
	if g.guardian.filling > 0.0: return
	if g.usable() != "": i.use = _tap(g)
	else: i.move = _steer(g, g.guardian.position)

## Walks towards a place, around what is in the way.
func _steer(g, place: Vector3) -> Vector3:
	var h: Vector3 = g.hero.position
	var d := place - h
	d.y = 0.0
	d = d.normalized() if d.length() > 0.1 else Vector3.ZERO
	if turning > 0:
		turning -= 1
		return way
	if h.distance_to(was) < 0.25: stuck += 1
	else:
		was = h
		stuck = 0
	if stuck > 40:
		stuck = 0
		turning = randi_range(20, 110)
		way = d.rotated(Vector3.UP, randf_range(-2.2, 2.2))
		return way
	for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
		var e := d.rotated(Vector3.UP, a)
		var knee := h + Vector3(0, 0.25, 0)
		if g.world.clear(knee, knee + e * 1.5, 0.38) >= 1.0: return e
	return d

func _dodge(g) -> Vector3:
	if g.master.on and g.master.state == "act" and g.master.move in ["dial", "hours"]:
		var m = g.master
		var id := "master" + str(int((g.clock - m.timer) * 4))
		if not seen.has(id): seen[id] = randf() < float(options.skill)
		if seen[id]:
			var d: Vector3 = g.hero.position - m.position
			d.y = 0
			if m.move == "hours":
				if m.spots.any(func(p): return p.distance_to(g.hero.position) < 1.5):
					seen[id] = false
					return d.normalized().rotated(Vector3.UP, 1.4)
			else: for k in 2 if m._angry() else 1:
				var gap := wrapf(m.hand.rotation.y + PI * k - atan2(d.x, d.z), -PI, PI)      # it turns towards smaller angles
				if gap > 0.0 and gap * d.length() < 0.9 and d.length() < m.DIAL: return d.normalized().rotated(Vector3.UP, PI / 2)
	if g.crab.fighting():
		var c = g.crab
		var id := "crab" + str(int((g.clock - c.timer) * 4))
		if not seen.has(id): seen[id] = randf() < float(options.skill)
		if seen[id]:
			var near: bool = c.move == "claw" and c.state == "wind" and c.timer > 0.85 and c.aim.distance_to(g.hero.position) < 2.4
			if c.move == "surge" and c.state == "act": near = absf((g.hero.position.x - c.from.x) * -c.side - 17.0 * c.timer / 1.2) < 2.6
			if near:
				seen[id] = false
				return Vector3(c.side, 0, 0) if c.move == "surge" else Vector3(1.0 if g.hero.position.x < 12.0 else -1.0, 0, 0)
	for w in g.wilds:
		if w.alive() and w.state == "act" and w.move == "parcel" and w.timer > 0.5 and w.aim.distance_to(g.hero.position) < 1.8:      # out of the circle before it lands
			var id := str(w.get_instance_id()) + "p" + str(int((g.clock - w.timer) * 4))
			if not seen.has(id): seen[id] = randf() < float(options.skill)
			if seen[id]:
				seen[id] = false
				return (g.hero.position - w.aim + Vector3(0.01, 0, 0)).normalized()
		if not w.alive() or w.state != "wind" or w == g.crab or w.move in ["parcel", "brew", "mist", "coal"] or w.position.distance_to(g.hero.position) > 9.5: continue
		var id := str(w.get_instance_id()) + str(int((g.clock - w.timer) * 4))
		if not seen.has(id): seen[id] = randf() < float(options.skill)
		if seen[id] and w.timer > {"swing": 0.38, "leap": 0.72, "thorns": 0.85, "stomp": 0.88, "roll": 0.95, "sweep": 0.68, "coals": 0.68, "charge": 0.70, "lunge": 0.80, "tub": 0.72, "wave": 0.98, "claws": 0.78, "breath": 0.95, "cleave": 0.68, "thrust": 0.72, "dial": 9.0, "hours": 9.0, "rewind": 9.0}.get(w.move, 0.55):
			seen[id] = false
			return (g.hero.position - w.position).normalized().rotated(Vector3.UP, 1.4)
	return Vector3.ZERO

func _fight(g) -> Dictionary:
	var i: Dictionary = g._idle()
	var hero = g.hero
	var away := _dodge(g)
	if away != Vector3.ZERO and hero.stamina > 30.0:
		i.move = away
		i.dodge = true
		return i
	var weak = hero.in_reach()
	if weak and not (weak == g.guardian and options.ending == "beaten"):
		i.use = hero.state == "move" and _tap(g)
		return i
	var target = null
	var best := 99.0
	for w in g.wilds:
		var d: float = w.position.distance_to(hero.position)
		if g.after_you(w) and d < best and not (w != g.rival and w.trainer and g.rival.alive()):
			best = d
			target = w
	if target == null: return i
	i.heal = hero.hp < 45.0 and hero.flasks > 0 and hero.state == "move" and not g.wilds.any(func(w): return w.alive() and w.state in ["wind", "act"] and w.get("foe") == null and w.position.distance_to(hero.position) < 7.0)
	i.partner = true
	i.finish = g.hero.to_finish() != null and g.hero.to_finish().get("broken") == true      # it keeps its aura for a broken guard, or for aura mode
	i.aura = g.aura.ready() and not i.finish and target.hp > target.kind.hp * 0.6
	for f in g.fires:
		if not f.slick and f.p.distance_to(hero.position) < f.size + 0.3:      # out of the flames
			i.move = (hero.position - f.p + Vector3(0.01, 0, 0)).normalized()
			return i
	if best > (5.0 if target == g.crab else maxf(2.0, target.radius + 1.6)): i.move = _steer(g, target.position)
	elif target == g.master and target.move == "rewind" and target.state == "wind" or target.species in ["parcoil", "guard"] and not target.state in ["stunned", "act", "tired"] and hero.weapon != "maul":      # a shell or a sign needs a heavy swing
		i.heavy = hero.state == "move"
		i.heavy_held = hero.charge < 1.0 or hero.state != "charge"
	else: i.attack = randf() < 0.12
	return i
