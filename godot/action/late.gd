extends RefCounted
## What the seven swords of Acts 3 and 4 do beyond cutting. Their swings are in styles.gd, which hands over to this for the weapons in GLOW.

const Dex := preload("res://action/dex.gd")
const Looks := preload("res://showcase/looks.gd")
## The light behind each blade.
const GLOW := {"mend": Color("ffd45a"), "verdict": Color("ff4a5e"), "beast": Color("ff5a4a"), "palms": Color("ffe08a"), "twist": Color("ff8a5a"), "night": Color("8f8cff"), "crown": Color("fff3c4")}
const SEAMS := 6             # the most seams on one enemy
const SEWN := 9.0            # how long they hold
const TIED := 6.0            # how long the red thread holds
const SHARE := 0.5           # how much of a blow the others on the thread feel
const FED := 6               # the hungriest the beast gets
const HUNGER := 3.5          # after so long without a bite it calms down
const DROPS := 4             # the most drops of light that lie about
const DRY := 14.0            # how long one lies there

var arms
var seams := {}              # enemy: [how many, seconds left]
var judged := {}             # enemy: 1 the white blade has struck it, 2 the black one, 3 both
var tied: Array = []         # those on the thread
var thread := 0.0            # seconds it still holds
var passing := false         # a blow is on its way along the thread
var fed := 0
var calm := 0.0
var drops: Array = []        # [node, seconds left, whether it flies to you]
var pools: Array = []        # ink on the ground: [place, size, seconds left, time until it bites]

func _hero(): return arms.game.hero
func has() -> bool: return GLOW.has(_hero().weapon)

## The ribbon shows its red side and its green side in turn.
func edge() -> String:
	if _hero().weapon != "twist": return ""
	return "Bloom" if _hero().state == "swing" and _hero().combo == 1 else "Ember"

func tint() -> Color:
	if _hero().weapon == "twist": return Dex.TINT[edge()]
	if _hero().weapon == "verdict" and _hero().state == "swing" and not arms.heavy() and _hero().combo < 2: return [Color("fffaf0"), Color("6a5aa0")][_hero().combo]
	return GLOW[_hero().weapon]

func begin() -> void:
	var h = _hero()
	if h.combo == 0 or arms.heavy(): judged.clear()
	if h.weapon == "beast":                                    # the hungrier, the harder
		h.swing = h.swing.duplicate()
		h.swing.damage *= 1.0 + 0.06 * fed
	if h.weapon == "twist" and arms.heavy(): arms.aim = _ahead(9.0)

## The nearest of them that fights you or stands before you.
func _ahead(far: float):
	var h = _hero()
	var w = arms.game.moves._nearest(far)
	if w == null: return null
	if w != arms.game.locked and not w.fighting() and absf(h.forward().angle_to(_flat(w.position - h.position))) > 0.9: return null
	h.facing = atan2(w.position.x - h.position.x, w.position.z - h.position.z)
	return w

## The moment a swing lands. Returns true if there is nothing left to cut.
func work(first: bool) -> bool:
	match _hero().weapon:
		"mend": if first and arms.heavy(): _tear()
		"verdict":
			if first and arms.heavy(): _tie()
			return arms.heavy()
		"beast": if first and arms.heavy(): _bite()
		"palms":
			if first and arms.heavy(): _give()
			return arms.heavy()
		"twist":
			if first and arms.heavy(): _turn_over()
			return arms.heavy()
		"night":
			if first and arms.heavy(): _nightfall()
			elif first and arms.third(): _spill()
			return arms.heavy()
		"crown":
			if first and arms.heavy(): _crown()
			elif first: _pieces()
			return arms.heavy()
	return false

func landed(w, damage: float) -> void:
	var h = _hero()
	match h.weapon:
		"mend": if not arms.heavy(): _sew(w)
		"verdict": _judge(w, damage)
		"beast":
			calm = HUNGER
			if arms.heavy():
				h.heal(3.0 + 1.0 * fed)
				fed = 0
			else:
				if fed >= FED: h.hp = minf(h.hp + 0.5, 100.0)
				fed = mini(fed + 1, FED)
		"palms": if arms.third() and h.struck.size() == 1: _drop(w.position)
		"twist": if arms.third(): _other_side(w)

func tick(dt: float) -> void:
	var h = _hero()
	var g = arms.game
	calm -= dt
	if calm <= 0.0: fed = 0
	_hold_seams(dt)
	_hold_thread(dt)
	_hold_drops(dt)
	_hold_pools(dt)
	if not has(): return
	if h.weapon == "beast" and fed >= FED and fmod(g.clock, 0.12) < dt: g.fx.burst(h.body.blade(randf_range(0.2, 1.0)), Color("ff3b4e"), 1, 1.0, 0.06)
	if h.state in ["swing", "charge"] and fmod(g.clock, 0.10) < dt: g.fx.burst(h.body.blade(randf_range(0.3, 1.0)), tint(), 1, 0.8, 0.04 + 0.03 * h.charge * float(h.state == "charge"))

static func _flat(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)
func _ground(p: Vector3) -> Vector3: return arms.game.world.settle(p, 0.3)[0]
static func _here(w) -> bool: return is_instance_valid(w) and w.alive()
func _heart(w) -> Vector3: return w.position + Vector3(0, w.middle(), 0)

# ---- the mended sword (Kyoto) -------------------------------------------

## Each cut leaves a golden seam.
func _sew(w) -> void:
	if not _here(w): return
	seams[w] = [mini(seams.get(w, [0])[0] + 1, SEAMS), SEWN]
	arms.styles._slash(w, seams[w][0], Color("ffd45a"))

## They all tear open at once, wherever those who carry them are.
func _tear() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var many := 0
	for w in seams.keys():
		if not _here(w) or w.position.distance_to(h.position) > 14.0: continue
		var n: int = seams[w][0]
		many += n
		seams.erase(w)
		for k in n: g.later(0.05 * k, func(): if _here(w): arms.styles._slash(w, k, Color("ffd45a")))
		g.later(0.05 * n, func():
			if not _here(w): return
			g.fx.burst(_heart(w), Color("ffe49a"), 6 + 2 * n, 5.0, 0.07)
			arms._hit(w, (6.0 + 3.0 * hard) * n, 1.0, 0.15 * n, h.position, n >= SEAMS))
	if many == 0: return
	h.heal(minf(1.0 * many, 10.0))
	g.sound("hit_super", -5.0, 1.4)
	g.shake(0.2)

func _hold_seams(dt: float) -> void:
	for w in seams.keys():
		if not _here(w):
			seams.erase(w)
			continue
		seams[w][1] -= dt
		if seams[w][1] <= 0.0: seams.erase(w)
		elif fmod(seams[w][1], 0.5) < dt: arms.game.fx.burst(_heart(w), Color("ffd45a"), seams[w][0], 1.2, 0.045)

# ---- two verdicts (Berlin) ----------------------------------------------

func _judge(w, damage: float) -> void:
	var g = arms.game
	if not arms.heavy():
		if not arms.third(): judged[w] = judged.get(w, 0) | (1 << _hero().combo)
		elif judged.get(w, 0) == 3 and _here(w):              # white and black agree
			g.fx.number(w.position + Vector3(0, 2.3, 0), "Guilty!", Color("ff4a5e"), 1.0)
			g.sound("hit_super", -6.0, 0.8)
			arms.styles._slash(w, 0, Color("fffaf0"))
			arms.styles._slash(w, 1, Color("6a5aa0"))
			arms._hit(w, 16.0, 1.0, 0.8, _hero().position, true)
	if passing or not w in tied: return
	passing = true
	for o in tied: if o != w and _here(o):
		g.fx.beam(_heart(w), _heart(o), Color("ff2f45"), 0.10)
		o.hurt(damage * SHARE, Vector3.ZERO, {"type": "", "stagger": 0.0})
	passing = false

## The red thread ties them together.
func _tie() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var all: Array = arms._near(h.position, 9.0).filter(func(w): return w.fighting() or w == g.locked or _flat(w.position - h.position).length() < 3.0)
	all.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	tied = all.slice(0, 3 + int(2.0 * hard))
	thread = TIED if tied.size() > 1 else 0.0
	g.fx.ring(h.position + Vector3(0, 0.9, 0), Color("ff2f45"), 2.4)
	g.sound("tile_volt", -7.0, 0.6)
	var from: Vector3 = h.body.blade(0.6)
	for w in tied:
		g.fx.beam(from, _heart(w), Color("ff2f45"), 0.12)
		arms._hit(w, 12.0 + 12.0 * hard, -2.0, 0.5 + 0.5 * hard, h.position, hard > 0.75)

func _hold_thread(dt: float) -> void:
	if tied.is_empty(): return
	thread -= dt
	tied = tied.filter(func(w): return _here(w))
	if thread <= 0.0 or tied.size() < 2:
		tied = []
		return
	if fmod(thread, 0.22) < dt: for k in tied.size() - 1: arms.game.fx.beam(_heart(tied[k]), _heart(tied[k + 1]), Color("ff2f45"), 0.05)

# ---- the beast (Severity) -----------------------------------------------

## Its jaws close. What they do to you and to them is in landed().
func _bite() -> void:
	var h = _hero()
	var g = arms.game
	var side: Vector3 = h.forward().cross(Vector3.UP)
	var c: Vector3 = h.position + h.forward() * 1.7 + Vector3(0, 1.0, 0)
	for k in 5:
		var o: Vector3 = side * (k - 2) * 0.38
		for up in [1.0, -1.0]: g.fx.beam(c + o + Vector3(0, 0.95 * up, 0), c + o * 0.8 + Vector3(0, 0.1 * up, 0), Color("fff0d8") if k % 2 else Color("ff3b4e"), 0.18)
	g.sound("attack_scrap", -2.0, 0.6)
	g.shake(0.2 + 0.03 * fed)

# ---- hands that give (Mercy) --------------------------------------------

## A drop of light falls where you struck. Walk into it and it is yours.
func _drop(p: Vector3) -> void:
	if drops.size() >= DROPS: drops.pop_front()[0].queue_free()
	var way := _flat(_hero().position - p)
	var n := MeshInstance3D.new()
	n.mesh = SphereMesh.new()
	n.mesh.radius = 0.16
	n.mesh.height = 0.40
	n.mesh.radial_segments = 14
	n.mesh.rings = 7
	n.material_override = Looks.shader("glow.gdshader", {"tint": Color("ffe08a"), "power": 1.4})
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position = _ground(p + way.normalized().rotated(Vector3.UP, 0.9) * 1.5) + Vector3(0, 0.45, 0)
	arms.game.add_child(n)
	drops.append([n, DRY, false])
	arms.game.fx.burst(n.position, Color("ffe08a"), 6, 1.6, 0.05)

func _hold_drops(dt: float) -> void:
	var h = _hero()
	var g = arms.game
	for d in drops.duplicate():
		d[1] -= dt
		var to: Vector3 = h.position + Vector3(0, 0.9, 0) - d[0].position
		if d[2]: d[0].position += to.limit_length(16.0 * dt)
		d[0].scale = Vector3.ONE * (1.0 + 0.12 * sin(g.clock * 5.0)) * clampf(d[1], 0.05, 1.0)
		var got: bool = to.length() < 1.2 and h.state != "down"
		if not got and d[1] > 0.0: continue
		if got:
			h.heal(4.0)
			h.stamina = minf(h.stamina + 15.0, 100.0)
		d[0].queue_free()
		drops.erase(d)

## The hands open: light pushes everyone off, and the drops come to you.
func _give() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var size := 2.8 + 1.2 * hard
	h.safe = maxf(h.safe, 0.4)
	for d in drops: d[2] = true
	for k in 2: g.fx.ring(h.position + Vector3(0, 0.2 + 0.8 * k, 0), Color("ffe08a"), size * (1.0 - 0.25 * k))
	g.fx.burst(h.position + Vector3(0, 1.0, 0), Color("fff0b8"), 18, 6.0, 0.08)
	g.sound("heal", -4.0, 0.8)
	g.shake(0.14)
	for w in arms._near(h.position, size): arms._hit(w, 22.0 + 18.0 * hard, 7.0, 0.5 + 0.5 * hard, h.position, hard > 0.75)

# ---- the ribbon (Hong Kong) ---------------------------------------------

## A blow with a type of its own.
func _as(w, base: float, type: String, stagger: float, breaks := false) -> void:
	if not _here(w): return
	arms.game.fx.burst(_heart(w), Dex.TINT[type], 7, 3.4, 0.06)
	w.hurt(arms._power(w, base), Vector3.ZERO, {"type": type, "stagger": stagger, "breaks": breaks, "crit": _hero().edge > 0.0})

## The third cut strikes with both sides.
func _other_side(w) -> void: arms.game.later(0.09, func(): _as(w, 9.0, "Bloom", 0.0))

## Whether this one can be carried off: not a giant, a guardian or a leader, and nobody in the middle of a leap.
func _light(w) -> bool: return w.get("giant") == null and w.get("boss") == null and w.get("temper") != null and w.get("lv") > 0 and w.state != "act" and w.radius < 1.2

## Inside out: you stand where it stood, and it stands where you did.
func _turn_over() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var a: Vector3 = h.position
	var w = arms.aim
	g.sound("hover", -2.0, 0.7)
	if not _here(w):
		g.fx.beam(a + Vector3(0, 1, 0), a + h.forward() * 4.0 + Vector3(0, 1, 0), Color("ff6a4a"), 0.2)
		return
	var b: Vector3 = w.position
	var up := Vector3(0, 0.25, 0)
	g.fx.beam(a + Vector3(0, 1, 0) + up, b + Vector3(0, 1, 0) + up, Dex.TINT.Ember, 0.18)
	g.fx.beam(a + Vector3(0, 1, 0) - up, b + Vector3(0, 1, 0) - up, Dex.TINT.Bloom, 0.18)
	if _light(w) and g.world.clear(a + Vector3(0, 1, 0), b + Vector3(0, 1, 0)) >= 1.0:
		h.safe = maxf(h.safe, 0.5)
		h.position = g.world.settle(b, 0.32)[0]
		h.velocity = Vector3.ZERO
		w._clear_marks()
		w.position = g.world.settle(a, w.radius)[0]
		w.velocity = Vector3.ZERO
		h.facing = atan2(a.x - b.x, a.z - b.z)
	_as(w, 14.0 + 13.0 * hard, "Ember", 0.8 + 0.6 * hard, hard > 0.75)
	g.later(0.12, func(): _as(w, 14.0 + 13.0 * hard, "Bloom", 0.0, hard > 0.75))
	for o in arms._near(h.position, 2.4): if o != w: arms._hit(o, 14.0 + 12.0 * hard, 4.0, 0.5, h.position)      # who stood beside it did not expect you
	for p in [a, b]: g.fx.ring(p + Vector3(0, 0.2, 0), Color("ffd9b0"), 1.6)
	g.freeze(0.05)

# ---- the night (Cairo) --------------------------------------------------

## A dark puddle. The wider, the thicker it is drawn, so it lies lower: the warnings of enemies must show on it.
func _ink(p: Vector3, life: float, size: float) -> void: arms.game.fx.puddle(p - Vector3(0, 0.01 + 0.025 * size, 0), life, size, Color("2b2a6a"), Color(0.46, 0.42, 0.78))

## Ink stays on the ground and stings whoever stands in it.
func _spill() -> void:
	var h = _hero()
	var p := _ground(h.position + h.forward() * 1.9)
	if pools.size() >= 3: pools.pop_front()
	pools.append([p, 1.5, 3.6, 0.5])
	_ink(p, 3.6, 1.5)
	arms.game.fx.burst(p + Vector3(0, 0.3, 0), Color("6a66d8"), 8, 3.0, 0.07)

func _hold_pools(dt: float) -> void:
	for o in pools.duplicate():
		o[2] -= dt
		o[3] -= dt
		if o[3] <= 0.0:
			o[3] = 0.6
			for w in arms._near(o[0], o[1] - 0.2): w.hurt(arms._power(w, 3.5), Vector3.ZERO, {"type": "", "stagger": 0.0})
		if o[2] <= 0.0: pools.erase(o)

## Night falls ahead of you, and its stars come down on them.
func _nightfall() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var w = _ahead(9.0)
	var c: Vector3 = w.position if w else _ground(h.position + h.forward() * 4.0)
	var size := 2.6 + 1.0 * hard
	_ink(c, 1.5, size)
	g.fx.ring(c + Vector3(0, 0.2, 0), Color("8f8cff"), size)
	g.sound("hover", -3.0, 0.5)
	for k in 5 + int(2.0 * hard): g.later(0.22 + 0.12 * k, func():
		var under: Array = arms._near(c, size)
		var p: Vector3 = under[k % under.size()].position if under else _ground(c + Vector3(size * 0.6, 0, 0).rotated(Vector3.UP, k * 2.4))
		g.fx.beam(p + Vector3(1.2, 6.0, 0.6), p + Vector3(0, 0.3, 0), Color("ffe48a"), 0.16)
		g.fx.star(p + Vector3(0, 0.7, 0), Color("ffe48a"), 1.0)
		g.fx.burst(p + Vector3(0, 0.4, 0), Color("ffe48a"), 7, 3.6, 0.06)
		g.sound("tile_volt", -11.0, 1.3 + 0.08 * k)
		for o in arms._near(p, 0.7): arms._hit(o, 7.0 + 3.0 * hard, 0.3, 0.5 if k == 0 else 0.0, p, hard > 0.75))

# ---- the broken crown (the impossible city) -----------------------------

## Pieces of the blade fly on, one with each cut and three with the last.
func _pieces() -> void:
	var from: Vector3 = arms._muzzle()
	var way: Vector3 = _hero().forward()
	var w = _ahead(10.0)
	if w: way = (_heart(w) - from).normalized()
	var many := 3 if arms.third() else 1
	for k in many: arms._ball(from, way.rotated(Vector3.UP, (k - (many - 1) * 0.5) * 0.16), 5.0, 0.13, 22.0, 0.45)
	arms.game.sound("hit_resist", -11.0, 1.7)

## All ten rise over you like a crown, and come down one after the other.
func _crown() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	g.fx.ring(h.position + Vector3(0, 2.5, 0), GLOW.crown, 1.3)
	g.sound("confirm", -5.0, 0.6)
	for k in 10: g.later(0.06 * k, func():
		var from: Vector3 = h.position + Vector3(0, 2.4, 0) + Vector3(0.9, 0, 0).rotated(Vector3.UP, k * TAU / 10.0)
		var all: Array = arms._near(h.position, 11.0).filter(func(w): return w.fighting() or w == g.locked)
		var way: Vector3 = (h.forward() + Vector3(0, -0.22, 0)).normalized().rotated(Vector3.UP, (k - 4.5) * 0.06)
		if all:
			all.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
			way = (_heart(all[k % mini(all.size(), 3)]) - from).normalized()
		g.fx.star(from, GLOW.crown, 0.5)
		if h.weapon == "crown": arms._ball(from, way, 5.0 + 3.0 * hard, 0.16, 24.0, 0.6, 0.5 if k == 0 else 0.0)
		g.sound("hit_resist", -12.0, 1.2 + 0.06 * k))
