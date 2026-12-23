extends SceneTree
## Draws pictures of the Act 2 weapons. It needs a screen:
##   godot --path godot --script showcase/arms_act2_sheet.gd -- out=C:/pictures [only=fire]

const Looks := preload("res://showcase/looks.gd")
const Arms := preload("res://showcase/arms_act2.gd")
const PAPER := Color("e8decd")

func _init() -> void:
	var out := "."
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
		if a.begins_with("only="): only = a.substr(5)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1100, 1100)
	root.msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = PAPER
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -38, 0)
	sun.light_color = Color("fff1d6")
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3(0, 0, 5)
	root.add_child(cam)
	var looks := Arms.materials()
	for w in Arms.ALL:
		if only and w != only: continue
		var stage := Node3D.new()
		root.add_child(stage)
		cam.size = _lay(w, stage, looks)
		for k in 4: await process_frame
		root.get_texture().get_image().save_png("%s/sheet_%s.png" % [out, w])
		stage.queue_free()
	quit()

## Stands a piece up before the camera: `lean` tilts it, `turn` shows its side.
func _put(stage: Node3D, n: Node3D, at: Vector2, lean := 0.0, turn := 0.0, z := 0.0) -> Node3D:
	n.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(lean)) * Basis(Vector3.UP, deg_to_rad(turn)) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(at.x, at.y, z))
	stage.add_child(n)
	return n

func _lay(w: String, s: Node3D, looks: Dictionary) -> float:
	match w:
		"bow":
			_put(s, Arms.piece(w, ["bow"], true, looks), Vector2(-0.10, 0), -8, -22)
			_put(s, Arms.piece(w, ["arrow"], false, looks), Vector2(0.44, -0.40), -8, 0)
			return 1.95
		"knife":
			_put(s, Arms.piece(w, ["knife"], false, looks), Vector2(0.27, -0.12), 20, 18)
			_put(s, Arms.piece(w, ["knife"], true, looks), Vector2(-0.27, -0.12), -20, -18, -0.3)
			return 1.45
		"sword":
			_put(s, Arms.piece(w, ["sword"], false, looks), Vector2(0.32, -0.32), -10, 14)
			_put(s, Arms.piece(w, ["shield"], true, looks), Vector2(-0.24, 0.04), 0, 24, -0.4)
			return 1.45
		"star":
			_put(s, Arms.piece(w, ["star_grip", "star_iron"], false, looks), Vector2(-0.48, -0.16), 0, 20)
			s.add_child(Arms.chain(PackedVector3Array([Vector3(-0.48, 0.05, 0), Vector3(-0.42, 0.38, 0), Vector3(-0.16, 0.48, 0), Vector3(0.0, 0.24, 0), Vector3(-0.08, -0.16, 0), Vector3(0.04, -0.46, 0), Vector3(0.30, -0.46, 0), Vector3(0.36, -0.12, 0)]), looks))
			return 1.50
		"scythe":
			_put(s, Arms.piece(w, ["scythe"], false, looks), Vector2(0.20, -0.26), -6, 20)
			return 1.98
	_put(s, Arms.piece(w, [w], false, looks), Vector2(0.12, -0.42), 15, 24)
	return 1.55
