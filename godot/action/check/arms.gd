extends SceneTree
## Tries what each axe and magic weapon does, without a screen. Run from the repository root:
##   godot --headless --path godot --script action/check/arms.gd
## Prints one line for each check and ends with the number that failed.

const HERE := Vector3(0.6, 0, 12.0)
var bad := 0
var g
var foes: Array = []
var hold := {}               # what the scripted player presses

func _init() -> void:
	seed(4)
	g = load("res://action/action.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.started = true
	g.bot = func(_g): return g._idle().merged(hold, true)
	g.partner.position = Vector3(0, 0, 60)
	foes = g.wilds.filter(func(w): return w.species in ["bottlenewt", "parcoil", "kilnip", "sodger"] and w.trainer == null).slice(0, 3)
	for w in g.wilds: if not w in foes and w != g.rival: w.out = true
	for w in g.Dex.WEAPONS: g.give(w)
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
	print("%d failed" % bad)
	quit(bad)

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
		g.hero.hp = 100.0
		g.step(1 / 60.0)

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
	_press("attack", times)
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
