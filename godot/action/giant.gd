extends Node3D
## The fight with Ladeira, the first giant. You fight it from the ground: break the golden ring on one of its feet and it goes down on its knees,
## and while it kneels you can reach its head. Below half its life the hill splits (Malkuth, the Kingdom), and then it is the core that comes down to you.
## It has no collision but its feet, so you can stand under it. Every attack is drawn on the ground first, also where its feet will tread.

const Model := preload("res://showcase/ladeira.gd")
const Limb := preload("res://action/limb.gd")
const Field := preload("res://action/field.gd")
const Looks := preload("res://showcase/looks.gd")
const Dex := preload("res://action/dex.gd")
const Arena := preload("res://action/arena.gd")
const LIFE := 4700.0
const RING := 330.0          # what the ring on a foot takes
const HALF := 0.55           # the hill splits below this part of its life
const FEET := {"fore_l": Vector3(5.4, 0, 7.9), "fore_r": Vector3(-5.4, 0, 7.9), "hind_l": Vector3(5.6, 0, -7.4), "hind_r": Vector3(-5.6, 0, -7.4)}
const STRIDE := 4.8          # how far a foot stays behind while it stands
const ROAM := 34.0           # it stays this close to the middle
const DOWN := 9.0            # how long it kneels
const COME := 5.2            # how long you see it before the fight, and while the hill splits
const KIT := {"team": ["lunaleia", "cobblekit", "candelhart", "parcoil"], "xp": 700.0, "food": ["broth", "broth", "tea", "tea", "skewer", "candy"]}
const PALETTE := ["f6c844", "f0705c", "4fb4c4", "f39ab0", "8ccf8a", "fbf4e6"]

var game
var body: Node3D
var species := "ladeira"
var city := ""               # the place of places.gd it fights in, or "" for the field
var tough := 1.0             # what your blows are divided by, and its own multiplied by, in places of a higher level
var fierce := 1.0
var roam := ROAM
var life := LIFE
var half := HALF             # its second form begins below this part of its life
var limbs := {}              # name: limb
var rings := {}              # name: [mesh, material]
var hp := LIFE
var ghost := LIFE            # the pale end of the bar
var second := false          # the hill is open
var state := "come"          # come, walk, wind, act, fall, down, rise, split, end, done
var timer := 0.0
var facing := PI
var move := ""
var before := ""
var cooldown := 1.6
var count := 0
var under := 0.0             # how long you have stood below it
var aim := Vector3.ZERO
var from := Vector3.ZERO
var arc := 1.0               # which way its head sweeps
var was_u := {}
var waves: Array = []        # rings that run over the ground: {p, r, end, damage, hit, node}
var marks: Array = []
var guests: Array = []       # monsters that come for the second half
var struck_by := []          # whom this attack has hit
var clock := 0.0
var near := 9.0              # how far back the camera is
var stats := {"time": 0.0, "falls": 0}

func _ready() -> void:
	body = Model.new()
	_ground()
	position = Field.AT + Vector3(0, 0, -22)
	facing = 0.0
	add_child(body)
	body.clock = 1.0
	for f in FEET: _limb(f, "Foot", "Bloom", RING, 2.5)
	_limb("head", "Ladeira", "Bloom", LIFE, 2.7)
	_limb("core", "Malkuth", "", LIFE, 2.6)
	for f in FEET:
		var m := MeshInstance3D.new()
		m.mesh = TorusMesh.new()
		m.mesh.inner_radius = 2.62
		m.mesh.outer_radius = 3.0
		m.mesh.rings = 28
		m.mesh.ring_segments = 8
		m.material_override = Looks.shader("glow.gdshader", {"tint": Color("ffc24a"), "power": 1.3})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		add_child(m)
		rings[f] = m
	_ready_hero()
	_place()

func _limb(n: String, title: String, type: String, life: float, wide: float) -> void:
	var l := Limb.new()
	l.setup(self, n, title, type, life, wide)
	game.add_child(l)
	game.wilds.append(l)
	limbs[n] = l

## The field, or its own ground in its city.
func _ground() -> void:
	if city != "":
		var a := Arena.about(city)
		Arena.open(game, city)
		roam = a.get("roam", ROAM)
		tough = Dex.grown(Arena.Places.ALL[city].level, 0.0, 0.0246)       # as much as you have grown, see hero.hardened
		fierce = Dex.grown(Arena.Places.ALL[city].level, 0.0, 0.0184)
	game.world.walker(Field.AT)

## From the title everyone starts with the same gear, so that the fight can be judged. In your own game you have what you brought.
func _ready_hero() -> void:
	var h = game.hero
	for s in game.shots: s.queue_free()
	game.shots.clear()
	game.fires.clear()
	game.delayed.clear()
	game.spot = {}
	game.locked = null
	if city == "": _kit()
	game.partner.reeling.clear()
	game.partner.grit.clear()
	game.aura.clear()
	h.flasks = h.most
	h.hp = 100.0
	h.stamina = 100.0
	h.state = "move"
	h.crouched = false
	h.velocity = Vector3.ZERO
	h.safe = COME
	h.position = Field.AT + Vector3(0, 0, 24)
	h.facing = PI
	h.body.play("Idle", 0.0)
	game.partner.position = h.position + Vector3(1.4, 0, 0.6)
	game.yaw = 0.0
	game.pitch = 0.02
	game.toast = {}
	game.speech = {}

func _kit() -> void:
	var h = game.hero
	game.quest.ending = "calmed"
	game.quest.sea_ending = "freed"
	game.quest.rail_ending = "kindled"
	game.moves.start("guard")
	for w in Dex.WEAPONS: if not w in h.weapons: h.weapons.append(w)
	for o in Dex.OUTFITS: if not o in h.outfits: h.outfits.append(o)
	for m in KIT.team: if not game.partner.has(m) and game.partner.team.size() < 5: game.partner.join(m)
	for m in game.partner.team: game.partner.xp[m] = maxf(game.partner.xp.get(m, 0.0), KIT.xp)
	game.pack.count.clear()
	for i in KIT.food: game.pack.add(i)
	if h.outfit == "coat": h.equip("plates")
	h.most = 5

## Where your saved game goes on.
func keep() -> Dictionary: return game.Giants["journey"].kept(city)

func leave() -> void:
	for l in limbs.values() + guests:
		game.wilds.erase(l)
		l.queue_free()
	for w in waves: w.node.queue_free()
	_clear()
	if game.locked in limbs.values() or game.locked in guests: game.locked = null
	if city != "": Arena.close(game)
	queue_free()

func _enter(s: String) -> void:
	state = s
	timer = 0.0

func forward() -> Vector3: return Vector3(sin(facing), 0, cos(facing))
func _out(p: Vector3) -> Vector3: return position + Basis(Vector3.UP, facing) * p
func _in(p: Vector3) -> Vector3: return Basis(Vector3.UP, -facing) * (p - position)
func _clear() -> void:
	for m in marks: game.fx.cancel(m)
	marks.clear()
func _mark(p: Vector3, size: float, time: float, along := Vector3.ZERO, tint := Color("ff4a2a")) -> void: marks.append(game.fx.warn(p, size, time, along, tint))
func roar(what: String) -> void: game.music.voice(species, what, game.hero.position + (position - game.hero.position).limit_length(9.0), 6.0)
func _snd(n: String, v: float, p: float) -> void: game.sound(n, v, p)

# ---- what it does to others ----
func _hurt(who, damage: float, push: Vector3) -> void:
	if who == game.hero: who.hurt(damage * fierce, push)
	else: who.knock(damage * fierce, push)
func _prey() -> Array: return [game.hero, game.partner] + guests.filter(func(g): return g.alive())
func _crush(p: Vector3, size: float, damage: float) -> void:
	for who in _prey():
		var d: Vector3 = who.position - p
		d.y = 0
		if d.length() < size + 0.25: _hurt(who, damage, (d.normalized() if d.length() > 0.05 else -forward()) * 5.0)
func _thud(p: Vector3, size: float, loud := 1.0) -> void:
	var near := clampf(1.4 - p.distance_to(game.hero.position) / 40.0, 0.25, 1.0) * loud
	game.shake(0.75 * near)
	for k in 7:
		var way := Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 7.0)
		game.fx.puff(p + way * size * 0.8, Color("d9cba6"), 0.5 + 0.10 * size, 4)
	_snd("attack_stone", -2.0 + 6.0 * (near - 1.0), 0.45)

## A ring that runs over the ground. Roll through it.
func _wave(p: Vector3, start: float, end: float, damage: float, tint := Color("ffd9a0")) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _wall()
	m.material_override = Looks.shader("shock.gdshader", {"tint": tint})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.top_level = true
	add_child(m)
	m.global_position = p
	m.scale = Vector3(start, 1.0, start)
	waves.append({"p": p, "r": start, "end": end, "damage": damage, "hit": [], "node": m})

## It starts a moment after the blow, so that whoever just got away can see it come.
func _later_wave(p: Vector3, start: float, end: float) -> void: game.later(0.45, func(): if state in ["walk", "act", "wind"]: _wave(p, start, end, 18.0))

static var wall: ArrayMesh
static func _wall() -> ArrayMesh:
	if wall: return wall
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 97:
		var a := i * TAU / 96.0
		for y in [0.0, 1.0]:
			st.set_uv(Vector2(i / 96.0, y))
			st.add_vertex(Vector3(sin(a), y * 1.3, cos(a)))
	wall = st.commit()
	return wall

func _waves(dt: float) -> void:
	for w in waves.duplicate():
		var was: float = w.r
		w.r += 14.0 * dt
		w.node.scale = Vector3(w.r, minf((w.end - w.r) * 0.25, 1.0), w.r)
		for who in _prey():
			var d: Vector3 = who.position - w.p
			d.y = 0
			if who in w.hit or d.length() < was - 0.5 or d.length() > w.r + 0.5: continue
			w.hit.append(who)
			_hurt(who, w.damage, d.normalized() * 4.0)
		if w.r >= w.end:
			w.node.queue_free()
			waves.erase(w)

## A house from its back comes down in a bow.
func _house(p: Vector3, time: float, damage: float) -> void:
	_mark(p, 2.5, time)
	var n := Node3D.new()
	for k in [[BoxMesh.new(), Vector3(2.0, 2.2, 2.0), Vector3.ZERO, PALETTE.pick_random()], [PrismMesh.new(), Vector3(2.5, 1.1, 2.3), Vector3(0, 1.6, 0), "e07544"], [BoxMesh.new(), Vector3(0.6, 1.1, 0.1), Vector3(0, -0.5, 1.0), "2f7f74"]]:
		var m := MeshInstance3D.new()
		m.mesh = k[0]
		m.mesh.size = k[1]
		m.position = k[2]
		m.material_override = Looks.toon({"tint": Color(k[3]), "shade": Color(0.62, 0.52, 0.74)}, false)
		n.add_child(m)
	var a := _out(Vector3(randf_range(-6, 6), 24, randf_range(-7, 2)))
	var spin := Vector3(randf_range(-4, 4), randf_range(-2, 2), randf_range(-4, 4))
	game.fx._keep(n, time, func(q, t):
		q.position = a.lerp(p + Vector3(0, 0.8, 0), t) + Vector3(0, 9.0 * 4.0 * t * (1.0 - t), 0)
		q.rotation = spin * t)
	game.later(time, func():
		game.fx.burst(p + Vector3(0, 0.6, 0), Color("e07544"), 14, 6.0, 0.16)
		game.fx.puff(p, Color("e8d8b8"), 0.55, 9)
		_snd("attack_scrap", -5.0, 0.6)
		game.shake(0.2)
		_crush(p, 2.5, damage))

# ---- what you do to it ----
func struck(l, damage: float) -> void:
	if l.part in FEET:
		l.hp -= damage
		_lose(damage * 0.35)
		if l.hp <= 0.0 and state in ["walk", "wind", "act"]: _break(l)
	else: _lose(damage * 1.35)

func _lose(damage: float) -> void:
	body.flash(0.35)
	hp = maxf(hp - damage, life * half - 1.0 if not second else 0.0)
	if hp <= 0.0 and not state in ["end", "done"]: _end()

func _break(l) -> void:
	l.on = false
	l.hp = 0.0
	stats.falls += 1
	game.fx.ring(l.position + Vector3(0, 1.8, 0), Color("ffe27a"), 5.0)
	game.fx.burst(l.position + Vector3(0, 1.8, 0), Color("ffc24a"), 34, 9.0, 0.2)
	game.freeze(0.16)
	game.shake(0.8)
	game.flash = 1.0
	_snd("attack_scrap", 0.0, 0.5)
	_snd("hit_super", 0.0, 0.7)
	game.aura.gain(1000)
	game.fx.number(l.position + Vector3(0, 4.4, 0), "The ring breaks!", Color("ffe27a"), 1.5)
	if game.locked == l: game.locked = null
	_clear()
	roar("hurt")
	_enter("fall")

func _target() -> String: return "core" if second else "head"

func _end() -> void:
	_clear()
	for l in limbs.values(): l.on = false
	for g in guests: if g.alive(): g._faint()
	game.locked = null
	game.freeze(0.2)
	game.flash = 1.0
	game.slow = 1.2
	game.aura.gain(1000)
	_snd("faint", 0.0, 0.5)
	roar("down")
	_enter("end")

## In its city the game goes on, see game.giant_down.
func _won() -> void:
	_enter("done")
	game.sound("end_victory", -4.0)
	if city != "":
		game.giant_down.call_deferred()
		return
	game.over = true
	game.finished = true
	game._free_mouse()

# ---- the loop ----
func tick(dt: float) -> void:
	timer += dt
	clock += dt
	var hero = game.hero
	if state in ["walk", "wind", "act", "fall", "down", "rise"] and not game.over: stats.time += dt
	ghost = maxf(ghost - life * 0.12 * dt, hp)
	var l := _in(hero.position)
	var flat := Vector2(l.x, l.z).length()
	under = under + dt if absf(l.x) < 6.5 and absf(l.z) < 10.0 else 0.0
	var bow := 0.0
	var stamp := 0.0
	var sway := 0.0
	var kneel := 0.0
	var speed := 0.0
	var turn := 0.0
	match state:
		"come":
			if timer < 3.4: speed = 2.6
			if timer > 2.6 and timer - dt <= 2.6: roar("call")
			if timer > COME: _enter("walk")
		"walk":
			var way := atan2(hero.position.x - position.x, hero.position.z - position.z)
			var off := wrapf(way - facing, -PI, PI)
			if under <= 0.0: turn = clampf(off * 1.2, -0.34, 0.34) * (1.35 if second else 1.0)
			if flat > 17.0 and absf(off) < 1.0: speed = 4.2 if second else 3.4
			cooldown -= dt
			if cooldown <= 0.0 and not game.over: _choose(l, flat, off)
		"wind", "act":
			match move:
				"stamp":
					if state == "wind":
						stamp = smoothstep(0.0, 1.0, timer / 1.0)
						position += (aim - from) * dt / 1.5
						if timer > 1.5:
							_enter("act")
							count = 0
					else:
						stamp = maxf(1.0 - timer / 0.10, 0.0)
						if count == 0 and timer > 0.10:
							count = 1
							var p := _foot("fore_l" if body.hoof > 0.0 else "fore_r") + forward() * 1.0
							_thud(p, 6.0)
							_crush(p, 6.4, 34.0)
							_later_wave(p, 6.0, 38.0)
						if second and count == 1 and timer > 1.15:
							count = 2
							_wave(_foot("fore_l" if body.hoof > 0.0 else "fore_r"), 3.0, 38.0, 18.0, Color("ffc24a"))
						if timer > (2.0 if second else 1.5): _done()
				"sweep":
					if state == "wind":
						var k := smoothstep(0.0, 1.0, timer / 1.2)
						bow = 1.5 * k
						kneel = 0.30 * k
						sway = -1.0 * arc * k
						if timer > 1.5:
							_enter("act")
							struck_by.clear()
							_snd("attack_neutral", 0.0, 0.35)
					else:
						var k := smoothstep(0.0, 1.0, timer / 0.75)
						var back := smoothstep(0.0, 1.0, (timer - 0.9) / 0.8)
						bow = 1.5 * (1.0 - back)
						kneel = 0.30 * (1.0 - back)
						var a := arc * lerpf(-1.0, 1.0, k)
						sway = a * (1.0 - back)
						if timer < 0.8:
							game.shake(0.25)
							for r in [15.0, 20.0, 25.0]: game.fx.puff(position + forward().rotated(Vector3.UP, a) * r, Color("d9cba6"), 0.6, 1)
							for who in _prey():
								var q := _in(who.position)
								var far := Vector2(q.x, q.z).length()
								if who in struck_by or far < 9.5 or far > 27.0: continue
								if absf(wrapf(atan2(q.x, q.z) - a, -PI, PI)) < 0.22:
									struck_by.append(who)
									_hurt(who, 30.0, forward().rotated(Vector3.UP, a + arc * PI / 2) * 8.0)
						if timer > 1.9: _done()
				"charge":
					if state == "wind":
						stamp = 0.32 * absf(sin(timer * 4.6))
						bow = 0.8 * minf(timer, 1.0)
						if timer > 1.7:
							_enter("act")
							struck_by.clear()
							_snd("round", 0.0, 0.4)
					else:
						var long := from.distance_to(aim)
						bow = 0.8 * clampf((2.6 - timer) * 2.0, 0.0, 1.0)
						if from.distance_to(position) < long - 0.3 and timer < 5.0:
							speed = minf(6.0 + timer * 16.0, 19.0)
							game.shake(0.3)
							for who in _prey():
								var q := _in(who.position)
								if who in struck_by or absf(q.x) > 7.6 or q.z < 2.0 or q.z > 17.0: continue
								struck_by.append(who)
								_hurt(who, 36.0, (Basis(Vector3.UP, facing) * Vector3(signf(q.x + 0.01), 0, 0.5)) * 7.0)
							count = 0
						else:
							count += 1
							if count == 1: _thud(_out(Vector3(0, 0, 9)), 6.0, 0.8)
							cooldown += dt
							if cooldown > 1.0: _done()
				"houses":
					var many := 7 if not second else 11
					sway = 0.10 * sin(timer * 22.0) * minf(timer * 2.0, 1.0)
					bow = 0.3
					if state == "wind":
						game.shake(0.16)
						if timer > 0.8:
							_enter("act")
							count = 0
					else:
						if count < many and timer > count * 0.27:
							var p: Vector3 = hero.position + hero.velocity * randf_range(0.3, 1.1) if count % 2 == 0 else hero.position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
							_house(game.world.settle(p, 0.3)[0], 1.35, 22.0)
							count += 1
						if timer > many * 0.27 + 0.9: _done()
				"drop":
					if state == "wind":
						stamp = 0.0
						bow = -0.4 * minf(timer, 1.0)
						if timer > 2.1:
							_enter("act")
							count = 0
					else:
						kneel = clampf(timer / 0.16, 0.0, 1.0) * (1.0 - smoothstep(1.2, 2.2, timer))
						if count == 0 and timer > 0.16:
							count = 1
							_thud(position, 9.0)
							_crush(position, 10.5, 40.0)
							_later_wave(position, 10.0, 34.0)
						if timer > 2.3: _done()
				"lamps":
					var many := 10
					if state == "wind":
						if timer > 0.7:
							_enter("act")
							count = 0
					else:
						if count < many and timer > count * 0.30:
							var p: Vector3 = game.world.settle(hero.position + hero.velocity * randf_range(0.2, 1.0) + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), 0.3)[0]
							_lamp(p, count)
							count += 1
						if timer > many * 0.30 + 1.2: _done()
		"fall":
			kneel = smoothstep(0.0, 1.0, timer / 0.9)
			stamp = 0.3 * (1.0 - kneel)
			if timer > 0.9:
				_thud(_out(Vector3(0, 0, 12)), 9.0)
				_enter("down")
				if second: _snd("confirm", 0.0, 0.5)
		"down":
			kneel = 1.0
			if second: body.reach = move_toward(body.reach, 1.0 if timer < DOWN - 0.6 else 0.0, dt / 1.1)
			var t = limbs[_target()]
			t.on = timer > (0.15 if not second else 0.9) and timer < DOWN
			if timer >= DOWN or not second and hp <= LIFE * HALF:
				t.on = false
				if game.locked == t: game.locked = null
				if not second and hp <= LIFE * HALF: _split()
				else:
					_enter("rise")
					_mark(position, 11.0, 1.5, Vector3.ZERO, Color("ff9a2a"))
		"rise":
			body.reach = move_toward(body.reach, 0.0, dt / 1.0)
			kneel = 1.0 - smoothstep(0.3, 1.6, timer)
			if timer > 1.6:
				_thud(position, 9.0, 0.7)
				_crush(position, 11.0, 14.0)
				_mend()
				cooldown = 0.7
				_enter("walk")
		"split":
			kneel = 1.0 - smoothstep(0.6, 2.4, timer)
			body.open = smoothstep(1.0, 3.6, timer)
			if fmod(timer, 0.2) < dt: game.shake(0.45)
			if timer > 1.0 and timer < 3.4 and fmod(timer, 0.12) < dt: game.fx.puff(_out(Vector3(randf_range(-9, 9), randf_range(18, 26), randf_range(-8, 4))), Color("e8d8b8"), 1.2, 4)
			if timer > COME:
				_mend(true)
				_call_guests()
				cooldown = 1.0
				_enter("walk")
		"end":
			kneel = smoothstep(0.0, 1.0, timer / 1.6)
			body.reach = smoothstep(1.0, 2.6, timer)
			if timer > 1.6 and timer - dt <= 1.6: _thud(_out(Vector3(0, 0, 12)), 9.0)
			if timer > 4.2 and not game.over:
				_won()
		"done":
			kneel = 1.0
			body.reach = 1.0
	_step(speed, turn, dt)
	body.stamp = stamp
	body.bow = move_toward(body.bow, bow, dt * 2.6)
	body.sway = sway if state == "act" else move_toward(body.sway, sway, dt * 1.6)
	body.kneel = kneel if state != "walk" else move_toward(body.kneel, 0.0, dt)
	_waves(dt)
	body.flash(maxf(0.0, limbs.values().map(func(x): return x.white).max() * 0.35))
	rotation.y = facing
	body.animate(dt)
	_place()

## Walks and turns. Where each foot will come down is drawn while it is in the air.
func _step(speed: float, turn: float, dt: float) -> void:
	facing += turn * dt
	var p := position + forward() * speed * dt - Field.AT
	p.y = 0
	if state in ["walk", "come"]: p = p.limit_length(maxf(roam, (position - Field.AT).length()))
	position = Field.AT + p
	var pace := (speed + absf(turn) * 9.0) * PI / STRIDE
	if speed > 9.0: pace *= 0.6
	body.walk = move_toward(body.walk, 1.0 if pace > 0.3 else 0.0, dt * 2.0)
	body.steps += pace * dt
	for f in FEET:
		var u: float = fposmod(body.steps + (0.0 if f.ends_with("l") else PI) + (0.0 if f.begins_with("fore") else PI * 0.5), TAU)
		var was: float = was_u.get(f, u)
		was_u[f] = u
		if body.walk < 0.4 or pace < 0.3: continue
		var lands := func(ahead: float) -> Vector3: return position + Basis(Vector3.UP, facing + turn * ahead) * (FEET[f] + Vector3(0, 0, STRIDE * 0.5)) + forward() * speed * ahead
		if was < PI * 1.5 and u >= PI * 1.5 and state == "walk": game.fx.warn(lands.call(PI / pace), 3.0, PI / pace, Vector3.ZERO, Color("ff9a2a"))
		if was < PI * 0.5 and u >= PI * 0.5 and u < PI:
			var q: Vector3 = lands.call(0.0)
			_thud(q, 2.4, 0.42 if state == "walk" else 0.6)
			if state == "walk": _crush(q, 3.0, 15.0)

func _choose(l: Vector3, flat: float, off: float) -> void:
	var could := []
	if under > 4.5: could = ["drop"]
	elif under > 0.0: could = ["stamp", "stamp", "houses"] if l.z > 0.0 else ["drop", "houses"]
	elif flat < 27.0 and absf(off) < 0.85: could = ["sweep", "stamp", "sweep", "houses"]
	elif flat > 24.0 and absf(off) < 0.30: could = ["charge", "charge", "houses"]
	else: could = ["houses"]
	if second: could.append("lamps")
	if could.size() > 1: could = could.filter(func(m): return m != before)
	move = could.pick_random()
	before = move
	count = 0
	from = position
	aim = position
	_enter("wind")
	match move:
		"stamp":
			body.hoof = 1.0 if l.x >= 0.0 else -1.0
			var foot: Vector3 = FEET["fore_l" if body.hoof > 0.0 else "fore_r"]
			var d := Vector3(l.x - foot.x, 0, l.z - foot.z - 1.0).limit_length(6.0)
			aim = position + Basis(Vector3.UP, facing) * d
			_mark(aim + Basis(Vector3.UP, facing) * (foot + Vector3(0, 0, 1.0)), 6.4, 1.6)
			_snd("round", -3.0, 0.5)
		"sweep":
			arc = 1.0 if randf() < 0.5 else -1.0
			_fan(1.5)
			_snd("round", -3.0, 0.45)
		"charge":
			var h: Vector3 = game.hero.position - position
			facing = atan2(h.x, h.z)
			var far := h.length() + 8.0
			while far > 6.0 and (position + forward() * far - Field.AT).length() > roam + 6.0: far -= 1.0
			aim = position + forward() * far
			_mark(_out(Vector3(0, 0, 4)), 7.6, 1.7, forward() * (far + 13.0))
			cooldown = 0.0
			_snd("round", 0.0, 0.35)
		"houses": _snd("attack_stone", -2.0, 0.4)
		"drop":
			_mark(position, 10.5, 2.25)
			_snd("round", -2.0, 0.4)
		"lamps": _snd("tile_ignite", -2.0, 0.5)

func _done() -> void:
	cooldown = randf_range(0.9, 1.7) * (0.75 if second else 1.0)
	_enter("walk")

## The part of a ring its head sweeps over.
func _fan(time: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 33:
		var a := lerpf(-1.15, 1.15, i / 32.0)
		for r in [9.5, 27.0]:
			st.set_uv(Vector2(0.5, 0.5) + Vector2(sin(a), cos(a)) * r / 54.0)
			st.add_vertex(Vector3(sin(a), 0, cos(a)) * r)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var paint := ShaderMaterial.new()
	paint.shader = load("res://action/telegraph.gdshader")
	paint.render_priority = 2
	m.material_override = paint
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = position + Vector3(0, 0.09, 0)
	m.rotation.y = facing
	marks.append(game.fx._keep(m, time, func(_n, t): paint.set_shader_parameter("fill", t)))

func _lamp(p: Vector3, k: int) -> void:
	_mark(p, 2.3, 1.05, Vector3.ZERO, Color("ffc24a"))
	game.later(1.05, func():
		if state in ["end", "done", "fall", "down"]: return
		var a: Vector3 = body.place("halo", Vector3(cos(k * TAU / 10.0), sin(k * TAU / 10.0), 0) * 0.9)
		game.fx.beam(a, p, Color("ffd870"), 2.6)
		game.fx.burst(p + Vector3(0, 0.3, 0), Color("ffe27a"), 12, 6.0, 0.12)
		game.fx.ring(p + Vector3(0, 0.15, 0), Color("ffe27a"), 2.4)
		_snd("tile_ignite", -4.0, 1.3)
		_crush(p, 2.3, 16.0))

## A broken ring stays broken until all four are, or until the hill splits.
func _mend(all := false) -> void:
	var feet := FEET.keys().map(func(f): return limbs[f])
	if all or feet.all(func(l): return l.hp <= 0.0): for l in feet: l.hp = RING * (1.15 if second else 1.0)
	for l in feet: l.on = l.hp > 0.0

func _split() -> void:
	second = true
	_clear()
	for w in waves: w.node.queue_free()
	waves.clear()
	for f in FEET: limbs[f].on = false
	game.locked = null
	game.hero.safe = COME + 0.5
	_snd("end_defeat", 0.0, 0.5)
	roar("call")
	_enter("split")

## Whoever lives in the field comes out of the walls, and is against everyone.
func _call_guests() -> void:
	for k in [["ramophone", -0.9], ["candelhart", 0.4], ["cobblekit", 2.2]]:
		game._wild(k[0], 6 if city == "" else maxi(6, Arena.Places.ALL[city].level - 5), [Field.AT + Vector3(sin(k[1]), 0, cos(k[1])) * (46.0 if city == "" else Arena.about(city).wide - 3.0)], 0.0)
		var w = game.wilds[-1]
		guests.append(w)
		w.leash = 400.0
		w.called = true
		w.wake()

func _foot(f: String) -> Vector3:
	var p: Vector3 = body.place(f.insert(4, "_low"), Vector3(0.04 * (1.0 if f.ends_with("l") else -1.0), -0.85, 0.10))
	return Vector3(p.x, 0, p.z)

func _place() -> void:
	for f in FEET:
		var l = limbs[f]
		var m: MeshInstance3D = rings[f]
		var low: Vector3 = body.place(f.insert(4, "_low"), Vector3(0.04 * (1.0 if f.ends_with("l") else -1.0), -0.85, 0.10))
		l.position = Vector3(low.x, maxf(low.y, 0.0), low.z)
		if state in ["walk", "wind", "act"]: l.on = l.hp > 0.0
		elif state != "come": l.on = false
		m.visible = l.hp > 0.0 and not state in ["down", "end", "done", "split"]
		m.global_position = body.place(f.insert(4, "_low"), Vector3(0.02 * (1.0 if f.ends_with("l") else -1.0), -0.52, 0.06))
		m.material_override.set_shader_parameter("tint", Color.WHITE if l.white > 0.3 else Color("ff7a3a").lerp(Color("ffc24a"), l.hp / RING))
		m.material_override.set_shader_parameter("power", 1.25 + 0.25 * sin(clock * 4.0))
	var nose: Vector3 = body.place("nose_a")
	limbs.head.position = Vector3(nose.x, 0, nose.z) - forward() * 2.0
	var c: Vector3 = body.place("core")
	limbs.core.position = Vector3(c.x, 0, c.z)
	for n in ["head", "core"]: limbs[n].hp = hp

# ---- what you see ----
func filming() -> bool: return state in ["come", "split", "done"] or state == "end" and timer > 0.5

## The camera leaves you for a moment.
func film(cam: Camera3D, jolt: Vector3) -> void:
	var t := timer
	match state:
		"come":                       # from its feet up to the church
			var k := smoothstep(0.4, 4.6, t)
			cam.position = _out(Vector3(lerpf(17, 24, k), lerpf(1.2, 5.0, k), lerpf(26, 40, k)))
			cam.look_at(_out(Vector3(0, lerpf(3.0, 21.0, k), 4)) + jolt)
		"split":
			var k := smoothstep(0.0, 4.6, t)
			cam.position = _out(Vector3(lerpf(-20, -28, k), lerpf(6.0, 16.0, k), lerpf(40, 50, k)))
			cam.look_at(_out(Vector3(0, lerpf(10.0, 25.0, k), 0)) + jolt)
		"end", "done":
			cam.position = _out(Vector3(-15, 4.0, 46))
			cam.look_at(_out(Vector3(0, 9.0, 14)) + jolt)
	cam.fov = 60.0
	_clear_view(cam)

## In the city the camera stays where nothing stands before it.
func _clear_view(cam: Camera3D) -> void:
	var far: float = Arena.about(city).get("clear", 0.0) - 4.0
	var p := cam.position - Field.AT
	if far < 0.0 or Vector2(p.x, p.z).length() <= far: return
	var dir := cam.global_basis
	var q := Vector2(p.x, p.z).limit_length(far)
	cam.position = Field.AT + Vector3(q.x, p.y, q.y)
	cam.global_basis = dir.rotated(dir.x, 0.12)
	cam.fov = 72.0

## Its legs do not come between you and the camera: how far back that can stay.
func space(at: Vector3, back: Vector3, far: float, dt: float) -> float:
	var want := far
	var way := Vector2(back.x, back.z)
	for f in FEET:
		var c: Vector3 = body.place(f.insert(4, "_low"))
		var to := Vector2(c.x - at.x, c.z - at.z)
		var along := to.dot(way.normalized())
		if along <= 0.0: continue
		var off := absf(to.cross(way.normalized()))
		if off < 3.2: want = minf(want, maxf((along - sqrt(3.2 * 3.2 - off * off)) / maxf(way.length(), 0.3), 1.3))
	near = want if want < near else move_toward(near, want, dt * 5.0)
	return minf(near, far)

## How much further back the camera stays, and how much higher it looks when you look up.
func room() -> float: return 3.4
func lift() -> float: return (clampf((0.16 - game.pitch) * 9.0, 0.0, 3.4) if game.locked == null else 0.8) * clampf((near - 1.5) / 5.0, 0.0, 1.0)

func tip() -> String:
	if game.over: return ""
	if state == "down": return "Its core is within reach. Hit it with everything!" if second else "It's down! Run to its head and strike."
	if waves.size() > 0: return "Roll through the ring as it reaches you."
	match move if state in ["wind", "act"] else "":
		"sweep": return "Its head sweeps in front of it. Run in between its legs."
		"charge": return "Get out of its way, to the side!"
		"drop": return "It's coming down! Get out from under it."
		"houses": return "Keep moving. The houses fall where you are going."
		"lamps": return "Keep running, and change direction."
	return "Break the golden ring on one of its feet. Tab locks on." if stats.falls == 0 else ""

func bars(hud) -> void:
	var c: float = hud.size.x * 0.5
	hud.say(Vector2(c, 42), "Malkuth, the Kingdom" if second else "Ladeira, the hill that walks", 26, hud.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	hud.bar(Rect2(c - 330, 54, 660, 18), hp / LIFE, Color("ffc24a") if state == "down" else Color("e8543c"), ghost / LIFE)
	hud.draw_rect(Rect2(c - 330 + 660 * HALF - 1.5, 54, 3, 18), hud.INK)

func title(hud) -> void:
	var a := clampf(minf(timer - 1.4, COME - timer) * 2.0, 0.0, 1.0)
	if state in ["end", "done"] or a <= 0.0: return
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 118), "Malkuth" if state == "split" else "Ladeira", 64, Color(hud.CREAM, a), HORIZONTAL_ALIGNMENT_CENTER)
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 74), "the Kingdom" if state == "split" else "the hill that walks", 28, Color("ffd45a", a), HORIZONTAL_ALIGNMENT_CENTER)

func card(hud) -> void:
	var time := "%d:%02d" % [int(stats.time) / 60, int(stats.time) % 60]
	if state == "done": hud._card("Ladeira kneels", ["Time  " + time, "Times you brought it down  %d" % stats.falls, "", "This was a test. Your own game is just as you left it."], "R: fight again      B: back to the title")
	else: hud._card("You were knocked out", ["Time  " + time + "      Ladeira had %d%% left" % ceili(hp / life * 100.0), "", "Under its belly its head cannot reach you, but do not stay there long.", "Break the golden ring on a foot to bring it down."], "R: try again      B: back to the title")
