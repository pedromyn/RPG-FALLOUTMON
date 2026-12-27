extends RefCounted
## The two guides of the last stories: the saviour and the small fairy. Measures and colours, for person.gd.
## The models come from tools/sculpt/guides.py. The columns are explained in trainers.gd. Their looks wait for the owner's yes; the game does not use them yet.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const PEARL := Color(0.62, 0.64, 0.86)
const PETAL := Color(0.86, 0.56, 0.68)

const WHO := {
	"saviour": {"title": "The saviour", "size": 1.16, "male": true, "hair": "eef4f6", "hair_shade": Color(0.56, 0.66, 0.86), "streak": "eef4f6", "brow": "c9d6de", "tone": Act2.BROWN, "mood": {0: 0.4}},
	"fairy": {"title": "The small fairy", "size": 0.325, "male": false, "hair": "ff7466", "hair_shade": Color(0.86, 0.56, 0.72), "streak": "ff8a72", "brow": "a83a48", "tone": {"skin": "ffeef4", "skin_shade": Color(0.72, 0.56, 0.80)}, "bones": {"C_Head": 1.4}}}

const COAT := ["f3f1ec", PEARL, 0.0, true]
const INK := ["2a3158", COOL, 0.0, true]
const MINT := ["9ff5e4", COOL, -1.15, false]
const PARTS := {
	"saviour": {"coat": COAT, "coat_line": ["6f7fb8", PEARL, 0.0, false], "tail": COAT, "tail_line": ["6f7fb8", PEARL, 0.0, false], "collar": COAT, "shirt": INK, "trouser": INK, "trousers": INK, "belt": ["6f7fb8", PEARL, 0.2, true], "boot": ["5a66a0", COOL, 0.2, true], "boot_sole": ["20264a", COOL, 0.0, true],
		"cape": COAT, "cape_line": ["6f7fb8", PEARL, 0.0, false], "cuff": COAT, "slice": MINT, "cut_light": MINT, "bit": COAT, "bit_light": MINT, "clasp": ["6f7fb8", PEARL, 0.4, true], "cube": MINT, "cube_node": ["f4fffb", COOL, -1.2, false], "sigil": ["f4fffb", COOL, 0.0, false]},
	"fairy": {"coat": ["fff3ee", PETAL, 0.0, true], "puff": ["fff3ee", PETAL, 0.0, true], "petal_a": ["fff3ee", PETAL, 0.0, true], "petal_a_line": ["ff9a8c", PETAL, 0.0, false], "petal_b": ["ffb7a8", PETAL, 0.0, true], "petal_b_line": ["ff7a76", PETAL, 0.0, false], "petal_c": ["e2566e", PETAL, 0.0, true], "petal_c_line": ["a8304e", PETAL, 0.0, false], "sash": ["e2566e", PETAL, 0.0, true], "ruff": ["ffb7a8", PETAL, 0.0, true],
		"boot": ["e2566e", PETAL, 0.2, true], "boot_sole": ["8a2a48", PETAL, 0.0, true], "wing_rim": ["fff2e2", PETAL, -1.2, false], "feeler": ["4a2440", COOL, 0.0, true], "feeler_light": ["ffe2a8", PETAL, -1.2, false], "sun": ["ffb04a", PETAL, -1.15, false], "sun_ray": ["ffd98a", PETAL, -1.1, false]}}
const SWAY := {"tail": 0.12, "tail_line": 0.12, "cape": 0.10, "cape_line": 0.10, "sigil": 0.10, "petal_a": 0.10, "petal_a_line": 0.10, "petal_b": 0.10, "petal_b_line": 0.10, "petal_c": 0.10, "petal_c_line": 0.10}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var out := Trainers.dress(PARTS[who], SWAY)
	var hair := func(pic: String, bright: float) -> ShaderMaterial: return Looks.figure({"tint": Color(WHO[who]["hair"]) * bright, "shade": WHO[who]["hair_shade"], "rim": 0.45, "bias": 0.1, "tex": load("res://showcase/%s.png" % pic)})
	if who == "saviour":
		out["nape"] = hair.call("con_common_body_M00_000_HairBack_00", 1.15)
		out["fringe"] = hair.call("con_founder_body_F00_000_Hair_00_01", 1.15)
		for n in ["lining", "cape_in", "window"]: out[n] = Looks.shader("dawn.gdshader", {"cloth": 0.12 if n == "lining" else 0.10, "rise": 0.42 if n == "window" else 0.15 if n == "cape_in" else 0.0})
	else:
		out["strands"] = hair.call("wenna_body_F00_000_Hair_00_01", 1.15)
		var night := Looks.shader("cosmos.gdshader", {"power": 2.0})
		for n in ["wing", "shard", "sleeve", "leg", "leg_0", "leg_1", "leg_l", "leg_r"]: out[n] = night
	return out
