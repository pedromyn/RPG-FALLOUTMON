extends RefCounted
## What the six beings of the two stories beside the journey leave you (vows.gd): Olvido, Afã and YH on Alvor's way, Oco, Depois and Zênite on Sachi's. They are on the button with the guardians' moves, so moves.gd begins them; the blows you give and take ask here.

const FROM := {"restorers": "remember", "ascendants": "second_wind", "concord": "shelter", "oco": "blind_spot", "depois": "devour", "zenite": "prism"}
const ECHO_FOR := 9.0
const ECHO := 0.45           # what is left of a blow when it comes again
const WIND_FOR := 14.0
const SHELTER_FOR := 3.2
const BLIND_FOR := 5.0
const DEVOUR_FOR := 1.4
const PRISM_FOR := 8.0

var game
var left := {}               # gift: seconds
var held := 0.0              # what the wings have taken, or the dark hand
var keen := 1.0              # what your next blow is multiplied by
var shadow = null            # what they look at while they have lost you
var echoing := false

func known() -> Array: return FROM.keys().filter(func(b): return b in game.vows.slain).map(func(b): return FROM[b])
func on(m: String) -> bool: return left.get(m, 0.0) > 0.0
func tint(m: String) -> Color: return game.moves.ALL[m].tint

func begin(m: String) -> void:
	var h = game.hero
	var c := tint(m)
	h.body.restart("Spell_Simple_Shoot", 0.08, 1.4)
	game.sound("tile_ignite", -5.0, 1.1)
	game.fx.ring(h.position + Vector3(0, 0.2, 0), c, 2.4)
	left[m] = {"remember": ECHO_FOR, "second_wind": WIND_FOR, "shelter": SHELTER_FOR, "blind_spot": BLIND_FOR, "devour": DEVOUR_FOR, "prism": PRISM_FOR}[m]
	match m:
		"shelter", "devour": held = 0.0
		"blind_spot":
			keen = 1.8
			_forget()
			shadow = game.spells.Double.new()
			game.add_child(shadow)
			shadow.position = h.position
			shadow.left = BLIND_FOR
			for w in game.wilds: if w.get("choice") != null and w.fighting() and w.position.distance_to(h.position) < 22.0:
				w.foe = shadow
				w.choice = BLIND_FOR
			game.fx.puff(h.position + Vector3(0, 0.9, 0), c, 0.35, 12)

func _forget() -> void:
	if shadow == null: return
	for w in game.wilds: if w.get("foe") == shadow: w.foe = null
	shadow.queue_free()
	shadow = null

func clear() -> void:
	_forget()
	left.clear()
	held = 0.0
	keen = 1.0

# ---- blows you take ----
## A blow at you, before it hurts. Says whether it has been kept off.
func takes(damage: float, _push: Vector3) -> bool:
	var m := "devour" if on("devour") else ("shelter" if on("shelter") else "")
	if m == "": return false
	var h = game.hero
	held += damage
	h.safe = 0.35
	game.fx.burst(h.position + Vector3(0, 1.1, 0), tint(m), 14, 4.0, 0.12)
	game.fx.number(h.position + Vector3(0, 2.0, 0), "Swallowed!" if m == "devour" else "Blocked!", tint(m), 0.9)
	game.sound("hit_resist", -3.0, 0.8)
	if m == "devour":
		left[m] = 0.0
		game.later(0.35, _give_back)
	return true
## Your monster is under the wings as well.
func covers(damage: float) -> bool:
	if not on("shelter"): return false
	held += damage * 0.5
	return true
## You have slipped away from a blow at the last moment.
func dodged() -> void:
	if not on("second_wind"): return
	game.hero.stamina = 100.0
	keen = maxf(keen, 1.6)
	game.fx.ring(game.hero.position + Vector3(0, 0.2, 0), tint("second_wind"), 2.0)

func _give_back() -> void:
	var w = game.moves._nearest(16.0)
	if w == null or held <= 0.0: return
	var c := tint("devour")
	var much := clampf(held * 2.6, 30.0, 110.0)
	held = 0.0
	game.fx.beam(game.hero.position + Vector3(0, 1.2, 0), w.position + Vector3(0, w.middle(), 0), c, 0.7)
	game.fx.burst(w.position + Vector3(0, w.middle(), 0), c, 26, 7.0, 0.14)
	game.sound("hit_super", -2.0, 0.6)
	game.shake(0.3)
	w.hurt(much * game.tree.power(), Vector3.ZERO, {"type": kind(w, ""), "stagger": 1.2, "breaks": true})

# ---- blows you give ----
func might() -> float:
	var k := keen
	if keen > 1.0:
		keen = 1.0
		if on("blind_spot"):
			left["blind_spot"] = 0.0
			_forget()
	return k
## The type that hurts it most, while the prism lasts.
func kind(w, was: String) -> String:
	if not on("prism") or not w.get("kind") or w.kind.get("type", "") == "": return was
	for a in game.Dex.STRONG: if game.Dex.power(a, w.kind.type) > 1.0: return a
	return was
func landed(w, damage: float, how: Dictionary) -> void:
	if not on("remember") or echoing: return
	game.later(0.5, func():
		if not is_instance_valid(w) or not w.alive(): return
		echoing = true
		w.hurt(damage * ECHO, Vector3.ZERO, {"type": how.get("type", ""), "stagger": 0.0, "breaks": how.get("breaks", false)})
		game.fx.star(w.position + Vector3(0, w.middle(), 0), tint("remember"), 1.0)
		echoing = false)

func tick(dt: float) -> void:
	var h = game.hero
	for m in left.keys():
		var was: float = left[m]
		left[m] = maxf(was - dt, 0.0)
		if was <= 0.0: continue
		if fmod(game.clock, 0.16) < dt:
			var a := randf() * TAU
			game.fx.burst(h.position + Vector3(sin(a) * 0.6, randf_range(0.2, 1.7), cos(a) * 0.6), game.Dex.TINT.values()[randi() % 6] if m == "prism" else tint(m), 1, 0.9, 0.08)
		if m == "shelter":
			for s in [-1.0, 1.0]: game.fx.rope(h.position + Vector3(0, 1.9, 0), h.position + Basis(Vector3.UP, h.facing) * Vector3(s * 1.3, 0.5 + 0.2 * sin(game.clock * 6.0), 0.5), tint(m))
			if left[m] <= 0.0: _open_wings()
		if m == "blind_spot" and left[m] <= 0.0: _forget()
	if shadow: shadow.left = left.get("blind_spot", 0.0)

func _open_wings() -> void:
	var h = game.hero
	var much := clampf(16.0 + held * 0.8, 16.0, 80.0)
	held = 0.0
	game.fx.ring(h.position + Vector3(0, 0.2, 0), tint("shelter"), 6.0)
	game.sound("hit_super", -4.0, 1.2)
	for w in game.moves._around(6.0):
		if not w.fighting(): continue
		var d: Vector3 = w.position - h.position
		d.y = 0
		w.hurt(much * game.tree.power(), d.normalized() * 6.0, {"type": kind(w, ""), "stagger": 0.9, "breaks": true})
