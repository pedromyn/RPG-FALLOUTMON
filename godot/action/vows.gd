extends Node3D
## The two stories beside the journey that open an ending each, and what they leave behind.
## "The three seeds" (Make something new): one of each faction waits at a fire and asks something of you, and then to bury somebody whom their faction does not mourn (graves.gd). With all that done you plant their seeds before the Source.
## "The fires" (Destroy everything): in five ways there is a hole in the air. What speaks out of it wants you to put out the fire of that way (silence.gd). It takes the leaders of all three factions as well: whoever beats one calls beat(). Then you call the end before the Source.
## The one shuts the other out: a faction does not help you once you have beaten its leader.

const Person := preload("res://showcase/person.gd")
const Garrison := preload("res://action/garrison.gd")
const Looks := preload("res://showcase/looks.gd")
const Wild := preload("res://action/wild.gd")
const TINT := {"ascendants": Color("ff5a4a"), "restorers": Color("7fd0ff"), "concord": Color("ffd45a")}
const FIGHTS := 6            # with the Ascendants' seed, without a rest
const PARTS := 3             # that the Restorers miss
const FLAME := 3             # blows the Concord's light can take
const GOAL := "cairo"        # where the Concord's light is to go
const BED := Vector3(0, 0, -116)      # in the impossible city, where the seeds are planted: before the square on which Vigilia lies
const FOLK := {
	"ascendants": {"who": "asc_seer", "name": "Seer of the Ascendants", "at": "istanbul",
		"ask": ["You carry the Seed. Don't hide it, all four of my eyes see it.", "Our leader asks who is the strongest. I ask what strength is for. It cannot only be for the next fight.", "There are three small seeds in your big one. Give me one, and I'll show it to those of us who are tired of winning.", "But it must know what it will hold up. Carry it through six fights, and do not rest in between."],
		"wait": ["Six fights without a rest. It drinks from what holds you up."],
		"thank": ["It has put out a root. In the middle of a fight. Look at that.", "I'll bring it to the impossible city, and some of us with it. If you raise your hand against our champion, we stay at home."]},
	"restorers": {"who": "res_engineer", "name": "Engineer of the Restorers", "at": "kyoto",
		"ask": ["Stop. Is that the Seed? I've drawn the old world a thousand times. Each time the drawing is a little emptier.", "I don't want to build it again. Don't tell my general. I want to build something nobody has a plan for.", "One of the small seeds could grow along a frame. I've lost three parts of it in this town. They shine a little.", "Bring them to me, will you?"],
		"wait": ["Three parts, here in Kyoto. They shine a little."],
		"thank": ["It fits. It has never fitted before, because there was never anything in it.", "I'll carry it to the impossible city myself. But if you beat our general, nobody will open the gate for me."]},
	"concord": {"who": "con_common", "name": "Mage of the Concord", "at": "hongkong",
		"ask": ["We keep a light in the academy. They say it is holy. I say it is small, and it is afraid of the dark.", "The third seed needs a light that somebody has looked after. Not a holy one.", "Take it to the fire of Cairo. Each blow you take makes it smaller. If it goes out, light it again at any fire.", "I'll go ahead and wait for you there, in my thoughts. It's a long way for my feet."],
		"wait": ["To the fire of Cairo. If it goes out, light it again at any fire."],
		"thank": []}}

var game
var asked := {}              # faction: "asked" or "done"
var fights := 0              # won in a row with the Ascendants' seed
var parts: Array = []        # which of the Restorers' parts you have
var flame := 0               # what is left of the Concord's light, 0: gone out
var planted := false
var beaten: Array = []       # the factions whose leader you have beaten
var graves := preload("res://action/graves.gd").new()
var quiet := preload("res://action/silence.gd").new()
var dark: Array:             # ways whose fire you have put out
	get: return quiet.dark

var place = null             # the journey you are in
var folk := {}               # faction: its person, where they stand
var bits := {}               # which part: the node
var spark: Node3D = null
var solids: Array = []
var stuff := Node3D.new()    # all that stands in this place because of the two stories
var said := {}               # who speaks to you here, and where you stood
var next := Callable()       # what happens once they have finished
var crowd: Array = []        # those who have come to fight you
var middle_of := Vector3.ZERO      # where they came
var over := Callable()       # what happens when all of them are beaten
var gone: Array = []         # those you have beaten here
var look := 0.0

func _ready() -> void:
	name = "Vows"
	add_child(stuff)
	for n in [graves, quiet]:
		n.vows = self
		n.game = game
		add_child(n)

# ---- what others ask ----
func helped() -> bool: return FOLK.keys().all(func(f): return asked.get(f) == "done")
func making() -> bool: return planted and beaten.is_empty()
func ruin() -> bool: return quiet.ready_to_call() and quiet.called

## The leader of a faction is beaten: "ascendants", "restorers" or "concord". court.gd calls this, and takes the trust away.
func beat(who: String) -> void:
	if who in beaten or not FOLK.has(who): return
	beaten.append(who)
	if asked.has(who) or planted: game.tell("%s: no help from them any more. Their seed withers." % game.tree.SIDES[who], 7.0)
	if folk.has(who): _away(who)
	game.save()

## The small lines on the right.
func lines() -> Array:
	if not game.abroad: return []
	var l := []
	if beaten.is_empty() and not asked.is_empty() and not planted:
		if asked.get("ascendants") == "asked": l.append("Fights with the seed: %d of %d" % [fights, FIGHTS] if fights < FIGHTS else "The seed has a root: back to Istanbul")
		if asked.get("restorers") == "asked": l.append("Parts of the frame: %d of %d" % [parts.size(), PARTS] if parts.size() < PARTS else "The parts: to the engineer in Kyoto")
		if asked.get("concord") == "asked": l.append("The small light, to Cairo: %d of %d" % [flame, FLAME] if flame > 0 else "The small light is out. Light it at a fire")
		l.append_array(graves.lines())
		if helped() and graves.all(): l.append("Plant the three seeds before the Source")
		else: l.append("Seeds taken care of: %d of %d" % [asked.values().count("done"), FOLK.size()])
	l.append_array(quiet.lines())
	if not beaten.is_empty() and not quiet.ready_to_call(): l.append("Leaders beaten: %d of %d" % [beaten.size(), FOLK.size()])
	return l

# ---- what happens to you ----
func won(w) -> void:
	if asked.get("ascendants") != "asked" or w.get("trainer") != null or not beaten.is_empty() or fights >= FIGHTS: return
	fights += 1
	if fights == FIGHTS: game.tell("The seed has put out a root. The seer in Istanbul will want to see it.", 6.0)
func rested() -> void:
	if asked.get("ascendants") == "asked" and fights > 0 and fights < FIGHTS:
		fights = 0
		game.tell("You rested, and the seed sleeps too. Six fights, from the start.", 5.0)
	if asked.get("concord") == "asked": flame = FLAME
func struck() -> void:
	if asked.get("concord") != "asked" or flame <= 0: return
	flame -= 1
	if flame == 0: game.tell("The small light has gone out. Light it again at any fire.", 5.0)

# ---- in the places ----
## You come into a place of the journey.
func enter(j) -> void:
	place = j
	for f in Garrison.FACTION: if f in game.Giants.journey.led and not Garrison.FACTION[f] in beaten: beaten.append(Garrison.FACTION[f])      # from a save older than the vows
	for f in FOLK: if FOLK[f].at == j.key and not f in beaten and not (helped() and graves.all()): _stand(f, by_fire(FOLK[f].who.length()), j.fire)
	if j.key == FOLK.restorers.at and asked.get("restorers") == "asked": _scatter()
	if j.key == "temple" and beaten.is_empty():
		if planted: _bed()
		elif helped() and graves.all(): _gather()
	if beaten.is_empty(): graves.enter()
	quiet.enter()
	if asked.get("concord") == "asked" and spark == null: _light()

func leave() -> void:
	for n in stuff.get_children():
		stuff.remove_child(n)
		n.queue_free()
	for w in crowd + gone: if is_instance_valid(w): place._remove(w)
	crowd.clear()
	gone.clear()
	next = Callable()
	over = Callable()
	said = {}
	graves.leave()
	quiet.leave()
	for s in solids: game.world.solids.erase(s)
	solids.clear()
	folk.clear()
	bits.clear()
	spark = null
	place = null

## Room for somebody beside the fire.
func by_fire(k: int) -> Vector3:
	var best: Vector3 = place.fire + Vector3(2.4, 0, 0)
	var least := INF
	for i in 12:
		var p: Vector3 = place.fire + Vector3(2.5, 0, 0).rotated(Vector3.UP, (i + k) * TAU / 12.0)
		var q: Vector3 = game.world.settle(p, 0.4)[0]
		if p.distance_to(q) < least - 0.05:
			least = p.distance_to(q)
			best = q
	return best

## Somewhere open beside the way through this place: part 0 is where you come in, 1 where it goes on.
func by_way(part: float, seed_: int) -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	return place._beside(place.way[int((place.way.size() - 1) * part)], rng, 1.8, 6.0)

func _stand(f: String, p: Vector3, to: Vector3) -> void:
	var one := Person.new()
	one.who = FOLK[f].who
	stuff.add_child(one)
	one.position = p
	one.rotation.y = atan2(to.x - p.x, to.z - p.z)
	one.play("Idle", 0.0)
	folk[f] = one
	block(p)
	var l: MeshInstance3D = place.lamp(stuff, p, TINT[f])
	l.name = "Lamp_" + f
func block(p: Vector3) -> void:
	solids.append({"p": Vector2(p.x, p.z), "r": 0.34, "low": p.y - 0.5, "tall": p.y + 1.8})
	game.world.solids.append(solids[-1])
func unblock(p: Vector3) -> void:
	for s in solids.filter(func(o): return o.p.distance_to(Vector2(p.x, p.z)) < 0.1):
		solids.erase(s)
		game.world.solids.erase(s)
func _away(f: String) -> void:
	game.fx.puff(folk[f].position + Vector3(0, 0.9, 0), Color("fff3dc"), 0.4, 10)
	folk[f].queue_free()
	folk.erase(f)
	var l := stuff.get_node_or_null("Lamp_" + f)
	if l: l.queue_free()

func glow(mesh: Mesh, c: Color, power := 1.25) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Looks.shader("glow.gdshader", {"tint": c, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stuff.add_child(m)
	return m
static func ball(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 24
	s.rings = 12
	return s

func _scatter() -> void:
	var all: Array = place.place.spots(PARTS, 22.0, 45.0, 11)
	for i in mini(PARTS, all.size()): if not i in parts:
		var frame := TorusMesh.new()
		frame.inner_radius = 0.20
		frame.outer_radius = 0.30
		frame.ring_segments = 6
		frame.rings = 4
		bits[i] = glow(frame, TINT.restorers)
		bits[i].position = all[i] + Vector3(0, 0.8, 0)
		place.lamp(bits[i], Vector3(0, -0.8, 0), TINT.restorers)

## Only the far side of it is drawn, so it shows around the black one and never before it.
static func rim() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_FRONT
	m.albedo_color = Color("f4f0ff")
	return m

func _light() -> void:
	spark = glow(ball(0.11), TINT.concord, 1.5)
	spark.position = game.hero.position + Vector3(0.5, 1.7, 0)

## The three sprouts, and those who brought them.
func _bed() -> void:
	var i := 0
	for f in FOLK:
		var p: Vector3 = bed(i)
		var s := glow(ball(0.22), TINT[f], 1.4)
		s.position = p + Vector3(0, 0.9, 0)
		var stem := CylinderMesh.new()
		stem.top_radius = 0.03
		stem.bottom_radius = 0.07
		stem.height = 0.8
		var t := glow(stem, TINT[f].lerp(Color.WHITE, 0.4), 1.0)
		t.position = p + Vector3(0, 0.4, 0)
		if not folk.has(f): _stand(f, p + (p - middle()).normalized() * 1.9, middle())
		i += 1
## Before they are planted: the three stand round the empty bed.
func _gather() -> void:
	var i := 0
	for f in FOLK:
		_stand(f, bed(i) + (bed(i) - middle()).normalized() * 1.9, middle())
		i += 1
func middle() -> Vector3: return game.world.place.AT + BED
func bed(i: int) -> Vector3: return middle() + Vector3(0, 0, -4.0).rotated(Vector3.UP, i * TAU / 3.0)

# ---- the use key ----
func lends() -> String:
	if place == null or busy(): return ""
	var p: Vector3 = game.hero.position
	for f in folk: if folk[f].position.distance_to(p) < 2.3: return "Talk to the " + FOLK[f].name
	for i in bits: if Vector2(bits[i].position.x - p.x, bits[i].position.z - p.z).length() < 1.8 and absf(bits[i].position.y - p.y) < 2.2: return "Pick it up"
	for more in [graves.lends(), quiet.lends()]: if more != "": return more
	if place.key == GOAL and asked.get("concord") == "asked" and flame > 0 and p.distance_to(place.fire) < 2.4: return "Give the small light to the fire"
	if place.key == "temple" and helped() and graves.all() and not planted and beaten.is_empty() and p.distance_to(middle()) < 7.0: return "Plant the three seeds"
	return ""

func use() -> bool:
	match lends():
		"": return false
		var what when what == graves.lends(): graves.use()
		var what when what == quiet.lends(): quiet.use()
		"Pick it up":
			for i in bits.keys(): if bits[i].position.distance_to(game.hero.position) < 3.2:
				parts.append(i)
				game.fx.ring(bits[i].position, TINT.restorers, 1.8)
				bits[i].queue_free()
				bits.erase(i)
				break
			game.sound("confirm", -3.0, 1.2)
			game.save()
		"Give the small light to the fire":
			asked.concord = "done"
			if spark: spark.queue_free()
			spark = null
			game.fx.ring(place.fire + Vector3(0, 0.4, 0), TINT.concord, 4.0)
			game.fx.burst(place.fire + Vector3(0, 1.0, 0), TINT.concord, 26, 5.0, 0.12)
			game.sound("end_victory", -4.0)
			game.tree.sway("concord", 2)
			say("Mage of the Concord", ["I can feel it from here. It is not afraid any more.", "I'll bring the third seed to the impossible city. But if you beat our archmage, I must stay with the children."])
			game.save()
		"Plant the three seeds":
			graves.plant()
		_: _talk(folk.keys().filter(func(f): return folk[f].position.distance_to(game.hero.position) < 2.3)[0])
	return true

## They have been held off, and it is in the ground.
func planted_now() -> void:
	planted = true
	game.tree.deed("quest seeds", 2)
	_bed()
	for i in 3:
		game.fx.ring(bed(i) + Vector3(0, 0.2, 0), TINT.values()[i], 2.6)
		game.fx.burst(bed(i) + Vector3(0, 0.8, 0), TINT.values()[i], 20, 4.0, 0.1)
	game.sound("end_victory", -2.0, 0.9)
	say("Engineer of the Restorers", ["Three seeds, and three who should be enemies. That isn't in any plan.", "It will not be a Tree. We don't know what it will be. That is the best part.", "Go up to the Source when you are ready."])
	game.save()
	then(func(): say("Something under the ground", graves.WAKES))

func _talk(f: String) -> void:
	var who: Dictionary = FOLK[f]
	var h = game.hero
	h.facing = atan2(folk[f].position.x - h.position.x, folk[f].position.z - h.position.z)
	if planted: return say(who.name, ["We stay until it stands. Go up to the Source when you are ready."])
	if not asked.has(f):
		asked[f] = "asked"
		match f:
			"restorers": _scatter()
			"concord":
				flame = FLAME
				_light()
				graves.tell_of(f)
		say(who.name, who.ask + (graves.OF[f].ask if f == "concord" else []))
	elif asked[f] == "asked" and (f == "ascendants" and fights >= FIGHTS or f == "restorers" and parts.size() >= PARTS):
		asked[f] = "done"
		game.tree.sway(f, 2)
		game.fx.ring(folk[f].position + Vector3(0, 0.2, 0), TINT[f], 3.0)
		game.sound("end_victory", -5.0, 1.1)
		say(who.name, who.thank + graves.OF[f].ask)
		if f != "concord": graves.tell_of(f)
	elif asked[f] == "asked": say(who.name, who.wait)
	elif place.key == "temple": say(who.name, [graves.OF[f].home, "Plant them when you are ready. We'll dig."])
	elif graves.state.get(f) == "laid": say(who.name, ["We meet again in the impossible city, before the Source."])
	else: say(who.name, graves.OF[f].wait)
	game.save()

# ---- those who speak, and those who come ----
func say(who: String, lines_: Array) -> void:
	said = {"who": who, "at": game.hero.position}
	game.talk(who, lines_)
## game.gd asks this: somebody of these stories is speaking, and you have not walked away.
func hears(who: String) -> bool: return said.get("who") == who and game.hero.position.distance_to(said.at) < 9.0
func then(what: Callable) -> void: next = what
func busy() -> bool: return not crowd.is_empty() or next.is_valid()

## Some come together to stop you, and do not fight each other. what happens when all of them are beaten. Run away and they give up.
func rise(kinds: Array, p: Vector3, what: Callable) -> void:
	over = what
	middle_of = p
	var rng := RandomNumberGenerator.new()
	rng.seed = place.key.hash() + kinds.hash()
	for k in kinds:
		var w := Wild.new()
		w.game = game
		w.species = k
		w.lv = place.strength()
		w.crowd = "vows"
		w.leash = 30.0
		w.position = game.world.settle(place._beside(p, rng, 5.0, 9.0), 0.5)[0]
		w.route = [w.position]
		w.facing = atan2(p.x - w.position.x, p.z - w.position.z)
		game.add_child(w)
		w.might *= 0.28                               # there are three of them at once, and you have to beat them to go on
		w.hp *= 0.65
		game.wilds.append(w)
		crowd.append(w)
		game.fx.puff(w.position + Vector3(0, 0.6, 0), Color("fff3dc"), 0.4, 10)
	look = 0.8

func _watch(dt: float) -> void:
	look -= dt
	if crowd.is_empty() or look > 0.0: return
	look = 1.0
	if crowd.all(func(w): return not w.alive()):
		if game.in_fight(): return                       # others are still after you, and would cut short what is said now
		gone.append_array(crowd)
		crowd.clear()
		var what := over
		over = Callable()
		return what.call()
	if game.hero.position.distance_to(middle_of) > 48.0:
		for w in crowd: place._remove(w)
		crowd.clear()
		over = Callable()
		return game.tell("They have turned back. Try it again when you are ready.", 5.0)
	for w in crowd: if w.alive() and w.state in ["calm", "look", "home"] and w.position.distance_to(game.hero.position) < 34.0:
		w.called = true
		w.wake()

## What is marked on the map.
func goal() -> Vector3:
	if place == null: return Vector3.INF
	for f in graves.spots: if graves.state[f] != "laid": return graves.spots[f]
	if not bits.is_empty(): return bits.values()[0].position
	if quiet.memory: return quiet.memory.position
	if quiet.hole and (place.key in quiet.heard or place.key == "temple"): return quiet.hole.position
	if place.key == GOAL and asked.get("concord") == "asked" and beaten.is_empty(): return place.fire
	for f in folk: if not planted: return folk[f].position
	return Vector3.INF

func tick(dt: float) -> void:
	if place == null: return
	if next.is_valid() and not game.in_fight() and not game.more_to_say() and game.speech.get("time", 0.0) < 3.5:      # and their last line has been read
		var what := next
		next = Callable()
		what.call()
	_watch(dt)
	graves.tick()
	quiet.tick(dt)
	for f in folk: if folk[f].position.distance_to(game.hero.position) < 60.0: folk[f].animate(dt)
	for i in bits:
		bits[i].rotation = Vector3(0.6, game.clock * 1.4, 0)
	if spark:
		var h = game.hero
		spark.visible = flame > 0
		var to: Vector3 = h.position + Vector3(0.55 * cos(game.clock * 1.3), 1.75 + 0.08 * sin(game.clock * 2.6), 0.55 * sin(game.clock * 1.3))
		spark.position = spark.position.lerp(to, 1.0 - exp(-6.0 * dt)) if spark.position.distance_to(to) < 8.0 else to
		spark.scale = Vector3.ONE * (0.55 + 0.15 * flame + 0.05 * sin(game.clock * 7.0))

# ---- saving ----
func keep() -> Dictionary: return {"asked": asked, "fights": fights, "parts": parts, "flame": flame, "planted": planted, "beaten": beaten, "graves": graves.state}.merged(quiet.keep()).duplicate(true)
func load_from(d: Dictionary) -> void:
	asked = {}
	for f in d.get("asked", {}): if FOLK.has(f): asked[f] = d.asked[f]
	fights = int(d.get("fights", 0))
	parts = d.get("parts", []).map(func(i): return int(i))
	flame = int(d.get("flame", 0))
	planted = d.get("planted", false)
	beaten = d.get("beaten", []).filter(func(f): return FOLK.has(f))
	quiet.load_from(d)
	graves.load_from(d.get("graves", {}))
	if d.has("graves"): return
	for f in asked:              # from a save older than the graves
		if planted: graves.state[f] = "laid"
		elif asked[f] == "done" or f == "concord": graves.tell_of(f)
