extends "res://showcase/aspect.gd"
## Zênite, whom Sachi lets out of the dead Archmage: a dragon that knows every magic, about a hundred and fifty metres high with its brim. The panes of its wings say which it will use. Model: tools/sculpt/zenite.py.

const KINDS := ["ff6a3a", "3fa8ff", "6fd06a", "ffd23a", "b57bff"]      # ember, tide, bloom, volt, and the light it has of its own
var magic := 4               # which of them its wings show
var shown := Color(KINDS[4])
var beat := 0.0              # 1 its wings swung forward
var fan := 1.0               # 0 the panes folded together
var bow := 0.0
var sway := 0.0
var gape := 0.0
var bare := 0.0              # 1 the shell over its breast is open

var panes := {}

func _model() -> String: return "zenite"
func _size() -> float: return 10.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	var out := {"night": _c("1f1b44", Color(0.44, 0.38, 0.74), {"gloss": 0.35, "rim": 0.5}, 2.0), "indigo": _c("3d3688", Color(0.46, 0.40, 0.76), {"rim": 0.35}, 1.2), "gold": _c("f2c25a", Color(0.76, 0.56, 0.56), {"gloss": 0.6}, 1.2), "ivory": _c("f6efe0", Color(0.72, 0.66, 0.82), {"gloss": 0.3}, 1.4), "eye": _glow("ffd24a", 1.2, 1.6), "light": _glow("fffbe6", 1.2, 1.8)}
	for k in 3: out["pane%d" % k] = _glow(KINDS[4], 1.0, 1.2)
	out["rim"] = _glow(KINDS[4], 1.2, 1.6)
	panes = out
	return out

func _move(t: float, o: float) -> void:
	var f := sin(t * 1.1)
	_bone("body", Vector3(0.03 * f + 0.2 * bow, 0.1 * sway, 0.02 * sin(t * 0.5)), Vector3.ONE, Vector3(0, 0.35 * f, 0))
	_bone("chest", Vector3(0.03 * sin(t * 1.1 - 0.4) + 0.2 * bow, 0.1 * sway, 0))
	_bone("neck0", Vector3(0.04 * sin(t * 0.8) + 0.35 * bow, 0.12 * sway, 0.03 * sin(t * 0.6)))
	_bone("neck1", Vector3(0.05 * sin(t * 0.8 - 0.7) + 0.35 * bow, 0.15 * sway, 0.05 * sin(t * 0.6 - 0.7)))
	_bone("neck2", Vector3(0.05 * sin(t * 0.8 - 1.4) - 0.1 * bow, 0.15 * sway, 0.05 * sin(t * 0.6 - 1.4)))
	_bone("head", Vector3(0.05 * sin(t * 0.8 - 2.0) - 0.35 * bow - 0.2 * gape, 0.2 * sway, 0.06 * sin(t * 0.45)))
	_bone("jaw", Vector3(0.45 * gape - 0.18 + 0.02 * f, 0, 0))
	for i in 6: _bone("tail%d" % i, Vector3(0.05 * sin(t * 0.9 - i * 0.6), 0.07 * sin(t * 0.7 - i * 0.6), 0))
	_bone("stone", Vector3(0, t * 0.8, 0))
	for i in 7: _bone("shell%d" % i, Vector3(0, 0, 0.6 * bare * (1 if i % 2 else -1)), Vector3.ONE, Vector3([0, 1, -1, 0.9, -0.9, 0, 0][i] * 0.9 * bare, [1, 0.4, 0.4, -0.5, -0.5, -1, 0.0][i] * 0.9 * bare, (1.6 if i == 6 else 0.7) * bare))
	_bone("core", Vector3(0, t, 0), Vector3.ONE * (1.0 + 0.3 * bare + 0.05 * sin(t * 4.0)))
	for s in [["l", 1.0], ["r", -1.0]]:
		var m: float = s[1]
		_bone("wing0_" + s[0], Vector3(0, -m * (0.05 * f + 0.6 * beat), m * (0.10 * f + 0.05 * o)))
		_bone("wing1_" + s[0], Vector3(0, -m * (0.07 * sin(t * 1.1 - 0.6) + 0.5 * beat), m * 0.10 * sin(t * 1.1 - 0.6)))
		_bone("fan_" + s[0], Vector3(0, -m * (0.09 * sin(t * 1.1 - 1.1) + 0.5 * beat + 0.8 * (1.0 - fan)), m * 0.05 * sin(t * 1.1 - 1.1)))
	shown = shown.lerp(Color(KINDS[magic]), 0.12)
	for k in 3: _tint("pane%d" % k, shown.darkened([0.38, 0.16, 0.0][k]).lerp(Color("1f1b44"), [0.35, 0.15, 0.0][k]))
	_tint("rim", shown.lightened(0.55))

func _tint(part: String, c: Color) -> void: if panes.has(part): panes[part].set_shader_parameter("tint", c)
