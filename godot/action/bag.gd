extends "res://action/hud.gd"
## The bag: choose which monster is out, your weapon and your outfit. The two of you stand between the lists.
## With Tamsin, the right side shows the monsters that wait with her instead.

var rows: Array = []       # where each entry of the list is drawn
var at := 0
var hint := ""
var first := 0             # of the monsters that wait with Tamsin: the first one on screen
const FIT := 7

func opened() -> void:
	at = maxi(0, _list().find(["monster", game.partner.species]))
	hint = ""
	first = 0

func _list() -> Array:
	var l := []
	for i in Dex.TEAM: l.append(["monster", game.partner.team[i] if i < game.partner.team.size() else ""])
	if game.keeper:
		for m in game.partner.box: l.append(["box", m])
		return l
	for w in Dex.WEAPONS: l.append(["weapon", w])
	for o in Dex.OUTFITS: l.append(["outfit", o])
	return l

func _have(row: Array) -> bool:
	if row[0] in ["monster", "box"]: return row[1] != ""
	return row[1] in {"weapon": game.hero.weapons, "outfit": game.hero.outfits}[row[0]]

func _on(row: Array) -> bool: return row[1] in [game.partner.species, game.hero.weapon, game.hero.outfit]

func input(e: InputEvent) -> void:
	var list := _list()
	var most := maxi(game.partner.box.size() - FIT, 0) if game.keeper else 0
	first = mini(first, most)
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: first = clampi(first + (1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1), 0, most)
	if e is InputEventMouse:
		for i in rows.size():
			if rows[i].has_point(e.position):
				if e is InputEventMouseMotion: at = i
				elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					at = i
					pick()
		return
	var was := at
	var n := Dex.TEAM
	if e.is_action_pressed("ui_down"): at = mini(at + 1, list.size() - 1)
	elif e.is_action_pressed("ui_up"): at = maxi(at - 1, 0)
	elif e.is_action_pressed("ui_right") and at < n and list.size() > n: at = n + mini(at, list.size() - n - 1)
	elif e.is_action_pressed("ui_left") and at >= n: at = mini(at - n, n - 1)
	elif e.is_action_pressed("ui_accept"): pick()
	if game.keeper and at >= n: first = clampi(first, maxi(at - n - FIT + 1, 0), at - n)
	if at != was: game.sound("hover", -12.0)

func pick() -> void:
	var row: Array = _list()[at]
	var done := false
	hint = ""
	if game.keeper and _have(row):
		if row[0] == "box":
			done = game.partner.take(row[1])
			if not done: hint = "Your team is full. Leave one with Tamsin first."
		else:
			done = game.partner.leave(row[1])
			if not done: hint = "You need at least one monster with you."
		at = mini(at, _list().size() - 1)
	elif _have(row) and not _on(row):
		done = true
		if row[0] == "monster": game.partner.call_out(row[1])
		else: game.hero.equip(row[1])
	elif _on(row):
		game.sound("hover", -10.0)
		return
	game.sound("confirm" if done else "invalid", -6.0 if done else -10.0)

func _monster(r: Rect2, id: String, on: bool) -> void:
	var p := r.position
	var m: Dictionary = Dex.MONSTERS[id]
	var tall := r.size.y - 24
	face(Rect2(p + Vector2(12, 12), Vector2(tall, tall)), id)
	var x := tall + 26
	say(p + Vector2(x, 32), m.name, 23)
	say(p + Vector2(x, 58), m.type, 18, Dex.TINT[m.type].lerp(Color.WHITE, 0.3))
	say(p + Vector2(x + 62, 58), m.special, 18)
	if tall > 70: say(p + Vector2(x, 86), m.does, 16, Color("d8c9b8"))
	say(p + Vector2(r.size.x - 12, 58), "Level %d" % game.partner.level(id), 17, Color("ffe27a"), HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(p + Vector2(0, r.size.y - 5), Vector2(r.size.x, 5)), Color("2a1c26"))
	draw_rect(Rect2(p + Vector2(0, r.size.y - 5), Vector2(r.size.x * Dex.progress(game.partner.xp.get(id, 0.0)), 5)), Color("ffd45a"))

func _draw() -> void:
	if game == null or not game.looking: return
	var list := _list()
	rows.clear()
	var wide := minf(450.0, size.x * 0.29)
	var y := maxf(110.0, size.y * 0.5 - 330.0)
	var left := Rect2(36, y, wide, 660)
	var right := Rect2(size.x - wide - 36, y, wide, 660)
	for r in [left, right]:
		draw_rect(r.grow(4), CREAM)
		draw_rect(r, Color(0.20, 0.14, 0.18, 0.96))
	var team: Array = game.partner.team
	var box: Array = game.partner.box
	say(left.position + Vector2(20, 40), "With you", 28, Color("ffd45a"))
	say(left.position + Vector2(wide - 18, 38), "%d of %d kinds" % [team.size() + box.size(), Dex.ORDER.size()], 19, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	say(right.position + Vector2(20, 40), "With Tamsin" if game.keeper else "Weapon", 28, Color("ffd45a"))
	if not game.keeper: say(right.position + Vector2(20, 410), "Outfit", 28, Color("ffd45a"))
	elif box.size() > FIT: say(right.position + Vector2(wide - 18, 38), "%d to %d of %d" % [first + 1, mini(first + FIT, box.size()), box.size()], 19, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	elif box.is_empty(): say(right.position + Vector2(20, 90), "Nobody is waiting here yet.", 19, Color("a08c96"))
	for i in list.size():
		var row: Array = list[i]
		var have := _have(row)
		var on: bool = _on(row) and row[0] != "box"
		var r := Rect2(left.position + Vector2(14, 60 + i * 118), Vector2(wide - 28, 108))
		var k: int = i - Dex.TEAM
		if row[0] == "box": r = Rect2(right.position + Vector2(14, 60 + (k - first) * 84), Vector2(wide - 28, 76)) if k >= first and k < first + FIT else Rect2()
		if row[0] == "weapon": r = Rect2(right.position + Vector2(14, 60 + k * 102), Vector2(wide - 28, 92))
		if row[0] == "outfit": r = Rect2(right.position + Vector2(14, 430 + (k - Dex.WEAPONS.size()) * 102), Vector2(wide - 28, 92))
		rows.append(r)
		if not r.has_area(): continue
		if i == at: draw_rect(r.grow(3), Color("ffd45a"))
		draw_rect(r, Color("6a4a5c") if on else Color("443039"))
		var p := r.position
		if row[0] in ["monster", "box"]:
			if have: _monster(r, row[1], on)
			else: say(p + Vector2(20, 62), "Free place", 19, Color("a08c96"))
		else:
			var g: Dictionary = Dex.WEAPONS[row[1]] if row[0] == "weapon" else Dex.OUTFITS[row[1]]
			if have:
				say(p + Vector2(16, 32), g.name, 23)
				var note: String = g.note
				var cut := note.find(". ")
				say(p + Vector2(16, 58), note if cut < 0 else note.substr(0, cut + 1), 16, Color("d8c9b8"))
				if cut >= 0: say(p + Vector2(16, 80), note.substr(cut + 2), 16, Color("d8c9b8"))
				elif row[0] == "weapon": say(p + Vector2(16, 80), "Damage %d    Speed %d" % [roundi(g.damage * 100), roundi(g.speed * 100)], 16, Color("ffd45a"))
			else: say(p + Vector2(16, 54), "Not found yet", 19, Color("a08c96"))
		if on: say(r.position + Vector2(r.size.x - 12, 30), "in use" if row[0] != "monster" else "beside you", 17, Color("a8e07a"), HORIZONTAL_ALIGNMENT_RIGHT)
	say(Vector2(size.x * 0.5, y - 26), "Tamsin's monsters" if game.keeper else "Bag", 38, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	if hint: say(Vector2(size.x * 0.5, size.y - 76), hint, 22, Color("ffb08a"), HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, size.y - 40), "Click or press Enter to %s        I or Esc to close        N: new game" % ("leave or fetch one" if game.keeper else "choose"), 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
