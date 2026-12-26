extends "res://action/yard.gd"
## The field on which you battle the eight trainers of Act 2, before its roads are built. Four wait at a time; V goes on to the other four.
## You lead five monsters of Act 2, and are fresh again after each battle. Nothing of it is saved.

const People := preload("res://action/people.gd")
const LEAD := ["raposiris", "leossada", "jacorte", "medulustre", "cabadalo"]
const REST := 4.0            # seconds after a battle until everybody is ready for the next
static var half := 0         # which four
var four: Array = []         # the trainers who stand here
var rest := 0.0
var won := 0

func _ready() -> void:
	species = "fellows"
	super()
	var ids: Array = People.ACT2.keys().slice(half * 4, half * 4 + 4)
	for i in ids.size():
		var a := (i - 1.5) * 0.42
		var p: Dictionary = People.ACT2[ids[i]].duplicate()
		p.at = start() + Vector3(-sin(a), 0, -cos(a)) * 24.0
		p.turn = a
		four.append(game._place_trainer(ids[i], p))
	game.tell("Trainers of Act 2. Walk up to one and press F. V: the other four.", 8.0)

func folk() -> Array: return LEAD
func _place(_m: String) -> void: pass

func onward() -> void:
	if game.bout: return
	half = 1 - half
	game.try_giant("fellows")

func lends() -> String:
	if game.bout or game.in_fight(): return ""
	var t = game._trainer()
	return t.label() if t else "Swap your monsters"

## The use key. Says whether it did something.
func use() -> bool:
	var t = game._trainer()
	if t == null or lends() == "": return false
	t.talk()
	return true

func tick(dt: float) -> void:
	if game.bout or game.over:
		rest = REST
		return
	if rest <= 0.0: return
	rest -= dt
	if rest > 0.0: return
	won = four.filter(func(t): return t.beaten).size()
	for t in four: t.fresh = true
	game.hero.hp = 100.0
	game.hero.stamina = 100.0
	game.hero.flasks = game.hero.most
	game.partner.reeling.clear()
	game.partner.grit.clear()

func leave() -> void:
	for t in four:
		t.stop()
		for w in t.team: _remove(w)
		game.world.solids.erase(t.solid)
		game.trainers.erase(t)
		t.queue_free()
	super()

func tip() -> String:
	var t: String = super()
	return "" if t.begins_with("Walk up to one of them") else t

func card(hud) -> void:
	hud._card("You were knocked out", ["Trainers beaten: %d of 4" % won, "", "This was a test. Your own game is just as you left it."], "R: try again      B: back to the title")
