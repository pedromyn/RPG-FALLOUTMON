extends RefCounted
## The hero's magic: the Tree of skills. The trunk is open from the start; each of the ten aspects opens its own branch once you have settled it, whether you planted it in the Seed or destroyed it.
## Points come from what you have done (guardians, trainers, side quests, aspects) and from the light that beaten and caught monsters leave.
## It also keeps what became of each aspect, and what the factions think of you. All of that is saved with keep() and load_from().

## In the order you climb the Tree. where: the place of places.gd. at: on the screen, from the crown (0, 0) down to the Kingdom (0, 6).
const ASPECTS := {
	"malkuth": {"name": "Kingdom", "old": "Malkuth", "where": "salvador", "city": "Salvador", "at": Vector2(0, 6), "tint": Color("c98a4a"), "planted": "The jungle opens its paths, and the houses of Salvador put down roots.", "destroyed": "The ground of Salvador stands still, and nothing new grows in it."},
	"yesod": {"name": "Foundation", "old": "Yesod", "where": "istanbul", "city": "Istanbul", "at": Vector2(0, 4.8), "tint": Color("a77be8"), "planted": "The two shores of Istanbul stop drifting apart.", "destroyed": "The bridges of Istanbul are gone. Only boats join its two shores."},
	"hod": {"name": "Splendor", "old": "Hod", "where": "castle", "city": "the castle", "at": Vector2(-1, 4), "tint": Color("ff9a4a"), "planted": "Under the castle, the illusions begin to show the truth.", "destroyed": "The lights of the castle go out, and the village sees what it was."},
	"netzach": {"name": "Eternity", "old": "Netzach", "where": "svalbard", "city": "the violet ice", "at": Vector2(1, 4), "tint": Color("6fd08a"), "planted": "Time moves again in the violet ice, and the ice blossoms.", "destroyed": "The violet ice melts, and what it kept is lost."},
	"tiferet": {"name": "Beauty", "old": "Tiferet", "where": "kyoto", "city": "Kyoto", "at": Vector2(0, 3), "tint": Color("ffd45a"), "planted": "In Kyoto, a leaf may fall where it likes.", "destroyed": "The gardens of Kyoto go wild, and nobody tends them."},
	"gevurah": {"name": "Severity", "old": "Gevurah", "where": "severity", "city": "Severity", "at": Vector2(-1, 2), "tint": Color("f0553f"), "planted": "The judges of Severity learn to listen.", "destroyed": "The court of Severity is rubble. Nobody judges, and nobody protects."},
	"chesed": {"name": "Mercy", "old": "Chesed", "where": "mercy", "city": "Mercy", "at": Vector2(1, 2), "tint": Color("5aa8f0"), "planted": "The willow of Mercy heals only those who ask.", "destroyed": "The willow of Mercy is bare, and every wound takes its time."},
	"binah": {"name": "Understanding", "old": "Binah", "where": "hongkong", "city": "Hong Kong", "at": Vector2(-1, 0.8), "tint": Color("7a86b8"), "planted": "The streets of Hong Kong lead where people need to go.", "destroyed": "Hong Kong is a maze, and its people learn it by heart."},
	"chokhmah": {"name": "Wisdom", "old": "Chokhmah", "where": "cairo", "city": "Cairo", "at": Vector2(1, 0.8), "tint": Color("bfc6d6"), "planted": "The library of Cairo opens its doors, and the pages come home.", "destroyed": "The library of Cairo is silent, and people write new books."},
	"keter": {"name": "Crown", "old": "Keter", "where": "temple", "city": "the impossible city", "at": Vector2(0, 0), "tint": Color("fff4d8"), "planted": "The Crown is whole, and it belongs to no one.", "destroyed": "The Crown stays broken, and there is a hole in the sky."}}
## The lines between them, as in the old drawings.
const PATHS := [["keter", "chokhmah"], ["keter", "binah"], ["keter", "tiferet"], ["chokhmah", "binah"], ["chokhmah", "tiferet"], ["chokhmah", "chesed"], ["binah", "tiferet"], ["binah", "gevurah"], ["chesed", "gevurah"], ["chesed", "tiferet"], ["chesed", "netzach"], ["gevurah", "tiferet"], ["gevurah", "hod"], ["tiferet", "netzach"], ["tiferet", "yesod"], ["tiferet", "hod"], ["netzach", "hod"], ["netzach", "yesod"], ["netzach", "malkuth"], ["hod", "yesod"], ["hod", "malkuth"], ["yesod", "malkuth"]]

## Each branch from the bottom up: you need one to take the next. "spell" goes on the R button and is described in moves.gd.
const SKILLS := {
	"trunk": [
		{"id": "breath", "name": "Deep breath", "note": "Your stamina comes back a quarter faster", "cost": 1},
		{"id": "roller", "name": "Light feet", "note": "Rolling costs a fifth less stamina", "cost": 1},
		{"id": "shoulder", "name": "A hand on the shoulder", "note": "Your monster's attacks do 10% more damage", "cost": 1},
		{"id": "line", "name": "Steady line", "note": "Your catching line holds 8% more often", "cost": 1},
		{"id": "sip", "name": "Water from home", "note": "A flask heals 15 more", "cost": 2},
		{"id": "blood", "name": "Weak magic, well used", "note": "Moves and spells cost a quarter less stamina", "cost": 2}],
	"malkuth": [{"id": "rooted", "name": "Rooted", "note": "Blows hurt you 10% less", "cost": 1}, {"id": "roots", "spell": true, "cost": 2}, {"id": "quake", "name": "Quake", "note": "The last swing of a combo and a full heavy swing shake the ground and hit everything around you", "cost": 3}],
	"yesod": [{"id": "shared", "name": "Shared breath", "note": "Each blow of your monster heals you a little", "cost": 1}, {"id": "thread", "spell": true, "cost": 2}, {"id": "bound", "name": "Bound together", "note": "Your monster takes 40% less damage and is dizzy half as long", "cost": 3}],
	"hod": [{"id": "tongue", "name": "Quick tongue", "note": "Moves and spells are ready again 15% sooner", "cost": 1}, {"id": "double", "spell": true, "cost": 2}, {"id": "dazzle", "name": "Dazzle", "note": "A perfect dodge stuns everything close to you", "cost": 3}],
	"netzach": [{"id": "longer", "name": "It lasts", "note": "What you eat and drink works half as long again", "cost": 1}, {"id": "dawn", "spell": true, "cost": 2}, {"id": "once_more", "name": "Once more", "note": "A blow that would knock you out leaves you standing with 40 health. Ready again after three minutes", "cost": 3}],
	"tiferet": [{"id": "grace", "name": "Grace", "note": "You win a quarter more aura", "cost": 1}, {"id": "petals", "spell": true, "cost": 2}, {"id": "bloom", "name": "In full bloom", "note": "Aura mode lasts half as long again", "cost": 3}],
	"gevurah": [{"id": "edge", "name": "Sharp word", "note": "Your weapon does 8% more damage", "cost": 1}, {"id": "sentence", "spell": true, "cost": 2}, {"id": "final", "name": "Last word", "note": "Your weapon does 30% more damage to those with less than a third of their health", "cost": 3}],
	"chesed": [{"id": "kind", "name": "Kind hand", "note": "A flask heals your monster as well, and wakes it when it is dizzy", "cost": 1}, {"id": "open_hand", "spell": true, "cost": 2}, {"id": "welcome", "name": "Welcome", "note": "Your catching line holds a quarter more often", "cost": 3}],
	"binah": [{"id": "signs", "name": "Read the signs", "note": "The time after a perfect dodge lasts a second longer", "cost": 1}, {"id": "web", "spell": true, "cost": 2}, {"id": "weak_spot", "name": "Weak spot", "note": "Your weapon does 25% more damage to those who are stunned or tired", "cost": 3}],
	"chokhmah": [{"id": "student", "name": "Good teacher", "note": "Your monster learns a quarter more from fights", "cost": 1}, {"id": "pages", "spell": true, "cost": 2}, {"id": "memory", "name": "Known by heart", "note": "One spell in four is ready again at once", "cost": 3}],
	"keter": [{"id": "whole", "name": "Whole", "note": "You, your spells and your monster do 10% more damage", "cost": 1}, {"id": "crown", "spell": true, "cost": 2}, {"id": "source", "name": "The source", "note": "Moves and spells cost no stamina", "cost": 3}]}
const HAND := 4              # moves and spells you can have on the button, T goes through them
const DEEDS := {"basinback": 2, "pharnacle": 2, "mapinguard": 2, "stationmaster": 3}
const PLANTED := 1           # points for planting an aspect
const DESTROYED := 3         # and for destroying it: its strength stays with you
const POWER := 0.03          # and this much more damage for good
## What each side calls itself, and who thinks better of you for what.
const SIDES := {"restorers": "The Restorers", "ascendants": "The Ascendants", "concord": "The Concord", "soldiers": "The soldiers of the dome", "raiders": "The masked raiders"}
const GIANTS := {"ladeira": "malkuth", "vao": "yesod", "penumbra": "hod", "perene": "netzach", "primor": "tiferet", "sentenca": "gevurah", "regaco": "chesed", "rascunho": "chokhmah", "vigilia": "keter", "trovoada": "binah"}      # whose aspect each giant of the cities is
const ORDER := ["malkuth", "gevurah", "binah"]      # planted, these bring back the old order
const SURE := {"soldiers": 1, "raiders": 1}         # how much trust makes a friend, and how little an enemy; 2 for the others
const ENDINGS := {
	"restore": {"name": "Restore", "note": "The old world comes back. Magic and monsters go, your own as well.", "how": "Plant the Kingdom, Severity and Understanding"},
	"rule": {"name": "Rule", "note": "The power stays with whoever won it: you.", "how": "Destroy seven aspects or more"},
	"live": {"name": "Live together", "note": "The Tree lives again, and people and monsters share the world.", "how": "Plant four aspects or more"},
	"new": {"name": "Make something new", "note": "No Tree this time. Three threads from three factions, and a knot that you tie.", "how": "Forgive the three leaders and tie the Knot with Alvor"},
	"destroy": {"name": "Destroy everything", "note": "No Tree, no factions, no world. Only silence.", "how": "Kill the three leaders and put out the five fires with Sachi"}}

var game
var fates := {}              # aspect -> "planted" or "destroyed"
var taken: Array = []        # the skills you have
var deeds := {}              # what you did -> points
var light := 0.0             # what the monsters left you
var hand: Array = []         # the moves on the button, in the order you put them there
var swayed := {}             # faction -> trust from elsewhere, for instance their posts in the cities
var seen: Array = []         # the endings you have seen
var stood := {}              # what each side thought of you when you were last told
var again := 0.0             # until Once more is ready
var look := 0.0
var after := Callable()      # what happens once you have chosen what becomes of an aspect

func has(id: String) -> bool: return id in taken

# ---- points ----
## How much light the next point takes, when you have n from it.
static func needs(n: int) -> float: return 120.0 + 40.0 * n
func lit() -> int:
	var n := 0
	var left := light
	while left >= needs(n):
		left -= needs(n)
		n += 1
	return n
## How far the next one is, 0 to 1.
func part() -> float:
	var left := light
	for i in lit(): left -= needs(i)
	return left / needs(lit())
func points() -> int:
	var n := lit()
	for d in deeds: n += int(deeds[d])
	for a in fates: n += PLANTED if fates[a] == "planted" else DESTROYED
	return n
func spent() -> int:
	var n := 0
	for b in SKILLS: for s in SKILLS[b]: if s.id in taken: n += s.cost
	return n
static func count(n: int) -> String: return "1 point" if n == 1 else "%d points" % n
func spare() -> int: return points() - spent()

## A monster was beaten or caught. The tests from the title teach nothing.
func shine(amount: float) -> void:
	if testing(): return
	var was := lit()
	light += amount
	if lit() > was: _new_points()

func _new_points() -> void:
	game.tell("Your magic grows. %s for the Tree: press H." % count(spare()), 5.0)
	game.sound("confirm", -6.0, 1.3)

func testing() -> bool: return game.giant != null and not game.abroad and not game.giant.get("counts") or before_seed()
## In the opening the hero has no magic yet: no points, and no Tree on the screen.
func before_seed() -> bool: return game.giant != null and game.giant.species == "opening"

## What you have done is worked out from the game itself, so that older saves have their points as well.
func _sync() -> void:
	if testing(): return
	var q = game.quest
	var done := {"basinback": q.ending, "pharnacle": q.sea_ending, "mapinguard": q.rail_ending, "stationmaster": q.city_ending}
	var new := false
	for d in done: if done[d] != "" and not deeds.has(d): new = _deed(d, DEEDS[d])
	for t in game.trainers: if t.beaten and not deeds.has("trainer " + t.id): new = _deed("trainer " + t.id, 1)
	for s in game.side.step: if game.side.done(s) and not deeds.has("quest " + s): new = _deed("quest " + s, 1)
	if new and game.toast.get("time", 0.0) <= 0.0: _new_points()
func _deed(what: String, worth: int) -> bool:
	deeds[what] = worth
	return true
## For quests that are kept somewhere else. Each counts once.
func deed(what: String, worth := 1) -> void:
	if deeds.has(what): return
	_deed(what, worth)
	_new_points()

func open(branch: String) -> bool: return branch == "trunk" or fates.has(branch)
## Why you cannot take this one, or "".
func why_not(branch: String, i: int) -> String:
	var s: Dictionary = SKILLS[branch][i]
	if has(s.id): return "You have this."
	if not open(branch): return "This branch opens when you have settled the aspect of %s." % ASPECTS[branch].city
	if branch != "trunk" and i > 0 and not has(SKILLS[branch][i - 1].id): return "Take the one below it first."
	if spare() < s.cost: return "It costs %s. You have %d." % [count(s.cost), spare()]
	return ""
func take(branch: String, i: int) -> bool:
	if why_not(branch, i) != "": return false
	var s: Dictionary = SKILLS[branch][i]
	taken.append(s.id)
	if s.has("spell"): _to_hand(s.id)
	return true
## All points back.
func undo() -> void:
	taken.clear()
	tidy()

# ---- the moves on the button ----
func spells() -> Array: return taken.filter(func(s): return game.moves.ALL.has(s))
func _to_hand(m: String) -> void:
	if not m in carried():
		if hand.size() >= HAND: hand.pop_front()
		hand.append(m)
	game.moves.ready = m
	if not m in game.moves.told: game.moves.told.append(m)
## Those on the button: what you chose, as far as you still know it.
func carried() -> Array:
	var known: Array = game.moves.known()
	hand = hand.filter(func(m): return m in known)
	if hand.is_empty(): hand = known.slice(0, HAND)
	return hand
func swap_hand(m: String) -> void:
	if not m in carried(): return _to_hand(m)
	if hand.size() > 1: hand.erase(m)
	tidy()
func tidy() -> void:
	carried()
	if not game.moves.ready in hand: game.moves.ready = "" if hand.is_empty() else hand[0]

# ---- what the skills do; the others ask here ----
func ruin() -> float: return POWER * fates.values().count("destroyed")
func might(w) -> float:
	var m: float = (1.0 + ruin()) * (1.08 if has("edge") else 1.0) * (1.1 if has("whole") else 1.0) * game.spells.might()
	if w == null: return m
	if has("final") and w.hp < w.kind.hp / 3.0: m *= 1.3
	if has("weak_spot") and w.state in ["stunned", "tired"]: m *= 1.25
	return m
## Spells grow with the Tree.
func power() -> float: return (1.0 + 0.025 * taken.size() + ruin()) * (1.1 if has("whole") else 1.0)
func bond() -> float: return (1.1 if has("shoulder") else 1.0) * (1.1 if has("whole") else 1.0)
func guard() -> float: return 0.9 if has("rooted") else 1.0
func cost(stamina: float) -> float: return 0.0 if has("source") else stamina * (0.75 if has("blood") else 1.0)
func wait(seconds: float) -> float: return seconds * (0.85 if has("tongue") else 1.0)
func line(chance: float) -> float: return (chance + (0.08 if has("line") else 0.0)) * (1.25 if has("welcome") else 1.0)
## The last swing of a combo, or a full heavy one, came down.
func landed(struck: Array) -> void:
	if not has("quake"): return
	var p: Vector3 = game.hero.position
	game.fx.ring(p + Vector3(0, 0.12, 0), ASPECTS.malkuth.tint, 3.0)
	game.fx.puff(p, Color("d9cfa6"), 0.34, 7)
	for w in game.moves._around(3.0): if not w in struck and w.fighting(): game.moves._strike(w, 14.0 * power(), 2.0, 0.5, false)
func dodged() -> void:
	if not has("dazzle"): return
	game.fx.burst(game.hero.position + Vector3(0, 1.2, 0), ASPECTS.hod.tint, 16, 6.0, 0.10)
	for w in game.moves._around(4.0): if w.fighting(): game.moves._strike(w, 6.0 * power(), 0.5, 1.3, false)
func stands_up() -> bool:
	if not has("once_more") or again > 0.0: return false
	again = 180.0
	var h = game.hero
	h.hp = 40.0
	h.safe = 2.0
	game.fx.number(h.position + Vector3(0, 2.1, 0), "Once more!", ASPECTS.netzach.tint, 1.4)
	game.fx.ring(h.position + Vector3(0, 0.2, 0), ASPECTS.netzach.tint, 3.4)
	game.sound("heal", 0.0, 0.7)
	return true

# ---- the aspects ----
func fate(a: String) -> String: return fates.get(a, "")
## A giant has been beaten: you choose what becomes of it. then is called afterwards.
func ask(a: String, then := Callable()) -> void:
	after = then
	if fates.has(a): return _go_on()
	game.grove.open("fate", a)
func settle(a: String, how: String) -> void:
	fates[a] = how
	if how == "destroyed" and game.giant and GIANTS.find_key(a) and game.giant.has_method("crumble") and game.giant.Arena.about(game.giant.key).get("who") == GIANTS.find_key(a): game.giant.crumble()
	var c: Color = ASPECTS[a].tint
	game.fx.ring(game.hero.position + Vector3(0, 0.3, 0), c, 4.0)
	game.fx.burst(game.hero.position + Vector3(0, 1.2, 0), c, 30, 6.0, 0.14)
	game.sound("end_victory" if how == "planted" else "end_defeat", -4.0)
	game.tell(("%s grows in your Seed. A new branch opens: press H." if how == "planted" else "%s is gone, and its strength is yours. A new branch opens: press H.") % ASPECTS[a].name, 7.0)
	_store()
	_go_on()
func _go_on() -> void:
	var f := after
	after = Callable()
	if f.is_valid(): f.call()
## Wherever you are now, what you decided must last.
func _store() -> void:
	game.save()

func open_endings() -> Array:
	var all := fates.values()
	var o := []
	if ORDER.all(func(a): return fate(a) == "planted"): o.append("restore")
	if all.count("destroyed") >= 7: o.append("rule")
	if all.count("planted") >= 4: o.append("live")
	if game.vows.making(): o.append("new")
	if game.vows.ruin(): o.append("destroy")
	return o

# ---- what they think of you ----
func trust(who: String) -> int:
	if who in ["soldiers", "raiders"]: return game.raid.trust[who]
	var n: int = int(swayed.get(who, 0))
	var all := fates.values()
	match who:
		"restorers":                        # the soldiers of the dome were a small part of them
			n += game.raid.trust.soldiers - (1 if game.quest.city_ending != "" else 0)
			for a in ORDER: n += {"planted": 1, "destroyed": -1}.get(fate(a), 0)
		"ascendants": n += all.count("destroyed") - all.count("planted") / 2
		"concord": n += all.count("planted") - all.count("destroyed")
	return n
func stands(who: String) -> String:
	var n := trust(who)
	var much: int = SURE.get(who, 2)
	return "friend" if n >= much else "enemy" if n <= -much else "wary"
func sway(who: String, by: int) -> void: swayed[who] = int(swayed.get(who, 0)) + by
## Which side this one belongs to, or "".
func side_of(w) -> String:
	var f = w.get("faction")
	if f: return f
	return "soldiers" if w.species in ["conductor", "postman", "guard"] and not w.get("band") else ""
## How quickly the people of a faction mind you. Friends let you pass, unless you hit them.
func mood(w) -> float:
	var f := side_of(w)
	return 1.0 if f == "" else {"friend": 0.0, "wary": 1.0, "enemy": 1.5}[stands(f)]

func tick(dt: float) -> void:
	again = maxf(again - dt, 0.0)
	look -= dt
	if look > 0.0: return
	look = 0.7
	_sync()
	if testing(): return
	if game.abroad and game.giant.species in ["journey", "mercy"] and game.dark < 0.05 and not game.in_fight() and game.grove.mode == "" and not game.over:
		if game.giant.species == "journey": for side in game.Giants["journey"].led:       # from a save older than that choice
			var f: String = game.vows.Garrison.FACTION[side]
			if not game.vows.judged.has(f): return game.grove.open("judge", f)
		for who in game.Giants["journey"].settled: if GIANTS.has(who) and not fates.has(GIANTS[who]): return ask(GIANTS[who])
	for f in SIDES:
		var now := stands(f)
		var was: String = stood.get(f, "wary")
		if now == was or game.in_fight() or game.toast.get("time", 0.0) > 0.0 or game.speech.get("time", 0.0) > 0.0: continue
		stood[f] = now
		game.tell({"friend": "%s trust you now. Their people let you pass.", "enemy": "%s see an enemy in you now. Their people notice you sooner.", "wary": "%s do not know what to think of you."}[now] % SIDES[f], 6.0)
		break

# ---- saving ----
func keep() -> Dictionary: return {"fates": fates, "taken": taken, "deeds": deeds, "light": light, "hand": hand, "swayed": swayed, "seen": seen, "stood": stood}.duplicate(true)
func load_from(d: Dictionary) -> void:
	fates = {}
	for a in d.get("fates", {}): if ASPECTS.has(a) and d.fates[a] in ["planted", "destroyed"]: fates[a] = d.fates[a]
	deeds = {}
	for k in d.get("deeds", {}): deeds[k] = int(d.deeds[k])
	swayed = {}
	for k in d.get("swayed", {}): swayed[k] = int(d.swayed[k])
	light = float(d.get("light", 0.0))
	stood = d.get("stood", {}).duplicate()
	seen = d.get("seen", []).filter(func(e): return ENDINGS.has(e))
	var all := []
	for b in SKILLS: for s in SKILLS[b]: all.append(s.id)
	taken = d.get("taken", []).filter(func(s): return s in all)
	if spent() > points(): taken = []
	hand = d.get("hand", []).duplicate()
