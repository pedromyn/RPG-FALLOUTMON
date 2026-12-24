extends RefCounted
## Eight more trainers for the roads of Act 2, tied to no country or region: measures and colours, for person.gd.
## The owner approved them on 24 December 2026. They share one set of clothes (KIT); each has a colour of their own (COATS).
## The models come from tools/sculpt/act2_trainers.py. The columns are explained in trainers.gd.

const Trainers := preload("res://showcase/trainers.gd")
const WARM := Trainers.WARM
const COOL := Trainers.COOL
const PALE := Trainers.PALE
const STEEL := Trainers.STEEL
const RED := Color(0.56, 0.38, 0.56)
const TEAL := Color(0.42, 0.48, 0.72)
const GOLD := ["e9b44c", Color(0.60, 0.44, 0.50), 0.6, true]
const TRIM := ["e9b44c", Color(0.60, 0.44, 0.50), 0.4, false]
const IRON := ["aeb8c8", STEEL, 0.6, true]
const LEATHER := ["6a4030", WARM, 0.2, true]
const CREAM := ["f3ead8", PALE, 0.0, true]
const DARK := ["35304e", COOL, 0.0, true]

const FAIR := {"skin": "fff3ea", "skin_shade": Color(0.80, 0.56, 0.55)}
const TAN := {"skin": "f0c8a2", "skin_shade": Color(0.74, 0.52, 0.52)}
const BROWN := {"skin": "a86e48", "skin_shade": Color(0.62, 0.42, 0.50)}
const DEEP := {"skin": "9c6242", "skin_shade": Color(0.58, 0.40, 0.50)}

const WHO := {
	"cael": {"title": "Cael, kite flyer", "size": 1.02, "male": true, "hair": "3a2a2c", "hair_shade": Color(0.50, 0.42, 0.62), "streak": "3a2a2c", "brow": "241a1e", "tone": BROWN},
	"luma": {"title": "Luma, drummer", "size": 1.05, "male": false, "hair": "5a3030", "hair_shade": Color(0.52, 0.38, 0.58), "streak": "5a3030", "brow": "2c1a1e", "tone": DEEP},
	"fen": {"title": "Fen, lamp carrier", "size": 1.02, "male": true, "hair": "3a3038", "hair_shade": Color(0.48, 0.42, 0.66), "streak": "3a3038", "brow": "241c24", "tone": TAN},
	"sela": {"title": "Sela, wire walker", "size": 1.06, "male": false, "hair": "b0503a", "hair_shade": Color(0.56, 0.40, 0.56), "streak": "f0c04a", "brow": "6a2c22", "tone": TAN},
	"jaz": {"title": "Jaz, illusionist", "size": 1.08, "male": true, "hair": "2c2a3c", "hair_shade": Color(0.46, 0.42, 0.72), "streak": "2c2a3c", "brow": "20202c", "tone": FAIR},
	"rixa": {"title": "Rixa, stunt rider", "size": 1.07, "male": false, "hair": "ffd48a", "hair_shade": Color(0.72, 0.50, 0.58), "streak": "ff8ab0", "brow": "b07840", "tone": FAIR},
	"bram": {"title": "Bram, well driller", "size": 1.06, "male": true, "hair": "f0dca8", "hair_shade": Color(0.66, 0.54, 0.62), "streak": "d8bc80", "brow": "a8844c", "tone": FAIR},
	"lis": {"title": "Lis, light seeker", "size": 1.04, "male": false, "hair": "cfc4ee", "hair_shade": Color(0.58, 0.54, 0.82), "streak": "cfc4ee", "brow": "8a80b8", "tone": FAIR}}

## The clothes all of them wear, in the same colours.
const KIT := {"shirt": CREAM, "coat_line": TRIM, "tail_line": TRIM, "belt": LEATHER, "buckle": GOLD, "trousers": DARK, "trouser": DARK, "boot": LEATHER, "boot_sole": ["2c1c20", WARM, 0.0, true], "boot_cuff": ["8a5a3c", WARM, 0.0, true], "gloves": LEATHER, "wrap": CREAM, "strap": LEATHER,
	"greave": IRON, "greave_line": TRIM, "vambrace": IRON, "vambrace_line": TRIM, "plate": IRON, "plate_line": TRIM}
## Coat, its shade, and the darker cowl.
const COATS := {"cael": ["1fa0a8", TEAL, "17606e"], "luma": ["f0822c", RED, "a8442c"], "fen": ["3f9460", TEAL, "24584a"], "sela": ["dc4048", RED, "8a2440"], "jaz": ["7a4cc4", COOL, "46307c"], "rixa": ["f0589c", RED, "9a2c70"], "bram": ["3272d0", COOL, "234684"], "lis": ["d4e4fa", COOL, "8aa4d4"]}
const PARTS := {
	"cael": {"reel": ["c98a4a", WARM, 0.0, true], "line": CREAM, "kitea": ["f0822c", RED, 0.0, true], "kiteb": CREAM, "kitec": ["1fa0a8", TEAL, 0.0, true], "kited": ["e9b44c", WARM, 0.0, true], "spar": LEATHER, "kite_edge": ["17606e", TEAL, 0.0, true], "mark": ["35304e", COOL, 0.0, false], "stitch": ["35304e", COOL, 0.0, false], "string": CREAM, "bow": ["f0822c", RED, 0.0, true],
		"locks": ["3a2a2c", Color(0.50, 0.42, 0.62), 0.0, true], "tie": GOLD},
	"luma": {"drum": IRON, "drum_rim": ["f0822c", RED, 0.2, true], "drum_skin": CREAM, "hole": ["35304e", COOL, 0.0, false], "stick": ["c98a4a", WARM, 0.0, true], "mallet": CREAM, "locks": ["5a3030", Color(0.52, 0.38, 0.58), 0.0, true]},
	"fen": {"yoke": IRON, "chain": GOLD, "lamp": IRON, "rim": GOLD, "glow": ["ffd27a", WARM, -1.25, false], "crossing": ["e9b44c", WARM, 0.2, true], "stopa": ["ff5a4a", WARM, -1.2, false], "stopb": ["ffc23a", WARM, -1.2, false], "stopc": ["4af08a", WARM, -1.15, false], "locks": ["3a3038", Color(0.48, 0.42, 0.66), 0.0, true]},
	"sela": {"front": TRIM, "pole": LEATHER, "pole_grip": CREAM, "bud": ["ffc85a", WARM, -1.25, false], "bud_cage": GOLD, "coil": ["35304e", COOL, 0.4, true], "coil_tie": GOLD},
	"jaz": {"card": CREAM, "card_line": TRIM, "pip_red": ["7a4cc4", COOL, 0.0, false], "pip_black": ["35304e", COOL, 0.0, false], "hand_card": CREAM, "hand_pip": ["7a4cc4", COOL, 0.0, false], "locks": ["9a6ae8", COOL, 0.0, true], "tie": GOLD},
	"rixa": {"arrow": ["e9b44c", WARM, 0.3, true], "arrow_glow": ["ff7ac0", WARM, -1.35, false], "arrow_bulb": ["fff0c0", WARM, -1.3, false], "frame": IRON},
	"bram": {"screw": IRON, "screw_edge": ["f0f6fc", STEEL, 0.8, true], "crank": GOLD, "crank_grip": LEATHER},
	"lis": {"wrap": ["3ae0b0", TEAL, 0.0, true], "auroraa": ["4af0b0", WARM, -1.05, false], "aurorab": ["3ac0e8", WARM, -1.0, false], "aurorac": ["a070f0", WARM, -1.05, false], "jar": ["cfe8ff", COOL, 0.9, false], "jar_light": ["6affc8", WARM, -1.3, false], "jar_lid": GOLD, "locks": ["cfc4ee", Color(0.58, 0.54, 0.82), 0.0, true], "tie": GOLD}}
const SWAY := {"tail": 0.16, "tail_line": 0.16, "card": 0.16, "card_line": 0.16, "pip_red": 0.16, "pip_black": 0.16}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var c: Array = COATS[who]
	var own := {"coat": [c[0], c[1], 0.0, true], "tail": [c[0], c[1], 0.0, true], "cowl": [c[2], c[1], 0.0, true]}
	var out := Trainers.dress(own.merged(PARTS[who]).merged(KIT), SWAY)
	if who == "lis": out["jar"] = Trainers.Looks.shader("glass.gdshader", {"tint": Color(0.62, 0.90, 1.0, 0.20), "ink": Color("2f5c8a")})
	return out
