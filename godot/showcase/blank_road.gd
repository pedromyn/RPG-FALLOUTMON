extends "res://showcase/waykit.gd"
## The way from Cairo to the impossible city, a design: a book has come apart, and its pages lie on the air like a stair. You walk on them out of the story: line by line the writing fades,
## the letters fall off the edges, the colours go, and at the end there are only blank grey pages, candles and mourners, and before you the gate of the temple.
## You walk along -Z, from START to END. `line(z)` is the middle of the way and its height; the pages are LONG metres long.

const START := 230.0
const END := -230.0
const LONG := 23.0
const LEVELS := [[214, 0], [150, 6], [80, 16], [10, 27], [-70, 39], [-160, 47], [-230, 48]]

func line(z: float) -> Vector3: return Vector3(24.0 * sin((z - 20.0) * 0.0225) * smoothstep(228.0, 170.0, z) * smoothstep(-222.0, -150.0, z), _levels(z, LEVELS), z)
func hour_at(z: float) -> float: return clampf((150.0 - z) / 290.0, 0.0, 1.0)
func set_hour(h: float) -> void: super.set_hour(h); _tint_clouds(smoothstep(0.1, 0.9, h))
func gone(z: float) -> float: return smoothstep(110.0, -100.0, z)                                                                 # 1: no colour left
func _fade(tint: String, z: float, to := "9a9ca4") -> Material: var t := roundf(gone(z) * 6.0) / 6.0; return _c(Color(tint).lerp(Color(to), t).to_html(false), Color(0.64, 0.50, 0.62).lerp(Color(0.62, 0.63, 0.68), t))

func _ready() -> void:
	_heaven("blank_sky.gdshader", [[0.0, Vector3(-30, 40, 0), "ffd09c", 1.0, "d88c78", 140, 760], [0.5, Vector3(-44, 40, 0), "f4dcc8", 0.95, "c8a8a0", 110, 700], [1.0, Vector3(-58, 38, 0), "e8ebf4", 0.9, "c3c5cc", 70, 640]])
	_cloud_sea(-60.0, ["a45c74", "d08478", "f8c890", "e09c80"], ["9a9ca6", "b0b2ba", "cfd1d8", "c3c5cc"])
	_load(["railtown"]); look["beam"] = _c("7c5440", WOOD); parts["cube"] = BoxMesh.new()
	_borrow("cai", "cairo_town", ["cairo", "cairo_more", "props", "things", "railtown"]); _borrow("fun", "funeral_town", ["funeral", "salvador", "railtown", "props", "things"])
	_pages()
	_letters()
	_story()
	_silence()
	_ends()
	for z: float in [180.0, 90.0]: _specks(line(z) + Vector3(0, 12, 0), 420, 0.13, -0.4)
	for z: float in [-60.0, -160.0]: _specks(line(z) + Vector3(0, 14, 0), 600, 0.13, 0.5)
	_done()
	set_hour(0.0)

func _sheet(pts: Array, ups: Array, half: float) -> void: _band(pts, ups, half, Looks.shader("way_page.gdshader", {"wide": half * 2.0, "z0": 120.0, "z1": -90.0}), 8, 0.5)
func _pages() -> void:
	var z := 226.0; var i := 0
	while z > END:                                               # the way: each page lies a little over the next
		var pts := []; var ups := []; var half := 6.2 + 1.3 * sin(i * 1.7)
		for k in 6: var u := z + 1.6 - k * (LONG + 1.6) / 5.0; pts.append(line(clampf(u, -260.0, 260.0)) + Vector3(0, 0.05 * (i % 2) + (0.5 * pow(maxf(0.0, k - 4.0), 2.0) * -1.0), 0)); ups.append((Vector3.UP + side(u) * 0.07 * sin(i * 2.1 + k * 0.5)).normalized())
		_sheet(pts, ups, half); z -= LONG; i += 1
	var rng := RandomNumberGenerator.new(); rng.seed = 11
	for n in 90:                                                 # and all the others of the book, all round
		var u := rng.randf_range(-250, 220); var s := 1.0 if n % 2 else -1.0; var far := rng.randf_range(15.0, 100.0); var p := line(clampf(u, -230.0, 230.0)) + Vector3(s * far, rng.randf_range(-30.0, 46.0) * (0.35 + far / 120.0), 0); p.z = u; var half := rng.randf_range(3.0, 9.0) * (0.7 + far / 120.0)
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.9, 0.9), rng.randf() * TAU, rng.randf_range(-0.8, 0.8))); var pts := []; var ups := []; var bend := rng.randf_range(-0.5, 0.5)
		for k in 5: var v := k / 2.0 - 1.0; pts.append(p + b * Vector3(0, half * bend * v * v + 0.3 * half * sin(v * 2.0 + n), v * half * 1.4)); ups.append(b * Vector3(0, 1, -bend * v).normalized())
		_band(pts, ups, half, Looks.shader("way_page.gdshader", {"wide": half * 2.0}) if n == 0 else _page_of(half), 4, 0.0)
func _page_of(half: float) -> Material:
	var k := roundf(half); var key := ["page", k]; if not mixed.has(key): mixed[key] = Looks.shader("way_page.gdshader", {"wide": k * 2.0})
	return mixed[key]

## A letter of no language: three or four strokes.
func _sign(at: Transform3D, i: int, mat: Material) -> void:
	for k in 3 + i % 2: var a := (i * 7 + k * 3) % 4 * PI / 4.0; _hold("cube", mat, at * Transform3D(Basis(Vector3.BACK, a) * Basis.from_scale(Vector3(0.16, 1.0 - 0.15 * k, 0.10)), Vector3(0.32 * sin(i + k * 2.1), 0.34 * cos(i * 1.7 + k * 1.3), 0)))
	if i % 3 == 0: _hold("cube", mat, at * Transform3D(Basis(Vector3.BACK, PI / 4) * Basis.from_scale(Vector3(0.2, 0.2, 0.1)), Vector3(0.6, 0.55, 0)))
func _letters() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 21
	for i in 620:                                                # they run over the edges like water
		var z := 170.0 - 250.0 * pow(rng.randf(), 0.8); var s := 1.0 if i % 2 else -1.0; var drop := pow(rng.randf(), 1.5); var p := by(z, s * (7.2 + 5.0 * drop + rng.randf()), 0.4 - 46.0 * drop + 1.5 * rng.randf()); var big := rng.randf_range(0.35, 1.1) * (1.0 + 2.2 * drop)
		_sign(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-1, 1), rng.randf() * TAU, rng.randf_range(-1.5, 1.5)) * (0.3 + drop)).scaled(Vector3.ONE * big), p), i, _glow("ffc860", 1.1) if i % 11 == 0 and z > 20.0 else _fade("2c1c3c", z, "888a92"))
	for i in 26: var z := 150.0 - i * 9.0; var s := 1.0 if i % 2 else -1.0; _sign(Transform3D(Basis.from_euler(Vector3(0.3 * sin(i), 0.6 * cos(i * 2.0), 0.5 * sin(i * 1.4))).scaled(Vector3.ONE * (5.0 + 3.0 * (i % 3))), by(z, s * (22.0 + 7.0 * (i % 4)), 4.0 + 6.0 * (i % 5))), i * 5 + 1, _fade("2c1c3c", z, "888a92") if i % 4 else _fade("e8a03c", z))

func _story() -> void:                                          # what was told, while it still has colours
	for i in 13:
		var z := 206.0 - i * 15.0; var s := 1.0 if i % 2 else -1.0; var p := by(z, s * (24.0 + 9.0 * (i % 3)), -6.0 + 5.0 * (i % 4)); var lean := Vector3(0.12 * sin(i), i * 1.1, 0.14 * cos(i * 2.0)); var paint := _fade("e8b888", z); _all("cai:tome", Transform3D(Basis.from_euler(lean).scaled(Vector3.ONE * 0.42), p - Vector3(0, 5.0, 0)), {"": _fade(["24488c", "a83440", "2c7868"][i % 3], z), "_gold": _fade("f0b040", z), "_edge": _fade("f4dca8", z)})
		var b := Basis.from_euler(lean); for k in 3: _all("cai:bayt_" + "abcde"[(i + k) % 5], Transform3D(b * Basis(Vector3.UP, k * 2.0).scaled(Vector3.ONE * 0.8), p + b * Vector3(6.5 * sin(k * 2.1), 0.0, 5.0 * cos(k * 2.1))), {"": paint, "_dome": _fade("3c8cb0", z), "_gold": _fade("f0b040", z), "_stripe": _fade("c86848", z), "_trim": _fade("fff0d0", z), "_wood": _fade("8c5440", z), "_roof": _fade("d89868", z)})
	for z: float in [214, 192, 170, 148, 126, 104, 82, 60]: for s: float in [-1.0, 1.0]: _beam(by(z, s * 5.2, -0.2), by(z, s * 5.2, 3.4), 0.14, "7c5440"); _all("cai:fanoos", Transform3D(Basis().scaled(Vector3.ONE * 1.3), by(z, s * 5.2, 3.6)))
	for z: float in [200.0, 140.0, 80.0]: _light(by(z, 0, 4), 22.0, 0.8, "ffc070")

func _silence() -> void:
	for i in 26: var z := 30.0 - i * 10.4; var s := 1.0 if i % 2 else -1.0; _by("fun:votive", z, s * (5.0 + 0.5 * (i % 3)), i, 0.55 + 0.12 * (i % 3), {}, 0.0)
	for q in [[-14, -4.6], [-44, 4.7], [-78, -4.8], [-104, 4.8], [-132, -4.6], [-150, 4.8], [-176, -4.8], [-188, 4.8], [-206, -4.8], [-216, 4.8]]: _by("fun:mourner_" + "ab"[absi(int(q[0])) / 2 % 2], q[0], q[1], PI + signf(q[1]) * 0.25, 0.42)
	for i in 14:                                                 # pieces of the old world rise past
		var z := 0.0 - i * 18.0; var s := 1.0 if i % 2 else -1.0; var p := by(maxf(z, -229.0), s * (26.0 + 12.0 * (i % 3)), -14.0 + 11.0 * (i % 5)); _all("fun:" + ["pillar", "highrise_a", "oldcar", "clock", "highrise_b", "oldbus", "bell"][i % 7], Transform3D(Basis.from_euler(Vector3(0.5 * sin(i), i, 0.5 * cos(i * 1.6))).scaled(Vector3.ONE * [0.7, 0.8, 3.0, 2.4, 0.8, 2.4, 0.7][i % 7]), p))

func _ends() -> void:
	var sand := _c("d89068", Color(0.64, 0.50, 0.62)); _box(Vector3(-150, -60, START - 4.0), Vector3(150, -0.10, START + 200), sand); put("cai:bab", Vector3(0, -0.3, START + 8.0), PI, 1.0); put("cai:library", Vector3(0, 4, 470), PI, 1.0)
	for i in 44: var s := 1.0 if i % 2 else -1.0; var x := s * (27.0 + 10.5 * (i / 2 % 8)); var z := START + 8.0 + (i / 16) * 24.0; put("cai:bayt_" + "abcde"[i * 3 % 5], Vector3(x, -0.4, z), PI, 1.0)
	for q in [[-46, 300, "spire_a", 1.2], [52, 306, "spire_b", 1.3]]: put("cai:" + q[2], Vector3(q[0], 0, q[1]), PI, q[3])
	var ash := _c("8c8e98", Color(0.62, 0.63, 0.68)); _box(Vector3(-120, -60, -420), Vector3(120, 47.9, END + 2.0), ash)
	put("fun:front", Vector3(0, 48.0, -296), 0.0, 1.0)
	for i in 8: for s: float in [-1.0, 1.0]: put("fun:mourner_" + "ab"[i % 2], Vector3(s * (10.0 + 8.0 * (i % 4)), 48.0, -240.0 - (i / 4) * 12.0), PI - s * 0.2, 0.9); put("fun:votive", Vector3(s * (5.0 + 5.0 * i), 48.0, END - 3.0), i, 1.0)
	for s: float in [-1.0, 1.0]: put("fun:pillar", Vector3(s * 34.0, 48, END - 14.0), 0.0, 0.8)
