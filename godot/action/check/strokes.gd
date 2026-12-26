extends SceneTree
## Takes pictures of a fight step by step: the crescent, the pause, two blades that meet, and the last blow in ink. Needs a screen. From the repository root:
##   godot --path godot --script action/check/strokes.gd -- out=C:/pictures/fight
## light=1 shows the light mode, only=cut,clash,last a part.

var g
var out := "fight"

func _init() -> void:
	var options := {}
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	out = options.get("out", out)
	root.size = Vector2i(1280, 720)
	seed(4)
	g = load("res://action/action.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.started = true
	g.bot = func(_g): return g._idle()
	g.trim.set_light(options.has("light"))
	for w in g.wilds: if w != g.rival: w.out = true
	g.duel = "on"
	g.rival.begin()
	g.rival.pet.out = true
	var parts: Array = options.get("only", "cut,clash,last").split(",")
	if "cut" in parts:
		_stand()
		_press("attack")
		for i in 26:
			g.step(1.0 / 60.0)
			if i in [4, 7, 8, 9, 10, 12, 15]: await _shot("cut-%02d" % i)
	if "clash" in parts:
		_stand()
		g.rival.facing = g.hero.facing + PI
		g.rival._ready_swing()
		for i in 60:
			if i == 14: _press("attack")
			g.step(1.0 / 60.0)
			if g.still > 0.0 and g.rival.state == "stunned":
				for k in 3: g.step(1.0 / 60.0)
				await _shot("clash")
				break
	if "last" in parts:
		_stand()
		g.rival.hp = 1.0
		_press("attack")
		for i in 90:
			g.step(1.0 / 60.0)
			if g.strokes.age >= 0.0:
				for k in [1, 4, 8, 22, 41]:
					while g.strokes.age >= 0.0 and g.strokes.age < k / 60.0: g.step(1.0 / 60.0)
					await _shot("last-%02d" % k)
				break
	quit()

func _press(what: String) -> void:
	var pressed := {what: true}
	g.bot = func(_g):
		var i: Dictionary = g._idle().merged(pressed, true)
		pressed.clear()
		return i

func _stand() -> void:
	g.hero.position = g.world.settle(Vector3(0.2, 0, -53.6), 0.3)[0]
	g.rival.position = g.world.settle(Vector3(0.8, 0, -55.5), 0.3)[0]
	g.partner.position = Vector3(-3.0, 0, -54.0)
	g.hero.facing = atan2(0.6, -1.9)
	g.rival.facing = g.hero.facing + PI
	g.hero._enter("move")
	g.rival._enter("tired")
	g.rival.cooldown = 9.0
	g.rival.nimble = 9.0
	g.yaw = 0.75
	g.pitch = 0.05
	g.wide = 1.0
	for i in 8: g.step(1.0 / 60.0)
	for i in 4: g._follow(0.4)

func _shot(n: String) -> void:
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [out, n])
	print(n)
