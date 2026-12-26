extends "res://action/colossus.gd"
## Nimbo in the nest of lost clouds (lost.gd), Trovoada's brother. He holds no aspect. He goes under in the cloud and comes up where you stand, lets it rain on everything but the umbrellas, and when he opens, the lightning in him is his brother's.

const Kyoto := "res://showcase/kyoto.glb"
const DEEP := 34.0           # how far he goes under
var sunk := 0.0              # 1 under the cloud
var goal := Vector3.ZERO     # where he comes up
var bitten := Vector3.ZERO
var way := Vector3.FORWARD
static var shade: Array = []  # the parts of an umbrella

func who() -> Dictionary: return {"who": "nimbo", "body": "nimbo", "scale": 2.7, "home": Vector3(0, 0, -17), "life": 2500.0, "look": "mist", "tint": Color("ffd98a"),
	"name": "Nimbo", "full": "Nimbo, the storm that forgot", "by": "the storm that forgot", "aspect": "Nimbo", "open": "Nimbo, who almost remembers", "of": "who almost remembers",
	"seals": {"cloud1": 2.6, "cloud2": 2.6, "cloud3": 2.6}, "seal": "Cloud that hides him", "type": "Tide", "hp": 150.0, "need": 2, "word": "The cloud tears off!",
	"head": ["head", Vector3(0, -0.5, 1.4)], "core": ["head", Vector3(0, -0.5, 1.4)], "lean": 0.9, "tall": 27.0, "start": Vector3(0, 0, 22),
	"hint": "He hides in his clouds. Tear off two of them.", "end": "Nimbo lies still"}

func moves() -> Dictionary: return {
	"under": {"wind": 1.9, "act": 1.2, "tip": "He goes under. Leave the place where you stand: he comes up there!"},
	"bite": {"wind": 1.1, "act": 1.3, "tip": "He snaps at you. Roll aside at the last moment.", "far": 34.0},
	"rain": {"wind": 2.7, "act": 0.9, "tip": "Black rain. Get under an umbrella!"},
	"coils": {"wind": 1.0, "act": 1.9, "tip": "His back breaks through the cloud, loop after loop. Get off that line."},
	"wind": {"wind": 1.4, "act": 1.8, "tip": "Wind in lanes, and then in the lanes between. Change over in time."},
	"brother": {"wind": 1.5, "act": 2.4, "tip": "That lightning isn't his. It's his brother's! Keep running.", "late": true},
	"fog": {"wind": 1.5, "act": 3.3, "tip": "He is under you and shoots along the lines. Keep to the side.", "late": true}}

func seal_at(s: String) -> Vector3:
	var p: Vector3 = body.place(s)
	return Vector3(p.x, 0.4 + Field.AT.y, p.z) + forward() * 5.0

func begin(m: String) -> void:
	match m:
		"under":
			goal = flat(ground(game.hero.position) - Field.AT).limit_length(25.0)
			circle(Field.AT + goal, 11.0, 1.9, 26.0)
			if second: ripple(Field.AT + goal, 11.0, 44.0, 16.0, 2.0)
		"bite":
			bitten = ahead(0.35)
			circle(bitten, 5.2, 1.1, 24.0)
			if second: game.later(0.75, func(): if move == "bite" and state in ["wind", "act"]: circle(ahead(0.3), 5.2, 1.0, 22.0))
		"rain":
			var safe := []
			var a := randf() * TAU
			for k in (2 if second else 3):
				var p := ground(game.hero.position + Vector3(sin(a), 0, cos(a)) * randf_range(9.0, 13.0))
				a += TAU / (2 if second else 3)
				safe.append([p, 4.4])
				_open(p, 3.6)
			flood(safe, 2.7, 32.0, {"push": 2.0, "look": "rain"})
		"coils":
			way = flat(game.hero.position - position).normalized()
			var side := way.cross(Vector3.UP)
			for k in 7: circle(position + way * (9.0 + k * 7.0) + side * 1.5 * sin(k * 2.0), 4.6, 1.0 + k * 0.17, 19.0)
			if second: for s in [0.5, -0.5]: for k in 5: circle(position + way.rotated(Vector3.UP, s) * (12.0 + k * 8.0), 3.8, 1.7 + k * 0.17, 17.0)
		"wind":
			var a := facing + randf_range(-0.3, 0.3)
			for k in range(-4, 5): across(Field.AT + Vector3.RIGHT.rotated(Vector3.UP, a) * k * 9.0, Vector3.FORWARD.rotated(Vector3.UP, a), 2.7, 1.4 if posmod(k, 2) == 0 else 2.35, 17.0, {"push": 12.0})
		"brother":
			for k in 8: game.later(k * 0.28, func(): if move == "brother" and state in ["wind", "act"]: circle(ahead(0.5) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8))), 3.0, 1.05, 14.0, {"look": "bolt", "tint": Color("5ab8ff")}))
			circle(position, 24.0, 3.2, 22.0, {"hole": 12.0, "look": "bolt", "tint": Color("5ab8ff")})
		"fog":
			for k in 3: game.later(0.45 + k * 0.85, func():
				if move != "fog" or not state in ["wind", "act"]: return
				var a := randf() * TAU
				lane(ground(game.hero.position) - Vector3(sin(a), 0, cos(a)) * 40.0, Vector3(sin(a), 0, cos(a)) * 80.0, 3.2, 1.25, 19.0))
			goal = Vector3(0, 0, -17).rotated(Vector3.UP, randf() * TAU)
			circle(Field.AT + goal, 11.0, 4.0, 24.0)

## An umbrella comes sailing and lies open over the place.
func _open(p: Vector3, time: float) -> void:
	if shade.is_empty():
		var all: Node = load(Kyoto).instantiate()
		shade = [all.find_child("umbrella_red", true, false).mesh, load("res://showcase/nest_town.gd")._pole()]
		all.free()
	var n := Node3D.new()
	for i in 2:
		var m := MeshInstance3D.new()
		m.mesh = shade[i]
		m.position.y = 1.75 * i
		m.material_override = Looks.toon({"tint": Color(["a02850", "6a4048"][i]), "shade": Color(0.66, 0.58, 0.84), "rim": 0.0}, false)
		n.add_child(m)
	n.scale = Vector3.ONE * 1.7
	n.top_level = true
	n.position = p + Vector3(0, 60, 0)
	var from_ := p + Vector3(randf_range(-14, 14), 26.0, -14.0)
	var whole := time + 0.7
	game.fx._keep(n, whole, func(q, t):               # sails down in a second, stands, and is blown away
		var k := ease(clampf(t * whole, 0.0, 1.0), 0.35)
		var off := pow(clampf((t * whole - time) / 0.7, 0.0, 1.0), 2.0)
		q.position = from_.lerp(p, k) + Vector3(6, 24, -8) * off
		q.rotation = Vector3(0.7 * sin(k * 7.0) * (1.0 - k), k * 5.0, 0.6 * cos(k * 6.0) * (1.0 - k) + off))

func stroll(dt: float) -> void:
	if state == "walk": facing = lerp_angle(facing, atan2(game.hero.position.x - position.x, game.hero.position.z - position.z), 1.0 - exp(-0.8 * dt))

func after(m: String) -> void: if m in ["under", "fog"]: sunk = 0.0

## He is under the cloud, and comes up somewhere else.
func _dip(t: float, down: float, up: float) -> void:
	if t < up - 0.35: sunk = pow(smoothstep(0.0, down, t), 1.4)
	else:
		if position != Field.AT + goal:
			position = Field.AT + goal
			facing = atan2(game.hero.position.x - position.x, game.hero.position.z - position.z)
		sunk = 1.0 - ease(clampf((t - up + 0.35) / 0.42, 0.0, 1.0), 0.35)

func pose(t: float, dt: float) -> void:
	var gape := 0.0
	var bow := 0.0
	var at := _in(game.hero.position)
	var sway := clampf(atan2(at.x, maxf(at.z, 4.0)) * 0.8, -0.8, 0.8)
	var wave := 1.0
	var quick := 6.0
	if not state in ["wind", "act"] or not move in ["under", "fog"]: sunk = near_to(sunk, 0.0, 9.0, dt)
	if state in ["wind", "act"]: match move:
		"under":
			_dip(t, 0.8, 1.9)
			gape = hump(t, 1.5, 1.9, 2.4, 2.9)
			wave = 1.0 + 3.0 * hump(t, 1.6, 1.9, 2.4, 3.0)
			if t < 1.6 and fmod(t, 0.16) < dt: game.fx.puff(Field.AT + goal + Vector3(randf_range(-8, 8), 0.3, randf_range(-8, 8)), Color("dfe0f2"), 0.7, 3)
		"bite":
			var s := swing(fmod(t, 1.75) if second else t, 1.1, 0.8)
			gape = hump(t, 0.3, 0.9, 1.06, 1.12) + (hump(t, 1.3, 1.6, 1.72, 1.78) if second else 0.0)
			bow = -0.5 * maxf(-s, 0.0) + 1.0 * maxf(s, 0.0)
			quick = 16.0
			if s > 0.2: trail("head", Vector3(-1.0, 0, 0.8), Vector3(1.0, 0, 0.8))
		"rain", "brother":
			gape = hump(t, 0.3, 1.0, 2.6, 3.4)
			bow = -0.6 * gape
		"coils": wave = 1.0 + 5.0 * hump(t, 0.4, 1.0, 2.2, 2.9)
		"wind":
			gape = hump(t, 0.6, 1.3, 2.5, 3.1)
			bow = 0.4 * gape
			sway = 0.8 * sin(t * 3.0) * gape
		"fog": _dip(t, 0.6, 4.0)
	body.gape = near_to(body.gape, gape, 14.0, dt)
	body.bow = near_to(body.bow, bow, 5.0 + quick, dt)
	body.sway = near_to(body.sway, sway, quick, dt)
	body.wave = near_to(body.wave, wave, 8.0, dt)
	if state != "come" and state != "split": body.rage = near_to(body.rage, gape * 0.6, 8.0, dt)
	for s in me.seals:                               # what is torn off is gone, until he gathers it again
		var i := int(s.right(1))
		body.gone[i] = near_to(body.gone.get(i, 0.0), 1.0 if limbs[s].hp <= 0.0 else 0.0, 7.0, dt)

## The bite carries the whole of him forward and down; going under, he sinks as he is.
func _lie(dt: float) -> void:
	super._lie(dt)
	if low > 0.0: return
	var on := 0.0
	if move == "bite" and state in ["wind", "act"]: on = maxf(swing(fmod(timer + (attacks.bite.wind if state == "act" else 0.0), 1.75) if second else timer + (attacks.bite.wind if state == "act" else 0.0), 1.1, 0.8), 0.0)
	var d: Vector3 = _in(bitten) if on > 0.0 else Vector3.ZERO
	body.rotation.x = 0.62 * on
	body.position = Vector3(d.x, 0, d.z).limit_length(22.0) * 0.55 * on - Vector3(0, DEEP * sunk, 0)

func _matter(look: String, p: Vector3, size: float, d: Dictionary) -> void:
	var fx = game.fx
	match look:
		"mist":
			fx.puff(p, Color("c9cce8"), 0.5 + 0.08 * size, 6)
			fx.burst(p + Vector3(0, 0.4, 0), Color("fff6e6"), 8, 8.0, 0.14)
		"rain":
			for k in 4:
				var q := p + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				fx.beam(q + Vector3(1.5, 16, 0), q, Color("5a68b0"), 0.5)
				fx.burst(q + Vector3(0, 0.3, 0), Color("8f9ae0"), 6, 6.0, 0.12)
		_: super._matter(look, p, size, d)
