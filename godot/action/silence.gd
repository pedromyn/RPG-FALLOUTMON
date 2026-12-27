extends Node
## "The fires" (vows.gd), the way to "Destroy everything": in five ways there is a hole in the air, and what speaks out of it wants the fire there put out. The first thing it takes is not the fire. Beside each stands somebody you remember from home, and you have to let go of them; then the monsters that live by that fire stand in your way.
## Once all five are out and the leaders of the three factions are beaten, you call three times before the Source. Ocaso hears it (aspects/ocaso.gd): that is the last fight before that ending.

const Monster := preload("res://showcase/monster.gd")
const Person := preload("res://showcase/person.gd")
const HOLES := ["adrift_road", "silk_road", "links_road", "fleet_road", "blank_road"]      # the ways with a hole in the air
const VOICE := [
	["...", "You hear me. Most people only hear that it has gone quiet.", "I was here before the Tree. Before the first word. There was no pain, for there was nobody it could hurt.", "They sent you away. And yet somebody is standing at that fire, waiting for you. Let go of him. Then put out the fire."],
	["You came back. People do, once they have heard how quiet it is.", "The three who lead them all want a different world. A clean one, a strong one, a gentle one. Always a world.", "There's somebody at the fire again. Let go."],
	["Whatever you plant, somebody will break. You have seen what they did with the last one.", "Let go of him, and put out the fire."],
	["Your monster doesn't like me. It has noticed that I have no smell.", "It need not come with you to the end. Let go of her, and put out the fire."],
	["One more. Then it is only the three who hold it all together, and the one place where it began.", "This one will be the hardest. It has never asked you for anything."]]
## Who stands at the fire, in the order in which you listen: what they say, and what is left of it afterwards.
const HOME := [
	{"body": "home_father", "name": "Father", "says": ["There you are. Come to the fire, it's cold out there.", "I cut that rope so that you would have something to hold on to. The other half still hangs by my door."], "gone": "Your father's voice is gone. You only know that he had one."},
	{"body": "home_potter", "name": "The potter", "says": ["I bake one loaf too many every evening. Nobody asks me why.", "We all know your step. When somebody comes down the stairs, we stop talking for a moment."], "gone": "You no longer know what that bread smelled of."},
	{"body": "rook", "name": "Rook", "says": ["I stand at my gate and tell everybody that you came through here.", "I know what you're made of. I've fought you. So turn round, and we'll forget about this."], "gone": "Somebody stood at a gate once. You can't think of his name."},
	{"body": "tamsin", "name": "Tamsin", "says": ["I've brushed them all, every single one that is waiting for you.", "They lift their heads whenever the gate creaks. What shall I tell them?"], "gone": "There was somebody who looked after them. You don't know who."},
	{"body": "atrilebre", "name": "You", "says": ["It's Atrilebre, as small as on the day we left the well.", "It lies down between me and the fire. It doesn't know what I'm about to do. It only knows that it's warm here."], "gone": "It was warm there. You have let that go, too."}]
const KEEPERS := {"adrift_road": ["jacorte", "camaleobo", "abutrono"], "silk_road": ["trilobo", "morsorvete", "lunaleia"], "links_road": ["fotocorvo", "varalti", "cabadalo"], "fleet_road": ["naufraguim", "elefenda", "coruronda"], "blank_road": ["mordogosta", "medulustre", "coruronda"]}
## What it says when one of the leaders has fallen.
const ECHO := {
	"ascendants": ["The strongest of them lies on the ground, and nothing has changed. So that is what strength was for."],
	"restorers": ["There was a plan for every stone. Listen how quiet a plan is when nobody reads it any more."],
	"concord": ["Everybody was to hold hands. Now they stand there with their hands open, and don't know where to put them."]}
const LAST := ["This is where it began, and nobody is singing. Good.", "I am only the quiet that comes before. What ends it has a name of its own, and it sleeps behind the last star.", "Call it three times. All those who still hold on to something will come and beg you not to."]
const COMES := ["It has heard you.", "It is as large as everything there is, and it is on its way to the place where you stand.", "Go up to the Source, and say what you want. It won't ask you whether you are sure."]
const BEGGARS := [["asc_seer", "res_engineer", "con_common"], ["asc_brute", "res_elite", "con_veiled"]]

var vows
var game
var dark: Array = []         # ways whose fire you have put out
var heard: Array = []        # holes you have listened to, in that order
var freed: Array = []        # and where you have let go of who stood at the fire
var won: Array = []          # and where those who live by it are beaten
var echoed: Array = []       # the leaders of whom it has spoken
var called := false          # it is coming
var calls := 0               # how often you have called, this time
var hole: Node3D = null
var memory: Node3D = null
var spoken := false          # you have listened to who stands at the fire

func ready_to_call() -> bool: return dark.size() >= HOLES.size() and vows.beaten.size() >= vows.FOLK.size()

func lines() -> Array:
	var l := []
	if heard.is_empty(): return l
	if called: return ["It is coming. Go up to the Source"]
	if ready_to_call(): return ["Call it before the Source: %d of 3" % calls]
	var here: String = vows.place.key if vows.place else ""
	if here in heard and not here in dark: l.append("Let go of who stands at the fire" if not here in freed else "Reach for the fire, through the hole" if not here in won else "Put out the fire, through the hole")
	l.append("Fires put out: %d of %d" % [dark.size(), HOLES.size()])
	return l

func enter() -> void:
	var here: String = vows.place.key
	spoken = false
	calls = 0
	if here in HOLES and not here in dark:
		var all: Array = vows.place.place.spots(6, 10.0, 30.0, 23).filter(func(p): return p.distance_to(vows.place.fire) > 9.0 and vows.graves.spots.values().all(func(o): return o.distance_to(p) > 9.0))      # not before whoever stands there, nor on a grave
		_tear((all[0] if all else game.world.settle(vows.place.fire + Vector3(4, 0, 4), 0.4)[0]) + Vector3(0, 1.5, 0), 1.0)
		if here in heard and not here in freed: _remember()
	if here == "temple" and ready_to_call() and not called: _tear(vows.middle() + Vector3(0, 2.6, 0), 2.4)
	if heard.is_empty() or called: return
	for f in vows.beaten: if not f in echoed:
		echoed.append(f)
		game.later(6.5, func(): if vows.place and not game.in_fight() and game.speech.get("time", 0.0) <= 0.0: vows.say("The silence", ECHO[f]))
		break
func leave() -> void:
	hole = null
	memory = null

func _tear(p: Vector3, size: float) -> void:
	hole = Node3D.new()
	vows.stuff.add_child(hole)
	hole.position = p
	hole.set_meta("size", size)
	for k in [[0.95, Color("f4f0ff"), 1.2], [0.90, Color("050308"), 1.0]]:       # black, with a thin white edge towards you
		var m: MeshInstance3D = vows.glow(vows.ball(k[0]), k[1], k[2])
		m.reparent(hole, false)
		if k[0] > 0.92: m.material_override = vows.rim()

## Somebody from home, as pale as you remember them.
func _remember() -> void:
	var about: Dictionary = HOME[heard.find(vows.place.key)]
	var p: Vector3 = vows.by_fire(7)
	memory = Monster.new() if about.body == "atrilebre" else Person.new()
	if memory is Monster: memory.species = about.body
	else: memory.who = about.body
	vows.stuff.add_child(memory)
	memory.position = p
	if memory is Person: memory.play("Idle", 0.0)
	_face(memory, vows.place.fire)
	_pale(memory)
	vows.block(p)
func _face(n: Node3D, to: Vector3) -> void: n.rotation.y = atan2(to.x - n.position.x, to.z - n.position.z)
## All of one colour, and the light falls through it.
func _pale(n: Node3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	mat.albedo_color = Color("fff0d2", 0.80)
	mat.rim_enabled = true
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count() if m.mesh else 0:
			var old: Material = m.get_active_material(s)
			if old is ShaderMaterial and old.shader and old.shader.resource_path.ends_with("none.gdshader"): continue
			m.set_surface_override_material(s, mat)
		if m.material_override: m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("mat", mat)

# ---- the use key ----
func lends() -> String:
	if vows.busy(): return ""
	var p: Vector3 = game.hero.position
	if memory and memory.position.distance_to(p) < 2.3: return "Let go" if spoken else "Listen to who stands there"
	if hole == null or Vector2(hole.position.x - p.x, hole.position.z - p.z).length() > (4.5 if vows.place.key == "temple" else 2.6): return ""
	var here: String = vows.place.key
	if here == "temple": return "Call it"
	if not here in heard: return "Listen"
	if not here in freed: return ""
	return "Put out the fire of this way" if here in won else "Reach for the fire"

func use() -> void:
	var here: String = vows.place.key
	match lends():
		"Listen":
			vows.say("The silence", VOICE[heard.size()])
			heard.append(here)
			game.sound("cancel", -4.0, 0.5)
			_remember()
			game.save()
		"Listen to who stands there":
			spoken = true
			_face(memory, game.hero.position)
			var about: Dictionary = HOME[heard.find(here)]
			vows.say(about.name, about.says)
		"Let go": _release()
		"Reach for the fire":
			game.tell("The monsters here live by the warmth of that fire. They won't let you.", 6.0)
			game.sound("cancel", -4.0, 0.6)
			vows.rise(KEEPERS[here], hole.position - Vector3(0, 1.5, 0), func():
				won.append(here)
				game.tell("Nobody stands before the fire any more.", 5.0)
				game.save())
		"Put out the fire of this way": _snuff()
		"Call it": _call()

func _release() -> void:
	var here: String = vows.place.key
	freed.append(here)
	var m := memory
	memory = null
	vows.unblock(m.position)
	game.fx.puff(m.position + Vector3(0, 0.9, 0), Color("fff0d2"), 0.4, 14)
	game.sound("cancel", -6.0, 0.7)
	var t := create_tween()
	t.tween_property(m.get_meta("mat"), "albedo_color:a", 0.0, 1.6)
	t.tween_callback(m.queue_free)
	game.speech = {}
	game.tell(HOME[heard.find(here)].gone, 7.0)
	game.save()

func _snuff() -> void:
	var place = vows.place
	dark.append(place.key)
	if place.rested == place.key: place.rested = ""
	place.snuff()
	game.fx.ring(hole.position - Vector3(0, 1.3, 0), Color("f4f0ff"), 7.0)
	game.shake(0.35)
	game.sound("end_defeat", -5.0, 0.7)
	_close()
	game.tell("The fire of this way is out, for good. It has become very quiet.", 6.0)
	if dark.size() == HOLES.size(): game.tree.deed("quest fires", 2)
	game.save()
func _close() -> void:
	var t := create_tween()
	t.tween_property(hole, "scale", Vector3.ONE * 0.01, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(hole.queue_free)
	hole = null

## Three times. After the first and the second, those come who would hold you back.
func _call() -> void:
	calls += 1
	game.fx.ring(vows.middle() + Vector3(0, 0.3, 0), Color("ff8a5a"), 5.0 + 3.0 * calls)
	game.shake(0.15 * calls)
	game.sound("end_defeat", -7.0, 1.0 - 0.15 * calls)
	match calls:
		1:
			vows.say("The silence", LAST)
			vows.then(func():
				game.tell("A seer, an engineer and a mage stand side by side before you. They wanted to plant something here.", 7.0)
				vows.rise(BEGGARS[0], vows.middle(), func(): game.tell("They were the ones who still hoped. Call it again.", 6.0)))
		2:
			game.tell("The last who are left of all three factions come. For once they fight on the same side.", 7.0)
			vows.rise(BEGGARS[1], vows.middle(), func(): game.tell("Nobody is left who could hold you back. Call it once more.", 6.0))
		3:
			called = true
			game.shake(0.7)
			game.music.voice("ocaso", "call", vows.middle() + Vector3(0, 6, 0), 8.0, 0.8)
			_close()
			vows.say("The silence", COMES)
			game.save()

func tick(dt: float) -> void:
	if hole and hole.is_inside_tree(): hole.scale = Vector3.ONE * float(hole.get_meta("size")) * (1.0 + 0.05 * sin(game.clock * 1.7) + 0.12 * calls)
	if memory and memory.position.distance_to(game.hero.position) < 60.0: memory.animate(dt)

# ---- saving ----
func keep() -> Dictionary: return {"dark": dark, "heard": heard, "freed": freed, "won": won, "echoed": echoed, "called": called}
func load_from(d: Dictionary) -> void:
	var ways := func(k: String) -> Array: return d.get(k, []).filter(func(w): return w in HOLES)
	dark = ways.call("dark")
	heard = ways.call("heard")
	freed = ways.call("freed")
	won = ways.call("won")
	echoed = d.get("echoed", []).duplicate()
	called = d.get("called", false)
