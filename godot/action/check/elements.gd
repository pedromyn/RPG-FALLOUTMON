extends SceneTree
## Pictures of flying fire and water, lightning, sparks, thorns and the poses of four monsters. Needs a screen:
##   godot --path godot --script action/check/elements.gd -- out=C:/pictures/elements
## light=1 shows the light mode. Without a screen it only tries that every effect runs and that the sparks go out again.

const Shot := preload("res://action/shot.gd")
const Monster := preload("res://showcase/monster.gd")
var g
var out := ""

func _init() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	out = o.get("out", "")
	root.size = Vector2i(1280, 720)
	seed(4)
	g = load("res://action/action.tscn").instantiate()
	g.file = ""
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.started = true
	g.bot = func(_g): return g._idle()
	g.trim.set_light(o.has("light"))
	g.rival.visible = false
	g.wilds.erase(g.rival)
	for w in g.wilds: w.out = true
	g.duel = ""
	g.hero.position = g.world.settle(Vector3(0.2, 0, -53.6), 0.3)[0]
	g.partner.position = Vector3(-3.0, 0, -54.0)
	g.hero.facing = atan2(0.6, -1.9)
	g.yaw = 0.75
	g.pitch = 0.05
	for i in 8: g.step(1.0 / 60.0)
	var ahead: Vector3 = -g.cam.global_transform.basis.z
	ahead.y = 0
	ahead = ahead.normalized()
	var side := ahead.cross(Vector3.UP)
	var at: Vector3 = g.hero.position + ahead * 1.6 + side * 1.7
	for k in [["fire", "Ember", Color("ff7a24"), -1.0], ["water", "Tide", Color("5fd0ea"), 0.0], ["blue-fire", "Ember", Color("4fb0ff"), 1.0]]:
		var s := Shot.new()
		s.game = g
		s.type = k[1]
		s.tint = k[2]
		s.size = 0.24
		s.damage = 0.0
		s.velocity = side * 3.0
		s.position = at + side * -1.6 + ahead * k[3] + Vector3(0, 1.2 - 0.3 * k[3], 0)
		g.shots.append(s)
		g.add_child(s)
	for i in 24: g.step(1.0 / 60.0)
	await _shot("1-shots")
	for s in g.shots.duplicate(): s.life = 0.0
	g.step(1.0 / 60.0)
	for i in 7: g.step(1.0 / 60.0)
	await _shot("2-shots-land")
	for i in 60: g.step(1.0 / 60.0)
	g.fx.bolt(at)
	g.fx.thorns(at + side * 2.0, 1.2)
	g.fx.warn(at - side * 2.0, 1.3, 1.0)
	for i in 5: g.step(1.0 / 60.0)
	await _shot("3-lightning-thorns-mark")
	for i in 80: g.step(1.0 / 60.0)
	var row := []
	for k in 4:
		var m := Monster.new()
		m.species = ["sodger", "filamoth", "cobblekit", "lamperon"][k]
		m.position = at + side * (k - 1.5) * 1.5 + ahead
		m.rotation.y = atan2(-ahead.x, -ahead.z)
		g.add_child(m)
		row.append(m)
	for step in [["4-ready", 1.0, 0.0], ["5-strike", 0.0, 0.9]]:
		for i in 14:
			g.step(1.0 / 60.0)
			for k in 4:
				if "move" in row[k]: row[k].move = ["slam", "bolts", "pounce", "peck"][k]
				row[k].wind = step[1]
				row[k].strike = step[2]
				row[k].animate(1.0 / 60.0)
		await _shot(step[0])
	for i in 90: g.step(1.0 / 60.0)
	var left: int = g.fx.motes.size() if "motes" in g.fx else 0
	print("sparks left: %d" % left)
	quit(1 if left > 0 else 0)

func _shot(name: String) -> void:
	if out == "" or DisplayServer.get_name() == "headless": return
	for i in 3: await process_frame
	root.get_texture().get_image().save_png("%s-%s.png" % [out, name])
