extends Node3D
## What you carry and use up, and what beaten monsters leave on the ground.

const Dex := preload("res://action/dex.gd")
const Looks := preload("res://showcase/looks.gd")
const CHANCE := 0.35         # that a beaten monster leaves something
const NEAR := 1.5            # you pick things up when you come this close
var game
var count := {}              # item -> how many
var works := {}              # item -> seconds it still works
var dropped: Array = []      # {node, what, time}

func add(what: String, many := 1) -> void: count[what] = mini(count.get(what, 0) + many, Dex.CARRY)
func on(what: String) -> bool: return works.has(what)

## The food that wastes the least now, or "".
func best_food() -> String:
	var missing: float = 100.0 - game.hero.hp
	if missing <= 0.0: return ""
	var best := ""
	for i in Dex.ITEMS:
		if not count.has(i) or not Dex.ITEMS[i].has("heal"): continue
		if best == "": best = i
		else:
			var a: float = Dex.ITEMS[i].heal
			var b: float = Dex.ITEMS[best].heal
			if (a < b and a >= missing) or (a > b and b < missing): best = i
	return best

func food() -> int:
	var n := 0
	for i in count: if Dex.ITEMS[i].has("heal"): n += count[i]
	return n

## Uses one up. Returns why not, or "".
func take(what: String) -> String:
	if not count.has(what): return "You have none left."
	var item: Dictionary = Dex.ITEMS[what]
	var hero = game.hero
	if item.has("heal") and hero.hp >= 100.0 and not item.has("for"): return "You aren't hurt."
	if what == "candy" and game.partner.level() >= Dex.TOP: return "%s has nothing left to learn." % game.partner.kind.name
	count[what] -= 1
	if count[what] <= 0: count.erase(what)
	if item.has("heal"): hero.heal(item.heal)
	if item.has("for"): works[what] = item["for"] * (1.5 if game.tree.has("longer") else 1.0)
	match what:
		"tea": hero.stamina = 100.0
		"shell": hero.shield = maxf(hero.shield, 30.0)
		"candy": game.partner.learn(60.0)
	game.fx.ring(hero.position + Vector3(0, 0.2, 0), item.tint, 1.3)
	return ""

## A wild monster was beaten.
func leave(w) -> void:
	if randf() > CHANCE * (1.6 if "gloves" in game.hero.finds else 1.0): return
	var what: String = Dex.LEAVES[w.kind.type].pick_random()
	var n := Node3D.new()
	n.position = game.world.settle(w.position + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5)), 0.3)[0]
	for part in [["bag", 0.15, Vector3(0, 0.16, 0), Vector3(1, 0.9, 1)], ["neck", 0.055, Vector3(0, 0.31, 0), Vector3(1, 0.9, 1)], ["top", 0.085, Vector3(0, 0.37, 0), Vector3(1, 0.5, 1)]]:
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = part[1]
		m.mesh.height = part[1] * 2.0
		m.position = part[2]
		m.scale = part[3]
		m.material_override = Looks.toon({"tint": Dex.ITEMS[what].tint if part[0] != "neck" else Color("7a3b63"), "shade": Color(0.60, 0.50, 0.66)})
		n.add_child(m)
	var glow := MeshInstance3D.new()
	glow.mesh = TorusMesh.new()
	glow.mesh.inner_radius = 0.27
	glow.mesh.outer_radius = 0.31
	glow.position.y = 0.05
	glow.scale.y = 0.25
	glow.material_override = Looks.shader("glow.gdshader", {"tint": Color("ffe27a"), "power": 1.3})
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(glow)
	add_child(n)
	dropped.append({"node": n, "what": what, "time": 0.0})

func tick(dt: float) -> void:
	for i in works.keys():
		works[i] -= dt
		if works[i] <= 0.0: works.erase(i)
	for d in dropped.duplicate():
		d.time += dt
		var n: Node3D = d.node
		n.rotation.y += dt
		n.scale = Vector3.ONE * minf(d.time * 4.0, 1.0) * (1.0 + 0.06 * sin(d.time * 4.0)) + Vector3.ONE * 0.001
		if d.time < 0.5 or n.position.distance_to(game.hero.position) > NEAR or game.hero.state == "down": continue
		add(d.what)
		dropped.erase(d)
		n.queue_free()
		game.fx.burst(n.position + Vector3(0, 0.3, 0), Color("ffe27a"), 8)
		game.sound("confirm", -8.0, 1.3)
		game.tell("%s! %s." % [Dex.ITEMS[d.what].name, Dex.ITEMS[d.what].note], 3.5)
		if not game.in_fight(): game.save()

func clear() -> void:
	works.clear()
	for d in dropped: d.node.queue_free()
	dropped.clear()
