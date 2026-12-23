extends Node3D
## Someone to battle. A trainer waits at their place. When you accept, they send out one monster after another and fight beside them.
## WHO lists them: `look` is a person in person.gd.

const Person := preload("res://showcase/person.gd")
const Dex := preload("res://action/dex.gd")
const TOUGH := 1.15          # their monsters have this much more health than wild ones of the same level
const BITE := 1.0            # and hit this much harder
const TOGETHER := 5          # from this level on, the last two come out together
const SEEN := 9.0            # they call out to you from this far
var game
var id := ""
var about: Dictionary
var body := Person.new()
var facing := 0.0
var turn := 0.0              # how they stand when you are away
var team: Array = []         # their monsters
var out := -1                # which one fights now
var wait := 0.0              # until the next one comes out
var order := 0.0             # until the next order
var greeted := false
var asked := false
var beaten := false
var fighter = null           # the trainer in the battle, beside the monsters
var post: Vector3            # where they wait for you
var solid: Dictionary
var fresh := true            # ready for a battle; after one they rest until you do

func _ready() -> void:
	body.who = about.look
	facing = turn
	add_child(body)
	post = position
	solid = {"p": Vector2(position.x, position.z), "r": 0.34, "tall": position.y + 1.0}
	game.world.solids.append(solid)

func label() -> String:
	if asked: return "Battle " + about.name
	if beaten and fresh: return "Ask %s for a rematch" % about.name
	return "Talk to " + about.name

func talk() -> void:
	if asked: return begin()
	if beaten and not fresh: return game.speak(about.name, about.after, 6.0)
	asked = true
	if beaten: game.speak(about.name, "Again? With pleasure!", 5.0)
	else: game.talk(about.name, about.hello)

func begin() -> void:
	asked = false
	game.bout = self
	out = -1
	order = 6.0
	game.speak(about.name, about.go, 2.5)
	game.sound("round", -4.0)
	for w in team: w.visible = false
	wait = 0.7
	_step_in()

## The trainer fights too, with a weapon and the moves in wild.gd.
func _step_in() -> void:
	solid.p = Vector2(INF, INF)
	body.visible = false
	game._wild(about.look, about.lv, [position], facing)
	fighter = game.wilds[-1]
	fighter.trainer = self
	fighter.might *= 0.65
	fighter.wake()
	fighter.cooldown = 1.6

func _step_out() -> void:
	if fighter == null: return
	position = fighter.position
	facing = fighter.facing
	fighter._clear_marks()
	fighter.out = true
	fighter.visible = false
	game.wilds.erase(fighter)
	if game.locked == fighter: game.locked = null
	get_tree().create_timer(5.0).timeout.connect(fighter.queue_free)      # what it threw may still be in the air
	fighter = null
	body.visible = true
	body.play("Idle", 0.0)
	solid.p = Vector2(position.x, position.z)

## Back to where they usually stand, and whether they are on the way.
func _walk_home(dt: float) -> bool:
	var d := post - position
	d.y = 0
	if d.length() < 0.15: return false
	position = game.world.settle(position + d.limit_length(2.6 * dt), 0.34)[0]
	if game.hero.position.distance_to(post) > 24.0: position = post
	facing = lerp_angle(facing, atan2(d.x, d.z), 1.0 - exp(-8.0 * dt))
	solid.p = Vector2(INF, INF) if d.length() > 0.4 else Vector2(post.x, post.z)
	return true

func _up() -> Array: return team.slice(0, out + 1).filter(func(w): return w.alive())

## The next monster steps before its trainer.
func _send() -> void:
	out += 1
	var w = team[out]
	position = fighter.position
	var d: Vector3 = game.hero.position - position
	d.y = 0
	w.reset()
	w.position = game.world.settle(position + d.normalized().rotated(Vector3.UP, 0.0 if _up().is_empty() else 0.9) * 1.9, w.radius)[0]
	w.home = w.position
	w.out = false
	w.facing = atan2(d.x, d.z)
	w.body.hop = 1.2
	w.wake()
	game.fx.puff(w.position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 10)
	_shout("Go, %s!" % w.kind.name)

func _shout(text: String) -> void:
	game.fx.number((fighter.position if fighter else position) + Vector3(0, 2.2, 0), text, Color("ffe9a8"), 0.9)

## Everyone back beside the trainer.
func stop() -> void:
	_step_out()
	for i in team.size():
		var w = team[i]
		w.reset()
		w.out = true
		w.position = position + Basis(Vector3.UP, facing) * Vector3(-1.3, 0, 0.1)
		w.visible = i == 0
	out = -1
	wait = 0.0
	if game.bout == self: game.bout = null

func _won() -> void:
	var first := not beaten
	beaten = true
	fresh = false
	stop()
	game.sound("end_victory", -5.0)
	game.speak(about.name, about.lost, 7.0)
	if first: game.later(1.6, func():
		game.give_all(about.prize)
		game.save())
	game.save()

## You were knocked out: the trainer helps you up.
func helped() -> void:
	stop()
	game.speak(about.name, about.won, 7.0)

func tick(dt: float) -> void:
	var d: Vector3 = game.hero.position - position
	d.y = 0
	var far := d.length()
	body.visible = far < 70.0 and fighter == null
	if far > 45.0 and game.bout != self:
		if out < 0: team[0].visible = far < 70.0
		return
	var fights: bool = game.bout == self
	var goal := turn
	if far < SEEN: goal = atan2(d.x, d.z)
	facing = lerp_angle(facing, goal, 1.0 - exp(-4.0 * dt))
	body.rotation.y = facing
	if not fights and _walk_home(dt): body.play("Walk", 0.2, 1.4)
	else: body.play("Idle_Talking" if game.speech.get("who", "") == about.name and game.speech.time > 0.0 else "Idle", 0.3)
	if body.visible: body.animate(dt)
	if not fights:
		if far < SEEN and not greeted and not beaten and not game.over and not game.in_fight() and game.speech.get("time", 0.0) <= 0.0:
			greeted = true
			game.speak(about.name, about.call, 3.5)
		return
	if game.over: return
	if (game.hero.position - post).length() > 32.0:
		stop()
		game.speak(about.name, "Leaving already? I'll be here.", 4.0)
		return
	var up := _up()
	if up.is_empty():
		wait -= dt
		if wait > 0.0: return
		if out == team.size() - 1:
			if fighter.alive(): return        # one more to go: the trainer
			return _won()
		_clear_away()
		_send()
		if out == team.size() - 2 and about.lv >= TOGETHER:
			_send()
			_shout("Both of you, now!")
		wait = 1.5
		return
	order -= dt
	if not fighter.alive(): order = 9.0
	if order <= 0.0:
		order = randf_range(6.5, 9.0)
		var w = up.pick_random()
		if w.state == "chase":
			w.cooldown = 0.0
			_shout(["Now, %s!", "With me, %s!", "Don't let up, %s!"].pick_random() % w.kind.name)

func _clear_away() -> void:
	for w in team.slice(0, out + 1):
		if not w.visible: continue
		w.visible = false
		game.fx.puff(w.position + Vector3(0, 0.2, 0), Color("fff3dc"), 0.34, 9)
