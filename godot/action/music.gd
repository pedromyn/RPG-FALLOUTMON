extends Node
## The music and the voices. Which piece plays follows from where you are and whether you fight; it goes over softly, and the piece of a place goes on where it was.
## The pieces are assets/audio/music/<name>.ogg, made by tools/sound/music.py for the time being: to use another, put a file of the same name in its place.
## The voices are assets/audio/voice/<species>_<call|hurt|down>.wav, from tools/sound/voices.py.

const HELD := 5.0            # how long the fight's piece goes on after the last blow
const WAIT := 0.8            # and how long a fight must last before it begins
const LOUD := -11.0
const FAR := 34.0
var game
var decks: Array = []        # two, so that one can go as the other comes
var on := 0
var now := ""
var at := {}                 # piece: where it was
var fight := 0.0
var hot := false
var throats: Array = []
var known := {}
var quiet := {}              # who has just called

func _ready() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_db = -60.0
		add_child(p)
		decks.append(p)
	for i in 6:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Effects"
		p.unit_size = 9.0
		p.max_distance = FAR + 10.0
		p.attenuation_filter_cutoff_hz = 9000.0
		p.top_level = true
		add_child(p)
		throats.append(p)

static func piece(name_: String) -> String: return "res://assets/audio/music/%s.ogg" % name_

## The piece that belongs to this moment.
func pick() -> String:
	if not game.started: return "title"
	var g = game.giant
	if g and g.get("limbs") != null: return "giant"
	if hot: return "giant" if g and g.species == "court" or game.guardian.fighting() or game.crab.fighting() or game.stoker.fighting() or game.master.on or g and g.get("keeper") and g.keeper.fighting() else "battle"
	if g:
		var k: String = g.key if g.species in ["journey", "opening"] else g.city if g.species == "court" else g.species
		return k if ResourceLoader.exists(piece(k)) else "road"
	var a: String = game.desk.map.now_at()
	return {"hill": "railway"}.get(a, a) if a != "" else "ruins"

func _process(dt: float) -> void:
	if game.bot: return
	for w in quiet.keys():
		quiet[w] -= dt
		if quiet[w] <= 0.0: quiet.erase(w)
	if game.started and not game.paused:
		fight = minf(fight + dt, WAIT + HELD) if game.in_fight() or game.bout else maxf(fight - dt, 0.0)
		if fight >= WAIT and not hot:
			hot = true
			fight = WAIT + HELD
		if fight <= 0.0: hot = false
	var to := pick()
	if to != now: _go(to)
	var soft := LOUD - (9.0 if game.paused or game.looking or game.desk.page != "" else 0.0) - (14.0 if game.over and not game.finished else 0.0)
	for i in 2:
		var p: AudioStreamPlayer = decks[i]
		if not p.playing: continue
		p.volume_db = move_toward(p.volume_db, soft if i == on else -60.0, dt * (45.0 if i == on else 22.0))
		if i != on and p.volume_db <= -59.0:
			at[p.get_meta("piece")] = p.get_playback_position()
			p.stop()

func _go(to: String) -> void:
	now = to
	if not ResourceLoader.exists(piece(to)): return
	on = 1 - on
	var p: AudioStreamPlayer = decks[on]
	if p.playing: at[p.get_meta("piece")] = p.get_playback_position()
	p.stream = load(piece(to))
	p.stream.loop = true
	p.set_meta("piece", to)
	p.volume_db = -40.0
	p.play(0.0 if to in ["battle", "giant"] else at.get(to, 0.0))

## what: call, hurt or down. Nobody calls twice within a moment, and the ruined ones sound deeper.
func voice(species: String, what: String, p: Vector3, volume := 0.0, pitch := 1.0, who = null) -> void:
	if game.bot or p.distance_to(game.hero.position) > FAR and volume < 4.0: return
	if who != null and what != "down":
		if quiet.has(who.get_instance_id()): return
		quiet[who.get_instance_id()] = 0.9
	var id := species.trim_suffix("_ruined") + "_" + what
	if not known.has(id):
		var f := "res://assets/audio/voice/%s.wav" % id
		known[id] = load(f) if ResourceLoader.exists(f) else null
	if known[id] == null: return
	for t in throats:
		if t.playing: continue
		t.stream = known[id]
		t.global_position = p + Vector3(0, 1.0, 0)
		t.volume_db = volume - 5.0
		t.pitch_scale = pitch * randf_range(0.95, 1.06) * (0.84 if species.ends_with("_ruined") else 1.0)
		t.play()
		return
