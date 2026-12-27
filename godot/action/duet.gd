extends RefCounted
## The joint attack: while an enemy's guard is broken, the key for the special sends you and your monster at it together, once for each time it breaks.
## It costs nothing and leaves the wait of the special alone. What it does beyond the blow follows from the type of the monster.

const Dex := preload("res://action/dex.gd")
const FAR := 7.0
const YOURS := 32.0          # damage of your half, and of your monster's
const ITS := 32.0
const BURNS := 5.0           # Ember: seconds
const HOLDS := {"Tide": 2.5, "Bloom": 1.5}      # how much longer it stands open
const HEALS := 25.0          # Bloom
const JUMPS := 3             # Volt: how many others
const AROUND := 5.0          # Stone: metres
const BARE := 1.5            # Scrap: what your weapon does to it is multiplied by this
const STRIPPED := 8.0        # for so many seconds

var game
var on := false
var mark = null
var from: Vector3
var time := 0.0
var fires := {}              # who burns: seconds left
var bare := {}               # who has lost its armour: seconds left

## Whom you could attack together now.
func other():
	var p = game.partner
	if on or p.species == "" or not p.alive() or not game.hero.state in ["move", "swing", "charge", "dash"] or game.arms.away(): return null
	var best = null
	var score := FAR
	for w in game.wilds:
		if not w.get("broken") or w.paired or not w.alive() or w.get("band") and game.raid.spares(w): continue
		var d: Vector3 = w.position - game.hero.position
		if absf(d.y) > 2.8: continue
		d.y = 0
		if d.length() - w.radius > FAR or game.world.clear(game.hero.position + Vector3(0, 0.8, 0), w.position + Vector3(0, 0.8, 0)) < 1.0: continue
		var s: float = d.length() - w.radius - (99.0 if w == game.locked else 0.0)
		if s < score:
			score = s
			best = w
	return best

func start() -> bool:
	mark = other()
	if mark == null: return false
	on = true
	time = 0.0
	mark.paired = true
	mark.cooldown += 0.5                                # it does not close while you are on your way
	from = game.partner.position
	game.partner.aiming = 0.0
	game.partner.dash = 0.0
	game.hero.together(mark)
	var tint: Color = Dex.TINT[game.partner.kind.type]
	game.fx.puff(from, tint, 0.24, 5)
	game.fx.number(game.hero.position + Vector3(0, 2.2, 0), "Together!", tint, 1.2)
	game.music.voice(game.partner.species, "call", from, -2.0, 1.2)
	return true

func tick(dt: float) -> void:
	for w in fires.keys():
		if not is_instance_valid(w) or not w.alive() or w.out:
			fires.erase(w)
			continue
		var was: float = fires[w]
		fires[w] -= dt
		if ceilf(was * 2.0) != ceilf(fires[w] * 2.0): w.hurt(4.0 * game.partner.might(), Vector3.ZERO, {"type": "Ember", "stagger": 0.0, "own_idea": true})
		if fires.has(w) and fires[w] <= 0.0: fires.erase(w)
	for w in bare.keys():
		bare[w] -= dt
		if bare[w] <= 0.0 or not is_instance_valid(w) or not w.alive(): bare.erase(w)
	if not on: return
	if game.hero.state != "finish" or not is_instance_valid(mark):
		on = false
		return
	time += dt
	# your monster comes at it from the other side
	var p = game.partner
	var way: Vector3 = mark.position - game.hero.position
	way.y = 0
	var goal: Vector3 = mark.position + way.normalized() * (mark.radius + 0.7)
	var k := smoothstep(0.0, 1.0, minf(time / 0.32, 1.0))
	p.position = game.world.settle(from.lerp(goal, k), 0.3)[0]
	p.facing = atan2(mark.position.x - p.position.x, mark.position.z - p.position.z)
	p.rotation.y = p.facing
	p.body.walk = 1.8 if k < 1.0 else 0.0
	p.body.wind = 1.0 if time < game.hero.FINISH.hit else 0.0
	p.body.strike = 0.0 if time < game.hero.FINISH.hit else maxf(1.0 - (time - game.hero.FINISH.hit) * 3.0, 0.0)
	p.body.position.y = 0.0 if k >= 1.0 else 0.7 * sin(k * PI)
	p.body.animate(dt)

func armour(w) -> float: return BARE if w != null and bare.has(w) else 1.0

## Both blows land.
func land() -> void:
	var w = mark
	if not is_instance_valid(w) or not w.alive(): return
	var h = game.hero
	var p = game.partner
	var type: String = p.kind.type
	var tint: Color = Dex.TINT[type]
	var at: Vector3 = w.position + Vector3(0, minf(w.middle(), 1.2), 0)
	var way: Vector3 = w.position - h.position
	way.y = 0
	var near: Array = game.wilds.filter(func(o): return o != w and o.alive() and not (o.get("band") and game.raid.spares(o)) and (o.fighting() or o.notice > 0.0) and absf(o.position.y - w.position.y) < 2.8 and o.position.distance_to(w.position) < 7.0)
	near.sort_custom(func(a, b): return a.position.distance_to(w.position) < b.position.distance_to(w.position))
	var most: float = p.might()
	w.hurt(YOURS * h.tool().damage * h.might(w), way.normalized() * 1.0, {"type": game.arms.edge(), "stagger": 0.0, "breaks": true, "crit": true})
	if w.alive(): w.hurt(ITS * most, Vector3.ZERO, {"type": type, "stagger": 0.0, "breaks": true})
	match type:
		"Ember": if w.alive():
			fires[w] = BURNS
			game.fx.flame(w.position, BURNS, 0.9)
		"Tide": game.fx.ice(w.position, 1.2 + w.radius, 9, HOLDS.Tide)
		"Bloom":
			game.fx.thorns(w.position, 1.4 + w.radius)
			h.heal(HEALS)
		"Volt":
			game.fx.bolt(w.position)
			for o in near.slice(0, JUMPS):
				game.fx.rope(at, o.position + Vector3(0, o.middle(), 0), tint)
				game.fx.bolt(o.position)
				o.hurt(30.0 * most, Vector3.ZERO, {"type": type, "stagger": 0.9, "breaks": true})
		"Stone":
			game.fx.crack(w.position, AROUND * 0.7, tint)
			game.fx.ring(w.position + Vector3(0, 0.2, 0), tint, AROUND)
			for o in near:
				var d: Vector3 = o.position - w.position
				d.y = 0
				if d.length() < AROUND + o.radius: o.hurt(18.0 * most, d.normalized() * 5.0, {"type": type, "stagger": 1.4, "breaks": true})
		"Scrap": if w.alive():
			bare[w] = STRIPPED
			game.fx.number(at + Vector3(0, 1.0, 0), "Armour off!", tint, 1.1)
	if w.alive() and w.state == "stunned": w.cooldown += HOLDS.get(type, 0.0)
	game.strokes.tremble(w, 1.2)
	game.strokes.frame(at)
	game.impact(at, h.forward(), 1.1, tint)
	game.fx.star(at, tint, 3.0)
	game.freeze(0.16)
	game.shake(0.45)
	game.sound("hit_super", -2.0, 1.0)
	var noise: String = {"Ember": "attack_ember", "Tide": "attack_tide", "Bloom": "attack_bloom", "Volt": "attack_volt", "Stone": "attack_stone", "Scrap": "attack_scrap"}[type]
	game.sound(noise, -3.0)
	game.aura.gain(500, "duet")
