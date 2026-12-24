extends RefCounted
## The Ascendants: three grunts in living armour and their champion. Measures and colours, for person.gd.
## The models come from tools/sculpt/ascendants.py. The columns are explained in trainers.gd. Names and colours are Claude's picks.

const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const PALE := Trainers.PALE
const STEEL := Trainers.STEEL
const WINE := Color(0.50, 0.34, 0.60)
const BONE := Color(0.66, 0.54, 0.66)

## bones: parts of the body made larger or smaller than the sample's. mood: face shapes, by number, instead of the usual light smile.
const WHO := {
	"asc_common": {"title": "Ascendant fighter", "size": 0.99, "male": true, "hair": "a8583c", "hair_shade": Color(0.56, 0.40, 0.56), "streak": "7a3a34", "brow": "4a2420", "tone": Act2.TAN, "mood": {2: 0.6}},
	"asc_seer": {"title": "Ascendant seer", "size": 1.08, "male": false, "hair": "e6e2ee", "hair_shade": Color(0.60, 0.54, 0.80), "streak": "c43050", "brow": "8a80a0", "tone": Act2.FAIR, "mood": {0: 0.45}},
	"asc_brute": {"title": "Ascendant elite", "size": 1.20, "male": true, "hair": "2a2834", "hair_shade": COOL, "streak": "2a2834", "brow": "2a2834", "tone": Act2.TAN},
	"asc_champion": {"title": "Champion of the Ascendants", "size": 1.32, "male": true, "hair": "5a3a30", "hair_shade": Color(0.52, 0.38, 0.58), "streak": "5a3a30", "brow": "2c1a18", "tone": Act2.TAN, "bones": {"C_Head": 0.88, "L_Hand": 1.25, "R_Hand": 1.25}, "mood": {2: 0.65}}}

const SHELL := ["6a2c50", WINE, 0.32, true]
const EDGE := ["c23a56", WINE, 0.3, false]
const FLESH := ["e0485c", Color(0.58, 0.30, 0.50), 0.5, true]
const TOOTH := ["f6ead2", BONE, 0.3, true]
const HORN := ["d8c4a4", BONE, 0.3, true]
const LIGHT := ["ffb52e", Trainers.WARM, -1.30, false]
const SLIT := ["2a1020", WINE, 0.0, false]
const LID := ["8a3458", WINE, 0.4, true]
const CLOTH := ["3a3c4a", COOL, 0.0, true]
const GREY := ["a4acbc", STEEL, 0.7, true]
const KIT := {"suit": CLOTH, "suit_line": ["a4acbc", STEEL, 0.6, false], "trousers": CLOTH, "trouser": CLOTH, "belt": GREY, "boot": ["2c2c38", COOL, 0.4, true], "boot_sole": ["1e1e28", COOL, 0.0, true], "gloves": ["2c2c38", COOL, 0.3, true],
	"tail": ["4a4e5e", COOL, 0.0, true], "tail_line": ["a4acbc", STEEL, 0.5, false], "greave": SHELL, "talon": HORN, "shell": SHELL, "rim": EDGE, "flesh": FLESH, "brow": LID, "tooth": TOOTH, "leg": LID, "spine": LID, "pauldron": SHELL, "bracer": SHELL,
	"eye": LIGHT, "eye_slit": SLIT, "eye_lid": LID}
const PARTS := {
	"asc_common": {"bone": TOOTH, "vein": ["ff5a50", Trainers.WARM, -1.2, false], "arm_eye": LIGHT, "arm_eye_slit": SLIT, "arm_eye_lid": LID},
	"asc_seer": {"hump": SHELL, "neck": FLESH, "ring": SHELL, "petal": LID, "stalk": LIGHT, "stalk_slit": SLIT, "stalk_lid": LID, "tail": ["5c2a4c", WINE, 0.4, true], "tail_line": EDGE},
	"asc_brute": {"helm": ["6a2c50", WINE, 0.12, true], "jaw": SHELL, "horn": HORN, "heart": ["ff7a3a", Trainers.WARM, -1.25, false], "bar": HORN, "belly": LID, "maw": TOOTH, "thorn": HORN, "shoulder_eye": LIGHT, "shoulder_eye_slit": SLIT, "shoulder_eye_lid": LID, "claw": SHELL, "thumb": SHELL, "cut": TOOTH, "joint": FLESH, "thigh": SHELL, "whip": SHELL, "sting": HORN},
	"asc_champion": {"skin": ["f0c8a2", Color(0.80, 0.60, 0.58), 0.0, true], "scar": ["d98a7c", WINE, 0.0, false], "scar_arm": ["d98a7c", WINE, 0.0, false], "scar_face": ["d98a7c", WINE, 0.0, false], "beard": ["5a3a30", Color(0.52, 0.38, 0.58), 0.0, false], "mane": ["5a3a30", Color(0.52, 0.38, 0.58), 0.0, true],
		"fur": ["d8cdbc", BONE, 0.0, true], "hide": ["7a2c44", WINE, 0.0, true], "stripe": ["2e1c30", WINE, 0.0, false], "fringe": ["d8cdbc", BONE, 0.0, true], "skull": TOOTH, "socket": ["2a1020", WINE, 0.0, false], "fang": TOOTH, "horn": HORN, "tusk": TOOTH, "strap": ["4a3028", Trainers.WARM, 0.2, true], "belt": ["4a3028", Trainers.WARM, 0.3, true], "plate": ["e9b44c", Color(0.60, 0.44, 0.50), 0.8, true], "plate_mark": ["4a3028", Trainers.WARM, 0.0, false],
		"loin": ["7a2c44", WINE, 0.0, true], "boot": ["4a3028", Trainers.WARM, 0.2, true], "boot_cuff": ["d8cdbc", BONE, 0.0, true], "binding": ["2c2c38", COOL, 0.0, true], "wraps": ["e8dcc4", PALE, 0.0, true], "cuff": GREY}}
const SWAY := {"tail": 0.14, "tail_line": 0.14, "hide": 0.12, "stripe": 0.12, "fringe": 0.12, "loin": 0.12}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary: return Trainers.dress(PARTS[who].merged(KIT), SWAY)
