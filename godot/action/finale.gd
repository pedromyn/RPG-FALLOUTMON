extends Node3D
## The end of the demo, after the Stationmaster's last words: the dome breaks over the clock hall, then the hero and Rook walk towards the open gate under the real sky.
## Two shots with a moment of dark before each. The hero walks by the game's own rules, only the keys are not yours meanwhile. Then you walk on into the world outside: game.set_out.
## The sky stays open for good: see shatter() in capital.gd.

const Person := preload("res://showcase/person.gd")
const Capital := preload("res://action/capital.gd")
const CUT := [0.5, 8.1]      # when each shot begins, in the dark
const END := 15.2
var game
var on := false
var timer := 0.0
var shot := -1
var rook: Node3D             # he is only there for this
var cracked := 0
var card := false            # the last shot stays behind the card

func begin() -> void:
	on = true
	game.aura.clear()
	timer = 0.0
	shot = -1
	cracked = 0

func tick(real: float) -> void:
	if card and not game.finished: card = false
	if rook and not on and not card and rook.position.distance_to(game.hero.position) > 25.0:
		rook.queue_free()
		rook = null
	if rook and not on: rook.play("Idle", 0.3)
	if not on: return
	timer += real
	var hidden := 0.0
	for c in CUT: hidden = maxf(hidden, 1.0 - absf(timer - c) / 0.5)
	game.dark = clampf(hidden * 1.4, 0.0, 1.0)
	if shot < 1 and timer >= CUT[shot + 1]: _cut(shot + 1)
	if shot == 0:
		var t := clampf((timer - 1.6) / 6.2, 0.0, 1.0)
		game.world.capital.shatter(0.64 * lerpf(t, t * t, 0.35))
		if cracked < 5 and timer > [1.7, 2.3, 3.0, 4.3, 5.4][cracked]:
			game.sound("attack_stone" if cracked < 3 else "faint", -4.0, [1.7, 1.4, 1.1, 0.6, 0.5][cracked])
			game.shake([0.10, 0.14, 0.2, 0.42, 0.3][cracked])
			cracked += 1
	elif shot == 1:
		game.world.capital.shatter(lerpf(0.64, 1.0, clampf((timer - CUT[1]) / 5.0, 0.0, 1.0)))
		rook.position += Vector3(0, 0, 2.35 * real)
		rook.play("Walk", 0.2, 1.5)
	if timer >= END:
		on = false
		card = true
		game.world.capital.shatter(1.0)
		game.won = true
		game.win()
		if game.bot == null: game.set_out()      # they walk on, out of the gate and into the first city

## The hero's keys during the scene.
func intent(idle: Dictionary) -> Dictionary:
	if shot == 1: idle.move = Vector3(0, 0, 0.5)
	return idle

func _cut(n: int) -> void:
	shot = n
	var hero = game.hero
	if rook == null:
		rook = Person.new()
		rook.who = "rook"
		rook.weapon = "axe"
		add_child(rook)
	var z := -69.6 if n == 0 else 17.0
	hero.position = game.world.settle(Capital.AT + Vector3(-1.1, 0, z), 0.32)[0]
	hero.facing = PI if n == 0 else 0.0
	hero.velocity = Vector3.ZERO
	hero.state = "move"
	hero.crouched = false
	hero.safe = 20.0
	hero.hp = maxf(hero.hp, 30.0)
	rook.position = game.world.settle(Capital.AT + Vector3(1.1, 0, z + 0.3), 0.32)[0]
	rook.rotation.y = hero.facing
	rook.play("Idle", 0.0)
	game.partner.position = game.world.settle(Capital.AT + Vector3(-2.6, 0, z + (0.6 if n == 0 else -0.6)), 0.3)[0]
	game.partner.facing = hero.facing
	if n == 1: game.world.capital.clear_way(Vector3(0, 0, z + 8.0))
	game.locked = null
	game.speech = {}
	game.yaw = hero.facing + PI

func filming() -> bool: return shot >= 0 and (on or card)

func film(cam: Camera3D, jolt: Vector3) -> void:
	cam.far = 700.0
	var air: Environment = game.world.capital.evening      # you see farther than while playing
	air.fog_depth_begin = 50.0
	air.fog_depth_end = 260.0
	air.fog_density = 0.72
	if shot == 0:
		cam.fov = 74.0
		cam.position = Capital.AT + Vector3(0, 0.7, -63.4 + 0.10 * (timer - CUT[0]))
		cam.look_at(cam.position + Vector3(0, 0.46, -1.0) + jolt * 0.1)
	else:
		cam.fov = 70.0
		cam.position = Vector3(Capital.AT.x + 0.3, 1.0, game.hero.position.z - 4.6)
		cam.look_at(cam.position + Vector3(0, 0.30, 1.0) + jolt * 0.1)
