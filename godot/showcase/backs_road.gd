extends "res://showcase/waykit.gd"
## The way from Mercy to Hong Kong, a design: a school of koi, each as long as a street, swims from one city to the other, and people have built on their backs. You go from fish to fish over hanging bridges.
## Starry night when you leave, green morning when you arrive; on the first backs stand the houses of the willow, on the last those of the harbour.
## You walk along -Z, from START to END. Water at y = 0; `KOI` are the fish that carry the way: z of their middle, x, size and turn.

const START := 230.0
const END := -230.0
const BACK := 9.0
const KOI := [[158, 4, 1.0, 0.06], [50, -10, 1.0, -0.08], [-58, 8, 1.05, 0.07], [-166, -5, 1.0, -0.05]]
const SKINS := [["1c4c78", "58d8cc", "ffd88c"], ["f8f0e4", "e84c2c", "2c2840"], ["ffb83c", "fff0dc", "e86030"], ["f8f0e4", "e84030", "f0a040"], ["2c3458", "f0e8e0", "e85838"], ["f4c8b0", "e85c50", "fff4e8"]]

func line(z: float) -> Vector3:
	var x := _levels(z, [[212, 0], [186, 4], [118, 4], [92, -10], [10, -10], [-18, 8], [-98, 8], [-126, -5], [-200, -5], [-222, 0]]); var y := BACK
	for q: float in [105.0, -4.0, -112.0]: var d := absf(z - q); if d < 10.0: y -= 1.5 * (1.0 - pow(d / 10.0, 2.0))
	return Vector3(x, _levels(z, [[224, 3], [202, BACK]]) - 6.0 * smoothstep(-206.0, -226.0, z) if z > 200.0 or z < -205.0 else y, z)
func hour_at(z: float) -> float: return clampf((140.0 - z) / 260.0, 0.0, 1.0)
var sea: ShaderMaterial
func set_hour(h: float) -> void:
	super.set_hour(h); if sea == null: return
	for i in 4: sea.set_shader_parameter(["clear", "mid", "deep", "haze"][i], Color(["3c90a8", "1c5c84", "143c68", "1c3c5c"][i]).lerp(Color(["9ce0c0", "4cb098", "2c8488", "cfe0c4"][i]), smoothstep(0.25, 0.85, h)))

func _ready() -> void:
	_heaven("backs_sky.gdshader", [[0.0, Vector3(-46, 30, 0), "bcd8ff", 0.85, "1c3c5c", 120, 640], [0.5, Vector3(-28, -10, 0), "ffc8b8", 0.9, "7c8ca0", 120, 660], [1.0, Vector3(-38, -36, 0), "fff0cc", 1.0, "cfe0c4", 130, 700]])
	sea = Looks.shader("sea.gdshader"); var m := MeshInstance3D.new(); m.mesh = PlaneMesh.new(); m.mesh.size = Vector2(4000, 4000); m.material_override = sea; add_child(m)
	_load(["wayside", "railtown"]); look["beam"] = _c("7c5440", WOOD); parts["cube"] = BoxMesh.new()
	_borrow("wil", "willow_town", ["willow", "railtown", "props", "things"]); _borrow("hk", "hongkong_town", ["hongkong", "castle", "salvador", "railtown", "props", "things"])
	look["wil:strand"] = Looks.shader("wil_strand.gdshader", {"tree": Vector3(0, 0, -3000)})
	_school()
	_bridges()
	_night()
	_morning()
	for z: float in [180.0, 60.0]: _specks(line(z) + Vector3(0, 10, 0), 420, 0.18, -0.4)
	_done()
	set_hour(0.0)

func _koi(at: Transform3D, i: int) -> void:
	var s: Array = SKINS[i % 6]; var skin := func(fin: float) -> Material:
		var key := ["koi", i, fin]; if not mixed.has(key): mixed[key] = Looks.shader("way_koi.gdshader", {"base": Color(s[0]), "patch1": Color(s[1]), "patch2": Color(s[2]), "seed": float(i), "fin": fin})
		return mixed[key]
	_all("bigkoi", at, {"": skin.call(0.0), "_fin": skin.call(1.0), "_eye": _c("141428", Color(0.6, 0.6, 0.8), {"gloss": 1.0}), "_white": _c("fff4dc", Color(0.6, 0.6, 0.8))})
func _school() -> void:
	for i in KOI.size(): var k: Array = KOI[i]; _koi(Transform3D(Basis(Vector3.UP, k[3]).scaled(Vector3.ONE * k[2]), Vector3(k[1], BACK - 0.1, k[0] + 4.0)), i)
	for i in 13:                                                 # the rest of the school; some leap
		var s := 1.0 if i % 2 else -1.0; var z := 210.0 - i * 36.0; var x := s * (66.0 + 34.0 * (i % 3)); var leap: bool = i in [2, 5, 9, 12]; var size := 0.55 + 0.2 * (i % 3)
		_koi(Transform3D(Basis.from_euler(Vector3((0.75 if i % 4 != 1 else -0.5) if leap else 0.0, 0.25 * sin(i * 2.0), 0.2 * sin(i) if leap else 0.0)).scaled(Vector3.ONE * size), Vector3(x, (24.0 + 8.0 * (i % 3)) if leap else 5.0, z)), i + 1)
		if not leap: for k in 2 + i % 2: put(("wil:home_" + "abde"[k % 4]) if z > 0.0 else ("hk:stilt_" + "abc"[k % 3]), Vector3(x + 5.0 * sin(k * 3.0 + i), 4.8, z - 16.0 * size + k * 13.0 * size), i + k * 2.0, 0.8)
		else: for k in 14: var a := k * 0.45; _hold("wil:clump_b", _c("e8fcf4", Color(0.7, 0.85, 0.9)), Transform3D(Basis().scaled(Vector3.ONE * (1.4 + 0.7 * (k % 3))), Vector3(x + 15.0 * size * sin(a), 0.4 + 1.5 * (k % 4), z + 30.0 * size + 9.0 * cos(a))))
func _bridges() -> void:
	var rope := _c("d8b888", Color(0.62, 0.54, 0.70)); var plank := ["b07858", "9c6850", "bc8864"]
	for q in [[116.0, 94.0], [7.0, -15.0], [-101.0, -123.0], [216.0, 200.0], [-203.0, -226.0]]:
		var z: float = q[0]; var i := 0
		while z > q[1]: var a := (line(z - 0.4) - line(z + 0.4)).normalized(); var s := a.cross(Vector3.UP).normalized(); _cube(Basis(s, s.cross(a), -a), line(z) + Vector3(0, -0.10, 0), Vector3(5.0, 0.16, 0.78), _c(plank[i % 3], Color(0.60, 0.50, 0.68))); i += 1; z -= 0.86
		for s: float in [-1.0, 1.0]:
			for k in 6: var u := lerpf(q[0], q[1], k / 5.0); _beam(by(u, s * 2.5, -0.2), by(u, s * 2.5, 1.5), 0.10, "7c5440"); if k < 5: var v := lerpf(q[0], q[1], (k + 1) / 5.0); _beam(by(u, s * 2.5, 1.45), by(v, s * 2.5, 1.45), 0.07, "d8b888")
	for i in KOI.size():                                         # a worn path on every back
		var pts := []; var ups := []; for k in 9: var z: float = KOI[i][0] + 40.0 - k * 10.0; pts.append(line(z) + Vector3(0, 0.04, 0)); ups.append(Vector3.UP)
		for k in 34: var z: float = KOI[i][0] + 41.0 - k * 2.45; _cube(_flat(z) * Basis(Vector3.UP, 0.08 * sin(k * 3.0)), by(z, 0.3 * sin(k * 2.0), 0.0), Vector3(4.4 + 0.6 * sin(k), 0.14, 2.2), _c(["c8a884", "b89874", "d4b894"][k % 3], Color(0.60, 0.54, 0.72)))
func _flat(z: float) -> Basis: return Basis(side(z), Vector3.UP, -ahead(z))
func _put(what: String, z: float, right: float, around := 0.0, s := 1.0, more := {}) -> void: put(what, Vector3(by(z, right).x, BACK - 0.35, z), turn(z) + around, s, more)

func _night() -> void:
	for h in [["a", 182, -9.5, 1.5], ["c", 172, 10, -1.5], ["b", 160, -9.8, 1.6], ["e", 150, 9.6, -1.6], ["d", 138, -9.2, 1.4], ["b", 72, 9.5, -1.5], ["a", 60, -9.6, 1.6]]: _put("wil:home_" + h[0], h[1], h[2], h[3], 0.9)
	for z: float in [192, 178, 166, 154, 142, 128, 84, 66]: for s: float in [-1.0, 1.0]: _put("wil:budlamp", z, s * 3.6, s * PI / 2, 0.9)
	_put("wil:shop", 126, 7.0, -1.2); _put("wil:shop", 194, -7.0, 1.3)
	for z: float in [170.0, 140.0, 75.0]: _light(line(z) + Vector3(0, 4, 0), 24.0, 0.9, "ffe2a0")
	for i in 14: var s := 1.0 if i % 2 else -1.0; _all("wil:koi", Transform3D(Basis.from_euler(Vector3(0.15 * sin(i), PI + 0.4 * sin(i * 1.7), 0)).scaled(Vector3.ONE * (0.4 + 0.3 * (i % 3))), by(206.0 - i * 12.0, s * (6.0 + 5.0 * (i % 4)), 9.0 + 3.0 * (i % 4))))
	for i in 18: var s := 1.0 if i % 2 else -1.0; put("wil:home_" + "abcde"[i % 5], Vector3(s * (12.0 + 13.0 * (i / 2 % 3)), 2.6, 236.0 + (i / 6) * 15.0), -s * 1.5, 1.0)
	_box(Vector3(-60, -4, 222), Vector3(60, 2.7, 300), _c("3c5c7c", Color(0.56, 0.60, 0.84)))
	var at := Vector3(0, -2, 470); _all("wil:trunk", Transform3D(Basis(Vector3.UP, PI), at)); var tree := Looks.shader("wil_strand.gdshader", {"tree": at}); var rng := RandomNumberGenerator.new(); rng.seed = 2
	for i in 90: var a := i * 2.399; var r := 110.0 * sqrt(i / 90.0); _toss("wil:clump_" + "ab"[i % 2], at + Vector3(r * sin(a), 178.0 - 46.0 * pow(r / 110.0, 2.0), r * cos(a)), Vector3(0, i, 0), {}, 17.0 + 5.0 * sin(i * 2.9))
	for i in 700: var a := rng.randf() * TAU; var r := 118.0 * sqrt(rng.randf_range(0.2, 1.0)); var top := 172.0 - 46.0 * pow(r / 110.0, 2.0); _hold("wil:strand", tree, Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(3.6, top - rng.randf_range(4.0, 60.0), 3.6)), at + Vector3(r * sin(a), top, r * cos(a))))
func _morning() -> void:
	for h in [["stilt_a", 42, 9.4, -1.5], ["stilt_c", 30, -9.4, 1.5], ["shrine_a", -36, 10, -1.5], ["stilt_b", -48, -9.4, 1.5], ["stilt_c", -62, 9.4, -1.5], ["shrine_b", -76, -10, 1.5], ["stilt_a", -86, 9.4, -1.6], ["stilt_b", -142, -9.4, 1.5], ["stilt_a", -154, 9.4, -1.5], ["stilt_c", -170, -9.4, 1.5], ["crownhall", -186, 15.0, -1.4]]: _put("hk:" + h[0], h[1], h[2], h[3], 1.0 if h[0] != "crownhall" else 0.62)
	_put("hk:paifang", -28, 0.0, PI, 0.75); _put("hk:paifang", -134, 0.0, PI, 0.75)
	for z: float in [36, -42, -56, -70, -84, -148, -162, -178]: _by("hk:redlamps", z, 0.0, 0.0, 1.0, {}, 7.0); _beam(by(z, -5.5, 7.2), by(z, 5.5, 7.2), 0.06, "7c5440"); for s: float in [-1.0, 1.0]: _beam(by(z, s * 5.4, -0.4), by(z, s * 5.4, 7.4), 0.14, "7c5440"); _by("hk:redlamps", z, s * 3.0, 0.0, 1.0, {}, 7.0)
	for i in 12: put("hk:sampan", Vector3((30.0 + 11.0 * (i % 4)) * (1.0 if i % 2 else -1.0), 0, -10.0 - i * 18.0), i, 1.5)
	for i in 6: put("hk:junk", Vector3((52.0 + 34.0 * (i % 3)) * (1.0 if i % 2 else -1.0), 0, -90.0 - i * 26.0), 0.4 * sin(i * 2.0), 1.3 + 0.3 * (i % 2))
	for i in 22: var s := 1.0 if i % 2 else -1.0; put("hk:stilt_" + "abc"[i % 3], Vector3(s * (9.0 + 11.0 * (i / 2 % 4)), 2.6, -234.0 - (i / 8) * 14.0), -s * 1.5, 1.0)
	_box(Vector3(-60, 2.0, -290), Vector3(60, 2.75, -224), _c("a87858", Color(0.60, 0.54, 0.70)))
	var up := Transform3D(Basis.from_euler(Vector3(0.0, PI / 4, 0)) * Basis.from_scale(Vector3.ONE * 4.2), Vector3(0, 150, -500)); _all("hk:core", up); _all("hk:frame", up); _all("hk:crownhall", Transform3D(Basis().scaled(Vector3.ONE * 2.4), Vector3(0, 234, -500)))
	for f in 4: for x in 4: for y in 3: _all("hk:flats_" + "abcd"[(x + y + f) % 4], Transform3D(up.basis.orthonormalized() * Basis(Vector3.UP, f * PI / 2), up.origin) * Transform3D(Basis(), Vector3(-60.0 + x * 40.0, -78.0 + y * 48.0, 84.0))) if f in [0, 3] else null
