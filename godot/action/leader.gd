extends "res://action/wild.gd"
## What the leaders of the three factions share: they wait in the middle of their square, fight only you and your monster, change once below half their health, and kneel when they are beaten.
## champion.gd, general.gd and archmage.gd say how each one fights: _choose picks the next attack, _show draws it on the ground, _strike makes it. court.gd is the place around them.

const HALF := 0.5            # below this part of their health they fight in earnest
const TURN := 2.4            # seconds that takes; nothing hurts them meanwhile
var on := false              # you fight
var beaten := false
var second := false
var before := ""
var tint := Color("ff5a3a")
var ink := Color("ffd23a")    # of the marks on the ground, so that they show on the floor of this square
var heart := Vector3.ZERO    # the middle of the square
var wide := 25.0             # how far you can walk from it
var spots: Array = []        # places the attack has picked

func _ready() -> void:
	leash = 200.0
	super()
	might *= 0.58                                 # they hit often
	human = false                                 # they have their own pace
	body.fall = "Fixing_Kneeling"

func alive() -> bool: return on and super()
func fighting() -> bool: return on and super()
func catchable() -> bool: return false
func may_be_caught() -> bool: return false
func rivals(_o) -> bool: return false
func _senses() -> float: return 0.0

func begin() -> void:
	game.toast = {}
	on = true
	angry = true                                  # they say so themselves, see _turn
	hp = kind.hp
	cooldown = 0.7
	notice = 1.0
	last_seen = game.hero.position
	game.stats.seen[self] = true
	_enter("chase")

func reset() -> void: pass                        # the square is built anew when you try again

func kneel() -> void:
	beaten = true
	on = false
	_clear_marks()
	velocity = Vector3.ZERO
	state = "calm"
	body.down = true

func tick(dt: float) -> void:
	if on:
		lost = 0.0                                # there is nowhere to hide
		super(dt)
		if state == "faint" and timer > 1.2: kneel()
		return
	timer += dt
	if not beaten and far_to(game.hero) < 16.0: _face(game.hero.position, 2.5, dt)
	body.walk = 0.0
	body.wind = 0.0
	body.strike = 0.0
	body.dizzy = false
	body.down = beaten
	body.flash(0.0)
	position = game.world.settle(position, radius)[0]
	rotation.y = facing
	body.animate(dt)

# ---- what each of them says for themselves ----
func _leads() -> Dictionary: return {}             # attack: seconds between the mark and the blow
func _choose(_far: float) -> String: return ""
func _show(_way: Vector3) -> void: pass
func _strike(_dt: float) -> bool: return true
func _turn() -> void: pass                        # as the second half begins

func _wind_up(far: float) -> void:
	_enter("wind")
	count = 0
	marks.clear()
	spots.clear()
	game.tricks.city.met.erase(self)
	aim = _ahead()
	for i in 4:                                   # not the same one again
		move = _choose(far)
		if move != before: break
	before = move
	_show(_way())
	game.claws.gather(self, _leads()[move])

func _way() -> Vector3: return game.tricks.city._way(self)

func _winding(dt: float) -> void:
	_face(aim, 9.0, dt)
	if timer <= _leads()[move]: return
	_enter("act")
	from = position
	body.strike = 1.0

func _done(_tired: bool) -> void:
	cooldown = kind.rest * (0.55 if second else 1.0) + randf_range(0.0, 0.4)
	_enter("tired")

func _acting(dt: float) -> bool:
	if move != "turn": return _strike(dt)
	body.strike = 0.0
	body.wind = 1.0
	_face(game.hero.position, 6.0, dt)
	if fmod(timer, 0.4) < dt: game.fx.ring(position + Vector3(0, 0.2, 0), tint, 2.0 + 1.6 * timer)
	if timer > TURN:
		game.fx.star(position + Vector3(0, 1.2, 0), tint, 3.2)
		_shake(0.4)
		_done(false)
		cooldown = 0.2
	return true

func turning() -> bool: return state == "act" and move == "turn"

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if not alive(): return
	if turning():
		game.fx.number(position + Vector3(0, 2.0, 0), "Blocked!", Color("a9bccb"), 0.8)
		return
	how.stagger *= 0.55
	if not second: damage = minf(damage, maxf(hp - kind.hp * (HALF - 0.04), 1.0))      # one blow does not skip the second half
	super(damage, push * 0.35, how)
	if state == "faint":
		on = true                                 # until they kneel
		return
	if not second and hp < kind.hp * HALF:
		second = true
		_clear_marks()
		velocity = Vector3.ZERO
		move = "turn"
		body.dizzy = false
		_enter("act")
		game.freeze(0.10)
		_turn()

func knock(damage: float, push: Vector3) -> void:
	if turning(): return
	super(damage, push * 0.4)

func parried(push: Vector3) -> void:
	super(push * 0.5)
	cooldown = 0.35

# ---- marks and blows ----
func _mark(p: Vector3, size: float, time: float, along := Vector3.ZERO, colour := ink) -> void: marks.append(game.fx.warn(p, size, time, along, colour))
func _hit(p: Vector3, size: float, damage: float, push := 4.0) -> void: game.tricks._struck(self, p, size, damage, push)
func _line(a: Vector3, b: Vector3, half: float, damage: float, push := 4.0) -> Array: return game.tricks.city._strip(self, a, b, half, damage, (b - a).normalized() * push)
## Later on, unless something heavy has stopped them meanwhile.
func _then(time: float, what: Callable) -> void: game.tricks._lands(self, time, what)
## The nearest place to p inside the square.
func _inside(p: Vector3, gap := 1.0) -> Vector3:
	var d := Vector2(p.x - heart.x, p.z - heart.z).limit_length(wide - gap)
	return Vector3(heart.x + d.x, heart.y, heart.z + d.y)
## A moon of light round them, from one side to the other: u goes from 0 to 1.
func _crescent(u: float, reach: float, high: float, side_: float, colour := tint, turn := 2.6) -> void:
	var a := facing + side_ * lerpf(-turn * 0.5, turn * 0.5, 1.0 - pow(1.0 - clampf(u, 0.0, 1.0), 2.0))
	var out := Vector3(sin(a), 0.0, cos(a))
	game.fx.swing(position + out * 0.5 + Vector3(0, high, 0), position + out * reach + Vector3(0, high + 0.25 * side_ * (u - 0.5), 0), colour, self)
func _land_hard(p: Vector3, size: float, power := 0.2) -> void:
	game.fx.ring(p + Vector3(0, 0.12, 0), tint, size)
	_wall(p, size * 0.3, size * 1.15, 1.1, Color("ffd9a0"), 0.4)
	game.fx.puff(p, Color("d8d4da"), 0.34, 10)
	game.fx.burst(p + Vector3(0, 0.3, 0), Color("fff0c0"), 12, 6.0, 0.06)
	_sound("attack_stone", -2.0, 0.75)
	_shake(power)
	game.freeze(0.035)

# ---- light ----
const GLARE := preload("res://action/glare.gdshader")
func _glare(mesh: CylinderMesh, colour: Color, rise: float, time: float, then: Callable) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	mat.shader = GLARE
	mat.set_shader_parameter("tint", colour)
	mat.set_shader_parameter("rise", rise)
	mat.set_shader_parameter("tall", mesh.height)
	mat.render_priority = 3
	mesh.cap_top = false
	mesh.cap_bottom = false
	mesh.rings = 1
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.fx._keep(m, time, func(n, t):
		mat.set_shader_parameter("fade", 1.0 - t * t)
		then.call(n, 1.0 - pow(1.0 - t, 3.0)))
	return m
## A ray of light from a to b that you can see through.
func _ray(a: Vector3, b: Vector3, thick: float, colour := tint, time := 0.42) -> void:
	var c := CylinderMesh.new()
	c.top_radius = thick
	c.bottom_radius = thick
	c.height = a.distance_to(b)
	c.radial_segments = 16
	var m := _glare(c, colour, 0.0, time, func(n, t): n.scale = Vector3(1.0 - 0.75 * t, 1, 1.0 - 0.75 * t))
	m.position = (a + b) * 0.5
	m.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
## A ring of light that stands up from the ground and grows from one size to another.
func _wall(p: Vector3, small: float, big: float, high: float, colour := tint, time := 0.5) -> void:
	var c := CylinderMesh.new()
	c.top_radius = 1.0
	c.bottom_radius = 1.0
	c.height = high
	c.radial_segments = 64
	var m := _glare(c, colour, 1.0, time, func(n, t): n.scale = Vector3(lerpf(small, big, t), 1, lerpf(small, big, t)))
	m.position = p + Vector3(0, high * 0.5, 0)
