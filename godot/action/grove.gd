extends "res://action/hud.gd"
## The screen of the Tree of skills, and the choices that belong to it: what becomes of a beaten aspect ("fate"), of a beaten leader ("judge"), and how the story ends ("end"). Everything waits while it is open.

const Magic := preload("res://action/tree.gd")
var mode := ""               # "", tree, fate, judge, end
var branch := "trunk"
var at := 0                  # which skill, choice or ending
var hint := ""
var aspect := ""             # whose fate you choose
var held := 0.0              # a choice needs a moment before it can be made, so that a blow does not make it
var spots := {}              # branch: where its light is drawn, for the mouse
var rows: Array = []
var reset := Rect2()

func open(what: String, about := "") -> void:
	if mode != "" or not game.started or what == "tree" and (game.over or game.paused or game.looking or game.sure or not game.going.is_empty() or game.finale.on or game.giant != null and game.giant.filming()): return
	mode = what
	hint = ""
	at = 0
	held = 0.0
	aspect = about
	if what == "tree" and not game.tree.open(branch): branch = "trunk"
	game.locked = null
	if game.bot == null: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.sound("confirm", -8.0)
	game.hud.queue_redraw()
	queue_redraw()

func close() -> void:
	var was := mode
	mode = ""
	spots.clear()
	rows.clear()
	queue_redraw()                    # it draws nothing once closed, so wipe the last picture
	if game.bot == null: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if was == "tree":
		game.tree._store()
		game.sound("cancel", -8.0)

func wait(dt: float) -> void:
	game.clock += dt
	held += dt
	game.hud.queue_redraw()
	queue_redraw()

func _branches() -> Array: return ["trunk"] + Magic.ASPECTS.keys()
func _known() -> Array: return game.moves.known().filter(func(m): return not m in game.tree.taken)      # the guardians' moves, under the trunk

func input(e: InputEvent) -> void:
	var n: int = {"tree": Magic.SKILLS[branch].size() + (_known().size() if branch == "trunk" else 0), "fate": 2, "judge": 2, "end": Magic.ENDINGS.size() + 1}[mode]
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if not mode in ["fate", "judge"] and (e.is_action_pressed("ui_cancel") or mode == "tree" and e.is_action_pressed("tree")): return close()
	if e is InputEventMouse:
		for i in rows.size(): if rows[i].has_point(e.position):
			at = i
			if click: _pick()
			return
		if click and mode == "tree":
			for b in spots: if spots[b].distance_to(e.position) < 34.0: return _go(b)
			if reset.has_point(e.position): _undo()
		return
	if e.is_action_pressed("ui_down"): at = (at + 1) % n
	elif e.is_action_pressed("ui_up"): at = (at + n - 1) % n
	elif mode == "tree" and (e.is_action_pressed("ui_right") or e.is_action_pressed("ui_left")):
		var all := _branches()
		return _go(all[posmod(all.find(branch) + (1 if e.is_action_pressed("ui_right") else -1), all.size())])
	elif e.is_action_pressed("ui_accept"): return _pick()
	elif mode == "tree" and e.is_action_pressed("again"): return _undo()
	else: return
	hint = ""
	game.sound("hover", -12.0)

func _go(b: String) -> void:
	branch = b
	at = 0
	hint = ""
	game.sound("hover", -10.0)

func _undo() -> void:
	if game.in_fight() or game.bout: hint = "Not in the middle of a fight."
	elif game.tree.taken.is_empty(): hint = "You have not spent any."
	else:
		game.tree.undo()
		hint = "All your points are back."
		game.sound("cancel", -6.0)
		return
	game.sound("invalid", -10.0)

func _pick() -> void:
	match mode:
		"tree":
			var list: Array = Magic.SKILLS[branch]
			var tree = game.tree
			if at >= list.size() or list[at].has("spell") and tree.has(list[at].id):      # on or off the button
				var m: String = _known()[at - list.size()] if at >= list.size() else list[at].id
				tree.swap_hand(m)
				hint = "%s is on the button now." % game.moves.ALL[m].name if m in tree.hand else "%s is off the button." % game.moves.ALL[m].name
				return game.sound("confirm", -8.0)
			hint = tree.why_not(branch, at)
			if tree.take(branch, at):
				hint = ""
				game.sound("end_victory", -9.0, 1.3)
			else: game.sound("invalid", -10.0)
		"fate":
			if held < 0.6: return
			var a := aspect
			var how: String = ["planted", "destroyed"][at]
			close()
			game.tree.settle(a, how)
		"judge":
			if held < 0.6: return
			var how: String = ["forgiven", "killed"][at]
			close()
			game.vows.judge(aspect, how)
			if game.giant and game.giant.has_method("_judged"): game.giant._judged(how)
		"end":
			if held < 0.6: return
			if at == Magic.ENDINGS.size(): return close()
			var which: String = Magic.ENDINGS.keys()[at]
			if not which in game.tree.open_endings():
				hint = Magic.ENDINGS[which].how + "."
				return game.sound("invalid", -10.0)
			close()
			if game.giant and game.giant.has_method("finish"): game.giant.finish(which)

# ---- drawing ----
func _lines(text: String, wide: float, tall: int) -> Array:
	var l := [""]
	for word in Words.t(text).split(" "):
		if font.get_string_size(l[-1] + word, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x > wide: l.append("")
		l[-1] += word + " "
	for i in l.size(): l[i] = Words.keep(l[i].strip_edges())
	return l

func _draw() -> void:
	if game == null or mode == "": return
	rows.clear()
	spots.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.07, 0.13, 0.90 if mode == "tree" else 0.62))
	match mode:
		"tree": _tree()
		"fate": _fate()
		"judge": _judge()
		"end": _end()

## The Tree itself, at o, u for one step: lines, then lights. Those you have settled shine, a destroyed one is a broken ring.
func _figure(o: Vector2, u: Vector2, wide: float) -> Dictionary:
	var tree = game.tree
	var where := {}
	for a in Magic.ASPECTS: where[a] = o + Magic.ASPECTS[a].at * u
	for p in Magic.PATHS:
		var both: bool = tree.fate(p[0]) == "planted" and tree.fate(p[1]) == "planted"
		draw_line(where[p[0]], where[p[1]], INK, 9.0)
		draw_line(where[p[0]], where[p[1]], Color("ffe9a8") if both else Color("594a63"), 4.0)
	for a in where:
		var c: Color = Magic.ASPECTS[a].tint
		var p: Vector2 = where[a]
		draw_circle(p, wide + 4.0, INK)
		match tree.fate(a):
			"planted":
				draw_circle(p, wide + 7.0 + 2.0 * sin(game.clock * 2.0 + p.y), Color(c, 0.30))
				draw_circle(p, wide, c)
				draw_circle(p - Vector2(wide, wide) * 0.28, wide * 0.30, Color(1, 1, 1, 0.55))
			"destroyed":
				draw_circle(p, wide, Color("2f2536"))
				for k in 3: draw_arc(p, wide - 4.0, k * TAU / 3.0 + 0.3, (k + 1) * TAU / 3.0 - 0.2, 14, c, 5.0)
			_:
				draw_circle(p, wide, Color("3d3148"))
				draw_arc(p, wide - 2.0, 0, TAU, 32, Color(c, 0.45), 2.5)
	return where

func _tree() -> void:
	var tree = game.tree
	var mid := Vector2(size.x * 0.27, size.y * 0.5 - 292.0)
	var u := Vector2(minf(150.0, size.x * 0.105), 76.0)
	say(Vector2(size.x * 0.27, mid.y - 24.0), "The Tree", 34, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
	var o := mid + Vector2(0, 26)
	var foot := o + Vector2(0, 7.35 * u.y)
	draw_line(o + Vector2(0, 6 * u.y), foot, INK, 26.0)
	draw_line(o + Vector2(0, 6 * u.y), foot, Color("8a5f46"), 18.0)
	for x in [-1.0, -0.45, 0.45, 1.0]: draw_line(foot, foot + Vector2(x * 74.0, 22.0), Color("8a5f46"), 8.0)
	spots = _figure(o, u, 23.0)
	spots.trunk = foot
	draw_circle(foot, 27, INK)
	draw_circle(foot, 23, Color("a8764f"))
	for b in spots:                                                    # one dot for each skill, filled when you have it
		var p: Vector2 = spots[b]
		if b == branch: draw_arc(p, 33.0, 0, TAU, 40, CREAM, 4.0)
		var list: Array = Magic.SKILLS[b]
		for i in list.size():
			var q := p + Vector2((i - (list.size() - 1) * 0.5) * 13.0, 37.0)
			draw_circle(q, 6.0, INK)
			draw_circle(q, 4.0, Color("ffd45a") if tree.has(list[i].id) else Color("6d5c78"))
	var left := Vector2(36, size.y - 150.0)                         # what they think of you
	say(left, "What they think of you", 17, Color("ffd45a"))
	var k := 0
	for f in Magic.SIDES:
		var s: String = tree.stands(f)
		say(left + Vector2(0, 24 + k * 21), "%s: %s" % [Magic.SIDES[f], {"friend": "trust you", "wary": "are not sure", "enemy": "see an enemy"}[s]], 15, {"friend": Color("a8e07a"), "wary": CREAM, "enemy": Color("ff9a7a")}[s])
		k += 1
	_panel()
	if hint: say(Vector2(size.x * 0.71, size.y - 62), hint, 19, Color("ffb08a"), HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, size.y - 24), "Left and right: branches        Up and down: skills        Enter: take        R: all points back        H or Esc: close", 17, CREAM, HORIZONTAL_ALIGNMENT_CENTER)

func _panel() -> void:
	var tree = game.tree
	var r := Rect2(size.x * 0.48, size.y * 0.5 - 318.0, size.x * 0.52 - 36.0, 560.0)
	draw_rect(r.grow(4), CREAM)
	draw_rect(r, Color(0.20, 0.14, 0.18, 0.98))
	var p := r.position
	var free: int = tree.spare()
	say(p + Vector2(r.size.x - 18, 36), "1 point to spend" if free == 1 else "%d points to spend" % free, 20, Color("ffd45a") if free > 0 else Color("a08c96"), HORIZONTAL_ALIGNMENT_RIGHT)
	bar(Rect2(p + Vector2(r.size.x - 178, 48), Vector2(160, 7)), tree.part(), Color("ffd45a"))
	if branch == "trunk":
		say(p + Vector2(18, 38), "The trunk", 28, Color("d8a878"))
		say(p + Vector2(18, 62), "Your own weak magic. Take these in any order.", 16, Color("d8c9b8"))
	else:
		var a: Dictionary = Magic.ASPECTS[branch]
		say(p + Vector2(18, 38), a.name, 28, a.tint.lerp(Color.WHITE, 0.2))
		var tale: String = {"planted": "%s. It grows in your Seed." % a.old, "destroyed": "%s. You destroyed it, and its strength is yours." % a.old}.get(tree.fate(branch), "%s. Opens when you have settled the aspect of %s." % [a.old, a.city])
		say(p + Vector2(18, 62), tale, 16, Color("d8c9b8"))
	var list: Array = Magic.SKILLS[branch]
	var extra: Array = _known() if branch == "trunk" else []
	var tall := 74.0 if branch == "trunk" else 122.0
	if extra: tall = 58.0
	for i in list.size():
		var s: Dictionary = list[i]
		var m: Dictionary = game.moves.ALL[s.id] if s.has("spell") else s
		var row := Rect2(p + Vector2(16, 78 + i * tall), Vector2(r.size.x - 32, tall - 9))
		rows.append(row)
		var mine: bool = tree.has(s.id)
		var could: bool = tree.why_not(branch, i) == ""
		if i == at: draw_rect(row.grow(3), Color("ffd45a"))
		draw_rect(row, Color("6a4a5c") if mine else Color("4a3a48") if could else Color("352a36"))
		var ink := CREAM if mine or could else Color("a08c96")
		say(row.position + Vector2(14, 25), m.name, 21, ink)
		if s.has("spell"): say(row.position + Vector2(row.size.x - 14, 50), "Spell, %d s" % roundi(tree.wait(m.wait)), 15, m.tint, HORIZONTAL_ALIGNMENT_RIGHT)
		say(row.position + Vector2(row.size.x - 14, 25), ("on the button" if s.id in tree.carried() else "off the button") if mine and s.has("spell") else "yours" if mine else Magic.count(s.cost), 16, Color("a8e07a") if mine else Color("ffd45a") if could else Color("a08c96"), HORIZONTAL_ALIGNMENT_RIGHT)
		var small := 15 if tall < 80.0 else 18
		var l := _lines(m.note, row.size.x - (150.0 if s.has("spell") else 28.0), small)
		for j in l.size(): say(row.position + Vector2(14, (43 if tall < 60.0 else 49 if tall < 80.0 else 56) + j * (small + 5)), l[j], small, Color("d8c9b8") if mine or could else Color("8d7a86"))
	if extra:
		var y := 78 + list.size() * tall
		say(p + Vector2(18, y + 18), "From the guardians. Up to %d moves and spells fit on the button, and T goes through them." % Magic.HAND, 15, Color("d8c9b8"))
		var w := (r.size.x - 32) / extra.size()
		for i in extra.size():
			var m: Dictionary = game.moves.ALL[extra[i]]
			var row := Rect2(p + Vector2(16 + i * w, y + 30), Vector2(w - 8, 62))
			rows.append(row)
			if at == list.size() + i: draw_rect(row.grow(3), Color("ffd45a"))
			draw_rect(row, Color("6a4a5c") if extra[i] in tree.carried() else Color("352a36"))
			say(row.position + Vector2(12, 26), m.name, 18, m.tint)
			say(row.position + Vector2(12, 49), "on the button" if extra[i] in tree.carried() else "off the button", 15, Color("a8e07a") if extra[i] in tree.carried() else Color("a08c96"))
	reset = Rect2()
	if not tree.taken.is_empty(): reset = _button(Vector2(r.end.x - 98, r.end.y + 34), "R: all points back", 204)

func _fate() -> void:
	var a: Dictionary = Magic.ASPECTS[aspect]
	var wide := minf(430.0, size.x * 0.40)
	var top := size.y * 0.5 - 210.0
	say(Vector2(size.x * 0.5, top - 46), a.old, 46, a.tint.lerp(Color.WHITE, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, top - 14), "%s lies open before you. What becomes of it?" % a.name, 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		var r := Rect2(size.x * 0.5 + (i - 1) * (wide + 24) + 12, top + 14, wide, 400)
		rows.append(r)
		if i == at: draw_rect(r.grow(6), Color("ffd45a"))
		else: draw_rect(r.grow(3), INK)
		draw_rect(r, Color("33483c") if i == 0 else Color("4a2a30"))
		var c := r.position + Vector2(wide * 0.5, 84)
		if i == 0:                                       # a seedling, and a light that breaks
			draw_circle(c, 46, Color(a.tint, 0.22))
			draw_line(c + Vector2(0, 40), c + Vector2(0, -8), Color("a8e07a"), 6)
			for s in [-1.0, 1.0]: draw_colored_polygon([c + Vector2(0, 6), c + Vector2(s * 22, -18), c + Vector2(s * 34, -12), c + Vector2(s * 20, 8)], Color("8fd05a"))
			draw_circle(c + Vector2(0, -20), 15, a.tint)
			draw_circle(c + Vector2(-4, -25), 4, Color.WHITE)
		else:
			for k in 7:
				var way := Vector2.from_angle(k * TAU / 7.0 + 0.2)
				var side := way.orthogonal() * 11.0
				var off := 8.0 + 4.0 * sin(game.clock * 2.0 + k)
				draw_colored_polygon([c + way * off - side * 0.3, c + way * (off + 14.0) + side, c + way * (off + 34.0), c + way * (off + 14.0) - side], a.tint.lerp(Color("ff5a4a"), 0.35))
		say(r.position + Vector2(wide * 0.5, 176), ["Plant it in the Seed", "Destroy it"][i], 28, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		var y := 210.0
		var texts := [a[["planted", "destroyed"][i]], "Its branch of the Tree opens, with %s." % Magic.count([Magic.PLANTED, Magic.DESTROYED][i]), ["It becomes part of the new Tree.", "You, your spells and your blows are %d%% stronger for good." % roundi(Magic.POWER * 100.0)][i]]
		for j in texts.size():
			for l in _lines(texts[j], wide - 44, 18):
				say(r.position + Vector2(22, y), l, 18, CREAM if j == 0 else Color("ffd45a"))
				y += 24
			y += 10
	say(Vector2(size.x * 0.5, top + 454), "Click, or up and down and Enter. You cannot take this back.", 19, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)

## Beaten, a leader of a faction lies before you.
func _judge() -> void:
	var V = game.vows
	var tint: Color = V.TINT[aspect]
	var wide := minf(430.0, size.x * 0.40)
	var top := size.y * 0.5 - 200.0
	say(Vector2(size.x * 0.5, top - 46), V.LEADERS[aspect], 46, tint.lerp(Color.WHITE, 0.25), HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, top - 14), "The fight is over. What happens now is up to you.", 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		var r := Rect2(size.x * 0.5 + (i - 1) * (wide + 24) + 12, top + 14, wide, 370)
		rows.append(r)
		if i == at: draw_rect(r.grow(6), Color("ffd45a"))
		else: draw_rect(r.grow(3), INK)
		draw_rect(r, Color("2f4552") if i == 0 else Color("3c2230"))
		var c := r.position + Vector2(wide * 0.5, 84)
		if i == 0:                                       # two threads that hold each other, and one that is cut
			draw_arc(c - Vector2(15, 0), 27, 0, TAU, 40, tint, 8, true)
			draw_arc(c + Vector2(15, 0), 27, 0, TAU, 40, Color("b8fff0"), 8, true)
			draw_arc(c - Vector2(15, 0), 27, -0.9, 0.2, 14, tint, 8, true)
		else:
			for s in [-1.0, 1.0]:
				draw_line(c + Vector2(s * 70, 4), c + Vector2(s * 13, 0), tint.lerp(Color("4a3440"), 0.35), 8)
				for k in 3: draw_line(c + Vector2(s * 14, 0), c + Vector2(s * 4, (k - 1) * 13.0 + 3.0 * sin(game.clock * 2.0 + k)), tint, 2.5)
		say(r.position + Vector2(wide * 0.5, 176), ["Forgive", "Kill"][i], 28, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		var shut: bool = [not V.hope(), not V.despair()][i]
		var ends: bool = [not V.judged.is_empty() and V.despair(), not V.judged.is_empty() and V.hope()][i]
		var texts := [["They live, and their people will remember it.", "Their people lose the one who led them. They will remember that, too."][i], ["This brings you closer to the one who wants to tie something new.", "This brings you closer to the one who wants to end it all."][i]]
		if ends: texts.append("You chose differently before. This shuts both of those ways for good.")
		elif shut: texts.append("Both of those ways are shut already.")
		var y := 210.0
		for j in texts.size():
			for l in _lines(texts[j], wide - 44, 18):
				say(r.position + Vector2(22, y), l, 18, CREAM if j == 0 else Color("ffd45a") if j == 1 else Color("ff9a7a"))
				y += 24
			y += 10
	say(Vector2(size.x * 0.5, top + 424), "Click, or up and down and Enter. You cannot take this back.", 19, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)

func _end() -> void:
	var tree = game.tree
	var open_: Array = tree.open_endings()
	var top := size.y * 0.5 - 270.0
	say(Vector2(size.x * 0.5, top - 8), "Before the Source", 40, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
	var left: int = Magic.ASPECTS.size() - tree.fates.size()
	say(Vector2(size.x * 0.5, top + 24), "What do you make of the world?" + ("" if left == 0 else "  One aspect is still unsettled." if left == 1 else "  %d aspects are still unsettled." % left), 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	_figure(Vector2(size.x * 0.22, top + 84), Vector2(minf(118.0, size.x * 0.09), 68.0), 19.0)
	var x := size.x * 0.42
	var wide := size.x * 0.58 - 48.0
	for i in Magic.ENDINGS.size():
		var id: String = Magic.ENDINGS.keys()[i]
		var e: Dictionary = Magic.ENDINGS[id]
		var can: bool = id in open_
		var r := Rect2(x, top + 48 + i * 96, wide, 86)
		rows.append(r)
		if i == at: draw_rect(r.grow(4), Color("ffd45a"))
		draw_rect(r, Color("5a4258") if can else Color("2e2531"))
		say(r.position + Vector2(18, 31), e.name, 25, CREAM if can else Color("8d7a86"))
		var l := _lines(e.note, wide - 36, 17)
		for j in l.size(): say(r.position + Vector2(18, 56 + j * 21), l[j], 17, Color("d8c9b8") if can else Color("7d6b77"))
		say(r.position + Vector2(wide - 16, 30), ("seen" if id in tree.seen else "open") if can else e.how, 15, Color("a8e07a") if can else Color("ff9a7a"), HORIZONTAL_ALIGNMENT_RIGHT)
	var back := _button(Vector2(x + 110, top + 66 + Magic.ENDINGS.size() * 96), "Not yet", 210)
	if at == Magic.ENDINGS.size(): draw_rect(back.grow(5), Color("ffd45a"), false, 4.0)
	rows.append(back)
	if hint: say(Vector2(x + wide, top + 72 + Magic.ENDINGS.size() * 96), hint, 18, Color("ffb08a"), HORIZONTAL_ALIGNMENT_RIGHT)
