extends Node3D
## The lost brother: a side quest beside the journey. A red kite in Hong Kong tells of two dragons; three scales of the lost one lie near it, one in each of three places, and each has kept something he has forgotten.
## With all three the kite pulls you up to the nest of lost clouds (Places.APART, showcase/nest_town.gd), where Nimbo is (aspects/nimbo.gd). Afterwards he goes home, if there is still somebody there: what became of Trovoada decides it.
## journey.gd makes one of these in every place and asks it first. How far it has come is kept in the saved game with the journey.

const Nest := preload("res://showcase/nest_town.gd")
const Looks := preload("res://showcase/looks.gd")
const Arena := preload("res://action/arena.gd")
const WINE := Color("e0486e")
## Where on the way through a place (ways.gd) the things lie.
const KITE := ["hongkong", 12]
const ROOF := ["hongkong", -6]
const SCALES := {"backs_road": -9, "hongkong": 97, "fleet_road": 6}
const BEDS := Vector3(-4, 9, -5)
const NEAR := 2.6
const PRIZE := ["broth", "broth", "tea", "candy", "sugar"]
const LIGHT := 400.0         # for the Tree
const LETTER := ["A red kite, caught on a lamp. Somebody has written on its cloth: \"There were two of them over our harbour. The dark one brought the thunder, and the red one the rain.\"",
	"\"One night the thunder came down on the city itself. The red one lay across our roofs and took it all. The wind carried off what was left of him.\"",
	"\"The dark one has called for him every night since. If you find a scale of the red one, hold it to your ear. His scales still know what he has forgotten.\""]
const MEMORY := {
	"backs_road": ["You hold the scale to your ear. Wind, and two voices, very young.", "\"You go first.\" \"No, you. You're the loud one.\" \"Then we'll go together. I'll count.\"", "\"You never told me how far we have to count, Trovoada.\""],
	"hongkong": ["You hold the scale to your ear. Rain on tin roofs, and people laughing.", "\"They put out bowls for my rain. When you thunder, they pull the blankets over their heads.\" \"They should. I'm terrible.\"", "\"You aren't terrible. You're only afraid that nobody will notice you.\""],
	"fleet_road": ["You hold the scale to your ear. A crash, so loud that you nearly drop it.", "\"Nimbo! Get off those roofs! I can't hold it back!\" \"I know. Let go. It's only you, after all.\"", "\"... Who was that just now? Somebody called a name. It was a nice name.\""]}
const PULL := "The three scales pull at your hand, all of them upwards. The red kite is flying again, high up on the roof of Hong Kong."
const HOLLOWS := ["Two hollows side by side, coiled like those who lay in them. One is full of red scales.", "In the other it still crackles a little. Nobody has slept there for a very long time.", "Whatever the wind ever lost lies around here. He has gathered all of it, and he doesn't know what he is looking for."]
const FIRST := "You smell of rain. No, that's me, isn't it? I was the rain."
const END := {
	"calls": ["Somebody down there is calling a name. It's mine. I had forgotten that it was mine.", "That's my brother. He only shouts like that when he's afraid. Go to him, little one. I'll come along, as rain."],
	"sleeps": ["My brother called a name every night, and I thought: poor fellow, whoever that is. And now it's quiet. Is he asleep?", "Then I'll lie down beside him, as I always did. And this time I'll do the counting."],
	"gone": ["It's so quiet. He always called at this hour.", "You don't have to say it. I can smell his lightning on you.", "Leave the kites where they are. One of them might still find him."]}
const SHORT := {"backs_road": "on the backs of the koi", "hongkong": "high up in Hong Kong", "fleet_road": "where the dunes begin"}

static var step := ""         # "", asked, sky (you may go up), home (it is over)
static var scales: Array = [] # the places whose scale you have
static var warm := false      # you were told in Hong Kong that he is there

var journey
var game
var things := {}              # what: [node, place, lamp]
var brother: Node3D = null
var clock := 0.0

func build(of) -> void:
	journey = of
	game = of.game
	if journey.key == "nest":
		things.beds = [null, journey.place.floor_.stand(BEDS) + journey.place.AT, null]
		if step != "home" and "nimbo" in journey.settled: _home()
		return
	if journey.key == KITE[0]:
		if step in ["", "asked"]: _put("kite", KITE[1], _kite(), step == "")
		elif step == "sky": _put("roof", ROOF[1], _kite(), true)
		else: _beside()
	if step in ["asked", "sky"]: _scale()

## Where you stand when you come down from the nest.
static func landing() -> Vector3:
	var way: Array = load("res://action/ways.gd").ALL[ROOF[0]]
	return way[way.size() + ROOF[1]]

func _scale() -> void: if SCALES.has(journey.key) and not journey.key in scales and not things.has("scale"): _put("scale", SCALES[journey.key], _shell(), true)

func _put(what: String, on: int, node: Node3D, lit: bool) -> void:
	var way: Array = journey.way
	var i := on if on >= 0 else way.size() + on
	var rng := RandomNumberGenerator.new()
	rng.seed = what.hash()
	var p: Vector3 = journey._beside(way[clampi(i, 0, way.size() - 1)], rng, 1.6, 4.0)
	add_child(node)
	node.position = p
	things[what] = [node, p, journey.lamp(self, p, WINE) if lit else null]

func _kite() -> Node3D:
	var from = Nest.new()
	from._kite()
	var n := Node3D.new()
	var kite := Node3D.new()
	n.add_child(kite)
	for part: String in ["kite", "kite_two", "kite_tail"]:
		var m := MeshInstance3D.new()
		m.mesh = from.parts[part]
		m.material_override = Looks.toon({"tint": Color("fbeee0") if part == "kite_two" else Color("a02850"), "shade": Color(0.66, 0.58, 0.84), "rim": 0.0}, true)
		kite.add_child(m)
	from.free()
	kite.position = Vector3(0, 4.4, 0)
	kite.scale = Vector3.ONE * 0.9
	var line := MeshInstance3D.new()
	line.mesh = BoxMesh.new()
	line.mesh.size = Vector3(0.03, 4.4, 0.03)
	line.position.y = 2.2
	line.material_override = Looks.toon({"tint": Color("fff4e4")}, false)
	n.add_child(line)
	return n

func _shell() -> Node3D:
	var n := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = 0.5
	m.mesh.height = 1.0
	m.mesh.radial_segments = 6
	m.mesh.rings = 4
	m.scale = Vector3(0.8, 1.0, 0.16)
	m.position.y = 1.0
	m.material_override = Looks.toon({"tint": Color("a02850"), "shade": Color(0.56, 0.54, 0.82), "gloss": 0.7, "rim": 0.45}, true)
	n.add_child(m)
	return n

## He has gone home, and sleeps next to his brother.
func _beside() -> void:
	if fate() == "gone": return
	var me: Dictionary = Arena.about(KITE[0])
	brother = Arena.laid("nimbo", me.at + Vector3(-9, 0, 15))
	journey.place.add_child(brother)
	brother.rotation.y = 0.5
	if warm: return
	warm = true
	game.later(5.0, func(): if is_instance_valid(self): game.tell("It is raining softly on the upper roofs. People have put out bowls.", 7.0))

## What has become of Trovoada: calls, sleeps or gone.
func fate() -> String:
	if game.tree.fate("binah") == "destroyed": return "gone"
	return "sleeps" if "trovoada" in journey.settled else "calls"

func _home() -> void:
	step = "home"
	var how := fate()
	if how != "gone" and journey.lair:
		var t := create_tween()
		t.tween_interval(9.0)
		t.tween_property(journey.lair, "position", journey.lair.position + Vector3(-60, 90, -160), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(journey.lair.hide)
	_say.call_deferred("Nimbo", [FIRST] + END[how])
	if not game.abroad: return
	game.give_all(PRIZE)
	game.tree.shine(LIGHT)

func _say(who: String, lines: Array) -> void: game.talk(who, lines)
func hears(who: String) -> bool: return who in ["The red kite", "A red scale", "The hollows", "Nimbo"]

## What stands at the right of the screen.
func lines() -> Array:
	match step:
		"asked": return ["The lost brother: %d of 3 scales" % scales.size()] + SCALES.keys().filter(func(k): return not k in scales).map(func(k): return SHORT[k])
		"sky": return ["The lost brother: follow the kite from the roof of Hong Kong" if journey.key != "nest" else "The lost brother: wake Nimbo"]
	return []

## What is marked on the map: the thing you are to find here.
func goal() -> Vector3:
	if step == "sky" and journey.key == "nest": return Arena.near("nest") + journey.place.AT
	for what in things: if things[what][2]: return things[what][1]
	return Vector3.INF

func tick(dt: float) -> void:
	clock += dt
	for what in things:
		if things[what][0] == null: continue
		var n: Node3D = things[what][0].get_child(0)
		if what == "scale": n.rotation.y = clock * 1.4
		else:
			n.rotation = Vector3(-0.3 + 0.08 * sin(clock * 1.7), 0.5 * sin(clock * 0.6), 0.16 * sin(clock * 1.1))
			n.position.x = 0.35 * sin(clock * 1.1)
		if things[what][2]: things[what][2].material_override.albedo_color.a = 0.24 + 0.08 * sin(clock * 1.6)

# ---- the use key ----
func _near() -> String:
	for what in things: if things[what][1].distance_to(game.hero.position) < (5.0 if what == "beds" else NEAR): return what
	return ""
func lends() -> String: return {"kite": "Read what is written on the kite", "scale": "Hold the scale to your ear", "roof": "Hold on to the kite", "beds": "Look at the two hollows"}.get(_near(), "")

func use() -> void:
	match _near():
		"kite":
			game.talk("The red kite", LETTER)
			if step == "":
				step = "asked"
				_drop("kite", false)
				_scale()
		"scale":
			scales.append(journey.key)
			var said: Array = MEMORY[journey.key].duplicate()
			game.sound("confirm", -4.0, 0.7)
			game.fx.ring(things.scale[1] + Vector3(0, 0.6, 0), WINE, 2.4)
			_drop("scale", true)
			if scales.size() == SCALES.size():
				said.append(PULL)
				step = "sky"
				if journey.key == KITE[0]:
					if things.has("kite"): _drop("kite", true)
					_put("roof", ROOF[1], _kite(), true)
			game.talk("A red scale", said)
		"roof":
			journey.key = "nest"
			journey.rested = ""
			journey.from_end = false
			game.try_giant("journey")
			return
		"beds": game.talk("The hollows", HOLLOWS)
	journey._keep()

func _drop(what: String, all: bool) -> void:
	if things[what][2]: things[what][2].queue_free()
	things[what][2] = null
	if not all: return
	things[what][0].queue_free()
	things.erase(what)

# ---- what is remembered ----
static func kept() -> Dictionary: return {"step": step, "scales": scales, "warm": warm}
static func load_from(d: Dictionary) -> void:
	step = d.get("step", "")
	scales = d.get("scales", []).duplicate()
	warm = d.get("warm", false)
