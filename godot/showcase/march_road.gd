extends "res://showcase/waykit.gd"
## The way from the village under the castle to Svalbard, a design: the castle once sent an army of empty armours north, each as high as a tower, to fight the violet ice. They froze in mid step.
## You walk between their legs, first through meadows, then through snow, and cross a gorge on a sword that fell. Day when you leave, a night of northern lights when you arrive.
## You walk along -Z, from START to END. `line(z)` is the middle of the way, `high(x, z)` the land.

const START := 230.0
const END := -230.0
const GORGE := Vector2(-52, -112)                                   # the sword lies over it
const LEVELS := [[230, 0], [150, 6], [90, 2], [30, 10], [-30, 14], [-130, 14], [-180, 7], [-230, 2]]

func line(z: float) -> Vector3: return Vector3(20.0 * sin((z - 40.0) * 0.020) * smoothstep(-40.0, 0.0, z) + 14.0 * sin((z + 125.0) * 0.03) * smoothstep(-125.0, -160.0, z), _levels(z, LEVELS) + 1.6 * smoothstep(-34.0, -42.0, z) * smoothstep(-128.0, -120.0, z) + _drift(z), z)
func _drift(z: float) -> float: return 2.9 * smoothstep(-8.0, -26.0, z) * smoothstep(-45.0, -39.5, z)       # snow over the hilt of the sword
func hour_at(z: float) -> float: return clampf((150.0 - z) / 300.0, 0.0, 1.0)
func high(x: float, z: float) -> float:
	var off := absf(x - line(z).x); var y := _levels(z, LEVELS) - 0.05; var cold := smoothstep(60.0, -120.0, z)
	y += (10.0 + 34.0 * cold) * smoothstep(26.0, 150.0, off) * (0.65 + 0.35 * sin(x * 0.035 + z * 0.028) + 0.18 * sin(x * 0.10 - z * 0.08)) + 0.9 * sin(x * 0.10) * sin(z * 0.12) * smoothstep(5.0, 14.0, off)
	y += _drift(z) * smoothstep(14.0, 8.0, off)
	var g := z + 7.0 * sin(x * 0.05); return y - 58.0 * smoothstep(GORGE.x, GORGE.x - 9.0, g) * smoothstep(GORGE.y, GORGE.y + 9.0, g)

func _ready() -> void:
	_heaven("march_sky.gdshader", [[0.0, Vector3(-46, 40, 0), "fff4dc", 1.0, "cfe0ea", 200, 800], [0.35, Vector3(-30, 46, 0), "ffe0c0", 0.95, "c8bcd8", 150, 700], [0.7, Vector3(-28, 36, 0), "c0b0f0", 0.9, "6a64a8", 110, 640], [1.0, Vector3(-42, 28, 0), "c4d8ff", 0.95, "4a5a98", 110, 620]])
	_load(["wayside", "railtown"]); look["beam"] = _c("8a5a40", WOOD)
	_borrow("cas", "castle_town", ["castle", "salvador", "railtown", "props", "things"]); _borrow("fro", "frost_town", ["frost", "salvador", "railtown", "props", "things"])
	_land(262.0, -330.0, 260.0, high, _soil({"z0": 70.0, "z1": -30.0, "a1": "7cb04a", "a2": "8cbc50", "a3": "a4c858", "aroad": "c8a080", "arock": "9a7a78", "b1": "eef5ff", "b2": "e0eafc", "b3": "f8fbff", "broad": "a8b4d8", "brock": "6c6494", "gloom": Vector3(0.56, 0.58, 0.82)}), 3.4)
	_army()
	_sword()
	_ice()
	_wayside()
	_behind()
	_before()
	for z: float in [170.0, 60.0]: _specks(line(z) + Vector3(0, 10, 0), 300, 0.12)
	for z: float in [10.0, -90.0, -180.0]: _specks(line(z) + Vector3(0, 14, 0), 700, 0.16, 1.0)
	_done()
	set_hour(0.0)

func _paint(up: float, snow: float) -> Dictionary:
	var m := func(t: String, g: String, shine := 0.0) -> Material:
		var key := [t, up, snow]; if not mixed.has(key): mixed[key] = Looks.shader("way_frost.gdshader", {"tint": Color(t), "gloom": Color(g), "up": up, "snow": snow, "gloss": shine})
		return mixed[key]
	return {"": m.call("6c6490", "a898c8", 1.0), "_gold": m.call("f0b040", "e0a890", 1.0), "_dark": m.call("3a3254", "a898c8"), "_cloth": m.call("b0243c", "b090c0"), "_cloth2": m.call("7c1c40", "b090c0"), "_eye": _glow("ffb048", 1.6) if up < 1.0 else m.call("1c1838", "a898c8"), "_blade": m.call("b8b8d4", "a8a8d8", 1.0), "_groove": m.call("8078a4", "a898c8"), "_grip": m.call("5a3040", "a898c8"), "_wood": m.call("6a4638", "a898c8")}
## Everyone walks north. up: how far the ice has climbed.
func _army() -> void:
	for k in [["c", 196, -30, 1.0, 0.0], ["b", 178, 34, 1.0, 0.0], ["a", 118, 2, 1.55, 0.0], ["c", 92, -44, 1.1, 0.0], ["b", 60, 40, 1.15, 5.0], ["a", 26, -34, 1.2, 15.0], ["c", 10, 38, 1.2, 20.0], ["b", -22, 1, 1.7, 26.0], ["a", -40, 62, 1.2, 34.0], ["c", -44, -52, 1.25, 38.0], ["b", -140, -36, 1.2, 46.0], ["a", -148, 36, 1.3, 52.0], ["c", -186, 40, 1.3, 64.0], ["b", -200, -50, 1.2, 80.0]]:
		_march(k[0], by(k[1], k[2]) * Vector3(1, 0, 1), turn(k[1]) + PI + 0.12 * sin(k[1]), k[3], k[4], clampf((40.0 - k[1]) / 100.0, 0.0, 1.0))
	for i in 34:                                                 # the ranks farther out
		var s := -1.0 if i % 2 else 1.0; var z := 230.0 - 470.0 * fmod(i * 0.618, 1.0); var x := s * (82.0 + 30.0 * (i % 4)); if z < -36.0 and z > -124.0: z += 90.0
		var t := (40.0 - z) / 200.0; _march("abc"[i % 3], Vector3(x, 0, z), PI + 0.2 * sin(i * 3.0), 1.0 + 0.1 * (i % 3), maxf(0.0, roundf(t * 5.0) * 14.0), 1.0 if z < 0.0 else 0.0)
func _march(kind: String, at: Vector3, around: float, s: float, up: float, snow: float) -> void:
	var y := high(at.x, at.z); _all("march_" + kind, Transform3D(Basis(Vector3.UP, around).scaled(Vector3.ONE * s), Vector3(at.x, y - 0.5, at.z)), _paint(0.0 if up <= 0.0 else y + up * 0.55, snow))
	if up > 0.0: for k in 7: var a := k * 0.9 + at.x; _grow("bloom" if k % 2 else "spike", Vector3(at.x, y - 1.5, at.z) + Basis(Vector3.UP, around) * Vector3((5.0 if k % 2 else -5.0) * s + 2.6 * sin(a), 0, (9.0 if (k % 2 == 1) == (kind != "b") else -9.0) * s + 3.0 * cos(a)), k, 0.35 + up * 0.012 * (1.0 + 0.3 * (k % 3)))
func _grow(what: String, at: Vector3, i: int, size: float, lean := Vector3.ZERO) -> void:
	if absf(at.x - line(at.z).x) > 3.6 + 3.4 * size: _toss("fro:" + what + "abc"[posmod(i, 3)], at, lean if lean != Vector3.ZERO else Vector3(0.1 * sin(i * 2.0), i * 1.7, 0.1 * cos(i * 3.0)), {}, size)

func _sword() -> void:
	var y := 14.0; _all("sword", Transform3D(Basis.from_euler(Vector3(0, PI, 0)), Vector3(0, y + 0.1, -38)), _paint(0.0, 0.0))
	for k in 5: _grow("spike", Vector3(9.0 + 2.0 * sin(k), y - 3.0, -44.0 - k * 2.0), k, 0.5 + 0.1 * k, Vector3(0.2, k, -0.4))

func _ice() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	for i in 230:
		var z := rng.randf_range(-228, 46); var far := rng.randf(); var x := line(z).x + (5.0 + 130.0 * far * far) * (1.0 if i % 2 else -1.0); var t := smoothstep(60.0, -160.0, z)
		if rng.randf() > 0.25 + t: continue
		_grow("bloom" if i % 3 else "spike", Vector3(x, high(x, z) - 0.8, z), i, (0.25 + 1.3 * t * rng.randf()) * (1.0 + far))
	for b in [[-60, -108, 0.3, 0.55, 0.35], [70, -110, -0.4, 0.62, -0.3], [-96, -60, 0.8, 0.7, 0.3], [104, -70, -0.8, 0.75, -0.35], [-76, -170, 0.4, 0.9, 0.4], [82, -196, -0.4, 1.0, -0.42], [-120, -210, 0.6, 1.3, 0.3], [130, -226, -0.6, 1.4, -0.3], [40, -84, 0.1, 0.45, -0.4], [-34, -80, 1.1, 0.42, 0.45]]: _toss("fro:blade" + "abc"[absi(int(b[0])) % 3], Vector3(b[0], high(b[0], b[1]) - 6.0, b[1]), Vector3(0, b[2], b[4]), {}, b[3])
	for i in 26: var z := -56.0 - i * 2.1; _toss("fro:spike" + "abc"[i % 3], Vector3((9.0 + 26.0 * fmod(i * 0.618, 1.0)) * (1.0 if i % 2 else -1.0), -46, z), Vector3(0.2 * sin(i), i, 0.2 * cos(i)), {}, 1.6 + 1.8 * fmod(i * 0.382, 1.0))
	for z: float in [30.0, -10.0, -40.0, -124.0, -160.0, -200.0]: _light(by(z, 9.0 if int(z) % 20 else -9.0, 5.0), 26.0, 0.9, "b45cff")

func _wayside() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 9
	for i in 330:
		var z := rng.randf_range(-228, 250); var x := line(z).x + rng.randf_range(7.0, 150.0) * (1.0 if i % 2 else -1.0); if z < GORGE.x + 14.0 and z > GORGE.y - 14.0: continue
		var y := high(x, z); var s := rng.randf_range(0.8, 1.5); var snowy := z + rng.randf_range(-30, 30) < 26.0
		if snowy: if i % 3: put("fro:fir", Vector3(x, y, z), i, s * 1.3)
		else: put("cas:oak", Vector3(x, y - 0.2, z), i, s, {"_leaf": _c(["7cb84c", "68a848", "a8c050", "f0b048"][i % 4] if z > 80.0 else ["d8a040", "c87040", "a8a050"][i % 3], Color(0.46, 0.54, 0.66)), "_wood": look["beam"]})
	for z: float in [216, 200, 160, 140, 76, 58]: for s: float in [-1.0, 1.0]: _by("cas:lamp3", z, s * 4.6)
	for z: float in [8, -8, -130, -146, -162, -178, -194, -210]: for s: float in [-1.0, 1.0]: _by("fro:lamp3", z, s * 4.6, s)
	for h in [["a", 150, -11, 1.4], ["b", 140, 13, -1.4]]: _by("cas:home_" + h[0], h[1], h[2], h[3], 1.0, {"": _c("fff0d8", WALL), "_roof": _c("c4583c", WALL), "_roof2": _c("a44434", WALL)})
	for h in [["b", 4, 13, -1.5, "b8443c"], ["d", -8, -13, 1.5, "3c6c8c"]]: put("fro:cabin_" + h[0], by(h[1], h[2]) * Vector3(1, 0, 1) + Vector3(0, line(h[1]).y - 0.3, 0), turn(h[1]) + h[3], 1.0, {"": _c(h[4], Color(0.50, 0.52, 0.88))})
	_by("fro:fire", -14.0, 9.0, 0.0, 1.0); _light(by(-14.0, 8.0, 3.0), 22.0, 1.2, "ff9c48")

func _behind() -> void:
	var keep := Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.35), Vector3(30, 120, 520)); _all("cas:castle", keep); _all("cas:rock", keep)
	put("cas:towngate", Vector3(line(START).x, 0, START + 10.0), PI)
	for i in 14: for s: float in [-1.0, 1.0]: var x := line(START).x + s * (16.0 + i * 10.6); put("cas:townwall", Vector3(x, high(x, START + 10), START + 10.0), PI)
	for i in 50: var x := -110.0 + 220.0 * fmod(i * 0.618, 1.0); put("cas:home_" + "abcde"[i % 5], Vector3(x, 1, 256 + 60.0 * fmod(i * 0.382, 1.0)), i, 1.0, {"": _c(["fff0d8", "f4dcb4", "f8d8c4"][i % 3], WALL), "_roof": _c(["c4583c", "d0703c", "5a7a9c"][i % 3], WALL), "_roof2": _c("a44434", WALL)})
func _before() -> void:
	var o := Vector3(line(END).x, 2.0, END - 4.0); put("fro:arch", o, 0.0, 1.3)
	for i in 26: var s := 1.0 if i % 2 else -1.0; var z := END - 16.0 - (i / 4) * 13.0; var x := o.x + s * (10.0 + 11.0 * (i / 2 % 4)); put("fro:cabin_" + "badc"[i % 4], Vector3(x, high(x, z) - 0.2, z), -s * PI / 2, 1.0, {"": _c(["b8443c", "d89a3c", "3c6c8c", "e8dcc8", "4c8468"][i % 5], Color(0.50, 0.52, 0.88))})
	for b in [[2, -420, 0.12, 2.2, 0.05], [-60, -400, 0.75, 2.0, 0.30], [64, -396, -0.35, 2.3, -0.30], [-120, -380, 0.15, 2.1, 0.42], [124, -384, -1.1, 1.8, -0.2], [-22, -440, -0.6, 2.3, 0.3], [30, -436, 0.7, 2.1, -0.3]]: _toss("fro:blade" + "abc"[absi(int(b[0])) % 3], Vector3(b[0], -6, b[1]), Vector3(0, b[2], b[4]), {}, b[3])
