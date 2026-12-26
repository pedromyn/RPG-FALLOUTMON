extends RefCounted
## What the player has set: language, loudness, mouse and picture. desk.gd shows it, user://options.json keeps it.

const Words := preload("res://action/words.gd")
const FILE := "user://options.json"
const FIRST := {"language": "pt", "volume": 1.0, "effects": 1.0, "ambience": 1.0, "music": 1.0, "mouse": 1.0, "stick": 1.0, "upside": false, "full": false, "calm": false}
## calm: no flashes on the last blow.
static var now := FIRST.duplicate()          # "light" is only in here once it was chosen
static var writes := true                    # the scripts in check/ change nothing on your computer

static func start() -> void:
	now = FIRST.duplicate()
	if FileAccess.file_exists(FILE):
		var d = JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if d is Dictionary:
			for k in d: if k == "light" and d[k] is bool or FIRST.has(k) and typeof(d[k]) == typeof(FIRST[k]): now[k] = d[k]
	for bus in ["Effects", "Ambience", "Music"]:
		if AudioServer.get_bus_index(bus) >= 0: continue
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for k in now: apply(k)

static func put(key: String, value) -> void:
	now[key] = value
	apply(key)
	if not writes: return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(now))

static func apply(key: String) -> void:
	match key:
		"language": Words.use(now.language)
		"volume": _loud("Master", now.volume)
		"effects": _loud("Effects", now.effects)
		"ambience": _loud("Ambience", now.ambience)
		"music": _loud("Music", now.music)
		"full":
			if DisplayServer.get_name() == "headless": return
			var is_full := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
			if is_full != now.full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if now.full else DisplayServer.WINDOW_MODE_WINDOWED)

static func _loud(bus: String, much: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(i, much <= 0.0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(much, 0.001) ** 1.6))
