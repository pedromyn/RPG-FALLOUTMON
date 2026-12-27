extends RefCounted
## Two that look like omens: Unissono, a sleeping face in a halo of sleeping children, with six hands and no arms, and Alvorada, a moth with the last sunrise on her wings. Colours and movement, for monster.gd.
## The models come from tools/sculpt/unissono.py and tools/sculpt/alvorada.py. Both hover, so walking only makes them lean.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["unissono", "alvorada"]

static func materials(m) -> Dictionary:
	var glow := func(tint: String, power: float) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	if m.species == "unissono":
		return {"cream": m._c("fdf3e0", Color(0.76, 0.66, 0.80), {"rim": 0.25}, 2.2), "gold": m._c("f0b440", Color(0.76, 0.52, 0.52), {"gloss": 0.5, "rim": 0.3}, 1.8), "gold_b": m._c("d08e30", Color(0.72, 0.50, 0.54), {"gloss": 0.4}, 1.4), "deep": m._c("2c2470", Color(0.52, 0.46, 0.76), {"rim": 0.2}, 1.6), "skin": m._c("fff6ec", Color(0.80, 0.66, 0.76), {"rim": 0.3}, 1.8), "line": m._c("6a4030", Color(0.7, 0.6, 0.7)), "lip": m._c("e09a86", Color(0.74, 0.60, 0.70)), "hair": m._c("fbeec4", Color(0.80, 0.68, 0.74), {"rim": 0.4}, 1.8),
		"lamp": glow.call("fff0a8", 1.2), "sleep": glow.call("ffdf80", 1.0), "child": m._c("fffaf0", Color(0.86, 0.66, 0.66)), "core": glow.call("fffbe6", 1.3), "inner": glow.call("ffd870", 1.0)}
	return {"down": m._c("fffaf2", Color(0.74, 0.68, 0.88), {"rim": 0.4}, 2.2), "gold": m._c("ffc65a", Color(0.76, 0.58, 0.62), {"rim": 0.3}, 1.4), "vein": m._c("fff2dc", Color(0.78, 0.68, 0.82)), "day": m._c("fff6e2", Color(0.84, 0.74, 0.86)), "dawn": m._c("ffd884", Color(0.84, 0.66, 0.76)), "peach": m._c("ffaf80", Color(0.80, 0.60, 0.76)), "rose": m._c("f47c8e", Color(0.74, 0.56, 0.80)), "dusk": m._c("8a5ab0", Color(0.66, 0.56, 0.86)), "night": m._c("2c2664", Color(0.62, 0.56, 0.90)),
		"sun": glow.call("fffbe4", 1.1), "sun_b": glow.call("ffe49a", 1.0), "orb": glow.call("fff0c0", 1.0), "ray": glow.call("ffd68a", 1.0)}

static func animate(m) -> void:
	var gather: float = m.wind * (1.0 - m.strike)
	var up := 0.0
	if m.hop > 0.0: up = 0.34 * absf(sin((1.4 - m.hop) / 0.7 * PI))
	var nod := Vector3(0.45 if m.asleep else 0.0, 0, 0)
	if m.dizzy: nod += Vector3(0.18 * sin(m.clock * 6.0), 0, 0.22 * cos(m.clock * 6.0))
	if m.species == "unissono": _unissono(m, m.clock, gather, up, nod)
	else: _alvorada(m, m.clock, gather, up, nod)

## The hands open wide and the face parts before a blow; then all of them close. While they are out clapping (empty) the middle ones are gone.
static func _unissono(m, t: float, gather: float, up: float, nod: Vector3) -> void:
	var pace := minf(m.walk, 1.5)
	var o := maxf(gather, m.strike * 0.8)
	m._bone("root", Vector3(0, m.spin * t * 15.0, 0), Vector3.ONE * (1.0 - 0.45 * m.tuck), Vector3(0, up + 0.05 + 0.04 * sin(t * 1.5) - (0.10 if m.asleep else 0.0), 0))
	m._bone("body", Vector3(0.03 * sin(t * 1.1) + 0.14 * pace + 0.20 * m.strike - 0.12 * gather, 0, 0.03 * sin(t * 0.9)))
	m._bone("chest", Vector3(0.02 * sin(t * 1.7) + 0.12 * m.strike, 0, 0))
	m._bone("neck", Vector3(0.05 - 0.08 * pace, 0, 0))
	m._bone("head", Vector3(0.08 - 0.12 * gather + 0.12 * m.strike, 0.10 * sin(t * 0.5), 0.06 * sin(t * 0.7)) + nod)
	for s in [["l", 1.0], ["r", -1.0]]:
		m._bone("face_" + s[0], Vector3(0, s[1] * 0.7 * o, s[1] * -0.10 * o), Vector3.ONE, Vector3(s[1] * 0.10 * o, 0, 0.012 * o))
		for h in [["up_", 0.0, 0.40], ["mid_", 1.7, 0.10], ["low_", 3.1, 0.05]]:
			var f: float = sin(t * 1.6 + h[1] + s[1])
			var gone: bool = m.empty and h[0] == "mid_"
			m._bone(h[0] + s[0], Vector3(0.10 * f - 0.4 * gather + 0.5 * m.strike, s[1] * (0.08 * f - 0.7 * m.strike), s[1] * (0.05 * f + 0.20 * gather)), Vector3.ONE * (0.001 if gone else 1.0),
				Vector3(s[1] * (0.14 * gather - 0.36 * m.strike), 0.04 * f + h[2] * (0.5 * gather - 0.6 * m.strike), 0.32 * m.strike - 0.10 * pace - 0.08 * gather))
		for i in 9:
			for j in 3: m._bone("h%d%d_%s" % [i, j, s[0]], Vector3(0.08 * sin(t * 1.5 - j * 0.9 + i) + 0.16 * pace, 0, s[1] * (0.07 * sin(t * 1.2 - j * 0.8 + i * 1.3) + 0.12 * gather)))
	m._bone("ring", Vector3(0, 0, 0.03 * sin(t * 0.6)))
	m._bone("rays", Vector3(0, 0, -0.25 * t), Vector3.ONE * (1.0 + 0.12 * o))
	for k in 12:
		var a := k * TAU / 12.0
		var far: float = 0.16 * o * (1.0 + 0.2 * sin(t * 3.0 + k * 1.9))
		m._bone("arc%d" % k, Vector3.ZERO, Vector3.ONE, Vector3(sin(a) * far, cos(a) * far, 0))

## Wings back before a blow, and forward with it. The eyes on them open while she gathers it.
static func _alvorada(m, t: float, gather: float, up: float, nod: Vector3) -> void:
	var pace := minf(m.walk, 1.5)
	var fast := 3.2 + 1.6 * pace
	var f: float = sin(t * fast) * (0.35 if m.asleep else 1.0)
	var o := clampf(gather + m.strike, 0.0, 1.0)
	m._bone("root", Vector3(0, m.spin * t * 15.0, 0), Vector3.ONE * (1.0 - 0.45 * m.tuck), Vector3(0, up + 0.10 - 0.06 * f - (0.16 if m.asleep else 0.0), 0))
	m._bone("body", Vector3(0.05 * sin(t * fast - 0.6) + 0.22 * pace - 0.18 * gather + 0.22 * m.strike, 0, 0.03 * sin(t * 0.9)))
	m._bone("abdomen", Vector3(0.06 * sin(t * fast - 1.0) - 0.10 * pace, 0, 0))
	m._bone("tip", Vector3(0.10 * sin(t * fast - 1.5) - 0.12 * pace, 0, 0))
	m._bone("head", Vector3(0.08 + 0.03 * f - 0.16 * pace, 0.16 * sin(t * 0.6), 0.06 * sin(t * 0.8)) + nod)
	for s in [["l", 1.0], ["r", -1.0]]:
		var wide: float = 0.20 * f - 0.45 * gather + 0.95 * m.strike + (0.9 if m.asleep else 0.0)
		m._bone("fore_" + s[0], Vector3(0.04 * f, s[1] * -wide, s[1] * (0.07 * f + 0.10 * gather)))
		m._bone("hind_" + s[0], Vector3(0.04 * f, s[1] * -(0.16 * sin(t * fast - 0.5) - 0.40 * gather + 0.80 * m.strike + (0.8 if m.asleep else 0.0)), s[1] * (0.05 * sin(t * fast - 0.5) - 0.06 * gather)))
		for w in ["foreeye_", "hindeye_"]: m._bone(w + s[0], Vector3.ZERO, Vector3(maxf(0.001, o), maxf(0.001, minf(1.0, o * 1.5)), 1.0))
		m._bone("ant0_" + s[0], Vector3(0.08 * sin(t * 1.8 + s[1]) + 0.15 * pace, 0, s[1] * 0.08 * sin(t * 1.6)))
		m._bone("ant1_" + s[0], Vector3(0.12 * sin(t * 1.8 + s[1] - 0.8) + 0.15 * pace, 0, s[1] * 0.10 * sin(t * 1.6 - 0.8)))
		for i in 3:
			m._bone("leg%da_%s" % [i, s[0]], Vector3(0.06 * sin(t * 1.8 + i) + 0.20 * pace, 0, 0))
			m._bone("leg%db_%s" % [i, s[0]], Vector3(0.08 * sin(t * 1.8 + i - 0.7) + 0.20 * pace, 0, 0))
	m._bone("halo", Vector3(0, 0, 0.4 * t), Vector3.ONE * maxf(0.001, o))
