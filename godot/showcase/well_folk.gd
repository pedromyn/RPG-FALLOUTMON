extends RefCounted
## The people of the home village in the dry well: the father who leads it and two villagers. Measures and colours, for person.gd.
## The models come from tools/sculpt/well_folk.py. The columns are explained in trainers.gd and ascendants.gd. Names and colours are Claude's picks.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const WARM := Trainers.WARM
const MILK := Color(0.74, 0.66, 0.80)
const SEA := Color(0.46, 0.50, 0.78)

const WHO := {
	"home_father": {"title": "The father", "size": 1.16, "male": true, "hair": "77709a", "hair_shade": Color(0.52, 0.46, 0.76), "streak": "77709a", "brow": "2f2944", "tone": Act2.FAIR, "mood": {0: 0.0}},
	"home_carrier": {"title": "Water carrier", "size": 1.06, "male": false, "hair": "b5623f", "hair_shade": Color(0.60, 0.42, 0.56), "streak": "b5623f", "brow": "74402c", "tone": Act2.TAN},
	"home_potter": {"title": "Potter", "size": 1.0, "male": true, "hair": "efcf90", "hair_shade": Color(0.72, 0.54, 0.60), "streak": "efcf90", "brow": "8a6236", "tone": Act2.BROWN}}

const CREAM := ["f6eedd", MILK, 0.0, true]
const ROPE := ["d9b27c", WARM, 0.0, true]
const LEATHER := ["7a5148", WARM, 0.2, true]
const WATER := ["8ff0ff", COOL, -1.3, false]
const DARK := ["3a3d5c", COOL, 0.0, true]
const BRASS := ["e8b45a", WARM, 0.6, true]
const KIT := {"shirt": CREAM, "trousers": DARK, "trouser": DARK, "boot": LEATHER, "boot_sole": ["4a3034", WARM, 0.0, true], "rope": ROPE, "strap": LEATHER, "jar_light": WATER, "jar_cord": ROPE}
const PARTS := {
	"home_father": {"coat": ["1f5f7d", SEA, 0.0, true], "coat_line": ["f0dcb0", MILK, 0.0, false], "tail": ["1f5f7d", SEA, 0.0, true], "tail_line": ["f0dcb0", MILK, 0.0, false], "lining": ["7fc4c0", COOL, 0.0, false], "glaze": ["9fe0dc", COOL, 0.0, false],
		"stole": CREAM, "stole_line": ["c8574a", WARM, 0.0, false], "years": ["2c6f9c", COOL, 0.0, false], "mantle": ["163f5e", SEA, 0.0, true], "mantle_line": ["9fe0dc", COOL, 0.0, false], "collar": ["163f5e", SEA, 0.0, true], "drop": WATER, "cord": BRASS,
		"bandage": ["e9dcc6", MILK, 0.0, true], "ember": ["ff9a4a", WARM, -1.15, false], "rod": ["8a6a5e", WARM, 0.1, true], "notch": BRASS, "jar": ["dfeee6", COOL, 0.45, true], "jar_band": ["2c6f9c", COOL, 0.3, false], "tie": ["c8574a", WARM, 0.0, true], "paint": ["d9a08e", Color(0.80, 0.60, 0.60), 0.0, false]},
	"home_carrier": {"coat": CREAM, "coat_line": ["d9806a", WARM, 0.0, false], "tail": ["d9806a", Color(0.70, 0.46, 0.60), 0.0, true], "tail_line": CREAM, "tail_band": ["a84a5a", WARM, 0.0, false], "lining": ["f2c4a8", MILK, 0.0, false], "gown": ["2f7f86", SEA, 0.0, true], "gown_line": ["bfe8de", COOL, 0.0, false], "glaze": ["bfe8de", COOL, 0.0, false],
		"mantle": ["f0c46a", Color(0.74, 0.54, 0.56), 0.0, true], "mantle_line": ["a84a5a", WARM, 0.0, false], "glaze2": ["a84a5a", WARM, 0.0, false], "scarf": ["2f7f86", SEA, 0.0, true], "jar": ["7fb8a8", COOL, 0.5, true], "jar_band": ["f6eedd", MILK, 0.2, false], "net": ROPE},
	"home_potter": {"coat": ["7a6fae", COOL, 0.0, true], "coat_line": CREAM, "shirt": CREAM, "apron": ["efe2cc", MILK, 0.0, true], "finger": ["c8705a", WARM, 0.0, false], "mantle": ["4f9a86", SEA, 0.0, true], "mantle_line": CREAM, "glaze2": CREAM, "scarf": ["e0725e", WARM, 0.0, true],
		"trousers": ["5a4f6e", COOL, 0.0, true], "trouser": ["5a4f6e", COOL, 0.0, true], "pot0": ["3f6fb0", COOL, 0.5, true], "pot0_band": CREAM, "pot1": ["e0725e", WARM, 0.5, true], "pot1_band": CREAM}}
## Whose picture of strands they borrow: they wear the hair of the same sample. How much brighter it has to be.
const HAIR_OF := {"home_father": ["jaz_body_F00_000_Hair_00", 1.6], "home_carrier": ["rixa_body_F00_000_Hair_00_01", 1.15]}
const SWAY := {"tail": 0.12, "tail_line": 0.12, "tail_band": 0.12, "lining": 0.12, "glaze": 0.12, "gown": 0.10, "gown_line": 0.10, "stole": 0.08, "stole_line": 0.08, "years": 0.08, "apron": 0.06, "finger": 0.06}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var out := Trainers.dress(KIT.merged(PARTS[who], true), SWAY); var tint := Color(WHO[who]["hair"])
	var look := {"shade": WHO[who]["hair_shade"], "rim": 0.45, "bias": 0.1}
	if HAIR_OF.has(who): out["strands"] = Looks.figure(look.merged({"tint": tint * HAIR_OF[who][1], "tex": load("res://showcase/%s.png" % HAIR_OF[who][0])}))
	out["tail_hair"] = Looks.figure(look.merged({"tint": tint * 1.05}))
	out["beard"] = Looks.figure(look.merged({"tint": tint * 0.92}))
	return out
