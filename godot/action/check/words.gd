extends SceneTree
## Lists every text in the scripts of the game that has no Portuguese yet (action/words_pt.gd), and translations whose %s and %d do not fit. From the repository root:
##   godot --headless --path godot --script action/check/words.gd
## It looks at each piece of text in quotes with a space or a capital letter in it. What is a name, or never on the screen, belongs into NAMES in words_pt.gd or into SKIP here.

const Words := preload("res://action/words.gd")
const PT := preload("res://action/words_pt.gd")
const SKIP := ["MultiMeshInstance3D", "MeshInstance3D", "GeometryInstance3D", "WorldEnvironment", "DirectionalLight3D", "Idle", "Walk", "Interact", "Roll", "Sprint", "Push", "Master", "Trough", "Trough*", "Trough%d", "Stream", "Stream*", " MB", "Falloutmon on ", "%s %d", "Go back", "The way ends", "Foot", "Death01", "Give it water", "Light the engine", "%s: %s", "%s. %s", "%s! %s.", "%s here", "-99999 AURA", "+%d AURA", "-%d AURA", " x%d", "! Press I and look under Items.", "Yes, leave ", "%s: tell %s", "Esc", "trainer ", "quest ", "Fight ", "Answer the ", "The ", "the ", "quest knot", "vow ", "open ", "Talk to ", "the Champion", "the Archmage", "the Engineer of the Restorers", "quest fires", "Vows"]
const CODE := ["_", "shader", "void ", "vec3", "render_mode", "MODEL_", "^", "://", "\\\\", ".gd", "user:"]

func _init() -> void:
	Words.use("pt")
	Words.watch = true
	var quote := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"|#.*")
	var bad := 0
	for f: String in Array(DirAccess.get_files_at("res://action")) + Array(DirAccess.get_files_at("res://action/aspects")).map(func(n): return "aspects/" + n):
		if not f.ends_with(".gd") or f.begins_with("words"): continue
		var n := 0
		for line in FileAccess.get_file_as_string("res://action/" + f).split("\n"):
			n += 1
			for m in quote.search_all(line):
				if m.get_string().begins_with("#"): break
				var s := m.get_string(1).c_unescape()
				if s.to_lower() == s and not " " in s or s in SKIP or s.strip_edges().length() < 2 or CODE.any(func(c): return c in s): continue
				if s.to_lower() == s.to_upper() or _known(s) or s == "%s. Each minds its own ground, and beaten ones come back. V: the next ones.": continue
				bad += 1
				print("%s:%d: \"%s\"" % [f, n, m.get_string(1)])
	for k: String in PT.ALL:
		for c in ["%d", "%s"]:
			if k.replace("%%", "").count(c) != PT.ALL[k].replace("%%", "").count(c) and not "{" in PT.ALL[k]:
				bad += 1
				print("does not fit: ", k)
	print(bad, " to translate")
	quit(mini(bad, 1))

func _known(s: String) -> bool:
	if s.strip_edges().trim_suffix("!") in PT.NAMES or s.strip_edges() in PT.NAMES: return true
	if Words.PT.ALL.has(s.strip_edges()): return true
	Words.missed.clear()
	Words.known.clear()
	# a script often adds a name behind the words, so try it with one too; numbers stand where %d does
	for t in [s, s.replace("%d", "7").replace("%s", "Rook"), s + "Rook", s.strip_edges() + " Rook"]:
		Words.t(t)
		if Words.known[t] != t and _whole(t): return true
	return false

## Every sentence of it, not only some.
func _whole(s: String) -> bool:
	if Words._whole(s.strip_edges()) != "": return true
	for p in Words.pieces(s): if Words._find(p) == "" and not p.rstrip(".!?:,") in PT.NAMES and p.length() > 2: return false
	return true
