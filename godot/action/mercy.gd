extends "res://action/yard.gd"
## A visit to the city of Mercy, from the title. You walk through the whole town, up the stair round the willow and over the footbridges; some of the monsters of Act 2 roam there. Nothing of it is saved.
## The willow lets drops of light fall near you. Catch one: it heals you, and turns into a small animal of light that swims along with you.

const Willow := preload("res://action/willow.gd")
const SIGN := Willow.AT + Vector3(-15.0, 3, 34.5)       # here monsters are exchanged
## Who roams where: direction from the trunk, how far from it, and how high the ground is there.
const HOMES := {"tabuleira": [-0.30, 189.0, 3.0], "varalti": [0.45, 189.5, 3.0], "acendelume": [0.95, 189.0, 3.0], "guaxinistro": [-0.95, 189.0, 3.0], "mordogosta": [0.30, 117.5, 11.0], "ratola": [-0.34, 117.5, 11.0], "raposiris": [0.32, 82.0, 20.0], "postigo": [-0.34, 82.0, 20.0], "fotocorvo": [0.0, 48.0, 29.0]}
const LV := 24              # between the places before and after it in places.gd
const EVERY := 4.5           # seconds between two drops
const FALL := 5.0            # how long one falls
const MOST := 6              # animals that go with you
const GIFTS := [["broth", "sugar"], ["broth", "tea"], ["skewer", "sugar"], ["broth", "broth"], ["tea", "sugar"]]
## Mercy lies on the journey (journey.gd): over the south bridge you came from the field of swords, from the west shore the koi leave.
const Journey := preload("res://action/journey.gd")
const SHORE := Willow.AT + Willow.TREE + Vector3(-0.932 * 187.0, 3, 0.362 * 187.0)
const Arena := Journey.Arena
const KEY := "mercy"
var key := KEY
var lair: Node3D = null      # the giant that sleeps on the square
static var from_end := false # you came back over the koi
var drops: Array = []        # node, where it lands, seconds
var school: Array = []       # the animals that follow you
var next := 2.0
var caught := 0
var chests: Array = []       # place, turn, lid, open
var clock := 0.0
var arms: Array = []                     # the stands with the weapons this city keeps
var post := Journey.Garrison.new()      # the Restorers have one here too

func _ready() -> void:
	species = "mercy"
	super()
	game.hero.safe = 2.0
	_chests()
	add_child(post)
	var w = game.world.willow
	post.build(game, "willow_town", Willow.AT, func(p): return w._stand(p), w.block, strength())
	if not "mercy" in Journey.far: Journey.far.append("mercy")
	for i in Journey.Stand.WHERE[KEY].size():
		var at: Vector3 = game.world.settle(Willow.AT + Journey.Stand.WHERE[KEY][i][1], 0.4)[0]
		var s := Journey.Stand.new()
		add_child(s)
		s.build(game, KEY, i, at, Willow.START, Journey.lamp(self, at, Journey.Stand.LIGHT))
		w.block(s.solid)
		arms.append(s)
	Journey.lamp(self, start_south(), Color("5a9ab8"))
	Journey.lamp(self, _shore(), Color("ffe2a0"))
	from_end = false
	_lair()
	Journey.beside = null
	Journey.rested = ""
	game.save()
	game.tell("The city of Mercy. Catch the drops of light that fall from the willow.", 8.0)

func _giant() -> String: return "" if Arena.about(KEY).who in Journey.settled else Arena.about(KEY).who
func _lair() -> void:
	if game.tree.fate(game.tree.GIANTS[Arena.about(KEY).who]) == "destroyed": return
	lair = Arena.asleep(KEY)
	add_child(lair)
	lair.position += Willow.AT
	if _giant() != "": Journey.lamp(self, Arena.near(KEY) + Willow.AT, Color("ff5a4a"))
func crumble() -> void:
	if lair == null: return
	var t := create_tween()
	t.tween_property(lair, "position:y", lair.position.y - 30.0, 4.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_callback(lair.queue_free)
	lair = null
	game.shake(0.5)
	game.sound("attack_stone", -2.0, 0.5)

func start() -> Vector3:
	if Journey.beside != null: return game.world.settle(Journey.beside + Willow.AT, 0.32)[0]
	return _shore() if from_end else Willow.START
func start_south() -> Vector3: return game.world.settle(Willow.START + Vector3(0, 0, 8), 0.4)[0]
func _shore() -> Vector3: return game.world.settle(SHORE, 0.5)[0]
## Where your saved game goes on.
func keep() -> Dictionary: return Journey.kept("mercy")
func _keep() -> void: game.save()
func onward() -> void: _go("backs_road", false)
func _go(to: String, back: bool) -> void:
	Journey.key = to
	Journey.from_end = back
	game.try_giant("journey")
func folk() -> Array: return Tricks.WORKERS
func strength() -> int: return LV

func _spot(m: String) -> Vector3:
	var o: Array = HOMES[m]
	return game.world.settle(Willow.AT + Willow.TREE + Vector3(sin(o[0]) * o[1], o[2], cos(o[0]) * o[1]), 0.5)[0]

func tick(dt: float) -> void:
	super(dt)
	post.tick(dt)
	clock += dt
	next -= dt
	var h = game.hero
	if next <= 0.0:
		next = EVERY
		_drop()
	for d in drops.duplicate():
		d[2] -= dt
		d[0].position = d[1] + Vector3(0.5 * sin(clock * 2.0), 0.9 + 22.0 * maxf(d[2], 0.0) / FALL, 0)
		var near: bool = h.position.distance_to(d[1]) < 1.7 and d[2] < 0.6
		if near: _catch(d)
		elif d[2] < -6.0:
			game.fx.burst(d[0].position, Color("ffe2a0"), 5, 1.6)
			_forget(d)
	for i in school.size():
		var a := clock * 0.9 + i * TAU / school.size()
		var to: Vector3 = h.position + Vector3(sin(a) * (1.05 + 0.15 * (i % 3)), 1.5 + 0.28 * (i % 3) + 0.15 * sin(clock * 1.7 + i), cos(a) * (1.05 + 0.15 * (i % 3)))
		var was: Vector3 = school[i].position
		school[i].position = was.lerp(to, 1.0 - exp(-3.0 * dt)) if was.distance_to(to) < 20.0 else to
		var go: Vector3 = school[i].position - was
		if go.length() > 0.002: school[i].rotation.y = lerp_angle(school[i].rotation.y, atan2(go.x, go.z), 1.0 - exp(-6.0 * dt))

func _drop() -> void:
	if drops.size() > 3: return
	var h = game.hero
	var p: Vector3 = game.world.settle(h.position + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(4.0, 9.0), 0.4)[0]
	if absf(p.y - h.position.y) > 2.5: return
	var node := Node3D.new()
	add_child(node)
	var m := MeshInstance3D.new()
	m.mesh = game.world.willow.parts["mote"]
	m.scale = Vector3.ONE * 0.8
	m.material_override = game.world.willow._glow("ffe2a0", 1.5)
	node.add_child(m)
	node.position = p + Vector3(0, 23, 0)
	drops.append([node, p, FALL])
	game.fx.ring(p + Vector3(0, 0.15, 0), Color("ffe2a0"), 1.7)

func _forget(d: Array) -> void:
	drops.erase(d)
	d[0].queue_free()

func _catch(d: Array) -> void:
	caught += 1
	game.hero.heal(12.0)
	game.fx.ring(d[0].position, Color("8ee8dc"), 1.8)
	game.fx.burst(d[0].position, Color("ffe2a0"), 14)
	game.sound("confirm", -8.0, 1.5)
	if school.size() < MOST:
		var node := Node3D.new()
		add_child(node)
		game.world.willow.put("koi", Vector3.ZERO, 0.0, 0.042 + 0.010 * (caught % 3), {}, node)
		for m in node.get_children(): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position = d[0].position
		school.append(node)
	_forget(d)

# ---- chests: one on each terrace, one before a hanging house, one at the very top ----
func _chests() -> void:
	var w = game.world.willow
	var tree: Vector3 = Willow.AT + Willow.TREE
	var spots := [tree + Vector3(sin(1.2) * 171.0, 3, cos(1.2) * 171.0), tree + Vector3(sin(-1.2) * 117.0, 11, cos(-1.2) * 117.0), tree + Vector3(sin(0.95) * 80.0, 20, cos(0.95) * 80.0), Willow.AT + w.porches[1], Willow.AT + w.lookout + (w.lookout - Willow.TREE - Vector3(0, w.lookout.y, 0)).normalized() * 6.0]
	var looks := {"chest": w._c("2c6474", w.shade), "lid": w._c("2c6474", w.shade), "bands": w._glow("ffd27a", 1.1), "lid_bands": w._glow("ffd27a", 1.1), "lock": w._glow("ffe2a0", 1.4)}
	for s: Vector3 in spots:
		var p: Vector3 = game.world.settle(s, 0.7)[0]
		var turn := atan2(tree.x - p.x, tree.z - p.z) + (0.0 if p.y > 60.0 else PI)
		var box := Node3D.new()
		add_child(box)
		box.position = p
		box.rotation.y = turn
		game.world._put(["chest", "bands"], Vector3.ZERO, 0.0, 1.1, looks, box)
		var lid := Node3D.new()
		lid.position = Vector3(0, 0.48, -0.32) * 1.1
		lid.scale = Vector3.ONE * 1.1
		box.add_child(lid)
		game.world._put(["lid", "lid_bands", "lock"], Vector3.ZERO, 0.0, 1.0, looks, lid)
		var solid := {"p": Vector2(p.x, p.z), "h": Vector2(0.57, 0.36), "a": -turn, "low": p.y - 0.3, "tall": p.y + 0.8}
		game.world.willow.block(solid)
		chests.append([p, solid, lid, chests.size() in Journey.opened.get("mercy", [])])
		if chests[-1][3]: lid.rotation.x = -1.9

func _by() -> int:
	for i in chests.size(): if not chests[i][3] and game.hero.position.distance_to(chests[i][0]) < 1.9: return i
	return -1

func lends() -> String:
	if game.in_fight(): return ""
	if _by() >= 0: return "Open the chest"
	if Journey.Stand.near(arms): return Journey.Stand.near(arms).lends()
	if _giant() != "" and game.hero.position.distance_to(Arena.near(KEY) + Willow.AT) < Journey.CALL: return "Wake %s" % Journey.NAMED[_giant()]
	if game.hero.position.distance_to(_shore()) < 3.6: return "Go on to The backs of the koi"
	if game.hero.position.distance_to(start_south()) < 3.6: return "Go back to The field of swords"
	return "Swap your monsters" if game.hero.position.distance_to(SIGN) < 4.5 else ""

## The use key. Says whether it did something.
func use() -> bool:
	var s = Journey.Stand.near(arms)
	if s and lends() == s.lends():
		s.take()
		return true
	if lends().begins_with("Wake "):
		game.try_giant(_giant(), KEY)
		return true
	if lends().begins_with("Go on"):
		_go("backs_road", false)
		return true
	if lends().begins_with("Go back"):
		_go("blades_road", true)
		return true
	var i := _by() if lends() == "Open the chest" else -1
	if i < 0: return false
	chests[i][3] = true
	if not Journey.opened.has("mercy"): Journey.opened["mercy"] = []
	Journey.opened["mercy"].append(i)
	var h = game.hero
	h.facing = atan2(chests[i][0].x - h.position.x, chests[i][0].z - h.position.z)
	h.state = "open"
	h.timer = 0.0
	h.velocity = Vector3.ZERO
	h.body.restart("Interact", 0.12, 1.4)
	game.sound("confirm", -2.0, 0.8)
	for g in GIFTS[i]: game.pack.add(g)
	var lid: Node3D = chests[i][2]
	create_tween().tween_property(lid, "rotation:x", -1.9, 0.6).set_delay(0.4)
	game.fx.ring(chests[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
	game.tell("Food for the way. %d of %d chests found." % [chests.filter(func(c): return c[3]).size(), chests.size()], 4.0)
	game.save()
	return true

func leave() -> void:
	_keep()
	for c in chests: game.world.willow.unblock(c[1])
	for s in arms: game.world.willow.unblock(s.solid)
	for s in post.solids: game.world.willow.unblock(s)
	for w in post.guards: _remove(w)
	super()

func tip() -> String:
	var t: String = super()
	if t != "Walk up to one of them to begin. E: your monster's special.": return t
	if not drops.is_empty() and school.size() < MOST: return "A drop of light! Stand where it lands."
	if clock > 25.0 and clock < 45.0 and Journey.Stand.hint(arms) != "": return Journey.Stand.hint(arms)
	return "The stairs lead up to the willow. A stair winds round its trunk." if game.stats.time < 60.0 else ""

func card(hud) -> void:
	hud._card("You were knocked out", ["Drops of light caught: %d" % caught, "", "You keep everything you found." if game.abroad else "This was a visit. Your own game is just as you left it."], "R: get up again      B: back to the title")
