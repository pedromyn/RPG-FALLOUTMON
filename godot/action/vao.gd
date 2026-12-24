extends "res://action/giant.gd"
## The fight with Vao, the second giant (Yesod, the Foundation: what joins and carries across). It stands in the chasm it tore open and fights with its two hands.
## A thread of light ties each hand to the ground: cut both, and it falls on its chest so that you can reach its head. Below half its life its halves part, and then it is the core.
## Light runs from its chest into the hand that is about to strike, and the moon behind it grows as it weakens.

const Vao := preload("res://showcase/vao.gd")
const SCALE := 8.0           # smaller than it stands in its city, so that you can run out from under a hand
const HOME := Vector3(0, 0, -34)                        # where it stands, from the middle of the field
const HAND := Vector3(3.915, 0, 1.2)                    # the middle of its left hand, in the model at rest
const WRIST := Vector3(1.115, 0, 1.0)                   # from the wrist to there
const SHOULDER := Vector3(1.62, 0, -0.25)
const REST := {"l": Vector3(27, 0, -11), "r": Vector3(-27, 0, -11)}
const CORD := 170.0          # what a thread takes
const LONG := 11.0           # how long it lies there
const LIMP := 38.0           # how long a hand stays loose while the other still holds
const PALM := 8.0            # how far from its middle a hand crushes
const LEAN := {"head": 0.70, "core": 0.52}              # how far it falls forward

var hold := {"l": Vector3(27, 0, -11), "r": Vector3(-27, 0, -11)}      # where each hand is, from the middle of the field
var start := {}              # where they were as the attack began
var goal := {}
var loose := {"l": 0.0, "r": 0.0}                       # above 0 its thread is cut
var side := "l"              # the hand that strikes
var below := 0.0             # how long you have stood under a hand
var cords := {}
var moon: MeshInstance3D
var hiss := 0.0
var grip := {"l": 0.0, "r": 0.0}

func _ready() -> void:
	species = "vao"
	life = 2800.0
	hp = life
	ghost = life
	body = Vao.new()
	game.world.walker(Field.AT)
	position = Field.AT + HOME
	facing = 0.0
	add_child(body)
	body.scale = Vector3.ONE * SCALE
	body.clock = 1.0
	for s in hold: _limb("cord_" + s, "Thread of light", "", CORD, 1.3)
	_limb("head", "Vão", "", life, 3.4)
	_limb("core", "Yesod", "", life, 3.2)
	for s in hold:
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.5
		m.mesh.bottom_radius = 0.5
		m.mesh.height = 1.0
		m.mesh.radial_segments = 10
		m.material_override = Looks.shader("glow.gdshader", {"tint": Color("a4ff52"), "power": 1.4})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.top_level = true
		add_child(m)
		cords[s] = m
	moon = MeshInstance3D.new()
	moon.mesh = SphereMesh.new()
	moon.mesh.radius = 1.0
	moon.mesh.height = 2.0
	moon.material_override = Looks.shader("glow.gdshader", {"tint": Color("f6ffe2"), "power": 1.0})
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)
	moon.position = Vector3(30, 58, -62)
	_ready_hero()
	game.hero.position = Field.AT + Vector3(0, 0, 14)
	game.partner.position = game.hero.position + Vector3(1.4, 0, 0.6)
	_place()

func _sign(s: String) -> float: return 1.0 if s == "l" else -1.0
func _at(s: String) -> Vector3: return Field.AT + Vector3(hold[s].x, 0, hold[s].z)
func _free() -> Array: return hold.keys().filter(func(s): return loose[s] <= 0.0)
func _here() -> Vector3: return game.hero.position - Field.AT

## The nearest place to p that a hand can come to.
func _reachable(s: String, p: Vector3) -> Vector3:
	var out := Vector3(_sign(s), 1, 1)
	var shoulder := HOME + SHOULDER * out * SCALE + Vector3(0, 0, 4.0)
	var wrist := p - WRIST * out * SCALE - shoulder
	wrist.y = 0
	return shoulder + wrist.limit_length(4.3 * SCALE) + WRIST * out * SCALE

# ---- what you do to it ----
func struck(l, damage: float) -> void:
	if not l.part.begins_with("cord"): return _lose(damage * 1.35)
	l.hp -= damage
	_lose(damage * 0.35)
	if l.hp <= 0.0 and state in ["walk", "wind", "act"]: _cut(l.part.right(1))

func _cut(s: String) -> void:
	var l = limbs["cord_" + s]
	l.on = false
	l.hp = 0.0
	loose[s] = LIMP
	if game.locked == l: game.locked = null
	game.fx.ring(l.position + Vector3(0, 1.8, 0), Color("d4ff9a"), 5.0)
	for k in 4: game.fx.burst(l.position + Vector3(0, 1.0 + k * 2.4, 0), Color("a4ff52"), 12, 7.0, 0.18)
	game.freeze(0.16)
	game.shake(0.8)
	game.flash = 1.0
	_snd("attack_scrap", 0.0, 0.5)
	_snd("hit_super", 0.0, 0.7)
	game.aura.gain(1000)
	game.fx.number(l.position + Vector3(0, 4.4, 0), "The thread is cut!", Color("d4ff9a"), 1.5)
	var both := _free().is_empty()
	if both or state in ["wind", "act"] and (side == s or move == "clap"): _clear()
	if both:
		stats.falls += 1
		_enter("fall")
	elif state in ["wind", "act"] and (side == s or move == "clap"): _done()

func _mend(_all := false) -> void:
	for s in hold:
		loose[s] = 0.0
		limbs["cord_" + s].hp = CORD * (1.15 if second else 1.0)

func _split() -> void:
	second = true
	_clear()
	for w in waves: w.node.queue_free()
	waves.clear()
	game.locked = null
	game.hero.safe = COME + 0.5
	_snd("end_defeat", 0.0, 0.5)
	_enter("split")

# ---- the loop ----
func tick(dt: float) -> void:
	timer += dt
	clock += dt
	var hero = game.hero
	var on: bool = state in ["walk", "wind", "act"]
	if (on or state in ["fall", "down", "rise"]) and not game.over: stats.time += dt
	ghost = maxf(ghost - life * 0.12 * dt, hp)
	below = below + dt if _free().any(func(s): return _over(s)) else 0.0
	var fall := 0.0
	var rise := 0.0
	var want := 0.0                                        # its mouth
	var sway := clampf(_here().x / 60.0, -0.55, 0.55)      # its face follows you
	if on:
		for s in hold:
			if loose[s] <= 0.0: continue
			loose[s] -= dt
			hold[s].y = move_toward(hold[s].y, 0.0, dt * 40.0)
			grip[s] = move_toward(grip[s], -0.35, dt)
			if loose[s] <= 0.0:
				limbs["cord_" + s].hp = CORD * (1.15 if second else 1.0)
				game.fx.ring(_at(s) + Vector3(0, 0.3, 0), Color("a4ff52"), 6.0)
	match state:
		"come":
			rise = -5.4 * (1.0 - smoothstep(1.2, 4.2, timer))
			want = smoothstep(3.6, 4.0, timer) * (1.0 - smoothstep(4.7, 5.2, timer))
			if timer > 0.7 and timer - dt <= 0.7: for s in hold: _thud(_at(s), 7.0, 0.9)
			if timer > 1.2 and timer < 4.2: game.shake(0.12)
			if timer > 3.7 and timer - dt <= 3.7: _snd("faint", 0.0, 0.35)
			if timer > COME: _enter("walk")
		"walk":
			for s in _free():
				hold[s] = hold[s].move_toward(Vector3(_sign(s) * maxf(_sign(s) * hold[s].x, 14.0), 0, hold[s].z), dt * 9.0)      # they do not stay crossed
				grip[s] = move_toward(grip[s], 0.0, dt * 1.5)
			cooldown -= dt * (1.0 if _free().size() == 2 else 1.25)
			if cooldown <= 0.0 and not game.over: _pick()
		"wind", "act":
			match move:
				"slam": _slam(dt)
				"rake": _rake()
				"clap": _clap()
				"clench": _clench()
				"slime":
					want = 1.0
					var many := 9 if not second else 13
					if state == "wind":
						if timer > 0.8:
							_enter("act")
							count = 0
					else:
						if count < many and timer > count * 0.26:
							var p: Vector3 = hero.position + hero.velocity * randf_range(0.3, 1.2) if count % 2 == 0 else hero.position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
							_spit(game.world.settle(p, 0.3)[0])
							count += 1
						if timer > many * 0.26 + 0.9: _done()
				"links":
					if state == "wind":
						if timer > 0.6:
							_enter("act")
							count = 0
					else:
						if count < 6 and timer > count * 0.55:
							_link(count)
							count += 1
						if timer > 6 * 0.55 + 1.2: _done()
		"fall":
			var k := smoothstep(0.0, 1.0, timer / 1.0)
			fall = LEAN[_target()] * k * k
			_give(dt)
			want = 1.0
			if timer > 1.0:
				_thud(Field.AT + Vector3(0, 0, -6), 10.0)
				_enter("down")
		"down":
			fall = LEAN[_target()]
			_give(dt)
			want = 0.3
			var t = limbs[_target()]
			t.on = timer > 0.15 and timer < LONG
			if timer >= LONG or not second and hp <= life * half:
				t.on = false
				if game.locked == t: game.locked = null
				if not second and hp <= life * half: _split()
				else:
					_enter("rise")
					_mark(Field.AT + Vector3(0, 0, -10), 13.0, 1.5, Vector3.ZERO, Color("ff9a2a"))
		"rise":
			fall = LEAN[_target()] * (1.0 - smoothstep(0.4, 1.7, timer))
			_back(dt)
			if timer > 1.5 and timer - dt <= 1.5:
				_thud(Field.AT + Vector3(0, 0, -10), 10.0, 0.7)
				_crush(Field.AT + Vector3(0, 0, -10), 13.0, 14.0)
			if timer > 1.8:
				_mend()
				cooldown = 0.7
				_enter("walk")
		"split":
			fall = LEAN.head * (1.0 - smoothstep(0.5, 2.2, timer))
			_back(dt)
			body.open = smoothstep(1.6, 3.8, timer)
			want = smoothstep(2.0, 2.6, timer)
			if fmod(timer, 0.2) < dt: game.shake(0.45)
			if timer > COME:
				_mend(true)
				_call_guests()
				if game.hero.flasks < game.hero.most: game.hero.flasks = mini(game.hero.flasks + 2, game.hero.most)      # a breather before the harder half
				cooldown = 1.0
				_enter("walk")
		"end":
			fall = LEAN.core * smoothstep(0.0, 1.0, timer / 1.6)
			_give(dt)
			want = 0.5
			if timer > 1.6 and timer - dt <= 1.6: _thud(Field.AT + Vector3(0, 0, -8), 10.0)
			if timer > 4.2 and not game.over:
				game.over = true
				game.finished = true
				game.sound("end_victory", -4.0)
				game._free_mouse()
				_enter("done")
		"done":
			fall = LEAN.core
			_give(dt)
	hiss = move_toward(hiss, want, dt * 2.6)
	body.hiss = hiss
	body.fall = fall
	body.rise = rise
	body.sway = move_toward(body.sway, sway if on else 0.0, dt * 0.8)
	for s in hold:
		var off: Vector3 = (hold[s] - HOME) / SCALE - HAND * Vector3(_sign(s), 1, 1)
		if s == "l": body.hand_l = off
		else: body.hand_r = off
	body.grip_l = grip.l
	body.grip_r = grip.r
	body.asleep = state == "done"
	_waves(dt)
	body.flash(maxf(0.0, limbs.values().map(func(x): return x.white).max() * 0.35))
	body.animate(dt)
	moon.scale = Vector3.ONE * lerpf(30.0, 12.0, hp / life)
	_place()

func _over(s: String) -> bool: return hold[s].y < 1.0 and Vector2(_here().x - hold[s].x, _here().z - hold[s].z).length() < PALM

## After a blow its hand lies there for a while: that is when you can get at the thread.
func _done() -> void:
	super._done()
	cooldown += {"slam": 1.6, "rake": 1.2, "clap": 1.2}.get(move, 0.2)

## Its hands slide apart as it falls between them.
func _give(dt: float) -> void:
	for s in hold:
		hold[s] = hold[s].move_toward(Vector3(26.0 * _sign(s), 0, -6), dt * 26.0)
		grip[s] = move_toward(grip[s], -0.45, dt * 1.5)
func _back(dt: float) -> void:
	for s in hold:
		hold[s] = hold[s].move_toward(REST[s], dt * 18.0)
		grip[s] = move_toward(grip[s], 0.0, dt)

func _pick() -> void:
	var h := _here()
	var free := _free()
	var could := ["slam", "slam", "rake", "slime"]
	if free.size() == 2: could.append("clap")
	if second: could.append_array(["links", "links"])
	if below > 3.2: could = ["clench"]
	if could.size() > 1: could = could.filter(func(m): return m != before)
	move = could.pick_random()
	before = move
	count = 0
	side = free.pick_random() if absf(h.x) < 7.0 else "l" if h.x > 0.0 else "r"
	if not side in free: side = free[0]
	if move == "clench": side = free.filter(func(s): return _over(s))[0]
	_enter("wind")
	_begin()

func _begin() -> void:
	start = hold.duplicate()
	goal = hold.duplicate()
	var h := _here()
	match move:
		"slam":
			_charge(side, 1.0)
			_snd("round", -3.0, 0.5)
		"rake":
			var far := Vector3(38.0 * _sign(side), 0, h.z)
			start.from = _reachable(side, far)
			goal[side] = _reachable(side, Vector3(-9.0 * _sign(side), 0, h.z))
			_charge(side, 1.0)
			_mark(Field.AT + start.from, 6.6, 1.75, goal[side] - start.from)
			_snd("round", -3.0, 0.45)
		"clap":
			for s in hold:
				goal[s] = _reachable(s, Vector3(clampf(h.x, -12.0, 12.0) + 7.0 * _sign(s), 0, h.z))
				start["from_" + s] = _reachable(s, Vector3(goal[s].x + 22.0 * _sign(s), 0, h.z))
				_charge(s, 1.1)
				_mark(Field.AT + start["from_" + s], 6.6, 1.8, goal[s] - start["from_" + s])
			_snd("round", 0.0, 0.35)
		"clench":
			_charge(side, 0.9)
			_mark(_at(side), PALM, 1.6)
			_snd("round", -2.0, 0.6)
		"slime": _snd("attack_neutral", 0.0, 0.4)
		"links": _snd("tile_ignite", -2.0, 0.5)

## The ring that follows a blow comes from under the hand, so that whoever just got out sees it before it is there.
func _ripple(p: Vector3, end: float) -> void: game.later(0.8, func(): if state in ["walk", "act", "wind"]: _wave(p, 2.0, end, 16.0, Color("c8ff7a")))

func _slam(dt: float) -> void:
	var quick := 0.75 if count > 0 else 1.0
	if state == "wind":
		var t := timer / quick
		if t < 0.65: goal[side] = _reachable(side, _here() + (game.hero.velocity * 0.25))
		elif t - dt / quick < 0.65: _mark(Field.AT + goal[side], PALM, 1.65 * quick)
		var p: Vector3 = start[side].lerp(goal[side], smoothstep(0.1, 1.0, t))
		hold[side] = Vector3(p.x, 13.0 * smoothstep(0.0, 0.9, t), p.z)
		grip[side] = -0.4 * smoothstep(0.4, 1.4, t)
		if t > 2.2: _enter("act")
	else:
		hold[side] = Vector3(goal[side].x, 13.0 * maxf(1.0 - timer / 0.11, 0.0), goal[side].z)
		grip[side] = lerpf(-0.4, 0.0, smoothstep(0.1, 0.8, timer))
		if timer > 0.11 and timer - dt <= 0.11:
			_thud(_at(side), 9.0)
			_crush(_at(side), PALM + 0.3, 32.0)
			if second: _ripple(_at(side), 34.0)
		var other := "r" if side == "l" else "l"
		if second and count == 0 and timer > 0.7 and loose[other] <= 0.0:
			count = 1
			side = other
			_enter("wind")
			_begin()
		elif timer > 1.2: _done()

func _rake() -> void:
	if state == "wind":
		var k := smoothstep(0.0, 1.0, timer / 1.0)
		var p: Vector3 = start[side].lerp(start.from, k)
		hold[side] = Vector3(p.x, 7.0 * sin(k * PI), p.z)
		if timer > 1.75:
			_enter("act")
			struck_by.clear()
			_snd("attack_neutral", 0.0, 0.35)
	else:
		_drag(side, start.from, timer / 0.85)
		if timer > 1.7: _done()

## A hand that ploughs over the ground.
func _drag(s: String, from_: Vector3, t: float) -> void:
	hold[s] = from_.lerp(goal[s], smoothstep(0.0, 1.0, t))
	grip[s] = 0.18
	if t >= 1.0: return
	game.shake(0.25)
	game.fx.puff(_at(s) + Vector3(randf_range(-6, 6), 0, randf_range(-7, 7)), Color("d9cba6"), 1.0, 2)
	var way: Vector3 = (goal[s] - from_).normalized()
	for who in _prey():
		var d: Vector3 = who.position - _at(s)
		if who in struck_by or absf(d.dot(way)) > 6.0 or absf(d.dot(way.cross(Vector3.UP))) > 6.9: continue
		struck_by.append(who)
		_hurt(who, 26.0, way * 8.0)

func _clap() -> void:
	if state == "wind":
		var k := smoothstep(0.0, 1.0, timer / 1.1)
		for s in hold:
			var p: Vector3 = start[s].lerp(start["from_" + s], k)
			hold[s] = Vector3(p.x, 7.0 * sin(k * PI), p.z)
		if timer > 1.8:
			_enter("act")
			struck_by.clear()
			_snd("attack_neutral", 0.0, 0.3)
	else:
		for s in hold: _drag(s, start["from_" + s], timer / 0.6)
		if count == 0 and timer > 0.6:
			count = 1
			var p := (_at("l") + _at("r")) * 0.5
			_thud(p, 8.0)
			_ripple(p, 36.0)
		if timer > 1.7: _done()

func _clench() -> void:
	if state == "wind":
		grip[side] = -0.35 * smoothstep(0.0, 1.0, timer)
		if timer > 1.6:
			_enter("act")
			count = 0
	else:
		grip[side] = lerpf(-0.35, 0.9, minf(timer / 0.14, 1.0)) * (1.0 - smoothstep(0.7, 1.4, timer))
		if count == 0 and timer > 0.12:
			count = 1
			_thud(_at(side), 7.0, 0.8)
			_crush(_at(side), PALM, 30.0)
		if timer > 1.5: _done()

## The light that runs from its chest along the arm into a hand.
func _charge(s: String, time: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.material_override = Looks.shader("glow.gdshader", {"tint": Color("d4ff9a"), "power": 1.6})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var way := ["core", "arm_" + s, "fore_" + s, "hand_" + s]
	game.fx._keep(m, time, func(n, t):
		var k := minf(t * 3.0, 2.999)
		n.position = body.place(way[int(k)]).lerp(body.place(way[int(k) + 1]), fmod(k, 1.0))
		n.scale = Vector3.ONE * (2.6 + 1.2 * t))

func _spit(p: Vector3) -> void:
	_mark(p, 2.4, 1.2, Vector3.ZERO, Color("8cff4a"))
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.material_override = Looks.toon({"tint": Color("9cf03a"), "shade": Color(0.52, 0.66, 0.50), "gloss": 1.0}, false)
	var a: Vector3 = body.place("jaw", Vector3(0, 0, 0.6))
	game.fx._keep(m, 1.2, func(n, t):
		n.position = a.lerp(p, t) + Vector3(0, 20.0 * t * (1.0 - t), 0)
		n.scale = Vector3(1.6, 1.6 + 0.8 * t, 1.6))
	game.later(1.2, func():
		if state in ["end", "done"]: return
		game.fx.burst(p + Vector3(0, 0.4, 0), Color("9cf03a"), 12, 5.0, 0.16)
		game.fx.puddle(p, 1.6, 2.4)
		_snd("attack_scrap", -7.0, 1.4)
		_crush(p, 2.4, 14.0))

## A line of light that joins two places, through you or close by.
func _link(k: int) -> void:
	var p: Vector3 = game.hero.position + game.hero.velocity * (0.5 if k % 2 == 0 else 0.0)
	var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	var a := p - way * 26.0
	a.y = 0
	_mark(a, 1.2, 1.15, way * 52.0, Color("8cff4a"))
	game.later(1.15, func():
		if not state in ["walk", "wind", "act"]: return
		game.fx.beam(a + Vector3(0, 0.6, 0), a + way * 52.0 + Vector3(0, 0.6, 0), Color("a4ff52"), 3.4)
		_snd("tile_ignite", -4.0, 1.3)
		game.shake(0.15)
		for who in _prey():
			var d: Vector3 = who.position - a
			if absf(d.dot(way.cross(Vector3.UP))) < 1.5: _hurt(who, 15.0, way * 3.0))

func _place() -> void:
	for s in hold:
		var l = limbs["cord_" + s]
		var m: MeshInstance3D = cords[s]
		l.position = _at(s)
		l.on = loose[s] <= 0.0 and l.hp > 0.0 and hold[s].y < 0.6 and state in ["walk", "wind", "act"] and not (state == "act" and move in ["rake", "clap"] and timer < 0.8)
		m.visible = loose[s] <= 0.0 and l.hp > 0.0 and hold[s].y < 1.5 and not state in ["down", "end", "done", "split", "come"]
		var top: float = 11.4 + hold[s].y
		m.global_position = _at(s) + Vector3(0, top * 0.5, 0)
		var thin: float = 0.35 + 0.35 * l.hp / CORD + 0.08 * sin(clock * 6.0)
		m.scale = Vector3(thin, top, thin)
		m.material_override.set_shader_parameter("tint", Color.WHITE if l.white > 0.3 else Color("ff7a3a").lerp(Color("a4ff52"), clampf(l.hp / CORD, 0.0, 1.0)))
	var h: Vector3 = body.place("head", Vector3(0, -0.2, 0.9))
	limbs.head.position = Vector3(h.x, 0, h.z)
	var c: Vector3 = body.place("core")
	limbs.core.position = Vector3(c.x, 0, c.z)
	for n in ["head", "core"]: limbs[n].hp = hp

# ---- what you see ----
func film(cam: Camera3D, jolt: Vector3) -> void:
	var t := timer
	var from_ := Vector3.ZERO
	var to := Vector3.ZERO
	match state:
		"come":                       # its hands first, then all of it
			var k := smoothstep(0.8, 4.4, t)
			from_ = Vector3(lerpf(9, 14, k), lerpf(1.4, 6.0, k), lerpf(16, 40, k))
			to = Vector3(lerpf(16, 0, k), lerpf(3.0, 21.0, k), lerpf(-10, -24, k))
		"split":
			var k := smoothstep(0.0, 4.6, t)
			from_ = Vector3(lerpf(-16, -8, k), lerpf(4.0, 9.0, k), lerpf(22, 34, k))
			to = Vector3(0, lerpf(9.0, 19.0, k), -26)
		_:
			from_ = Vector3(-17, 6.0, 26)
			to = Vector3(0, 9.0, -14)
	cam.position = Field.AT + from_
	cam.look_at(Field.AT + to + jolt)
	cam.fov = 62.0

## Its fingers do not come between you and the camera.
func space(at: Vector3, back: Vector3, far: float, dt: float) -> float:
	var want := far
	var way := Vector2(back.x, back.z)
	for s in hold:
		if _at(s).distance_to(at) > 26.0 or hold[s].y > 3.0: continue
		for i in 5:
			var c: Vector3 = body.place("f%dc_%s" % [i, s])
			var to := Vector2(c.x - at.x, c.z - at.z)
			var along := to.dot(way.normalized())
			var off := absf(to.cross(way.normalized()))
			if along > 0.0 and off < 1.9: want = minf(want, maxf((along - sqrt(1.9 * 1.9 - off * off)) / maxf(way.length(), 0.3), 1.3))
	near = want if want < near else move_toward(near, want, dt * 5.0)
	return minf(near, far)

func room() -> float: return 4.2

func tip() -> String:
	if game.over: return ""
	if state == "down": return "Its core is within reach. Hit it with everything!" if second else "It's down! Run to its head and strike."
	if waves.size() > 0: return "Roll through the ring as it reaches you."
	match move if state in ["wind", "act"] else "":
		"slam": return "The light shows which hand comes down. Get out from under it."
		"rake": return "Its hand ploughs across. Get out of the lane, or roll through."
		"clap": return "Both hands close in. Run forward or back."
		"clench": return "The hand is closing. Get out from under it!"
		"slime": return "Keep moving. The slime falls where you are going."
		"links": return "Step off the lines before they light up."
	if _free().size() == 1: return "One thread is cut. Cut the other before it grows back."
	return "Run under a hand and cut the thread of light. Tab locks on." if stats.falls == 0 else ""

func bars(hud) -> void:
	var c: float = hud.size.x * 0.5
	hud.say(Vector2(c, 42), "Yesod, the Foundation" if second else "Vão, the one beneath the city", 26, hud.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	hud.bar(Rect2(c - 330, 54, 660, 18), hp / life, Color("a4e04a") if state == "down" else Color("8a4cc8"), ghost / life)
	hud.draw_rect(Rect2(c - 330 + 660 * half - 1.5, 54, 3, 18), hud.INK)

func title(hud) -> void:
	var a := clampf(minf(timer - 1.4, COME - timer) * 2.0, 0.0, 1.0)
	if state in ["end", "done"] or a <= 0.0: return
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 118), "Yesod" if state == "split" else "Vão", 64, Color(hud.CREAM, a), HORIZONTAL_ALIGNMENT_CENTER)
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 74), "the Foundation" if state == "split" else "the one beneath the city", 28, Color("b8ff5a", a), HORIZONTAL_ALIGNMENT_CENTER)

func card(hud) -> void:
	var time := "%d:%02d" % [int(stats.time) / 60, int(stats.time) % 60]
	if state == "done": hud._card("Vão lets go", ["Time  " + time, "Times you brought it down  %d" % stats.falls, "", "This was a test. Your own game is just as you left it."], "R: fight again      B: back to the title")
	else: hud._card("You were knocked out", ["Time  " + time + "      Vão had %d%% left" % ceili(hp / life * 100.0), "", "A thread of light holds each hand. Cut both and it falls.", "Do not stay under a hand for long: it closes."], "R: try again      B: back to the title")
