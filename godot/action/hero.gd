extends Node3D
## The hero you play: running, sneaking, dodging and the scrap blade.

const Person := preload("res://showcase/person.gd")
const Dex := preload("res://action/dex.gd")
## Each swing plays a stretch of the library's sword move. Times are in that move.
const SWINGS := [
	{"from": 0.28, "hit": 0.39, "stop": 0.52, "end": 0.66, "speed": 1.25, "damage": 12.0, "lunge": 2.6, "push": 1.2},
	{"from": 0.70, "hit": 0.78, "stop": 0.93, "end": 1.02, "speed": 1.10, "damage": 12.0, "lunge": 2.4, "push": 1.2},
	{"from": 0.18, "hit": 0.39, "stop": 0.52, "end": 0.76, "speed": 1.10, "damage": 22.0, "lunge": 4.0, "push": 4.0, "last": true}]
const HEAVY := {"from": 0.30, "hit": 0.38, "stop": 0.54, "end": 0.86, "speed": 1.0, "damage": 24.0, "lunge": 4.6, "push": 5.0, "heavy": true}
const REACH := 2.35
const DASH := 0.20           # seconds a dash takes
const TIRES := 15.0          # the stamina it costs; half as much outside a fight
const FINISH := {"hit": 0.40, "end": 0.86, "far": 4.6, "damage": 100.0}      # the finishing blow. It does twice as much to an enemy whose guard is broken

var game
var body := Person.new()
var hp := 100.0
var stamina := 100.0
var flasks := 3
var most := 3             # flasks you can carry
var charm := false        # a piece of the guardian's shell: stronger heavy swings
var state := "move"       # move, swing, charge, roll, dash, finish, hurt, heal, throw, open, down
var timer := 0.0          # time in the state; for swings, time in the sword move
var facing := 0.0
var velocity := Vector3.ZERO
var crouched := false
var hidden := false
var swing := {}
var combo := 0
var queued := false
var struck: Array = []
var charge := 0.0
var rest := 0.0           # time until stamina comes back
var safe := 0.0           # cannot be hurt for this long
var edge := 0.0           # bonus time after a perfect dodge
var noise := 0.0          # how far away you can be heard
var step_in := 0.0
var shield := 0.0         # Sodger's turf wall: seconds left
var bubble := MeshInstance3D.new()
var water := false        # the shield is Basinback's water
var act := ""             # the guardian's move you are making, see moves.gd
var lift := 0.0           # how high you leap
var weapon := "blade"
var outfit := "coat"
var weapons := ["blade"]
var outfits := ["coat"]
var finds := []           # things that work by themselves, see Dex.FINDS
var meal := ""            # what you are eating; "" is a flask
var steel: Array = []     # where the tip has been since the last step
var breather := 0.0       # until you can dash again
var link := 0             # the swing of the combo that comes next after a dash
var linked := 0.0         # how long that still counts
var surge := false        # this swing came out of a dash
var shown := false        # and has had its aura for that
var full := false         # this heavy swing has had its aura
var lean := 0.0
var mark = null           # whom the finishing blow is for
var pair := false         # it is the joint attack instead

func _ready() -> void:
	add_child(body)
	bubble.mesh = SphereMesh.new()
	bubble.mesh.radius = 1.05
	bubble.mesh.height = 2.3
	bubble.position.y = 0.95
	bubble.material_override = preload("res://showcase/looks.gd").shader("glass.gdshader", {"tint": Color(0.55, 0.85, 0.35, 0.22), "ink": Color("4d7a2a")})
	bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bubble.visible = false
	add_child(bubble)

func equip(what: String) -> void:
	if what in weapons and what != weapon:
		weapon = what
		if state in ["swing", "charge"]: _enter("move")      # it was a swing of the other one
	if what in outfits: outfit = what
	body.wear(weapon, outfit)

func tool() -> Dictionary: return Dex.WEAPONS[weapon]

## What all your blows on this one are multiplied by. Without one: a spell on its way.
func might(w) -> float: return (1.25 if game.pack.on("skewer") else 1.0) * (1.08 if "cinder" in finds else 1.0) * (game.moves.burning(w) if w else 1.0) * game.aura.might() * game.duet.armour(w) * hardened() * game.tree.might(w)

## Past level 10 you grow with the strongest monster you carry, in what your blows do and in what you can take, just as much as the wild ones gain with each level.
func hardened(each := 0.06 / 2.44) -> float: return Dex.grown(game.partner.team.map(func(m): return game.partner.level(m)).max() if game.partner.team else 1, 0.0, each)

func heal(amount: float) -> void:
	hp = minf(hp + amount, 100.0)
	game.fx.ring(position + Vector3(0, 0.2, 0), Color("8ff0a0"), 1.2)
	game.fx.number(position + Vector3(0, 1.9, 0), "+%d" % roundi(amount), Color("9ff5a8"))
	game.sound("heal", -6.0)

## The beaten monster you would throw your line at, if any.
func in_reach():
	var best = null
	var score := 6.0
	for w in game.wilds:
		if not w.catchable(): continue
		var d: float = w.position.distance_to(position)
		if d < score:
			score = d
			best = w
	return best

func forward() -> Vector3:
	return Vector3(sin(facing), 0, cos(facing))

func _turn(to: float, speed: float, dt: float) -> void:
	facing = rotate_toward(facing, to, speed * dt)

func _enter(s: String) -> void:
	state = s
	timer = 0.0

func _aim(want: Vector3) -> void:
	# swings go to the locked target, else to the closest monster roughly ahead
	var best = game.locked
	var score := 9.0
	if best == null:
		var dir := want if want.length() > 0.2 else forward()
		for w in game.wilds:
			if not w.alive() or w.get("band") and game.raid.spares(w): continue
			var d: Vector3 = w.position - position
			if absf(d.y) > 2.8: continue
			d.y = 0
			var s: float = d.length() + 2.2 * absf(dir.angle_to(d))
			if d.length() < 4.6 and s < score:
				score = s
				best = w
	if best:
		var d: Vector3 = best.position - position
		facing = atan2(d.x, d.z)
	elif want.length() > 0.2: facing = atan2(want.x, want.z)

func _start_swing(s: Dictionary, want: Vector3) -> void:
	if game.arms.away(): return          # your hand is empty until the axe is back
	swing = s
	_enter("swing")
	timer = s.from
	queued = false
	struck.clear()
	steel = []
	shown = false
	full = false
	crouched = false
	_aim(want)
	game.nudge(forward() * (0.05 if not s.has("heavy") else 0.09))
	game.arms.begin()
	body.restart(s.get("move", "Sword_Attack"), 0.07, s.speed * Dex.WEAPONS[weapon].speed, s.get("at", s.from))
	game.sound("attack_neutral" if not s.has("heavy") else "attack_scrap", -9.0, randf_range(0.9, 1.15) * Dex.WEAPONS[weapon].speed)

func _roll(want: Vector3) -> void:
	if stamina < 12.0: return
	stamina = maxf(stamina - Dex.OUTFITS[outfit].roll * (0.67 if "glass" in finds else 1.0) * (0.8 if game.tree.has("roller") else 1.0), 0.0)
	rest = 0.55
	_enter("roll")
	crouched = false
	if want.length() > 0.2: facing = atan2(want.x, want.z)
	safe = 0.40
	body.restart("Roll", 0.05, 1.75, 0.14)
	game.sound("step_tall", -4.0)
	game.fx.puff(position, Color("d9cfa6"), 0.16, 4)

## A short burst in the way you walk. It cuts any swing short, and a combo goes on after it. The moment nothing can hurt you is much shorter than in a roll.
func _dash(want: Vector3) -> bool:
	var cost: float = TIRES * (1.0 if game.in_fight() else 0.5) * Dex.OUTFITS[outfit].roll / 24.0 * (0.8 if game.tree.has("roller") else 1.0)
	if breather > 0.0 or stamina < cost or want.length() < 0.2: return false
	stamina -= cost
	rest = maxf(rest, 0.35)
	link = 0
	if state == "swing" and not swing.has("heavy") and not struck.is_empty() and combo < game.arms.swings().size() - 1:
		link = combo + 1
		linked = DASH + 0.45
	_enter("dash")
	breather = DASH + 0.14
	safe = maxf(safe, 0.15)
	queued = false
	crouched = false
	facing = atan2(want.x, want.z)
	body.restart("Sprint", 0.04, 1.5, 0.1)
	game.sound("step_tall", -3.0, 1.5)
	game.fx.puff(position, Color("d9cfa6"), 0.14, 3)
	return true

## The first swing after a dash: you fly at them, and the combo goes on where it was.
func _out_of_dash(want: Vector3) -> void:
	combo = link if linked > 0.0 and link < game.arms.swings().size() else 0
	linked = 0.0
	_start_swing(game.arms.swings()[combo], want)
	surge = true

## A blow of your weapon landed. Coming out of a dash and a fully drawn heavy swing are worth some aura, once each.
func stylish() -> void:
	if surge and not shown and state == "swing":
		shown = true
		game.aura.gain(300, "dash")
	if swing.has("heavy") and charge >= 1.0 and not full and state == "swing":
		full = true
		game.aura.gain(500, "heavy")

## Whom a finishing blow would hit now: the one you locked on to, else one with a broken guard, else the closest.
func to_finish():
	var best = null
	var score := 99.0
	for w in game.wilds:
		if not w.alive() or not w.fighting() or w.get("absent") or w.get("band") and game.raid.spares(w): continue
		var d: Vector3 = w.position - position
		if absf(d.y) > 2.8: continue
		d.y = 0
		var s: float = d.length() - w.radius
		if s > FINISH.far: continue
		if w == game.locked: return w
		if w.get("broken"): s -= 10.0
		if s < score:
			score = s
			best = w
	return best

func _finish() -> bool:
	mark = to_finish() if game.aura.ready() and not game.arms.away() else null
	if mark == null:
		game.sound("invalid", -10.0)
		return false
	pair = false
	_leap_at()
	game.slow = 0.25
	game.sound("round", -4.0, 1.6)
	game.fx.burst(position + Vector3(0, 1.1, 0), game.aura.GOLD, 14, 5.0, 0.09)
	return true

## duet.gd: your half of the joint attack, which moves like the finishing blow.
func together(w) -> void:
	mark = w
	pair = true
	_leap_at()

func _leap_at() -> void:
	_enter("finish")
	crouched = false
	queued = false
	safe = FINISH.end
	facing = atan2(mark.position.x - position.x, mark.position.z - position.z)
	body.restart("Sword_Attack", 0.05, 1.0, 0.12)

## All your aura in one blow. It is only spent if the blow lands.
func _finishing() -> void:
	if mark == null or not is_instance_valid(mark) or not mark.alive(): return
	var d: Vector3 = mark.position - position
	d.y = 0
	if d.length() > FINISH.far + mark.radius: return
	var open_: bool = mark.get("broken") == true
	var damage: float = FINISH.damage * tool().damage * might(mark) * (1.6 if open_ else 1.0)      # with the quarter more that everything does to an open enemy, twice as much
	var at: Vector3 = (position.lerp(mark.position, 0.75) if mark.get("giant") == null else Vector3(mark.position.x, position.y, mark.position.z).move_toward(position, mark.radius)) + Vector3(0, minf(mark.middle(), 1.2), 0)
	game.aura.spend()
	mark.hurt(damage, d.normalized() * 7.0, {"type": game.arms.edge(), "stagger": 1.2, "breaks": true, "crit": true})
	game.strokes.tremble(mark, 1.4)
	game.strokes.frame(at)
	game.impact(at, forward(), 1.3, game.aura.GOLD)
	game.fx.star(at, game.aura.GOLD, 3.4)
	game.fx.ring(mark.position + Vector3(0, 0.2, 0), game.aura.VIOLET, 3.6)
	game.freeze(0.20)
	game.shake(0.6)
	game.sound("hit_super", -1.0, 0.8)

func tick(dt: float) -> void:
	var i: Dictionary = game.intent
	var want: Vector3 = i.move
	timer += dt * (swing.speed * Dex.WEAPONS[weapon].speed if state == "swing" else 1.0)
	safe = maxf(safe - dt, 0.0)
	shield = maxf(shield - dt, 0.0)
	if shield <= 0.0: water = false
	bubble.visible = shield > 0.0
	bubble.material_override.set_shader_parameter("tint", Color(0.35, 0.80, 0.95, 0.26) if water else Color(0.55, 0.85, 0.35, 0.22))
	if i.get("move_", false) and game.moves.cast(): timer = 0.0
	edge = maxf(edge - dt, 0.0)
	breather = maxf(breather - dt, 0.0)
	linked = maxf(linked - dt, 0.0)
	if state != "swing": surge = false
	if i.get("aura", false): game.aura.begin()
	if i.get("finish", false) and state in ["move", "swing", "charge", "dash"]: _finish()
	if i.get("dash", false) and state in ["move", "swing", "charge", "heal", "throw"]: _dash(want)
	rest = maxf(rest - dt, 0.0)
	if rest <= 0.0 and state != "charge": stamina = minf(stamina + (52.0 if game.pack.on("tea") else 34.0) * (1.25 if game.tree.has("breath") else 1.0) * dt, 100.0)
	if state != "cast": lift = 0.0
	var goal := Vector3.ZERO
	noise = 0.8
	match state:
		"move":
			if i.crouch: crouched = not crouched
			var running: bool = i.sprint and stamina > 0.0 and want.length() > 0.5
			if running:
				crouched = false
				stamina = maxf(stamina - (24.0 if game.in_fight() else 13.0) * (0.5 if "laces" in finds else 1.0) * dt, 0.0)      # running from a fight tires you
				rest = 0.4
			var speed := 2.1 if crouched else (6.6 if running else 4.7)
			goal = want * speed * game.tricks.drag()
			if want.length() > 0.1:
				_turn(atan2(want.x, want.z), 13.0, dt)
				noise = 1.0 if crouched else (6.5 if running else 4.0)
				noise *= want.length()
				if crouched: body.play("Crouch_Fwd", 0.2, 1.3)
				elif running: body.play("Sprint", 0.15, 1.0)
				elif want.length() < 0.55: body.play("Walk", 0.2, 1.5)
				else: body.play("Jog_Fwd", 0.15, 1.12)
				step_in -= dt * (0.6 if crouched else (1.5 if running else 1.0))
				if step_in <= 0.0:
					step_in = 0.36
					var grass := "step_tall" if game.world.in_tall_grass(position) else ("step_path" if absf(position.x - game.world.path_x(position.z)) < 1.3 else "step_grass")
					game.sound(grass, -20.0 if crouched else -12.0, randf_range(0.9, 1.1))
			else:
				body.play("Crouch_Idle" if crouched else ("Sword_Idle" if game.in_fight() else "Idle"), 0.25)
			if i.dodge: _roll(want)
			elif i.heavy and stamina > 8.0 and not game.arms.away():
				_enter("charge")
				charge = 0.0
				crouched = false
				_aim(want)
				body.restart("Sword_Attack", 0.12, 1.6, 0.08)
			elif i.attack:
				if linked > 0.0: _out_of_dash(want)
				else:
					combo = 0
					_start_swing(game.arms.swings()[0], want)
			elif i.use:
				var prize = in_reach()
				if prize == null: game.use()
				else:
					prize.try_catch()
					_enter("throw")
					facing = atan2(prize.position.x - position.x, prize.position.z - position.z)
					crouched = false
					body.restart("Spell_Simple_Shoot", 0.1, 1.2)
					game.sound("turn", -6.0, 0.8)
			elif i.eat and game.pack.best_food() != "":
				meal = game.pack.best_food()
				_enter("heal")
				body.restart("Interact", 0.15, 1.6)
			elif i.heal and flasks > 0 and hp < 100.0:
				meal = ""
				_enter("heal")
				body.restart("Interact", 0.15, 1.6)
		"swing":
			var s := swing
			if timer < s.stop: goal = forward() * s.lunge * (1.9 if surge else 1.0) * game.arms.lunge() * (1.0 if timer < s.hit + 0.06 else 0.35)
			if i.attack:
				queued = true
				game.arms.pressed()
			noise = 5.0
			if timer >= s.hit and timer <= s.stop and not game.arms.work(): _cut(s)
			if timer > s.stop:
				if i.dodge: _roll(want)
				elif queued and not s.has("heavy") and combo < game.arms.swings().size() - 1:
					combo += 1
					_start_swing(game.arms.swings()[combo], want)
				elif timer > s.end: _enter("move")
		"charge":
			charge = minf(charge + dt / 0.75, 1.0)
			body.player.speed_scale = 0.0 if body.player.current_animation_position >= 0.29 else 1.6
			goal = want * 1.4
			if game.locked or want.length() > 0.2: _aim(want)
			if charge >= 1.0 and timer < 90.0:
				timer = 90.0
				game.fx.burst(body.blade(0.9), Color("ffd45a"), 6, 2.0, 0.05)
				game.sound("tile_ignite", -10.0, 1.4)
			if i.dodge: _roll(want)
			elif not i.heavy_held or game.arms.spent():
				stamina = maxf(stamina - game.arms.hard_swing().get("cost", 22.0), 0.0)
				rest = 0.6
				_start_swing(game.arms.hard_swing(), want)
		"roll":
			goal = forward() * lerpf(9.4, 2.2, clampf(timer / 0.52, 0.0, 1.0))
			noise = 3.0
			if i.attack: queued = true
			if timer > 0.54:
				_enter("move")
				if queued:
					combo = 0
					_start_swing(game.arms.swings()[0], want)
		"dash":
			goal = forward() * lerpf(17.0, 8.0, clampf(timer / DASH, 0.0, 1.0))
			noise = 4.0
			game.fx.swing(position + Vector3(0, 0.55, 0), position + Vector3(0, 1.35, 0), Color("bfe4ff"))
			if i.attack: queued = true
			if i.dodge: _roll(want)
			elif queued and timer > 0.09: _out_of_dash(want)
			elif timer > DASH: _enter("move")
		"finish":
			if mark != null and is_instance_valid(mark) and mark.alive() and timer < FINISH.hit:
				var d: Vector3 = mark.position - position
				d.y = 0
				facing = atan2(d.x, d.z)
				if d.length() > mark.radius + 1.3: goal = d.normalized() * minf((d.length() - mark.radius - 1.3) / 0.08, 20.0)
			if timer >= FINISH.hit and timer - dt < FINISH.hit:
				if pair: game.duet.land()
				else: _finishing()
			if timer > FINISH.end: _enter("move")
		"hurt":
			velocity = velocity.move_toward(Vector3.ZERO, 14.0 * dt)
			goal = velocity
			if timer > 0.34: _enter("move")
		"heal":
			goal = want * 1.2
			if i.dodge: _roll(want)
			elif timer > 0.75:
				if meal != "": game.pack.take(meal)
				else:
					flasks -= 1
					heal((60.0 if "herbs" in finds else 45.0) + (15.0 if game.tree.has("sip") else 0.0))
					if game.tree.has("kind"): game.partner.revive()
				_enter("move")
		"throw":                                   # the line flies, and the monster pulls at it by itself
			goal = want * 1.6
			if i.dodge: _roll(want)
			elif timer > 0.45: _enter("move")
		"cast":
			noise = 5.0
			if game.moves.act(timer, timer - dt):
				lift = 0.0
				_enter("move")
		"open":
			if timer > 0.9: _enter("move")
		"down": pass
	noise *= Dex.OUTFITS[outfit].noise * (0.5 if game.pack.on("moss") else 1.0)
	velocity = velocity.lerp(goal, 1.0 - exp(-((2.2 if game.slick else 16.0) if not state in ["roll", "dash", "finish"] else 30.0) * dt)) if state != "hurt" else velocity
	var to := position + velocity * dt
	for w in game.wilds:                          # monsters are solid too, except while you roll
		if not (w.alive() or w.get("friend")) or state in ["roll", "dash"] or game.arms.passes(): continue
		var d: Vector3 = to - w.position
		if absf(d.y) > 2.8: continue                  # on another floor
		d.y = 0
		var gap: float = 0.32 + w.radius - d.length()
		if gap > 0.0 and d.length() > 0.001: to += d.normalized() * gap
	position = game.world.settle(to, 0.32)[0]
	hidden = crouched and game.world.in_tall_grass(position)
	body.rotation.y = facing + game.arms.turn()
	lean = lerpf(lean, 0.38 if state == "dash" else 0.0, 1.0 - exp(-22.0 * dt))
	body.rotation.x = lean
	body.position.y = lift if lift > 0.0 else lerpf(body.position.y, game.world.sink(position), 1.0 - exp(-10.0 * dt))
	if state == "swing" and not swing.has("bare"): _sweep(dt)
	else:
		game.arms.pose(dt)
		body.animate(dt)

## Swings do not run evenly. How far along a stretch is, 0 to 1: a slow draw back and then the snap,
static func draw(p: float) -> float: return -0.10 * sin(p / 0.4 * PI * 0.5) if p < 0.4 else -0.10 + 1.10 * pow((p - 0.4) / 0.6, 2.0)
## and in the cut most of it at once, a little too far, and back.
static func snap(p: float) -> float: return 1.0 + 0.16 * sin((p - 0.6) / 0.4 * PI) if p > 0.6 else 1.0 - pow(1.0 - p / 0.6, 2.2)
## Where the swing's picture is when its clock says t. The moments it lands and ends stay where they were.
func eased(t: float) -> float:
	var s := swing
	if t < s.hit: return lerpf(s.from, s.hit, draw((t - s.from) / (s.hit - s.from)))
	if t < s.stop: return lerpf(s.hit, s.stop, snap((t - s.hit) / (s.stop - s.hit)))
	var p := clampf((t - s.stop) / (s.end - s.stop), 0.0, 1.0)
	return lerpf(s.stop, s.end, p * p * (3.0 - 2.0 * p))

## The blade is so fast in the cut that one picture for each step would leave corners in its light, and gaps between the places it went through. So this goes in three.
func _sweep(dt: float) -> void:
	var s := swing
	var now := timer
	var long: float = dt * s.speed * Dex.WEAPONS[weapon].speed
	var cutting: bool = timer >= s.hit - 0.10 and timer <= s.stop + 0.04
	var parts := 3 if cutting else 1
	steel = [_edge()] if timer > s.from else []
	for k in parts:
		var behind := 1.0 - float(k + 1) / parts
		timer = maxf(now - long * behind, s.from)
		game.arms.pose(dt / parts)
		_ease(dt / parts)
		body.animate(dt / parts)
		steel.append(_edge())
		if cutting and timer >= s.hit - 0.06 and timer <= s.stop + 0.02:
			game.fx.swing(body.blade(0.1), body.blade(1.25), game.arms.trail(Color("ff7a1a") if game.moves.hot > 0.0 else Color("ffb01e") if edge > 0.0 or s.has("heavy") else Color("2f8cff")), null, dt * behind)
	timer = now

func _ease(dt: float) -> void:
	if dt <= 0.0 or not body.player.is_playing(): return
	var goal: float = maxf(swing.get("at", swing.from) + eased(timer) - swing.from, 0.01)
	body.player.speed_scale = (goal - body.player.current_animation_position) / dt

## Whether the edge itself went over this one since the last step, seen from above. It reaches as far as the light behind it shows.
func _touches(w, far: float) -> bool:
	if w.get("giant") or game.arms.whirls() or swing.has("bare") or weapon == "anchor" and swing.has("heavy"): return true      # the anchor splits the ground itself
	var to := Vector2(w.position.x - position.x, w.position.z - position.z)
	for i in steel.size() - 1:
		for k in 5:
			var a: Vector3 = steel[i].lerp(steel[i + 1], k / 4.0)
			var way := Vector2(a.x, a.z)
			if way.length() < 0.3: continue                  # it points straight up or down
			way = way.normalized()
			if to.distance_to(way * clampf(to.dot(way), 0.0, far)) < w.radius + 0.2: return true
	return false

## Where the tip is, from the middle of the body.
func _edge() -> Vector3: return body.blade(1.0) - position

## Two blades meet: sparks, and neither blow counts.
func _clash(w, way: Vector3) -> void:
	var p := position.lerp(w.position, 0.55) + Vector3(0, 1.25, 0)
	w.parried(way * 3.5)
	velocity = -way * 5.0
	safe = maxf(safe, 0.30)
	game.fx.clash(p, way)
	game.sound("hit_resist", -1.0, 1.35)
	game.sound("attack_scrap", -5.0, 1.6)
	game.freeze(0.12)
	game.shake(0.5)
	game.punch = 1.0
	game.flash = 1.0
	game.fx.number(p + Vector3(0, 0.7, 0), "Clash!", Color("ffe27a"))
	game.aura.gain(500, "clash")

func _cut(s: Dictionary) -> void:
	var first := struck.is_empty()
	var far: float = REACH + Dex.WEAPONS[weapon].reach
	for w in game.wilds:
		if w in struck or not w.alive(): continue
		var d: Vector3 = w.position - position
		if absf(d.y) > 2.8: continue
		d.y = 0
		if d.length() > REACH + Dex.WEAPONS[weapon].reach + w.radius or absf(forward().angle_to(d)) > (TAU if game.arms.whirls() else s.arc if s.has("arc") else 1.75 if s.has("heavy") or s.has("last") else 1.25): continue
		if not _touches(w, far): continue
		struck.append(w)
		if w.has_method("striking") and w.striking() and w.forward().dot(d) < 0.0:
			_clash(w, d.normalized())
			continue
		var damage: float = s.damage
		var tool: Dictionary = Dex.WEAPONS[weapon]
		var how := {"type": game.arms.edge(), "stagger": 0.35 + tool.stagger if s.has("last") else 0.0, "breaks": tool.breaks}
		if s.has("heavy"):
			damage += 22.0 * charge
			if charm: damage *= 1.25
			how.stagger = 0.5 + charge * 0.7
			how.breaks = tool.breaks or charge > 0.75
		if game.arms.weak: damage *= 0.5              # a magic weapon without stamina
		damage *= tool.damage * might(w)
		if edge > 0.0:
			damage *= 1.5
			how.crit = true
		w.hurt(damage, d.normalized() * s.push, how)
		game.arms.landed(w, damage)
		stylish()
		var hard: bool = s.has("heavy") or s.has("last")
		game.freeze(0.13 if hard else 0.075)
		game.strokes.tremble(w, 1.0 if hard else 0.6)
		game.impact((position.lerp(w.position, 0.75) if w.get("giant") == null else Vector3(w.position.x, position.y, w.position.z).move_toward(position, w.radius)) + Vector3(0, minf(w.middle(), 1.2), 0), forward(), (0.75 + 0.25 * charge if s.has("heavy") else 0.7) if hard else 0.4, Color("ff9a3a") if game.moves.hot > 0.0 else Color("ffd45a") if edge > 0.0 or s.has("heavy") else Color("fff2cc"))
	if first and not struck.is_empty() and (s.has("last") or s.has("heavy") and charge >= 1.0): game.tree.landed(struck)
	if first and s.has("last") and not struck.is_empty(): game.aura.gain(1000, "combo")      # the whole combo
	if first and not struck.is_empty() and not game.arms.magic(): stamina = minf(stamina + 4.0, 100.0)      # staying on them keeps you going

## Returns false when the blow is dodged.
func hurt(damage: float, push: Vector3) -> bool:
	if state == "down" or game.over: return false
	if safe <= 0.0 and game.arms.blocks(damage, push): return true
	if safe > 0.0:
		if state in ["roll", "dash"] and edge <= 0.0:
			edge = (3.3 if "lens" in finds else 2.2) + (1.0 if game.tree.has("signs") else 0.0)
			game.tree.dodged()
			stamina = minf(stamina + 30.0, 100.0)
			game.slow = 0.45
			game.fx.number(position + Vector3(0, 2.0, 0), "Perfect dodge!", Color("ffe27a"), 0.9)
			game.sound("confirm", -4.0, 1.3)
			game.stats.dodges += 1
			game.aura.gain(1000, "dodge")
		return false
	if shield > 0.0:
		shield = 0.0
		safe = 0.5
		game.fx.burst(position + Vector3(0, 1.1, 0), Color("a8e07a"), 16)
		game.fx.number(position + Vector3(0, 2.0, 0), "Blocked!", Color("b8f07a"), 0.9)
		game.sound("hit_resist", -3.0)
		return true
	damage *= Dex.OUTFITS[outfit].guard * game.tree.guard() / hardened(0.035 / 1.9)
	hp = maxf(hp - damage, 0.0)
	game.stats.hurt += damage
	game.vows.struck()
	game.aura.lose(500)
	game.fx.number(position + Vector3(0, 1.8, 0), str(roundi(damage)), Color("ff7a66"))
	game.fx.burst(position + Vector3(0, 1.1, 0), Color("ff6a4a"), 8)
	game.sound("hit_normal", -3.0, 0.8)
	game.claws.land(self, damage, push)
	game.nudge(push.normalized() * 0.22)
	game.red = 1.0
	crouched = false
	queued = false
	velocity = push * 1.6
	safe = 0.75
	if hp <= 0.0 and (game.tricks.city.again() or game.tree.stands_up()): return true
	if hp <= 0.0:
		_enter("down")
		velocity = Vector3.ZERO
		body.restart("Death01", 0.1, 1.2)
		game.lose()
	else:
		_enter("hurt")
		body.restart("Hit_Chest", 0.05, 0.9)
	return true
