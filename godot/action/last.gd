extends "res://action/colossus.gd"
## What the last fights before the endings share (aspects/alfim.gd, pranto.gd, ocaso.gd; Ending.BOSS says which ending has which). They are on the brink (brink.gd) and not in the city, though the level and the way back are those of the city.
## These giants are as large as they were drawn, 140 metres to a kilometre, so they stand far behind the floor and only what they strike with comes down to it. who() has two answers more: mood, that of the brink, and views, for each scene [camera at first, at the end, what it looks at at first, at the end], from the middle.

const Brink := preload("res://action/brink.gd")
const ORDER := ["alfim", "pranto", "ocaso", "olvido", "afa", "yh", "alvor", "oco", "depois", "zenite", "sachi"]      # as V goes through them when you try them from the title (L)
var stage: Node3D
var props := {}              # what stands where a seal is

func _ground() -> void:
	if city != "":
		tough = Dex.grown(Arena.town(city).level, 0.0, 0.0246)
		fierce = Dex.grown(Arena.town(city).level, 0.0, 0.0184)
	stage = Brink.new()
	stage.mood = me.mood
	stage.build(game.world)
	game.world.walker(Field.AT)

func _ready() -> void:
	super._ready()
	for s in seals:
		var p := prop(s)
		if p == null: continue
		p.top_level = true
		add_child(p)
		props[s] = p
	_place()

func leave() -> void:
	stage.close(game.world)
	super.leave()

## What you see where a seal is, if it is not a part of the giant itself.
func prop(_s: String) -> Node3D: return null
func reach() -> float: return Brink.WIDE - 1.0
func _clear_view(_cam: Camera3D) -> void: pass
func _call_guests() -> void: pass
## What the camera does not go behind (see pillars), unless you are in the middle of it yourself.
func space(at: Vector3, back: Vector3, far: float, dt: float) -> float:
	var want := far
	var way := Vector2(back.x, back.z)
	for c in pillars():
		var to := Vector2(c[0].x - at.x, c[0].z - at.z)
		if to.length() < c[1] - 0.6: continue
		var along := to.dot(way.normalized())
		var off := absf(to.cross(way.normalized()))
		if along > 0.0 and off < c[1]: want = minf(want, maxf((along - sqrt(c[1] * c[1] - off * off)) / maxf(way.length(), 0.3) - 0.3, 1.8))
	near = want if want < near else move_toward(near, want, dt * 5.0)
	return minf(near, far)
func fighting() -> bool: return state in ["walk", "wind", "act"]
func going(m: String) -> bool: return move == m and state in ["wind", "act"]
## Not at once but a little later, if this attack still goes on by then.
func then(m: String, wait: float, what: Callable) -> void:
	var was := stats.falls as int
	game.later(wait, func(): if going(m) and stats.falls == was: what.call())

func _place() -> void:
	super._place()
	if fighting(): _aside(seals.keys())
	elif state == "down": _aside([_target()])
	for s in props:
		props[s].global_position = seal_at(s)
		props[s].visible = limbs[s].hp > 0.0 and not state in ["down", "end", "done", "split", "fall"]

## What you have to hit is solid: it pushes you and your monster out of its way.
func _aside(parts: Array) -> void:
	for s in parts:
		if not limbs[s].on: continue
		for who in [game.hero, game.partner]:
			var d := flat(who.position - limbs[s].position)
			var r: float = me.seals.get(s, me.get("wide", 3.2)) + 0.2
			if d.length() < r: who.position = game.world.settle(who.position + (d.normalized() if d.length() > 0.05 else Vector3.BACK) * (r - d.length()), 0.32)[0]

func film(cam: Camera3D, jolt: Vector3) -> void:
	var v: Array = me.views.get(state, me.views.end)
	var k := smoothstep(0.2, COME - 0.4, timer)
	cam.position = Field.AT + (v[0] as Vector3).lerp(v[1], k)
	cam.look_at(Field.AT + (v[2] as Vector3).lerp(v[3], k) + jolt)
	cam.fov = 70.0

func following() -> String: return ORDER[(ORDER.find(species) + 1) % ORDER.size()]

## In your own game the choice stays, so that you can try again.
func card(hud) -> void:
	var time := "%d:%02d" % [int(stats.time) / 60, int(stats.time) % 60]
	if state == "done": hud._card(me.end, ["Time  " + time, "Times you brought it down  %d" % stats.falls, "", "This was a test. Your own game is just as you left it."], "R: fight again      V: the next one      B: back to the title")
	else: hud._card("You were knocked out", ["Time  " + time, "It had %d%% left" % ceili(hp / life * 100.0), "", me.hint], "R: try again      B: back to the title" if city != "" else "R: try again      V: the next one      B: back to the title")
