extends "res://showcase/aspect.gd"
## Vigilia, the aspect of the Crown (Keter): the sheet of the grey temple stood up, about a hundred and ten metres high, with nothing under it. Model: tools/sculpt/vigilia.py.

var bow := 0.0               # 1 bent low over the floor
var sway := 0.0              # its head to the side
var lift_l := 0.0            # 1 a hand raised high
var lift_r := 0.0
var grip := 0.0              # 1 its fingers closed
var shatter := 0.0           # 1 the crown's pieces far apart

func _model() -> String: return "vigilia"
func _size() -> float: return 12.0
func _inside() -> Array: return ["web", "night", "star", "s1", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "s10"]

func _materials() -> Dictionary:
	var d := {"cloth": _c("c8cad4", Color(0.56, 0.56, 0.68), {"rim": 0.2}, 2.4), "hem": _c("9092a0", Color(0.58, 0.58, 0.70)), "void": _c("14141c", Color(0.7, 0.7, 0.85)), "light": _glow("ffffff", 1.15, 1.5), "stone": _c("8a8c9a", Color(0.54, 0.54, 0.68), {}, 1.6), "stone_b": _c("74768a", Color(0.54, 0.54, 0.68), {}, 1.6), "tower": _c("6e707e", Color(0.56, 0.56, 0.70), {}, 1.4), "pane": _c("3e404c", Color(0.6, 0.6, 0.75)),
		"candle": _glow("ffc864", 1.1, 1.3), "iron": _c("2e303a", Color(0.6, 0.6, 0.75)), "hand": _c("eceae8", Color(0.60, 0.58, 0.72), {"rim": 0.3}, 2.0), "night": _glow("171a4a", 1.0, 1.0), "star": _glow("e8ecff", 1.1, 1.4), "web": _glow("dfe4ff", 1.0, 1.2)}
	var tints := ["ffffff", "8fb8ff", "5a4ad0", "4a8cff", "ff4a3c", "ffd040", "48d88a", "ff9a3c", "a868f0", "c89a5a"]      # each of the ten in its own colour
	for i in 10: d["s%d" % (i + 1)] = _glow(tints[i], 1.05, 1.35)
	return d

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.55)
	_bone("root")
	_bone("body", Vector3(0.10 * bow, 0, 0.008 * sin(t * 0.4)), Vector3(1.0 + 0.008 * b, 1.0 + 0.012 * b, 1.0 + 0.008 * b))
	_bone("chest", Vector3(0.012 * b + 0.28 * bow - 0.05 * o, 0.05 * sway, 0))
	_bone("neck", Vector3(0.10 + 0.02 * sin(t * 0.55 - 0.5) + 0.40 * bow - 0.18 * o - 0.12 * rage, 0.25 * sway, 0))
	_bone("head", Vector3(0.12 + 0.02 * sin(t * 0.55 - 1.0) + 0.10 * bow - 0.10 * o, 0.35 * sway + 0.05 * sin(t * 0.23), 0.06 * sin(t * 0.31)))
	_bone("ring", Vector3.ZERO, Vector3.ONE * (1.0 + 0.03 * sin(t * 1.9)))
	_bone("crown", Vector3(0.05 * sin(t * 0.4), 0.10 * t, 0.05 * cos(t * 0.33)), Vector3.ONE, Vector3(0, 0.08 * sin(t * 0.6) + 0.15 * o, 0))
	for k in 9:
		if k == 2: continue
		var a := k * TAU / 9.0
		var far := 0.07 + 0.05 * sin(t * 0.7 + k * 1.7) + 0.9 * shatter + 0.25 * o
		_bone("crown%d" % k, Vector3(0.10 * sin(t * 0.5 + k * 2.1) + 0.3 * shatter * sin(k * 3.0), 0, 0.10 * cos(t * 0.45 + k * 1.3)), Vector3.ONE, Vector3(sin(a) * far, 0.10 * sin(t * 0.8 + k * 2.4), cos(a) * far))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		var up := lift_l if s == "l" else lift_r
		_bone("arm0_" + s, Vector3(-0.75 * up + 0.015 * b, -m * 0.20 * o, m * (0.10 * up + 0.12 * o)))
		_bone("arm1_" + s, Vector3(-0.55 * up - 0.2 * bow, 0, 0))
		_bone("hand_" + s, Vector3(0.5 * up, 0, 0))
		_bone("flap_" + s, Vector3(0, m * (0.02 * b + 0.95 * o), 0), Vector3(1.0 - 0.25 * o, 1.0, 1.0), Vector3(m * 0.35 * o, 0, 0.12 * o))
		for i in 6:
			_bone("f%da_%s" % [i, s], Vector3(0.05 * sin(t * 0.9 - i * 0.6) + 0.35 * grip, 0, 0))
			_bone("f%db_%s" % [i, s], Vector3(0.06 * sin(t * 0.9 - i * 0.6 - 0.5) + 0.75 * grip, 0, 0))
	_bone("tree", Vector3(0, 0.06 * sin(t * 0.4), 0), Vector3.ONE * lerpf(0.7, 1.0, o), Vector3(0, 0, 0.55 * o))
