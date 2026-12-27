extends "res://showcase/aspect.gd"
## Afã's kingdom: a planet that one can walk round in a minute, with one throne on it. Its top lies at height 0. Model: tools/sculpt/afa.py.

func _model() -> String: return "afa_world"
func _size() -> float: return 10.0
func _inside() -> Array: return []
func _materials() -> Dictionary:
	return {"dust": _c("77748a", Color(0.48, 0.46, 0.74), {"rim": 0.35}, 1.6), "stone": _c("b7b1b4", Color(0.62, 0.56, 0.74), {}, 1.2), "stone_b": _c("8d8791", Color(0.60, 0.54, 0.74), {}, 1.2), "cloth": _c("6e2a34", Color(0.54, 0.40, 0.62)), "gold": _c("f2ba4c", Color(0.76, 0.54, 0.54), {"gloss": 0.5}, 1.0), "gold_b": _c("d8952e", Color(0.76, 0.54, 0.54), {"gloss": 0.5})}
