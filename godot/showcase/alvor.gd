extends "res://showcase/aspect.gd"
## Alvor as he really is, the last fight before the Knot can wake Pranto: a being of the fourth dimension, of which our space only shows slices. About a hundred and forty metres high. Model: tools/sculpt/alvor.py.

var apart := 0.0             # 1 his slices far out of line
var bow := 0.0
var sway := 0.0
var lift_l := 0.0            # 1 his arms on that side raised
var lift_r := 0.0
var turn4 := 0.0             # how far the cube has turned through itself, besides what time does

func _model() -> String: return "alvor"
func _size() -> float: return 10.0
func _inside() -> Array: return []

func _materials() -> Dictionary:
	return {"coat": _c("f3f1ec", Color(0.62, 0.64, 0.88), {"rim": 0.25}, 1.8), "skin": _c("fbfaf6", Color(0.66, 0.70, 0.90), {"rim": 0.3}, 1.4), "hair": _c("eef4f6", Color(0.56, 0.66, 0.86), {}, 1.2), "hair_b": _c("cfdde6", Color(0.56, 0.66, 0.86), {}, 1.0),
		"line": _c("6f7fb8", Color(0.62, 0.64, 0.86)), "bit": _c("f3f1ec", Color(0.62, 0.64, 0.86)), "dawn": Looks.shader("dawn.gdshader", {"rise": 0.10, "tall": 90.0}), "mint": _glow("7ff0da", 1.15, 1.6), "node": _glow("f0fffb", 1.2, 1.7)}

func _move(t: float, o: float) -> void:
	var f := sin(t * 0.7)
	_bone("body", Vector3(0.02 * f + 0.25 * bow, 0.10 * sway, 0), Vector3.ONE, Vector3(0, 0.18 * f, 0))
	for i in 8:                                # each slice goes its own way, and now and then all of them fall into line
		var out: float = (0.25 + 0.75 * smoothstep(-0.6, 0.5, sin(t * 0.33))) * (1.0 + 0.6 * o) + 2.2 * apart
		_bone("slice%d" % i, Vector3(0, (0.16 * sin(t * 0.5 + i * 1.9) + (0.5 if i % 2 else -0.5) * apart) * out * 0.6, 0), Vector3.ONE, Vector3(0.22 * sin(t * 0.43 + i * 2.1), 0.05 * sin(t * 0.7 + i), 0.18 * cos(t * 0.37 + i * 1.3)) * out)
	_bone("head", Vector3(0.10 + 0.03 * f + 0.15 * bow, 0.2 * sway, 0.04 * sin(t * 0.4)))
	for i in 3: _bone("face%d" % i, Vector3(0, 0.05 * sin(t * 0.6 + i), 0), Vector3.ONE, Vector3([0.0, 1.0, -1.0][i] * (0.05 + 0.05 * sin(t * 0.5) + 0.25 * o + 0.4 * apart), 0.04 * sin(t * 0.8 + i * 2.0), 0))
	for k in 4:
		for s in [["l", 1.0, lift_l], ["r", -1.0, lift_r]]:
			var w := sin(t * 0.7 - k * 0.55)      # one movement, seen at four moments
			_bone("arm%d_%s" % [k, s[0]], Vector3(0.06 * w - 0.5 * s[2], s[1] * 0.05 * w, s[1] * (0.10 * w + 0.12 * o + 0.35 * s[2])))
			_bone("hand%d_%s" % [k, s[0]], Vector3(0.12 * sin(t * 0.9 - k), 0.10 * sin(t * 0.7 + k), 0), Vector3.ONE, Vector3(0.10 * sin(t * 0.6 + k * 2.0), 0.12 * sin(t * 0.8 + k), 0.10 * o))
	var r := t * 0.22 + turn4                  # inner and outer cube change places as it turns through itself
	_bone("outer", Vector3(0.4 + 0.15 * sin(t * 0.2), r, 0.3), Vector3.ONE * (1.0 + 0.10 * sin(t * 0.5)))
	_bone("inner", Vector3(0.4 + 0.15 * sin(t * 0.2), r - 0.6 * sin(t * 0.3), 0.3), Vector3.ONE * (1.0 - 0.25 * sin(t * 0.5)))
	for i in 22: _bone("piece%d" % i, Vector3(t * 0.2 + i, t * 0.27 + i * 2.0, 0), Vector3.ONE * (0.6 + 0.4 * sin(t * 0.5 + i * 1.7)), Vector3(0, 0.3 * sin(t * 0.4 + i), 0))
