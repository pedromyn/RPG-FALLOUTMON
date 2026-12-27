extends "res://action/giant.gd"
## What the fights with the giant aspects after Vao share. Each of them says in ABOUT-like answers who it is, and lists its attacks; everything else is here.
## An attack is a set of threats: places on the ground that are drawn first and hurt when their time is up. All of them are asked the same question, who stands in it, so the scripted player can read them too.
## Break its seals and it goes down, so that you can reach its head. Below half its life it opens, and then it is the core that comes down to you.

const HOLD := 8.5            # how long it lies there
const SINK := 2.4            # how high its head is above the ground then
const RED := Color("ff4a2a")

var me := {}                 # who(): see there
var attacks := {}            # moves(): name: {wind, act, tip, near, far, late, often}
var threats: Array = []      # {kind, p, r, hole, a, b, w, turn, half, safe, left, damage, push, look, tint, then}
var seals := {}              # name: [ring, spark]
var broken := 0
var low := 0.0               # 1 while it lies there
var home := Vector3.ZERO     # where it stands, from the middle
var speed_now := 0.0
var trail_on := false
var last_seen := Vector3.ZERO

# ---- each of them says these for itself ----
## body: its script in showcase/. scale: metres for each unit in the fight. home, life, name, by, aspect, of: what is written over it. tint: its light. seals: {name: how wide}. seal: what one is called, type, hp, word: what you read when it breaks,
## need: how many bring it down. head, core: [bone, offset] to reach. lean: how far it bows when it lies there. start: where you stand at first. cry: what the card says when you lose.
func who() -> Dictionary: return {}
func moves() -> Dictionary: return {}
## Where a seal is, on the ground.
func seal_at(_n: String) -> Vector3: return position
## Puts the threats of this attack on the ground.
func begin(_m: String) -> void: pass
## Sets the pose of its body for this step. t: seconds since the attack began, winding up included.
func pose(_t: float, _dt: float) -> void: pass
## Its way, while it walks.
func stroll(_dt: float) -> void: pass
func after(_m: String) -> void: pass

func _ready() -> void:
	me = who()
	attacks = moves()
	species = me.who
	life = me.life
	hp = life
	ghost = life
	half = me.get("half", 0.55)
	home = me.home
	body = load("res://showcase/%s.gd" % me.body).new()
	_ground()
	position = Field.AT + home
	facing = me.get("facing", 0.0)
	rotation.y = facing
	add_child(body)
	body.scale = Vector3.ONE * me.scale
	body.clock = 1.0
	for s in me.seals: _limb(s, me.seal, me.type, me.hp, me.seals[s])
	_limb("head", me.name, me.type, life, me.get("wide", 3.2))
	_limb("core", me.aspect, "", life, me.get("wide", 3.2))
	for s in me.seals: seals[s] = [_glow(TorusMesh.new(), me.tint, 1.3), _glow(SphereMesh.new(), me.tint, 1.5)]
	for s in seals:
		var ring: TorusMesh = seals[s][0].mesh
		ring.inner_radius = me.seals[s] + 0.1
		ring.outer_radius = me.seals[s] + 0.42
		ring.rings = 32
		ring.ring_segments = 8
		seals[s][1].mesh.radius = 0.6
		seals[s][1].mesh.height = 2.4
		seals[s][1].mesh.radial_segments = 4
		seals[s][1].mesh.rings = 2
	_ready_hero()
	game.hero.position = Field.AT + me.get("start", Vector3(0, 0, 14))
	game.partner.position = game.hero.position + Vector3(1.4, 0, 0.6)
	body.animate(0.0)
	_place()

func _glow(mesh: Mesh, tint: Color, power: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = Looks.shader("glow.gdshader", {"tint": tint, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.top_level = true
	add_child(m)
	return m

# ---- threats ----
func here() -> Vector3: return game.hero.position - Field.AT
## Where you will be in t seconds if you go on like this.
func ahead(t: float) -> Vector3: return ground(game.gifts.shadow.position if game.gifts.shadow else game.hero.position + game.hero.velocity * t)
func ground(p: Vector3) -> Vector3:
	var d := p - Field.AT
	d.y = 0
	return Field.AT + d.limit_length(reach())
func reach() -> float: return Arena.about(city).wide - 1.0 if city != "" else 40.0
func floor_(p: Vector3) -> Vector3: return Vector3(p.x, Field.AT.y, p.z)
func flat(p: Vector3) -> Vector3: return Vector3(p.x, 0, p.z)

func _threat(d: Dictionary) -> Dictionary:
	d.merge({"damage": 20.0, "push": 5.0, "look": me.look, "tint": RED, "then": Callable(), "all": d.left})
	d.p = floor_(d.p)
	var made := _draw(d)
	if made: marks.append(made)
	threats.append(d)
	return d

func _draw(d: Dictionary) -> Dictionary:
	match d.kind:
		"circle": return game.fx.warn(d.p, d.r, d.left, Vector3.ZERO, d.tint, d.get("hole", 0.0) / d.r)
		"lane": return game.fx.warn(d.p, d.w, d.left, d.along, d.tint)
		"fan": return _slice(d)
		"flood":
			for s in d.safe: marks.append(game.fx.warn(s[0], s[1], d.left, Vector3.ZERO, Color("6affc0")))
			return game.fx.warn(Field.AT, reach() + 1.0, d.left, Vector3.ZERO, d.tint)
	return {}

func circle(p: Vector3, r: float, left: float, damage: float, more := {}) -> Dictionary: return _threat({"kind": "circle", "p": p, "r": r, "left": left, "damage": damage}.merged(more, true))
func lane(p: Vector3, along: Vector3, w: float, left: float, damage: float, more := {}) -> Dictionary:
	along.y = 0
	return _threat({"kind": "lane", "p": p, "along": along, "w": w, "left": left, "damage": damage}.merged(more, true))
## Part of a ring round p: turn is its middle in the world, half how far it goes to each side, from r0 to r.
func fan(p: Vector3, turn: float, half_: float, r0: float, r: float, left: float, damage: float, more := {}) -> Dictionary: return _threat({"kind": "fan", "p": p, "turn": turn, "half": half_, "r0": r0, "r": r, "left": left, "damage": damage}.merged(more, true))
## Everywhere but in the places named: [[p, r], ...].
func flood(safe: Array, left: float, damage: float, more := {}) -> Dictionary: return _threat({"kind": "flood", "p": Field.AT, "safe": safe, "left": left, "damage": damage}.merged(more, true))
## A long lane through p.
func across(p: Vector3, way: Vector3, w: float, left: float, damage: float, more := {}) -> Dictionary: return lane(p - way * 45.0, way * 90.0, w, left, damage, more)

func inside(d: Dictionary, q: Vector3, pad := 0.0) -> bool:
	var v := flat(q - d.p)
	match d.kind:
		"circle": return v.length() < d.r + pad and v.length() > d.get("hole", 0.0) - pad
		"lane":
			var way: Vector3 = d.along.normalized()
			return absf(v.dot(way.cross(Vector3.UP))) < d.w + pad and v.dot(way) > -pad and v.dot(way) < d.along.length() + pad
		"fan": return v.length() > d.r0 - pad and v.length() < d.r + pad and absf(wrapf(atan2(v.x, v.z) - d.turn, -PI, PI)) < d.half + pad / maxf(v.length(), 1.0)
		"flood": return not d.safe.any(func(s): return flat(q - s[0]).length() < s[1] - pad)
	return false

func _threats(dt: float) -> void:
	for d in threats.duplicate():
		d.left -= dt
		if d.left > 0.0: continue
		threats.erase(d)
		_land(d)

func _land(d: Dictionary) -> void:
	var hit := false
	for q in _prey():
		if not inside(d, q.position, 0.25): continue
		var way: Vector3 = d.along.normalized() if d.kind == "lane" else flat(q.position - (position if d.kind == "flood" else d.p)).normalized()
		_hurt(q, d.damage, way * d.push)
		hit = hit or q == game.hero
		game.fx.star(q.position + Vector3(0, 1.0, 0), Color.WHITE, 1.4)
	if hit:
		game.freeze(0.09)
		game.punch = 1.0
	_show(d)
	if d.then.is_valid(): d.then.call()

## What a threat looks like when it comes true: a flash first, then its matter flies and settles.
func _show(d: Dictionary) -> void:
	var fx = game.fx
	var spots := []
	var size: float = d.get("r", d.get("w", 3.0))
	match d.kind:
		"circle":
			for k in (1 if size < 4.0 else 5): spots.append(d.p + (Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 4.0) * (size + d.get("hole", 0.0)) * 0.55 if k > 0 or d.has("hole") else Vector3.ZERO))
			fx.ring(d.p + Vector3(0, 0.2, 0), me.tint, size)
		"lane":
			var n := clampi(int(d.along.length() / 6.0), 2, 9)
			for k in n:
				var p: Vector3 = d.p + d.along * (k + 0.5) / n
				if flat(p - Field.AT).length() < reach() + 4.0: spots.append(p)
			for s in [-0.7, 0.0, 0.7]: fx.beam(d.p + d.along.normalized().rotated(Vector3.UP, PI * 0.5) * d.w * s + Vector3(0, 0.3, 0), d.p + d.along + d.along.normalized().rotated(Vector3.UP, PI * 0.5) * d.w * s + Vector3(0, 0.3, 0), me.tint, 0.5 if s != 0.0 else 1.1)
		"fan":
			for k in 7:
				var a: float = d.turn + lerpf(-d.half, d.half, k / 6.0) * 0.9
				spots.append(d.p + Vector3(sin(a), 0, cos(a)) * lerpf(d.r0, d.r, 0.4 + 0.3 * (k % 2)))
		"flood": for k in 14: spots.append(ground(Field.AT + Vector3.FORWARD.rotated(Vector3.UP, k * 2.4) * reach() * sqrt((k + 0.5) / 14.0)))
	var grand: float = clampf(size / 8.0, 0.3, 1.2)
	for p in spots: _matter(d.look, p, minf(size, 5.0) * (0.55 if spots.size() > 1 else 0.8), d)
	var close := clampf(1.4 - flat(d.p - game.hero.position).length() / 40.0, 0.25, 1.0) if d.kind != "lane" and d.kind != "flood" else 0.8
	game.shake(0.55 * grand * close)
	var noise: Array = {"stone": ["attack_stone", 0.45], "ice": ["attack_tide", 0.6], "gold": ["attack_volt", 0.7], "water": ["attack_tide", 0.45], "ink": ["attack_tide", 0.35], "light": ["tile_ignite", 0.9], "cloth": ["attack_neutral", 0.35], "mist": ["attack_neutral", 0.45], "rain": ["attack_tide", 0.5], "shade": ["attack_neutral", 0.5], "bolt": ["attack_volt", 0.8]}[d.look]
	_snd(noise[0], -4.0 - 6.0 * (1.0 - grand * close), noise[1] * randf_range(0.92, 1.1))

func _matter(look: String, p: Vector3, size: float, _d: Dictionary) -> void:
	var fx = game.fx
	match look:
		"stone":
			fx.puff(p, Color("d9cba6"), 0.4 + 0.10 * size, 5)
			fx.burst(p + Vector3(0, 0.4, 0), Color("b8aac0"), 8, 7.0, 0.16)
		"ice":
			fx.ice(p, size, 7, 1.3)
			fx.puff(p, Color("e6e2ff"), 0.5, 4)
		"gold":
			fx.burst(p + Vector3(0, 0.4, 0), Color("ffcf52"), 10, 8.0, 0.10)
			if size > 2.2: fx.beam(p, p + Vector3(0, 11, 0), Color("ffe9a8"), 0.16 * size)
		"water":
			fx.burst(p + Vector3(0, 0.4, 0), Color("8fe8e0"), 12, 7.0, 0.16)
			fx.puff(p, Color("d8fff4"), 0.5, 4)
		"ink":
			fx.burst(p + Vector3(0, 0.4, 0), Color("2c3a94"), 12, 7.0, 0.18)
			fx.puddle(p, 1.6, size * 0.8, Color("2c3a94"), Color(0.42, 0.42, 0.80))
		"light":
			fx.beam(p, p + Vector3(0, 18, 0), me.tint, 0.22 * size)
			fx.burst(p + Vector3(0, 0.3, 0), me.tint, 9, 6.0, 0.10)
		"cloth":
			fx.puff(p, Color("dcdce6"), 0.45 + 0.05 * size, 6)
		"shade":
			fx.puff(p, Color("4a2c84"), 0.4 + 0.05 * size, 5)
			fx.burst(p + Vector3(0, 0.4, 0), Color("f0ecc0"), 6, 7.0, 0.10)
		"bolt":
			fx.bolt(p)
			fx.burst(p + Vector3(0, 0.3, 0), me.tint, 9, 8.0, 0.09)

## A slice of a ring on the ground, that fills up like the other marks.
func _slice(d: Dictionary) -> Dictionary:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 33:
		var a := lerpf(-d.half, d.half, i / 32.0)
		for r in [d.r0, d.r]:
			st.set_uv(Vector2(0.5, 0.5) + Vector2(sin(a), cos(a)) * r / (2.0 * d.r))
			st.add_vertex(Vector3(sin(a), 0, cos(a)) * r)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var paint := ShaderMaterial.new()
	paint.shader = load("res://action/telegraph.gdshader")
	paint.set_shader_parameter("tint", d.tint)
	paint.render_priority = 2
	m.material_override = paint
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = d.p + Vector3(0, 0.09, 0)
	m.rotation.y = d.turn
	return game.fx._keep(m, d.left, func(_n, t): paint.set_shader_parameter("fill", t))

func _clear() -> void:
	super._clear()
	threats.clear()

func ripple(p: Vector3, start: float, end: float, damage := 16.0, wait := 0.5) -> void:
	var was := stats.falls as int
	game.later(wait, func(): if state in ["walk", "wind", "act"] and stats.falls == was: _wave(floor_(p), start, end, damage, me.tint))

## Something of its own that flies in a bow and comes down when the threat does.
func throw(from_: Vector3, p: Vector3, time: float, n: Node3D, high := 14.0) -> void:
	game.fx._keep(n, time, func(q, t):
		q.position = from_.lerp(floor_(p) + Vector3(0, 0.6, 0), t) + Vector3(0, 4.0 * high * t * (1.0 - t), 0)
		q.rotation = Vector3(t * 7.0, t * 5.0, 0))
func shard(size: float, tint: String, glow := false) -> Node3D:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = size * 0.5
	m.mesh.height = size * 1.8
	m.mesh.radial_segments = 5
	m.mesh.rings = 2
	m.material_override = Looks.shader("glow.gdshader", {"tint": Color(tint), "power": 1.2}) if glow else Looks.toon({"tint": Color(tint), "shade": Color(0.60, 0.52, 0.86), "gloss": 0.8}, false)
	return m

# ---- how it moves: slow back, fast through, slow home ----
## -1 gathered, 1 at the blow, which lands at `hit`; back to 0 `rest` seconds later.
func swing(t: float, hit: float, rest := 0.9, quick := 0.14) -> float:
	if t < hit - quick: return -smoothstep(0.0, 1.0, t / maxf(hit - quick, 0.01))
	if t < hit: return lerpf(-1.0, 1.0, pow((t - hit + quick) / quick, 3.0))
	return 1.0 - smoothstep(0.15, 1.0, (t - hit) / rest)
func hump(t: float, a: float, b: float, c: float, d: float) -> float: return smoothstep(a, b, t) * (1.0 - smoothstep(c, d, t))
func near_to(now: float, want: float, rate: float, dt: float) -> float: return lerpf(now, want, 1.0 - exp(-rate * dt))
## The light that a limb leaves behind: call it every step of a blow.
var streaks := {}
func trail(bone: String, a: Vector3, b: Vector3) -> void:
	if not streaks.has(bone): streaks[bone] = RefCounted.new()      # each limb draws its own
	game.fx.swing(body.place(bone, a), body.place(bone, b), me.tint, streaks[bone])

# ---- what you do to it ----
func struck(l, damage: float) -> void:
	if not l.part in seals: return _lose(damage * 1.35)
	l.hp -= damage
	_lose(damage * 0.35)
	if l.hp <= 0.0 and state in ["walk", "wind", "act"]: _snap(l)

func _snap(l) -> void:
	l.on = false
	l.hp = 0.0
	broken += 1
	var p: Vector3 = l.position + Vector3(0, 1.8, 0)
	game.fx.ring(p, me.tint, 5.0)
	game.fx.burst(p, me.tint, 34, 9.0, 0.2)
	game.fx.star(p, Color.WHITE, 3.2)
	game.freeze(0.16)
	game.shake(0.8)
	game.flash = 1.0
	_snd("attack_scrap", 0.0, 0.5)
	_snd("hit_super", 0.0, 0.7)
	game.aura.gain(1000)
	game.fx.number(l.position + Vector3(0, 4.4, 0), me.word, me.tint, 1.5)
	if game.locked == l: game.locked = null
	if broken < me.need: return
	stats.falls += 1
	_clear()
	roar("hurt")
	_enter("fall")

func _mend(_all := false) -> void:
	broken = 0
	for s in seals: limbs[s].hp = me.hp * (1.15 if second else 1.0)

func _end() -> void:
	for w in waves: w.node.queue_free()
	waves.clear()
	super._end()

func _split() -> void:
	second = true
	_clear()
	for w in waves: w.node.queue_free()
	waves.clear()
	game.locked = null
	game.hero.safe = COME + 0.5
	_snd("end_defeat", 0.0, 0.5)
	roar("call")
	_enter("split")

## Whoever lives in this place comes, and is against everyone.
func _call_guests() -> void:
	var live: Array = Arena.town(city).wild if city != "" else ["trilobo", "medulustre"]
	for k in 2:
		game._wild(live[k % live.size()], 6 if city == "" else maxi(6, Arena.town(city).level - 5), [Field.AT + Vector3([-0.8, 0.8][k], 0, 0.6) * (reach() - 2.0)], 0.0)
		var w = game.wilds[-1]
		guests.append(w)
		w.leash = 400.0
		w.called = true
		w.wake()

# ---- the loop ----
func tick(dt: float) -> void:
	timer += dt
	clock += dt
	var on: bool = state in ["walk", "wind", "act"]
	if (on or state in ["fall", "down", "rise"]) and not game.over: stats.time += dt
	ghost = maxf(ghost - life * 0.12 * dt, hp)
	_threats(dt)
	var t: float = timer + (attacks[move].wind if state == "act" else 0.0) if state in ["wind", "act"] else 0.0
	match state:
		"come":
			if timer > 2.6 and timer - dt <= 2.6: roar("call")
			if timer > 2.6 and timer < 4.0: game.shake(0.25)
			body.rage = hump(timer, 2.3, 2.7, 3.8, 4.6)
			if timer > COME: _enter("walk")
		"walk":
			cooldown -= dt
			if cooldown <= 0.0 and not game.over: _choose_one()
		"wind": if timer >= attacks[move].wind: _enter("act")
		"act": if timer >= attacks[move].act: _done()
		"fall":
			low = pow(minf(timer / 0.9, 1.0), 2.4)
			if timer > 0.95:
				_thud(limbs[_target()].position, 8.0)
				game.freeze(0.06)
				_enter("down")
		"down":
			low = 1.0
			var h = limbs[_target()]
			h.on = timer > 0.15 and timer < HOLD
			if timer >= HOLD or not second and hp <= life * half:
				h.on = false
				if game.locked == h: game.locked = null
				if not second and hp <= life * half: _split()
				else:
					_enter("rise")
					circle(h.position, 11.0, 1.5, 14.0, {"tint": Color("ff9a2a"), "look": "stone"})
		"rise":
			low = 1.0 - smoothstep(0.4, 1.7, timer)
			if timer > 1.8:
				_mend()
				cooldown = 0.7
				_enter("walk")
		"split":
			low = 1.0 - smoothstep(0.5, 2.2, timer)
			body.open = smoothstep(1.4, 3.8, timer)
			body.rage = hump(timer, 1.6, 2.4, 4.0, 5.0)
			if fmod(timer, 0.2) < dt: game.shake(0.45)
			if timer > COME:
				_mend(true)
				_call_guests()
				if game.hero.flasks < game.hero.most: game.hero.flasks = mini(game.hero.flasks + 2, game.hero.most)
				cooldown = 1.0
				_enter("walk")
		"end":
			low = pow(minf(timer / 1.6, 1.0), 2.0)
			if timer > 1.6 and timer - dt <= 1.6: _thud(limbs.core.position, 9.0)
			if timer > 4.2 and state == "end" and not game.over: _won()
		"done": low = 1.0
	if on:
		low = 0.0
		stroll(dt)
	body.asleep = state == "done"
	pose(t, dt)
	_waves(dt)
	body.flash(maxf(0.0, limbs.values().map(func(x): return x.white).max() * 0.35))
	rotation.y = facing
	_lie(dt)
	_place()

## It goes down until its head is within reach.
func _lie(dt: float) -> void:
	lay(body, me, _target(), low, dt)

static func lay(b: Node3D, me_: Dictionary, part: String, much: float, dt := 0.0) -> void:
	b.rotation.x = me_.lean * much
	b.position = Vector3.ZERO
	b.animate(dt)
	if much > 0.0: b.position.y = (SINK - b.place(me_[part][0], me_[part][1]).y + b.get_parent().global_position.y) * much

func _done() -> void:
	after(move)
	cooldown = randf_range(0.8, 1.5) * (0.75 if second else 1.0)
	_enter("walk")

func _choose_one() -> void:
	var far := flat(game.hero.position - position).length()
	var could := []
	for m in attacks:
		var a: Dictionary = attacks[m]
		if a.get("late", false) and not second or far < a.get("near", 0.0) or far > a.get("far", 999.0): continue
		for k in a.get("often", 1) + (1 if a.get("late", false) else 0): could.append(m)
	if could.size() > 1 and could.any(func(m): return m != before): could = could.filter(func(m): return m != before)
	if could.is_empty(): could = attacks.keys().filter(func(m): return not attacks[m].get("late", false))
	move = could.pick_random()
	before = move
	count = 0
	from = position
	last_seen = game.hero.position
	_enter("wind")
	_snd("round", -3.0, randf_range(0.4, 0.55))
	begin(move)

func _place() -> void:
	for s in seals:
		var l = limbs[s]
		var p := seal_at(s)
		l.position = floor_(p)
		p.y -= Field.AT.y
		l.on = l.hp > 0.0 and p.y < 3.0 and state in ["walk", "wind", "act"]
		var seen: bool = l.hp > 0.0 and not state in ["down", "end", "done", "split", "come", "fall"]
		for m in seals[s]:
			m.visible = seen
			m.material_override.set_shader_parameter("tint", Color.WHITE if l.white > 0.3 else Color("ff7a3a").lerp(me.tint, clampf(l.hp / me.hp, 0.0, 1.0)))
		seals[s][0].global_position = Field.AT * Vector3.UP + Vector3(p.x, maxf(p.y, 0.0) + 0.9 + 0.15 * sin(clock * 3.0), p.z)
		seals[s][1].global_position = Field.AT * Vector3.UP + Vector3(p.x, maxf(p.y, 0.0) + 6.0 + 0.4 * sin(clock * 2.4), p.z)
		seals[s][1].global_rotation = Vector3(0, clock * 2.0, 0)
	for n in ["head", "core"]:
		var q: Vector3 = body.place(me[n][0], me[n][1])
		limbs[n].position = floor_(q)
		limbs[n].hp = hp

# ---- what you see ----
## Its size from the ground to the head, for the camera.
func tall() -> float: return me.get("tall", 40.0)
func film(cam: Camera3D, jolt: Vector3) -> void:
	var h := tall()
	var far := reach() * 0.9
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var on := flat(position - Field.AT)          # it is seen from across its ground, wherever it stands
	var turned := Basis.IDENTITY if on.length() < 4.0 else Basis(Vector3.UP, atan2(-on.x, -on.z))
	match state:
		"come":
			var k := smoothstep(0.4, 4.4, timer)
			a = Vector3(lerpf(far * 0.45, far * 0.3, k), lerpf(1.2, 3.0, k), lerpf(far * 0.5, far * 0.85, k))
			b = on + Vector3(0, lerpf(h * 0.12, h * 0.55, k), 0) + turned.z * 6.0
		"split":
			var k := smoothstep(0.0, 4.6, timer)
			a = Vector3(lerpf(-far * 0.5, -far * 0.25, k), lerpf(4.0, 8.0, k), lerpf(far * 0.6, far * 0.88, k))
			b = on + Vector3(0, lerpf(h * 0.3, h * 0.6, k), 0) + turned.z * 4.0
		_:
			a = Vector3(-far * 0.55, 5.0, far * 0.7)
			b = limbs.core.position - Field.AT + Vector3(0, 6.0, 0) - turned.z * 4.0
	a = turned * a
	cam.position = Field.AT + a
	cam.look_at(Field.AT + b + jolt)
	cam.fov = 70.0
	_clear_view(cam)

## Parts that the camera does not go behind: [place, how thick].
func pillars() -> Array: return []
func space(at: Vector3, back: Vector3, far: float, dt: float) -> float:
	var want := far
	var way := Vector2(back.x, back.z)
	for c in pillars():
		var to := Vector2(c[0].x - at.x, c[0].z - at.z)
		var along := to.dot(way.normalized())
		var off := absf(to.cross(way.normalized()))
		if along > 0.0 and off < c[1]: want = minf(want, maxf((along - sqrt(c[1] * c[1] - off * off)) / maxf(way.length(), 0.3), 1.3))
	near = want if want < near else move_toward(near, want, dt * 5.0)
	return minf(near, far)
func room() -> float: return 4.2

func tip() -> String:
	if game.over: return ""
	if state == "down": return "Its core is within reach. Hit it with everything!" if second else "It's down! Run to its head and strike."
	if waves.size() > 0: return "Roll through the ring as it reaches you."
	if state in ["wind", "act"]: return attacks[move].tip
	return me.hint if stats.falls == 0 else ""

func bars(hud) -> void:
	var c: float = hud.size.x * 0.5
	hud.say(Vector2(c, 42), me.open if second else me.full, 26, hud.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	hud.bar(Rect2(c - 330, 54, 660, 18), hp / life, me.tint if state == "down" else Color("8a4cc8"), ghost / life)
	hud.draw_rect(Rect2(c - 330 + 660 * half - 1.5, 54, 3, 18), hud.INK)

func title(hud) -> void:
	var a := clampf(minf(timer - 1.4, COME - timer) * 2.0, 0.0, 1.0)
	if state in ["end", "done"] or a <= 0.0: return
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 118), me.aspect if state == "split" else me.name, 64, Color(hud.CREAM, a), HORIZONTAL_ALIGNMENT_CENTER)
	hud.say(Vector2(hud.size.x * 0.5, hud.size.y - 74), me.of if state == "split" else me.by, 28, Color(me.tint, a), HORIZONTAL_ALIGNMENT_CENTER)

func card(hud) -> void:
	var time := "%d:%02d" % [int(stats.time) / 60, int(stats.time) % 60]
	if state == "done": hud._card(me.end, ["Time  " + time, "Times you brought it down  %d" % stats.falls, "", "This was a test. Your own game is just as you left it."], "R: fight again      B: back to the title")
	else: hud._card("You were knocked out", ["Time  " + time, "It had %d%% left" % ceili(hp / life * 100.0), "", me.hint], "R: try again      B: back to the title")
