extends SceneTree
## Tries the places of the journey without a screen: whether the way leads from the start to the goal and to everybody, and whether fighting, chests and going on work. Run from the repository root:
##   godot --headless --path godot --script action/check/journey.gd [-- only=salvador,root_road]
## With a screen, add out=C:/pictures for pictures from the way, and light=1 for the light mode. It ends with the number of failed checks.

const Places := preload("res://action/places.gd")
const DT := 1.0 / 60.0
var bad := 0
var g
var hold := {}

func _init() -> void:
	seed(5)
	var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	if o.has("out"): root.size = Vector2i(int(o.get("wide", "960")), int(o.get("wide", "960")) * 9 / 16)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = func(_g): return g._idle().merged(hold, true)
	if o.has("light"): g.trim.set_light(o.light == "1")
	var J = g.Giants["journey"]
	for k in o.only.split(",") if o.has("only") else Places.ALL.keys():
		if g.over: g.over = false
		J.key = k
		J.from_end = false
		var t := Time.get_ticks_msec()
		g.try_giant("journey")
		print("--- %s, ready after %.1f s" % [k, (Time.get_ticks_msec() - t) / 1000.0])
		_walk(k)
		if o.has("out"): await _pictures(k, o.out)
		else:
			_play(k)
			if J.Garrison.holds(Places.ALL[k].scene):
				J.key = k
				J.from_end = false
				g.try_giant("journey")
				_run(0.5)
				_is("when you come back nobody holds it", g.giant.post.guards.is_empty() and g.giant.post.show.cloths.all(func(c): return not c.visible))
	print("%d failed" % bad)
	quit(bad)

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

## The shortest way over the cells of the ground, as places in the scene, round what is shut. Empty when there is none.
func way(from: Vector3, to: Vector3, shut := []) -> Array:
	var f = g.world.place.floor_
	var a: Vector3 = f.stand(from)
	a.x = f.corner.x + (floorf((a.x - f.corner.x) / f.cell) + 0.5) * f.cell      # the middle of a cell
	a.z = f.corner.y + (floorf((a.z - f.corner.y) / f.cell) + 0.5) * f.cell
	var b: Vector3 = f.stand(to)
	var key := func(p: Vector3) -> Vector3i: return Vector3i(floori((p.x - f.corner.x) / f.cell), roundi(p.y * 2.0), floori((p.z - f.corner.y) / f.cell))
	var came := {key.call(a): a}
	var from_ := {}
	var edge := [a]
	var i := 0
	while i < edge.size():
		var p: Vector3 = edge[i]
		i += 1
		if Vector2(p.x - b.x, p.z - b.z).length() < 1.0 and absf(p.y - b.y) < 1.5:
			var out := [p]
			while from_.has(key.call(p)):
				p = from_[key.call(p)]
				out.push_front(p)
			return out
		for s in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var q: Vector3 = p + s * f.cell
			var y: float = f.level(f._at(q), p.y)
			if is_nan(y): continue
			q.y = y
			var c: Vector3i = key.call(q)
			if came.has(c) or shut.any(func(o): return q.y < o.tall and q.y + 1.5 > o.low and Vector2(q.x + 3000.0, q.z).distance_to(o.p) < o.r + 0.32): continue
			came[c] = q
			from_[c] = p
			edge.append(q)
	return []

func _walk(k: String) -> void:
	var p = g.world.place
	var at: Vector3 = p.start() - p.AT
	_is("you begin where the place begins", at.distance_to(p.about.start) < 4.0, at)
	_is("and it ends near its goal", (p.goal() - p.AT).distance_to(p.about.goal) < 6.0, p.goal() - p.AT)
	var w := []
	for l in p.about.get("links", []):                         # as far as where you are carried on, and from there
		w = way(at, l[0])
		_is("you get to what carries you", not w.is_empty())
		g.hero.position = p.floor_.stand(l[0]) + p.AT
		_is("it says where to", g.giant.lends() == l[2], g.giant.lends())
		g.giant.use()
		for i in 200: g.step(DT)
		_is("and it carries you", g.hero.position.distance_to(p.floor_.stand(l[1]) + p.AT) < 4.0, g.hero.position - p.AT)
		at = p.floor_.stand(l[1])
	w = way(at, p.about.goal)
	_is("a way leads through it (%d m)" % (w.size() * p.floor_.cell), not w.is_empty())
	_is("all monsters have a home", g.giant.places.size() == g.giant._wild().size() and g.giant.places.values().all(func(o): return o[0].position.distance_to(p.start()) > 9.0))
	_is("%d chests and %d trainers" % [g.giant.chests.size(), g.giant.here.size()], g.giant.chests.size() == 4 and g.giant.here.size() == Places.ALL[k].get("people", []).size())
	if g.giant.post: _is("and past the post", not way(at, p.about.goal, g.giant.post.solids).is_empty())
	_is("it has its weapons", g.giant.arms.size() == g.giant.Stand.WHERE.get(k, []).size())
	for i in g.giant.arms.size():
		var arms = g.giant.arms[i]
		var s: Vector3 = arms.position - p.AT
		var to := Vector3(sin(arms.rotation.y), 0, cos(arms.rotation.y)) * 1.3
		_is("the %s stands where it was put" % arms.what, s.distance_to(g.giant.Stand.WHERE[k][i][1]) < 1.0, s)
		_is("you get to it", not way(at, s + to).is_empty())
		_is("and past it", not way(at, p.about.goal, [arms.solid]).is_empty())
		_is("nothing else is in its way", g.giant.chests.all(func(c): return c[0].distance_to(arms.position) > 4.0) and g.giant.here.all(func(t): return t.position.distance_to(arms.position) > 4.0) and g.giant.fire.distance_to(arms.position) > 4.0 and (g.giant.post == null or g.giant.post.solids.all(func(o): return Vector2(arms.position.x, arms.position.z).distance_to(o.p) > o.r + 2.0)))
	# the hero walks it, straight from one piece of the way to the next
	var h: Vector3 = at + p.AT
	var others: int = p.first
	p.first = g.world.solids.size()                            # around chests and people you find a way yourself
	var lost := 0
	var jump := 0.0
	var first := []
	for i in w.size():
		for n in 40:
			var to: Vector3 = w[i] + p.AT - h
			to.y = 0.0
			if to.length() < 0.25: break
			var next: Vector3 = p.settle(h + to.limit_length(0.12), 0.32)[0]
			jump = maxf(jump, absf(next.y - h.y))
			h = next
			if n == 39:
				lost += 1
				if first.is_empty(): first = [h - p.AT, w[i], g.giant.chests.map(func(c): return c[0] - p.AT)]
	p.first = others
	if w: _is("somebody can walk it, highest step %.2f m" % jump, lost < 3 + w.size() / 60 and h.distance_to(p.goal()) < 6.0 and jump < 0.7, [lost, h - p.AT, first])

func _run(t: float) -> void: for i in int(t / DT): g.step(DT)

func _play(k: String) -> void:
	var m = g.giant
	var h = g.hero
	_run(1.0)
	var was: Vector3 = h.position
	hold = {"move": Vector3(sin(h.facing), 0, cos(h.facing))}
	_run(1.0)
	hold = {}
	_is("the hero walks", h.position.distance_to(was) > 1.0, h.position - was)
	h.position = g.world.settle(m.chests[0][0] + Vector3(0.9, 0, 0.9), 0.32)[0]
	h.state = "move"
	_run(0.2)
	hold = {"use": true}
	g.step(DT)
	hold = {}
	_is("a chest can be opened", m.chests[0][3], g.usable())
	_run(1.5)
	if m.arms: _arms()
	var first = m.places.values()[0][0]
	h.position = g.world.settle(first.position + Vector3(0, 0, 3.0), 0.32)[0]
	h.safe = 0.0
	first.wake()
	for i in 12: if not (g.in_fight() or h.hp < 100.0): _run(1.0)
	_is("a monster fights you", g.in_fight() or h.hp < 100.0 or m.beaten > 0, first.state)
	for o in m.places.values(): o[0].state = "faint"
	if m.post: _post()
	h.hp = 100.0
	h.state = "move"
	h.position = g.world.place.goal()
	_run(0.3)
	var next: String = m._next(1)
	if next != "":
		_is("the way goes on", g.usable().begins_with("Go on to"), g.usable())
		hold = {"use": true}
		g.step(DT)
		hold = {}
		if k == "blades_road":
			_is("to Mercy", g.giant.species == "mercy")
			_run(0.5)
			_is("where the koi can be reached", g.giant._shore().y > 2.0, g.giant._shore())
			g.hero.position = g.giant._shore()
			_is("which carry you on", g.usable() == "Go on to The backs of the koi", g.usable())
			g.giant.use()
		_is("to %s" % next, g.giant.key == next and g.world.place.key == next)
		_run(0.5)

## The weapons of a city: you take each from its stand and hold it. Without that the stands would be empty in your own game.
func _arms() -> void:
	for s in g.giant.arms:
		g.hero.weapons.erase(s.what)
		g.hero.equip("blade")
		_run(1.5)
		for w in g.wilds: if w.alive(): w.reset()              # nobody may be after you
		g.hero.state = "move"
		g.hero.position = g.world.settle(s.position + Vector3(0.9, 0, 0.9), 0.32)[0]
		_is("the %s can be taken" % s.what, g.usable() == "Take the weapon", g.usable())
		hold = {"use": true}
		g.step(DT)
		hold = {}
		_is("and you hold it", g.hero.weapon == s.what and not s.gear.visible and not s.beam.visible and g.usable() != "Take the weapon", g.hero.weapon)

## The post of a faction: one can pass it, its guards come together, and beating them brings its flags down for good.
func _post() -> void:
	var post = g.giant.post
	var h = g.hero
	var many: int = post.guards.size()
	_is("%d guards of %s stand at the post" % [many, post.who], many >= 4 and post.standing() == many and not post.show.cloths.is_empty())
	_is("each where it was put", post.guards.all(func(w): return w.position.distance_to(w.home) < 0.5 and post.solids.all(func(s): return w.position.y > s.tall or w.position.y + 1.5 < s.low or Vector2(w.position.x, w.position.z).distance_to(s.p) > s.r)))
	h.position = g.world.settle(post.guards[0].position + Vector3(sin(post.guards[0].facing), 0, cos(post.guards[0].facing)) * 4.0, 0.32)[0]
	h.safe = 0.0
	var hurt := 0.0
	var up := 0
	var moves := {}
	for i in 1500:
		h.hp = 100.0
		h.state = "move" if h.state == "down" else h.state
		g.step(DT)
		hurt += maxf(100.0 - h.hp, 0.0)
		up = maxi(up, post.guards.filter(func(w): return w.fighting()).size())
		for w in post.guards: if w.state == "act": moves[w.move] = true
	_is("they fight you together: %d of them, %d damage in 25 s, %s" % [up, roundi(hurt), moves.keys()], up >= mini(many, 3) and hurt > 20.0 and moves.size() > 2, [up, hurt, moves])
	for w in post.guards: w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	_run(3.0)
	_is("beaten, the post falls", post.city in post.fallen, post.guards.map(func(w): return w.state))
	h.hp = 100.0
	h.state = "move"

func _pictures(k: String, out: String) -> void:
	var p = g.world.place
	var w := way(p.start() - p.AT, p.about.links[0][0]) + way(p.about.links[0][1], p.about.goal) if p.about.has("links") else way(p.start() - p.AT, p.about.goal)
	g.hud.visible = false
	root.msaa_3d = Viewport.MSAA_DISABLED
	for i in 4:
		var n := int(w.size() * [0.0, 0.3, 0.6, 0.9][i])
		var at: Vector3 = w[n] + p.AT
		var to: Vector3 = w[mini(n + 45, w.size() - 1)] + p.AT - at
		g.hero.position = g.world.settle(at, 0.32)[0]
		g.hero.facing = atan2(to.x, to.z)
		g.yaw = g.hero.facing + PI
		g.hero.safe = 9.0
		g.partner.position = g.world.settle(at + Vector3(1.2, 0, 0.5), 0.3)[0]
		g.dark = 0.0
		_run(0.5)
		await process_frame
		g.step(DT)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%d.png" % [out, k, i])
		print("%s %d: %.2f M triangles, %.2f M in shadows, %d draws, %d MB of video memory" % [k, i, root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1e6])
