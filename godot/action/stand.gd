extends Node3D
## The weapons of the journey: the ten of Act 2, one in each city before the last, and the seven swords of Acts 3 and 4, one in each city from Kyoto on. Each leans on a stand of its own under a violet light, until you take it.
## What you took is in hero.weapons, so nothing more is saved. For a try from the title, where you carry every weapon anyway, it is always there.
## journey.gd and mercy.gd build it. To give a city another weapon or another place for it, change WHERE.

const Looks := preload("res://showcase/looks.gd")
const Held := preload("res://showcase/held.gd")
## City: its weapons, and where each stands, in the scene's own measure.
const WHERE := {
	"salvador": [["bow", Vector3(3, 6, -18.5)]],
	"istanbul": [["knife", Vector3(42.2, 3, -41.6)]],
	"castle": [["sword", Vector3(73.4, 93.2, -73.2)]],
	"svalbard": [["scythe", Vector3(-0.7, 2.6, 13.7)]],
	"kyoto": [["fire", Vector3(-5.9, 0, -44.1)], ["mend", Vector3(6.6, 0, 8.5)]],
	"berlin": [["volt", Vector3(6.9, 0, -69.6)], ["verdict", Vector3(-2.5, 0, 43.7)]],
	"severity": [["star", Vector3(-1.7, 0, 20.2)], ["beast", Vector3(7.6, 0, -92.1)]],
	"mercy": [["leaf", Vector3(22.5, 3, -3.4)], ["palms", Vector3(8, 3, 78)]],
	"hongkong": [["ice", Vector3(4, 118.3, -43.8)], ["twist", Vector3(-63.4, 198.3, -43.8)]],
	"cairo": [["rock", Vector3(18, 0, 70.5)], ["night", Vector3(7.7, 0, 12)]],
	"temple": [["crown", Vector3(-4, 0, -84)]],
}
const LIGHT := Color("b48cff")
const NEAR := 2.0
const WIDE := 0.62

var game
var what := ""               # the weapon
var solid := {}
var gear := Node3D.new()     # the weapon as it leans there
var beam: MeshInstance3D

static func has(city: String) -> bool: return WHERE.has(city)
## Of several stands, the one whose weapon is in reach, or null.
static func near(all: Array): return all.filter(func(s): return s.lends() != "").front() if all.any(func(s): return s.lends() != "") else null
## What the nearest one with a weapon on it says about itself.
static func hint(all: Array) -> String:
	var full: Array = all.filter(func(s): return s.gear.visible)
	full.sort_custom(func(a, b): return a.position.distance_to(a.game.hero.position) < b.position.distance_to(b.game.hero.position))
	return full[0].tip() if full else ""

## which: its place in the list of the city. at: the place in the world. to: what its front looks at. light: the column of light over it.
func build(in_game, city: String, which: int, at: Vector3, to: Vector3, light: MeshInstance3D) -> void:
	game = in_game
	what = WHERE[city][which][0]
	beam = light
	position = at
	rotation.y = atan2(to.x - at.x, to.z - at.z)
	solid = {"p": Vector2(at.x, at.z), "r": WIDE, "low": at.y - 0.3, "tall": at.y + 1.4}
	var stone: Material = Looks.toon({"tint": Color("8d88a0"), "shade": Color(0.52, 0.50, 0.70)})
	var wood: Material = Looks.toon({"tint": Color("8a5a38"), "shade": Color(0.56, 0.44, 0.62)})
	var foot := CylinderMesh.new()
	foot.top_radius = WIDE - 0.06
	foot.bottom_radius = WIDE
	foot.height = 0.5                         # half of it in the ground, which is not flat everywhere
	foot.radial_segments = 10
	_add(foot, stone, Vector3(0, -0.05, 0))
	for b in [[Vector3(-0.36, 0.72, -0.22), Vector3(0.09, 1.1, 0.09)], [Vector3(0.36, 0.72, -0.22), Vector3(0.09, 1.1, 0.09)], [Vector3(0, 1.12, -0.22), Vector3(0.90, 0.08, 0.08)]]:
		var bar := BoxMesh.new()
		bar.size = b[1]
		_add(bar, wood, b[0])
	add_child(gear)
	_lean()
	show_it(there())

func _add(m: Mesh, look: Material, at: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = look
	n.position = at
	add_child(n)

## Is the weapon still on it?
func there() -> bool: return not game.abroad or not what in game.hero.weapons
func show_it(on: bool) -> void:
	gear.visible = on
	beam.visible = on

## The parts of the weapon whose names fit, upright, with their lowest point on the stone.
func _part(whole: Mesh, fits: Callable, hand: String, at: Vector3, roll := 0.0) -> void:
	var m := MeshInstance3D.new()
	m.mesh = Held.part(whole, fits, Held.Arms.GRIP * Held.Hands.side(hand))
	m.basis = Basis(Vector3.RIGHT, -0.14) * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, PI / 2)
	m.position = at + Vector3(0, 0.20 - (Transform3D(m.basis) * m.mesh.get_aabb()).position.y, 0)
	gear.add_child(m)

func _lean() -> void:
	Held.learn()
	var model: Node = load("res://showcase/arms_%s.glb" % what).instantiate()
	var whole: Mesh = model.find_children("*", "MeshInstance3D", true, false)[0].mesh
	model.free()
	match what:
		"bow": _part(whole, func(n): return n.begins_with("bow") and n != "bow_string", "L", Vector3(0, 0, -0.02))
		"knife":
			_part(whole, func(n): return not n.ends_with("_left"), "R", Vector3(0.18, 0, 0.02), 0.12)
			_part(whole, func(n): return n.ends_with("_left"), "L", Vector3(-0.18, 0, 0.02), -0.12)
		"sword":
			_part(whole, func(n): return n.begins_with("sword"), "R", Vector3(0.24, 0, -0.02))
			_part(whole, func(n): return n.begins_with("shield"), "L", Vector3(-0.14, 0, 0.10))
		"star": _star(whole)
		_: _part(whole, func(_n): return true, "R", Vector3.ZERO)
	for m in gear.get_children():             # up to 100,000 triangles: only from close by, and without a shadow of its own
		m.visibility_range_end = 18.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## The handle leans on the bar, and the chain hangs from it down to the ball on the stone.
func _star(whole: Mesh) -> void:
	_part(whole, func(n): return n == "star_grip" or n == "star_iron", "R", Vector3(0.20, 0.62, -0.10))
	var ball := MeshInstance3D.new()
	ball.mesh = Held.part(whole, func(n): return n in ["star_ball", "star_spike"], Held.Arms.GRIP)
	ball.position = Vector3(-0.16, 0.42, 0.16)
	gear.add_child(ball)
	var top: Vector3 = gear.get_child(0).position + gear.get_child(0).basis * Vector3(0, 0, -0.21)
	var line := func(t: float) -> Vector3: return top.lerp(ball.position + Vector3(0, 0.16, 0), t) + Vector3(-0.10 * sin(PI * t), 0, 0.10 * sin(PI * t))
	var links := MultiMeshInstance3D.new()
	links.multimesh = MultiMesh.new()
	links.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	links.multimesh.mesh = Held.part(whole, func(n): return n == "star_link", Held.Arms.GRIP)
	links.multimesh.instance_count = maxi(2, int(line.call(0.0).distance_to(line.call(1.0)) * 1.08 / 0.088))
	for k in links.multimesh.instance_count:
		var n := float(links.multimesh.instance_count)
		var way: Vector3 = (line.call((k + 1) / n) - line.call(k / n)).normalized()
		links.multimesh.set_instance_transform(k, Transform3D(Held._look(way).rotated(way, PI * 0.5 * (k % 2) + 0.35), line.call((k + 0.5) / n)))
	gear.add_child(links)

# ---- the use key ----
func lends() -> String: return "Take the weapon" if gear.visible and game.hero.position.distance_to(position) < NEAR else ""
func take() -> void:
	var h = game.hero
	h.facing = atan2(position.x - h.position.x, position.z - h.position.z)
	h.velocity = Vector3.ZERO
	show_it(false)
	game.give(what)
	game.fx.ring(position + Vector3(0, 1.0, 0), Color("ffe27a"), 2.0)
	game.save()

func tip() -> String:
	var far: float = game.hero.position.distance_to(position)
	return "A weapon waits under the violet light, %d m from here." % far if gear.visible and far > 6.0 else ""
