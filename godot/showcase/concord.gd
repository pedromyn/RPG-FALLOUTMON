extends RefCounted
## The Concord: three mages, the archmage, the holy child and the founder. Measures and colours, for person.gd.
## The models come from tools/sculpt/concord.py. The columns are explained in trainers.gd and ascendants.gd. Names and colours are Claude's picks.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const COOL := Trainers.COOL
const DUSK := Color(0.64, 0.56, 0.86)
const MILK := Color(0.76, 0.64, 0.74)
const AMBER := Color(0.70, 0.46, 0.50)

const WHO := {
	"con_common": {"title": "Concord mage", "size": 1.0, "male": true, "hair": "8a4a34", "hair_shade": Color(0.54, 0.40, 0.58), "streak": "8a4a34", "brow": "5a3024", "tone": Act2.FAIR},
	"con_singer": {"title": "Concord singer", "size": 1.08, "male": false, "hair": "c79ad8", "hair_shade": Color(0.60, 0.48, 0.78), "streak": "c79ad8", "brow": "7a5490", "tone": Act2.FAIR},
	"con_veiled": {"title": "Concord elite", "size": 1.18, "male": true, "hair": "ffffff", "hair_shade": MILK, "streak": "ffffff", "brow": "ffffff", "tone": Act2.FAIR},
	"con_archmage": {"title": "Archmage of the Concord", "size": 1.18, "male": false, "hair": "8a5fa8", "hair_shade": Color(0.68, 0.58, 0.82), "streak": "4a3a6e", "brow": "3a2c54", "tone": Act2.TAN, "mood": {0: 0.3}},
	"con_child": {"title": "Holy child", "size": 0.76, "male": false, "hair": "fff0cc", "hair_shade": Color(0.80, 0.66, 0.74), "streak": "fff0cc", "brow": "c8a878", "tone": Act2.FAIR, "bones": {"C_Head": 1.24}},
	"con_founder": {"title": "Founder of the Concord", "size": 1.22, "male": true, "hair": "fff0c4", "hair_shade": Color(0.82, 0.68, 0.74), "streak": "f2e6cc", "brow": "b09a78", "tone": Act2.FAIR, "mood": {0: 0.3}}}

const ROBE := ["4b3f86", DUSK, 0.0, true]
const DEEP := ["332a62", DUSK, 0.0, true]
const CREAM := ["fbf1de", MILK, 0.0, true]
const GOLD := ["f0b94a", AMBER, 0.7, true]
const TRIM := ["f0b94a", AMBER, 0.4, false]
const STARS := ["ffe7a6", AMBER, 0.0, false]
const LEATHER := ["7a4a36", Trainers.WARM, 0.2, true]
const LIGHT := ["ffe08a", AMBER, -1.2, false]
const KIT := {"coat": ROBE, "coat_line": TRIM, "shirt": CREAM, "belt": LEATHER, "tail": ROBE, "tail_line": TRIM, "tail_band": DEEP, "tail_star": STARS, "lining": ["8f7cc8", DUSK, 0.0, false], "gown": CREAM, "gown_line": TRIM, "sleeve": ROBE, "sleeve_in": ["8f7cc8", DUSK, 0.0, false], "sleeve_band": DEEP, "sleeve_line": TRIM,
	"mantle": DEEP, "mantle_line": TRIM, "mantle2": ROBE, "mantle2_line": TRIM, "collar": DEEP, "collar_line": TRIM, "clasp": GOLD, "clasp_light": LIGHT, "stole": CREAM, "stole_line": TRIM, "stole_star": TRIM, "trousers": ["3c3658", COOL, 0.0, true], "trouser": ["3c3658", COOL, 0.0, true], "boot": LEATHER, "boot_sole": ["4a3030", Trainers.WARM, 0.0, true],
	"cape": ROBE, "cape_in": ["8f7cc8", DUSK, 0.0, false], "cape_line": TRIM, "cape_star": STARS, "halo": GOLD, "halo_light": LIGHT, "halo_star": LIGHT, "ray": GOLD, "staff": ["8a5a40", Trainers.WARM, 0.1, true], "staff_ring": GOLD, "staff_light": LIGHT, "earring": GOLD, "fillet": GOLD}
const PARTS := {
	"con_common": {"hood": ROBE, "book": ["8e3f4e", Trainers.WARM, 0.2, true], "book_page": CREAM, "book_mark": TRIM, "cord": GOLD, "belt": ["c9a26a", Trainers.WARM, 0.1, true]},
	"con_singer": {"coat": CREAM, "sleeve": CREAM, "sleeve_in": ["d9c4e6", MILK, 0.0, false], "sleeve_band": ROBE, "tail": CREAM, "tail_band": ROBE, "lining": ["d9c4e6", MILK, 0.0, false], "gown": ROBE, "mantle": ROBE, "stole": DEEP, "belt": GOLD, "collar": CREAM, "page": CREAM, "page_light": ["d99a2c", AMBER, 0.0, false]},
	"con_veiled": {"cowl": DEEP, "cowl_line": TRIM, "face": GOLD, "face_dark": ["6a3f30", Trainers.WARM, 0.0, false], "tear": ["fff6d8", AMBER, -1.15, false], "belt": GOLD, "mantle2": CREAM, "mantle": DEEP, "gown": DEEP},
	"con_archmage": {"hat": ROBE, "hat_line": TRIM, "hat_band": GOLD, "hat_star": LIGHT, "hat_charm": GOLD, "belt": GOLD, "gown": DEEP, "cape": DEEP, "mantle": CREAM},
	"con_child": {"coat": CREAM, "sleeve": CREAM, "sleeve_in": ["f3dcb0", MILK, 0.0, false], "sleeve_band": GOLD, "sash": GOLD, "mantle2": ["fffaf0", MILK, 0.0, true], "mantle": ["f0b94a", AMBER, 0.2, true], "cape": ["fffaf0", MILK, 0.0, true], "cape_in": ["f3dcb0", MILK, 0.0, false], "cape_star": TRIM, "stole": ROBE, "rabbit": ["b98a6c", Trainers.WARM, 0.0, true], "rabbit_eye": ["3a2430", COOL, 0.0, false]},
	"con_founder": {"coat": CREAM, "lining": ["f3dcb0", MILK, 0.0, false], "tail": CREAM, "sleeve": CREAM, "sleeve_band": GOLD, "gown": DEEP, "mantle2": CREAM, "mantle": ["f0b94a", AMBER, 0.2, true], "stole": DEEP, "cape": CREAM, "cape_in": DEEP, "cape_star": TRIM, "belt": GOLD, "collar": CREAM}}
const SWAY := {"tail": 0.12, "tail_line": 0.12, "tail_band": 0.12, "tail_star": 0.12, "lining": 0.12, "gown": 0.10, "gown_line": 0.10, "cape": 0.13, "cape_in": 0.13, "cape_line": 0.13, "cape_star": 0.13, "stole": 0.08, "stole_line": 0.08, "stole_star": 0.08}

static func one(who: String) -> Dictionary: return {"lift": 0.0}.merged(WHO[who]).merged(WHO[who]["tone"])
static func materials(who: String) -> Dictionary:
	var out := Trainers.dress(KIT.merged(PARTS[who], true), SWAY); var tint := Color(WHO[who]["hair"])
	var hair := func(pic: String, bright: float, more := {}) -> ShaderMaterial: return Looks.figure({"tint": tint * bright, "shade": WHO[who]["hair_shade"], "rim": 0.45, "bias": 0.1, "tex": load("res://showcase/%s.png" % pic)}.merged(more, true))
	out["hair"] = hair.call("asc_hair", 1.15, {"cloth": 0.10})
	match who:
		"con_singer": out["strands"] = hair.call("rixa_body_F00_000_Hair_00_01", 1.15)
		"con_archmage": out["fringe"] = hair.call("con_child_body_F00_000_Hair_00_01", 1.15)
		"con_child": out["strands"] = hair.call("con_child_body_F00_000_Hair_00_01", 1.1); out["strands_back"] = hair.call("con_child_body_F00_000_HairBack_00", 1.1)
		"con_founder": out["hair"] = hair.call("asc_hair", 1.35, {"cloth": 0.10}); out["fringe"] = hair.call("con_founder_body_F00_000_Hair_00_01", 1.15)
	return out
