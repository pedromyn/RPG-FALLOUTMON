extends "res://action/yard.gd"
## The journey through Acts 2 to 4: the cities and the ways between them, one after the other, from the title. In each you fight, catch and swap monsters, open chests and battle the trainers who wait there.
## Where the way goes on stands a column of light. Which place you are in is kept in a file of its own; your own game stays as it was.

const Places := preload("res://action/places.gd")
const People := preload("res://action/people.gd")
const Looks := preload("res://showcase/looks.gd")
const Ending := preload("res://action/ending.gd")
const Garrison := preload("res://action/garrison.gd")
const KEPT := "user://journey.json"
const REACH := 3.6           # how near you must be to the end of a place to go on
const GIFTS := [["broth", "sugar"], ["skewer", "tea"], ["broth", "broth"], ["candy", "sugar"], ["bun", "tea"]]
const REST := 4.0            # seconds after a battle until the trainer is ready again
static var key := ""         # the place you are in
static var from_end := false # you came back into it
static var opened := {}      # place: which of its chests are open
static var far := []         # places you have reached
static var mine := []        # the monsters you had with you last time: first those you carry, then the others
static var grown := {}        # the Tree: what you learned and what you decided
var place
var ending = null            # while the story ends
var chests: Array = []       # place, solid, lid, open
var here: Array = []         # the trainers of this place
var spots := {}              # monster: its home
var rest := 0.0
var post = null              # what a faction has set up here
var lamps: Array = []

func _ready() -> void:
	species = "journey"
	if key == "": _recall()
	learn(game)
	game.dark = 1.0
	game.world.enter(key)
	place = game.world.place
	if not key in far: far.append(key)
	var scene: String = Places.ALL[key].scene
	place.kept = Garrison.middle(scene)
	var all: Array = _wild()
	var homes: Array = place.spots(all.size() + 4 + Places.ALL[key].get("people", []).size(), 15.0, 60.0)
	for i in all.size(): spots[all[i]] = homes[i % homes.size()] if homes else start()
	super()
	game.dark = 1.0
	from_end = false
	if Garrison.holds(scene):
		post = Garrison.new()
		add_child(post)
		post.build(game, scene, place.AT, func(p): return place.floor_.stand(p), func(s): game.world.solids.append(s), Places.ALL[key].get("level", LEVEL))
	for i in range(folk().size(), all.size()): _place(all[i])
	homes = homes.slice(all.size())
	for id: String in Places.ALL[key].get("people", []):
		if homes.is_empty(): break
		var p: Dictionary = People.ACT2[id].duplicate()
		p.at = homes.pop_front()
		p.turn = atan2(start().x - p.at.x, start().z - p.at.z)
		here.append(game._place_trainer(id, p))
	for p in homes: _chest(p)
	_lamp(place.goal(), Color("ffe2a0"))
	if _next(-1) != "": _lamp(place.start(), Color("5a9ab8"))
	for l in Places.ALL[key].get("links", []): for i in 2: _lamp(place.floor_.stand(l[i]) + place.AT, Color("e08cc0"))
	game.hero.facing = _ahead()
	game.yaw = game.hero.facing + PI
	game.hero.safe = 2.0
	_keep()
	game.tell("%s. %s" % [Places.ALL[key].name, "The column of light shows where the way goes on." if far.size() < 3 else ""], 6.0)

func start() -> Vector3:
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
## Every monster of this place, as many times as it lives here: "sapatuba", "sapatuba.2".
func _wild() -> Array:
	var kinds: Array = Places.ALL[key].wild
	var all := kinds.duplicate()
	var i := 0
	while all.size() < Places.ALL[key].get("many", 8):
		all.append("%s.%d" % [kinds[i % kinds.size()], 2 + i / kinds.size()])
		i += 1
	return all
func folk() -> Array: return Places.ALL[key].wild
func town() -> String: return Places.ALL[key].name
func _spot(m: String) -> Vector3: return spots[m]
func _place(m: String) -> void:
	var w := Wild.new()
	w.game = game
	w.species = m.get_slice(".", 0)
	w.lv = LEVEL
	var p: Vector3 = game.world.settle(_spot(m), 0.5)[0]
	w.route = [p, game.world.settle(p + Vector3(2.4, 0, 1.2), 0.5)[0]]
	w.position = p
	w.facing = m.hash() % 6
	game.add_child(w)
	game.wilds.append(w)
	places[m] = [w, AGAIN * 3.0]

## In the first place five of its monsters come along with you. After that you keep what you catch.
func _lead() -> void:
	if far.size() < 2 and mine.is_empty() and key == Places.ALL.keys()[0]: return super()
	var q = game.partner
	for m: String in mine:
		if not Dex.MONSTERS.has(m): continue
		if not q.has(m): q.join(m)
		q.xp[m] = maxf(q.xp.get(m, 0.0), Dex.xp_for(LEVEL))

# ---- from place to place ----
static func _next(by: int) -> String:
	var all: Array = Places.ALL.keys()
	var i := all.find(key) + by
	return all[i] if i >= 0 and i < all.size() else ""

## The city of Mercy lies between two of the places, but is one of its own (mercy.gd).
static func _mercy(by: int) -> bool: return key == "blades_road" and by > 0 or key == "backs_road" and by < 0
static func _name(by: int) -> String: return "the city of Mercy" if _mercy(by) else Places.ALL[_next(by)].name

func go(by: int) -> void:
	var to := _next(by)
	if to == "": return
	_keep()
	if _mercy(by):
		game.Giants["mercy"].from_end = by < 0
		game.try_giant("mercy")
		return
	key = to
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

# ---- chests ----
func _chest(p: Vector3) -> void:
	var i := chests.size()
	var is_open: bool = i in opened.get(key, [])
	var shade := Color(0.50, 0.48, 0.70)
	var paint := func(tint: String) -> Material: return Looks.toon({"tint": Color(tint), "shade": shade})
	var looks := {"chest": paint.call("8c3a48"), "lid": paint.call("8c3a48"), "bands": paint.call("f2b640"), "lid_bands": paint.call("f2b640"), "lock": paint.call("fff0c0")}
	var turn := atan2(place.start().x - p.x, place.start().z - p.z)
	var box := Node3D.new()
	add_child(box)
	box.position = p
	box.rotation.y = turn
	game.world._put(["chest", "bands"], Vector3.ZERO, 0.0, 1.1, looks, box)
	var lid := Node3D.new()
	lid.position = Vector3(0, 0.48, -0.32) * 1.1
	lid.scale = Vector3.ONE * 1.1
	lid.rotation.x = -1.9 if is_open else 0.0
	box.add_child(lid)
	game.world._put(["lid", "lid_bands", "lock"], Vector3.ZERO, 0.0, 1.0, looks, lid)
	var solid := {"p": Vector2(p.x, p.z), "h": Vector2(0.57, 0.36), "a": -turn, "low": p.y - 0.3, "tall": p.y + 0.8}
	game.world.solids.append(solid)
	chests.append([p, solid, lid, is_open])

func _by() -> int:
	for i in chests.size(): if not chests[i][3] and game.hero.position.distance_to(chests[i][0]) < 1.9: return i
	return -1

func _open(i: int) -> void:
	chests[i][3] = true
	if not opened.has(key): opened[key] = []
	opened[key].append(i)
	var h = game.hero
	h.facing = atan2(chests[i][0].x - h.position.x, chests[i][0].z - h.position.z)
	h.state = "open"
	h.timer = 0.0
	h.velocity = Vector3.ZERO
	h.body.restart("Interact", 0.12, 1.4)
	game.sound("confirm", -2.0, 0.8)
	for g in GIFTS[(i + key.length()) % GIFTS.size()]: game.pack.add(g)
	create_tween().tween_property(chests[i][2], "rotation:x", -1.9, 0.6).set_delay(0.4)
	game.fx.ring(chests[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
	game.tell("Food for the way. %d of %d chests found." % [chests.filter(func(c): return c[3]).size(), chests.size()], 4.0)
	_keep()

## Where you can be carried from here: the place and what it says, or nothing.
func _link() -> Array:
	for l in Places.ALL[key].get("links", []):
		for i in 2: if game.hero.position.distance_to(place.floor_.stand(l[i]) + place.AT) < REACH: return [place.floor_.stand(l[1 - i]) + place.AT, l[2 + i]]
	return []

# ---- the use key ----
func lends() -> String:
	if game.bout or game.in_fight(): return ""
	var p: Vector3 = game.hero.position
	if _by() >= 0: return "Open the chest"
	var t = game._trainer()
	if t in here: return t.label()
	if _link(): return _link()[1]
	if p.distance_to(place.goal()) < REACH: return "Go on to " + _name(1) if _next(1) != "" else "Stand before the Source"
	if p.distance_to(place.start()) < REACH and _next(-1) != "": return "Go back to " + _name(-1)
	return "Swap your monsters"

## Says whether it did something.
func use() -> bool:
	var what := lends()
	if what == "Open the chest": _open(_by())
	elif _link(): game.travel(_link()[0], game.hero.facing)
	elif what.begins_with("Go on to"): go(1)
	elif what.begins_with("Go back to"): go(-1)
	elif what in ["", "Swap your monsters"]: return false
	elif what == "Stand before the Source": game.grove.open("end")
	else: game._trainer().talk()
	return true

## The story ends the way you chose.
func finish(how: String) -> void:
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
	if post: post.tick(dt)
	if ending: return ending.tick(dt)
	for i in lamps.size(): lamps[i].material_override.albedo_color.a = 0.24 + 0.08 * sin(game.clock * 1.6 + i)
	if game.bout:
		rest = REST
		return
	if rest <= 0.0: return
	rest -= dt
	if rest > 0.0: return
	for t in here: t.fresh = true
	game.partner.reeling.clear()
	game.partner.grit.clear()

func leave() -> void:
	_keep()
	if ending: ending.stop()
	for t in here:
		t.stop()
		for w in t.team: _remove(w)
		game.world.solids.erase(t.solid)
		game.trainers.erase(t)
		t.queue_free()
	for c in chests: game.world.solids.erase(c[1])
	if post:
		for w in post.guards: _remove(w)
		post.leave()
	if game.world.place: game.world.place.leave()
	super()

func tip() -> String:
	var t: String = super()
	if t != "Walk up to one of them to begin. E: your monster's special.": return t
	var way: Vector3 = place.goal() - game.hero.position
	return "The way goes on at the column of light, %d m from here." % way.length() if way.length() > 12.0 and game.stats.time < 90.0 else ""

func card(hud) -> void:
	hud._card("You were knocked out", ["%s. Monsters beaten or caught: %d" % [town(), beaten], "", "Every attack is drawn on the ground first: roll through it.", "Your own game is just as you left it."], "R: try again      B: back to the title")

# ---- which place you are in is remembered ----
func _keep() -> void:
	mine = game.partner.team + game.partner.box
	grown = game.tree.keep()
	if not game.bot: write()
static func write() -> void:
	var f := FileAccess.open(KEPT, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"at": key, "far": far, "opened": opened, "mine": mine, "fallen": Garrison.fallen, "tree": grown}))
## The Tree as you had it when you were last here.
static func learn(g) -> void:
	if grown and not g.tree.loaded: g.tree.load_from(grown)
	g.tree.loaded = true
func _recall() -> void:
	key = Places.ALL.keys()[0]
	if game.bot or not FileAccess.file_exists(KEPT): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(KEPT))
	if not d is Dictionary: return
	if Places.ALL.has(d.get("at")): key = d.at
	if d.get("far") is Array: far = d.far.filter(func(p): return Places.ALL.has(p))
	if d.get("mine") is Array: mine = d.mine
	if d.get("tree") is Dictionary: grown = d.tree
	if d.get("fallen") is Array: Garrison.fallen = d.fallen
	if d.get("opened") is Dictionary: for p in d.opened: opened[p] = d.opened[p].map(func(i): return int(i))
