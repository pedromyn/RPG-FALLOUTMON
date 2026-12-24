extends "res://showcase/waykit.gd"
## The way from Hong Kong to Cairo, a design: the sea turns to sand in the middle of a wave. A fleet of junks as high as towers was under way; it lies between the dunes and sails on,
## and its sails have become pages, which tear off and fly ahead to the city of books. Green morning when you leave, red evening when you arrive; a river of ink shows the way.
## You walk along -Z, from START to END. `line(z)` is the middle of the way, `high(x, z)` the sand; z above 120 is still water.

const START := 230.0
const END := -230.0
const LEVELS := [[134, 2.2], [104, 4], [50, 16], [0, 6], [-50, 20], [-110, 7], [-160, 14], [-215, 5]]
const FLEET := [[168, -34, 1.6, 0.3, 0.04], [150, 40, 2.0, -0.4, -0.05], [96, -36, 3.2, 0.25, 0.20], [70, 44, 3.6, -0.3, -0.24], [6, -40, 4.0, 0.2, 0.22], [-20, 46, 3.8, -0.35, -0.16], [-84, -44, 4.4, 0.3, 0.26], [-112, 42, 4.0, -0.2, -0.28], [-168, -48, 3.8, 0.35, 0.18], [40, -104, 3.4, 0.3, 0.1], [-50, 116, 4.2, -0.3, -0.12], [-130, -118, 4.0, 0.2, 0.16], [130, 100, 2.6, -0.2, -0.06], [-190, 100, 3.6, -0.5, -0.2]]

func line(z: float) -> Vector3: return Vector3(20.0 * sin((z - 110.0) * 0.023) * smoothstep(120.0, 80.0, z) * smoothstep(-228.0, -180.0, z), _levels(z, LEVELS), z)
func hour_at(z: float) -> float: return clampf((130.0 - z) / 260.0, 0.0, 1.0)
func high(x: float, z: float) -> float:
	var off := absf(x - line(z).x); var u := z + 9.0 * sin(x * 0.035) + 5.0 * sin(x * 0.09); var i := fposmod(u, 46.0) / 46.0; var crest := pow(i, 1.8) if i < 0.86 else (1.0 - i) / 0.14 * 0.76      # dunes like waves that are about to break
	var y := lerpf(line(z).y - 0.05, 3.0 + 17.0 * crest * (0.7 + 0.3 * sin(x * 0.05)) + 12.0 * smoothstep(80.0, 170.0, off), smoothstep(7.0, 26.0, off))
	return y - 12.0 * smoothstep(118.0, 138.0, z + 6.0 * sin(x * 0.07)) * smoothstep(-1.0, 1.0, 200.0 - z)
var sea: ShaderMaterial

func _ready() -> void:
	_heaven("fleet_sky.gdshader", [[0.0, Vector3(-38, -36, 0), "fff0cc", 1.0, "cfe0c4", 130, 700], [0.5, Vector3(-40, 0, 0), "ffe4b8", 1.0, "e8c8a0", 140, 720], [1.0, Vector3(-30, 40, 0), "ffd09c", 1.0, "d88c78", 140, 760]])
	var m := MeshInstance3D.new(); m.mesh = PlaneMesh.new(); m.mesh.size = Vector2(4000, 2000); m.position = Vector3(0, 0, 1080); m.material_override = Looks.shader("sea.gdshader", {"clear": Color("9ce0c0"), "mid": Color("4cb098"), "deep": Color("2c8488"), "haze": Color("cfe0c4")}); add_child(m)
	_load(["railtown"]); look["beam"] = _c("7c5440", WOOD); parts["cube"] = BoxMesh.new()
	_borrow("hk", "hongkong_town", ["hongkong", "castle", "salvador", "railtown", "props", "things"]); _borrow("cai", "cairo_town", ["cairo", "cairo_more", "props", "things", "railtown"])
	_land(160.0, -430.0, 300.0, high, _soil({"z0": 90.0, "z1": -90.0, "a1": "f0d49c", "a2": "f6dea8", "a3": "e8c890", "aroad": "fbeac0", "akind": 3, "arock": "dcb880", "b1": "e8a070", "b2": "f0b07c", "b3": "dc9068", "broad": "f8c890", "bkind": 3, "brock": "c87860", "gloom": Vector3(0.64, 0.50, 0.62)}), 3.8, 2.6)
	_pier()
	_fleet()
	_ink()
	_arrival()
	for z: float in [60.0, -60.0, -170.0]: _specks(line(z) + Vector3(0, 12, 0), 420, 0.13, 0.2)
	_done()
	set_hour(0.0)

func _pier() -> void:
	var i := 0; var z := 262.0
	while z > 126.0: _cube(Basis(Vector3.UP, 0.03 * sin(i * 3.0)), Vector3(line(z).x, line(z).y - 0.10, z), Vector3(5.6, 0.2, 1.0), _c(["b88458", "a4704c", "c49468"][i % 3], Color(0.60, 0.52, 0.68))); z -= 1.08; i += 1
	for k in 14: for s: float in [-1.0, 1.0]: _beam(Vector3(s * 2.9, -6.0, 256.0 - k * 9.6), Vector3(s * 2.9, 3.6, 256.0 - k * 9.6), 0.26, "7c5440")
	for k in 10: var s := 1.0 if k % 2 else -1.0; put("hk:stilt_" + "abc"[k % 3], Vector3(s * 9.0, 2.2, 250.0 - k * 9.0), -s * PI / 2, 1.0)
	for z2: float in [236, 214, 192, 170, 148]: _beam(Vector3(-4, 7.6, z2), Vector3(4, 7.6, z2), 0.06, "7c5440"); for x: float in [-3.4, 0.0, 3.4]: put("hk:redlamps", Vector3(x, 7.5, z2)); for s: float in [-1.0, 1.0]: _beam(Vector3(s * 4.0, 1.5, z2), Vector3(s * 4.0, 7.8, z2), 0.14, "7c5440")
	put("hk:paifang", Vector3(0, 2.1, 134), PI, 0.8)
	var up := Transform3D(Basis.from_euler(Vector3(0, PI / 4, 0)) * Basis.from_scale(Vector3.ONE * 4.2), Vector3(0, 150, 500)); _all("hk:core", up); _all("hk:frame", up); _all("hk:crownhall", Transform3D(Basis().scaled(Vector3.ONE * 2.4), Vector3(0, 234, 500)))
	for f in [1, 2]: for x in 4: for y in 3: _all("hk:flats_" + "abcd"[(x + y + f) % 4], Transform3D(up.basis.orthonormalized() * Basis(Vector3.UP, f * PI / 2), up.origin) * Transform3D(Basis(), Vector3(-60.0 + x * 40.0, -78.0 + y * 48.0, 84.0)))
	for k in 8: put("hk:sampan", Vector3((10.0 + 7.0 * (k % 3)) * (1.0 if k % 2 else -1.0) * 1.6, 0, 226.0 - k * 11.0), k, 1.4)

func _fleet() -> void:
	var shade := Color(0.66, 0.52, 0.66)
	for i in FLEET.size():
		var q: Array = FLEET[i]; var z: float = q[0]; var s: float = q[2]; var p := by(z, q[1]); var t := smoothstep(110.0, -90.0, z); var y := high(p.x, z) if z < 120.0 else 0.0; var sail := Color("d8483c").lerp(Color("f8e4b8"), smoothstep(0.2, 0.8, t)); var hull := Color("7c4840").lerp(Color("b07850"), t)
		var at := Transform3D(Basis.from_euler(Vector3(0.10 * sin(i * 2.0) if z < 120.0 else 0.0, PI + q[3], q[4])).scaled(Vector3.ONE * s), Vector3(p.x, y - (0.5 * s if z < 120.0 else 0.0), z)); _all("hk:junk", at, {"": _c(hull.to_html(false), shade), "_sail": _c(sail.to_html(false), shade), "_tile": _c("3c8468" if t < 0.4 else "3a5c9c", shade)})
		if t > 0.35:                                             # pages come off its masts and fly on
			for k in 16: var f := k / 16.0; var o := at * Vector3(0, 17.0, 0) + Vector3(14.0 * sin(k * 1.9 + i) * f - signf(q[1]) * 20.0 * f, 18.0 * f + 5.0 * sin(k * 1.3), -78.0 * f); _toss("cai:loose_" + "abc"[k % 3], o, Vector3(0.5 * sin(k), k * 1.1, 0.6 * cos(k * 1.7)), {}, 0.10 + 0.13 * (k % 3))
		if z < 120.0 and i < 9:                                  # someone lives in and under each of them
			var g := -signf(q[1]); for k in 3: var x: float = p.x + g * (6.0 * s + 2.0) * 0.72; var v := z - 13.0 + k * 13.0; if absf(x - line(v).x) > 9.0: put(("hk:stilt_" + "abc"[k]) if t < 0.4 else ("cai:bayt_" + "abcde"[(i + k) % 5]), Vector3(x, high(x, v) - 0.2, v), g * PI / 2, 0.95)
			_light(at * Vector3(0, 6.0, 9.0), 26.0, 0.8, "ffc070"); for k in 4: _all("hk:redlamps", Transform3D(Basis().scaled(Vector3.ONE * 1.8), at * Vector3(0, 9.0, -8.0 + k * 5.0)))
	for i in 26:
		var z := 100.0 - i * 12.6; var s := 1.0 if i % 2 else -1.0; var x := by(z, s * 5.0).x
		if i % 3 == 0: put("cai:datepalm", Vector3(x + s * 3.0, high(x + s * 3.0, z), z), i, 1.2)
		else:
			_beam(Vector3(x, high(x, z) - 1.0, z), Vector3(x, high(x, z) + 3.6, z), 0.16, "7c5440"); _all("cai:fanoos", Transform3D(Basis().scaled(Vector3.ONE * 1.3), Vector3(x, high(x, z) + 3.7, z)))
	for i in 9: var z := 76.0 - i * 34.0; var x := by(z, (13.0 + 3.0 * (i % 3)) * (1.0 if i % 2 else -1.0)).x; _toss("hk:sampan", Vector3(x, high(x, z) + 0.2, z), Vector3(0.2, i, 0.3), {}, 1.5)

func _ink() -> void:
	var pts := []; var ups := []
	for i in 46: var z := 84.0 - i * 8.0; var p := by(maxf(z, -229.0), 8.4 + 1.6 * sin(i * 0.7)); p.z = z; p.y = maxf(high(p.x, z), high(p.x + 2.0, z)) + 0.35; pts.append(p); ups.append(Vector3.UP)
	_band(pts, ups, 1.9, Looks.shader("way_water.gdshader", {"deep": Color("16163a"), "pale": Color("2c3a74"), "foam": Color("ffc860"), "wide": 4.0, "speed": 0.6}), 6)
	for i in 8: var z := 60.0 - i * 36.0; _all("cai:qantara", Transform3D(Basis(Vector3.UP, turn(z) + (PI / 2 if i < 0 else 0.0)), by(z, 9.4, 0.4)))

func _arrival() -> void:
	put("cai:bab", Vector3(0, 4.9, END - 6.0), 0.0, 1.0)
	for i in 46: var s := 1.0 if i % 2 else -1.0; var x := s * (27.0 + 10.5 * (i / 2 % 8)); var z := -240.0 - (i / 16) * 26.0; put("cai:bayt_" + "abcde"[i * 3 % 5], Vector3(x, high(x, z) - 0.3, z), 0.0, 1.0)
	for q in [[-46, -300, "spire_a", 1.2], [52, -306, "spire_b", 1.3], [-96, -280, "spire_b", 1.2], [104, -290, "spire_a", 1.1]]: put("cai:" + q[2], Vector3(q[0], 4, q[1]), 0.0, q[3])
	put("cai:library", Vector3(0, 10, -470), 0.0, 1.0); put("cai:starlamp", Vector3(110, 2, -380), 0.0, 1.0); put("cai:hours", Vector3(-124, 2, -380), 0.0, 1.0)
	for i in 5: _by("cai:souk_" + "ab"[i % 2], -196.0 - i * 7.0, 6.8 if i % 2 else -6.8, (-1.4 if i % 2 else 1.4), 1.0)
