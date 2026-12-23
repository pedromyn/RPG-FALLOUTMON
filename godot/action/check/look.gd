extends SceneTree
## Takes the same pictures of the game each time, to compare its look before and after a change. Needs a screen. From the repository root:
##   godot --path godot --script action/check/look.gd -- out=C:/pictures/before
## Leave out places with only=meadow,village. Set light=1 for the light mode.

const SPOTS := {                     # where the hero stands, where the camera turns, its tilt
	"meadow": [Vector3(0.6, 0, 12.0), 0.35, 0.16], "plaza": [Vector3(-2.0, 0, -36.0), 0.2, 0.12], "village": [Vector3(0.6, 0, -76.0), 0.0, 0.14],
	"sea": [Vector3(0, 0, -300.0), 0.0, 0.14], "fight": [Vector3(3.0, 0, 9.5), -0.9, 0.2]}

func _init() -> void:
	var options := {}
	for a in OS.get_cmdline_user_args(): options[a.get_slice("=", 0)] = a.get_slice("=", 1)
	root.size = Vector2i(1280, 720)
	root.msaa_3d = Viewport.MSAA_4X
	var looks = load("res://showcase/looks.gd")
	if options.has("light") and "light" in looks: looks.light = true
	var game = load("res://action/action.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.bot = func(g): return g._idle()
	game.started = true
	game.hud.visible = false
	seed(4)
	for n in SPOTS:
		if options.has("only") and not n in options.only.split(","): continue
		var s: Array = SPOTS[n]
		game.hero.position = game.world.settle(s[0], 0.4)[0]
		game.partner.position = game.world.settle(game.hero.position + Basis(Vector3.UP, s[1]) * Vector3(-1.3, 0, -0.5), 0.4)[0]
		game.hero.facing = s[1] + (PI if n != "fight" else 0.6)
		game.partner.facing = game.hero.facing
		game.yaw = s[1]
		game.pitch = s[2]
		game.world.walker(game.hero.position)
		for i in 3: game._follow(0.4)
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [options.get("out", "look"), n])
		print(n, " triangles ", root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " + shadows ", root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME),
			", draws ", root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	quit()
