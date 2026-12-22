extends Control
## Bars, warnings over the monsters' heads and the start and end cards.

const INK := Color("2a1c26")
const CREAM := Color("fff1d2")
var game
var font: Font
var shown := 100.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = get_theme_default_font()

func say(p: Vector2, s: String, size := 20, tint := CREAM, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if align == HORIZONTAL_ALIGNMENT_CENTER: p.x -= w * 0.5
	if align == HORIZONTAL_ALIGNMENT_RIGHT: p.x -= w
	draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4 + size / 9, INK)
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)

func bar(r: Rect2, amount: float, tint: Color, ghost := 0.0) -> void:
	draw_rect(r.grow(3), INK)
	draw_rect(r, Color("5a4552"))
	if ghost > amount: draw_rect(Rect2(r.position, Vector2(r.size.x * ghost, r.size.y)), CREAM)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(amount, 0, 1), r.size.y)), tint)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(amount, 0, 1), r.size.y * 0.35)), Color(1, 1, 1, 0.25))

func _draw() -> void:
	if game == null: return
	var hero = game.hero
	shown = move_toward(shown, hero.hp, 0.7) if shown > hero.hp else hero.hp
	if game.red > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0.1, 0.05, game.red * 0.22))
	if game.started and not game.over:
		_monsters()
		bar(Rect2(34, 34, 330, 20), hero.hp / 100.0, Color("e8543c"), shown / 100.0)
		bar(Rect2(34, 64, 240, 10), hero.stamina / 100.0, Color("8fd05a"))
		for i in 3:
			var p := Vector2(46 + i * 30, 100)
			draw_circle(p, 12, INK)
			draw_circle(p, 9, Color("8ff0a0") if i < hero.flasks else Color("5a4552"))
		say(Vector2(134, 107), "Q", 16)
		# Kilnip's big cinder
		var c := Vector2(66, size.y - 70)
		var ready: float = 1.0 - game.partner.burst / game.partner.WAIT
		draw_circle(c, 37, INK)
		draw_circle(c, 32, Color("5a4552"))
		if ready >= 1.0: draw_circle(c, 32, Color("ff8a34"))
		else: draw_arc(c, 24, -PI / 2, -PI / 2 + TAU * ready, 40, Color("ff8a34"), 14)
		say(c + Vector2(0, 9), "E", 26, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		say(c + Vector2(48, 7), "Kilnip: big cinder", 20)
		say(Vector2(size.x - 34, 48), "Reach the old beacon", 24, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
		say(Vector2(size.x - 34, 74), "%d m" % roundi(hero.position.distance_to(game.world.goal)), 22, Color("ffd45a"), HORIZONTAL_ALIGNMENT_RIGHT)
		if game.lighting > 0.0: bar(Rect2(size.x * 0.5 - 130, size.y - 96, 260, 14), game.lighting, Color("ffd45a"))
		if hero.crouched and game.lighting == 0.0: say(Vector2(size.x * 0.5, size.y - 44), "Hidden in the grass" if hero.hidden else "Sneaking", 22, Color("a8e07a") if hero.hidden else CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		elif game.tip != "": say(Vector2(size.x * 0.5, size.y - 44), game.tip, 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		if game.paused: _card("Paused", [], "Click to go on")
	elif not game.started: _card("Falloutmon: action test", ["Reach the old beacon at the end of the path.", "Monsters you see can be fought, or avoided.", "",
		"WASD  move          Mouse  look          Shift  sprint", "Left click  swing (x3)          Hold right click  heavy swing", "Space  dodge roll          Q  drink a flask", "C or Ctrl  sneak: tall grass hides you", "E  Kilnip's big cinder          Tab  lock on", "", "Gamepad works too.   Esc  pause   F2  faster graphics"], "Click or press Enter to start")
	else:
		var s: Dictionary = game.stats
		var time := "%d:%02d" % [int(s.time) / 60, int(s.time) % 60]
		if game.won: _card("The beacon is lit!", ["Time  " + time, "Monsters beaten  %d of %d" % [s.beaten, game.wilds.size()], "Never noticed you  %d" % (game.wilds.size() - s.seen.size()), "Sneak attacks  %d      Perfect dodges  %d" % [s.sneaks, s.dodges]], "Press R to play again")
		else: _card("You were knocked out", ["Time  " + time, "Monsters beaten  %d of %d" % [s.beaten, game.wilds.size()], "", "Every attack is drawn on the ground first: roll through it.", "Or crouch in the tall grass and go round."], "Press R to try again")

func _monsters() -> void:
	var cam: Camera3D = game.cam
	for w in game.wilds:
		if not w.alive(): continue
		var top: Vector3 = w.position + Vector3(0, 2.05 if w.species in ["filamoth", "tinhorn", "bottlenewt"] else 1.5, 0)
		if cam.is_position_behind(top) or w.position.distance_to(game.hero.position) > 24.0: continue
		var p := cam.unproject_position(top)
		if w.fighting():
			bar(Rect2(p + Vector2(-46, -8), Vector2(92, 8)), w.hp / w.kind.hp, Color("e8543c"))
			if w.state == "chase" and w.timer < 0.9 and w.lost == 0.0 and w.hp == w.kind.hp: say(p + Vector2(0, -18), "!", 44, Color("ff5a3a"), HORIZONTAL_ALIGNMENT_CENTER)
		elif w.notice > 0.05:
			draw_circle(p, 17, INK)
			draw_arc(p, 11, -PI / 2, -PI / 2 + TAU * w.notice, 28, Color("ffd45a"), 7)
			say(p + Vector2(0, -20), "?", 28, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
		elif w.body.asleep: say(p + Vector2(sin(game.clock * 2.0) * 5.0, 0), "z z z", 20, Color("d5e4f2"), HORIZONTAL_ALIGNMENT_CENTER)
		if game.locked == w:
			var m: Vector2 = cam.unproject_position(w.position + Vector3(0, w.middle(), 0))
			for i in 4:
				var a: float = i * PI / 2 + game.clock
				draw_line(m + Vector2.from_angle(a) * 30, m + Vector2.from_angle(a) * 42, INK, 8)
				draw_line(m + Vector2.from_angle(a) * 31, m + Vector2.from_angle(a) * 41, Color("ffd45a"), 4)

func _card(title: String, lines: Array, last: String) -> void:
	var tall := 150.0 + lines.size() * 30.0
	var r := Rect2(size * 0.5 - Vector2(390, tall * 0.5), Vector2(780, tall))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.07, 0.12, 0.35))
	draw_rect(r.grow(5), CREAM)
	draw_rect(r, Color("3a2834"))
	say(r.position + Vector2(390, 56), title, 36, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
	for i in lines.size(): say(r.position + Vector2(390, 100 + i * 30), lines[i], 19, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(r.get_center().x, r.end.y - 22), last, 22, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)
