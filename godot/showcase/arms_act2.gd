extends RefCounted
## The weapons of Act 2: their materials, and pieces of them to place freely. Models: tools/sculpt/arms_act2.py.
## They bind to the hands by bone name, like those in arms.glb. Not in the game yet.

const Looks := preload("res://showcase/looks.gd")
const ALL := ["sword", "star", "fire", "ice", "volt", "leaf", "rock", "bow", "knife", "scythe"]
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
		"sword_steel": c.call("d3dde2", steel, {"gloss": 0.7}), "sword_gold": gold, "sword_gem": c.call("3f86e0", Color(0.46, 0.46, 0.76), {"gloss": 0.8}), "sword_grip": c.call("2c4a86", Color(0.46, 0.46, 0.74)),
		"shield_field": c.call("2f5cae", Color(0.46, 0.46, 0.76), {"gloss": 0.35}), "shield_pale": c.call("eef0ee", white, {"gloss": 0.35}, false), "shield_rim": c.call("c3ccd6", steel, {"gloss": 0.6}), "shield_mark": c.call("ecb243", brass, {"gloss": 0.5}, false), "shield_strap": hide,
		"star_grip": c.call("4a3040", Color(0.52, 0.40, 0.62)), "star_iron": c.call("8d97a8", steel, {"gloss": 0.6}), "star_link": c.call("8d97a8", steel, {"gloss": 0.6}), "star_ball": c.call("4b4f66", Color(0.50, 0.47, 0.70), {"gloss": 0.5}), "star_spike": c.call("cfd6e0", steel, {"gloss": 0.6}),
		"fire_blade": c.call("e2402c", Color(0.66, 0.36, 0.48), {"gloss": 0.5}), "fire_core": glow.call("ffb63c", 1.35), "fire_guard": c.call("3a2a38", Color(0.54, 0.42, 0.62), {"gloss": 0.5}), "fire_gem": glow.call("ff7a2a", 1.3), "fire_grip": c.call("7e2230", Color(0.54, 0.36, 0.54)),
		"ice_blade": c.call("9fdcf6", Color(0.58, 0.70, 0.92), {"gloss": 0.8, "rim": 0.6}), "ice_vein": glow.call("f2fdff", 1.05), "ice_guard": c.call("6fbdf0", Color(0.52, 0.60, 0.90), {"gloss": 0.8, "rim": 0.5}), "ice_band": c.call("dfe6f0", steel, {"gloss": 0.6}), "ice_grip": c.call("3a5c96", Color(0.46, 0.48, 0.76)),
		"volt_blade": c.call("4a3f9c", Color(0.50, 0.44, 0.78), {"gloss": 0.6}), "volt_core": glow.call("ffe64a", 1.35), "volt_guard": gold, "volt_orb": glow.call("fff08a", 1.3), "volt_grip": c.call("2e2a52", Color(0.48, 0.44, 0.74)),
		"leaf_blade": c.call("4fae4a", Color(0.42, 0.56, 0.60), {"gloss": 0.35}), "leaf_vein": c.call("d3f08a", Color(0.56, 0.66, 0.60), {}, false), "leaf_guard": c.call("86c84a", Color(0.44, 0.58, 0.60)), "leaf_petal": c.call("f26a9c", Color(0.70, 0.46, 0.64)), "leaf_heart": c.call("ffd84a", brass, {}, false), "leaf_wood": c.call("8a5a3a", Color(0.56, 0.42, 0.58)), "leaf_vine": c.call("4f9a46", Color(0.42, 0.52, 0.62)),
		"rock_blade": c.call("a99a8c", Color(0.54, 0.48, 0.66)), "rock_rune": glow.call("ffb84a", 1.25), "rock_gold": gold, "rock_gem": glow.call("ffb84a", 1.25), "rock_grip": hide,
		"scythe_ice": c.call("a5e0f4", Color(0.60, 0.70, 0.90), {"gloss": 0.7, "rim": 0.5}), "scythe_back": c.call("55637c", steel, {"gloss": 0.5}), "scythe_wood": c.call("a8784c", Color(0.58, 0.46, 0.60)), "scythe_red": c.call("d23a44", Color(0.60, 0.38, 0.54), {}, false), "scythe_white": c.call("fbf6ec", white, {}, false), "scythe_iron": c.call("55637c", steel, {"gloss": 0.5}),
		"scythe_gem": glow.call("9ff0ff", 1.05), "scythe_bloom": c.call("ffffff", white, {}, false), "scythe_yolk": c.call("ffc53a", brass, {}, false)}
	for k in out.keys():
		if k.begins_with("knife"): out[k + "_left"] = out[k]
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
		var on: bool = n.ends_with("_left") == left if weapon == "knife" else true
		m.set_surface_override_material(s, looks[n] if on and which.any(func(w): return n.begins_with(w)) else Looks.shader("none.gdshader"))
	m.position = -GRIP * (Vector3(-1, 1, 1) if left else Vector3.ONE)
	var out := Node3D.new()
	out.add_child(m)
	gear.free()
	return out

## The chain of the spiked ball along a curve of points: links that turn by a quarter each, and the ball at the end.
static func chain(points: PackedVector3Array, looks: Dictionary, facing := Vector3.BACK) -> Node3D:
	var out := Node3D.new()
	var line := Curve3D.new()
	for k in points.size():
		var a := points[maxi(k - 1, 0)]
		var b := points[mini(k + 1, points.size() - 1)]
		line.add_point(points[k], (a - b) / 6.0, (b - a) / 6.0)
	var far := line.get_baked_length()
	var many := int(far / 0.088)
	for k in many:
		var l := piece("star", ["star_link"], false, looks)
		var at := line.sample_baked((k + 0.5) * far / many)
		var way := (line.sample_baked((k + 1.0) * far / many) - line.sample_baked(k * far / many)).normalized()
		l.transform = Transform3D(Basis.looking_at(way, facing).rotated(way, PI * 0.5 * (k % 2) + 0.35), at)
		out.add_child(l)
	var end := piece("star", ["star_ball", "star_spike"], false, looks)
	var last := (line.sample_baked(far) - line.sample_baked(far - 0.1)).normalized()
	end.transform = Transform3D(Basis.looking_at(last, facing), line.sample_baked(far))
	out.add_child(end)
	return out
