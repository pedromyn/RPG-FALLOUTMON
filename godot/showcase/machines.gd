extends RefCounted
## The machines of the Restorers: colours and movement, for monster.gd. The models come from tools/sculpt/machines.py.
## All their bones sit on the root and stand still by themselves, so each is placed here outright: bodies float, legs reach for the ground.
## Names, colours and movements are Claude's picks.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["ovigia", "maoquina", "vertebrilho", "pendulume"]
const COOL := Color(0.52, 0.56, 0.82)
const OPEN := deg_to_rad(100.0)      # how far Ovigia's shell opens, as in machines.py

static func materials(m) -> Dictionary:
	var light := Looks.shader("glow.gdshader", {"tint": Color("8fdcff"), "power": 1.25})
	var cyan := Looks.shader("glow.gdshader", {"tint": Color("6fd0ff"), "power": 1.0})
	m.glowing.append(light)
	return {"shell": m._c("f8f8f8", Color(0.66, 0.70, 0.88), {"gloss": 0.35, "rim": 0.35}, 1.5), "glove": m._c("ffffff", Color(0.68, 0.70, 0.88), {"rim": 0.35}, 1.4), "line": m._c("9fb4d2", COOL, {"rim": 0.0}, 0.0),
		"metal": m._c("b4bdcd", Color(0.50, 0.52, 0.72), {"gloss": 0.8}, 1.0), "night": m._c("39435f", COOL, {"gloss": 0.5}, 0.8), "light": light, "cyan": cyan}

static func animate(m) -> void:
	match m.species:
		"ovigia": _ovigia(m)
		"maoquina": _maoquina(m)
		"vertebrilho": _vertebrilho(m)
		"pendulume": _pendulume(m)

# ---- shared -----------------------------------------------------------------------------------------
static func _at(m, n: String) -> Vector3: return m.bones.get_bone_rest(m.bones.find_bone(n)).origin
## Puts a bone where `t` carries its place at rest.
static func _put(m, n: String, t: Transform3D, scale := Vector3.ONE) -> void:
	var b: int = m.bones.find_bone(n)
	m.bones.set_bone_pose_position(b, t * _at(m, n))
	m.bones.set_bone_pose_rotation(b, t.basis.get_rotation_quaternion())
	m.bones.set_bone_pose_scale(b, scale)
static func _pose(m, n: String, p: Vector3, q: Quaternion, scale := Vector3.ONE) -> void:
	var b: int = m.bones.find_bone(n)
	m.bones.set_bone_pose_position(b, p)
	m.bones.set_bone_pose_rotation(b, q)
	m.bones.set_bone_pose_scale(b, scale)
static func _arc(a: Vector3, b: Vector3) -> Quaternion: return Quaternion(a.normalized(), b.normalized())
## Turned by `r` and moved by `move`, round the point `c`.
static func _round(c: Vector3, r: Vector3, move := Vector3.ZERO) -> Transform3D:
	var q := Basis.from_euler(r)
	return Transform3D(q, c + move - q * c)
## A limb of two stiff pieces from the body to `goal`; its knee keeps to the side where it is at rest. `hand` turns what is at its end.
static func _limb(m, i: int, body: Transform3D, goal: Vector3, hand := Quaternion.IDENTITY) -> void:
	var h0 := _at(m, "hip_%d" % i)
	var k0 := _at(m, "knee_%d" % i)
	var f0 := _at(m, "foot_%d" % i)
	var h := body * h0
	var a := h0.distance_to(k0)
	var b := k0.distance_to(f0)
	var d := clampf(h.distance_to(goal), absf(a - b) + 0.01, a + b - 0.002)
	var way := (goal - h).normalized()
	var side := body * k0 - h
	side = (side - way * side.dot(way)).normalized()
	var x := (a * a - b * b + d * d) / (2.0 * d)
	var k := h + way * x + side * sqrt(maxf(a * a - x * x, 0.0))
	_pose(m, "hip_%d" % i, h, _arc(k0 - h0, k - h))
	_pose(m, "knee_%d" % i, k, _arc(f0 - k0, h + way * d - k))
	_pose(m, "foot_%d" % i, h + way * d, hand)
## Where foot `i` is in its step: forward and back, and lifted on the way forward.
static func _step(m, i: int, phase: float, long: float, high: float) -> Vector3:
	var u: float = m.steps + phase
	var w := minf(m.walk, 1.0)
	return _at(m, "foot_%d" % i) + Vector3(0, maxf(cos(u), 0.0) * high * w, sin(u) * long * w)
static func _blink(t: float) -> float: return 0.12 if fmod(t, 4.3) < 0.13 else 1.0

# ---- each of them -----------------------------------------------------------------------------------
static func _ovigia(m) -> void:
	var t: float = m.clock
	var shut := clampf(maxf(m.tuck, 1.0 if m.asleep else 0.0), 0.0, 1.0)
	var c := _at(m, "body")
	var hop := absf(sin(t * 7.0)) * 0.10 if m.hop > 0.0 else 0.0
	var up := lerpf(0.018 * sin(t * 2.4) - 0.07 * m.wind + 0.05 * m.strike + hop, 0.325 - c.y, shut)
	var body := _round(c, Vector3(0.05 * sin(t * 1.3) - 0.16 * m.wind + 0.30 * m.strike, 0.10 * sin(t * 0.8), 0.04 * sin(t * 1.7)) * (1.0 - shut), Vector3(0, up, -0.07 * m.wind + 0.16 * m.strike))
	_put(m, "body", body)
	_put(m, "eye", body * _round(_at(m, "eye"), Vector3(0.18 * sin(t * 0.9), 0.55 * sin(t * 0.55) * (1.0 - m.wind), 0) * (1.0 - shut)), Vector3(1, 1, 1))
	_put(m, "lid", body * _round(c, Vector3(0, t * 0.5 * (1.0 - shut), 0), Vector3(0, lerpf(0.022 + 0.012 * sin(t * 2.4 - 0.8) + 0.09 * m.wind + 0.05 * m.strike, -0.012, shut), 0)))
	for i in 6:
		if shut < 0.001:
			_limb(m, i, body, _step(m, i, PI * (i % 2), 0.13, 0.10) + Vector3(0, hop, 0))
			continue
		var h0 := _at(m, "hip_%d" % i)      # the shell closes: the legs fold into it
		var k0 := _at(m, "knee_%d" % i)
		var out := Vector3(h0.x, 0, h0.z).normalized()
		var fold := body.basis.get_rotation_quaternion() * Quaternion(Vector3.UP.cross(out).normalized(), OPEN * shut)
		var h := body * h0
		var k := h + fold * (k0 - h0)
		_pose(m, "hip_%d" % i, h, fold)
		_pose(m, "knee_%d" % i, k, _arc(_at(m, "foot_%d" % i) - k0, (Vector3(k.x, 0, k.z) - k).lerp(h - out * 0.05 - k, shut)))

static func _maoquina(m) -> void:
	var t: float = m.clock
	var w := minf(m.walk, 1.0)
	var c := _at(m, "body")
	var body := _round(c, Vector3(0.03 * sin(t * 1.1) + 0.06 * w - 0.12 * m.wind + 0.25 * m.strike, 0.08 * sin(t * 0.6), 0.03 * sin(t * 0.9)), Vector3(0.02 * sin(t * 0.7), 0.025 * sin(t * 1.8) - 0.05 * m.wind + (0.08 * absf(sin(t * 6.0)) if m.hop > 0.0 else 0.0), 0.10 * m.strike))
	_put(m, "body", body)
	_put(m, "head", body * _round(_at(m, "head"), Vector3(0.06 * sin(t * 1.4) - 0.2 * m.wind, 0.30 * sin(t * 0.5), 0.10 * sin(t * 0.8) + (0.5 if m.dizzy else 0.0)), Vector3(0, 0.014 * sin(t * 1.8 - 0.7), 0)))
	for i in 6:      # the hands on the ground; each pats it now and then
		var pat := maxf(0.0, sin(t * 1.3 + i * 2.1) - 0.93) * 0.8 * (1.0 - w)
		_limb(m, i, body, _step(m, i, PI * ((i + i / 3) % 2), 0.17, 0.16) + Vector3(0, pat, 0), Quaternion.from_euler(Vector3(-0.5 * maxf(cos(m.steps + PI * ((i + i / 3) % 2)), 0.0) * w, 0, 0)))
	var ask := Vector3(0.02 * sin(t * 1.2), 0.03 * sin(t * 1.7), 0.02 * sin(t * 0.9))
	_limb(m, 6, body, body * (_at(m, "foot_6") + ask + Vector3(0.10, 0.42, -0.16) * m.wind + Vector3(-0.20, -0.30, 0.22) * m.strike), body.basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(0.15 * sin(t * 1.7) + 1.1 * m.wind, 0, 0)))
	_limb(m, 7, body, body * (_at(m, "foot_7") + Vector3(0, 0.012 * sin(t * 1.4), 0) + Vector3(-0.30, 0.34, -0.10) * m.wind + Vector3(0.10, -0.35, 0.35) * m.strike), body.basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(1.3 * m.strike, 0, 0.05 * sin(t * 1.1))))

static func _vertebrilho(m) -> void:
	var t: float = m.clock
	var w := minf(m.walk, 1.0)
	var place: Array[Vector3] = []
	for i in 7:
		var c := _at(m, "seg_%d" % i)
		var lag := i * 0.75
		var away: float = 0.10 * m.wind * (3 - i) + (0.45 * m.strike if i == 0 else 0.0) + (0.20 * m.strike if i == 1 else 0.0)      # it stretches, and its head leaps
		var move := Vector3(0.05 * sin(t * 1.2 - lag) + 0.07 * w * sin(m.steps * 0.5 - lag), 0.030 * sin(t * 1.6 - lag) + 0.03 * w * sin(m.steps - lag) + (0.12 * absf(sin(t * 6.0 - lag)) if m.hop > 0.0 else 0.0), away)
		var body := _round(c, Vector3(0.05 * sin(t * 1.1 - lag) - (0.15 * m.wind if i == 0 else 0.0), 0.06 * sin(t * 0.9 - lag), 0.05 * sin(t * 1.3 - lag)), move)
		_put(m, "seg_%d" % i, body)
		_put(m, "bead_%d" % i, body, Vector3.ONE * (1.0 + 0.10 * sin(t * 3.0 - lag) + (0.7 * m.wind if i == 0 else 0.0)))
		place.append(body * c)
		if i == 0:
			var ajar: float = 0.42 + 0.10 * sin(t * 0.9) + 1.00 * maxf(m.wind, m.strike) + (0.8 if m.hop > 0.0 else 0.0)
			if m.asleep: ajar = 0.0
			for s in [["door_l", 1.0], ["door_r", -1.0]]: _put(m, s[0], body * _round(_at(m, s[0]), Vector3(0, s[1] * ajar, 0)))
		for j in 2: _limb(m, i * 2 + j, body, _step(m, i * 2 + j, PI * j - lag, 0.13, 0.12) + Vector3(0, 0, away))
	for i in 6:
		var a := _at(m, "seg_%d" % (i + 1)) - _at(m, "seg_%d" % i)
		var b := place[i + 1] - place[i]
		_pose(m, "beam_%d" % i, place[i], _arc(a, b))
		m.bones.set_bone_pose_scale(m.bones.find_bone("beam_%d" % i), Vector3.ONE * b.length() / a.length())

static func _pendulume(m) -> void:
	var t: float = m.clock
	var c := _at(m, "body")
	var swing: float = 0.20 * sin(t * 1.5) * (1.0 - m.wind) * (1.0 - m.strike) + 0.85 * m.wind - 0.70 * m.strike
	var body := _round(c, Vector3(-0.10 * swing, 0.05 * sin(t * 0.5), 0.02 * sin(t * 0.8)), Vector3(0.03 * sin(t * 0.6), 0.03 * sin(t * 1.5) - 0.10 * m.wind + (0.18 * absf(sin(t * 4.0)) if m.hop > 0.0 else 0.0), -0.05 * swing))
	_put(m, "body", body)
	var tick := t * 1.5 / PI      # the halo moves on by one doorway with each swing
	_put(m, "ring", body * _round(_at(m, "ring"), Vector3(0.05 * sin(t * 0.7), (floorf(tick) + smoothstep(0.0, 0.25, fposmod(tick, 1.0))) * TAU / 12.0, 0.04 * sin(t * 0.9)), Vector3(0, 0.02 * sin(t * 1.1), 0)))
	_put(m, "weight", body * _round(c, Vector3(swing, 0, 0.05 * sin(t * 0.75))))
	for i in 3: _limb(m, i, body, _step(m, i, TAU * i / 3.0, 0.32, 0.45))
