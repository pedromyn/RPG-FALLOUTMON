extends "res://showcase/aspect.gd"
## Dobra, the aspect of Understanding (Binah): a serpent of twenty-two cubes, each about eight metres wide, that moves by quarter turns. Model: tools/sculpt/dobra.py.

const CUBES := 22
const MID := 7               # the cube that lies still; both ends hang on it
var bend: Array = []         # how far each cube is turned at its joint, as a Quaternion. The fight sets these
var gape := 0.0              # 1 its jaws wide open
var sway := 0.0              # its head to the side
var bow := 0.0               # 1 its head down

func _model() -> String: return "dobra"
func _size() -> float: return 8.0
func _inside() -> Array: return ["web", "lamp", "seed", "frame"]
func _init() -> void:
	for i in CUBES: bend.append(Quaternion.IDENTITY)

func _materials() -> Dictionary:
	var gold := _c("f0b440", Color(0.64, 0.48, 0.52), {"gloss": 0.9}, 1.4)
	return {"jade": _c("1f8f6c", Color(0.44, 0.48, 0.72), {"gloss": 0.6, "rim": 0.2}, 1.8), "jade_b": _c("14604f", Color(0.46, 0.50, 0.76), {"gloss": 0.6, "rim": 0.2}, 1.8), "wine": _c("b8322e", Color(0.58, 0.40, 0.58), {"gloss": 0.6, "rim": 0.2}, 1.8), "gold": gold, "gold_b": _c("c8842a", Color(0.60, 0.46, 0.54), {"gloss": 0.8}), "cream": _c("fff0cc", Color(0.68, 0.62, 0.80)), "seal": _c("e0482e", Color(0.62, 0.42, 0.56), {"gloss": 0.6}),
		"eye": _glow("ffd23c", 1.05, 1.4), "pupil": _c("2a0f16", Color(0.7, 0.5, 0.6)), "void": _c("0e2a26", Color(0.6, 0.6, 0.8)), "tongue": _c("c23c4a", Color(0.62, 0.44, 0.62)), "cable": _c("2a2430", Color(0.6, 0.55, 0.8)), "lantern": _glow("ff5a3a", 0.95, 1.2), "seed": _glow("fff0b0", 1.1, 1.5), "frame": _glow("7affd0", 1.0, 1.3), "web": _glow("7affd0", 1.0, 1.2), "lamp": _glow("f4fff0", 1.0, 1.4)}

func _move(t: float, o: float) -> void:
	_bone("root")
	for i in CUBES:
		var b := bones.find_bone("cube%d" % i)
		var soft := 0.012 * sin(t * 0.8 - i * 0.5)
		bones.set_bone_pose_rotation(b, bend[i] * Quaternion.from_euler(Vector3(soft if i > MID else 0.0, soft, 0)))
		bones.set_bone_pose_position(b, bones.get_bone_rest(b).origin)
		var far := 0.30 * o * (1.0 + 0.15 * sin(t * 1.6 - i * 0.6))
		var way: Vector3 = _split(i)
		_bone("part%da" % i, Vector3.ZERO, Vector3.ONE * (1.0 - 0.18 * o), way * far)
		_bone("part%db" % i, Vector3.ZERO, Vector3.ONE * (1.0 - 0.18 * o), -way * far)
		_bone("seed%d" % i, Vector3(t * 0.5 + i, t * 0.4, 0), Vector3.ONE * maxf(0.001, o))
	_bone("head", Vector3(0.04 * sin(t * 0.7) + 0.7 * bow - 0.15 * rage, 0.6 * sway + 0.05 * sin(t * 0.4), 0))
	_bone("jaw", Vector3(0.10 + 0.03 * sin(t * 0.8) + 0.62 * maxf(gape, maxf(0.5 * rage, 0.6 * o)), 0, 0))
	for i in 9:
		var a := deg_to_rad(-108.0 + 27.0 * i)
		var axis := Vector3(cos(a), -sin(a), 0)               # the screen folds back against its neck
		bones.set_bone_pose_rotation(bones.find_bone("frill%d" % i), Quaternion(axis, -0.75 + 0.70 * maxf(rage, o) + 0.05 * sin(t * 1.1 + i)))
	_bone("halo", Vector3(0, 0, 0.06 * sin(t * 0.4)), Vector3.ONE * maxf(0.001, o))

## The way the halves of a cube part: as in the model, the axis after the one that leads to the next cube.
func _split(i: int) -> Vector3:
	if i == CUBES - 1: return Vector3.RIGHT
	var a := bones.get_bone_global_rest(bones.find_bone("cube%d" % i)).origin
	var d := (bones.get_bone_global_rest(bones.find_bone("cube%d" % (i + 1))).origin - a).abs()
	return Vector3.UP if d.x > 0.5 else (Vector3.BACK if d.y > 0.5 else Vector3.RIGHT)
