extends "res://showcase/aspect.gd"
## Dobra, the aspect of Understanding (Binah): a dragon of about three hundred metres that carries the city's current. Model: tools/sculpt/dobra.py.

const SPINE := 26            # spine0 is the neck, the last one the tail
var wave := 1.0              # how strongly its body winds
var gape := 0.0              # 1 its jaws wide open
var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head down
var reach := 0.0             # 1 the claw with the pearl held out

func _model() -> String: return "dobra"
func _size() -> float: return 8.0
func _inside() -> Array: return ["web", "lamp", "leap"]

func _materials() -> Dictionary:
	var mane := {"rim": 0.3}
	return {"scale": _c("1f9a78", Color(0.44, 0.48, 0.74), {"gloss": 0.7, "rim": 0.25}, 1.8), "scale_b": _c("157a66", Color(0.44, 0.50, 0.76), {"gloss": 0.7, "rim": 0.25}, 1.8), "scale_c": _c("38c496", Color(0.48, 0.56, 0.78), {"gloss": 0.7}, 1.8), "edge": _c("e8b44a", Color(0.62, 0.48, 0.58), {"gloss": 0.8}), "under": _c("0e4a44", Color(0.5, 0.5, 0.8)), "belly": _c("fbe3ae", Color(0.70, 0.56, 0.70), {}, 1.6), "belly_b": _c("f0cc86", Color(0.68, 0.54, 0.68), {}, 1.6),
		"mane": _c("e8432e", Color(0.62, 0.40, 0.60), mane, 1.6), "mane_b": _c("ff7a36", Color(0.68, 0.44, 0.60), mane, 1.6), "tuft": _c("fff2d4", Color(0.70, 0.64, 0.84), mane, 1.6), "tuft_b": _c("ffd98a", Color(0.70, 0.56, 0.70), mane, 1.6), "gold": _c("f4bc48", Color(0.64, 0.48, 0.54), {"gloss": 1.0}, 1.4), "gold_b": _c("d08c2c", Color(0.60, 0.46, 0.54), {"gloss": 0.9}, 1.4), "copper": _c("d8703a", Color(0.58, 0.42, 0.58), {"gloss": 1.0}, 1.2), "china": _c("f4f8ff", Color(0.62, 0.66, 0.92), {"gloss": 1.0}, 1.2), "claw": _c("fff4dc", Color(0.68, 0.62, 0.82), {"gloss": 0.6}, 1.2),
		"void": _c("102a30", Color(0.6, 0.6, 0.85)), "tongue": _c("e0485a", Color(0.64, 0.44, 0.64)), "mouth": _c("7a1c34", Color(0.6, 0.42, 0.62)), "eye": _glow("fff07a", 1.15, 1.6), "neon": _glow("5cf4ff", 1.05, 1.5), "arc": _glow("8af6ff", 1.2, 1.7), "leap": _glow("b4fbff", 1.2, 1.7), "spark": _glow("7af0ff", 1.1, 1.6), "plasma": _glow("f0ffff", 1.2, 1.6), "web": _glow("7af0ff", 1.0, 1.2), "lamp": _glow("f4ffff", 1.0, 1.4)}

func _move(t: float, o: float) -> void:
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.06 * sin(t * 0.7), 0))
	for i in SPINE:
		var k := wave * (0.4 + 0.6 * float(i) / SPINE)
		_bone("spine%d" % i, Vector3(0.030 * sin(t * 1.1 + i * 0.7), 0.036 * sin(t * 0.9 + i * 0.55 + 1.0), 0) * k)
	_bone("head", Vector3(0.05 * sin(t * 0.7) + 0.6 * bow - 0.12 * rage, 0.6 * sway + 0.07 * sin(t * 0.4), 0.05 * sin(t * 0.33)))
	_bone("jaw", Vector3(0.24 + 0.03 * sin(t * 0.8) + 0.34 * maxf(gape, maxf(0.6 * rage, 0.7 * o)), 0, 0))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		for i in 4: _bone("whisk%d_%s" % [i, s], Vector3(0.10 * sin(t * 1.7 - i * 0.9 + m), m * 0.14 * sin(t * 1.3 - i * 0.8), 0))
		for n in ["fore_", "hind_"]:
			for i in 3: _bone(n + s + str(i), Vector3((0.05 if n == "fore_" else 0.015) * sin(t * 0.9 + i * 0.7 + m) - (0.35 * reach if n == "fore_" and s == "l" and i == 0 else 0.0), 0, 0))
	_bone("pearl", Vector3(t * 0.5, t * 0.9, 0), Vector3.ONE * (1.0 + 0.05 * sin(t * 9.0) + 0.5 * o), Vector3(0, 0.05 * sin(t * 1.3) + 0.3 * o, 0))
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
	var flick := 0.85 + 0.25 * absf(sin(t * 13.0) * sin(t * 7.3))           # the current is never quite steady
	for h in hot: if h[2] >= 1.6: h[1] = 1.15 * flick
