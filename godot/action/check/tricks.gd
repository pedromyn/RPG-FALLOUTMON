extends SceneTree
## Tries every attack and special of the nine workers of Act 2 and of the seventeen monsters of its cities, without a screen. Run from the repository root:
##   godot --headless --path godot --script action/check/tricks.gd [-- only=wild|help|city|cityhelp|yard|ranks]
## Prints one line for each check and ends with the number that failed.

const Wild := preload("res://action/wild.gd")
const Tricks := preload("res://action/tricks.gd")
const Field := preload("res://action/field.gd")
const DT := 1.0 / 60.0
## Each attack and how far you stand from it.
const MOVES := {"tabuleira": {"tray": 1.8, "oil": 5.5}, "varalti": {"whip": 2.4, "line": 6.0}, "mordogosta": {"claw": 2.2, "dish": 5.5}, "guaxinistro": {"coat": 2.0, "vials": 5.5}, "acendelume": {"scarf": 2.0, "street": 5.5},
	"ratola": {"mitt": 2.0, "hats": 5.0}, "raposiris": {"bound": 3.5, "colours": 6.0}, "postigo": {"hands": 2.4, "knock": 5.5, "stairs": 5.6}, "fotocorvo": {"legs": 2.0, "photo": 5.0}}
const CITY := {"sapatuba": {"oompah": 2.0, "march": 5.0}, "louvanoiva": {"thorns": 2.0, "bouquet": 5.5, "vow": 5.5}, "abeluz": {"twirl": 1.8, "comb": 5.5}, "leossada": {"pounce": 3.5, "roots": 6.0}, "hipojardim": {"gate": 2.4, "breath": 5.0},
	"coruronda": {"halberd": 2.2, "watch": 5.5}, "morcelata": {"clap": 2.0, "swoop": 5.5}, "jacorte": {"snap": 2.8, "pieces": 5.5}, "elefenda": {"stamp": 2.4, "trunk": 5.5}, "camaleobo": {"tongue": 3.5, "juggle": 6.0}, "abutrono": {"peck": 3.5, "carpet": 5.5, "kneel": 5.6},
	"medulustre": {"tentacles": 2.0, "ceiling": 5.5}, "morsorvete": {"belly": 2.2, "scoops": 5.5}, "naufraguim": {"sabre": 2.2, "hook": 5.5}, "cabadalo": {"butt": 2.2, "toll": 5.0, "hush": 5.5}, "trilobo": {"bites": 2.4, "echo": 5.5}, "renaufragio": {"hooves": 3.0, "aground": 6.5}, "atrilebre": {"kick": 1.8, "zigzag": 5.5}, "lunaleia": {"flop": 2.0, "spout": 5.5, "tide": 5.5}, "matreira": {"choir": 2.0, "liars": 5.5}, "miragem": {"nip": 1.9, "fade": 5.5, "falsemoon": 5.5}, "unissono": {"embrace": 2.0, "applause": 5.5, "chord": 5.5}, "alvorada": {"gust": 2.0, "sunrise": 5.5, "noon": 5.5}}
const RANKS := {"asc_common": {"rake": 2.0, "haul": 5.0}, "asc_seer": {"stalks": 2.0, "gaze": 5.5}, "asc_brute": {"stomp": 2.2, "gore": 5.5}, "res_common": {"lance": 2.2, "pierce": 5.5}, "res_engineer": {"pulse": 2.0, "doors": 5.5}, "res_elite": {"bash": 2.0, "halves": 5.0},
	"ovigia": {"stab": 1.7, "scan": 5.5}, "con_common": {"tome": 2.0, "sparks": 5.0}, "con_singer": {"chorus": 2.0, "hymn": 5.5}, "con_veiled": {"eclipse": 3.5, "starfall": 5.6}}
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
	if only in ["", "city"]: _cities()
	if only in ["", "cityhelp"]: _city_helps()
	if only in ["", "yard"]: _yard()
	if only in ["", "ranks"]: _ranks()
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
	_try(MOVES)
	_escapes()

func _try(moves: Dictionary) -> void:
	for m in moves: for move in moves[m]:
		var far: float = moves[m][move]
		var w = _foe(m, far)
		_is("%s: %s begins" % [m, move], _begin(w, move, far))
		if move == "hats": w.count = 0
		var t := 0.0
		var least := 100.0
		var film := false
		var pulled := far
		while t < 7.0:
			hold = {"move": Vector3(sin(t * 6.0), 0, 0)} if move == "hush" else {}      # only who moves is heard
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

## Getting away.
func _escapes() -> void:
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
	for m in Tricks.WORKERS:
		w = _foe(m, 3.0, 2)
		w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		_is("%s can be caught: %d%%" % [m, roundi(w.chance() * 100.0)], w.catchable() and (w.chance() < 0.25) == (m in ["postigo", "fotocorvo"]), [w.state, w.chance()])

func _helps() -> void:
	for m in Tricks.WORKERS:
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
	g.giant.stage = 0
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
	for k in Tricks.City.TOWNS.size():
		g.giant.onward()
		var town: Array = Tricks.City.TOWNS.values()[k]
		_run(0.5)
		_is("%s: all of them stand there, and you lead them" % g.giant.town(), g.giant.places.keys() == town and town.all(func(m): return m in g.partner.team) and g.partner.species in town and g.wilds.filter(func(o): return o.species in town and o.position.distance_to(Field.AT) < 60.0).size() == town.size(), g.partner.team)
	g.giant.onward()
	_is("and then the workers again", g.giant.stage == 0 and g.giant.places.size() == 9)

func _cities() -> void:
	g.partner.call_out("raposiris")
	_try(CITY)
	# getting away
	var w = _foe("abutrono", 5.6)
	_begin(w, "kneel", 5.6)
	g.hero.crouched = true
	_run(2.5)
	_is("kneeling saves you", g.hero.hp == 100.0, g.hero.hp)
	g.hero.crouched = false
	w = _foe("cabadalo", 5.5)
	_begin(w, "hush", 5.5)
	_run(3.2)
	_is("nobody hears you when you stand still", g.hero.hp == 100.0, g.hero.hp)
	w = _foe("louvanoiva", 5.5)
	_begin(w, "vow", 5.5)
	_run(1.2)
	w.hurt(5.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
	_is("a blow tears the ribbon", w.state == "stunned", w.state)
	_run(3.0)
	_is("   and nothing comes of it", g.hero.hp == 100.0, g.hero.hp)
	w = _foe("abeluz", 5.5)
	_begin(w, "comb", 5.5)
	var middle: Vector3 = w.aim
	var free := Vector3.ZERO
	for k in 72:
		var p := middle + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 72.0) * 2.2
		if g.tricks.city.spots[w].all(func(c): return c.distance_to(p) > 2.0): free = p
	g.hero.position = free
	_run(2.0)
	_is("one cell of the comb is safe", free != Vector3.ZERO and g.hero.hp == 100.0, g.hero.hp)
	w = _foe("renaufragio", 6.5)
	_begin(w, "aground", 6.5)
	g.hero.position += Vector3(4, 0, 0)
	_run(1.9)
	_is("it runs aground when you step aside", w.state == "stunned" and g.hero.hp == 100.0, [w.state, g.hero.hp])
	w = _foe("matreira", 5.5)
	_begin(w, "liars", 5.5)
	g.hero.position += (g.hero.position - w.position).normalized().rotated(Vector3.UP, 2.1) * -2.6
	_run(2.0)
	_is("the violet foxes are lies", g.hero.hp == 100.0, g.hero.hp)
	w = _foe("miragem", 5.5)
	_begin(w, "fade", 5.5)
	_run(1.0)
	_is("it is gone", w.absent and not w.body.visible)
	g.hero.position += Vector3(3, 0, 0)
	_run(1.6)
	_is("and bites where you were", g.hero.hp == 100.0 and not w.absent and w.body.visible, g.hero.hp)
	w = _foe("alvorada", 5.5)
	_begin(w, "noon", 5.5)
	g.hero.facing = 0.0
	_run(1.6)
	_is("Alvorada does not blind who looks away", g.hero.hp == 100.0, g.hero.hp)
	w = _foe("alvorada", 5.5)
	_begin(w, "noon", 5.5)
	_run(1.6)
	_is("but whoever looks", g.hero.hp < 100.0 and g.tricks.slow > 0.0, g.hero.hp)
	w = _foe("medulustre", 5.5)
	_begin(w, "ceiling", 5.5)
	_run(1.4)
	_is("it is up at the ceiling", not w.alive() and not w.body.visible)
	w.reset()
	_run(0.5)
	_is("   and whole again when sent home", w.alive() and w.body.visible and w.body.position.y < 0.5, w.body.position.y)
	w = _foe("jacorte", 5.5)
	_begin(w, "pieces", 5.5)
	hold = {"move": Vector3(1, 0, 0), "sprint": true}
	_run(3.0)
	hold = {}
	_is("it does not get you while you run", g.hero.hp > 85.0, g.hero.hp)
	w = _foe("hipojardim", 5.0)
	_begin(w, "breath", 5.0)
	hold = {"move": Vector3(0, 0, 1), "sprint": true}
	_run(3.0)
	hold = {}
	_is("you can run from its breath", g.hero.hp == 100.0, [g.hero.hp, g.hero.position.distance_to(w.position)])
	w = _foe("sapatuba", 5.0)
	_begin(w, "march", 5.0)
	var rolled := false
	for i in 90:
		var near: bool = g.tricks.city.waves.any(func(v): return absf(v.r - g.hero.position.distance_to(v.p)) < 0.7)
		hold = {"dodge": near and not rolled, "move": Vector3(0, 0, -1)} if near else {}
		rolled = rolled or near
		g.step(DT)
	hold = {}
	_is("you can roll through a note", rolled and g.hero.hp == 100.0, g.hero.hp)
	for m in Tricks.City.ALL:
		w = _foe(m, 3.0, 2)
		w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		_is("%s can be caught: %d%%" % [m, roundi(w.chance() * 100.0)], w.catchable() and (w.chance() < 0.25) == (m in ["louvanoiva", "abutrono", "cabadalo"]), [w.state, w.chance()])

func _city_helps() -> void:
	for m in Tricks.City.ALL:
		for big in [false, true]:
			var w = _foe("sodger", 4.0, 2)
			var others := [_add("sodger", Field.AT + Vector3(1.6, 0, -4.6), 2), _add("sodger", Field.AT + Vector3(-1.6, 0, -4.6), 2)]
			for o in others + [w]: o.hp = 900.0
			g.partner.swap = 0.0
			if not g.partner.has(m): g.partner.join(m)
			if not m in g.partner.team:
				g.partner.leave(g.partner.team[-1])
				g.partner.take(m)
			g.partner.swap = 0.0
			g.partner.call_out(m)
			g.partner.position = Field.AT + Vector3(1.0, 0, -0.5)
			for k in g.partner.burst: g.partner.burst[k] = 9.0
			g.partner.burst[m] = 0.0
			g.hero.hp = 40.0
			g.hero.stamina = 20.0
			g.aura.clear()
			if big: g.partner.ask()
			else: g.partner.spit = 0.0
			var t := 0.0
			var stun := 0
			var top := 0.0
			var near := 9.0
			while t < 6.0:
				for o in others + [w]:
					if o.state == "chase": o.cooldown = 99.0
				g.step(DT)
				if not big and t > 0.5: g.partner.spit = 9.0
				if big: g.partner.spit = 9.0
				t += DT
				stun = maxi(stun, (others + [w]).filter(func(o): return o.state == "stunned").size())
				top = maxf(top, g.hero.hp)
				if t > 0.4 and t < 1.0: near = minf(near, w.position.distance_to(g.hero.position))
			var lost: float = 2700.0 - w.hp - others[0].hp - others[1].hp
			if not big:
				_is("%s attacks by itself" % m, lost > 0.0, lost)
				continue
			var good: bool = {"sapatuba": g.partner.burst.values().min() < 1.0 and top == 40.0, "louvanoiva": stun > 0 and top >= 55.0, "abeluz": top > 58.0, "leossada": g.tricks.city.beat > 0.0, "hipojardim": top > 60.0, "coruronda": lost > 30.0 and stun > 0, "morcelata": lost > 20.0 and stun > 0,
				"jacorte": lost > 30.0 and stun > 0, "elefenda": near < 3.0 and stun > 0, "camaleobo": g.moves.burning(w) > 1.3, "abutrono": stun == 3, "medulustre": lost > 45.0 and stun > 0, "morsorvete": top >= 60.0 and stun == 1, "naufraguim": lost > 30.0, "cabadalo": lost > 18.0 and stun > 0,
				"trilobo": stun == 3, "unissono": lost > 34.0 and stun > 0, "alvorada": lost > 25.0 and top >= 60.0, "matreira": stun == 3, "miragem": lost > 25.0 and stun > 0, "renaufragio": lost > 25.0 and stun > 0, "atrilebre": lost > 17.0 and stun > 0, "lunaleia": top >= 64.0 and top <= 80.0}[m]
			_is("%s: %s (%d damage, %d stunned)" % [m, g.partner.kind.special, lost, stun], good, [top, near, stun, g.partner.burst])
	_foe("sodger", 6.0)
	g.tricks.city.beat = 5.0
	g.hero.hp = 3.0
	g.hero.hurt(50.0, Vector3.ZERO)
	_is("the second heart keeps you up", g.hero.hp == 30.0 and not g.over)
	g.hero.safe = 0.0
	g.hero.hurt(500.0, Vector3.ZERO)
	_is("   once", g.over)

## The grunts of the three factions.
func _ranks() -> void:
	g.partner.call_out("raposiris")
	_try(RANKS)
	var w = _foe("con_veiled", 1.4)
	_begin(w, "eclipse", 1.4)
	_run(2.2)
	_is("close to the veiled one the eclipse spares you", g.hero.hp == 100.0, g.hero.hp)
	w = _foe("con_singer", 5.5)
	var other = _add("con_common", Field.AT + Vector3(2.0, 0, -6.0))
	other.hp = 50.0
	other.cooldown = 99.0
	_begin(w, "hymn", 5.5)
	_run(2.0)
	_is("her song heals the others", other.hp > 55.0, other.hp)
	w = _foe("asc_seer", 5.5)
	_begin(w, "gaze", 5.5)
	g.hero.position += Vector3(-6, 0, 3)
	_run(2.0)
	_is("beside her gaze you are safe", g.hero.hp == 100.0, g.hero.hp)
	for m in Tricks.Ranks.ALL:
		w = _foe(m, 3.0, 2)
		other = _add("asc_common" if m.begins_with("asc") else "res_common" if not m.begins_with("con") else "con_common", Field.AT + Vector3(2.0, 0, -3.0), 2)
		_is("%s stands by its own" % m, not w.rivals(other) and not other.rivals(w))
		w.hurt(9999.0, Vector3.ZERO, {"type": "", "stagger": 0.0})
		_is("%s cannot be caught" % m, w.state == "faint" and not w.catchable(), w.state)
