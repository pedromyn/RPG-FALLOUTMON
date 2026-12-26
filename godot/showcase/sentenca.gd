extends "res://showcase/aspect.gd"
## Sentenca, the aspect of Severity (Gevurah): a stag beetle of concrete with a guillotine for jaws, about seventy metres long. Model: tools/sculpt/sentenca.py.

var stride := 0.0            # 1 walking
var pace := 0.0              # where in its step it is
var bite := 0.0              # 1 jaws wide apart, -1 shut
var rear := 0.0              # 1 its front lifted off the ground
var sway := 0.0              # its head to the side

func _model() -> String: return "sentenca"
func _size() -> float: return 7.0
func _inside() -> Array: return ["web", "lamp", "blade", "ember", "scale"]

func _materials() -> Dictionary:
	var iron := {"gloss": 0.7, "rim": 0.35}
	return {"slab": _c("8e90a6", Color(0.50, 0.48, 0.72), {"rim": 0.35}, 2.0), "under": _c("6a3a3c", Color(0.6, 0.45, 0.6)), "shell": _c("3a3850", Color(0.52, 0.48, 0.74), iron, 1.6), "iron": _c("2e2c40", Color(0.52, 0.48, 0.74), iron, 1.6), "iron_b": _c("454258", Color(0.52, 0.48, 0.74), iron, 1.6),
		"steel": _c("c8cede", Color(0.52, 0.50, 0.74), {"gloss": 1.0}), "edge": _glow("ff7a2c", 1.0, 1.35), "rim": _glow("ff8a3a", 0.95, 1.3), "slit": _glow("ffc06a", 1.25, 1.6), "fire": _glow("ffae4c", 1.0, 1.35), "furnace": _glow("ff6a24", 0.9, 1.05), "void": _c("120e1e", Color(0.7, 0.6, 0.9)), "chain": _c("4a4860", Color(0.52, 0.48, 0.74), {"gloss": 0.6}),
		"blade": _glow("ff5a2a", 0.95, 1.1), "ember": _glow("ffd070", 1.1, 1.4), "scale": _glow("ffc85a", 1.0, 1.2), "web": _glow("ff9a4a", 1.0, 1.2), "lamp": _glow("ffe6b0", 1.0, 1.4)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.9)
	_bone("root")
	_bone("body", Vector3(-0.34 * rear, 0, 0.015 * sin(pace * TAU) * stride), Vector3.ONE, Vector3(0, 0.04 * b + 0.8 * rear + 0.5 * o, 0))
	_bone("head", Vector3(0.03 * b - 0.12 * rage, 0.30 * sway + 0.04 * sin(t * 0.4), 0))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("jaw_" + s, Vector3(0, m * (0.32 * bite + 0.05 * b + 0.12 * rage), 0))
		_bone("case_" + s, Vector3(0.62 * o, m * 0.62 * o, -m * (0.01 * b + 0.85 * o)))      # its back parts
		for w in 2: _bone("wing%d_%s" % [w, s], Vector3(0, m * 0.10 * sin(t * (2.0 + 9.0 * rage) + w), m * (0.10 + 0.16 * sin(t * (2.0 + 9.0 * rage) + w))), Vector3.ONE * maxf(0.001, o))
		_bone("pan_" + s, Vector3(0, 0, -0.10 * sin(t * 0.7)), Vector3.ONE)
		for i in 3:
			var ph := pace * TAU + (0.0 if (i % 2 == 0) == (s == "l") else PI)
			var up := maxf(0.0, sin(ph)) * stride
			var front := rear if i == 0 else 0.0
			_bone("leg%d0_%s" % [i, s], Vector3(0, m * 0.28 * cos(ph) * stride, m * (0.30 * up + 0.5 * front + 0.02 * b)))
			_bone("leg%d1_%s" % [i, s], Vector3(0, 0, -m * (0.15 * up - 0.4 * front)))
			_bone("leg%d2_%s" % [i, s], Vector3(0, 0, m * 0.2 * up))
			_bone("chain%d_%s" % [i, s], Vector3(0, 0, -m * 0.15 * up))
	_bone("beam", Vector3(0, 0, 0.10 * sin(t * 0.7)), Vector3.ONE * maxf(0.001, o))
	_bone("halo", Vector3.ZERO, Vector3.ONE * maxf(0.001, o))
