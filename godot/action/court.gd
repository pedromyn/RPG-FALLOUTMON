extends "res://action/yard.gd"
## The square in the home of a faction, where its leader waits for you. You are carried there from the last city that faction holds, once its post there has fallen (journey.gd), and back when it is over.
## Nobody has to come here: only the two endings with a story of their own ask for it (vows.gd). Beaten, you forgive or kill them. Whom you have beaten is kept in Journey.led.

const Places := preload("res://action/places.gd")
const Place := preload("res://action/place.gd")
const Garrison := preload("res://action/garrison.gd")
const Arena := preload("res://action/arena.gd")
const Soldier := preload("res://action/soldier.gd")
const WHO := {"asc": preload("res://action/champion.gd"), "res": preload("res://action/general.gd"), "con": preload("res://action/archmage.gd")}
const NAMES := {"asc": "The Champion", "res": "The General", "con": "The Archmage"}
const TITLES := {"asc": "The Champion, who carries no magic", "res": "The General, who gives the order", "con": "The Archmage, who speaks for the child"}
## What it says at the place in the city that brings you here.
const CALLS := {"asc": "Answer the Champion's challenge", "res": "Answer the General's summons", "con": "Answer the Archmage's invitation"}
const HELLO := {
	"asc": ["You broke my people at the gate. Good. They'll get up stronger, or they won't get up.", "I was born without a spark of magic. Everything I have, I took with these.", "No guards. No tricks. Show me what you are."],
	"res": ["Stand up straight. You're in the last clean place in the world.", "I had three children. People with gifts like yours were showing off. That was all it took.", "I will put the world back as it was. Without you in it."],
	"con": ["Welcome to the academy. The holy child saw you coming. I tell people what it sees.", "You are so tired, and so alone. We could take that from you.", "No? Then the child will have seen this, too."]}
const BYE := {
	"asc": ["Ha... So that's how it feels, from down here.", "The strongest stands highest. That was my rule, so I'll live by it. The Ascendants won't follow me now.", "Go on, then. Finish it, or don't. I'm too tired to choose."],
	"res": ["Hold your fire. All of you. Hold your fire.", "I know every one of their names, and I couldn't tell you any more what their voices were like.", "The city will land. What you do with me now, you do in front of my children."],
	"con": ["It never said a word, you know. The child. Not one, in all these years.", "Someone had to say what people needed to hear. He told me it was kindness.", "I am so afraid for them. There. Now somebody knows. Do what you came for."]}
const PRIZE := ["broth", "broth", "tea", "candy", "sugar"]
const CROWD := {"asc": ["asc_common", "asc_brute", "asc_seer", "asc_common"], "res": ["res_common", "res_elite", "res_common", "res_engineer"], "con": ["con_common", "con_singer", "con_veiled", "con_common"]}
const NEAR := 7.0            # so close they speak to you

var city := ""               # the place of places.gd you came from
var key := ""                # which court
var about := {}
var side := ""               # asc, res or con
var lord                     # the leader
var place
var crowd: Array = []
var gate: MeshInstance3D
var greeted := false
var asked := false
var won := false
var left := 0.0

func folk() -> Array: return []
func town() -> String: return about.name
func strength() -> int: return about.level
func start() -> Vector3: return place.start()
func counts() -> bool: return game.abroad

func _ready() -> void:
	species = "court"
	key = Places.court_of(city)
	about = Places.COURTS[key]
	side = about.faction
	game.dark = 1.0
	Place.AT = Place.FAR - about.at               # the middle of the square lies at height 0
	game.world.enter(key)
	place = game.world.place
	place.ring = about.wide
	super()
	game.dark = 1.0
	game.hero.facing = PI
	game.hero.safe = 1.0
	lord = WHO[side].new()
	lord.game = game
	lord.species = about.who
	lord.lv = strength()
	lord.heart = Place.FAR
	lord.wide = about.wide
	lord.position = place.goal()
	lord.route = [lord.position]
	game.add_child(lord)
	game.wilds.append(lord)
	_edge()
	_crowd()
	gate = load("res://action/journey.gd").lamp(self, start(), Color("5a9ab8"))
	game.tell("%s. %s waits in the middle of the square." % [about.name, NAMES[side]], 5.0)
	if not game.abroad: return
	game.save()

func _lead() -> void:
	for m in game.partner.team: game.partner.xp[m] = maxf(game.partner.xp.get(m, 0.0), Dex.xp_for(strength()))

## Where the square ends.
func _edge() -> void:
	var m := MeshInstance3D.new()
	m.mesh = load("res://action/giant.gd")._wall()
	m.scale = Vector3(about.wide, 1.4, about.wide)
	m.position = Place.FAR
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.albedo_color = Color({"asc": "ff4a44", "res": "5cc8ff", "con": "ffd87a"}[side], 0.20)
	m.material_override = glow
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)

## Some of their people watch from the edge.
func _crowd() -> void:
	for i in CROWD[side].size():
		var b := Soldier.new()
		b.species = CROWD[side][i]
		add_child(b)
		var a: float = PI + [-0.95, -0.45, 0.45, 0.95][i]
		b.position = place.settle_free(Place.FAR + Vector3(sin(a), 0, cos(a)) * (about.wide + 2.2))
		b.rotation.y = a + PI
		b.clock = i * 1.7
		crowd.append(b)

func tick(dt: float) -> void:
	var h: Vector3 = game.hero.position
	for b in crowd: b.animate(dt)
	gate.visible = not lord.on
	gate.material_override.albedo_color.a = 0.24 + 0.08 * sin(game.clock * 1.6)
	if lord.beaten:
		if not won: _won()
		elif undecided() and left > 0.5 and not game.more_to_say() and game.speech.get("time", 0.0) < 4.0 and game.grove.mode == "": game.grove.open("judge", Garrison.FACTION[side])
		left += dt
		return
	if lord.on or game.over: return
	if not greeted and h.distance_to(lord.position) < NEAR:
		greeted = true
		game.talk(NAMES[side], HELLO[side])
	elif greeted and not asked and not game.more_to_say(): asked = true

func _won() -> void:
	won = true
	for s in game.shots: s.queue_free()
	game.shots.clear()
	game.tricks.clear()
	game.sound("round", -2.0, 0.8)
	game.talk(NAMES[side], BYE[side])
	var J = game.Giants["journey"]
	if not side in J.led: J.led.append(side)
	game.hero.heal(100.0)
	if not game.abroad: return
	game.give_all(PRIZE)
	for m in game.partner.team: game.partner.xp[m] = game.partner.xp.get(m, 0.0) + Dex.step_up(game.partner.level(m))
	game.save()

## You have heard them out: forgive or kill (vows.gd). grove.gd shows the choice.
func _judged(how: String) -> void:
	var f: String = Garrison.FACTION[side]
	if how == "killed":
		lord.visible = false
		game.fx.puff(lord.position + Vector3(0, 0.9, 0), Color("fff3dc"), 0.5, 16)
		game.fx.ring(lord.position + Vector3(0, 0.2, 0), game.vows.TINT[f], 5.0)
		game.sound("end_defeat", -4.0, 0.8)
		for b in crowd: b.visible = false
		game.tell("%s is dead. Nobody in the square says a word." % NAMES[side], 6.0)
	else:
		game.sound("end_victory", -4.0)
		game.talk(NAMES[side], game.vows.SPARED[f])
func undecided() -> bool: return won and game.abroad and not game.vows.judged.has(Garrison.FACTION[side])

func hears(_who: String) -> bool: return true                 # nobody is far away here

# ---- the use key ----
func lends() -> String:
	if lord.on or game.in_fight() or game.more_to_say() or undecided(): return ""
	var h: Vector3 = game.hero.position
	if won or h.distance_to(start()) < 3.0 and left == 0.0 and not (h.distance_to(lord.position) < 4.0): return "Go back to " + Places.ALL[city].name
	if h.distance_to(lord.position) < 4.5: return "Fight " + _the(NAMES[side])
	return ""
static func _the(n: String) -> String: return n.replace("The ", "the ")

func use() -> bool:
	var what := lends()
	if what.begins_with("Fight "):
		game.speech = {}
		greeted = true
		lord.begin()
	elif what != "": _back()
	return what != ""

func _back() -> void:
	var J = game.Giants["journey"]
	J.key = city
	J.beside = J.summons_at(city)
	J.from_end = false
	game.try_giant("journey")

func leave() -> void:
	for w in [lord] + (lord.crew if lord.get("crew") != null else []): _remove(w)
	if game.world.place: game.world.place.leave()
	Place.AT = Place.FAR
	super()

func keep() -> Dictionary: return game.Giants["journey"].kept(city)

func bars(hud) -> void:
	if not lord.on: return
	hud.say(Vector2(hud.size.x * 0.5, 42), TITLES[side], 24, hud.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	hud.bar(Rect2(hud.size.x * 0.5 - 260, 54, 520, 16), maxf(lord.hp, 0.0) / lord.kind.hp, Color("a9bccb") if lord.turning() else {"asc": Color("e8543c"), "res": Color("4aa8e8"), "con": Color("e8b84a")}[side])
	if not lord.second: hud.draw_rect(Rect2(hud.size.x * 0.5 - 1.5, 54, 3, 16), hud.CREAM)

func tip() -> String:
	if not lord.on: return ""
	match lord.move if lord.state in ["wind", "act"] else "":
		"dare": return "He wants you to hit him. Don't, and he drops his guard."
		"rush": return "Step aside. At the edge of the square he runs into the wall."
		"quake": return "Roll through each wave."
		"salute": return "Only the light of a doorway keeps you safe!"
		"volley": return "The city fires in lanes, and then between them."
		"lunge": return "Her thrust leaves a cut behind. Get off the line."
		"eclipse": return "Close to her you are safe. Then get away." if lord.second else "Close to her you are safe."
		"sign": return "The middle of the star is free, but not for long." if lord.second else "The middle of the star is free."
		"choir": return "Their hymn heals her. Stop the singers."
	return ""

func card(hud) -> void:
	hud._card("You were knocked out", ["%s had %d%% left" % [NAMES[side], ceili(maxf(lord.hp, 0.0) / lord.kind.hp * 100.0)], "", "Every attack is drawn on the ground first: roll through it.", "Nobody makes you fight here. The way back stands where you came in."], "R: try again      B: back to the title")
