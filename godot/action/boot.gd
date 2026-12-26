extends Control
## The first thing on the screen. The world takes a while to build, so this says that it is coming.

const Options := preload("res://action/options.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color("2b2029")
	back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(back)
	var words := Label.new()
	Options.start()
	words.text = "Falloutmon\n" + Options.Words.t("Loading the world...")
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	words.add_theme_font_size_override("font_size", 40)
	words.add_theme_color_override("font_color", Color("fff1d6"))
	add_child(words)
	for i in 3: await get_tree().process_frame
	var here := OS.get_executable_path().get_base_dir().path_join("data%02d.pck")      # the laptop's copy comes in pieces, so that it can be updated piece by piece
	for i in 99:
		if not FileAccess.file_exists(here % i): break
		ProjectSettings.load_resource_pack(here % i)
	print("Falloutmon on ", RenderingServer.get_video_adapter_name(), " (", RenderingServer.get_video_adapter_api_version(), "), ", OS.get_processor_name(), ", ", OS.get_memory_info().physical / 1048576, " MB")
	get_tree().change_scene_to_file("res://action/action.tscn")
