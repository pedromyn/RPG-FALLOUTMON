extends Node3D
## Your active monster. It follows you, attacks on its own and uses its special when you ask.

const Monster := preload("res://showcase/monster.gd")
const Shot := preload("res://action/shot.gd")
const Dex := preload("res://action/dex.gd")
const Tricks := preload("res://action/tricks.gd")

var game
var species := ""
var team: Array = []       # the ones you carry, in the order you met them
var box: Array = []        # the ones that wait with Tamsin
var xp := {}               # species -> what it has learned in fights
var bodies := {}
var body
var kind: Dictionary
var facing := 0.0
var spit := 1.5
var burst := {}            # species -> time until its special is ready
var aiming := 0.0
var big := false
var target
var dash := 0.0            # the run-up of those that ram
var struck: Array = []
var swap := 0.0
var jump := 0.0            # Cobblekit's leap
var from: Vector3
var spot: Vector3
var candles := 0.0         # Candelhart's ring of flames: seconds left
var burns := 0.0           # what the ring does to an enemy each time
var ring: Node3D
# the enemies go after it too. It never falls for good: it gets dizzy, and another one can take its place meanwhile
const GRIT := 95.0
const DIZZY := 7.0
var grit := {}             # species -> how much it can still take
var reeling := {}          # species -> how much longer it is dizzy
var white := 0.0
var safe := 0.0
var calm := 0.0            # since the last blow
var velocity := Vector3.ZERO
var radius := 0.4
var state := "move"        # for those who aim at it as they aim at you
var hidden := false
var crouched := false
var noise := 0.0

func alive() -> bool: return species != "" and reeling.get(species, 0.0) <= 0.0 and jump <= 0.0
func toughness() -> float: return GRIT * Dex.grown(level(), 0.16, 0.06)
func part() -> float: return grit.get(species, toughness()) / toughness()

## Something hit it.
func knock(damage: float, push: Vector3) -> void:
	if not alive() or safe > 0.0 or game.over or game.gifts.covers(damage): return
	safe = 0.8
	if game.tree.has("bound"): damage *= 0.6
	calm = 0.0
	white = 1.0
	velocity = push * 1.4
	grit[species] = grit.get(species, toughness()) - damage * 0.7
	game.fx.burst(position + Vector3(0, 0.7, 0), Color("ffd0a0"), 5)
	game.fx.number(position + Vector3(0, 1.4, 0), str(roundi(damage * 0.7)), Color("ffb08a"), 0.8)
	game.sound("hit_normal", -10.0, 1.2)
	if grit[species] > 0.0: return
	reeling[species] = DIZZY * (0.5 if game.tree.has("bound") else 1.0)
	grit[species] = toughness()
	aiming = 0.0
	dash = 0.0
	game.fx.number(position + Vector3(0, 1.8, 0), "%s is dizzy!" % kind.name, Color("ffd45a"))
	game.sound("faint", -10.0, 1.4)
	game.music.voice(species, "down", position, -4.0, 1.15)

## Wide awake again.
func revive() -> void:
	reeling.erase(species)
	grit.erase(species)

func has(which: String) -> bool: return which in team or which in box
func level(which := "") -> int: return Dex.level(xp.get(which if which else species, 0.0))
func might() -> float: return Dex.grown(level(), 0.12, 0.05) * (1.15 if "whistle" in game.hero.finds else 1.0) * game.tree.bond()
## Specials come back sooner from level 3 and hit harder from level 5.
func wait() -> float: return kind.wait * (0.75 if level() >= 3 else 1.0) * (0.8 if "seeds" in game.hero.finds else 1.0)
func punch() -> float: return (1.4 if level() >= 5 else 1.0)

## The monster that is out learns from every fight.
func gain(amount: float) -> void:
	game.tree.shine(amount)
	learn(amount * (1.25 if "treats" in game.hero.finds else 1.0) * (1.25 if game.tree.has("student") else 1.0))
	if game.abroad: for m in team: if m != species: xp[m] = xp.get(m, 0.0) + amount * 0.4      # on the long way outside the dome the others you carry learn a part of it
## Out there one that is behind learns faster, up to three times.
func behind(lv: int) -> float: return clampf(1.0 + 0.25 * (lv - level()), 1.0, 3.0) if game.abroad else 1.0
func learn(amount: float) -> void:
	var was := level()
	xp[species] = xp.get(species, 0.0) + amount
	var now := level()
	if now == was: return
	var more := "It hits harder."
	if was < 3 and now >= 3: more = "%s comes back sooner." % kind.special
	if was < 5 and now >= 5: more = "%s is stronger." % kind.special
	body.hop = 1.4
	game.fx.ring(position + Vector3(0, 0.2, 0), Dex.TINT[kind.type], 1.6)
	game.sound("end_victory", -10.0, 1.5)
	game.tell("%s is now level %d! %s" % [kind.name, now, more], 5.0)

func join(new_one: String, learned := 0.0) -> void:
	xp[new_one] = maxf(xp.get(new_one, 0.0), learned)
	if team.size() >= Dex.TEAM:
		box.append(new_one)
		return
	team.append(new_one)
	burst[new_one] = 0.0
	if bodies.has(new_one): return
	var b := Monster.new()
	b.species = new_one
	b.scale = Vector3.ONE * Dex.MONSTERS[new_one].size
	b.visible = false
	add_child(b)
	if new_one == "basinback": b.flow(true)
	bodies[new_one] = b
	if species == "": call_out(new_one)

## Leaves one with Tamsin, or fetches one from her.
func leave(which: String) -> bool:
	if team.size() < 2 or not which in team: return false
	if which == species:
		swap = 0.0
		call_out(team[(team.find(which) + 1) % team.size()])
	team.erase(which)
	box.append(which)
	return true

func take(which: String) -> bool:
	if team.size() >= Dex.TEAM or not which in box: return false
	box.erase(which)
	join(which)
	return true

## Gives one to somebody else for good.
func give_away(which: String) -> bool:
	if which in team and not leave(which): return false
	box.erase(which)
	xp.erase(which)
	return true

## Only one monster is out at a time.
func call_out(which: String) -> bool:
	if which == species or not which in team or swap > 0.0: return false
	if body:
		body.visible = false
		game.fx.puff(position + Vector3(0, 0.2, 0), Color("fff3dc"), 0.3, 8)
		swap = 1.0
	species = which
	kind = Dex.MONSTERS[which]
	body = bodies[which]
	body.visible = true
	body.hop = 0.7
	aiming = 0.0
	dash = 0.0
	jump = 0.0
	spit = 1.2
	game.sound("turn", -8.0, 1.3)
	return true

func ready_part() -> float:
	return 1.0 - burst[species] / wait()

func ask() -> void:
	if reeling.get(species, 0.0) > 0.0: return game.sound("invalid", -10.0)
	if burst[species] > 0.0 or aiming > 0.0 or dash > 0.0 or jump > 0.0: return
	if kind.type == "Ember" and game.world.towers.at_brambles(game.hero.position):
		var to: Vector3 = game.world.towers.PLACE + game.world.towers.BRAMBLES - position
		facing = atan2(to.x, to.z)
		body.strike = 1.0
		burst[species] = wait()
		game.sound("tile_ignite", -4.0)
		game.fx.lob(position + Vector3(0, 0.8, 0), position + to, 0.4, "coal")
		game.later(0.4, func():
			game.world.towers.burn(game.fx)
			game.sound("attack_ember", -3.0, 0.7)
			game.save())
		return
	if species in ["sodger", "sodger_ruined", "parcoil", "candelhart", "basinback", "barbotter", "shenmira", "ramophone"] + Tricks.HELPERS: target = null     # these help you, no enemy needed
	else:
		target = game.locked if game.locked else _nearest(11.0, false)
		if target == null:
			game.sound("invalid", -10.0)
			return
	big = true
	aiming = 0.45
	game.music.voice(species, "call", position, -3.0, 1.1)
	body.move = _pose_move()
	burst[species] = wait()
	game.sound("tile_ignite" if species == "atrilebre" else "confirm", -6.0)

func _nearest(reach: float, own_idea: bool):
	var best = null
	for w in game.wilds:
		if not w.alive() or w.get("band") and game.raid.spares(w) or (own_idea and (not game.after_you(w) or w.get("tricked"))): continue
		var d: float = w.position.distance_to(position)
		if absf(w.position.y - position.y) > 2.8 and d < 9.0: continue
		if d < reach and game.world.clear(position + Vector3(0, 0.8, 0), w.position + Vector3(0, 0.8, 0)) >= 1.0:
			reach = d
			best = w
	return best

func tick(dt: float) -> void:
	var hero = game.hero
	for k in burst: burst[k] = maxf(burst[k] - dt, 0.0)
	swap = maxf(swap - dt, 0.0)
	spit -= dt
	safe = maxf(safe - dt, 0.0)
	calm += dt
	for k in reeling: reeling[k] = maxf(reeling[k] - dt, 0.0)
	for k in grit: if k != species or calm > 4.0: grit[k] = minf(grit[k] + 12.0 * dt, GRIT * (1.0 + 0.16 * (level(k) - 1)))
	var dazed: bool = reeling.get(species, 0.0) > 0.0
	body.dizzy = dazed
	white = maxf(white - dt * 7.0, 0.0)
	body.flash(white)
	if velocity.length() > 0.05:
		position = game.world.settle(position + velocity * dt, 0.3)[0]
		velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-8.0 * dt))
	_candles(dt)
	var to: Vector3 = hero.position + Basis(Vector3.UP, hero.facing) * Vector3(1.5, 0, 0.35) - position
	to.y = 0
	var speed := clampf((to.length() - 0.35) * 2.6, 0.0, 7.0)
	if jump > 0.0:
		body.move = "pounce"
		body.strike = 0.85
		_leap(dt)
		return
	if to.length() > 14.0 or absf(hero.position.y - position.y) > 2.2 and to.length() < 6.0 and dash <= 0.0:                         # never left behind
		position = hero.position - hero.forward()
		game.fx.puff(position)
	if dash > 0.0:
		_dash(dt)
		speed = 0.0
	elif dazed: speed *= 0.35
	elif aiming > 0.0:
		speed = 0.0
		aiming -= dt
		if target != null and not target.alive(): aiming = 0.0
		else:
			if target != null:
				var d: Vector3 = target.position - position
				facing = lerp_angle(facing, atan2(d.x, d.z), 1.0 - exp(-14.0 * dt))
			body.wind = move_toward(body.wind, 1.0, dt * 5.0)
			if aiming <= 0.0: _act()
	else:
		body.wind = move_toward(body.wind, 0.0, dt * 6.0)
		if speed > 0.1: facing = lerp_angle(facing, atan2(to.x, to.z), 1.0 - exp(-10.0 * dt))
		elif not game.in_fight(): facing = lerp_angle(facing, hero.facing, 1.0 - exp(-3.0 * dt))
		if spit <= 0.0 and not hero.crouched and not game.over:
			target = _nearest(8.0, true)
			spit = 0.4
			if target:
				big = false
				aiming = 0.3
				body.move = _pose_move()
				spit = kind.rest
	body.strike = move_toward(body.strike, 0.0, dt * 4.0)
	if aiming <= 0.0 and dash <= 0.0 and body.strike <= 0.05: body.move = ""
	body.walk = 1.8 if dash > 0.0 else clampf(speed / 3.0, 0.0, 1.8)
	position = game.world.settle(position + to.normalized() * minf(speed * dt, to.length()), 0.3)[0]
	rotation.y = facing
	body.position.y = lerpf(body.position.y, game.world.sink(position) if not species in ["filamoth", "acendelume", "guaxinistro", "abeluz", "morcelata", "medulustre", "naufraguim", "lunaleia"] else 0.0, 1.0 - exp(-10.0 * dt))
	body.animate(dt)

func _hit(w, damage: float, stagger: float, breaks := false) -> void:
	_strike(w, damage * might() * (punch() if big else 1.0), stagger, kind.type, not big, breaks)

## Hits everything in a strip before it.
func _line(far: float, wide: float, damage: float, stagger: float, breaks := false) -> void:
	var ahead := Vector3(sin(facing), 0, cos(facing))
	for w in game.wilds:
		var d: Vector3 = w.position - position
		d.y = 0
		var along := d.dot(ahead)
		if w.alive() and along > 0.0 and along < far and (d - ahead * along).length() < wide + w.radius: _hit(w, damage, stagger, breaks)

## Also for what lands later, when another monster may be out already.
func _strike(w, damage: float, stagger: float, type: String, own_idea: bool, breaks := false) -> void:
	var d: Vector3 = w.position - position
	d.y = 0
	if game.tree.has("shared") and game.hero.state != "down": game.hero.hp = minf(game.hero.hp + 1.5, 100.0)
	w.hurt(damage, d.normalized() * (1.0 + stagger * 2.0), {"type": type, "stagger": stagger, "own_idea": own_idea, "breaks": breaks})
	if w.is_inside_tree() and damage > 0.0: game.claws.helped(w, d.normalized(), damage, not own_idea)

## The flames of Candlelight walk with you and burn what comes close.
func _candles(dt: float) -> void:
	if ring == null:
		ring = Node3D.new()
		ring.top_level = true
		add_child(ring)
		for k in 9:
			var f: Node3D = game.fx.fire(0.75, false)
			f.position = Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 9.0) * 2.3
			ring.add_child(f)
	var was := candles
	candles = maxf(candles - dt, 0.0)
	ring.visible = candles > 0.0
	if candles <= 0.0: return
	ring.position = game.hero.position
	ring.rotation.y += dt * 1.6
	ring.scale = Vector3.ONE * minf(minf((6.0 - candles) * 5.0, candles * 4.0), 1.0) + Vector3.ONE * 0.001
	if ceilf(was / 0.6) == ceilf(candles / 0.6): return
	for w in game.wilds:
		if w.alive() and game.after_you(w) and w.position.distance_to(ring.position) < 2.5 + w.radius: _strike(w, burns, 0.0, "Volt", true)

func _throw(speed: float, damage: float, size: float, stagger: float) -> void:
	var s := Shot.new()
	s.game = game
	s.position = position + Vector3(0, 0.75, 0) + Vector3(sin(facing), 0, cos(facing)) * 0.35
	s.velocity = (target.position + Vector3(0, target.middle(), 0) - s.position).normalized() * speed
	s.damage = damage * might() * (punch() if big else 1.0)
	s.stagger = stagger
	s.size = size
	s.type = kind.type
	s.own_idea = not big
	s.tint = {"delfang": Color("4fb0ff"), "reeleon": Color("d8def0"), "barbotter": Color("ff7a24"), "boitawake": Color("ff7a24"), "ramophone": Color("ffe27a"), "shenmira": Color("ff9ae0")}.get(species, Tricks.TINT.get(species, Tricks.City.TINT.get(species, Color("5fd0ea"))))
	game.shots.append(s)
	game.add_child(s)

## How the monster holds itself in the attack it is about to make.
func _pose_move() -> String:
	match species.get_slice("_", 0):
		"sodger": return "wall" if big else "thorns"
		"filamoth": return "bolts"
		"cobblekit": return "pounce"
		"lamperon": return "beam" if big else "peck"
	return ""

func _act() -> void:
	body.strike = 1.0
	body.wind = 0.0
	var power := might()
	if Tricks.fights(species): return game.tricks.help(self)
	match species.get_slice("_", 0):
		"beakerbill":
			var at: Vector3 = target.position
			var hard := 24.0 * power * punch() if big else 9.0 * power
			var own := not big
			game.fx.lob(position + Vector3(0, 0.8, 0), at, 0.45, "flask")
			game.later(0.45, func():
				game.fx.puddle(at, 1.2, 2.0 if not own else 1.0)
				game.fx.burst(at + Vector3(0, 0.3, 0), Color("8fff5a"), 14 if not own else 6)
				for w in game.wilds:
					if w.alive() and w.position.distance_to(at) < (2.4 if not own else 1.1) + w.radius: _strike(w, hard, 0.0 if own else 1.0, "Tide", own))
			game.sound("attack_tide", -8.0, 1.3)
		"bellopus":
			if big:
				_hit(target, 14.0, 2.4)
				for k in 3: game.fx.ring(target.position + Vector3(0, 0.3 + 0.4 * k, 0), Color("ff9aa4"), 1.3)
			else: _throw(12.0, 9.0, 0.14, 0.0)
			game.sound("attack_tide", -7.0, 0.8)
		"barbotter":
			if big: game.hero.heal(35.0 * punch())
			else: _throw(11.0, 9.0, 0.14, 0.0)
			game.sound("attack_ember", -10.0, 1.2)
		"boilpup", "flukejaw":
			dash = 0.8 if big else 0.6
			struck.clear()
			game.sound("tile_steam" if species == "boilpup" else "attack_tide", -8.0, 1.1)
		"umisento":
			if big:
				var ahead := Vector3(sin(facing), 0, cos(facing))
				game.fx.wave(position, ahead, 10.0, 0.7)
				_line(10.0, 1.5, 24.0, 1.2)
			else: _throw(11.0, 10.0, 0.18, 0.0)
			game.sound("attack_tide", -5.0 if big else -11.0, 0.7)
		"shenmira":
			if big:
				game.hero.shield = 6.0
				game.fx.puff(game.hero.position + Vector3(0, 0.4, 0), Color("f6e6f4"), 0.5, 12)
				for w in game.wilds: if w.alive() and game.after_you(w) and w.position.distance_to(position) < 9.0: _hit(w, 5.0, 1.3)
				game.sound("tile_steam", -5.0)
			else:
				_throw(12.0, 9.0, 0.15, 0.0)
				game.sound("attack_tide", -11.0, 1.3)
		"sodger":
			if big:
				game.hero.shield = 8.0 * punch()
				game.fx.ring(game.hero.position + Vector3(0, 0.1, 0), Color("a8e07a"), 1.6)
				game.fx.number(game.hero.position + Vector3(0, 1.9, 0), "Turf wall", Color("b8f07a"), 0.9)
			else:
				var at: Vector3 = target.position
				game.fx.thorns(at, 0.9)
				for w in game.wilds:
					if w.alive() and w.position.distance_to(at) < 1.0 + w.radius: _hit(w, 9.0, 0.0)
			game.sound("attack_bloom", -8.0, 1.1)
		"reeleon":
			if big:
				game.light_up(target, 6.0 * punch())
				_hit(target, 8.0, 0.8)
				game.sound("attack_volt", -8.0, 1.4)
			else:
				_throw(13.0, 9.0, 0.15, 0.0)
				game.sound("attack_scrap", -12.0, 1.3)
		"parcoil":
			if big:
				game.hero.heal(20.0 * punch())
				game.hero.stamina = 100.0
				game.fx.lob(position + Vector3(0, 0.8, 0), game.hero.position + Vector3(0, 0.8, 0), 0.4)
				game.fx.ring(game.hero.position + Vector3(0, 0.1, 0), Color("ffb3c8"), 1.6)
			else:
				var at: Vector3 = target.position
				game.fx.lob(position + Vector3(0, 0.8, 0), at, 0.5)
				game.later(0.5, func():
					game.fx.burst(at + Vector3(0, 0.3, 0), Color("ffb3c8"), 7)
					for w in game.wilds:
						if w.alive() and w.position.distance_to(at) < 1.2 + w.radius: _strike(w, 10.0 * power, 0.0, "Bloom", true))
			game.sound("attack_bloom", -9.0, 1.2)
		"candelhart":
			if big:
				candles = 6.0
				burns = 5.5 * might() * punch()
				game.sound("tile_ignite", -4.0, 1.2)
			else:
				dash = 0.6
				struck.clear()
				game.sound("attack_volt", -11.0, 1.2)
		"delfang":
			var ahead := Vector3(sin(facing), 0, cos(facing))
			if big:
				for k in 8: game.later(k * 0.04, func(): game.fx.flame(position + ahead * (1.0 + k), 0.5, 1.3, true))
				_line(9.0, 1.0, 27.0, 0.9, true)
			else: _throw(11.0, 9.0, 0.15, 0.0)
			game.sound("attack_ember", -5.0 if big else -12.0, 0.8 if big else 1.2)
		"ramophone":
			if big:
				for k in 3: game.later(k * 0.15, func(): game.fx.ring(position + Vector3(0, 0.5, 0), Color("ffe27a"), 2.0 + 2.2 * k))
				for w in game.wilds: if w.alive() and game.after_you(w) and w.position.distance_to(position) < 7.0: _hit(w, 8.0, 2.0)
			else: _throw(12.0, 10.0, 0.16, 0.0)
			game.sound("attack_volt", -5.0 if big else -12.0, 0.6)
		"boitawake":
			if big:
				var at: Vector3 = target.position
				for k in 10: game.fx.flame(at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 10.0) * 2.2, 0.5, 1.2)
				game.fx.ring(at + Vector3(0, 0.2, 0), Color("ffb060"), 2.6)
				for w in game.wilds: if w.alive() and w.position.distance_to(at) < 2.6 + w.radius: _hit(w, 22.0, 1.4)
			else: _throw(12.0, 9.0, 0.15, 0.0)
			game.sound("attack_ember", -5.0 if big else -12.0, 1.1)
		"filamoth":
			var hits := [target]
			if big:
				for w in game.wilds:
					if hits.size() < 4 and w != target and game.after_you(w) and w.position.distance_to(target.position) < 9.0: hits.append(w)
			for w in hits:
				game.fx.bolt(w.position)
				_hit(w, 20.0 if big else 8.0, 0.8 if big else 0.0)
			game.sound("attack_volt", -8.0, 1.1)
		"cobblekit":
			jump = 0.45
			from = position
			spot = game.world.settle(target.position, 0.3)[0]
			game.sound("turn", -8.0, 0.8)
		"lamperon":
			var ahead := Vector3(sin(facing), 0, cos(facing))
			if big:
				game.fx.beam(position + Vector3(0, 0.8, 0) + ahead * 0.5, position + Vector3(0, 0.8, 0) + ahead * 12.0, Color("ff5a4a") if species == "lamperon_ruined" else Color("ffe27a"))
				_line(12.0, 0.8, 26.0, 0.8)
			else:
				game.fx.bolt(target.position)
				_hit(target, 10.0, 0.0)
			game.sound("attack_volt", -6.0 if big else -10.0, 0.8)
		"basinback":
			if big:
				game.hero.heal(25.0 * punch())
				game.hero.shield = 8.0
				game.fx.rain(position + Vector3(0, 0.4, 0), Color("7fdcf2"), 1.1, 24)
				game.fx.rain(game.hero.position, Color("9fe8f6"), 0.8, 12)
				game.fx.ring(game.hero.position + Vector3(0, 0.1, 0), Color("7fdcf2"), 1.8)
				game.sound("attack_tide", -5.0, 0.8)
			else:
				var at: Vector3 = target.position
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("e2d8c4"), 1.5)
				game.fx.burst(at + Vector3(0, 0.4, 0), Color("cdbfa4"), 8)
				for w in game.wilds:
					if w.alive() and w.position.distance_to(at) < 1.4 + w.radius: _hit(w, 13.0, 0.0)
				game.sound("attack_stone", -8.0, 0.9)

func _leap(dt: float) -> void:
	jump = maxf(jump - dt, 0.0)
	var t := 1.0 - jump / 0.45
	position = from.lerp(spot, t)
	body.position.y = sin(t * PI) * (2.4 if big else 1.3)
	body.wind = 0.0
	rotation.y = facing
	body.animate(dt)
	if jump > 0.0: return
	body.position.y = 0.0
	body.strike = 1.0
	game.fx.ring(spot + Vector3(0, 0.1, 0), Color("e2d8c4"), 1.7 if big else 1.1)
	game.fx.puff(spot, Color("d9c79a"), 0.24 if big else 0.16, 6)
	game.sound("attack_stone", -5.0 if big else -11.0, 0.9)
	if big: game.shake(0.14)
	for w in game.wilds:
		if w.alive() and (game.after_you(w) or w == target) and w.position.distance_to(spot) < (1.7 if big else 1.0) + w.radius: _hit(w, 30.0 if big else 10.0, 1.5 if big else 0.0)

func _dash(dt: float) -> void:
	dash -= dt
	if target and target.alive() and not target in struck:
		var d: Vector3 = target.position - position
		facing = rotate_toward(facing, atan2(d.x, d.z), 4.0 * dt)
	position += Vector3(sin(facing), 0, cos(facing)) * 12.0 * dt
	for w in game.wilds:
		if w.alive() and not w in struck and Vector2(w.position.x - position.x, w.position.z - position.z).length() < w.radius + 0.55:
			struck.append(w)
			_hit(w, (38.0 if species == "flukejaw" else 22.0) if big else 10.0, (0.8 if species == "flukejaw" else 1.7) if big else 0.0)
			if big: game.shake(0.12)
			else: dash = 0.0
