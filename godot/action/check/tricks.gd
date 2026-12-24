extends SceneTree
## Tries every attack and special of the nine workers of Act 2, without a screen. Run from the repository root:
##   godot --headless --path godot --script action/check/tricks.gd [-- only=wild|help|yard]
## Prints one line for each check and ends with the number that failed.

const Wild := preload("res://action/wild.gd")
const Tricks := preload("res://action/tricks.gd")
const Field := preload("res://action/field.gd")
const DT := 1.0 / 60.0
## Each attack and how far you stand from it.
const MOVES := {"tabuleira": {"tray": 1.8, "oil": 5.5}, "varalti": {"whip": 2.4, "line": 6.0}, "mordogosta": {"claw": 2.2, "dish": 5.5}, "guaxinistro": {"coat": 2.0, "vials": 5.5}, "acendelume": {"scarf": 2.0, "street": 5.5},
	"ratola": {"mitt": 2.0, "hats": 5.0}, "raposiris": {"bound": 3.5, "colours": 6.0}, "postigo": {"hands": 2.4, "knock": 5.5, "stairs": 5.6}, "fotocorvo": {"legs": 2.0, "photo": 5.0}}
var bad := 0
var g
var hold := {}
var mine: Array = []         # the monsters of this check

func _init() -> void:
	seed(7)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.bot = func(_g): return g._idle().merged(hold, true)
	var only := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.substr(5)
	g.try_giant("yard")
	for m in g.giant.places: g.giant._remove(g.giant.places[m][0])
	g.giant.places.clear()
	if only in ["", "wild"]: _wilds()
	if only in ["", "help"]: _helps()
	if only in ["", "yard"]: _yard()
	print("%d failed" % bad)
	quit(bad)

func _is(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])

func _run(t: float) -> void: for i in int(t / DT): g.step(DT)

func _foe(m: String, far: float, lv := 1):
	for w in mine:
		g.wilds.erase(w)
		w.queue_free()
	mine.clear()
	g.tricks.clear()
	g.fires.clear()
	g.delayed.clear()
	var h = g.hero
	h.position = Field.AT
	h.facing = PI
	h.hp = 100.0
	h.safe = 0.0
	h.shield = 0.0
	h.stamina = 100.0
	h.state = "move"
	h.velocity = Vector3.ZERO
	g.over = false
	g.still = 0.0
	g.slow = 0.0
	g.partner.position = Field.AT + Vector3(0, 0, 9)
	g.partner.spit = 99.0
	g.partner.dash = 0.0
	g.partner.aiming = 0.0
	return _add(m, Field.AT + Vector3(0, 0, -far), lv)

func _add(m: String, p: Vector3, lv := 1):
	var w := Wild.new()
	w.game = g
	w.species = m
	w.lv = lv
	w.position = p
	w.route = [p]
	g.add_child(w)
	g.wilds.append(w)
	mine.append(w)
	w.notice = 1.0
	w._enter("chase")
	w.choice = 99.0
	w.cooldown = 99.0
	return w

## Lets it make this attack. Chance decides between some of them, so it may take a few tries.
func _begin(w, move: String, far: float) -> bool:
	for i in 60:
		w._clear_marks()
		w._wind_up(far)
		if w.move == move: return true
	return false

func _wilds() -> void:
	g.partner.call_out("raposiris")
	for m in MOVES: for move in MOVES[m]:
		var far: float = MOVES[m][move]
		var w = _foe(m, far)
		_is("%s: %s begins" % [m, move], _begin(w, move, far))
		if move == "hats": w.count = 0
		var t := 0.0
		var least := 100.0
		var film := false
		var pulled := far
		while t < 7.0:
			if move != "dish" and w.state == "chase": w.cooldown = 99.0
			g.partner.spit = 99.0
			g.step(DT)
			t += DT
			least = minf(least, g.hero.hp)
			film = film or g.tricks.copying > 0.0
			pulled = minf(pulled, w.position.distance_to(g.hero.position))
		_is("   hits you when you stand there", least < 100.0 and least > 30.0, least)
		print("   it took %d" % roundi(100.0 - least))
		_is("   and is over", w.state in ["chase", "tired"] and w.visible and w.body.visible and not w.absent and not w.tricked and g.tricks.hats.is_empty() and g.tricks.small.is_empty(), [w.state, w.absent, w.tricked])
		if move == "photo": _is("   leaves a copy of you", film)
		if move == "line": _is("   brings you closer", pulled < 2.6, pulled)
	# getting away
	var w = _foe("fotocorvo", 5.0)
	_begin(w, "photo", 5.0)
	g.hero.facing = 0.0
	_run(1.3)
	_is("looking away spares you the picture", g.hero.hp == 100.0 and g.tricks.slow == 0.0, g.hero.hp)
	w = _foe("mordogosta", 5.5)
	_begin(w, "dish", 5.5)
	_run(1.2)
	var many: int = g.tricks.small.size()
	for i in 80:
		hold = {"attack": i % 20 == 0}
		g.step(DT)
	hold = {}
	_is("a swing gets rid of the small lobsters", many == 3 and g.tricks.small.size() < many, [many, g.tricks.small.size()])
	w = _foe("ratola", 5.0)
	_begin(w, "hats", 5.0)
	_run(1.0)
	var wrong: Array = g.tricks.hats.filter(func(h): return not h.full)
	_is("three hats, one rat", g.tricks.hats.size() == 3 and wrong.size() == 2 and not w.body.visible)
	w.hurt(5.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	g.step(DT)
	_is("hitting the right hat stuns it", w.state == "stunned" and w.body.visible and g.tricks.hats.is_empty(), [w.state, w.body.visible, g.tricks.hats.size()])
	w = _foe("postigo", 5.5)
	_begin(w, "knock", 5.5)
	_run(1.0)
	_is("nobody is at the door", not w.alive() and not w.body.visible)
	_run(1.6)
	_is("then it is behind you", w.body.visible and g.hero.forward().dot((w.position - g.hero.position).normalized()) < -0.8, w.position - g.hero.position)
	w = _foe("postigo", 5.5)
	_begin(w, "knock", 5.5)
	_run(0.8)
	w.reset()
	_is("sent home in the middle of it, it is whole again", w.alive() and w.body.visible)
	w = _foe("guaxinistro", 2.0)
	g.hero.hp = 3.0
	g.tricks.poison(g.hero)
	w.out = true
	_run(6.0)
	_is("poison alone does not knock you out", g.hero.hp >= 1.0 and g.hero.state != "down" and g.tricks.sick == 0.0, g.hero.hp)
	for m in Tricks.ALL:
		w = _foe(m, 3.0, 2)
		w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		_is("%s can be caught: %d%%" % [m, roundi(w.chance() * 100.0)], w.catchable() and (w.chance() < 0.25) == (m in ["postigo", "fotocorvo"]), [w.state, w.chance()])

func _helps() -> void:
	for m in Tricks.ALL:
		for big in [false, true]:
			var w = _foe("sodger", 4.0, 2)
			var others := [_add("sodger", Field.AT + Vector3(1.6, 0, -4.6), 2), _add("sodger", Field.AT + Vector3(-1.6, 0, -4.6), 2)]
			for o in others + [w]: o.hp = 900.0
			g.partner.swap = 0.0
			if not m in g.partner.team:
				g.partner.leave(g.partner.team[-1])
				g.partner.take(m)
			g.partner.swap = 0.0
			g.partner.call_out(m)
			g.partner.position = Field.AT + Vector3(1.0, 0, -0.5)
			g.partner.burst[m] = 0.0
			g.hero.hp = 40.0
			g.moves.hot = 0.0
			g.aura.clear()
			if big: g.partner.ask()
			else: g.partner.spit = 0.0
			var t := 0.0
			var stun := false
			var swallowed := false
			while t < 5.5:
				g.step(DT)
				if not big and t > 0.5: g.partner.spit = 9.0
				t += DT
				stun = stun or w.state == "stunned"
				swallowed = swallowed or g.tricks.inside.has(w)
			var lost: float = 2700.0 - w.hp - others[0].hp - others[1].hp
			if not big: _is("%s attacks by itself" % m, lost > 0.0, lost)
			else:
				var good: bool = {"tabuleira": g.hero.hp >= 60.0 and g.moves.hot > 0.0, "varalti": stun and g.tricks.wet.has(w), "mordogosta": stun and others[0].hp < 900.0 and others[1].hp < 900.0, "guaxinistro": lost > 80.0, "acendelume": g.tricks.lamps.size() == 1,
					"ratola": g.hero.hp > 40.0 or g.hero.shield > 0.0 or lost > 25.0, "raposiris": g.hero.shield > 0.0, "postigo": swallowed and w.visible and w.alive() and lost > 25.0, "fotocorvo": stun}[m]
				_is("%s: %s" % [m, g.partner.kind.special], good, [g.hero.hp, g.hero.shield, lost, stun, swallowed])
	var w = _foe("sodger", 4.0, 2)
	g.tricks.wet[w] = 3.0
	_is("lightning hurts a wet one more", g.tricks.soaked(w, "Volt") == 1.5 and g.tricks.soaked(w, "Ember") == 1.0)

func _yard() -> void:
	g.try_giant("yard")
	_is("nine stand in the field", g.giant.places.size() == 9 and g.partner.team.size() + g.partner.box.size() >= 9)
	_run(1.0)
	var w = g.giant.places.ratola[0]
	w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	_is("one you have can be caught here too", w.catchable())
	g.catch_it(w)
	_is("and does not join twice", (g.partner.team + g.partner.box).count("ratola") == 1)
	_run(15.0)
	_is("it comes back", g.giant.places.ratola[0] != w and g.giant.places.ratola[0].alive())
	_is("you can swap your monsters, but not in a fight", g.usable() == ("" if g.in_fight() else "Swap your monsters"), g.usable())
	g.lose()
	g.wake_up()
	_is("and try again", g.giant.places.size() == 9 and g.hero.hp == 100.0 and not g.over)
