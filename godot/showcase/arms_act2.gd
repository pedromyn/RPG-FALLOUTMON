extends RefCounted
## The eight weapons of Act 2: their materials, and pieces of them to place freely. Models: tools/sculpt/arms_act2.py.
## They bind to the hands by bone name, like those in arms.glb. Not in the game yet.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["bow", "knife", "chain", "kilij", "saw", "neon", "scythe", "stove"]
const GRIP := Vector3(0.69, 1.512, 0)       # where the right hand holds, in the models' own space; the left one is its mirror

static func materials() -> Dictionary:
	var steel := Color(0.52, 0.50, 0.66)
	var warm := Color(0.62, 0.55, 0.72)
	var brass := Color(0.62, 0.46, 0.52)
	var c := func(tint: String, shade := warm, more := {}, ink := true) -> ShaderMaterial:
		var p := {"tint": Color(tint), "shade": shade}
		p.merge(more, true)
		return Looks.figure(p, ink)
	var glow := func(tint: String, power := 1.2) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
	var gold: ShaderMaterial = c.call("ecb243", brass, {"gloss": 0.6})
	var iron: ShaderMaterial = c.call("3b3a4e", Color(0.50, 0.46, 0.70), {"gloss": 0.5})
	var hide: ShaderMaterial = c.call("5b3526")
	var white := Color(0.70, 0.72, 0.90)
	var out := {
		"bow_stave": c.call("8a5232", Color(0.58, 0.42, 0.56)), "bow_rings": c.call("f2c23e", brass, {}, false), "bow_cloth": c.call("e2553c", Color(0.60, 0.40, 0.54)), "bow_string": c.call("f4ead2", warm, {}, false), "bow_gourd": c.call("d98a3a", Color(0.62, 0.44, 0.54), {"gloss": 0.4}),
		"bow_mark": c.call("5a2c24", Color(0.54, 0.40, 0.56), {}, false), "bow_vine": c.call("4f9a46", Color(0.42, 0.52, 0.62)), "bow_leaf": c.call("86c04a", Color(0.44, 0.56, 0.62)), "bow_petal": c.call("f26a9c", Color(0.70, 0.46, 0.64)), "bow_heart": c.call("ffd84a", brass, {}, false),
		"arrow_wood": c.call("b98a52"), "arrow_bud": c.call("f26a9c", Color(0.70, 0.46, 0.64)), "arrow_feather": c.call("3fa7a0", Color(0.44, 0.50, 0.70)),
		"knife_steel": c.call("cbd6d8", steel, {"gloss": 0.6}), "knife_tile": c.call("fbf7ee", white, {}, false), "knife_mark": c.call("2f68c4", Color(0.48, 0.46, 0.78), {}, false), "knife_brass": gold, "knife_grip": hide,
		"knife_ribbon_a": c.call("ef4f4a", Color(0.62, 0.40, 0.54)), "knife_ribbon_b": c.call("ffd046", brass), "knife_ribbon_c": c.call("33b27a", Color(0.42, 0.52, 0.66)),
		"chain_grip": c.call("2f7f86", Color(0.44, 0.46, 0.68)), "chain_iron": iron, "chain_link": c.call("6b7488", steel, {"gloss": 0.5}), "chain_buoy": c.call("e4503a", Color(0.60, 0.38, 0.52), {"gloss": 0.35}), "chain_stripe": c.call("fff4e0", white, {}, false), "chain_hook": iron, "chain_gold": gold,
		"kilij_steel": c.call("d6e2e4", steel, {"gloss": 0.7}), "kilij_gold": gold, "kilij_grip": c.call("23456e", Color(0.46, 0.46, 0.72)),
		"tray_dish": c.call("d9803f", Color(0.62, 0.42, 0.54), {"gloss": 0.35}), "tray_rim": gold, "tray_blue": c.call("22a3a6", Color(0.42, 0.50, 0.70), {}, false), "tray_red": c.call("c8323c", Color(0.58, 0.36, 0.54), {}, false), "tray_boss": gold, "tray_strap": hide,
		"saw_teeth": c.call("dbe2e4", steel, {"gloss": 0.7}), "saw_wood": c.call("7a3f2a", Color(0.56, 0.40, 0.54), {"gloss": 0.3}), "saw_red": c.call("dc3038", Color(0.58, 0.36, 0.54), {}, false), "saw_black": c.call("2a2632", Color(0.52, 0.48, 0.70), {}, false), "saw_green": c.call("2fb45c", Color(0.42, 0.54, 0.64), {}, false), "saw_gold": gold, "saw_ball": c.call("fffaf0", white, {"gloss": 0.6}),
		"saw_haft": c.call("4a4660", steel, {"gloss": 0.5}), "saw_grip": c.call("b52a3a", Color(0.56, 0.36, 0.54)), "saw_cap": gold,
		"neon_panel": c.call("27305e", Color(0.50, 0.46, 0.76), {"gloss": 0.3}), "neon_edge": c.call("d7dcea", steel, {"gloss": 0.7}), "neon_rim": c.call("ef4460", Color(0.62, 0.36, 0.56), {}, false), "neon_bulb": glow.call("ffe28a", 1.25), "neon_tube": glow.call("ff5fc4", 1.35), "neon_star": c.call("ffcf3f", Color(0.72, 0.50, 0.50), {"gloss": 0.5}), "neon_heart": glow.call("5ff2ec", 1.25), "neon_grip": c.call("ef4460", Color(0.62, 0.36, 0.56)), "neon_pommel": c.call("ffcf3f", Color(0.72, 0.50, 0.50), {"gloss": 0.5}),
		"scythe_ice": c.call("a5e0f4", Color(0.60, 0.70, 0.90), {"gloss": 0.7, "rim": 0.5}), "scythe_back": c.call("55637c", steel, {"gloss": 0.5}), "scythe_wood": c.call("a8784c", Color(0.58, 0.46, 0.60)), "scythe_red": c.call("d23a44", Color(0.60, 0.38, 0.54), {}, false), "scythe_white": c.call("fbf6ec", white, {}, false), "scythe_iron": c.call("55637c", steel, {"gloss": 0.5}),
		"scythe_gem": glow.call("9ff0ff", 1.05), "scythe_bloom": c.call("ffffff", white, {}, false), "scythe_yolk": c.call("ffc53a", brass, {}, false),
		"stove_body": c.call("d63d36", Color(0.58, 0.36, 0.52), {"gloss": 0.5}), "stove_iron": iron, "stove_brass": gold, "stove_fire": glow.call("ff9a2e", 1.35), "stove_dots": c.call("fff6e6", white, {}, false), "stove_cuff": c.call("8a5232", Color(0.58, 0.42, 0.56))}
	for k in out.keys():
		if k.begins_with("knife") or k.begins_with("stove"): out[k + "_left"] = out[k]
	return out

## A piece to place freely: the parts whose names begin with one of `which`, with the hand's hold at the piece's origin, the weapon along -z.
static func piece(weapon: String, which: Array, left := false, looks := {}) -> Node3D:
	if looks.is_empty(): looks = materials()
	var gear: Node = load("res://showcase/arms_%s.glb" % weapon).instantiate()
	var from: MeshInstance3D = gear.find_children("*", "MeshInstance3D", true, false)[0]
	var m := MeshInstance3D.new()
	m.mesh = from.mesh
	for s in m.mesh.get_surface_count():
		var n: String = m.mesh.surface_get_material(s).resource_name
		var on: bool = n.ends_with("_left") == left if weapon in ["knife", "stove"] else true
		m.set_surface_override_material(s, looks[n] if on and which.any(func(w): return n.begins_with(w)) else Looks.shader("none.gdshader"))
	m.position = -GRIP * (Vector3(-1, 1, 1) if left else Vector3.ONE)
	var out := Node3D.new()
	out.add_child(m)
	gear.free()
	return out

## The harbour chain along a curve of points: links that turn by a quarter each, and the buoy at the end.
static func chain(points: PackedVector3Array, looks: Dictionary, facing := Vector3.BACK) -> Node3D:
	var out := Node3D.new()
	var line := Curve3D.new()
	for k in points.size():
		var a := points[maxi(k - 1, 0)]
		var b := points[mini(k + 1, points.size() - 1)]
		line.add_point(points[k], (a - b) / 6.0, (b - a) / 6.0)
	var far := line.get_baked_length()
	var many := int(far / 0.094)
	for k in many:
		var l := piece("chain", ["chain_link"], false, looks)
		var at := line.sample_baked((k + 0.5) * far / many)
		var way := (line.sample_baked((k + 1.0) * far / many) - line.sample_baked(k * far / many)).normalized()
		l.transform = Transform3D(Basis.looking_at(way, facing).rotated(way, PI * 0.5 * (k % 2) + 0.35), at)
		out.add_child(l)
	var end := piece("chain", ["chain_buoy", "chain_stripe", "chain_hook", "chain_gold"], false, looks)
	var last := (line.sample_baked(far) - line.sample_baked(far - 0.1)).normalized()
	end.transform = Transform3D(Basis.looking_at(last, facing), line.sample_baked(far))
	out.add_child(end)
	return out
