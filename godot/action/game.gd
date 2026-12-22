extends Node3D
## Real-time test: cross the ruins to the beacon, fighting, catching or avoiding what lives there.

const World := preload("res://action/world.gd")
const Hero := preload("res://action/hero.gd")
const Partner := preload("res://action/partner.gd")
const Wild := preload("res://action/wild.gd")
const Fx := preload("res://action/fx.gd")
const Hud := preload("res://action/hud.gd")
const Bag := preload("res://action/bag.gd")
const Rival := preload("res://action/rival.gd")
const Dex := preload("res://action/dex.gd")
const KEYS := {"up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "sprint": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL],
	"dodge": [KEY_SPACE], "heal": [KEY_Q], "partner": [KEY_E], "lock": [KEY_TAB], "attack": [KEY_J], "heavy": [KEY_K], "start": [KEY_ENTER], "again": [KEY_R], "use": [KEY_F], "bag": [KEY_I], "one": [KEY_1], "two": [KEY_2], "three": [KEY_3], "four": [KEY_4], "five": [KEY_5], "next": [KEY_X]}
const CLICKS := {"attack": MOUSE_BUTTON_LEFT, "heavy": MOUSE_BUTTON_RIGHT, "lock": MOUSE_BUTTON_MIDDLE}
const PAD := {"attack": JOY_BUTTON_X, "heavy": JOY_BUTTON_Y, "dodge": JOY_BUTTON_B, "sprint": JOY_BUTTON_RIGHT_SHOULDER, "crouch": JOY_BUTTON_LEFT_STICK, "partner": JOY_BUTTON_LEFT_SHOULDER,
	"heal": JOY_BUTTON_DPAD_UP, "lock": JOY_BUTTON_RIGHT_STICK, "start": JOY_BUTTON_START, "again": JOY_BUTTON_Y, "use": JOY_BUTTON_A, "bag": JOY_BUTTON_BACK, "next": JOY_BUTTON_DPAD_RIGHT}

var world := World.new()
var fx := Fx.new()
var hero := Hero.new()
var partner := Partner.new()
var wilds: Array = []
var shots: Array = []
var hud := Hud.new()
var bag := Bag.new()
var rival := Rival.new()
var duel := "none"           # none, asked, on, won
var speech := {}             # who, text, time
var toast := {}              # text, time
var opened := {}             # chests, by number
var camp := 0                # where you wake up after a defeat
var looking := false         # the bag is open
var cam := Camera3D.new()
var intent := {}
var bot = null               # tests put a player of their own here
var started := false
var over := false
var won := false
var paused := false
var locked = null
var clock := 0.0
var slow := 0.0
var still := 0.0
var red := 0.0
var wobble := 0.0
var yaw := 0.0
var pitch := 0.20
var zoom := 4.7
var tip := ""
var low := 1.4
var wide := 0.0              # the camera steps back and up in a fight
var lighting := 0.0          # 0..1 while you light the beacon
var stats := {"time": 0.0, "beaten": 0, "sneaks": 0, "dodges": 0, "hurt": 0.0, "seen": {}, "caught": 0}
var delayed: Array = []
var sounds := {}
var speakers: Array[AudioStreamPlayer] = []
var fast := false

func _ready() -> void:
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
	add_child(world)
	add_child(fx)
	hero.game = self
	hero.position = Vector3(world.path_x(19.0), 0, 19.0)
	hero.facing = PI
	add_child(hero)
	partner.game = self
	partner.position = hero.position + Vector3(1.2, 0, 1.0)
	partner.facing = PI
	add_child(partner)
	partner.join("kilnip")
	_wild("bottlenewt", [Vector3(4.2, 0, 9.4), Vector3(10.0, 0, 8.0)], 1.8)
	_wild("sodger", [Vector3(world.path_x(3.2), 0, 3.2)], 0.5, true)
	_wild("tinhorn", [Vector3(-4.2, 0, -6.0), Vector3(3.6, 0, -5.0)], 1.5)
	_wild("filamoth", [Vector3(5.4, 0, -12.6), Vector3(0.4, 0, -12.4)], -1.5)
	_wild("bottlenewt", [Vector3(-1.6, 0, -17.6), Vector3(-5.4, 0, -14.2)], 0.0)
	# the grove and the scrapyard each guard a chest
	_wild("sodger", [Vector3(-23, 0, -7.5), Vector3(-28.5, 0, -11.5)], -1.5)
	_wild("filamoth", [Vector3(-31, 0, -2.4), Vector3(-24.6, 0, 2.2)], 1.5)
	_wild("tinhorn", [Vector3(23, 0, -11), Vector3(31, 0, -9.4)], 1.5)
	_wild("filamoth", [Vector3(27, 0, -15.2), Vector3(31.5, 0, -14.4)], 0.0)
	_wild("bottlenewt", [Vector3(-9.6, 0, -36.4), Vector3(-6.0, 0, -35.0)], 0.5)
	rival.game = self
	rival.position = Vector3(1.6, 0, -43.6)
	rival.facing = 0.0
	add_child(rival)
	_wild("bottlenewt", [rival.position + Vector3(1.3, 0, 0)], 0.0)
	rival.pet = wilds[-1]
	rival.pet.trainer = rival
	rival.pet.out = true
	wilds.append(rival)
	add_child(cam)
	cam.fov = 55
	cam.far = 240.0
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.game = self
	layer.add_child(hud)
	bag.game = self
	layer.add_child(bag)
	for i in 10:
		speakers.append(AudioStreamPlayer.new())
		add_child(speakers[-1])
	var wind := AudioStreamPlayer.new()
	wind.stream = _stream("ambience/wind")
	wind.volume_db = -20.0
	wind.finished.connect(wind.play)
	add_child(wind)
	if wind.stream: wind.play()
	intent = _idle()
	_follow(1.0)

func _wild(species: String, route: Array, facing: float, naps := false) -> void:
	var w := Wild.new()
	w.game = self
	w.species = species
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
func later(t: float, f: Callable) -> void: delayed.append([t, f])
func in_fight() -> bool: return wilds.any(func(w): return w.fighting())
## At most two monsters attack at the same time.
func may_attack(who) -> bool: return wilds.filter(func(w): return w != who and w.state in ["wind", "act"]).size() < 2

func speak(who: String, text: String, time := 4.0) -> void: speech = {"who": who, "text": text, "time": time}
func tell(text: String, time := 4.0) -> void: toast = {"text": text, "time": time}

func catch_it(w) -> void:
	w.caught()
	partner.join(w.species)
	stats.caught += 1
	if locked == w: locked = null
	fx.ring(w.position + Vector3(0, 0.3, 0), Color("ffe27a"), 2.0)
	fx.puff(w.position + Vector3(0, 0.3, 0), Color("fff3dc"), 0.34, 10)
	fx.number(w.position + Vector3(0, 1.8, 0), "Caught!", Color("ffe27a"), 1.3)
	sound("end_victory", -8.0, 1.2)
	tell("%s joins you! Press %d to bring it out." % [Dex.MONSTERS[w.species].name, partner.team.size()], 6.0)

## What the use key would do here, or "" if nothing.
func usable() -> String:
	for i in world.CHESTS.size():
		if not opened.has(i) and hero.position.distance_to(world.CHESTS[i][0]) < 1.9: return "Open the chest"
	if duel != "on" and hero.position.distance_to(rival.position) < 3.0 and rival.state == "calm":
		return {"none": "Talk to Rook", "asked": "Accept the duel", "won": "Talk to Rook"}[duel]
	if not in_fight() and _near_camp() >= 0: return "Rest at the camp"
	return ""

func _near_camp() -> int:
	for i in world.CAMPS.size():
		if hero.position.distance_to(world.CAMPS[i]) < 2.2: return i
	return -1

func use() -> bool:
	var what := usable()
	match what:
		"": return false
		"Open the chest":
			for i in world.CHESTS.size():
				if not opened.has(i) and hero.position.distance_to(world.CHESTS[i][0]) < 1.9: _open(i)
		"Talk to Rook":
			if duel == "won": speak("Rook", "You two earned that axe. Light the beacon for me, will you?", 5.0)
			else:
				duel = "asked"
				speak("Rook", "I'm Rook. Fizz and I haven't lost on this plaza yet. Want to try us? Talk to me again and it's a duel.", 7.0)
		"Accept the duel":
			duel = "on"
			speak("Rook", "Ha! Fizz, soak them!", 2.5)
			sound("round", -4.0)
			rival.begin()
		"Rest at the camp":
			camp = _near_camp()
			rest()
			tell("You rest. The monsters you knocked out have come back.", 5.0)
	return true

func _open(i: int) -> void:
	opened[i] = true
	var item: String = world.CHESTS[i][2]
	hero.facing = atan2(world.CHESTS[i][0].x - hero.position.x, world.CHESTS[i][0].z - hero.position.z)
	hero.state = "open"
	hero.timer = 0.0
	hero.velocity = Vector3.ZERO
	hero.body.restart("Interact", 0.12, 1.4)
	sound("confirm", -2.0, 0.8)
	later(0.55, func():
		give(item)
		fx.ring(world.CHESTS[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 1.6)
		fx.burst(world.CHESTS[i][0] + Vector3(0, 0.9, 0), Color("ffe27a"), 16))

## Adds a weapon or an outfit and puts it on.
func give(item: String) -> void:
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
	hero.hp = 100.0
	hero.stamina = 100.0
	hero.flasks = 3
	locked = null
	for w in wilds:
		if w != rival and w.trainer == null: w.reset()
	for s in shots: s.queue_free()
	shots.clear()
	delayed.clear()
	sound("heal", -4.0)

func end_duel() -> void:
	var first := not "axe" in hero.weapons
	duel = "won"
	rival.pet.reset()
	rival.pet.out = true
	speak("Rook", "Hah... all right. You two are the real thing." + (" Take my spare axe." if first else ""), 5.0)
	sound("end_victory", -5.0)
	if first: later(1.8, give.bind("axe"))

## After a defeat you wake at the last camp and keep what you found.
func wake_up() -> void:
	over = false
	if duel == "on": duel = "asked"
	rival.reset()
	rest()
	hero.position = world.CAMPS[camp] + Vector3(1.4, 0, 0.6)
	hero.state = "move"
	hero.velocity = Vector3.ZERO
	hero.safe = 1.0
	hero.body.play("Idle", 0.0)
	partner.position = hero.position + Vector3(1.0, 0, 0.6)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func open_bag(on: bool) -> void:
	if on and (not started or over or paused): return
	looking = on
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
	won = true
	world.light_beacon()
	partner.body.hop = 1.4
	sound("end_victory", -4.0)
	_free_mouse()

func lose() -> void:
	over = true
	later(1.6, _free_mouse)
	sound("end_defeat", -4.0)

func _free_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ---- input -------------------------------------------------------------
func _idle() -> Dictionary:
	return {"move": Vector3.ZERO, "sprint": false, "crouch": false, "dodge": false, "attack": false, "heavy": false, "heavy_held": false, "heal": false, "partner": false, "lock": false, "use": false, "use_held": false, "swap": -1}

func _read() -> Dictionary:
	var i := _idle()
	var m := Input.get_vector("left", "right", "up", "down")
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() > 0.2: m = stick.limit_length(1.0)
	i.move = Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.y)
	i.sprint = Input.is_action_pressed("sprint")
	i.heavy_held = Input.is_action_pressed("heavy")
	i.use_held = Input.is_action_pressed("use")
	for k in 5:
		if Input.is_action_just_pressed(["one", "two", "three", "four", "five"][k]): i.swap = k
	if Input.is_action_just_pressed("next"): i.swap = (partner.team.find(partner.species) + 1) % partner.team.size()
	for a in ["crouch", "dodge", "attack", "heavy", "heal", "partner", "lock", "use"]: i[a] = Input.is_action_just_pressed(a)
	return i

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.0030
		pitch = clampf(pitch + e.relative.y * 0.0024, -0.15, 1.1)
	elif looking:
		if e.is_action_pressed("bag") or e.is_action_pressed("ui_cancel"): open_bag(false)
		else: bag.input(e)
	elif e.is_action_pressed("bag"): open_bag(true)
	elif e is InputEventMouseButton and e.pressed and not over:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(zoom - 0.3, 3.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(zoom + 0.3, 7.0)
		elif Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			paused = false
			begin()
	elif e.is_action_pressed("start") and not started:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		begin()
	elif over and won and e.is_action_pressed("start"):      # stay and look around
		over = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e.is_action_pressed("again") and over:
		get_viewport().set_input_as_handled()
		if won: get_tree().reload_current_scene()
		else: wake_up()
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE: _pause()
		if e.keycode == KEY_F2:
			fast = not fast
			get_viewport().scaling_3d_scale = 0.6 if fast else 1.0
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED if fast else Viewport.MSAA_4X
			for t in world.tufts: t.visibility_range_end = 20.0 if fast else 40.0

func begin() -> void:
	if started: return
	started = true
	sound("confirm", -6.0)

# ---- the loop ----------------------------------------------------------
func _process(dt: float) -> void:
	if paused: hud.queue_redraw()
	elif looking: _browse(minf(dt, 0.05))
	else: step(minf(dt, 0.05))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not over and not looking: _pause()

func _pause() -> void:
	paused = started and not over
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
	wobble = maxf(wobble - real * 0.7, 0.0)
	var dt := 0.0 if still > 0.0 else real * (0.3 if slow > 0.0 else 1.0)
	var i := _idle()
	if started and not over and (bot or stats.time > 0.15): i = bot.call(self) if bot else _read()
	# a press during a freeze must not be lost
	if dt == 0.0:
		for k in ["attack", "dodge", "heal", "crouch", "partner", "use"]: intent[k] = intent[k] or i[k]
		intent.heavy_held = i.heavy_held
	else:
		if still <= 0.0 and intent.get("kept", false):
			for k in ["attack", "dodge", "heal", "crouch", "partner", "use"]: i[k] = i[k] or intent[k]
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
		partner.tick(dt)
		for w in wilds: w.tick(dt)
		for s in shots.duplicate():
			if not s.tick(dt):
				shots.erase(s)
				s.queue_free()
		if started and not over:
			stats.time += dt
			_beacon(dt)
			if duel == "on" and hero.position.distance_to(rival.position) > 24.0:
				duel = "asked"
				rival.reset()
				speak("Rook", "Running? I'll be here when you're ready.", 4.0)
	fx.tick(maxf(dt, real * 0.15))
	world.walker(hero.position)
	for k in world.lids.size(): world.lids[k].rotation.x = lerpf(world.lids[k].rotation.x, -1.9 if opened.has(k) else 0.0, 1.0 - exp(-5.0 * real))
	_tips()
	_follow(real)
	hud.queue_redraw()

## The beacon needs a quiet moment, so running past everything is not enough.
func _beacon(dt: float) -> void:
	if won: return
	if hero.position.distance_to(world.goal) > 2.6: lighting = 0.0
	elif in_fight(): lighting = maxf(lighting - dt, 0.0)
	else:
		if lighting == 0.0: sound("tile_ignite", -8.0)
		lighting += dt / 2.0
		if lighting >= 1.0: win()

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
		if w.alive() and d.length() < 15.0 and s < best:
			best = s
			locked = w

func _tips() -> void:
	tip = ""
	for w in wilds:
		var d: float = w.position.distance_to(hero.position)
		if not w.alive(): continue
		if w.napping() and d < 9.0: tip = "It's asleep. Sneak (C) past it, or up to it for a sneak attack."
		elif w.catchable() and d < 9.0:
			tip = "It's weak enough to catch. Hold F and keep it on the line."
			break
		elif w.fighting() and w.species == "tinhorn" and d < 10.0: tip = "Its can blocks the front. Make it charge into a wall, or hold a heavy swing."
	if not won and hero.position.distance_to(world.goal) < 2.6: tip = "You can't light the beacon while something is after you!" if in_fight() else "Lighting the beacon..."
	if tip == "" and stats.time < 7.0: tip = "Follow the path. Tall grass hides you while you sneak (C)."

func _follow(dt: float) -> void:
	var look := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if look.length() > 0.2 and started and bot == null:
		yaw -= look.x * 2.8 * dt
		pitch = clampf(pitch + look.y * 1.8 * dt, -0.15, 1.1)
	if locked:
		if not locked.alive() or locked.position.distance_to(hero.position) > 18.0: locked = null
		else:
			var d: Vector3 = hero.position - locked.position
			yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-7.0 * dt))
			pitch = lerpf(pitch, 0.26, 1.0 - exp(-4.0 * dt))
	wide = move_toward(wide, 1.0 if in_fight() else 0.0, dt * 1.4)
	var w := smoothstep(0.0, 1.0, wide)
	var tilt := pitch + 0.16 * w
	var far := zoom + 1.3 * w
	low = move_toward(low, 1.05 if hero.crouched else 1.40, dt * 1.6)
	var at := hero.position + Vector3(0, low, 0) + Basis(Vector3.UP, yaw) * Vector3(lerpf(0.4, 1.0, w), 0, 0)
	var back := Vector3(sin(yaw) * cos(tilt), sin(tilt), cos(yaw) * cos(tilt))
	var p := at + back * far
	p.y = maxf(p.y, 0.35)
	world.see_through(p, hero.position + Vector3(0, 1.0, 0), dt)
	cam.position = p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * wobble * 0.35
	cam.look_at(at)
