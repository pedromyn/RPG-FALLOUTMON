extends RefCounted
## The moves the guardians teach the hero: one for helping a guardian, another for beating it. One button, and you pick which is ready.
## Which moves you know follows from how you settled each guardian, so an old save has them too.

## wait: seconds until it is ready again. cost: stamina.
const ALL := {
	"guard": {"name": "Spring guard", "from": "Basinback", "note": "Water blocks the next hit and heals you a little", "wait": 14.0, "cost": 15.0, "tint": Color("5fd0ea")},
	"drop": {"name": "Stone drop", "from": "Basinback", "note": "Leap at them and slam the ground", "wait": 10.0, "cost": 25.0, "tint": Color("d8c6a0")},
	"flash": {"name": "Lighthouse flash", "from": "Pharnacle", "note": "Light stuns everything around you", "wait": 18.0, "cost": 20.0, "tint": Color("ffe58a")},
	"kindle": {"name": "Kindled blade", "from": "Mapinguard", "note": "Your weapon burns and sets fire to what it hits", "wait": 26.0, "cost": 20.0, "tint": Color("ff9a3a")},
	"coal": {"name": "Coal throw", "from": "Mapinguard", "note": "Hurls a burning coal that explodes", "wait": 11.0, "cost": 25.0, "tint": Color("ff6a2a")},
	"claw": {"name": "Great claw", "from": "Pharnacle", "note": "Drags an enemy to you", "wait": 8.0, "cost": 20.0, "tint": Color("ff8a5c")},
	# what the beings of the two stories beside the journey leave you: what they do is in gifts.gd
	"remember": {"name": "Remembrance", "from": "Olvido", "note": "For a while each of your blows comes a second time, as an echo", "wait": 26.0, "cost": 20.0, "tint": Color("ffd890")},
	"second_wind": {"name": "Second wind", "from": "Afã", "note": "For a while a perfect dodge gives back all your stamina, and your next blow is much stronger", "wait": 24.0, "cost": 10.0, "tint": Color("ffc23c")},
	"shelter": {"name": "Shelter", "from": "YH", "note": "Wings keep every blow off you and your monster, and give a part of it back when they open", "wait": 24.0, "cost": 25.0, "tint": Color("ffe7a6")},
	"blind_spot": {"name": "Blind spot", "from": "Oco", "note": "They lose sight of you, and your first blow is much stronger", "wait": 22.0, "cost": 20.0, "tint": Color("ff5a42")},
	"devour": {"name": "Devour", "from": "Depois", "note": "A hand of darkness swallows the next blow at you and throws it back", "wait": 16.0, "cost": 20.0, "tint": Color("7a5ae0")},
	"prism": {"name": "Prism", "from": "Zênite", "note": "For a while all you do is of the type that hurts your target most", "wait": 26.0, "cost": 20.0, "tint": Color("b57bff")},
	# the spells of the Tree, one on each branch: what they do is in spells.gd
	"roots": {"name": "Rising roots", "from": "Malkuth", "note": "Roots break out of the ground and hold everything around your target", "wait": 12.0, "cost": 25.0, "tint": Color("c98a4a")},
	"thread": {"name": "Thread of light", "from": "Yesod", "note": "You shoot forward along a thread and cut whatever is in the way", "wait": 7.0, "cost": 20.0, "tint": Color("a77be8")},
	"double": {"name": "The other you", "from": "Hod", "note": "They go after your double for a while, and then it bursts", "wait": 22.0, "cost": 20.0, "tint": Color("ff9a4a")},
	"dawn": {"name": "Second dawn", "from": "Netzach", "note": "Heals you little by little, and wakes a dizzy monster", "wait": 28.0, "cost": 20.0, "tint": Color("6fd08a")},
	"petals": {"name": "Circle of petals", "from": "Tiferet", "note": "In the circle your weapon does 40% more damage", "wait": 24.0, "cost": 20.0, "tint": Color("ffd45a")},
	"sentence": {"name": "Sentence", "from": "Gevurah", "note": "A sword of light falls on your target", "wait": 15.0, "cost": 30.0, "tint": Color("f0553f")},
	"open_hand": {"name": "Open hand", "from": "Chesed", "note": "Pushes everyone away and heals you and your monster", "wait": 20.0, "cost": 25.0, "tint": Color("5aa8f0")},
	"web": {"name": "Web of streets", "from": "Binah", "note": "Draws the enemies around your target together and holds them", "wait": 16.0, "cost": 25.0, "tint": Color("aab4e8")},
	"pages": {"name": "Loose pages", "from": "Chokhmah", "note": "Seven pages find their own way to your enemies", "wait": 11.0, "cost": 20.0, "tint": Color("fff0c8")},
	"crown": {"name": "Crown of light", "from": "Keter", "note": "Aura mode begins at once", "wait": 75.0, "cost": 30.0, "tint": Color("fff4d8")}}
const LEAP := 0.62           # seconds in the air
const SLAM := 3.3            # how far the slam reaches
const SHINE := 7.5           # how far the light reaches
const HOT := 10.0            # seconds your weapon burns
const HURL := 13.0           # how far you throw the coal
const BLAST := 2.8           # and how far it explodes
const GRAB := 11.0           # how far the claw reaches

var game
var ready := ""              # the one on the button
var waits := {}              # move: seconds left
var told := []               # those you were told about
var from := Vector3.ZERO     # the leap
var to := Vector3.ZERO
var hot := 0.0               # your weapon burns
var alight := {}             # monsters it set on fire: seconds left
var mark = null              # what the claw is thrown at
var prey = null              # on its way to you in it

func known() -> Array:
	var all := []
	if game.quest.ending != "": all.append("drop" if game.quest.ending == "beaten" else "guard")      # catching it counts as helping
	if game.quest.sea_ending != "": all.append("claw" if game.quest.sea_ending == "beaten" else "flash")
	if game.quest.rail_ending != "": all.append("coal" if game.quest.rail_ending == "beaten" else "kindle")
	return all + game.gifts.known() + game.tree.spells()

func part(m: String) -> float: return 1.0 - waits.get(m, 0.0) / game.tree.wait(ALL[m].wait)

## After loading: nothing to announce.
func start(pick := "") -> void:
	told = known()
	var hand: Array = game.tree.carried()
	ready = pick if pick in hand else ("" if hand.is_empty() else hand[0])

func next() -> void:
	var all: Array = game.tree.carried()
	if all.size() < 2: return
	ready = all[(all.find(ready) + 1) % all.size()]
	game.sound("hover", -8.0)

func tick(dt: float) -> void:
	for m in waits.keys(): waits[m] = maxf(waits[m] - dt, 0.0)
	for m in known():
		if m in told or game.in_fight() or game.toast.get("time", 0.0) > 0.0: continue
		game.tree._to_hand(m)
		game.tell("%s taught you a move: %s. %s. Press R." % [ALL[m].from, ALL[m].name, ALL[m].note] + (" T picks another." if game.tree.carried().size() > 1 else ""), 8.0)
		game.sound("confirm", -4.0)
		game.save()
	_smoulder(dt)
	if prey:
		var d: Vector3 = game.hero.position - prey.position
		d.y = 0
		if not prey.alive() or d.length() < 1.5 + prey.radius: prey = null
		else:
			prey.position = game.world.settle(prey.position + d.limit_length(22.0 * dt), prey.radius)[0]
			game.fx.rope(game.hero.body.hand_place(), prey.position + Vector3(0, prey.middle(), 0), ALL.claw.tint)

## Your weapon burns, and what it struck burns on.
func _smoulder(dt: float) -> void:
	hot = maxf(hot - dt, 0.0)
	if hot > 0.0 and fmod(game.clock, 0.07) < dt:
		game.fx.burst(game.hero.body.blade(randf_range(0.3, 1.05)), Color("ffb04a") if randf() < 0.6 else Color("ff6a2a"), 1, 0.8, 0.09)
	for w in alight.keys():
		if not is_instance_valid(w) or not w.alive() or not w.fighting(): alight.erase(w)
		else:
			var was: float = alight[w]
			alight[w] = was - dt
			if floorf(was) != floorf(was - dt):
				game.fx.burst(w.position + Vector3(0, w.middle(), 0), Color("ff8a3a"), 5, 2.0, 0.10)
				w.hurt(5.0, Vector3.ZERO, {"type": "Ember", "stagger": 0.0})
			if alight.get(w, 0.0) <= 0.0: alight.erase(w)

## A swing has landed. Returns what its damage is multiplied by.
func burning(w) -> float:
	var crown: float = game.tricks.city.might()
	if hot <= 0.0: return crown
	alight[w] = 3.0
	return 1.3 * crown

## Returns whether it began.
func cast() -> bool:
	var h = game.hero
	if ready == "" or not h.state in ["move", "swing"] or waits.get(ready, 0.0) > 0.0 or h.stamina < game.tree.cost(ALL[ready].cost): return false
	if ready in game.tree.taken and not game.spells.can(ready): return false
	if ready == "claw" and _nearest() == null or ready == "coal" and _nearest(HURL) == null: return false
	waits[ready] = game.tree.wait(ALL[ready].wait)
	if game.tree.has("memory") and ready in game.tree.taken and ready != "crown" and randf() < 0.25: waits[ready] = 0.0
	h.stamina -= game.tree.cost(ALL[ready].cost)
	h.rest = 0.6
	h.crouched = false
	h.act = ready
	h._enter("cast")
	h.velocity = Vector3.ZERO
	if ready in game.gifts.FROM.values(): game.gifts.begin(ready)
	if ready in game.tree.taken: game.spells.begin(ready)
	match ready:
		"guard":
			h.body.restart("Spell_Simple_Shoot", 0.08, 1.6)
			h.shield = 5.0
			h.water = true
			h.heal(15.0)
			for k in 3: game.later(k * 0.10, func(): game.fx.ring(h.position + Vector3(0, 0.15 + 0.5 * k, 0), ALL.guard.tint, 1.7 - 0.2 * k))
		"drop":
			from = h.position
			var w = _nearest(6.5)
			var way: Vector3 = w.position - from if w else h.forward() * 3.0
			way.y = 0
			to = game.world.settle(from + way.limit_length(maxf(way.length() - (w.radius + 0.6 if w else 0.0), 0.0)), 0.32)[0]
			if absf(to.y - from.y) > 1.2 or game.world.clear(from + Vector3(0, 1, 0), to + Vector3(0, 1, 0)) < 1.0: to = from      # not through a wall
			if way.length() > 0.2: h.facing = atan2(way.x, way.z)
			h.safe = LEAP + 0.1
			h.body.restart("Sword_Attack", 0.08, 0.55, 0.05)
			game.fx.warn(to, SLAM, LEAP, Vector3.ZERO, ALL.drop.tint)
			game.sound("step_tall", -2.0, 0.8)
		"flash":
			h.body.restart("Spell_Simple_Shoot", 0.08, 1.2)
			game.fx.ring(h.position + Vector3(0, 1.6, 0), ALL.flash.tint, 1.0)
			game.sound("tile_ignite", -6.0, 1.5)
		"kindle":
			hot = HOT
			h.body.restart("Spell_Simple_Shoot", 0.08, 1.3)
			game.fx.ring(h.position + Vector3(0, 0.2, 0), ALL.kindle.tint, 1.8)
			game.fx.burst(h.body.blade(0.8), ALL.kindle.tint, 16, 4.0, 0.12)
			game.sound("tile_ignite", -3.0, 0.9)
		"coal":
			h._aim(Vector3.ZERO)
			var w = _nearest(HURL)
			mark = w
			h.facing = atan2(w.position.x - h.position.x, w.position.z - h.position.z)
			h.body.restart("Sword_Attack", 0.08, 1.2, 0.2)
		"claw":
			prey = null
			h._aim(Vector3.ZERO)
			var w = _nearest()
			mark = w
			h.facing = atan2(w.position.x - h.position.x, w.position.z - h.position.z)
			h.body.restart("Spell_Simple_Shoot", 0.08, 1.4)
	return true

## The hero in the middle of a move. Returns whether it is over.
func act(t: float, was: float) -> bool:
	var h = game.hero
	if h.act in game.gifts.FROM.values(): return t > 0.4
	if h.act in game.tree.taken: return game.spells.act(h.act, t, was)
	match h.act:
		"guard": return t > 0.35
		"drop":
			var k := minf(t / LEAP, 1.0)
			if k < 1.0:
				h.position = from.lerp(to, k)
				h.lift = 2.1 * sin(PI * pow(k, 0.8))
				return false
			if was < LEAP:
				h.position = to
				h.lift = 0.0
				game.shake(0.45)
				game.freeze(0.10)
				game.sound("hit_super", -2.0, 0.7)
				game.fx.puff(to, Color("d9cfa6"), 0.45, 10)
				game.fx.ring(to + Vector3(0, 0.12, 0), ALL.drop.tint, SLAM)
				for w in _around(SLAM): _strike(w, 30.0, 6.0, 1.2, true)
			return t > LEAP + 0.32
		"flash":
			if was < 0.28 and t >= 0.28:
				var top: Vector3 = h.position + Vector3(0, 2.0, 0)
				for k in 12: game.fx.beam(top, h.position + Basis(Vector3.UP, k * TAU / 12.0) * Vector3(0, 0.4, SHINE), ALL.flash.tint, 0.22)
				game.fx.ring(h.position + Vector3(0, 0.3, 0), ALL.flash.tint, SHINE)
				game.fx.burst(top, Color("fff6c8"), 18, 7.0, 0.09)
				game.sound("round", -3.0, 1.4)
				game.shake(0.12)
				for w in _around(SHINE): _strike(w, 5.0, 0.5, 2.4, false)
			return t > 0.55
		"kindle": return t > 0.40
		"coal":
			if was < 0.24 and t >= 0.24:
				var w = mark
				var p: Vector3 = w.position + (w.velocity * 0.4).limit_length(1.5)
				var over: Vector3 = Vector3(0, w.middle() if w.radius > 1.0 else 0.0, 0)
				game.fx.lob(h.body.hand_place(), p + over, 0.5, "oil")
				game.sound("attack_neutral", -4.0, 0.7)
				game.later(0.5, func():
					game.fx.ring(p + Vector3(0, 0.15, 0), ALL.coal.tint, BLAST)
					game.fx.burst(p + Vector3(0, 0.5, 0), Color("ffb04a"), 22, 6.0, 0.13)
					game.fx.flame(p, 0.7, 1.6)
					game.sound("hit_super", -3.0, 0.7)
					game.shake(0.3)
					for x in game.wilds.filter(func(o): return _fair(o) and Vector2(o.position.x - p.x, o.position.z - p.z).length() < BLAST + o.radius):
						var d: Vector3 = x.position - p
						d.y = 0
						x.hurt(34.0, d.normalized() * 4.0, {"type": "Ember", "stagger": 0.9, "breaks": true}))
			return t > 0.55
		"claw":
			if was < 0.22 and t >= 0.22:
				var w = mark
				if w.alive() and w.position.distance_to(h.position) < GRAB + 3.0:
					for k in 3:                              # three nails
						var side: Vector3 = h.forward().cross(Vector3.UP) * (k - 1) * 0.45 + Vector3(0, 0.25 if k == 1 else 0.0, 0)
						game.fx.beam(h.body.hand_place(), w.position + Vector3(0, w.middle(), 0) + side, ALL.claw.tint, 0.3)
					game.fx.burst(w.position + Vector3(0, w.middle(), 0), ALL.claw.tint, 14, 4.0, 0.10)
					game.sound("attack_scrap", -3.0, 0.7)
					_strike(w, 14.0, 0.0, 1.1, true)
					if w.alive() and w.radius < 0.9 and not w in [game.guardian, game.crab, game.stoker, game.master]: prey = w      # guardians are too heavy
			return t > 0.6
	return true

func _strike(w, damage: float, push: float, stagger: float, breaks: bool) -> void:
	var d: Vector3 = w.position - game.hero.position
	d.y = 0
	w.hurt(damage, d.normalized() * push, {"type": game.gifts.kind(w, ""), "stagger": stagger, "breaks": breaks})

func _fair(w) -> bool: return w.alive() and absf(w.position.y - game.hero.position.y) < 2.8 and not (w.get("band") and game.raid.spares(w))
## Those in reach that fight you, or that you could strike anyway.
func _around(far: float) -> Array: return game.wilds.filter(func(w): return _fair(w) and Vector2(w.position.x - game.hero.position.x, w.position.z - game.hero.position.z).length() < far + w.radius)

func _nearest(far := GRAB):
	if game.locked and _fair(game.locked) and game.locked.position.distance_to(game.hero.position) < far: return game.locked
	var best = null
	var score := 99.0
	for w in _around(far):
		var d: Vector3 = w.position - game.hero.position
		d.y = 0
		var s: float = d.length() + 3.0 * absf(game.hero.forward().angle_to(d)) + (0.0 if w.fighting() else 12.0)
		if s < score and game.world.clear(game.hero.position + Vector3(0, 1, 0), w.position + Vector3(0, 1, 0)) >= 1.0:
			score = s
			best = w
	return best
