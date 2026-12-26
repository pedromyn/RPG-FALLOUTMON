extends SceneTree
## Takes pictures of a fight step by step: the crescent, the pause, two blades that meet, and the blows of monsters. Needs a screen. From the repository root:
##   godot --path godot --script action/check/strokes.gd -- out=C:/pictures/fight
## light=1 shows the light mode, who=sodger one monster, only=cut,clash,beasts a part. It also tries whether a monster's blow hits before it and not behind it, and ends with the number of failed checks.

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
	var parts: Array = options.get("only", "cut,clash,beasts").split(",")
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
	if "beasts" in parts:
		g.wilds.erase(g.rival)      # Rook looks on from far away
		g.duel = ""
		g.rival.visible = false
		for b in [["sodger", 1.6, "slam"], ["bellopus", 2.0, "sweep"], ["delfang", 4.0, "leap"], ["leossada", 3.2, "pounce"], ["boilpup", 5.0, "charge"], ["umisento", 2.0, "tub"], ["ratola", 2.0, "mitt"]]:
			if options.get("who", b[0]) != b[0]: continue
			await _beast(b[0], b[1], b[2])
	quit(bad)

const Wild := preload("res://action/wild.gd")
var bad := 0

func _beast(who: String, far: float, move: String) -> void:
	for behind in [false, true]:
		_stand()
		var w := Wild.new()
		w.game = g
		w.species = who
		w.position = g.world.settle(g.hero.position + Vector3(0.3, 0, -1).normalized() * far, 0.3)[0]
		w.route = [w.position]
		g.wilds.append(w)
		g.add_child(w)
		w.wake()
		g.hero.hp = 100.0
		g.hero.safe = 0.0
		g.strokes.rest = 0.0
		w.facing = atan2(g.hero.position.x - w.position.x, g.hero.position.z - w.position.z)
		g.step(1.0 / 60.0)
		w._wind_up(far)
		var tries := 0
		while w.move != move and tries < 40:
			w._clear_marks()
			w._wind_up(far)
			tries += 1
		var seen := 0
		var pictures := 0
		for i in 170:
			if behind and w.state == "act" and seen == 1:      # you stepped behind it in time
				g.hero.position = w.position - w.forward() * 1.0
			g.step(1.0 / 60.0)
			if w.state == "wind" and not behind and w.timer > 0.45 and w.timer < 0.47: await _shot(who + "-wind")
			if w.state == "act": seen += 1
			if not behind and (seen in [3, 6, 9] and g.still <= 0.0 or g.strokes.age >= 0.0 and pictures < 9) :
				pictures += 1
				await _shot("%s-%02d-%02d" % [who, seen, pictures])
			if w.state in ["tired", "stunned", "chase"] and seen > 0 and g.claws.live.is_empty(): break
		if move in ["slam", "sweep"]: _is("%s: %s %s" % [who, move, "leaves out who stands behind" if behind else "hits who stands before it"], (g.hero.hp == 100.0) == behind)
		elif not behind: _is("%s: %s hits who stands still" % [who, move], g.hero.hp < 100.0)
		g.wilds.erase(w)
		w.queue_free()
		for i in 40: g.step(1.0 / 60.0)

func _is(what: String, good: bool) -> void:
	if not good: bad += 1
	print("%s  %s" % ["ok  " if good else "FAIL", what])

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
	if g.rival.visible: g.rival._enter("tired")
	g.rival.cooldown = 9.0
	g.rival.nimble = 9.0
	g.yaw = 0.75
	g.pitch = 0.05
	g.wide = 1.0
	for i in 8: g.step(1.0 / 60.0)
	for i in 4: g._follow(0.4)

func _shot(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [out, n])
	print(n)
