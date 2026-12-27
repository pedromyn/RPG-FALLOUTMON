extends RefCounted
## The swords of Acts 3 and 4, a design: one for each city from Kyoto to the impossible city. Not in the game yet. Models: tools/sculpt/arms_late.py. Place a piece of one with piece() of arms_act2.gd.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["mend", "scales", "tower", "koi", "puzzle", "quill", "crown"]

static func materials() -> Dictionary:
	var steel := Color(0.52, 0.50, 0.66)
	var brass := Color(0.62, 0.46, 0.52)
	var white := Color(0.70, 0.72, 0.90)
	var c := func(tint: String, shade: Color, more := {}, ink := true) -> ShaderMaterial:
		var p := {"tint": Color(tint), "shade": shade}
		p.merge(more, true)
		return Looks.figure(p, ink)
	var glow := func(tint: String, power := 1.2) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	var gold: ShaderMaterial = c.call("ecb243", brass, {"gloss": 0.6})
	var out := {
		"mend_blade": c.call("f4f1ea", white, {"gloss": 0.7}), "mend_gold": gold, "mend_grip": c.call("f0e6d2", Color(0.66, 0.60, 0.74)), "mend_cord": c.call("c2283a", Color(0.58, 0.38, 0.54)),
		"scales_blade": c.call("a8a6b4", Color(0.54, 0.52, 0.70)), "scales_edge": c.call("e4e8f0", steel, {"gloss": 0.7}, false), "scales_cut": c.call("5a5a6c", Color(0.50, 0.48, 0.66)), "scales_brass": c.call("c98d3e", brass, {"gloss": 0.6}), "scales_chain": c.call("4a4658", steel, {"gloss": 0.4}, false),
		"scales_town": c.call("d9805a", Color(0.60, 0.44, 0.58)), "scales_light": glow.call("ffd75a", 1.25), "scales_cloth": c.call("7a2438", Color(0.56, 0.40, 0.56)), "scales_grip": c.call("35303f", Color(0.52, 0.46, 0.68)),
		"tower_stone": c.call("5e6078", Color(0.50, 0.46, 0.70)), "tower_frame": c.call("8e90a2", steel), "tower_light": glow.call("ffd34a", 1.25), "tower_inner": glow.call("ff7a26", 1.35), "tower_cloak": c.call("453f5a", Color(0.52, 0.46, 0.68)), "tower_iron": c.call("8e90a2", steel, {"gloss": 0.5}), "tower_grip": c.call("a8401f", Color(0.56, 0.38, 0.52)),
		"koi_blade": c.call("3fc4c4", Color(0.42, 0.56, 0.84), {"gloss": 0.7, "rim": 0.6}), "koi_flow": glow.call("d6fff4", 1.1), "koi_drop": glow.call("ffe49a", 1.3), "koi_body": c.call("fbf4ea", white, {"gloss": 0.5}), "koi_patch": c.call("f2682c", Color(0.64, 0.42, 0.54), {"gloss": 0.5}, false),
		"koi_fin": c.call("ffb08a", Color(0.70, 0.50, 0.66)), "koi_eye": c.call("1f2038", steel, {"gloss": 0.8}, false), "koi_band": gold,
		"puzzle_red": c.call("d83a34", Color(0.60, 0.38, 0.54), {"gloss": 0.4}), "puzzle_jade": c.call("2f9f86", Color(0.42, 0.52, 0.68), {"gloss": 0.4}), "puzzle_pale": c.call("f3e8d4", Color(0.68, 0.62, 0.78), {"gloss": 0.3}), "puzzle_tip": c.call("ecb243", brass, {"gloss": 0.6}), "puzzle_core": glow.call("ff5ca8", 1.3),
		"puzzle_neon": glow.call("ffe66a", 1.3), "puzzle_gold": gold, "puzzle_lamp": glow.call("ff5a3c", 1.15), "puzzle_cube": c.call("d83a34", Color(0.60, 0.38, 0.54), {"gloss": 0.4}), "puzzle_grip": c.call("23424a", Color(0.46, 0.48, 0.70)),
		"quill_vane": c.call("fff4dc", Color(0.80, 0.70, 0.78)), "quill_ink": c.call("252a5c", Color(0.46, 0.44, 0.74), {"gloss": 0.7}, false), "quill_shaft": gold, "quill_page": c.call("fff6df", Color(0.74, 0.66, 0.76)), "quill_cover": c.call("1f6a78", Color(0.44, 0.50, 0.72)), "quill_gold": gold,
		"quill_well": c.call("2c3478", Color(0.46, 0.44, 0.76), {"gloss": 0.8}), "quill_star": c.call("252a5c", Color(0.46, 0.44, 0.74), {}, false), "quill_grip": c.call("6a3a26", Color(0.56, 0.42, 0.58)),
		"crown_stone": c.call("dcdce6", Color(0.62, 0.62, 0.82)), "crown_line": glow.call("fffbe8", 1.4), "crown_gold": c.call("d9b25a", brass, {"gloss": 0.7}), "crown_halo": glow.call("fff3c4", 1.4), "crown_veil": c.call("ececf2", Color(0.66, 0.66, 0.84)), "crown_grip": c.call("4c4a5e", Color(0.52, 0.48, 0.70)), "crown_tear": glow.call("dfe9ff", 1.2)}
	Looks.stuff(out.values())
	return out
