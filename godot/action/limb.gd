extends "res://action/wild.gd"
## A part of a giant that you can hit: a foot, its head on the ground, or its core. It has no life of its own; giant.gd says where it is and what a blow does.

var giant
var part := ""
var on := false              # can be hit now

func _ready() -> void:
	species = giant.species
	lv = 0
	state = "chase"
	timer = 9.0

func _notification(what: int) -> void: if what == NOTIFICATION_PREDELETE and is_instance_valid(body): body.free()

func setup(g, name_: String, title: String, type: String, life: float, wide: float) -> void:
	giant = g
	game = g.game
	part = name_
	kind = {"name": title, "type": type, "hp": life, "radius": wide, "rest": 1.0}
	hp = life
	radius = wide

func alive() -> bool: return on
func fighting() -> bool: return on
func napping() -> bool: return false
func catchable() -> bool: return false
func may_be_caught() -> bool: return false
func rivals(_o) -> bool: return false
func height() -> float: return 4.6
func middle() -> float: return 1.3
func worth() -> float: return 0.0
func reset() -> void: pass
func wake() -> void: pass
func knock(_damage: float, _push: Vector3) -> void: pass

func tick(dt: float) -> void: white = maxf(white - dt * 7.0, 0.0)

func hurt(damage: float, _push: Vector3, how: Dictionary) -> void:
	if not on: return
	damage *= game.lit(self) / giant.tough
	var tint := Color("ffe27a") if how.get("crit", false) else Color.WHITE
	if how.type != "":
		var m: float = Dex.power(how.type, kind.type)
		if how.get("breaks", false): m = maxf(m, 1.0)
		damage *= m
		if m != 1.0: tint = Color("ffa03a") if m > 1.0 else Color("a9bccb")
	white = 1.0
	var h: Vector3 = game.hero.position - position
	h.y = 0
	var at := position + h.limit_length(radius)      # where you see it, not deep inside
	game.fx.number(at + Vector3(0, 1.9, 0), str(roundi(damage)), tint, 1.0 if part.length() > 4 else 1.25)
	game.fx.burst(at + Vector3(0, middle(), 0), Dex.TINT[how.type] if how.type != "" else Color("fff0c0"))
	game.sound("hit_normal" if part != "core" else "hit_super", -5.0, randf_range(0.7, 0.85))
	giant.struck(self, damage)
