extends Node3D
## Cross the ruins to the village and go on to the sea, fighting, catching or avoiding what lives there, and settle what troubles the guardians.

const Looks := preload("res://showcase/looks.gd")
const World := preload("res://action/world.gd")
const Moves := preload("res://action/moves.gd")
const Arms := preload("res://action/arms.gd")
const Strokes := preload("res://action/strokes.gd")
const Claws := preload("res://action/claws.gd")
const Trim := preload("res://action/trim.gd")
const Hero := preload("res://action/hero.gd")
const Partner := preload("res://action/partner.gd")
const Wild := preload("res://action/wild.gd")
const Fx := preload("res://action/fx.gd")
const Hud := preload("res://action/hud.gd")
const Bag := preload("res://action/bag.gd")
const Desk := preload("res://action/desk.gd")
const Music := preload("res://action/music.gd")
const Options := preload("res://action/options.gd")
const Rival := preload("res://action/rival.gd")
const Dex := preload("res://action/dex.gd")
const Guardian := preload("res://action/guardian.gd")
const Pharnacle := preload("res://action/pharnacle.gd")
const Stationmaster := preload("res://action/stationmaster.gd")
const Finale := preload("res://action/finale.gd")
const Mapinguard := preload("res://action/mapinguard.gd")
const Quest := preload("res://action/quest.gd")
const Pack := preload("res://action/pack.gd")
const Aura := preload("res://action/aura.gd")
const Magic := preload("res://action/tree.gd")
const Spells := preload("res://action/spells.gd")
const Grove := preload("res://action/grove.gd")
const Side := preload("res://action/side.gd")
const Raid := preload("res://action/raid.gd")
const Trainer := preload("res://action/trainer.gd")
const People := preload("res://action/people.gd")
const Opening := preload("res://action/opening.gd")
const Giants := {"opening": Opening, "ladeira": preload("res://action/giant.gd"), "vao": preload("res://action/vao.gd"), "penumbra": preload("res://action/aspects/penumbra.gd"), "perene": preload("res://action/aspects/perene.gd"), "primor": preload("res://action/aspects/primor.gd"), "sentenca": preload("res://action/aspects/sentenca.gd"), "regaco": preload("res://action/aspects/regaco.gd"), "rascunho": preload("res://action/aspects/rascunho.gd"), "vigilia": preload("res://action/aspects/vigilia.gd"), "trovoada": preload("res://action/aspects/trovoada.gd"), "nimbo": preload("res://action/aspects/nimbo.gd"), "yard": preload("res://action/yard.gd"), "mercy": preload("res://action/mercy.gd"), "fellows": preload("res://action/fellows.gd"), "journey": preload("res://action/journey.gd"), "court": preload("res://action/court.gd"), "alfim": preload("res://action/aspects/alfim.gd"), "pranto": preload("res://action/aspects/pranto.gd"), "ocaso": preload("res://action/aspects/ocaso.gd"), "olvido": preload("res://action/aspects/olvido.gd"), "afa": preload("res://action/aspects/afa.gd"), "yh": preload("res://action/aspects/yh.gd"), "alvor": preload("res://action/aspects/alvor.gd"), "oco": preload("res://action/aspects/oco.gd"), "depois": preload("res://action/aspects/depois.gd"), "zenite": preload("res://action/aspects/zenite.gd"), "sachi": preload("res://action/aspects/sachi.gd")}
const Tricks := preload("res://action/tricks.gd")
const VIEW := 62.0          # how wide the camera sees
const INN := 100             # as a camp number
const BED := Vector3(-4.4, 0, -78.2)     # in front of the inn
const KEYS := {"up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "sprint": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL],
	"dodge": [KEY_SPACE], "heal": [KEY_Q], "eat": [KEY_G], "partner": [KEY_E], "lock": [KEY_TAB], "attack": [KEY_J], "heavy": [KEY_K], "start": [KEY_ENTER], "again": [KEY_R], "use": [KEY_F], "guardian": [KEY_R], "other": [KEY_T], "bag": [KEY_I], "tree": [KEY_H], "one": [KEY_1], "two": [KEY_2], "three": [KEY_3], "four": [KEY_4], "five": [KEY_5], "next": [KEY_X]}
const CLICKS := {"attack": MOUSE_BUTTON_LEFT, "heavy": MOUSE_BUTTON_RIGHT, "lock": MOUSE_BUTTON_MIDDLE}
const PAD := {"attack": JOY_BUTTON_X, "heavy": JOY_BUTTON_Y, "dodge": JOY_BUTTON_B, "sprint": JOY_BUTTON_RIGHT_SHOULDER, "crouch": JOY_BUTTON_LEFT_STICK, "partner": JOY_BUTTON_LEFT_SHOULDER,
	"heal": JOY_BUTTON_DPAD_UP, "eat": JOY_BUTTON_DPAD_DOWN, "lock": JOY_BUTTON_RIGHT_STICK, "start": JOY_BUTTON_START, "again": JOY_BUTTON_Y, "use": JOY_BUTTON_A, "bag": JOY_BUTTON_BACK, "next": JOY_BUTTON_DPAD_RIGHT, "guardian": JOY_BUTTON_DPAD_LEFT}

var world := World.new()
var fx := Fx.new()
var hero := Hero.new()
var partner := Partner.new()
var wilds: Array = []
var shots: Array = []
var hud := Hud.new()
var bag := Bag.new()
var music := Music.new()     # and the voices of the monsters
var desk := Desk.new()       # the pause, the settings and the map
var rival := Rival.new()
var guardian := Guardian.new()
var crab := Pharnacle.new()  # the guardian of the seaside
var finale := Finale.new()
var master := Stationmaster.new()   # who keeps the clocks in the soldiers' city
var stoker := Mapinguard.new()      # the guardian of the mountain town
var quest := Quest.new()
var pack := Pack.new()       # food, tonics, and what lies on the ground
var moves := Moves.new()     # what the guardians taught you
var aura := Aura.new()       # fills with style; see aura.gd
var tree := Magic.new()       # the hero's magic, what became of the aspects, and who trusts you
var spells := Spells.new()   # what the magic does
var vows := preload("res://action/vows.gd").new()      # the two stories beside the journey: the Knot, and the five fires
var gifts := preload("res://action/gifts.gd").new()    # what the beings of those stories leave you
var grove := Grove.new()     # the screen of the Tree
var arms := Arms.new()       # what the axes and magic weapons do
var side := Side.new()       # side quests, and the dens for swapping monsters
var raid := Raid.new()       # the masked raiders at the soldiers' camp
var trainers: Array = []
var giant = null             # the fight with the giant, which you try from the title
var abroad := false          # you are outside the dome in your own game: giant is then the place you are in (journey.gd, mercy.gd)
var bout = null              # the trainer you battle now
var duel := "none"           # none, asked, on, won, lost
var speech := {}             # who, text, time, rest: what is still to be said
var toast := {}              # text, time
var fires: Array = []        # flames and puddles on the ground: {p, size, left, damage, slick}
var slick := false           # you stand in a puddle of brew
var spot := {}               # who stands in Reeleon's spotlight, and for how long
var opened := {}             # chests, by number
var camp := 0                # where you wake up after a defeat: the number of a camp, or INN
var looking := false         # the bag is open
var keeper := false          # it shows the monsters that wait with Tamsin
var falling := false         # you lost the duel and are getting up
var file := "user://save.json"
var saved := {}              # the game found when you started
var cam := Camera3D.new()
var intent := {}
var bot = null               # tests put a player of their own here
var started := false
var over := false
var won := false
var sky_at := 0.0            # the dome does not break before this time
var finished := false        # the card at the end is showing
var paused := false
var sure := false             # asking whether to throw the game away and start over
var locked = null
var clock := 0.0
var slow := 0.0
var still := 0.0
var red := 0.0
var wobble := 0.0
var yaw := 0.0
var pitch := 0.14
var zoom := 3.0             # how far behind you the camera is
var tip := ""
var low := 1.45
var kick := Vector3.ZERO     # a blow pushes the camera
var flash := 0.0            # and lights the screen up for a moment
var punch := 0.0            # and narrows the view
var resting := 0.0          # since you last turned the camera yourself
var wide := 0.0              # the camera steps back and up in a fight
var going := {}              # through a tunnel or up a cable: where to, and how you are turned
var dark := 0.0              # the screen is black meanwhile
var stats := {"time": 0.0, "beaten": 0, "sneaks": 0, "dodges": 0, "hurt": 0.0, "seen": {}, "caught": 0}
var delayed: Array = []
var sounds := {}
var speakers: Array[AudioStreamPlayer] = []
var trim := Trim.new()
var strokes := Strokes.new()
var claws := Claws.new()
var owed := 0.0             # what a pause on a blow took from the fight, given back right after
var tremor := FastNoiseLite.new()
var tricks := Tricks.new()

func _ready() -> void:
	Options.start()
	quest.game = self
	moves.game = self
	tree.game = self
	spells.game = self
	gifts.game = self
	add_child(spells)
	vows.game = self
	add_child(vows)
	arms.game = self
	tricks.game = self
	add_child(tricks)
	for a in KEYS:
		if InputMap.has_action(a): InputMap.erase_action(a)
		InputMap.add_action(a)
		for k in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		if CLICKS.has(a):
			var e := InputEventMouseButton.new()
			e.button_index = CLICKS[a]
			InputMap.action_add_event(a, e)
		if PAD.has(a):
			var e := InputEventJoypadButton.new()
			e.button_index = PAD[a]
			InputMap.action_add_event(a, e)
	trim.ready(self)
	world.trim = trim
	add_child(world)
	add_child(fx)
	fx.world = world
	hero.game = self
	hero.position = Vector3(world.path_x(19.0), 0, 19.0)
	hero.facing = PI
	add_child(hero)
	partner.game = self
	partner.position = hero.position + Vector3(1.2, 0, 1.0)
	partner.facing = PI
	add_child(partner)
	partner.join("atrilebre")
	# each place has its level: 1 in the meadow, 2 up to the crossing and in the grove, 3 in the scrapyard, 4 on the plaza
	_wild("lunaleia", 1, [Vector3(4.2, 0, 9.4), Vector3(10.0, 0, 8.0)], 1.8)
	_wild("parcoil", 1, [Vector3(5.4, 0, 12.6), Vector3(9.6, 0, 15.6)], -1.0)
	_wild("sodger", 1, [Vector3(world.path_x(3.2), 0, 3.2)], 0.5, true)
	_wild("reeleon", 2, [Vector3(-4.2, 0, -6.0), Vector3(3.6, 0, -5.0)], 1.5)
	_wild("filamoth", 2, [Vector3(5.4, 0, -12.6), Vector3(0.4, 0, -12.4)], -1.5)
	_wild("lunaleia", 2, [Vector3(-1.6, 0, -17.6), Vector3(-5.4, 0, -14.2)], 0.0)
	_wild("sodger", 2, [Vector3(1.4, 0, -19.4), Vector3(-1.2, 0, -21.6)], 0.0)
	# the grove and the scrapyard each guard a chest
	_wild("sodger", 2, [Vector3(-23, 0, -7.5), Vector3(-28.5, 0, -11.5)], -1.5)
	_wild("parcoil", 2, [Vector3(-16.4, 0, -1.4), Vector3(-17.4, 0, -6.6)], 1.0)
	_wild("filamoth", 2, [Vector3(-31, 0, -2.4), Vector3(-24.6, 0, 2.2)], 1.5)
	_wild("delfang", 4, [Vector3(-34.6, 0, -11.4)], 1.2, true)      # rare, and asleep: you can take the chest and leave it alone
	_wild("reeleon", 3, [Vector3(23, 0, -11), Vector3(31, 0, -9.4)], 1.5)
	_wild("reeleon", 3, [Vector3(30.0, 0, -13.0), Vector3(25.0, 0, -13.6)], -1.5)
	_wild("filamoth", 3, [Vector3(27, 0, -15.2), Vector3(31.5, 0, -14.4)], 0.0)
	# the apartment towers: tenants on every floor
	for w in [["lunaleia", 2, [7.0, 0, 3.0, 2.0, 0, -4.6], 0.5], ["reeleon", 3, [-6.0, 0, 5.6, 1.0, 0, 5.4], 1.0], ["parcoil", 2, [9.0, 0, 11.0, 3.6, 0, 14.6], 0.0], ["cobblekit", 3, [-11.4, 6.4, -5.4], 0.3, true], ["filamoth", 3, [-1.0, 6.4, -9.8, 8.0, 6.4, -9.8], 1.5], ["reeleon", 3, [18.0, 9.6, -16.0, 20.4, 9.6, -12.0], 0.0], ["lamperon", 4, [18.6, 12.8, -16.4], 0.4, true]]:
		var way := []
		for k in range(0, w[2].size(), 3): way.append(world.settle(world.towers.place(w[2][k], w[2][k + 1], w[2][k + 2]), 0.45)[0])
		_wild(w[0], w[1], way, w[3], w.size() > 4)
	# the plaza: statue kittens asleep among the columns, one candle stag, and one street-lamp bird
	_wild("lunaleia", 4, [Vector3(-9.6, 0, -36.4), Vector3(-6.0, 0, -35.0)], 0.5)
	_wild("filamoth", 4, [Vector3(-4.6, 0, -37.6), Vector3(-8.0, 0, -39.4)], 0.5)
	_wild("cobblekit", 4, [Vector3(3.6, 0, -40.6)], 0.4, true)
	_wild("cobblekit", 4, [Vector3(6.4, 0, -42.8)], -0.6, true)
	_wild("candelhart", 4, [Vector3(-3.0, 0, -47.6), Vector3(-9.0, 0, -49.6)], 0.8)
	_wild("cobblekit", 4, [Vector3(-12.4, 0, -44.6)], 0.9, true)
	_wild("lamperon", 5, [Vector3(11.2, 0, -50.6), Vector3(10.6, 0, -56.8)], 0.0)
	# the seaside, in the coordinates of its layout: 5 on the beach, 6 in the town, 7 at the soldiers' posts, 8 in the cove
	for w in [["beakerbill", 5, [-9, 6.4, -12, 13.6], 0.5], ["bellopus", 5, [9.4, 6.4], -0.8, true], ["barbotter", 5, [-1.6, 3.4, 4.6, 4.4], 1.5], ["boilpup", 6, [-18.4, -16.4], 0.6, true],
		["beakerbill", 6, [6.0, -36.0, 7.4, -31.4], 0.0], ["boilpup", 6, [-36.0, -33.4, -45.6, -33.2], 1.5], ["bellopus", 6, [-47.6, -35.6], 0.6], ["barbotter", 6, [-42.0, -35.4, -37.0, -31.4], 0.0],
		["umisento", 7, [-55.2, -30.4, -55.0, -34.4], 1.5], ["sodger_ruined", 7, [65.6, -39.4, 68.4, -46.0], 0.0], ["lamperon_ruined", 7, [71.0, -36.8, 66.8, -35.6], -1.5], ["cobblekit_ruined", 7, [66.0, -50.0], 0.6],
		["cobblekit_ruined", 7, [-4.4, -70.6], 0.4], ["sodger_ruined", 7, [20.6, -71.4], -0.6], ["flukejaw", 7, [64.4, -57.0, 63.4, -53.0], 0.0], ["shenmira", 8, [49.0, -74.4], 0.6, true]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(Vector3(w[2][k], 0, w[2][k + 1]) + world.Seaside.AT, 0.5)[0])
		_wild(w[0], w[1], way, w[3], w.size() > 4)
	var pearl = wilds[-1]
	# the soldiers who hold the town: on the square, in the market, and at the bathhouse. Those in their camp are in raid.gd
	for w in [["conductor", 5, [-8.4, -39.0, -8.4, -33.0], 1.5], ["postman", 6, [-32.6, -33.4, -46.0, -33.0], 1.5], ["guard", 6, [-50.4, -37.0, -50.4, -31.0], 0.0], ["guard", 6, [-20.6, -12.0, -17.0, -10.0], 1.0]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(Vector3(w[2][k], 0, w[2][k + 1]) + world.Seaside.AT, 0.5)[0])
		_wild(w[0], w[1], way, w[3])
	for k in 2: _wild("shenmira", 8, [pearl.position], 0.0, false, pearl)
	# the road between them, in the coordinates of its layout: 4 among the sunflowers, 5 from the fields on
	for w in [["parcoil", 4, [-5.0, 3.0, 7.0, -3.0], 1.5], ["filamoth", 4, [5.0, -17.0, -3.0, -21.0], 0.0], ["reeleon", 4, [-14.0, -9.0, -20.0, -20.0], 0.5], ["candelhart", 5, [-27.0, -30.0, -18.0, -41.0], 0.8], ["filamoth", 4, [2.0, -38.0, 9.0, -43.0], 1.0],
		["lunaleia", 5, [-1.0, -58.5, 9.0, -58.5], 1.5], ["lunaleia", 5, [5.0, -71.5, 12.0, -71.5], -1.5], ["lamperon", 5, [22.0, -74.6], 0.8], ["cobblekit", 5, [-31.6, -73.6], 0.6, true], ["delfang", 6, [-35.6, -77.4], 1.0, true],
		["beakerbill", 5, [6.0, -106.0, 13.0, -111.0], 0.4], ["barbotter", 5, [6.0, -122.0, 7.0, -114.0], 0.0], ["bellopus", 5, [-9.0, -146.0], 0.4, true]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(Vector3(w[2][k], 0, w[2][k + 1]) + world.Road.AT, 0.5)[0])
		_wild(w[0], w[1], way, w[3], w.size() > 4)
	# the way up to the mountains, in the coordinates of its layout: 6 up to the tea, 7 under the trees
	for w in [["lunaleia", 6, [-3.0, 9.0, 3.0, 13.0], 0.5], ["barbotter", 6, [6.0, -3.0, 2.0, -12.0], 0.0], ["parcoil", 6, [-6.6, -26.6, 0.0, -33.0], 1.5], ["umisento", 7, [14.4, -43.4], 1.2, true], ["reeleon", 6, [4.0, -60.0, -3.0, -69.0], 0.6],
		["candelhart", 7, [6.0, -88.0, 9.0, -96.0], 0.9], ["cobblekit", 7, [9.4, -103.6], -0.9, true], ["cobblekit", 7, [4.6, -106.4], 0.9, true], ["ramophone", 7, [7.6, -115.0, 3.0, -120.0], 0.4], ["boitawake", 8, [-3.6, -126.6], 1.2, true]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(world.hill.place(w[2][k], w[2][k + 1]), 0.5)[0])
		_wild(w[0], w[1], way, w[3] - PI / 2, w.size() > 4)
	# the mountain town, in the coordinates of its layout: 7 by the platform, 8 on the street, across the bridge and on the square, 9 at the top
	for w in [["boilpup", 7, [24.0, 14.6, 31.0, 13.8], 0.5], ["parcoil", 7, [2.0, 14.6, -5.0, 9.4], 1.0], ["ramophone", 8, [9.0, -9.4, 19.0, -9.8], 0.4], ["candelhart", 8, [-14.4, -9.8, -6.0, -9.2], 0.9], ["cobblekit", 8, [38.2, -8.8], -0.9, true],
		["lamperon", 8, [-53.6, -5.0, -50.0, -2.0], 0.4], ["boitawake", 8, [-50.6, -11.6], 1.4, true], ["reeleon", 8, [29.0, -29.6, 37.0, -30.0], 0.0], ["barbotter", 8, [14.0, -28.8, 21.0, -28.2], 0.3], ["lamperon", 8, [38.6, -36.0, 32.4, -35.4], -1.0],
		["cobblekit", 8, [-3.8, -39.8], 0.3, true], ["ramophone", 9, [-9.0, -62.4, -5.0, -67.6], 0.8], ["lamperon", 9, [32.6, -68.6, 24.6, -72.0], -0.6], ["boitawake", 9, [36.4, -52.8], -1.2, true]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(world.railway.place(w[2][k], w[2][k + 1]), 0.5)[0])
		_wild(w[0], w[1], way, w[3], w.size() > 4)
	# the soldiers' city, in the coordinates of its layout: 9 along the avenue and in the side streets, 10 on the square
	for w in [["guard", 9, [-4.2, 34.0], 0.3], ["postman", 9, [-9.6, 27.0, -9.6, 16.0], PI], ["conductor", 9, [5.0, 15.0, 6.0, 24.0], 0.0], ["guard", 9, [24.0, 5.0, 30.0, 6.0], 1.5], ["conductor", 9, [-26.0, 2.0, -20.0, 3.0], -1.5],
		["postman", 9, [9.8, -21.0, 9.8, -11.0], 0.0], ["guard", 10, [-6.0, -36.0, 4.0, -36.0], 0.0], ["conductor", 10, [-20.0, -58.0, -20.0, -50.0], 0.5], ["postman", 10, [20.0, -50.0, 20.0, -60.0], -0.5]]:
		var way := []
		for k in range(0, w[2].size(), 2): way.append(world.settle(world.Capital.AT + Vector3(w[2][k], 0, w[2][k + 1]), 0.5)[0])
		_wild(w[0], w[1], way, w[3])
	master.game = self
	master.species = "stationmaster"
	add_child(master)
	finale.game = self
	add_child(finale)
	wilds.append(master)
	stoker.game = self
	stoker.species = "mapinguard"
	add_child(stoker)
	wilds.append(stoker)
	guardian.game = self
	guardian.species = "basinback"
	guardian.position = Vector3(0.2, 0, -118.6)
	add_child(guardian)
	wilds.append(guardian)
	crab.game = self
	crab.species = "pharnacle"
	add_child(crab)
	wilds.append(crab)
	rival.game = self
	rival.position = Vector3(1.1, 0, -60.4)
	rival.facing = 0.0
	add_child(rival)
	_wild("lunaleia", 3, [rival.position + Vector3(1.3, 0, 0)], 0.0)
	rival.pet = wilds[-1]
	rival.pet.trainer = rival
	rival.pet.out = true
	wilds.append(rival)
	raid.game = self
	add_child(raid)
	raid.build()
	pack.game = self
	add_child(pack)
	aura.game = self
	add_child(aura)
	side.game = self
	add_child(side)
	side.build()
	for id in People.ALL:
		_place_trainer(id, People.ALL[id])
	add_child(cam)
	cam.fov = VIEW
	cam.add_child(Looks.lens())
	tremor.frequency = 0.05
	strokes.game = self
	claws.game = self
	strokes.build()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.game = self
	layer.add_child(hud)
	bag.game = self
	layer.add_child(bag)
	grove.game = self
	layer.add_child(grove)
	music.game = self
	add_child(music)
	desk.game = self
	layer.add_child(desk)
	for i in 10:
		speakers.append(AudioStreamPlayer.new())
		speakers[-1].bus = "Effects"
		add_child(speakers[-1])
	var wind := AudioStreamPlayer.new()
	wind.stream = _stream("ambience/wind")
	wind.volume_db = -20.0
	wind.bus = "Ambience"
	wind.finished.connect(wind.play)
	add_child(wind)
	if wind.stream: wind.play()
	intent = _idle()
	saved = _read_save()
	world.seaside.lantern.position = Vector3(-0.35, 4.1, -1.2)
	crab.body.add_child(world.seaside.lantern)
	world.seaside.lantern.light_energy = 0.0
	world.seaside.hold(crab)
	trim.set_light(trim.light)
	_follow(1.0)

func _wild(species: String, lv: int, route: Array, facing: float, naps := false, ghost_of = null) -> void:
	var w := Wild.new()
	w.ghost_of = ghost_of
	w.game = self
	w.species = species
	w.lv = lv
	w.route = route
	w.naps = naps
	w.position = route[0]
	w.facing = facing
	add_child(w)
	wilds.append(w)

# ---- small services for everyone ---------------------------------------
func _stream(path: String) -> AudioStream:
	var p := "res://assets/audio/%s.wav" % path
	return load(p) if ResourceLoader.exists(p) else null

func sound(n: String, volume := 0.0, pitch_by := 1.0) -> void:
	if not sounds.has(n):
		var s := _stream("combat/" + n)
		sounds[n] = s if s else _stream("ui/" + n)
	if sounds[n] == null: return
	for s in speakers:
		if not s.playing:
			s.stream = sounds[n]
			s.volume_db = volume
			s.pitch_scale = pitch_by
			s.play()
			return

func freeze(t: float) -> void: still = maxf(still, t)
func shake(a: float) -> void: wobble = maxf(wobble, a)
func nudge(way: Vector3) -> void: kick = (kick + way).limit_length(0.3)
## Your blow lands: light where it hits, and the screen feels it. power is 0 to 1.
func impact(p: Vector3, way: Vector3, power: float, tint: Color) -> void:
	fx.star(p, tint, 0.55 + 0.75 * power)
	fx.burst(p, tint, 6 + int(12.0 * power), 4.0 + 3.0 * power, 0.06)
	shake(0.14 + 0.30 * power)
	nudge(way * 0.20 * power)
	flash = maxf(flash, power)
	punch = maxf(punch, power)
func later(t: float, f: Callable) -> void: delayed.append([t, f])
## Leaves flames on the ground that hurt you while they burn, or slippery brew.
func burn(p: Vector3, size: float, time: float, damage: float, look := "fire") -> void:
	fires.append({"p": p, "size": size, "left": time, "damage": damage, "slick": look == "brew"})
	if look == "brew": fx.puddle(p, time, size)
	elif look == "oil":                          # Tabuleira's, with small flames on it
		fx.puddle(p, time, size, Color("ffb43c"), Color(0.72, 0.44, 0.48))
		for k in 4: fx.flame(p + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 3.0) * size * (0.6 if k < 3 else 0.0), time, 1.1)
	else: fx.flame(p, time, size * 1.9, look == "blue")

func _burning(dt: float) -> void:
	slick = false
	for f in fires.duplicate():
		f.left -= dt
		if f.left <= 0.0: fires.erase(f)
		elif Vector2(f.p.x - hero.position.x, f.p.z - hero.position.z).length() < f.size + 0.1:
			if f.slick: slick = true
			elif hero.safe <= 0.0 and not "mitts" in hero.finds: hero.hurt(f.damage, Vector3.ZERO)
	if spot:
		spot.left -= dt
		if spot.left <= 0.0: spot = {}

func light_up(who, time: float) -> void:
	spot = {"who": who, "left": time}
	fx.spot(who, time)

## A region remembers what you did to its guardian: its monsters take longer to mind you, or are quicker to.
func mood(who) -> float:
	if who.species.ends_with("_ruined"): return 1.0
	if tree.side_of(who) != "": return 0.0 if world.capital.here(Vector2(who.position.x, who.position.z)) and quest.city_ending != "" else tree.mood(who)
	if world.capital.here(Vector2(who.position.x, who.position.z)): return 0.0 if quest.city_ending != "" else 1.0      # the soldiers have stopped playing
	if world.railway.here(Vector2(who.position.x, who.position.z)): return {"kindled": 0.6, "beaten": 1.3}.get(quest.rail_ending, 1.0)
	return {"calmed": 0.6, "freed": 0.6, "beaten": 1.3}.get(quest.sea_ending if who.position.z < world.Seaside.EDGE else quest.ending, 1.0)

## What a hit on this one is multiplied by.
func lit(who) -> float: return 1.5 if spot and spot.who == who else 1.0

func in_fight() -> bool: return wilds.any(after_you)
## Everyone an attack of this one can hit.
func targets(w) -> Array:
	if w == null: return [hero]
	if w.get("band"): return raid.targets(w)
	return [hero, partner] + ([spells.double] if spells.double and spells.double.alive() else []) + wilds.filter(func(o): return o.alive() and o.fighting() and w.rivals(o))
## Does it fight you, and not somebody else?
func after_you(w) -> bool: return w.fighting() and w.get("feud") == null and (not w.get("band") or raid.minds(w.band))
## At most two monsters attack you at the same time, three where they are strong, and people do not wait for them.
func may_attack(who) -> bool: return who.get("foe") != null or wilds.filter(func(w): return w != who and w.state in ["wind", "act"] and w.get("foe") == null).size() < (2 if who.get("faction") else (3 if who.get("lv") and who.lv >= 4 else 2) + (1 if who.get("human") else 0))

func speak(who: String, text: String, time := 4.0) -> void: speech = {"who": who, "text": text, "time": time, "rest": []}
## Several lines in a row. The use key goes on to the next one.
func talk(who: String, lines: Array) -> void: speech = {"who": who, "text": lines[0], "time": 60.0 if lines.size() > 1 else 7.0, "rest": lines.slice(1)}
func more_to_say() -> bool: return speech.get("time", 0.0) > 0.0 and not speech.rest.is_empty()
func tell(text: String, time := 4.0) -> void: toast = {"text": text, "time": time}

func catch_it(w) -> void:
	w.caught()
	if not partner.has(w.species): partner.join(w.species, Dex.xp_for(maxi(w.kind.get("lv", 1), w.lv if w.lv >= 10 else 1)))
	partner.gain(w.worth() * partner.behind(w.lv))
	stats.caught += 1
	vows.won(w)
	aura.gain(1000)
	side.fell(w)
	if w == guardian: quest.end("caught")
	if locked == w: locked = null
	fx.ring(w.position + Vector3(0, 0.3, 0), Color("ffe27a"), 2.0)
	fx.puff(w.position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 10)
	impact(w.position + Vector3(0, 0.6, 0), Vector3.ZERO, 0.5, Color("ffe27a"))
	fx.number(w.position + Vector3(0, 1.8, 0), "Caught!", Color("ffe27a"), 1.3)
	sound("end_victory", -8.0, 1.2)
	var n: int = partner.team.find(w.species)
	if w != guardian: tell("%s joins you! Press %d to bring it out." % [Dex.MONSTERS[w.species].name, n + 1] if n >= 0 else "%s is caught! Your team is full, so it waits with Tamsin." % Dex.MONSTERS[w.species].name, 6.0)
	save()

## A wild monster was knocked out.
func fell(w) -> void:
	stats.beaten += 1
	vows.won(w)
	side.fell(w)
	if "tags" in hero.finds: hero.heal(8.0)
	if not w in [guardian, crab, stoker, master] and not w.get("boss"): pack.leave(w)

## Someone you can battle, with their monsters beside them. p is an entry of People, with a place.
func _place_trainer(id: String, p: Dictionary) -> Node3D:
	var t := Trainer.new()
	t.game = self
	t.id = id
	t.about = p
	t.position = world.settle(p.at, 0.34)[0]
	t.turn = p.turn
	add_child(t)
	for k in p.team:
		_wild(k, p.lv, [t.position + Basis(Vector3.UP, p.turn) * Vector3(-1.3, 0, 0.1)], p.turn)
		wilds[-1].trainer = t
		wilds[-1].kind.hp = roundf(wilds[-1].kind.hp * Trainer.TOUGH)
		wilds[-1].hp = wilds[-1].kind.hp
		wilds[-1].might *= Trainer.BITE
		wilds[-1].out = true
		wilds[-1].visible = t.team.is_empty()
		t.team.append(wilds[-1])
	trainers.append(t)
	return t

## The trainer you could talk to here, if any.
func _trainer():
	for t in trainers: if hero.position.distance_to(t.position) < 2.8: return t
	return null

## What the use key would do here, or "" if nothing.
func usable() -> String:
	if more_to_say(): return "Go on"
	if giant: return giant.lends() if giant.has_method("lends") else ""
	if bout: return ""
	for i in world.CHESTS.size():
		if not opened.has(i) and hero.position.distance_to(world.CHESTS[i][0]) < 1.9: return "Open the chest"
	if duel != "on" and not in_fight() and hero.position.distance_to(rival.position) < 3.0 and rival.state == "calm":
		if quest.rook_news() or side.news("rook") != "": return "Talk to Rook"
		return {"none": "Talk to Rook", "asked": "Accept the duel", "won": "Talk to Rook", "lost": "Ask for a rematch" if quest.step != "none" else "Talk to Rook"}[duel]
	if quest.step == "asked" and guardian.upset() and guardian.filling <= 0.0 and hero.position.distance_to(guardian.position) < 4.4:
		if not quest.learned: return "Look closer"
		if partner.kind.type == "Tide": return "Give it water with " + partner.kind.name
	if quest.sea_ending == "" and not in_fight():
		for k in 2: if not k in quest.broken and hero.position.distance_to(world.seaside.post(k)) < 3.2: return "Break the chain"
	if not in_fight():
		if hero.position.distance_to(world.outskirts.foot()) < 1.5: return "Climb up"
		if hero.position.distance_to(world.outskirts.top()) < 1.2: return "Climb down"
	if not in_fight() and _far_places() != "": return _far_places()
	if not in_fight():
		if at_rack(): return "Take the ten weapons"
		if side.offer() != "": return side.offer()
		if _trainer(): return _trainer().label()
	var who := quest.near()
	if who != "" and not in_fight(): return quest.label(who)
	if raid.near() and not in_fight(): return "Talk to " + raid.near().kind.name
	if not in_fight() and _near_camp() >= 0: return "Rest at the camp"
	return ""

## The rack in the village is full until you have what is on it.
func at_rack() -> bool: return hero.position.distance_to(world.village.RACK) < 2.3 and not arms.styles.ALL.keys().all(func(w): return w in hero.weapons)

func _take_arms() -> void:
	var new: Array = arms.styles.ALL.keys()
	new.reverse()                                     # the bag shows the newest first
	for w in new: if not w in hero.weapons: hero.weapons.append(w)
	hero.equip("sword")
	world.village.rack.visible = false
	fx.ring(world.village.RACK + Vector3(0, 1.0, 0), Color("ffe27a"), 2.0)
	sound("end_victory", -9.0, 1.4)
	tell("Ten new weapons! Each one fights its own way. Press I to change gear and read about them.", 7.0)
	save()

## The tunnel, and what you can use in the mountain town.
func _far_places() -> String:
	var town = world.railway
	if world.capital.here(Vector2(hero.position.x, hero.position.z)):
		if hero.position.distance_to(world.Capital.STOP) < 2.4: return "Ride the tram back"
		if won and hero.position.distance_to(world.Capital.WAY) < 3.0: return "Walk out into the world"
		if quest.city_ending == "" and hero.position.distance_to(master.position) < 3.4: return "Fight the Stationmaster" if master.asked else "Talk to the Stationmaster"
		return ""
	if hero.position.distance_to(town.TRAM) < 2.0: return "Ride the tram to the soldiers' city"
	if not town.here(Vector2(hero.position.x, hero.position.z)): return "Walk through the tunnel" if hero.position.distance_to(quest._tunnel()) < 2.6 else ""
	if hero.position.distance_to(town.MOUTH) < 2.0: return "Go back through the tunnel"
	if hero.position.distance_to(town.NOTICE) < 1.9: return "Read the notice"
	if quest.rail_ending == "":
		for k in 3: if not k in quest.coal and hero.position.distance_to(town.COAL[k]) < 2.2: return "Take a load of coal"
		if quest.coal.size() == 3 and quest.stoking <= 0.0 and partner.kind.type == "Ember" and town.by_engine(hero.position): return "Light the engine with " + partner.kind.name
	if quest.rail_ending == "kindled": for p in town.LIFTS: if hero.position.distance_to(p) < 2.2: return "Take the cable car"
	return ""

## Somewhere else, while the screen is dark for a moment.
func travel(to: Vector3, turn: float, note := "") -> void:
	if going.is_empty(): going = {"to": to, "turn": turn, "note": note}

func _arrive() -> void:
	hero.position = going.to
	hero.facing = going.turn
	hero.velocity = Vector3.ZERO
	yaw = hero.facing + PI
	locked = null
	partner.position = world.settle(hero.position + Basis(Vector3.UP, hero.facing) * Vector3(1.1, 0, 0.3), 0.3)[0]
	partner.facing = hero.facing
	world.walker(hero.position)
	if going.note: tell(going.note, 5.0)
	going = {}

func _near_camp() -> int:
	for i in world.CAMPS.size():
		if hero.position.distance_to(world.CAMPS[i]) < 2.2: return i
	return -1

func use() -> bool:
	var what := usable()
	if giant and giant.has_method("use") and giant.use(): return true
	match what:
		"": return false
		"Swap your monsters": open_bag(true, true)
		"Go on":
			var next = speech.rest.pop_front()
			if next is Array: speech.who = next[0]      # somebody else goes on
			speech.text = next[1] if next is Array else next
			speech.time = 60.0 if speech.rest else 7.0
			sound("hover", -10.0)
		"Open the chest":
			for i in world.CHESTS.size():
				if not opened.has(i) and hero.position.distance_to(world.CHESTS[i][0]) < 1.9: _open(i)
		"Talk to Rook":
			if quest.rook_news(): quest.rook_sea()
			elif side.news("rook") != "": side.talk("rook")
			elif quest.passed: speak("Rook", quest.rook_line(), 7.0)
			else:
				duel = "asked"
				talk("Rook", ["I'm Rook, and this is Fizz. The village behind me has trouble enough already.", "Nobody goes in until I know what they're made of. So you two fight the two of us. Tell me when you're ready."])
		"Ask for a rematch":
			duel = "asked"
			speak("Rook", quest.rook_line() + " A rematch? I thought you'd never ask!", 7.0)
		"Accept the duel":
			duel = "on"
			speak("Rook", "Ha! Fizz, soak them!", 2.5)
			sound("round", -4.0)
			rival.begin()
		"Climb up", "Climb down":
			var up := what == "Climb up"
			hero.position = world.outskirts.top() if up else world.outskirts.foot()
			hero.facing = atan2(world.outskirts.TREE.x - hero.position.x, world.outskirts.TREE.z - hero.position.z) + (1.6 if up else PI)
			hero.velocity = Vector3.ZERO
			partner.position = world.settle(hero.position + hero.forward() * 0.9, 0.3)[0]
			yaw = hero.facing + PI
			sound("step_path", -4.0, 0.8)
		"Break the chain":
			for k in 2:
				if k in quest.broken or hero.position.distance_to(world.seaside.post(k)) >= 3.2: continue
				var p: Vector3 = world.seaside.post(k)
				hero.facing = atan2(p.x - hero.position.x, p.z - hero.position.z)
				hero.body.restart("Sword_Attack", 0.1, 1.0, 0.18)
				hero.state = "open"
				hero.timer = 0.0
				hero.velocity = Vector3.ZERO
				quest.break_chain(k)
				fx.burst(p + Vector3(0, 2.0, 0), Color("ffe27a"), 22)
				fx.ring(p + Vector3(0, 1.2, 0), Color("ffe27a"), 2.4)
				sound("attack_scrap", 0.0, 0.7)
				shake(0.2)
				break
		"Take the ten weapons": _take_arms()
		"Rest at the camp":
			camp = _near_camp()
			rest()
			tell("You rest, and the game is saved. The monsters you knocked out have come back.", 5.0)
			save()
		"Walk through the tunnel":
			travel(world.railway.START, -PI / 2, "The mountain railway town" if quest.rail == "none" else "")
			sound("step_path", -4.0, 0.6)
		"Go back through the tunnel":
			travel(quest._tunnel() - Vector3(2.0, 0, 0), -PI / 2)
			sound("step_path", -4.0, 0.6)
		"Ride the tram to the soldiers' city":
			travel(world.Capital.START, PI, "The soldiers' city")
			sound("round", -8.0, 0.8)
		"Walk out into the world":
			sound("step_path", -4.0, 0.6)
			set_out()
		"Ride the tram back":
			travel(world.railway.TRAM, PI / 2)
			sound("round", -8.0, 0.8)
		"Talk to the Stationmaster": quest.meet_master()
		"Fight the Stationmaster":
			master.begin()
			speak("Stationmaster", "Then I'll have to stop you, too.", 3.0)
			sound("round", -2.0, 0.6)
		"Take the cable car":
			var up: bool = hero.position.y < 10.0
			travel(world.railway.LIFTS[1 if up else 0], -PI / 2 if up else 0.0)
			sound("round", -8.0, 0.7)
		"Read the notice": quest.read_notice()
		"Take a load of coal": for k in 3:
			if not k in quest.coal and hero.position.distance_to(world.railway.COAL[k]) < 2.2:
				hero.facing = atan2(world.railway.COAL[k].x - hero.position.x, world.railway.COAL[k].z - hero.position.z)
				hero.body.restart("Interact", 0.12, 1.4)
				hero.state = "open"
				hero.timer = 0.0
				hero.velocity = Vector3.ZERO
				quest.take_coal(k)
				break
		"Look closer":
			quest.learned = true
			talk("You", ["Its stone basin is bone dry, and hot to the touch. It isn't angry. It's thirsty.", "A Tide monster could fill it again."])
			save()
		_:
			if what.begins_with("Give it water"):
				guardian.filling = 0.01
				guardian.notice = 0.0
			elif what.begins_with("Light the engine"): quest.stoking = 0.01
			elif side.use(what): pass
			elif raid.near() and quest.near() == "" and _trainer() == null: raid.talk(raid.near())
			elif _trainer(): _trainer().talk()
			else: quest.talk(quest.near())
	return true

func _open(i: int) -> void:
	opened[i] = true
	var item = world.CHESTS[i][2]
	hero.facing = atan2(world.CHESTS[i][0].x - hero.position.x, world.CHESTS[i][0].z - hero.position.z)
	hero.state = "open"
	hero.timer = 0.0
	hero.velocity = Vector3.ZERO
	hero.body.restart("Interact", 0.12, 1.4)
	sound("confirm", -2.0, 0.8)
	later(0.55, func():
		give_all(item if item is Array else [item])
		fx.ring(world.CHESTS[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
		fx.burst(world.CHESTS[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 16)
		save())

## Several things at once. Food and tonics are named together, gear and finds one after the other.
func give_all(what: Array) -> void:
	var names := {}
	for item in what:
		if not Dex.ITEMS.has(item): continue
		pack.add(item)
		names[item] = names.get(item, 0) + 1
	var big := what.filter(func(item): return not Dex.ITEMS.has(item))
	for i in big.size():
		if i == 0: give(big[0])
		else: later(4.0 * i, give.bind(big[i]))
	if names.is_empty(): return
	var text := ", ".join(names.keys().map(func(n): return Dex.ITEMS[n].name + (" x%d" % names[n] if names[n] > 1 else ""))) + "! Press I and look under Items."
	if big.is_empty():
		sound("end_victory", -9.0, 1.4)
		tell(text, 6.0)
	else: later(4.5 * big.size(), tell.bind(text, 5.0))

## Adds a weapon or an outfit and puts it on.
func give(item: String) -> void:
	if Dex.FINDS.has(item):
		if not item in hero.finds: hero.finds.append(item)
		if item == "flask":
			hero.most += 1
			hero.flasks += 1
		sound("end_victory", -9.0, 1.4)
		tell("%s! %s." % [Dex.FINDS[item].name, Dex.FINDS[item].note], 6.0)
		return
	var about: Dictionary
	if Dex.WEAPONS.has(item):
		if not item in hero.weapons: hero.weapons.append(item)
		about = Dex.WEAPONS[item]
	else:
		if not item in hero.outfits: hero.outfits.append(item)
		about = Dex.OUTFITS[item]
	hero.equip(item)
	sound("end_victory", -9.0, 1.4)
	tell("%s! %s. Press I to change gear." % [about.name, about.note], 6.0)

func rest() -> void:
	vows.rested()
	hero.hp = 100.0
	hero.stamina = 100.0
	hero.flasks = hero.most
	aura.clear()
	locked = null
	for w in wilds:
		if w != rival and w.trainer == null: w.reset()
	raid.rested()
	for s in shots: s.queue_free()
	shots.clear()
	fires.clear()
	delayed.clear()
	spells.clear()
	gifts.clear()
	for t in trainers:
		t.stop()
		t.fresh = true
	pack.clear()
	side.rested(camp == INN)
	sound("heal", -4.0)

func end_duel() -> void:
	var first := not "axe" in hero.weapons
	duel = "won"
	rival.pet.reset()
	rival.pet.out = true
	speak("Rook", "Hah... all right. You two are the real thing." + (" Take my spare axe, and go on in." if first else ""), 6.0)
	sound("end_victory", -5.0)
	_let_in()
	if first: later(1.8, func():
		give("axe")
		save())

func _let_in() -> void:
	quest.passed = true
	world.village.open_gate()
	save()

## Rook helps you up again: losing to him is not a defeat.
func _duel_lost() -> void:
	falling = false
	over = false
	duel = "lost"
	var here := hero.position
	rival.reset()
	hero.position = here
	hero.hp = 50.0
	hero.state = "move"
	hero.safe = 1.0
	hero.velocity = Vector3.ZERO
	hero.body.play("Idle", 0.3)
	for s in shots: s.queue_free()
	shots.clear()
	speak("Rook", "Up you get. You kept coming, and that's what I wanted to see. Go on in. I'll give you a rematch any time." if not quest.passed else "Closer this time! I'm here if you want another go.", 7.0)
	_let_in()

## A trainer helps you up as well.
func _bout_lost() -> void:
	falling = false
	over = false
	bout.helped()
	hero.hp = 50.0
	hero.state = "move"
	hero.safe = 1.0
	hero.velocity = Vector3.ZERO
	hero.body.play("Idle", 0.3)
	for s in shots: s.queue_free()
	shots.clear()

## A night at the inn.
func sleep() -> void:
	camp = INN
	rest()
	tell("You slept well, and the game is saved. The monsters outside have come back.", 5.0)
	save()

func _bed() -> Vector3: return world.CAMPS[camp] if camp < world.CAMPS.size() else BED

## Rook has heard how it ended, and gives you something for it. Then the card at the end shows.
func _told() -> void:
	if quest.city_ending != "" and not won and not finale.on and not more_to_say() and speech.get("time", 0.0) < 4.0 and not over and not in_fight() and master.beaten and world.capital.visible and stats.time > sky_at: finale.begin()
	if quest.sea != "done" or more_to_say() or over: return
	if not hero.finds.any(func(f): return f in ["knot", "lens"]): 
		give("knot" if quest.sea_ending == "freed" else "lens")
		save()

## After a defeat you wake at the last camp and keep what you found.
func wake_up() -> void:
	tricks.clear()
	claws.clear()
	if giant: return try_giant()
	over = false
	if duel == "on": duel = "asked"
	rival.reset()
	rest()
	hero.position = _bed() + Vector3(1.4, 0, 0.6)
	hero.state = "move"
	hero.velocity = Vector3.ZERO
	hero.safe = 1.0
	hero.body.play("Idle", 0.0)
	partner.position = hero.position + Vector3(1.0, 0, 0.6)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## A fight with one of the giants (the same one again if none is named), on a field of its own and with good gear. Nothing of it is saved, and your game stays as it was.
## "yard" is the monsters of Act 2 instead, the nine workers or those of one city at a time, "mercy" a visit to the city of Mercy, "fellows" the trainers of Act 2, and "journey" the cities of Acts 2 to 4 with the ways between them.
## city: the place of places.gd whose giant it is; then it is fought there, with what you have.
func try_giant(which := "", city := "") -> void:
	if which == "" and giant:
		which = giant.species
		if giant.get("city"): city = giant.city
	if not (abroad and (which in ["journey", "mercy", "opening"] or city != "")):
		file = ""
		abroad = false
	over = false
	finished = false
	started = true
	paused = false
	if which == "": which = giant.species if giant else "ladeira"
	spells.clear()
	gifts.clear()
	if giant: giant.leave()
	world.field.torn = which == "vao"
	giant = Giants[which].new()
	giant.game = self
	if city != "": giant.city = city
	add_child(giant)
	if bot == null: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	sound("confirm", -6.0)

## Out of the dome, or on from where you were outside it: into a place of the journey, with all you have.
func set_out(to := "", again := false) -> void:
	var J = Giants["journey"]
	abroad = true
	if to == "": to = J.Places.ALL.keys()[0]
	if to != "mercy": J.key = to
	if not again: J.rested = ""
	J.from_end = false
	try_giant("mercy" if to == "mercy" else "journey")

## A giant has been beaten in its city. You stand there again, and it sleeps.
func giant_down() -> void:
	var J = Giants["journey"]
	if J.choice != "":               # it was the last fight before an ending
		var how: String = J.choice
		J.key = giant.city
		J.beside = J.Arena.near(giant.city)
		try_giant("journey")
		return giant.finish(how, true)
	if giant.species in vows.BOSSES.values():      # one of the fights of the two stories
		var fight: String = giant.species
		J.key = giant.city
		J.beside = vows.spot
		try_giant("journey")
		vows.felled(fight)
		return
	var who: String = J.Arena.about(giant.city).who
	J.settled.append(who)
	var aside: bool = giant.city == "mercy"
	if not aside: J.key = giant.city
	J.beside = J.Arena.near(giant.city)
	try_giant("mercy" if aside else "journey")
	for m in partner.team: partner.xp[m] = partner.xp.get(m, 0.0) + Dex.step_up(partner.level(m))
	tell("%s sleeps. Your monsters learned a great deal." % J.NAMED[who], 6.0)
	save()
	# what becomes of its aspect: tree.gd asks as soon as you can see the city again

## Back through the gate into the soldiers' city.
func come_home() -> void:
	if giant == null or not abroad: return
	giant.leave()
	giant = null
	abroad = false
	dark = 1.0
	travel(world.Capital.WAY + Vector3(0, 0, -3), PI)
	save()

## The opening is over: out of the hero's village and into the ruins, where the way through the dome begins.
func leave_home() -> void:
	giant.leave()
	giant = null
	abroad = false
	dark = 1.0
	hero.hp = 100.0
	travel(Vector3(world.path_x(19.0), 0, 19.0), PI)
	speak("You", "I walked until it was light. There are ruins ahead, and a path that leads north.", 8.0)
	save()

func open_bag(on: bool, with_keeper := false) -> void:
	if on and (not started or over or paused): return
	looking = on
	keeper = on and with_keeper
	if keeper: hero.facing += 2.2          # so that Tamsin stands beside you, not before you
	if not on: save()
	bag.queue_redraw()                # it draws nothing once closed, so wipe the last picture
	locked = null if on else locked
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	sound("confirm" if on else "cancel", -8.0)
	if on:
		bag.opened()
		partner.position = world.settle(hero.position + Basis(Vector3.UP, hero.facing) * Vector3(0.95, 0, 0.25), 0.3)[0]
		partner.facing = hero.facing
		hero.body.play("Idle", 0.2)

func win() -> void:
	over = true
	finished = true
	partner.body.hop = 1.4
	sound("end_victory", -4.0)
	_free_mouse()
	save()

func lose() -> void:
	over = true
	aura.ruin()
	if duel == "on":
		falling = true
		later(1.9, _duel_lost)
		return
	if bout:
		falling = true
		later(1.9, _bout_lost)
		return
	later(1.6, _free_mouse)
	sound("end_defeat", -4.0)

# ---- saving ------------------------------------------------------------
## The game saves by itself whenever something is won, found or decided. You start again where you last rested.
func save() -> void:
	if bot or not started or file == "": return
	var f := FileAccess.open(file, FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"version": 1, "camp": camp, "team": partner.team, "box": partner.box, "xp": partner.xp, "out": partner.species, "weapons": hero.weapons, "outfits": hero.outfits, "weapon": hero.weapon, "outfit": hero.outfit, "most": hero.most, "finds": hero.finds, "charm": hero.charm,
		"opened": opened.keys(), "duel": "asked" if duel == "on" else duel, "passed": quest.passed, "step": quest.step, "ending": quest.ending, "learned": quest.learned, "met": quest.met, "won": won, "dome": true, "sea": quest.sea, "sea_ending": quest.sea_ending, "by_sea": quest.by_sea, "broken": quest.broken, "burnt": world.towers.cleared, "raid": raid.keep(),
		"opening": Opening.kept(), "journey": giant.keep() if abroad and giant else Giants["journey"].kept(""), "move": moves.ready, "rail": quest.rail, "rail_ending": quest.rail_ending, "coal": quest.coal, "city": quest.city, "city_ending": quest.city_ending, "tree": tree.keep(), "vows": vows.keep(), "items": pack.count, "side": {"step": side.step, "count": side.count, "tram": side.station.keep()}, "trainers": trainers.filter(func(t): return t.beaten).map(func(t): return t.id),
		"time": stats.time, "beaten": stats.beaten, "caught": stats.caught, "sneaks": stats.sneaks, "dodges": stats.dodges}))

func _read_save() -> Dictionary:
	if file == "" or not FileAccess.file_exists(file): return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not d is Dictionary: return {}
	for old in Dex.NOW:                       # a save from before some monsters were replaced
		for k in ["team", "box"]:
			if d.get(k) is Array: d[k] = d[k].map(func(m): return Dex.NOW[old] if m == old else m)
		if d.get("out") == old: d.out = Dex.NOW[old]
		if d.get("xp") is Dictionary and d.xp.has(old):
			d.xp[Dex.NOW[old]] = maxf(d.xp.get(Dex.NOW[old], 0.0), d.xp[old])
			d.xp.erase(old)
	if not d.has("sea"):                      # a save from before the seaside
		d.merge({"sea": "none", "sea_ending": "", "by_sea": false, "broken": [], "finds": []})
		d.won = false
		if d.get("camp", 0) == 2: d.camp = INN
	return d if d.get("version", 0) == 1 and d.get("team") is Array and not d.team.is_empty() and d.team.all(func(m): return Dex.MONSTERS.has(m)) else {}

func _load(d: Dictionary) -> void:
	camp = int(d.camp) if int(d.camp) in range(world.CAMPS.size()) else INN
	for m in d.team: if not partner.has(m): partner.join(m)
	partner.team = d.team.duplicate()
	partner.box = d.box.duplicate()
	partner.xp = d.xp.duplicate()
	partner.swap = 0.0
	partner.call_out(d.out)
	partner.swap = 0.0
	hero.weapons = d.weapons.duplicate()
	hero.outfits = d.outfits.duplicate()
	world.village.rack.visible = not arms.styles.ALL.keys().all(func(w): return w in hero.weapons)
	hero.equip(d.weapon)
	hero.equip(d.outfit)
	hero.most = int(d.most)
	hero.flasks = hero.most
	hero.charm = d.charm
	hero.finds = d.finds.duplicate()
	for i in d.opened: opened[int(i)] = true
	duel = d.duel
	quest.passed = d.passed
	quest.step = d.step
	quest.ending = d.ending
	quest.learned = d.learned
	quest.met = d.met.duplicate()
	won = d.won
	for k in ["time", "beaten", "caught", "sneaks", "dodges"]: stats[k] = d[k]
	if quest.passed: world.village.open_gate()
	if quest.step == "thanked": world.light_beacon()
	quest.sea = d.sea
	quest.sea_ending = d.sea_ending
	quest.by_sea = d.by_sea
	quest.broken = d.broken.map(func(k): return int(k))
	for i in d.get("items", {}): if Dex.ITEMS.has(i): pack.count[i] = int(d.items[i])
	side.load_from(d.get("side", {}))
	for t in trainers: t.beaten = t.id in d.get("trainers", [])
	if quest.by_sea: quest.move_rook()
	raid.load_from(d.get("raid", {}))
	quest.rail = d.get("rail", "none")
	quest.rail_ending = d.get("rail_ending", "")
	quest.coal = d.get("coal", []).map(func(k): return int(k))
	if not d.has("rail"): won = false          # a save from before the mountain town
	world.railway.look_in(quest.rail_ending)
	if quest.rail_ending == "kindled":
		stoker.give_back()
		stoker.position = stoker.home
	elif quest.rail_ending == "beaten":
		stoker.out = true
		stoker.visible = false
	tree.load_from(d.get("tree", {}))
	vows.load_from(d.get("vows", {}))
	quest.city = d.get("city", "none")
	quest.city_ending = d.get("city_ending", "")
	if not d.has("dome"): won = false          # a save from before the end with the dome
	master.asked = quest.city == "asked"
	if quest.city_ending != "": master.kneel()
	if d.get("burnt", false): world.towers.burn()
	for k in 2: if k in quest.broken or quest.sea_ending != "": world.seaside.snap(k)
	if quest.sea_ending == "freed":
		crab.set_free()
		world.seaside.shine()
	elif quest.sea_ending == "beaten":
		crab.out = true
		crab.visible = false
	if quest.ending != "":
		world.village.flow(true)
		if quest.ending == "calmed":
			guardian.calm_down()
			guardian.position = guardian.home
		else:
			guardian.out = true
			guardian.visible = false
	hero.position = _bed() + Vector3(1.4, 0, 0.6)
	hero.facing = PI
	partner.position = hero.position + Vector3(1.0, 0, 0.6)
	yaw = 0.0

func _free_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ---- input -------------------------------------------------------------
func _idle() -> Dictionary:
	return {"move": Vector3.ZERO, "sprint": false, "crouch": false, "dodge": false, "attack": false, "heavy": false, "heavy_held": false, "heal": false, "eat": false, "partner": false, "lock": false, "use": false, "swap": -1, "move_": false}

func _read() -> Dictionary:
	var i := _idle()
	var m := Input.get_vector("left", "right", "up", "down")
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() > 0.2: m = stick.limit_length(1.0)
	i.move = Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.y)
	i.sprint = Input.is_action_pressed("sprint")
	i.heavy_held = Input.is_action_pressed("heavy")
	for k in 5:
		if Input.is_action_just_pressed(["one", "two", "three", "four", "five"][k]): i.swap = k
	if Input.is_action_just_pressed("next"): i.swap = (partner.team.find(partner.species) + 1) % partner.team.size()
	for a in ["crouch", "dodge", "attack", "heavy", "heal", "eat", "partner", "lock", "use"]: i[a] = Input.is_action_just_pressed(a)
	i.move_ = Input.is_action_just_pressed("guardian")
	if Input.is_action_just_pressed("other"): moves.next()
	return i

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.0030 * Options.now.mouse
		pitch = clampf(pitch + e.relative.y * 0.0024 * Options.now.mouse * (-1.0 if Options.now.upside else 1.0), -0.15, 1.1)
		resting = 0.0
	elif grove.mode != "": grove.input(e)
	elif sure: _answer(e)
	elif desk.takes(e): pass
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_B or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.trial.has_point(e.position)): try_giant("ladeira")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_G or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.trial_two.has_point(e.position)): try_giant("vao")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_V or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.nine.has_point(e.position)): try_giant("yard")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_M or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.town.has_point(e.position)): try_giant("mercy")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_T or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.eight.has_point(e.position)): try_giant("fellows")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_L or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.last.has_point(e.position)): try_giant("alfim")
	elif giant == null and not started and (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_C or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hud.journey.has_point(e.position)): try_giant("journey")
	elif giant and giant.species in ["yard", "fellows", "journey", "mercy"] and not abroad and not looking and not paused and not over and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_V: giant.onward()
	elif giant and giant.has_method("following") and giant.city == "" and not paused and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_V: try_giant(giant.following())
	elif giant and (paused or over) and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_B:
		save()
		get_tree().reload_current_scene()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_N and can_restart(): ask_new()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not looking and can_restart() and hud.anew.has_point(e.position): ask_new()
	elif looking:
		if e.is_action_pressed("tree") or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y:
			open_bag(false)
			if not tree.before_seed(): grove.open("tree")
		elif e.is_action_pressed("bag") or e.is_action_pressed("ui_cancel"): open_bag(false)
		else: bag.input(e)
	elif e.is_action_pressed("bag"): open_bag(true)
	elif e.is_action_pressed("tree"):
		if not tree.before_seed(): grove.open("tree")
	elif e is InputEventMouseButton and e.pressed and not over:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(zoom - 0.25, 2.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(zoom + 0.25, 5.0)
		elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			paused = false
			desk.queue_redraw()
			begin()
	elif e.is_action_pressed("start") and not started:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		begin()
	elif finished and giant == null and e.is_action_pressed("start"):      # stay and look around
		over = false
		finished = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e.is_action_pressed("again") and over and not falling:
		get_viewport().set_input_as_handled()
		if finished and giant == null:
			ask_new()
		else: wake_up()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE: _pause()
		if e.keycode == KEY_F3:
			Options.put("calm", not trim.calm)
			tell("No streaks on heavy blows now. F3 brings them back." if trim.calm else "Heavy blows streak again. F3 turns it off.")
		if e.keycode == KEY_F2:
			trim.choose(not trim.light)
			tell("Light mode: draws less, runs faster." if trim.light else "Full graphics.", 3.0)

## A new game can be asked for on the title, in the pause, in the bag and after a fall.
func can_restart() -> bool: return (giant == null or abroad) and (paused or looking or over and not falling) if started else not saved.is_empty()

func ask_new() -> void:
	if looking: open_bag(false)
	if not over: _pause()
	sure = true
	sound("hover", -8.0)
	hud.queue_redraw()

func _answer(e: InputEvent) -> void:
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var key: int = e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
	if key == KEY_Y or click and hud.yes.has_point(e.position): new_game()
	elif key in [KEY_N, KEY_ESCAPE] or click and hud.no.has_point(e.position):
		sure = false
		sound("hover", -8.0)

## Everything from the start. The old game is kept beside the new one, in case it was a mistake.
func new_game() -> void:
	if file != "" and FileAccess.file_exists(file): DirAccess.rename_absolute(ProjectSettings.globalize_path(file), ProjectSettings.globalize_path(file.get_basename() + "_before.json"))
	get_tree().reload_current_scene()

## at_ruins: without the opening, for the scripts in check/.
func begin(at_ruins := false) -> void:
	if started: return
	Opening.load_from(saved.get("opening", {"chapter": "done"}) if at_ruins or bot or not saved.is_empty() else {})
	if not saved.is_empty() and bot == null: _load(saved)
	moves.start(saved.get("move", ""))
	started = true
	sound("confirm", -6.0)
	var j: Dictionary = saved.get("journey", {})
	if bot == null or file != "": Giants["journey"].load_from(j)
	if j.get("at", "") != "": set_out(j.at, true)
	if Opening.chapter != "done":
		abroad = true
		try_giant("opening")

# ---- the loop ----------------------------------------------------------
func _process(dt: float) -> void:
	if desk.page != "": desk.tick(dt)
	elif paused:
		hud.queue_redraw()
		desk.queue_redraw()
	elif grove.mode != "": grove.wait(minf(dt, 0.05))
	elif looking: _browse(minf(dt, 0.05))
	else: step(minf(dt, 0.05))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not over and not looking and grove.mode == "": _pause()

func _pause() -> void:
	paused = started and not over
	desk.at = 0
	_free_mouse()

## The bag is open: everything waits while the camera looks at the two of you.
func _browse(dt: float) -> void:
	clock += dt
	hero.body.animate(dt)
	hero.bubble.visible = false
	hero.body.rotation.y = hero.facing
	partner.body.walk = 0.0
	partner.body.wind = 0.0
	partner.body.strike = 0.0
	partner.body.animate(dt)
	partner.rotation.y = partner.facing
	partner.swap = 0.0
	fx.tick(dt)
	var at: Vector3 = hero.position + Vector3(0, 0.95, 0) + Basis(Vector3.UP, hero.facing) * Vector3(0.40, 0, 0)
	var eye: Vector3 = at + hero.forward() * 3.7 + Vector3(0, 0.35, 0)
	var k := 1.0 - exp(-9.0 * dt)
	cam.position = cam.position.lerp(eye, k)
	cam.look_at(at)
	world.see_through(cam.position, at, dt)
	hud.queue_redraw()
	bag.queue_redraw()

func step(real: float) -> void:
	clock += real
	still = maxf(still - real, 0.0)
	slow = maxf(slow - real, 0.0)
	for m in [speech, toast]:
		if m.has("time"): m.time -= real
	red = maxf(red - real * 2.2, 0.0)
	wobble = maxf(wobble - real * 1.3, 0.0)
	kick = kick.lerp(Vector3.ZERO, 1.0 - exp(-11.0 * real))
	flash = maxf(flash - real * 6.0, 0.0)
	punch = maxf(punch - real * 5.0, 0.0)
	dark = move_toward(dark, 1.0 if going else 0.0, real * (3.5 if going else 1.8))
	if going and dark >= 1.0: _arrive()
	finale.tick(real)
	var dt := 0.0 if still > 0.0 else real * (0.3 if slow > 0.0 else 1.0)
	if still > 0.0: owed = minf(owed + real, 0.12)
	elif owed > 0.0 and slow <= 0.0:      # the fight catches up, so that the pause does not cost the combo its beat
		dt += minf(real * 0.5, owed)
		owed = maxf(owed - real * 0.5, 0.0)
	strokes.tick(real)
	var i := _idle()
	if started and not over and going.is_empty() and dark < 0.5 and (bot or stats.time > 0.15): i = bot.call(self) if bot else _read()
	if giant and giant.filming():
		var go_on: bool = i.use
		i = giant.acts(_idle()) if giant.has_method("acts") else _idle()
		if giant.species == "opening": i.use = go_on
	if finale.on: i = finale.intent(_idle())
	# a press during a freeze must not be lost
	if dt == 0.0:
		for k in ["attack", "dodge", "heal", "eat", "crouch", "partner", "use", "move_"]: intent[k] = intent[k] or i[k]
		intent.heavy_held = i.heavy_held
	else:
		if still <= 0.0 and intent.get("kept", false):
			for k in ["attack", "dodge", "heal", "eat", "crouch", "partner", "use", "move_"]: i[k] = i[k] or intent[k]
		intent = i
	intent.kept = dt == 0.0
	if i.lock: _lock()
	if dt > 0.0:
		if intent.partner: partner.ask()
		if intent.swap >= 0 and intent.swap < partner.team.size(): partner.call_out(partner.team[intent.swap])
		for d in delayed.duplicate():
			d[0] -= dt
			if d[0] <= 0.0:
				delayed.erase(d)
				d[1].call()
		hero.tick(dt)
		moves.tick(dt)
		gifts.tick(dt)
		aura.tick(dt)
		arms.tick(dt)
		tree.tick(dt)
		spells.tick(dt)
		vows.tick(dt)
		partner.tick(dt)
		for w in wilds: w.tick(dt)
		claws.tick(dt)
		if giant: giant.tick(dt)
		raid.tick(dt)
		tricks.tick(dt)
		for t in trainers: t.tick(dt)
		pack.tick(dt)
		side.tick(dt)
		_burning(dt)
		for s in shots.duplicate():
			if not s.tick(dt):
				shots.erase(s)
				s.queue_free()
		if started and not over:
			stats.time += dt
			quest.tick()
			_told()
			_fill(dt)
			_stoke(dt)
			if duel == "on" and hero.position.distance_to(rival.position) > 24.0:
				duel = "asked"
				rival.reset()
				speak("Rook", "Running? I'll be here when you're ready.", 4.0)
	aura.age(real)
	fx.tick(maxf(dt, real * 0.15))
	world.walker(hero.position)
	for k in world.lids.size(): world.lids[k].rotation.x = lerpf(world.lids[k].rotation.x, -1.9 if opened.has(k) else 0.0, 1.0 - exp(-5.0 * real))
	if world.seaside.visible: world.seaside.animate(real)
	if world.capital.visible:
		world.capital.halted = master.on or finale.on
		if won: world.capital.shatter(1.0)
		world.capital.look_in(quest.settled(), stats.time < 1.0 or dark > 0.5)
		world.capital.live(real, [hero.position, partner.position])
	if world.railway.visible: world.railway.live(real)
	if world.willow.visible: world.willow.live(real, hero.position)
	if world.place: world.place.live(real, hero.position)
	if world.road.visible: world.road.animate(real)
	else: world.village.animate(real, hero.position)
	if world.outskirts.visible:
		world.outskirts.home_for(partner.box, Dex.MONSTERS)
		world.outskirts.live(real, hero.position)
	if speech.get("time", 0.0) > 0.0 and speech.rest and (in_fight() or not _hears()):
		speech.time = 0.0
		if speech.who in ["Alvor", "Sachi"]: vows.cut()
	_tips()
	trim.tick(real)
	_follow(real)
	hud.queue_redraw()

## Whoever is talking to you is still close by.
func _hears() -> bool:
	if speech.who == "You" or vows.hears(speech.who): return true
	if giant and giant.get("lost") and giant.lost.hears(speech.who): return true
	if giant and giant.has_method("hears"): return giant.hears(speech.who)
	if speech.who == "Stationmaster": return hero.position.distance_to(master.position) < 14.0
	for t in trainers: if t.about.name == speech.who and hero.position.distance_to(t.position) < 7.0: return true
	for w in raid.crew: if w.kind.name == speech.who and hero.position.distance_to(w.position) < 9.0: return true
	if speech.who != "Rook" and not world.village.people.has(speech.who.to_lower()): return false
	var p: Vector3 = rival.position if speech.who == "Rook" else world.village.people[speech.who.to_lower()].position
	return hero.position.distance_to(p) < 7.0

## Your Tide monster fills the guardian's fountain. It takes a moment, and you have to stay.
func _fill(dt: float) -> void:
	if guardian.filling <= 0.0: return
	if partner.kind.type != "Tide" or not guardian.upset() or hero.position.distance_to(guardian.position) > 6.0:
		guardian.filling = 0.0
		return
	guardian.filling += dt / 3.0
	partner.target = guardian
	var d: Vector3 = guardian.position - partner.position
	partner.facing = lerp_angle(partner.facing, atan2(d.x, d.z), 1.0 - exp(-8.0 * dt))
	partner.body.strike = 0.6
	fx.rope(partner.position + Vector3(0, 0.8, 0), guardian.position + Vector3(0, 2.9, 0), Color("7fdcf2"))
	if fmod(clock, 0.16) < dt: fx.spray(guardian.position + Vector3(randf_range(-0.5, 0.5), 2.8, randf_range(-0.5, 0.5)), Vector3(0, -1, 0), "Tide", 0.10)
	if fmod(clock, 0.6) < dt: sound("step_water", -6.0)
	if guardian.filling >= 1.0:
		guardian.filling = 0.0
		partner.gain(guardian.worth())
		guardian.calm_down()
		quest.end("calmed")

## Your Ember monster lights the old engine. That takes a moment too, and Mapinguard must not be after you.
func _stoke(dt: float) -> void:
	if quest.stoking <= 0.0: return
	if partner.kind.type != "Ember" or stoker.fighting() or not world.railway.by_engine(hero.position):
		quest.stoking = 0.0
		return
	quest.stoking += dt / 3.5
	var p: Vector3 = world.railway.fire.global_position
	var d := p - partner.position
	partner.facing = lerp_angle(partner.facing, atan2(d.x, d.z), 1.0 - exp(-8.0 * dt))
	partner.body.strike = 0.6
	if fmod(clock, 0.10) < dt: fx.burst(partner.position.lerp(p, randf()) + Vector3(0, 0.7, 0), Color("ffb04a") if randf() < 0.6 else Color("ff6a2a"), 3, 1.6, 0.10)
	if fmod(clock, 0.6) < dt: sound("tile_ignite", -8.0, 0.8)
	if quest.stoking >= 1.0:
		quest.stoking = 0.0
		fx.ring(p, Color("ffb04a"), 4.0)
		fx.burst(p, Color("ffb04a"), 26, 6.0, 0.16)
		sound("round", 0.0, 0.5)
		shake(0.3)
		quest.rail_end("kindled")

func _lock() -> void:
	if locked:
		locked = null
		return
	var ahead := Vector3(-sin(yaw), 0, -cos(yaw))
	var best := 99.0
	for w in wilds:
		var d: Vector3 = w.position - hero.position
		d.y = 0
		var s := d.length() + 6.0 * absf(ahead.angle_to(d))
		if w.alive() and d.length() < (15.0 if giant == null else 28.0) and s < best:
			best = s
			locked = w

const TIPS := {"atrilebre": "It runs past you three times, and gets hotter. Then it is out of breath.", "lunaleia": "Look at the water in her. When it is high, a wave comes: roll through it.", "sapatuba": "The notes run along the ground. Roll through each one.", "louvanoiva": "She has tied you to her. Strike her before she draws the ribbon in!", "abeluz": "One cell of the comb stays dark. Stand there.", "leossada": "Its roots run in three lines. Stand between them.", "hipojardim": "It is breathing in. Run the other way!", "coruronda": "The light goes round once. Roll through it.", "morcelata": "It flies past you, and then it comes back.", "jacorte": "It bites where you stand. Keep moving.", "elefenda": "Watch for the holes in the air: the trunk comes out of them.",
	"matreira": "Three of her run at you. Only the red path is true.", "miragem": "When it is gone, it is behind you. Roll before the circle fills.",
	"camaleobo": "The crowns fly back to him the way they came.", "abutrono": "When he tells you to kneel, sneak (C).", "medulustre": "When its shadow stops walking, get out from under it.", "morsorvete": "The ice is slippery. Fight him where it is dry.", "naufraguim": "The hook comes back from behind you.", "cabadalo": "First away from the bell, then close to it. And when it is silent, do not move.", "trilobo": "It leaps once, and its past leaps twice more.", "renaufragio": "Let it run past you. It gets stuck.", "unissono": "It claps where you stand. Keep walking, and roll through its voices.", "alvorada": "The rays go round once. When the eyes on her wings open, turn your back.",
	"tabuleira": "Her oil burns on where it lands. Fight her where the ground is dry.", "varalti": "Step out of the way before the washing line runs out.", "mordogosta": "Each small lobster falls to one swing.", "guaxinistro": "Stay out of the green puddles. The poison lasts.",
	"acendelume": "The lamps burst in order. Run to where the first one was.", "ratola": "One of the hats trembles. Hit that one!", "raposiris": "There is room between the colours.", "postigo": "Three knocks. Then look behind you.", "fotocorvo": "Turn your back to the camera, or roll. And mind your own picture.",
	"asc_common": "His arm drags him straight at you. Step aside, and strike when he lands.", "asc_seer": "Her eyes burn in order, from one side to the other. Go the other way.", "asc_brute": "Let it charge into a wall. After the stomp, roll through the ring.", "res_common": "The lance reaches far, but only straight ahead.", "res_engineer": "Three doors shut, one after the other. Do not stop between them.", "res_elite": "Stand still between the two lights, then leave before the third.", "ovigia": "It looks twice. Move after the first beam.", "con_common": "The second stars fly through the gaps of the first.", "con_singer": "Her song heals the others. Silence her first!", "con_veiled": "When it calls you closer, do go closer.",
	"stag": "The maul is slow. Step aside, and strike before it comes up again.", "peacock": "Two quick cuts, or one long dash. Roll through it.", "moth": "The glaive reaches all the way round. Stay well away until it has passed.",
	"conductor": "The punch snaps shut in front. Step to the side, then strike.", "postman": "Three postmarks, one after the other, straight ahead. Stand beside them.", "guard": "The sign stops blows from the front. Go around it, or let it run into a wall.",
	"parcoil": "Its shell blocks the front. Go around it, or hit it while it throws.", "reeleon": "Its reel comes back. Look out for it twice.", "candelhart": "It leaves burning candles behind. Let it charge into a wall.", "delfang": "Its flames stay where it lands. Roll well away.",
	"beakerbill": "Its brew makes the ground slippery. Fight it where it's dry.", "bellopus": "After its big sweep it's dizzy. Wait for it.", "barbotter": "The coals spread. Up close you can step between them.", "boilpup": "It rams far, and ends in a cloud of steam.", "flukejaw": "Make it miss, and its anchor gets stuck.",
	"umisento": "Roll through the wave. Up close, mind the tub.", "shenmira": "Only one of them is real. The real one has a shadow.", "pharnacle": "When its claw is stuck in the planks, hit it hard.", "stationmaster": "When the golden hand sweeps round him, roll through it.", "mapinguard": "When the oven in its belly opens, step beside the flames and strike it."}

func _tips() -> void:
	tip = ""
	if hero.in_reach():
		tip = "You have one throw. Leave it, and it runs off."
		return
	if giant:
		tip = giant.tip()
		return
	for w in wilds:
		var d: float = w.position.distance_to(hero.position)
		if not w.alive(): continue
		if w.fighting() and w.get("foe") == partner and partner.part() < 0.35 and partner.alive(): tip = "%s can't take much more. Press 1 to 5 to swap." % partner.kind.name
		if w.napping() and d < 9.0: tip = "It's asleep. Sneak (C) past it, or up to it for a sneak attack."
		elif after_you(w) and d < 10.0 and TIPS.has(w.species) and w.get("ghost_of") == null: tip = TIPS[w.species]
	if guardian.upset() and not guardian.friend and quest.step == "asked" and hero.position.distance_to(guardian.position) < 11.0: tip = "Stay close to it..." if guardian.filling > 0.0 else ("Go closer, slowly. It lets you." if hero.crouched else "It's watching you. Sneak (C) to come closer without a fight.")
	if crab.alive() and not in_fight() and crab._there(hero.position): tip = "It doesn't mind you." if hero.crouched else "Pharnacle is watching the pier. Sneak (C), or it takes you for a soldier."
	if duel != "on" and in_fight() and hero.position.distance_to(rival.position) < 7.0: tip = "Rook won't talk while something is after you. Deal with it first."
	if tip == "" and raid.on and raid.side == "" and hero.position.distance_to(raid.CENTER) < 22.0: tip = "They don't mind you yet. Hit one side and the other helps you, or slip past."
	if tip == "" and world.towers.at_brambles(hero.position): tip = "Brambles block the ramp. E: %s burns them away." % partner.kind.name if partner.kind.type == "Ember" else "Brambles block the ramp. An Ember monster could burn them."
	if world.railway.visible and quest.rail_ending == "":
		if stoker.alive() and not in_fight() and stoker._there(hero.position) and hero.position.distance_to(stoker.position) < 15.0: tip = "Stay beside the engine..." if quest.stoking > 0.0 else "It doesn't hear you." if hero.crouched else "Mapinguard guards the engine. Sneak (C), or it comes for you."
		if quest.coal.size() == 3 and world.railway.by_engine(hero.position) and partner.kind.type != "Ember": tip = "The coal is in. Bring out an Ember monster to light it."
	if world.railway.visible and quest.rail_ending != "kindled" and tip == "": for p in world.railway.LIFTS: if hero.position.distance_to(p) < 3.0: tip = "The cable car stands still. Nothing pulls it without a fire."
	if world.capital.visible and tip == "" and quest.city == "none" and hero.position.distance_to(world.Capital.AT + Vector3(0, 0, 47)) < 9.0:
		tip = "The gate is shut. A clock hangs on it for each guardian: %d of 3 go." % quest.settled().count(true)
	if master.fighting() and master.move == "rewind" and master.state == "wind": tip = "He turns back his clock and heals! Stop him with a heavy swing."
	if tip == "" and stats.time < 7.0: tip = "Follow the path. Tall grass hides you while you sneak (C)."

func _follow(dt: float) -> void:
	var look := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if look.length() > 0.2 and started and bot == null:
		yaw -= look.x * 2.8 * dt * Options.now.stick
		resting = 0.0
		pitch = clampf(pitch + look.y * 1.8 * dt * Options.now.stick * (-1.0 if Options.now.upside else 1.0), -0.15, 1.1)
	if locked:
		if not locked.alive() or locked.position.distance_to(hero.position) > (18.0 if giant == null else 30.0): locked = null
		else:
			var d: Vector3 = hero.position - locked.position
			yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-7.0 * dt))
			pitch = lerpf(pitch, 0.20, 1.0 - exp(-4.0 * dt))
	resting += dt
	if not locked and resting > 1.0 and hero.state == "move" and hero.velocity.length() > 2.5:      # it swings round behind you when you walk to the side
		var turn := wrapf(hero.facing + PI - yaw, -PI, PI)
		if absf(turn) < 2.3: yaw += turn * 0.9 * dt
	wide = move_toward(wide, 1.0 if in_fight() else 0.0, dt * 1.4)
	var w := smoothstep(0.0, 1.0, wide)
	var tilt := pitch + 0.10 * w
	var far := zoom + (2.6 if guardian.fighting() or crab.fighting() or stoker.fighting() or master.fighting() else 0.7) * w
	if giant: far += giant.room() * w
	low = move_toward(low, 1.10 if hero.crouched else 1.45, dt * 1.6)
	var at := hero.position + Vector3(0, low, 0) + Basis(Vector3.UP, yaw) * Vector3(lerpf(0.55, 1.0, w), 0, 0)
	var back := Vector3(sin(yaw) * cos(tilt), sin(tilt), cos(yaw) * cos(tilt))
	if giant: far = giant.space(at, back, far, dt)
	var p := at + back * far
	if world.place == null: p.y = maxf(p.y, 0.35)
	if world.willow.here(Vector2(p.x, p.z)): p.y = maxf(p.y, minf(world.height(Vector2(p.x, p.z)), hero.position.y) + 0.4)
	if world.place: p.y = maxf(p.y, minf(world.height(Vector2(p.x, p.z)), hero.position.y) + 0.4)
	if world.hill.here(Vector2(p.x, p.z)) or world.railway.here(Vector2(p.x, p.z)): p.y = maxf(p.y, world.height(Vector2(p.x, p.z)) + 0.4)
	cam.far = world.sight + 3.0
	world.see_through(p, hero.position + Vector3(0, 1.0, 0), dt)
	guardian.veil(p, hero.position + Vector3(0, 1.0, 0), dt)
	var t := clock * 460.0      # smooth noise: it sways hard, and does not flicker
	var jolt := cam.basis * Vector3(tremor.get_noise_2d(t, 0.0), tremor.get_noise_2d(t, 90.0), 0) * wobble * 0.62
	cam.position = p + jolt + kick
	cam.look_at(at + jolt * 0.4 + kick * 0.5 + (Vector3(0, giant.lift() * w, 0) if giant else Vector3.ZERO))
	cam.rotate_object_local(Vector3.BACK, tremor.get_noise_2d(t, 180.0) * wobble * 0.11)
	cam.fov = VIEW - 4.0 * punch
	if giant:
		if giant.room() > 0.0: cam.fov += 8.0 * w
		if giant.filming(): giant.film(cam, jolt)
	if finale.filming(): finale.film(cam, jolt)
