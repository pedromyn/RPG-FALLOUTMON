extends Node
## The second half of "The three seeds" (vows.gd): what was never buried. Each of the three who give you a seed has lost somebody whom their faction does not mourn. You find what is left of them on the way, bury it where it belongs, and hold the place against those who will not have it.
## Something under the ground feels every one of these graves. It is Pranto (aspects/pranto.gd), and it speaks for the first time once the seeds are planted: that is the last fight before "Make something new".

const Looks := preload("res://showcase/looks.gd")
## name: who was lost. from, to: the places where the thing lies and where it is buried. of: who comes to prevent it.
const OF := {
	"ascendants": {"thing": "mask", "from": "castle", "part": 0.2, "to": "svalbard", "of": ["asc_common", "asc_seer", "asc_common"],
		"ask": ["There's one more thing. Seeds don't grow in ground where somebody lies whom nobody names.", "I had a pupil, Iska. She lost her trial in Svalbard. With us, whoever loses has never been there. I took her mask, and got as far as the village below the castle. Then I put it down and went home.", "Four eyes, and I looked away with all of them. Bring her to the place where she fell. Say her name there, loudly."],
		"wait": ["Iska's mask lies in the village below the castle. She fell in Svalbard."],
		"find": ["A white mask, face down. It is lighter than it looks.", "On the inside somebody has scratched: \"Tomorrow I'll be strong enough.\""],
		"shout": "\"We don't bury those who lose. Dig that up again!\"",
		"laid": ["Iska. She stood here, and she was afraid, and she came all the same.", "Nobody answers. But the wind stops pulling at the mask."],
		"home": "You said her name out loud. We heard of it in Istanbul, and nobody laughed. Some of us have taken off their masks.",
		"short": "Iska's mask: in the village below the castle", "bury": "Bury Iska's mask in Svalbard"},
	"restorers": {"thing": "rule", "from": "berlin", "to": "severity", "of": ["res_common", "res_engineer", "res_common"],
		"ask": ["One more thing, and this isn't in any plan either. With us nobody is dead. They are \"not yet restored\".", "My brother Teo has been standing in that list for nine years. Every spring I sign that he is still to come. He went into the wall of a house in Berlin, and it fell.", "His folding rule must still be there. Bury it in Severity, where the list hangs. I can't sign it once more."],
		"wait": ["Teo's folding rule is in Berlin. Bury it in Severity, where the list hangs."],
		"find": ["A folding rule, yellow, one joint bent. Somebody has marked the height of a child on it, year after year.", "The last mark is higher than the first one by a hand. After that there are none."],
		"shout": "\"He is on the list! Whoever is on the list comes back. Step away from there!\"",
		"laid": ["Teo. He isn't missing, and he isn't late. He is dead, and somebody misses him.", "Far away a pen crosses out a line. You couldn't say how you know."],
		"home": "I've crossed him out. It's the first true line in that whole book. Two others came afterwards and asked me for the pen.",
		"short": "Teo's folding rule: in Berlin", "bury": "Bury Teo's rule in Severity"},
	"concord": {"thing": "bell", "from": "fleet_road", "to": "blank_road", "of": ["con_common", "con_singer", "con_common"],
		"ask": ["And one more thing, please. Mim was a little monster with a bell. It always went ahead of me, so that I should hear that the way was good.", "In the fleet in the dunes I heard it ring, and then not any more. I said that Mim doesn't come back. They told me to sing: in the Concord everybody lives together, so nobody may be missing.", "The bell must still lie there. Take it up the stair of loose pages, and bury it where the wind can reach it."],
		"wait": ["Mim's bell lies in the fleet in the dunes. Bury it on the stair of loose pages."],
		"find": ["A small bell, full of sand. You shake it out.", "It rings once. Your monster looks round, as if somebody had come."],
		"shout": "\"Nobody is missing. We are all here, we are all happy. Give us that bell!\"",
		"laid": ["Mim. It went ahead, and the way was good.", "The wind finds the bell. It's a small sound, and it carries a long way."],
		"home": "I can hear the bell up here. It isn't harmony. It's better. I've cried, and nobody made me sing.",
		"short": "Mim's bell: in the fleet in the dunes", "bury": "Bury Mim's bell on the stair of loose pages"}}
## What speaks from below, after the first grave, the second and the third.
const BELOW := [
	["... One of them has let go of me. Who did that?"],
	["Another one. They let go of my hands, and lie down. I didn't know that one could do that."],
	["You give them a name, and they leave me. There are so many of them, and I hold them all.", "Come up to the Tree. I'd like to see your hands."]]
const WAKES := ["You have put something into the ground, and it lives. Nobody has ever done that here. They only ever brought me what was dead, and went away.",
	"I am all that was wept for at this Tree and never buried. I don't hate you. I only don't want you to go.",
	"Go up to the Source, and I'll hold on to you. I can't help it. Nobody has shown me how one lets go."]
const ROBBERS := [["asc_common", "res_common", "con_common"], ["asc_brute", "res_elite", "con_veiled"]]      # who comes for the seeds, in two waves

var vows
var game
var state := {}              # faction: told, have or laid
var spots := {}              # faction: where its thing or its grave is, in this place
var things := {}             # faction: the thing that lies there

## You know of it: somebody has told you.
func tell_of(f: String) -> void: if not state.has(f): state[f] = "told"
func laid() -> int: return state.values().count("laid")
func all() -> bool: return laid() == OF.size()

func lines() -> Array: return OF.keys().filter(func(f): return state.get(f) in ["told", "have"]).map(func(f): return OF[f].short if state[f] == "told" else OF[f].bury)

func enter() -> void:
	for f in state:
		var here: String = vows.place.key
		if state[f] == "told" and here == OF[f].from: _lie(f)
		elif state[f] != "told" and here == OF[f].to: _ground(f)
func leave() -> void:
	spots.clear()
	things.clear()

func _lie(f: String) -> void:
	spots[f] = vows.by_way(OF[f].get("part", 0.62), f.hash())
	things[f] = Node3D.new()
	vows.stuff.add_child(things[f])
	things[f].position = spots[f] + Vector3(0, 0.7, 0)
	things[f].add_child(thing(OF[f].thing))
	vows.place.lamp(things[f], Vector3(0, -0.7, 0), vows.TINT[f])
## Where it is to be buried, or lies already.
func _ground(f: String) -> void:
	spots[f] = vows.by_way(0.34, f.hash())
	if state[f] == "laid": _mound(f)
	else: vows.place.lamp(vows.stuff, spots[f], vows.TINT[f]).name = "Grave_" + f

## A heap of stones with the thing on top and a small light before it. It stays.
func _mound(f: String) -> void:
	var n := Node3D.new()
	vows.stuff.add_child(n)
	n.position = spots[f]
	for i in 9:
		var stone := MeshInstance3D.new()
		stone.mesh = vows.ball(0.24 if i < 8 else 0.36)
		stone.mesh.radial_segments = 7
		stone.mesh.rings = 4
		stone.scale = Vector3(1.0 + 0.2 * (i % 3), 0.62, 1.0)
		stone.position = Vector3(0, 0.12, 0.42).rotated(Vector3.UP, i * TAU / 8.0) if i < 8 else Vector3(0, 0.22, 0)
		stone.rotation.y = i * 1.7
		stone.material_override = Looks.toon({"tint": Color("b9b0c4").lerp(Color("8f86a6"), (i % 3) * 0.4), "shade": Color(0.54, 0.50, 0.74), "rim": 0.0})
		n.add_child(stone)
	var it := thing(OF[f].thing)
	it.position.y = {"mask": 0.66, "rule": 0.62, "bell": 0.56}[OF[f].thing]
	n.add_child(it)
	var l: MeshInstance3D = vows.glow(vows.ball(0.09), vows.TINT[f], 1.5)
	l.position = spots[f] + Vector3(0, 0.3, 0.75)
	var to: Vector3 = vows.place.way[vows.place.way.size() / 3] - spots[f]
	n.rotation.y = atan2(to.x, to.z)

## The mask, the folding rule or the bell, made of simple shapes.
static func thing(what: String) -> Node3D:
	var n := Node3D.new()
	var part := func(mesh: Mesh, at: Vector3, size: Vector3, c: String, turn := 0.0) -> void:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.position = at
		m.scale = size
		m.rotation.z = turn
		m.material_override = Looks.toon({"tint": Color(c), "shade": Color(0.58, 0.52, 0.76), "rim": 0.2})
		n.add_child(m)
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 8
	match what:
		"mask":
			part.call(ball, Vector3.ZERO, Vector3(0.44, 0.60, 0.18), "f6efe4")
			for x in [-1, 1]: for y in [0, 1]: part.call(ball, Vector3(x * (0.09 - 0.02 * y), 0.03 + 0.11 * y, 0.075), Vector3(0.10, 0.045, 0.05), "2a2230", x * 0.25)
			part.call(ball, Vector3(0, -0.14, 0.07), Vector3(0.05, 0.14, 0.05), "d8463c")
		"rule":
			for i in 4: part.call(BoxMesh.new(), Vector3(-0.33 + 0.22 * i, 0, 0.02 * i), Vector3(0.08, 0.54, 0.03), "f2c23a", 0.42 if i % 2 else -0.42)
		"bell":
			var cup := CylinderMesh.new()
			cup.top_radius = 0.09
			cup.bottom_radius = 0.20
			cup.height = 0.26
			cup.radial_segments = 14
			part.call(cup, Vector3.ZERO, Vector3.ONE, "e8b03c")
			part.call(ball, Vector3(0, 0.13, 0), Vector3(0.19, 0.16, 0.19), "e8b03c")
			part.call(ball, Vector3(0, -0.15, 0), Vector3(0.10, 0.10, 0.10), "7a4c34")
			part.call(ball, Vector3(0, 0.24, 0), Vector3(0.07, 0.10, 0.05), "c0503c")
	return n

# ---- the use key ----
func _near() -> String:
	var p: Vector3 = game.hero.position
	for f in spots: if state[f] != "laid" and Vector2(spots[f].x - p.x, spots[f].z - p.z).length() < 2.0 and absf(spots[f].y - p.y) < 2.2: return f
	return ""
func lends() -> String:
	var f := _near()
	if f == "" or vows.busy(): return ""
	return "Pick it up" if state[f] == "told" else {"mask": "Bury Iska's mask here", "rule": "Bury Teo's rule here", "bell": "Bury Mim's bell here"}[OF[f].thing]

func use() -> void:
	var f := _near()
	var about: Dictionary = OF[f]
	if state[f] == "told":
		state[f] = "have"
		game.fx.ring(spots[f] + Vector3(0, 0.5, 0), vows.TINT[f], 1.8)
		game.sound("confirm", -4.0, 0.8)
		things[f].queue_free()
		things.erase(f)
		spots.erase(f)
		vows.say("You", about.find)
		game.save()
		return
	game.hero.facing = atan2(spots[f].x - game.hero.position.x, spots[f].z - game.hero.position.z)
	game.tell(about.shout, 6.0)
	vows.rise(about.of, spots[f], func(): _bury(f))

## Those who wanted to prevent it are beaten.
func _bury(f: String) -> void:
	state[f] = "laid"
	var l: Node = vows.stuff.get_node_or_null("Grave_" + f)
	if l: l.queue_free()
	_mound(f)
	game.fx.ring(spots[f] + Vector3(0, 0.2, 0), vows.TINT[f], 3.4)
	game.sound("end_victory", -6.0, 0.85)
	game.tree.sway(f, 1)
	vows.say("You", OF[f].laid)
	vows.then(func(): vows.say("Something under the ground", BELOW[mini(laid(), BELOW.size()) - 1]))
	game.save()

## Before the Source, with all three there: they come to take the seeds away. Beat them, and it is planted.
func plant() -> void:
	vows.say("Engineer of the Restorers", ["Wait. Somebody has followed us, from all three sides.", "One wants them for the next fight, one for the plan, and one for the shrine. Hold them off, and we'll dig."])
	vows.then(func(): vows.rise(ROBBERS[0], vows.middle(), func():
		game.tell("Now come the strongest of each side. The first seed is in the ground already.", 6.0)
		vows.rise(ROBBERS[1], vows.middle(), vows.planted_now)))

func tick() -> void:
	for f in things: things[f].get_child(0).rotation.y = game.clock * 1.1

# ---- saving ----
func load_from(d: Dictionary) -> void:
	state = {}
	for f in d: if OF.has(f): state[f] = d[f]
