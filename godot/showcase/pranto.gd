extends "res://showcase/aspect.gd"
## Pranto, everything the old world mourned and never buried, in one heap, about a hundred and forty metres high. Model: tools/sculpt/pranto.py.

const BIG := 46              # the largest shroud, in the middle; the others come before it
var bow := 0.0               # 1 the largest bent far over the floor
var sway := 0.0
var heave := 0.0             # 1 the whole heap lifts itself forward
var reach := 0.0             # 1 the threads and limbs of its right side stretched out
var beat := 0.0              # 1 its wings swung forward
var slide := Vector3.ZERO     # how far the largest has slid off the heap, in units of the model

func _model() -> String: return "pranto"
func _size() -> float: return 12.0
func _inside() -> Array: return ["amber", "ember"]

func _ink(tint: String, much := 1.0, width := 1.8) -> ShaderMaterial:
	var m := Looks.shader("scrawl.gdshader", {"tint": Color(tint), "much": much, "size": _size()})
	m.next_pass = Looks.shader("outline.gdshader", {"width": width})
	skins.append(m)
	return m

func _materials() -> Dictionary:
	return {"ash": _ink("a9a5ab"), "ash_b": _ink("7d7984"), "ash_d": _ink("56525e"), "bone": _ink("e2dac8", 0.9), "bark": _ink("3a3038", 0.7, 1.4),
		"ring_a": _c("f0dcae", Color(0.72, 0.60, 0.66), {"rim": 0.2}, 1.2), "ring_b": _c("b98a4e", Color(0.62, 0.50, 0.60), {"rim": 0.2}, 1.0), "gold": _ink("6a5a4c", 0.6, 0.8), "void": _c("08060c", Color(0.9, 0.9, 1.0)), "ink": _c("0c0912", Color(0.8, 0.8, 0.9), {"gloss": 0.5}), "amber": _glow("ffab2e", 1.2, 1.7), "ember": _glow("ffab2e", 1.0, 1.5)}

func _move(t: float, o: float) -> void:
	_bone("heap", Vector3(0.10 * heave, 0, 0.008 * sin(t * 0.4)), Vector3(1.0, 1.0 + 0.012 * sin(t * 0.8) + 0.05 * o + 0.06 * heave, 1.0))
	_bone("tall", Vector3(0.03 * sin(t * 0.5) + 0.55 * bow - 0.08 * o, 0.25 * sway, 0.03 * sin(t * 0.37)), Vector3.ONE, slide)
	_bone("f%d" % BIG)
	for i in BIG:                              # they rock, each by itself; now and then one shivers
		var shiver := pow(maxf(0.0, sin(t * 0.31 + i * 2.4)), 24.0) + 0.35 * o
		_bone("f%d" % i, Vector3(0.05 * sin(t * 0.6 + i * 1.7) + 0.030 * shiver * sin(t * 23.0 + i), 0.05 * sin(t * 0.43 + i), 0.05 * sin(t * 0.52 + i * 2.3) + 0.030 * shiver * sin(t * 27.0 + i * 3.0)))
	_bone("eye", Vector3(0, 0, 0.05 * sin(t * 0.6)), Vector3.ONE * maxf(0.001, o))
	for s in [["l", 1.0], ["r", -1.0]]:
		_bone("wing0_" + s[0], Vector3(0.04 * sin(t * 0.7), -s[1] * (0.05 * sin(t * 0.7) + 0.6 * beat), s[1] * (0.03 * sin(t * 0.7) + 0.22 * o)))
		_bone("wing1_" + s[0], Vector3(0.05 * sin(t * 0.7 - 0.8), -s[1] * (0.07 * sin(t * 0.7 - 0.8) + 0.5 * beat), s[1] * (0.05 * sin(t * 0.7 - 0.8) + 0.15 * o)))
	_bone("arm0_1", Vector3(0.03 * sin(t * 0.5) - 0.2 * o, 0.25 * o, 0.3 * o))
	_bone("arm1_1", Vector3(0.03 * sin(t * 0.5 - 0.6), 0.3 * o, 0.2 * o))
	_bone("arm0_-1", Vector3(0.05 * sin(t * 0.45) - 0.3 * o, 0, 0.04 * sin(t * 0.5) - 0.2 * o))
	_bone("arm1_-1", Vector3(0.08 * sin(t * 0.45 - 0.7) - 0.3 * o, 0, 0))
	_bone("halo", Vector3(0, 0, 0.05 * sin(t * 0.2)))
	for i in 5: _bone("piece%d" % i, Vector3(0.05 * sin(t * 0.4 + i), 0, 0.05 * sin(t * 0.33 + i * 1.7) + 0.2 * o), Vector3.ONE, Vector3(0, 0.12 * sin(t * 0.5 + i * 2.0), 0.15 * i * o))
	for i in 30:
		var j := sin(t * (1.1 + 0.07 * i) + i * 2.1)
		_bone("th%d" % i, Vector3(0.05 * j, 0.08 * sin(t * 0.5 + i), 0.05 * sin(t * 0.6 + i * 1.3) - 0.10 * o - 0.12 * reach), Vector3.ONE * (1.0 + 0.10 * o + 0.35 * reach))
