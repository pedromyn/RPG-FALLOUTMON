extends "res://showcase/aspect.gd"
## Zênite, whom Sachi lets out of the dead Archmage: a black dragon that every magic is breaking out of, about three hundred and eighty metres high with its wings. The light of its stones says which it will use. Model: tools/sculpt/zenite.py.

const KINDS := ["ff6a3a", "3fa8ff", "6fd06a", "ffd23a", "b57bff"]      # ember, tide, bloom, volt, and the light it has of its own
var magic := 4               # which of them its stones show
var shown := Color(KINDS[4])
var beat := 0.0              # 1 its wings swung forward
var fan := 1.0               # 0 the wings folded
var bow := 0.0
var sway := 0.0
var gape := 0.0
var shrunk := 0.0            # 1 its core smaller, when it has come out
var bare := 0.0              # 1 the shell over its breast is open

var panes := {}

func _model() -> String: return "zenite"
func _size() -> float: return 16.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	var out := {"night": _c("252038", Color(0.42, 0.36, 0.64), {"gloss": 0.30, "rim": 0.55}, 2.2), "horn": _c("2a2542", Color(0.46, 0.40, 0.68), {"gloss": 0.45, "rim": 0.45}, 1.4), "web": _c("2c2350", Color(0.46, 0.38, 0.70), {"rim": 0.2}), "web_b": _c("3d2f6c", Color(0.48, 0.40, 0.72), {"rim": 0.2}), "ivory": _c("efe6d2", Color(0.68, 0.60, 0.74), {"gloss": 0.3}, 1.2), "eye": _glow("ffffff", 1.3, 1.8), "light": _glow("fffbe6", 1.2, 1.8)}
	for k in 3: out["pane%d" % k] = _glow(KINDS[4], 1.0, 1.25)
	out["rim"] = _glow(KINDS[4], 1.2, 1.6)
	panes = out
	return out

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.9)
	_bone("body", Vector3(0.015 * f + 0.10 * bow, 0.04 * sway, 0.015 * sin(t * 0.5)), Vector3.ONE, Vector3(0, 0.08 * f - 0.5 * bow, 0))
	_bone("belly", Vector3(0.02 * f, 0.04 * sway, 0))
	_bone("chest", Vector3(0.02 * sin(t * 0.9 - 0.4) + 0.08 * bow - 0.10 * o, 0.05 * sway, 0), Vector3.ONE * (1.0 + 0.012 * f))
	_bone("neck0", Vector3(0.04 * sin(t * 0.7) + 0.18 * bow - 0.12 * gape, 0.22 * sway, 0.03 * sin(t * 0.5)))
	_bone("neck1", Vector3(0.05 * sin(t * 0.7 - 0.7) + 0.10 * bow - 0.10 * gape, 0.25 * sway, 0.05 * sin(t * 0.5 - 0.7)))
	_bone("head", Vector3(0.05 * sin(t * 0.7 - 1.4) - 0.20 * bow - 0.12 * gape, 0.25 * sway, 0.10 * sin(t * 0.37)))
	_bone("jaw", Vector3(0.42 * gape - 0.22 + 0.03 * f, 0, 0))
	for i in 5: _bone("tail%d" % i, Vector3(0.04 * sin(t * 0.8 - i * 0.6), 0.08 * sin(t * 0.6 - i * 0.6) - 0.10 * sway, 0))
	for i in 7: _bone("shell%d" % i, Vector3.ZERO, Vector3.ONE, Vector3([0, 1, -1, 1, -1, 0, 0][i] * 0.7 * bare, [1, 0.5, 0.4, -0.4, -0.4, 0.1, -1][i] * 0.6 * bare, (1.3 if i == 5 else 0.6) * bare + 0.02 * sin(t * 1.8 + i)))
	_bone("core", Vector3(0, t, 0), Vector3.ONE * (1.0 + 0.3 * bare + 0.05 * sin(t * 4.0)) * (1.0 - 0.6 * shrunk))
	for s in [["l", 1.0], ["r", -1.0]]:
		var m: float = s[1]
		_bone("wing0_" + s[0], Vector3(0.05 * o, -m * (0.03 * f + 0.45 * beat), m * (0.05 * f + 0.06 * o - 0.7 * (1.0 - fan))))
		_bone("wing1_" + s[0], Vector3(0, -m * (0.05 * sin(t * 0.9 - 0.6) + 0.45 * beat), m * 0.05 * sin(t * 0.9 - 0.6)))
		_bone("fan_" + s[0], Vector3(0, -m * (0.07 * sin(t * 0.9 - 1.1) + 0.40 * beat + 0.9 * (1.0 - fan)), m * 0.04 * sin(t * 0.9 - 1.1)))
	shown = shown.lerp(Color(KINDS[magic]), 0.12)
	for k in 3: _tint("pane%d" % k, shown.darkened([0.45, 0.20, 0.0][k]))
	_tint("light", Color("fffaf0").lerp(shown.lightened(0.25), shrunk))
	_tint("rim", shown.lightened(0.35))
	_tint("eye", shown.lightened(0.70))

func _tint(part: String, c: Color) -> void: if panes.has(part): panes[part].set_shader_parameter("tint", c)
