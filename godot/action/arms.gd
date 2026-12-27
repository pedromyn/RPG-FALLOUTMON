extends RefCounted
## What the axes and the magic weapons do beyond a plain swing. hero.gd asks at each swing; the plain numbers are in Dex.WEAPONS.
## Magic costs stamina for each spell. Without enough of it, a magic weapon still strikes as a weak stick.

const WAY_OUT := 0.42        # seconds the thrown fan flies before it turns
const FAR := 13.0            # how far spells find a target
const THAW := 7.0            # seconds before the same enemy can freeze again

var game
var weak := false            # this swing found no stamina for its spell
var cast := false            # this swing has done its part
var aim = null               # whom the spell is for
var fan := {}                # the thrown fan: node, way, time, struck, damage
var cold := {}               # enemy: seconds until it can freeze again

func about() -> Dictionary: return game.hero.tool()
func magic() -> bool: return about().has("cost")
func away() -> bool: return not fan.is_empty()
func third() -> bool: return game.hero.swing.has("last")
func heavy() -> bool: return game.hero.swing.has("heavy")

## The Act 2 weapons and the late swords have swings of their own, see styles.gd.
const Styles := preload("res://action/styles.gd")
var styles := Styles.new()
func own() -> bool: return styles.ALL.has(game.hero.weapon)
func swings() -> Array: return styles.ALL[game.hero.weapon].swings if own() else game.hero.SWINGS
func hard_swing() -> Dictionary: return styles.ALL[game.hero.weapon].heavy if own() else game.hero.HEAVY
func edge() -> String: return styles.late.edge() if own() and styles.late.has() else about().get("type", "") if own() else ""
func pressed() -> void: if own(): styles.pressed()
func spent() -> bool: return own() and styles.spent()
func passes() -> bool: return own() and game.hero.state == "swing" and game.hero.swing.has("passes")
func landed(w, damage: float) -> void: if own(): styles.landed(w, damage)
func blocks(damage: float, push: Vector3) -> bool: return own() and styles.blocks(damage, push)
func pose(dt: float) -> void: styles.pose(dt)

## A swing starts.
func begin() -> void:
	cast = false
	aim = null
	weak = false
	game.aura.owed = false
	styles.arms = self
	if own(): return styles.begin()
	weak = magic() and not heavy() and game.hero.stamina < about().cost      # a heavy one has paid already
	if not magic() or weak: return
	if not heavy():
		game.hero.stamina -= about().cost
		game.hero.rest = maxf(game.hero.rest, 0.5)
	var w = game.moves._nearest(FAR)
	if w == null: return
	var d: Vector3 = w.position - game.hero.position
	if w != game.locked and not w.fighting() and absf(game.hero.forward().angle_to(Vector3(d.x, 0, d.z))) > 0.9: return
	aim = w
	game.hero.facing = atan2(d.x, d.z)

## The moment a swing lands, called until it is over. Returns true if there is nothing left to cut.
func work() -> bool:
	var first := not cast
	cast = true
	if own(): return styles.work(first)
	if magic() and not weak:
		if first:
			game.aura.owed = third()
			match game.hero.weapon:
				"lantern": _pillar() if heavy() else _flame()
				"vane": _storm() if heavy() else _spark()
				"globe": _frost() if heavy() else _shards()
		return true
	if game.hero.weapon == "fan" and heavy():
		if first: _throw()
		return true
	if game.hero.weapon == "anchor" and heavy() and first: _split()
	return false

## Whether this swing strikes all around.
func whirls() -> bool: return game.hero.weapon == "anchor" and third() or game.hero.swing.has("whirl")
## How far the body has turned in it.
func turn() -> float:
	var h = game.hero
	if own() and h.weapon == "bow": return styles.stance()
	if h.state != "swing" or not whirls(): return 0.0
	return TAU * smoothstep(h.swing.from + 0.08, h.swing.stop, h.timer)
## Spells are cast standing.
func lunge() -> float: return 0.12 if magic() and not weak or game.hero.weapon == "fan" and heavy() else 1.0
func trail(plain: Color) -> Color: return styles.late.tint() if own() and styles.late.has() else Dex.TINT[edge()] if edge() != "" else Dex.TINT[about().type] if magic() and not weak else plain

const Dex := preload("res://action/dex.gd")
const Shot := preload("res://action/shot.gd")

func _power(w, base: float) -> float:
	return base * about().damage * game.hero.might(w) * (1.25 if heavy() and game.hero.charm else 1.0)

func _hit(w, base: float, push: float, stagger: float, from: Vector3, breaks := false) -> void:
	if not is_instance_valid(w) or not w.alive(): return
	var d: Vector3 = w.position - from
	d.y = 0
	w.hurt(_power(w, base), d.normalized() * push, {"type": edge() if own() else about().get("type", ""), "stagger": stagger, "breaks": breaks, "crit": game.hero.edge > 0.0})
	game.aura.landed()
	_felt(w, d.normalized(), 0.8 if stagger >= 0.5 else 0.4)

func _felt(w, way: Vector3, power: float) -> void:
	game.strokes.tremble(w, power)
	game.impact(w.position + Vector3(0, minf(w.middle(), 1.2), 0), way, power, trail(Color("ffe0a0")))

func _near(p: Vector3, far: float) -> Array:
	return game.wilds.filter(func(w): return game.moves._fair(w) and absf(w.position.y - p.y) < 2.8 and Vector2(w.position.x - p.x, w.position.z - p.z).length() < far + w.radius)

func _tip() -> Vector3: return game.hero.body.blade(1.0)
## Where a shot leaves: the tip, or right before you when they stand so close that the tip is past them.
func _muzzle() -> Vector3:
	if aim and aim.alive() and aim.position.distance_to(game.hero.position) < 3.5 + aim.radius: return game.hero.position + Vector3(0, 1.1, 0) + game.hero.forward() * 0.35
	return _tip()

## Where the spell goes: at the one it is for, or straight on.
func _way(from: Vector3) -> Vector3:
	if aim == null or not aim.alive(): return game.hero.forward()
	return (aim.position + Vector3(0, aim.middle(), 0) - from).normalized()

func _ball(from: Vector3, way: Vector3, damage: float, size: float, speed: float, life: float, stagger := 0.0) -> Shot:
	var s := Shot.new()
	s.game = game
	s.position = from
	s.velocity = way * speed
	s.damage = _power(null, damage) * (1.5 if game.hero.edge > 0.0 else 1.0)
	s.size = size
	s.life = life
	s.stagger = stagger
	s.blow = 0.6 if size > 0.2 else 0.35
	s.type = about().get("type", "")
	s.tint = trail(Dex.TINT[s.type])
	game.shots.append(s)
	game.add_child(s)
	return s

# ---- anchor axe ---------------------------------------------------------

## The ground splits ahead of you.
func _split() -> void:
	var h = game.hero
	var hard: float = h.charge
	for k in 3:
		var p: Vector3 = h.position + h.forward() * (1.9 + 1.5 * k)
		game.later(0.07 * k, func():
			game.fx.puff(p, Color("d9cfa6"), 0.34 + 0.08 * hard, 6)
			game.fx.ring(p + Vector3(0, 0.12, 0), Color("ffe0a0"), 1.5)
			for w in _near(p, 1.25):
				if w in h.struck: continue
				h.struck.append(w)
				_hit(w, 16.0 + 14.0 * hard, 3.0, 0.5 + 0.5 * hard, h.position, true))
	game.sound("hit_super", -4.0, 0.7)
	game.shake(0.24 + 0.14 * hard)

# ---- fan axe ------------------------------------------------------------

func _throw() -> void:
	var h = game.hero
	var n := Node3D.new()
	var spin := Node3D.new()
	n.add_child(spin)
	for p in h.body.parts:
		if not p[2] in h.body.WEAPONS.fan or p[0].mesh == null: continue
		var m := MeshInstance3D.new()
		m.mesh = p[0].mesh
		for s in m.mesh.get_surface_count():
			var mat: Material = h.body.nothing
			for q in h.body.parts: if q[0] == p[0] and q[1] == s and q[2] in h.body.WEAPONS.fan: mat = q[3]
			m.set_surface_override_material(s, mat)
		m.position = -Vector3(0.69, 1.512, -0.60)      # turns around its hub
		spin.add_child(m)
		break                                           # they are one mesh
	n.position = h.position + Vector3(0, 1.0, 0) + h.forward() * 0.5
	game.add_child(n)
	h.body.hold(false)
	fan = {"node": n, "spin": spin, "way": h.forward(), "speed": 15.0 + 9.0 * h.charge, "time": 0.0, "struck": [], "damage": 15.0 + 13.0 * h.charge}
	game.sound("attack_scrap", -5.0, 1.3)

func _fly(dt: float) -> void:
	var h = game.hero
	var n: Node3D = fan.node
	var was: float = fan.time
	fan.time += dt
	if h.weapon != "fan": return _catch()                 # you took another weapon meanwhile
	var home: Vector3 = h.position + Vector3(0, 1.1, 0) - n.position
	if was < WAY_OUT:
		var to: Vector3 = n.position + fan.way * fan.speed * (1.0 - 0.6 * was / WAY_OUT) * dt
		if game.world.clear(n.position, to) < 1.0:
			game.fx.burst(n.position, Color("ffe7a0"), 8)
			fan.time = WAY_OUT
		else: n.position = to
	elif home.length() < 0.9 or home.length() > 40.0 or fan.time > 3.0: return _catch()
	else: n.position += home.limit_length((14.0 + 14.0 * (fan.time - WAY_OUT)) * dt)
	if was < WAY_OUT and fan.time >= WAY_OUT: fan.struck.clear()      # it strikes again on its way back
	fan.spin.rotation.y += 26.0 * dt
	var side: Vector3 = Basis(Vector3.UP, fan.spin.rotation.y) * Vector3(0.36, 0, 0)
	game.fx.swing(n.position - side, n.position + side, Color("4fe0b0"), n)
	for w in _near(n.position - Vector3(0, 1.0, 0), 0.55):
		if w in fan.struck: continue
		fan.struck.append(w)
		var d: Vector3 = w.position - n.position
		d.y = 0
		w.hurt(_power(w, fan.damage) * (1.5 if h.edge > 0.0 else 1.0), d.normalized() * 1.5, {"type": "", "stagger": 0.3, "crit": h.edge > 0.0})
		game.freeze(0.04)
		_felt(w, d.normalized(), 0.5)

func _catch() -> void:
	fan.node.queue_free()
	fan = {}
	if game.hero.weapon != "fan": return
	game.hero.body.hold(true)
	game.fx.burst(game.hero.body.blade(0.5), Color("bff5dc"), 6, 2.0, 0.05)
	game.sound("confirm", -10.0, 1.6)

# ---- lantern staff ------------------------------------------------------

func _flame() -> void:
	var from := _muzzle()
	var big := third()
	_ball(from, _way(from), 19.0 if big else 11.0, 0.26 if big else 0.17, 17.0, 0.9, 0.35 if big else 0.0)
	game.fx.burst(from, Color("ffb04a"), 6, 2.4, 0.07)
	game.sound("tile_ignite", -9.0, 1.2 if not big else 0.9)

## Fire rises under them.
func _pillar() -> void:
	var h = game.hero
	var hard: float = h.charge
	var p: Vector3 = aim.position + (aim.velocity * 0.35).limit_length(1.2) if aim and aim.alive() else game.world.settle(h.position + h.forward() * 5.0, 0.3)[0]
	var size := 1.5 + 1.0 * hard
	game.fx.warn(p, size, 0.35, Vector3.ZERO, Color("ff9a3a"))
	game.sound("tile_ignite", -4.0, 0.8)
	game.later(0.35, func():
		for k in 3: game.fx.flame(p + Vector3(0, (0.8 + 0.5 * hard) * k, 0), 0.9 - 0.12 * k, (2.6 + 1.6 * hard) * (1.0 - 0.22 * k))      # a tower of flames
		for k in 5: game.fx.flame(p + Vector3(size * 0.7, 0, 0).rotated(Vector3.UP, k * TAU / 5.0), 0.7, 1.3 + 0.6 * hard)
		game.fx.ring(p + Vector3(0, 0.15, 0), Color("ff9a3a"), size)
		game.fx.burst(p + Vector3(0, 0.6, 0), Color("ffb04a"), 18, 6.0, 0.12)
		game.sound("hit_super", -4.0, 0.8)
		game.shake(0.22 + 0.12 * hard)
		for w in _near(p, size):
			_hit(w, 24.0 + 22.0 * hard, 2.0, 0.5 + 0.5 * hard, p, hard > 0.75)
			if w.alive(): game.moves.alight[w] = 3.0)

# ---- weathervane --------------------------------------------------------

## Lightning that jumps from one to the next.
func _spark() -> void:
	var from := _tip()
	game.sound("tile_volt", -8.0, randf_range(1.0, 1.2))
	if aim == null or not aim.alive():
		_arc(from, from + game.hero.forward() * 5.0)
		return
	var w = aim
	var struck := []
	for k in (4 if third() else 2):
		var to: Vector3 = w.position + Vector3(0, w.middle(), 0)
		_arc(from, to)
		struck.append(w)
		_hit(w, (17.0 if third() else 10.0) * pow(0.65, k), 0.8, 0.35 if third() and k == 0 else 0.0, game.hero.position)
		from = to
		var more := _near(w.position, 4.5).filter(func(o): return not o in struck and o.fighting())
		if more.is_empty(): break
		more.sort_custom(func(a, b): return a.position.distance_to(to) < b.position.distance_to(to))
		w = more[0]
	game.freeze(0.03)

func _arc(a: Vector3, b: Vector3) -> void:
	var p := a
	var n := maxi(3, int(a.distance_to(b) / 0.55))
	for k in range(1, n + 1):
		var q := a.lerp(b, float(k) / n)
		if k < n: q += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.22
		game.fx.beam(p, q, Color("ffe95a"), 0.11)
		p = q
	game.fx.burst(b, Color("ffe95a"), 7, 3.0, 0.06)

## Bolts from the sky on several at once.
func _storm() -> void:
	var h = game.hero
	var hard: float = h.charge
	var all := _near(h.position, 10.0).filter(func(w): return w.fighting() or w == aim)
	all.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	if aim and aim in all:
		all.erase(aim)
		all.push_front(aim)
	all = all.slice(0, 2 + int(2.0 * hard))
	if all.is_empty(): game.fx.bolt(h.position + h.forward() * 4.0)
	for k in all.size():
		var w = all[k]
		game.later(0.09 * k, func():
			if not is_instance_valid(w) or not w.alive(): return
			game.fx.bolt(w.position)
			_hit(w, 24.0 + 20.0 * hard, 1.0, 0.5 + 0.6 * hard, h.position, hard > 0.75)
			game.shake(0.16))
	_arc(_tip(), _tip() + Vector3(0, 6, 0))
	game.sound("tile_volt", -2.0, 0.8)

# ---- snow globe ---------------------------------------------------------

## Splinters of ice that fan out: the closer you stand, the more of them hit.
func _shards() -> void:
	var from := _muzzle()
	var way := _way(from)
	var many := 5 if third() else 3
	for k in many: _ball(from, way.rotated(Vector3.UP, (k - (many - 1) * 0.5) * 0.17), 5.0, 0.12, 19.0, 0.27)
	game.fx.burst(from, Color("dff6ff"), 7, 2.6, 0.05)
	game.sound("hit_resist", -9.0, 1.5)

## Frost all around, which freezes them where they stand.
func _frost() -> void:
	var h = game.hero
	var hard: float = h.charge
	var size := 3.0 + 1.4 * hard
	game.fx.ring(h.position + Vector3(0, 0.15, 0), Color("bfeeff"), size)
	game.fx.ice(h.position, size, 14)
	game.fx.burst(h.position + Vector3(0, 0.8, 0), Color("e8faff"), 22, 7.0, 0.07)
	game.sound("hit_super", -6.0, 1.6)
	game.shake(0.18 + 0.10 * hard)
	for w in _near(h.position, size):
		var fresh: bool = not cold.has(w)
		_hit(w, 18.0 + 14.0 * hard, 0.0, 1.1 + 1.1 * hard if fresh else 0.3, h.position, hard > 0.75)
		if fresh and w.alive():
			cold[w] = THAW
			game.fx.ice(w.position, w.radius + 0.25, 7, 1.1 + 1.1 * hard)

# -------------------------------------------------------------------------

func tick(dt: float) -> void:
	for w in cold.keys():
		cold[w] -= dt
		if cold[w] <= 0.0 or not is_instance_valid(w): cold.erase(w)
	if away(): _fly(dt)
	styles.arms = self
	styles.late.tick(dt)
	if own(): styles.tick(dt)
	if game.hero.state == "charge" and magic() and fmod(game.clock, 0.06) < dt:      # it gathers at the tip
		game.fx.burst(_tip(), trail(Color.WHITE), 1, 1.2, 0.06 + 0.06 * game.hero.charge)
