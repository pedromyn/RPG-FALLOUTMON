extends "res://action/yard.gd"
## The world outside the dome: the cities and the ways between them, one after the other. You walk out of the soldiers' city into the first (game.set_out), with your own monsters and gear, and it is all in the one saved game. From the title you can also try it without a game (C); nothing of that is saved. In each you fight, catch and swap monsters, open chests and battle the trainers who wait there.
## Where the way goes on stands a column of light. Which place you are in is kept in the saved game: see kept() and load_from().

const Places := preload("res://action/places.gd")
const People := preload("res://action/people.gd")
const Looks := preload("res://showcase/looks.gd")
const Ending := preload("res://action/ending.gd")
const Garrison := preload("res://action/garrison.gd")
const Ways := preload("res://action/ways.gd")
const Arena := preload("res://action/arena.gd")
const Lost := preload("res://action/lost.gd")
const Stand := preload("res://action/stand.gd")
const NAMED := {"nimbo": "Nimbo", "ladeira": "Ladeira", "vao": "Vão", "penumbra": "Penumbra", "perene": "Perene", "primor": "Primor", "sentenca": "Sentença", "regaco": "Regaço", "rascunho": "Rascunho", "vigilia": "Vigília", "trovoada": "Trovoada"}
const BOLD := ["atrilebre", "leossada", "trilobo", "jacorte", "morcelata", "cabadalo", "abutrono", "fotocorvo", "raposiris", "renaufragio", "ratola"]      # the others warn you first
const CALL := 16.0           # how near you must be to wake the giant
const BACK := 150.0          # seconds until a beaten one is replaced, and only while you are far away
const REACH := 3.6           # how near you must be to the end of a place to go on
const GIFTS := [["broth", "sugar"], ["skewer", "tea"], ["broth", "broth"], ["candy", "sugar"], ["bun", "tea"]]
const REST := 4.0            # seconds after a battle until the trainer is ready again
static var key := ""         # the place you are in
static var from_end := false # you came back into it
static var opened := {}      # place: which of its chests are open
static var far := []         # places you have reached
static var rested := ""      # the place whose fire you rested at last: there you get up again
static var settled := []     # the giants you have beaten in their cities
static var beside = null      # where you stand after that, once
static var led := []         # the factions whose leaders you have beaten: asc, res, con (court.gd)
static var won := []         # trainers you have beaten out here
var place
var apart := false          # a place of Places.APART, which only leads back
var lost := Lost.new()       # the side quest of the lost brother
var lair: Node3D = null      # the giant that sleeps here
static var choice := ""     # the ending you chose, while its last fight goes on
var ending = null            # while the story ends
var chests: Array = []       # place, solid, lid, open
var here: Array = []         # the trainers of this place
var spots := {}              # monster: its home
var rest := 0.0
var post = null              # what a faction has set up here
var arms: Array = []         # the stands with the weapons this city keeps, see stand.gd
var lamps: Array = []
var summons := false         # the way to the leader of who holds this city is open
var way: Array = []          # through this place, from ways.gd, in the world
var age := 0.0
var fire := Vector3.ZERO     # halfway, to rest at
var embers := {}
var look := 0.0              # until it looks again who quarrels

func _ready() -> void:
	species = "journey"
	if key == "": key = Places.ALL.keys()[0]
	apart = Places.APART.has(key)
	game.dark = 1.0
	game.world.enter(key)
	place = game.world.place
	if not apart and not key in far: far.append(key)
	var scene: String = Places.of(key).scene
	place.kept = Garrison.middle(scene)
	way = Ways.ALL[key].map(func(p): return p + place.AT)
	var all: Array = _wild()
	_homes(all)
	fire = _beside(way[way.size() / 2], RandomNumberGenerator.new(), 1.5, 5.0)
	var homes: Array = place.spots(4 + Places.of(key).get("people", []).size(), 15.0, 60.0)
	super()
	game.dark = 1.0
	from_end = false
	if Garrison.holds(scene):
		post = Garrison.new()
		add_child(post)
		post.build(game, scene, place.AT, func(p): return place.floor_.stand(p), func(s): game.world.solids.append(s), Places.of(key).get("level", LEVEL))
	for i in range(folk().size(), all.size()): _place(all[i])
	for id: String in Places.of(key).get("people", []):
		if homes.is_empty(): break
		var p: Dictionary = People.ACT2[id].duplicate()
		p.at = homes.pop_front()
		p.turn = atan2(start().x - p.at.x, start().z - p.at.z)
		p.lv = strength() + 1
		here.append(game._place_trainer(id, p))
		here[-1].beaten = id in won
	for p in homes: _chest(p)
	_arms()
	_lair()
	_hearth()
	if not apart: _lamp(place.goal(), Color("ffe2a0"))
	if _next(-1) != "" or game.abroad: _lamp(place.start(), Color("5a9ab8"))
	for l in Places.of(key).get("links", []): for i in 2: _lamp(place.floor_.stand(l[i]) + place.AT, Color("e08cc0"))
	game.hero.facing = _ahead()
	game.yaw = game.hero.facing + PI
	game.hero.safe = 2.0
	beside = null
	choice = ""
	game.vows.enter(self)
	add_child(lost)
	lost.build(self)
	_keep()
	game.tell("%s. %s" % [Places.of(key).name, "The column of light shows where the way goes on." if far.size() < 3 and not apart else ""], 6.0)

func start() -> Vector3:
	if beside != null: return game.world.settle(beside + place.AT, 0.32)[0]
	if rested == key and fire != Vector3.ZERO: return game.world.settle(fire + Vector3(0.9, 0, 0.9), 0.32)[0]
	if from_end: return place.goal() + (place.start() - place.goal()).normalized() * 0.01
	return place.start()

## Looking into the place from where you came in: towards its other end, or as near to that as nothing stands in the way.
func _ahead() -> float:
	var from: Vector3 = place.goal() if from_end else place.start()
	var to: Vector3 = (place.start() if from_end else place.goal()) - from
	var best := 0.0
	var free := 0.0
	for i in 13:
		var a := atan2(to.x, to.z) + ceili(i / 2.0) * (0.4 if i % 2 else -0.4)
		var p := from
		for k in 24:
			var next: Vector3 = place.settle(p + Vector3(sin(a), 0, cos(a)) * 0.5, 0.3)[0]
			if Vector2(next.x - p.x, next.z - p.z).length() < 0.45: break
			p = next
		if p.distance_to(from) > free + 1.0:
			free = p.distance_to(from)
			best = a
	return best

# ---- who lives here ----
## How strong the monsters here are.
func strength() -> int: return Places.of(key).level

## Every monster of this place, as many times as it lives here: "sapatuba", "sapatuba.2". The longer the way, the more of them.
func _wild() -> Array:
	var kinds: Array = Places.of(key).wild
	var all := kinds.duplicate()
	var i := 0
	while all.size() < clampi(way.size() * 5 / 32, Places.of(key).get("many", 8), 14):
		all.append("%s.%d" % [kinds[i % kinds.size()], 2 + i / kinds.size()])
		i += 1
	return all
func folk() -> Array: return Places.of(key).wild
func town() -> String: return Places.of(key).name
func _spot(m: String) -> Vector3: return spots[m]
## Gives everyone a home beside the way, so that you meet: two of different kinds within sight of each other, one that roams across the way, two of a kind that stay together, and one asleep a little apart.
var roles := {}              # monster: roam, pack, asleep
func _homes(all: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = key.hash()
	var groups := []
	var left := all.duplicate()
	var k := 0
	while not left.is_empty():
		var a: String = left.pop_front()
		var part := [a]
		var same: bool = k % 4 == 2
		if k % 4 in [0, 2]:
			var b := left.filter(func(m): return (m.get_slice(".", 0) == a.get_slice(".", 0)) == same)
			if b:
				part.append(b[0])
				left.erase(b[0])
		for m in part: roles[m] = "asleep" if k % 4 == 3 else "pack" if same and part.size() > 1 else "roam"
		groups.append(part)
		k += 1
	var from := 4                                 # not at once where you come in, nor right at the end
	var to := maxi(way.size() - 3, from + 1)
	for i in groups.size():
		var n := from + int((to - from) * (i + 0.5) / groups.size())
		var middle: Vector3 = _beside(way[clampi(n, 0, way.size() - 1)], rng, 9.0 if roles[groups[i][0]] == "asleep" else 4.0, 13.0)
		for j in groups[i].size():
			spots[groups[i][j]] = middle if j == 0 else _beside(middle, rng, 2.5 if roles[groups[i][j]] == "pack" else 6.0, 5.0 if roles[groups[i][j]] == "pack" else 9.5)

## Somewhere open around p that can be reached from there in a straight line, between near and far away from it, and not at a post.
func _beside(p: Vector3, rng: RandomNumberGenerator, near: float, far_: float) -> Vector3:
	for tries in 60:
		var d := Vector3.FORWARD.rotated(Vector3.UP, rng.randf() * TAU) * rng.randf_range(near, lerpf(far_, near, tries / 90.0))
		var q := _reach(p, p + d)
		if Vector2(q.x - p.x - d.x, q.z - p.z - d.z).length() > 0.6: continue
		if place.kept.any(func(o): return (o + place.AT).distance_to(q) < 14.0) or q.distance_to(start()) < 14.0 or q.distance_to(place.start()) < 14.0: continue
		if place.open(q - place.AT, 0.9): return q
	return p

## How far somebody gets who walks from a straight towards b.
func _reach(a: Vector3, b: Vector3) -> Vector3:
	var p := a
	var n := int(Vector2(b.x - a.x, b.z - a.z).length() / 0.35) + 1
	for i in n:
		var to := a.lerp(b, float(i + 1) / n)
		var q: Vector3 = place.floor_.stand(Vector3(to.x, p.y, to.z) - place.AT) + place.AT
		if Vector2(q.x - to.x, q.z - to.z).length() > 0.05 or absf(q.y - p.y) > 0.62: return p
		p = q
	return p

func _place(m: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = (key + m).hash()
	var w := Wild.new()
	w.game = game
	w.species = m.get_slice(".", 0)
	w.lv = strength() + (1 if m.hash() % 5 == 0 else 0)
	w.temper = "bold" if w.species in BOLD else "wary"
	var p: Vector3 = game.world.settle(_spot(m), 0.5)[0]
	w.route = [p]
	w.position = p
	w.facing = rng.randf() * TAU
	if roles.get(m) == "asleep": w.naps = true
	else:                                             # its rounds: here and there, and across the way
		var wide := 5.0 if roles.get(m) == "pack" else 10.0
		for i in 3:
			var q := _beside(w.route[-1], rng, 3.0, wide)
			if q.distance_to(p) < 14.0 and q != w.route[-1]: w.route.append(q)
		var back := w.route.slice(1, -1)              # and home by the same places
		back.reverse()
		w.route.append_array(back)
		w.leg = mini(1, w.route.size() - 1)
	game.add_child(w)
	w.might *= 0.8                                # you meet them two and three at a time here
	game.wilds.append(w)
	places[m] = [w, BACK]

## Monsters of different kinds that come upon each other quarrel, where you can see it. Come close and you are in it.
func _quarrels(dt: float) -> void:
	look -= dt
	if look > 0.0 or game.bout: return
	look = 1.0
	var h: Vector3 = game.hero.position
	if game.wilds.any(func(w): return w.get("feud") != null): return
	var idle: Array = places.values().map(func(o): return o[0]).filter(func(w): return w.alive() and w.state == "calm" and w.notice <= 0.0 and w.row == 0.0 and not w.napping() and w.position.distance_to(h) < 27.0 and w.position.distance_to(h) > 9.0)
	for a in idle: for b in idle:
		if a.rivals(b) and a.position.distance_to(b.position) < 11.0 and absf(a.position.y - b.position.y) < 2.0 and randf() < 0.35: return a.quarrel(b, randf_range(11.0, 17.0))

## A beaten one is gone for a good while.
func _again(m: String, dt: float) -> void:
	var w = places[m][0]
	if places[m][1] == BACK: beaten += 1
	places[m][1] -= dt
	if places[m][1] > 0.0 or game.hero.position.distance_to(_spot(m)) < 45.0: return
	_remove(w)
	_place(m)

## For a try from the title: five of its monsters come along with you.
func _lead() -> void:
	if far.size() < 2: super()
	for m in game.partner.team: game.partner.xp[m] = maxf(game.partner.xp.get(m, 0.0), Dex.xp_for(strength()))

# ---- from place to place ----
static func _next(by: int) -> String:
	if Places.APART.has(key): return Places.APART[key].from if by < 0 else ""
	var all: Array = Places.ALL.keys()
	var i := all.find(key) + by
	return all[i] if i >= 0 and i < all.size() else ""

## The city of Mercy lies between two of the places, but is one of its own (mercy.gd).
static func _mercy(by: int) -> bool: return key == "blades_road" and by > 0 or key == "backs_road" and by < 0
static func _name(by: int) -> String: return "the city of Mercy" if _mercy(by) else Places.ALL[_next(by)].name

func go(by: int) -> void:
	var to := _next(by)
	if to == "": return
	if _mercy(by):
		game.Giants["mercy"].from_end = by < 0
		game.try_giant("mercy")
		return
	if apart: beside = Lost.landing()              # down again by the kite
	key = to
	rested = ""
	from_end = by < 0
	game.try_giant("journey")
## The test key: on to the next place without walking there, and from the last to the first.
func onward() -> void:
	if game.bout: return
	if _next(1) != "": return go(1)
	key = Places.ALL.keys()[0]
	game.try_giant("journey")

func _lamp(at: Vector3, tint: Color) -> void: lamps.append(lamp(self, at, tint))
## A column of light, to be seen from far away.
static func lamp(under: Node3D, at: Vector3, tint: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = CylinderMesh.new()
	m.mesh.top_radius = 0.5
	m.mesh.bottom_radius = 1.3
	m.mesh.height = 60.0
	m.mesh.cap_top = false
	m.mesh.cap_bottom = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_fog = true
	mat.albedo_color = Color(tint, 0.30)
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # it must not blind who stands in it
	mat.distance_fade_min_distance = 4.0
	mat.distance_fade_max_distance = 22.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at + Vector3(0, 30, 0)
	under.add_child(m)
	return m

## The giant of this place, or "" if there is none or you have beaten it.
func _giant() -> String:
	var a: Dictionary = Arena.about(key)
	return "" if a.is_empty() or a.who in settled else a.who

## Its aspect is destroyed: it sinks into the ground.
func crumble() -> void:
	if lair == null: return
	var t := create_tween()
	t.tween_property(lair, "position:y", lair.position.y - 30.0, 4.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(lair.queue_free)
	lair = null
	game.shake(0.5)
	game.sound("attack_stone", -2.0, 0.5)

func _lair() -> void:
	if Arena.about(key).is_empty(): return
	if game.tree.fate(game.tree.GIANTS.get(Arena.about(key).who, "")) == "destroyed": return
	lair = Arena.asleep(key)
	place.add_child(lair)
	if _giant() != "": _lamp(Arena.near(key) + place.AT, Color("ff5a4a"))

## Where the leader of the faction that held this city calls you: at its last post. In the scene.
static func summons_at(k: String) -> Vector3: return Garrison.middle(Places.ALL[k].scene)[0]
## Their post has fallen, and nobody has beaten them yet. For a try from the title the way is open at once.
func _summoned() -> bool:
	var c := Places.court_of(key)
	return c != "" and not Places.COURTS[c].faction in led and (not game.abroad or Places.of(key).scene in Garrison.fallen)
func _call_there() -> Vector3: return game.world.settle(summons_at(key) + place.AT, 0.5)[0]
func _summon() -> void:
	if summons or game.in_fight() or not _summoned(): return
	summons = true
	_lamp(_call_there(), {"asc": Color("ff3a44"), "res": Color("5cc8ff"), "con": Color("ffd87a")}[Places.COURTS[Places.court_of(key)].faction])
	game.later(6.5 if game.abroad else 0.0, func(): if is_instance_valid(self): game.tell({"asc": "A voice from above: \"You broke my post. Now come and break me.\"", "res": "A white door of light opens at the post. The General wants to see you.", "con": "A letter folds itself into a boat: the Archmage invites you."}[Places.COURTS[Places.court_of(key)].faction], 7.0))

## The fire halfway: the same as at the camps inside the dome.
func _hearth() -> void:
	embers = game.world.hearth(self, fire)
	_lamp(fire, Color("ff9a5a"))
	if key in game.vows.dark: snuff()
## The fire of this place goes out: see vows.gd.
func snuff() -> void:
	for n in embers.flames: n.visible = false
	for l in lamps: if l.position.distance_to(fire + Vector3(0, 30, 0)) < 1.0: l.visible = false

## The weapons this city keeps for you. Their fronts look at the way.
func _arms() -> void:
	if not Stand.has(key): return
	for i in Stand.WHERE[key].size():
		var at: Vector3 = game.world.settle(Stand.WHERE[key][i][1] + place.AT, 0.4)[0]
		var to: Vector3 = way[0]
		for p in way: if p.distance_to(at) < to.distance_to(at): to = p
		var s := Stand.new()
		add_child(s)
		_lamp(at, Stand.LIGHT)
		s.build(game, key, i, at, to, lamps[-1])
		game.world.solids.append(s.solid)
		arms.append(s)

# ---- chests ----
func _chest(p: Vector3) -> void: chests.append(box_at(self, p, place.start(), chests.size() in opened.get(key, [])))
## A chest under a node, turned towards a place: where it is, what is solid of it, its lid, and whether it is open.
static func box_at(under: Node3D, p: Vector3, to: Vector3, is_open: bool) -> Array:
	var world = under.game.world
	var shade := Color(0.50, 0.48, 0.70)
	var paint := func(tint: String) -> Material: return Looks.toon({"tint": Color(tint), "shade": shade})
	var looks := {"chest": paint.call("8c3a48"), "lid": paint.call("8c3a48"), "bands": paint.call("f2b640"), "lid_bands": paint.call("f2b640"), "lock": paint.call("fff0c0")}
	var turn := atan2(to.x - p.x, to.z - p.z)
	var box := Node3D.new()
	under.add_child(box)
	box.position = p
	box.rotation.y = turn
	world._put(["chest", "bands"], Vector3.ZERO, 0.0, 1.1, looks, box)
	var lid := Node3D.new()
	lid.position = Vector3(0, 0.48, -0.32) * 1.1
	lid.scale = Vector3.ONE * 1.1
	lid.rotation.x = -1.9 if is_open else 0.0
	box.add_child(lid)
	world._put(["lid", "lid_bands", "lock"], Vector3.ZERO, 0.0, 1.0, looks, lid)
	var solid := {"p": Vector2(p.x, p.z), "h": Vector2(0.57, 0.36), "a": -turn, "low": p.y - 0.3, "tall": p.y + 0.8}
	world.solids.append(solid)
	return [p, solid, lid, is_open]

func _by() -> int:
	for i in chests.size(): if not chests[i][3] and game.hero.position.distance_to(chests[i][0]) < 1.9: return i
	return -1

func _open(i: int) -> void:
	if not opened.has(key): opened[key] = []
	opened[key].append(i)
	lift_lid(self, i, GIFTS[(i + key.length()) % GIFTS.size()])
	_keep()
## The hero opens one of the chests of a place and takes what is in it.
static func lift_lid(of: Node3D, i: int, gifts: Array) -> void:
	var game = of.game
	var c: Array = of.chests[i]
	c[3] = true
	var h = game.hero
	h.facing = atan2(c[0].x - h.position.x, c[0].z - h.position.z)
	h.state = "open"
	h.timer = 0.0
	h.velocity = Vector3.ZERO
	h.body.restart("Interact", 0.12, 1.4)
	game.sound("confirm", -2.0, 0.8)
	for g in gifts: game.pack.add(g)
	of.create_tween().tween_property(c[2], "rotation:x", -1.9, 0.6).set_delay(0.4)
	game.fx.ring(c[0] + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
	game.tell("Food for the way. %d of %d chests found." % [of.chests.filter(func(o): return o[3]).size(), of.chests.size()], 4.0)

## Where you can be carried from here: the place and what it says, or nothing.
func _link() -> Array:
	for l in Places.of(key).get("links", []):
		for i in 2: if game.hero.position.distance_to(place.floor_.stand(l[i]) + place.AT) < REACH: return [place.floor_.stand(l[1 - i]) + place.AT, l[2 + i]]
	return []

# ---- the use key ----
func lends() -> String:
	if game.bout or game.in_fight(): return ""
	var p: Vector3 = game.hero.position
	if _by() >= 0: return "Open the chest"
	if Stand.near(arms): return Stand.near(arms).lends()
	if lost.lends() != "": return lost.lends()
	var t = game._trainer()
	if t in here: return t.label()
	if game.vows.lends() != "": return game.vows.lends()
	if p.distance_to(fire) < 2.0 and not key in game.vows.dark: return "Rest at the fire"
	if _giant() != "" and p.distance_to(Arena.near(key) + place.AT) < CALL: return "Wake %s" % NAMED[_giant()]
	if summons and p.distance_to(_call_there()) < 2.6: return game.Giants["court"].CALLS[Places.COURTS[Places.court_of(key)].faction]
	if _link(): return _link()[1]
	if not apart and p.distance_to(place.goal()) < REACH and (_next(1) != "" or _giant() == ""): return "Go on to " + _name(1) if _next(1) != "" else "Stand before the Source"
	if p.distance_to(place.start()) < REACH and _next(-1) != "": return "Go back to " + _name(-1)
	if p.distance_to(place.start()) < REACH and game.abroad: return "Go back to the soldiers' city"
	return "Swap your monsters"

## Says whether it did something.
func use() -> bool:
	var what := lends()
	if what == "Open the chest": _open(_by())
	elif Stand.near(arms) and what == Stand.near(arms).lends(): Stand.near(arms).take()
	elif what != "" and what == game.vows.lends(): return game.vows.use()
	elif what != "" and what == lost.lends(): lost.use()
	elif what.begins_with("Answer the "): game.try_giant("court", key)
	elif _link(): game.travel(_link()[0], game.hero.facing)
	elif what.begins_with("Wake "): game.try_giant(_giant(), key)
	elif what == "Rest at the fire":
		rested = key
		game.rest()
		game.partner.reeling.clear()
		game.partner.grit.clear()
		game.tell("Rested. If you fall in this place, you get up here.", 4.0)
		_keep()
	elif what.begins_with("Go on to"): go(1)
	elif what == "Go back to the soldiers' city": game.come_home()
	elif what.begins_with("Go back to"): go(-1)
	elif what in ["", "Swap your monsters"]: return false
	elif what == "Stand before the Source": game.grove.open("end")
	else: game._trainer().talk()
	return true

## The story ends the way you chose, after the last fight that belongs to it (Ending.BOSS). When that is won, call this again with fought.
func finish(how: String, fought := false) -> void:
	var last: String = Ending.BOSS.get(how, "")
	if last != "" and not fought:
		choice = how
		return game.try_giant(last, key)
	ending = Ending.new()
	ending.game = game
	ending.how = how
	add_child(ending)
func filming() -> bool: return ending != null
func film(cam: Camera3D, jolt: Vector3) -> void: ending.film(cam, jolt)
func title(hud) -> void: ending.title(hud)
func acts(idle: Dictionary) -> Dictionary: return ending.intent(idle)

func tick(dt: float) -> void:
	super(dt)
	age += dt
	_quarrels(dt)
	lost.tick(dt)
	if post: post.tick(dt)
	_summon()
	if ending: return ending.tick(dt)
	for i in lamps.size(): lamps[i].material_override.albedo_color.a = 0.24 + 0.08 * sin(game.clock * 1.6 + i)
	if game.bout:
		rest = REST
		return
	if rest <= 0.0: return
	rest -= dt
	if rest > 0.0: return
	for t in here: t.fresh = not game.abroad or not t.beaten      # in your own game, a rematch when you come by again
	for t in here: if t.beaten and not t.id in won: won.append(t.id)
	_keep()
	game.partner.reeling.clear()
	game.partner.grit.clear()

func leave() -> void:
	_keep()
	if ending: ending.stop()
	game.vows.leave()
	for t in here:
		t.stop()
		for w in t.team: _remove(w)
		game.world.solids.erase(t.solid)
		game.trainers.erase(t)
		t.queue_free()
	for c in chests: game.world.solids.erase(c[1])
	for s in arms: game.world.solids.erase(s.solid)
	game.world.solids.erase(embers)
	if post:
		for w in post.guards: _remove(w)
		post.leave()
	if game.world.place: game.world.place.leave()
	super()

func tip() -> String:
	var t: String = super()
	if t != "Walk up to one of them to begin. E: your monster's special.": return t
	if apart: return ""
	if age > 25.0 and age < 45.0 and Stand.hint(arms) != "": return Stand.hint(arms)
	var to_go: Vector3 = place.goal() - game.hero.position
	return "The way goes on at the column of light, %d m from here." % to_go.length() if to_go.length() > 12.0 and age < 25.0 else ""

func card(hud) -> void:
	hud._card("You were knocked out", ["%s. Monsters beaten or caught: %d" % [town(), beaten], "", "Every attack is drawn on the ground first: roll through it.", "You keep everything you found." if game.abroad else "This was a try. Nothing of it is saved."], "R: get up where you came in      B: back to the title")

# ---- what is remembered ----
func _keep() -> void: game.save()
func keep() -> Dictionary: return kept(key)
## at: where you are, "" for inside the dome.
static func kept(at: String) -> Dictionary: return {"at": at, "far": far, "opened": opened, "fallen": Garrison.fallen, "won": won, "settled": settled, "led": led, "lost": Lost.kept(), "rested": rested}
static func load_from(d: Dictionary) -> void:
	key = d.at if Places.ALL.has(d.get("at", "")) or Places.APART.has(d.get("at", "")) else ""
	from_end = false
	rested = d.get("rested", "")
	far = d.get("far", []).duplicate()
	won = d.get("won", []).duplicate()
	settled = d.get("settled", []).duplicate()
	led = d.get("led", []).duplicate()
	Lost.load_from(d.get("lost", {}))
	opened = {}
	for p in d.get("opened", {}): opened[p] = d.opened[p].map(func(i): return int(i))
	Garrison.fallen = d.get("fallen", []).duplicate()
