extends RefCounted
## The Restorers: three soldiers in spotless white and their general. Measures and colours, for person.gd.
## The models come from tools/sculpt/restorers.py. The columns are explained in trainers.gd and ascendants.gd. Names and colours are Claude's picks.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const STEEL := Trainers.STEEL
const SNOW := Color(0.66, 0.70, 0.88)

const WHO := {
	"res_common": {"title": "Restorer soldier", "size": 1.0, "male": true, "hair": "d2a67c", "hair_shade": Color(0.64, 0.50, 0.58), "streak": "d2a67c", "brow": "8a6a48", "tone": Act2.FAIR},
	"res_engineer": {"title": "Restorer engineer", "size": 1.07, "male": false, "hair": "4a4660", "hair_shade": Color(0.48, 0.44, 0.70), "streak": "8fd8ff", "brow": "302c40", "tone": Act2.FAIR},
	"res_elite": {"title": "Restorer elite", "size": 1.14, "male": true, "hair": "dfe3ec", "hair_shade": SNOW, "streak": "dfe3ec", "brow": "dfe3ec", "tone": Act2.FAIR},
	"res_general": {"title": "General of the Restorers", "size": 1.18, "male": false, "hair": "e6e6ee", "hair_shade": Color(0.60, 0.60, 0.80), "streak": "e6e6ee", "brow": "9a9aa6", "tone": Act2.FAIR, "mood": {18: 0.45, 10: 0.5, 22: 0.25}}}

const WHITE := ["f6f5f1", SNOW, 0.0, true]
const PORCELAIN := ["f8f8f8", SNOW, 0.35, true]
const NIGHT := ["39435f", COOL, 0.0, true]
const LINE := ["9fb4d2", STEEL, 0.5, false]
const METAL := ["c3cbd8", STEEL, 0.7, true]
const LIGHT := ["6fd0ff", COOL, -1.25, false]
const KIT := {"coat": WHITE, "coat_line": LINE, "panel": WHITE, "panel_line": LINE, "button": METAL, "collar": WHITE, "collar_line": LINE, "belt": NIGHT, "buckle": METAL, "tail": WHITE, "tail_line": LINE, "lining": ["8fa6cc", COOL, 0.0, false],
	"trousers": NIGHT, "trouser": NIGHT, "boot": ["eeeef0", SNOW, 0.25, true], "boot_sole": ["39435f", COOL, 0.0, true], "boot_cuff": LINE, "cuff": WHITE, "cuff_line": LINE, "cuff_light": LIGHT, "pauldron": PORCELAIN, "pauldron_line": LINE,
	"cape": WHITE, "cape_in": ["8fa6cc", COOL, 0.0, false], "cape_line": LINE, "sign": ["6f8ab8", COOL, 0.0, false], "sign_light": LIGHT, "clasp": METAL, "clasp_light": LIGHT}
const PARTS := {
	"res_common": {"lance": PORCELAIN, "lance_ring": METAL, "lance_head": METAL, "lance_light": LIGHT},
	"res_engineer": {"gauntlet": PORCELAIN, "gauntlet_light": LIGHT, "rack": PORCELAIN, "rack_line": LINE, "eggs": PORCELAIN, "egg_light": LIGHT, "harness": NIGHT, "bot": PORCELAIN, "bot_core": LIGHT, "bot_joint": METAL, "lens": METAL, "lens_light": LIGHT},
	"res_elite": {"under": NIGHT, "plates": PORCELAIN, "plates_light": LIGHT, "legplate": PORCELAIN, "leg_light": LIGHT, "panelskirt": PORCELAIN, "panelskirt_line": LINE, "helm": PORCELAIN, "helm_line": ["6f8ab8", COOL, 0.0, false], "helm_light": LIGHT, "helm_door": LIGHT, "door": PORCELAIN, "door_line": LINE, "door_light": LIGHT, "door_arm": METAL},
	"res_general": {"paint": ["e6b5a2", Color(0.80, 0.60, 0.60), 0.0, false], "cord": METAL, "m_ribbon": ["e2574c", Trainers.WARM, 0.0, false], "m_star": ["ffd24a", Trainers.WARM, 0.0, true], "m_button": ["e2574c", Trainers.WARM, 0.2, true], "m_frame": ["b9804a", Trainers.WARM, 0.2, true], "m_photo": ["f3e2bd", Trainers.WARM, 0.0, false], "m_faces": ["7a5038", Trainers.WARM, 0.0, false],
		"m_bird": ["4aa86a", COOL, 0.0, true], "m_beak": ["f2a03c", Trainers.WARM, 0.0, false], "m_lace": ["e2574c", Trainers.WARM, 0.0, false], "m_shoe": ["d8584e", Trainers.WARM, 0.1, true], "m_sole": ["f6efe0", Trainers.PALE, 0.0, false], "sheath": PORCELAIN, "hilt": METAL, "earring": METAL}}
## Whose picture of strands they borrow: they wear the hair of the same sample.
const HAIR_OF := {"res_common": "jaz_body_F00_000_Hair_00", "res_engineer": "rixa_body_F00_000_Hair_00_01", "res_general": "asc_seer_body_F00_000_Hair_00_01"}
const SWAY := {"tail": 0.12, "tail_line": 0.12, "lining": 0.12, "cape": 0.13, "cape_in": 0.13, "cape_line": 0.13, "sign": 0.13, "sign_light": 0.13}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var out := Trainers.dress(PARTS[who].merged(KIT), SWAY)
	var look := {"tint": Color(WHO[who]["hair"]) * 1.15, "shade": WHO[who]["hair_shade"], "rim": 0.45, "bias": 0.1}
	out["hair"] = Looks.figure(look.merged({"tex": load("res://showcase/asc_hair.png"), "cloth": 0.10}))
	if who == "res_general":      # hair of two samples; their pictures differ in brightness
		look["tint"] = Color(WHO[who]["hair"]) * 1.08
		out["strands_back"] = Looks.figure(look.merged({"tex": load("res://showcase/asc_seer_body_F00_000_HairBack_00.png"), "cut": 0.4}))
		out["fringe"] = Looks.figure(look.merged({"tex": load("res://showcase/rixa_body_F00_000_Hair_00_01.png"), "tint": Color(WHO[who]["hair"]) * 1.45}, true))
	if HAIR_OF.has(who): out["strands"] = Looks.figure(look.merged({"tex": load("res://showcase/%s.png" % HAIR_OF[who])}))
	if who == "res_common": out["strands"] = Looks.figure(look.merged({"tex": load("res://showcase/%s.png" % HAIR_OF[who]), "tint": Color(WHO[who]["hair"]) * 1.6}, true))      # a darker picture than the others
	return out
