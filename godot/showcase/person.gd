extends Node3D
## An anime character: a dressed VRoid sample, moved by the Quaternius animation library.
## `who` picks the hero, Rook or a villager. `wear` changes the weapon and the outfit.

const Looks := preload("res://showcase/looks.gd")
const Trainers := preload("res://showcase/trainers.gd")
const WildRaiders := preload("res://showcase/wild_raiders.gd")
const Act2 := preload("res://showcase/act2_trainers.gd")
const Ascendants := preload("res://showcase/ascendants.gd")
const Restorers := preload("res://showcase/restorers.gd")
const Concord := preload("res://showcase/concord.gd")
const Guides := preload("res://showcase/guides.gd")
const WellFolk := preload("res://showcase/well_folk.gd")
const Hands := preload("res://showcase/hands.gd")
const Held := preload("res://showcase/held.gd")
const DIR := "res://showcase/"
const FINGERS := {"f_index": "Index", "f_middle": "Middle", "f_ring": "Ring", "f_pinky": "Little", "thumb": "Thumb"}
const FACING := Quaternion(0, 1, 0, 0)  # the character faces -Z, the animation library +Z

## Which parts belong to which weapon and outfit; everything else is always worn.
const WEAPONS := {"blade": ["blade", "paint", "grip"], "maul": ["maul_cog", "maul_head", "maul_band", "maul_grip"], "axe": ["axe_sign", "axe_ink", "axe_grip"],
	"harpoon": ["harpoon_pole", "harpoon_head", "harpoon_rope"], "cleaver": ["cleaver_steel", "cleaver_wave", "cleaver_grip"], "bell": ["bell_cup", "bell_rings", "bell_pole"],
	"anchor": ["anchor_blade", "anchor_edge", "anchor_shank", "anchor_rope", "anchor_ring"], "fan": ["fan_blades", "fan_stripe", "fan_hub", "fan_grip", "fan_chain"], "lantern": ["lantern_staff", "lantern_iron", "lantern_glow", "lantern_leaf"],
	"vane": ["vane_cock", "vane_comb", "vane_arrow", "vane_rod", "vane_coil", "vane_glow"], "globe": ["globe_brass", "globe_rod", "globe_snow", "globe_house", "globe_light", "globe_glass"]}
## Outfits that are the hero's own clothes in other colours: part -> tint. "plated" ones also wear the plates.
const OUTFITS := {
	"oilskin": {"cape": "f0b52c", "yoke": "f0b52c", "cape_trim": "fff1d2", "skirt": "c98a24", "skirt_trim": "fff1d2", "shoulder": "4f8391", "vambrace": "4f8391", "greave_l": "4f8391", "greave_r": "4f8391"},
	"quilt": {"cape": "2c4f74", "yoke": "2c4f74", "cape_trim": "a9cfe6", "skirt": "24384f", "skirt_trim": "a9cfe6", "shoulder": "8f7a9c", "vambrace": "8f7a9c", "greave_l": "8f7a9c", "greave_r": "8f7a9c"},
	"diver": {"cape": "1f6f78", "yoke": "1f6f78", "cape_trim": "ffd98a", "skirt": "2c4650", "skirt_trim": "ffd98a", "vambrace": "d08a3c", "greave_l": "d08a3c", "greave_r": "d08a3c", "chest": "d9974a", "chest_paint": "fff1d2", "pads": "d9974a", "tassets": "1f6f78"},
	"shroud": {"cape": "b9b6c0", "yoke": "d8d4da", "cape_trim": "ffb84a", "skirt": "8f8b98", "skirt_trim": "e8e4e6", "shoulder": "f1eee8", "shoulder_edge": "ffb84a", "vambrace": "a5a1ae", "greave_l": "a5a1ae", "greave_r": "a5a1ae", "boot_l": "4a4650", "boot_r": "4a4650", "belt": "5c5864"}}
const PLATED := ["plates", "diver"]
const PLATES := ["chest", "chest_rim", "chest_paint", "pads", "pads_rim", "tassets", "tassets_rim", "bolts"]
## Villagers: hair, the shade of the hair, brows, size.
const VILLAGERS := {"olla": ["b5673c", Color(0.62, 0.44, 0.52), "7a4028", 1.14], "tamsin": ["f08a4a", Color(0.64, 0.42, 0.52), "8a4a2a", 1.0], "wenna": ["d6e0f2", Color(0.56, 0.60, 0.82), "7f8bb0", 1.0]}
## Soldiers: the tool they carry, their size, hair, the shade of the hair, brows, and whose pictures they borrow for the hair and the eyes. They stand in the hero's body.
const SOLDIERS := {"conductor": ["punch", 1.04, "9a4f34", Color(0.56, 0.42, 0.56), "5a2c20", "peacock", "stag"], "postman": ["stamp", 0.98, "f0cf86", Color(0.66, 0.52, 0.56), "9a7440", "stag", "peacock"], "guard": ["sign", 1.10, "5a6580", Color(0.48, 0.48, 0.72), "343a50", "guard", "stationmaster"]}
## The masked raiders of the wild: weapon, size, hair, the shade of the hair, brows.
const RAIDERS := {"stag": ["maul", 1.04, "a8452e", Color(0.58, 0.40, 0.52), "6a2c22"], "peacock": ["sabre", 1.02, "2a7f88", Color(0.44, 0.46, 0.72), "1f4a58"], "moth": ["glaive", 1.0, "ddd2f0", Color(0.60, 0.54, 0.80), "7a6a98"],
	"stationmaster": ["minute", 1.12, "", Color(), "e4e4ea"]}      # not a raider: the soldiers' leader, who is dressed the same way
const LENGTH := {"blade": 0.80, "maul": 0.78, "axe": 0.66, "harpoon": 1.18, "cleaver": 0.52, "bell": 0.76, "anchor": 0.86, "fan": 0.76, "lantern": 0.74, "vane": 0.86, "globe": 0.52, "sabre": 0.83, "glaive": 0.90, "minute": 1.30,
	"sword": 0.86, "star": 0.40, "fire": 0.92, "ice": 0.95, "volt": 0.98, "leaf": 0.93, "rock": 0.96, "bow": 0.10, "knife": 0.60, "scythe": 0.98}
## The Act 2 weapons. Only the one in hand is loaded, see held.gd.
const ACT2 := ["sword", "star", "fire", "ice", "volt", "leaf", "rock", "bow", "knife", "scythe"]

@export var who := "hero"
var weapon := "blade"
var arms := ""             # a trainer holds this one of the hero's weapons in a fight
var outfit := "coat"
var parts: Array = []      # [mesh, surface, part name, material]
var nothing: ShaderMaterial
var own := {}              # the usual tint of each part
var clock := 0.0
var hero: Skeleton3D
var moves: Skeleton3D
var player: AnimationPlayer
var face: MeshInstance3D
var shut := 10     # numbers of the face shapes: closed eyes and a light smile; the villagers' body has them in another order
var smile := 0
var hand := -1
var mood := {}             # face shapes worn instead of the smile
var links: Array = []
var hips_ratio := 1.0
var held = null            # the Act 2 weapon in hand
var lead := "R"            # the hand whose blade cuts just now
var grasp := {}            # what the arms do instead of the animation, see hands.gd
var grasp_weight := 0.0
var holds := {}             # what the hands always carry, see Hands.carry
var hips_rest: Vector3
var hair: Array = []
var pace := ""             # how the move runs: "cut" bursts out and then settles, "draw" is a slow wind-up, "" plays evenly
var since := 0.0           # seconds since it began

func _ready() -> void:
	add_to_group("figures")
	var body: Node3D = load(DIR + ("hero" if SOLDIERS.has(who) else who) + "_body.glb").instantiate()
	add_child(body)
	body.rotation.y = PI  # face +Z, like the monsters
	var local: bool = VILLAGERS.has(who)
	if local: body.scale = Vector3.ONE * VILLAGERS[who][3]
	var raider: bool = RAIDERS.has(who)
	var soldier: bool = SOLDIERS.has(who)
	if soldier: body.scale = Vector3.ONE * SOLDIERS[who][1]
	var wild: bool = WildRaiders.WHO.has(who)      # one of the six male raiders
	var act2: bool = Act2.WHO.has(who)
	var ascendant: bool = Ascendants.WHO.has(who)
	var restorer: bool = Restorers.WHO.has(who)
	var concord: bool = Concord.WHO.has(who)
	var guide: bool = Guides.WHO.has(who)
	var well: bool = WellFolk.WHO.has(who)
	var trainer: bool = wild or act2 or ascendant or restorer or concord or guide or well or Trainers.WHO.has(who)
	var cast: Dictionary = WildRaiders.one(who) if wild else Act2.one(who) if act2 else Ascendants.one(who) if ascendant else Restorers.one(who) if restorer else Concord.one(who) if concord else Guides.one(who) if guide else WellFolk.one(who) if well else Trainers.one(who) if trainer else {}
	if trainer:
		body.scale = Vector3.ONE * cast["size"]
		body.position.y = cast["lift"]
	mood = cast.get("mood", {})
	holds = cast.get("holds", {})
	if wild: weapon = cast["weapon"]
	if raider:
		body.scale = Vector3.ONE * RAIDERS[who][1]
		weapon = RAIDERS[who][0]
	hero = body.find_child("Skeleton3D", true, false)
	for b: String in cast.get("bones", {}): hero.set_bone_pose_scale(hero.find_bone("J_Bip_" + b), Vector3.ONE * cast["bones"][b])
	var skin := Color(1, 0.97, 0.95)
	var skin_shade := Color(0.80, 0.56, 0.55)
	for m: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
		if m.name.begins_with("Face"): face = m
		for s in m.mesh.get_surface_count():
			var old: BaseMaterial3D = m.mesh.surface_get_material(s)
			var n := old.resource_name
			var p := {"tex": old.albedo_texture, "cut": 0.45}
			var ink := true
			if soldier:
				var cover: Array = [Color("4d5563"), Color(0.50, 0.48, 0.70)] if "Body" in n else [Color("c9b28a"), Color(0.62, 0.52, 0.66)] if "Tops" in n else [Color("5d6672"), Color(0.50, 0.50, 0.72)] if "Bottoms" in n else [Color("5a4034"), Color(0.52, 0.42, 0.58)] if "Shoes" in n else []
				if cover or "HAIR" in n:
					m.set_surface_override_material(s, Looks.figure({"tint": cover[0], "shade": cover[1]}, true, 1.3) if cover else Looks.shader("none.gdshader"))
					continue
			var own: Dictionary = Trainers.body(cast, who, n, DIR) if trainer else {}
			if own: p.merge(own, true)
			elif local and "HAIR_02" in n and who != "olla": p.merge({"tint": Color("ffd35a"), "shade": skin_shade}, true)      # a hairpin
			elif local and "HAIR" in n: p.merge({"tint": Color(VILLAGERS[who][0]) * (1.0 if who == "olla" else 1.15), "shade": VILLAGERS[who][1], "rim": 0.5, "bias": 0.1}, true)
			elif raider and "HAIR" in n:
				if who != "moth":      # they wear the hair of another sample, which is in their gear
					m.set_surface_override_material(s, Looks.shader("none.gdshader"))
					continue
				p.merge({"tint": Color(RAIDERS[who][2]) * (0.7 if "HAIR_02" in n else 1.15), "shade": RAIDERS[who][3], "rim": 0.5, "bias": 0.1}, true)
			elif who == "hero" and "HAIR" in n: p.merge({"tint": Color(1.5, 1.4, 1.7), "shade": Color(0.60, 0.52, 0.80), "rim": 0.6, "bias": 0.1}, true)
			elif "HAIR_02" in n: p.merge({"tint": Color("6f8f98"), "shade": Color(0.50, 0.52, 0.72), "rim": 0.5}, true)
			elif "HAIR" in n: p.merge({"tint": Color("e6e4dc"), "shade": Color(0.56, 0.60, 0.76), "rim": 0.5, "bias": 0.1}, true)
			elif who == "stationmaster" and "Tops" in n: p = {"tint": Color("85795f"), "shade": Color(0.54, 0.48, 0.66)}
			elif who == "stationmaster" and "Body" in n: p = {"tint": Color("5a4034"), "shade": Color(0.52, 0.42, 0.58)}      # leather gloves
			elif who == "stationmaster" and "Shoes" in n: p = {"tint": Color("5a4034"), "shade": Color(0.52, 0.42, 0.58)}
			elif "Face_00_SKIN" in n: p.merge({"tint": skin, "shade": Color(0.88, 0.68, 0.66), "receive": 0.0, "bias": 0.35, "rim": 0.0, "edge": 0.12}, true)
			elif "SKIN" in n: p.merge({"tint": skin, "shade": skin_shade}, true)
			elif "Tops" in n: p.merge({"tex": load(DIR + who + "_top.png")}, true)
			elif "Bottoms" in n and local: p.merge({"tint": Color(0, 0, 0, 0)}, true)      # hidden under the sculpted clothes
			elif "Bottoms" in n: p.merge({"tex": load(DIR + who + "_trousers.png")}, true)
			elif "Shoes" in n: p.merge({"tex": load(DIR + who + "_boots.png")}, true)
			elif "AccessoryNeck" in n: p.merge({"tint": Color(0, 0, 0, 0)}, true)
			else:
				ink = false
				p.merge({"shade": Color(0.9, 0.88, 0.92), "rim": 0.0, "receive": 0.0, "cut": 0.3}, true)
				if "Iris" in n: p["tex"] = load(DIR + (SOLDIERS[who][6] if soldier else who) + "_iris.png")
				if "Brow" in n: p["tint"] = Color(VILLAGERS[who][2]) if local else Color(cast["brow"]) if trainer else Color(RAIDERS[who][4]) if raider else Color(SOLDIERS[who][4]) if soldier else Color("5a5a62") if who == "rook" else Color("2c2438")
				if "Eyelash" in n or "Eyeline" in n: p["tint"] = Color("3a2226")
				if "EyeExtra" in n: p["tint"] = Color(0, 0, 0, 0)
			m.set_surface_override_material(s, Looks.figure(p, ink, 1.3))
	if local or who == "moth" or (trainer and not cast["male"]): shut = 12; smile = 1
	# clothes and weapons are sculpted for the same skeleton and bind to it by bone name
	nothing = Looks.shader("none.gdshader")
	var looks := WildRaiders.materials(who) if wild else Act2.materials(who) if act2 else Ascendants.materials(who) if ascendant else Restorers.materials(who) if restorer else Concord.materials(who) if concord else Guides.materials(who) if guide else WellFolk.materials(who) if well else Trainers.materials(who) if trainer else _materials()
	if arms:
		weapon = arms
		looks.merge(_materials())
	for file in ([who + "_gear", "soldier_tools"] if soldier else [who + "_gear", "weapons" if who == "stag" else "stationmaster_tools" if who == "stationmaster" else "raider_tools"] + (["stationmaster_glasses"] if who == "stationmaster" else []) if raider else [who + "_gear", "weapons" if weapon == "maul" else "raider_tools"] if wild else [who + "_gear"] + (["weapons_more" if arms in ["harpoon", "cleaver", "bell"] else "weapons"] if arms and not arms in ACT2 else []) if local or trainer else [who + "_gear", "weapons", "weapons_more", "arms", "plates"] if who == "hero" else [who + "_gear", "weapons"]):
		var gear: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in gear.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var n: String = m.mesh.surface_get_material(s).resource_name
				if (soldier or raider or wild) and file in ["soldier_tools", "raider_tools", "stationmaster_tools", "weapons"] and n.get_slice("_", 0) != (weapon if raider or wild else SOLDIERS[who][0]):
					m.set_surface_override_material(s, nothing)
					continue
				parts.append([m, s, n, looks[n]])
			m.get_parent().remove_child(m)
			m.owner = null
			if file == "stationmaster_glasses": m.lod_bias = 32.0  # thin rims vanish in the coarser models
			hero.add_child(m)
			m.skeleton = NodePath("..")
		gear.free()
	wear(weapon, outfit)
	# a second, hidden skeleton plays the animation library and the character copies it
	var lib: Node3D = load(DIR + "AnimationLibrary_Godot_Standard.gltf").instantiate()
	add_child(lib)
	lib.visible = false
	moves = lib.find_children("*", "Skeleton3D", true, false)[0]
	player = lib.find_children("*", "AnimationPlayer", true, false)[0]
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("A_TPose")
	player.advance(0)
	var pairs := {"hips": "C_Hips", "spine.001": "C_Spine", "spine.002": "C_Chest", "spine.003": "C_UpperChest", "neck": "C_Neck", "head": "C_Head"}
	for side in ["L", "R"]:
		var limbs := {"shoulder": "Shoulder", "upper_arm": "UpperArm", "forearm": "LowerArm", "hand": "Hand", "thigh": "UpperLeg", "shin": "LowerLeg", "foot": "Foot", "toe": "ToeBase"}
		for a in limbs: pairs["%s.%s" % [a, side]] = "%s_%s" % [side, limbs[a]]
		for a in FINGERS:
			for i in [1, 2, 3]: pairs["%s.0%d.%s" % [a, i, side]] = "%s_%s%d" % [side, FINGERS[a], i]
	for a: String in pairs:
		var from := moves.find_bone("DEF-" + a)
		if from < 0: from = moves.find_bone("DEF-" + a.replace(".", "_"))
		var to := hero.find_bone("J_Bip_" + pairs[a])
		if from < 0 or to < 0:
			push_warning("no bone for " + a)
			continue
		links.append([from, to, moves.get_bone_global_pose(from).basis.get_rotation_quaternion().inverse()])
	links.sort_custom(func(x, y): return x[1] < y[1])
	Looks.stuff(looks.values())
	Looks.face(self)
	hips_rest = moves.get_bone_global_pose(links[0][0]).origin
	hips_ratio = hero.get_bone_global_rest(links[0][1]).origin.y / hips_rest.y
	for b in hero.get_bone_count():
		if "HairJoint" in hero.get_bone_name(b): hair.append(b)
	for i in hero.get_bone_count():
		if hero.get_bone_name(i) == "J_Bip_R_Hand": hand = i
	play("Idle", 0.0)
	animate(0.0)

func _materials() -> Dictionary:
	var steel := Color(0.52, 0.50, 0.66)
	var cloth := Color(0.46, 0.46, 0.70)
	var c := func(tint: String, shade := Color(0.62, 0.55, 0.72), more := {}, ink := true) -> ShaderMaterial:
		var p := {"tint": Color(tint), "shade": shade}
		p.merge(more, true)
		return Looks.figure(p, ink)
	var warm := Color(0.62, 0.55, 0.72)
	var looks := {
		"blade": c.call("c9d0d0", steel, {"gloss": 0.6}), "paint": c.call("f0b42a", warm, {}, false), "grip": c.call("5b3526"),
		"maul_cog": c.call("c4642f", Color(0.56, 0.42, 0.56), {"gloss": 0.35}), "maul_head": c.call("8f989c", steel, {"gloss": 0.5}), "maul_band": c.call("f0b42a", steel, {}, false), "maul_grip": c.call("4a3330"),
		"axe_sign": c.call("ffc53a", Color(0.70, 0.52, 0.48), {"gloss": 0.4}), "axe_ink": c.call("38303a", steel, {}, false), "axe_grip": c.call("7d4a34"),
		"harpoon_pole": c.call("a8713d"), "harpoon_head": c.call("a9c4c8", steel, {"gloss": 0.6}), "harpoon_rope": c.call("d9543a", Color(0.60, 0.40, 0.52)),
		"cleaver_steel": c.call("d5dcdc", steel, {"gloss": 0.6}), "cleaver_wave": c.call("e8622c", steel, {}, false), "cleaver_grip": c.call("7d4a34"),
		"bell_cup": c.call("e6b04a", Color(0.62, 0.48, 0.52), {"gloss": 0.6}), "bell_rings": c.call("b9793a", Color(0.60, 0.44, 0.52), {"gloss": 0.5}), "bell_pole": c.call("5b3526")}
	if who == "hero": looks.merge(_arms(c, steel, warm))
	if who == "hero":
		var plum := Color(0.50, 0.40, 0.66)
		var dark := Color(0.46, 0.44, 0.68)
		var gold: ShaderMaterial = c.call("e9b44c", Color(0.62, 0.46, 0.50), {"gloss": 0.5})
		looks.merge({"cape": c.call("6b2f5c", plum, {"cloth": 0.26}), "cape_trim": c.call("f2c063", Color(0.62, 0.50, 0.60), {"cloth": 0.26}, false), "yoke": c.call("6b2f5c", plum),
			"skirt": c.call("35304e", dark, {"cloth": 0.10}), "skirt_trim": c.call("f2c063", Color(0.62, 0.50, 0.60), {"cloth": 0.10}, false), "shoulder": c.call("5b6078", steel, {"gloss": 0.6}), "shoulder_edge": gold,
			"vambrace": c.call("5b6078", steel, {"gloss": 0.6}), "bands": gold, "greave_l": c.call("5b6078", steel, {"gloss": 0.6}), "greave_r": c.call("5b6078", steel, {"gloss": 0.6}),
			"clasp": gold, "belt": c.call("3a2830"), "buckle": gold, "boot_l": c.call("3d2c38"), "boot_r": c.call("3d2c38"),
			"chest": c.call("e9e4d6", steel, {"gloss": 0.35}), "chest_paint": c.call("e8622c", Color(0.62, 0.42, 0.52), {}, false), "pads": c.call("e8622c", Color(0.62, 0.42, 0.52), {"gloss": 0.35}), "tassets": c.call("8f989c", steel, {"gloss": 0.4}), "bolts": gold, "chest_rim": gold, "pads_rim": gold, "tassets_rim": gold})
		return looks
	if RAIDERS.has(who):
		var dusk := Color(0.50, 0.42, 0.68)
		var ember := Color(0.58, 0.38, 0.54)
		var ivory := Color(0.68, 0.60, 0.74)
		var bone: ShaderMaterial = c.call("f1e8d4", ivory)
		var gold: ShaderMaterial = c.call("e0aa4a", Color(0.60, 0.44, 0.50), {"gloss": 0.5})
		var iron: ShaderMaterial = c.call("6b7086", steel, {"gloss": 0.6})
		var hide: ShaderMaterial = c.call("5a3a2c", Color(0.56, 0.42, 0.56))
		var dark: ShaderMaterial = c.call("352c3a", dusk)
		var hung := func(t: String, s: Color, sway := 0.26, ink := true) -> ShaderMaterial: return c.call(t, s, {"cloth": sway}, ink)
		looks.merge({"sabre": c.call("b9d4d6", steel, {"gloss": 0.7}), "sabre_gold": gold, "sabre_grip": hide, "glaive": c.call("c9c4dc", steel, {"gloss": 0.7}), "glaive_mark": c.call("d9688a", ember, {}, false), "glaive_pole": dark, "glaive_wrap": c.call("d9688a", ember)})
		if not who in ["moth", "stationmaster"]: looks["strands"] = c.call(RAIDERS[who][2], RAIDERS[who][3], {"tex": load(DIR + who + "_hair.png"), "cut": 0.45, "rim": 0.5, "bias": 0.1})
		match who:
			"stag": looks.merge({"m_mask": bone, "m_paint": c.call("b8322e", ember, {}, false), "m_ear": c.call("8a5a3c", ember), "m_antler": c.call("a87c50", Color(0.60, 0.46, 0.56)), "m_ring": gold, "fur": c.call("b8a48c", Color(0.60, 0.50, 0.64)), "cape": hung.call("7e2230", Color(0.50, 0.32, 0.54)), "cape_band": hung.call("e0aa4a", Color(0.60, 0.44, 0.50), 0.26, false),
				"strap": hide, "studs": gold, "belt": hide, "buckle": gold, "sash": c.call("b8322e", ember), "arm": hide, "arm_rim": gold, "boot_l": dark, "boot_r": dark, "shin_l": iron, "shin_r": iron, "rim_l": gold, "rim_r": gold})
			"peacock":
				var teal := Color(0.40, 0.42, 0.70)
				looks.merge({"m_cloth": c.call("2a2f4e", dusk), "m_hem": c.call("2a7f86", teal, {}, false), "tail0": hung.call("1f6f78", teal), "tail1": hung.call("2a8f8c", teal), "tail_rim": hung.call("e0aa4a", Color(0.60, 0.44, 0.50), 0.26, false), "tail_eye": hung.call("f0c860", Color(0.62, 0.50, 0.56), 0.26, false), "tail_dot": hung.call("2b2f66", dusk, 0.26, false), "tail_quill": hung.call("185058", teal, 0.26, false),
					"strap": hide, "studs": gold, "sash": c.call("f0e2c4", ivory), "tasset": hung.call("1f6f78", teal, 0.10), "belt": hide, "buckle": gold, "pauldron": c.call("2a7f86", teal, {"gloss": 0.5}), "pauldron_rim": c.call("164a56", teal), "arm": c.call("2c3550", dusk, {"gloss": 0.6}), "arm_rim": gold, "boot_l": dark, "boot_r": dark, "shin_l": c.call("2c3550", dusk, {"gloss": 0.6}), "shin_r": c.call("2c3550", dusk, {"gloss": 0.6})})
			"stationmaster":
				var night := Color(0.46, 0.46, 0.72)
				var field: ShaderMaterial = c.call("85795f", Color(0.54, 0.48, 0.66))
				var slate: ShaderMaterial = c.call("434f5e", night)
				var pale: ShaderMaterial = c.call("e4e2da", steel, {"gloss": 0.5})
				var white: ShaderMaterial = c.call("f7f6f8", Color(0.68, 0.70, 0.88), {"rim": 0.3})
				var line: ShaderMaterial = c.call("d08a3a", Color(0.62, 0.46, 0.54), {}, false)
				var boots: ShaderMaterial = c.call("5a4034", Color(0.52, 0.42, 0.58), {"gloss": 0.4})
				var rune := Looks.shader("glow.gdshader", {"tint": Color("4fe6d8"), "power": 1.15})
				var crystal := Looks.shader("glow.gdshader", {"tint": Color("7df5e6"), "power": 1.2})
				looks = {"jacket": field, "collar": slate, "collar_line": line, "cuffs": slate, "cuff_line": line, "skirt": field, "skirt_line": line, "skirt_rune": rune, "belt": hide, "buckle": gold, "strap": hide, "pouch": c.call("8f6f4a", Color(0.60, 0.48, 0.58)), "pouch_flap": hide,
					"cuirass": pale, "cuirass_rim": line, "cuirass_rune": rune, "plate": pale, "plate_rim": line, "gem": crystal, "gem_ring": gold, "bracer": pale, "bracer_rim": line, "bracer_rune": rune, "shin_l": pale, "shin_r": pale, "boot_l": boots, "boot_r": boots,
					"cape": hung.call("434f5e", night), "cape_line": hung.call("d08a3a", Color(0.62, 0.46, 0.54), 0.26, false), "cape_dial": hung.call("6ff0e2", Color(0.72, 0.84, 0.92), 0.26, false), "mantle": slate, "mantle_line": line, "locks": white, "beard": white, "beard_deep": c.call("dcdcec", Color(0.62, 0.62, 0.84)),
					"shades": Looks.shader("glow.gdshader", {"tint": Color("ff9a2e"), "power": 1.1}), "shade_shine": Looks.shader("glow.gdshader", {"tint": Color("fff0c8"), "power": 1.1}), "shade_frame": c.call("2c313c", night, {"gloss": 0.7}), "shade_bolt": gold,
					"clock": c.call("fff8e8", ivory), "clock_rim": gold, "clock_ink": c.call("2a2430", dusk, {}, false), "minute": c.call("5a6684", steel, {"gloss": 0.8}), "minute_gold": gold, "minute_grip": hide}
			"moth": looks.merge({"m_mask": c.call("3a2c4e", dusk, {"gloss": 0.3}), "m_eye": c.call("e06a92", ember, {"gloss": 1.0}), "m_feeler": c.call("e8d8c0", ivory), "ruff": c.call("d8c6bc", ivory), "wing": hung.call("6a5482", dusk), "wing_rim": hung.call("ecd9bc", ivory, 0.26, false), "veins": hung.call("4c3a64", dusk, 0.26, false), "spot": hung.call("ecd9bc", ivory, 0.26, false), "spot_in": hung.call("d9688a", ember, 0.26, false), "spot_dot": hung.call("2a2038", dusk, 0.26, false),
				"clasp": gold, "arm": dark, "arm_rim": gold, "boot_l": dark, "boot_r": dark, "shin_l": c.call("6b6088", steel, {"gloss": 0.6}), "shin_r": c.call("6b6088", steel, {"gloss": 0.6}), "rim_l": gold, "rim_r": gold})
		return looks
	if SOLDIERS.has(who):
		var night := Color(0.46, 0.44, 0.72)
		var ivory := Color(0.70, 0.66, 0.84)
		var sand := Color(0.62, 0.52, 0.66)
		var accent: String = {"conductor": "a8433a", "postman": "3f7f94", "guard": "e08a34"}[who]
		var serge: ShaderMaterial = c.call("c9b28a", sand)
		var slate: ShaderMaterial = c.call("5f7082", Color(0.48, 0.48, 0.72))
		var brass: ShaderMaterial = c.call("d09a4a", Color(0.60, 0.44, 0.50), {"gloss": 0.6})
		var iron: ShaderMaterial = c.call("8d95a4", steel, {"gloss": 0.6})
		var pale: ShaderMaterial = c.call("e4e2da", steel, {"gloss": 0.5})
		var hide: ShaderMaterial = c.call("7a4c34", Color(0.56, 0.42, 0.56))
		var dark: ShaderMaterial = c.call("3f4654", night, {"gloss": 0.4})
		var trim: ShaderMaterial = c.call(accent, Color(0.58, 0.42, 0.56))
		var line: ShaderMaterial = c.call(accent, Color(0.58, 0.42, 0.56), {}, false)
		var rune := Looks.shader("glow.gdshader", {"tint": Color("4fe6d8"), "power": 1.15})
		var red_flat: ShaderMaterial = c.call("d8432f", Color(0.60, 0.38, 0.54), {}, false)
		var glow := Looks.shader("glow.gdshader", {"tint": Color("7df5e6"), "power": 1.2})
		looks = {"strands": c.call(SOLDIERS[who][2], SOLDIERS[who][3], {"tex": load(DIR + SOLDIERS[who][5] + "_hair.png"), "cut": 0.45, "rim": 0.5, "bias": 0.1}), "mask": pale, "mask_trim": trim, "mask_slots": c.call("3f4654", night, {}, false), "pod": iron, "pod_gem": glow, "hose": dark, "hose_box": iron, "tank": glow,
			"plate": pale, "plate_rim": line, "gem": glow, "gem_ring": brass, "bracer": pale, "bracer_rim": line, "bracer_rune": rune, "shin_l": pale, "shin_r": pale, "skirt_rune": rune,
			"jacket": serge, "collar": slate, "collar_line": line, "cuffs": slate, "cuff_line": line, "clock": c.call("fff6e2", ivory), "clock_rim": brass, "clock_ink": c.call("2a2430", night, {}, false), "boot_l": c.call("5a4034", sand, {"gloss": 0.4}), "boot_r": c.call("5a4034", sand, {"gloss": 0.4}), "flapfront": slate if who == "conductor" else serge, "flap_line": line, "buttons": brass,
			"skirt": serge, "skirt_line": line, "skirt_patch": slate, "skirt_stitch": c.call("fff0d0", warm, {}, false), "belt": hide, "buckle": brass, "strap": hide,
			"cap": slate, "cap_band": trim, "visor": c.call("3f4654", night, {"gloss": 0.9}), "badge": brass, "flap": serge,
			"satchel": hide, "clips": brass, "tape": c.call("fff0cf", ivory), "changer": iron,
			"sack": c.call("8f6f4a", Color(0.62, 0.50, 0.60)), "sack_rim": hide, "sack_ink": c.call("fff0d0", warm, {}, false), "letters": c.call("fffaf0", ivory), "letters_ink": red_flat, "stamps": hide,
			"helmet": pale, "helm_line": line, "crest": trim, "lamp_ring": brass, "lamp_glass": glow, "pelerine": slate, "pel_line": line, "pel_clasp": brass, "lantern": iron, "fire": glow,
			"punch": iron, "punch_head": pale, "punch_brass": brass, "stamp": hide, "stamp_iron": iron, "stamp_ink": rune, "sign": c.call("d8432f", Color(0.60, 0.38, 0.54), {"gloss": 0.3}), "sign_ink": c.call("fffaf0", ivory, {}, false), "sign_pole": c.call("f7f2e6", ivory), "sign_stripe": red_flat, "sign_iron": iron}
		return looks
	if VILLAGERS.has(who):
		var brick := Color(0.60, 0.40, 0.52)
		var teal := Color(0.44, 0.50, 0.72)
		var hide: ShaderMaterial = c.call("a8683c", Color(0.58, 0.44, 0.56))
		var brass: ShaderMaterial = c.call("e6b04a", Color(0.62, 0.48, 0.52), {"gloss": 0.6})
		looks = {"skirt": c.call("b84a34", brick), "hem": c.call("f6e2b4", warm, {}, false), "scarf": c.call("d9543a", brick), "ladle": brass,
			"trousers": c.call("5a6b52", Color(0.48, 0.48, 0.64)), "apron": hide, "pocket": c.call("8a5230", Color(0.56, 0.42, 0.56), {}, false), "straps": c.call("6b3f28", warm), "gloves": c.call("e0a04a", Color(0.62, 0.46, 0.54)), "bag": c.call("4f8391", teal), "treats": c.call("f2c46a", warm),
			"goggle_strap": c.call("5a3a2c", warm), "goggles": brass, "lenses": c.call("7fe0e6", teal, {"gloss": 0.9}, false), "boot_l": c.call("6d4128", warm), "boot_r": c.call("6d4128", warm),
			"robe": c.call("f1ecdf", Color(0.62, 0.62, 0.78)), "waves": c.call("4aa3b8", teal, {}, false), "over": c.call("2f7d93", teal), "trim": c.call("f2d58a", warm, {}, false), "sash": c.call("e88a5a", brick), "sleeves": c.call("f1ecdf", Color(0.62, 0.62, 0.78)), "cuffs": c.call("4aa3b8", teal),
			"shawl": c.call("1f5c78", teal), "fringe": c.call("f2d58a", warm, {}, false), "pendant": c.call("9fefff", teal, {"gloss": 0.9}), "brooch": brass}
		return looks
	var scarf := Color(0.60, 0.36, 0.50)
	var iron: ShaderMaterial = c.call("9c9f9c", steel, {"gloss": 0.35})
	looks.merge({"scarf": c.call("cf4526", scarf), "tails": c.call("cf4526", scarf, {"cloth": 0.26}), "coat": c.call("4a5a63", cloth, {"cloth": 0.10}), "patch": c.call("a8713d", warm, {"cloth": 0.10}, false), "stitches": c.call("ecdcb8", warm, {"cloth": 0.10}, false),
		"belt": c.call("5f3a26"), "pouches": c.call("8a5a34"), "strap": c.call("5f3a26"), "bandage": c.call("eadfc6", Color(0.66, 0.58, 0.68)), "teeth": c.call("f4ead0", Color(0.68, 0.58, 0.64)),
		"boot_l": c.call("6d4128"), "boot_r": c.call("6d4128"), "guard": iron, "wraps": c.call("a07a50"), "plate": c.call("d9722e", Color(0.58, 0.42, 0.52), {"gloss": 0.3}), "plate_paint": c.call("f1e6cc", warm, {}, false), "rivets": iron})
	return looks

## The axes and magic weapons of tools/sculpt/arms.py.
func _arms(c: Callable, steel: Color, warm: Color) -> Dictionary:
	var brass := Color(0.62, 0.46, 0.52)
	var glow := func(tint: String, power := 1.2) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	return {
		"anchor_blade": c.call("2f7f86", Color(0.44, 0.46, 0.68), {"gloss": 0.4}), "anchor_edge": c.call("dce8e6", steel, {"gloss": 0.7}, false), "anchor_shank": c.call("3f5a66", steel, {"gloss": 0.4}), "anchor_rope": c.call("e8d3a2", warm), "anchor_ring": c.call("e9b44c", brass, {"gloss": 0.6}),
		"fan_blades": c.call("9fdcc0", Color(0.50, 0.58, 0.74), {"gloss": 0.5}), "fan_stripe": c.call("fff4dc", warm, {}, false), "fan_hub": c.call("e6b04a", brass, {"gloss": 0.6}), "fan_grip": c.call("c8503a", Color(0.58, 0.40, 0.54)), "fan_chain": c.call("e6b04a", brass, {"gloss": 0.6}),
		"lantern_staff": c.call("7a4c34", Color(0.56, 0.42, 0.58)), "lantern_iron": c.call("3c3a52", Color(0.50, 0.46, 0.70), {"gloss": 0.5}), "lantern_glow": glow.call("ffa23a", 1.35), "lantern_leaf": c.call("86b04a", Color(0.46, 0.54, 0.62)),
		"vane_cock": c.call("f0b83c", brass, {"gloss": 0.7}), "vane_comb": c.call("d9432f", Color(0.60, 0.38, 0.52)), "vane_arrow": c.call("4a5a8a", Color(0.46, 0.46, 0.72), {"gloss": 0.5}), "vane_rod": c.call("3a3f5c", Color(0.48, 0.46, 0.72), {"gloss": 0.4}), "vane_coil": c.call("e07a3c", brass, {"gloss": 0.6}, false), "vane_glow": glow.call("ffe95a", 1.35),
		"globe_brass": c.call("e9b44c", brass, {"gloss": 0.6}), "globe_rod": c.call("7a4a8c", Color(0.50, 0.40, 0.66)), "globe_snow": c.call("f7fbff", Color(0.70, 0.78, 0.94), {"rim": 0.0}, false), "globe_house": c.call("d9543a", Color(0.60, 0.40, 0.54), {}, false), "globe_light": glow.call("ffe08a"), "globe_glass": Looks.shader("glass.gdshader", {"tint": Color(0.62, 0.90, 1.0, 0.20), "ink": Color("2f5c8a")})}

## Shows one weapon and one outfit and hides the others.
func wear(new_weapon: String, new_outfit: String) -> void:
	weapon = new_weapon
	outfit = new_outfit
	lead = "R"
	if held and held.weapon != weapon:
		held.queue_free()
		held = null
	if held == null and weapon in ACT2:
		held = Held.new()
		add_child(held)
		held.take(weapon, hero)
		Looks.face(held)
	for p in parts:
		var on := true
		for w in WEAPONS:
			if p[2] in WEAPONS[w]: on = w == weapon
		if p[2] in PLATES: on = outfit in PLATED
		if who == "hero" and p[2] in ["shoulder", "shoulder_edge", "clasp"]: on = not outfit in PLATED      # they would poke through the plates
		p[0].set_surface_override_material(p[1], p[3] if on else nothing)
		if who != "hero": continue
		if not own.has(p[2]): own[p[2]] = p[3].get_shader_parameter("tint")
		p[3].set_shader_parameter("tint", Color(OUTFITS[outfit][p[2]]) if OUTFITS.get(outfit, {}).has(p[2]) else own[p[2]])

## Empties the hand while the weapon flies, and fills it again.
func hold(on: bool) -> void:
	if held:
		held.visible = on
		return
	for p in parts: if p[2] in WEAPONS[weapon]: p[0].set_surface_override_material(p[1], p[3] if on else nothing)

func _pose() -> void:
	var globals := {}
	for l in links:
		var g: Quaternion = moves.get_bone_global_pose(l[0]).basis.get_rotation_quaternion() * l[2]
		g = FACING * g * FACING.inverse()
		globals[l[1]] = g
		var p := hero.get_bone_parent(l[1])
		while p >= 0 and not globals.has(p): p = hero.get_bone_parent(p)
		hero.set_bone_pose_rotation(l[1], (globals[p].inverse() if p >= 0 else Quaternion.IDENTITY) * g)
	var d: Vector3 = moves.get_bone_global_pose(links[0][0]).origin - hips_rest
	hero.set_bone_pose_position(links[0][1], hero.get_bone_rest(links[0][1]).origin + FACING * d * hips_ratio)
	for i in hair.size():
		hero.set_bone_pose_rotation(hair[i], Quaternion(Vector3.RIGHT, sin(clock * 2.1 + i) * 0.035) * Quaternion(Vector3.BACK, sin(clock * 1.6 + i * 0.7) * 0.035))
	if face == null or face.mesh == null: return      # far away: see action/trim.gd
	var blink := 1.0 if fmod(clock + 1.0, 3.7) < 0.13 else 0.0
	face.set_blend_shape_value(shut, blink)
	for i: int in mood: face.set_blend_shape_value(i, mood[i])
	if mood.is_empty(): face.set_blend_shape_value(smile, 0.35)

## Plays a move from the library, blending from the current one. Asking for the move already playing changes nothing but its speed.
func play(move: String, blend := 0.18, speed := 1.0) -> void:
	if player.current_animation == move: player.speed_scale = speed
	else:
		pace = ""
		since = 0.0
		player.speed_scale = speed
		player.play(move, blend)

## Plays a move from its start, even if it is already playing.
func restart(move: String, blend := 0.08, speed := 1.0, from := 0.0) -> void:
	pace = ""
	since = 0.0
	player.stop(true)
	player.speed_scale = speed
	player.play(move, blend)
	player.seek(from, true)

func animate(dt: float) -> void:
	clock += dt
	since += dt
	player.advance(dt * (0.35 + 2.4 * exp(-6.0 * since) if pace == "cut" else 0.55 + 1.5 * exp(-7.0 * since) if pace == "draw" else 1.0))
	_pose()
	if holds: Hands.carry(hero, holds)
	if grasp and grasp_weight > 0.0: Hands.apply(hero, grasp, grasp_weight)
	if held: held.animate(dt)

## Where a point on the blade is now: 0 at the guard, 1 at the tip.
func blade(t: float) -> Vector3:
	if held: return held.along(t, lead, LENGTH[weapon])
	return hero.global_transform * hero.get_bone_global_pose(hand) * Vector3(0.09, -0.02, -0.12 - LENGTH[weapon] * t)

## Where the free hand is.
func hand_place() -> Vector3:
	return hero.global_transform * hero.get_bone_global_pose(hero.find_bone("J_Bip_L_Hand")).origin
