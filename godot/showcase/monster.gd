extends Node3D
## One monster: loads its sculpt, gives each part a colour and moves it.

const Looks := preload("res://showcase/looks.gd")
const DIR := "res://showcase/"
const LADEN := ["ramophone", "tabuleira", "varalti", "postigo", "mordogosta", "acendelume", "fotocorvo", "guaxinistro", "ratola", "raposiris", "sapatuba", "louvanoiva", "coruronda", "camaleobo", "morsorvete", "abeluz", "morcelata", "abutrono", "naufraguim", "cabadalo", "jacorte", "leossada", "medulustre", "trilobo", "hipojardim", "elefenda", "renaufragio", "hienareia", "cavabreu", "cavaluto", "salguelote", "salguelote_willow", "atrilebre", "represano", "explosouro", "estalamar", "toupeiser", "lunaleia", "heleao", "fissenguia", "lumeboi", "ursotao", "tatoca", "escorpredio", "polvielas", "cacotouro", "tubalanca"]      # their arms swing less: they hold things, or something else does the work

@export var species := "kilnip"
var kind := species         # the monster it moves like: a ruined one moves like the healthy one
var clock := 0.0
var hop := 0.0       # seconds of happy hopping left
var bones: Skeleton3D
var face: ShaderMaterial
var light: OmniLight3D
var glowing: Array[ShaderMaterial] = []
var skins: Array[ShaderMaterial] = []

# set by whoever drives the monster; all zero in the look test
var walk := 0.0      # 0 standing, 1 walking, more for running
var wind := 0.0      # 0 relaxed, 1 fully wound up for an attack
var strike := 0.0    # 1 at the moment of the attack, falling to 0
var asleep := false
var dizzy := false
var tuck := 0.0      # Parcoil: 1 inside its shell
var spin := 0.0      # Basinback: 1 while it whirls round with its hammer
var empty := false   # Reeleon: its reel is in the air
var steps := 0.0
var wet: Array = []    # the fountain's water: [mesh, surface, material]

func _c(tint: String, shade: Color, more := {}, width := 1.5) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.3}
	p.merge(more, true)
	return Looks.figure(p, width > 0.0, width)

func _materials() -> Dictionary:
	var steel := Color(0.50, 0.50, 0.68)
	match species:
		"postigo", "mordogosta", "acendelume", "fotocorvo", "guaxinistro", "ratola", "raposiris", "sapatuba", "louvanoiva", "coruronda", "camaleobo", "morsorvete", "abeluz", "morcelata", "abutrono", "naufraguim", "cabadalo", "jacorte", "leossada", "medulustre", "trilobo", "hipojardim", "elefenda", "renaufragio", "hienareia", "cavabreu", "cavaluto", "salguelote", "salguelote_willow", "atrilebre", "represano", "explosouro", "estalamar", "toupeiser", "lunaleia", "heleao", "fissenguia", "lumeboi", "ursotao", "tatoca", "escorpredio", "polvielas", "cacotouro", "tubalanca":      # one household: the same night-coloured uniform, brass, stone and dark
			var lamp := Looks.shader("glow.gdshader", {"tint": Color("ffd45e")})
			var stare := Looks.shader("glow.gdshader", {"tint": Color("fff2b0"), "power": 1.0})
			glowing = [lamp]
			var cloth := _c("4b3f78", Color(0.50, 0.44, 0.74), {"rim": 0.45}, 1.7)
			var brass := _c("ffc94a", Color(0.76, 0.54, 0.44), {"gloss": 1.0}, 0.9)
			var stone := _c("d8cbbd", Color(0.56, 0.52, 0.72), {}, 1.3)
			var white := _c("fbf5ea", Color(0.66, 0.64, 0.84), {}, 1.2)
			var red := _c("d8475a", Color(0.60, 0.38, 0.58), {}, 1.1)
			var iron := _c("2c2a3c", Color(0.52, 0.48, 0.70), {"gloss": 0.6, "rim": 0.4}, 1.0)
			var night := _c("0c0814", Color(0.9, 0.9, 1.0), {"rim": 0.0, "receive": 0.0}, 0.0)
			var own_ := {"coat": cloth, "cape": cloth, "collar": cloth, "sleeve": cloth, "skirt": cloth, "cap": cloth, "peak": iron, "trim": brass, "capband": red, "cuff": brass, "button": brass, "brass": brass, "knob": brass, "key": brass, "epaulette": brass, "fringe": brass, "glove": white, "tread": stone, "riser": _c("8a7f98", Color(0.52, 0.48, 0.70), {}, 1.2), "runner": red, "edge": _c("ffc94a", Color(0.76, 0.54, 0.44), {"rim": 0.0}, 0.0),
				"void": night, "eye": stare, "pupil": _c("1a0f22", Color(0.6, 0.5, 0.7), {"rim": 0.0}, 0.0), "iron": iron, "flame": lamp, "finger": _c("cfc6e0", Color(0.50, 0.44, 0.68), {}, 1.0), "number": iron}
			match species:
				"postigo":      # drained of colour, so that the eyes are the brightest thing on it
					var pelt := _c("4a4356", Color(0.50, 0.44, 0.68), {"rim": 0.4}, 1.6)
					var coat := _c("352d58", Color(0.48, 0.42, 0.72), {"rim": 0.4}, 1.7)
					var skin := _c("cfc6e0", Color(0.50, 0.44, 0.68), {}, 1.0)
					var tarnish := _c("a98a4a", Color(0.62, 0.50, 0.56), {"gloss": 0.7}, 0.8)
					var bone := _c("d9cfc4", Color(0.58, 0.52, 0.70), {}, 1.1)
					own_.merge({"fur": pelt, "neck": pelt, "tail": pelt, "ear": pelt, "ruff": _c("6f667c", Color(0.52, 0.46, 0.70), {}, 1.0), "inner": _c("8d6a78", Color(0.58, 0.44, 0.62), {"rim": 0.0}, 0.0), "hollow": night, "pin": stare, "nose": _c("20161e", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.6), "tooth": bone, "hold": skin, "finger": skin, "arm": skin,
						"coat": coat, "collar": coat, "skirt": coat, "sleeve": coat, "cap": coat, "capband": _c("8c2f45", Color(0.54, 0.36, 0.58), {}, 1.0), "trim": tarnish, "cuff": tarnish, "button": tarnish, "brass": tarnish, "knob": tarnish, "epaulette": tarnish, "fringe": tarnish, "paw": _c("2c2438", Color(0.52, 0.44, 0.66), {}, 1.0), "limb": iron, "jamb": bone, "leaf": _c("2f5f78", Color(0.44, 0.46, 0.74), {}, 1.2), "panel": _c("234a60", Color(0.44, 0.44, 0.72), {"rim": 0.0}, 0.0), "scratch": bone, "runner": _c("8c2f45", Color(0.54, 0.36, 0.58), {}, 0.9)}, true)
				"mordogosta":
					var shell_ := _c("e2503a", Color(0.62, 0.38, 0.54), {"gloss": 0.8, "rim": 0.4}, 1.8)
					var light_ := _c("ffb27a", Color(0.74, 0.50, 0.56), {"gloss": 0.5, "rim": 0.0}, 0.0)
					var small := _c("ff6a48", Color(0.70, 0.42, 0.56), {"gloss": 0.7}, 0.8)
					var silver := _c("d6dbe6", steel, {"gloss": 1.0}, 1.2)
					own_.merge({"head": shell_, "neck": shell_, "stud": brass, "horn": light_, "ant": shell_, "feeler": shell_, "claw": shell_, "tooth": _c("fff0dc", Color(0.74, 0.60, 0.70), {}, 0.8), "nip": _c("8f2436", Color(0.56, 0.36, 0.58), {"gloss": 0.8, "rim": 0.0}, 0.0), "shell": shell_, "lip": light_, "fan": shell_, "fanlip": light_, "leg": shell_, "tache": white, "monocle": brass, "vest": _c("3f9a96", Color(0.44, 0.50, 0.72), {}, 1.2), "shirt": white, "lapel": _c("352c5a", Color(0.48, 0.42, 0.72), {}, 0.9), "bow": brass, "cuff": white, "boot": _c("2c2a3c", Color(0.52, 0.48, 0.70), {"gloss": 0.9}, 1.2),
						"tray": silver, "lid": silver, "lettuce": _c("8fce54", Color(0.50, 0.62, 0.58), {}, 1.0), "lemon": _c("ffe25a", Color(0.76, 0.60, 0.48), {}, 0.9), "bell": brass, "towel": white, "cap": iron, "mini": small, "miniclaw": small, "whip": small, "minieye": _c("ffffff", Color(0.76, 0.74, 0.90), {}, 0.6), "minibow": _c("4b3f78", Color(0.50, 0.44, 0.74), {}, 0.5)}, true)
				"acendelume":
					var skin := _c("4a3a5e", Color(0.50, 0.42, 0.68), {"gloss": 0.5, "rim": 0.45}, 1.7)
					var fire_ := Looks.shader("glow.gdshader", {"tint": Color("ffb03a")})
					glowing = [lamp, fire_]
					own_.merge({"head": skin, "ant": skin, "trunk": skin, "nose": iron, "smile": night, "vest": _c("3f9a96", Color(0.44, 0.50, 0.72), {}, 1.4), "shirt": white, "watch": brass, "scarf": _c("ffb84a", Color(0.74, 0.52, 0.48), {}, 1.3), "stripe": red, "cap": cloth, "peak": cloth, "monocle": brass, "badge": brass, "rivet": brass, "lens": _c("8fdcf8", Color(0.62, 0.74, 0.92), {"gloss": 1.0, "rim": 0.0}, 0.0), "glare": white, "cheek": _c("ff966e", Color(0.74, 0.50, 0.58), {"rim": 0.0}, 0.0), "tail": skin, "glow": fire_, "pinion": _c("ffb84a", Color(0.74, 0.52, 0.48), {}, 1.4), "pinion_b": _c("ffb84a", Color(0.74, 0.52, 0.48), {}, 1.3), "band": red, "band_b": red, "fringe": _c("fff0dc", Color(0.74, 0.60, 0.70), {}, 1.0), "fringe_b": _c("fff0dc", Color(0.74, 0.60, 0.70), {}, 1.0),
						"breech": _c("7a5a4a", Color(0.56, 0.44, 0.60), {}, 1.3), "boot": iron, "cuff": white, "sleeve": white, "wrist": brass, "glove": _c("7a5a4a", Color(0.56, 0.44, 0.60), {}, 1.0), "pole": _c("a8643a", Color(0.60, 0.44, 0.54), {}, 1.2), "fitting": brass, "fire": fire_, "flame_b": lamp}, true)
				"fotocorvo":
					var black := _c("2b2740", Color(0.46, 0.42, 0.72), {"rim": 0.5}, 1.8)
					var plume := _c("3a3560", Color(0.44, 0.42, 0.72), {"rim": 0.5, "gloss": 0.2}, 1.4)
					var wood := _c("7d5140", Color(0.56, 0.42, 0.58), {"gloss": 0.4}, 1.3)
					var tarnish := _c("b8944a", Color(0.62, 0.50, 0.56), {"gloss": 0.9}, 0.8)
					var bone := _c("cfc6e0", Color(0.50, 0.44, 0.68), {}, 0.9)
					var paper := _c("f3ecdf", Color(0.66, 0.62, 0.80), {}, 0.8)
					own_.merge({"drape": black, "border": _c("8c2f45", Color(0.54, 0.36, 0.58), {"rim": 0.0}, 0.0), "box": wood, "bellows": _c("8c2f45", Color(0.54, 0.36, 0.58), {}, 1.0), "board": wood, "brass": tarnish, "tube": tarnish, "well": night, "iris": stare, "beak": _c("cdbb98", Color(0.58, 0.48, 0.64), {"gloss": 0.6, "rim": 0.3}, 1.2), "tongue": _c("b8485e", Color(0.58, 0.38, 0.58), {}, 0.5), "trunk": plume, "tail": plume, "wood": wood, "joint": tarnish, "talon": iron, "arm": plume, "feather": plume, "claw": iron, "stick": iron, "pan": _c("aab0c0", steel, {"gloss": 1.0}, 1.0), "flash": stare, "squeeze": _c("8c2f45", Color(0.54, 0.36, 0.58), {"gloss": 0.7}, 0.9), "hose": iron, "string": bone,
						"card": paper, "picture": _c("2f2a40", Color(0.52, 0.48, 0.70), {"rim": 0.0}, 0.0), "ghost": _c("d8d2e6", Color(0.62, 0.58, 0.80), {"rim": 0.0}, 0.0), "hole": night, "peg": wood, "you_face": _c("ffe0c8", Color(0.76, 0.62, 0.70), {"rim": 0.0}, 0.0), "you_eye": _c("2f9a5a", Color(0.5, 0.6, 0.6), {"rim": 0.0}, 0.0), "you_hair": _c("4b3678", Color(0.50, 0.42, 0.72), {"rim": 0.0}, 0.0), "you_coat": _c("f0b52c", Color(0.74, 0.54, 0.46), {"rim": 0.0}, 0.0)}, true)
				"guaxinistro":
					var pelt := _c("8d8ba8", Color(0.50, 0.46, 0.72), {"rim": 0.4}, 1.7)
					var dark := _c("2f2a40", Color(0.52, 0.46, 0.70), {"rim": 0.0}, 0.0)
					var suit := _c("efe6d6", Color(0.64, 0.58, 0.78), {}, 1.5)
					var wool := _c("3b2a55", Color(0.48, 0.42, 0.72), {"rim": 0.5}, 1.8)
					var leather := _c("8a4c30", Color(0.58, 0.42, 0.54), {"gloss": 0.3}, 0.7)
					var venom := Looks.shader("glow.gdshader", {"tint": Color("9be82e")})
					var bane := Looks.shader("glow.gdshader", {"tint": Color("c45cf0"), "power": 1.0})
					glowing = [venom]
					own_.merge({"fur": pelt, "ear": pelt, "tail": pelt, "inner": _c("f0a6a8", Color(0.74, 0.54, 0.66), {"rim": 0.0}, 0.0), "mask": dark, "ring": dark, "pale": _c("f7f1e8", Color(0.68, 0.64, 0.82), {"rim": 0.0}, 0.0), "nose": iron, "smile": iron, "pick": _c("e8c890", Color(0.68, 0.54, 0.58), {}, 0.4), "tdrop": venom, "tooth": brass, "patch": _c("c8384c", Color(0.58, 0.36, 0.58), {"gloss": 0.5}, 1.1), "patchrim": _c("8c2238", Color(0.56, 0.36, 0.58), {"rim": 0.0}, 0.0), "band": _c("c8384c", Color(0.58, 0.36, 0.58), {"rim": 0.0}, 0.0), "scar": _c("e58a96", Color(0.70, 0.50, 0.62), {"rim": 0.0}, 0.0),
						"suit": suit, "sleeve": suit, "breech": suit, "pins": _c("a89cc0", Color(0.62, 0.56, 0.80), {"rim": 0.0}, 0.0), "lapel": _c("d9cbbb", Color(0.62, 0.56, 0.76), {}, 0.8), "shirt": iron, "wrist": iron, "tie": _c("7fc832", Color(0.44, 0.58, 0.56), {"gloss": 0.5}, 0.7), "shoe": iron, "spat": white, "flower": _c("a05ad8", Color(0.56, 0.42, 0.74), {}, 0.6), "pistil": brass, "ruff": _c("5a4a78", Color(0.50, 0.44, 0.74), {"rim": 0.6}, 1.4), "hat": wool, "brim": wool, "hband": _c("7fc832", Color(0.44, 0.58, 0.56), {"gloss": 0.4}, 0.8), "quill": white,
						"overcoat": wool, "oversleeve": wool, "overcuff": _c("5a4a78", Color(0.50, 0.44, 0.74), {"rim": 0.5}, 1.3), "cpins": _c("7a68a0", Color(0.52, 0.46, 0.74), {"rim": 0.0}, 0.0), "lining": _c("7a2f62", Color(0.54, 0.38, 0.64), {"rim": 0.0}, 0.8), "loop": leather, "juice_a": venom, "juice_b": bane, "juice_c": Looks.shader("glow.gdshader", {"tint": Color("ff9a3c"), "power": 1.0}), "neck": _c("dff2f0", Color(0.62, 0.68, 0.84), {"gloss": 1.0}, 0.5), "cork": _c("c98a55", Color(0.62, 0.46, 0.54), {}, 0.6),
						"paw": _c("3f3850", Color(0.52, 0.46, 0.70), {}, 1.0), "gold": brass, "flask": venom, "flip": _c("dff2f0", Color(0.62, 0.68, 0.84), {"gloss": 1.0}, 0.6), "stopper": _c("c98a55", Color(0.62, 0.46, 0.54), {}, 0.8), "label": _c("fff6e4", Color(0.70, 0.64, 0.82), {"rim": 0.0}, 0.0), "skull": iron, "fizz": _c("d6ff7a", Color(0.60, 0.76, 0.60), {"gloss": 1.0}, 0.5), "glass": Looks.shader("glass.gdshader", {"tint": Color(0.86, 0.97, 1.0, 0.30), "ink": Color("6a7a9a")}), "wine": venom}, true)
				"ratola":
					var pelt := _c("a89ab8", Color(0.54, 0.46, 0.70), {"rim": 0.35}, 1.6)
					var pink := _c("f7a8b0", Color(0.74, 0.54, 0.68), {}, 1.0)
					var felt := _c("4a2f8a", Color(0.48, 0.40, 0.74), {"rim": 0.5}, 1.8)
					var card := _c("fffaf0", Color(0.70, 0.66, 0.84), {}, 0.8)
					var rabbit := _c("fffaf4", Color(0.70, 0.66, 0.86), {}, 1.2)
					var magic := Looks.shader("glow.gdshader", {"tint": Color("ff6fd0")})
					glowing = [lamp, magic]
					own_.merge({"fur": pelt, "ear": pelt, "trunk": cloth, "pale": _c("e6dcea", Color(0.66, 0.60, 0.80), {"rim": 0.0}, 0.0), "inner": pink, "nose": pink, "tooth": white, "whisker": iron, "smile": iron, "coat": _c("2f2a4a", Color(0.50, 0.44, 0.72), {"rim": 0.45}, 1.4), "tails": _c("2f2a4a", Color(0.50, 0.44, 0.72), {"rim": 0.45}, 1.3), "sleeve": _c("2f2a4a", Color(0.50, 0.44, 0.72), {"rim": 0.45}, 1.3), "shirt": white, "lapel": felt, "bow": red, "cuff": white, "breech": cloth, "shin": pink, "foot": pink, "tail": pink, "glove": white, "wand": iron, "wtip": white, "spark": lamp, "trio": lamp,
						"crown": felt, "brim": felt, "lip": brass, "edge": brass, "hband": red, "well": magic, "star": lamp, "buckle": brass, "bunny": rabbit, "bear": rabbit, "bpaw": rabbit, "bin": pink, "beye": iron, "bnose": pink, "msleeve": felt, "mcuff": brass, "mitt": white, "card": card, "card_t": card, "pip": red, "pip_t": iron}, true)
				"sapatuba":
					var skin := _c("68a84e", Color(0.46, 0.50, 0.68), {"gloss": 0.5, "rim": 0.4}, 1.7)
					var pale := _c("f3e6a8", Color(0.70, 0.58, 0.64), {"rim": 0.0}, 0.0)
					var vine := _c("4f8f4a", Color(0.44, 0.48, 0.68), {"rim": 0.35}, 1.5)
					var petal := _c("ff7a5c", Color(0.76, 0.46, 0.62), {"rim": 0.35}, 1.7)
					var crimson := _c("b8344e", Color(0.56, 0.36, 0.62), {"rim": 0.4}, 1.6)
					own_.merge({"skin": skin, "wart": _c("4f8f4a", Color(0.44, 0.48, 0.68), {}, 0.7), "pale": pale, "lips": iron, "nostril": iron, "blush": _c("f59a6a", Color(0.74, 0.50, 0.58), {"rim": 0.0}, 0.0), "sac": _c("f3e6a8", Color(0.70, 0.58, 0.64), {"gloss": 0.7}, 1.4), "sacline": _c("d8b878", Color(0.66, 0.54, 0.60), {"rim": 0.0}, 0.0), "coat": crimson, "sleeve": crimson, "facing": cloth, "hem": brass, "braid": brass, "breech": white, "piping": crimson, "foot": skin, "hand": skin, "cuff": brass, "epaulette": brass, "fringe": brass,
						"stem": vine, "joint": brass, "leaf": _c("7cc455", Color(0.46, 0.56, 0.62), {}, 1.1), "calyx": vine, "petal": petal, "throat": _c("ffa25e", Color(0.78, 0.50, 0.58), {"rim": 0.0}, 1.2), "ray": _c("d93a6a", Color(0.64, 0.36, 0.62), {"rim": 0.0}, 0.0), "pistil": _c("ffe9a8", Color(0.76, 0.62, 0.56), {}, 0.8), "pollen": lamp, "shako": crimson, "band": brass, "badge": brass, "baton": white, "knob": brass, "note_0": lamp, "note_1": lamp, "note_2": lamp}, true)
				"louvanoiva":
					var white_ := _c("fffaf4", Color(0.70, 0.66, 0.86), {"rim": 0.35}, 1.6)
					var ivory := _c("e9ecd2", Color(0.60, 0.60, 0.74), {"gloss": 0.5}, 1.4)
					var thorn := _c("8f3a5e", Color(0.56, 0.38, 0.62), {"gloss": 0.6}, 0.8)
					var plum := _c("3c2440", Color(0.52, 0.42, 0.66), {"gloss": 0.8, "rim": 0.45}, 1.1)
					var pink_ := _c("f6c9d2", Color(0.74, 0.58, 0.74), {"rim": 0.0}, 0.0)
					own_.merge({"skirt": white_, "under": _c("f2dfe6", Color(0.66, 0.56, 0.76), {}, 1.0), "vein": pink_, "gum": _c("a82a4a", Color(0.58, 0.34, 0.56), {"gloss": 0.9}, 0.8), "tooth": _c("f4ead2", Color(0.64, 0.56, 0.70), {}, 0.7), "peep": stare, "slit": night, "shin": plum, "shin_b": plum, "bodice": white_, "lace": _c("d9c8dc", Color(0.66, 0.58, 0.80), {"rim": 0.0}, 0.0), "sash": _c("a82a4a", Color(0.58, 0.34, 0.56), {}, 0.9), "neck": ivory, "collar": white_, "mask": ivory, "hole": _c("120a18", Color(0.6, 0.5, 0.8), {"gloss": 1.0, "rim": 0.0}, 0.0), "dot": stare, "smile": _c("a81e3c", Color(0.58, 0.34, 0.56), {"rim": 0.0}, 0.0), "stitch": iron, "tear": iron, "ant": plum,
						"bonnet": white_, "bonnet_in": white_, "bonnet_v": pink_, "stamen": brass, "veil": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.98, 1.0, 0.34), "ink": Color("b8a8cc")}), "coxa": ivory, "femur": ivory, "joint": plum, "blade": ivory, "thorn": thorn, "thorn_b": thorn, "gold": brass, "gem": _c("9fe8ff", Color(0.60, 0.74, 0.90), {"gloss": 1.0}, 0.0), "lowarm": white_, "glove": white_, "stem": _c("4f8f4a", Color(0.44, 0.48, 0.68), {}, 0.7), "leaf": _c("4f8f4a", Color(0.44, 0.48, 0.68), {}, 0.7), "rose": _c("c22744", Color(0.58, 0.32, 0.56), {}, 0.9), "ribbon": _c("a82a4a", Color(0.58, 0.34, 0.56), {}, 0.6), "abdomen": _c("f6d8dc", Color(0.68, 0.56, 0.76), {}, 1.4), "train": white_}, true)
				"coruronda":
					var feather := _c("b98a5c", Color(0.62, 0.46, 0.58), {"rim": 0.35}, 1.6)
					var plate_ := _c("7f879c", steel, {"gloss": 1.0, "rim": 0.5}, 1.6)
					var dark := _c("4b4f63", steel, {"gloss": 0.9, "rim": 0.5}, 1.5)
					var bright := _c("c3cad8", steel, {"gloss": 1.0}, 0.9)
					var copper := _c("c9784a", Color(0.64, 0.44, 0.52), {"gloss": 1.0}, 0.9)
					var wool := _c("9c3440", Color(0.56, 0.38, 0.60), {}, 1.6)
					var leather := _c("7a4a34", Color(0.56, 0.42, 0.56), {"gloss": 0.3}, 1.0)
					var felt := _c("6b4a3a", Color(0.54, 0.42, 0.58), {"rim": 0.35}, 1.6)
					var parch := _c("fbe7bd", Color(0.74, 0.60, 0.62), {"rim": 0.0}, 0.0)
					var smoke := _c("e4e0ea", Color(0.70, 0.66, 0.84), {}, 0.8)
					own_.merge({"down": feather, "shell": plate_, "disc_a": parch, "disc_b": dark, "disc_c": _c("d9a56a", Color(0.70, 0.52, 0.56), {"rim": 0.0}, 0.0), "disc_d": copper, "ball_a": white, "ball_b": iron, "iris": _c("ffae2a", Color(0.78, 0.52, 0.42), {"rim": 0.0}, 0.0), "pupil": iron, "shine": Looks.shader("glow.gdshader", {"tint": Color("ffffff"), "power": 1.0}), "scan": bright, "lens": _c("c8452e", Color(0.62, 0.38, 0.50), {"gloss": 1.0, "rim": 0.0}, 0.0), "screw": bright, "rim_a": brass, "rim_b": copper, "lid_a": feather, "lid_b": plate_, "beak_a": brass, "beak_b": dark, "tuft_a": feather, "tuft_b": dark,
						"edge_b": bright, "edge_c": bright, "edge_e": bright, "edge_f": copper, "groove": iron, "rivet": bright, "rivet_c": bright, "rivet_h": bright, "bolt": bright, "coat_a": wool, "coat_b": plate_, "belt_a": leather, "belt_b": copper, "buckle": brass, "button": brass, "patch": _c("4f7a5a", Color(0.46, 0.48, 0.66), {"rim": 0.0}, 0.0), "sew": parch, "seam": copper, "ruff": _c("f4e6cf", Color(0.68, 0.60, 0.76), {}, 1.2), "high": dark, "clock_a": parch, "clock_b": iron, "crim_a": brass, "crim_b": bright, "mark": iron, "cog": brass, "axle": bright, "cloak_a": wool, "cloak_b": dark, "hat_a": felt, "hat_b": dark, "hband_a": _c("d9a03a", Color(0.70, 0.52, 0.48), {}, 0.8), "hband_b": copper, "plume": white, "mast": dark, "beacon": copper, "puff_0": smoke, "puff_1": smoke,
						"thigh_a": feather, "thigh_b": plate_, "wrap": parch, "claw": brass, "boot": dark, "arm_a": feather, "arm_b": plate_, "quill": feather, "plate": copper, "paw_a": leather, "paw_b": dark, "pole": _c("a8643a", Color(0.60, 0.44, 0.54), {}, 1.2), "axe": _c("c4cad8", steel, {"gloss": 1.0}, 1.2), "tip": brass, "cage": iron, "flame": lamp, "grip": leather, "wrench": bright, "wrench_b": dark}, true)
				"camaleobo":
					var skin := _c("3fb58a", Color(0.42, 0.52, 0.72), {"gloss": 0.5, "rim": 0.4}, 1.7)
					var plum := _c("5b3a9a", Color(0.48, 0.40, 0.74), {"rim": 0.4}, 1.5)
					var rose := _c("e8407a", Color(0.64, 0.38, 0.64), {"rim": 0.3}, 1.5)
					var sun_ := _c("ffc23a", Color(0.76, 0.54, 0.46), {"rim": 0.3}, 1.5)
					var gold_ := _c("ffd35a", Color(0.76, 0.54, 0.44), {"gloss": 1.0}, 0.8)
					var ruby := _c("ff3f5e", Color(0.64, 0.36, 0.60), {"gloss": 1.0}, 0.0)
					var fire_ := Looks.shader("glow.gdshader", {"tint": Color("ff9a2e")})
					glowing = [fire_]
					own_.merge({"skin": skin, "ridge": _c("ff9a4a", Color(0.74, 0.50, 0.56), {}, 0.7), "grin": iron, "jaw": _c("c8f0b0", Color(0.58, 0.66, 0.72), {"rim": 0.0}, 0.0), "nostril": iron, "swirl": _c("ff9a4a", Color(0.74, 0.50, 0.56), {"rim": 0.0}, 0.0), "turret": _c("6fd0a0", Color(0.46, 0.56, 0.72), {"gloss": 0.4}, 1.3), "eye": white, "iris": _c("ffb52e", Color(0.80, 0.56, 0.44), {"rim": 0.0}, 0.0), "pupil": iron, "shine": Looks.shader("glow.gdshader", {"tint": Color("ffffff"), "power": 1.0}), "horn_a": rose, "horn_b": plum, "horn_c": sun_, "stripe_a": _c("fff1dc", Color(0.72, 0.62, 0.78), {"rim": 0.0}, 0.0), "stripe_b": _c("ffc23a", Color(0.76, 0.54, 0.46), {"rim": 0.0}, 0.0), "band": gold_, "bell_a": gold_, "bell_b": gold_, "bell_c": gold_,
						"coat": plum, "diamond": _c("ffc23a", Color(0.76, 0.54, 0.46), {"rim": 0.0}, 0.0), "belt": gold_, "skirt_a": rose, "skirt_b": sun_, "frill_a": rose, "frill_b": _c("fff1dc", Color(0.72, 0.62, 0.78), {}, 1.1), "jingle": gold_, "thigh_a": rose, "thigh_b": sun_, "hoop": _c("5b3a9a", Color(0.48, 0.40, 0.74), {"rim": 0.0}, 0.0), "shoe_a": sun_, "shoe_b": rose, "ankle": gold_, "toebell": gold_, "tail": skin, "tone_0": _c("ff9a4a", Color(0.74, 0.50, 0.56), {"rim": 0.0}, 0.0), "tone_1": _c("e8407a", Color(0.64, 0.38, 0.64), {"rim": 0.0}, 0.0), "tone_2": _c("8a5ad8", Color(0.52, 0.42, 0.74), {"rim": 0.0}, 0.0), "sleeve_a": rose, "sleeve_b": sun_, "cuff": gold_, "hand": skin, "tongue": _c("ff6f86", Color(0.72, 0.44, 0.62), {"gloss": 0.8}, 1.0)}, true)
					for i in 3: own_.merge({"crown_%d" % i: gold_, "orb_%d" % i: gold_, "gem_%d" % i: ruby, "fire_%d" % i: fire_}, true)
				"morsorvete":
					var hide := _c("967074", Color(0.56, 0.44, 0.64), {"gloss": 0.4, "rim": 0.4}, 1.7)
					var frost := _c("a86ae8", Color(0.56, 0.44, 0.80), {"gloss": 1.0, "rim": 0.6}, 1.4)
					var pale := _c("cda6f7", Color(0.62, 0.50, 0.82), {"gloss": 1.0, "rim": 0.6}, 1.4)
					var cream := _c("fff6e6", Color(0.72, 0.64, 0.80), {}, 1.4)
					var red_ := _c("e0485e", Color(0.62, 0.38, 0.60), {"rim": 0.0}, 0.0)
					var teal := _c("3f9fb0", Color(0.44, 0.50, 0.72), {"rim": 0.0}, 0.0)
					var fish := _c("ff9a5a", Color(0.76, 0.52, 0.58), {"gloss": 0.6}, 0.6)
					own_.merge({"hide": hide, "neck": hide, "pad": _c("d9b3a6", Color(0.68, 0.52, 0.66), {}, 1.2), "dots": iron, "nose": iron, "bristle": cream, "brow": cream, "tusk": frost, "hat": cream, "hatband": red_, "shirt": cream, "stripe": teal, "apron": _c("fffaf2", Color(0.68, 0.64, 0.84), {}, 1.4), "trim": red_, "strap": _c("fffaf2", Color(0.68, 0.64, 0.84), {}, 0.9), "tie": _c("e0485e", Color(0.62, 0.38, 0.60), {}, 1.0), "pocket": _c("ffe3ea", Color(0.70, 0.58, 0.76), {}, 0.9), "sign_a": _c("d99a55", Color(0.66, 0.48, 0.54), {"rim": 0.0}, 0.0), "sign_b": frost, "band": _c("7a4a34", Color(0.56, 0.42, 0.56), {"gloss": 0.3}, 0.9),
						"lolly": Looks.shader("glass.gdshader", {"tint": Color(0.72, 0.62, 1.0, 0.50), "ink": Color("7a5ac0")}), "fish": fish, "fisheye": white, "stick": _c("e8c890", Color(0.68, 0.54, 0.58), {}, 0.7), "ice_a": frost, "ice_b": pale, "sleeve": cream, "garter": red_, "flipper": hide, "leg": _c("2f5f78", Color(0.44, 0.46, 0.74), {}, 1.5), "foot": hide, "cuff": cream, "cone": _c("e0a054", Color(0.68, 0.48, 0.52), {}, 1.3), "waffle": _c("b8743a", Color(0.62, 0.44, 0.52), {"rim": 0.0}, 0.0), "scoop_a": _c("c9a2f5", Color(0.62, 0.50, 0.82), {}, 1.3), "scoop_b": _c("a6ecd6", Color(0.54, 0.66, 0.80), {}, 1.3), "scoop_c": _c("ffb3c8", Color(0.76, 0.54, 0.72), {}, 1.3), "shard": frost, "fish_b": fish, "fisheye_b": white, "spoon": _c("d6dbe6", steel, {"gloss": 1.0}, 1.0), "scoop_d": _c("c9a2f5", Color(0.62, 0.50, 0.82), {}, 1.1)}, true)
				"abeluz":
					var pink := _c("ffa9d0", Color(0.80, 0.56, 0.80), {"rim": 0.45}, 1.5)
					var hair := _c("ff7dbb", Color(0.76, 0.48, 0.78), {"rim": 0.5, "gloss": 0.4}, 1.6)
					var snow := _c("fffafc", Color(0.76, 0.68, 0.90), {"rim": 0.3}, 1.3)
					var rose := _c("e2307f", Color(0.66, 0.38, 0.66), {"gloss": 0.5}, 1.1)
					var gold := _c("ffd25e", Color(0.76, 0.54, 0.50), {"gloss": 1.0}, 0.9)
					var ruby := _c("ff3f87", Color(0.72, 0.40, 0.66), {"gloss": 1.0, "rim": 0.6}, 0.8)
					var blue := _c("8fd6ff", Color(0.58, 0.62, 0.92), {}, 1.2)
					own_.merge({"fuzz": pink, "mask": _c("fff0ea", Color(0.82, 0.66, 0.78), {"rim": 0.0}, 0.0), "blush": _c("ff6f9f", Color(0.80, 0.50, 0.68), {"rim": 0.0}, 0.0), "smile": rose, "hair": hair, "lock": hair, "curl": hair, "curltip": _c("ffe08a", Color(0.80, 0.58, 0.66), {"rim": 0.4}, 0.0), "ribbon": blue, "antenna": rose, "antheart": ruby, "tiara": gold, "gem": blue, "bodice": snow, "stripe": gold, "neck": pink, "collar": blue, "collarline": _c("ffffff", Color(0.76, 0.68, 0.90), {"rim": 0.0}, 0.0), "bow": rose, "brooch": gold, "broochheart": ruby, "skirt_a": hair, "skirt_b": _c("ffe08a", Color(0.80, 0.60, 0.66), {}, 1.2), "skirt_c": snow, "sash": gold,
						"abdomen": _c("ffd25e", Color(0.76, 0.54, 0.56), {"rim": 0.4}, 1.4), "abstripe": hair, "sting": ruby, "wing": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.80, 0.95, 0.42), "ink": Color("e2307f"), "shine": 0.6}), "wingrim": gold, "comb": _c("ff8fc4", Color(0.80, 0.52, 0.80), {"rim": 0.0}, 0.0), "arm": pink, "puff": snow, "glove": snow, "gloverim": rose, "leg": pink, "boot": snow, "boottrim": gold, "bootwing": blue, "rod": hair, "rodgold": gold, "rodheart": ruby, "rodwing": snow, "star_0": gold, "star_1": gold, "star_4": gold, "heart_2": ruby, "heart_3": ruby}, true)
				"morcelata":
					var enamel := _c("6a4f9a", Color(0.50, 0.40, 0.76), {"gloss": 0.9, "rim": 0.5}, 1.7)
					var deep := _c("46356e", Color(0.46, 0.38, 0.74), {"gloss": 0.9, "rim": 0.45}, 1.6)
					var chrome := _c("b4bccb", steel, {"gloss": 1.0}, 1.1)
					var raw := _c("8b90a4", steel, {"gloss": 1.0, "rim": 0.0}, 0.0)
					var copper := _c("d07f4c", Color(0.64, 0.44, 0.52), {"gloss": 1.0}, 1.0)
					var dark := _c("33303f", steel, {"gloss": 0.7}, 0.9)
					var beam := Looks.shader("glow.gdshader", {"tint": Color("ffb52e"), "power": 1.1})
					glowing = [beam]
					own_.merge({"hull": enamel, "wear": raw, "belly": _c("ead9b8", Color(0.70, 0.58, 0.66), {"gloss": 0.7, "rim": 0.0}, 0.0), "joint": iron, "rivet": chrome, "fanring": copper, "well": iron, "blade": chrome, "grid": dark, "neck": dark, "skull": enamel, "wear_b": raw, "joint_b": iron, "rivet_b": chrome, "lens": chrome, "cup": iron, "lamp": beam, "core": _c("c9501a", Color(0.70, 0.40, 0.42), {"rim": 0.0}, 0.0), "shutter": deep, "lash": iron, "snout": copper, "mouth": iron, "tooth": chrome, "fang": chrome, "ear": enamel, "earrim": chrome, "earwave": copper, "earfeed": copper, "mast": chrome, "bulb": _c("e0403c", Color(0.64, 0.36, 0.50), {"gloss": 1.0}, 0.8),
						"plate_0": enamel, "plate_1": deep, "plate_2": enamel, "welt_0": raw, "welt_2": raw, "slot_0": iron, "slot_2": iron, "nail_0": chrome, "nail_2": chrome, "spar": chrome, "hinge": copper, "bolt": dark, "piston": dark, "ram": chrome, "thumb": chrome, "leg": dark, "spring": chrome, "foot": copper, "claw": chrome, "nozzle": copper, "jet": _c("ffb040", Color(0.88, 0.60, 0.46), {"rim": 0.0}, 0.0), "key": brass}, true)
				"abutrono":
					var ebony := _c("40303f", Color(0.50, 0.42, 0.66), {"gloss": 0.6, "rim": 0.45}, 1.8)
					var gold := _c("d9a03a", Color(0.64, 0.46, 0.48), {"gloss": 1.0}, 1.3)
					var red_ := _c("8e1f34", Color(0.54, 0.34, 0.58), {"rim": 0.45}, 1.6)
					var flesh := _c("d99a96", Color(0.66, 0.46, 0.62), {"gloss": 0.3}, 1.5)
					var fold := _c("b26a72", Color(0.58, 0.40, 0.60), {}, 0.8)
					var claw := _c("2c2430", Color(0.50, 0.44, 0.70), {"gloss": 1.0}, 0.9)
					var fur_ := _c("f4ecdf", Color(0.66, 0.60, 0.78), {}, 1.5)
					var hot_ := Looks.shader("glow.gdshader", {"tint": Color("ff7a2a"), "power": 1.5})
					glowing = [hot_]
					own_.merge({"wood": ebony, "frame": gold, "velvet": red_, "tuft": gold, "spire": gold, "cushion": red_, "rest": ebony, "scroll": gold, "shin_f": _c("b88a4a", Color(0.60, 0.44, 0.54), {}, 1.7), "nail_f": claw, "scale_f": _c("7a5636", Color(0.54, 0.42, 0.56), {"rim": 0.0}, 0.0), "shin_b": _c("b88a4a", Color(0.60, 0.44, 0.54), {}, 1.7), "nail_b": claw, "robe": red_, "robetrim": fur_, "trimspot": iron, "hollow": _c("2a1a26", Color(0.50, 0.36, 0.56), {"rim": 0.0}, 0.0), "coal": hot_, "bone": _c("f0dfc0", Color(0.68, 0.56, 0.64), {}, 0.9), "ermine": fur_, "ermspot": iron, "neck": flesh, "wrinkle": fold, "down": _c("8a7a86", Color(0.54, 0.48, 0.70), {}, 0.7),
						"bald": flesh, "ball": _c("fff3c4", Color(0.76, 0.66, 0.66), {"rim": 0.0, "gloss": 0.6}, 0.8), "pupil": iron, "lid": fold, "bag": _c("7a3f5a", Color(0.54, 0.38, 0.62), {"rim": 0.0}, 0.0), "beak": _c("e0b060", Color(0.66, 0.48, 0.54), {"gloss": 0.7}, 1.3), "jaw": _c("b8863e", Color(0.60, 0.44, 0.52), {}, 1.0), "wattle": _c("b0304a", Color(0.58, 0.36, 0.58), {"gloss": 0.5}, 1.1), "crown": gold, "crownring": _c("ffd977", Color(0.70, 0.52, 0.46), {"gloss": 1.0}, 0.9), "jewel": _c("c81f3c", Color(0.60, 0.34, 0.54), {"gloss": 1.0}, 0.6), "crownfelt": red_, "sleeve": red_, "furcuff": fur_, "wrist": flesh, "talon": flesh, "talonnail": claw, "staff": ebony, "staffgold": gold, "ember": hot_}, true)
				"naufraguim":      # the captain went down with his ship, and the coat came back
					var pall := _c("a9d6d6", Color(0.56, 0.62, 0.84), {"rim": 0.8}, 1.4)
					var ooze := _c("5a6136", Color(0.46, 0.48, 0.56), {"gloss": 1.0, "rim": 0.4}, 1.2)
					var wool := _c("28455a", Color(0.42, 0.44, 0.70), {"rim": 0.6}, 1.8)
					var pale := _c("e2f3ea", Color(0.64, 0.70, 0.86), {"rim": 0.0}, 0.0)
					var rag := _c("8a3f4e", Color(0.52, 0.40, 0.62), {}, 1.2)
					var tarnish := _c("b3a45a", Color(0.56, 0.52, 0.58), {"gloss": 0.8}, 0.9)
					var beak_ := _c("c9a878", Color(0.60, 0.54, 0.66), {}, 1.1)
					var soul := Looks.shader("glass.gdshader", {"tint": Color(0.74, 1.0, 0.94, 0.62), "ink": Color("5fb8b0"), "shine": 0.3})
					var ghostly := Looks.shader("glow.gdshader", {"tint": Color("c8fff0"), "power": 1.1})
					glowing = [ghostly]
					own_.merge({"feather": pall, "belly": pale, "cheek": pale, "blush": _c("8fb4c8", Color(0.56, 0.60, 0.82), {"rim": 0.0}, 0.0), "beak": beak_, "jaw": beak_, "socket": _c("16222c", Color(0.40, 0.44, 0.60), {"rim": 0.0}, 0.0), "glint": ghostly, "tear": ooze, "shirt": _c("4d8088", Color(0.44, 0.52, 0.68), {"rim": 0.0}, 0.0), "sash": rag, "sashtail": rag, "buckle": tarnish, "baldric": _c("4a3a3c", Color(0.48, 0.44, 0.62), {}, 0.9), "coat": wool, "lining": _c("6a3a58", Color(0.50, 0.38, 0.64), {"rim": 0.0}, 0.0), "edge": tarnish, "button": tarnish, "collar": wool, "collargold": tarnish,
						"ghosttail": soul, "hat": wool, "hattrim": tarnish, "cockade": rag, "fishbone": pale, "plume": soul, "muck": ooze, "drip": ooze, "barnacle": _c("d8d0bc", Color(0.62, 0.58, 0.72), {}, 0.7), "flipper": pall, "sleeve": wool, "cuff": _c("3b6274", Color(0.44, 0.48, 0.70), {"rim": 0.5}, 1.3), "cuffgold": tarnish, "hook": _c("8b98a4", steel, {"gloss": 1.0}, 1.0), "hilt": tarnish, "sabre": Looks.shader("glass.gdshader", {"tint": Color(0.80, 1.0, 0.95, 0.85), "ink": Color("4fa8a4"), "shine": 0.6}), "lantern": iron, "flame": ghostly, "wisp_0": soul, "wisp_1": soul, "wisp_2": soul}, true)
				"cabadalo":
					var bronze := _c("6f8f7e", Color(0.46, 0.52, 0.66), {"gloss": 0.8, "rim": 0.45}, 1.9)
					var worn := _c("c08a4a", Color(0.62, 0.46, 0.52), {"gloss": 1.0}, 1.0)
					var pelt := _c("3a3440", Color(0.50, 0.44, 0.68), {"rim": 0.5}, 1.6)
					var flesh := _c("b9a6a4", Color(0.58, 0.48, 0.66), {}, 1.3)
					var linen := _c("e6dfd4", Color(0.62, 0.58, 0.78), {"rim": 0.35}, 1.6)
					var horn_ := _c("8a7a66", Color(0.54, 0.46, 0.60), {}, 1.5)
					var tooth := _c("efe2bd", Color(0.68, 0.56, 0.60), {"gloss": 0.7}, 0.9)
					own_.merge({"bell": bronze, "band": worn, "letter": _c("3f5a56", Color(0.42, 0.46, 0.64), {"rim": 0.0}, 0.0), "yoke": worn, "hollow": _c("17121c", Color(0.46, 0.40, 0.60), {"rim": 0.0}, 0.0), "eyeball": _c("f2e6a0", Color(0.72, 0.62, 0.56), {"gloss": 0.8, "rim": 0.0}, 0.0), "bar": iron, "vein": _c("c2504a", Color(0.64, 0.40, 0.52), {"rim": 0.0}, 0.0), "muzzle": pelt, "gum": _c("a83a4c", Color(0.58, 0.36, 0.56), {"gloss": 0.8, "rim": 0.0}, 0.0), "teeth": tooth, "jaw": pelt, "teeth_b": tooth, "nostril": iron, "beard": linen, "tongue": _c("c2506a", Color(0.62, 0.38, 0.58), {"gloss": 0.8}, 1.0), "clapper": worn, "horn": horn_, "ridge": _c("5e5248", Color(0.50, 0.44, 0.60), {}, 0.7), "robe": _c("4a2f5a", Color(0.48, 0.38, 0.68), {"rim": 0.45}, 1.8), "surplice": linen, "lace": worn, "ruff": linen, "stain": _c("7a5a4a", Color(0.54, 0.44, 0.58), {"rim": 0.0}, 0.0),
						"leg": pelt, "hoof": iron, "fetlock": linen, "sleeve": linen, "arm": flesh, "finger": flesh, "cord": _c("a8323e", Color(0.58, 0.36, 0.54), {}, 1.0), "tassel": worn, "ice_a": _c("a86ae8", Color(0.56, 0.44, 0.80), {"gloss": 1.0, "rim": 0.6}, 1.4), "ice_b": _c("cda6f7", Color(0.62, 0.50, 0.82), {"gloss": 1.0, "rim": 0.6}, 1.4)}, true)
				"jacorte":      # lay across the street when the sky tore: each slice woke up in another age
					var hide_ := _c("6f8a4c", Color(0.46, 0.46, 0.66), {"rim": 0.4}, 1.7)
					var under := _c("ead9a6", Color(0.66, 0.54, 0.62), {"rim": 0.0}, 0.0)
					var ridge := _c("46603c", Color(0.44, 0.42, 0.64), {"rim": 0.3}, 0.8)
					var plate_ := _c("8d95ab", steel, {"gloss": 1.0, "rim": 0.5}, 1.7)
					var dark := _c("4b4f63", steel, {"gloss": 0.9, "rim": 0.5}, 0.8)
					var fang := _c("f6ecd2", Color(0.68, 0.58, 0.70), {"gloss": 0.5}, 0.8)
					var gum_ := _c("a83a4c", Color(0.58, 0.36, 0.56), {"gloss": 0.8, "rim": 0.0}, 0.0)
					var torn := Looks.shader("glow.gdshader", {"tint": Color("a06bff"), "power": 1.0})
					for i in 6:
						own_["slab_%d" % i] = plate_ if i in [2, 4] else hide_
						own_["scute_%d" % i] = dark if i in [2, 4] else ridge
						own_["belly_%d" % i] = under
						own_["blot_%d" % i] = _c("55703f", Color(0.44, 0.42, 0.64), {"rim": 0.3}, 0.0)
						own_["rivet_%d" % i] = _c("d6dbe6", steel, {"gloss": 1.0}, 0.6)
						own_["joint_%d" % i] = dark
						own_["chip_%d" % i] = plate_ if i % 2 else ridge
					for i in 10:
						own_["void_%d" % i] = night
						own_["rim_%d" % i] = torn
						own_["star_%d" % i] = stare
					own_.merge({"jaw": hide_, "gum": gum_, "gum_b": gum_, "tooth": fang, "tooth_b": fang, "brow": hide_, "ball": _c("ffc23c", Color(0.76, 0.54, 0.46), {"gloss": 1.0, "rim": 0.0}, 0.8), "slit": iron, "nostril": ridge, "leg_a": hide_, "leg_b": hide_, "stump_a": hide_, "stump_b": hide_, "vold_a": night, "vold_b": night, "volds_a": night, "volds_b": night, "rimd_a": torn, "rimd_b": torn, "rimds_a": torn, "rimds_b": torn, "nail_a": fang, "nail_b": fang}, true)
				"leossada":      # the lion is dead; what walks is the flowers
					var bone := _c("efe3c6", Color(0.60, 0.52, 0.66), {"rim": 0.35}, 1.4)
					var old := _c("c9b48c", Color(0.58, 0.48, 0.60), {}, 1.0)
					var vine := _c("4f8f4a", Color(0.44, 0.48, 0.68), {"rim": 0.35}, 0.9)
					var leaf_ := _c("7cc455", Color(0.46, 0.56, 0.62), {}, 0.8)
					var fang := _c("fff6e0", Color(0.68, 0.60, 0.74), {"gloss": 0.6}, 0.8)
					var pollen := _c("ffc94a", Color(0.78, 0.56, 0.46), {}, 0.7)
					own_.merge({"skull": bone, "crest": bone, "socket": night, "ember": lamp, "crack": _c("6e5a58", Color(0.50, 0.42, 0.60), {"rim": 0.0}, 0.0), "tooth": fang, "tooth_b": fang, "jaw": bone, "petal_a": _c("d9365e", Color(0.60, 0.36, 0.62), {"rim": 0.35}, 1.1), "petal_b": _c("ff6f5e", Color(0.74, 0.44, 0.60), {"rim": 0.35}, 1.0), "petal_c": _c("ffb45c", Color(0.78, 0.52, 0.54), {"rim": 0.35}, 0.9),
						"vertebra": bone, "cord": old, "rib": bone, "sternum": bone, "heart": _c("c22a4a", Color(0.58, 0.34, 0.58), {"gloss": 1.0, "rim": 0.5}, 1.3), "heartvein": _c("ff8a9a", Color(0.76, 0.46, 0.62), {"rim": 0.0}, 0.0), "root": vine, "leg_a": bone, "leg_b": bone, "vine_a": vine, "vine_b": vine, "vine_c": vine, "paw_a": bone, "paw_b": bone, "nail_a": iron, "nail_b": iron, "tail": vine, "bud": _c("d9365e", Color(0.60, 0.36, 0.62), {"rim": 0.35}, 1.2), "sepal": leaf_, "leaf": leaf_, "leaf_b": leaf_, "bloom": _c("fff0f2", Color(0.74, 0.62, 0.80), {}, 0.9), "pollen": pollen, "eyebloom": _c("ff8fc0", Color(0.76, 0.48, 0.70), {}, 0.9), "eyepollen": pollen}, true)
				"medulustre":      # one night the chandelier let go of the ceiling
					var gilt := _c("e0a83e", Color(0.66, 0.48, 0.48), {"gloss": 1.0, "rim": 0.4}, 1.2)
					var wax := _c("fff1d6", Color(0.74, 0.60, 0.70), {"gloss": 0.4}, 1.1)
					var flesh := _c("e58aa8", Color(0.68, 0.44, 0.66), {"gloss": 0.6, "rim": 0.45}, 1.0)
					var cut := Looks.shader("glass.gdshader", {"tint": Color(0.72, 0.93, 1.0, 0.62), "ink": Color("5f8fc0")})
					var plaster := _c("e9e2ee", Color(0.60, 0.56, 0.76), {}, 1.5)
					var hot := Looks.shader("glow.gdshader", {"tint": Color("ff8a4a"), "power": 1.0})
					glowing = [lamp]
					own_.merge({"dome": Looks.shader("glass.gdshader", {"tint": Color(0.72, 0.40, 0.86, 0.38), "ink": Color("5a2f80")}), "rib": gilt, "hem": flesh, "band": gilt, "finial": gilt, "plaster": plaster, "rose": plaster, "lath": _c("8a5c3e", Color(0.56, 0.44, 0.56), {}, 0.8), "arm": gilt, "candle": wax, "wick": iron, "flame": lamp, "eyeball": _c("fbf5ea", Color(0.72, 0.62, 0.78), {"gloss": 1.0, "rim": 0.0}, 0.9), "iris": _c("8a2fc0", Color(0.52, 0.38, 0.70), {"rim": 0.0}, 0.0), "pupil": night, "lid": gilt,
						"loop": hot, "throat": flesh, "fang": wax, "curtain": flesh, "tentacle": wax, "bead": gilt, "gem": cut, "gem_b": cut}, true)
				"trilobo":      # the living wolf in the middle, two moments of its howl beside it
					var pelt := _c("343a54", Color(0.48, 0.46, 0.72), {"rim": 0.5}, 1.7)
					var mane := _c("8f94b4", Color(0.58, 0.58, 0.82), {"rim": 0.35}, 1.0)
					var fang := _c("fbf5ea", Color(0.66, 0.62, 0.82), {"gloss": 0.5}, 0.6)
					var ice := _c("a274f0", Color(0.56, 0.44, 0.78), {"gloss": 1.0, "rim": 0.7}, 1.2)
					own_.merge({"pelt": pelt, "mask": _c("5d6384", Color(0.60, 0.58, 0.82), {"rim": 0.0}, 0.0), "jaw": pelt, "tooth": fang, "tooth_b": fang, "tongue": red, "ball": Looks.shader("glow.gdshader", {"tint": Color("ff2a36"), "power": 1.25}), "pupil": night, "lid": pelt, "nose": iron, "inner": _c("c9a0c0", Color(0.62, 0.48, 0.70), {"rim": 0.0}, 0.0), "fur": pelt, "fur_h": mane, "fur_t": pelt, "leg_a": pelt, "leg_b": pelt, "nail_a": iron, "nail_b": iron, "ice_a": ice, "ice_b": _c("c9a6ff", Color(0.60, 0.50, 0.82), {"gloss": 1.0, "rim": 0.7}, 1.2), "ice_c": ice}, true)
					for i in 3:
						var frozen := _c(["343a54", "7c5ad8", "bfa4f8", "d8c8ff", "d8c8ff"][i], Color(0.56, 0.46, 0.80), {"gloss": 1.0, "rim": 0.8}, 1.3)      # paler with every moment
						own_["wolf_%d" % i] = frozen if i else pelt
						own_["bite_%d" % i] = fang
						own_["gaze_%d" % i] = stare
						own_["tail_%d" % i] = frozen if i else pelt
					own_["past_a"] = own_["wolf_1"]
					own_["past_b"] = own_["wolf_2"]
				"hipojardim":      # it opened its mouth in spring and has not closed it since
					var hide_ := _c("9a7f96", Color(0.56, 0.46, 0.68), {"gloss": 0.4, "rim": 0.4}, 1.8)
					var pink := _c("f08fa0", Color(0.72, 0.46, 0.62), {"gloss": 0.7, "rim": 0.3}, 1.2)
					var ivory := _c("fbeecb", Color(0.70, 0.58, 0.68), {"gloss": 0.6}, 1.1)
					var green := _c("6fae4a", Color(0.46, 0.54, 0.62), {}, 0.7)
					var turf := _c("5a8f45", Color(0.44, 0.50, 0.64), {"rim": 0.0}, 0.0)
					own_.merge({"hide": hide_, "hide_u": hide_, "hide_l": hide_, "nail": _c("cdb9b4", Color(0.60, 0.50, 0.68), {}, 0.8), "palate": pink, "fold": _c("c85a78", Color(0.62, 0.40, 0.60), {"rim": 0.0}, 0.0), "gum": pink, "soil": _c("6a4438", Color(0.54, 0.42, 0.56), {"rim": 0.0}, 0.0), "throat": night, "window": lamp, "sill": _c("f3ecdf", Color(0.66, 0.60, 0.78), {}, 0.7), "bars": _c("f3ecdf", Color(0.66, 0.60, 0.78), {}, 0.0), "tongue": _c("e8657f", Color(0.66, 0.40, 0.60), {"gloss": 0.8}, 0.9), "step": stone,
						"tusk_u": ivory, "tusk_l": ivory, "eyeball": _c("ffe9a8", Color(0.76, 0.62, 0.56), {"gloss": 1.0, "rim": 0.0}, 0.8), "slit": iron, "lid": hide_, "nostril": _c("4a3448", Color(0.52, 0.42, 0.62), {"rim": 0.0}, 0.0), "tail": hide_, "tuft": green, "grass": green, "stem": turf, "leaf": green, "petal_0": _c("ff6f7e", Color(0.74, 0.42, 0.60), {}, 0.8), "petal_1": _c("fff4ee", Color(0.74, 0.64, 0.80), {}, 0.8), "petal_2": _c("a98af0", Color(0.60, 0.50, 0.80), {}, 0.8), "pollen": brass, "moss": turf, "tussock": green, "petal_b": _c("fff4ee", Color(0.74, 0.64, 0.80), {}, 0.7), "pollen_b": brass}, true)
				"elefenda":      # it put its trunk where it should not have
					var hide_ := _c("7d86a6", Color(0.50, 0.48, 0.72), {"rim": 0.4}, 1.9)
					var crease := _c("565d7e", Color(0.46, 0.44, 0.68), {"rim": 0.0}, 0.0)
					var ivory := _c("f6ecd2", Color(0.68, 0.58, 0.70), {"gloss": 0.6}, 1.1)
					var tar := _c("3d3a4c", Color(0.50, 0.46, 0.68), {}, 1.3)
					var pole_ := _c("4b4f63", steel, {"gloss": 0.9, "rim": 0.5}, 1.0)
					var torn := Looks.shader("glow.gdshader", {"tint": Color("a06bff"), "power": 1.0})
					for i in 3:
						own_["void_%d" % i] = night
						own_["rim_%d" % i] = torn
						own_["star_%d" % i] = stare
					own_.merge({"hide": hide_, "toe": _c("d9cfc8", Color(0.60, 0.52, 0.70), {}, 0.8), "head": hide_, "ear": hide_, "inear": _c("c98fa0", Color(0.62, 0.46, 0.66), {"rim": 0.0}, 0.0), "tusk": ivory, "cuff": brass, "tusktip": pole_, "seam": iron, "wrinkle": crease, "wrinkle_b": crease, "trunk": hide_, "eyeball": _c("fbf0dc", Color(0.72, 0.58, 0.70), {"gloss": 1.0, "rim": 0.0}, 0.0), "vein": _c("d86a72", Color(0.68, 0.42, 0.56), {"rim": 0.0}, 0.0), "iris": _c("ffb52e", Color(0.76, 0.50, 0.48), {"rim": 0.0}, 0.0), "irisring": _c("a8501e", Color(0.60, 0.40, 0.50), {"rim": 0.0}, 0.0), "pupil": night, "glint": stare,
						"road": tar, "kerb": stone, "dash": _c("ffd45e", Color(0.76, 0.56, 0.48), {"rim": 0.0}, 0.0), "post": pole_, "bulb": lamp, "tail": hide_, "brush": iron, "chip": tar}, true)
				"renaufragio":      # the ship went down, the reindeer went down, and one of them got up
					var wood := _c("63505a", Color(0.50, 0.42, 0.62), {"rim": 0.35}, 1.7)
					var old := _c("4a3444", Color(0.50, 0.40, 0.62), {"rim": 0.0}, 0.0)
					var beam := _c("6a4a44", Color(0.52, 0.42, 0.60), {}, 1.2)
					var pelt := _c("4a5170", Color(0.46, 0.46, 0.72), {"rim": 0.6}, 1.7)
					var bone := _c("e6dcc8", Color(0.58, 0.52, 0.70), {"rim": 0.3}, 1.4)
					var canvas := _c("a79cb8", Color(0.56, 0.50, 0.74), {"rim": 0.0}, 1.0)
					var ice := _c("a274f0", Color(0.56, 0.44, 0.78), {"gloss": 1.0, "rim": 0.7}, 1.2)
					var core := Looks.shader("glow.gdshader", {"tint": Color("b98cff"), "power": 1.1})
					var hemp := _c("b89a6a", Color(0.60, 0.50, 0.58), {}, 0.4)
					glowing = [lamp]
					own_.merge({"plank": wood, "seam": old, "keel": beam, "frame": beam, "wale": _c("3f5a78", Color(0.44, 0.48, 0.72), {}, 1.0), "hollow": night, "pelt": pelt, "skull": bone, "hood": pelt, "jaw": bone, "socket": night, "eyeball": Looks.shader("glow.gdshader", {"tint": Color("d9b8ff"), "power": 1.6}), "cleft": old, "tooth": bone, "tooth_b": bone, "tongue": _c("7a3f8a", Color(0.54, 0.38, 0.66), {"gloss": 0.9}, 0.9), "maw": bone, "lip": _c("a83a5c", Color(0.58, 0.36, 0.60), {"gloss": 0.8, "rim": 0.0}, 0.8), "claw": ice, "antler": bone, "yard": beam, "band": hemp, "sail": canvas, "rope": hemp, "nest": beam, "beacon": lamp, "pad": pelt, "leg_a": pelt, "leg_b": pelt, "hoof_a": iron, "hoof_b": iron, "wrap_a": hemp, "wrap_b": hemp, "weed": _c("5f8068", Color(0.44, 0.50, 0.66), {"rim": 0.35}, 0.9), "barnacle": _c("e6ddd8", Color(0.62, 0.56, 0.74), {}, 0.6), "ice_a": core, "ice_b": ice, "icicle": ice, "icicle_b": _c("d8c8ff", Color(0.66, 0.58, 0.86), {"gloss": 1.0}, 0.7), "rudder": beam, "strap": iron}, true)
				"tubalanca":      # the empty pan is the heavy one
					var stone_ := _c("6d6892", Color(0.48, 0.44, 0.70), {"rim": 0.45}, 1.8)
					var glare := Looks.shader("glow.gdshader", {"tint": Color("ffb04a"), "power": 1.3})
					var bronze := _c("b8762e", Color(0.60, 0.44, 0.56), {"gloss": 0.9}, 1.1)
					glowing = [lamp, glare]
					own_.merge({"skin": stone_, "belly": _c("bdb2c4", Color(0.56, 0.50, 0.70), {"rim": 0.0}, 0.0), "dorsal": stone_, "caudal": stone_, "pec": stone_, "visor": night, "glare": glare, "gum": _c("7a2440", Color(0.54, 0.34, 0.58), {"rim": 0.0}, 0.0), "tooth": white, "pane": lamp, "blind": _c("3f3a5c", Color(0.50, 0.46, 0.66), {"rim": 0.0}, 0.0), "gill": night, "tower_wall": _c("e4c8b4", Color(0.60, 0.50, 0.68), {}, 0.9), "tower_roof": _c("3f9a7c", Color(0.42, 0.50, 0.68), {}, 0.9), "tower_pane": lamp, "load_wall": _c("e4c8b4", Color(0.60, 0.50, 0.68), {}, 0.8), "load_roof": _c("3f9a7c", Color(0.42, 0.50, 0.68), {}, 0.8), "load_pane": lamp}, true)
					for i in 2: own_.merge({"pan_%d" % i: bronze, "panrim_%d" % i: brass, "rod_%d" % i: brass}, true)
				"ursotao":      # it lives where the walls lean together
					var ember := Looks.shader("glow.gdshader", {"tint": Color("ff8a2e"), "power": 1.2})
					var coat := _c("5f5c70", Color(0.48, 0.44, 0.64), {"rim": 0.45}, 1.4)
					glowing = [ember]
					own_.merge({"hide": _c("4a475a", Color(0.48, 0.44, 0.64), {"rim": 0.3}, 1.4), "hood": coat, "hair": coat, "hair_b": _c("77738a", Color(0.50, 0.46, 0.66), {"rim": 0.45}, 1.0), "crest": _c("8d889c", Color(0.52, 0.47, 0.66), {"rim": 0.5}, 1.0), "dark": night, "face": _c("a59aa0", Color(0.54, 0.46, 0.64), {"rim": 0.2}, 1.3), "jaw": _c("8f7f8a", Color(0.54, 0.44, 0.62), {}, 1.3), "eye": ember, "nose": _c("241f2c", Color(0.52, 0.46, 0.66), {"gloss": 1.0}, 0.5), "kid": _c("c4b9b6", Color(0.58, 0.49, 0.64), {"rim": 0.3}, 0.9), "kidmouth": night, "kideye": ember, "kideye_b": ember, "kidpaw": _c("77708a", Color(0.54, 0.46, 0.64), {}, 0.6), "tooth": white, "hook": _c("2a2634", Color(0.52, 0.46, 0.66), {"gloss": 0.9, "rim": 0.5}, 0.9)}, true)
				"tatoca":      # what the fire baskets drop, it eats
					var ember := Looks.shader("glow.gdshader", {"tint": Color("ff7a26"), "power": 1.3})
					var skin := _c("94636a", Color(0.54, 0.42, 0.62), {"rim": 0.35}, 1.3)
					glowing = [ember]
					own_.merge({"plate": _c("5a5668", Color(0.50, 0.44, 0.64), {"rim": 0.5}, 1.6), "coal": ember, "belly": _c("7d4f4c", Color(0.54, 0.40, 0.60), {}, 1.0), "face": skin, "mask": _c("5a5668", Color(0.50, 0.44, 0.64), {"gloss": 0.4, "rim": 0.4}, 0.8), "nose": _c("2c2632", Color(0.52, 0.46, 0.66), {"gloss": 1.0}, 0.4), "ember": ember, "eye": _c("1c1622", Color(0.60, 0.50, 0.66), {"gloss": 1.0}, 0.5), "ear": skin, "leg": skin, "claw": _c("2c2632", Color(0.52, 0.46, 0.66), {"gloss": 0.8}, 0.8), "tail": _c("5a5668", Color(0.50, 0.44, 0.64), {"gloss": 0.4, "rim": 0.4}, 1.0), "tailcoal": ember, "hair": _c("c9a08c", Color(0.60, 0.46, 0.62), {}, 0.4), "spark": ember}, true)
				"escorpredio":      # whichever side lands, that is the lower one
					var chitin := _c("e0604e", Color(0.58, 0.38, 0.62), {"gloss": 0.9, "rim": 0.5}, 1.6)
					var joint := _c("1f7a7f", Color(0.42, 0.44, 0.70), {"gloss": 0.8, "rim": 0.4}, 0.9)
					var lure := Looks.shader("glow.gdshader", {"tint": Color("ffd45e"), "power": 1.3})
					glowing = [lure]
					own_.merge({"shell": chitin, "ridge": joint, "seam": _c("f6dcb0", Color(0.66, 0.52, 0.66), {}, 0.0), "leg": chitin, "knee": joint, "arm": chitin, "finger": joint, "nick": white, "tail": chitin, "tailbulb": lure, "tailhook": joint, "lail": chitin, "lailbulb": lure, "lailhook": joint, "eye": _c("1c1622", Color(0.60, 0.50, 0.70), {"gloss": 1.0}, 0.5), "fang": white}, true)
				"polvielas":      # it lets go, falls whichever way it likes, and opens
					var skin := _c("3b2f78", Color(0.44, 0.42, 0.78), {"gloss": 0.7, "rim": 0.6}, 1.6)
					var neon := Looks.shader("glow.gdshader", {"tint": Color("3ff0e0"), "power": 1.3})
					var pink := Looks.shader("glow.gdshader", {"tint": Color("ff5fb0"), "power": 1.1})
					glowing = [neon, pink]
					own_.merge({"skin": skin, "web": _c("a03a86", Color(0.56, 0.38, 0.74), {"rim": 0.5}, 0.0), "hem": pink, "ring": neon, "armring": neon, "spot": _c("1a1440", Color(0.46, 0.42, 0.74), {"rim": 0.0}, 0.0), "armspot": _c("1a1440", Color(0.46, 0.42, 0.74), {"rim": 0.0}, 0.0), "sucker": _c("e8a0b8", Color(0.68, 0.48, 0.72), {}, 0.4), "ball": _c("ffe08a", Color(0.80, 0.60, 0.62), {"gloss": 1.0, "rim": 0.0}, 0.9), "slot": night, "lid": skin, "horn": skin}, true)
					for i in 8: own_["arm_%d" % i] = skin
				"cacotouro":      # lie down, be a maple, wait
					var sap := Looks.shader("glow.gdshader", {"tint": Color("ffc23e"), "power": 1.0})
					glowing = [sap, stare]
					own_.merge({"hide": _c("e4dacb", Color(0.62, 0.54, 0.70), {"rim": 0.35}, 1.8), "rake": _c("bfb0a6", Color(0.58, 0.50, 0.68), {"rim": 0.0}, 0.0), "sap": sap, "sock": _c("6b5a5c", Color(0.52, 0.44, 0.62), {}, 0.0), "hoof": _c("3a2f3a", Color(0.52, 0.46, 0.64), {"gloss": 0.7}, 1.0), "bush": _c("7a1f2a", Color(0.50, 0.32, 0.52), {"rim": 0.0}, 0.0), "leaf_0": _c("b82c2c", Color(0.56, 0.34, 0.54), {"rim": 0.3}, 0.5), "leaf_1": _c("e8552a", Color(0.64, 0.40, 0.52), {"rim": 0.3}, 0.5), "leaf_2": _c("f7a232", Color(0.72, 0.48, 0.50), {"rim": 0.3}, 0.5), "drop": _c("e8552a", Color(0.64, 0.40, 0.52), {}, 0.5), "horn": _c("5a4040", Color(0.52, 0.42, 0.60), {"rim": 0.4}, 1.4), "horngold": brass, "eye": stare, "shade": night, "nostril": night, "ear": _c("cbbcae", Color(0.60, 0.50, 0.66), {}, 1.0), "moss": _c("7f9a4e", Color(0.46, 0.50, 0.60), {"rim": 0.3}, 0.0), "tail": _c("e4dacb", Color(0.62, 0.54, 0.70), {}, 1.0), "tuft": _c("b82c2c", Color(0.56, 0.34, 0.54), {}, 0.5)}, true)
				"hienareia":      # it swims under the dunes with its ears out
					var pelt := _c("e6b878", Color(0.64, 0.48, 0.62), {"rim": 0.45}, 1.6)
					var ink := _c("241d3a", Color(0.50, 0.46, 0.74), {"rim": 0.3}, 0.0)
					var fang := _c("fff3da", Color(0.72, 0.60, 0.68), {"gloss": 0.5}, 0.6)
					var gum := _c("7a2a58", Color(0.54, 0.36, 0.62), {"rim": 0.0}, 0.0)
					glowing = [stare]
					own_.merge({"hide": pelt, "jaw": ink, "ink": ink, "grin": gum, "grintooth": fang, "gum": gum, "tongue": _c("4a3a8a", Color(0.50, 0.44, 0.76), {"gloss": 1.0}, 0.8), "tooth": fang, "tooth_b": fang, "ear": pelt, "inner": _c("b8646a", Color(0.60, 0.42, 0.60), {"rim": 0.0}, 0.0), "eye": Looks.shader("glow.gdshader", {"tint": Color("ffd23e"), "power": 1.1}), "nose": ink, "quill": _c("f4e2c0", Color(0.66, 0.54, 0.68), {}, 0.8), "nib": _c("241d3a", Color(0.50, 0.46, 0.74), {"gloss": 1.0}, 0.8), "tail": pelt, "tailquill": _c("f4e2c0", Color(0.66, 0.54, 0.68), {}, 0.8), "tailnib": _c("241d3a", Color(0.50, 0.46, 0.74), {"gloss": 1.0}, 0.8), "claw": iron, "drip": _c("241d3a", Color(0.50, 0.46, 0.74), {"gloss": 1.0}, 0.5)}, true)
				"cavaluto":      # the sheet they drew over the old world, and it still remembers a horse
					var pall := _c("b9b8c4", Color(0.52, 0.50, 0.68), {"rim": 0.3}, 1.9)
					var post_ := _c("3b3a48", steel, {"gloss": 0.8, "rim": 0.4}, 0.9)
					var halo := Looks.shader("glow.gdshader", {"tint": Color("f4f6ff"), "power": 1.1})
					glowing = [lamp]
					own_.merge({"sheet": pall, "lining": _c("4a4858", Color(0.46, 0.44, 0.62), {"rim": 0.0}, 0.0), "inside": night, "hem": _c("8d8b9c", Color(0.50, 0.48, 0.66), {"rim": 0.0}, 0.0), "seam": _c("6a6878", Color(0.46, 0.44, 0.62), {"rim": 0.0}, 0.0), "ribbon": _c("2b2836", Color(0.52, 0.48, 0.68), {}, 0.9), "tail": pall, "post": post_, "bulb": lamp, "drip": _c("efe6d2", Color(0.66, 0.60, 0.72), {}, 0.6), "wound": _c("6f6d80", Color(0.50, 0.48, 0.66), {}, 0.8), "tower": _c("77758a", Color(0.50, 0.48, 0.68), {}, 0.8), "pane": lamp, "spark": lamp, "crown": _c("d8d6de", Color(0.58, 0.56, 0.72), {}, 1.2), "halo": halo, "rubble": _c("d8d6de", Color(0.58, 0.56, 0.72), {}, 0.9)}, true)
				"cavabreu":      # born in the dark, for longer than there has been a sun
					var pale := _c("cfc6d2", Color(0.60, 0.53, 0.72), {"rim": 0.4}, 1.5)
					var hair := _c("8d899c", Color(0.52, 0.49, 0.68), {"rim": 0.45}, 1.1)
					var glow := Looks.shader("glow.gdshader", {"tint": Color("dfe8ff"), "power": 1.2})
					glowing = [glow]
					own_.merge({"hide": pale, "mouth": glow, "vein": _c("a58fb0", Color(0.58, 0.48, 0.70), {"rim": 0.0}, 0.0), "ear": pale, "nostril": _c("8f7a9c", Color(0.54, 0.46, 0.68), {"rim": 0.0}, 0.0), "hoof": _c("4a4656", Color(0.50, 0.47, 0.66), {"gloss": 0.6}, 1.0), "whisker": hair, "mane_l": hair, "mane_r": hair, "fringe": _c("b3afbf", Color(0.55, 0.52, 0.70), {"rim": 0.4}, 1.0), "tail": hair, "sock": hair, "moth": glow, "mothbody": _c("6a6578", Color(0.50, 0.47, 0.66), {}, 0.3)}, true)
				"salguelote_willow":      # it slept under the tree until the tree took root
					var skin := _c("2f7fa8", Color(0.44, 0.48, 0.76), {"rim": 0.6}, 1.6)
					var gold_ := Looks.shader("glow.gdshader", {"tint": Color("ffe08a"), "power": 1.0})
					var mint := Looks.shader("glow.gdshader", {"tint": Color("9ff5e0"), "power": 1.0})
					glowing = [gold_]
					own_.merge({"skin": skin, "bough": _c("2a5a6a", Color(0.44, 0.48, 0.70), {"rim": 0.4}, 1.0), "leaf": gold_, "leaf_b": mint, "speck": mint, "belly": Looks.shader("glass.gdshader", {"tint": Color(0.62, 0.95, 0.98, 0.14), "ink": Color("2f7fa8")}), "water": _c("1f6fb0", Color(0.62, 0.66, 0.92), {"rim": 0.0}, 0.0), "fish": _c("ffb0a0", Color(0.90, 0.72, 0.80), {}, 0.5), "fish_b": _c("fff4e4", Color(0.86, 0.82, 0.92), {}, 0.5), "house": _c("3f5a9a", Color(0.56, 0.56, 0.82), {}, 0.5), "hroof": _c("24356e", Color(0.52, 0.52, 0.80), {}, 0.5), "pane": lamp, "mouth": night, "eye": night, "glint": stare, "blush": _c("ff9fb8", Color(0.86, 0.66, 0.80), {"rim": 0.0}, 0.0), "fin": Looks.shader("glass.gdshader", {"tint": Color(0.60, 0.92, 1.0, 0.50), "ink": Color("2f7fa8")}), "finray": mint, "finger": skin, "limb": skin}, true)
					for i in 6: own_.merge({"bough_%d" % i: own_["bough"], "leaf_%d" % i: gold_, "leafb_%d" % i: mint}, true)
				"salguelote":      # the lights fall into the lake, and it raises them
					var skin := _c("2f7fa8", Color(0.44, 0.48, 0.76), {"rim": 0.6}, 1.6)
					var gold_ := Looks.shader("glow.gdshader", {"tint": Color("ffd98a"), "power": 1.1})
					glowing = [gold_]
					own_.merge({"skin": skin, "pale": _c("bfe6e4", Color(0.62, 0.66, 0.84), {"rim": 0.0}, 0.0), "smile": _c("1d4a72", Color(0.44, 0.46, 0.72), {}, 0.0), "toe": skin, "palm": _c("7fd0c8", Color(0.52, 0.60, 0.82), {}, 0.0), "eye": _c("151a30", Color(0.50, 0.54, 0.80), {"gloss": 1.0}, 0.5), "glint": white, "cheek": _c("ff9fb8", Color(0.86, 0.66, 0.80), {"rim": 0.0}, 0.0), "fin": Looks.shader("glass.gdshader", {"tint": Color(0.50, 0.90, 0.92, 0.55), "ink": Color("2f7fa8")}), "finray": _c("4fb0b8", Color(0.48, 0.56, 0.80), {}, 0.0), "egg": Looks.shader("glass.gdshader", {"tint": Color(0.80, 1.0, 0.96, 0.22), "ink": Color("8fd8d8")}), "yolk": gold_, "pup": night, "speck": Looks.shader("glow.gdshader", {"tint": Color("9ff5e0"), "power": 1.0})}, true)
					for i in 6: own_.merge({"gill_%d" % i: _c("d86a8c", Color(0.62, 0.44, 0.72), {"rim": 0.4}, 1.0), "frond_%d" % i: _c("ff9fb0", Color(0.74, 0.52, 0.76), {"rim": 0.3}, 0.3), "tip_%d" % i: gold_}, true)
				"atrilebre":      # standing still, it nearly goes out
					var fire := Looks.shader("glow.gdshader", {"tint": Color("ff7a26"), "power": 1.2})
					var heart := Looks.shader("glow.gdshader", {"tint": Color("ffe27a"), "power": 1.3})
					var hide := _c("6a3f3c", Color(0.52, 0.38, 0.62), {"rim": 0.45}, 1.6)
					var dark := _c("33242e", Color(0.52, 0.44, 0.66), {"rim": 0.4}, 1.2)
					glowing = [fire]
					own_.merge({"hide": hide, "rub": fire, "leg": hide, "sole": heart, "wear": fire, "ear": hide, "inner": fire, "eye": _c("ffd98a", Color(0.84, 0.62, 0.60), {"gloss": 1.0}, 0.8), "pupil": night, "nose": dark, "whisker": _c("ffe9cf", Color(0.76, 0.62, 0.72), {}, 0.0), "tuft": _c("512e30", Color(0.52, 0.40, 0.62), {"rim": 0.4}, 0.8), "cheek": _c("e8b48c", Color(0.68, 0.48, 0.62), {}, 0.7), "flame_tail": fire, "flame_ear": fire, "flame_heel": fire, "core_tail": heart, "core_ear": heart, "core_heel": heart}, true)
				"represano":      # it holds back a whole valley, and its breath
					var grey := _c("e6e9ee", Color(0.60, 0.62, 0.84), {"rim": 0.4}, 1.6)
					var slate := _c("41608a", Color(0.46, 0.48, 0.74), {"rim": 0.4}, 1.0)
					var horn := _c("f0a24a", Color(0.70, 0.48, 0.56), {"gloss": 0.5}, 1.3)
					own_.merge({"skin": grey, "mark": _c("8f9db8", Color(0.58, 0.60, 0.82), {"rim": 0.0}, 0.0), "bill": horn, "ridge": _c("c8562f", Color(0.62, 0.40, 0.56), {"gloss": 0.5}, 0.9), "rim": _c("c8562f", Color(0.62, 0.40, 0.56), {}, 0.9), "pouch": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.86, 0.70, 0.07), "ink": Color("c8763f")}), "water": Looks.shader("glass.gdshader", {"tint": Color(0.02, 0.44, 0.88, 0.66), "ink": Color("0f4f9e")}), "foam": white, "mud": _c("4b5a52", Color(0.50, 0.52, 0.72), {"rim": 0.0}, 0.0), "tree": _c("23303f", Color(0.52, 0.52, 0.76), {"rim": 0.0}, 0.0), "fish": _c("ffd98a", Color(0.84, 0.66, 0.66), {}, 0.5), "bare": _c("e88a6a", Color(0.70, 0.46, 0.60), {"rim": 0.0}, 0.0), "eye": night, "lid": _c("c8562f", Color(0.62, 0.40, 0.56), {}, 0.5), "glint": stare, "crest": slate, "feather": grey, "quill": slate, "tail": slate, "leg": horn, "web": _c("c8762f", Color(0.62, 0.44, 0.56), {}, 1.1)}, true)
				"explosouro":      # two jars that must never meet, and it knows it
					var shell := _c("1f5a72", Color(0.42, 0.42, 0.72), {"gloss": 1.0, "rim": 0.6}, 1.6)
					var rust := _c("e0702e", Color(0.62, 0.40, 0.56), {"gloss": 0.7, "rim": 0.4}, 1.5)
					var dark := _c("3a2430", Color(0.52, 0.42, 0.64), {"gloss": 0.7, "rim": 0.4}, 1.0)
					var hot := Looks.shader("glow.gdshader", {"tint": Color("ff8a2e"), "power": 1.4})
					glowing = [hot]
					own_.merge({"thorax": rust, "face": rust, "jar": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.94, 0.80, 0.14), "ink": Color("5a3a2e")}), "amber": Looks.shader("glow.gdshader", {"tint": Color("ffb52e"), "power": 0.95}), "wine": Looks.shader("glow.gdshader", {"tint": Color("e0304e"), "power": 0.85}), "bubble": white, "band": dark, "keel": dark, "nozzle": dark, "fire": hot, "puff": _c("fff2e2", Color(0.80, 0.70, 0.80), {"rim": 0.1}, 1.0), "case": shell, "groove": _c("5fc0c8", Color(0.50, 0.56, 0.80), {"rim": 0.0}, 0.0), "wing": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.86, 0.62, 0.34), "ink": Color("a8683c")}), "leg": rust, "knee": _c("3a2430", Color(0.52, 0.42, 0.64), {}, 0.8), "feeler": dark, "jawbit": dark, "eye": _c("1c1622", Color(0.60, 0.50, 0.70), {"gloss": 1.0}, 0.8), "glint": stare}, true)
				"estalamar":      # the bubble it makes is, for a moment, as hot as a star
					var shell := _c("e2596a", Color(0.58, 0.38, 0.64), {"gloss": 0.7, "rim": 0.5}, 1.5)
					var pale := _c("ffd9c4", Color(0.76, 0.56, 0.70), {"gloss": 0.5}, 1.3)
					var blue := _c("2c4f96", Color(0.44, 0.44, 0.76), {"gloss": 0.7, "rim": 0.4}, 1.3)
					var hot := Looks.shader("glow.gdshader", {"tint": Color("fff0c0"), "power": 1.5})
					glowing = [hot]
					own_.merge({"shell_0": shell, "shell_1": shell, "shell_2": pale, "fin": blue, "finline": pale, "paddle": pale, "arm": shell, "palm": blue, "socket": night, "hammer": shell, "pin": brass, "stripe": _c("8fd0ff", Color(0.56, 0.60, 0.88), {"rim": 0.0}, 0.0), "bubble": Looks.shader("glass.gdshader", {"tint": Color(0.70, 0.95, 1.0, 0.28), "ink": Color("8fe0ff")}), "star": hot, "wave": Looks.shader("glow.gdshader", {"tint": Color("9fe8ff"), "power": 0.9}), "small": shell, "leg": pale, "stalk": shell, "eye": _c("1c1622", Color(0.60, 0.50, 0.70), {"gloss": 1.0}, 0.8), "glint": stare, "feeler": shell, "beard": pale}, true)
				"toupeiser":      # it feels with its nose where the ground is about to give
					var fur := _c("4a3a52", Color(0.50, 0.42, 0.68), {"rim": 0.45}, 1.5)
					var rock := _c("7d6a6c", Color(0.54, 0.46, 0.66), {"rim": 0.35}, 1.5)
					var pink := _c("f08a86", Color(0.74, 0.48, 0.64), {}, 0.9)
					var magma := Looks.shader("glow.gdshader", {"tint": Color("ff6a22"), "power": 1.3})
					var steam := _c("fff4ea", Color(0.78, 0.72, 0.86), {"rim": 0.1}, 0.9)
					glowing = [magma]
					own_.merge({"hide": fur, "crust": rock, "magma": magma, "vent": rock, "throat": magma, "jet": _c("9fe0ea", Color(0.62, 0.68, 0.90), {"gloss": 0.8}, 0.6), "mist": steam, "face": fur, "ray": pink, "raytip": magma, "snout": pink, "lip": night, "tooth": white, "arm": fur, "hand": pink, "claw": _c("ffe6c8", Color(0.72, 0.58, 0.68), {"gloss": 0.7}, 1.0), "leg": fur, "toe": white, "tail": pink, "fur": _c("3c2f46", Color(0.50, 0.42, 0.68), {}, 0.6)}, true)
				"lunaleia":      # it was born with a sea of its own, and a moon to pull it
					var skin := _c("33508f", Color(0.44, 0.44, 0.76), {"rim": 0.55}, 1.6)
					var moon := Looks.shader("glow.gdshader", {"tint": Color("fff0c4"), "power": 1.2})
					glowing = [moon]
					own_.merge({"skin": skin, "clear": Looks.shader("glass.gdshader", {"tint": Color(0.70, 0.90, 1.0, 0.10), "ink": Color("33508f")}), "pleat": _c("22386e", Color(0.46, 0.46, 0.76), {"rim": 0.0}, 0.0), "lip": _c("1b2a58", Color(0.46, 0.46, 0.76), {"rim": 0.0}, 0.0), "sea": Looks.shader("glass.gdshader", {"tint": Color(0.05, 0.58, 0.72, 0.62), "ink": Color("0f6f94")}), "foam": white, "sand": _c("f2dcae", Color(0.72, 0.62, 0.72), {"rim": 0.0}, 0.0), "weed": _c("1f8f78", Color(0.42, 0.50, 0.70), {}, 0.0), "moon": moon, "crater": Looks.shader("glow.gdshader", {"tint": Color("d8bf8a"), "power": 0.9}), "bone": _c("f4f7ff", Color(0.70, 0.72, 0.92), {}, 0.6), "ringeye": _c("9fc4e4", Color(0.58, 0.60, 0.84), {"rim": 0.0}, 0.0), "eye": night, "glint": stare, "flipper": skin, "fluke": skin, "dorsal": skin, "star": Looks.shader("glow.gdshader", {"tint": Color("cfe8ff"), "power": 0.95}), "barn": _c("dfe6ea", Color(0.64, 0.64, 0.84), {}, 0.5)}, true)
				"heleao":      # it swallowed a very small sun, and is polite about it
					var hide := _c("f0b45e", Color(0.72, 0.50, 0.58), {"rim": 0.45}, 1.6)
					var brown := _c("7a2f36", Color(0.56, 0.36, 0.60), {"rim": 0.45}, 1.2)
					var sun := Looks.shader("glow.gdshader", {"tint": Color("ffd23e"), "power": 1.4})
					var flare := Looks.shader("glow.gdshader", {"tint": Color("ff8426"), "power": 1.2})
					glowing = [sun, flare]
					own_.merge({"hide": hide, "hollow": _c("8a2a22", Color(0.66, 0.40, 0.52), {"rim": 0.0, "receive": 0.0}, 0.0), "sun": sun, "sunspot": _c("a8431c", Color(0.8, 0.6, 0.6), {"rim": 0.0}, 0.0), "loop": flare, "lock": brown, "lockglow": flare, "face": hide, "mane": brown, "mane_b": _c("b8483a", Color(0.62, 0.38, 0.58), {"rim": 0.4}, 1.0), "ear": hide, "earin": brown, "eye": _c("2a1420", Color(0.60, 0.46, 0.64), {"gloss": 0.6}, 0.6), "glint": stare, "brow": brown, "nose": brown, "mouth": brown, "fang": white, "leg": hide, "toe": brown, "tail": hide, "tuft": brown, "tuftglow": sun, "atom": Looks.shader("glow.gdshader", {"tint": Color("fff3b8"), "power": 1.2})}, true)
				"fissenguia":      # hit it hard enough and there are two of it
					var skin := _c("22305e", Color(0.44, 0.44, 0.80), {"gloss": 0.9, "rim": 0.6}, 1.6)
					var blue := Looks.shader("glow.gdshader", {"tint": Color("3fa8ff"), "power": 1.3})
					var pale := Looks.shader("glow.gdshader", {"tint": Color("c8f0ff"), "power": 1.1})
					var veil := Looks.shader("glass.gdshader", {"tint": Color(0.24, 0.62, 1.0, 0.50), "ink": Color("2f7fe0")})
					glowing = [blue]
					own_.merge({"stem": skin, "half": skin, "cut": blue, "rind": pale, "thread": blue, "gum": _c("7a3f8a", Color(0.54, 0.40, 0.74), {"rim": 0.0}, 0.0), "tooth": white, "eye": _c("f4fbff", Color(0.74, 0.78, 0.96), {"gloss": 1.0}, 0.7), "pupil": night, "eyecut": pale, "fin": veil, "finhalf": veil, "lamp": blue, "lamphalf": blue, "bit": pale}, true)
				"lumeboi":      # it grazes on fallen light, and what it does not eat it raises
					var skin := _c("4a6fa0", Color(0.46, 0.48, 0.76), {"rim": 0.6}, 1.7)
					var gold_ := Looks.shader("glow.gdshader", {"tint": Color("ffd98a"), "power": 1.1})
					glowing = [gold_]
					own_.merge({"skin": skin, "pale": _c("a9c6d8", Color(0.58, 0.60, 0.82), {"rim": 0.0}, 0.0), "lips": _c("2a3f6e", Color(0.46, 0.46, 0.72), {"rim": 0.0}, 0.0), "nostril": _c("22305a", Color(0.46, 0.46, 0.72), {}, 0.0), "eye": _c("151a30", Color(0.50, 0.54, 0.80), {"gloss": 1.0}, 0.5), "ringeye": _c("365488", Color(0.46, 0.48, 0.76), {"rim": 0.0}, 0.0), "glint": white, "bristle": _c("e8f0f4", Color(0.70, 0.70, 0.86), {}, 0.0), "weed": _c("2f8f7a", Color(0.42, 0.50, 0.70), {"rim": 0.4}, 0.7), "weed_b": _c("57b58a", Color(0.46, 0.54, 0.70), {"rim": 0.4}, 0.7), "bead": gold_, "egg": Looks.shader("glass.gdshader", {"tint": Color(0.80, 1.0, 0.96, 0.22), "ink": Color("8fd8d8")}), "cup": _c("385a8c", Color(0.46, 0.48, 0.76), {}, 0.6), "yolk": gold_, "pup": night, "speck": Looks.shader("glow.gdshader", {"tint": Color("9ff5e0"), "power": 1.0}), "nail": _c("dfe8ee", Color(0.66, 0.66, 0.84), {}, 0.5)}, true)
				"raposiris":
					var pelt := _c("ecc6a8", Color(0.68, 0.54, 0.70), {"rim": 0.4}, 1.7)
					var cream := _c("fff6ec", Color(0.72, 0.66, 0.84), {"rim": 0.0}, 0.0)
					var mantle := _c("5f5688", Color(0.50, 0.46, 0.76), {"rim": 0.5}, 1.6)
					var gold_ := _c("e8c890", Color(0.70, 0.58, 0.62), {"gloss": 1.0}, 0.7)
					var umber := _c("7a5c74", Color(0.56, 0.46, 0.68), {"rim": 0.0}, 0.0)
					own_.merge({"fur": pelt, "ear": pelt, "tail": pelt, "trunk": pelt, "leg": pelt, "muzzle": cream, "bib": cream, "tuft": _c("fff6ec", Color(0.72, 0.66, 0.84), {}, 0.8), "inner": _c("f7c9cf", Color(0.76, 0.60, 0.74), {"rim": 0.0}, 0.0), "eartip": umber, "sock": umber, "paw": _c("7a5c74", Color(0.56, 0.46, 0.68), {}, 1.2), "nose": iron, "smile": iron, "cape": mantle, "hem": gold_, "ruff": _c("fff6ec", Color(0.72, 0.66, 0.84), {}, 1.0), "strap": gold_, "gold": gold_, "gem": _c("d5bdf2", Color(0.66, 0.58, 0.84), {"gloss": 1.0}, 0.0)}, true)
					var soft := ["ffb8bf", "ffd6b5", "fff1ba", "c4ebcb", "bcdcf8", "d8c2f4"]
					for i in 6:
						own_.merge({"tone_%d" % i: _c(soft[i], Color(0.86, 0.82, 0.94), {"rim": 0.0}, 0.0), "tip_%d" % i: _c(soft[i], Color(0.86, 0.82, 0.94), {"rim": 0.0}, 0.0)}, true)
			return own_
		"tabuleira":
			var oil := Looks.shader("glow.gdshader", {"tint": Color("ff8a1e")})
			glowing = [oil]
			var lace := _c("fffaf2", Color(0.70, 0.68, 0.88), {}, 1.6)
			var pelt := _c("b06a3c", Color(0.58, 0.42, 0.56), {"rim": 0.35}, 1.8)
			var wood := _c("a8643a", Color(0.60, 0.44, 0.54), {"gloss": 0.3}, 1.6)
			var cream := _c("ffeccb", Color(0.72, 0.62, 0.72), {"rim": 0.0}, 0.0)
			return {"fur": pelt, "arm": pelt, "paw": pelt, "foot": pelt, "ear": pelt, "blaze": cream, "inner": _c("f0a08e", Color(0.74, 0.52, 0.62), {"rim": 0.0}, 0.0), "nose": _c("4a2430", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "tooth": _c("fffdf4", Color(0.78, 0.74, 0.86), {}, 0.8), "whisker": _c("4a2a2c", Color(0.6, 0.5, 0.6), {}, 0.0),
				"wrap": lace, "wrap_b": lace, "wrap_c": _c("ff7a3c", Color(0.70, 0.44, 0.54), {}, 1.1), "tray": wood, "plank": _c("ffcf62", Color(0.74, 0.54, 0.48), {"rim": 0.0}, 0.0), "napkin": _c("fffaf2", Color(0.70, 0.68, 0.88), {"rim": 0.0}, 1.0), "fritter": _c("d0732a", Color(0.64, 0.42, 0.48), {"gloss": 0.25}, 1.4), "shrimp": _c("ff8f72", Color(0.76, 0.50, 0.58), {"gloss": 0.6}, 0.8), "green": _c("6cc04a", Color(0.48, 0.60, 0.58), {"gloss": 0.5}, 0.7),
				"pot": _c("33303e", Color(0.54, 0.48, 0.68), {"gloss": 0.6}, 1.5), "potrim": _c("4a4658", Color(0.54, 0.48, 0.68), {"gloss": 0.8}, 1.0), "oil": oil, "chili": _c("e5322e", Color(0.62, 0.36, 0.50), {"gloss": 0.9}, 1.0), "blouse": lace, "ruff": lace, "ruff_b": _c("ff9ab0", Color(0.76, 0.54, 0.72), {"rim": 0.0}, 0.0), "skirt": lace, "lace": _c("ff7f9c", Color(0.74, 0.48, 0.68), {"rim": 0.0}, 0.0),
				"shawl": _c("e8512e", Color(0.64, 0.38, 0.50), {}, 1.2), "shawl_b": _c("ffd04a", Color(0.76, 0.54, 0.46), {"rim": 0.0}, 0.0), "bead": _c("ffcb3e", Color(0.76, 0.54, 0.44), {"gloss": 1.0}, 0.7), "bead_b": _c("2fb0a8", Color(0.44, 0.54, 0.72), {"gloss": 1.0}, 0.7), "puff": lace, "handle": _c("8a5636", Color(0.60, 0.46, 0.54), {}, 1.0), "skimmer": _c("c9d0dc", steel, {"gloss": 1.0}, 1.0)}
		"varalti":
			var pelt := _c("c4703c", Color(0.60, 0.42, 0.56), {"rim": 0.35}, 1.8)
			var coal := _c("3b2836", Color(0.54, 0.44, 0.62), {"rim": 0.0}, 0.0)
			var cream := _c("ffeed2", Color(0.72, 0.62, 0.74), {"rim": 0.0}, 0.0)
			var peg := _c("f0c988", Color(0.70, 0.54, 0.58), {}, 0.8)
			var suds := _c("f4fbff", Color(0.70, 0.76, 0.92), {"gloss": 0.8}, 0.8)
			return {"fur": pelt, "arm": pelt, "tail": pelt, "ear": pelt, "leg": _c("4a3040", Color(0.54, 0.44, 0.62), {}, 1.6), "paw": _c("4a3040", Color(0.54, 0.44, 0.62), {}, 1.4), "ring": coal, "dark": coal, "pale": cream, "belly": cream, "inner": _c("f2a58c", Color(0.74, 0.54, 0.62), {"rim": 0.0}, 0.0), "nose": _c("20161e", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.8), "smile": _c("20161e", Color(0.6, 0.5, 0.7), {"rim": 0.0}, 0.0), "claw": cream,
				"pole": _c("d9c25a", Color(0.62, 0.56, 0.52), {"gloss": 0.4}, 1.4), "knot": _c("a88a34", Color(0.60, 0.52, 0.52), {}, 1.0), "line": _c("f6f0e2", Color(0.70, 0.66, 0.78), {}, 0.9), "turns": _c("f6f0e2", Color(0.70, 0.66, 0.78), {}, 0.9), "shirt": _c("ff7d4a", Color(0.72, 0.44, 0.54), {}, 1.3), "flower": _c("fff2d8", Color(0.76, 0.66, 0.72), {"rim": 0.0}, 0.0), "sock": _c("fffaf0", Color(0.70, 0.68, 0.86), {}, 1.2), "hoop": _c("e23d5a", Color(0.64, 0.38, 0.56), {"rim": 0.0}, 0.0),
				"towel": _c("4fc3d6", Color(0.48, 0.58, 0.80), {}, 1.3), "check": _c("fffaf0", Color(0.72, 0.74, 0.90), {"rim": 0.0}, 0.0), "shorts": _c("3a5fc0", Color(0.46, 0.46, 0.76), {}, 1.3), "side": _c("ffd24a", Color(0.76, 0.56, 0.46), {"rim": 0.0}, 0.0), "peg": peg, "peg_b": peg, "drop": _c("8fe0f4", Color(0.62, 0.76, 0.92), {"gloss": 1.0}, 0.7),
				"apron": _c("5a9fe0", Color(0.48, 0.54, 0.82), {}, 1.3), "hem": _c("fffaf0", Color(0.72, 0.74, 0.90), {"rim": 0.0}, 0.0), "strap": _c("fffaf0", Color(0.72, 0.74, 0.90), {}, 0.9), "pocket": _c("3f7fc4", Color(0.46, 0.50, 0.78), {}, 1.0), "scarf": _c("ffc93e", Color(0.76, 0.54, 0.46), {}, 1.5), "scarf_b": _c("ffc93e", Color(0.76, 0.54, 0.46), {}, 1.2), "soap": _c("ff9ec0", Color(0.78, 0.56, 0.76), {"gloss": 0.7}, 1.1), "foam": suds, "bubble": Looks.shader("glass.gdshader", {"tint": Color(0.80, 0.95, 1.0, 0.22), "ink": Color("4a86a8")})}
		"bottlenewt":
			var coral := _c("ff7b6b", Color(0.72, 0.44, 0.62), {}, 1.3)
			var bone := _c("fff6e2", Color(0.72, 0.66, 0.78), {"gloss": 0.5}, 0.9)
			return {
				"skin": _c("2fa39c", Color(0.42, 0.48, 0.70), {}, 1.9), "belly": _c("fbeccb", Color(0.70, 0.66, 0.80), {"rim": 0.0}, 0.0), "bar": _c("e2c596", Color(0.68, 0.60, 0.74), {"rim": 0.0}, 0.0), "stripe": _c("1d6f7c", Color(0.42, 0.46, 0.68), {"rim": 0.0}, 0.0), "spot": _c("7fe0c4", Color(0.48, 0.56, 0.72), {"rim": 0.0}, 0.0),
				"glass": Looks.shader("glass.gdshader", {"tint": Color(0.80, 0.97, 1.0, 0.16), "ink": Color("24405e")}), "water": Looks.shader("glass.gdshader", {"tint": Color(0.20, 0.74, 0.90, 0.60), "ink": Color("2a8fa8"), "shine": 0.0}), "tonic": Looks.shader("glass.gdshader", {"tint": Color(0.30, 0.86, 0.62, 0.60), "ink": Color("2f9c74"), "shine": 0.0}), "cork": _c("c99a62", Color(0.66, 0.50, 0.56), {}, 1.1),
				"fish": _c("ff8a3c", Color(0.76, 0.52, 0.50), {}, 0.8), "scroll": _c("fff0cc", Color(0.74, 0.66, 0.74), {}, 0.8), "tie": _c("e0423c", Color(0.62, 0.40, 0.56), {}, 0.0), "star": _c("ffb23c", Color(0.76, 0.52, 0.50), {}, 0.7),
				"web": coral, "spike": coral, "fin": coral, "gill": coral, "teeth": bone, "claw": bone, "nostril": _c("124650", Color(0.5, 0.5, 0.7), {"rim": 0.0}, 0.0)}
		"cobblekit": return {
			"stone": _c("d6cfc0", Color(0.62, 0.58, 0.74), {}, 1.8), "ear": _c("d6cfc0", Color(0.62, 0.58, 0.74), {}, 1.6), "tail_a": _c("c2b9a8", Color(0.60, 0.56, 0.72)), "tail_b": _c("c2b9a8", Color(0.60, 0.56, 0.72)), "carved": _c("8f8698", Color(0.60, 0.56, 0.74), {"rim": 0.0}, 0.0), "toes": _c("7d7486", Color(0.60, 0.56, 0.74), {"rim": 0.0}, 0.0),
			"china": _c("fffaf2", Color(0.68, 0.68, 0.88), {"gloss": 0.9, "rim": 0.45}, 1.8), "ear_c": _c("fffaf2", Color(0.68, 0.68, 0.88), {"gloss": 0.9}, 1.6), "joint": _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.9, "rim": 0.0}, 0.0), "patch": _c("f08a3c", Color(0.72, 0.48, 0.54), {"gloss": 0.8, "rim": 0.0}, 0.0), "ink": _c("3a3448", Color(0.56, 0.52, 0.72), {"gloss": 0.8, "rim": 0.0}, 0.0), "pad": _c("ff9aa8", Color(0.78, 0.58, 0.70), {}, 0.0), "nail": _c("d8433c", Color(0.6, 0.4, 0.5), {}, 0.0), "whisker": _c("ffc94a", Color(0.78, 0.56, 0.44), {}, 0.0),
			"koban": _c("ffcf4e", Color(0.76, 0.54, 0.44), {"gloss": 1.0}, 1.4), "stamp": _c("a8641c", Color(0.70, 0.50, 0.46), {"rim": 0.0}, 0.0), "ribbon": _c("d8433c", Color(0.60, 0.38, 0.54), {}, 1.1),
			"gold": _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.8, "rim": 0.0}, 0.0), "moss": _c("7fb14a", Color(0.48, 0.60, 0.62), {"rim": 0.15}, 1.2), "stem": _c("5f9e3c", Color(0.5, 0.6, 0.6), {}, 0.8), "petal": _c("ffb3c8", Color(0.78, 0.62, 0.78), {}, 0.9), "pollen": _c("ffd84a", Color(0.8, 0.6, 0.5), {}, 0.0), "inner": _c("e8554a", Color(0.66, 0.44, 0.58), {"rim": 0.0}, 0.0), "collar": _c("d8433c", Color(0.60, 0.38, 0.54)), "bell": _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.9}, 1.0), "nose": _c("e08a8a", Color(0.70, 0.52, 0.62), {}, 0.0)}
		"lamperon":
			var lamp := Looks.shader("glow.gdshader", {"tint": Color("ffdf7a")})
			glowing = [lamp]
			var iron := _c("3a4258", Color(0.56, 0.56, 0.76), {"gloss": 0.5}, 1.2)
			var stain := func(c: String) -> ShaderMaterial: return _c(c, Color(0.80, 0.74, 0.90), {"gloss": 0.7, "rim": 0.6, "bias": 0.25}, 0.0)
			return {
				"lead": iron, "lantern": iron, "amber": stain.call("ffb43c"), "teal": stain.call("2fc4b4"), "rose": stain.call("f0567e"), "eyes": lamp, "wick": lamp,
				"feather": _c("4f79a8", Color(0.48, 0.50, 0.76), {}, 1.7), "wing": _c("35598a", Color(0.48, 0.50, 0.76), {}, 1.6), "quill": _c("243a63", Color(0.54, 0.54, 0.78), {}, 1.3), "plume": _c("f7efdc", Color(0.70, 0.66, 0.82), {}, 1.0), "beak": _c("f0a63c", Color(0.70, 0.50, 0.52), {"gloss": 0.6}, 1.2),
				"leg": iron, "iron": iron, "collar": _c("e9b44c", Color(0.66, 0.48, 0.50), {"gloss": 0.7}, 1.0), "pane": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.86, 0.45, 0.42), "ink": Color("5a3a2a")}), "lamp": lamp}
		"basinback":
			var hide := _c("3f8f86", Color(0.42, 0.46, 0.70), {"gloss": 0.1, "rim": 0.45}, 2.0)
			var speck := _c("6fc0a4", Color(0.46, 0.54, 0.72), {"rim": 0.0}, 0.0)
			var ridge := _c("23565e", Color(0.44, 0.46, 0.70), {"gloss": 0.4, "rim": 0.4}, 1.3)
			var ivory := _c("fbeccb", Color(0.66, 0.54, 0.68), {"gloss": 0.5}, 1.1)
			var stone := _c("eadfca", Color(0.60, 0.56, 0.76), {}, 1.9)
			var tile := _c("fdfbf4", Color(0.62, 0.66, 0.88), {"gloss": 0.9, "rim": 0.4}, 0.0)
			var cobalt := _c("2456b8", Color(0.46, 0.44, 0.76), {"gloss": 0.9, "rim": 0.0}, 0.0)
			var bronze := _c("dc9a3c", Color(0.62, 0.44, 0.52), {"gloss": 0.9, "rim": 0.4}, 1.2)
			var hemp := _c("f0c46a", Color(0.66, 0.50, 0.56), {}, 1.0)
			var green := _c("86b548", Color(0.44, 0.56, 0.62), {"rim": 0.15}, 1.4)
			return {
				"skin": hide, "skin_b": hide, "skin_c": hide, "skin_d": hide, "skin_e": hide, "speck": speck, "speck_b": speck, "speck_c": speck, "belly": _c("f3d9a4", Color(0.68, 0.54, 0.66), {"rim": 0.0}, 0.0), "scale": ridge, "crown": ridge, "beak": _c("f0b24a", Color(0.68, 0.48, 0.54), {"gloss": 0.6}, 1.2), "grim": _c("16303a", Color(0.5, 0.5, 0.7), {"rim": 0.0}, 0.0), "nares": _c("5a3420", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0), "tusk": ivory, "horn": ivory, "claw": ivory, "claw_b": ivory, "claw_c": ivory,
				"shell": stone, "stump": stone, "basin": stone, "drum": stone, "tile": tile, "tile_b": tile, "tile_c": tile, "glaze": cobalt, "glaze_b": cobalt, "glaze_c": cobalt, "fish": bronze, "hoop": bronze, "pipe": bronze, "bolt": bronze, "wrap": _c("8a4a3a", Color(0.58, 0.42, 0.56), {}, 0.9), "rope": hemp, "rope_b": hemp, "trim": hemp, "cloth": _c("d8432f", Color(0.60, 0.36, 0.54), {}, 1.6), "crest": tile, "wheel": _c("e8503a", Color(0.62, 0.38, 0.54), {"gloss": 0.9}, 1.1),
				"moss": green, "moss_b": green, "vine": _c("4f8a42", Color(0.44, 0.54, 0.64), {}, 0.7), "leaf": green, "pad": _c("5a9a4c", Color(0.44, 0.56, 0.66), {"gloss": 0.5}, 1.0), "petal": _c("ff9ec4", Color(0.80, 0.56, 0.78), {}, 1.0), "pollen": _c("ffd84a", Color(0.8, 0.6, 0.5), {}, 0.0),
				"water": _c("5cc8dc", Color(0.60, 0.72, 0.84), {"gloss": 0.6}, 0.0), "falls": _c("d8f7fb", Color(0.70, 0.80, 0.90), {"gloss": 0.4}, 0.0)}
		"beakerbill":
			var acid := Looks.shader("glow.gdshader", {"tint": Color("7dff4a")})
			glowing = [acid]
			var linen := _c("fbfaf6", Color(0.66, 0.68, 0.86), {}, 1.6)
			return {
				"feather": _c("9aa9cf", Color(0.54, 0.54, 0.78), {}, 1.8), "wing": linen, "coat": linen, "lapel": linen, "collar": linen, "pocket": linen, "glove": _c("f05a8c", Color(0.66, 0.42, 0.66), {"gloss": 0.8}, 1.4), "leg": _c("f08a4a", Color(0.70, 0.48, 0.56), {}, 1.3), "button": _c("3a3a58", Color(0.6, 0.5, 0.7), {}, 0.0),
				"tube_a": acid, "tube_b": _c("ff5aa0", Color(0.74, 0.5, 0.7), {"gloss": 0.9}, 0.8), "tube_c": _c("48c8ff", Color(0.6, 0.6, 0.8), {"gloss": 0.9}, 0.8), "nares": _c("8a4a2a", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0), "rim": _c("e88f2c", Color(0.70, 0.48, 0.52), {"gloss": 0.5}, 1.1), "bill": _c("f5a83c", Color(0.72, 0.50, 0.52), {"gloss": 0.6}, 1.5), "flask": Looks.shader("glass.gdshader", {"tint": Color(0.86, 1.0, 0.92, 0.20), "ink": Color("2c4a4a")}), "brew": _c("6fe04a", Color(0.42, 0.66, 0.62), {"gloss": 0.7}, 0.0), "mark": _c("fffaf0", Color(0.8, 0.8, 0.9), {"rim": 0.0}, 0.0), "bubble": _c("d8ff9a", Color(0.7, 0.86, 0.7), {"gloss": 0.9}, 0.6)}
		"bellopus": return {
			"skin": _c("f58a7c", Color(0.70, 0.46, 0.66), {}, 1.4), "arms": _c("f27c74", Color(0.68, 0.44, 0.66), {}, 1.7), "cups": _c("ffd9c4", Color(0.74, 0.58, 0.72), {"rim": 0.0}, 0.6), "helmet": _c("e2a548", Color(0.60, 0.44, 0.54), {"gloss": 0.7, "rim": 0.45}, 1.8), "brass": _c("c4803a", Color(0.58, 0.42, 0.54), {"gloss": 0.8}, 1.3), "plate": _c("d6953f", Color(0.60, 0.44, 0.54), {"gloss": 0.6}, 1.5),
			"bolt": _c("ffd77a", Color(0.74, 0.54, 0.50), {"gloss": 0.9}, 0.8), "bars": _c("8a5636", Color(0.58, 0.44, 0.56), {}, 0.6), "patina": _c("6fbfa8", Color(0.50, 0.56, 0.72), {"rim": 0.0}, 0.0), "hose": _c("4a5470", Color(0.54, 0.52, 0.74), {"gloss": 0.4}, 1.4), "nozzle": _c("ffd77a", Color(0.74, 0.54, 0.50), {"gloss": 0.9}, 1.1), "pane": Looks.shader("glass.gdshader", {"tint": Color(0.72, 0.95, 1.0, 0.13), "ink": Color("6a3f26")})}
		"barbotter":
			var hot := Looks.shader("glow.gdshader", {"tint": Color("ff7a2e")})
			glowing = [hot]
			var enamel := _c("e2503a", Color(0.60, 0.38, 0.52), {"gloss": 0.9, "rim": 0.45}, 1.8)
			var pelt := _c("a5694a", Color(0.60, 0.46, 0.60), {}, 1.7)
			var chrome := _c("d6d9de", steel, {"gloss": 0.8}, 1.0)
			return {
				"fur": pelt, "arm": pelt, "foot": pelt, "tail": pelt, "muzzle": _c("ffeeda", Color(0.72, 0.64, 0.78), {"rim": 0.0}, 0.6), "bib": _c("f7dfc2", Color(0.70, 0.60, 0.74), {"rim": 0.0}, 0.0), "inner": _c("f2a9a0", Color(0.74, 0.58, 0.68), {}, 0.0), "nose": _c("4a2c34", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "smile": _c("4a2c34", Color(0.6, 0.5, 0.7), {}, 0.0), "whisker": _c("5a3a3c", Color(0.6, 0.5, 0.6), {}, 0.0),
				"bowl": enamel, "lid": enamel, "steel": chrome, "lidrim": chrome, "grate": _c("8a8fa0", steel, {}, 0.5), "coal": _c("4a4450", Color(0.62, 0.52, 0.70), {}, 0.7), "ember": hot, "vent": _c("4a1c24", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0), "knob": _c("8a5636", Color(0.60, 0.46, 0.56), {}, 1.1),
				"stick": _c("d8b27a", Color(0.66, 0.54, 0.62), {}, 0.8), "shrimp": _c("ff9a78", Color(0.76, 0.54, 0.62), {}, 1.0), "pepper": _c("7cc45a", Color(0.5, 0.6, 0.6), {"gloss": 0.6}, 1.0), "corn": _c("ffd24a", Color(0.78, 0.58, 0.46), {}, 1.0)}
		"boilpup":
			var hot := Looks.shader("glow.gdshader", {"tint": Color("ff8a34")})
			glowing = [hot]
			var brass := _c("e6a83e", Color(0.62, 0.46, 0.50), {"gloss": 0.9}, 1.3)
			var puff := _c("f4ece8", Color(0.74, 0.68, 0.80), {"rim": 0.1}, 1.3)
			return {
				"fur": _c("424a68", Color(0.48, 0.46, 0.70), {"gloss": 0.35}, 1.9), "hull": _c("d8433c", Color(0.58, 0.38, 0.54), {"rim": 0.0}, 0.0), "stripe": _c("fff2dc", Color(0.68, 0.62, 0.78), {"rim": 0.0}, 0.0), "mask": _c("fbead4", Color(0.70, 0.62, 0.76), {"rim": 0.0}, 0.0), "nose": _c("241e30", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "smile": _c("2e2436", Color(0.6, 0.5, 0.7), {"rim": 0.0}, 0.0), "tusk": _c("fffaf0", Color(0.72, 0.68, 0.82), {}, 0.9), "whisker": _c("2e2436", Color(0.6, 0.5, 0.6), {}, 0.0), "whistle": brass,
				"door": brass, "coal": hot, "wheel": _c("d8433c", Color(0.58, 0.38, 0.54), {"gloss": 0.5}, 1.2), "paddle": _c("f3dcb0", Color(0.66, 0.54, 0.64), {}, 1.2), "cover": brass, "axle": _c("3a3a4c", Color(0.54, 0.50, 0.70), {}, 1.0), "stud": _c("ffe08a", Color(0.76, 0.58, 0.50), {"gloss": 0.9}, 0.7),
				"funnel": _c("d8433c", Color(0.58, 0.38, 0.54), {"gloss": 0.7, "rim": 0.4}, 1.6), "band": _c("fff2dc", Color(0.68, 0.62, 0.78), {"rim": 0.0}, 0.0), "top": _c("2c2a3a", Color(0.56, 0.50, 0.70), {"gloss": 0.5}, 1.3), "foot": brass, "glow": hot, "smoke_0": puff, "smoke_1": puff, "smoke_2": puff, "smoke_3": puff}
		"kilnip", "delfang":
			var china := species == "delfang"
			var ember := Looks.shader("glow.gdshader", {"tint": Color("ff7a1f")})
			glowing = [ember]
			var blaze := Looks.shader("blaze.gdshader", {"deep": Color("2f5cff"), "mid": Color("4fc4ff"), "hot": Color("e6ffff")}) if china else Looks.shader("blaze.gdshader")
			var coal := _c("f6f3ee", Color(0.62, 0.66, 0.88), {"gloss": 0.9, "rim": 0.4}, 1.9) if china else _c("2c2430", Color(0.50, 0.38, 0.58), {"gloss": 0.35, "rim": 0.5}, 2.0)
			var gold := _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.9, "rim": 0.0}, 0.0)
			var ink := _c("2448b8" if china else "8a3a2c", Color(0.58, 0.40, 0.56), {"rim": 0.0}, 0.0)
			return {"coal": coal, "ember": ember, "gold": gold, "blaze": blaze, "blaze_b": blaze, "blaze_c": blaze, "blaze_h": blaze, "pot": _c("e08a54", Color(0.62, 0.42, 0.58), {"gloss": 0.3}, 1.6), "pot_b": _c("1f8a8c", Color(0.42, 0.46, 0.70), {"gloss": 1.0, "rim": 0.45}, 1.4), "pot_c": ink,
				"cream": _c("fff0d4", Color(0.72, 0.60, 0.72), {}, 1.2), "cream_b": _c("f3d9b4", Color(0.68, 0.56, 0.66), {"rim": 0.0}, 0.0), "pattern": gold, "pattern_c": ink, "pattern_d": ink, "claw": gold if china else _c("ffb45a", Color(0.70, 0.46, 0.52), {"gloss": 0.6}, 0.8),
				"nose": _c("120c14", Color(0.5, 0.4, 0.6), {"gloss": 0.9}, 0.0), "horn": gold, "shard": _c("2a4fc0", Color(0.44, 0.42, 0.72), {"gloss": 1.0}, 1.1)}
		"mapinguard":
			var ember := Looks.shader("glow.gdshader", {"tint": Color("ff7a2a")})
			glowing = [ember]
			var fire := Looks.shader("blaze.gdshader")
			var pelt := _c("a0653f", Color(0.56, 0.40, 0.56), {"rim": 0.35}, 2.6)
			var claw := _c("f4e6c8", Color(0.66, 0.54, 0.66), {"gloss": 0.5}, 1.5)
			var iron := _c("454a62", Color(0.50, 0.46, 0.70), {"gloss": 0.5, "rim": 0.4}, 1.8)
			var brass := _c("f0b040", Color(0.68, 0.48, 0.48), {"gloss": 0.9}, 1.1)
			var wool := _c("1f6a5c", Color(0.42, 0.44, 0.68), {}, 2.0)
			var soot := _c("3a3040", Color(0.52, 0.44, 0.64), {}, 1.0)
			var steam := _c("fff6ea", Color(0.76, 0.70, 0.84), {"rim": 0.1}, 1.4)
			return {"fur": pelt, "fur_b": pelt, "fur_c": pelt, "fur_d": pelt, "fur_e": pelt, "claw": claw, "claw_b": claw, "claw_c": claw, "mask": _c("f6deb4", Color(0.70, 0.56, 0.68), {"rim": 0.0}, 0.0), "stripe": _c("704230", Color(0.56, 0.40, 0.56), {"rim": 0.0}, 0.0), "orb": _c("fff6e6", Color(0.80, 0.72, 0.82), {"rim": 0.0, "receive": 0.0}, 0.0), "iris": _c("0f4a52", Color(0.6, 0.6, 0.8), {"rim": 0.0, "receive": 0.0}, 0.0), "iris_b": _c("1b8f90", Color(0.66, 0.70, 0.86), {"rim": 0.0, "receive": 0.0}, 0.0), "iris_c": _c("6fe0c0", Color(0.70, 0.76, 0.88), {"rim": 0.0, "receive": 0.0}, 0.0), "pupil": _c("10181f", Color(0.6, 0.6, 0.8), {"rim": 0.0}, 0.0), "glint": Looks.shader("glow.gdshader", {"tint": Color("ffffff"), "power": 1.0}), "lid": pelt, "lid_b": pelt, "lash": _c("2c1a22", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0), "lash_b": _c("2c1a22", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0), "nose": _c("3a2230", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.8), "grin": _c("4a2a30", Color(0.6, 0.5, 0.6), {"rim": 0.0}, 0.0),
				"throat": _c("5a1a24", Color(0.60, 0.34, 0.44), {"rim": 0.0, "receive": 0.0}, 0.0), "rim": iron, "rivet": brass, "tooth": _c("fff4dc", Color(0.76, 0.62, 0.66), {"gloss": 0.4, "receive": 0.0}, 1.2), "coal": soot, "coal_b": soot, "ember": ember, "ember_b": ember, "blaze": fire, "blaze_b": fire, "door": iron, "hinge": iron, "bolt": brass,
				"vest": wool, "piping": _c("eaa63a", Color(0.66, 0.46, 0.50), {"rim": 0.0}, 0.8), "crest": _c("eaa63a", Color(0.66, 0.46, 0.50), {"rim": 0.0}, 0.0), "button": brass, "scarf": _c("dc3f35", Color(0.60, 0.36, 0.54), {}, 1.7), "hat": wool, "band": brass, "visor": _c("2a2838", Color(0.50, 0.46, 0.68), {"gloss": 0.9}, 1.3), "badge": brass, "case": brass, "dial": _c("fffaf0", Color(0.76, 0.70, 0.84), {"rim": 0.0}, 0.0), "hand": _c("2c2430", Color(0.5, 0.5, 0.6), {"rim": 0.0}, 0.0),
				"shaft": _c("b9804e", Color(0.60, 0.46, 0.56), {}, 1.4), "blade": iron, "stack": iron, "hoop": brass, "moss": _c("86ab48", Color(0.48, 0.56, 0.60), {"rim": 0.0}, 1.0), "twig": _c("6a4a44", Color(0.54, 0.44, 0.60), {}, 1.3), "leaf": _c("e8502c", Color(0.70, 0.40, 0.50), {}, 1.7), "shroom": _c("f2a63c", Color(0.72, 0.50, 0.50), {"gloss": 0.5}, 1.2), "stem": claw, "smoke_0": steam, "smoke_1": steam, "smoke_2": steam, "smoke_3": steam}
		"pharnacle":
			var lit := Looks.shader("glow.gdshader", {"tint": Color("ffe07a")})
			glowing = [lit]
			var hide := _c("3f7fb0", Color(0.44, 0.44, 0.72), {"gloss": 0.35, "rim": 0.45}, 3.0)
			var tip := _c("ff8a5c", Color(0.72, 0.44, 0.60), {"gloss": 0.5}, 1.6)
			var foam := _c("eefaf4", Color(0.62, 0.72, 0.88), {"rim": 0.3}, 2.0)
			var copper := _c("4fae98", Color(0.44, 0.52, 0.72), {"gloss": 0.7, "rim": 0.4}, 2.0)
			var shellwhite := _c("efe6d8", Color(0.62, 0.58, 0.76), {}, 1.4)
			var hollow := _c("4a4260", Color(0.5, 0.46, 0.7), {"rim": 0.0}, 0.0)
			var brass := _c("e3a640", Color(0.62, 0.44, 0.50), {"gloss": 1.0}, 1.4)
			return {"skin": hide, "skin_b": hide, "skin_c": hide, "skin_d": hide, "skin_e": hide, "skin_f": hide, "ball": hide, "spot": _c("8fd0dc", Color(0.56, 0.60, 0.80), {"rim": 0.0}, 0.0), "belly": _c("f2dcc0", Color(0.68, 0.56, 0.72), {"rim": 0.0}, 0.0), "band": _c("f6e3c4", Color(0.68, 0.58, 0.72), {"rim": 0.0}, 0.0), "toe": tip, "toe_b": tip, "toe_c": tip, "tooth": shellwhite, "tooth_b": shellwhite,
				"lamp": brass, "wick": lit, "foam": foam, "foam_b": foam, "foam_c": foam, "feel": tip, "wall": _c("fbf5e8", Color(0.62, 0.62, 0.84), {}, 2.6), "stripe": _c("d8402f", Color(0.58, 0.36, 0.56), {"rim": 0.0}, 0.0), "brick": _c("b9654a", Color(0.58, 0.42, 0.60), {}, 1.0), "mortar": _c("6e5560", Color(0.52, 0.46, 0.68), {"rim": 0.0}, 0.0), "rock": _c("6f7690", Color(0.50, 0.48, 0.72), {}, 2.4),
				"deck": _c("3a4664", Color(0.50, 0.48, 0.74), {"gloss": 0.4}, 1.8), "rail": _c("3a4664", Color(0.50, 0.48, 0.74), {"gloss": 0.4}, 1.1), "frame": _c("3a4664", Color(0.50, 0.48, 0.74), {"gloss": 0.4}, 1.1), "glass": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.92, 0.62, 0.22)}), "beam": lit, "roof": copper, "vane": brass, "pane": lit, "sill": _c("fff8ea", Color(0.66, 0.62, 0.82), {}, 1.3), "door": _c("2f7f86", Color(0.46, 0.48, 0.70), {}, 1.4), "jamb": _c("fff8ea", Color(0.66, 0.62, 0.82), {}, 1.4), "knob": brass,
				"barn": shellwhite, "barn_b": hollow, "barn_c": shellwhite, "barn_d": hollow, "weed": _c("4f9a4a", Color(0.44, 0.56, 0.66), {"gloss": 0.3}, 1.6), "coral": _c("ff7f8e", Color(0.72, 0.46, 0.68), {}, 1.6), "ring": _c("fff4e4", Color(0.68, 0.62, 0.80), {}, 1.4), "ring_b": _c("ff6a35", Color(0.66, 0.42, 0.58), {"rim": 0.0}, 0.0)}
		"candelhart":
			var lit := Looks.shader("glow.gdshader", {"tint": Color("ffd86a")})
			glowing = [lit]
			var brass := _c("e3a640", Color(0.62, 0.44, 0.50), {"gloss": 1.0}, 1.2)
			var velvet := _c("9c1f3c", Color(0.54, 0.34, 0.56), {"rim": 0.4}, 1.7)
			return {"hide": _c("332a52", Color(0.46, 0.40, 0.68), {"rim": 0.5}, 1.9), "chest": _c("efe2ee", Color(0.66, 0.58, 0.80), {}, 1.2), "ear": _c("332a52", Color(0.46, 0.40, 0.68), {"rim": 0.5}, 1.3), "inner": _c("c77a92", Color(0.66, 0.48, 0.68), {"rim": 0.0}, 0.0), "nose": _c("140f22", Color(0.5, 0.4, 0.6), {"gloss": 0.9}, 0.0), "brass": brass, "hoof": brass, "inlay": _c("ffcf62", Color(0.74, 0.54, 0.48), {"rim": 0.0}, 0.0), "wax": _c("fff8ea", Color(0.74, 0.66, 0.80), {}, 1.0), "flame": Looks.shader("blaze.gdshader", {"deep": Color("ff9a2a"), "mid": Color("ffd04a"), "hot": Color("fff6c8")}),
				"gem": _c("dff4ff", Color(0.60, 0.64, 0.98), {"gloss": 1.0, "rim": 0.7}, 0.9), "gem_b": _c("e2c4ff", Color(0.64, 0.54, 0.92), {"gloss": 1.0, "rim": 0.7}, 0.9), "drop": _c("dff4ff", Color(0.60, 0.64, 0.98), {"gloss": 1.0, "rim": 0.7}, 0.9), "velvet": velvet, "swag": _c("c42f4c", Color(0.58, 0.36, 0.56), {"rim": 0.4}, 1.5), "fringe": _c("ffce5a", Color(0.72, 0.52, 0.48), {"gloss": 0.5}, 0.9), "spot": lit}
		"reeleon":
			var beam := Looks.shader("glow.gdshader", {"tint": Color("fff0a8")})
			glowing = [beam]
			var tin := _c("c4ccda", steel, {"gloss": 0.8}, 1.3)
			var celluloid := _c("2a2132", Color(0.50, 0.42, 0.66), {"gloss": 0.7}, 1.0)
			var skin := _c("2f9e88", Color(0.44, 0.50, 0.72), {"gloss": 0.35, "rim": 0.4}, 1.8)
			var band := _c("ff8f3c", Color(0.70, 0.46, 0.58), {"rim": 0.0}, 0.0)
			var cream := _c("ffeccb", Color(0.72, 0.62, 0.74), {"rim": 0.0}, 0.0)
			var red := _c("c22a3c", Color(0.56, 0.34, 0.56), {"rim": 0.35}, 1.6)
			var gold := _c("ffc94e", Color(0.74, 0.52, 0.48), {"gloss": 0.9}, 0.8)
			var board := _c("20202c", Color(0.50, 0.46, 0.68), {"gloss": 0.4}, 1.3)
			var chalk := _c("fbf6ea", Color(0.70, 0.66, 0.80), {"rim": 0.0}, 0.0)
			return {"skin": skin, "skin_b": skin, "skin_c": skin, "skin_d": skin, "band": band, "band_b": band, "band_c": band, "throat": cream, "belly": cream, "turret": _c("1f7a74", Color(0.44, 0.46, 0.70), {}, 0.9), "lip": _c("14403f", Color(0.5, 0.4, 0.6), {"rim": 0.0}, 0.0), "claw": _c("ffe9c8", Color(0.70, 0.60, 0.72), {}, 0.8),
				"jacket": red, "sleeve": red, "shirt": _c("fffaf0", Color(0.70, 0.68, 0.86), {}, 0.9), "trim": gold, "button": gold, "cuff": gold, "pad": gold, "bow": _c("241f30", Color(0.50, 0.44, 0.68), {"gloss": 0.6}, 0.9),
				"tub": _c("fff8ec", Color(0.72, 0.66, 0.80), {}, 1.1), "tub_s": _c("e23b42", Color(0.60, 0.38, 0.56), {"rim": 0.0}, 0.0), "corn": _c("ffe9a0", Color(0.78, 0.62, 0.62), {}, 0.9), "torch": _c("3a3a4c", Color(0.54, 0.50, 0.70), {"gloss": 0.7}, 1.1), "torch_b": gold, "lens": beam,
				"stick": board, "stick_b": board, "stripe": chalk, "stripe_b": chalk, "bolt": gold, "reel": tin, "hub": _c("e03a3e", Color(0.60, 0.38, 0.56), {"gloss": 0.6}, 0.9), "film": celluloid, "film_b": celluloid, "hole": _c("fff6e0", Color(0.74, 0.68, 0.80), {"rim": 0.0}, 0.0), "frame": _c("ffb45e", Color(0.76, 0.56, 0.60), {"rim": 0.0}, 0.0)}
		"filamoth":
			var tube := func(c: String) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(c)})
			glowing = [tube.call("2ee6ff"), tube.call("ff3fa4"), tube.call("ffe14a")]
			var iron := _c("4a4668", Color(0.54, 0.50, 0.76), {"gloss": 0.6}, 1.2)
			return {"fur": _c("3a2f6b", Color(0.46, 0.40, 0.72), {"rim": 0.55}, 1.7), "torso": _c("2c2454", Color(0.46, 0.40, 0.72), {}, 1.4), "ruff": _c("6a4fb0", Color(0.50, 0.42, 0.74), {"rim": 0.5}, 1.5), "belly": _c("2c2454", Color(0.46, 0.40, 0.72), {}, 1.4), "tube_a": glowing[0], "tube_b": glowing[1], "tube_c": glowing[2], "tube_d": glowing[1], "tube_e": glowing[0], "board": _c("1f1a3e", Color(0.50, 0.46, 0.76), {"gloss": 0.8}, 1.2), "clip": iron, "cap": iron, "box": iron, "cord": _c("2a2640", Color(0.5, 0.46, 0.7), {}, 0.9), "plug": _c("e8e4f0", Color(0.66, 0.62, 0.82), {}, 0.9)}
		"lamperon_ruined":
			var red := Looks.shader("glow.gdshader", {"tint": Color("ff3b2e")})
			glowing = [red]
			var chrome := _c("dfe4ec", steel, {"gloss": 0.9}, 1.1)
			var dark := _c("33364a", Color(0.52, 0.50, 0.72), {"gloss": 0.5}, 1.3)
			var hull := _c("8b98ac", steel, {"gloss": 0.7}, 1.7)
			var ember := func(c: String) -> ShaderMaterial: return _c(c, Color(0.62, 0.50, 0.72), {"gloss": 0.7, "rim": 0.4}, 0.0)
			return {
				"frame": dark, "hull": hull, "bezel": _c("e6a83e", Color(0.62, 0.46, 0.50), {"gloss": 0.9}, 1.0), "core": red, "grille": dark, "rivet": chrome, "spine": hull, "wire": dark, "cable_a": _c("d8433c", Color(0.60, 0.40, 0.56), {"gloss": 0.5}, 0.9), "cable_b": _c("ffc23c", Color(0.70, 0.52, 0.50), {"gloss": 0.5}, 0.9),
				"skull": hull, "barrel": dark, "lens": _c("5a0f18", Color(0.6, 0.4, 0.6), {"gloss": 1.0, "rim": 0.6}, 0.0), "iris": red, "hood": _c("ffc23c", Color(0.70, 0.52, 0.50), {"gloss": 0.5}, 1.2), "bill": chrome, "hinge": dark, "iron": dark, "pane": _c("ff8a78", Color(0.8, 0.6, 0.7), {"gloss": 0.9}, 0.0), "lamp": red,
				"guard": _c("ffc23c", Color(0.70, 0.52, 0.50), {"gloss": 0.5}, 1.4), "stripe": _c("26283a", Color(0.5, 0.5, 0.7), {"rim": 0.0}, 0.0), "blade": chrome, "pivot": dark, "lead": dark, "amber": ember.call("a85a2c"), "teal": ember.call("2a6a78"), "rose": ember.call("8a2440"), "eyes": red,
				"sleeve": hull, "rod": chrome, "knee": _c("e6a83e", Color(0.62, 0.46, 0.50), {"gloss": 0.9}, 1.0), "foot": dark}
		"sodger_ruined":
			var deep := Looks.shader("glow.gdshader", {"tint": Color("58f0e0")})
			glowing = [deep]
			return {
				"skull": _c("b9ccc6", Color(0.52, 0.56, 0.74), {"gloss": 0.2}, 1.8), "coat": _c("35404f", Color(0.44, 0.46, 0.68), {"gloss": 0.3}, 1.8), "bib": _c("26303e", Color(0.46, 0.46, 0.68), {"rim": 0.0}, 0.0), "rib": _c("b9ccc6", Color(0.52, 0.56, 0.74), {"rim": 0.0}, 0.0), "ear": _c("232a38", Color(0.52, 0.50, 0.70), {}, 1.4), "inner": _c("4f7a80", Color(0.54, 0.56, 0.72), {}, 0.0),
				"mask": _c("1c2230", Color(0.54, 0.52, 0.72), {"rim": 0.0}, 0.0), "nose": _c("12141e", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "claws": _c("dfe8dc", Color(0.56, 0.58, 0.74), {}, 1.0), "soil": _c("2c2a34", Color(0.48, 0.46, 0.64), {"rim": 0.0}, 1.3), "turf": _c("1f3a36", Color(0.42, 0.50, 0.64), {"rim": 0.0}, 1.3),
				"blades": _c("3a6a58", Color(0.44, 0.54, 0.66), {"cloth": 0.9, "rim": 0.0, "bias": 0.1}, 0.0), "kelp": _c("2a4a42", Color(0.42, 0.50, 0.66), {"gloss": 0.5}, 1.3), "cloak": _c("1e4048", Color(0.40, 0.48, 0.66), {"gloss": 0.3}, 1.7), "lining": _c("12202c", Color(0.46, 0.50, 0.70), {"rim": 0.0}, 0.0), "cape": _c("2c5a5e", Color(0.40, 0.50, 0.68), {"gloss": 0.3}, 1.4), "hem": deep, "leafvein": _c("4a8a86", Color(0.44, 0.56, 0.70), {"rim": 0.0}, 0.0), "collar": _c("24453e", Color(0.42, 0.50, 0.66), {"rim": 0.15}, 1.3),
				"clasp": _c("7f8f86", Color(0.50, 0.52, 0.68), {"gloss": 0.5}, 1.1), "gem": deep, "bark": _c("3a3440", Color(0.48, 0.44, 0.62), {}, 1.5),
				"petal": deep, "pollen": _c("eafffa", Color(0.8, 0.8, 0.9), {}, 0.0), "shell": _c("d8dccf", Color(0.56, 0.56, 0.74), {}, 1.0)}
		"cobblekit_ruined":
			var arc := Looks.shader("glow.gdshader", {"tint": Color("b86cff")})
			var hot := Looks.shader("glow.gdshader", {"tint": Color("ffe95a")})
			glowing = [arc, hot]
			var slate := _c("5c566c", Color(0.50, 0.46, 0.68), {}, 1.7)
			var cuts := _c("35304a", Color(0.54, 0.50, 0.70), {"rim": 0.0}, 0.0)
			return {
				"stone": slate, "ear": slate, "tail_a": slate, "tail_b": slate, "shard": slate, "carved": cuts, "toes": cuts, "moss": _c("6e5a4a", Color(0.50, 0.46, 0.60), {"rim": 0.1}, 1.2), "inner": _c("8a5a7a", Color(0.58, 0.48, 0.68), {"rim": 0.0}, 0.0), "collar": _c("403a54", Color(0.52, 0.48, 0.70)), "bell": _c("8a7a5a", Color(0.58, 0.48, 0.54), {"gloss": 0.5}, 1.0), "nose": _c("2c2438", Color(0.6, 0.5, 0.7), {}, 0.0),
				"china": _c("26222f", Color(0.52, 0.46, 0.70), {"gloss": 1.0, "rim": 0.5}, 1.8), "ear_c": _c("26222f", Color(0.52, 0.46, 0.70), {"gloss": 0.9}, 1.6), "joint": arc, "ink": _c("14121c", Color(0.5, 0.46, 0.66), {"gloss": 0.9, "rim": 0.0}, 0.0), "koban": _c("8f8468", Color(0.56, 0.48, 0.56), {"gloss": 0.6}, 1.3), "stamp": _c("8a1f34", Color(0.6, 0.4, 0.5), {"rim": 0.0}, 0.0), "frame": _c("4a4660", Color(0.56, 0.52, 0.74), {}, 0.9), "mirror": _c("cfeaff", Color(0.56, 0.60, 0.92), {"gloss": 1.0, "rim": 0.6}, 0.0),
				"shoe": _c("8a5a48", Color(0.54, 0.42, 0.56), {"gloss": 0.5}, 1.1), "tag": _c("f4e6bc", Color(0.66, 0.58, 0.72), {"rim": 0.0}, 1.0), "hex": _c("c01f36", Color(0.62, 0.4, 0.5), {"rim": 0.0}, 0.0),
				"gold": arc, "crack": arc, "core": arc, "spark": hot}
		"parcoil":
			var red := _c("dc3f3a", Color(0.58, 0.38, 0.56), {"gloss": 0.8, "rim": 0.45}, 1.8)
			var leather := _c("9a5f36", Color(0.60, 0.46, 0.56), {"gloss": 0.3}, 1.3)
			return {
				"slug": _c("f2d79c", Color(0.70, 0.56, 0.68), {"gloss": 0.35}, 1.8), "foot": _c("d9a866", Color(0.66, 0.52, 0.62), {"rim": 0.0}, 0.0), "chest": _c("fff6e0", Color(0.72, 0.66, 0.76), {"rim": 0.0}, 0.0), "stalk": _c("f2d79c", Color(0.70, 0.56, 0.68), {}, 1.3), "tip": _c("e8895a", Color(0.68, 0.48, 0.60), {"gloss": 0.6}, 1.1),
				"box": red, "top": red, "base": _c("2c2a3e", Color(0.54, 0.50, 0.72), {"gloss": 0.5}, 1.3), "lip": _c("ffce5a", Color(0.74, 0.54, 0.48), {"gloss": 0.9}, 0.9), "dark": _c("2a1622", Color(0.6, 0.5, 0.7), {"rim": 0.0}, 0.0), "swirl": _c("fff3dc", Color(0.72, 0.64, 0.80), {"rim": 0.0}, 0.0),
				"paper": _c("fffaf0", Color(0.72, 0.70, 0.86), {"rim": 0.0}, 1.1), "fold": _c("b9a894", Color(0.72, 0.66, 0.80), {"rim": 0.0}, 0.0), "heart": _c("e8405a", Color(0.66, 0.42, 0.60), {"rim": 0.0}, 0.0), "hat": _c("2f5aa0", Color(0.46, 0.46, 0.74), {}, 1.5), "visor": _c("22345e", Color(0.50, 0.48, 0.72), {"gloss": 0.7}, 1.1), "badge": _c("ffce5a", Color(0.74, 0.54, 0.48), {"gloss": 0.9}, 0.6),
				"bag": leather, "flap": _c("b87542", Color(0.62, 0.48, 0.56), {}, 1.1), "strap": leather, "buckle": _c("ffce5a", Color(0.74, 0.54, 0.48), {"gloss": 0.9}, 0.6), "parcel": _c("d2a266", Color(0.64, 0.52, 0.62), {"rim": 0.1}, 1.5), "string": _c("4a7ac0", Color(0.5, 0.5, 0.76), {}, 0.7)}
		"boitawake":
			var fire := Looks.shader("blaze.gdshader")
			var hide := _c("4a2350", Color(0.52, 0.36, 0.62), {"gloss": 0.5, "rim": 0.5}, 1.9)
			return {
				"hide": Looks.shader("glass.gdshader", {"tint": Color(0.80, 0.22, 0.30, 0.42), "ink": Color("3a1838"), "shine": 0.8}), "hood": hide, "lid": hide, "belly": _c("ff9a4a", Color(0.76, 0.46, 0.52), {"rim": 0.0}, 0.0), "muzzle": _c("f3b56e", Color(0.72, 0.48, 0.56), {"rim": 0.0}, 0.0), "smile": _c("2a1026", Color(0.5, 0.4, 0.6), {"rim": 0.0}, 0.0), "nostril": _c("2a1026", Color(0.5, 0.4, 0.6), {"rim": 0.0}, 0.0), "fang": _c("fff8e6", Color(0.72, 0.66, 0.80), {}, 0.9), "horn": _c("f0dcb4", Color(0.66, 0.54, 0.64), {"gloss": 0.5}, 1.2),
				"cap": _c("3f7fc4", Color(0.46, 0.48, 0.74), {}, 1.6), "capstripe": _c("fff2dc", Color(0.68, 0.62, 0.78), {"rim": 0.0}, 0.0), "cuff": _c("fff6ea", Color(0.70, 0.66, 0.82), {}, 1.4), "blaze": fire, "blaze_b": fire, "blaze_c": fire, "blaze_d": fire,
				"orb": _c("fffaf0", Color(0.80, 0.70, 0.80), {"gloss": 0.9, "rim": 0.0}, 0.8), "iris_a": _c("2fb8c8", Color(0.5, 0.6, 0.8), {"gloss": 1.0, "rim": 0.0}, 0.0), "iris_b": _c("8fd048", Color(0.5, 0.66, 0.6), {"gloss": 1.0, "rim": 0.0}, 0.0), "iris_c": _c("ffc23c", Color(0.76, 0.56, 0.46), {"gloss": 1.0, "rim": 0.0}, 0.0), "pupil": _c("1c1020", Color(0.5, 0.4, 0.6), {"gloss": 1.0, "rim": 0.0}, 0.0),
				"pillow": _c("f7eee4", Color(0.68, 0.64, 0.82), {}, 1.8), "patch": _c("8fb4e0", Color(0.56, 0.58, 0.80), {"rim": 0.0}, 0.0), "piping": _c("3f7fc4", Color(0.46, 0.48, 0.74), {}, 1.0), "tassel": _c("ffc94a", Color(0.78, 0.56, 0.44), {}, 1.0)}
		"umisento":
			var sea := _c("4cc4e0", Color(0.48, 0.62, 0.84), {"gloss": 0.7}, 1.4)
			var spray := _c("f4feff", Color(0.70, 0.80, 0.92), {"rim": 0.2}, 0.8)
			var wood := _c("d9a066", Color(0.64, 0.48, 0.58), {}, 1.5)
			var brass := _c("e3a640", Color(0.62, 0.44, 0.50), {"gloss": 0.9}, 0.9)
			var star := Looks.shader("glow.gdshader", {"tint": Color("8ff0ff")})
			glowing = [star]
			return {
				"hide": _c("222a5c", Color(0.44, 0.38, 0.66), {"gloss": 0.15, "rim": 0.7}, 2.2), "star": star, "brow": star, "smile": star, "coat": _c("2f9c94", Color(0.44, 0.50, 0.72), {}, 1.8), "wave": _c("f4fbf4", Color(0.68, 0.72, 0.86), {"rim": 0.0}, 0.0), "lapel": _c("fbf5e6", Color(0.68, 0.64, 0.80), {}, 1.2), "bead": Looks.shader("glass.gdshader", {"tint": Color(0.52, 0.95, 0.70, 0.62), "ink": Color("1f5a4a")}), "net": _c("d8b27a", Color(0.66, 0.54, 0.62), {}, 0.0),
				"towel": _c("fffaf2", Color(0.70, 0.68, 0.86), {}, 1.5), "towel_b": _c("f0708c", Color(0.70, 0.48, 0.66), {"rim": 0.0}, 0.0), "curtain": _c("e0483c", Color(0.60, 0.38, 0.54), {}, 1.3), "rod": wood, "sign": _c("fff6e4", Color(0.72, 0.64, 0.76), {"rim": 0.0}, 0.0), "cup": wood, "hoop": brass, "handle": wood, "stream": sea, "gush": spray, "drop": sea,
				"tub": wood, "band": brass, "bath": sea, "foam": spray, "hull": _c("d8433c", Color(0.58, 0.38, 0.54), {}, 1.0), "mast": _c("6a4030", Color(0.58, 0.44, 0.56), {}, 0.6), "sail": _c("fff8ea", Color(0.70, 0.66, 0.82), {}, 0.9), "pool": sea, "lace": spray}
		"shenmira":
			var hair := _c("4b3a86", Color(0.48, 0.42, 0.72), {"gloss": 0.7, "rim": 0.5}, 1.5)
			var silk := _c("f7c6dc", Color(0.68, 0.56, 0.80), {}, 1.5)
			var gold := _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.9}, 0.8)
			var nacre := _c("fff4f2", Color(0.72, 0.68, 0.90), {"gloss": 1.0, "rim": 0.5}, 0.9)
			var skin := _c("d6ecf2", Color(0.66, 0.66, 0.88), {"rim": 0.3}, 1.2)
			var peep := Looks.shader("glow.gdshader", {"tint": Color("5ad0ff")})
			glowing = [peep]
			return {
				"shell": _c("3f8f98", Color(0.44, 0.48, 0.74), {"gloss": 0.4}, 2.2), "stripe": _c("8fd4c4", Color(0.50, 0.60, 0.80), {"rim": 0.0}, 0.0), "fan": _c("3f8f98", Color(0.44, 0.48, 0.74), {"gloss": 0.4}, 2.2), "arc": _c("8fd4c4", Color(0.50, 0.60, 0.80), {"rim": 0.0}, 0.0), "nacre": _c("ffd2dc", Color(0.74, 0.62, 0.86), {"gloss": 0.6, "rim": 0.5}, 0.0), "sheen": _c("ffeee6", Color(0.80, 0.72, 0.92), {"gloss": 0.8, "rim": 0.0}, 0.0), "hinge": _c("2c6470", Color(0.44, 0.44, 0.70), {}, 1.6),
				"frill": _c("f08aa6", Color(0.68, 0.46, 0.70), {"gloss": 0.5}, 1.3), "peep": peep, "robe": _c("6b4fb0", Color(0.50, 0.44, 0.76), {}, 1.5), "sash": _c("ff8a70", Color(0.72, 0.46, 0.60), {}, 1.0), "knot": _c("ff8a70", Color(0.72, 0.46, 0.60), {}, 1.0), "lapel": silk, "skin": skin, "hand": skin, "hair": hair, "fringe": hair, "loop": hair, "tie": _c("ff8a70", Color(0.72, 0.46, 0.60), {}, 0.9), "horn": _c("ff7a5c", Color(0.72, 0.44, 0.56), {"gloss": 0.5}, 0.9), "finear": _c("ff9a86", Color(0.72, 0.48, 0.64), {}, 1.0), "tail": _c("5cb8b0", Color(0.46, 0.52, 0.78), {"gloss": 0.5}, 1.6), "ring": _c("c8f0dc", Color(0.56, 0.64, 0.82), {"rim": 0.0}, 0.0), "ridge": _c("ff7a5c", Color(0.72, 0.44, 0.56), {}, 1.0), "plume": _c("ff7a5c", Color(0.72, 0.44, 0.56), {}, 1.1), "mark": _c("e8433c", Color(0.7, 0.4, 0.5), {"rim": 0.0}, 0.0), "earring": nacre,
				"sleeve": silk, "hem": _c("6b4fb0", Color(0.50, 0.44, 0.76), {"rim": 0.0}, 0.0), "pearl": nacre, "stand": gold, "pipe": _c("7a3a34", Color(0.58, 0.42, 0.56), {"gloss": 0.7}, 0.8), "metal": gold, "mist": _c("f2f4ff", Color(0.76, 0.76, 0.94), {"rim": 0.5}, 1.3), "bead": nacre,
				"house_a": _c("ffd98a", Color(0.78, 0.64, 0.72), {}, 0.8), "house_b": _c("8fd0f0", Color(0.62, 0.68, 0.88), {}, 0.8), "house_c": _c("fff4dc", Color(0.76, 0.70, 0.84), {}, 0.8), "roof": _c("f0703c", Color(0.70, 0.46, 0.58), {}, 0.8), "window": _c("35548a", Color(0.5, 0.5, 0.7), {"rim": 0.0}, 0.0)}
		"flukejaw":
			var blood := Looks.shader("glow.gdshader", {"tint": Color("ff2a3a")})
			glowing = [blood]
			var hide := _c("2b3150", Color(0.44, 0.40, 0.66), {"gloss": 0.35, "rim": 0.5}, 2.2)
			var bone := _c("f4ecdc", Color(0.62, 0.52, 0.72), {"gloss": 0.5}, 1.0)
			var satin := _c("ff7fb6", Color(0.80, 0.48, 0.76), {"gloss": 0.6, "rim": 0.45}, 1.6)
			return {
				"skin": hide, "jaw": hide, "ash": _c("7d86a8", Color(0.48, 0.46, 0.72), {"rim": 0.0}, 0.0), "chin": _c("7d86a8", Color(0.48, 0.46, 0.72), {"rim": 0.0}, 0.0), "gum": _c("7a1f3a", Color(0.52, 0.32, 0.54), {"rim": 0.0}, 0.0), "bed": _c("7a1f3a", Color(0.52, 0.32, 0.54), {"rim": 0.0}, 0.0), "throat": _c("2a0a1c", Color(0.5, 0.4, 0.6), {"rim": 0.0}, 0.0), "tongue": _c("b8344e", Color(0.58, 0.36, 0.56), {"gloss": 0.6}, 0.8),
				"teeth": bone, "fangs": bone, "eye": blood, "gill": blood, "scar": _c("8d93b4", Color(0.5, 0.48, 0.74), {"rim": 0.0}, 0.0), "spine": _c("161a30", Color(0.46, 0.42, 0.66), {"rim": 0.5}, 1.3), "shaft": _c("8a5f42", Color(0.56, 0.44, 0.58), {}, 1.1), "socket": _c("70707e", steel, {"gloss": 0.6}, 1.1), "cord": _c("cdb48a", Color(0.62, 0.54, 0.66), {}, 0.8),
				"sash": satin, "bow": satin, "tails": satin, "knot": _c("ff5c9c", Color(0.78, 0.44, 0.72), {"gloss": 0.6}, 1.4)}
		"ramophone":
			var brass := _c("f2b43c", Color(0.66, 0.48, 0.50), {"gloss": 0.9, "rim": 0.45}, 1.4)
			var fur := _c("704e50", Color(0.54, 0.44, 0.64), {"rim": 0.4}, 1.5)
			var fleece := _c("fff3df", Color(0.72, 0.64, 0.80), {}, 1.7)
			var hoof := _c("2f2836", Color(0.52, 0.46, 0.68), {"gloss": 0.7}, 1.2)
			return {"fur": fur, "arm": fur, "leg": fur, "ear": fur, "inner": _c("d98c88", Color(0.68, 0.48, 0.62), {"rim": 0.0}, 0.0), "nose": _c("2f2028", Color(0.6, 0.5, 0.7), {"gloss": 0.8}, 0.0), "wool": fleece, "wool_b": fleece, "wool_c": fleece, "wool_d": fleece, "case": _c("a4553a", Color(0.58, 0.40, 0.54), {"gloss": 0.5}, 1.6), "mould": _c("7c3a30", Color(0.54, 0.38, 0.54), {"gloss": 0.5}, 1.3), "panel": _c("7c3a30", Color(0.54, 0.38, 0.54), {"rim": 0.0}, 0.0),
				"horn": _c("d8b98a", Color(0.64, 0.52, 0.62), {}, 1.4), "ridge": _c("a87f5a", Color(0.60, 0.48, 0.60), {}, 0.8), "gold": brass, "gold_b": brass, "gold_c": brass, "gold_d": brass, "lining": _c("1f7f86", Color(0.42, 0.46, 0.70), {"gloss": 0.4}, 0.0), "ray": _c("ffd98a", Color(0.72, 0.56, 0.56), {"rim": 0.0}, 0.0), "record": _c("25222f", Color(0.52, 0.48, 0.70), {"gloss": 0.8}, 0.9), "label": _c("e2483c", Color(0.6, 0.4, 0.54), {"rim": 0.0}, 0.0), "wedge": _c("ffe2a0", Color(0.72, 0.6, 0.6), {"rim": 0.0}, 0.0), "knob": _c("7c3a30", Color(0.54, 0.38, 0.54), {"gloss": 0.6}, 1.0),
				"hoof": hoof, "hoof_b": hoof, "sleeve_a": _c("2f8f94", Color(0.42, 0.48, 0.70), {}, 1.0), "sleeve_b": _c("f2a03c", Color(0.68, 0.48, 0.52), {}, 1.0), "sleeve_c": _c("d8483c", Color(0.58, 0.38, 0.54), {}, 1.0)}
		"sodger": return {
			"skull": _c("fff8ea", Color(0.70, 0.66, 0.80), {}, 1.8), "coat": _c("8a7f86", Color(0.56, 0.52, 0.70), {}, 1.8), "bib": _c("e8dccb", Color(0.68, 0.62, 0.76), {"rim": 0.0}, 0.0), "ear": _c("54474f", Color(0.60, 0.54, 0.72), {}, 1.4), "inner": _c("f2a9a0", Color(0.74, 0.58, 0.68), {}, 0.0),
			"mask": _c("5c4e54", Color(0.60, 0.54, 0.72), {"rim": 0.0}, 0.0), "nose": _c("3a2a32", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "claws": _c("fbeed2", Color(0.62, 0.55, 0.72), {}, 0.9),
			"cloak": _c("3f7048", Color(0.42, 0.50, 0.66), {}, 1.7), "lining": _c("c2703a", Color(0.60, 0.44, 0.58), {"rim": 0.0}, 0.0), "cape": _c("5a9150", Color(0.44, 0.54, 0.64), {}, 1.4), "hem": _c("f0c24e", Color(0.70, 0.54, 0.50), {"rim": 0.0}, 0.0), "leafvein": _c("8fc268", Color(0.48, 0.60, 0.62), {"rim": 0.0}, 0.0), "collar": _c("9ccb58", Color(0.48, 0.60, 0.60), {"rim": 0.15}, 1.3),
			"clasp": _c("ffce5a", Color(0.74, 0.54, 0.48), {"gloss": 0.9}, 1.1), "gem": _c("ff7a3c", Color(0.74, 0.44, 0.52), {"gloss": 0.9}, 0.6), "bark": _c("8a5c3e", Color(0.56, 0.44, 0.56), {}, 1.5), "cap": _c("e2483e", Color(0.62, 0.40, 0.56), {"gloss": 0.6}, 1.2), "stalk": _c("fff0dc", Color(0.70, 0.64, 0.78), {}, 0.9), "dot": _c("fff8ec", Color(0.76, 0.70, 0.84), {"rim": 0.0}, 0.0),
			"soil": _c("7a5238", Color(0.56, 0.46, 0.56), {"rim": 0.0}, 1.3), "turf": _c("5f9e3c", Color(0.46, 0.58, 0.62), {"rim": 0.0}, 1.3), "blades": _c("86c24a", Color(0.52, 0.62, 0.56), {"cloth": 0.9, "rim": 0.0, "bias": 0.2}, 0.0), "petal": _c("ffffff", Color(0.76, 0.74, 0.88), {}, 1.0), "pollen": _c("ffc93c", Color(0.8, 0.6, 0.5), {}, 0.8)}
	return {}

func _ready() -> void:
	add_to_group("figures")
	kind = species.get_slice("_", 0)       # lamperon_ruined moves like lamperon
	var body: Node3D = load(DIR + species + ".glb").instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	if ResourceLoader.exists(DIR + species + "_face.png"): face = Looks.figure({"tex": load(DIR + species + "_face.png"), "cut": 0.5, "uv_scale": Vector2(1, 1.0 / 3.0), "shade": Color(0.86, 0.80, 0.84), "rim": 0.0, "receive": 0.0}, false)
	var looks := _materials()
	if face: looks["face"] = face
	if looks.has("water") and looks.has("glass"): looks["glass"].render_priority = 1  # the bottle is drawn over its water
	for k in looks:
		if looks[k].shader.resource_path.ends_with("toon.gdshader"): skins.append(looks[k])
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count():
			var part := m.mesh.surface_get_material(s).resource_name
			m.set_surface_override_material(s, looks[part])
			if part in ["water", "falls"] and species == "basinback": wet.append([m, s, looks[part]])
	flow(false)
	var lamps := {"mapinguard": [Color("ff8a3c"), Vector3(0, 1.10, 1.25), 2.2], "boitawake": [Color("ff9440"), Vector3(0, 1.0, 0.5), 1.2], "kilnip": [Color("ff9440"), Vector3(0, 1.45, 0.30), 1.6], "pharnacle": [Color("ffd98a"), Vector3(-0.94, 0.64, 2.05), 1.6], "delfang": [Color("5fc0ff"), Vector3(0, 1.10, -0.45), 1.8], "filamoth": [Color("ffd060"), Vector3(0, 0.10, 0.35), 1.6], "lamperon": [Color("ffd98a"), Vector3(0, 2.05, 0.50), 2.6], "barbotter": [Color("ff9440"), Vector3(0, 0.60, 0.0), 0.55], "boilpup": [Color("ff9440"), Vector3(0, 0.46, 0.50), 0.45],
		"lamperon_ruined": [Color("ff4030"), Vector3(0, 1.93, 0.55), 0.9], "sodger_ruined": [Color("58f0e0"), Vector3(0, 0.80, 0.55), 0.6], "cobblekit_ruined": [Color("b070ff"), Vector3(0.30, 1.0, 0.25), 0.7]}
	if lamps.has(species):
		light = OmniLight3D.new()
		light.light_color = lamps[species][0]
		light.position = lamps[species][1]
		light.omni_range = lamps[species][2]
		add_child(light)

func _bone(n: String, r := Vector3.ZERO, s := Vector3.ONE, move := Vector3.ZERO) -> void:
	var b := bones.find_bone(n)
	if b < 0: return
	bones.set_bone_pose_rotation(b, Quaternion.from_euler(r))
	bones.set_bone_pose_scale(b, s)
	bones.set_bone_pose_position(b, bones.get_bone_rest(b).origin + move)

## Turns the water in Basinback's fountain on or off.
func flow(on: bool) -> void:
	for w in wet: if w[0].mesh: w[0].set_surface_override_material(w[1], w[2] if on else Looks.shader("none.gdshader"))

func _pair(n: String, r: Vector3) -> void:
	_bone(n + "_l", r)
	_bone(n + "_r", Vector3(r.x, -r.y, -r.z))

## How far one of eight arms is into its step.
func stride_of(i: int) -> float: return sin(steps + (PI if i % 2 else 0.0)) * minf(walk, 1.0) * 2.0

## Two funnels that give two puffs of smoke each, in turn.
func _puffs(t: float) -> void:
	for i in 4:
		var up := fmod(t * 0.45 + i * 0.28, 1.0)
		_bone("puff_%d" % i, Vector3.ZERO, Vector3.ONE * maxf(0.02, sin(up * PI)) * (0.7 + 0.5 * up), Vector3((0.06 if i % 2 == 0 else -0.06) * up, 0.42 * up, -0.16 * up))

func flash(amount: float) -> void:
	for s in skins: s.set_shader_parameter("flash", amount)

func animate(dt: float) -> void:
	clock += dt * (0.5 if asleep else 1.0)
	steps += dt * (6.0 + 4.0 * walk)
	hop = maxf(hop - dt, 0.0)
	var t := clock
	var b := sin(t * 2.6)
	var h := 0.0        # height of the hop
	var q := b * 0.018  # squash and stretch
	var arms := 0.10 * sin(t * 2.6 + 0.6)
	var happy := hop > 0.0
	if happy:
		var u := fmod(1.4 - hop, 0.7) / 0.7
		if u < 0.2: q = -0.16 * sin(u / 0.2 * PI)
		elif u < 0.8:
			h = sin((u - 0.2) / 0.6 * PI) * 0.34
			q = 0.10 * cos((u - 0.2) / 0.6 * TAU)
			arms = 1.3 * sin((u - 0.2) / 0.6 * PI)
		else: q = -0.13 * sin((u - 0.8) / 0.2 * PI)
	var sway := 0.03 * sin(t * 1.3)
	var nod := Vector3(0.03 * b, 0.10 * sin(t * 0.7), 0.07 * sin(t * 1.3 + 0.5))
	match kind:
		"filamoth":
			h = 0.36 + 0.06 * sin(t * 2.2) + h * 0.8
			q *= 0.4
			var beat := sin(t * (22.0 if happy else 13.0))
			_pair("wing", Vector3(0, 0.12 + 0.50 * beat, 0.10 * beat))
			_pair("hind", Vector3(0, 0.10 + 0.42 * sin(t * (22.0 if happy else 13.0) - 0.7), 0.06 * beat))
			for i in 3: glowing[i].set_shader_parameter("tint", [Color("2ee6ff"), Color("ff3fa4"), Color("ffe14a")][i] * (0.45 if fmod(t * 0.9 + i * 0.37, 1.7) < 0.05 else 1.0))
			_pair("ant", Vector3(0.10 * sin(t * 3.1), 0, 0.09 * sin(t * 2.3)))
			_bone("tail", Vector3(0.12 + 0.12 * sin(t * 2.2 - 0.8), 0, 0.10 * sin(t * 1.5)))
			arms *= 0.6
		"cobblekit":
			q *= 0.4          # stone barely squashes
			nod = Vector3(0.03 * b, 0.12 * sin(t * 0.6), 0.10 * sin(t * 0.9))
			_bone("tail_1", Vector3(0, 0.25 * sin(t * 2.0), 0))
			_bone("tail_2", Vector3(0, 0.45 * sin(t * 2.0 - 0.9), 0))
			_bone("shard", Vector3(0, 0.3 * sin(t * 0.8), 0), Vector3.ONE, Vector3(0, 0.03 * sin(t * 2.3), 0))      # only the ruined one has it
			_pair("ear", Vector3(0, 0, 0.12 * maxf(0.0, sin(t * 1.3)) * maxf(0.0, sin(t * 10.0))))
			arms *= 0.3
		"lamperon":
			q *= 0.35
			nod = Vector3(0.05 * sin(t * 0.8), 0.18 * sin(t * 0.55), 0.03 * sin(t * 1.3))
			_bone("tail_1", Vector3(-0.06 * sin(t * 1.1) - 0.25 * wind, 0, 0.03 * sin(t * 0.7)))
			_bone("lantern", Vector3(0.14 * sin(t * 1.9), 0, 0.16 * sin(t * 1.5)))
			sway *= 0.5
			arms *= 0.5
		"basinback":
			q *= 0.25
			h *= 0.3
			arms = 0.0
			sway *= 0.4
			nod = Vector3(0.04 * sin(t * 0.9) - 0.60 * strike, 0.12 * sin(t * 0.45), 0.05 * sin(t * 0.6))
			_bone("reach_r", Vector3(0.03 * sin(t * 1.1) - 1.70 * wind + 0.75 * strike - 0.25 * spin, 0.25 * wind - 0.35 * strike, 0.02 * b - 0.15 * wind - 0.75 * spin))      # the hammer goes up over the shoulder, then down
			_bone("fore_r", Vector3(-0.15 * wind + 0.45 * strike, 0, 0))
			_bone("hammer", Vector3(0.02 * sin(t * 1.1 - 0.5) + 1.20 * wind + 0.95 * strike + 1.1 * spin, 0, 0.25 * strike))
			_bone("reach_l", Vector3(0.02 * b + 0.45 * sin(steps) * minf(walk, 1.0) - 0.45 * wind - 0.30 * strike, 0, 0.30 * wind + 0.55 * spin))
			_bone("fore_l", Vector3(-0.35 * wind - 0.55 * strike - 0.15 * absf(sin(steps)) * minf(walk, 1.0), 0, 0))
			_bone("tail_1", Vector3(0.04 * sin(t * 0.8), 0.22 * sin(t * 1.1) - 0.3 * strike, 0))
			_bone("apron", Vector3(-0.05 - 0.05 * sin(t * 1.4) - 0.25 * absf(sin(steps)) * minf(walk, 1.0) - 0.5 * spin, 0, 0.03 * sin(t * 1.0)))
			_bone("valve", Vector3(0, 0, 0.15 * sin(t * 0.5) + 2.4 * wind))
			_bone("fountain", Vector3(0.012 * sin(t * 0.9 - 0.6), 0, 0.014 * sin(t * 0.7 - 0.6)))
		"beakerbill":
			nod = Vector3(0.04 * b, 0.14 * sin(t * 0.6), 0.05 * sin(t * 1.1))
			_bone("jaw", Vector3(0.02 + 0.02 * sin(t * 1.6) + 0.30 * wind + (0.22 * absf(sin(t * 9.0)) if happy else 0.0), 0, 0))
			_bone("bubble", Vector3.ZERO, Vector3.ONE, Vector3(0.008 * sin(t * 3.0), 0.016 * sin(t * 2.2), 0))
			arms *= 0.6
		"bellopus":
			q *= 0.5
			nod = Vector3(0.04 * b, 0.12 * sin(t * 0.5), 0.06 * sin(t * 1.0))
			_bone("hose", Vector3(0.05 * sin(t * 1.4), 0, 0.10 * sin(t * 1.1)))
			for i in 8:
				var out := Vector3(cos(i * PI / 4 + PI / 8), 0, -sin(i * PI / 4 + PI / 8))      # lifts the arm away from the ground
				var wave := sin(t * 1.8 + i * 1.7) + stride_of(i)
				_bone("tent_%d" % i, -out * (0.05 + 0.05 * wave + 0.35 * wind + h * 1.2) + Vector3(0, 0.07 * sin(t * 1.3 + i), 0))
				_bone("tip_%d" % i, -out * (0.08 + 0.10 * wave + 0.20 * wind) + Vector3(0, 0.16 * sin(t * 1.6 + i * 2.1), 0))
		"barbotter":
			nod = Vector3(0.04 * b, 0.12 * sin(t * 0.8), 0.07 * sin(t * 1.4))
			_bone("tail_1", Vector3(0, 0.22 * sin(t * (8.0 if happy else 1.8)), 0))
			_bone("lid", Vector3(-0.10 * maxf(0.0, sin(t * 2.0)) - h * 1.6 - 0.35 * wind, 0, 0))
			arms *= 0.6
		"boilpup":
			nod = Vector3(0.05 * b, 0.14 * sin(t * 0.7), 0.08 * sin(t * 1.2))
			_bone("tail_1", Vector3(0.10 * maxf(0.0, sin(t * (8.0 if happy else 2.0))), 0.10 * sin(t * 1.1), 0))
			_bone("funnel", Vector3(0, 0, 0.02 * sin(t * 2.6)), Vector3(1.0 + 0.04 * b, 1.0 - 0.04 * b, 1.0 + 0.04 * b))
			for side in ["l", "r"]: _bone("wheel_" + side, Vector3(t * 0.5 + steps * 0.5 * minf(walk, 1.0), 0, 0))
			_puffs(t)
			arms *= 0.7
		"mapinguard":
			q *= 0.3
			h *= 0.3
			arms = 0.0
			nod = Vector3(0.04 * sin(t * 0.8) - 0.50 * strike, 0.14 * sin(t * 0.45), 0.06 * sin(t * 0.7))
			_bone("reach_r", Vector3(0.03 * sin(t * 1.1) - 0.35 * wind + 0.60 * strike, 0.35 * wind - 0.55 * strike, 0.03 * sin(t * 0.9) - 0.30 * wind + 0.35 * strike))      # the shovel swings back, then throws
			_bone("fore_r", Vector3(-0.30 * wind + 0.70 * strike, 0, 0.02 * sin(t * 1.3)))
			_bone("reach_l", Vector3(0.05 * sin(t * 0.9) + 0.5 * sin(steps) * minf(walk, 1.0) - 0.5 * strike, 0, 0.02 * b + 0.25 * wind))
			_bone("fore_l", Vector3(0.04 * sin(t * 0.9 - 0.7) - 0.3 * wind, 0, 0))
			_bone("door", Vector3(0, 0.10 * sin(t * 1.2) + 0.25 * strike, 0))
			_bone("flame", Vector3(0, 0, 0.04 * sin(t * 3.1)), Vector3(1, 1.0 + 0.10 * sin(t * 8.0) + 0.06 * sin(t * 13.0) + 0.45 * wind, 1.0 + 0.5 * strike))
			var shut := 1.0 if asleep or dizzy or fmod(t, 3.7) < 0.14 else (0.45 if happy else 0.12 + 0.10 * sin(t * 0.6) + 0.18 * strike - 0.30 * wind)      # its one eye
			_bone("lid_a", Vector3(0.95 * shut, 0, 0))
			_bone("lid_b", Vector3(-0.18 * shut - (0.35 if happy else 0.0), 0, 0))
			_bone("tree", Vector3(0.03 * sin(t * 1.3), 0, 0.05 * sin(t * 1.0)))
			_bone("scarf", Vector3(0.02 * b, 0, 0))
			for i in 4:                                # smoke from the chimney on its back
				var up := fmod(t * 0.30 + i * 0.25, 1.0)
				_bone("puff_%d" % i, Vector3(0, up * 2.0, 0), Vector3.ONE * maxf(0.02, sin(up * PI) * (0.8 + 0.8 * up)), Vector3(-0.10 * up + 0.08 * sin(up * 6.0 + i), 1.10 * up, -0.50 * up * up))
			sway *= 0.4
		"pharnacle":
			q *= 0.2
			h *= 0.25
			arms = 0.0
			nod = Vector3(0.03 * sin(t * 0.9), 0.08 * sin(t * 0.5), 0.04 * sin(t * 0.7))
			_bone("tower", Vector3(0.012 * sin(t * 0.9 - 0.6), 0, 0.016 * sin(t * 0.7 - 0.6)))
			_bone("vane", Vector3(0, 0.7 * sin(t * 0.6) + 0.3 * sin(t * 1.7), 0))
			_bone("claw_l", Vector3(-0.05 * b - 0.75 * wind + 0.55 * strike, 0.05 * sin(t * 0.8), 0))
			_bone("thumb", Vector3(-0.10 - 0.08 * sin(t * 1.3) - 0.35 * wind + 0.25 * strike, 0, 0))
			_bone("claw_r", Vector3(0.04 * sin(t * 1.1), 0, 0.03 * sin(t * 0.9)))
			_bone("lantern", Vector3(0.12 * sin(t * 1.7), 0, 0.14 * sin(t * 1.4)))
			_bone("beard", Vector3(0.04 * sin(t * 1.2), 0, 0.04 * sin(t * 0.9)))
			_pair("feel", Vector3(0.10 * sin(t * 1.5), 0.08 * sin(t * 1.1), 0))
			for i in 3:
				for s in 2:                            # each leg lifts in turn
					var lift := maxf(0.0, sin(steps * 0.7 + i * TAU / 3.0 + s * PI)) * minf(walk, 1.0) + 0.03 * sin(t * 1.3 + i * 2.0 + s)
					_bone("step_%d%s" % [i, "lr"[s]], Vector3(0, 0.25 * cos(steps * 0.7 + i * TAU / 3.0 + s * PI) * minf(walk, 1.0), lift * (0.35 if s == 0 else -0.35)))
			sway *= 0.3
		"candelhart":
			q *= 0.4
			nod = Vector3(0.04 * sin(t * 0.8), 0.14 * sin(t * 0.5), 0.03 * sin(t * 1.1))
			_pair("gems", Vector3(0.10 * sin(t * 2.0), 0, 0.12 * sin(t * 1.6)))
			_pair("ear", Vector3(0, 0, 0.14 * maxf(0.0, sin(t * 1.7)) * maxf(0.0, sin(t * 11.0))))
			_bone("tail_1", Vector3(0.10 * sin(t * 1.8), 0, 0.14 * sin(t * 1.4)))
		"reeleon":
			nod = Vector3(0.03 * b, 0.16 * sin(t * 0.7), 0.05 * sin(t * 1.2))
			_bone("clap", Vector3(0, 0, (0.10 + 0.14 * maxf(0.0, sin(t * 1.4)) + 0.5 * wind - 0.1 * strike) * (absf(cos(t * 9.0)) if happy else 1.0)))
			_bone("reel", Vector3(0, 0, t * 1.1 + steps * 0.8 * minf(walk, 1.0)), Vector3.ONE * (0.01 if empty else 1.0))
			_bone("tail_1", Vector3(0.03 * sin(t * 1.3), 0.08 * sin(t * 1.0), 0))
			arms *= 0.35
		"parcoil":
			q *= 1.2
			_pair("stalk", Vector3(0.10 * sin(t * 1.5), 0, 0.10 * sin(t * 1.1) - (0.5 if asleep else 0.0)))
			_bone("flower", Vector3(0.05 * sin(t * 1.4), 0, 0.09 * sin(t * 1.0)))
			_bone("tail_1", Vector3(0, 0.14 * sin(t * 1.2), 0))
			_bone("pack", Vector3(0.02 * b, 0, -0.04 * sin(t * 1.3 - 0.5)))
			sway *= 0.4
		"boitawake":
			q *= 0.5
			var tired := maxf(0.0, sin(t * 0.55))                       # nods off, then jerks awake
			nod = Vector3(0.05 * b + 0.22 * tired * tired, 0.12 * sin(t * 0.6), 0.06 * sin(t * 1.0))
			_bone("neck", Vector3(0.03 * sin(t * 1.1), 0, 0.06 * sin(t * 0.9)))
			_bone("nightcap", Vector3(0.05 * sin(t * 1.6), 0, 0.08 * sin(t * 1.3)))
			_bone("tail_1", Vector3(0.06 * sin(t * 1.4), 0.12 * sin(t * 1.9), 0))
			sway *= 0.4
		"umisento":
			q *= 0.7
			nod = Vector3(0.02 * b, 0.10 * sin(t * 0.5), 0.04 * sin(t * 0.8))
			_bone("arm_a", Vector3(0.03 * sin(t * 1.2) - 0.7 * wind + 0.9 * strike, 0, 0))
			_bone("arm_b", Vector3(0.02 * sin(t * 1.0), 0, 0.02 * b))
			_bone("ship", Vector3(0.10 * sin(t * 2.0), 0.2 * sin(t * 0.6), 0.12 * sin(t * 1.6)), Vector3.ONE, Vector3(0, 0.008 * sin(t * 2.2), 0))
			sway *= 0.3
			arms = 0.0
		"shenmira":
			q *= 0.35
			h *= 0.4
			nod = Vector3(0.03 * b, 0.12 * sin(t * 0.6), 0.06 * sin(t * 0.9))
			_bone("canopy", Vector3(0.02 * sin(t * 1.1) + 0.35 * wind - 0.15 * strike + (0.8 if asleep else 0.0), 0, 0))
			_bone("mirage", Vector3(0, 0.10 * sin(t * 0.7), 0), Vector3.ONE * (1.0 + 0.03 * sin(t * 1.5)), Vector3(0, 0.03 * sin(t * 1.1), 0))
			_bone("pearl", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.02 + 0.015 * sin(t * 1.8), 0))
			_bone("tress", Vector3(0.03 * sin(t * 1.2), 0, 0.04 * sin(t * 0.9)))
			_pair("loop", Vector3(0, 0, 0.05 * sin(t * 1.7)))
			sway *= 0.3
		"ramophone":
			nod = Vector3(0.05 * absf(sin(t * 2.4)), 0.12 * sin(t * 0.8), 0.07 * sin(t * 1.2))
			_bone("disc", Vector3(0, 0, -t * 2.4))
			_bone("crank", Vector3(t * 1.8, 0, 0))
			var boom := Vector3.ONE * (1.0 + 0.02 * sin(t * 9.6) - 0.10 * wind + 0.22 * strike)
			_bone("horn_l", Vector3.ZERO, boom)
			_bone("horn_r", Vector3.ZERO, boom)
			arms *= 0.4
		"tabuleira":
			nod = Vector3(0.02 * b, 0.10 * sin(t * 0.7), 0.03 * sin(t * 1.1))
			_bone("tray", Vector3(-0.02 * b, 0, -0.05 * sin(t * 1.1)))
			_bone("skirt", Vector3(0.08 * wind - 0.15 * strike, 0.10 * sin(t * 1.5), -0.6 * sway))
			arms *= 0.3
		"varalti":
			nod = Vector3(0.03 * b, 0.14 * sin(t * 0.7), 0.05 * sin(t * 1.2))
			_bone("tail_1", Vector3(0.015 * sin(t * 1.2), 0, 0.012 * sin(t * 1.0)))
			for i in 4: _bone("wash_" + "abcd"[i], Vector3(0.12 * sin(t * 1.7 + i * 0.9) + 0.5 * wind - 0.8 * strike, 0, 0.03 * sin(t * 1.3 + i)))
			_bone("bubble", Vector3.ZERO, Vector3.ONE, Vector3(0.02 * sin(t * 1.1), 0.05 * sin(t * 0.9), 0))
			sway *= 0.4
			arms *= 0.2
		"postigo":
			q = 0.0
			h = 0.0
			nod = Vector3(0.05 * sin(t * 0.5) - 0.10 * wind + 0.10 * strike, 0.05 * sin(t * 0.37), 0.10 * sin(t * 0.43) + (0.16 * sin(t * 31.0) if fmod(t, 5.3) < 0.22 else 0.0))      # the head only hangs there, and now and then it is shaken
			_bone("eyes", Vector3.ZERO, Vector3(1, 0.05 if fmod(t, 4.1) < 0.10 else 1.0, 1), Vector3(0.010 * sin(t * 0.8), 0.010 * sin(t * 0.6), 0))
			_bone("reach", Vector3(0.05 * sin(t * 1.1) - 0.15 * wind, 0.10 * sin(t * 0.7), 0), Vector3(1, 1, 1.0 - 0.75 * wind + 0.9 * strike))      # draws back into the dark, then comes out much too far
			_bone("stair", Vector3.ZERO, Vector3.ONE, Vector3(0, 0.010 * sin(t * 0.9), 0))
			_bone("tail_1", Vector3(0.03 * sin(t * 0.8), 0.06 * sin(t * 0.6), 0))
			for i in 6:
				var gait := sin(steps * 0.8 + (PI if i % 2 else 0.0) + (PI if i > 2 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(-0.16 * gait, 0, (0.10 if i < 3 else -0.10) * maxf(gait, 0.0)))
			sway *= 0.5
			arms = 0.02 * sin(t * 0.7)
		"mordogosta":
			nod = Vector3(0.03 * b, 0.10 * sin(t * 0.6), 0.05 * sin(t * 0.9))
			_pair("ant", Vector3(0.10 * sin(t * 1.0), 0.05 * sin(t * 0.8), 0.06 * sin(t * 1.2)))
			_pair("low", Vector3(0.04 * sin(t * 1.5) - 0.2 * wind + 0.2 * strike, 0, 0.04 * sin(t * 1.2)))
			_bone("tail_1", Vector3(0.02 * sin(t * 1.0), 0.05 * sin(t * 0.8), 0))
			_bone("tail_2", Vector3(0, 0.10 * sin(t * 0.8 - 0.7), 0))
			_bone("dish", Vector3(0, 0, -0.03 * sin(t * 1.3)), Vector3(1, 1.0 + 0.04 * absf(sin(t * 5.0)), 1))      # the small ones bounce
			h *= 0.4
			sway *= 0.5
			arms *= 0.2
		"acendelume":
			h = 0.42 + 0.06 * sin(t * 2.0) + h * 0.7      # never lands
			q *= 0.4
			nod = Vector3(0.03 * b, 0.12 * sin(t * 0.7), 0.05 * sin(t * 1.1))
			var beat := sin(t * (6.0 + 5.0 * minf(walk + strike, 1.0)))
			var late := sin(t * (6.0 + 5.0 * minf(walk + strike, 1.0)) - 1.0)
			_pair("wing", Vector3(0, 0.10 * beat, 0.06 + 0.32 * beat + 0.30 * wind))
			_pair("tip", Vector3(0, 0.10 * late, 0.34 * late))      # cloth: the ends follow a little later
			_pair("hind", Vector3(0, 0.08 * late, 0.22 * late))
			_pair("ant", Vector3(0.08 * sin(t * 1.5), 0, 0.10 * sin(t * 1.2)))
			_bone("tail_1", Vector3(0.10 * sin(t * 2.0 - 0.8) - 0.3 * strike, 0.05 * sin(t * 0.9), 0))
			_bone("leg_l", Vector3(0.30 + 0.10 * sin(t * 2.0 - 0.6) + 0.35 * minf(walk, 1.0), 0, 0))
			_bone("leg_r", Vector3(0.48 + 0.10 * sin(t * 2.0 - 1.1) + 0.30 * minf(walk, 1.0), 0, 0))
			glowing[1].set_shader_parameter("tint", Color("ffb03a") * (0.85 + 0.15 * sin(t * 2.2) + 0.6 * wind + 0.8 * strike))
			arms *= 0.2
		"fotocorvo":
			q = 0.0
			h = 0.0
			sway *= 0.4
			var click := 1.0 if fmod(t, 4.7) < 0.16 else 0.0      # now and then it twitches as a bird does, then it is quite still again
			nod = Vector3(0.10 * click + 0.12 * strike - 0.10 * wind, 0.22 * signf(sin(t * 0.67)) * (1.0 - wind), 0.16 * signf(sin(t * 0.41 + 1.0)))
			_bone("lens", Vector3.ZERO, Vector3(1, 1, 1.0 + 0.04 * sin(t * 1.1) - 0.35 * wind + 0.65 * strike))
			_bone("eyes", Vector3.ZERO, Vector3(1, 0.05 if fmod(t, 4.7) < 0.10 else 1.0, 1))
			_bone("jaw", Vector3(0.04 * sin(t * 0.8), 0, 0))
			_bone("photos", Vector3(0.02 * sin(t * 1.1), 0.06 * sin(t * 0.5), 0.02 * sin(t * 0.9)))
			_bone("tail_1", Vector3(0.05 * sin(t * 0.9), 0.05 * sin(t * 0.7), 0))
			for i in 3: _bone("limb_%d" % i, Vector3(-0.18 * sin(steps * 0.7 + i * TAU / 3.0) * minf(walk, 1.0), 0, 0))
			arms = 0.02 * sin(t * 0.9)
		"guaxinistro":
			h = 0.46 + 0.06 * sin(t * 2.6 - 1.2) + h * 0.7      # hangs in the air by his own overcoat
			q *= 0.4
			nod = Vector3(0.03 * b, 0.12 * sin(t * 0.6), 0.05 * sin(t * 0.9))
			var rate := 2.6 + 6.0 * minf(walk + strike, 1.0)
			var beat := sin(t * rate)
			var late := sin(t * rate - 0.9)
			_pair("wing", Vector3(0, 0.10 * beat - 0.45 * wind + 0.15 * strike, 0.10 + 0.20 * beat - 0.25 * wind + 0.20 * strike))      # closes the coat, then throws it open
			_pair("tip", Vector3(0, 0.08 * late - 0.40 * wind, 0.18 * late))
			_bone("tail_1", Vector3(0.10 * sin(t * 1.4), 0.12 * sin(t * 1.0), 0))
			_bone("tail_2", Vector3(0.14 * sin(t * 1.4 - 0.8), 0.18 * sin(t * 1.0 - 0.7), 0))
			_pair("ear", Vector3(0, 0, 0.10 * maxf(0.0, sin(t * 2.1)) * maxf(0.0, sin(t * 9.0))))
			_bone("leg_l", Vector3(0.22 + 0.10 * sin(t * 2.0 - 0.6) + 0.40 * minf(walk, 1.0), 0, 0))
			_bone("leg_r", Vector3(0.05 + 0.10 * sin(t * 2.0 - 1.4) + 0.50 * minf(walk, 1.0), 0, 0))
			arms *= 0.15
		"ratola":
			nod = Vector3(0.03 * b, 0.12 * sin(t * 0.8), 0.05 * sin(t * 1.3))
			_pair("ear", Vector3(0, 0, 0.10 * maxf(0.0, sin(t * 2.3)) * maxf(0.0, sin(t * 10.0))))
			_bone("tail_1", Vector3(0, 0.08 * sin(t * 1.2), 0))
			_bone("tail_2", Vector3(0.08 * sin(t * 1.2 - 0.7), 0, 0.14 * sin(t * 1.0)))
			_bone("coat", Vector3(0.06 * sin(t * 1.7) + 0.5 * absf(sin(steps)) * minf(walk, 1.0) * 0.4, 0, 0))
			_bone("hat", Vector3(0, 0, 0.04 * sin(t * 1.5)), Vector3(1.0 + 0.10 * wind - 0.06 * strike, 1.0 - 0.18 * wind + 0.16 * strike, 1.0 + 0.10 * wind - 0.06 * strike))      # squashes, then shoots out
			var peep := clampf(sin(t * 0.9) * 3.0 + 1.6, 0.0, 1.0) * (1.0 - wind)      # the rabbit ducks now and then
			_bone("rabbit", Vector3(0, 0.25 * sin(t * 0.7), 0.06 * sin(t * 1.9)), Vector3.ONE, Vector3(0, -0.20 * (1.0 - peep) + 0.05 * strike, 0))
			_bone("mitt", Vector3(0.10 * sin(t * 1.7), 0, 0.16 * sin(t * 1.3)), Vector3.ONE, Vector3(0, 0.02 * sin(t * 2.1) - 0.06 * wind + 0.10 * strike, 0))
			_bone("stars", Vector3(0, 0, t * 1.2), Vector3.ONE * (1.0 + 0.6 * wind))
			glowing[1].set_shader_parameter("tint", Color("ff6fd0") * (0.80 + 0.15 * sin(t * 3.0) + 0.5 * wind + 0.6 * strike))
			arms *= 0.3
		"sapatuba":
			nod = Vector3(0.03 * b, 0.08 * sin(t * 0.7), 0.05 * sin(t * 1.3))
			var puff := 0.5 + 0.5 * sin(t * 2.6)      # the sac is the bellows and the flower is the bell: one fills, the other blows
			_bone("sac", Vector3.ZERO, Vector3.ONE * (0.86 + 0.16 * puff + 0.32 * wind - 0.22 * strike))
			var blow := 1.0 - 0.06 * puff - 0.10 * wind + 0.16 * strike
			_bone("flower", Vector3(0.05 * sin(t * 1.3), 0, 0.05 * sin(t * 1.1)), Vector3(blow, 1.0 + 0.05 * puff + 0.10 * strike, blow))
			_bone("cap", Vector3(0, 0, 0.05 * sin(t * 2.6 - 0.5)))
			for i in 3:
				var up := fmod(t * 0.35 + i / 3.0, 1.0)
				_bone("note_%d" % i, Vector3(0, 0, 0.3 * sin(t * 2.0 + i * 2.0)), Vector3.ONE * maxf(0.02, minf(1.0, 3.0 * sin(up * PI))), Vector3(0.05 * sin(t * 1.7 + i), 0.34 * up - 0.14, 0.05))
			sway *= 0.6
			arms *= 0.4
		"louvanoiva":
			q *= 0.4
			var tick := 1.0 if fmod(t, 3.9) < 0.12 else 0.0      # sways like a flower in the wind, and now and then her head jumps
			nod = Vector3(0.04 * sin(t * 0.8) + 0.10 * tick, 0.12 * sin(t * 0.5), 0.20 * signf(sin(t * 0.8)) * (0.4 + 0.6 * tick))
			_pair("ant", Vector3(0.08 * sin(t * 2.1), 0, 0.10 * sin(t * 1.7)))
			_pair("blade", Vector3(-0.10 * sin(t * 1.2) + 0.25 * wind - 1.0 * strike, 0, 0))      # folded in prayer until she strikes
			_bone("eyes", Vector3.ZERO, Vector3(1, 0.05 if fmod(t, 3.3) < 0.12 else 1.0, 1))
			_bone("veil", Vector3(0.03 * sin(t * 1.1) - 0.12 * minf(walk, 1.0), 0, 0.03 * sin(t * 0.8)))
			_bone("posy", Vector3(0.03 * sin(t * 1.4), 0, 0))
			_bone("tail_1", Vector3(0.05 * sin(t * 1.0), 0.06 * sin(t * 0.7), 0))
			_bone("tail_2", Vector3(0.08 * sin(t * 1.0 - 0.8), 0.10 * sin(t * 0.7 - 0.7), 0))
			for i in 4:
				var gait := sin(steps * 0.9 + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(-0.22 * gait, 0, 0.10 * maxf(0.0, gait) * (1.0 if i % 2 == 0 else -1.0)))
			sway = 0.05 * sin(t * 0.8)
			h *= 0.2
			arms = 0.02 * sin(t * 0.9) + 0.6 * strike
		"coruronda":
			q *= 0.5
			var turn_ := clampf(sin(t * 0.55) * 3.0, -1.0, 1.0)      # an owl's head: it swings round and then stays
			nod = Vector3(0.03 * b, 0.55 * turn_ * (1.0 - maxf(wind, strike)) * (1.0 - 0.7 * minf(walk, 1.0)), 0.10 * sin(t * 0.55 + 0.6))
			var shut := 1.0 if asleep or dizzy or fmod(t, 3.1) < 0.12 else (0.45 if happy else 0.0)
			_bone("lids", Vector3.ZERO, Vector3(1.0, 1.0 + 2.6 * shut, 1.0 + 0.10 * shut))
			_pair("ear", Vector3(0, 0, 0.12 * sin(t * 1.4) * maxf(0.0, sin(t * 0.9)) - 0.25 * wind))
			_bone("cloak", Vector3(-0.05 * sin(t * 1.3) + 0.22 * minf(walk, 1.0) + 0.25 * strike, 0, 0.02 * sin(t * 0.9)))
			_bone("lantern", Vector3(0.12 * sin(t * 1.8), 0, 0.14 * sin(t * 1.5)))
			for i in 2:      # the iron half runs on a boiler
				var up := fmod(t * 0.45 + i * 0.5, 1.0)
				_bone("puff_%d" % (i * 2), Vector3.ZERO, Vector3.ONE * maxf(0.02, sin(up * PI)) * (0.7 + 0.6 * up + 0.6 * strike), Vector3(-0.05 * up, 0.34 * up, -0.14 * up))
			sway *= 0.5
			h *= 0.6
			arms *= 0.2
		"camaleobo":
			nod = Vector3(0.05 * b, 0.10 * sin(t * 0.9), 0.10 * sin(t * 1.3))
			for i in 2:      # each eye looks where it likes, in jumps, until both find you
				var look := floorf(t * (0.9 + 0.23 * i)) * 2.4 + i * 1.7
				var free := 1.0 - maxf(wind, strike)
				_bone("eye_l" if i == 0 else "eye_r", Vector3(0.42 * sin(look * 1.9) * free, (0.55 * sin(look) - 0.10) * free + (-0.65 if i == 0 else 0.65) * (1.0 - free), 0), Vector3(1.0, 0.12 if asleep or dizzy or fmod(t + i * 0.7, 3.3) < 0.12 else 1.0, 1.0))
			_bone("horn_l", Vector3(0.08 * sin(t * 2.6 - 0.8), 0, -0.10 * sin(t * 2.6 - 0.6) - 0.3 * strike))
			_bone("horn_r", Vector3(0.08 * sin(t * 2.6 - 1.2), 0, -0.10 * sin(t * 2.6 - 0.9) + 0.3 * strike))
			_bone("horn_b", Vector3(0.14 * sin(t * 2.6 - 0.7), 0, 0.06 * sin(t * 1.3)))
			_bone("tail_1", Vector3(0.05 * sin(t * 1.4), 0.12 * sin(t * 0.9), 0))
			_bone("tail_2", Vector3(0.10 * sin(t * 1.4 - 0.8) - 0.25 * wind, 0.16 * sin(t * 0.9 - 0.7), 0), Vector3.ONE * (1.0 - 0.10 * wind + 0.08 * strike))
			_bone("tongue", Vector3.ZERO, Vector3(1, 1, 1) * maxf(0.02, strike), Vector3(0, 0, -0.10 * (1.0 - strike)))
			for i in 3:      # three crowns in the air, never more than one in the hand
				var a := t * (3.0 + 2.0 * wind) + i * TAU / 3.0
				_bone("crown_%d" % i, Vector3(0.25 * sin(a), 0, -0.45 * sin(a * 1.0)), Vector3.ONE, Vector3(0.44 * cos(a), -0.10 + (0.68 if sin(a) > 0.0 else 0.44) * sin(a), 0.10 * maxf(0.0, -sin(a))))      # over his head and back past his chest
			arms = 0.10 * sin(t * 6.0) + 0.05
		"morsorvete":
			q *= 1.2
			nod = Vector3(0.04 * b, 0.10 * sin(t * 0.6), 0.05 * sin(t * 0.9))
			_pair("beard", Vector3(0, 0.06 * sin(t * 1.8), 0.10 * sin(t * 2.6 - 0.8)))
			_bone("scoops", Vector3(0.05 * sin(t * 1.9), 0, 0.07 * sin(t * 1.6)))
			_bone("ice", Vector3.ZERO, Vector3.ONE * (1.0 + 0.02 * sin(t * 0.8) - 0.16 * wind + 0.22 * strike))      # it grows when he hits
			sway *= 0.8
			h *= 0.6
			arms *= 0.3
		"abeluz":
			h = 0.20 + 0.05 * sin(t * 2.2) + h * 0.7      # her feet hardly ever touch the ground
			q *= 0.5
			nod = Vector3(0.04 * b, 0.12 * sin(t * 0.8), 0.09 * sin(t * 1.2))
			var flit := sin(t * 26.0) * 0.12
			_pair("wing", Vector3(0.05 * sin(t * 1.3), flit + 0.30 * wind - 0.30 * strike, 0.05 * sin(t * 2.2)))
			_pair("ant", Vector3(0.10 * sin(t * 2.3), 0, 0.10 * sin(t * 1.8)))
			_pair("curl", Vector3(-0.10 * minf(walk, 1.0) + 0.05 * sin(t * 1.9), 0, 0.06 * sin(t * 2.2 - 0.8) + 0.16 * wind))
			_bone("tail", Vector3(0.10 * sin(t * 2.2 - 0.6), 0.10 * sin(t * 1.1), 0))
			_bone("skirt", Vector3.ZERO, Vector3(1.0 + 0.03 * sin(t * 2.2 - 1.0) + 0.14 * strike, 1.0, 1.0 + 0.03 * sin(t * 2.2 - 1.0) + 0.14 * strike))
			_bone("charm", Vector3(0, t * 1.6 + 6.0 * strike, 0), Vector3.ONE * (1.0 + 0.10 * maxf(0.0, sin(t * 4.0)) + 0.5 * wind))
			_bone("leg_l", Vector3(0.16 + 0.08 * sin(t * 2.2 - 0.6) + 0.45 * minf(walk, 1.0), 0, 0))
			_bone("leg_r", Vector3(0.62 + 0.08 * sin(t * 2.2 - 1.2) + 0.20 * minf(walk, 1.0), 0, 0))
			for i in 5:      # stars and hearts that go round her
				_bone("spark_%d" % i, Vector3(0, t * (1.2 + 0.2 * i), 0), Vector3.ONE * (0.75 + 0.35 * sin(t * 3.0 + i * 1.9) + 0.6 * wind + 0.5 * strike), Vector3(0.05 * sin(t * 0.9 + i), 0.07 * sin(t * 1.4 + i * 2.1), 0.06 * cos(t * 0.9 + i)))
			sway *= 0.7
			arms *= 0.3
		"morcelata":
			h = 0.34 + 0.05 * sin(t * 2.6) + h * 0.7      # it hangs in the air on its wings and its jet
			q = 0.0      # tin does not squash
			var servo := snappedf(sin(t * 0.8) * 0.26, 0.13)
			nod = Vector3(0.03 * sin(t * 2.6), servo, 0.05 * signf(sin(t * 1.3)))
			var flap := sin(t * (5.0 + 5.0 * minf(walk + strike, 1.0)))
			_pair("wing", Vector3(0, 0.10 * flap, 0.16 * flap + 0.38 * wind - 0.55 * strike))
			_pair("tip", Vector3(0, 0.06 * flap, 0.20 * sin(t * (5.0 + 5.0 * minf(walk + strike, 1.0)) - 0.9) + 0.25 * wind - 0.55 * strike))
			_pair("ear", Vector3(0, 0.35 * signf(sin(t * 0.9)), 0))
			_bone("fan", Vector3(0, 0, t * 7.0 + 9.0 * strike))
			_bone("key", Vector3(0, 0, -t * 2.2))
			_bone("jet", Vector3.ZERO, Vector3(1.0, 0.85 + 0.25 * sin(t * 23.0) + 0.7 * strike, 1.0))
			_bone("lids", Vector3(-0.10 * wind, 0, 0), Vector3(1, 1.0, 1), Vector3(0, -0.020 if fmod(t, 3.7) < 0.12 else 0.012 * wind, 0))
			glowing[0].set_shader_parameter("power", 1.05 + 0.05 * sin(t * 5.0) + 0.7 * wind)
			_bone("leg_l", Vector3(0.20 + 0.10 * sin(t * 2.6 - 0.7) + 0.35 * minf(walk, 1.0) - 0.9 * strike, 0, 0))
			_bone("leg_r", Vector3(0.20 + 0.10 * sin(t * 2.6 - 1.2) + 0.35 * minf(walk, 1.0) - 0.9 * strike, 0, 0))
			sway *= 0.6
		"abutrono":
			q *= 0.3
			var jerk := 1.0 if fmod(t, 4.3) < 0.10 else 0.0      # the throne breathes; he only watches, and now and then his head jumps
			nod = Vector3(0.06 * sin(t * 0.7) + 0.10 * jerk, 0.16 * sin(t * 0.45), 0.24 * signf(sin(t * 0.55)) * (0.35 + 0.65 * jerk))
			_bone("neck", Vector3(0.05 * sin(t * 0.6) - 0.34 * wind + 0.42 * strike, 0.10 * sin(t * 0.45), 0.06 * sin(t * 0.5)))
			_bone("nape", Vector3(-0.05 * sin(t * 0.6 - 0.6) - 0.26 * wind + 0.10 * strike, 0.08 * sin(t * 0.45 - 0.5), 0))
			_bone("jaw", Vector3(0.05 + 0.04 * sin(t * 1.1) + 0.30 * wind + 0.45 * strike, 0, 0))
			_bone("wattle", Vector3(0.10 * sin(t * 1.3), 0, 0.12 * sin(t * 1.0)))
			_bone("coal", Vector3.ZERO, Vector3.ONE * (0.92 + 0.08 * sin(t * 3.1) + 0.22 * wind))
			glowing[0].set_shader_parameter("power", 1.35 + 0.25 * sin(t * 3.1) + 0.9 * wind)
			for i in 4:
				var gait := sin(steps * 0.9 + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(-0.30 * gait, 0, 0.10 * maxf(0.0, gait) * (1.0 if i % 2 == 0 else -1.0)))
			sway = 0.03 * sin(t * 0.6)
			h *= 0.25
			arms = 0.015 * sin(t * 0.8) + 0.35 * strike
		"naufraguim":
			q *= 0.5
			h = 0.05 + 0.06 * sin(t * 1.3) + h * 0.6 + 0.10 * strike
			nod = Vector3(0.04 * b, 0.10 * sin(t * 0.6), 0.05 * sin(t * 1.0))
			_bone("coat", Vector3(0.04 * sin(t * 1.1) + 0.22 * minf(walk, 1.0) - 0.15 * strike, 0, 0.05 * sin(t * 0.9)), Vector3(1.0 + 0.03 * sin(t * 1.7) + 0.10 * wind, 1.0, 1.0 + 0.03 * sin(t * 1.7) + 0.10 * wind))
			_bone("tail_1", Vector3(0.08 * sin(t * 1.2) + 0.30 * minf(walk, 1.0), 0.15 * sin(t * 0.9), 0.10 * sin(t * 1.0)))
			_bone("tail_2", Vector3(0.15 * sin(t * 1.2 - 0.9), 0.40 * sin(t * 0.9 - 0.8), 0.12 * sin(t * 1.0 - 0.7)))
			_bone("plume", Vector3(0.08 * sin(t * 1.4), 0, 0.10 * sin(t * 1.1)))
			_bone("sash", Vector3(0.06 * sin(t * 1.5), 0, 0.07 * sin(t * 1.2)))
			_bone("lamp", Vector3(0.14 * sin(t * 1.5), 0, 0.12 * sin(t * 1.1)))
			_bone("sabre", Vector3(0.06 * sin(t * 1.0) - 0.55 * wind + 1.55 * strike, 0, 0.05 * sin(t * 0.8)), Vector3.ONE, Vector3(0, 0.015 * sin(t * 1.6), 0))
			for i in 3:      # lights that were sailors once
				_bone("wisp_%d" % i, Vector3(0, 0, 0.2 * sin(t * 1.3 + i)), Vector3.ONE * (1.0 + 0.10 * sin(t * 2.0 + i) + 0.3 * strike), Vector3(0.09 * sin(t * 0.7 + i * 2.0), 0.07 * sin(t * 1.1 + i), 0.12 * cos(t * 0.7 + i * 2.0)))
			glowing[0].set_shader_parameter("power", 1.05 + 0.12 * sin(t * 1.7) + 0.8 * wind)
			sway *= 1.1
			arms *= 0.4
		"cabadalo":
			q *= 0.3
			h *= 0.2
			var toll := sin(t * 1.5)      # it rings itself, and the clapper answers late
			nod = Vector3(0.05 * sin(t * 0.7) - 0.10 * wind + 0.18 * strike, 0.08 * sin(t * 0.4), 0.05 * toll)
			_bone("bell", Vector3(0.04 * toll, 0, 0.09 * toll + 0.30 * sin(t * 18.0) * strike))
			_bone("jaw", Vector3(0.04 + 0.05 * maxf(0.0, sin(t * 2.6)) + 0.30 * wind + 0.55 * strike, 0, 0.04 * sin(t * 2.6)))
			_bone("clapper", Vector3(0.20 * sin(t * 1.5 - 1.2) - 0.5 * wind + 1.0 * strike, 0, 0.34 * sin(t * 1.5 - 1.2)))
			_bone("eye", Vector3(0.10 * snappedf(sin(t * 0.9), 0.5), 0.22 * snappedf(sin(t * 0.63), 0.4), 0))
			_pair("fore", Vector3(0.05 * sin(t * 0.8) - 0.5 * strike, 0, 0))
			sway = 0.03 * sin(t * 0.75)
			arms = 0.05 * toll + 0.25 * strike
		"jacorte":
			q *= 0.2
			h *= 0.4
			for i in 6:      # the pieces drift, and never quite agree on where they are
				var slip := Vector3(0.03 * sin(t * 0.9 + i * 2.1), 0.035 * sin(t * 1.3 + i * 1.6) + 0.03 * absf(sin(steps + i * 1.4)) * minf(walk, 1.0), 0)
				if i in [1, 3]: slip.y = 0.3 * absf(slip.y)      # these two stand on the ground
				slip.x += 0.06 * sin(steps - i * 0.9) * minf(walk, 1.0) + (0.16 if i % 2 else -0.13) * wind
				slip.z += [0.70, 0.40, 0.25, 0.05, -0.02, -0.05][i] * strike - [0.30, 0.10, 0.0, -0.10, -0.12, -0.15][i] * wind
				var roll: Vector3 = [Vector3(-0.10, 0.14, -0.16), Vector3(0, -0.10, 0), Vector3(0.22, 0.34, 0.55), Vector3(0, 0.14, 0), Vector3(-0.15, -0.42, -0.50), Vector3(0.35, 0.55, 0.40)][i]
				_bone("seg_%d" % i, roll * (1.0 - 0.7 * wind) + Vector3(-0.18 * wind if i == 0 else 0.0, 0.05 * sin(t * 0.7 - i * 0.8) + 0.12 * sin(steps - i * 0.9) * minf(walk, 1.0), 0.06 * sin(t * 1.1 + i * 1.9)), Vector3.ONE, slip)
			for i in 5: _bone("chip_%d" % i, Vector3(t * 0.4, t * 0.6 + i, 0), Vector3.ONE * (1.0 + 0.5 * strike), Vector3(0, 0.05 * sin(t * 1.2 + i * 2.0) + 0.08 * (i % 3), 0.25 * strike * (1.0 - i * 0.3)))
			for i in 4: _bone("limb_%d" % i, Vector3(0.42 * sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0), 0, 0), Vector3.ONE, Vector3((0.18 if i % 2 == 0 else -0.18) * (1.0 + 0.10 * sin(t * 1.4 + i)), 0, [0.05, -0.04, -0.07, 0.03][i]))
			_bone("jaw", Vector3(0.10 + 0.04 * sin(t * 1.3) + 0.55 * wind + 0.10 * strike, 0, 0))
			sway *= 0.2
			arms = 0.0
		"leossada":
			q *= 0.4
			nod = Vector3(0.05 * sin(t * 0.8) - 0.15 * strike, 0.16 * sin(t * 0.5), 0.10 * sin(t * 0.37))
			_bone("jaw", Vector3(0.06 + 0.03 * sin(t * 1.6) + 0.35 * wind + 0.60 * strike, 0, 0))
			var thump := pow(maxf(0.0, sin(t * 3.4)), 6.0) + 0.6 * pow(maxf(0.0, sin(t * 3.4 - 0.9)), 6.0)      # two beats, and a rest
			_bone("heart", Vector3.ZERO, Vector3.ONE * (1.0 + 0.14 * thump + 0.12 * wind))
			_bone("mane", Vector3(0.03 * sin(t * 0.9), 0, 0.05 * sin(t * 0.6)), Vector3.ONE * (1.0 + 0.03 * thump + 0.16 * wind + 0.10 * strike))      # it opens
			_bone("tail_1", Vector3(0.06 * sin(t * 1.1), 0.18 * sin(t * 0.9), 0))
			_bone("tail_2", Vector3(0.10 * sin(t * 1.1 - 0.8), 0, 0.22 * sin(t * 0.9 - 0.7)))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.48 * gait + (0.10 * wind - 0.55 * strike if i < 2 else 0.10 * wind + 0.40 * strike), 0, 0))
			h = h * 0.6 + 0.16 * strike
			sway *= 0.3
			arms = 0.0
		"medulustre":
			var pulse := sin(t * 1.7)
			h = 0.10 + 0.07 * sin(t * 1.7 - 0.9) + h * 0.8
			q *= 0.3
			_bone("dome", Vector3.ZERO, Vector3(1.0 - 0.05 * pulse, 1.0 + 0.05 * pulse, 1.0 - 0.05 * pulse) + Vector3(0.10, -0.08, 0.10) * wind - Vector3(0.14, -0.16, 0.14) * strike)
			_bone("heart", Vector3(0, t * 0.3, 0), Vector3.ONE * (1.0 + 0.08 * pulse))
			_bone("top", Vector3(0.05 * sin(t * 1.1), 0, 0.06 * sin(t * 0.9)), Vector3.ONE, Vector3(0, 0.02 * pulse, 0))
			_bone("flame", Vector3.ZERO, Vector3(1, 1.0 + 0.02 * sin(t * 13.0) + 0.06 * wind, 1))
			_bone("eyes", Vector3(0, 0.05 * snappedf(sin(t * 0.8), 0.5), 0))
			_bone("curt_1", Vector3(0.05 * sin(t * 1.1), 0.12 * sin(t * 0.7), 0.05 * sin(t * 0.9)))
			_bone("curt_2", Vector3(0.10 * sin(t * 1.1 - 0.9), 0, 0.10 * sin(t * 0.9 - 0.9)), Vector3(1.0, 1.0 + 0.05 * pulse, 1.0))
			for i in 8:
				var a := (i + 0.5) * PI / 4
				var out := Vector3(-cos(a), 0, sin(a))      # turning about this lifts the arm outwards
				var wave := sin(t * 1.7 - 0.6 + i * 0.5)
				_bone("tent_%d" % i, out * (0.05 + 0.07 * wave + 0.50 * wind - 0.20 * strike) + Vector3(0.20 * minf(walk, 1.0) - 0.7 * strike, 0, 0))
				_bone("tip_%d" % i, out * (0.08 * sin(t * 1.7 - 1.6 + i * 0.5) + 0.35 * wind) + Vector3(0.15 * minf(walk, 1.0) - 0.4 * strike, 0, 0))
				_bone("gems_%d" % i, Vector3(0.10 * sin(t * 2.1 + i), 0, 0.10 * sin(t * 1.8 + i * 1.3)))
			sway = 0.05 * sin(t * 0.85)
			arms = 0.0
		"trilobo":
			nod = Vector3(0.04 * sin(t * 0.8), 0.10 * sin(t * 0.5), 0.0)
			_bone("head_0", nod + Vector3(-0.12 * wind + 0.35 * strike, 0, 0))
			_bone("jaw", Vector3(0.03 * sin(t * 1.5) - 0.20 + 0.25 * wind + 0.15 * strike, 0, 0))
			for i in range(1, 3):      # the frozen heads do what the living one did a moment ago; before a bite all three aim at you
				var late := t - i * 0.7
				var side := 1.0 if i == 1 else -1.0
				_bone("head_%d" % i, Vector3(0.05 * sin(late * 0.8) + (0.05 if i == 1 else 0.62) * wind + 0.30 * strike, 0.10 * sin(late * 0.5) - side * 0.38 * wind, 0))
			for i in 3: _bone("tail_%d" % i, Vector3(0.05 * sin(t * 1.1 - i * 0.6), 0.16 * sin(t * 1.3 - i * 0.6), 0))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3((0.50 if i < 3 else 0.22) * gait + (0.10 * wind - 0.55 * strike if i < 2 else 0.10 * wind + 0.35 * strike), 0, 0))
			_bone("past", Vector3.ZERO, Vector3.ONE, Vector3(0, 0, -0.10 * minf(walk, 1.0) - 0.30 * strike))
			h = h * 0.6 + 0.12 * strike
			sway *= 0.3
			arms = 0.0
		"hipojardim":
			q *= 0.5
			h *= 0.4
			_bone("upper", Vector3(0.04 * sin(t * 0.8) - 0.12 * wind + 0.72 * strike, 0, 0.02 * sin(t * 0.6)))      # the gate falls
			_bone("jaw", Vector3(0.02 * sin(t * 0.8) + 0.10 * wind - 0.08 * strike, 0, 0))
			_bone("tail_1", Vector3(0.10 * sin(t * 1.3), 0, 0.35 * sin(t * 2.1)))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.30 * gait + (0.05 * wind - 0.20 * strike if i < 2 else 0.05 * wind + 0.15 * strike), 0, 0))
			sway *= 0.4
			arms = 0.0
		"elefenda":
			q *= 0.3
			h *= 0.4
			_bone("head", Vector3(0.03 * sin(t * 0.7), 0.05 * sin(t * 0.45), 0.02 * sin(t * 0.6)))
			_pair("ear", Vector3(0, 0.16 * sin(t * 1.1) + 0.45 * wind, 0))
			for i in 3: _bone("tear_%d" % i, Vector3(0, 0, 0.08 * sin(t * 0.9 + i * 2.0)), Vector3.ONE * (1.0 + 0.04 * sin(t * 2.3 + i * 1.7) + (0.12 * wind if i > 0 else 0.0)), Vector3(0, 0.03 * sin(t * 1.1 + i * 2.1), 0.0) if i > 0 else Vector3.ZERO)
			_bone("trunk_1", Vector3(0.10 * sin(t * 1.2) - 0.55 * wind + 0.55 * strike, -0.25 * strike, 0.10 * sin(t * 0.9)))      # the blow comes out of the other tear
			_bone("trunk_2", Vector3(0.18 * sin(t * 1.2 - 0.8) - 0.60 * wind + 0.40 * strike, 0, 0.14 * sin(t * 0.9 - 0.7)))
			_bone("look", Vector3(0.10 * snappedf(sin(t * 0.8), 0.5), 0.16 * snappedf(sin(t * 0.57), 0.4), 0))
			_bone("chips", Vector3.ZERO, Vector3.ONE * (1.0 + 0.06 * wind), Vector3(0, 0.03 * sin(t * 1.0), 0.0))
			_bone("tail_1", Vector3(0.06 * sin(t * 1.1), 0, 0.22 * sin(t * 1.4)))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.34 * gait + (-0.25 * strike if i < 2 else 0.10 * strike), 0, 0))
			sway *= 0.3
			arms = 0.0
		"renaufragio":
			q *= 0.3
			h = h * 0.6 + 0.10 * strike
			_bone("neck", Vector3(0.04 * sin(t * 0.7) - 0.15 * wind + 0.55 * strike, 0.04 * sin(t * 0.5), 0))
			nod = Vector3(0.05 * sin(t * 0.7 - 0.5) - 0.10 * wind, 0.08 * sin(t * 0.45), 0.05 * sin(t * 0.9))      # it rolls as if it were still at sea
			_bone("jaw", Vector3(0.04 * sin(t * 1.1) - 0.10 + 0.25 * wind - 0.45 * strike, 0, 0.03 * sin(t * 0.7)))
			_bone("sails", Vector3(0.05 * sin(t * 1.3), 0.03 * sin(t * 0.9), 0), Vector3(1.0, 1.0, 1.0 + 0.06 * sin(t * 2.2)))
			_bone("core", Vector3.ZERO, Vector3.ONE * (1.0 + 0.05 * sin(t * 1.6) + 0.10 * wind))
			_bone("tail_1", Vector3(0, 0.28 * sin(t * 0.9), 0))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.45 * gait + (0.10 * wind - 0.50 * strike if i < 2 else 0.10 * wind + 0.30 * strike), 0, 0))
			sway = 0.06 * sin(t * 0.9)
			arms = 0.0
		"tubalanca":
			q *= 0.2
			h = 0.10 * sin(t * 0.9) + h * 0.5
			var tilt := 0.10 * sin(t * 0.7) + 0.30 * wind - 0.45 * strike      # it weighs, and it decides
			nod = Vector3(0.04 * sin(t * 0.6), 0.12 * sin(t * 0.5) + 0.20 * strike, tilt)
			for i in 2: _bone("scale_%d" % i, Vector3(0.10 * sin(t * 1.1 + i) + 0.35 * minf(walk, 1.0), 0, -tilt - sway + 0.08 * sin(t * 1.3 + i * 2.0)))
			_bone("tail_1", Vector3(0, 0.12 * sin(t * 1.5) * (1.0 + walk), 0))
			_bone("tail_2", Vector3(0, 0.22 * sin(t * 1.5 - 0.9) * (1.0 + walk), 0))
			_bone("pec_l", Vector3(0, 0, 0.10 * sin(t * 0.9) - 0.20 * strike))
			_bone("pec_r", Vector3(0, 0, -0.10 * sin(t * 0.9) + 0.20 * strike))
			sway = 0.0
			arms = 0.0
		"ursotao":
			q *= 0.4
			h *= 0.6
			nod = Vector3(0.05 * sin(t * 0.7), 0.16 * sin(t * 0.5), 0.06 * sin(t * 0.6))
			_bone("jaw", Vector3(0.05 * sin(t * 0.9) + 0.15 * wind + 0.45 * strike, 0, 0))
			_bone("kid_1", Vector3(0.10 * sin(t * 1.1) - 0.20 * strike, 0.35 * snappedf(sin(t * 0.8), 0.5), 0.12 * sin(t * 0.9)), Vector3.ONE, Vector3(0, -0.10 * wind + 0.05 * strike, -0.06 * wind + 0.16 * strike))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.40 * gait + (-1.10 * wind - 0.70 * strike if i < 2 else 0.0), 0, 0))
			sway *= 0.3
			arms = 0.0
		"tatoca":
			q *= 0.3
			h *= 0.4
			nod = Vector3(0.08 * sin(t * 0.9) + 0.35 * wind - 0.30 * strike, 0.16 * sin(t * 0.6), 0)
			_pair("ear", Vector3(0, 0, 0.12 * maxf(0.0, sin(t * 1.7)) * maxf(0.0, sin(t * 9.0))))
			_bone("tail_1", Vector3(0, 0.16 * sin(t * 1.1), 0))
			_bone("tail_2", Vector3(0.08 * sin(t * 1.3), 0.22 * sin(t * 1.1 - 0.8), 0))
			_bone("sparks", Vector3(0, t * 0.35, 0), Vector3.ONE * (1.0 + 0.06 * sin(t * 1.6) + 0.35 * strike), Vector3(0, 0.10 * sin(t * 0.8), 0))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.45 * gait + (-0.75 * wind - 0.35 * strike if i < 2 else 0.0), 0, 0))
			sway *= 0.3
			arms = 0.0
		"escorpredio":
			q *= 0.25
			h *= 0.4
			for i in 5:      # the upper tail strikes, and the lower one reaches through under the body
				_bone("tail_%d" % i, Vector3(0.04 * sin(t * 1.0 - i * 0.6) - 0.10 * wind + 0.20 * strike, 0.06 * sin(t * 0.7 - i * 0.5), 0))
				_bone("lail_%d" % i, Vector3(-0.03 * sin(t * 1.0 - i * 0.6 + 1.5) + 0.05 * wind - 0.06 * strike, 0.05 * sin(t * 0.7 - i * 0.5 + 1.5), 0))
			for i in 8:
				var side := 1.0 if i % 2 == 0 else -1.0
				var beat := steps * 1.4 + (i / 2) * PI * 0.5 + (0.0 if i % 2 == 0 else PI)
				_bone("limb_%d" % i, Vector3(0, side * 0.26 * sin(beat) * minf(walk, 1.0), side * 0.16 * maxf(0.0, cos(beat)) * minf(walk, 1.0)))
				_bone("high_%d" % i, Vector3(0.05 * sin(t * 0.9 + i), side * 0.10 * sin(t * 0.8 + i * 0.7), side * (0.07 * sin(t * 1.1 + i * 1.3) - 0.20 * wind)))      # feeling for a ceiling
			for s in [["l", 1.0], ["r", -1.0]]:
				_bone("claw_" + s[0], Vector3(0.05 * sin(t * 0.9 + s[1]), s[1] * (0.08 * sin(t * 0.8 + s[1]) + 0.35 * wind - 0.30 * strike), 0))
				var gape: float = 0.05 + 0.05 * sin(t * 1.6 + s[1]) + 0.30 * wind - 0.16 * strike
				_bone("nip_" + s[0], Vector3(-gape, 0, 0))
				_bone("nap_" + s[0], Vector3(gape, 0, 0))
			sway *= 0.3
			arms = 0.0
		"polvielas":
			q *= 0.5
			h = h * 0.4 + 0.05 * sin(t * 0.9)
			nod = Vector3(0.06 * sin(t * 0.8) - 0.10 * wind, 0.14 * sin(t * 0.5), 0.10 * sin(t * 0.7))
			for i in 8:
				var away := Vector3(cos((i + 0.5) * PI / 4.0), 0, -sin((i + 0.5) * PI / 4.0))      # turning round this lifts or drops an arm
				var beat := sin(t * 0.9 + i * 0.9) + 1.2 * sin(steps + i * 1.6) * minf(walk, 1.0)
				_bone("tent_%d" % i, away * (0.05 * beat - 0.30 * wind + 0.16 * strike) + Vector3(0, 0.05 * beat, 0))
				_bone("tip_%d" % i, away * (0.10 * sin(t * 1.1 + i) - 0.30 * wind + 0.30 * strike) + Vector3(0, 0.12 * sin(t * 1.0 + i * 1.3), 0))
			sway *= 0.4
			arms = 0.0
		"cacotouro":
			q *= 0.3
			h *= 0.5
			nod = Vector3(0.05 * sin(t * 0.6) + 0.25 * wind - 0.35 * strike, 0.10 * sin(t * 0.45), 0.05 * sin(t * 0.7))
			_pair("ear", Vector3(0, 0, 0.16 * maxf(0.0, sin(t * 1.7)) * maxf(0.0, sin(t * 9.0))))
			_bone("shards", Vector3(0.2 * sin(t * 0.8), t * 0.4 + 0.8 * strike, 0.2 * sin(t * 0.7)), Vector3.ONE * (1.0 + 0.30 * strike), Vector3(0, 0.12 * sin(t * 0.9), 0))
			_bone("tail_1", Vector3(0.08 * sin(t * 1.1), 0, 0.22 * sin(t * 1.5)))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.42 * gait + ((-0.55 if i == 0 else 0.05) * wind - 0.50 * strike if i < 2 else 0.10 * wind + 0.35 * strike), 0, 0))
			sway *= 0.3
			arms = 0.0
		"hienareia":
			q *= 0.4
			h = h * 0.6 + 0.12 * strike
			var laugh := maxf(0.0, sin(t * 0.9)) * absf(sin(t * 9.0))
			_bone("neck", Vector3(0.05 * sin(t * 0.8) - 0.10 * laugh - 0.25 * wind + 0.45 * strike, 0.08 * sin(t * 0.5), 0))
			nod = Vector3(0.05 * sin(t * 0.7) - 0.08 * laugh, 0.12 * sin(t * 0.55), 0.16 * sin(t * 0.8))
			_bone("jaw", Vector3(-0.10 + 0.14 * laugh + 0.25 * wind - 0.40 * strike, 0, 0))
			_pair("ear", Vector3(0.10 * sin(t * 0.7), 0.25 * sin(t * 0.6), 0.10 * maxf(0.0, sin(t * 1.7)) * maxf(0.0, sin(t * 9.0)) + 0.35 * strike))
			_bone("tail_1", Vector3(0.10 * sin(t * 1.3), 0, 0.30 * sin(t * 2.0)))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.48 * gait + (0.10 * wind - 0.55 * strike if i < 2 else 0.10 * wind + 0.35 * strike), 0, 0))
			sway *= 0.3
			arms = 0.0
		"cavaluto":
			q *= 0.3
			h = 0.05 + 0.04 * sin(t * 1.1) + h * 0.6 + 0.14 * strike      # there are no feet under it
			_bone("neck", Vector3(0.05 * sin(t * 0.6) - 0.30 * wind + 0.40 * strike, 0.05 * sin(t * 0.4), 0))
			nod = Vector3(0.05 * sin(t * 0.6 - 0.6) + 0.15 * wind, 0.10 * sin(t * 0.45), 0.03 * sin(t * 0.8))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.40 * gait + 0.05 * sin(t * 1.3 + i * 1.7) + (0.10 * wind - 0.60 * strike if i < 2 else 0.25 * strike), 0, 0.03 * sin(t * 1.1 + i)))
			_bone("tail_1", Vector3(0.08 * sin(t * 1.0) + 0.20 * minf(walk, 1.0), 0, 0.14 * sin(t * 1.2)))
			_bone("lamps", Vector3(0.02 * sin(t * 1.2), 0, 0.03 * sin(t * 0.9)))
			_bone("crown", Vector3(0, 0, t * 0.20 + 1.2 * strike), Vector3.ONE * (1.0 + 0.10 * wind), Vector3(0, 0.03 * sin(t * 0.9), 0))
			sway *= 0.3
			arms = 0.0
		"cavabreu":
			q *= 0.3
			h = h * 0.5 + 0.10 * strike
			_bone("neck", Vector3(0.05 * sin(t * 0.6) - 0.30 * wind + 0.40 * strike, 0.08 * sin(t * 0.4), 0))
			nod = Vector3(0.05 * sin(t * 0.6 - 0.6) + 0.15 * wind, 0.14 * sin(t * 0.45), 0.10 * sin(t * 0.5))
			_pair("ear", Vector3(0.10 * sin(t * 0.9), 0.35 * sin(t * 0.7), 0))
			var trail := 0.25 * minf(walk, 1.0)
			_bone("lock_l", Vector3(0.05 * sin(t * 0.8) + trail - 0.35 * strike, 0, 0.05 * sin(t * 0.9) + 0.20 * wind))
			_bone("lock_r", Vector3(0.05 * sin(t * 0.8 + 0.6) + trail - 0.35 * strike, 0, 0.05 * sin(t * 0.9 + 0.6) - 0.20 * wind))
			_bone("fringe", Vector3(0.06 * sin(t * 1.0) - 0.45 * strike, 0, 0.05 * sin(t * 0.8)))
			_bone("tail_1", Vector3(0.06 * sin(t * 1.0) + trail, 0, 0.12 * sin(t * 1.1)))
			_bone("moths", Vector3(0.10 * sin(t * 0.6), t * 0.5, 0.10 * sin(t * 0.8)), Vector3.ONE * (1.0 + 0.08 * sin(t * 1.4) + 0.40 * strike), Vector3(0, 0.10 * sin(t * 1.1), 0))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.42 * gait + (0.10 * wind - 0.60 * strike if i < 2 else 0.25 * strike), 0, 0))
			sway *= 0.3
			arms = 0.0
		"salguelote_willow":
			q *= 0.3
			h = 0.10 * sin(t * 1.2) + h * 0.8
			nod = Vector3(0.05 * sin(t * 0.8), 0.10 * sin(t * 0.5), 0.09 * sin(t * 0.7))
			for i in 6:
				var side := 1.0 if i < 3 else -1.0
				_bone("gill_%d" % i, Vector3(0.10 * sin(t * 1.5 + i), side * 0.08 * sin(t * 1.2 + i * 0.8), side * (0.08 * sin(t * 1.4 + i * 0.7) + 0.35 * wind - 0.45 * strike)))
				_bone("hang_%d" % i, Vector3(0.14 * sin(t * 1.6 + i * 1.1) + 0.25 * minf(walk, 1.0), 0, 0.10 * sin(t * 1.3 + i * 0.9)))
			for i in 3: _bone("tail_%d" % (i + 1), Vector3(0.06 * sin(t * 1.5 - i * 0.8), 0.22 * sin(t * 1.9 - i * 0.9) * (1.0 + walk), 0))
			for i in 4: _bone("limb_%d" % i, Vector3(0.22 * sin(t * 1.6 + i * 1.6) - (0.8 * strike if i < 2 else 0.0), 0, (0.30 if i % 2 == 0 else -0.30) * wind))
			_bone("shoal", Vector3(0, -t * 0.7, 0))
			_bone("isle", Vector3(0, 0.05 * sin(t * 0.6), 0.04 * sin(t * 0.9)))
			sway = 0.05 * sin(t * 0.8)
			arms = 0.0
		"salguelote":
			q *= 0.3
			h = 0.10 * sin(t * 1.2) + h * 0.8
			nod = Vector3(0.05 * sin(t * 0.8), 0.12 * sin(t * 0.5), 0.09 * sin(t * 0.7))
			for i in 6:
				var side := 1.0 if i < 3 else -1.0
				_bone("gill_%d" % i, Vector3(0.10 * sin(t * 1.5 + i), side * 0.12 * sin(t * 1.2 + i * 0.8), side * (0.12 * sin(t * 1.4 + i * 0.7) + 0.35 * wind - 0.45 * strike)))
			for i in 3: _bone("tail_%d" % (i + 1), Vector3(0.06 * sin(t * 1.5 - i * 0.8), 0.22 * sin(t * 1.9 - i * 0.9) * (1.0 + walk), 0))
			for i in 4: _bone("limb_%d" % i, Vector3(0.22 * sin(t * 1.6 + i * 1.6) - (0.8 * strike if i < 2 else 0.0), 0, (0.30 if i % 2 == 0 else -0.30) * wind))
			_bone("brood", Vector3.ZERO, Vector3.ONE * (1.0 + 0.02 * sin(t * 2.2) + 0.06 * strike))
			sway = 0.05 * sin(t * 0.8)
			arms = 0.0
		"atrilebre":
			q *= 0.2
			var pace := minf(walk, 1.0)
			var heat: float = maxf(pace, strike)      # the faster it goes, the more of it burns
			nod = Vector3(0.05 * sin(t * 1.1) + 0.16 * pace, 0.12 * sin(t * 0.7) * (1.0 - pace), 0)
			for i in 4:
				var gait := sin(steps + (0.0 if i < 2 else 2.4) + (0.35 if i % 2 == 0 else 0.0)) * pace
				_bone("limb_%d" % i, Vector3(0.85 * gait + (-0.9 * strike if i < 2 else 0.7 * strike) + (0.25 * wind if i > 1 else -0.15 * wind), 0, 0))
			_pair("ear", Vector3(-0.10 * pace + 0.05 * sin(t * 2.0) + 0.55 * (1.0 - heat) * (0.6 + 0.4 * sin(t * 0.8)) - 0.20 * heat, 0, 0.06 * sin(t * 1.3)))
			for n in ["blaze_l", "blaze_r", "blaze_t"]: _bone(n, Vector3(0.10 * sin(t * 9.0), 0.12 * sin(t * 7.0), 0), Vector3(1, 1, 0) * (0.62 + 0.45 * heat) + Vector3(0, 0, 0.45 + 0.90 * heat + 0.10 * sin(t * 13.0) + 0.25 * wind))
			sway *= 0.3
			arms = 0.0
		"represano":
			q *= 0.25
			h *= 0.4
			nod = Vector3(0.05 * sin(t * 0.8) + 0.12 * wind + 0.10 * strike, 0.10 * sin(t * 0.5), 0)
			_bone("neck", Vector3(0.04 * sin(t * 0.8) - 0.28 * wind + 0.45 * strike, 0, 0))
			_bone("jaw", Vector3(0.03 * sin(t * 0.8) + 0.05 * wind + 0.42 * strike, 0, 0))
			_bone("pouch", Vector3(0.05 * sin(t * 1.6) - 0.10 * minf(walk, 1.0) * sin(steps), 0, 0.05 * sin(t * 1.1) + 0.07 * minf(walk, 1.0) * sin(steps)), Vector3(1.0 + 0.16 * wind - 0.20 * strike, 1.0 - 0.14 * strike, 1.0 + 0.08 * wind - 0.06 * strike))
			_bone("shoal", Vector3(0, t * 0.6, 0))
			for i in 2:
				var side := 1.0 if i == 0 else -1.0
				_bone("limb_%d" % i, Vector3(0.10 * wind, side * 0.25 * strike, side * (0.03 * sin(t * 1.4) + 0.30 * wind + 0.75 * strike)))
			sway = 0.04 * sin(t * 0.8) + 0.06 * minf(walk, 1.0) * sin(steps)
			arms = 0.0
		"explosouro":
			q *= 0.2
			h *= 0.3
			nod = Vector3(0.08 * sin(t * 1.3), 0.14 * sin(t * 0.7), 0)
			for i in 6:
				var side := 1.0 if i % 2 == 0 else -1.0
				var gait := sin(steps + PI * float((i + i / 2) % 2)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0, side * 0.30 * gait, side * 0.12 * maxf(0.0, cos(steps + PI * float((i + i / 2) % 2))) * minf(walk, 1.0)))
			_bone("belly_1", Vector3(0.03 * sin(t * 2.2) - 0.20 * wind + 0.22 * strike, 0, 0.03 * sin(t * 1.4)), Vector3.ONE * (1.0 + 0.02 * sin(t * 2.2) + 0.08 * wind - 0.05 * strike))
			_bone("belly_2", Vector3(0.10 * sin(t * 0.9) - 0.25 * wind + 0.35 * strike, 0.22 * sin(t * 0.7), 0))
			_bone("puff", Vector3.ZERO, Vector3.ONE * (0.75 + 0.15 * sin(t * 3.1) + 0.3 * wind + 2.2 * strike), Vector3(0, 0, 0.30 * strike))
			_pair("case", Vector3(0.04 * sin(t * 1.8) - 0.12 * strike, 0, -0.08 * sin(t * 1.8) - 0.25 * wind + 0.20 * strike))
			sway *= 0.3
			arms = 0.0
		"estalamar":
			q *= 0.2
			h *= 0.4
			nod = Vector3(0.05 * sin(t * 1.0), 0.10 * sin(t * 0.8), 0)
			for i in 6:
				var side := 1.0 if i % 2 == 0 else -1.0
				var gait := sin(steps + PI * float((i + i / 2) % 2)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0, side * 0.30 * gait, side * (0.04 * sin(t * 1.6 + i))))
			for i in 3: _bone("tail_%d" % (i + 1), Vector3(0.07 * sin(t * 1.3 - i * 0.7) + 0.16 * wind - 0.30 * strike, 0, 0))
			_bone("claw", Vector3(0.04 * sin(t * 1.0) - 0.25 * wind + 0.10 * strike, 0.05 * sin(t * 0.7), 0))
			_bone("snap", Vector3(0.03 * sin(t * 1.0) - 0.30 * wind + 0.62 * strike, 0, 0))
			_bone("star", Vector3(0, t * 0.8, 0), Vector3.ONE * (0.92 + 0.08 * sin(t * 4.0) + 0.15 * wind + 0.9 * strike), Vector3(0, 0, 0.45 * strike))
			_bone("wave", Vector3(0, 0, t * 0.7), Vector3.ONE * (0.55 + 0.45 * fmod(t * 0.8, 1.0) + 1.5 * strike), Vector3(0, 0, 0.55 * strike))
			_bone("small", Vector3(0.20 * sin(t * 3.0), 0.15 * sin(t * 1.7), 0))
			_bone("feeler", Vector3(0.08 * sin(t * 0.9), 0.10 * sin(t * 0.6), 0))
			sway *= 0.3
			arms = 0.0
		"toupeiser":
			q *= 0.2
			h *= 0.4
			nod = Vector3(0.06 * sin(t * 1.1) - 0.10 * wind, 0.16 * sin(t * 0.7), 0)
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				var side := 1.0 if i % 2 == 0 else -1.0
				_bone("limb_%d" % i, Vector3(0.35 * gait, side * (0.35 * gait + 0.25 * wind - 0.35 * strike if i < 2 else 0.0), side * (0.45 * wind if i < 2 else 0.0)))
			_bone("nose", Vector3(0.10 * sin(t * 2.3), 0.12 * sin(t * 1.9), 0.10 * sin(t * 5.0)), Vector3.ONE * (1.0 + 0.05 * sin(t * 7.0) - 0.25 * wind + 0.20 * strike))
			_bone("tail", Vector3(0, 0.25 * sin(t * 1.3), 0))
			_bone("geyser", Vector3.ZERO, Vector3(1, 0, 1) * (0.92 + 0.08 * sin(t * 2.0) + 0.20 * strike) + Vector3(0, 0.72 + 0.16 * sin(t * 1.7) - 0.40 * wind + 1.1 * strike, 0))
			sway *= 0.3
			arms = 0.0
		"lunaleia":
			q *= 0.3
			h = 0.14 * sin(t * 0.8) + h * 0.5
			for i in 2:
				var side := 1.0 if i == 0 else -1.0
				_bone("limb_%d" % i, Vector3(0.12 * sin(t * 1.0) - 0.25 * strike, side * 0.20 * minf(walk, 1.0) * sin(steps), side * (0.16 * sin(t * 1.0) + 0.45 * wind - 0.20 * strike)))
			_bone("tail_1", Vector3(0.10 * sin(t * 1.0) * (1.0 + walk) - 0.15 * wind + 0.22 * strike, 0, 0))
			_bone("tail_2", Vector3(0.20 * sin(t * 1.0 - 0.9) * (1.0 + walk) - 0.35 * wind + 0.45 * strike, 0, 0))
			_bone("tide", Vector3(0.05 * sin(t * 1.1), 0, 0.04 * sin(t * 0.9)), Vector3(0.97, 0.94 + 0.05 * sin(t * 0.6), 0.97))      # the water leans before the whale does
			_bone("moon", Vector3(0, t * 0.2, 0), Vector3.ONE, Vector3(0, 0.03 * sin(t * 0.6), 0.22 * sin(t * 0.3)))
			sway = 0.05 * sin(t * 0.7)
			arms = 0.0
		"heleao":
			q *= 0.3
			h *= 0.4
			nod = Vector3(0.05 * sin(t * 1.1) - 0.22 * wind + 0.20 * strike, 0.14 * sin(t * 0.7), 0.08 * sin(t * 0.5))
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.55 * gait + (-0.45 * strike if i < 2 else 0.0), 0, 0))
			_bone("sun", Vector3(0, t * 0.5, 0.10 * sin(t * 0.9)), Vector3.ONE * (1.0 + 0.03 * sin(t * 2.4) - 0.12 * wind + 0.38 * strike))
			_bone("mane", Vector3(0, 0, 0.05 * sin(t * 0.8)), Vector3.ONE * (1.0 + 0.02 * sin(t * 2.4 - 0.4) - 0.05 * wind + 0.36 * strike))      # the fingers open
			_bone("orbit", Vector3(0.25, t * 2.2, 0), Vector3.ONE * (1.0 - 0.35 * wind + 0.5 * strike))
			_bone("tail_1", Vector3(0, 0.25 * sin(t * 1.4), 0))
			_bone("tail_2", Vector3(0.15 * sin(t * 1.7), 0.30 * sin(t * 1.4 - 0.8), 0))
			sway *= 0.3
			arms = 0.0
		"fissenguia":
			q *= 0.2
			h *= 0.3
			var apart: float = 0.5 + 0.5 * sin(t * 0.7)      # they never quite agree to be one
			_bone("coil", Vector3(0, 0.10 * sin(t * 0.8) + 0.22 * minf(walk, 1.0) * sin(steps), 0))
			_bone("neck", Vector3(0.05 * sin(t * 0.9) - 0.22 * wind + 0.35 * strike, 0.08 * sin(t * 0.6), 0.06 * sin(t * 0.8)))
			for i in 2:
				var side := 1.0 if i == 0 else -1.0
				_bone("fork_%d" % i, Vector3(0.08 * sin(t * 1.1 + i * 1.7) - 0.12 * wind + 0.30 * strike, 0, side * (0.10 - 0.16 * apart + 0.16 * wind - 0.45 * strike)))
				_bone("head_%d" % i, Vector3(0.10 * sin(t * 1.3 + i * 2.1) - 0.10 * wind + 0.10 * strike, side * 0.16 * sin(t * 0.9 + i), side * (0.10 * apart + 0.15 * strike)))
			_bone("bits", Vector3(t * 0.6, t * 1.4, 0), Vector3.ONE * (1.0 + 0.15 * sin(t * 3.0) + 1.0 * strike))
			sway = 0.04 * sin(t * 0.8)
			arms = 0.0
		"lumeboi":
			q *= 0.3
			h = 0.12 * sin(t * 0.9) + h * 0.5
			nod = Vector3(0.06 * sin(t * 0.7), 0.12 * sin(t * 0.45), 0.06 * sin(t * 0.6))
			for i in 2:
				var side := 1.0 if i == 0 else -1.0
				_bone("limb_%d" % i, Vector3(0.18 * sin(t * 1.1 + i * 0.5) + 0.35 * sin(steps + i * PI) * minf(walk, 1.0) - 0.7 * strike, 0, side * (0.12 * sin(t * 1.1) + 0.45 * wind)))
			_bone("tail_1", Vector3(0.12 * sin(t * 1.2) * (1.0 + walk) - 0.15 * wind + 0.20 * strike, 0, 0))
			_bone("tail_2", Vector3(0.22 * sin(t * 1.2 - 0.9) * (1.0 + walk) - 0.35 * wind + 0.45 * strike, 0, 0))
			_bone("weed_l", Vector3(0.06 * sin(t * 1.0) + 0.20 * minf(walk, 1.0), 0, 0.06 * sin(t * 0.9)))
			_bone("weed_r", Vector3(0.06 * sin(t * 1.0 + 0.7) + 0.20 * minf(walk, 1.0), 0, 0.06 * sin(t * 0.9 + 0.7)))
			_bone("brood", Vector3.ZERO, Vector3.ONE * (1.0 + 0.02 * sin(t * 2.2) + 0.06 * strike))
			sway = 0.05 * sin(t * 0.7)
			arms = 0.0
		"raposiris":
			nod = Vector3(0.03 * b - 0.15 * strike, 0.14 * sin(t * 0.6), 0.05 * sin(t * 0.9))
			_pair("ear", Vector3(0, 0, 0.14 * maxf(0.0, sin(t * 2.1)) * maxf(0.0, sin(t * 9.0))))
			_bone("tail_1", Vector3(0.05 * sin(t * 1.2) - 0.35 * minf(walk, 1.0), 0.10 * sin(t * 0.9), 0))
			_bone("tail_2", Vector3(0.08 * sin(t * 1.2 - 0.8) - 0.25 * minf(walk, 1.0), 0, 0.14 * sin(t * 0.9 - 0.7)))
			_pair("cape", Vector3(0, 0, 0.10 + 0.05 * sin(t * 1.4) + 0.16 * absf(sin(steps)) * minf(walk, 1.0) + 0.35 * wind + 1.05 * strike))      # the lining shows when the mantle lifts
			for i in 4:
				var gait := sin(steps + (PI if i == 0 or i == 3 else 0.0)) * minf(walk, 1.0)
				_bone("limb_%d" % i, Vector3(0.50 * gait + (0.10 * wind - 0.55 * strike if i < 2 else 0.10 * wind + 0.40 * strike), 0, 0))
			h = h * 0.6 + 0.16 * strike      # it leaps
			sway *= 0.3
			arms = 0.0
		"flukejaw":
			h = 0.05 * sin(t * 1.6) + h
			q *= 0.3
			var beat := sin(t * 2.4 + steps * 0.5 * minf(walk, 1.0))
			nod = Vector3(0.03 * sin(t * 1.1), -0.06 * beat, 0.03 * sin(t * 0.9))
			_bone("tail_1", Vector3(0, 0.16 * beat, 0))
			_bone("tail_2", Vector3(0, 0.26 * sin(t * 2.4 + steps * 0.5 * minf(walk, 1.0) - 0.8), 0))
			_bone("jaw", Vector3(-0.10 + 0.05 * sin(t * 1.3) + 0.16 * wind - 0.42 * strike - (0.30 if asleep else 0.0), 0, 0))
			_bone("bow", Vector3(0.05 * sin(t * 2.4), 0, 0.04 * sin(t * 1.9)))
			_bone("ribbon", Vector3(0.07 * sin(t * 2.1 - 0.6), 0.10 * beat, 0))
			sway *= 0.6
			arms = 0.06 * sin(t * 1.6)
		"bottlenewt":
			_pair("gill", Vector3(0, 0.20 * sin(t * 2.0), 0.10 * sin(t * 2.0 + 0.6) + h * 0.8))
			_bone("tail_1", Vector3(0, 0.22 * sin(t * 2.0), 0))
			_bone("tail_2", Vector3(0, 0.36 * sin(t * 2.0 - 0.9), 0.10 * b))
			nod.z *= 1.4
		"sodger":
			q *= 1.3
			nod = Vector3(0.05 + 0.05 * sin(t * 1.2), 0.08 * sin(t * 0.5), 0.05 * sin(t * 0.8))
			_bone("tail_1", Vector3(0, 0.4 * sin(t * (9.0 if happy else 2.0)), 0))
			_pair("ear", Vector3(0, 0, 0.16 * maxf(0.0, sin(t * 1.9)) * maxf(0.0, sin(t * 11.0))))
			arms *= 0.7
		_:
			_bone("tail_1", Vector3(0, 0.35 * sin(t * 3.2), 0))
			_bone("tail_2", Vector3(0, 0.30 * sin(t * 3.2 - 0.8), 0))
			_pair("ear", Vector3(0, 0, 0.06 * sin(t * 5.0)))
			_pair("wing", Vector3(0, 0.18 * sin(t * (14.0 if happy else 3.0)), 0))
			_puffs(t)
	# walking, winding up and striking are laid over the idle
	var stride := sin(steps) * minf(walk, 1.0)
	h += absf(stride) * 0.05
	sway += stride * 0.09
	q += -0.12 * wind + 0.16 * strike
	arms += (1.5 * wind - 0.5 * strike) * (0.2 if kind in LADEN else 1.0)
	nod.x += -0.30 * wind + 0.45 * strike + 0.10 * minf(walk, 1.0) + (0.32 if asleep else 0.0)
	if dizzy: nod += Vector3(0.18 * sin(t * 6.0), 0, 0.22 * cos(t * 6.0))
	_bone("root", Vector3(0, spin * t * 15.0, 0), Vector3(1 - q * 0.6, 1 + q, 1 - q * 0.6), Vector3(0, h, 0))
	var lean: float = {"tabuleira": 0.45, "postigo": 0.15, "mordogosta": 0.5, "fotocorvo": 0.4, "raposiris": -0.35, "sapatuba": 0.6, "louvanoiva": 0.5, "coruronda": 0.7, "morsorvete": 0.6, "abutrono": 0.15, "naufraguim": 0.6, "morcelata": 0.7, "cabadalo": 0.4, "jacorte": 0.0, "leossada": -0.35, "medulustre": 0.5, "trilobo": -0.35, "hipojardim": -0.2, "elefenda": -0.2, "renaufragio": -0.3, "hienareia": -0.3, "cavabreu": -0.3, "cavaluto": -0.3, "salguelote": 0.4, "salguelote_willow": 0.4, "lumeboi": 0.4, "atrilebre": -0.3, "represano": 0.2, "explosouro": -0.15, "estalamar": -0.1, "toupeiser": -0.15, "lunaleia": 0.35, "heleao": -0.3, "fissenguia": 0.3, "ursotao": -0.3, "tatoca": -0.2, "escorpredio": -0.2, "polvielas": 0.2, "cacotouro": -0.3, "tubalanca": 0.3}.get(kind, 1.0)
	_bone("body", Vector3((-0.22 * wind + 0.40 * strike) * lean, 0, sway))
	_bone("head", nod, Vector3.ONE * (1.0 - 0.45 * tuck), Vector3(0, -0.10, -0.22) * tuck)
	_pair("arm", Vector3(0, 0, 0.12 + arms))
	if kind == "cobblekit": _bone("arm_r", Vector3(0.30 * maxf(0.0, sin(t * 3.0)) - 0.9 * wind + 0.8 * strike, 0, 0))      # beckons
	if not kind in ["filamoth", "acendelume", "guaxinistro", "abeluz", "morcelata"]:
		_bone("leg_l", Vector3(-h * 1.4 + stride * 0.75, 0, 0))
		_bone("leg_r", Vector3(h * 1.4 - stride * 0.75, 0, 0))
	var frame := 2 if happy else (1 if asleep or dizzy or fmod(t, 2.9) < 0.12 else 0)
	if face: face.set_shader_parameter("uv_offset", Vector2(0, frame / 3.0))
	var flicker := 0.30 + 0.08 * sin(t * 11.0) + 0.05 * sin(t * 17.0)
	if light: light.light_energy = flicker
	for g in glowing: g.set_shader_parameter("power", 1.15 + flicker + (0.5 if happy else 0.0))
