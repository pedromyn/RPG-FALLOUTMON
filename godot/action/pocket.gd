extends "res://action/last.gd"
## What the eight fights of the two stories beside the journey share (aspects/olvido.gd, afa.gd, yh.gd and alvor.gd on Alvor's way, oco.gd, depois.gd, zenite.gd and sachi.gd on Sachi's; see BOSSES in vows.gd). Each is in a place of its own: another mood of the brink.
## They stand close behind the floor and strike down on to it with their real limbs. When one falls, it is moved so that its head, or later its core, comes to lie before you.

const Person := preload("res://showcase/person.gd")
const Monster := preload("res://showcase/monster.gd")
const FALLS := -14.0         # how far from the middle it comes to lie
var blows: Array = []        # [place, when, limb, seconds until it lands]
var friends := {}            # those who help you: name: figure

## What each scene looks at, from how tall it is and where it stands.
func scenes(h: float, z: float) -> Dictionary: return {
	"come": [Vector3(26, 2, 34), Vector3(13, 5, 52), Vector3(0, h * 0.12, -40), Vector3(0, h * 0.55, z)],
	"split": [Vector3(-34, 10, 34), Vector3(-15, 24, 44), Vector3(0, h * 0.45, z), Vector3(0, h * 0.66, z)],
	"end": [Vector3(-26, 7, 32), Vector3(-19, 10, 30), Vector3(0, 6, -16), Vector3(0, 9, -26)]}

## Whether a seal can be hit now.
func bare(_s: String) -> bool: return true

func _enter(s: String) -> void:
	super._enter(s)
	if s == "wind" or s == "walk": blows = []

func _place() -> void:
	super._place()
	for s in seals: if not bare(s):
		limbs[s].on = false
		for m in seals[s]: m.visible = false
		if game.locked == limbs[s]: game.locked = null

func pillars() -> Array:
	var all := []
	if fighting(): for s in seals: if limbs[s].hp > 0.0: all.append([seal_at(s), me.seals[s] + 0.3])
	for b in blows: if clock - b[1] > b[3] - 0.3 and clock - b[1] < b[3] + 0.7: all.append([b[0], me.get("fist", 5.0)])
	return all

## A blow of a limb on this place, `wait` seconds from now.
func blow(p: Vector3, r: float, wait: float, damage: float, limb := "", more := {}) -> Dictionary:
	blows.append([p, clock, limb, wait])
	return circle(p, r, wait, damage, more)

## Leads a limb to a place, much: 0 to 1.
func lead(name_: String, chain: Array, off: Vector3, to: Vector3, much: float, slack := 120.0) -> void:
	body.aims[name_] = {"chain": chain, "tip": [chain[-1], off], "to": to, "much": clampf(much, 0.0, 1.0), "slack": slack}
func rest_(names: Array) -> void: for n in names: if body.aims.has(n): body.aims[n].much = 0.0
## The limb rises over the place it will strike, comes down in a third of a second, stays and goes home. If it has just struck somewhere else it leaps from there.
func strike(name_: String, chain: Array, off: Vector3, b: Array, high := 46.0, low_ := 2.0) -> void:
	var u: float = clock - b[1]
	var hit: float = b[3]
	var short := Vector3(0, 0, -me.get("short", 3.0))      # a little on its own side of you, or it would hide everything
	var was = null
	for o in blows: if o[2] == b[2] and o[1] + o[3] < b[1] + hit and o[1] + o[3] > b[1]: was = o
	if was:
		var free_: float = was[1] + was[3] + 0.18 - b[1]
		if u < free_: return
		var k := clampf((u - free_) / maxf(hit - free_, 0.05), 0.0, 1.0)
		lead(name_, chain, off, (was[0] as Vector3).lerp(b[0], smoothstep(0.0, 0.8, k)) + short + Vector3(0, low_ + high * 0.6 * (1.0 - pow(absf(2.0 * k - 1.0), 2.4)), 0), 1.0 - smoothstep(hit + 0.45, hit + 1.2, u))
	else:
		var fall := pow(clampf((u - hit + 0.34) / 0.34, 0.0, 1.0), 3.0)
		lead(name_, chain, off, (b[0] as Vector3) + short + Vector3(0, lerpf(high, low_, fall), -14.0 * (1.0 - fall)), hump(u, 0.0, hit * 0.65, hit + 0.45, hit + 1.2))
	if u > hit - 0.3 and u < hit + 0.1: trail(chain[-1], off + Vector3(0.5, 0, 0), off - Vector3(0.5, 0, 0))

## It goes down on to its face. If who() has `pull`, its core comes out of it instead while it only bends, once it is open: see pull().
func _lie(dt: float) -> void:
	position.z = Field.AT.z + home.z if low > 0.0 or state in ["walk", "come"] and not me.get("roams", false) else position.z
	if second and me.get("pull", false):
		body.rotation.x = me.lean * 0.22 * low
		body.position = Vector3.ZERO
		body.animate(dt)
		return
	super._lie(dt)
	if low <= 0.0: return
	var p: Vector3 = body.place(me[_target()][0], me[_target()][1])
	position += Vector3(Field.AT.x - p.x, 0, Field.AT.z + me.get("falls", FALLS) - p.z) * low
## Draws its core down to you while it is open and has fallen.
func pull() -> void: lead("core", [me.core[0]], me.core[1], Field.AT + Vector3(0, me.get("pulled", 3.6), FALLS), low if second else 0.0, 9999.0)
## Everything between two squares round the middle.
func frame(r0: float, r1: float, left: float, damage: float, more := {}) -> void:
	if r0 <= 0.0:
		lane(Field.AT + Vector3(0, 0, -r1), Vector3(0, 0, 2.0 * r1), r1, left, damage, more)
		return
	var w := (r1 - r0) * 0.5
	for x in [-1.0, 1.0]:
		lane(Field.AT + Vector3(x * (r0 + w), 0, -r1), Vector3(0, 0, 2.0 * r1), w, left, damage, more)
		lane(Field.AT + Vector3(-r0, 0, x * (r0 + w)), Vector3(2.0 * r0, 0, 0), w, left, damage, more)

func _ground() -> void:
	super._ground()
	position = Field.AT + home

## Someone who has come with you.
func friend(name_: String, who_: String, p: Vector3, beast := false) -> Node3D:
	var one: Node3D = Monster.new() if beast else Person.new()
	if beast: one.species = who_
	else: one.who = who_
	one.top_level = true
	add_child(one)
	one.global_position = Field.AT + p
	friends[name_] = one
	if not beast: one.play("Idle", 0.0)
	return one
## Walks there and says whether it has arrived.
func walks(one: Node3D, to: Vector3, speed: float, dt: float) -> bool:
	var d := flat(to - one.global_position)
	var there := d.length() < 0.4
	if not there:
		one.global_position += d.limit_length(speed * dt)
		one.global_rotation.y = lerp_angle(one.global_rotation.y, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt))
	if one is Monster: one.walk = 0.0 if there else 1.6
	elif there: one.play("Idle")
	else: one.play("Sprint" if speed > 6.0 else "Walk")
	one.animate(dt)
	return there

func _box(size: Vector3, at: Vector3, paint: Material, turn := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = size
	m.position = at
	m.rotation = turn
	m.material_override = paint
	return m
func paint(tint: String, shade := Color(0.60, 0.56, 0.78)) -> ShaderMaterial: return Looks.toon({"tint": Color(tint), "shade": shade, "rim": 0.2}, false)
func shine(tint: String, power := 1.2) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
## A point on a circle round the middle.
func round_at(a: float, r: float) -> Vector3: return Field.AT + Vector3(sin(a), 0, cos(a)) * r
## Three places where you are safe, one always near enough to reach.
func havens(r := 5.2) -> Array:
	var near_ := ground(game.hero.position + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 11.0)
	var a := atan2(near_.x - Field.AT.x, near_.z - Field.AT.z)
	return [[near_, r], [round_at(a + 2.1, 20.0), r], [round_at(a - 2.1, 27.0), r]]
