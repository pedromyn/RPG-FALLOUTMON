extends RefCounted
## The two that trick you: Matreira, whose seven tails are foxes too, and Miragem on its short legs: colours and movement, for monster.gd. The models come from tools/sculpt/foxes.py.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["matreira", "miragem"]

static func materials(m) -> Dictionary:
	var glow := func(tint: String) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": 1.1})
	if m.species == "matreira":
		return {"fur": m._c("e8622c", Color(0.60, 0.40, 0.62), {"rim": 0.35}, 1.6), "cream": m._c("fff0dc", Color(0.74, 0.66, 0.84), {}, 1.4), "dark": m._c("2c2038", Color(0.56, 0.50, 0.76), {"gloss": 0.4}, 1.3), "inner": m._c("f0a088", Color(0.68, 0.48, 0.68), {}, 0.0), "mouth": m._c("8a1f3c", Color(0.6, 0.42, 0.62), {}, 0.0), "teeth": m._c("fffaf0", Color(0.76, 0.72, 0.88), {}, 0.0), "pupil": m._c("20142c", Color(0.6, 0.55, 0.8), {}, 0.0),
			"eye_a": glow.call("4ad8ff"), "eye_b": glow.call("7cf06a"), "eye_c": glow.call("ffd23c"), "eye_d": glow.call("ff6ad0")}
	var moon: ShaderMaterial = glow.call("fff3c4")
	m.glowing.append(moon)
	return {"fur": m._c("e08a4c", Color(0.62, 0.44, 0.70), {"rim": 0.4}, 1.6), "night": m._c("3a2a78", Color(0.46, 0.42, 0.80), {"rim": 0.6}, 1.6), "haze": m._c("ffd9a8", Color(0.78, 0.60, 0.80), {"rim": 0.6}, 1.2), "cream": m._c("ffeccc", Color(0.74, 0.62, 0.80), {}, 1.2), "dark": m._c("2a1c48", Color(0.55, 0.48, 0.78), {"gloss": 0.5}, 0.8), "inner": m._c("c65a78", Color(0.62, 0.46, 0.72), {}, 0.0), "mouth": m._c("7a2250", Color(0.6, 0.45, 0.7), {}, 0.0), "teeth": m._c("fff6e6", Color(0.74, 0.70, 0.88), {}, 0.0),
		"eye": glow.call("7af0ff"), "pupil": m._c("1c1238", Color(0.6, 0.55, 0.85), {}, 0.0), "star": glow.call("ffe9b8"), "moon": moon, "ring": glow.call("ffc890")}

static func animate(m) -> void:
	var t: float = m.clock
	var b := sin(t * 2.2)
	var pace := minf(m.walk, 1.0)
	var up := 0.0
	if m.hop > 0.0: up = 0.34 * absf(sin((1.4 - m.hop) / 0.7 * PI))
	var gather: float = m.wind * (1.0 - m.strike)
	m._bone("root", Vector3(0, m.spin * t * 15.0, 0), Vector3(1.0 - 0.008 * b + 0.04 * gather, 1.0 + 0.014 * b - 0.10 * gather + 0.08 * m.strike, 1.0 + 0.10 * m.strike), Vector3(0, up + 0.05 * absf(sin(m.steps)) * pace, 0))
	m._bone("body", Vector3(0.05 * sin(m.steps * 2.0) * pace - 0.12 * gather + 0.10 * m.strike + (0.10 if m.asleep else 0.0), 0, 0.03 * sin(m.steps) * pace))
	for i in 4:
		var gait := sin(m.steps + (0.0 if i == 0 or i == 3 else PI)) * pace
		m._bone("limb_%d" % i, Vector3(0.70 * gait + (0.35 * gather - 0.95 * m.strike if i < 2 else 0.25 * gather + 0.80 * m.strike), 0, 0))
	var nod := Vector3(0.04 * sin(t * 1.3) - 0.22 * gather + 0.28 * m.strike + (0.45 if m.asleep else 0.0), 0.16 * sin(t * 0.7) * (1.0 - pace), 0.08 * sin(t * 0.9))
	if m.dizzy: nod += Vector3(0.18 * sin(t * 6.0), 0, 0.22 * cos(t * 6.0))
	m._bone("head", nod, Vector3.ONE * (1.0 - 0.45 * m.tuck))
	m._bone("head_jaw", Vector3(0.04 + 0.45 * m.strike + 0.12 * gather, 0, 0))
	for s in [["head_earl", 1.0], ["head_earr", -1.0]]: m._bone(s[0], Vector3(-0.45 * m.strike - 0.25 * pace, 0, s[1] * 0.18 * pow(maxf(0.0, sin(t * 1.4 + s[1])), 8.0)))
	if m.species == "matreira": _matreira(m, t, pace, gather)
	else:
		for i in 2: m._bone("tail%d" % i, Vector3(0.10 * sin(t * 1.7 - i * 0.8) - 0.30 * pace, 0.20 * sin(t * 1.9 - i * 0.9), 0))
		m._bone("moon", Vector3(0, t * 0.8, 0.3 * sin(t * 0.6)), Vector3.ONE * (0.001 if m.empty else 1.0 + 0.04 * sin(t * 2.4) + 0.35 * gather))

## Each tail minds its own business until all of them bite.
static func _matreira(m, t: float, pace: float, gather: float) -> void:
	for i in 7:
		var side := (i - 3) / 3.0
		var talk := pow(maxf(0.0, sin(t * 0.9 - i * 0.9)), 4.0)      # they speak one after the other
		m._bone("tail%d_0" % i, Vector3(0.07 * sin(t * 1.1 + i * 1.3) - 0.35 * pace - 0.30 * gather + 0.85 * m.strike, 0.05 * sin(t * 0.8 + i), -side * (0.10 * gather - 0.25 * m.strike) + 0.05 * sin(t * 1.0 + i * 2.0)))
		for j in [1, 2]: m._bone("tail%d_%d" % [i, j], Vector3(0.10 * sin(t * 1.4 - j * 0.8 + i * 1.3) + 0.25 * m.strike - 0.10 * pace, 0, 0.08 * sin(t * 1.2 - j * 0.7 + i * 1.7)))
		m._bone("face%d" % i, Vector3(0.10 * sin(t * 0.9 + i) - 0.15 * talk - 0.30 * m.strike, 0.30 * sin(t * 0.6 + i * 2.1) + side * 0.10, 0.15 * sin(t * 0.7 + i * 1.1)))
		m._bone("face%d_jaw" % i, Vector3(0.05 + 0.30 * talk * absf(sin(t * 11.0)) + 0.50 * m.strike + 0.15 * gather, 0, 0))
