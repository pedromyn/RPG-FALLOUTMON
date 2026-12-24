extends "res://showcase/waykit.gd"
## The way from Istanbul to the village under the castle, a design: the city of neon loses its weight. Its highway cracks, its slabs float, its towers drift by with grass on their roofs,
## and piece by piece the highway becomes a row of floating meadows with windmills. A river flows upward, to the castle. Night when you leave, bright morning when you arrive.
## You walk along -Z, from START to END. Nothing lies below but cloud. `line(z)` is the middle of the way and its height.

const START := 230.0
const END := -230.0
const DECK := 25.5                                                   # how high the highway lies above the foot of its parts
const LEVELS := [[104, 0], [92, 0.8], [80, 2], [68, 3.2], [36, 5], [0, 8], [-36, 11], [-72, 8], [-108, 5], [-150, 2]]
const MEADOWS := [[36, 1.15], [0, 1.3], [-36, 1.35], [-72, 1.2], [-108, 1.25]]      # z, size
const PLASTER := ["fff0d8", "f4dcb4", "f8d8c4", "ece4d8", "fce8b8", "e8d0b8"]
const TILES := [["c4583c", "a44434"], ["d0703c", "b0582c"], ["b04a50", "903a44"], ["5a7a9c", "48648a"]]

func line(z: float) -> Vector3: return Vector3(16.0 * sin(z * 0.021) * smoothstep(-225.0, -150.0, z), _levels(z, LEVELS, 13.0 if z < 60.0 else 2.0), z)
func hour_at(z: float) -> float: return clampf((185.0 - z) / 290.0, 0.0, 1.0)
func set_hour(h: float) -> void: super.set_hour(h); if not clouds_of.is_empty(): _tint_clouds(smoothstep(0.1, 0.8, h))

func _ready() -> void:
	_heaven("adrift_sky.gdshader", [[0.0, Vector3(-40, 40, 0), "a0a8ff", 0.75, "3c3468", 60, 480], [0.4, Vector3(-26, 60, 0), "ffb0a0", 0.9, "a878a0", 120, 620], [0.75, Vector3(-46, 50, 0), "fff0d0", 1.0, "cfe0ea", 230, 900], [1.0, Vector3(-50, 40, 0), "fff4dc", 1.0, "cfe0ea", 230, 900]])
	_cloud_sea(-46.0, ["2c2450", "443470", "6c4c94", "3c3468"], ["a8bce0", "d0def4", "ffffff", "dceaf4"])
	_load(["railtown"]); look["beam"] = _c("8a5a40", WOOD)
	_borrow("ist", "istanbul", ["eras", "istanbul", "salvador", "things", "seatown", "props"])
	_borrow("cas", "castle_town", ["castle", "salvador", "railtown", "props", "things"])
	look["cas:rock_green"] = look["cas:clod_green"]
	_highway()
	_meadows()
	_towers()
	_river()
	_arrival()
	for z: float in [180.0, 60.0, -40.0, -140.0]: _specks(line(z) + Vector3(0, 12, 0), 420, 0.14, -0.6)
	_done()
	set_hour(0.0)

func _home(at: Transform3D, kind: String, i: int, loose := false) -> void:
	var tile: Array = TILES[(i * 7 + 1) % 4]; var s := Color(0.62, 0.56, 0.78); var more := {"": _c(PLASTER[(i * 5) % 6], s), "_roof": _c(tile[0], s), "_roof2": _c(tile[1], s), "_door": _c(["4a7a8c", "a8483c", "5a8a50", "c8883c"][i % 4], s)}
	if loose: more["_foot"] = null
	_all("cas:home_" + kind, at, more)
func _highway() -> void:
	parts["cube"] = BoxMesh.new()
	for i in 14:                                                 # whole, then cracked, then in the air
		var z := 236.0 - i * 12.0; var loose := smoothstep(140.0, 70.0, z); var p := by(z, 0.0, -DECK - 0.02 * i)
		if i > 5: p += side(z) * sin(i * 2.3) * 1.4 * loose
		var b := Basis(Vector3.UP, turn(z) + PI / 2 + 0.10 * sin(i * 1.9) * loose); var lean := Basis(b.x, 0.16 * sin(i * 2.6) * loose) * Basis(b.z, atan2(line(z - 6).y - line(z + 6).y, 12.0)); var deck := Transform3D(lean * b, by(z, 0.0, -0.1) + side(z) * sin(i * 2.3) * 1.2 * loose) * Transform3D(Basis(), Vector3(0, -DECK, 0))
		_hold_all("ist:neo_deck", deck)
		for s: float in [-1.0, 1.0]: _hold("cube", _glow("2cd4e4" if s < 0.0 else "ff3a90", 1.3), deck * Transform3D(Basis.from_scale(Vector3(11.4, 0.05, 0.16)), Vector3(0, DECK + 0.13, s * 3.3)))
		for k in 2: _hold("cube", _glow("ffd890", 1.0), deck * Transform3D(Basis.from_scale(Vector3(3.2, 0.05, 0.18)), Vector3(k * 6.0 - 3.0, DECK + 0.13, 0)))
		if i < 7: put("ist:neo_pillar", p, turn(z) + PI / 2)
		elif i < 12: _toss("ist:neo_pillar", p + Vector3((26.0 + 3.0 * (i % 3)) * (1.0 if i % 2 else -1.0), 6.0 + 5.0 * (i % 3), 4.0), Vector3(0.5 * sin(i), i, 0.7 * cos(i * 2.0)))
		if i > 6: _toss("cas:clod", by(z, sin(i * 2.3), -3.6), Vector3(0.1 * sin(i), i, 0.1 * cos(i)), {"_green": null}, 0.42)
		if i > 4: for k in 5 + i: var a := k * 2.4 + i; _on2("cas:oak_leaf", deck * Vector3(5.0 * sin(a), DECK + 0.02, 4.0 * signf(cos(a)) + 0.4 * sin(k)), a, 0.10 + 0.05 * (k % 4), "7cb84c" if k % 2 else "a8c850")
	for i in 12: for s: float in [-1.0, 1.0]: if i < 6: _by("ist:neo_pole", 226.0 - i * 14.0, s * 4.4, s * PI / 2)
	for i in 9:                                                  # crates that hang where they fell off
		var z := 150.0 - i * 9.0; _toss("ist:neo_crate", by(z, [6.5, -7.5, 9.0, -11.0][i % 4], 2.0 + 2.6 * (i % 5)), Vector3(0.7 * sin(i * 2.0), i * 1.4, 0.8 * cos(i * 1.3)))
	put("ist:neo_gate", by(214.0, 0.0, -DECK), PI / 2)
func _on2(part: String, at: Vector3, around: float, size: float, tint: String) -> void: _hold(part, _c(tint, Color(0.46, 0.54, 0.66)), Transform3D(Basis(Vector3.UP, around).scaled(Vector3.ONE * size), at - Vector3(0, 1.6 * size, 0)))

func _meadows() -> void:
	for i in MEADOWS.size():
		var z: float = MEADOWS[i][0]; var s: float = MEADOWS[i][1]; put("cas:clod", by(z, 0, -0.12), i * 1.3, s, {}, null, [], Vector3(1, 1.3, 1))
		if i: _all("cas:bridge", Transform3D(Basis(Vector3.UP, turn(z + 18) + PI / 2) * Basis(Vector3.BACK, -atan2(line(z + 13).y - line(z + 23).y, 10.0)) * Basis.from_scale(Vector3(1.15, 1, 1)), by(z + 18, 0, -0.35)))
		for k in 26: var a := k * 2.399 + i; var r := s * 12.4 * sqrt((k + 6.0) / 32.0); if absf(r * sin(a)) > 3.4: _on2("cas:oak_leaf", line(z) + Vector3(r * sin(a), 0, r * cos(a)), a, 0.12 + 0.07 * (k % 4), ["7cb84c", "a8c850", "ff9ab0", "fff0a0"][k % 4])
	_all("cas:bridge", Transform3D(Basis(Vector3.UP, turn(54) + PI / 2), by(54, 0, -0.6)))
	_all("cas:bridge", Transform3D(Basis(Vector3.UP, turn(-126) + PI / 2) * Basis(Vector3.BACK, 0.22), by(-127, 0, -0.4)))
	for h in [[36, -8.5, 1.4, "a"], [0, 9.5, -1.5, "b"], [-3, -10.5, 1.5, "c"], [-36, 10.5, -1.6, "d"], [-72, -9.6, 1.6, "e"], [-108, 9.8, -1.5, "a"], [-105, -10.5, 1.4, "b"]]: _home(Transform3D(Basis(Vector3.UP, turn(h[0]) + h[2]), by(h[0], h[1], -0.1)), h[3], int(absf(h[0])), true)
	_mill(by(-38, -10.0, -0.2), 1.1, 0.8)
	for o in [[42, 9.5, 1.3], [28, 8, 1.0], [8, -9, 1.4], [-10, 9, 1.0], [-28, 9.5, 1.1], [-47, 6, 0.9], [-64, 8.6, 1.5], [-80, 7.4, 1.0], [-116, 6.5, 1.1]]: _by("cas:oak", o[0], o[1], o[0], o[2], {"_leaf": _c(["7cb84c", "68a848", "a8c050"][absi(int(o[0])) % 3], Color(0.46, 0.54, 0.66)), "_wood": look["beam"]}, -0.2)
	for z: float in [44, 28, 8, -9, -27, -46, -63, -80, -100, -117]: for s: float in [-1.0, 1.0]: _by("cas:lamp3", z, s * 3.2, 0.0, 1.0)
	for i in 34:                                                 # and many more all round
		var a := i * 2.399; var r := 46.0 + 5.2 * i; var z := 40.0 - 250.0 * fmod(i * 0.618, 1.0); var x := (r if i % 2 else -r) * 0.9; var y := -24.0 + 74.0 * fmod(i * 0.382, 1.0); var s := 0.45 + 0.35 * (i % 4)
		var n := Node3D.new(); n.position = line(z) + Vector3(x, y, 0); n.rotation = Vector3(0.10 * sin(a), a, 0.12 * cos(a)); add_child(n); put("cas:clod", Vector3.ZERO, 0.0, s, {}, n); moving.append([n, n.position.y, a, 0.8])
		for k in 1 + i % 3: put("cas:oak", Vector3(s * 6.0 * sin(k * 2.4 + i), 0, s * 6.0 * cos(k * 2.4 + i)), k, 1.2, {"_leaf": _c(["7cb84c", "68a848", "f0b048"][(i + k) % 3], Color(0.46, 0.54, 0.66)), "_wood": look["beam"]}, n)
		if i % 3 == 0: put("cas:home_" + "abcde"[i % 5], Vector3.ZERO, 1.0, 0.95, {"": _c(PLASTER[i % 6], WALL), "_roof": _c(TILES[i % 4][0], WALL), "_roof2": _c(TILES[i % 4][1], WALL), "_foot": null}, n)
		if i % 4 == 1: look["cas:chain"] = look.get("cas:chain"); _chained("cas:chain", n.position - Vector3(0, 9.0 * s, 0), n.position - Vector3(4.0 * sin(a), 62.0, 4.0), 0.0, 1.2, 4.75)
func _mill(at: Vector3, around: float, s: float) -> void:
	put("cas:windmill", at, around, s); var hub := Transform3D(Basis(Vector3.UP, around) * Basis.from_scale(Vector3.ONE * s), at + Basis(Vector3.UP, around) * Vector3(0, 14.5, 4.4) * s)
	_all("cas:sails", hub * Transform3D(Basis(Vector3.BACK, 0.5), Vector3.ZERO))

## Towers of neon, torn off with the ground they stood on. They have been in the air for a while.
func _towers() -> void:
	for i in 26:                                                 # still in place, beside the highway
		var s := -1.0 if i % 2 else 1.0; var z := 262.0 - i * 5.2; var x := 17.0 + 13.0 * fmod(i * 0.618, 1.0) + (22.0 if i % 3 == 0 else 0.0); put("ist:neo_" + ["b", "c", "e", "big", "a", "tall"][i % 6], by(z, s * x, -46.0), turn(z) - s * PI / 2, 1.0)
	for t in [["tall", 62, 90, -30, 0.20, 0.10], ["big", -54, 74, -14, -0.28, 0.12], ["c", 36, 66, 10, 0.4, -0.3], ["tall", -74, 22, -36, 0.12, -0.26], ["b", -34, 44, 26, -0.5, 0.4], ["big", 66, -8, -10, 0.3, 0.34], ["c", 48, 34, 34, 2.6, 0.3], ["e", -46, -26, 28, 0.5, -0.4], ["tall", 112, -40, -20, -0.24, 0.3], ["b", 52, -78, 26, -0.4, -0.5], ["c", -84, -70, 4, 0.3, 0.25]]:
		var b := Basis.from_euler(Vector3(t[4], t[1] * 0.1, t[5])); var at := line(t[2]) + Vector3(t[1], t[3], 0); _all("ist:neo_" + t[0], Transform3D(b, at)); var big := 1.05 if t[0] in ["tall", "big"] else 0.62
		_all("cas:clod", Transform3D(b.scaled(Vector3(big, big * 1.4, big)), at - b.y * 1.0)); var top: float = {"tall": 117.0, "big": 88.0, "c": 58.0, "b": 44.0, "e": 34.0}[t[0]]
		for k in 9: var a := k * 2.4; _all("cas:oak", Transform3D(b * Basis(Vector3.UP, a).scaled(Vector3.ONE * (0.8 + 0.2 * (k % 3))), at + b * Vector3(big * 9.5 * sin(a), 0, big * 9.5 * cos(a))), {"_leaf": _c(["7cb84c", "68a848", "a8c050"][k % 3], Color(0.46, 0.54, 0.66)), "_wood": look["beam"]})
		for k in 5: var a := k * 1.7; _on2("cas:oak_leaf", at + b * Vector3(3.0 * sin(a), top + 1.0, 3.0 * cos(a)), a, 0.7, "7cb84c")

## It rises out of the clouds, winds round the way and ends in the castle.
func _river() -> void:
	var pts := []; var ups := []
	for i in 19:
		var t := i / 18.0; var z := lerpf(120.0, -420.0, t); var a := -1.9 + t * TAU * 1.55; var r := lerpf(40.0, 30.0, smoothstep(0.0, 0.5, t)) + 34.0 * smoothstep(0.6, 1.0, t); var out := Vector3(sin(a), cos(a) * 0.7, 0)
		pts.append(line(clampf(z, -230.0, 230.0)) * Vector3(1, 1, 0) + Vector3(0, lerpf(-6.0, 96.0, t * t), z) + out * r); ups.append((Vector3.UP + out * 0.8).normalized())
	pts[-1] = Vector3(0, 112, -455); ups[-1] = Vector3.UP; _ribbon(pts, ups, 6.0, Looks.shader("way_water.gdshader", {"wide": 12.0, "speed": 0.9}))
	for i in 60: var k := i % 18; var p: Vector3 = (pts[k] as Vector3).lerp(pts[k + 1], fmod(i * 0.37, 1.0)) + Vector3(5.0 * sin(i * 2.0), 2.0 + fmod(i * 1.7, 5.0), 5.0 * cos(i * 3.0)); _hold("cas:lamp3_glow", _glow("c4f0ff", 1.0), Transform3D(Basis().scaled(Vector3.ONE * (0.4 + 0.25 * (i % 4))), p))

func _arrival() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 6
	var high := func(x: float, z: float) -> float:
		var off := absf(x - line(z).x); var y := 2.0 - 0.15 + 16.0 * smoothstep(22.0, 120.0, off) * (0.6 + 0.4 * sin(x * 0.04 + z * 0.03)) + 0.8 * sin(x * 0.11) * sin(z * 0.13) * smoothstep(6.0, 16.0, off)
		return y - 74.0 * smoothstep(-146.0, -132.0, z + 5.0 * sin(x * 0.13) + 3.0 * sin(x * 0.31)) - 80.0 * smoothstep(150.0, 210.0, off)
	_land(-126.0, -420.0, 230.0, high, _soil({"z0": 900.0, "z1": 800.0, "b1": "7cb04a", "b2": "8cbc50", "b3": "a4c858", "broad": "d8c4b0", "brock": "9a7060", "bkind": 1}), 3.8)
	put("cas:towngate", Vector3(line(END).x, 2.0, END - 4.0), 0.0)
	for i in 12: for s: float in [-1.0, 1.0]: put("cas:townwall", Vector3(s * (16.0 + i * 10.6), high.call(s * (16.0 + i * 10.6), END - 4.0 - 0.10 * i * i), END - 4.0 - 0.10 * i * i), -s * i * 0.02)
	for s: float in [-1.0, 1.0]: for i in 3: put("cas:walltower", Vector3(s * (32.0 + i * 38.0), high.call(s * (32.0 + i * 38.0), END - 6.0) , END - 6.0 - i * i * 1.4), 0.0)
	for i in 70:
		var x := rng.randf_range(-120, 120); var z := rng.randf_range(-400, -246); if absf(x) < 5.0: continue
		_home(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, high.call(x, z), z)), "abcde"[i % 5], i)
	put("cas:church", Vector3(-26, 2, -300), 0.0)
	for i in 80:
		var x := rng.randf_range(-130, 130); var z := rng.randf_range(-226, -150); if absf(x - line(z).x) < 7.0: continue
		put("cas:oak", Vector3(x, high.call(x, z) - 0.2, z), i, rng.randf_range(0.9, 1.6), {"_leaf": _c(["7cb84c", "68a848", "a8c050", "f0b048"][i % 4], Color(0.46, 0.54, 0.66)), "_wood": look["beam"]})
	for m in [[-34, -178, 0.7, 1.4], [44, -196, -0.6, 1.5]]: _mill(Vector3(m[0], high.call(m[0], m[1]) - 0.3, m[1]), m[2], m[3])
	for z: float in [-152, -168, -184, -200, -216]: for s: float in [-1.0, 1.0]: _by("cas:lamp3", z, s * 4.6)
	var keep := Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(0, 112, -520)); _all("cas:castle", keep); _all("cas:rock", keep)
	for s: float in [-1.0, 1.0]: _chained("cas:chain", Vector3(s * 70, 92, -480), Vector3(s * 120, 10, -300), 6.0, 2.2, 4.75)
