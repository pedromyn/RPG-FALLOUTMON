extends Node3D
## The two stories beside the journey that open an ending each, and what they leave behind. docs/design.md tells them whole.
## After a leader of a faction is beaten you forgive or kill them (judge). Three forgiven lead to "Make something new", three killed to "Destroy everything"; a mixture shuts both.
## "The Knot" (Alvor, Pranto): a member of each faction gives you a thread, and Alvor opens the pocket dimension of each faction you forgave. With all of it you tie the Knot before the Source, and fight Alvor's true form.
## "The five fires" (Sachi, Ocaso): in five ways there is a hole in the air. Sachi wants you to put out the fire of that way. After the first, the third and the fifth she opens the body of a leader, and at the end you fight her.
## BOSSES names the fights: keys of game.Giants. One that is not built yet counts as won, so that the story can go on.

const Person := preload("res://showcase/person.gd")
const Garrison := preload("res://action/garrison.gd")
const Looks := preload("res://showcase/looks.gd")
const TINT := {"ascendants": Color("ff5a4a"), "restorers": Color("7fd0ff"), "concord": Color("ffd45a")}
const FIGHTS := 6            # with the Ascendants' thread, without a rest
const PARTS := 3             # of the Restorers' thread
const FLAME := 3             # blows the Concord's light can take
const HOLES := ["adrift_road", "silk_road", "links_road", "fleet_road", "blank_road"]      # the ways with a hole in the air
const GOAL := "cairo"        # where the Concord's light is to go
const BED := Vector3(0, 0, -116)      # in the impossible city, where the Knot is tied: before the square on which Vigilia lies
const LEADERS := {"ascendants": "The Champion", "restorers": "The General", "concord": "The Archmage"}
const BOSSES := {"restorers": "olvido", "ascendants": "afa", "concord": "yh", "alvor": "alvor", "sachi": "sachi", "oco": "oco", "depois": "depois", "zenite": "zenite"}
const BODIES := [["oco", 1, "ascendants"], ["depois", 3, "restorers"], ["zenite", 5, "concord"]]      # who comes out of whose body, and after how many fires
const EARLY := 2             # aspects settled until Alvor finds you
const FOLK := {
	"ascendants": {"who": "asc_seer", "name": "Seer of the Ascendants", "at": "istanbul",
		"ask": ["All four of my eyes see that you are tired. It's all right. Nobody here says it either.", "Our Champion hasn't slept since the armour closed around him. Everyone admires him. Nobody has asked him how he is. I haven't, either.", "Each of us wears a red thread, one knot for each win. Take mine. It has never held up anybody but me.", "Carry it through six fights, and do not rest in between. Then it knows what he knows."],
		"wait": ["Six fights without a rest. Then the thread knows what it's like."],
		"thank": ["It's warm. And it's shaking a little. So that's how it is for him.", "Keep the thread. When you stand before him, remember that it shook."]},
	"restorers": {"who": "res_engineer", "name": "Engineer of the Restorers", "at": "kyoto",
		"ask": ["I draw the old world every day. They think I miss the old world.", "My daughter was ill. No war, no magic. She was only ill. And I'm forgetting her face.", "Each day I draw our house, and each day one more thing is missing from it. I say I'm rebuilding the world. It's easier to say.", "There was a blue thread from her coat, wound on a frame. It broke, and three pieces of it are somewhere in this town. Would you look for them?"],
		"wait": ["Three pieces of a frame, with a blue thread on them. Here in Kyoto. They shine a little."],
		"thank": ["That's the blue. I had been drawing it too dark.", "Take the thread with you. I'd rather it held something than that I held it."]},
	"concord": {"who": "con_common", "name": "Mage of the Concord", "at": "hongkong",
		"ask": ["At the academy everyone has to look at peace. So I'll say this quietly.", "Our Archmage looks after children the whole world calls holy. Every night she sits before their door, because she's afraid she can't protect them. She has told nobody.", "This is the light from that door. Its wick is a golden thread. It has never been outside.", "Take it to the fire of Cairo, so that it sees one other light. Each blow you take makes it smaller. If it goes out, light it again at any fire."],
		"wait": ["To the fire of Cairo. If it goes out, light it again at any fire."],
		"thank": []}}
const ALVOR := {
	"meet": ["You can see me. Good. I was afraid I had come in sideways again.", "I'm called Alvor. Where I live there is one direction more than here. That's why parts of me are missing: they're only somewhere else.", "At home, every knot comes undone by itself. Nothing holds on to anything. Nobody loses anyone there, because nobody has anyone.", "The Tree won't hold much longer. I know what would hold instead, but I can't tie it. My hands undo everything. Yours don't."],
	"task": ["Three threads, one from each faction. And three who lead them, and who can't let go of something.", "You will have to fight them. They don't know another way to talk. But when they are down, you decide what happens then.", "If you forgive them, come to me. I can open the place their pain has made."],
	"restorers": ["There's a house in here, the same one without end. Something is missing from each room.", "What lives there didn't cause the pain. It was drawn to it, and took its shape.", "The engineer wants to come with you. I told her what she'll see. She has put on her coat already."],
	"ascendants": ["This one is very small. A planet with one throne on it, and a king who rules over nobody.", "He never stops. You can't fight someone who never stops, unless somebody holds him.", "Your Champion says that he is good at holding on."],
	"concord": ["A perfect garden. It has no way out, and nobody in it has ever asked for one.", "The sky there is made of feathers. Don't look at it for too long, it looks back.", "The Archmage is coming too. She left the door of the children open, for the first time."],
	"back": ["You brought back more than you took in. That doesn't happen where I'm from."],
	"night": ["Three threads, and three hands. Go to the impossible city. I'll be there before you, I only have to turn round."]}
const NIGHT := [["Engineer of the Restorers", "I've stopped drawing the house. I can tell you what she laughed about, though. It was mostly me."], ["The Champion", "I slept. Sitting up, against a wall. Somebody had put a blanket over the armour. I didn't ask who."], ["The Archmage", "I told the children that I'm afraid. The smallest one said: we know. We were waiting for you to come in."], ["Engineer of the Restorers", "Nobody has to be right tonight. Move over, there's room at the fire."],
	["Alvor", "I have watched so many worlds come undone. I have never seen anybody make room."], ["Alvor", "He sleeps behind me, the one who mourns for all of you. He can't wake while I hold the door. And I can't let go of it. I never learned how one lets go."], ["Alvor", "So you will have to do it. All of me, this time. Please don't be gentle, I would only come undone and be back."]]
const PARTING := ["So this is what it's like. Somebody has me.", "It hurts a little. I didn't know that you were all this brave.", "He's waking up. Go. And tie it well."]
const VOICE := [
	["Oh! You're looking right at me! Nobody ever does!", "I'm Sachi! I'm from outside. Not outside the city. Outside of all of it.", "I never lie, so I'll tell you at once: this world isn't real. Somebody made it up so that they need not be alone. It's very well made!", "But it keeps burning, and everybody in it hurts. These five fires hold it together. If we put them out, we can end it. The two of us, together."],
	["You came back! I counted the days. They're made up too, but I counted them.", "The three who lead everyone here hold it tightly, each a corner of it. While they live, it can't tear.", "I'm sorry. I like them. I'd still have to ask you to kill them."],
	["Look, the edges are coming off. That bush has only one side.", "I'm not doing this because I'm angry. Do you know that? I'd stay, if any of it were true."],
	["Your monster doesn't like me. It has noticed that I have no smell. It's clever, for somebody who doesn't exist.", "You exist. I'm quite sure. It's why I picked you."],
	["The last one. I'm so happy! And I feel a little ill. Is that what it's like here, all the time?", "When it's out, come to the Source. There's one more thing I have to tell you there. I won't lie about it. I've only not said it yet."]]
const SACHI := {
	"oco": ["The Champion never stopped, and his body still doesn't know that he's dead. I can use that.", "I'll fold it open, and something from outside will look in. It's all bones and eyes. It isn't evil. It's only what's left when everything ends."],
	"depois": ["The General hated whatever was new. There's somebody outside who feels just the same, but about everything.", "Her machine still stands. He'll want to wear it."],
	"zenite": ["The Archmage kept so much magic in, so that the children wouldn't be afraid of it.", "Now nobody holds it. It has wings. Oh, it's beautiful. Don't let it touch you!"],
	"after": ["You did it! It has torn a little further. I can almost see the place where I come from."],
	"wait": ["We need the body of the one who led them. I know. I don't like the word either."],
	"last": ["Are you sure? You can still say no. I'd understand it. I'd be sad, but I'd understand.", "I promised to tell you. There's one spectre left in this world that holds it together, and it isn't one of them.", "It's me. I made it. I was alone out there, and I made all of you, and then I couldn't bear to look at how you hurt.", "I can't put myself out. So it has to be you. I'll have to fight back, I think. I'm sorry. Everything does."]}
const GONE := ["It's quiet. You're good at this.", "I didn't lie, did I? About any of it?", "There's a small sun over there. It was my first one. Would you put it out for me, at the very end?"]
const SPARED := {"ascendants": ["You hold out your hand. It takes me a moment to know what that is for.", "Then I'll sit down now. Just for a moment. Don't tell them. ... No. Tell them."], "restorers": ["You could have. I would have.", "I'll have to learn a sentence that doesn't end with an order. Go, before I salute you."], "concord": ["You aren't angry with me. I looked for it.", "Then I'll go and open a door. I should have knocked on it years ago."]}

var game
var asked := {}              # faction: "asked" or "done", for its thread
var fights := 0              # won in a row with the Ascendants' thread
var parts: Array = []        # which of the Restorers' parts you have
var flame := 0               # what is left of the Concord's light, 0: gone out
var tied := false            # the Knot
var judged := {}             # faction: "forgiven" or "killed"
var beaten: Array:           # the factions whose leader you have beaten
	get: return judged.keys()
var dark: Array = []         # ways whose fire you have put out
var heard: Array = []        # holes you have listened to
var before := []             # both of these as they were before the talk that is going on
var met: Array = []          # what the guides have told you: "alvor", "task", and so on
var slain: Array = []        # the fights of BOSSES you have won, by their name in it

var spot := Vector3.ZERO     # where you stood in it when a fight of BOSSES began
var place = null             # the journey you are in
var folk := {}               # faction: its person, where they stand
var guide = null             # Alvor or Sachi, where they stand
var guides := ""             # which of them
var bits := {}               # which part: the node
var hole: Node3D = null
var spark: Node3D = null
var tied_: Node3D = null     # the Knot itself
var solids: Array = []

func _ready() -> void: name = "Vows"

# ---- what others ask ----
func helped() -> bool: return FOLK.keys().all(func(f): return asked.get(f) == "done")
func all_are(how: String) -> bool: return FOLK.keys().all(func(f): return judged.get(f) == how)
## Whether a way is still open: nobody has been killed, or nobody forgiven.
func hope() -> bool: return not "killed" in judged.values()
func despair() -> bool: return not "forgiven" in judged.values()
func ready_to_tie() -> bool: return helped() and all_are("forgiven") and FOLK.keys().all(func(f): return f in slain)
func ready_for_her() -> bool: return all_are("killed") and dark.size() >= HOLES.size() and BODIES.all(func(b): return b[0] in slain)
func making() -> bool: return tied and hope() and "alvor" in slain
func ruin() -> bool: return ready_for_her() and "sachi" in slain
## Who can come out of a body now: "oco", "depois", "zenite", or "".
func next_body() -> String:
	if despair(): for b in BODIES: if not b[0] in slain: return b[0] if dark.size() >= b[1] and judged.get(b[2]) == "killed" else ""
	return ""
## The next one waits for the death of a leader.
func lacks() -> bool:
	for b in BODIES: if not b[0] in slain: return dark.size() >= b[1] and judged.get(b[2]) != "killed"
	return false

## What becomes of a beaten leader. grove.gd asks for it.
func judge(who: String, how: String) -> void:
	if judged.has(who) or not FOLK.has(who): return
	var were := [hope(), despair()]
	judged[who] = how
	game.tree.sway(who, 2 if how == "forgiven" else -3)
	if how == "killed" and folk.has(who) and not tied: _away(who)
	if were[0] and not hope() and (judged.size() > 1 or "alvor" in met): game.tell("Alvor has gone. What you have untied, he cannot hold.", 7.0)
	elif were[1] and not despair() and (judged.size() > 1 or not heard.is_empty()): game.tell("Sachi has gone. She will not ask you a second time.", 7.0)
	game.save()

## The small lines on the right.
func lines() -> Array:
	if not game.abroad: return []
	var l := []
	if hope() and not tied and (not asked.is_empty() or "alvor" in met):
		if asked.get("ascendants") == "asked": l.append("Fights with the red thread: %d of %d" % [fights, FIGHTS] if fights < FIGHTS else "The red thread shakes: back to Istanbul")
		if asked.get("restorers") == "asked": l.append("Pieces of the frame: %d of %d" % [parts.size(), PARTS] if parts.size() < PARTS else "The pieces: to the engineer in Kyoto")
		if asked.get("concord") == "asked": l.append("The small light, to Cairo: %d of %d" % [flame, FLAME] if flame > 0 else "The small light is out. Light it at a fire")
		if ready_to_tie(): l.append("Tie the Knot before the Source")
		else:
			l.append("Threads: %d of %d" % [asked.values().count("done"), FOLK.size()])
			if "task" in met: l.append("Leaders forgiven: %d of %d" % [judged.size(), FOLK.size()])
			if judged.keys().any(func(f): return not f in slain): l.append("Alvor can open a place for you")
	elif tied and not "alvor" in slain: l.append("Alvor waits before the Source")
	if despair() and not heard.is_empty():
		l.append("Fires put out: %d of %d" % [dark.size(), HOLES.size()])
		l.append("Leaders killed: %d of %d" % [judged.size(), FOLK.size()])
		if next_body() != "": l.append("Sachi can open a body")
		elif ready_for_her() and not "sachi" in slain: l.append("Sachi waits before the Source")
	return l

# ---- what happens to you ----
func won(w) -> void:
	if asked.get("ascendants") != "asked" or w.get("trainer") != null or not hope() or fights >= FIGHTS: return
	fights += 1
	if fights == FIGHTS: game.tell("The red thread shakes. The seer in Istanbul will want to see it.", 6.0)
func rested() -> void:
	if asked.get("ascendants") == "asked" and fights > 0 and fights < FIGHTS:
		fights = 0
		game.tell("You rested, and the thread is still. Six fights, from the start.", 5.0)
	if asked.get("concord") == "asked": flame = FLAME
func struck() -> void:
	if asked.get("concord") != "asked" or flame <= 0: return
	flame -= 1
	if flame == 0: game.tell("The small light has gone out. Light it again at any fire.", 5.0)

# ---- in the places ----
## You come into a place of the journey.
func enter(j) -> void:
	place = j
	if hope(): for f in FOLK: if FOLK[f].at == j.key and not tied: _stand(f, FOLK[f].who, _by_fire(FOLK[f].who.length()), j.fire)
	if hope() and j.key == FOLK.restorers.at and asked.get("restorers") == "asked": _scatter()
	if despair() and j.key in HOLES:
		if not j.key in dark: _tear()
		_come("sachi", hole.position - Vector3(0, 1.5, 0) + Vector3(1.7, 0, 0.6) if hole else _by_fire(2))
	elif hope() and not "alvor" in slain and j.key != "temple" and not j.Arena.about(j.key).is_empty() and not FOLK.values().any(func(o): return o.at == j.key) and game.tree.fates.size() >= EARLY: _come("alvor", _by_fire(7, 3.6))
	if j.key == "temple":
		if tied and hope(): _bed()
		elif ready_to_tie(): _come("alvor", middle() + Vector3(2.4, 0, -1.0))
		if ready_for_her() and not "sachi" in slain: _come("sachi", middle())
	if hope() and asked.get("concord") == "asked" and spark == null: _light()

func leave() -> void:
	for n in get_children(): n.queue_free()
	for s in solids: game.world.solids.erase(s)
	solids.clear()
	folk.clear()
	guide = null
	guides = ""
	tied_ = null
	bits.clear()
	hole = null
	spark = null
	place = null

## Room for somebody beside the fire.
func _by_fire(k: int, far := 2.5) -> Vector3:
	var best: Vector3 = place.fire + Vector3(2.4, 0, 0)
	var least := INF
	for i in 12:
		var p: Vector3 = place.fire + Vector3(far, 0, 0).rotated(Vector3.UP, (i + k) * TAU / 12.0)
		var q: Vector3 = game.world.settle(p, 0.4)[0]
		if p.distance_to(q) < least - 0.05:
			least = p.distance_to(q)
			best = q
	return best

func _stand(f: String, who: String, p: Vector3, to: Vector3) -> void:
	var one := Person.new()
	one.who = who
	add_child(one)
	one.position = p
	one.rotation.y = atan2(to.x - p.x, to.z - p.z)
	one.play("Idle", 0.0)
	folk[f] = one
	solids.append({"p": Vector2(p.x, p.z), "r": 0.34, "low": p.y - 0.5, "tall": p.y + 1.8})
	game.world.solids.append(solids[-1])
	var l: MeshInstance3D = place.lamp(self, p, TINT[f])
	l.name = "Lamp_" + f
## One of the two guides. Sachi flies a little above the ground.
func _come(who: String, p: Vector3) -> void:
	if guide: guide.queue_free()
	guides = who
	guide = Person.new()
	guide.who = "saviour" if who == "alvor" else "fairy"
	add_child(guide)
	guide.position = game.world.settle(p, 0.4)[0]
	guide.play("Idle", 0.0)
	guide.set_meta("home", guide.position)
	place.lamp(self, guide.position, Color("b8fff0") if who == "alvor" else Color("ff8ac0")).name = "Lamp_guide"
func _go_off() -> void:
	if guide == null: return
	game.fx.puff(guide.position + Vector3(0, 0.9, 0), Color("e8fff8") if guides == "alvor" else Color("ffc0d8"), 0.4, 12)
	guide.queue_free()
	guide = null
	guides = ""
	var l := get_node_or_null("Lamp_guide")
	if l: l.queue_free()
func _away(f: String) -> void:
	game.fx.puff(folk[f].position + Vector3(0, 0.9, 0), Color("fff3dc"), 0.4, 10)
	folk[f].queue_free()
	folk.erase(f)
	var l := get_node_or_null("Lamp_" + f)
	if l: l.queue_free()

func _glow(mesh: Mesh, c: Color, power := 1.25) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Looks.shader("glow.gdshader", {"tint": c, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m
static func ball(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 24
	s.rings = 12
	return s

func _scatter() -> void:
	var all: Array = place.place.spots(PARTS, 22.0, 45.0, 11)
	for i in mini(PARTS, all.size()): if not i in parts:
		var frame := TorusMesh.new()
		frame.inner_radius = 0.20
		frame.outer_radius = 0.30
		frame.ring_segments = 6
		frame.rings = 4
		bits[i] = _glow(frame, TINT.restorers)
		bits[i].position = all[i] + Vector3(0, 0.8, 0)
		place.lamp(bits[i], Vector3(0, -0.8, 0), TINT.restorers)

func _tear() -> void:
	hole = Node3D.new()
	add_child(hole)
	var all: Array = place.place.spots(1, 10.0, 30.0, 23)
	hole.position = (all[0] if all else game.world.settle(place.fire + Vector3(4, 0, 4), 0.4)[0]) + Vector3(0, 1.5, 0)
	for k in [[0.95, Color("f4f0ff"), 1.2], [0.90, Color("050308"), 1.0]]:       # black, with a thin white edge towards you
		var m := _glow(ball(k[0]), k[1], k[2])
		m.reparent(hole, false)
		if k[0] > 0.92: m.material_override = rim()

## Only the far side of it is drawn, so it shows around the black one and never before it.
static func rim() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_FRONT
	m.albedo_color = Color("f4f0ff")
	return m

func _light() -> void:
	spark = _glow(ball(0.11), TINT.concord, 1.5)
	spark.position = game.hero.position + Vector3(0.5, 1.7, 0)

## The Knot, and the three who tied it.
func _bed() -> void:
	tied_ = knot(self, middle() + Vector3(0, 2.2, 0), 1.0)
	var i := 0
	for f in FOLK:
		if folk.has(f): _away(f)
		var p: Vector3 = bed(i)
		_stand(f, TIED[f], p, middle())
		i += 1
	if not "alvor" in slain: _come("alvor", middle() + Vector3(3.6, 0, 4.0))
const TIED := {"ascendants": "asc_champion", "restorers": "res_engineer", "concord": "con_archmage"}
## Three threads that hold each other: none of the rings goes through another, and still no two come apart while the third is there.
static func knot(under: Node3D, at: Vector3, size: float) -> Node3D:
	var n := Node3D.new()
	under.add_child(n)
	n.position = at
	n.scale = Vector3.ONE * size
	var turns := [Basis.IDENTITY, Basis(Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)), Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))]
	for i in 3:
		var m := MeshInstance3D.new()
		m.mesh = _ring()
		m.material_override = Looks.shader("glow.gdshader", {"tint": TINT.values()[i], "power": 1.35})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.basis = turns[i]
		n.add_child(m)
	return n
## One of the three: long one way, narrow the other, and flat. Turned into each other they are the Borromean rings.
static func _ring() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var around := 48
	var sides := 8
	for i in around:
		for k in sides:
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = (i + c[0]) * TAU / around
				var b: float = (k + c[1]) * TAU / sides
				var mid := Vector3(1.55 * cos(a), 0.85 * sin(a), 0)
				var out_ := Vector3(0.85 * cos(a), 1.55 * sin(a), 0).normalized()
				var dir := out_ * cos(b) + Vector3.BACK * sin(b)
				st.set_normal(dir)
				st.add_vertex(mid + dir * 0.13)
	return st.commit()
func middle() -> Vector3: return game.world.place.AT + BED
func bed(i: int) -> Vector3: return middle() + Vector3(0, 0, -4.0).rotated(Vector3.UP, i * TAU / 3.0)

# ---- the use key ----
func lends() -> String:
	if place == null: return ""
	var p: Vector3 = game.hero.position
	var near: float = guide.get_meta("home").distance_to(p) if guide else INF
	if near < 2.4 and not folk.values().any(func(o): return o.position.distance_to(p) < near): return _offer()
	for f in folk: if folk[f].position.distance_to(p) < 2.3: return "Talk to " + _called(f)
	for i in bits: if Vector2(bits[i].position.x - p.x, bits[i].position.z - p.z).length() < 1.8 and absf(bits[i].position.y - p.y) < 2.2: return "Pick it up"
	if hole and Vector2(hole.position.x - p.x, hole.position.z - p.z).length() < 2.6: return "Put out the fire of this way" if place.key in heard else "Talk to Sachi"
	if place.key == GOAL and hope() and asked.get("concord") == "asked" and flame > 0 and p.distance_to(place.fire) < 2.4: return "Give the small light to the fire"
	if place.key == "temple" and ready_to_tie() and not tied and p.distance_to(middle()) < 7.0: return "Tie the Knot"
	return ""
func _called(f: String) -> String: return {"ascendants": "the Champion", "restorers": "the Engineer of the Restorers", "concord": "the Archmage"}[f] if tied else "the " + FOLK[f].name
## What a guide has for you, by the use key.
func _offer() -> String:
	if guides == "alvor":
		if tied: return "Face Alvor" if "night" in met else "Sit down with them"
		if ready_to_tie() and place.key == "temple": return "Tie the Knot"
		if "task" in met and _opens() != "": return "Let Alvor open the way"
		return "Talk to Alvor"
	if ready_for_her(): return "Face Sachi" if "last" in met else "Talk to Sachi"
	if hole: return "Put out the fire of this way" if place.key in heard else "Talk to Sachi"
	if next_body() != "": return "Let Sachi open the body" if next_body() in met else "Talk to Sachi"
	return "Talk to Sachi"
## A faction you forgave, whose place you have not been to: the one of this city first.
func _opens() -> String:
	for f in judged: if judged[f] == "forgiven" and not f in slain: return f
	return ""

func use() -> bool:
	if lends() != "": before = [met.duplicate(), heard.duplicate()]
	match lends():
		"": return false
		"Pick it up":
			for i in bits.keys(): if bits[i].position.distance_to(game.hero.position) < 3.2:
				parts.append(i)
				game.fx.ring(bits[i].position, TINT.restorers, 1.8)
				bits[i].queue_free()
				bits.erase(i)
				break
			game.sound("confirm", -3.0, 1.2)
			game.save()
		"Put out the fire of this way": _snuff()
		"Give the small light to the fire":
			asked.concord = "done"
			if spark: spark.queue_free()
			spark = null
			game.fx.ring(place.fire + Vector3(0, 0.4, 0), TINT.concord, 4.0)
			game.fx.burst(place.fire + Vector3(0, 1.0, 0), TINT.concord, 26, 5.0, 0.12)
			game.sound("end_victory", -4.0)
			game.tree.sway("concord", 2)
			game.talk("Mage of the Concord", ["I can feel it from here. It isn't afraid any more.", "Only the thread is left, and it's still warm. Take it. And when you stand before the Archmage, tell her that it was a good light."])
			game.save()
		"Tie the Knot":
			tied = true
			game.tree.deed("quest knot", 2)
			_bed()
			for i in 3:
				game.fx.ring(bed(i) + Vector3(0, 0.2, 0), TINT.values()[i], 2.6)
				game.fx.burst(middle() + Vector3(0, 1.5, 0), TINT.values()[i], 20, 4.0, 0.1)
			game.sound("end_victory", -2.0, 0.9)
			game.talk("Engineer of the Restorers", ["Hold this end. No, tighter. There.", ["The Champion", "It pulls."], ["The Archmage", "That's how you know that it holds."]])
			game.save()
		"Sit down with them":
			_know("night")
			game.talk(NIGHT[0][0], [NIGHT[0][1]] + NIGHT.slice(1))
		"Let Alvor open the way": _open(_opens())
		"Face Alvor": _fight("alvor")
		"Let Sachi open the body": _fight(next_body())
		"Face Sachi": _fight("sachi")
		"Talk to Alvor": _alvor()
		"Talk to Sachi": _sachi()
		_: _talk(folk.keys().filter(func(f): return folk[f].position.distance_to(game.hero.position) < 2.3)[0])
	return true

func _know(what: String) -> void:
	if not what in met: met.append(what)
	game.save()

func _alvor() -> void:
	_turn_to(guide.position)
	if not "alvor" in met:
		_know("alvor")
		_know("task")
		return game.talk("Alvor", ALVOR.meet + ALVOR.task)
	if ready_to_tie(): return game.talk("Alvor", ALVOR.night)
	if not slain.is_empty() and not "back" in met:
		_know("back")
		return game.talk("Alvor", ALVOR.back)
	game.talk("Alvor", ALVOR.task)
func _open(f: String) -> void:
	if not "open " + f in met:
		_know("open " + f)
		return game.talk("Alvor", ALVOR[f])
	_fight(f)

func _sachi() -> void:
	_turn_to(guide.position if guide else hole.position)
	if ready_for_her():
		_know("last")
		return game.talk("Sachi", SACHI.last)
	if hole and not place.key in heard:
		game.talk("Sachi", VOICE[heard.size()])
		heard.append(place.key)
		game.sound("confirm", -6.0, 1.6)
		return game.save()
	var b := next_body()
	if b != "":
		_know(b)
		return game.talk("Sachi", SACHI[b])
	game.talk("Sachi", SACHI.wait if lacks() else SACHI.after if not slain.is_empty() else ["Four more to go. Isn't it quiet already?"] if dark.size() == 1 else ["It's quieter now. Do you hear it?"])

func _turn_to(p: Vector3) -> void: game.hero.facing = atan2(p.x - game.hero.position.x, p.z - game.hero.position.z)

## One of the fights of BOSSES. It is won at once while it is not built.
func _fight(who: String) -> void:
	if game.Giants.has(BOSSES[who]):
		spot = game.hero.position - game.world.place.AT
		return game.try_giant(BOSSES[who], place.key)
	won_over(who)
## game.giant_down calls this with the key of the fight, when you stand in the place again. Says whether it was one of these.
func felled(key: String) -> bool:
	var who = BOSSES.find_key(key)
	if who == null: return false
	won_over(who)
	return true
func won_over(who: String) -> void:
	if not who in slain: slain.append(who)
	game.tree.deed("vow " + who, 2)
	match who:
		"alvor":
			_go_off()
			game.talk("Alvor", PARTING)
		"sachi":
			_go_off()
			game.talk("Sachi", GONE)
		"oco", "depois", "zenite": game.talk("Sachi", SACHI.after)
		_: game.talk("Alvor", ALVOR.night if ready_to_tie() else ALVOR.back)
	game.save()
## Those of the two stories who may be speaking.
## A fight has cut a talk short: they will say it again.
func cut() -> void:
	if before.is_empty() or guide == null: return
	met = before[0]
	heard = before[1]
	before = []
	game.save()
func hears(who: String) -> bool: return place != null and (who in ["Alvor", "Sachi"] + LEADERS.values() or FOLK.values().any(func(f): return f.name == who))

func _talk(f: String) -> void:
	var who: Dictionary = FOLK[f]
	_turn_to(folk[f].position)
	if tied: return game.talk(who.name if f == "restorers" else LEADERS[f], ["We hold it until you come back. Go up to the Source when you are ready." if "alvor" in slain else "Go to Alvor. We'll hold it for as long as it takes."])
	if not asked.has(f):
		asked[f] = "asked"
		match f:
			"restorers": _scatter()
			"concord":
				flame = FLAME
				_light()
		game.talk(who.name, who.ask)
	elif asked[f] == "asked" and (f == "ascendants" and fights >= FIGHTS or f == "restorers" and parts.size() >= PARTS):
		asked[f] = "done"
		game.tree.sway(f, 2)
		game.fx.ring(folk[f].position + Vector3(0, 0.2, 0), TINT[f], 3.0)
		game.sound("end_victory", -5.0, 1.1)
		game.talk(who.name, who.thank)
	elif asked[f] == "asked": game.talk(who.name, who.wait)
	else: game.talk(who.name, ["The thread is with you now. Take good care of it."])
	game.save()

func _snuff() -> void:
	dark.append(place.key)
	if place.rested == place.key: place.rested = ""
	place.snuff()
	game.fx.ring(hole.position - Vector3(0, 1.3, 0), Color("f4f0ff"), 7.0)
	game.shake(0.35)
	game.sound("end_defeat", -5.0, 0.7)
	var t := create_tween()
	t.tween_property(hole, "scale", Vector3.ONE * 0.01, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(hole.queue_free)
	hole = null
	game.tell("The fire of this way is out, for good. It has become very quiet.", 6.0)
	if dark.size() == HOLES.size(): game.tree.deed("quest fires", 2)
	game.save()

func tick(dt: float) -> void:
	if place == null: return
	for f in folk: if folk[f].position.distance_to(game.hero.position) < 60.0: folk[f].animate(dt)
	if guide:
		var home_: Vector3 = guide.get_meta("home")
		var d: Vector3 = game.hero.position - home_
		if d.length() < 60.0: guide.animate(dt)
		if d.length() < 9.0: guide.rotation.y = lerp_angle(guide.rotation.y, atan2(d.x, d.z), 1.0 - exp(-4.0 * dt))
		if guides == "sachi": guide.position = home_ + Vector3(0.18 * sin(game.clock * 0.9), 0.35 + 0.08 * sin(game.clock * 2.1), 0.12 * cos(game.clock * 1.3))
	if tied_: tied_.rotation = Vector3(0.55, game.clock * 0.4, 0.35)
	for i in bits:
		bits[i].rotation = Vector3(0.6, game.clock * 1.4, 0)
	if hole and hole.is_inside_tree():
		hole.scale = Vector3.ONE * (1.0 + 0.05 * sin(game.clock * 1.7))
	if spark:
		var h = game.hero
		spark.visible = flame > 0
		var to: Vector3 = h.position + Vector3(0.55 * cos(game.clock * 1.3), 1.75 + 0.08 * sin(game.clock * 2.6), 0.55 * sin(game.clock * 1.3))
		spark.position = spark.position.lerp(to, 1.0 - exp(-6.0 * dt)) if spark.position.distance_to(to) < 8.0 else to
		spark.scale = Vector3.ONE * (0.55 + 0.15 * flame + 0.05 * sin(game.clock * 7.0))

# ---- saving ----
func keep() -> Dictionary: return {"asked": asked, "fights": fights, "parts": parts, "flame": flame, "tied": tied, "judged": judged, "dark": dark, "heard": heard, "met": met, "slain": slain}.duplicate(true)
func load_from(d: Dictionary) -> void:
	asked = {}
	for f in d.get("asked", {}): if FOLK.has(f): asked[f] = d.asked[f]
	fights = int(d.get("fights", 0))
	parts = d.get("parts", []).map(func(i): return int(i))
	flame = int(d.get("flame", 0))
	judged = {}
	for f in d.get("judged", {}): if FOLK.has(f) and d.judged[f] in ["forgiven", "killed"]: judged[f] = d.judged[f]
	dark = d.get("dark", []).filter(func(k): return k in HOLES)
	heard = d.get("heard", []).filter(func(k): return k in HOLES)
	met = d.get("met", []).duplicate()
	slain = d.get("slain", []).filter(func(k): return BOSSES.has(k))
	tied = d.get("tied", false)      # older saves had seeds instead: whoever planted those ties the Knot anew
