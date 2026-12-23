extends RefCounted
## The five trainers who wander the areas: their measures and colours, for person.gd.
## The models come from tools/sculpt/trainers.py. Names, jobs and colours are Claude's picks, open to change.

const Looks := preload("res://showcase/looks.gd")

const WARM := Color(0.62, 0.50, 0.66)
const COOL := Color(0.48, 0.50, 0.74)
const PALE := Color(0.68, 0.66, 0.84)
const STEEL := Color(0.52, 0.50, 0.66)

## title: what the player reads. size: how tall. lift: how far soles or wheels raise them. male: which body, for the order of its face shapes.
## hair, hair_shade, streak (the second colour of the hair), brow, skin, skin_shade.
const WHO := {
	"nilo": {"title": "Nilo, parcel courier", "size": 0.97, "lift": 0.0, "male": true, "hair": "b5532e", "hair_shade": Color(0.56, 0.40, 0.54), "streak": "b5532e", "brow": "2c1a20", "skin": "b98058", "skin_shade": Color(0.66, 0.44, 0.50)},
	"lian": {"title": "Lian, skate racer", "size": 1.06, "lift": 0.062, "male": false, "hair": "2f2a3c", "hair_shade": Color(0.46, 0.42, 0.72), "streak": "e0402f", "brow": "2c2433", "skin": "fff4ec", "skin_shade": Color(0.80, 0.56, 0.55)},
	"teru": {"title": "Teru, weather forecaster", "size": 0.96, "lift": 0.0, "male": false, "hair": "c8dcee", "hair_shade": Color(0.56, 0.60, 0.84), "streak": "9cc0e2", "brow": "7f94b8", "skin": "fff6f0", "skin_shade": Color(0.80, 0.58, 0.60)},
	"goro": {"title": "Goro, street cook", "size": 0.97, "lift": 0.0, "male": true, "hair": "2e2830", "hair_shade": Color(0.48, 0.44, 0.66), "streak": "5a5058", "brow": "221c24", "skin": "f0c6a0", "skin_shade": Color(0.74, 0.52, 0.52)},
	"yara": {"title": "Yara, night singer", "size": 1.04, "lift": 0.0, "male": false, "hair": "4a2c5e", "hair_shade": Color(0.48, 0.40, 0.70), "streak": "d8508a", "brow": "34203e", "skin": "c98e66", "skin_shade": Color(0.68, 0.46, 0.52)}}

## Colour of each sculpted part: [colour, shade, hard highlight, drawn with an outline]. Parts made twice (_0, _1, _l, _r) share one entry.
const PARTS := {
	"nilo": {"tail": ["f2b63a", WARM, 0.0, true], "guard": ["8f98a6", STEEL, 0.6, true], "guard_band": ["c98a3c", WARM, 0.6, true], "goggles": ["c98a3c", WARM, 0.6, true], "goggle_glass": ["8fe3e0", COOL, 0.9, false], "goggle_strap": ["4a3038", WARM, 0.0, true],
		"vest": ["f2b63a", WARM, 0.0, true], "vest_edge": ["fff0cf", PALE, 0.0, false], "badge": ["fff0cf", PALE, 0.0, true], "badge_ink": ["d9482f", WARM, 0.0, false], "shorts": ["5b6b4e", COOL, 0.0, true], "shorts_roll": ["7d8e68", COOL, 0.0, true], "shorts_patch": ["d9825a", WARM, 0.0, false], "cord": ["f1e2bf", WARM, 0.0, true],
		"spring": ["e2502f", Color(0.60, 0.40, 0.54), 0.6, true], "piston": ["b9c0c8", STEEL, 0.7, true], "cup": ["c98a3c", WARM, 0.6, true], "rubber": ["3a343e", COOL, 0.3, true], "boot": ["8a5230", WARM, 0.0, true],
		"cage": ["cfd6d8", STEEL, 0.6, true], "fan": ["7cc7c2", COOL, 0.3, true], "hub": ["2f8f86", COOL, 0.4, true], "hub_cap": ["fff0cf", PALE, 0.4, true], "streamer": ["e2502f", Color(0.60, 0.40, 0.54), 0.0, true],
		"strap": ["6b3f28", WARM, 0.0, true], "bag": ["a8683c", WARM, 0.0, true], "bag_clip": ["e6b04a", WARM, 0.6, true], "parcel": ["d8b078", WARM, 0.0, true], "parcel_string": ["d9482f", WARM, 0.0, false], "wrap": ["fff0cf", PALE, 0.0, true]},
	"lian": {"buns": ["2f2a3c", COOL, 0.0, true], "ties": ["e0402f", Color(0.60, 0.38, 0.54), 0.0, true], "studs": ["f0c04a", WARM, 0.6, true], "under": ["2b2834", COOL, 0.0, true], "jacket": ["e0402f", Color(0.60, 0.38, 0.54), 0.25, true], "jacket_line": ["fff6e6", PALE, 0.0, false], "collar": ["2b2834", COOL, 0.0, true],
		"emblem": ["fff6e6", PALE, 0.0, false], "number": ["2b2834", COOL, 0.0, false], "plates": ["fff6e6", PALE, 0.35, true], "plates_ink": ["2f4c86", COOL, 0.0, false], "plates_low": ["f4bf3e", WARM, 0.35, true], "plates_low_ink": ["33303c", COOL, 0.0, false], "belt": ["33303c", COOL, 0.3, true], "buckle": ["f0c04a", WARM, 0.6, true], "shorts": ["2b2834", COOL, 0.0, true],
		"sock": ["33303f", COOL, 0.0, true], "sock_line": ["e0402f", Color(0.60, 0.38, 0.54), 0.0, false], "knee": ["f0c04a", WARM, 0.5, true], "skate": ["fff6e6", PALE, 0.3, true], "skate_sole": ["33303c", COOL, 0.4, true], "wheel": ["e0402f", Color(0.60, 0.38, 0.54), 0.4, true], "wheel_hub": ["f0c04a", WARM, 0.6, true], "tail_shell": ["8f98a6", STEEL, 0.6, true], "tail_light": ["ff4a2a", WARM, -1.4, false],
		"short": ["2b2834", COOL, 0.0, true], "rim": ["cfd6de", STEEL, 0.7, true], "reflector": ["ff8a2a", WARM, 0.7, true], "tyre": ["33303c", COOL, 0.3, true], "scarf": ["fff6e6", PALE, 0.0, true], "flag": ["fff6e6", PALE, 0.0, true], "flag_checks": ["2b2834", COOL, 0.0, false], "gloves": ["2b2834", COOL, 0.0, true]},
	"teru": {"suit": ["2c3a63", COOL, 0.0, true], "suit_line": ["f6c23a", WARM, 0.0, false], "legging": ["2c3a63", COOL, 0.0, true], "coat": ["f3f1ea", PALE, 0.25, true], "coat_line": ["4a9fd0", COOL, 0.0, false], "tail": ["f3f1ea", PALE, 0.0, true], "tail_line": ["4a9fd0", COOL, 0.0, false], "belt": ["6b4632", WARM, 0.0, true], "buckle": ["f0c04a", WARM, 0.7, true],
		"hood": ["f3f1ea", PALE, 0.0, true], "ribbon": ["2f6fb0", COOL, 0.0, true], "bell": ["f0c04a", WARM, 0.7, true], "boot": ["f6c23a", WARM, 0.5, true], "boot_sole": ["e08a2a", WARM, 0.0, true], "umbrella": ["3f86c4", COOL, 0.2, true], "umbrella_line": ["f3f1ea", PALE, 0.0, false], "umbrella_rod": ["8a5a3a", WARM, 0.3, true],
		"wind_arms": ["c98a3c", WARM, 0.6, true], "wind_cups": ["e0503a", WARM, 0.4, true], "strap": ["6b4632", WARM, 0.0, true], "sun": ["f6b02a", WARM, 0.5, true], "cloud": ["ffffff", PALE, 0.0, true], "rain": ["4aa0e6", COOL, 0.8, true], "sign_string": ["8a5a3a", WARM, 0.0, false]},
	"goro": {"band": ["f4ecd8", PALE, 0.0, true], "band_spot": ["c9402f", WARM, 0.0, false], "band_ends": ["f4ecd8", PALE, 0.0, true], "tail": ["2f3f74", COOL, 0.0, true], "tail_line": ["f4ecd8", PALE, 0.0, false], "boot": ["4a3436", WARM, 0.0, true], "stick": ["c99a5a", WARM, 0.0, true], "ball_0": ["8fbf6a", COOL, 0.3, true], "ball_1": ["fff6e6", PALE, 0.3, true], "ball_2": ["f29aa0", WARM, 0.3, true], "bandage": ["f4ecd8", PALE, 0.0, true],
		"happi": ["2f3f74", COOL, 0.0, true], "happi_band": ["f4ecd8", PALE, 0.0, true], "happi_cuff": ["c9402f", WARM, 0.0, true], "happi_hem": ["f4ecd8", PALE, 0.0, false], "obi": ["c9402f", WARM, 0.0, true], "obi_knot": ["c9402f", WARM, 0.0, true], "trousers": ["5a5060", COOL, 0.0, true], "trouser": ["5a5060", COOL, 0.0, true], "wraps": ["f4ecd8", PALE, 0.0, true],
		"wok": ["565a68", STEEL, 0.5, true], "wok_rim": ["8d93a0", STEEL, 0.7, true], "dish_horn": ["d8d2c2", PALE, 0.4, true], "ladle_grip": ["a06a3e", WARM, 0.0, true], "ladle": ["b9c0c8", STEEL, 0.8, true], "steamer": ["d8a860", WARM, 0.0, true], "steamer_rim": ["a06a3e", WARM, 0.0, true], "cakes": ["fff6ea", PALE, 0.0, true]},
	"yara": {"lining": ["d8508a", WARM, 0.0, false], "stocking": ["28244a", COOL, 0.0, true], "stocking_top": ["f0c04a", WARM, 0.6, true], "boot": ["28244a", COOL, 0.4, true], "boot_trim": ["f0c04a", WARM, 0.6, true], "gown": ["2a3270", COOL, 0.12, true], "bodice": ["2a3270", COOL, 0.12, true], "bodice_edge": ["f0c04a", WARM, 0.6, true], "keys": ["fff8ea", PALE, 0.0, false], "keys_black": ["1c1a28", COOL, 0.0, false], "hem_line": ["f0c04a", WARM, 0.5, false], "records": ["1f1c2a", COOL, 0.0, true], "labels": ["e8503f", WARM, 0.0, false], "waist": ["f0c04a", WARM, 0.6, true],
		"wires": ["2a2436", COOL, 0.0, true], "bulbs": ["ffd77a", WARM, -1.25, false], "sockets": ["2a2436", COOL, 0.0, false], "phones_band": ["f0c04a", WARM, 0.6, true], "phones": ["d8508a", WARM, 0.5, true], "phones_ring": ["f0c04a", WARM, 0.6, true], "phones_pad": ["2a2436", COOL, 0.0, true], "star": ["f0c04a", WARM, 0.6, true], "gloves": ["2f3a78", COOL, 0.3, true], "glove_edge": ["f0c04a", WARM, 0.6, true], "choker": ["2a2436", COOL, 0.3, true],
		"mic": ["c8ccd6", STEEL, 0.9, true], "mic_mesh": ["3a3644", COOL, 0.0, true], "mic_cable": ["2a2436", COOL, 0.0, true]}}
const SWAY := {"streamer": 0.18, "flag": 0.18, "flag_checks": 0.18, "band_ends": 0.18, "tail": 0.16, "tail_line": 0.16, "gown": 0.16, "lining": 0.16, "keys": 0.16, "keys_black": 0.16, "hem_line": 0.16}      # cloth that moves in the wind

static func materials(who: String) -> Dictionary: return dress(PARTS[who], SWAY)
static func dress(parts: Dictionary, sway: Dictionary) -> Dictionary:
	var out := {}
	for n: String in parts:
		var a: Array = parts[n]
		if a[2] < 0.0: out[n] = Looks.shader("glow.gdshader", {"tint": Color(a[0]), "power": -a[2]})      # it shines
		else:
			var p := {"tint": Color(a[0]), "shade": a[1], "gloss": a[2]}
			if sway.has(n): p["cloth"] = sway[n]
			out[n] = Looks.figure(p, a[3])
	for n: String in out.keys():
		for side in ["_0", "_1", "_l", "_r"]: if not out.has(n + side): out[n + side] = out[n]
	return out

## The look of one surface of the body, by the name of its material. Empty for the eyes and the face lines, which person.gd draws itself.
static func one(who: String) -> Dictionary: return WHO[who]
static func body(w: Dictionary, who: String, n: String, dir: String) -> Dictionary:
	if "HAIR" in n:
		var second := "HAIR_02" in n or "HairBack" in n and who == "teru"
		return {"tint": Color(w["streak"] if second else w["hair"]) * 1.15, "shade": w["hair_shade"], "rim": 0.45, "bias": 0.1}
	if "Face_00_SKIN" in n: return {"tint": Color(w["skin"]), "shade": Color(w["skin_shade"]).lerp(Color.WHITE, 0.22), "receive": 0.0, "bias": 0.35, "rim": 0.0, "edge": 0.12}
	if "SKIN" in n: return {"tint": Color(w["skin"]), "shade": w["skin_shade"]}
	for part in [["Tops", "_top.png"], ["Shoes", "_boots.png"]]:
		if part[0] in n and ResourceLoader.exists(dir + who + part[1]): return {"tex": load(dir + who + part[1])}
	if "CLOTH" in n: return {"tint": Color(0, 0, 0, 0)}
	return {}
