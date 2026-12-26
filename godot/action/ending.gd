extends Node3D
## How the story ends, before the Source in the impossible city: the Tree grows out of the Seed with what you planted, then the world becomes what you chose. After that come the lines about what each city became, and a card.
## You are then back where you were before the choice, so that you can see the others too. journey.gd starts it with finish() and hands its camera and screen over meanwhile.

const Magic := preload("res://action/tree.gd")
const Looks := preload("res://showcase/looks.gd")
const Monster := preload("res://showcase/monster.gd")
const HERO := Vector3(0, 0.4, -176)       # on the square, before the steps
const FOOT := Vector3(0, 0, -190)
const STEP := Vector2(6.0, 3.7)
const LOW := 4.5             # how high the Kingdom hangs
const GROWN := 8.5           # seconds until the Tree stands
const TURN := 17.5           # and until the words begin
const PAGE := 9.0            # how long a page stays, if you do not go on yourself
const WARM := {"restore": Color("bfe0f5"), "rule": Color("4a1f2c"), "live": Color("dfeec0"), "new": Color("8f7fd0")}      # the air afterwards
const SUN := {"restore": Color("fff0d0"), "rule": Color("ff9a7a"), "live": Color("fff2b8"), "new": Color("d8c8ff")}
const TALE := {
	"restore": [["The Tree closes, and with it the door through which the magic came.", "Atoms, tides and seasons do again what they did before.", "The monsters fade like breath on a window. Yours looks at you to the very last.", "The world is safe, and very quiet. You remember all of their names."]],
	"rule": [["You do not mend the Tree. You take what is left of it.", "Ten lights go out, one after the other, and all of them go on again in you.", "The factions lay down their flags. Nobody dares to raise another one.", "The one who was sent away for a little magic now holds all of it."]],
	"live": [["The Tree takes root, and nobody owns it.", "In the cities, doors are built in two sizes.", "Children learn to read, to swim, and to ask a monster its name.", "It is not the old world. It is one with room for everybody who is here."]],
	"new": [["You plant what you have, and leave the gaps open.", "The Tree grows around them. Nobody has ever drawn one like it.", "Some things are missing, and people will have to be them for each other.", "It was broken by people. It is being made by people, too."]]}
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
var extra: Array = []        # what belongs to one ending only: node, when, size
var crowd: Array = []
var trunk: MeshInstance3D
var leaves: MultiMeshInstance3D
var white := 0.0
var was := {}                # how the air was before
var gone := false            # your monster has faded
var held := false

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
	_grow()
	match how:
		"live": _friends()
		"new": _strange()
	_words()
	for l in game.giant.lamps: l.visible = false          # the way ends here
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
		if how == "new" and "destroyed" in [game.tree.fate(p[0]), game.tree.fate(p[1])]: continue      # the gaps stay open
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

## New limbs where no drawing has any: from each light you planted, out into the open, with small lights in the mixed colours of two of them.
func _strange() -> void:
	var mine: Array = Magic.ASPECTS.keys().filter(func(a): return game.tree.fate(a) == "planted")
	if mine.is_empty(): mine = ["malkuth"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(mine)
	for i in 11:
		var a: String = mine[i % mine.size()]
		var b: String = mine[(i * 3 + 1) % mine.size()]
		var from := _at(a)
		var side := -1.0 if i % 2 else 1.0
		var to := from + Vector3(side * rng.randf_range(3.0, 7.5), rng.randf_range(1.2, 5.0), rng.randf_range(-2.4, 3.0))
		var bend := from.lerp(to, 0.5) + Vector3(0, -rng.randf_range(0.5, 1.4), 0)
		var c: Color = Magic.ASPECTS[a].tint.lerp(Magic.ASPECTS[b].tint, 0.5)
		var when := GROWN + 0.3 + i * 0.45
		_rod(from, bend, 0.12, c, 1.1, when)
		_rod(bend, to, 0.09, c, 1.1, when + 0.6)
		extra.append([_ball(to, rng.randf_range(0.35, 0.7), c, 1.3), when + 1.1])

func _words() -> void:
	var tree = game.tree
	for p in TALE[how]: pages.append([Magic.ENDINGS[how].name, p])
	var said: Array = Magic.ASPECTS.keys().filter(func(a): return tree.fates.has(a)).map(func(a): return Magic.ASPECTS[a][tree.fate(a)])
	for i in range(0, said.size(), 5): pages.append(["What became of the cities", said.slice(i, i + 5)])
	var left: int = Magic.ASPECTS.size() - said.size()
	if left > 0: pages[-1][1] = pages[-1][1] + ["One aspect was never settled. It stands where the Cataclysm put it." if left == 1 else "%d aspects were never settled. They stand where the Cataclysm put them." % left]
	var friends: Array = FRIENDS.keys().filter(func(f): return tree.stands(f) == "friend").map(func(f): return FRIENDS[f])
	if friends: pages.append(["Those who trusted you", friends])

# ---- while it runs ----
func intent(idle: Dictionary) -> Dictionary:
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
	for e in extra:
		var k := clampf((timer - e[1]) / 0.5, 0.0, 1.0)
		e[0].scale = Vector3.ONE * maxf(k * (1.0 + 0.06 * sin(timer * 2.4 + e[1])), 0.001)
	for c in crowd:
		if timer > c[1] and not c[0].visible:
			c[0].visible = true
			c[0].hop = 1.0
			game.fx.puff(c[0].position + position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 8)
			game.sound("turn", -8.0, 1.2)
		if c[0].visible: c[0].animate(dt)
	if leaves:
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
	paged += dt
	var on: bool = game.bot == null and (Input.is_action_just_pressed("use") or Input.is_action_just_pressed("start") or Input.is_action_just_pressed("attack"))
	if over:
		if on and paged > 0.8 or game.bot and paged > 1.0: _close()
	elif on and paged > 0.5 or paged > PAGE: _turn()

func _turn() -> void:
	page += 1
	paged = 0.0
	if page < pages.size(): return game.sound("hover", -8.0)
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
	e.fog_light_color = was.fog.lerp(WARM[how], k)
	place.sun.light_color = was.sun.lerp(SUN[how], k)
	place.sun.light_energy = lerpf(was.power, {"restore": 1.5, "rule": 0.75, "live": 1.35, "new": 1.0}[how], k)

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
	var k := smoothstep(0.0, GROWN, timer)
	var late := smoothstep(GROWN, TURN, timer)
	var a := Vector3(2.4, 2.0, -169.5).lerp(Vector3(0.0, 3.2, -150.0), k)
	var b := Vector3(0, 2.4, -184).lerp(Vector3(0, 13.5, -190), k)
	if how in ["restore", "rule"]:                        # back down to you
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
