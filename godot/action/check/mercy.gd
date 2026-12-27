extends SceneTree
## Tries the city of Mercy without a screen: whether you can walk from the bridge to every part of it, and its drops of light, chests and monsters. Run from the repository root:
##   godot --headless --path godot --script action/check/mercy.gd [-- only=walk|rest|post]
## Prints one line for each check and ends with the number that failed.

const Willow := preload("res://action/willow.gd")
const DT := 1.0 / 60.0
const GRID := 1.5            # metres between the places that are tried
var bad := 0
var g
var hold := {}

func _init() -> void:
	seed(5)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = func(_g): return g._idle().merged(hold, true)
	var only := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.substr(5)
	g.try_giant("mercy")
	_is("you begin on the bridge", g.hero.position.distance_to(Willow.START) < 1.0, g.hero.position)
	if only in ["", "walk"]: _walk()
	if only in ["", "rest"]: _rest()
	if only in ["", "post"]: _post()
	print("%d failed" % bad)
	quit(bad)

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _key(p: Vector3) -> Vector3i: return Vector3i(roundi(p.x / GRID), roundi(p.y / 3.0), roundi(p.z / GRID))

## From the bridge in small steps to wherever that leads.
func _walk() -> void:
	var w = g.world.willow
	for s in g.giant.arms: w.unblock(s.solid)          # around the stands you find a way yourself; without it the same places are tried as ever
	var seen := {}
	var edge := [Willow.START]
	seen[_key(edge[0])] = edge[0]
	var jump := 0.0
	while not edge.is_empty():
		var from: Vector3 = edge.pop_back()
		for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
			var p := from
			for i in 5:
				var q: Vector3 = w.settle(p + d * GRID / 5.0, 0.32)[0]
				if absf(q.y - p.y) > jump:
					jump = absf(q.y - p.y)
					if jump > 1.0: print("    from ", p - Willow.AT, " to ", q - Willow.AT)
				p = q
			var k := _key(p)
			if seen.has(k): continue
			seen[k] = p
			edge.append(p)
	for s in g.giant.arms: w.block(s.solid)
	print("places reached: %d, highest step %.2f m" % [seen.size(), jump])
	_is("no step is higher than a leg", jump <= 1.01, jump)
	var near := func(to: Vector3, far: float) -> bool:
		for k in seen: if seen[k].distance_to(to) < far: return true
		return false
	var tree := Willow.AT + Willow.TREE
	_is("the square", near.call(Willow.AT + Willow.SQUARE, 2.0))
	for t: Array in [[188.0, 3.0], [157.0, 3.0], [134.5, 11.0], [100.0, 11.0], [95.0, 20.0], [64.0, 20.0], [58.0, 29.0]]:
		var missing := []
		for i in 36:
			var a := i * TAU / 36.0
			if not near.call(tree + Vector3(sin(a) * t[0], t[1], cos(a) * t[0]), 9.0): missing.append(i * 10)
		_is("the ring %d m from the trunk, %d m up" % [t[0], t[1]], missing.is_empty(), "not reached at degrees %s" % [missing])
	var up: Vector3 = w.settle(Willow.AT + w.walks[-1][0], 0.32)[0]      # goes up the flight by itself, and says where it is stuck
	for s: Array in w.walks: if absf(s[0].y - 29.0) < 0.1: up = Willow.AT + s[0]
	for i in 220:
		var way: Vector3 = (Willow.AT + Willow.step(Willow.SPIRAL.x) - up) * Vector3(1, 0, 1)
		if way.length() > 0.4: up = w.settle(up + way.normalized() * 0.2, 0.32)[0]
	_is("up the flight", up.distance_to(Willow.AT + Willow.step(Willow.SPIRAL.x)) < 1.0, up - Willow.AT)
	for i in [20, 30, 40, 50, 55]: _is("step %d round the trunk" % i, near.call(Willow.AT + Willow.step(i), 1.6))
	for p in w.porches: _is("before the hanging house at %d m" % p.y, near.call(Willow.AT + p, 2.0))
	_is("the lookout at %d m" % w.lookout.y, near.call(Willow.AT + w.lookout, 2.0))
	_is("the shore from which the koi leave", near.call(g.giant._shore(), 2.0), g.giant._shore() - Willow.AT)
	for c in g.giant.chests: _is("the chest at %d m" % c[0].y, near.call(c[0], 1.7))
	for s in g.giant.arms: _is("the %s" % s.what, near.call(s.position, 2.0), s.position - Willow.AT)
	for m in g.giant.places: _is("the home of %s" % m, near.call(g.giant.places[m][0].position, 2.5))
	# nobody ends up in the air or under the ground
	var off := 0
	for k in seen: if not _stands(seen[k]):
		off += 1
		if off < 6: print("    in the air: ", seen[k] - Willow.AT, " over ", w.height(Vector2(seen[k].x, seen[k].z)))
	_is("everybody stands on something", off == 0, off)

func _stands(p: Vector3) -> bool:
	var w = g.world.willow
	for d in [Vector2.ZERO, Vector2(0.3, 0), Vector2(-0.3, 0), Vector2(0, 0.3), Vector2(0, -0.3)]: if absf(w.height(Vector2(p.x, p.z) + d) - p.y) < 0.4: return true
	for s: Array in w.walks:
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var l := p - Willow.AT
		var ab := Vector2(b.x - a.x, b.z - a.z)
		var t := clampf((Vector2(l.x - a.x, l.z - a.z)).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var c := a.lerp(b, t)
		if absf(c.y - l.y) < 0.4 and Vector2(c.x - l.x, c.z - l.z).length() <= s[2] + 0.1: return true
	return false

func _run(t: float) -> void: for i in int(t / DT): g.step(DT)

func _rest() -> void:
	var m = g.giant
	var h = g.hero
	_run(1.0)
	hold = {"move": Vector3(0, 0, -1)}
	_run(3.0)
	hold = {}
	_is("the hero walks", h.position.z < Willow.START.z - 6.0, h.position)
	h.hp = 50.0
	m._drop()
	_is("a drop falls", m.drops.size() > 0)
	if m.drops: h.position = m.drops[0][1]
	_run(6.0)
	_is("it heals", h.hp > 60.0, h.hp)
	_is("an animal of light follows", m.school.size() > 0 and m.school[0].position.distance_to(h.position) < 5.0)
	for w in g.wilds: w.position.y += 0.0
	for c in m.chests:
		for k in m.places: m.places[k][0].state = "calm" if m.places[k][0].state != "faint" else "faint"
		h.position = g.world.settle(c[0] + Basis(Vector3.UP, 0.0) * Vector3(0, 0, 1.2), 0.32)[0]
		h.state = "move"
	h.position = g.world.settle(m.chests[4][0] + Vector3(0.9, 0, 0.9), 0.32)[0]
	h.state = "move"
	_run(0.3)
	_is("the chest at the top can be opened", g.usable() == "Open the chest", g.usable())
	hold = {"use": true}
	g.step(DT)
	hold = {}
	_is("and it is open", m.chests[4][3])
	_run(1.5)
	for s in m.arms:
		h.position = g.world.settle(s.position + Vector3(0.9, 0, 0.9), 0.32)[0]
		_run(0.3)
		_is("the %s can be taken" % s.what, g.usable() == "Take the weapon", g.usable())
		hold = {"use": true}
		g.step(DT)
		hold = {}
		_is("and you hold it", h.weapon == s.what and not s.gear.visible, h.weapon)
		_run(1.5)
	h.position = g.world.settle(m.SIGN + Vector3(0, 0, 1.5), 0.32)[0]
	_run(0.5)
	_is("monsters are swapped at the sign", g.usable() == "Swap your monsters", g.usable())
	h.position = m.places["varalti"][0].position + Vector3(0, 0, 4.0)
	h.position = g.world.settle(h.position, 0.32)[0]
	h.safe = 0.0
	_run(8.0)
	_is("a monster fights you", g.in_fight() or h.hp < 100.0 or m.beaten > 0)
	g.over = false
	g.wake_up()
	_run(0.5)
	_is("you can start again", g.giant.species == "mercy" and g.hero.position.distance_to(Willow.START) < 2.0, g.hero.position)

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
