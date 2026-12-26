extends "res://showcase/aspect.gd"
## Perene, the fourth of the ten aspects (Netzach): a dead stag, over a hundred metres to the tips of its antlers of violet ice, that never stopped walking. Model: tools/sculpt/perene.py.

var stride := 0.0            # 1 walking
var pace := 0.0              # where in its step it is
var bow := 0.0               # 1 with its antlers down
var sway := 0.0              # its head to the side
var rear := 0.0              # 1 up on its hind legs

func _model() -> String: return "perene"
func _size() -> float: return 11.0
func _inside() -> Array: return ["web", "lamp", "ghost", "ghost_eye", "ring"]

func _materials() -> Dictionary:
	var bone := _c("e6dcd2", Color(0.56, 0.50, 0.80), {"rim": 0.3}, 1.8)
	var ice := {"gloss": 0.9, "rim": 0.35}
	return {"fur": _c("35305c", Color(0.46, 0.44, 0.80), {"rim": 0.5}, 2.2), "snow": _c("eef2ff", Color(0.66, 0.68, 0.94)), "flesh": _c("6a1f5c", Color(0.5, 0.4, 0.7), {"gloss": 0.5}), "bone": bone, "teeth": bone, "hoof": _c("2a2440", Color(0.5, 0.48, 0.76), {"gloss": 0.8}, 1.6), "sinew": _c("7a4a7e", Color(0.54, 0.46, 0.74)),
		"ice": _c("a058ee", Color(0.60, 0.50, 0.90), ice, 1.6), "ice_b": _c("bd82f8", Color(0.64, 0.56, 0.92), ice, 1.6), "ice_c": _c("dcb8ff", Color(0.70, 0.64, 0.95), ice, 1.6), "frost": _c("e6e2ff", Color(0.70, 0.70, 0.96), ice), "heart": _c("ff5a8c", Color(0.86, 0.56, 0.74), {"gloss": 0.9, "rim": 0.6}), "vein": _c("c04a8a", Color(0.55, 0.42, 0.72), {"gloss": 0.5}),
		"eye": _glow("9ff6ff", 1.2, 1.6), "socket": _c("1c1436", Color(0.6, 0.55, 0.85)), "red": _c("b8383e", Color(0.60, 0.44, 0.66)), "ochre": _c("e0a03a", Color(0.62, 0.50, 0.66)), "blue": _c("3a86b8", Color(0.52, 0.52, 0.78)), "white": _c("f4f2fa", Color(0.66, 0.66, 0.9)), "dark": _c("2c2a44", Color(0.55, 0.52, 0.8)), "window": _glow("ffcf6a", 1.0, 1.0),
		"wood": _c("7a4c34", Color(0.54, 0.46, 0.70)), "sail": _c("ece4d6", Color(0.66, 0.60, 0.84)), "ghost": _c("a892ff", Color(0.72, 0.66, 0.96), {"rim": 0.9}), "ghost_eye": _glow("e8ffff", 1.2, 1.5), "ring": _glow("c8a4ff", 1.0, 1.2), "web": _glow("9ff0ff", 1.0, 1.2), "lamp": _glow("e8ffff", 1.0, 1.4)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.7)
	_bone("root")
	_bone("body", Vector3(-0.55 * rear + 0.05 * bow, 0.015 * sin(pace * TAU) * stride, 0.02 * sin(pace * TAU) * stride), Vector3.ONE, Vector3(0, 0.02 * b + 0.06 * absf(sin(pace * TAU)) * stride + 0.9 * rear, -0.5 * rear))
	_bone("neck", Vector3(0.02 * b + 0.62 * bow - 0.10 * rage, 0.30 * sway, 0))
	_bone("neck2", Vector3(0.02 * sin(t * 0.7 - 0.5) + 0.45 * bow, 0.25 * sway, 0))
	_bone("head", Vector3(0.10 + 0.02 * sin(t * 0.7 - 1.0) - 0.35 * bow, 0.20 * sway + 0.05 * sin(t * 0.33), 0.05 * sin(t * 0.27)))
	_bone("jaw", Vector3(0.05 + 0.36 * maxf(rage, o * 0.7), 0, 0))
	var beat := pow(maxf(0.0, sin(t * 2.6)), 6.0) + 0.6 * pow(maxf(0.0, sin(t * 2.6 - 0.7)), 6.0)
	_bone("heart", Vector3.ZERO, Vector3.ONE * (1.0 + 0.10 * beat + 0.35 * o))
	_bone("plate", Vector3(0.4 * o, 0, 0), Vector3.ONE * maxf(0.001, 1.0 - smoothstep(0.3, 0.8, open)), Vector3(0, 0, 1.6 * o))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		_bone("ant_" + s, Vector3(0, 0.06 * m * o, -0.10 * m * o))
		_bone("ear_" + s, Vector3(0, 0, m * (0.10 * sin(t * 1.3 + m) - 0.3 * rage)))
		_bone("rib_" + s, Vector3(0, m * 0.75 * o, 0))
		for n in ["fore", "hind"]:
			var ph := pace * TAU + (0.0 if (n == "fore") == (s == "l") else PI)
			var lift := maxf(0.0, sin(ph)) * stride
			var f: bool = n == "fore"
			_bone("%s0_%s" % [n, s], Vector3(-0.32 * cos(ph) * stride - 0.45 * lift - (0.7 * rear if f else -0.55 * rear), 0, 0))
			_bone("%s1_%s" % [n, s], Vector3((0.95 if f else -0.8) * lift + (1.3 * rear if f else 0.0), 0, 0))
			_bone("%s2_%s" % [n, s], Vector3((0.4 if f else 0.7) * lift, 0, 0))
			_bone("%s_hoof_%s" % [n, s], Vector3(0.3 * lift, 0, 0))
	for k in 2:
		var m := 1.0 - 2.0 * k
		_bone("past_" + "ab"[k], Vector3(0.10 + 0.03 * sin(t * 0.6 + k), m * (0.80 + 0.05 * sin(t * 0.5 + k * 2.0)), -m * 0.22), Vector3.ONE * maxf(0.001, o) * 0.94)
	_bone("dial", Vector3(0, 0, -0.12 * t), Vector3.ONE * maxf(0.001, o))
	_bone("halo", Vector3.ZERO, Vector3.ONE * maxf(0.001, o))
