extends SceneTree
## Draws the small pictures of the monsters for the team bar and the bag. Needs a screen. Run it again when a model changes, from the repository root:
##   godot --path godot --script action/check/icons.gd

const Monster := preload("res://showcase/monster.gd")
const Dex := preload("res://action/dex.gd")
## Where the face is: height, how much to show, and how far to the side.
const FRAME := {"sapatuba": [1.00, 1.25, 0.0], "louvanoiva": [1.62, 1.00, 0.0], "abeluz": [1.25, 1.15, 0.0], "leossada": [1.05, 1.15, 0.0], "hipojardim": [1.00, 1.35, 0.0], "coruronda": [1.20, 1.15, 0.0], "morcelata": [1.55, 1.40, 0.0], "jacorte": [0.60, 1.30, 0.0], "elefenda": [1.55, 1.70, 0.0], "camaleobo": [1.10, 1.10, 0.0], "abutrono": [1.50, 1.20, 0.0], "medulustre": [1.60, 1.50, 0.0], "morsorvete": [1.05, 1.00, 0.0], "naufraguim": [1.40, 1.25, 0.0], "cabadalo": [1.75, 1.20, 0.0], "matreira": [1.00, 1.45, 0.0], "miragem": [0.85, 1.05, 0.0], "trilobo": [1.15, 1.30, 0.0], "unissono": [1.76, 1.75, 0.0], "alvorada": [1.15, 1.75, 0.0], "renaufragio": [2.10, 1.70, 0.0],
	"tabuleira": [0.95, 1.05, 0.0], "varalti": [1.15, 1.05, 0.0], "mordogosta": [1.35, 1.10, 0.0], "guaxinistro": [1.45, 1.05, 0.0], "acendelume": [1.50, 1.15, 0.0], "ratola": [0.80, 1.00, 0.0], "raposiris": [1.10, 1.05, 0.0], "postigo": [1.35, 1.30, 0.0], "fotocorvo": [1.45, 1.20, 0.0],
	"atrilebre": [1.12, 1.45, 0.0], "lunaleia": [1.32, 2.15, 0.0], "sodger": [0.78, 0.90, 0.0], "reeleon": [1.05, 0.85, 0.0], "filamoth": [1.15, 1.30, 0.0], "parcoil": [0.80, 0.95, 0.0], "cobblekit": [0.75, 0.85, 0.0], "candelhart": [1.52, 1.15, 0.0], "lamperon": [2.05, 1.05, 0.0], "delfang": [1.06, 0.88, 0.0], "basinback": [0.92, 1.30, 0.0],
	"beakerbill": [1.0, 1.1, 0.0], "bellopus": [0.95, 1.3, 0.0], "barbotter": [1.05, 1.1, 0.0], "boilpup": [0.85, 1.1, 0.0], "umisento": [1.05, 1.7, 0.0], "flukejaw": [1.0, 1.7, 0.0], "shenmira": [1.35, 1.2, 0.0], "boitawake": [1.55, 1.25, 0.0], "ramophone": [1.25, 1.5, 0.0], "sodger_ruined": [0.78, 0.95, 0.0], "cobblekit_ruined": [0.75, 0.9, 0.0], "lamperon_ruined": [2.05, 1.05, 0.0]}

func _init() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(192, 192)
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_8X
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.5, 0)
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	var only := OS.get_cmdline_user_args()      # names after -- draw only those
	for s in Dex.ORDER:
		if only and not s in only: continue
		var m := Monster.new()
		m.species = s
		view.add_child(m)
		await process_frame
		m.clock = 1.0
		m.animate(0.0)
		var f: Array = FRAME[s]
		cam.size = f[1]
		cam.position = Vector3(1.6, f[0] + 0.35, 4.5)
		cam.look_at(Vector3(f[2], f[0], 0.2))
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_png("res://action/icons/%s.png" % s)
		m.free()
	quit()
