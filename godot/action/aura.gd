extends Node3D
## Aura: fighting with style fills it, being hit costs some. When it is full, aura mode starts by itself and runs until it is empty.
## In aura mode you glow, hit harder and catch more easily.

const FULL := 10000.0
const LASTS := 12.0          # seconds of aura mode, if nothing adds or takes any
const MIGHT := 1.5           # what your weapon's damage is multiplied by in aura mode
const LUCK := 2.0            # and how well you catch
const RANKS := [[0.0, "NPC"], [2500.0, "MID"], [5000.0, "COOKING"], [7500.0, "MAIN CHARACTER"]]
const GOLD := Color("ffd45a")
const VIOLET := Color("b46bff")
const LOSS := Color("ff5a4a")

var game
var amount := 0.0
var on := false
var owed := false            # the third spell of a combo is on its way
var pops: Array = []         # what the screen shouts: {text, tint, age, big}
var shell := MeshInstance3D.new()
var light := OmniLight3D.new()
var beat := AudioStreamPlayer.new()

func _ready() -> void:
	shell.mesh = CylinderMesh.new()
	shell.mesh.top_radius = 0.95
	shell.mesh.bottom_radius = 0.55
	shell.mesh.height = 2.9
	shell.mesh.radial_segments = 28
	shell.mesh.cap_top = false
	shell.mesh.cap_bottom = false
	shell.position.y = 1.4
	var mat := ShaderMaterial.new()
	mat.shader = load("res://action/aura.gdshader")
	shell.material_override = mat
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shell)
	light.position.y = 1.4
	light.light_color = VIOLET.lerp(GOLD, 0.35)
	light.light_energy = 2.4
	light.omni_range = 6.0
	light.shadow_enabled = false
	add_child(light)
	beat.stream = game._stream("combat/aura_beat")
	beat.volume_db = -9.0
	beat.finished.connect(func(): if on: beat.play())
	add_child(beat)
	visible = false

func might() -> float: return MIGHT if on else 1.0
func luck() -> float: return LUCK if on else 1.0
func part() -> float: return amount / FULL

func rank() -> String:
	if on: return "AURA MODE"
	var name_now := ""
	for r in RANKS: if amount >= r[0]: name_now = r[1]
	return name_now

## You did something stylish. In aura mode it counts half, so the mode lasts longer but not for ever.
func gain(much: float) -> void:
	if game.over: return
	much = roundf(much * (0.5 if on else 1.0) * (1.25 if game.tree.has("grace") else 1.0))
	amount = minf(amount + much, FULL)
	_shout("+%d AURA" % much, GOLD)
	if amount >= FULL and not on: _start()

## A spell hit something. The third one in a row counts as a whole combo, once.
func landed() -> void:
	if not owed: return
	owed = false
	gain(1000)

func lose(much: float) -> void:
	if amount <= 0.0: return
	amount = maxf(amount - much, 0.0)
	_shout("-%d AURA" % much, LOSS)

## Knocked out: all of it is gone.
func ruin() -> void:
	amount = 0.0
	_stop()
	_shout("-99999 AURA", LOSS, true)

## After a rest or a new start.
func clear() -> void:
	amount = 0.0
	pops.clear()
	_stop()

func _shout(text: String, tint: Color, big := false) -> void:
	pops.push_front({"text": text, "tint": tint, "age": 0.0, "big": big})
	if pops.size() > 3: pops.resize(3)

func _start() -> void:
	on = true
	visible = true
	pops.clear()
	_shout("AURA MODE", GOLD, true)
	var p: Vector3 = game.hero.position
	for k in 3: game.later(k * 0.08, func(): game.fx.ring(p + Vector3(0, 0.15 + 0.6 * k, 0), VIOLET if k % 2 else GOLD, 3.4 - 0.6 * k))
	game.fx.burst(p + Vector3(0, 1.1, 0), GOLD, 18, 6.5, 0.11)
	game.freeze(0.16)
	game.shake(0.4)
	game.sound("round", -2.0, 1.3)
	if beat.stream: beat.play()

func _stop() -> void:
	on = false
	visible = false
	beat.stop()

func tick(dt: float) -> void:
	position = game.hero.position
	if not on: return
	amount = maxf(amount - FULL / (LASTS * (1.5 if game.tree.has("bloom") else 1.0)) * dt, 0.0)
	if fmod(game.clock, 0.09) < dt:
		var a := randf() * TAU
		game.fx.burst(position + Vector3(cos(a) * 0.6, randf_range(0.1, 1.2), sin(a) * 0.6), GOLD if randf() < 0.5 else VIOLET, 1, 1.8, 0.07)
	if game.partner.body.hop <= 0.0: game.partner.body.hop = 1.4      # your monster dances along
	if amount <= 0.0:
		_stop()
		game.sound("cancel", -6.0, 0.7)

## In real time, so that the words go on through a freeze.
func age(real: float) -> void:
	for p in pops: p.age += real
	pops = pops.filter(func(p): return p.age < (1.6 if p.big else 1.1))
	shell.scale = Vector3(1, 1, 1) * (1.0 + 0.05 * sin(game.clock * 14.0))
	light.light_energy = 2.1 + 0.6 * sin(game.clock * 14.0)
