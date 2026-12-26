extends Node3D
## A field on which you try the monsters of Act 2, before they have a home in the game. They stand in a ring around you; go to the one you want.
## First the nine workers, then those of each city: V goes on to the next. You lead those that stand there as well, and can swap them. Nothing of it is saved. It answers the same calls as giant.gd, which uses the same field.

const Wild := preload("res://action/wild.gd")
const Tricks := preload("res://action/tricks.gd")
const Field := preload("res://action/field.gd")
const Dex := preload("res://action/dex.gd")
const FAR := 24.0
const LEVEL := 5
const AGAIN := 14.0          # a beaten one is back after this long
var game
var species := "yard"
var state := "fight"
var places := {}             # species: [monster, seconds until the next one]
var beaten := 0
static var stage := 0        # 0: the workers, then the cities in the order of Tricks.City.TOWNS

func folk() -> Array: return Tricks.WORKERS if stage == 0 else Tricks.City.TOWNS.values()[stage - 1]
func town() -> String: return "The nine workers" if stage == 0 else Tricks.City.TOWNS.keys()[stage - 1]

## On to the next ones.
func onward() -> void:
	stage = (stage + 1) % (Tricks.City.TOWNS.size() + 1)
	game.try_giant("yard")

## Where you begin.
func start() -> Vector3: return Field.AT

func _ready() -> void:
	game.world.walker(start())
	var h = game.hero
	for s in game.shots: s.queue_free()
	game.shots.clear()
	game.fires.clear()
	game.delayed.clear()
	game.tricks.clear()
	game.spot = {}
	game.locked = null
	if not game.abroad: _kit()
	game.partner.reeling.clear()
	game.partner.grit.clear()
	game.aura.clear()
	h.flasks = h.most
	h.hp = 100.0
	h.stamina = 100.0
	h.state = "move"
	h.crouched = false
	h.velocity = Vector3.ZERO
	h.safe = 1.0
	h.position = start()
	h.facing = PI
	h.body.play("Idle", 0.0)
	game.partner.position = h.position + Vector3(1.4, 0, 0.6)
	game.yaw = 0.0
	game.pitch = 0.1
	game.speech = {}
	for m in folk(): _place(m)
	game.tell("%s. Each minds its own ground, and beaten ones come back. V: the next ones." % town(), 8.0)

## What you get for a try from the title. In your own game you have what you brought.
func _kit() -> void:
	var h = game.hero
	for w in Dex.WEAPONS: if not w in h.weapons: h.weapons.append(w)
	for o in Dex.OUTFITS: if not o in h.outfits: h.outfits.append(o)
	_lead()
	game.pack.count.clear()
	for i in ["broth", "broth", "tea", "sugar", "sugar", "skewer"]: game.pack.add(i)
	if h.outfit == "coat": h.equip("plates")
	h.most = 5

## Those who stand here are also the ones you carry, as far as there is room.
func _lead() -> void:
	var q = game.partner
	for m in folk():
		if not q.has(m): q.join(m)
		q.xp[m] = maxf(q.xp.get(m, 0.0), Dex.xp_for(strength()))
	for m in folk():
		if m in q.team: continue
		var other: Array = q.team.filter(func(o): return not o in folk())
		if other.is_empty(): break
		q.swap = 0.0
		if q.team.size() >= Dex.TEAM: q.leave(other[-1])
		q.take(m)
	q.swap = 0.0
	if not q.species in folk(): q.call_out(q.team.filter(func(o): return o in folk())[0])

## How strong the monsters here are.
func strength() -> int: return LEVEL

func _spot(m: String) -> Vector3: return start() + Vector3.FORWARD.rotated(Vector3.UP, folk().find(m) * TAU / folk().size()) * FAR

func _place(m: String) -> void:
	var w := Wild.new()
	w.game = game
	w.species = m
	w.lv = strength()
	var p := _spot(m)
	w.route = [p, p + Vector3(2.4, 0, 1.2)]
	w.position = p
	w.facing = atan2(start().x - p.x, start().z - p.z)
	game.add_child(w)
	game.wilds.append(w)
	places[m] = [w, AGAIN]

func _remove(w) -> void:
	game.wilds.erase(w)
	for d in [game.tricks.ill, game.tricks.wet, game.tricks.inside]: d.erase(w)
	if game.locked == w: game.locked = null
	w.queue_free()

func tick(dt: float) -> void:
	for m in places:
		var w = places[m][0]
		if not w.out and w.state != "faint": continue
		_again(m, dt)

func _again(m: String, dt: float) -> void:
	if places[m][1] == AGAIN: beaten += 1
	places[m][1] -= dt
	if places[m][1] > 0.0: return
	_remove(places[m][0])
	_place(m)

func leave() -> void:
	for m in places: _remove(places[m][0])
	game.tricks.clear()
	queue_free()

## What the use key does here.
func lends() -> String: return "" if game.in_fight() else "Swap your monsters"
func filming() -> bool: return false
func film(_cam: Camera3D, _jolt: Vector3) -> void: pass
func use() -> bool: return false
func title(_hud) -> void: pass
func bars(_hud) -> void: pass
func space(_at: Vector3, _back: Vector3, far: float, _dt: float) -> float: return far
func room() -> float: return 0.0
func lift() -> float: return 0.0

func tip() -> String:
	for w in game.wilds: if w.alive() and game.after_you(w) and w.position.distance_to(game.hero.position) < 10.0 and game.TIPS.has(w.species): return game.TIPS[w.species]
	return "Walk up to one of them to begin. E: your monster's special."

func card(hud) -> void:
	hud._card("You were knocked out", ["You beat or caught %d of them" % beaten, "", "Every attack is drawn on the ground first: roll through it.", "This was a test. Your own game is just as you left it."], "R: try again      B: back to the title")
