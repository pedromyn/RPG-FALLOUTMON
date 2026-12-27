extends RefCounted
## The blows of monsters. A blow close by is an edge that passes through its mark in a few steps and hits only whom it reaches; it leaves a trail, and what it does to you is felt.

const Dex := preload("res://action/dex.gd")
const SWEEP := 0.11           # seconds a cut takes
const FALL := 0.09            # a blow from above, until it lands
const SPREAD := 0.10          # and until its shock has run through the mark
const ARC := 2.0              # how far to each side a cut reaches
const FINE := 3               # steps in one step of the game
const NEAR := 3.4             # a mark further off than this is not hit with claws
const GRAVE := 22.0           # from this damage on, a blow leaves streaks on the screen
const PEOPLE := Color("ff5a4a")
## Blows that come down instead of across, and those that go all the way round. The rest cut.
const DOWN := ["maul", "slam", "tub", "stamp", "butt", "clip", "peck", "trunk", "belly", "flop", "kneel", "clap", "oompah", "kick", "hands", "knock", "claws", "stomp", "bash", "halves", "fists", "embrace", "applause"]
const ACROSS := ["swipe", "sweep", "cuts", "flash", "claw", "coat", "mitt", "legs", "tray", "halberd", "sabre", "gate", "snap", "hooves", "rake", "stab"]      # close by, like the other two
const ROUND := ["whirl", "twirl", "scarf", "tentacles", "vow", "staff", "gust"]
const CLAWED := ["delfang", "cobblekit", "leossada", "camaleobo", "trilobo", "raposiris", "guaxinistro", "mordogosta", "ratola", "mapinguard", "atrilebre"]

var game
var live: Array = []          # blows on their way
var turn := 1.0               # one cut from the left, the next from the right
var by = null                 # whose blow lands just now

## How much sooner such a blow starts, so that it arrives when its mark is full and not after.
func early(move: String) -> float: return 0.06 if move in ACROSS else 0.09 if move in DOWN or move in ROUND else 0.0

func tint(w) -> Color: return Dex.TINT.get(w.kind.get("type", ""), PEOPLE)

## Starts a blow on the circle at p. hit gets whoever it reaches, once each. Whoever rolls through is let go.
func strike(w, p: Vector3, size: float, hit: Callable) -> void:
	var d: Vector3 = p - w.position
	d.y = 0
	var how := "now"
	if w.state == "act" and d.length() < NEAR:
		if w.move in ROUND: how = "round"
		elif d.length() < 0.4: how = "shock"                  # it lands there itself
		elif w.move in DOWN: how = "down"
		else: how = "cut"
	if w.radius > 2.0: how = "now"                      # the crab brings its own claw down
	if how == "now":
		for who in _within(w, p, size): hit.call(who)
		return
	turn = -turn
	live.append({"w": w, "p": p, "from": w.position, "way": d.normalized() if d.length() > 0.4 else w.forward(), "far": d.length(), "size": size, "hit": hit, "how": how, "t": 0.0, "met": [], "turn": turn, "move": w.move, "fell": how == "shock"})
	if how == "shock": _shock(live[-1])

func _within(w, p: Vector3, size: float) -> Array:
	return game.targets(w).filter(func(who): return absf(who.position.y - p.y) <= 2.8 and Vector2(who.position.x - p.x, who.position.z - p.z).length() < size + _wide(who))
func _wide(who) -> float: return 0.15 if who == game.hero else who.radius

func tick(dt: float) -> void:
	for w in game.wilds:
		if w.get("was") == null or w.get("giant"): continue      # Rook has a sword of his own
		if w.state == "act" and w.alive(): comet(w, w.was, dt)
		w.was = w.position
	for s in live.duplicate():
		if not is_instance_valid(s.w) or not s.w.alive() or s.w.state == "stunned":      # knocked out of its blow
			live.erase(s)
			continue
		for k in FINE:
			var was: float = s.t
			s.t += dt / FINE
			var late := dt * (1.0 - (k + 1.0) / FINE)
			if s.how in ["cut", "round"]: _cut(s, was, late)
			else: _fall(s, was, late)
		if s.t >= (SWEEP if s.how == "cut" else SWEEP * 1.8 if s.how == "round" else FALL + SPREAD if s.how == "down" else SPREAD): live.erase(s)

func _ease(x: float) -> float: return smoothstep(0.0, 1.0, pow(clampf(x, 0.0, 1.0), 0.75))

func _cut(s: Dictionary, was: float, late: float) -> void:
	var round_: bool = s.how == "round"
	var time := SWEEP * 1.8 if round_ else SWEEP
	var side: float = PI if round_ else ARC
	var a: float = lerpf(-side, side, _ease(was / time)) * s.turn
	var b: float = lerpf(-side, side, _ease(s.t / time)) * s.turn
	var reach: float = s.far + s.size
	for who in _within(s.w, s.p, s.size):
		if who in s.met: continue
		var to := Vector2(who.position.x - s.from.x, who.position.z - s.from.z)
		var way := Vector2(s.way.x, s.way.z)
		# the angle at which the edge meets them, and how much of it their width covers
		var at := -way.angle_to(to)
		var slack := atan2(_wide(who) + 0.12, maxf(to.length(), 0.05))
		if to.length() < 0.35 or at + slack >= minf(a, b) and at - slack <= maxf(a, b): _reach(s, who)
	var dir: Vector3 = s.way.rotated(Vector3.UP, b)
	var tall: float = s.w.middle()
	var high := lerpf(tall * 1.5, tall * 0.55, s.t / time) if not round_ else tall
	reach = s.far + s.size * 0.55                             # the light stays a little inside, or it covers the screen
	var tip: Vector3 = s.from + dir * reach + Vector3(0, high, 0)
	var root: Vector3 = s.from + dir * reach * 0.45 + Vector3(0, high, 0)
	if s.w.base in CLAWED:
		for k in 3: game.fx.swing(root + Vector3(0, 0.30 * (k - 1), 0), tip + Vector3(0, 0.34 * (k - 1), 0) - dir * 0.18 * absf(k - 1), tint(s.w), s.w, late, 1 + k, 0.45)
	else: game.fx.swing(root, tip, tint(s.w), s.w, late, 1)

func _fall(s: Dictionary, was: float, late: float) -> void:
	var tall: float = s.w.middle()
	if not s.fell:
		var a := lerpf(2.3, 0.0, _ease(s.t / FALL))            # from behind its back, over it, to the ground
		var arm: float = s.far + s.size * 0.35
		var dir: Vector3 = s.way * cos(a) + Vector3.UP * sin(a)
		var low := lerpf(tall, 0.15, _ease(s.t / FALL))
		var root: Vector3 = s.from + Vector3(0, low, 0)
		if s.w.base in CLAWED:
			var side: Vector3 = s.way.cross(Vector3.UP)
			for k in 3: game.fx.swing(root + dir * arm * 0.35 + side * 0.28 * (k - 1), root + dir * arm + side * 0.40 * (k - 1), tint(s.w), s.w, late, 1 + k, 0.45)
		else: game.fx.swing(root + dir * arm * 0.35, root + dir * arm, tint(s.w), s.w, late, 1)
		if s.t < FALL: return
		s.fell = true
		_shock(s)
	var front: float = s.size * clampf((s.t - (FALL if s.how == "down" else 0.0)) / SPREAD, 0.35, 1.0)
	for who in _within(s.w, s.p, front): if not who in s.met: _reach(s, who)

func _reach(s: Dictionary, who) -> void:
	s.met.append(who)
	s.hit.call(who)

func _shock(s: Dictionary) -> void:
	var p: Vector3 = s.p + Vector3(0, 0.12, 0)
	game.fx.star(p + Vector3(0, 0.25, 0), tint(s.w), 0.9 + 0.35 * s.size)
	if p.distance_to(game.hero.position) < 16.0: game.fx.crack(s.p, s.size, tint(s.w))

## Did it touch h on the way from `was` to where it is? For those who run or fly into you.
func passes(w, was: Vector3, h, wide: float) -> bool:
	if absf(h.position.y - w.position.y) > 2.8: return false
	var p := Vector2(h.position.x, h.position.z)
	return Geometry2D.get_closest_point_to_segment(p, Vector2(was.x, was.z), Vector2(w.position.x, w.position.z)).distance_to(p) < wide

## The light that a body drags behind it when it runs or leaps at you: a comet, pointed at the end.
func comet(w, was: Vector3, dt: float) -> void:
	var gone: Vector3 = w.position - was
	gone.y = 0
	var speed := gone.length() / maxf(dt, 0.001)
	if speed < 7.5 or speed > 45.0: return                   # it walks, or it was put somewhere else
	var mid: Vector3 = w.position + Vector3(0, w.middle() + w.body.position.y, 0)
	var up := Vector3(0, w.middle() * 0.8, 0)
	for k in 2: game.fx.swing(mid + up * [1, -1][k], mid, tint(w), w, 0.0, 5 + k)      # white in the middle, coloured outwards

## Light runs together where the blow will come from, and flashes once just before it does.
func gather(w, time: float) -> void:
	if w.position.distance_to(game.hero.position) > 15.0 or not w.visible: return
	var id: int = w.get_instance_id()                         # it may be gone before the light is
	var at := func() -> Vector3:
		var o = instance_from_id(id)
		return o.position + o.forward() * (o.radius + 0.15) + Vector3(0, o.middle() * 1.15, 0) if o else Vector3.DOWN * 50.0
	var c := tint(w)
	game.fx.gather(at, c, time)
	game.later(maxf(time - 0.13, 0.05), func():
		var o = instance_from_id(id)
		if o and o.state == "wind": game.fx.star(at.call(), c.lerp(Color.WHITE, 0.35), 0.75))

## You were hit. The heavier the blow, the longer everything holds.
func land(who, damage: float, push: Vector3) -> void:
	var power := clampf(damage / 28.0, 0.15, 1.0)
	var w = by if by and is_instance_valid(by) else null
	var way := push.normalized()
	var p: Vector3 = who.position + Vector3(0, 1.1, 0) - way * 0.25
	var c: Color = tint(w) if w else PEOPLE
	game.freeze(0.06 + 0.08 * power)
	game.strokes.tremble(who, 0.5 + 0.6 * power)
	game.shake(0.34 + 0.34 * power)
	game.punch = maxf(game.punch, power * 0.8)
	game.fx.star(p, c, 0.7 + 1.0 * power)
	if power < 0.5: return
	for k in 7:                                               # it goes right through you
		var to := (way + Vector3(randf_range(-0.55, 0.55), randf_range(-0.25, 0.55), randf_range(-0.55, 0.55))).normalized()
		game.fx.beam(p + to * 0.3, p + to * randf_range(0.9, 2.1), c.lerp(Color.WHITE, 0.4), 0.06)
	if damage >= GRAVE: game.strokes.frame(p)

## A blow of your own monster.
func helped(w, way: Vector3, damage: float, big: bool) -> void:
	var p: Vector3 = w.position + Vector3(0, minf(w.middle(), 1.2), 0) - way * w.radius * 0.6
	var c: Color = tint(game.partner)
	game.strokes.tremble(w, 0.9 if big else 0.4)
	if not big: return game.fx.star(p, c, 0.6)
	game.freeze(0.09)
	game.impact(p, way, clampf(damage / 30.0, 0.35, 0.9), c)
	if damage >= GRAVE: game.strokes.frame(p)

func clear() -> void: live.clear()
