extends Node3D
## The post of a faction in one of the cities of the journey: its huts and flags (showcase/outposts.gd) and the guards, who fight you together.
## Beat them all and the flags come down, for good: that is kept with the journey. You can also run past.

const Outposts := preload("res://showcase/outposts.gd")
const Wild := preload("res://action/wild.gd")
const Veil := preload("res://action/veil.gd")
const NAMES := {"asc": "The Ascendants", "res": "The Restorers", "con": "The Concord"}
const FACTION := {"asc": "ascendants", "res": "restorers", "con": "concord"}
const PRIZE := ["broth", "candy", "tea"]
const LEASH := 15.0
const NOTICE := 27.0          # so near you are told whose post it is
const SEEN := 100.0
const ROOM := 10.0            # chests and wild monsters stay this far from it
static var fallen := []       # cities whose post you have beaten

var game
var city := ""
var level := 5
var who := ""
var at := Vector3.ZERO        # where the scene of the city lies in the world
var show := Outposts.new()
var veil := Veil.new()
var guards: Array = []
var solids: Array = []
var told := false
var alarm := false

static func holds(scene: String) -> bool: return Outposts.HELD.has(scene)
static func middle(scene: String) -> Array: return Outposts.HELD[scene].posts.map(func(p): return p[0]) if holds(scene) else []

## heights: the ground under a place of the scene. block: takes something solid. lv: how strong the guards are.
func build(g, scene: String, place: Vector3, heights: Callable, block: Callable, lv := 5) -> void:
	game = g
	level = lv
	city = scene
	at = place
	who = Outposts.HELD[scene].who
	add_child(show)
	show.position = at
	var all: Array = show.put_up(scene, heights)
	for s in show.solid:
		if s[1] <= 0.0: continue
		solids.append({"p": Vector2(s[0].x + at.x, s[0].z + at.z), "r": s[1], "low": s[0].y - 0.5, "tall": s[0].y + 2.5})
		block.call(solids[-1])
	veil.over(show)
	if city in fallen:
		for c in show.cloths: c.visible = false
		return
	for e in all: _guard(e[0], e[1] + at, e[2])
	if who != "res":                              # the Restorers have their machine for this
		var e: Array = all[0]
		_guard(e[0], e[1] + at + Vector3(-1.2, 0, 2.0).rotated(Vector3.UP, e[2]), e[2] + 0.2)

func _guard(kind: String, p: Vector3, turn: float) -> void:
	var w := Wild.new()
	w.game = game
	w.species = kind
	w.lv = level
	w.faction = FACTION[who]
	w.leash = LEASH
	w.position = game.world.settle(p, 0.5)[0]
	w.route = [w.position]
	w.facing = turn
	game.add_child(w)
	w.might *= 0.55                               # there are four of them at once
	game.wilds.append(w)
	guards.append(w)

func standing() -> int: return guards.filter(func(w): return w.alive()).size()

func tick(_dt: float) -> void:
	var h: Vector3 = game.hero.position
	veil.look(true, h + Vector3(0, 1.0, 0))
	if guards.is_empty(): return
	var near := INF
	for w in guards:
		var d: float = w.position.distance_to(h)
		near = minf(near, d)
		w.body.visible = d < SEEN
	if near < NOTICE and not told:
		told = true
		game.tell("%s hold this place. %s" % [NAMES[who], "They trust you, and let you pass." if game.tree.stands(FACTION[who]) == "friend" else "Break their post, or run past."], 5.0)
	if city in fallen: return
	if standing() == 0: return _fall()
	var up: bool = guards.any(func(w): return w.fighting())
	if up and not alarm:                          # one sees you, and all of them come
		for w in guards: if w.alive() and w.state in ["calm", "look"]:
			w.called = true
			w.wake()
			w.cooldown = randf_range(0.6, 1.8)
	alarm = up

func _fall() -> void:
	fallen.append(city)
	for c in show.cloths:
		var t := create_tween().set_parallel()
		t.tween_property(c, "position:y", 1.2 if c.position.y > 3.0 else c.position.y - 4.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(c, "scale:y", 0.12, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.chain().tween_callback(c.hide)
	game.sound("round", -4.0)
	game.tell("The post has fallen. The flags come down.", 6.0)
	game.give_all(PRIZE)
	game.tree.sway(FACTION[who], -1)             # they do not forget it
	if game.giant.has_method("_keep"): game.giant._keep()

func leave() -> void:
	for s in solids: game.world.solids.erase(s)
