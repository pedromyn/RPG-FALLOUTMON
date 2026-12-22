extends Node3D
## An anime character: a dressed VRoid sample, moved by the Quaternius animation library.
## `who` picks the hero, Rook or a villager. `wear` changes the weapon and the outfit.

const Looks := preload("res://showcase/looks.gd")
const DIR := "res://showcase/"
const FINGERS := {"f_index": "Index", "f_middle": "Middle", "f_ring": "Ring", "f_pinky": "Little", "thumb": "Thumb"}
const FACING := Quaternion(0, 1, 0, 0)  # the character faces -Z, the animation library +Z

## Which parts belong to which weapon and outfit; everything else is always worn.
const WEAPONS := {"blade": ["blade", "paint", "grip"], "maul": ["maul_cog", "maul_head", "maul_band", "maul_grip"], "axe": ["axe_sign", "axe_ink", "axe_grip"]}
const PLATES := ["chest", "chest_rim", "chest_paint", "pads", "pads_rim", "tassets", "tassets_rim", "bolts"]
## Villagers: hair, the shade of the hair, brows, size.
const VILLAGERS := {"olla": ["b5673c", Color(0.62, 0.44, 0.52), "7a4028", 1.14], "tamsin": ["f08a4a", Color(0.64, 0.42, 0.52), "8a4a2a", 1.0], "wenna": ["d6e0f2", Color(0.56, 0.60, 0.82), "7f8bb0", 1.0]}
## Soldiers: the tool they carry and their size. They stand in the hero's body, hidden from head to foot.
const SOLDIERS := {"conductor": ["punch", 1.04], "postman": ["stamp", 0.98], "guard": ["sign", 1.10]}
## The masked raiders of the wild, each dressed as the monster they love: weapon, size, then the colours of gloves, sleeves, trousers and shoes.
const RAIDERS := {"stag": ["meter", 1.09, "d8b48a", "4a3560", "3a2c50", "6a3f2c"], "peacock": ["brolly", 1.0, "f2b83c", "2f6f9c", "31406c", "e0503c"], "moth": ["beater", 0.93, "ff5fae", "3a2a5c", "2c2346", "34e0e8"]}
const LENGTH := {"blade": 0.80, "maul": 0.78, "axe": 0.66}

@export var who := "hero"
var weapon := "blade"
var outfit := "coat"
var parts: Array = []      # [mesh, surface, part name, material]
var nothing: ShaderMaterial
var clock := 0.0
var hero: Skeleton3D
var moves: Skeleton3D
var player: AnimationPlayer
var face: MeshInstance3D
var shut := 10     # numbers of the face shapes: closed eyes and a light smile; the villagers' body has them in another order
var smile := 0
var hand := -1
var links: Array = []
var hips_ratio := 1.0
var hips_rest: Vector3
var hair: Array = []

func _ready() -> void:
	var body: Node3D = load(DIR + ("hero" if SOLDIERS.has(who) or RAIDERS.has(who) else who) + "_body.glb").instantiate()
	add_child(body)
	body.rotation.y = PI  # face +Z, like the monsters
	var local: bool = VILLAGERS.has(who)
	if local: body.scale = Vector3.ONE * VILLAGERS[who][3]
	var raider: bool = RAIDERS.has(who)
	var kit: Array = RAIDERS.get(who, SOLDIERS.get(who, []))
	var soldier: bool = not kit.is_empty()              # in sculpted clothes from head to foot
	if soldier: body.scale = Vector3.ONE * kit[1]
	hero = body.find_child("Skeleton3D", true, false)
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
				var cover: Array = [Color("3b2e30"), Color(0.50, 0.44, 0.62)] if "Body" in n else [Color("292524"), Color(0.46, 0.44, 0.72)] if "Tops" in n else [Color("2b2829"), Color(0.46, 0.44, 0.70)] if "Bottoms" in n else [Color("1f1a22"), Color(0.50, 0.44, 0.66)] if "Shoes" in n else []
				if raider and cover:
					var c := Color(kit[2] if "Body" in n else kit[3] if "Tops" in n else kit[4] if "Bottoms" in n else kit[5])
					cover = [c, Color(0.52, 0.46, 0.70).lerp(c, 0.12)]
				m.set_surface_override_material(s, Looks.toon({"tint": cover[0], "shade": cover[1]}, true, 1.3) if cover else Looks.shader("none.gdshader"))
				continue
			if local and "HAIR_02" in n and who != "olla": p.merge({"tint": Color("ffd35a"), "shade": skin_shade}, true)      # a hairpin
			elif local and "HAIR" in n: p.merge({"tint": Color(VILLAGERS[who][0]) * (1.0 if who == "olla" else 1.15), "shade": VILLAGERS[who][1], "rim": 0.5, "bias": 0.1}, true)
			elif who == "hero" and "HAIR" in n: p.merge({"tint": Color(1.5, 1.4, 1.7), "shade": Color(0.60, 0.52, 0.80), "rim": 0.6, "bias": 0.1}, true)
			elif "HAIR_02" in n: p.merge({"tint": Color("6f8f98"), "shade": Color(0.50, 0.52, 0.72), "rim": 0.5}, true)
			elif "HAIR" in n: p.merge({"tint": Color("e6e4dc"), "shade": Color(0.56, 0.60, 0.76), "rim": 0.5, "bias": 0.1}, true)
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
				if "Iris" in n: p["tex"] = load(DIR + who + "_iris.png")
				if "Brow" in n: p["tint"] = Color(VILLAGERS[who][2]) if local else Color("5a5a62") if who == "rook" else Color("2c2438")
				if "Eyelash" in n or "Eyeline" in n: p["tint"] = Color("3a2226")
				if "EyeExtra" in n: p["tint"] = Color(0, 0, 0, 0)
			m.set_surface_override_material(s, Looks.toon(p, ink, 1.3))
	if local: shut = 12; smile = 1
	# clothes and weapons are sculpted for the same skeleton and bind to it by bone name
	nothing = Looks.shader("none.gdshader")
	var looks := _materials()
	for file in ([who + "_gear", "raider_tools" if raider else "soldier_tools"] if soldier else [who + "_gear"] if local else [who + "_gear", "weapons", "plates"] if who == "hero" else [who + "_gear", "weapons"]):
		var gear: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in gear.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count():
				var n: String = m.mesh.surface_get_material(s).resource_name
				if soldier and file.ends_with("_tools") and n.get_slice("_", 0) != kit[0]:
					m.set_surface_override_material(s, nothing)
					continue
				parts.append([m, s, n, looks[n]])
			m.get_parent().remove_child(m)
			m.owner = null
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
		return Looks.toon(p, ink)
	var warm := Color(0.62, 0.55, 0.72)
	var looks := {
		"blade": c.call("c9d0d0", steel, {"gloss": 0.6}), "paint": c.call("f0b42a", warm, {}, false), "grip": c.call("5b3526"),
		"maul_cog": c.call("c4642f", Color(0.56, 0.42, 0.56), {"gloss": 0.35}), "maul_head": c.call("8f989c", steel, {"gloss": 0.5}), "maul_band": c.call("f0b42a", steel, {}, false), "maul_grip": c.call("4a3330"),
		"axe_sign": c.call("ffc53a", Color(0.70, 0.52, 0.48), {"gloss": 0.4}), "axe_ink": c.call("38303a", steel, {}, false), "axe_grip": c.call("7d4a34")}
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
		var dusk := Color(0.56, 0.46, 0.72)
		var ember := Color(0.62, 0.42, 0.56)
		var white: ShaderMaterial = c.call("fff6e4", Color(0.70, 0.66, 0.84))
		var ink: ShaderMaterial = c.call("2c2436", dusk, {}, false)
		var gold: ShaderMaterial = c.call("e9b44c", Color(0.62, 0.46, 0.50), {"gloss": 0.6})
		var iron: ShaderMaterial = c.call("6a7288", steel, {"gloss": 0.6})
		var brown: ShaderMaterial = c.call("8a5230", dusk)
		var flat := func(t: String) -> ShaderMaterial: return c.call(t, dusk, {}, false)
		var lit := func(t: String, power := 1.2) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(t), "power": power})
		looks = {"meter": c.call("8f98ac", steel, {"gloss": 0.5}), "meter_pole": iron, "meter_glass": c.call("bfe0e0", steel, {"gloss": 1.0}, false), "meter_red": flat.call("e0402f"), "meter_lump": c.call("b8aca4", dusk), "meter_tape": c.call("d8432f", ember),
			"brolly": c.call("22a89a", dusk), "brolly_stripe": flat.call("ffd86a"), "brolly_iron": iron, "brolly_hook": brown, "beater": c.call("d8a05a", dusk), "beater_tie": c.call("ff4fa8", ember)}
		match who:
			"stag": looks.merge({"jacket": c.call("4a3560", dusk), "rib": c.call("6a4a80", dusk), "h_hood": c.call("35284a", dusk), "h_sign": white, "h_red": c.call("d8382c", ember, {"gloss": 0.3}, false), "h_rim": iron, "h_eye": lit.call("ffae2e", 1.25), "h_lid": c.call("35284a", dusk), "h_nose": c.call("2c2436", dusk, {"gloss": 0.8}), "h_ink": ink, "h_ear": brown, "h_ear2": c.call("f0a0a0", ember, {}, false),
				"h_pipe": c.call("d07a48", ember, {"gloss": 0.7}), "h_joint": gold, "h_bulb": lit.call("ffe08a", 1.3), "h_string": ink, "h_key": gold, "b_cape": c.call("b0263c", Color(0.54, 0.36, 0.56)), "b_gold": gold, "b_rope": gold, "patch": c.call("3f8f86", dusk), "stitch": flat.call("fff0cf"), "belt": brown, "buckle": gold, "boot_l": brown, "boot_r": brown, "boot_l_gold": gold, "boot_r_gold": gold})
			"peacock": looks.merge({"jacket": c.call("2f6f9c", dusk), "rib": c.call("24507c", dusk), "h_hood": c.call("24507c", dusk), "h_dome": c.call("4f8fc0", steel, {"gloss": 0.8}), "h_beak": c.call("ff7a2e", ember), "h_band": flat.call("fff6e4"), "h_eye": c.call("ffd84a", ember, {"gloss": 0.4}, false), "h_ring": iron, "h_pupil": ink, "h_brow": c.call("24304e", dusk), "h_lamp": iron, "h_fire": lit.call("ffd86a", 1.3), "h_scarf": c.call("e8506a", ember),
				"b_fan0": c.call("ff6f8c", ember), "b_fan1": c.call("ffc04a", ember), "b_fan2": c.call("2fc0a8", dusk), "b_chevron": flat.call("fff0cf"), "b_rib": iron, "b_disc": c.call("d8e4f4", Color(0.74, 0.64, 0.92), {"gloss": 1.0}, false), "b_shine": flat.call("c8a0f0"), "bib": white, "l_kilt": c.call("e8506a", ember), "l_bit0": flat.call("ffc04a"), "l_bit1": flat.call("2fc0a8"), "belt": brown, "stripe": flat.call("ffc04a"),
				"boot_l": c.call("ffc04a", ember), "boot_r": c.call("2fc0a8", dusk), "boot_l_stripe": flat.call("e8506a"), "boot_r_stripe": flat.call("fff0cf")})
			"moth": looks.merge({"jacket": c.call("3a2a5c", dusk), "rib": c.call("ff4fa8", ember), "h_hood": c.call("2c2346", dusk), "h_shell": c.call("4a2f78", dusk, {"gloss": 0.7}), "h_wrap": c.call("8a6ab0", dusk), "h_rim": c.call("241c38", dusk, {"gloss": 0.6}), "h_glass": lit.call("ff4fa8", 1.05), "h_pupil": ink, "h_glint": lit.call("ffffff", 1.1), "h_stick": flat.call("ffe04a"), "h_curl": lit.call("ff4fc0", 1.15), "b_boa": c.call("9a5fd0", dusk),
				"b_wing": c.call("2c2150", dusk), "b_edge": lit.call("2ce8f0", 1.1), "b_ink": lit.call("ff4fa8", 1.0), "b_dots": lit.call("ffe04a", 1.0), "b_bone": brown, "b_pack": c.call("d8a05a", dusk), "l_tutu": c.call("5a3a90", dusk), "l_line": flat.call("2ce8f0"), "belt": c.call("ffe04a", ember), "stripe": flat.call("2ce8f0"), "p_cable": c.call("241c38", dusk), "p_plug": white,
				"boot_l": c.call("4a2f78", dusk), "boot_r": c.call("4a2f78", dusk), "boot_l_stripe": flat.call("ff4fa8"), "boot_r_stripe": flat.call("ffe04a")})
		return looks
	if SOLDIERS.has(who):
		var night := Color(0.46, 0.44, 0.72)
		var ivory := Color(0.70, 0.66, 0.84)
		var serge: ShaderMaterial = c.call("3c3634", night)
		var brass: ShaderMaterial = c.call("b98a42", Color(0.56, 0.42, 0.50), {"gloss": 0.6})
		var iron: ShaderMaterial = c.call("767c8c", steel, {"gloss": 0.6})
		var hide: ShaderMaterial = c.call("54362a", Color(0.56, 0.42, 0.56))
		var red: ShaderMaterial = c.call("d8432f", Color(0.60, 0.38, 0.54))
		var red_flat: ShaderMaterial = c.call("d8432f", Color(0.60, 0.38, 0.54), {}, false)
		var line: ShaderMaterial = c.call({"conductor": "a57c3e", "postman": "a03a2c", "guard": "c2b9a6"}[who], ivory, {}, false)
		var glow := Looks.shader("glow.gdshader", {"tint": Color("ff5a3a"), "power": 1.2})
		looks = {"hood": c.call("231f20", night), "mask": c.call("565a68", steel, {"gloss": 0.5}), "mask_trim": c.call("2b2c37", night, {"gloss": 0.7}), "mask_glass": Looks.shader("glow.gdshader", {"tint": Color("ff3a22"), "power": 1.35}), "mask_strap": hide, "filter": c.call("7d7f86", steel, {"gloss": 0.6}), "filter_holes": c.call("17161d", night, {}, false), "hose": c.call("2b2c37", night, {"gloss": 0.4}), "hose_box": iron, "collar_line": line,
			"jacket": serge, "collar": serge, "cuffs": serge, "cuff_line": line, "clock": c.call("efe4c8", ivory), "clock_rim": brass, "clock_ink": c.call("2a2430", night, {}, false), "boot_l": c.call("261f27", Color(0.52, 0.46, 0.66), {"gloss": 0.4}), "boot_r": c.call("261f27", Color(0.52, 0.46, 0.66), {"gloss": 0.4}), "flapfront": serge, "flap_line": line, "buttons": brass,
			"skirt": serge, "skirt_line": line, "skirt_patch": c.call("5a5148", night, {}, false), "skirt_stitch": c.call("a89a80", warm, {}, false), "belt": hide if who != "guard" else c.call("a89f8e", ivory), "buckle": brass, "strap": hide,
			"cap": serge, "cap_band": c.call("5e1a26", Color(0.52, 0.36, 0.56)) if who == "conductor" else line, "visor": c.call("191a22", night, {"gloss": 0.9}), "badge": brass, "flap": serge,
			"satchel": hide, "clips": brass, "tape": c.call("fff0cf", ivory), "changer": iron,
			"sack": c.call("7d6a4e", Color(0.62, 0.50, 0.60)), "sack_rim": hide, "sack_ink": c.call("b04030", warm, {}, false), "letters": c.call("fffaf0", ivory), "letters_ink": red_flat, "stamps": hide,
			"helmet": c.call("4a4d5a", steel, {"gloss": 0.6}), "helm_line": c.call("b4502a", warm, {}, false), "crest": brass, "lamp_ring": iron, "lamp_glass": glow, "pelerine": serge, "pel_line": line, "pel_clasp": brass, "lantern": iron, "fire": glow,
			"punch": iron, "punch_head": c.call("6a7288", steel, {"gloss": 0.7}), "punch_brass": brass, "stamp": hide, "stamp_iron": iron, "stamp_ink": red, "sign": c.call("d8432f", Color(0.60, 0.38, 0.54), {"gloss": 0.3}), "sign_ink": c.call("fffaf0", ivory, {}, false), "sign_pole": c.call("f7f2e6", ivory), "sign_stripe": red_flat, "sign_iron": iron}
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

## Shows one weapon and one outfit and hides the others.
func wear(new_weapon: String, new_outfit: String) -> void:
	weapon = new_weapon
	outfit = new_outfit
	for p in parts:
		var on := true
		for w in WEAPONS:
			if p[2] in WEAPONS[w]: on = w == weapon
		if p[2] in PLATES: on = outfit == "plates"
		if who == "hero" and p[2] in ["shoulder", "shoulder_edge", "clasp"]: on = outfit != "plates"      # they would poke through the plates
		p[0].set_surface_override_material(p[1], p[3] if on else nothing)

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
	var blink := 1.0 if fmod(clock + 1.0, 3.7) < 0.13 else 0.0
	face.set_blend_shape_value(shut, blink)
	face.set_blend_shape_value(smile, 0.35)

## Plays a move from the library, blending from the current one. Asking for the move already playing changes nothing but its speed.
func play(move: String, blend := 0.18, speed := 1.0) -> void:
	if player.current_animation == move: player.speed_scale = speed
	else:
		player.speed_scale = speed
		player.play(move, blend)

## Plays a move from its start, even if it is already playing.
func restart(move: String, blend := 0.08, speed := 1.0, from := 0.0) -> void:
	player.stop(true)
	player.speed_scale = speed
	player.play(move, blend)
	player.seek(from, true)

func animate(dt: float) -> void:
	clock += dt
	player.advance(dt)
	_pose()

## Where a point on the blade is now: 0 at the guard, 1 at the tip.
func blade(t: float) -> Vector3:
	return hero.global_transform * hero.get_bone_global_pose(hand) * Vector3(0.09, -0.02, -0.12 - LENGTH[weapon] * t)

## Where the free hand is.
func hand_place() -> Vector3:
	return hero.global_transform * hero.get_bone_global_pose(hero.find_bone("J_Bip_L_Hand")).origin
