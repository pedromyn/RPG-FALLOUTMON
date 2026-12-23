extends RefCounted
## Proposals for new looks of the stag and the peacock raider: measures and colours, for person.gd. Nothing in the game uses them.
## The models come from tools/sculpt/raider_options.py. The columns are explained in trainers.gd.

const Trainers := preload("res://showcase/trainers.gd")
const WARM := Trainers.WARM
const COOL := Trainers.COOL
const PALE := Trainers.PALE
const STEEL := Trainers.STEEL
const RED := Color(0.56, 0.38, 0.56)
const TEAL := Color(0.42, 0.46, 0.72)
const GOLD := ["e0aa4a", Color(0.60, 0.44, 0.50), 0.5, true]
const SKIN := {"lift": 0.0, "male": true, "skin": "fff6f0", "skin_shade": Color(0.80, 0.56, 0.55)}

const WHO := {
	"stag_a": {"size": 1.04, "weapon": "maul", "hair": "ecd6a6", "hair_shade": Color(0.66, 0.52, 0.62), "streak": "d8b880", "brow": "a07c50"},
	"stag_b": {"size": 1.04, "weapon": "maul", "hair": "a8502c", "hair_shade": Color(0.56, 0.40, 0.54), "streak": "8a3c22", "brow": "5e2a1c", "skin": "f2caa6", "skin_shade": Color(0.74, 0.52, 0.52)},
	"stag_c": {"size": 1.04, "weapon": "maul", "hair": "35303f", "hair_shade": Color(0.46, 0.42, 0.72), "streak": "ff6a9e", "brow": "28222f"},
	"peacock_a": {"size": 1.06, "weapon": "sabre", "hair": "2a8a90", "hair_shade": Color(0.42, 0.46, 0.74), "streak": "2a8a90", "brow": "1f4a58"},
	"peacock_b": {"size": 1.06, "weapon": "sabre", "hair": "3a3c70", "hair_shade": Color(0.46, 0.42, 0.74), "streak": "3a3c70", "brow": "262850", "skin": "f2caa6", "skin_shade": Color(0.74, 0.52, 0.52)},
	"peacock_c": {"size": 1.02, "weapon": "sabre", "hair": "eef0f6", "hair_shade": Color(0.60, 0.62, 0.84), "streak": "dfe6f2", "brow": "8a94b0"}}

const MAUL := {"maul_cog": ["c4642f", Color(0.56, 0.42, 0.56), 0.35, true], "maul_head": ["8f989c", STEEL, 0.5, true], "maul_band": ["f0b42a", STEEL, 0.0, false], "maul_grip": ["4a3330", WARM, 0.0, true]}
const SABRE := {"sabre": ["b9d4d6", STEEL, 0.7, true], "sabre_gold": GOLD, "sabre_grip": ["3a2c3a", WARM, 0.0, true]}
const PARTS := {
	"stag_a": {"coat": ["3a2c40", COOL, 0.0, true], "cuff": GOLD, "tail": ["3a2c40", COOL, 0.0, true], "tail_line": GOLD, "front_line": GOLD, "buttons": GOLD, "wax": ["f7ecd4", PALE, 0.35, true], "collar": ["9a2840", RED, 0.0, true], "clasp": GOLD, "belt": ["3a2630", WARM, 0.0, true], "buckle": GOLD,
		"trousers": ["352a38", COOL, 0.0, true], "trouser": ["352a38", COOL, 0.0, true], "boot": ["4a2a2c", WARM, 0.3, true], "boot_sole": ["241a22", COOL, 0.0, true], "boot_cuff": ["f7ecd4", PALE, 0.25, true], "antler": ["d99a3c", Color(0.58, 0.42, 0.50), 0.7, true], "candle": ["fff4de", PALE, 0.2, true], "fire": ["ffb43c", WARM, -1.5, false], "crystal": ["ffd9a0", WARM, 0.9, true], "circlet": GOLD,
		"locks": ["ecd6a6", Color(0.66, 0.52, 0.62), 0.0, true], "tie": ["8a2436", RED, 0.0, true]},
	"stag_b": {"shirt": ["33302e", COOL, 0.0, true], "haori": ["5c7848", COOL, 0.0, true], "haori_band": ["f3e6c8", PALE, 0.0, true], "haori_cuff": ["f3e6c8", PALE, 0.0, true], "spots": ["f8eed6", PALE, 0.0, false], "obi": ["c4552c", RED, 0.0, true], "obi_knot": ["c4552c", RED, 0.0, true], "cord": ["c4552c", RED, 0.0, false], "bell": GOLD,
		"trousers": ["6a4a36", WARM, 0.0, true], "trouser": ["6a4a36", WARM, 0.0, true], "wrap": ["f3e6c8", PALE, 0.0, true], "boot": ["7a4a2c", WARM, 0.0, true], "boot_sole": ["3a2620", WARM, 0.0, true], "armwrap": ["f3e6c8", PALE, 0.0, true], "antler": ["9a6c44", WARM, 0.0, true], "leaves": ["8cb84c", COOL, 0.0, true], "berries": ["e0402f", RED, 0.6, true], "ear": ["a8683c", WARM, 0.0, true], "ear_in": ["f6dcc0", WARM, 0.0, false],
		"locks": ["a8502c", Color(0.56, 0.40, 0.54), 0.0, true], "tie": ["f3e6c8", PALE, 0.0, true]},
	"stag_c": {"shirt": ["f4ece0", PALE, 0.0, true], "shirt_line": ["ff5a92", WARM, 0.0, false], "coat": ["2f2a38", COOL, 0.12, true], "fleece": ["f6e8d0", PALE, 0.0, true], "tape": ["ffd23c", WARM, 0.0, false], "zip": GOLD, "emblem": ["ff5a92", WARM, -1.1, false], "belt": ["6a3a2c", WARM, 0.0, true], "buckle": GOLD,
		"trousers": ["4a4658", COOL, 0.0, true], "trouser": ["4a4658", COOL, 0.0, true], "strap": ["2a2430", COOL, 0.0, true], "pocket": ["3e3a4a", COOL, 0.0, true], "boot": ["f4ece0", PALE, 0.2, true], "boot_sole": ["ffd23c", WARM, 0.0, true], "boot_cuff": ["f6e8d0", PALE, 0.0, true], "boot_tape": ["ff5a92", WARM, 0.0, false], "gloves": ["2a2430", COOL, 0.0, true],
		"goggle_strap": ["6a3a2c", WARM, 0.0, true], "goggles": ["2a2430", COOL, 0.4, true], "goggle_glass": ["ffb84a", WARM, 0.9, false], "neon": ["ff5a92", WARM, -1.45, false], "neon_ends": ["2a2430", COOL, 0.4, true]},
	"peacock_a": {"shirt": ["f4f0e6", PALE, 0.0, true], "coat": ["1f5f70", TEAL, 0.0, true], "coat_line": GOLD, "tail": ["1f5f70", TEAL, 0.0, true], "tail_line": GOLD, "lapel": ["1a2c50", COOL, 0.25, true], "vest": ["2c2f66", COOL, 0.2, true], "buttons": GOLD, "collar": ["1a2c50", COOL, 0.25, true], "trousers": ["23253f", COOL, 0.0, true], "trouser": ["23253f", COOL, 0.0, true], "boot": ["2a2438", COOL, 0.4, true], "boot_sole": ["15121e", COOL, 0.0, true], "boot_cuff": GOLD, "gloves": ["f4f0e6", PALE, 0.0, true],
		"glass_a": ["2fb8a8", TEAL, 0.5, false], "glass_b": ["2a86c8", COOL, 0.5, false], "lead": ["e0aa4a", Color(0.60, 0.44, 0.50), 0.4, true], "glass_rim": ["ffd45c", WARM, -1.05, false], "glass_eye": ["3ad0c0", TEAL, 0.6, false], "glass_dot": ["2a2f7c", COOL, 0.8, false], "boss": GOLD, "belt": ["3a2630", WARM, 0.0, true], "buckle": GOLD,
		"crest": ["1f5f70", TEAL, 0.0, true], "crest_eye": ["2fb8a8", TEAL, 0.0, true], "crest_dot": ["ffd45c", WARM, 0.0, false], "m_cloth": ["1a2440", COOL, 0.0, true], "m_hem": GOLD},
	"peacock_b": {"shirt": ["26263c", COOL, 0.0, true], "tunic": ["34387a", COOL, 0.0, true], "tunic_line": ["36c8b8", TEAL, 0.0, false], "skirt": ["34387a", COOL, 0.0, true], "skirt_line": ["36c8b8", TEAL, 0.0, false], "obi": ["1f1f33", COOL, 0.0, true], "obi_cord": GOLD, "scarf": ["22a096", TEAL, 0.0, true], "scarf_end": ["22a096", TEAL, 0.0, true], "scarf_rim": ["f2c64c", WARM, 0.0, false], "scarf_eye": ["2c74c0", COOL, 0.0, false], "scarf_dot": ["1c1c48", COOL, 0.0, false],
		"armlet": ["26263c", COOL, 0.0, true], "guard": ["7c84a4", STEEL, 0.6, true], "guard_line": GOLD, "trousers": ["26263c", COOL, 0.0, true], "trouser": ["26263c", COOL, 0.0, true], "wrap": ["c9cce0", PALE, 0.0, true], "boot": ["1f1f33", COOL, 0.0, true], "boot_sole": ["100f1a", COOL, 0.0, true], "locks": ["3a3c70", Color(0.46, 0.42, 0.74), 0.0, true], "tie": GOLD, "m_cloth": ["1c1c30", COOL, 0.0, true], "m_hem": ["36c8b8", TEAL, 0.0, false]},
	"peacock_c": {"shirt": ["2a7f94", TEAL, 0.0, true], "coat": ["f7f5f0", PALE, 0.0, true], "coat_line": GOLD, "tail": ["f7f5f0", PALE, 0.0, true], "tail_line": GOLD, "collar": ["f7f5f0", PALE, 0.0, true], "sash": ["2a9ab0", TEAL, 0.0, true], "gem_rim": GOLD, "gem": ["4ae0e0", TEAL, 1.0, true], "trousers": ["dfe0ea", PALE, 0.0, true], "trouser": ["dfe0ea", PALE, 0.0, true], "boot": ["f7f5f0", PALE, 0.3, true], "boot_sole": ["b88a3c", WARM, 0.0, true], "boot_cuff": GOLD, "gloves": ["2a7f94", TEAL, 0.0, true],
		"feathers": ["ffffff", Color(0.70, 0.74, 0.90), 0.0, true], "feather_line": ["bcdbe8", COOL, 0.0, false], "plume": ["fbfbff", Color(0.70, 0.74, 0.90), 0.0, true], "plume_line": ["a8dce4", COOL, 0.0, false], "plume_rim": ["e8b850", WARM, 0.0, false], "plume_eye": ["34b8c4", TEAL, 0.0, false], "plume_dot": ["1f4a80", COOL, 0.0, false], "crest": ["e8b850", WARM, 0.0, true], "crest_eye": ["fbfbff", PALE, 0.0, true], "crest_dot": ["34b8c4", TEAL, 0.0, false],
		"locks": ["eef0f6", Color(0.60, 0.62, 0.84), 0.0, true], "m_cloth": ["f7f5f0", PALE, 0.0, true], "m_hem": GOLD}}
const SWAY := {"tail": 0.16, "tail_line": 0.16, "locks": 0.14, "obi_knot": 0.10, "skirt": 0.14, "skirt_line": 0.14, "scarf_end": 0.14, "scarf_rim": 0.14, "scarf_eye": 0.14, "scarf_dot": 0.14, "plume": 0.12, "plume_line": 0.12, "plume_rim": 0.12, "plume_eye": 0.12, "plume_dot": 0.12}

static func one(who: String) -> Dictionary: return SKIN.merged(WHO[who], true)
static func materials(who: String) -> Dictionary: return Trainers.dress(PARTS[who].merged(MAUL if WHO[who]["weapon"] == "maul" else SABRE), SWAY)
