extends "res://showcase/aspect.gd"
## Rascunho, the aspect of Wisdom (Chokhmah): a snail of ink, about a hundred metres long, with a scroll for a shell. Model: tools/sculpt/rascunho.py.

var crawl := 0.0             # 1 on its way
var dip := 0.0               # 1 its pens on the ground, writing
var sway := 0.0              # its head to the side
var hide := 0.0              # 1 drawn in under its shell

func _model() -> String: return "rascunho"
func _size() -> float: return 10.0
func _inside() -> Array: return ["web", "lamp", "core", "core_b", "word"]

func _materials() -> Dictionary:
	var ink := _c("2c3a94", Color(0.42, 0.42, 0.80), {"gloss": 0.8, "rim": 0.5}, 2.2)
	return {"ink": ink, "ink_b": _c("5a78dc", Color(0.50, 0.50, 0.86), {"gloss": 0.6, "rim": 0.3}), "ink_c": _c("4a3cb0", Color(0.46, 0.42, 0.82), {"gloss": 0.7, "rim": 0.4}), "drop": _c("1c2460", Color(0.5, 0.5, 0.85), {"gloss": 1.0, "rim": 0.6}), "star": _glow("ffeeb8", 1.05, 1.4), "mouth": _c("141a48", Color(0.6, 0.6, 0.9)),
		"orb": _c("fff6e0", Color(0.74, 0.70, 0.88), {"gloss": 0.8}), "iris": _glow("ffc24a", 1.0, 1.2), "iris_b": _glow("ff7a4a", 1.0, 1.2), "pupil": _c("141a48", Color(0.6, 0.6, 0.9), {"gloss": 0.5}), "glint": _glow("ffffff", 1.0, 1.0), "gold": _c("f2b646", Color(0.66, 0.48, 0.54), {"gloss": 1.0}, 1.2), "red": _c("cc3a3e", Color(0.60, 0.42, 0.60), {"gloss": 0.5}), "wood": _c("8a4a34", Color(0.56, 0.44, 0.64)), "steel": _c("d8dce8", Color(0.56, 0.54, 0.78), {"gloss": 1.0}),
		"teal": _c("2a9a9c", Color(0.48, 0.52, 0.78)), "teal_b": _c("e8f0e4", Color(0.66, 0.66, 0.86)), "paper": _c("fbe6bc", Color(0.72, 0.58, 0.72), {}, 1.6), "paper_b": _c("e8c890", Color(0.66, 0.52, 0.68)), "border": _c("2f5fae", Color(0.52, 0.52, 0.80)), "edge": _c("fff4da", Color(0.72, 0.62, 0.76)), "text": _c("33407e", Color(0.66, 0.62, 0.86)),
		"core": _glow("ffffff", 1.2, 1.5), "core_b": _glow("ffe08a", 1.1, 1.4), "word": _glow("3a3cc8", 1.0, 1.2), "web": _glow("ffe9a8", 1.0, 1.2), "lamp": _glow("fffbe8", 1.0, 1.5)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	var g := sin(t * 1.6) * crawl
	_bone("root")
	_bone("body", Vector3(0.012 * b, 0, 0.012 * sin(t * 0.5)), Vector3(1.0 - 0.02 * g, 1.0 + 0.015 * b, 1.0 + 0.04 * g))
	_bone("tail0", Vector3(0, 0.08 * sin(t * 0.5), 0))
	_bone("tail1", Vector3(0.03 * b, 0.12 * sin(t * 0.5 - 0.9), 0))
	_bone("neck0", Vector3(0.03 * b + 0.18 * dip + 0.25 * hide, 0.22 * sway, 0), Vector3.ONE, Vector3(0, 0, -0.5 * hide))
	_bone("neck1", Vector3(0.03 * sin(t * 0.8 - 0.6) + 0.22 * dip - 0.12 * rage, 0.22 * sway, 0), Vector3.ONE, Vector3(0, 0, -0.5 * hide))
	_bone("head", Vector3(0.04 * sin(t * 0.8 - 1.2) - 0.18 * dip, 0.25 * sway + 0.05 * sin(t * 0.37), 0.04 * sin(t * 0.45)), Vector3.ONE, Vector3(0, 0, -0.4 * hide))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		var ph := t * 0.7 + m * 0.8
		for i in 3: _bone("stalk%d_%s" % [i, s], Vector3(0.08 * sin(ph - i * 0.7) + 0.35 * hide - 0.10 * rage, 0, m * (0.05 * cos(ph - i * 0.6) - 0.10 * o)))
		_bone("eye_" + s, Vector3(0.10 * sin(t * 0.6 + m) + 0.25 * dip, 0.16 * sin(t * 0.43 + m * 1.3), 0))
		_bone("lid_" + s, Vector3(0.8 if asleep or fmod(t + m * 0.05, 5.9) < 0.2 else -0.4 * maxf(rage, o), 0, 0))
		_bone("rings_" + s, Vector3(0, t * 0.35 * m, 0.2 * sin(t * 0.5)))
		_bone("pen0_" + s, Vector3(0.10 * sin(t * 1.1 + m) + 0.25 * dip, m * 0.08 * sin(t * 0.9), 0))
		_bone("pen1_" + s, Vector3(0.10 * sin(t * 1.1 + m - 0.7) + 0.12 * dip * sin(t * 6.0 + m), 0.12 * dip * cos(t * 6.0), 0))
		_bone("pen2_" + s, Vector3(0.12 * sin(t * 1.1 + m - 1.4), 0, 0))
	_bone("shell", Vector3(0.015 * b, 0, 0.02 * sin(t * 0.5 - 0.5)), Vector3.ONE, Vector3(0, 0.02 * b + 1.15 * o, 0))
	for k in 3:                                          # the turns of the scroll come apart and spin about different axes
		var way: Vector3 = [Vector3(0.9 * t, 0.7, 0.4), Vector3(-0.45 * t, 0.85, 0.1), Vector3(0.10 * sin(t * 0.4), 0.22, 0.16)][k]
		_bone("wrap%d" % k, Vector3(fmod(way.x, TAU) if o > 0.0 else 0.0, way.y, way.z) * o, Vector3(lerpf(1.0, [0.5, 0.42, 0.62][k], o), lerpf(1.0, [1.45, 1.40, 1.32][k], o), lerpf(1.0, [1.45, 1.40, 1.32][k], o)))
	for k in 5: _bone("end%d" % k, Vector3((0.05 + 0.02 * k) * sin(t * 1.0 - k * 0.8) - 0.42 * o, 0, 0.02 * sin(t * 0.7 - k)))
	var inside := Vector3.ONE * maxf(0.001, o)
	_bone("point", Vector3(t * 0.3, t * 0.5, 0), inside * (1.0 + 0.08 * sin(t * 2.6)))
	_bone("words", Vector3(0, t * 0.12, 0), inside)
	_bone("halo", Vector3.ZERO, inside)
