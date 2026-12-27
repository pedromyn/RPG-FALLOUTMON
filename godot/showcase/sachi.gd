extends "res://showcase/aspect.gd"
## Sachi as she really is, the last fight before Ocaso: an empty wedding dress with the night in it, a black sun for a head, and wings that are tears in the world. About a hundred and ninety metres high with them. Model: tools/sculpt/sachi.py.

var beat := 0.0              # 1 her wings swung forward
var bow := 0.0
var sway := 0.0
var reach := 0.0             # 1 the lower arms reach out
var scatter := 0.0           # 1 her books flung wide
var small := 0.0             # 1 her head drawn together, when it has come out of her
var shut := 0.0              # 1 her wings folded over her

func _model() -> String: return "sachi"
func _size() -> float: return 10.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	var night := Looks.shader("cosmos.gdshader", {"power": 1.8})
	return {"silk": _c("fff3ea", Color(0.86, 0.68, 0.82), {"rim": 0.25}, 1.8), "petal": _c("ffd9d2", Color(0.86, 0.60, 0.76), {"rim": 0.2}, 1.2), "petal_b": _c("ffb9ae", Color(0.84, 0.54, 0.72), {"rim": 0.2}, 1.2), "down": _c("fffaf2", Color(0.74, 0.68, 0.88), {}, 1.0),
		"coral": _c("ff7466", Color(0.80, 0.48, 0.66), {"rim": 0.25}, 1.4), "coral_b": _c("e2566e", Color(0.74, 0.44, 0.68), {"rim": 0.25}, 1.2), "gold": _c("ffc65a", Color(0.84, 0.58, 0.58), {"gloss": 0.6}, 1.0), "night": night, "cosmos": night, "void": _c("050308", Color(0.9, 0.9, 1.0)),
		"sun": _glow("ffb04a", 1.15, 1.7), "rim": _glow("fff0da", 1.15, 1.6), "vein": _c("8a6fc0", Color(0.6, 0.54, 0.8)), "page_b": _c("dcc9a8", Color(0.78, 0.64, 0.72)), "page": _c("fff6e2", Color(0.84, 0.70, 0.76), {}, 1.0), "ink": _c("b8506a", Color(0.7, 0.6, 0.7))}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.8)
	_bone("body", Vector3(0.03 * f + 0.15 * bow, 0.08 * sway, 0.03 * sin(t * 0.5)), Vector3.ONE, Vector3(0, 0.30 * f + 0.3, 0))
	_bone("chest", Vector3(0.02 * sin(t * 0.8 - 0.5) + 0.25 * bow, 0.10 * sway, 0.02 * sin(t * 0.5 - 0.4)))
	_bone("head", Vector3(0.12 + 0.03 * f + 0.15 * bow, 0.25 * sway, 0.10 * sin(t * 0.37)))
	_bone("sun", Vector3(0, 0, t * 0.15), Vector3.ONE * (1.0 + 0.04 * sin(t * 2.0) + 0.25 * o) * (1.0 - 0.55 * small))
	for i in 16:
		_bone("hair%da" % i, Vector3(0.06 * sin(t * 0.9 + i), 0, 0.07 * sin(t * 0.7 + i * 1.3)))
		_bone("hair%db" % i, Vector3(0.10 * sin(t * 0.9 + i - 0.9), 0, 0.11 * sin(t * 0.7 + i * 1.3 - 0.9)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var m: float = s[1]
		_bone("wing0_" + s[0], Vector3(0, -m * (0.14 * sin(t * 1.0) + 0.8 * beat + 1.1 * shut + 0.12), m * (0.04 * f + 0.05 * o)))
		_bone("wing1_" + s[0], Vector3(0, -m * (0.12 * sin(t * 1.0 - 0.5) + 0.6 * beat + 0.9 * shut + 0.08), -m * 0.05 * sin(t * 0.8 - 0.5)))
		_bone("arm00_" + s[0], Vector3(0.03 * f, 0, 0))
		_bone("arm01_" + s[0], Vector3(0.02 * sin(t * 0.8 - 0.4), 0, 0))
		_bone("hand0_" + s[0], Vector3(0.04 * sin(t * 1.1), 0, 0))
		_bone("arm10_" + s[0], Vector3(0.03 * f - 0.3 * reach, m * 0.6 * reach, m * 0.5 * reach))
		_bone("arm11_" + s[0], Vector3(0.02 * f, m * 0.7 * reach, 0))
		_bone("hand1_" + s[0], Vector3(0.05 * sin(t * 1.1 + 1.0) - 0.4 * reach, 0, 0))
	for i in 13:                                  # her books go round her, each bobbing for itself
		var a := t * 0.16 + i * TAU / 13.0
		var home := bones.get_bone_rest(bones.find_bone("book%d" % i)).origin
		var r := 6.2 if i % 2 else 7.6
		var at := Vector3(sin(a) * r * lerpf(1.0, 1.4, scatter), 7.4 - 3.6 * cos(a) + (0.7 if i % 2 else -0.7), cos(a) * r * 0.75 * lerpf(1.0, 1.4, scatter) + 0.3)
		_bone("book%d" % i, Vector3(0.12 * sin(t * 0.9 + i), atan2(0.75 * sin(a), 0.85 + 0.55 * cos(a)) - atan2(0.75 * sin(a - t * 0.16), 0.85 + 0.55 * cos(a - t * 0.16)), 0.10 * sin(t * 0.7 + i * 2.0)), Vector3.ONE, at - home + Vector3(0, 0.25 * sin(t * 1.1 + i * 1.7), 0))
	for i in 15: _bone("page%d" % i, Vector3(t * 0.4 + i, t * 0.3 + i * 2.0, 0.5 * sin(t * 0.6 + i)), Vector3.ONE, Vector3(0.5 * sin(t * 0.3 + i), 0.5 * sin(t * 0.4 + i * 1.6), 0.4 * cos(t * 0.35 + i)))
