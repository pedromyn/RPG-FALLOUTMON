extends RefCounted
## The swords of Acts 3 and 4, one for each city from Kyoto to the impossible city: their materials. held.gd puts one in the hand; what they do is in action/late.gd. Models: tools/sculpt/arms_late.py. Place a piece of one with piece() of arms_act2.gd.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["mend", "verdict", "beast", "palms", "twist", "night", "crown"]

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
		"verdict_white": c.call("f6f3ee", white, {"gloss": 0.7}), "verdict_black": c.call("3c3650", Color(0.50, 0.44, 0.70), {"gloss": 0.7}), "verdict_thread": glow.call("ff2f45", 1.2), "verdict_gold": gold, "verdict_day": c.call("efe8dc", white), "verdict_night": c.call("3c3650", Color(0.50, 0.44, 0.70)),
		"beast_hide": c.call("4b2f5e", Color(0.52, 0.40, 0.70), {"gloss": 0.4}), "beast_tooth": c.call("fbf0d8", Color(0.74, 0.62, 0.74), {"gloss": 0.5}), "beast_gum": glow.call("ff3b4e", 1.1), "beast_strap": c.call("7a4a2c", Color(0.56, 0.42, 0.58)), "beast_iron": c.call("9aa0b4", steel, {"gloss": 0.6}),
		"beast_lid": c.call("35243f", Color(0.52, 0.42, 0.70), {"gloss": 0.4}), "beast_eye": glow.call("ffc832", 1.25), "beast_slit": c.call("1c1022", steel, {}, false), "beast_grip": c.call("2a2030", Color(0.52, 0.44, 0.68)),
		"palms_edge": c.call("d8f6f2", Color(0.56, 0.72, 0.90), {"gloss": 0.8, "rim": 0.6}), "palms_glass": c.call("6fd0d6", Color(0.52, 0.66, 0.92), {"gloss": 0.8}, false), "palms_drop": glow.call("ffe08a", 1.3), "palms_hand": c.call("fbf3ea", Color(0.70, 0.70, 0.90), {"gloss": 0.4}), "palms_cuff": c.call("2f7f96", Color(0.44, 0.52, 0.76)), "palms_gold": gold, "palms_tear": glow.call("ffe08a", 1.3), "palms_grip": c.call("22566e", Color(0.44, 0.50, 0.74)),
		"twist_red": c.call("e23a3c", Color(0.62, 0.36, 0.54), {"gloss": 0.7}), "twist_jade": c.call("27a98c", Color(0.40, 0.52, 0.72), {"gloss": 0.7}), "twist_edge": gold, "twist_loop_a": c.call("e23a3c", Color(0.62, 0.36, 0.54), {"gloss": 0.7}), "twist_loop_b": c.call("27a98c", Color(0.40, 0.52, 0.72), {"gloss": 0.7}), "twist_gold": gold, "twist_pearl": glow.call("fff4e2", 1.25), "twist_cord": c.call("c2283a", Color(0.58, 0.38, 0.54)), "twist_grip": c.call("26323e", Color(0.48, 0.46, 0.70)),
		"night_ink": c.call("2b2a6a", Color(0.46, 0.42, 0.78), {"gloss": 0.9, "rim": 0.3}), "night_edge": c.call("dfe6fa", white, {"gloss": 0.8}, false), "night_star": glow.call("ffe48a", 1.35), "night_gold": gold, "night_moon": glow.call("fff2c8", 1.25), "night_grip": c.call("6d2f56", Color(0.56, 0.40, 0.62)),
		"crown_stone": c.call("dcdce6", Color(0.62, 0.62, 0.82)), "crown_line": glow.call("fffbe8", 1.4), "crown_gold": c.call("d9b25a", brass, {"gloss": 0.7}), "crown_halo": glow.call("fff3c4", 1.4), "crown_veil": c.call("ececf2", Color(0.66, 0.66, 0.84)), "crown_grip": c.call("4c4a5e", Color(0.52, 0.48, 0.70)), "crown_tear": glow.call("dfe9ff", 1.2)}
	Looks.stuff(out.values())
	return out
