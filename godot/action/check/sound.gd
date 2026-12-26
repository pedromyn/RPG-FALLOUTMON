extends SceneTree
## Tries which music plays where, that a fight changes it and that it comes back, and that every monster has its voices. From the repository root:
##   godot --headless --path godot --script action/check/sound.gd

const DT := 1.0 / 30.0
var bad := 0
var g

func _init() -> void:
	g = load("res://action/action.tscn").instantiate()
	g.file = "user://check_sound.json"
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.music.set_process(false)
	_hear(2.0)
	_is("the title", "title")
	g.begin(true)
	_hear(3.0)
	_is("the ruins", "ruins")
	_say("only one plays", g.music.decks.filter(func(p): return p.playing).size() == 1 and g.music.decks[g.music.on].volume_db > -13.0)
	g.hero.position = g.world.Capital.START
	g.step(DT)
	_hear(1.0)
	_is("the soldiers' city", "capital")
	for k in ["salvador", "root_road", "istanbul"]:
		g.set_out(k)
		for w in g.wilds: w.set_process(false)
		_hear(1.0)
		_is(k, k if k != "root_road" else "road")
	var w = g.wilds.filter(func(o): return g.giant.places.values().any(func(p): return p[0] == o))[0]
	w.wake()
	_hear(0.4)
	_is("not at the first look", "istanbul")
	_hear(1.0)
	_is("a fight", "battle")
	w.reset()
	_hear(3.0)
	_is("it goes on for a moment", "battle")
	_hear(4.0)
	_is("and then the place again", "istanbul")
	g.try_giant("vao", "istanbul")
	_hear(1.0)
	_is("a giant", "giant")
	g.over = true
	var none := []
	for s in g.Wild.KINDS:
		if g.Wild.KINDS[s].type == "": continue
		for what in ["call", "hurt", "down"]: if not ResourceLoader.exists("res://assets/audio/voice/%s_%s.wav" % [s.trim_suffix("_ruined"), what]): none.append(s + " " + what)
	_say("every monster has its voices", none.is_empty(), none)
	for f in ["title", "ruins", "village", "sea", "railway", "capital", "road", "battle", "giant", "mercy", "home", "greens", "home_night"] + g.Giants.journey.Places.ALL.keys().filter(func(k): return not k.ends_with("_road")): _say("music for " + f, ResourceLoader.exists(g.music.piece(f)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.file))
	print("%d failed" % bad)
	quit(bad)

func _hear(sec: float) -> void: for i in int(sec / DT): g.music._process(DT)
func _is(what: String, want: String) -> void: _say(what, g.music.now == want, g.music.now)
func _say(what: String, good: bool, more = "") -> void:
	if not good: bad += 1
	print("%s  %s  %s" % ["ok  " if good else "FAIL", what, "" if good else more])
