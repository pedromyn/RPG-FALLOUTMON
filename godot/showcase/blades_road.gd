extends "res://showcase/waykit.gd"
## The way from Severity to Mercy, a design: a battlefield where the swords of giants stick in the ground. One after another they have begun to grow: light runs up in them, branches hang from their hilts, and at the end the swords are willows.
## You leave under a storm, over grey ash, and arrive in a night full of stars, by the lake.
## You walk along -Z, from START to END. `line(z)` is the middle of the way, `high(x, z)` the land.

const START := 230.0
const END := -230.0
const LEVELS := [[230, 3], [140, 9], [60, 3], [-10, 12], [-90, 4], [-170, 1.2]]
const HEART := Vector2(3, -20)                                       # the greatest sword
const SWORDS := [[196, -20, 0.30, 0.2, 0.18], [186, 24, 0.42, -0.4, -0.22], [160, -40, 0.62, 0.3, 0.12], [150, 17, 0.26, 0.9, -0.4], [128, 46, 0.80, -0.2, 0.16], [112, -19, 0.40, 0.5, 0.26], [88, -52, 0.95, 0.1, -0.14], [80, 20, 0.36, -0.6, 0.20], [52, 44, 0.75, -0.3, -0.12], [38, -26, 0.55, 0.4, 0.18], [-66, 34, 0.75, 0.3, -0.10], [-80, -36, 0.9, -0.2, 0.10], [-116, 24, 0.55, -0.3, 0.12], [-128, -44, 1.0, 0.2, -0.05], [-152, 48, 1.05, -0.1, 0.06], [-170, -26, 0.62, 0.4, 0.08], [-200, 34, 0.8, 0.0, -0.05], [-214, -48, 1.1, 0.2, 0.04]]

func line(z: float) -> Vector3: return Vector3(18.0 * sin((z - 20.0) * 0.026) * smoothstep(225.0, 160.0, z) + 9.0 * smoothstep(20.0, -10.0, z) * smoothstep(-70.0, -36.0, z), _levels(z, LEVELS), z)
func hour_at(z: float) -> float: return clampf((130.0 - z) / 260.0, 0.0, 1.0)
func green(z: float) -> float: return smoothstep(70.0, -120.0, z)
func high(x: float, z: float) -> float:
	var off := absf(x - line(z).x); var y := line(z).y - 0.05 + (0.8 + 1.2 * smoothstep(6.0, 30.0, off)) * sin(x * 0.13) * sin(z * 0.11) * smoothstep(4.0, 12.0, off) + 16.0 * smoothstep(50.0, 150.0, off) * (0.6 + 0.4 * sin(x * 0.05 + z * 0.03)) * smoothstep(-150.0, 0.0, z)
	y -= 3.4 * smoothstep(-120.0, -170.0, z) * smoothstep(7.0, 22.0, off + 4.0 * sin(z * 0.12)); return y + 5.0 * smoothstep(26.0, 6.0, (Vector2(x, z) - HEART).length()) * smoothstep(3.0, 9.0, off)

func _ready() -> void:
	_heaven("blades_sky.gdshader", [[0.0, Vector3(-44, -34, 0), "e8e4e8", 0.95, "4c4a50", 100, 560], [0.5, Vector3(-40, 0, 0), "c8c8f0", 0.85, "343c5c", 110, 600], [1.0, Vector3(-46, 30, 0), "bcd8ff", 0.85, "1c3c5c", 120, 640]])
	_load(["wayside", "railtown"]); look["beam"] = _c("4c4048", WOOD); parts["cube"] = BoxMesh.new()
	_borrow("sev", "severity_town", ["severity", "berlin", "props", "things", "railtown"]); _borrow("wil", "willow_town", ["willow", "railtown", "props", "things"])
	look["wil:strand"] = Looks.shader("wil_strand.gdshader", {"tree": Vector3(0, 0, -3000)})
	_land(262.0, -330.0, 240.0, high, _soil({"z0": 40.0, "z1": -110.0, "a1": "68646c", "a2": "747078", "a3": "5c5660", "aroad": "8c868c", "akind": 0, "arock": "504c58", "b1": "1f5c5c", "b2": "28706a", "b3": "348674", "broad": "6c8ca8", "bkind": 1, "brock": "28485c", "gloom": Vector3(0.58, 0.58, 0.72)}), 3.4)
	var lake := MeshInstance3D.new(); lake.mesh = PlaneMesh.new(); lake.mesh.size = Vector2(900, 460); lake.position = Vector3(0, -0.7, -360); lake.material_override = Looks.shader("sea.gdshader", {"clear": Color("3c90a8"), "mid": Color("1c5c84"), "deep": Color("143c68"), "haze": Color("1c3c5c")}); add_child(lake)
	_swords()
	_veins()
	_behind()
	_before()
	for z: float in [190.0, 100.0]: _specks(line(z) + Vector3(0, 10, 0), 500, 0.12, 0.6)
	for z: float in [10.0, -70.0, -150.0, -210.0]: _specks(line(z) + Vector3(0, 12, 0), 420, 0.18, -0.4)
	_done()
	set_hour(0.0)

func _sword(at: Vector3, s: float, around: float, tip: float, t: float, i: int) -> void:
	var b := Basis.from_euler(Vector3(0.10 * sin(i * 2.0), around, tip)) * Basis(Vector3.RIGHT, PI / 2); var c := Color("a8a4b0").lerp(Color("2c7c80"), t); var c2 := Color("7c7884").lerp(Color("1c5860"), t); var g := Color(0.62, 0.60, 0.72); var lit := t > 0.22
	_all("sword", Transform3D(b.scaled(Vector3.ONE * s), at + Vector3(0, 74.0 * s, 0)), {"_blade": _c(c.to_html(false), g, {"gloss": 0.5 * (1.0 - t)}), "_groove": _glow("ffe2a0" if t > 0.6 else "8ce8dc", 0.8 + 0.7 * t) if lit else _c("5c5864", g), "_gold": _c(Color("8c6448").lerp(Color("2c6474"), t).to_html(false), g), "_grip": _c(Color("4c3038").lerp(Color("1c4450"), t).to_html(false), g)})
	if not lit: return
	var top := Transform3D(b.scaled(Vector3.ONE * s), at + Vector3(0, 74.0 * s, 0)); var rng := RandomNumberGenerator.new(); rng.seed = i + 40; var reach := 15.0 * s * (0.75 + 0.8 * t)
	for k in roundi(4 + 14 * t): var a := k * 2.399; var r := reach * sqrt((k + 1.0) / (5.0 + 14.0 * t)); _toss("wil:clump_" + "ab"[k % 2], top.origin + Vector3(r * sin(a), (6.0 - 5.0 * r / reach) * s, r * cos(a)), Vector3(0, k, 0), {}, s * (7.0 + 4.0 * t + 2.0 * sin(k * 2.9)))
	for k in roundi(16 + 74 * t):
		var a := rng.randf() * TAU; var r := reach * sqrt(rng.randf_range(0.10, 1.35)); var p := top.origin + Vector3(r * sin(a), 2.0 * s - 4.0 * s * r / reach, r * cos(a)); var long := minf(74.0 * s * rng.randf_range(0.35, 0.92) * (0.45 + 0.55 * t), p.y - high(p.x, p.z) - (5.0 if absf(p.x - line(p.z).x) < 5.0 else 0.4))
		if long > 2.0: _hold("wil:strand", look["wil:strand"], Transform3D(Basis(Vector3.UP, rng.randf() * PI) * Basis.from_scale(Vector3(1.6 + 1.2 * s, long, 1.6 + 1.2 * s)), p))
	if t > 0.3: _light(at + Vector3(0, 9.0, 5.0), 16.0 + 22.0 * s, 0.9, "ffe2a0" if t > 0.6 else "8ce8dc")
func _swords() -> void:
	for i in SWORDS.size(): var q: Array = SWORDS[i]; var p := by(q[0], q[1]); _sword(Vector3(p.x, high(p.x, p.z), p.z), q[2], q[3], q[4], green(q[0]), i)
	_sword(Vector3(HEART.x - 9.0, high(HEART.x, HEART.y), HEART.y), 1.9, 0.18, 0.05, 0.62, 77)
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 60:                                                 # and a whole army's, out to the horizon
		var z := rng.randf_range(-230, 250); var x := line(z).x + rng.randf_range(62.0, 190.0) * (1.0 if i % 2 else -1.0); _sword(Vector3(x, high(x, z), z), rng.randf_range(0.35, 1.0), rng.randf_range(-0.8, 0.8), rng.randf_range(-0.3, 0.3), green(z) * (1.0 if i % 3 else 0.6), i + 100)
	for i in 90: var z := 246.0 - i * 3.1; var s := 1.0 if i % 2 else -1.0; var x: float = by(z, s * (5.4 + 9.0 * rng.randf())).x; _all("sword", Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * 3.0, rng.randf_range(-0.5, 0.5))) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.03, 0.07)), Vector3(x, high(x, z) + 3.2, z)), {"_blade": _c("a8a4b0", Color(0.62, 0.60, 0.72)), "_groove": _c("5c5864", Color(0.62, 0.60, 0.72)), "_gold": _c("8c6448", Color(0.62, 0.60, 0.72)), "_grip": _c("4c3038", Color(0.62, 0.60, 0.72))})

## Light runs out of the greatest sword through the ground, both ways, and gets wide where the willows are.
func _veins() -> void:
	for q in [[5.4, 1.0], [-5.8, 0.8], [15.0, 1.3], [-19.0, 1.4]]:
		var pts := []; var ups := []
		for i in 40: var z := 96.0 - i * 8.0; var p := by(z, q[0] + 2.4 * sin(i * 0.9 + q[0])); p.y = high(p.x, z) + 0.16; pts.append(p); ups.append(Vector3.UP)
		_band(pts, ups, q[1] * 0.55, Looks.shader("way_water.gdshader", {"deep": Color("3cb8c0"), "pale": Color("9cf0dc"), "foam": Color("ffeab0"), "wide": 2.0, "speed": 0.7}), 6)
	for i in 26: var z := 40.0 - i * 10.2; var s := 1.0 if i % 2 else -1.0; _by("wil:budlamp", z, s * 4.4, s * PI / 2, 0.9, {}, -0.1)
	for i in 70: var z := 30.0 - 256.0 * fmod(i * 0.618, 1.0); var s := 1.0 if i % 2 else -1.0; var x := by(z, s * (6.5 + 26.0 * fmod(i * 0.382, 1.0))).x; put("wil:reeds", Vector3(x, high(x, z) - 0.2, z), i, 1.0 + 0.3 * (i % 3))
	for i in 11: var z := -40.0 - i * 17.0; var s := 1.0 if i % 2 else -1.0; _all("wil:koi", Transform3D(Basis.from_euler(Vector3(0.2 * sin(i), PI + 0.5 * sin(i * 1.7), 0)).scaled(Vector3.ONE * (0.5 + 0.35 * (i % 3))), by(z, s * (7.0 + 5.0 * (i % 4)), 8.0 + 4.0 * (i % 4))))
	_all("wil:ray", Transform3D(Basis.from_euler(Vector3(-0.15, 0.4, 0.2)).scaled(Vector3.ONE * 1.3), by(-150, 10, 62)))

func _behind() -> void:
	for q in [[-52, 268, 0, 1.2], [52, 268, 1, 1.2], [-96, 300, 2, 1.5], [100, 306, 0, 1.6], [0, 420, 1, 2.0], [-170, 340, 1, 1.7], [176, 350, 2, 1.7]]: _all(("sev:guard_" if q[2] else "sev:farone_") + "abc"[q[2]], Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * q[3]), Vector3(q[0], 0, q[1])))
	for i in 12: var s := 1.0 if i % 2 else -1.0; var z := 232.0 - (i / 2) * 9.0; if i < 6: _by("sev:nest_" + "abcd"[i % 4], z, s * 13.0, -s * PI / 2, 1.0)
	for z: float in [222, 200, 178, 156]: for s: float in [-1.0, 1.0]: _by("sev:brazier", z, s * 4.8, 0.0, 0.9)
	for z: float in [200, 156]: _light(by(z, 0, 4), 18.0, 0.8, "ff7a40")
func _before() -> void:
	for i in 26: var s := 1.0 if i % 2 else -1.0; var z := -196.0 - (i / 2) * 9.0; var x := line(maxf(z, -230)).x + s * (15.0 + 12.0 * (i / 2 % 2)); put("wil:home_" + "abcde"[i % 5], Vector3(x, 0.4, z), -s * PI / 2, 1.0)
	for i in 12: put("wil:boat", Vector3(line(-230).x + (22.0 + 9.0 * (i % 4)) * (1.0 if i % 2 else -1.0) * 1.9, -0.6, -150.0 - i * 13.0), i, 1.4)
	var at := Vector3(0, -2, -470); _all("wil:trunk", Transform3D(Basis(), at)); var tree := Looks.shader("wil_strand.gdshader", {"tree": at + Vector3(0, 0, 0)}); var rng := RandomNumberGenerator.new(); rng.seed = 2
	for i in 90: var a := i * 2.399; var r := 110.0 * sqrt(i / 90.0); _toss("wil:clump_" + "ab"[i % 2], at + Vector3(r * sin(a), 178.0 - 46.0 * pow(r / 110.0, 2.0), r * cos(a)), Vector3(0, i, 0), {}, 17.0 + 5.0 * sin(i * 2.9))
	for i in 700: var a := rng.randf() * TAU; var r := 118.0 * sqrt(rng.randf_range(0.2, 1.0)); var top := 172.0 - 46.0 * pow(r / 110.0, 2.0); _hold("wil:strand", tree, Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(3.6, top - rng.randf_range(4.0, 60.0), 3.6)), at + Vector3(r * sin(a), top, r * cos(a))))
