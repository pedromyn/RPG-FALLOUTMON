extends RefCounted
## The Ascendants: three grunts in living armour and their champion. Measures and colours, for person.gd.
## The models come from tools/sculpt/ascendants.py. The columns are explained in trainers.gd. Names and colours are Claude's picks.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const PALE := Trainers.PALE
const STEEL := Trainers.STEEL
const WINE := Color(0.50, 0.34, 0.60)
const BONE := Color(0.66, 0.54, 0.66)

## bones: parts of the body made larger or smaller than the sample's. mood: face shapes, by number, instead of the usual light smile.
const WHO := {
	"asc_common": {"title": "Ascendant fighter", "size": 1.02, "male": true, "hair": "565a74", "hair_shade": Color(0.50, 0.48, 0.70), "streak": "8a8890", "brow": "3a3840", "tone": Act2.TAN, "mood": {2: 0.35}},
	"asc_seer": {"title": "Ascendant seer", "size": 1.08, "male": false, "hair": "e6e2ee", "hair_shade": Color(0.60, 0.54, 0.80), "streak": "c43050", "brow": "8a80a0", "tone": Act2.FAIR, "mood": {0: 0.45}},
	"asc_brute": {"title": "Ascendant elite", "size": 1.20, "male": true, "hair": "2a2834", "hair_shade": COOL, "streak": "2a2834", "brow": "2a2834", "tone": Act2.TAN},
	"asc_champion": {"title": "Champion of the Ascendants", "size": 1.32, "male": true, "hair": "5a3a30", "hair_shade": Color(0.52, 0.38, 0.58), "streak": "5a3a30", "brow": "2c1a18", "tone": Act2.TAN, "bones": {"C_Head": 0.88, "L_Hand": 1.25, "R_Hand": 1.25}, "mood": {2: 0.65}}}

const SOOT := Color(0.46, 0.46, 0.60)
const SHELL := ["62656f", SOOT, 0.25, true]                  # the grey of their city
const EDGE := ["b4b8c2", STEEL, 0.5, false]
const FLESH := ["85868f", SOOT, 0.2, true]
const TOOTH := ["ddd8cc", BONE, 0.2, true]
const HORN := ["b9b4aa", BONE, 0.2, true]
const LIGHT := ["ff3a44", Trainers.WARM, -1.30, false]
const EYE := ["ffb52e", Trainers.WARM, -1.30, false]
const SLIT := ["1c1a24", SOOT, 0.0, false]
const LID := ["474a54", SOOT, 0.3, true]
const CLOTH := ["3a3c46", COOL, 0.0, true]
const GREY := ["a4acbc", STEEL, 0.7, true]
const KIT := {"suit": CLOTH, "suit_line": ["a4acbc", STEEL, 0.6, false], "trousers": CLOTH, "trouser": CLOTH, "belt": GREY, "boot": ["2c2c34", COOL, 0.2, true], "boot_sole": ["1e1e26", COOL, 0.0, true], "gloves": ["2c2c34", COOL, 0.2, true],
	"tail": ["4a4e5a", COOL, 0.0, true], "tail_line": ["a4acbc", STEEL, 0.5, false], "greave": SHELL, "talon": HORN, "shell": SHELL, "rim": EDGE, "spine": LID, "bracer": SHELL,
	"eye": LIGHT, "eye_slit": SLIT, "eye_lid": LID}
const SKIN := ["e8bd97", Color(0.78, 0.58, 0.57), 0.0, true]
const HIDE := ["6e727e", SOOT, 0.0, true]
## What the common one and the elite share: a beast's hide, plates of slate, steel with lights in it, woven cloth, cords and beads.
const GROWN := {"skin": SKIN, "beast": HIDE, "hide": HIDE, "head": HIDE, "root": HIDE, "shin": HIDE, "slate": ["484b56", SOOT, 0.08, true], "quill": ["9a9eaa", STEEL, 0.3, true], "gum": ["3a2a34", SOOT, 0.2, false], "tooth": TOOTH, "tusk": TOOTH, "claw": ["2c2d36", SOOT, 0.5, true], "claw_l": ["2c2d36", SOOT, 0.5, true], "claw_r": ["2c2d36", SOOT, 0.5, true], "paw_l": HIDE, "paw_r": HIDE, "knuckle": HIDE, "talon": ["2c2d36", SOOT, 0.5, true],
	"feather": GREY, "clamp": GREY, "clamp_light": LIGHT, "port": GREY, "port_light": LIGHT, "cable": ["2a2b33", COOL, 0.3, true], "ink_light": LIGHT, "ink": ["33323c", SOOT, 0.0, false], "paint": ["33323c", SOOT, 0.0, false], "bands": ["a9a59c", PALE, 0.0, true], "binding": ["a9a59c", PALE, 0.0, true], "armlet": GREY, "string": ["2a2b33", COOL, 0.0, false],
	"locks": ["8d8c94", SOOT, 0.0, true], "lock_ring": GREY, "lock_tip": LIGHT, "loin": ["4c4e59", COOL, 0.0, true], "weave": ["c9c4b8", PALE, 0.0, false], "cord": ["a9a59c", PALE, 0.0, true], "wrap": ["8f8c88", PALE, 0.0, true], "wrap_line": ["33343d", COOL, 0.0, false], "belt": ["a9a59c", PALE, 0.0, true], "bead": GREY,
	"rib": ["c6c2b8", BONE, 0.2, true], "pole": ["b9b6ae", BONE, 0.2, true], "pole_ring": GREY, "mask": ["b4b5bb", STEEL, 0.15, true], "feeler": ["5a5d68", SOOT, 0.2, true], "antler": ["55575f", SOOT, 0.2, true], "antler_ring": GREY, "antler_light": LIGHT}
const PARTS := {
	"asc_common": GROWN,
	"asc_seer": {"hump": SHELL, "neck": FLESH, "ring": SHELL, "petal": LID, "leg": LID, "eye": EYE, "stalk": EYE, "stalk_slit": SLIT, "stalk_lid": LID, "tail": ["50535e", SOOT, 0.3, true], "tail_line": EDGE},
	"asc_brute": GROWN,
	"asc_champion": {"skin": ["f0c8a2", Color(0.80, 0.60, 0.58), 0.0, true], "scar": ["d98a7c", WINE, 0.0, false], "scar_arm": ["d98a7c", WINE, 0.0, false], "scar_face": ["d98a7c", WINE, 0.0, false], "beard": ["5a3a30", Color(0.52, 0.38, 0.58), 0.0, false], "mane": ["5a3a30", Color(0.52, 0.38, 0.58), 0.0, true],
		"fur": ["d8cdbc", BONE, 0.0, true], "hide": ["7a2c44", WINE, 0.0, true], "stripe": ["2e1c30", WINE, 0.0, false], "fringe": ["d8cdbc", BONE, 0.0, true], "skull": TOOTH, "socket": ["2a1020", WINE, 0.0, false], "fang": TOOTH, "horn": HORN, "tusk": TOOTH, "strap": ["4a3028", Trainers.WARM, 0.2, true], "belt": ["4a3028", Trainers.WARM, 0.3, true], "plate": ["e9b44c", Color(0.60, 0.44, 0.50), 0.8, true], "plate_mark": ["4a3028", Trainers.WARM, 0.0, false],
		"loin": ["7a2c44", WINE, 0.0, true], "boot": ["4a3028", Trainers.WARM, 0.2, true], "boot_cuff": ["d8cdbc", BONE, 0.0, true], "binding": ["2c2c38", COOL, 0.0, true], "wraps": ["e8dcc4", PALE, 0.0, true], "cuff": GREY}}
const SWAY := {"tail": 0.14, "tail_line": 0.14, "hide": 0.12, "stripe": 0.12, "fringe": 0.12, "loin": 0.12, "weave": 0.12, "cord": 0.12, "wrap": 0.08, "wrap_line": 0.08}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var out := Trainers.dress(PARTS[who].merged(KIT), SWAY)
	if who == "asc_common":
		var look := {"tint": Color(WHO[who]["hair"]) * 1.15, "shade": WHO[who]["hair_shade"], "tex": load("res://showcase/asc_hair.png"), "cloth": 0.10, "rim": 0.45, "bias": 0.1}
		out["hair"] = Looks.figure(look)
		out["fringe"] = Looks.figure(look.merged({"tex": load("res://showcase/jaz_body_F00_000_Hair_00.png"), "tint": Color("585b70") * 1.3, "cloth": 0.0}, true))
	return out
