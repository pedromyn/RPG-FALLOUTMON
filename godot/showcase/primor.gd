extends "res://showcase/aspect.gd"
## Primor, the aspect of Beauty (Tiferet): a crane of mended porcelain with two heads, about eighty metres high. Model: tools/sculpt/primor.py.

const BLADES := 12
var fan := 0.75              # 0 its wings shut, 1 wide open
var bow := 0.0               # 1 both heads down at the ground
var strike := 0.0            # 1 both beaks shot forward
var lift := 0.0              # 1 standing on one leg
var beat := 0.0              # its wings: 1 forward, -1 back

func _model() -> String: return "primor"
func _size() -> float: return 9.0
func _inside() -> Array: return ["web", "lamp", "core", "ray", "disc"]

func _materials() -> Dictionary:
	var white := _c("fbf6ee", Color(0.70, 0.68, 0.88), {"gloss": 0.7, "rim": 0.25}, 1.8)
	var gold := _c("f4bc3c", Color(0.68, 0.50, 0.50), {"gloss": 1.0})
	return {"shard": white, "white": white, "porcelain": _c("f6f0ea", Color(0.70, 0.68, 0.90), {"gloss": 0.5}, 1.4), "gold": gold, "gold_b": _c("d89a2c", Color(0.62, 0.46, 0.52), {"gloss": 0.8}), "red": _c("d8322c", Color(0.62, 0.38, 0.52), {"gloss": 0.7}, 1.4), "dark": _c("1c4854", Color(0.6, 0.55, 0.8), {"gloss": 0.7}), "ink": _c("1f6470", Color(0.50, 0.50, 0.80), {"gloss": 0.6}, 1.4),
		"filling": _c("ffcf52", Color(0.84, 0.66, 0.56), {"gloss": 1.0}), "rake": _c("b8c0dc", Color(0.7, 0.7, 0.92)), "eye": _glow("ffd24a", 1.0, 1.3), "liner": _c("241c30", Color(0.6, 0.55, 0.8)), "pupil": _c("180f22", Color(0.6, 0.55, 0.8)), "core": _glow("fff2c0", 1.1, 1.5), "ray": _glow("ffd870", 1.0, 1.3), "disc": _glow("f0483c", 0.9, 1.0), "web": _glow("ffd870", 1.0, 1.2), "lamp": _glow("fff6d8", 1.0, 1.4)}

func _move(t: float, o: float) -> void:
	var b := sin(t * 0.8)
	_bone("root")
	_bone("body", Vector3(0.18 * strike + 0.05 * bow, 0, 0.012 * sin(t * 0.5)), Vector3.ONE, Vector3(0, 0.025 * b + 0.5 * o, 0))
	for k in 14:
		var out: Vector3 = (bones.get_bone_rest(bones.find_bone("piece%d" % k)).origin - Vector3(0, 0.1, 0))
		if k == 11: out = Vector3(0, -2.6, 1.0)          # the piece of its breast drops, so that the light can be seen
		_bone("piece%d" % k, Vector3(0.12 * sin(t * 0.6 + k), 0.12 * cos(t * 0.5 + k * 2.0), 0) * o, Vector3.ONE, out * 0.60 * o + Vector3(0, 0.05 * sin(t + k) * o, 0))
	_bone("filling", Vector3.ZERO, Vector3.ONE * (1.0 - 0.45 * o))
	for s in ["l", "r"]:
		var m := 1.0 if s == "l" else -1.0
		var w := 0.05 * sin(t * 0.9)
		_bone("neck0_" + s, Vector3(0.45 * bow + 0.30 * strike + w * 0.4, 0, -m * 0.10 * o))
		_bone("neck1_" + s, Vector3(0.50 * bow + 0.55 * strike + w * 0.6, 0, -m * 0.10 * o + m * 0.04 * sin(t * 0.7)))
		_bone("neck2_" + s, Vector3(0.55 * bow + 0.35 * strike - w, 0, 0))
		_bone("neck3_" + s, Vector3(0.35 * bow - 0.55 * strike - w * 0.6, 0, m * 0.04 * sin(t * 0.7 - 1.0)))
		_bone("neck4_" + s, Vector3(0.16 - 1.0 * bow - 0.65 * strike + 0.03 * b, m * 0.10 + 0.05 * sin(t * 0.4), m * 0.06))
		_bone("beak_" + s, Vector3(0.03 + 0.40 * maxf(rage, 0.6 * o), 0, 0))
		var up := lift if s == "l" else 0.0
		_bone("thigh_" + s, Vector3(-0.9 * up, 0, 0))
		_bone("shin_" + s, Vector3(-0.2 * up, 0, 0))
		_bone("shank_" + s, Vector3(1.7 * up, 0, 0))
		_bone("foot_" + s, Vector3(-0.5 * up, 0, 0))
		_bone("wing_" + s, Vector3(0, -m * (0.18 + 0.75 * beat), m * 0.04 * b))
		for i in BLADES:
			var rest := deg_to_rad(-28.0 + 122.0 * i / (BLADES - 1))
			_bone("blade%d_%s" % [i, s], Vector3(0, 0, m * ((1.0 - fan) * (-0.9 - rest) + 0.015 * sin(t * 1.4 - i * 0.5))))
	_bone("tail", Vector3(0.04 * sin(t * 0.9), 0, 0))
	var inside := Vector3.ONE * maxf(0.001, o)
	_bone("core", Vector3(0, t * 0.4, 0), inside * (1.0 + 0.05 * sin(t * 2.2)))
	_bone("sun", Vector3(0, 0, 0.05 * t), Vector3.ONE * maxf(0.001, o))
	_bone("halo", Vector3.ZERO, inside)
