extends "res://action/hud.gd"
## The bag: choose which monster is out, your weapon and your outfit. The two of you stand between the lists.

var rows: Array = []       # what can be picked: {rect, kind, id, have}
var at := 0

func opened() -> void: at = maxi(0, _list().find(["monster", game.partner.species]))

func _list() -> Array:
	var l := []
	for m in Dex.ORDER: l.append(["monster", m])
	for w in Dex.WEAPONS: l.append(["weapon", w])
	for o in Dex.OUTFITS: l.append(["outfit", o])
	return l

func _have(row: Array) -> bool:
	return row[1] in {"monster": game.partner.team, "weapon": game.hero.weapons, "outfit": game.hero.outfits}[row[0]]

func _on(row: Array) -> bool: return row[1] in [game.partner.species, game.hero.weapon, game.hero.outfit]

func input(e: InputEvent) -> void:
	var list := _list()
	if e is InputEventMouse:
		for i in rows.size():
			if rows[i].has_point(e.position):
				if e is InputEventMouseMotion: at = i
				elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					at = i
					pick()
		return
	var was := at
	if e.is_action_pressed("ui_down"): at = mini(at + 1, list.size() - 1)
	elif e.is_action_pressed("ui_up"): at = maxi(at - 1, 0)
	elif e.is_action_pressed("ui_right") and at < 5: at = 5 + mini(at, 4)
	elif e.is_action_pressed("ui_left") and at >= 5: at = mini(at - 5, 4)
	elif e.is_action_pressed("ui_accept"): pick()
	if at != was: game.sound("hover", -12.0)

func pick() -> void:
	var row: Array = _list()[at]
	if not _have(row) or _on(row):
		game.sound("invalid" if not _have(row) else "hover", -10.0)
		return
	if row[0] == "monster": game.partner.call_out(row[1])
	else: game.hero.equip(row[1])
	game.sound("confirm", -6.0)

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
	say(left.position + Vector2(20, 40), "Monsters", 28, Color("ffd45a"))
	say(left.position + Vector2(wide - 18, 38), "%d of %d" % [game.partner.team.size(), Dex.ORDER.size()], 19, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	say(right.position + Vector2(20, 40), "Weapon", 28, Color("ffd45a"))
	say(right.position + Vector2(20, 410), "Outfit", 28, Color("ffd45a"))
	for i in list.size():
		var row: Array = list[i]
		var have := _have(row)
		var r := Rect2(left.position + Vector2(14, 60 + i * 118), Vector2(wide - 28, 108))
		if row[0] == "weapon": r = Rect2(right.position + Vector2(14, 60 + (i - 5) * 102), Vector2(wide - 28, 92))
		if row[0] == "outfit": r = Rect2(right.position + Vector2(14, 430 + (i - 8) * 102), Vector2(wide - 28, 92))
		rows.append(r)
		if i == at: draw_rect(r.grow(3), Color("ffd45a"))
		draw_rect(r, Color("6a4a5c") if _on(row) else Color("443039"))
		var p := r.position
		if row[0] == "monster":
			var m: Dictionary = Dex.MONSTERS[row[1]]
			if have:
				face(Rect2(p + Vector2(12, 12), Vector2(84, 84)), row[1], 2 if _on(row) else 0)
				say(p + Vector2(110, 32), m.name, 23)
				say(p + Vector2(110, 58), m.type, 18, Dex.TINT[m.type].lerp(Color.WHITE, 0.3))
				say(p + Vector2(110 + 62, 58), m.special, 18)
				say(p + Vector2(110, 86), m.does, 16, Color("d8c9b8"))
			else:
				draw_rect(Rect2(p + Vector2(12, 12), Vector2(84, 84)), Color("2a1c26"))
				say(p + Vector2(54, 68), "?", 40, Color("8a7480"), HORIZONTAL_ALIGNMENT_CENTER)
				say(p + Vector2(110, 60), "Not caught yet", 19, Color("a08c96"))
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
		if _on(row): say(r.position + Vector2(r.size.x - 12, 30), "in use" if row[0] != "monster" else "with you", 17, Color("a8e07a"), HORIZONTAL_ALIGNMENT_RIGHT)
	say(Vector2(size.x * 0.5, y - 26), "Bag", 38, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, size.y - 40), "Click or press Enter to choose        I or Esc to close", 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
