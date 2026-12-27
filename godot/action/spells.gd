extends Node3D
## What the spells of the Tree do. They sit on the same button as the guardians' moves, so moves.gd starts them and asks here: begin() when one is cast, act() while the hero makes it, tick() for what stays behind.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const Magic := preload("res://action/tree.gd")
const REACH := 12.0          # how far you throw a spell
const STEP := 7.5            # how far the thread of light carries you
const ROOTS := 3.2
const PETALS := 4.2          # how wide the circle is
const PETALS_FOR := 8.0
const DOUBLE_FOR := 6.0
const DAWN_FOR := 6.0
const DAWN := 48.0           # what it heals in all
const NEEDS := ["roots", "sentence", "web", "pages"]      # these want somebody to aim at

## Another you, whom they go after for a while. It answers what an enemy asks of its prey.
class Double extends Node3D:
	var body
	var velocity := Vector3.ZERO
	var state := "move"
	var hidden := false
	var crouched := false
	var noise := 5.0
	var radius := 0.35
	var left := 0.0
	func alive() -> bool: return left > 0.0
	func knock(_damage: float, _push: Vector3) -> void: left -= 0.6

var game
var mark = null
var from := Vector3.ZERO
var to := Vector3.ZERO
var passed: Array = []
var double = null
var petals := 0.0            # seconds left of the circle, and where it is
var ground := Vector3.ZERO
var dawn := 0.0
var pulled := {}             # who is in the web: where to, seconds
var pages: Array = []        # node, target, age, side
var disc: MeshInstance3D

func tint(m: String) -> Color: return game.moves.ALL[m].tint
func might() -> float: return 1.4 if petals > 0.0 and _flat(game.hero.position, ground) < PETALS else 1.0
func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func _p() -> float: return game.tree.power()
func can(m: String) -> bool: return not m in NEEDS or game.moves._nearest(REACH) != null
func _near(p: Vector3, far: float) -> Array: return game.wilds.filter(func(w): return game.moves._fair(w) and _flat(w.position, p) < far + w.radius)
func _free(w) -> bool: return w.radius < 0.9 and not w in [game.guardian, game.crab, game.stoker, game.master]      # guardians are too heavy
func _hit(w, damage: float, push: Vector3, stagger: float) -> void: w.hurt(damage * _p(), push, {"type": game.gifts.kind(w, ""), "stagger": stagger, "breaks": true})

func begin(m: String) -> void:
	var h = game.hero
	mark = game.moves._nearest(REACH) if m in NEEDS else null
	if mark: h.facing = atan2(mark.position.x - h.position.x, mark.position.z - h.position.z)
	h.body.restart("Spell_Simple_Shoot", 0.08, 1.3)
	game.sound("tile_ignite", -5.0, 1.2)
	game.fx.ring(h.position + Vector3(0, 0.2, 0), tint(m), 1.6)
	match m:
		"thread":
			from = h.position
			passed.clear()
			var want: Vector3 = game.intent.get("move", Vector3.ZERO)
			var way: Vector3 = want.normalized() if want.length() > 0.2 else h.forward()
			h.facing = atan2(way.x, way.z)
			to = from
			for i in 25:                                     # as far as the ground lets you
				var next: Vector3 = game.world.settle(to + way * STEP / 25.0, 0.32)[0]
				if _flat(next, to) < STEP / 60.0 or absf(next.y - to.y) > 0.5: break
				to = next
			h.safe = maxf(h.safe, 0.45)
			h.body.restart("Roll", 0.05, 2.4, 0.14)
		"roots": game.fx.warn(mark.position, ROOTS, 0.35, Vector3.ZERO, tint(m))
		"sentence": game.fx.warn(mark.position, 1.8 + mark.radius, 0.7, Vector3.ZERO, tint(m))

## The hero in the middle of a spell. Returns whether it is over.
func act(m: String, t: float, was: float) -> bool:
	var h = game.hero
	if m == "thread":
		var k := minf(t / 0.24, 1.0)
		h.position = from.lerp(to, k)
		game.fx.rope(from + Vector3(0, 1.0, 0), h.position + Vector3(0, 1.0, 0), tint(m))
		for w in _near(h.position, 1.5):
			if w in passed: continue
			passed.append(w)
			_hit(w, 24.0, h.forward() * 1.0, 0.9)
			game.freeze(0.04)
		return t > 0.34
	if was < 0.24 and t >= 0.24: _work(m)
	return t > 0.5

## A great sword of light that falls point first, stands a moment and goes out.
func _sword(at: Vector3, c: Color) -> void:
	var n := Node3D.new()
	for part in [[PrismMesh.new(), Vector3(0.62, 0.9, 0.12), 0.45, 0.3], [BoxMesh.new(), Vector3(0.62, 3.6, 0.12), 2.7, 0.3], [BoxMesh.new(), Vector3(0.14, 3.9, 0.17), 2.75, 0.85], [BoxMesh.new(), Vector3(1.7, 0.2, 0.26), 4.6, 0.0], [BoxMesh.new(), Vector3(0.18, 0.95, 0.18), 5.15, 0.1], [BoxMesh.new(), Vector3(0.36, 0.36, 0.3), 5.75, 0.5]]:      # shape, size, height, how white
		var m := MeshInstance3D.new()
		m.mesh = part[0]
		m.mesh.size = part[1]
		m.position.y = part[2]
		if part[0] is PrismMesh: m.rotation.z = PI
		m.material_override = Looks.shader("glow.gdshader", {"tint": c.lerp(Color.WHITE, part[3]), "power": 1.25})
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)
	n.rotation.y = game.yaw                             # its flat side to you
	game.fx._keep(n, 0.85, func(q, t):
		q.position = at + Vector3(0, 15.0 * maxf(1.0 - t * 6.0, 0.0) - 0.5, 0)
		var k := 1.0 - smoothstep(0.7, 1.0, t)
		q.scale = Vector3(maxf(k, 0.02), 1.0, maxf(k, 0.02)) * 0.62)      # small enough to be seen whole

func _work(m: String) -> void:
	var h = game.hero
	var c := tint(m)
	var up := Vector3(0, 0.15, 0)
	match m:
		"roots":
			var p: Vector3 = mark.position
			game.later(0.12, func():
				game.fx.thorns(p, ROOTS)
				game.fx.ring(p + up, c, ROOTS)
				game.sound("attack_stone", -3.0, 0.8)
				game.shake(0.2)
				for w in _near(p, ROOTS): _hit(w, 20.0, Vector3.ZERO, 2.2))
		"double":
			_undouble()
			double = Double.new()
			double.body = Person.new()
			double.body.weapon = h.weapon
			double.body.outfit = h.outfit
			double.add_child(double.body)
			add_child(double)
			double.position = h.position
			double.rotation.y = h.facing
			double.left = DOUBLE_FOR
			double.body.play("Sword_Idle", 0.0)
			h.safe = maxf(h.safe, 0.8)
			for w in game.wilds: if w.fighting() and w.get("choice") != null and w.position.distance_to(h.position) < 16.0:
				w.foe = double
				w.choice = 1.2
			game.fx.puff(h.position + Vector3(0, 0.9, 0), c, 0.3, 9)
		"dawn":
			dawn = DAWN_FOR
			game.partner.reeling.erase(game.partner.species)
			game.sound("heal", -4.0, 0.8)
		"petals":
			petals = PETALS_FOR
			ground = h.position
			_show_disc(c)
			game.fx.ring(ground + up, c, PETALS)
		"sentence":
			var w = mark
			game.later(0.22, func(): if is_instance_valid(w) and w.alive(): _sword(w.position, c))
			game.later(0.36, func():
				if not is_instance_valid(w) or not w.alive(): return
				game.fx.ring(w.position + up, c, 2.4)
				game.fx.burst(w.position + Vector3(0, w.middle(), 0), c, 24, 7.0, 0.13)
				game.sound("hit_super", -1.0, 0.7)
				game.shake(0.4)
				game.freeze(0.10)
				_hit(w, 62.0, Vector3.ZERO, 1.3))
		"open_hand":
			h.heal(25.0)
			game.partner.reeling.erase(game.partner.species)
			game.partner.grit.erase(game.partner.species)
			game.fx.ring(h.position + up, c, 5.5)
			game.shake(0.15)
			for w in _near(h.position, 5.5):
				if not w.fighting(): continue
				var d: Vector3 = w.position - h.position
				d.y = 0
				_hit(w, 8.0, d.normalized() * 11.0, 1.2)
		"web":
			var p: Vector3 = mark.position
			game.sound("attack_scrap", -4.0, 1.3)
			for w in _near(p, 7.0):
				game.fx.beam(p + Vector3(0, 0.7, 0), w.position + Vector3(0, w.middle(), 0), c, 0.2)
				_hit(w, 12.0, Vector3.ZERO, 1.9)
				if w.alive() and w != mark and _free(w): pulled[w] = [p, 0.55]
		"pages":
			for k in 7:
				var n := MeshInstance3D.new()
				n.mesh = QuadMesh.new()
				n.mesh.size = Vector2(0.26, 0.36)
				var mat := StandardMaterial3D.new()
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
				mat.albedo_color = Color("fff6dc")
				n.material_override = mat
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(n)
				n.position = h.position + Vector3(0, 1.5, 0) + Vector3(cos(k * 0.9), 0.3 * sin(k * 2.0), sin(k * 0.9)) * 0.7
				pages.append([n, mark, -0.10 * k, (k - 3) * 1.3])
		"crown":
			game.aura.amount = game.aura.FULL
			if not game.aura.on: game.aura._start()

func _undouble() -> void:
	if double == null: return
	for w in game.wilds: if w.get("foe") == double: w.foe = null
	double.queue_free()
	double = null

func _show_disc(c: Color) -> void:
	if disc == null:
		disc = MeshInstance3D.new()
		disc.mesh = PlaneMesh.new()
		disc.mesh.size = Vector2.ONE * PETALS * 2.0
		var mat := ShaderMaterial.new()
		mat.shader = load("res://action/petals.gdshader")
		mat.render_priority = 2
		mat.set_shader_parameter("tint", c)
		disc.material_override = mat
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(disc)
	disc.position = ground + Vector3(0, 0.08, 0)
	disc.visible = true

## You rested, fell or went somewhere else.
func clear() -> void:
	_undouble()
	petals = 0.0
	dawn = 0.0
	pulled.clear()
	for p in pages: p[0].queue_free()
	pages.clear()
	if disc: disc.visible = false

func tick(dt: float) -> void:
	var h = game.hero
	if double:
		double.left -= dt
		double.body.animate(dt)
		if fmod(game.clock, 0.2) < dt: game.fx.burst(double.position + Vector3(randf_range(-0.4, 0.4), randf_range(0.2, 1.7), 0), tint("double"), 1, 0.8, 0.07)
		if double.left <= 0.0:
			var p: Vector3 = double.position
			_undouble()
			game.fx.burst(p + Vector3(0, 1.0, 0), tint("double"), 26, 6.0, 0.12)
			game.fx.ring(p + Vector3(0, 0.2, 0), tint("double"), 3.6)
			game.sound("tile_ignite", -3.0, 1.5)
			for w in _near(p, 3.6): if w.fighting(): _hit(w, 22.0, Vector3.ZERO, 1.0)
	if petals > 0.0:
		petals -= dt
		disc.rotation.y += dt * 0.5
		disc.material_override.set_shader_parameter("fade", clampf(petals, 0.0, 1.0))
		if fmod(game.clock, 0.14) < dt: game.fx.burst(ground + Vector3(randf_range(-1, 1), 0.05, randf_range(-1, 1)) * PETALS * 0.7, tint("petals"), 1, 1.2, 0.08)
		if petals <= 0.0: disc.visible = false
	if dawn > 0.0 and h.state != "down":
		var was := dawn
		dawn = maxf(dawn - dt, 0.0)
		h.hp = minf(h.hp + DAWN / DAWN_FOR * dt, 100.0)
		if floorf(was) != floorf(dawn): game.fx.ring(h.position + Vector3(0, 0.2, 0), tint("dawn"), 1.2)
	for w in pulled.keys():
		if not is_instance_valid(w) or not w.alive() or pulled[w][1] <= 0.0:
			pulled.erase(w)
			continue
		pulled[w][1] -= dt
		var d: Vector3 = pulled[w][0] - w.position
		d.y = 0
		if d.length() > 0.9 + w.radius: w.position = game.world.settle(w.position + d.limit_length(15.0 * dt), w.radius)[0]
	for p in pages.duplicate():
		p[2] += dt
		var n: MeshInstance3D = p[0]
		n.rotate(Vector3(0.6, 0.8, 0).normalized(), dt * 7.0)
		if p[2] < 0.0: continue
		if not is_instance_valid(p[1]) or not p[1].alive(): p[1] = game.moves._nearest(REACH)
		if p[1] == null or p[2] > 3.0:
			pages.erase(p)
			n.queue_free()
			continue
		var goal: Vector3 = p[1].position + Vector3(0, p[1].middle(), 0)
		var d: Vector3 = goal - n.position
		var bend: Vector3 = d.normalized().cross(Vector3.UP) * p[3] * maxf(1.0 - p[2] * 2.0, 0.0)
		n.position += (d.normalized() * 15.0 + bend * 6.0) * dt
		if d.length() < 0.4 + p[1].radius:
			var way: Vector3 = d
			way.y = 0
			_hit(p[1], 9.0, way.normalized() * 0.4, 0.15)
			pages.erase(p)
			n.queue_free()
