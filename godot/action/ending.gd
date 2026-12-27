extends Node3D
## How the story ends, before the Source in the impossible city: the Tree grows out of the Seed with what you planted, then the world becomes what you chose. After that come the lines about what each city became, and a card.
## Coexist ends with you outside the world, holding it (_step_out). "Make something new" grows no Tree but what the three threads of the Knot weave (_weave, see vows.gd), and "Destroy everything" leaves nothing (_void). BOSS names the last fight before each.
## You are then back where you were before the choice, so that you can see the others too. journey.gd starts it with finish() and hands its camera and screen over meanwhile.

const Magic := preload("res://action/tree.gd")
const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const Hands := preload("res://showcase/hands.gd")
const GLOBE := 4.2           # how big the world is from outside
const HERO := Vector3(0, 0.4, -176)       # on the square, before the steps
const FOOT := Vector3(0, 0, -190)
const STEP := Vector2(6.0, 3.7)
const LOW := 4.5             # how high the Kingdom hangs
const GROWN := 8.5           # seconds until the Tree stands
const TURN := 17.5           # and until the words begin
const PAGE := 9.0            # how long a page stays, if you do not go on yourself
static var BOSS := {"restore": "alfim", "rule": "alfim", "live": "alfim", "new": "pranto", "destroy": "ocaso"}      # the last fight before each ending: a key of game.Giants, "" while there is none. See journey.finish
const WARM := {"destroy": Color("050308"), "restore": Color("bfe0f5"), "rule": Color("4a1f2c"), "live": Color("dfeec0"), "new": Color("8f7fd0")}      # the air afterwards
const SUN := {"destroy": Color("b8b4d0"), "restore": Color("fff0d0"), "rule": Color("ff9a7a"), "live": Color("fff2b8"), "new": Color("d8c8ff")}
const TALE := {
	"restore": [["The Tree closes, and with it the door through which the magic came.", "Atoms, tides and seasons do again what they did before.", "The monsters fade like breath on a window. Yours looks at you to the very last.", "The world is safe, and very quiet. You remember all of their names."]],
	"rule": [["You do not mend the Tree. You take what is left of it.", "Ten lights go out, one after the other, and all of them go on again in you.", "The factions lay down their flags. Nobody dares to raise another one.", "The one who was sent away for a little magic now holds all of it."]],
	"live": [["The Tree takes root, and nobody owns it.", "In the cities, doors are built in two sizes.", "Children learn to read, to swim, and to ask a monster its name.", "It is not the old world. It is one with room for everybody who is here."]],
	"new": [["You leave the broken Tree where it is, and thank it.", "The engineer, the Champion and the Archmage each take a thread. They pull, and they do not let go.", "Where they stood, three seeds lie in the new ground. Pranto's shrouds come undone, and become the cloth of a world.", "Each thread alone would slip. Together they hold. Nobody planned it, and children are already climbing it."]],
	"destroy": [["The Tree goes first. It does not make a sound.", "Then the cities, the ways between them, and the names of the people who walked there.", "Your monster stayed until the end. Then you let go of that, too.", "One small sun is left in the dark. It was Sachi's first one. You put it out."]]}
const EXILE := ["You hold it", ["What was made has to be held, and nobody inside it can do that.", "So you step out, and take the world on your hands. The way back closes. You knew that it would.", "In there it is morning. Your monster sleeps on a doorstep. Somebody asks who you were.", "You are not part of it any more. You are the reason that it stands."]]
const HEIR := ["The new guardian", ["Somebody has left a coat of grey shrouds on the steps. It fits you.", "Alvor once stood before a world like this one, and had nobody who could tie it for him.", "There are others out there. Some of them are coming undone tonight.", "You know the way now. You only have to turn round."]]
const FRIENDS := {"restorers": "The Restorers fold their white coats, and begin to repair what is really there.", "ascendants": "The Ascendants look for a new way to measure strength. A few of them ask you.", "concord": "The Concord opens its academy to all, with magic or without.", "soldiers": "The soldiers of the dome wind their watches.", "raiders": "The masked raiders hang up their masks. The Moth keeps hers, she likes it."}

var game
var how := "new"
var timer := 0.0
var page := -1               # which page of words, -1 before them
var paged := 0.0
var pages: Array = []        # [title, lines]
var over := false            # the card shows
var lights := {}             # aspect: its ball
var lines: Array = []        # node, from, to, when
var crowd: Array = []
var onlookers: Array = []    # people
var trunk: MeshInstance3D
var leaves: MultiMeshInstance3D
var white := 0.0
var was := {}                # how the air was before
var gone := false            # your monster has faded
var strands: Array = []      # the threads: ball, when
var void_: Node3D = null     # what swallows everything
var vast := false            # it has taken everything
var hidden: Array = []       # what was put out of sight
var out := -1.0              # seconds since you left the world, below 0 before that
var globe: Node3D = null     # the world from outside

func _at(a: String) -> Vector3:
	var p: Vector2 = Magic.ASPECTS[a].at
	return FOOT + Vector3(p.x * STEP.x, LOW + (6.0 - p.y) * STEP.y, 0)

func _ready() -> void:
	position = game.world.place.AT
	var place = game.world.place
	was = {"mode": place.env.background_mode, "color": place.env.background_color, "fog": place.env.fog_light_color, "sun": place.sun.light_color, "power": place.sun.light_energy}
	for w in game.wilds: if w.get("trainer") == null: w.reset()
	game.locked = null
	game.speech = {}
	game.toast = {}
	game.spells.clear()
	game.gifts.clear()
	game.aura.clear()
	var h = game.hero
	h.position = place.settle(HERO + place.AT, 0.32)[0]
	h.facing = PI
	h.velocity = Vector3.ZERO
	h.state = "move"
	h.crouched = false
	h.hp = maxf(h.hp, 60.0)
	game.partner.position = place.settle(h.position + Vector3(1.5, 0, 0.4), 0.3)[0]
	game.partner.facing = PI
	game.partner.reeling.clear()
	game.yaw = 0.0
	game.vows.visible = false
	for p in game.vows.solids: game.world.solids.erase(p)
	if how != "new": _grow()
	match how:
		"live": _friends()
		"new": _weave()
		"destroy": _void()
	_words()
	for l in game.giant.lamps: l.visible = false          # the way ends here
	if game.giant.lair and game.giant.lair.visible:       # Vigilia sleeps right where the picture is
		game.giant.lair.visible = false
		hidden.append(game.giant.lair)
	game.sound("round", -4.0, 0.6)

func _ball(at: Vector3, r: float, c: Color, power: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new()
	m.mesh.radius = r
	m.mesh.height = r * 2.0
	m.mesh.radial_segments = 28
	m.mesh.rings = 14
	m.material_override = Looks.shader("glow.gdshader", {"tint": c, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = at
	m.scale = Vector3.ONE * 0.001
	add_child(m)
	return m
func _rod(a: Vector3, b: Vector3, r: float, c: Color, power: float, when: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = CylinderMesh.new()
	m.mesh.top_radius = r
	m.mesh.bottom_radius = r
	m.mesh.height = 1.0
	m.mesh.radial_segments = 8
	m.material_override = Looks.shader("glow.gdshader", {"tint": c, "power": power})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visible = false
	add_child(m)
	lines.append([m, a, b, when])
	return m
## As far as it has grown from a to b.
func _stretch(l: Array, k: float) -> void:
	var m: MeshInstance3D = l[0]
	m.visible = k > 0.01
	if not m.visible: return
	var d: Vector3 = (l[2] - l[1]) * k
	m.position = l[1] + d * 0.5
	m.basis = Basis(Quaternion(Vector3.UP, d.normalized())) * Basis.from_scale(Vector3(1, d.length(), 1))

func _grow() -> void:
	trunk = _rod(FOOT, _at("malkuth"), 0.5, Color("f2dfb0"), 1.0, 0.8)
	for s in [Vector3(-4, 0, 1.6), Vector3(4, 0, 1.2), Vector3(-1.8, 0, 3.4), Vector3(2.4, 0, 3.4)]: _rod(FOOT + Vector3(0, 1.0, 0), FOOT + s, 0.2, Color("f2dfb0"), 0.9, 1.0)
	var i := 0
	for a in Magic.ASPECTS:
		var f: String = game.tree.fate(a)
		var c: Color = Magic.ASPECTS[a].tint
		lights[a] = [_ball(_at(a), 1.1 if f == "planted" else 0.8, c if f == "planted" else Color("4a4252") if f == "destroyed" else c.lerp(Color("8a8794"), 0.75), 1.25 if f == "planted" else 0.8), 1.6 + i * 0.55]
		i += 1
	for p in Magic.PATHS:
		var both: bool = game.tree.fate(p[0]) == "planted" and game.tree.fate(p[1]) == "planted"
		_rod(_at(p[1]), _at(p[0]), 0.15 if both else 0.08, Color("fff0c0") if both else Color("9a94a6"), 1.2 if both else 0.8, maxf(lights[p[0]][1], lights[p[1]][1]) - 0.4)

## Those who came with you stand before the Tree, and it puts out leaves.
func _friends() -> void:
	var q = game.partner
	var all: Array = (q.team + q.box).filter(func(m): return m != q.species).slice(0, 6)
	for i in all.size():
		var m := Monster.new()
		m.species = all[i]
		m.scale = Vector3.ONE * game.Dex.MONSTERS[all[i]].size
		var x: float = [-2.6, 3.6, -4.8, 5.8, -7.2, 8.0][i]
		var p: Vector3 = game.world.place.settle(HERO + Vector3(x, 0, 0.6 - 0.5 * (i / 2)) + game.world.place.AT, 0.4)[0]
		m.position = p - position
		m.rotation.y = PI - 0.05 * x
		m.visible = false
		m.clock = i * 0.7
		add_child(m)
		crowd.append([m, GROWN + 0.6 + 0.55 * i])
	leaves = MultiMeshInstance3D.new()
	leaves.multimesh = MultiMesh.new()
	leaves.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	leaves.multimesh.use_colors = true
	var leaf := SphereMesh.new()
	leaf.radius = 0.32
	leaf.height = 0.2
	leaf.radial_segments = 6
	leaf.rings = 2
	leaves.multimesh.mesh = leaf
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	leaves.multimesh.instance_count = 620
	for i in 620:
		var path: Array = Magic.PATHS[rng.randi_range(0, Magic.PATHS.size() - 1)]
		var p := _at(path[0]).lerp(_at(path[1]), rng.randf()) + Vector3(rng.randfn(0, 0.6), rng.randfn(0, 0.5), rng.randfn(0, 0.7))
		leaves.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf() * 1.4, rng.randf() * TAU, rng.randf() * 1.4)) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.6, 1.3)), p))
		leaves.multimesh.set_instance_color(i, [Color("8fd05a"), Color("b8e07a"), Color("6fb04a"), Color("ffd98a")][rng.randi_range(0, 3)])
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	leaves.material_override = mat
	leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaves.visible = false
	add_child(leaves)

## Not a Tree: from each of the three threads two strands go up, one to the left and one to the right. They cross, lean on each other and open at the top, with a light of mixed colours at the end of each thread that hangs there.
func _weave() -> void:
	var tints: Array = game.vows.TINT.values()
	var bend := func(s: int, way: float, t: float) -> Vector3:
		var a := s * TAU / 3.0 + PI + way * t * TAU * 0.62
		var r := lerpf(5.0, 2.3, smoothstep(0.0, 0.42, t)) + 6.6 * smoothstep(0.38, 1.0, t)
		return FOOT + Vector3(sin(a) * r, 0.3 + 21.0 * t, cos(a) * r)
	var i := 0
	for s in 3:
		strands.append([_ball(bend.call(s, 1.0, 0.0) + Vector3(0, 0.5, 0), 0.75, tints[s], 1.35), 0.8 + 0.5 * s])
		for way in [1.0, -1.0]:
			for k in 18:                                     # a strong strand and a thin one, with rungs between them
				var t := k / 18.0
				var next := (k + 1) / 18.0
				var c: Color = tints[s].lerp(Color.WHITE, 0.3 * t)
				var beside := func(x: float) -> Vector3: return bend.call(s, way, x) + Vector3(0, 1.5 * sin(x * PI) + 0.2, 0)
				var when := 2.4 + 0.32 * k
				_rod(bend.call(s, way, t), bend.call(s, way, next), lerpf(0.42, 0.17, t), c, 1.15, when)
				_rod(beside.call(t), beside.call(next), lerpf(0.16, 0.08, t), c.lerp(Color.WHITE, 0.35), 1.15, when + 0.3)
				if k: _rod(bend.call(s, way, t), beside.call(t), 0.07, Color("fff3d8"), 1.0, when + 0.5)
			for k in 3:                                      # what hangs there
				var from: Vector3 = bend.call(s, way, 0.72 + 0.14 * k)
				var to := from + Vector3(0, -2.2 - 1.3 * ((i * 7) % 4), 0)
				var c: Color = tints[s].lerp(tints[(s + 1 + k % 2) % 3], 0.5)
				_rod(from, to, 0.035, Color("fff3d8"), 1.0, GROWN + 0.2 + 0.28 * i)
				strands.append([_ball(to, 0.42 + 0.12 * (i % 3), c, 1.35), GROWN + 0.9 + 0.28 * i])
				i += 1
	for ring in [[0.42, 9], [1.0, 24]]:                    # where they lean on each other, and the rim
		var all := []
		for k in ring[1]:
			var a: float = k * TAU / ring[1]
			var r: float = Vector2(bend.call(0, 1.0, ring[0]).x - FOOT.x, bend.call(0, 1.0, ring[0]).z - FOOT.z).length()
			all.append(FOOT + Vector3(sin(a) * r, 0.3 + 21.0 * ring[0], cos(a) * r))
		for k in ring[1]: _rod(all[k], all[(k + 1) % ring[1]], 0.10, Color("fff0c0"), 1.2, 2.4 + 0.32 * 18 * ring[0] + 0.05 * k)
	var x := 0
	for f in game.vows.FOLK:                               # those who brought them
		var one = game.vows.Person.new()
		one.who = game.vows.TIED[f]
		add_child(one)
		one.position = Vector3([-6.5, 6.5, 8.6][x], 0, [-181.0, -181.5, -178.5][x])
		one.position = game.world.place.settle(one.position + position, 0.4)[0] - position
		one.rotation.y = atan2(FOOT.x - one.position.x, FOOT.z - one.position.z)
		one.play("Idle", 0.0)
		onlookers.append(one)
		x += 1

## What was there before the Tree. It opens in the heart of it and takes everything.
func _void() -> void:
	void_ = Node3D.new()
	add_child(void_)
	void_.position = _at("tiferet")
	for k in [[1.03, Color("f4f0ff"), 1.3], [1.0, Color("050308"), 1.0]]:
		var m := _ball(Vector3.ZERO, k[0], k[1], k[2])
		m.reparent(void_, false)
		m.position = Vector3.ZERO
		m.scale = Vector3.ONE
	void_.get_child(0).material_override = game.vows.rim()
	void_.visible = false
func _swallow(dt: float) -> void:
	var t := timer - GROWN - 0.4
	void_.visible = t > 0.0 and not vast
	if t <= 0.0: return
	var r := 0.4 + 2.6 * smoothstep(0.0, 1.5, t) + (0.0 if t < 3.0 else pow((t - 3.0) * 1.75, 2.6))
	void_.scale = Vector3.ONE * r
	var eye: Vector3 = game.cam.position - position - void_.position
	var i := 0
	for a in lights:                                      # the lights fall into it
		var go := clampf((t - 0.5 - i * 0.22) / 0.9, 0.0, 1.0)
		lights[a][0].position = _at(a).lerp(void_.position, go * go)
		if go >= 1.0: lights[a][0].visible = false
		i += 1
	for l in lines: if t > 1.6: l[0].visible = false
	if t < 6.0: game.shake(0.05)
	if not vast and r > eye.length() * 0.98:
		vast = true
		_vanish()
		game.sound("end_defeat", -4.0, 0.5)
	if vast and not gone and timer > TURN - 1.0:
		gone = true
		game.fx.puff(game.partner.position + Vector3(0, 0.6, 0), Color("c8c4d8"), 0.4, 12)
		game.partner.visible = false

## The place, and all who are in it, but you.
func _vanish() -> void:
	var all: Array = [game.world.place.town, game.world.place] + game.giant.get_children()
	for n in all: if n != self and n is Node3D and n.visible:
		n.visible = false
		hidden.append(n)

## You leave the world you made, and hold it from outside.
func _step_out() -> void:
	out = 0.0
	white = 1.0
	_vanish()
	for c in crowd: c[0].visible = false
	game.partner.visible = false
	var h = game.hero
	h.facing = 0.35
	var tool: Dictionary = {}
	for s in ["R", "L"]:
		var m := 1.0 if s == "R" else -1.0
		tool[s] = [Vector3(0.34 * m, 1.98, -0.06), Hands.hold(Vector3(0.25 * m, 0.1, -1.0), Vector3(0, -1, 0)), Vector3(m, -0.2, 0.2)]
	h.body.grasp = tool
	h.body.grasp_weight = 1.0
	h.body.hold(false)
	game.arms.styles.posed = true
	globe = Node3D.new()
	add_child(globe)
	globe.position = HERO + Vector3(0, 2.05 + GLOBE, 0)
	var land := func(r: float, p: Vector3, c: String, flat := Vector3.ONE) -> void:
		var m := MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = r
		m.mesh.height = r * 2.0
		m.mesh.radial_segments = 40
		m.mesh.rings = 20
		m.material_override = Looks.toon({"tint": Color(c), "shade": Color(0.52, 0.56, 0.78)}, false)
		m.position = p
		m.scale = flat
		globe.add_child(m)
	land.call(GLOBE, Vector3.ZERO, "5fa8c8")
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 15:                                          # land in the sea, and houses on it
		var way := Vector3(rng.randfn(), rng.randfn() + (1.2 if i < 4 else 0.0), rng.randfn()).normalized()
		var r := rng.randf_range(1.0, 1.9)
		land.call(r, way * (GLOBE - r * 0.80), ["8fc46a", "a8d078", "d8c890", "7fb86a"][i % 4])
		for k in 7:
			var d := (way + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.07).normalized()
			var tall := rng.randf_range(0.10, 0.34)
			var b := MeshInstance3D.new()
			b.mesh = BoxMesh.new()
			b.mesh.size = Vector3(0.11, tall, 0.11)
			b.material_override = Looks.toon({"tint": Color(["fff3dc", "f0b8a0", "c8d8f0", "f4dc98"][k % 4]), "shade": Color(0.60, 0.54, 0.74)}, false)
			globe.add_child(b)
			b.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)), d * (GLOBE + r * 0.17 + tall * 0.4))
	var crown := Node3D.new()                             # the Tree you grew stands on top of it
	globe.add_child(crown)
	crown.position = Vector3(0, GLOBE - 0.25, 0)
	crown.scale = Vector3.ONE * 0.17
	var all: Array = [leaves] + lines.map(func(l): return l[0]) + lights.values().map(func(l): return l[0])
	for n in all:
		var at: Transform3D = n.transform
		at.origin -= FOOT
		n.reparent(crown, false)
		n.transform = at
	lines.clear()
	lights.clear()
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = MultiMesh.new()
	stars.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	stars.multimesh.mesh = SphereMesh.new()
	stars.multimesh.mesh.radius = 0.16
	stars.multimesh.mesh.height = 0.32
	stars.multimesh.mesh.radial_segments = 6
	stars.multimesh.mesh.rings = 3
	stars.multimesh.instance_count = 420
	for i in 420: stars.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.4, 1.5)), HERO + Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * rng.randf_range(60.0, 110.0)))
	stars.material_override = Looks.shader("glow.gdshader", {"tint": Color("fff6e0"), "power": 1.2})
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stars)
	for i in 7:                                           # it hangs on you by threads of light
		var a := i * TAU / 7.0
		var thread := _rod(HERO + Vector3(0, 1.25, 0), globe.position + Vector3(sin(a) * 2.1, -3.7, cos(a) * 2.1), 0.018, Color("ffe9a8"), 1.2, 0.0)
		_stretch(lines[-1], 1.0)
		thread.visible = true
	lines.clear()
	game.sound("end_victory", -6.0, 0.7)

func _outside(dt: float) -> void:
	out += dt
	white = clampf(1.0 - out / 1.8, 0.0, 1.0)
	globe.rotation.y += dt * 0.05

func _words() -> void:
	var tree = game.tree
	for p in TALE[how]: pages.append([Magic.ENDINGS[how].name, p])
	if how == "destroy": return
	var said: Array = Magic.ASPECTS.keys().filter(func(a): return tree.fates.has(a)).map(func(a): return Magic.ASPECTS[a][tree.fate(a)])
	for i in range(0, said.size(), 5): pages.append(["What became of the cities", said.slice(i, i + 5)])
	var left: int = Magic.ASPECTS.size() - said.size()
	if left > 0: pages[-1][1] = pages[-1][1] + ["One aspect was never settled. It stands where the Cataclysm put it." if left == 1 else "%d aspects were never settled. They stand where the Cataclysm put them." % left]
	var friends: Array = FRIENDS.keys().filter(func(f): return tree.stands(f) == "friend").map(func(f): return FRIENDS[f])
	if friends: pages.append(["Those who trusted you", friends])
	if how == "live": pages.append(EXILE)
	if how == "new": pages.append(HEIR)

# ---- while it runs ----
func intent(idle: Dictionary) -> Dictionary:
	if out >= 0.0: return idle
	if how == "new" and timer > GROWN + 2.0 and timer < GROWN + 6.5: idle.move = Vector3(0, 0, -0.5)      # towards what nobody has seen yet
	return idle

func tick(dt: float) -> void:
	timer += dt
	var h = game.hero
	h.safe = 2.0
	for w in game.wilds: if w.get("trainer") == null and w.alive():      # nobody interrupts, or walks through the picture
		if w.fighting(): w.reset()
		w.visible = false
	for l in lines: _stretch(l, smoothstep(0.0, 1.0, (timer - l[3]) / 0.9))
	var fade := 1.0 - smoothstep(GROWN + 1.0, GROWN + 5.0, timer) if how in ["restore", "rule"] else 1.0
	var i := 0
	for a in lights:
		var b: Array = lights[a]
		var k := clampf((timer - b[1]) / 0.5, 0.0, 1.0)
		var s := k * (1.0 + 0.25 * sin(k * PI)) * (1.0 + 0.04 * sin(timer * 2.0 + i))
		if k > 0.0 and timer - dt < b[1]: game.sound("confirm", -8.0, 0.7 + 0.08 * i)
		if how == "rule":                                 # one after the other they come to you
			var go := clampf((timer - GROWN - 0.5 - i * 0.45) / 1.1, 0.0, 1.0)
			b[0].position = _at(a).lerp(h.position - position + Vector3(0, 1.2, 0), go * go)
			s *= 1.0 - 0.96 * go
			if go >= 1.0 and (timer - dt - GROWN - 0.5 - i * 0.45) / 1.1 < 1.0:
				game.fx.ring(h.position + Vector3(0, 0.2, 0), Magic.ASPECTS[a].tint, 2.6)
				game.fx.burst(h.position + Vector3(0, 1.2, 0), Magic.ASPECTS[a].tint, 12, 4.0, 0.1)
				game.sound("tile_ignite", -4.0, 0.7 + 0.07 * i)
				game.shake(0.10)
				if i == 9: b[0].visible = false
		elif how == "restore": s *= fade
		b[0].scale = Vector3.ONE * maxf(s, 0.001)
		i += 1
	for l in lines: if fade < 1.0: l[0].scale *= Vector3(maxf(fade, 0.02), 1, maxf(fade, 0.02))
	if fade <= 0.0: for l in lines: l[0].visible = false
	for o in onlookers: o.animate(dt)
	for c in crowd:
		if out < 0.0 and timer > c[1] and not c[0].visible:
			c[0].visible = true
			c[0].hop = 1.0
			game.fx.puff(c[0].position + position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 8)
			game.sound("turn", -8.0, 1.2)
		if c[0].visible: c[0].animate(dt)
	for s in strands:
		var k := clampf((timer - s[1]) / 0.6, 0.0, 1.0)
		s[0].scale = Vector3.ONE * maxf(k * (1.0 + 0.25 * sin(k * PI)) * (1.0 + 0.04 * sin(timer * 2.0 + s[1])), 0.001)
		if k > 0.0 and timer - dt < s[1]: game.sound("confirm", -10.0, 0.8 + 0.03 * fmod(s[1] * 7.0, 12.0))
	if void_: _swallow(dt)
	if out >= 0.0: _outside(dt)
	if leaves and out < 0.0:
		var k := smoothstep(GROWN + 0.5, GROWN + 5.0, timer)
		leaves.visible = k > 0.0
		leaves.multimesh.visible_instance_count = int(620 * k)
	if how == "restore":
		white = clampf(1.0 - absf(timer - GROWN - 5.6) / 1.6, 0.0, 1.0)
		if not gone and timer > GROWN + 2.4:
			game.fx.burst(game.partner.position + Vector3(randf_range(-0.4, 0.4), 0.3, randf_range(-0.4, 0.4)), Color("fff6d0"), 2, 1.6, 0.09)
			if timer > GROWN + 4.6:
				gone = true
				game.partner.visible = false
				game.fx.puff(game.partner.position + Vector3(0, 0.6, 0), Color("fff6d0"), 0.4, 12)
	_air(smoothstep(GROWN + 1.0, GROWN + 6.0, timer) if how != "restore" else 1.0 if timer > GROWN + 5.6 else 0.0)
	if timer < TURN: return
	if page < 0: _turn()
	if how == "new" and page >= 0 and page < pages.size() and pages[page] == HEIR and h.outfit != "shroud":      # it fits you
		if not "shroud" in h.outfits: h.outfits.append("shroud")
		h.equip("shroud")
		game.fx.ring(h.position + Vector3(0, 0.2, 0), Color("ffb84a"), 2.0)
	paged += dt
	var on: bool = game.bot == null and (Input.is_action_just_pressed("use") or Input.is_action_just_pressed("start") or Input.is_action_just_pressed("attack"))
	if over:
		if on and paged > 0.8 or game.bot and paged > 1.0: _close()
	elif on and paged > 0.5 or paged > (PAGE if out < 0.0 else PAGE * 1.8): _turn()

func _turn() -> void:
	page += 1
	paged = 0.0
	if page < pages.size():
		if pages[page] == EXILE: _step_out()
		return game.sound("hover", -8.0)
	over = true
	if not how in game.tree.seen: game.tree.seen.append(how)
	game.tree._store()
	game.sound("end_victory", -3.0)

func _air(k: float) -> void:
	var place = game.world.place
	var e: Environment = place.env
	if k > 0.0 and e.background_mode != Environment.BG_COLOR:
		e.background_mode = Environment.BG_COLOR
	if k > 0.0: e.background_color = Color("b0b2b8").lerp(WARM[how], k)
	if out >= 0.0: e.background_color = Color("141232")
	e.fog_light_color = Color("141232") if out >= 0.0 else was.fog.lerp(WARM[how], k)
	place.sun.light_color = was.sun.lerp(SUN[how], k)
	place.sun.light_energy = lerpf(was.power, {"restore": 1.5, "rule": 0.75, "live": 1.35, "new": 1.0, "destroy": 0.5}[how], k)

func _close() -> void:
	stop()
	game.hero.safe = 2.0
	game.hero.position = game.world.place.settle(game.world.place.goal(), 0.32)[0]
	game.tell("You stand before the Source again, as before your choice.", 6.0)
	game.giant.ending = null
	queue_free()

## Everything as it was. Also when you leave in the middle.
func stop() -> void:
	var place = game.world.place
	game.partner.visible = true
	for n in hidden: if is_instance_valid(n): n.visible = true
	hidden.clear()
	game.hero.body.grasp = {}
	game.hero.body.grasp_weight = 0.0
	game.hero.body.hold(true)
	game.arms.styles.posed = false
	game.vows.visible = true
	for p in game.vows.solids: if not p in game.world.solids: game.world.solids.append(p)
	for l in game.giant.lamps: l.visible = true
	for w in game.wilds: if w.get("trainer") == null and w.alive(): w.visible = true
	if place == null: return
	place.env.background_mode = was.mode
	place.env.background_color = was.color
	place.env.fog_light_color = was.fog
	place.sun.light_color = was.sun
	place.sun.light_energy = was.power

func film(cam: Camera3D, jolt: Vector3) -> void:
	cam.far = 460.0
	if out >= 0.0:
		var far := smoothstep(0.0, 13.0, out)
		cam.fov = 58.0
		cam.position = position + HERO + Vector3(3.4, 0.9, 5.6).lerp(Vector3(8.0, 2.4, 22.0), far)
		cam.look_at(position + HERO + Vector3(0, 1.0, 0).lerp(Vector3(0, 3.6, 0), far))
		return
	var k := smoothstep(0.0, GROWN, timer)
	var late := smoothstep(GROWN, TURN, timer)
	var a := Vector3(2.4, 2.0, -169.5).lerp(Vector3(0.0, 3.2, -150.0), k)
	var b := Vector3(0, 2.4, -184).lerp(Vector3(0, 13.5, -190), k)
	if how in ["restore", "rule", "destroy"]:                        # back down to you
		a = a.lerp(Vector3(-2.6, 1.3, -180.6) if how == "rule" else Vector3(3.4, 1.7, -170.6), late)
		b = b.lerp(Vector3(0.9, 1.5, -174) if how == "rule" else Vector3(-1.2, 2.6, -184), late)
	else:
		a = a.lerp(Vector3(4.6, 2.4, -153.0), late)
		b = b.lerp(Vector3(-0.6, 9.5, -190), late)
	a.x += 0.35 * sin(timer * 0.12)
	cam.fov = lerpf(62.0, 58.0, k)
	cam.position = position + a
	cam.look_at(position + b + jolt * 0.1)

func title(hud) -> void:
	if white > 0.0: hud.draw_rect(Rect2(Vector2.ZERO, hud.size), Color(1, 0.99, 0.95, white))
	var size: Vector2 = hud.size
	if over:
		var tree = game.tree
		var all: Array = tree.fates.values()
		hud._card(Magic.ENDINGS[how].name, [Magic.ENDINGS[how].note, "", "Aspects planted  %d      Destroyed  %d" % [all.count("planted"), all.count("destroyed")], "Endings seen  %d of %d" % [tree.seen.size(), Magic.ENDINGS.size()], "", "Thank you for playing."], "F: back to before your choice")
		return
	if page < 0 or page >= pages.size():
		return
	var a := clampf(paged * 2.0, 0.0, 1.0)
	var words: Array = pages[page][1]
	var tall := 74.0 + words.size() * 34.0
	hud.draw_rect(Rect2(0, size.y - tall - 46, size.x, tall + 46), Color(0.10, 0.07, 0.12, 0.66))
	hud.say(Vector2(size.x * 0.5, size.y - tall - 2), pages[page][0], 30, Color("ffd45a", a), HORIZONTAL_ALIGNMENT_CENTER)
	for i in words.size(): hud.say(Vector2(size.x * 0.5, size.y - tall + 40 + i * 34), words[i], 22, Color(hud.CREAM, clampf(paged * 2.0 - 0.5 * i, 0.0, 1.0)), HORIZONTAL_ALIGNMENT_CENTER)
	hud.say(Vector2(size.x - 30, size.y - 16), "F  go on", 16, hud.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
