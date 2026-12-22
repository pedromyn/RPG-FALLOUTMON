extends Node3D
## Real-time test: cross the meadow to the beacon, fighting or avoiding what lives there.

const World := preload("res://action/world.gd")
const Hero := preload("res://action/hero.gd")
const Partner := preload("res://action/partner.gd")
const Wild := preload("res://action/wild.gd")
const Fx := preload("res://action/fx.gd")
const Hud := preload("res://action/hud.gd")
const KEYS := {"up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "sprint": [KEY_SHIFT], "crouch": [KEY_C, KEY_CTRL],
	"dodge": [KEY_SPACE], "heal": [KEY_Q], "partner": [KEY_E], "lock": [KEY_TAB], "attack": [KEY_J], "heavy": [KEY_K], "start": [KEY_ENTER], "again": [KEY_R]}
const CLICKS := {"attack": MOUSE_BUTTON_LEFT, "heavy": MOUSE_BUTTON_RIGHT, "lock": MOUSE_BUTTON_MIDDLE}
const PAD := {"attack": JOY_BUTTON_X, "heavy": JOY_BUTTON_Y, "dodge": JOY_BUTTON_B, "sprint": JOY_BUTTON_RIGHT_SHOULDER, "crouch": JOY_BUTTON_LEFT_STICK, "partner": JOY_BUTTON_LEFT_SHOULDER,
	"heal": JOY_BUTTON_DPAD_UP, "lock": JOY_BUTTON_RIGHT_STICK, "start": JOY_BUTTON_A, "again": JOY_BUTTON_START}

var world := World.new()
var fx := Fx.new()
var hero := Hero.new()
var partner := Partner.new()
var wilds: Array = []
var shots: Array = []
var hud := Hud.new()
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
var reach := 4.7
var wide := 0.0              # the camera steps back and up in a fight
var lighting := 0.0          # 0..1 while you light the beacon
var stats := {"time": 0.0, "beaten": 0, "sneaks": 0, "dodges": 0, "hurt": 0.0, "seen": {}}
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
	_wild("bottlenewt", [Vector3(4.6, 0, 13.0), Vector3(3.4, 0, 9.8)], 0.0)
	_wild("sodger", [Vector3(world.path_x(3.2), 0, 3.2)], 0.5, true)
	_wild("tinhorn", [Vector3(-4.2, 0, -6.0), Vector3(3.6, 0, -5.0)], 1.5)
	_wild("filamoth", [Vector3(5.4, 0, -12.6), Vector3(0.4, 0, -12.4)], -1.5)
	_wild("bottlenewt", [Vector3(-1.6, 0, -17.6), Vector3(-5.4, 0, -14.2)], 0.0)
	add_child(cam)
	cam.fov = 55
	cam.far = 240.0
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.game = self
	layer.add_child(hud)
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
	return {"move": Vector3.ZERO, "sprint": false, "crouch": false, "dodge": false, "attack": false, "heavy": false, "heavy_held": false, "heal": false, "partner": false, "lock": false}

func _read() -> Dictionary:
	var i := _idle()
	var m := Input.get_vector("left", "right", "up", "down")
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() > 0.2: m = stick.limit_length(1.0)
	i.move = Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.y)
	i.sprint = Input.is_action_pressed("sprint")
	i.heavy_held = Input.is_action_pressed("heavy")
	for a in ["crouch", "dodge", "attack", "heavy", "heal", "partner", "lock"]: i[a] = Input.is_action_just_pressed(a)
	return i

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.0030
		pitch = clampf(pitch + e.relative.y * 0.0024, -0.15, 1.1)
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
	elif e.is_action_pressed("again") and over:
		get_viewport().set_input_as_handled()
		get_tree().reload_current_scene()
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
	else: step(minf(dt, 0.05))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and started and not over: _pause()

func _pause() -> void:
	paused = started and not over
	_free_mouse()

func step(real: float) -> void:
	clock += real
	still = maxf(still - real, 0.0)
	slow = maxf(slow - real, 0.0)
	red = maxf(red - real * 2.2, 0.0)
	wobble = maxf(wobble - real * 0.7, 0.0)
	var dt := 0.0 if still > 0.0 else real * (0.3 if slow > 0.0 else 1.0)
	var i := _idle()
	if started and not over and (bot or stats.time > 0.15): i = bot.call(self) if bot else _read()
	# a press during a freeze must not be lost
	if dt == 0.0:
		for k in ["attack", "dodge", "heal", "crouch", "partner"]: intent[k] = intent[k] or i[k]
		intent.heavy_held = i.heavy_held
	else:
		if still <= 0.0 and intent.get("kept", false):
			for k in ["attack", "dodge", "heal", "crouch", "partner"]: i[k] = i[k] or intent[k]
		intent = i
	intent.kept = dt == 0.0
	if i.lock: _lock()
	if dt > 0.0:
		if intent.partner: partner.ask()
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
	fx.tick(maxf(dt, real * 0.15))
	world.walker(hero.position)
	_tips()
	_follow(real)
	hud.queue_redraw()

## The beacon needs a quiet moment, so running past everything is not enough.
func _beacon(dt: float) -> void:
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
		if w.body.asleep and d < 9.0: tip = "It's asleep. Sneak (C) past it, or up to it for a sneak attack."
		elif w.fighting() and w.species == "tinhorn" and d < 10.0: tip = "Its can blocks the front. Make it charge into a wall, or hold a heavy swing."
	if hero.position.distance_to(world.goal) < 2.6: tip = "You can't light the beacon while something is after you!" if in_fight() else "Lighting the beacon..."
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
	var free := maxf(world.clear(at, at + back * far, 0.25) * far - 0.1, 1.1)
	# pull in at once, ease back out
	reach = free if free < reach else minf(reach + dt * 5.0, free)
	free = reach
	var p := at + back * free
	p.y = maxf(p.y + (far - free) * 0.30, 0.35)     # look over the shoulder when a wall is close
	cam.position = p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * wobble * 0.35
	cam.look_at(at)
