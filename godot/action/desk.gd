extends "res://action/hud.gd"
## The pause, the settings and the map. While one of them is open the game waits.

const Options := preload("res://action/options.gd")
const Map := preload("res://action/map.gd")
const GOLD := Color("ffd45a")
const PLUM := Color("3a2834")
const ROWS := [["language", "Language"], ["volume", "Volume"], ["effects", "Effects"], ["music", "Music"], ["ambience", "Ambience"], ["mouse", "Mouse speed"], ["stick", "Gamepad camera speed"], ["upside", "Turn the camera upside down"], ["full", "Full screen"], ["light", "Light graphics"], ["calm", "No flashes on the last blow"], ["again", "Back to default"]]
const RANGE := {"volume": [0.0, 1.0, 0.05], "effects": [0.0, 1.0, 0.05], "ambience": [0.0, 1.0, 0.05], "music": [0.0, 1.0, 0.05], "mouse": [0.2, 3.0, 0.1], "stick": [0.2, 3.0, 0.1]}
const TINTS := {"on": Color("fff0b0"), "lift": Color("e08cc0"), "camp": Color("ff9a4a"), "person": Color("8fd0f0"), "trainer": Color("ffd45a"), "beaten": Color("a08c96"), "den": Color("a8e07a")}
const KINDS := {"on": "The way on", "lift": "Lift", "camp": "Camp", "person": "Person", "trainer": "Trainer", "beaten": "Beaten trainer", "den": "Den"}

var page := ""               # "", settings, map
var at := 0                  # the chosen row, or the chosen button of the pause
var spots: Array = []        # where each of them is drawn
var held := ""               # the slider the mouse holds
var whole := false           # the map shows the whole way
var map := Map.new()
var middle := Vector2.ZERO   # the place in the middle of the map
var zoom := 4.0              # pixels for a metre
var frame := Control.new()   # what the map lies in
var sheet := TextureRect.new()
var back := ColorRect.new()

func _ready() -> void:
	super()
	map.game = game
	for n in [back, frame]:
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.show_behind_parent = true      # the pins are drawn over them
		n.visible = false
		add_child(n)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.color = Color("2a1f29")
	frame.clip_contents = true
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.material = ShaderMaterial.new()
	sheet.material.shader = load("res://action/map.gdshader")
	frame.add_child(sheet)

func open(which: String) -> void:
	page = which
	at = 0
	held = ""
	if which == "map":
		whole = false
		_look()
	game._free_mouse()
	game.sound("confirm", -8.0)
	queue_redraw()

func close() -> void:
	page = ""
	at = 0
	back.visible = false
	frame.visible = false
	game.sound("cancel", -8.0)
	if game.started and not game.paused and not game.over: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_redraw()

func _look() -> void:
	map.open()
	sheet.texture = map.tex
	if map.tex == null: return
	sheet.material.set_shader_parameter("pixels", map.tex.get_size())
	sheet.material.set_shader_parameter("ground", map.tex)
	var r := _window()
	var fit := minf(r.size.x / map.room.size.x, r.size.y / map.room.size.y)
	zoom = clampf(fit * 0.96, clampf(r.size.x / map.room.size.x, 3.2, 4.6), 9.0) if fit < 3.0 else minf(fit * 0.96, 9.0)
	middle = map.at(game.hero.position)
	_hold()

## As much of the window as can be stays full of map.
func _hold() -> void:
	var half := _window().size * 0.5 / zoom
	for i in 2: middle[i] = clampf(middle[i], map.room.position[i] + half[i], map.room.end[i] - half[i]) if half[i] * 2.0 < map.room.size[i] else map.room.get_center()[i]

## The pause has these buttons: what it does, its words, its key.
func buttons() -> Array:
	var l := [["go", "Go on playing", "Esc"], ["map", "Map", "M"], ["settings", "Settings", "O"]]
	if game.giant == null or game.abroad: l.append(["new", "New game", "N"])
	if game.giant: l.append(["title", "Back to the title", "B"])
	return l

## The game asks this first what to do with a key or a click. Says whether it was for one of these screens.
func takes(e: InputEvent) -> bool:
	if page != "":
		_input_page(e)
		return true
	var key: int = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if not game.started:
		if key != KEY_O and not (click and game.hud.tools.has_point(e.position)): return false
		open("settings")
		return true
	if game.over or game.looking: return false
	if key == KEY_M and game.going.is_empty() and not game.finale.on and not (game.giant and game.giant.filming()):
		open("map")
		return true
	if not game.paused:
		if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START:
			at = 0
			game._pause()
			return true
		return false
	var n := buttons().size()
	if key == KEY_O: _press("settings")
	elif key == KEY_ESCAPE: _press("go")
	elif e.is_action_pressed("ui_down"): at = (at + 1) % n
	elif e.is_action_pressed("ui_up"): at = (at + n - 1) % n
	elif e.is_action_pressed("ui_accept"): _press(buttons()[at][0])
	elif e is InputEventMouse:
		for i in spots.size():
			if not spots[i].has_point(e.position): continue
			at = i
			if click: _press(buttons()[i][0])
			return true
		return false                 # a click beside them goes on with the game
	else: return false
	return true

func _press(what: String) -> void:
	match what:
		"go":
			game.paused = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			queue_redraw()
		"new": game.ask_new()
		"title":
			game.save()
			game.get_tree().reload_current_scene()
		_: open(what)

func _input_page(e: InputEvent) -> void:
	var key: int = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	if e.is_action_pressed("ui_cancel") or key == (KEY_M if page == "map" else KEY_O): return close()
	if page == "map": return _input_map(e)
	if e.is_action_pressed("ui_down", true): at = (at + 1) % ROWS.size()
	elif e.is_action_pressed("ui_up", true): at = (at + ROWS.size() - 1) % ROWS.size()
	elif e.is_action_pressed("ui_left", true): _change(ROWS[at][0], -1)
	elif e.is_action_pressed("ui_right", true): _change(ROWS[at][0], 1)
	elif e.is_action_pressed("ui_accept"):
		if not RANGE.has(ROWS[at][0]): _change(ROWS[at][0], 1)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		held = ""
		if not e.pressed: return
		for i in spots.size():
			if not spots[i].has_point(e.position): continue
			at = i
			if RANGE.has(ROWS[i][0]):
				held = ROWS[i][0]
				_drag(e.position.x)
			else: _change(ROWS[i][0], 1)
	elif e is InputEventMouseMotion:
		if held != "": _drag(e.position.x)
		else: for i in spots.size(): if spots[i].has_point(e.position): at = i

func _change(k: String, by: int) -> void:
	if RANGE.has(k): Options.put(k, clampf(snappedf(Options.now[k] + by * RANGE[k][2], RANGE[k][2]), RANGE[k][0], RANGE[k][1]))
	elif k == "language": Options.put(k, "en" if Options.now.language == "pt" else "pt")
	elif k == "light": game.trim.choose(not game.trim.light)
	elif k == "again":
		if by > 0: for o in Options.FIRST: Options.put(o, Options.FIRST[o])
	else: Options.put(k, not Options.now[k])
	game.sound("hover", -8.0)

func _bar(i: int) -> Rect2: return Rect2(spots[i].position + Vector2(400, 17), Vector2(230, 12))
func _drag(x: float) -> void:
	var i := ROWS.map(func(r): return r[0]).find(held)
	var r: Array = RANGE[held]
	var to := snappedf(lerpf(r[0], r[1], clampf((x - _bar(i).position.x) / _bar(i).size.x, 0.0, 1.0)), r[2])
	if to == Options.now[held]: return
	Options.put(held, to)
	if held in ["volume", "effects"]: game.sound("hover", -8.0)

func _input_map(e: InputEvent) -> void:
	if e.is_action_pressed("partner") or e.is_action_pressed("lock") or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and spots.size() == 2 and spots[0 if whole else 1].has_point(e.position):
		whole = not whole
		game.sound("hover", -8.0)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var was: Vector2 = middle + (e.position - _window().get_center()) / zoom       # what lies under the mouse stays there
		zoom = clampf(zoom * (1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2), 1.0, 16.0)
		middle = was - (e.position - _window().get_center()) / zoom
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: middle -= e.relative / zoom

## Every frame while a page is open.
func tick(dt: float) -> void:
	if page == "map" and not whole and map.tex:
		middle += Input.get_vector("left", "right", "up", "down") * dt * 420.0 / zoom
		_hold()
	queue_redraw()

# ---- drawing ----
func _draw() -> void:
	if game == null: return
	back.visible = page == "map"
	frame.visible = page == "map" and not whole and map.tex != null
	if game.sure: return
	if page == "settings": _settings()
	elif page == "map": _map()
	elif game.paused and game.started and not game.over: _pause_card()

func _panel(wide: float, tall: float, title: String) -> Rect2:
	var r := Rect2(size * 0.5 - Vector2(wide, tall) * 0.5, Vector2(wide, tall))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.07, 0.12, 0.45))
	draw_rect(r.grow(5), CREAM)
	draw_rect(r, PLUM)
	say(r.position + Vector2(wide * 0.5, 56), title, 36, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	return r

func _pause_card() -> void:
	var l := buttons()
	var r := _panel(460, 130.0 + l.size() * 62.0, "Paused")
	spots.clear()
	for i in l.size():
		var b := Rect2(r.position + Vector2(50, 90 + i * 62), Vector2(360, 48))
		spots.append(b)
		draw_rect(b.grow(3), GOLD if i == at else CREAM)
		draw_rect(b, Color("6a4a5c") if i == at else Color("443039"))
		say(b.position + Vector2(20, 32), l[i][1], 23)
		say(b.position + Vector2(340, 32), l[i][2], 18, Color("ffe27a"), HORIZONTAL_ALIGNMENT_RIGHT)

func _settings() -> void:
	var r := _panel(780, 150.0 + ROWS.size() * 52.0, "Settings")
	spots.clear()
	for i in ROWS.size():
		var k: String = ROWS[i][0]
		var b := Rect2(r.position + Vector2(24, 84 + i * 52), Vector2(732, 46))
		spots.append(b)
		if i == at: draw_rect(b.grow(2), GOLD)
		draw_rect(b, Color("6a4a5c") if i == at else Color("443039"))
		say(b.position + Vector2(18, 31), ROWS[i][1], 21)
		var end := b.position + Vector2(714, 31)
		if RANGE.has(k):
			var line := _bar(i)
			var part := inverse_lerp(RANGE[k][0], RANGE[k][1], Options.now[k])
			bar(line, part, GOLD)
			draw_circle(line.position + Vector2(line.size.x * part, 6), 12, INK)
			draw_circle(line.position + Vector2(line.size.x * part, 6), 9, CREAM)
			say(end, "%d%%" % roundi(Options.now[k] * 100.0), 19, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
		elif k == "language": say(end, Words.NAMES[Options.now.language], 21, GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
		elif k != "again":
			var on: bool = game.trim.light if k == "light" else Options.now[k]
			say(end, "on" if on else "off", 21, Color("a8e07a") if on else Color("d8c9b8"), HORIZONTAL_ALIGNMENT_RIGHT)
	say(Vector2(r.get_center().x, r.end.y - 18), "Arrows or mouse to change          Esc to close", 18, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)

# ---- the map ----
func _window() -> Rect2: return Rect2(40, 90, size.x - 330, size.y - 150)
func _on_screen(p: Vector2) -> Vector2: return _window().get_center() + (p - middle) * zoom

func _map() -> void:
	spots.clear()
	for i in 2:
		var b := Rect2(40 + i * 290, 28, 276, 44)
		spots.append(b)
		draw_rect(b.grow(3), GOLD if whole == (i == 1) else CREAM)
		draw_rect(b, Color("6a4a5c") if whole == (i == 1) else Color("443039"))
		say(b.get_center() + Vector2(0, 8), ["Where you are", "The whole way"][i], 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x * 0.5, size.y - 22), "E for the other map          " + ("" if whole or map.tex == null else "Wheel to zoom          drag or WASD to move          ") + "M or Esc to close", 18, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)
	if whole: return _way()
	var r := _window()
	draw_rect(r.grow(4), CREAM, false, 4.0)
	if map.tex == null: return say(r.get_center(), "There is no map of this place.", 26, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	frame.position = r.position
	frame.size = r.size
	sheet.position = _on_screen(map.room.position) - r.position
	sheet.size = map.room.size * zoom
	var taken := []               # where words stand already
	var here := _on_screen(map.at(game.hero.position))
	var goal := map.goal()
	taken.append(Rect2(here - Vector2(16, 16), Vector2(32, 32)))
	var marks := map.marks()
	for m in marks:
		var p := _on_screen(map.at(m[1]))
		if r.grow(-10).has_point(p): taken.append(Rect2(p - Vector2(11, 11), Vector2(22, 22)))
	for n in map.NAMES.get(map.area(), []):
		var p := _on_screen(n[1])
		if r.grow(-60).has_point(p): _name(p + Vector2(0, 8), n[0], 26, GOLD, taken, r)
	for m in marks:
		var p := _on_screen(map.at(m[1]))
		if not r.grow(-10).has_point(p): continue
		_pin(p, m[0])
		if m[0] != "camp": _name(p + Vector2(0, 30), m[2], 16, CREAM, taken, r)
	if goal != Vector3.INF:
		var p := _on_screen(map.at(goal))
		var inside := p.clamp(r.position + Vector2(20, 20), r.end - Vector2(20, 20))      # at the edge when it lies further away
		_star(inside, 15.0 + 2.0 * sin(Time.get_ticks_msec() * 0.004))
	if r.has_point(here): _you(here)
	_legend(marks, goal != Vector3.INF)

func _name(p: Vector2, text: String, tall: int, tint: Color, taken: Array, r: Rect2) -> void:
	var w := font.get_string_size(Words.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
	for to in [p, p - Vector2(0, 44)]:
		var x := clampf(to.x, r.position.x + w * 0.5 + 6, r.end.x - w * 0.5 - 6)
		var room := Rect2(x - w * 0.5, to.y - tall, w, tall + 6)
		if not r.encloses(room) or taken.any(func(o): return o.intersects(room)): continue
		taken.append(room)
		return say(Vector2(x, to.y), text, tall, tint, HORIZONTAL_ALIGNMENT_CENTER)

func _pin(p: Vector2, kind: String) -> void:
	var t: Color = TINTS[kind]
	match kind:
		"camp":
			draw_colored_polygon([p + Vector2(-10, 9), p + Vector2(0, -13), p + Vector2(10, 9)], INK)
			draw_colored_polygon([p + Vector2(-6, 6), p + Vector2(0, -7), p + Vector2(6, 6)], t)
		"on", "lift":
			draw_colored_polygon([p + Vector2(-11, 0), p + Vector2(0, -14), p + Vector2(11, 0), p + Vector2(0, 14)], INK)
			draw_colored_polygon([p + Vector2(-7, 0), p + Vector2(0, -9), p + Vector2(7, 0), p + Vector2(0, 9)], t)
		_:
			draw_circle(p, 10, INK)
			draw_circle(p, 7, t)
			if kind == "trainer": draw_string(font, p + Vector2(-2.5, 6), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)

func _star(p: Vector2, big: float) -> void:
	for k in [[big + 5.0, INK], [big, GOLD]]:
		var l := PackedVector2Array()
		for i in 10: l.append(p + Vector2.from_angle(-PI / 2 + i * TAU / 10.0) * k[0] * (1.0 if i % 2 == 0 else 0.48))
		draw_colored_polygon(l, k[1])

func _you(p: Vector2) -> void:
	var a: float = atan2(cos(game.hero.facing), sin(game.hero.facing))
	for k in [[21.0, INK], [15.0, Color("e8543c")]]:
		draw_colored_polygon([p + Vector2.from_angle(a) * k[0], p + Vector2.from_angle(a + 2.45) * k[0] * 0.85, p - Vector2.from_angle(a) * k[0] * 0.25, p + Vector2.from_angle(a - 2.45) * k[0] * 0.85], k[1])

func _legend(marks: Array, has_goal: bool) -> void:
	var p := Vector2(size.x - 256, 116)
	var a := map.area()
	if Map.Places.ALL.has(a) or Map.CALLED.has(a):
		for line in _split(Words.t(Map.called(a)), 250.0, 23):
			say(p + Vector2(-12, 0), Words.keep(line), 23, GOLD)
			p.y += 30
		p.y += 14
	_you(p + Vector2(4, -4))
	say(p + Vector2(28, 3), "You", 18)
	p.y += 38
	if has_goal:
		_star(p + Vector2(4, -4), 12)
		say(p + Vector2(28, 3), "Goal", 18)
		p.y += 38
	for k in KINDS:
		if not marks.any(func(m): return m[0] == k): continue
		_pin(p + Vector2(4, -4), k)
		say(p + Vector2(28, 3), KINDS[k], 18)
		p.y += 38
	var c := map.chests()
	if c[1] > 0: for line in _split(Words.t("%d of %d chests found" % c), 250.0, 18):
		say(p + Vector2(-12, 12), Words.keep(line), 18, Color("d8c9b8"))
		p.y += 24

func _split(text: String, wide: float, tall: int) -> Array:
	var lines := [""]
	for word in text.split(" "):
		if lines[-1] != "" and font.get_string_size(lines[-1] + word, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x > wide: lines.append("")
		lines[-1] += word + " "
	return lines.map(func(l): return l.strip_edges())

## Every place there is, in the order you come to them, winding down the page. Those you have not seen keep their secret.
func _way() -> void:
	var all := Map.way()
	var been := map.reached()
	var now := map.now_at()
	var many := 7
	var rows := ceili(all.size() / float(many))
	var gap := Vector2((size.x - 200.0) / (many - 1), (size.y - 250.0) / maxi(rows - 1, 1))
	var at_ := func(i: int) -> Vector2:
		var row := i / many
		var x := i % many
		return Vector2(100 + (x if row % 2 == 0 else many - 1 - x) * gap.x, 130 + row * gap.y + 14.0 * sin(i * 2.1))
	for i in all.size() - 1:
		var a: Vector2 = at_.call(i)
		var b: Vector2 = at_.call(i + 1)
		var known: bool = all[i] in been and all[i + 1] in been
		if known:
			draw_line(a, b, INK, 14)
			draw_line(a, b, Color("e8c98a"), 8)
		else: draw_dashed_line(a, b, Color("5a4552"), 6, 14)
	for i in all.size():
		var p: Vector2 = at_.call(i)
		var k: String = all[i]
		var is_road := k in ["road", "hill"] or k.ends_with("_road")
		var big := 19.0 if is_road else 27.0
		if k == now: draw_circle(p, big + 11.0 + 2.0 * sin(Time.get_ticks_msec() * 0.004), GOLD)
		draw_circle(p, big + 5.0, INK)
		if not k in been:
			draw_circle(p, big, Color("443039"))
			say(p + Vector2(0, 8), "?", 24, Color("a08c96"), HORIZONTAL_ALIGNMENT_CENTER)
			continue
		draw_circle(p, big, Color("8fae6a") if is_road else Color("e8543c") if k == now else Color("c98a5a"))
		say(p + Vector2(0, 8), str(i + 1), 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		var lines := _split(Words.t(Map.called(k)), gap.x - 24.0, 16)
		for j in lines.size(): say(p + Vector2(0, big + 26 + j * 19), Words.keep(lines[j]), 16, GOLD if k == now else CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(size.x - 40, 58), "%d of %d places found" % [all.filter(func(k): return k in been).size(), all.size()], 21, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
