extends "res://showcase/arms_act2_hands.gd"
## Draws the swords of Acts 3 and 4: each by itself, and in the hero's hand. It needs a screen:
##   godot --path godot --script showcase/arms_late_sheet.gd -- out=C:/pictures [only=palms]

const Late := preload("res://showcase/arms_late.gd")
const BACK := {"mend": "eccfc4", "verdict": "d3c6dc", "beast": "e8bd97", "palms": "a9cfd6", "twist": "cfe3d3", "night": "eccfa0", "crown": "c9cad8"}
## Which of the poses of the Act 2 weapons each is shown in.
const LIKE := {"mend": "ice", "verdict": "leaf", "beast": "leaf", "palms": "leaf", "twist": "leaf", "night": "leaf", "crown": "fire"}

func _init() -> void:
	var out := "."
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = a.substr(5)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("fff1d6")
	root.add_child(sun)
	var cam := Camera3D.new()
	root.add_child(cam)
	body = Person.new()
	root.add_child(body)
	await process_frame
	hero = body.hero
	root.size = Vector2i(1100, 1100)      # only now: the project sets its own size first
	var looks := Late.materials()
	for w in Late.ALL:
		if only and w != only: continue
		env.background_color = Color(BACK[w])
		body.visible = false                      # by itself, from the front and a little from the side
		sun.rotation_degrees = Vector3(-42, -38, 0)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 1.30
		cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0, 5))
		var stage := Node3D.new()
		root.add_child(stage)
		var n: Node3D = Arms.piece(w, [w], false, looks)
		var lean := Basis(Vector3.BACK, deg_to_rad(-42))
		n.transform = Transform3D(lean * Basis(Vector3.UP, deg_to_rad(18)) * Basis(Vector3.RIGHT, PI * 0.5), lean * Vector3(0, -0.40, 0))
		stage.add_child(n)
		await _shoot("%s/late_%s.png" % [out, w])
		stage.queue_free()
		body.visible = true
		sun.rotation_degrees = Vector3(-42, 40, 0)
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 28.0
		cam.look_at_from_position(Vector3(0, 1.75, 4.6), Vector3(0, 1.45, 0))
		var p: Dictionary = POSES[LIKE[w]]
		body.hold(false)
		body.rotation.y = deg_to_rad(p.turn)
		body.restart(p.move, 0.0, 1.0, p.at)
		body.animate(0.0)
		_arm("R", p.R[0], _turned(p.R[1], p.R[2]), p.R[3])
		var held := _in_hand("R", Arms.piece(w, [w], false, looks))
		await _shoot("%s/late_hand_%s.png" % [out, w])
		held.queue_free()
	quit()

func _shoot(file: String) -> void:
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(file)
