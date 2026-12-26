extends "res://showcase/aspect.gd"
## What the designs of the long dragon for the aspect of Understanding (Binah) share: how they wind, and their light. Models: tools/sculpt/dragons.py.

const SPINE := 26            # spine0 is the neck, the last one the tail
var wave := 1.0              # how strongly its body winds
var gape := 0.0              # 1 its jaws wide open
var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head down
var reach := 0.0             # 1 its left claw held out

func _size() -> float: return 8.0
func _inside() -> Array: return ["web", "lamp", "leap"]
func _tints() -> Dictionary: return {}             # scale, scale_b, skin, belly, belly_b, mane, mane_b, horn, claw, eye, light, spark

func _materials() -> Dictionary:
	var c := _tints()
	var cool := Color(0.56, 0.54, 0.82)
	var d := {"void": _c("151226", Color(0.6, 0.6, 0.85)), "pupil": _c("151226", Color(0.6, 0.6, 0.85)), "tongue": _c("c8486a", Color(0.64, 0.44, 0.64)), "mouth": _c("4a1838", Color(0.6, 0.42, 0.62)), "under": _c(c.scale_b, cool), "eye": _glow(c.eye, 1.15, 1.6), "cloud": _c(c.get("cloud", "ffffff"), Color(0.60, 0.58, 0.84), {"rim": 0.4}, 2.0), "edge": _c(c.get("edge", c.horn), cool)}
	for n in ["scale", "scale_b", "skin"]: d[n] = _c(c[n], c.get("shade", cool), {"gloss": 0.12, "rim": 0.45}, 1.8)
	for n in ["belly", "belly_b"]: d[n] = _c(c[n], c.get("shade_b", Color(0.66, 0.62, 0.88)), {}, 1.6)
	for n in ["mane", "mane_b", "whisk"]: d[n] = _c(c.get(n, c.mane), c.get("shade_b", Color(0.66, 0.62, 0.88)), {"rim": 0.3}, 1.6)
	d.horn = _c(c.horn, cool, {"gloss": 0.7}, 1.6)
	d.claw = _c(c.claw, Color(0.66, 0.62, 0.86), {"gloss": 0.6}, 1.4)
	d.horn_b = _glow(c.light, 1.1, 1.7)
	for n in ["bolt", "arc", "leap"]: d[n] = _glow(c.light, 1.1, 1.7)
	for n in ["pearl", "web", "lamp"]: d[n] = _glow(c.spark, 1.1, 1.5)
	return d

func _move(t: float, o: float) -> void:
	_bone("root", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.06 * sin(t * 0.7), 0))
	for i in SPINE:
		var k := wave * (0.4 + 0.6 * float(i) / SPINE)
		_bone("spine%d" % i, Vector3(0.022 * sin(t * 1.1 + i * 0.7), 0.028 * sin(t * 0.9 + i * 0.55 + 1.0), 0) * k)
	_bone("head", Vector3(0.05 * sin(t * 0.7) + 0.6 * bow - 0.12 * rage, 0.6 * sway + 0.07 * sin(t * 0.4), 0.05 * sin(t * 0.33)))
	_bone("jaw", Vector3(0.16 + 0.03 * sin(t * 0.8) + 0.38 * maxf(gape, maxf(0.6 * rage, 0.7 * o)), 0, 0))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		for i in 4: _bone("whisk%d_%s" % [i, s], Vector3(0.10 * sin(t * 1.7 - i * 0.9 + m), m * 0.14 * sin(t * 1.3 - i * 0.8), 0))
		for n in ["fore_", "hind_"]: for i in 3:
			if bones.find_bone(n + s + str(i)) >= 0: _bone(n + s + str(i), Vector3(0.04 * sin(t * 0.9 + i * 0.7 + m) - (0.35 * reach if n == "fore_" and s == "l" and i == 0 else 0.0), 0, 0))
	if bones.find_bone("pearl") >= 0: _bone("pearl", Vector3(t * 0.5, t * 0.9, 0), Vector3.ONE * (1.0 + 0.05 * sin(t * 9.0) + 0.4 * o), Vector3(0, 0.05 * sin(t * 1.3) + 0.3 * o, 0))
	for i in 8:
		if bones.find_bone("cloud%d" % i) >= 0: _bone("cloud%d" % i, Vector3.ZERO, Vector3.ONE * (1.0 + 0.03 * sin(t * 0.8 + i)), Vector3(0.15 * sin(t * 0.3 + i * 2.0), 0.08 * sin(t * 0.5 + i), 0))
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))
