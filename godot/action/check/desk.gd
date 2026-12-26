extends SceneTree
## Opens the title, the pause, the settings and the map as a player would, with keys and clicks, and checks what they do. With a screen it also takes pictures. From the repository root:
##   godot --headless --path godot --script action/check/desk.gd
##   godot --path godot --script action/check/desk.gd -- out=C:/pictures/desk
## part=screens, part=maps or part=journey runs a part of it; places=salvador,castle chooses for the last one.

const Options := preload("res://action/options.gd")
var game
var out := ""
var bad := 0

func _init() -> void:
	var options := {"part": "screens,maps,journey", "places": "salvador,castle"}
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	out = options.get("out", "")
	Options.writes = false
	root.size = Vector2i(1600, 900)
	game = load("res://action/action.tscn").instantiate()
	game.file = ""
	root.add_child(game)
	await process_frame
	game.set_process(false)
	for k in Options.FIRST: Options.put(k, Options.FIRST[k])
	for p in options.part.split(","): await call("_" + p, options)
	print(bad, " failed")
	quit(mini(bad, 1))

func _is(what: String, ok: bool) -> void:
	if ok: return
	bad += 1
	print("FAILED: ", what)

func _key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	game._unhandled_input(e)

func _click(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.pressed = down
		game._unhandled_input(e)

func _shot(n: String) -> void:
	game.hud.queue_redraw()
	game.bag.queue_redraw()
	game.desk.queue_redraw()
	for i in 2: await process_frame      # the first one builds what is new
	if out == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("%s-%s.jpg" % [out, n], 0.85)

func _run(n: int) -> void: for i in n: game.step(1 / 60.0)

func _screens(_o: Dictionary) -> void:
	var desk = game.desk
	var t := func(s: String) -> String: return desk.Words.t(s)
	_is("Portuguese comes first", t.call("The ruins") == "As ruínas")
	_is("a name inside a line", t.call("Go on to The root over the sea") == "Seguir para: A raiz sobre o mar")
	_is("numbers and parts", t.call("Quiet nights: Reeleons chased off 1 of 3") == "Noites tranquilas: Reeleons espantados 1 de 3")
	_is("gear", t.call("Scrap blade! Slow and heavy. Goes through armour. Press I to change gear.") == "Lâmina de sucata! Lenta e pesada. Atravessa armaduras. Aperte I para trocar de equipamento.")
	_is("a list of food", t.call("Mint tea x2, Honey bun! Press I and look under Items.") == "Chá de hortelã x2, Pão de mel! Aperte I e olhe em Itens.")
	_is("unknown text stays", t.call("Something quite new") == "Something quite new")
	_run(2)
	await _shot("title")
	_key(KEY_O)
	_is("O opens the settings on the title", desk.page == "settings" and not game.started)
	await _shot("settings")
	desk.at = 5
	_key(KEY_RIGHT)
	_is("the arrows make the mouse faster", is_equal_approx(Options.now.mouse, 1.1))
	var line: Rect2 = desk._bar(1)
	_click(line.position + Vector2(line.size.x * 0.5, 5))
	_is("a click on the line sets the volume", is_equal_approx(Options.now.volume, 0.5) and AudioServer.get_bus_volume_db(0) < -5.0)
	_click(desk.spots[0].get_center())
	_is("a click changes the language", Options.now.language == "en" and t.call("The ruins") == "The ruins")
	await _shot("settings-en")
	desk.at = desk.ROWS.size() - 1
	_key(KEY_ENTER)
	_is("everything back", Options.now.language == "pt" and Options.now.volume == 1.0 and Options.now.mouse == 1.0)
	_key(KEY_ESCAPE)
	_is("Esc closes them, and the game has not begun", desk.page == "" and not game.started)
	game.begin(true)
	_run(30)
	await _shot("play")
	_key(KEY_ESCAPE)
	_is("Esc pauses", game.paused)
	await _shot("pause")
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	_is("the pause leads to the map", desk.page == "map")
	_key(KEY_M)
	_is("and back to the pause", desk.page == "" and game.paused)
	_key(KEY_ESCAPE)
	_is("Esc goes on", not game.paused)
	_key(KEY_M)
	_is("M opens the map while you play", desk.page == "map" and not game.paused)
	_key(KEY_ESCAPE)
	game.pack.add("tea")
	for i in ["harpoon", "maul"]: game.give(i)
	await _shot("give")
	_key(KEY_I)
	_is("the bag still opens", game.looking and desk.page == "")
	await _shot("bag")
	_key(KEY_I)
	_is("and closes", not game.looking)
	game.hero.position = game.rival.position + Vector3(0, 0, 2.4)
	game.use()
	_run(3)
	await _shot("talk")
	game.speech = {}

func _maps(_o: Dictionary) -> void:
	game.begin(true)
	for a in [["ruins", Vector3(0, 0, 4)], ["village", Vector3(0, 0, -84)], ["sea", Vector3(4, 0, -360)], ["railway", game.world.Railway.START], ["capital", game.world.Capital.START]]:
		game.hero.position = a[1]
		game.world.walker(a[1])
		_key(KEY_M)
		_is(a[0] + " has a map", game.desk.map.tex != null and game.desk.map.room.has_point(game.desk.map.at(a[1])))
		await _shot("map-" + a[0])
		if a[0] == "sea":
			game.desk.zoom = 1.4
			await _shot("map-far")
			_key(KEY_E)
			_is("E shows the whole way", game.desk.whole)
			await _shot("way")
		_key(KEY_M)

func _journey(o: Dictionary) -> void:
	game.bot = func(g): return g._idle()      # nothing is saved
	var J = game.Giants.journey
	var all: Array = J.Places.ALL.keys() if o.places == "all" else Array(o.places.split(","))
	for p in all:
		if p == "mercy": game.try_giant("mercy")
		else:
			J.key = p
			game.try_giant("journey")
		_run(2)
		var began := Time.get_ticks_msec()
		_key(KEY_M)
		print(p, " drawn in ", Time.get_ticks_msec() - began, " ms")
		var m = game.desk.map
		_is(p + " has a map", m.tex != null and m.room.has_point(m.at(game.hero.position)))
		_is(p + " shows where the way goes on", m.marks().any(func(k): return k[0] == "on" and m.room.grow(3).has_point(m.at(k[1]))))
		await _shot("map-" + p)
		_key(KEY_M)
	_key(KEY_M)
	_key(KEY_E)
	await _shot("way-journey")
	_key(KEY_M)
