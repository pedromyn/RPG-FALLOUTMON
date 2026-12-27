extends Control
## Bars, warnings over the monsters' heads and the start and end cards.

const INK := Color("2a1c26")
const CREAM := Color("fff1d2")
const Dex := preload("res://action/dex.gd")
const Words := preload("res://action/words.gd")
var game
var font: Font
var shown := 100.0
var anew := Rect2()        # the buttons on the cards, for the mouse
var yes := Rect2()
var no := Rect2()
var nine := Rect2()        # and the one for the monsters of Act 2
var town := Rect2()        # the visit to the city of Mercy
var journey := Rect2()     # the cities of Acts 2 to 4
var eight := Rect2()       # the trainers of Act 2
var tools := Rect2()       # the settings, on the title
var trial := Rect2()       # the button for the fight with the giant
var trial_two := Rect2()   # and with the second

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = get_theme_default_font()

func say(p: Vector2, s: String, size := 20, tint := CREAM, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	s = Words.t(s)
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

static var icons := {}

## A monster's picture on a tile of its type's colour. check/icons.gd draws the pictures.
func face(r: Rect2, species: String) -> void:
	draw_rect(r.grow(3), INK)
	draw_rect(r, Dex.TINT[Dex.MONSTERS[species].type].lerp(CREAM, 0.35))
	if not icons.has(species): icons[species] = load("res://action/icons/%s.png" % species)      # kept, or it is gone before the screen is drawn
	draw_texture_rect(icons[species], r, false)

func _draw() -> void:
	anew = Rect2()
	if game == null or game.looking or game.grove.mode != "": return
	var hero = game.hero
	shown = move_toward(shown, hero.hp, 0.7) if shown > hero.hp else hero.hp
	_dark()
	if game.finale.on: return
	if game.giant and game.giant.filming() and not game.over: return game.giant.title(self)
	if game.flash > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.96, 0.85, game.flash * 0.16))      # soft on purpose: bright flashes hurt some eyes
	if game.red > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0.1, 0.05, game.red * 0.22))
	if game.started and game.aura.on: _glory()
	if game.started: _shouts()
	if game.started and not game.over:
		_monsters()
		_aura()
		bar(Rect2(34, 34, 330, 20), hero.hp / 100.0, Color("e8543c"), shown / 100.0)
		bar(Rect2(34, 64, 240, 10), hero.stamina / 100.0, Color("8fd05a"))
		for i in hero.most:
			var p := Vector2(46 + i * 30, 100)
			draw_circle(p, 12, INK)
			draw_circle(p, 9, Color("8ff0a0") if i < hero.flasks else Color("5a4552"))
		say(Vector2(44 + hero.most * 30, 107), "Q", 16)
		var food: int = game.pack.food()
		if food > 0:
			thing(Rect2(34, 122, 26, 26), game.pack.best_food() if game.pack.best_food() != "" else "bun")
			say(Vector2(68, 143), "%d   G  eat" % food, 16)
		var k := 0
		for i in game.pack.works:
			var at := Rect2(34 + k * 34, 158, 26, 26)
			thing(at, i)
			draw_arc(at.get_center(), 17, -PI / 2, -PI / 2 + TAU * game.pack.works[i] / Dex.ITEMS[i]["for"], 28, Color("ffe27a"), 4)
			k += 1
		var team: Array = game.partner.team
		var kind: Dictionary = game.partner.kind
		for i in team.size():
			var on: bool = team[i] == game.partner.species
			var r := Rect2(34 + i * 62, size.y - 172, 50, 50)
			if on: draw_rect(r.grow(7), Color("ffd45a"))
			face(r, team[i])
			if not on: draw_rect(r, Color(0.16, 0.11, 0.15, 0.45))
			say(r.position + Vector2(38, 50), str(i + 1), 18)
			var l: int = game.partner.level(team[i])
			if l > 1: say(r.position + Vector2(-2, 14), "Lv %d" % l, 14, Color("ffe27a"))
		var c := Vector2(66, size.y - 66)
		var ready: float = game.partner.ready_part()
		draw_circle(c, 37, INK)
		draw_circle(c, 32, Color("5a4552"))
		if ready >= 1.0: draw_circle(c, 32, Dex.TINT[kind.type])
		else: draw_arc(c, 24, -PI / 2, -PI / 2 + TAU * ready, 40, Dex.TINT[kind.type], 14)
		say(c + Vector2(0, 9), "E", 26, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		say(c + Vector2(48, 0), "%s: %s" % [kind.name, kind.special], 20)
		var dizzy: float = game.partner.reeling.get(game.partner.species, 0.0)
		bar(Rect2(c.x + 48, c.y - 30, 130, 6), 1.0 - dizzy / game.partner.DIZZY if dizzy > 0.0 else game.partner.part(), Color("9aa0b8") if dizzy > 0.0 else Color("8fd05a"))
		say(c + Vector2(48, 25), "Level %d" % game.partner.level(), 16, Color("ffe27a"))
		bar(Rect2(c.x + 118, c.y + 14, 120, 8), Dex.progress(game.partner.xp.get(game.partner.species, 0.0)), Color("ffd45a"))
		if game.moves.ready != "":
			var m: Dictionary = game.moves.ALL[game.moves.ready]
			var o := size - Vector2(66, 66)
			var full: float = game.moves.part(game.moves.ready)
			draw_circle(o, 30, INK)
			draw_circle(o, 26, Color("5a4552"))
			if full >= 1.0: draw_circle(o, 26, m.tint)
			else: draw_arc(o, 19, -PI / 2, -PI / 2 + TAU * full, 40, m.tint, 12)
			say(o + Vector2(0, 8), "R", 23, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			say(o + Vector2(-42, 0), m.name, 20, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
			if game.tree.carried().size() > 1: say(o + Vector2(-42, 24), "T  another one", 16, Color("ffe27a"), HORIZONTAL_ALIGNMENT_RIGHT)
		var goal: Array = game.quest.goal()
		var big: bool = game.crab.fighting() or game.stoker.fighting() or game.master.on or game.giant != null or game.in_fight() and game.guardian.fighting()      # their name stands where the goal would
		if not big: say(Vector2(size.x - 34, 48), goal[0], 22, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
		if not big and goal[1] != hero.position: say(Vector2(size.x - 34, 76), "%d m" % roundi(hero.position.distance_to(goal[1])), 22, Color("ffd45a"), HORIZONTAL_ALIGNMENT_RIGHT)
		say(Vector2(size.x - 34, 104), "I  bag   M  map", 18, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
		var points: int = game.tree.spare()
		if not game.tree.before_seed(): say(Vector2(size.x - 34, 130), "H  Tree" if points <= 0 else "H  Tree: %d to spend" % points, 18, CREAM if points <= 0 else Color("ffd45a"), HORIZONTAL_ALIGNMENT_RIGHT)
		var small: Array = game.side.lines() if not game.abroad else game.vows.lines()
		for i in small.size(): say(Vector2(size.x - 34, 176 + i * 26), small[i], 17, Color("cfe6b0"), HORIZONTAL_ALIGNMENT_RIGHT)
		if game.bout:
			say(Vector2(size.x * 0.5, 42), game.bout.about.name, 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			var many: int = game.bout.team.size()
			for i in many:
				var p := Vector2(size.x * 0.5 + (i - (many - 1) * 0.5) * 30, 64)
				draw_circle(p, 11, INK)
				draw_circle(p, 8, Color("ffd45a") if i > game.bout.out or game.bout.team[i].alive() else Color("5a4552"))
		if game.duel == "on":
			say(Vector2(size.x * 0.5, 42), "Rook", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			bar(Rect2(size.x * 0.5 - 220, 54, 440, 16), game.rival.hp / game.rival.kind.hp, Color("a05ac0"))
		var use: String = game.usable()
		if game.giant: game.giant.bars(self)
		if game.crab.fighting() or game.crab.state == "faint" and not game.crab.out:
			say(Vector2(size.x * 0.5, 42), "Pharnacle, the lighthouse in chains", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			bar(Rect2(size.x * 0.5 - 260, 54, 520, 16), game.crab.hp / game.crab.kind.hp, Color("e8543c"))
		if game.stoker.fighting() or game.stoker.state == "faint" and not game.stoker.out and game.stoker.visible:
			say(Vector2(size.x * 0.5, 42), "Mapinguard, the last stoker", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			bar(Rect2(size.x * 0.5 - 260, 54, 520, 16), game.stoker.hp / game.stoker.kind.hp, Color("ff9a3a") if game.stoker.open() else Color("e8543c"))
		if game.master.on:
			say(Vector2(size.x * 0.5, 42), "The Stationmaster", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			bar(Rect2(size.x * 0.5 - 260, 54, 520, 16), game.master.hp / game.master.kind.hp, Color("ffd45a") if game.master.move == "rewind" and game.master.state == "wind" else Color("e8543c"))
		if game.in_fight() and game.guardian.fighting():
			say(Vector2(size.x * 0.5, 42), "Basinback, the troubled guardian", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
			bar(Rect2(size.x * 0.5 - 260, 54, 520, 16), game.guardian.hp / game.guardian.kind.hp, Color("e8543c"))
		var prize = hero.in_reach()
		if prize: use = "Catch %s: %d%%" % [prize.kind.name, roundi(prize.chance() * 100.0)]
		if use != "":
			use = Words.t(use)
			var w := font.get_string_size(use, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
			var r := Rect2(size.x * 0.5 - w * 0.5 - 40, size.y - 150, w + 72, 42)
			draw_rect(r.grow(3), CREAM)
			draw_rect(r, Color("3a2834"))
			say(r.position + Vector2(14, 30), "F", 24, Color("ffd45a"))
			say(r.position + Vector2(44, 30), use, 24)
		if game.toast.get("time", 0.0) > 0.0: _strip(game.toast.text)
		if game.speech.get("time", 0.0) > 0.0: _speech()
		if game.quest.stoking > 0.0: bar(Rect2(size.x * 0.5 - 130, size.y - 96, 260, 14), game.quest.stoking, Color("ff9a3a"))
		if game.guardian.filling > 0.0: bar(Rect2(size.x * 0.5 - 130, size.y - 96, 260, 14), game.guardian.filling, Color("5fd0ea"))
		if hero.crouched and not (game.crab.alive() and game.crab._there(hero.position)): say(Vector2(size.x * 0.5, size.y - 44), "Hidden in the grass" if hero.hidden else "Sneaking", 22, Color("a8e07a") if hero.hidden else CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		elif game.tip != "": say(Vector2(size.x * 0.5, size.y - 44), game.tip, 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		if game.sure: _sure()
	elif game.sure: _sure()
	elif not game.started:
		_card("Falloutmon", ["Your village lives in a well that runs dry. Talk to your father, down by the water.", "Fight, catch or avoid what you meet. Side paths hide chests.", "",
		"WASD  move          Mouse  look          Shift  dash, hold to sprint", "Left click  swing (x3)          Hold right click  heavy swing", "Space  dodge roll          Q  drink a flask", "C or Ctrl  sneak: tall grass hides you", "E  your monster's special, and a joint attack on a broken guard          Tab  lock on", "F  talk and use, and throw your line at a beaten monster", "Z  aura mode, once it is full          B  finishing blow, all your aura", "1 to 5  switch monster          G  eat          I  bag          H  the Tree of skills", "", "Gamepad works too.   M  map   O  settings   Esc  pause"], "Click or press Enter to start" if game.saved.is_empty() else "Click or press Enter to go on with your game")
		if not game.saved.is_empty(): anew = _button(size * 0.5 + Vector2(0, 312), "N: new game", 260)
		tools = _button(Vector2(size.x - 130, 44), "O: settings", 200)
		trial = _button(size * 0.5 + Vector2(-495, 374), "B: fight Ladeira (test)", 310)
		trial_two = _button(size * 0.5 + Vector2(-165, 374), "G: fight Vão (test)", 310)
		nine = _button(size * 0.5 + Vector2(165, 374), "V: monsters of Act 2 (test)", 310)
		town = _button(size * 0.5 + Vector2(495, 374), "M: the city of Mercy (test)", 310)
		journey = _button(size * 0.5 + Vector2(-495, 312), "C: the cities (test)", 310)
		eight = _button(size * 0.5 + Vector2(495, 312), "T: trainers of Act 2 (test)", 310)
	elif game.giant: game.giant.card(self)
	elif not game.falling:
		var s: Dictionary = game.stats
		var time := "%d:%02d" % [int(s.time) / 60, int(s.time) % 60]
		if game.finished: _card("Eleven past six", ["The Stationmaster is beaten, and the clocks go on.", {"calmed": "The spring runs, and Basinback hums beside it.", "caught": "The spring runs, and Basinback walks with you.", "beaten": "The spring runs, but its guardian is gone."}.get(game.quest.ending, ""),
			{"freed": "Pharnacle stays, and holds back the sea because it wants to.", "beaten": "Pharnacle is gone, and the sea remembers."}.get(game.quest.sea_ending, ""), {"kindled": "The old engine breathes, and Mapinguard sleeps beside it.", "beaten": "Mapinguard's fire is out, and the mountain is cold."}.get(game.quest.rail_ending, ""), "","Time  " + time, "Monsters knocked out  %d      Caught  %d" % [s.beaten, s.caught], "Sneak attacks  %d      Perfect dodges  %d" % [s.sneaks, s.dodges]], "Enter: keep exploring      R: start over")
		else: _card("You were knocked out", ["Time  " + time, "Monsters knocked out  %d" % s.beaten, "", "Every attack is drawn on the ground first: roll through it.", "Or crouch in the tall grass and go round."], "Press R to wake up at the camp. You keep everything you found.")
		anew = _button(size * 0.5 + Vector2(0, 212), "N: new game", 260)

## How much aura you have, above your monsters.
func _aura() -> void:
	var a = game.aura
	var r := Rect2(34, size.y - 216, 300, 14)
	if a.ready(): say(r.position + Vector2(0, -36), "Z  aura mode     B  finishing blow", 18, a.GOLD.lerp(CREAM, 0.5 + 0.5 * sin(game.clock * 7.0)))
	var tint: Color = Color.from_hsv(fmod(game.clock * 0.6, 1.0), 0.55, 1.0) if a.on else a.VIOLET.lerp(a.GOLD, a.part())
	bar(r, a.part(), tint)
	say(r.position + Vector2(0, -9), "%d AURA" % roundi(a.amount), 20, tint.lerp(CREAM, 0.3))
	say(r.position + Vector2(300, -9), a.rank(), 18, a.GOLD if a.on else CREAM, HORIZONTAL_ALIGNMENT_RIGHT)

## Aura won and lost, shouted across the screen: it pops up large, settles, and fades.
func _shouts() -> void:
	var k := 0
	for p in game.aura.pops:
		var pop: float = 1.0 + 0.7 * maxf(1.0 - p.age / 0.14, 0.0)
		var left: float = clampf(((1.6 if p.big else 1.1) - p.age) * 3.0, 0.0, 1.0)
		var at := Vector2(size.x * 0.5, size.y * 0.27) if p.big else Vector2(size.x * 0.72, size.y * 0.40 - k * 62.0)
		var text := Words.t(p.text)
		draw_set_transform(at + Vector2(0, -30.0 * p.age), -0.03 if p.big else -0.10, Vector2.ONE * pop)
		var tall := 84 if p.big else 46
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
		draw_string_outline(font, Vector2(-w * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, 20, Color(INK, left))
		draw_string(font, Vector2(-w * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, Color(p.tint, left))
		if not p.big: k += 1
	draw_set_transform(Vector2.ZERO)

## Aura mode: rays of speed from the edges of the screen. They change twelve times a second, like drawn ones.
func _glory() -> void:
	var beat := int(game.clock * 12.0)
	var c := size * 0.5
	for i in 44:
		var a := (i + 0.8 * fposmod(sin(i * 12.99 + beat * 78.2) * 437.5, 1.0)) * TAU / 44.0
		var way := Vector2.from_angle(a)
		var near := 0.66 + 0.34 * fposmod(sin(i * 39.3 + beat * 11.1) * 951.1, 1.0)
		var side := way.orthogonal() * (12.0 + 18.0 * fposmod(sin(i * 7.7 + beat) * 215.3, 1.0))
		draw_colored_polygon([c + way * c * near, c + way * c * 1.6 + side, c + way * c * 1.6 - side], Color(game.aura.GOLD if i % 2 else game.aura.VIOLET, 0.6))

## The screen goes dark in a tunnel.
func _dark() -> void: if game.dark > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.04, 0.07, minf(game.dark * 1.1, 1.0)))

func _sure() -> void:
	_card("Start a new game?", ["You begin again at the first camp, with only Atrilebre.", "Your monsters, gear and progress will be gone.", "", ""], "")
	yes = _button(size * 0.5 + Vector2(-140, 90), "Y: start over", 240)
	no = _button(size * 0.5 + Vector2(140, 90), "N: keep playing", 240)

## A button on a card, with the key that does the same. Returns where it is, for the mouse.
func _button(middle: Vector2, text: String, wide: float) -> Rect2:
	var r := Rect2(middle - Vector2(wide * 0.5, 22), Vector2(wide, 44))
	var on := r.has_point(get_local_mouse_position())
	text = Words.t(text)
	var tall := 22
	while tall > 14 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x > wide - 14.0: tall -= 1
	draw_rect(r.grow(3), Color("ffd45a") if on else CREAM)
	draw_rect(r, Color("6a4a5c") if on else Color("443039"))
	say(middle + Vector2(0, 8), text, tall, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	return r

## A small picture of something you carry.
func thing(r: Rect2, id: String) -> void:
	var t: Color = Dex.ITEMS[id].tint
	var c := r.get_center()
	var u := r.size.x / 26.0
	var line := func(a: Vector2, b: Vector2, col: Color, w: float) -> void: draw_line(c + a * u, c + b * u, col, w * u)
	var dot := func(a: Vector2, w: float, col: Color) -> void: draw_circle(c + a * u, w * u, col)
	draw_rect(r.grow(2), INK)
	draw_rect(r, Color("4d3a48"))
	match id:
		"skewer":
			line.call(Vector2(-9, 9), Vector2(9, -9), Color("d8b27a"), 2.0)
			for k in 3: dot.call(Vector2(-4 + k * 4.5, 4 - k * 4.5), 4.0, t if k % 2 == 0 else Color("8fae4a"))
		"broth", "tea":
			dot.call(Vector2(0, 1), 9.0, Color("c8553a") if id == "broth" else Color("4f8391"))
			draw_rect(Rect2(c + Vector2(-10, -9) * u, Vector2(20, 9) * u), Color("4d3a48"))
			line.call(Vector2(-9, 0), Vector2(9, 0), t, 3.5)
			for x in [-3, 3]: line.call(Vector2(x, -4), Vector2(x + 1.5, -9), CREAM, 1.5)
		"sugar", "candy":
			for k in ([Vector2(-4, 4), Vector2(5, 3), Vector2(0, -5)] if id == "sugar" else [Vector2.ZERO]): draw_rect(Rect2(c + (k - Vector2(4, 4)) * u, Vector2(8, 8) * u), t)
			if id == "candy":
				line.call(Vector2(-10, -4), Vector2(-4, 0), t, 3.0)
				line.call(Vector2(10, 4), Vector2(4, 0), t, 3.0)
		"shell":
			for k in 5: line.call(Vector2(0, 8), Vector2(sin((k - 2) * 0.5) * 14, 8 - cos((k - 2) * 0.5) * 15), t, 4.5)
		"moss":
			draw_rect(Rect2(c + Vector2(-7, -3) * u, Vector2(14, 11) * u), t)
			draw_rect(Rect2(c + Vector2(-8, -8) * u, Vector2(16, 5) * u), CREAM)
		_:
			dot.call(Vector2(0, 1), 9.0, t)
			dot.call(Vector2(-3, -3), 3.0, t.lerp(Color.WHITE, 0.6))

func _strip(text: String) -> void:
	text = Words.t(text)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var r := Rect2(size.x * 0.5 - w * 0.5 - 24, 98, w + 48, 46)
	draw_rect(r.grow(3), Color("ffd45a"))
	draw_rect(r, Color("3a2834"))
	say(r.position + Vector2(24, 32), text, 24, Color("ffe9a8"))

## lower: so far below its usual place, during a scene.
func _speech(lower := 0.0) -> void:
	var lines: PackedStringArray = [""]
	for word in Words.t(game.speech.text).split(" "):
		if font.get_string_size(lines[-1] + word, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x > 640: lines.append("")
		lines[-1] += word + " "
	var r := Rect2(size.x * 0.5 - 350, size.y - 236 + lower - lines.size() * 30, 700, 30 + lines.size() * 30)
	draw_rect(r.grow(4), INK)
	draw_rect(r, CREAM)
	var tag := Rect2(r.position + Vector2(18, -24), Vector2(maxf(104.0, font.get_string_size(Words.t(game.speech.who), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 24.0), 34))
	draw_rect(tag.grow(3), INK)
	draw_rect(tag, Color("7a3b63"))
	say(tag.position + Vector2(tag.size.x * 0.5, 25), game.speech.who, 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	for i in lines.size(): draw_string(font, r.position + Vector2(28, 40 + i * 30), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 23, INK)

func _monsters() -> void:
	var cam: Camera3D = game.cam
	var calls := []            # who has something new for you
	if not game.bout:
		for t in game.trainers: if not t.beaten: calls.append(t.position)
		for who in game.world.village.people: if game.side.news(who) != "": calls.append(game.world.village.people[who].position)
		if game.side.news("rook") != "": calls.append(game.rival.position)
	for p in calls:
		var over: Vector3 = p + Vector3(0, 2.25, 0)
		if cam.is_position_behind(over) or p.distance_to(game.hero.position) > 26.0: continue
		say(cam.unproject_position(over) + Vector2(0, sin(game.clock * 3.0) * 4.0), "!", 38, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
	for w in game.wilds:
		if w.state == "down" and not w.out:      # how much longer you can throw your line
			var over: Vector3 = w.position + Vector3(0, w.height() * 0.8, 0)
			if cam.is_position_behind(over) or w.position.distance_to(game.hero.position) > 16.0: continue
			var c := cam.unproject_position(over)
			var left: float = w.trial / w.PULL if w.trial > 0.0 else 1.0 - w.timer / w.DOWN
			draw_circle(c, 27, INK)
			draw_arc(c, 21, -PI / 2, -PI / 2 + TAU * left, 40, Color("fff1d2") if w.trial > 0.0 else Color("ffd45a"), 7)
			say(c + Vector2(0, 6), "%d%%" % roundi(w.chance() * 100.0), 16, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		if not w.alive() or w.get("tricked"): continue
		var top: Vector3 = w.position + Vector3(0, w.height(), 0)
		if cam.is_position_behind(top) or w.position.distance_to(game.hero.position) > 24.0: continue
		if absf(w.position.y - game.hero.position.y) > 4.5 and w.position.y - game.world.height(Vector2(w.position.x, w.position.z)) > 2.8: continue      # on another floor
		var p := cam.unproject_position(top)
		if w.fighting():
			if w in [game.rival, game.guardian, game.crab, game.stoker, game.master] or w.get("part") in ["head", "core"] or w.get("boss") or w.get("heart") != null: pass
			else: bar(Rect2(p + Vector2(-46, -8), Vector2(92, 8)), w.hp / w.kind.hp, Color("e8543c") if game.after_you(w) else Color("8fd05a") if game.raid.spares(w) else CREAM)
			if w.get("broken"):
				bar(Rect2(p + Vector2(-46, 5), Vector2(92, 5)), 1.0 - w.timer / w.cooldown, Color("ffe27a") if fmod(game.clock, 0.2) < 0.1 else Color.WHITE)
				var keys: String = ("E" if not w.paired and game.partner.alive() else "") + ("  " if not w.paired and game.partner.alive() and game.aura.ready() else "") + ("B" if game.aura.ready() else "")
				if keys: say(p + Vector2(0, -20), Words.keep(keys), 34, Color("ffe27a"), HORIZONTAL_ALIGNMENT_CENTER)
			elif w.has_method("guarded") and w.guarded() and w.strain > 0.0: bar(Rect2(p + Vector2(-46, 5), Vector2(92, 5)), w.strain / w.guard_size(), Color("9fd4ff"))
			if not w in [game.rival, game.master] and w.get("heart") == null and w.lv > 0: say(p + Vector2(-52, 1), "Lv %d" % w.lv, 15, Color("ffb08a") if w.angry else CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
			if w.state == "chase" and w.timer < 0.9 and w.lost == 0.0 and w.hp == w.kind.hp and game.after_you(w): say(p + Vector2(0, -18), "!", 44, Color("ff5a3a"), HORIZONTAL_ALIGNMENT_CENTER)
		elif w.notice > 0.05:
			draw_circle(p, 17, INK)
			draw_arc(p, 11, -PI / 2, -PI / 2 + TAU * w.notice, 28, Color("ffd45a"), 7)
			say(p + Vector2(0, -20), "?", 28, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
		elif w.napping(): say(p + Vector2(sin(game.clock * 2.0) * 5.0, 0), "z z z", 20, Color("d5e4f2"), HORIZONTAL_ALIGNMENT_CENTER)
		if game.locked == w:
			var m: Vector2 = cam.unproject_position(w.position + Vector3(0, w.middle(), 0))
			for i in 4:
				var a: float = i * PI / 2 + game.clock
				draw_line(m + Vector2.from_angle(a) * 30, m + Vector2.from_angle(a) * 42, INK, 8)
				draw_line(m + Vector2.from_angle(a) * 31, m + Vector2.from_angle(a) * 41, Color("ffd45a"), 4)

func _card(title: String, lines: Array, last: String) -> void:
	var tall := 150.0 + lines.size() * 30.0
	var wide := 780.0
	for l in lines: wide = maxf(wide, font.get_string_size(Words.t(l), HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 60.0)
	var r := Rect2(size * 0.5 - Vector2(wide, tall) * 0.5, Vector2(wide, tall))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.07, 0.12, 0.35))
	draw_rect(r.grow(5), CREAM)
	draw_rect(r, Color("3a2834"))
	say(r.position + Vector2(wide * 0.5, 56), title, 36, Color("ffd45a"), HORIZONTAL_ALIGNMENT_CENTER)
	for i in lines.size(): say(r.position + Vector2(wide * 0.5, 100 + i * 30), lines[i], 19, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	say(Vector2(r.get_center().x, r.end.y - 22), last, 22, Color("ff9a4a"), HORIZONTAL_ALIGNMENT_CENTER)
