extends "res://action/colossus.gd"
## What the last fights before the endings share (aspects/alfim.gd, pranto.gd, ocaso.gd; Ending.BOSS says which ending has which). They are on the brink (brink.gd) and not in the city, though the level and the way back are those of the city.
## These giants are as large as they were drawn, 140 metres to a kilometre, so they stand far behind the floor and only what they strike with comes down to it. who() has two answers more: mood, that of the brink, and views, for each scene [camera at first, at the end, what it looks at at first, at the end], from the middle.

const Brink := preload("res://action/brink.gd")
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
func fighting() -> bool: return state in ["walk", "wind", "act"]
func going(m: String) -> bool: return move == m and state in ["wind", "act"]
## Not at once but a little later, if this attack still goes on by then.
func then(m: String, wait: float, what: Callable) -> void:
	var was := stats.falls as int
	game.later(wait, func(): if going(m) and stats.falls == was: what.call())

func _place() -> void:
	super._place()
	for s in props:
		props[s].global_position = seal_at(s)
		props[s].visible = limbs[s].hp > 0.0 and not state in ["down", "end", "done", "split", "fall"]

func film(cam: Camera3D, jolt: Vector3) -> void:
	var v: Array = me.views.get(state, me.views.end)
	var k := smoothstep(0.2, COME - 0.4, timer)
	cam.position = Field.AT + (v[0] as Vector3).lerp(v[1], k)
	cam.look_at(Field.AT + (v[2] as Vector3).lerp(v[3], k) + jolt)
	cam.fov = 70.0
