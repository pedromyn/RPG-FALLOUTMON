extends SceneTree
## Tries what each axe and magic weapon does, without a screen. Run from the repository root:
##   godot --headless --path godot --script action/check/arms.gd [-- only=act2]
## A part only, to run them side by side: only=act2 tries the swings of the ten Act 2 weapons, only=tricks what else they do, only=swords the swings of the seven swords of Acts 3 and 4, only=late what else those do, only=act1 the other weapons.
## Prints one line for each check and ends with the number that failed.

const HERE := Vector3(0.6, 0, 12.0)
var bad := 0
var g
var foes: Array = []
var hold := {}               # what the scripted player presses
var well := 100.0            # the hero's health before each step
var best := 0.0              # and the most it was after one, since the last _press

func _init() -> void:
	seed(4)
	g = load("res://action/action.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.started = true
	g.bot = func(_g): return g._idle().merged(hold, true)
	g.partner.position = Vector3(0, 0, 60)
	foes = g.wilds.filter(func(w): return w.species in ["lunaleia", "parcoil", "atrilebre", "sodger"] and w.trainer == null).slice(0, 3)
	for w in g.wilds: if not w in foes and w != g.rival: w.out = true
	for w in g.Dex.WEAPONS: g.give(w)
	var only := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.substr(5)
	if only in ["", "act1"]: _act1()
	if only in ["", "act2"]: _act2()
	if only in ["", "tricks"]: _tricks()
	if only in ["", "swords"]: _act2(true)
	if only in ["", "late"]: _late()
	print("%d failed" % bad)
	quit(bad)

func _act1() -> void:
	for w in ["blade", "fan", "anchor", "lantern", "vane", "globe"]:
		var light := _swing(w, false, 2.0)
		var three := _swing(w, false, 2.0, 3)
		var hard := _swing(w, true, 2.0)
		_is("%s hits up close" % w, light[0] > 0.0 and three[0] > light[0] and hard[0] > light[0], [light, three, hard])
		print("   one swing %s, three %s, heavy %s, heavy on three foes %s, stun %.1f" % [light[0], three[0], hard[0], hard[1], hard[2]])
		var far := _swing(w, false, 7.0)
		_is("%s from afar" % w, (far[0] > 0.0) == (w in ["lantern", "vane"]), far)
	_is("the thrown axe comes back", not g.arms.away() and _swing("fan", true, 5.0)[0] > 0.0 and not g.arms.away())
	_is("no swing without it", _thrown())
	_is("the whirl reaches behind you", _behind("anchor", 3) and not _behind("blade", 1), foes.map(func(w): return w.hp))
	for w in ["lantern", "vane", "globe"]:
		_ready_for(w, 2.0)
		g.hero.stamina = 1.0
		g.hero.rest = 9.0
		var was: float = foes[0].hp
		_press("attack", 1)
		var lost: float = was - foes[0].hp
		_is("%s without stamina is a weak stick" % w, lost > 0.0 and lost <= 6.5 and g.hero.stamina <= 1.0, [lost, g.hero.stamina])
	_ready_for("globe", 1.6)
	g.arms.cold.clear()
	_press("heavy", 1)
	var again: bool = g.arms.cold.has(foes[0])
	foes[0].state = "chase"
	_press("heavy", 1)
	_is("nothing freezes twice in a row", again and foes[0].state != "stunned", foes[0].state)
	_ready_for("fan", 5.0)
	hold = {"heavy": true, "heavy_held": true}
	_run(0.5)
	hold = {}
	_until(func(): return g.arms.away())
	g.hero.equip("blade")
	_run(0.2)
	_is("another weapon while the axe flies", not g.arms.away() and g.get_children().filter(func(n): return n.get_child_count() == 1 and n.position == Vector3.ZERO and n.get_class() == "Node3D" and n.get_script() == null).is_empty())

func _act2(late := false) -> void:
	for w in g.arms.styles.ALL:
		if g.arms.styles.late.GLOW.has(w) != late: continue
		var times: int = g.arms.styles.ALL[w].swings.size()
		var light := _swing(w, false, 2.0)
		var all := _swing(w, false, 2.0, times)
		var long := _long(w)
		var hard := _swing(w, true, 2.0)
		_is("%s hits up close" % w, light[0] > 0.0 and all[0] > light[0] and hard[0] > 0.0, [light, all, hard])
		print("   one swing %s, all %d %s (%.0f a second), heavy %s, heavy on three foes %s, stun %.1f" % [light[0], times, all[0], all[0] / long, hard[0], hard[1], hard[2]])
		var far := _swing(w, false, 6.0)
		_is("%s from afar" % w, (far[0] > 0.0) == (w in ["volt", "bow", "crown"]), far)

func _late() -> void:
	var late = g.arms.styles.late
	# mended: seams, and a heavy swing that tears them open
	var plain := _swing("mend", true, 2.0)
	_ready_for("mend", 2.0)
	_press("attack", 3)
	var sewn: int = late.seams.get(foes[0], [0])[0]
	var was: float = foes[0].hp
	well = 50.0
	_press("heavy", 1)
	_is("seams tear open and heal you", sewn == 3 and was - foes[0].hp > plain[0] * 1.3 and late.seams.is_empty() and best > 50.5, [sewn, was - foes[0].hp, plain, best])
	well = 100.0
	# verdicts: the third blow, and the thread
	_ready_for("verdict", 2.0)
	_press("heavy", 1)
	_is("the thread ties them", late.tied.size() == 3, late.tied.size())
	var third: float = foes[2].hp
	foes[2].set_meta("at", HERE + Vector3(0, 0, -7.0))
	_press("attack", 1)
	_is("a wound is shared", foes[2].hp < third, [third, foes[2].hp])
	_run(7.0)
	_is("and the thread ends", late.tied.is_empty())
	# beast
	var one := _swing("beast", false, 2.0)
	_ready_for("beast", 2.0)
	_press("attack", 3)
	_press("attack", 3)
	was = foes[0].hp
	var fed: int = late.fed
	_press("attack", 1)
	_is("it gets hungrier", fed >= 4 and was - foes[0].hp > one[0] * 1.15, [fed, was - foes[0].hp, one])
	well = 50.0
	_press("heavy", 1)
	_is("feeding it heals you", late.fed == 0 and best > 55.0, [late.fed, best])
	well = 100.0
	_press("attack", 1)
	_run(4.0)
	_is("and it calms down", late.fed == 0, late.fed)
	# hands
	_ready_for("palms", 2.0)
	_press("attack", 3)
	_is("a drop falls", late.drops.size() == 1, late.drops.size())
	well = 50.0
	_press("heavy", 1)
	_is("and comes when you call", late.drops.is_empty() and best >= 54.0, [late.drops.size(), best])
	well = 100.0
	# ribbon
	_ready_for("twist", 5.0)
	for w in foes.slice(1): w.set_meta("at", HERE + Vector3(0, 0, 9.0))
	var stood: Vector3 = foes[0].position
	hold = {"heavy": true, "heavy_held": true}
	_run(0.6)
	hold = {}
	foes[0].remove_meta("at")
	_until(func(): return g.hero.state == "swing" and g.hero.timer > 0.16)
	_is("you change places", g.hero.position.distance_to(stood) < 1.2 and foes[0].position.distance_to(HERE) < 1.2, [g.hero.position, foes[0].position])
	_run(1.0)
	_is("it is hurt by both sides", foes[0].hp < 8980.0, foes[0].hp)
	foes[0].set_meta("at", foes[0].position)
	# night
	_ready_for("night", 2.0)
	_press("attack", 3)
	was = foes[0].hp
	_run(1.5)
	_is("ink stings those who stand in it", foes[0].hp < was, [was, foes[0].hp])
	_run(3.0)
	_is("and dries", late.pools.is_empty())
	_is("stars fall far away", _swing("night", true, 6.0)[0] > 0.0)
	# crown
	_is("its pieces find several", _swing("crown", true, 6.0)[1] > 30.0, foes.map(func(w): return w.hp))
	# none of it may stay behind when you put the sword away
	for w in late.GLOW:
		_ready_for(w, 2.0)
		_press("attack", 3)
		_press("heavy", 1)
		g.hero.equip("blade")
		_run(1.0)
		_press("attack", 1)
	_run(15.0)
	_is("nothing is left lying about", late.drops.is_empty() and late.pools.is_empty() and late.seams.is_empty() and late.tied.is_empty(), [late.drops, late.pools, late.seams, late.tied])

func _tricks() -> void:
	# sword: the shield
	_ready_for("sword", 2.0)
	_is("a blow at the last moment goes back", _blow(0.1, Vector3(0, 0, 4)) == [0.0, true] and g.hero.stamina >= 99.0)
	_ready_for("sword", 2.0)
	var late := _blow(0.6, Vector3(0, 0, 4))
	_is("the shield blocks later too, for stamina", late == [0.0, false] and g.hero.stamina < 90.0, [late, g.hero.stamina])
	_ready_for("sword", 2.0)
	_is("but not from behind", _blow(0.6, Vector3(0, 0, -4))[0] > 0.0)
	_ready_for("sword", 2.0)
	hold = {"heavy": true, "heavy_held": true}
	_run(0.05)
	hold.heavy = false
	_run(0.5)
	g.hero.stamina = 5.0
	g.hero.hurt(30.0, Vector3(0, 0, 4))
	_is("a tired arm drops the shield", g.hero.state == "hurt", g.hero.state)
	# spiked ball
	_ready_for("star", 5.5)
	_press("heavy", 1)
	_is("the ball is thrown", foes[0].hp < 9000.0)
	_ready_for("star", 1.2)
	hold = {"heavy": true, "heavy_held": true}
	_run(1.0)
	_is("the ball whirls while you hold", foes[0].hp < 9000.0 and g.hero.stamina < 95.0, [foes[0].hp, g.hero.stamina])
	hold.heavy = false
	_run(8.0)
	_is("until you are tired", g.hero.state != "charge", g.hero.state)
	# fire burns on, roots and ice hold once, lightning gets you there, the scythe's cuts come back
	_ready_for("fire", 2.0)
	_press("attack", 1)
	var burnt: float = foes[0].hp
	_run(1.6)
	_is("fire burns on", foes[0].hp < burnt)
	_is("the wave of flames goes far", _swing("fire", true, 5.0)[0] > 0.0)
	_is("the line of ice goes far and freezes", _swing("ice", true, 5.0)[2] > 1.5)
	for w in ["ice", "leaf"]:
		_ready_for(w, 2.0)
		_press("heavy", 1)
		foes[0].state = "chase"
		_press("heavy", 1)
		_is("%s does not hold them twice in a row" % w, foes[0].state != "stunned", foes[0].state)
	_ready_for("leaf", 4.0)
	g.hero.hp = 40.0
	var vines := _swing("leaf", true, 4.0)
	_is("roots hold several from afar", vines[2] > 1.5 and vines[1] > vines[0] * 1.5, vines)
	_ready_for("volt", 6.0)
	_press("attack", 1)
	_is("lightning takes you there", g.hero.position.distance_to(foes[0].position) < 3.0 and g.hero.position.distance_to(HERE) > 2.5, g.hero.position)
	_is("its dash strikes several", _swing("volt", true, 4.0)[1] > 60.0, foes.map(func(w): return w.hp))
	_ready_for("scythe", 2.0)
	_press("attack", 1)
	var cut: float = foes[0].hp
	_run(1.6)
	_is("the scythe's cut comes back", foes[0].hp < cut, [cut, foes[0].hp])
	_is("its heavy swing reaches behind you", _behind("scythe", 0))
	_ready_for("knife", 3.0)
	_press("heavy", 1)
	_is("the machetes go through them", g.hero.position.z < HERE.z - 4.0 and foes[0].hp < 9000.0, g.hero.position)
	# bow
	var beat := _beat(0.42)
	var off := _beat(0.10)
	_is("an arrow on the beat is stronger", beat > off * 1.3, [beat, off])
	_ready_for("bow", 4.0)
	foes[1].set_meta("at", HERE + Vector3(0, 0, -8.0))
	foes[2].set_meta("at", HERE + Vector3(0, 0, -11.0))
	_press("heavy", 1)
	_is("the full draw goes through all", foes.all(func(w): return w.hp < 9000.0), foes.map(func(w): return w.hp))
	# changing in the middle of things
	for w in g.arms.styles.ALL:
		_ready_for(w, 2.0)
		hold = {"heavy": true, "heavy_held": true}
		_run(0.4)
		hold = {}
		g.hero.equip("blade")
		_run(0.1)
		g.hero.equip(w)
		hold = {"dodge": true, "move": Vector3(1, 0, 0)}
		_run(0.1)
	hold = {}
	_run(1.5)
	_is("changing weapons in between", g.hero.state == "move", g.hero.state)

## How long all swings take, up to the end of the last cut and half of what follows.
func _long(w: String) -> float:
	var sum := 0.0
	var all: Array = g.arms.styles.ALL[w].swings
	for s in all: sum += s.stop if s != all[-1] else (s.stop + s.end) * 0.5
	return sum

## A blow that comes so long after the button went down: what it cost in health, and whether it went back.
func _blow(after: float, push: Vector3) -> Array:
	hold = {"heavy": true, "heavy_held": true}
	_run(0.0)
	hold.heavy = false
	_run(after)
	g.hero.safe = 0.0
	g.hero.hp = 100.0
	var was: float = foes[0].hp
	g.hero.hurt(20.0, push)
	return [100.0 - g.hero.hp, foes[0].hp < was]

## What a second arrow does, asked for at that moment of the first.
func _beat(at: float) -> float:
	_ready_for("bow", 5.0)
	hold = {"attack": true}
	_run(0.0)
	hold = {}
	_until(func(): return g.hero.timer >= at)
	hold = {"attack": true}
	_run(0.0)
	hold = {}
	_until(func(): return g.hero.combo == 1)
	var was: float = foes[0].hp
	_until(func(): return g.hero.state != "swing")
	_run(0.3)
	return was - foes[0].hp

func _is(what: String, fine: bool, more = "") -> void:
	print("%s: %s" % [what, "OK" if fine else "FAILED %s" % [more]])
	if not fine: bad += 1

func _run(seconds: float) -> void:
	for i in maxi(1, int(seconds * 60)):
		for w in foes.filter(func(f): return f.has_meta("at")):                      # they stand still and do not strike back
			w.position = w.get_meta("at")
			w.velocity = Vector3.ZERO
			if w.state != "stunned": w.timer = 0.0
			if w.state in ["wind", "act"]: w.state = "chase"
		g.partner.reeling[g.partner.species] = 9.0      # and your monster stays out of it
		if well == 100.0: g.hero.hp = 100.0
		g.step(1 / 60.0)
		best = maxf(best, g.hero.hp)

func _until(done: Callable) -> void:
	for i in 200:
		if done.call(): return
		_run(0.0)
	_is("waiting", false, [g.hero.state, g.hero.weapon, g.hero.timer])

func _ready_for(weapon: String, far: float) -> void:
	hold = {}
	_run(2.2)
	g.hero.equip(weapon)
	g.hero.position = HERE
	g.hero.facing = PI
	g.hero.stamina = 100.0
	g.hero.edge = 0.0
	g.arms.cold.clear()
	g.moves.alight.clear()
	for k in foes.size():
		var w = foes[k]
		w.state = "chase"
		w.angry = true
		w.hp = 9000.0
		w.set_meta("at", HERE + Vector3(0, 0, -far).rotated(Vector3.UP, [0.0, 0.5, -0.5][k]) * [1.0, 1.15, 1.15][k])
		w.position = w.get_meta("at")

func _press(what: String, times: int) -> void:
	g.hero.hp = well
	best = 0.0
	for k in times:
		hold = {what: true, "heavy_held": what == "heavy"}
		_run(1.0 if what == "heavy" else 0.0)
		hold = {}
		_run(0.02 if k < times - 1 else 0.0)
		if k < times - 1:
			hold = {what: true}
			_until(func(): return g.hero.combo > k or g.hero.state != "swing")
		hold = {}
	_run(1.4)

## Damage to the first foe, to all, and how long the first was stunned.
func _swing(weapon: String, heavy: bool, far: float, times := 1) -> Array:
	_ready_for(weapon, far)
	_press("heavy" if heavy else "attack", times)
	var lost := foes.map(func(w): return 9000.0 - w.hp)
	return [snappedf(lost[0], 0.1), snappedf(lost.reduce(func(a, b): return a + b), 0.1), foes[0].cooldown if foes[0].state == "stunned" else 0.0]

func _behind(weapon: String, times: int) -> bool:
	_ready_for(weapon, 2.0)
	foes[1].set_meta("at", HERE + Vector3(0, 0, 1.0))
	foes[2].set_meta("at", HERE + Vector3(0, 0, -2.4))
	g.locked = foes[0]
	_press("attack" if times else "heavy", maxi(times, 1))
	g.locked = null
	return foes[1].hp < 9000.0

func _thrown() -> bool:
	_ready_for("fan", 5.0)
	hold = {"heavy": true, "heavy_held": true}
	_run(0.5)
	hold = {}
	_until(func(): return g.arms.away())
	_until(func(): return g.hero.state != "swing")
	hold = {"attack": true, "heavy": true}
	_run(0.05)
	var still: bool = g.arms.away() and g.hero.state == "move"
	hold = {}
	_run(1.5)
	return still
