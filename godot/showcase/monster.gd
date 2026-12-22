extends Node3D
## One monster: loads its sculpt, gives each part a colour and moves it.

const Looks := preload("res://showcase/looks.gd")
const DIR := "res://showcase/"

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
var steps := 0.0
var wet: Array = []    # the fountain's water: [mesh, surface, material]

func _c(tint: String, shade: Color, more := {}, width := 1.5) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.3}
	p.merge(more, true)
	return Looks.toon(p, width > 0.0, width)

func _materials() -> Dictionary:
	var steel := Color(0.50, 0.50, 0.68)
	match species:
		"kilnip": return {
			"clay": _c("dd8a5c", Color(0.66, 0.44, 0.50), {"rim": 0.35}, 1.9), "glaze": _c("8fd6b8", Color(0.42, 0.56, 0.72), {"gloss": 0.9, "rim": 0.5}),
			"brick": _c("8c4632", Color(0.62, 0.42, 0.50), {}, 1.2), "gold": _c("ffd25a", Color(0.80, 0.56, 0.40), {"gloss": 0.8}, 0.0), "claws": _c("fbeed2", Color(0.62, 0.55, 0.72), {}, 1.0),
			"flame": Looks.shader("flame.gdshader"), "fire": Looks.shader("flame.gdshader", {"inside": true})}
		"filamoth":
			var spark := Looks.shader("glow.gdshader", {"tint": Color("ffd84a")})
			glowing = [spark]
			return {
				"fur": _c("fff3dc", Color(0.74, 0.64, 0.76), {}, 1.6), "ruff": _c("ffe2a8", Color(0.76, 0.58, 0.62)), "torso": _c("e9b98a", Color(0.68, 0.50, 0.60)),
				"brass": _c("c98f3c", Color(0.58, 0.42, 0.50), {"gloss": 0.8}, 1.2), "bulb": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.90, 0.55, 0.30), "ink": Color("5a3a2a")}), "filament": spark,
				"wing": _c("f6b23c", Color(0.74, 0.50, 0.56), {}, 1.7), "wing_band": _c("33407c", Color(0.52, 0.48, 0.70), {"rim": 0.0}, 0.0), "spot_ring": _c("33407c", Color(0.52, 0.48, 0.70), {"rim": 0.0}, 0.0), "spot": spark,
				"hind": _c("f08a4a", Color(0.70, 0.46, 0.56), {}, 1.7), "hind_band": _c("33407c", Color(0.52, 0.48, 0.70), {"rim": 0.0}, 0.0), "hind_spot": spark, "antenna": _c("8a5a4a", Color(0.6, 0.48, 0.6), {}, 1.0), "tip": spark}
		"bottlenewt": return {
			"skin": _c("5fb4d8", Color(0.50, 0.52, 0.76), {}, 1.8), "belly": _c("fbeccb", Color(0.70, 0.66, 0.80), {"rim": 0.0}, 0.0), "fin": _c("f58ca6", Color(0.70, 0.48, 0.68), {}, 1.3), "gill": _c("f7799a", Color(0.70, 0.46, 0.66), {}, 1.3),
			"glass": Looks.shader("glass.gdshader", {"tint": Color(0.80, 0.97, 1.0, 0.16), "ink": Color("24405e")}), "water": Looks.shader("glass.gdshader", {"tint": Color(0.20, 0.74, 0.80, 0.50), "ink": Color("2a8fa8"), "shine": 0.0}), "cork": _c("c99a62", Color(0.66, 0.50, 0.56)),
			"fish": _c("ff8a3c", Color(0.76, 0.52, 0.50), {}, 1.0), "weed": _c("5fae4a", Color(0.5, 0.6, 0.6), {}, 0.0), "lily": _c("7cc45a", Color(0.5, 0.6, 0.6), {}, 1.0), "cradle": _c("8a5636", Color(0.60, 0.46, 0.56), {}, 1.3), "strap": _c("8a5636", Color(0.60, 0.46, 0.56), {}, 1.0)}
		"brollibat": return {
			"fur": _c("8d86b8", Color(0.56, 0.52, 0.74), {}, 1.7), "ear": _c("8d86b8", Color(0.56, 0.52, 0.74), {}, 1.5), "inner": _c("f6a6b4", Color(0.74, 0.56, 0.70), {}, 0.0), "torso": _c("6f689c", Color(0.54, 0.50, 0.72)), "ruff": _c("f3ecff", Color(0.70, 0.66, 0.84)), "feet": _c("4d466e", Color(0.60, 0.54, 0.72), {}, 1.0),
			"panel_a": _c("2f8f9a", Color(0.48, 0.52, 0.74), {}, 1.6), "panel_b": _c("f0e3c4", Color(0.68, 0.60, 0.76), {}, 1.6), "hem": _c("24586e", Color(0.50, 0.50, 0.72), {"rim": 0.0}, 0.0), "patch": _c("e8743c", Color(0.68, 0.46, 0.58), {"rim": 0.0}, 0.0), "rib": _c("c9ced6", steel, {"gloss": 0.7}, 1.0),
			"handle": _c("a8622e", Color(0.60, 0.44, 0.54), {"gloss": 0.7}, 1.3), "band": _c("ffce5a", Color(0.72, 0.52, 0.48), {"gloss": 0.9}, 0.8), "hat": _c("2f8f9a", Color(0.48, 0.52, 0.74), {}, 1.4), "tip": _c("ffce5a", Color(0.72, 0.52, 0.48), {"gloss": 0.9}, 0.9)}
		"cobblekit": return {
			"stone": _c("d6cfc0", Color(0.62, 0.58, 0.74), {}, 1.8), "ear": _c("d6cfc0", Color(0.62, 0.58, 0.74), {}, 1.6), "tail_a": _c("c2b9a8", Color(0.60, 0.56, 0.72)), "tail_b": _c("c2b9a8", Color(0.60, 0.56, 0.72)), "carved": _c("8f8698", Color(0.60, 0.56, 0.74), {"rim": 0.0}, 0.0), "toes": _c("7d7486", Color(0.60, 0.56, 0.74), {"rim": 0.0}, 0.0),
			"gold": _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.8, "rim": 0.0}, 0.0), "moss": _c("7fb14a", Color(0.48, 0.60, 0.62), {"rim": 0.15}, 1.2), "stem": _c("5f9e3c", Color(0.5, 0.6, 0.6), {}, 0.8), "petal": _c("ffb3c8", Color(0.78, 0.62, 0.78), {}, 0.9), "pollen": _c("ffd84a", Color(0.8, 0.6, 0.5), {}, 0.0), "inner": _c("e3a79e", Color(0.70, 0.56, 0.68), {"rim": 0.0}, 0.0), "collar": _c("a99fb4", Color(0.60, 0.56, 0.74)), "bell": _c("ffc94a", Color(0.78, 0.56, 0.44), {"gloss": 0.9}, 1.0), "nose": _c("e08a8a", Color(0.70, 0.52, 0.62), {}, 0.0)}
		"lamperon":
			var lamp := Looks.shader("glow.gdshader", {"tint": Color("ffdf7a")})
			glowing = [lamp]
			var iron := _c("3a4258", Color(0.56, 0.56, 0.76), {"gloss": 0.5}, 1.2)
			return {
				"feather": _c("4f79a8", Color(0.48, 0.50, 0.76), {}, 1.7), "wing": _c("35598a", Color(0.48, 0.50, 0.76), {}, 1.6), "quill": _c("243a63", Color(0.54, 0.54, 0.78), {}, 1.3), "plume": _c("f7efdc", Color(0.70, 0.66, 0.82), {}, 1.0), "beak": _c("f0a63c", Color(0.70, 0.50, 0.52), {"gloss": 0.6}, 1.2),
				"leg": iron, "iron": iron, "collar": _c("e9b44c", Color(0.66, 0.48, 0.50), {"gloss": 0.7}, 1.0), "pane": Looks.shader("glass.gdshader", {"tint": Color(1.0, 0.86, 0.45, 0.42), "ink": Color("5a3a2a")}), "lamp": lamp}
		"basinback": return {
			"skin": _c("8fb59c", Color(0.52, 0.54, 0.72), {}, 1.9), "spot": _c("6d9684", Color(0.52, 0.54, 0.72), {"rim": 0.0}, 0.0), "claw": _c("fbeed2", Color(0.62, 0.55, 0.72), {}, 1.0), "beak": _c("d8c79a", Color(0.64, 0.56, 0.68), {}, 1.0),
			"basin": _c("e2d8c4", Color(0.62, 0.58, 0.74), {}, 1.9), "column": _c("e2d8c4", Color(0.62, 0.58, 0.74), {}, 1.6), "petal": _c("cdbfa4", Color(0.62, 0.56, 0.72), {}, 1.0), "crack": _c("7a6f80", Color(0.62, 0.58, 0.74), {"rim": 0.0}, 0.0), "moss": _c("7fb14a", Color(0.48, 0.60, 0.62), {"rim": 0.15}, 1.4),
			"water": _c("5cc8dc", Color(0.60, 0.72, 0.84), {"gloss": 0.6}, 0.0), "falls": _c("d8f7fb", Color(0.70, 0.80, 0.90), {"gloss": 0.4}, 0.0)}
		"letterbill": return {
			"feather": _c("fbf4e8", Color(0.66, 0.66, 0.84), {}, 1.8), "crest": _c("ffd98a", Color(0.74, 0.60, 0.66), {}, 1.3), "wing": _c("f1e6d6", Color(0.64, 0.62, 0.82), {}, 1.6), "quill": _c("34456e", Color(0.54, 0.54, 0.78), {}, 1.3), "leg": _c("f08a4a", Color(0.70, 0.48, 0.56), {}, 1.3),
			"bill": _c("f5a83c", Color(0.72, 0.50, 0.52), {"gloss": 0.6}, 1.5), "box": _c("e0463e", Color(0.60, 0.40, 0.58), {"gloss": 0.7}, 1.8), "trim": _c("a82c38", Color(0.58, 0.42, 0.60), {"rim": 0.0}, 0.9), "slot": _c("3a2030", Color(0.6, 0.5, 0.7), {"rim": 0.0}, 0.0), "plate": _c("fff3dc", Color(0.70, 0.64, 0.80), {"rim": 0.0}, 0.8),
			"paper": _c("fffaf0", Color(0.72, 0.70, 0.86), {"rim": 0.0}, 1.1), "seal": _c("e0463e", Color(0.60, 0.40, 0.58), {"rim": 0.0}, 0.0), "pole": _c("c9ced6", steel, {"gloss": 0.7}, 0.9), "flag": _c("ffce4a", Color(0.76, 0.54, 0.46), {}, 1.1), "hat": _c("2f5aa0", Color(0.46, 0.46, 0.74), {}, 1.5), "visor": _c("22345e", Color(0.50, 0.48, 0.72), {"gloss": 0.7}, 1.1), "badge": _c("ffce5a", Color(0.74, 0.54, 0.48), {"gloss": 0.9}, 0.6)}
		"bellopus": return {
			"skin": _c("f58a7c", Color(0.70, 0.46, 0.66), {}, 1.4), "arms": _c("f27c74", Color(0.68, 0.44, 0.66), {}, 1.7), "cups": _c("ffd9c4", Color(0.74, 0.58, 0.72), {"rim": 0.0}, 0.6), "helmet": _c("e2a548", Color(0.60, 0.44, 0.54), {"gloss": 0.7, "rim": 0.45}, 1.8), "brass": _c("c4803a", Color(0.58, 0.42, 0.54), {"gloss": 0.8}, 1.3), "plate": _c("d6953f", Color(0.60, 0.44, 0.54), {"gloss": 0.6}, 1.5),
			"bolt": _c("ffd77a", Color(0.74, 0.54, 0.50), {"gloss": 0.9}, 0.8), "bars": _c("8a5636", Color(0.58, 0.44, 0.56), {}, 0.6), "patina": _c("6fbfa8", Color(0.50, 0.56, 0.72), {"rim": 0.0}, 0.0), "hose": _c("4a5470", Color(0.54, 0.52, 0.74), {"gloss": 0.4}, 1.2), "pane": Looks.shader("glass.gdshader", {"tint": Color(0.72, 0.95, 1.0, 0.13), "ink": Color("6a3f26")})}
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
		"tinhorn_ruined":
			var fire := Looks.shader("glow.gdshader", {"tint": Color("ff6a1e")})
			var white := Looks.shader("glow.gdshader", {"tint": Color("ffc84a")})
			glowing = [fire, white]
			return {
				"beetle": _c("3c2f3e", Color(0.52, 0.42, 0.60), {"gloss": 0.6, "rim": 0.4}, 1.8), "neck": _c("2c2230", Color(0.5, 0.42, 0.6)), "limb": _c("33283a", Color(0.50, 0.42, 0.62), {"gloss": 0.4}, 1.5), "tin": _c("8a5a48", Color(0.52, 0.40, 0.56), {"gloss": 0.3}, 1.6), "lid": _c("7a5046", Color(0.52, 0.40, 0.56), {"gloss": 0.2}, 1.5), "rust": _c("c0582c", Color(0.58, 0.38, 0.50), {"rim": 0.0}, 0.0),
				"label": _c("ffffff", Color(0.56, 0.42, 0.56), {"tex": load(DIR + "tinhorn_ruined_label.png"), "rim": 0.0, "cut": 0.5}, 0.0), "bolt": fire, "crack": fire, "core": fire, "flame": fire, "tongue": white}
		"sodger_ruined":
			var deep := Looks.shader("glow.gdshader", {"tint": Color("58f0e0")})
			glowing = [deep]
			return {
				"skull": _c("b9ccc6", Color(0.52, 0.56, 0.74), {"gloss": 0.2}, 1.8), "coat": _c("35404f", Color(0.44, 0.46, 0.68), {"gloss": 0.3}, 1.8), "bib": _c("26303e", Color(0.46, 0.46, 0.68), {"rim": 0.0}, 0.0), "rib": _c("b9ccc6", Color(0.52, 0.56, 0.74), {"rim": 0.0}, 0.0), "ear": _c("232a38", Color(0.52, 0.50, 0.70), {}, 1.4), "inner": _c("4f7a80", Color(0.54, 0.56, 0.72), {}, 0.0),
				"mask": _c("1c2230", Color(0.54, 0.52, 0.72), {"rim": 0.0}, 0.0), "nose": _c("12141e", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "claws": _c("dfe8dc", Color(0.56, 0.58, 0.74), {}, 1.0), "soil": _c("2c2a34", Color(0.48, 0.46, 0.64), {"rim": 0.0}, 1.3), "turf": _c("1f3a36", Color(0.42, 0.50, 0.64), {"rim": 0.0}, 1.3),
				"blades": _c("3a6a58", Color(0.44, 0.54, 0.66), {"cloth": 0.9, "rim": 0.0, "bias": 0.1}, 0.0), "kelp": _c("2a4a42", Color(0.42, 0.50, 0.66), {"gloss": 0.5}, 1.3), "petal": deep, "pollen": _c("eafffa", Color(0.8, 0.8, 0.9), {}, 0.0), "shell": _c("d8dccf", Color(0.56, 0.56, 0.74), {}, 1.0)}
		"cobblekit_ruined":
			var arc := Looks.shader("glow.gdshader", {"tint": Color("b86cff")})
			var hot := Looks.shader("glow.gdshader", {"tint": Color("ffe95a")})
			glowing = [arc, hot]
			var slate := _c("5c566c", Color(0.50, 0.46, 0.68), {}, 1.7)
			var cuts := _c("35304a", Color(0.54, 0.50, 0.70), {"rim": 0.0}, 0.0)
			return {
				"stone": slate, "ear": slate, "tail_a": slate, "tail_b": slate, "shard": slate, "carved": cuts, "toes": cuts, "moss": _c("6e5a4a", Color(0.50, 0.46, 0.60), {"rim": 0.1}, 1.2), "inner": _c("8a5a7a", Color(0.58, 0.48, 0.68), {"rim": 0.0}, 0.0), "collar": _c("403a54", Color(0.52, 0.48, 0.70)), "bell": _c("8a7a5a", Color(0.58, 0.48, 0.54), {"gloss": 0.5}, 1.0), "nose": _c("2c2438", Color(0.6, 0.5, 0.7), {}, 0.0),
				"gold": arc, "crack": arc, "core": arc, "spark": hot}
		"terracoil": return {
			"slug": _c("c9d98e", Color(0.58, 0.58, 0.68), {"gloss": 0.35}, 1.8), "foot": _c("a4b868", Color(0.54, 0.56, 0.68), {"rim": 0.0}, 0.0), "chest": _c("f6f2cc", Color(0.68, 0.66, 0.74), {"rim": 0.0}, 0.0), "stalk": _c("c9d98e", Color(0.58, 0.58, 0.68), {}, 1.3), "bud": _c("ff8fae", Color(0.76, 0.52, 0.72), {}, 1.1), "sepal": _c("5f9e3c", Color(0.46, 0.58, 0.62), {"rim": 0.0}, 0.8),
			"pot": _c("d9764a", Color(0.62, 0.42, 0.54), {}, 1.9), "coil": _c("8f4230", Color(0.60, 0.42, 0.54), {"rim": 0.0}, 0.0), "band": _c("fff0d6", Color(0.72, 0.62, 0.74), {"rim": 0.0}, 0.0), "soil": _c("5e3f34", Color(0.56, 0.46, 0.60), {"rim": 0.0}, 0.0), "leaf": _c("4fa04c", Color(0.42, 0.54, 0.64), {}, 1.4), "vein": _c("a8d86a", Color(0.52, 0.62, 0.60), {"rim": 0.0}, 0.0), "stem": _c("5f9e3c", Color(0.46, 0.58, 0.62), {}, 1.1),
			"petal": _c("ff7aa2", Color(0.74, 0.48, 0.72), {}, 1.3), "petal_in": _c("ffd0dc", Color(0.78, 0.62, 0.80), {}, 0.9), "pollen": _c("ffd24a", Color(0.8, 0.6, 0.5), {}, 0.9), "vine": _c("5f9e3c", Color(0.46, 0.58, 0.62), {}, 0.8), "vleaf": _c("86c24a", Color(0.46, 0.60, 0.60), {}, 0.9)}
		"flukejaw": return {
			"skin": _c("4f7196", Color(0.46, 0.46, 0.72), {"gloss": 0.35}, 2.0), "pale": _c("e9ecec", Color(0.58, 0.60, 0.80), {"rim": 0.0}, 0.0), "gum": _c("8c2f46", Color(0.56, 0.36, 0.54), {"rim": 0.0}, 0.0), "teeth": _c("fffaf0", Color(0.70, 0.66, 0.82), {"rim": 0.0}, 0.9), "iron": _c("56596e", Color(0.52, 0.50, 0.72), {"gloss": 0.5}, 1.8), "hoop": _c("56596e", Color(0.52, 0.50, 0.72), {"gloss": 0.6}, 1.4),
			"rust": _c("b5623c", Color(0.60, 0.42, 0.56), {"rim": 0.0}, 0.0), "chain": _c("8a8c9c", Color(0.52, 0.50, 0.70), {"gloss": 0.7}, 1.0), "shell": _c("f0e4d0", Color(0.66, 0.60, 0.76), {}, 1.0), "scar": _c("c4d2de", Color(0.60, 0.60, 0.80), {"rim": 0.0}, 0.0)}
		"sodger": return {
			"skull": _c("fff8ea", Color(0.70, 0.66, 0.80), {}, 1.8), "coat": _c("8a7f86", Color(0.56, 0.52, 0.70), {}, 1.8), "bib": _c("e8dccb", Color(0.68, 0.62, 0.76), {"rim": 0.0}, 0.0), "ear": _c("54474f", Color(0.60, 0.54, 0.72), {}, 1.4), "inner": _c("f2a9a0", Color(0.74, 0.58, 0.68), {}, 0.0),
			"mask": _c("5c4e54", Color(0.60, 0.54, 0.72), {"rim": 0.0}, 0.0), "nose": _c("3a2a32", Color(0.6, 0.5, 0.7), {"gloss": 0.9}, 0.0), "claws": _c("fbeed2", Color(0.62, 0.55, 0.72), {}, 0.9),
			"soil": _c("7a5238", Color(0.56, 0.46, 0.56), {"rim": 0.0}, 1.3), "turf": _c("5f9e3c", Color(0.46, 0.58, 0.62), {"rim": 0.0}, 1.3), "blades": _c("86c24a", Color(0.52, 0.62, 0.56), {"cloth": 0.9, "rim": 0.0, "bias": 0.2}, 0.0), "petal": _c("ffffff", Color(0.76, 0.74, 0.88), {}, 1.0), "pollen": _c("ffc93c", Color(0.8, 0.6, 0.5), {}, 0.8)}
		_: return {
			"beetle": _c("8a5598", Color(0.50, 0.42, 0.68), {"gloss": 0.75, "rim": 0.5}, 1.8), "neck": _c("5b3a6c", Color(0.5, 0.42, 0.66)), "limb": _c("744586", Color(0.50, 0.42, 0.68), {"gloss": 0.5}, 1.5),
			"tin": _c("c3c7c6", steel, {"gloss": 0.6}, 1.6), "lid": _c("d2d6d4", steel, {"gloss": 0.4}, 1.6), "label": _c("ffffff", Color(0.62, 0.48, 0.62), {"tex": load(DIR + "tinhorn_label.png"), "rim": 0.0}, 0.0), "bolt": _c("d8a640", Color(0.6, 0.46, 0.5), {"gloss": 0.9}, 1.0)}

func _ready() -> void:
	kind = species.trim_suffix("_ruined")
	var body: Node3D = load(DIR + species + ".glb").instantiate()
	add_child(body)
	bones = body.find_children("*", "Skeleton3D", true, false)[0]
	face = Looks.toon({"tex": load(DIR + species + "_face.png"), "cut": 0.5, "uv_scale": Vector2(1, 1.0 / 3.0), "shade": Color(0.86, 0.80, 0.84), "rim": 0.0, "receive": 0.0}, false)
	var looks := _materials()
	looks["face"] = face
	if looks.has("water") and looks.has("glass"): looks["glass"].render_priority = 1  # the bottle is drawn over its water
	for k in looks:
		if looks[k].shader.resource_path.ends_with("toon.gdshader"): skins.append(looks[k])
	for m: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		for s in m.mesh.get_surface_count():
			var part := m.mesh.surface_get_material(s).resource_name
			m.set_surface_override_material(s, looks[part])
			if part in ["water", "falls"] and species == "basinback": wet.append([m, s, looks[part]])
	flow(false)
	var lamps := {"kilnip": [Color("ff9440"), Vector3(0, 0.32, 0.55), 1.6], "filamoth": [Color("ffd060"), Vector3(0, 0.10, 0.35), 1.6], "lamperon": [Color("ffd98a"), Vector3(0, 2.05, 0.50), 2.6], "barbotter": [Color("ff9440"), Vector3(0, 0.60, 0.0), 0.55], "boilpup": [Color("ff9440"), Vector3(0, 0.46, 0.50), 0.45],
		"tinhorn_ruined": [Color("ff7a30"), Vector3(0, 0.45, 0.42), 0.45], "sodger_ruined": [Color("58f0e0"), Vector3(0, 0.80, 0.55), 0.6], "cobblekit_ruined": [Color("b070ff"), Vector3(0.30, 1.0, 0.25), 0.7]}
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
	for w in wet: w[0].set_surface_override_material(w[1], w[2] if on else Looks.shader("none.gdshader"))

func _pair(n: String, r: Vector3) -> void:
	_bone(n + "_l", r)
	_bone(n + "_r", Vector3(r.x, -r.y, -r.z))

## How far one of eight arms is into its step.
func stride_of(i: int) -> float: return sin(steps + (PI if i % 2 else 0.0)) * minf(walk, 1.0) * 2.0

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
			_pair("ant", Vector3(0.10 * sin(t * 3.1), 0, 0.09 * sin(t * 2.3)))
			_bone("tail", Vector3(0.12 + 0.12 * sin(t * 2.2 - 0.8), 0, 0.10 * sin(t * 1.5)))
			arms *= 0.6
		"brollibat":
			h = 0.34 + 0.09 * sin(t * 4.4) + h * 0.8
			q *= 0.4
			var flap := sin(t * (13.0 if happy else 8.0))
			_pair("wing", Vector3(0, 0.05 + 0.34 * flap, 0.10 + 0.34 * flap))
			_pair("ear", Vector3(0, 0, 0.10 * maxf(0.0, sin(t * 1.7)) * sin(t * 13.0)))
			_bone("tail", Vector3(0.16 + 0.16 * sin(t * 4.4 - 1.0), 0, 0.12 * sin(t * 1.5)))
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
			sway *= 0.5
			arms *= 0.5
		"basinback":
			q *= 0.25
			h *= 0.3
			nod = Vector3(0.05 * sin(t * 0.9), 0.10 * sin(t * 0.4), 0.05 * sin(t * 0.6))
			sway *= 0.3
			arms = 0.0
			_bone("tail_1", Vector3(0, 0.25 * sin(t * 1.1), 0))
		"letterbill":
			nod = Vector3(0.04 * b, 0.14 * sin(t * 0.6), 0.05 * sin(t * 1.1))
			_bone("jaw", Vector3(0.05 + 0.05 * sin(t * 1.6) + 0.30 * wind + (0.22 * absf(sin(t * 9.0)) if happy else 0.0), 0, 0))
			_bone("flag", Vector3(-0.10 * sin(t * 2.1) + (0.0 if not asleep else 1.5), 0, 0))
			arms *= 0.6
		"bellopus":
			q *= 0.5
			nod = Vector3(0.04 * b, 0.12 * sin(t * 0.5), 0.06 * sin(t * 1.0))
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
			for i in 4:                      # each funnel gives two puffs in turn
				var up := fmod(t * 0.45 + i * 0.28, 1.0)
				_bone("puff_%d" % i, Vector3.ZERO, Vector3.ONE * maxf(0.02, sin(up * PI)) * (0.7 + 0.5 * up), Vector3((0.06 if i % 2 == 0 else -0.06) * up, 0.42 * up, -0.16 * up))
			arms *= 0.7
		"terracoil":
			q *= 1.2
			_pair("stalk", Vector3(0.10 * sin(t * 1.5), 0, 0.10 * sin(t * 1.1) - (0.5 if asleep else 0.0)))
			_bone("flower", Vector3(0.05 * sin(t * 1.4), 0, 0.09 * sin(t * 1.0)))
			_bone("tail_1", Vector3(0, 0.14 * sin(t * 1.2), 0))
			_bone("pack", Vector3(0.02 * b, 0, -0.04 * sin(t * 1.3 - 0.5)))
			sway *= 0.4
		"flukejaw":
			h = 0.05 * sin(t * 1.6) + h
			q *= 0.3
			var beat := sin(t * 2.4 + steps * 0.5 * minf(walk, 1.0))
			nod = Vector3(0.03 * sin(t * 1.1), -0.06 * beat, 0.03 * sin(t * 0.9))
			_bone("tail_1", Vector3(0, 0.16 * beat, 0))
			_bone("tail_2", Vector3(0, 0.26 * sin(t * 2.4 + steps * 0.5 * minf(walk, 1.0) - 0.8), 0))
			_bone("chain", Vector3(0.12 * sin(t * 1.7), 0, 0.14 * sin(t * 1.3)))
			sway *= 0.6
			arms = 0.06 * sin(t * 1.6)
		"bottlenewt":
			_pair("gill", Vector3(0, 0.20 * sin(t * 2.0), 0.10 * sin(t * 2.0 + 0.6) + h * 0.8))
			_bone("tail_1", Vector3(0, 0.22 * sin(t * 2.0), 0))
			_bone("tail_2", Vector3(0, 0.36 * sin(t * 2.0 - 0.9), 0.10 * b))
			_bone("pack", Vector3(0.02 * b, 0, -0.05 * sin(t * 1.3 - 0.5)))
			nod.z *= 1.4
		"sodger":
			q *= 1.3
			nod = Vector3(0.05 + 0.05 * sin(t * 1.2), 0.08 * sin(t * 0.5), 0.05 * sin(t * 0.8))
			_bone("tail_1", Vector3(0, 0.4 * sin(t * (9.0 if happy else 2.0)), 0))
			_pair("ear", Vector3(0, 0, 0.16 * maxf(0.0, sin(t * 1.9)) * maxf(0.0, sin(t * 11.0))))
			arms *= 0.7
		"tinhorn":
			nod = Vector3(-0.05 + 0.03 * b, 0.16 * sin(t * 0.9), 0.04 * sin(t * 1.7))
			_bone("lid", Vector3(0.05 * b - h * 1.0, 0, 0))
			sway = 0.05 * sin(t * 2.6)
		_:
			_bone("tail_1", Vector3(0, 0.35 * sin(t * 3.2), 0))
			_bone("tail_2", Vector3(0, 0.30 * sin(t * 3.2 - 0.8), 0))
			_pair("ear", Vector3(0, 0, 0.06 * sin(t * 5.0)))
	# walking, winding up and striking are laid over the idle
	var stride := sin(steps) * minf(walk, 1.0)
	h += absf(stride) * 0.05
	sway += stride * 0.09
	q += -0.12 * wind + 0.16 * strike
	arms += 1.5 * wind - 0.5 * strike
	nod.x += -0.30 * wind + 0.45 * strike + 0.10 * minf(walk, 1.0) + (0.32 if asleep else 0.0)
	if dizzy: nod += Vector3(0.18 * sin(t * 6.0), 0, 0.22 * cos(t * 6.0))
	_bone("root", Vector3.ZERO, Vector3(1 - q * 0.6, 1 + q, 1 - q * 0.6), Vector3(0, h, 0))
	_bone("body", Vector3(-0.22 * wind + 0.40 * strike, 0, sway))
	_bone("head", nod)
	_pair("arm", Vector3(0, 0, 0.12 + arms))
	if not kind in ["filamoth", "brollibat"]:
		_bone("leg_l", Vector3(-h * 1.4 + stride * 0.75, 0, 0))
		_bone("leg_r", Vector3(h * 1.4 - stride * 0.75, 0, 0))
	var frame := 2 if happy else (1 if asleep or dizzy or fmod(t, 2.9) < 0.12 else 0)
	face.set_shader_parameter("uv_offset", Vector2(0, frame / 3.0))
	var flicker := 0.30 + 0.08 * sin(t * 11.0) + 0.05 * sin(t * 17.0)
	if light: light.light_energy = flicker
	for g in glowing: g.set_shader_parameter("power", 1.15 + flicker + (0.5 if happy else 0.0))
