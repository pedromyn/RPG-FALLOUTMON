extends "res://showcase/waykit.gd"
## The way from Kyoto to Berlin, a design: a tunnel of red gates that does not stop. Once inside, the gates begin to roll round you like a screw, and while they turn, wood becomes concrete:
## out of the paper lamps come street lamps, out of the forest a wall of grey houses. Evening when you leave, dusk when you arrive.
## You walk along -Z, from START to END. The floor stays level; only the gates turn, so in the middle you walk on their beams. `line(z)` is the middle of the way.

const START := 230.0
const END := -230.0
const LEVELS := [[200, 0], [110, 9], [40, 15], [-60, 15], [-150, 5], [-230, 4]]
const ROLL := Vector2(86, -86)                                       # where the gates begin and end to turn

func line(z: float) -> Vector3: return Vector3(24.0 * sin((z - 100.0) * 0.024) * smoothstep(88.0, 130.0, z) + 20.0 * sin((z + 95.0) * 0.024) * smoothstep(-90.0, -130.0, z), _levels(z, LEVELS), z)
func hour_at(z: float) -> float: return clampf((130.0 - z) / 260.0, 0.0, 1.0)
func old(z: float) -> float: return smoothstep(-34.0, 46.0, z)                                                                   # 1: wood, 0: concrete
func high(x: float, z: float) -> float:
	var off := absf(x - line(z).x); var y := line(z).y - 0.05; var live := smoothstep(-60.0, 80.0, z)
	var deep := smoothstep(ROLL.x - 6.0, ROLL.x - 24.0, z) * smoothstep(ROLL.y + 6.0, ROLL.y + 24.0, z)      # under the turning gates there is nothing
	y += lerpf(3.0, 24.0, live) * smoothstep(12.0, 90.0, off) * (0.7 + 0.3 * sin(x * 0.05 + z * 0.04)); return y - 46.0 * deep * smoothstep(74.0, 40.0, off + 6.0 * sin(z * 0.1))

func _ready() -> void:
	_heaven("gates_sky.gdshader", [[0.0, Vector3(-38, 34, 0), "ffe2b8", 1.0, "f0c8a0", 160, 720], [0.5, Vector3(-32, 10, 0), "ffb8b0", 0.95, "a87c90", 130, 700], [1.0, Vector3(-36, -38, 0), "ffd4a4", 0.95, "584c6c", 120, 700]])
	_load(["railtown"]); look["beam"] = _c("6c4a40", WOOD); parts["cube"] = BoxMesh.new()
	_borrow("kyo", "kyoto_town", ["kyoto", "castle", "salvador", "railtown", "props", "things"]); _borrow("ber", "berlin_town", ["berlin", "castle", "salvador", "railtown", "props", "things"])
	_land(262.0, -330.0, 240.0, high, _soil({"z0": 60.0, "z1": -60.0, "a1": "7c9450", "a2": "94a45c", "a3": "b49c5c", "aroad": "d8c0a8", "akind": 3, "arock": "8c7480", "b1": "6c6478", "b2": "787084", "b3": "625a70", "broad": "8c8494", "bkind": 2, "brock": "5c546c", "gloom": Vector3(0.54, 0.48, 0.68)}), 3.6)
	_tunnel()
	_snakes()
	_forest()
	_streets()
	_specks(line(180.0) + Vector3(0, 10, 0), 500, 0.22, 0.7); _specks(line(60.0) + Vector3(0, 10, 0), 500, 0.22, 0.7); _specks(line(-120.0) + Vector3(0, 10, 0), 400, 0.14, 0.5)
	_done()
	set_hour(0.0)

## One gate, wood or concrete, its foot where `at` is. t: 1 is wood.
func _gate(at: Transform3D, t: float, i: int) -> void:
	if t > 0.5:
		var k := roundf((1.0 - t) * 8.0) / 4.0; _all("kyo:torii", at, {"_red": _c(Color("d8402c").lerp(Color("8c6468"), k).to_html(false), Color(0.66, 0.46, 0.62)), "_dark": _c(Color("3c2c3c").lerp(Color("5c5464"), k).to_html(false), Color(0.60, 0.50, 0.74))}); return
	var g := _c(["cfc6d0", "bcb2c0", "dcd2d6"][i % 3], Color(0.66, 0.61, 0.66)); var d := _c("94889c", Color(0.62, 0.56, 0.64))
	for b in [[-4.4, 4.0, 1.7, 9.4, 1.8, g], [4.4, 4.0, 1.7, 9.4, 1.8, g], [0, 9.4, 13.6, 1.9, 2.0, g], [0, 7.0, 9.0, 0.9, 1.3, d], [0, 10.6, 14.8, 0.6, 2.4, d]]: _hold("cube", b[5], at * Transform3D(Basis.from_scale(Vector3(b[2], b[3], b[4])), Vector3(b[0], b[1], 0)))
	if i % 3 == 0: for s: float in [-1.0, 1.0]: _hold("cube", _glow("ffc470", 1.3), at * Transform3D(Basis.from_scale(Vector3(0.5, 1.3, 1.84)), Vector3(s * 4.4, 6.0, 0)))
	if i % 4 == 1: for s: float in [-1.0, 1.0]: _hold("cube", _glow("ffc470", 1.3), at * Transform3D(Basis.from_scale(Vector3(0.9, 0.9, 2.04)), Vector3(s * 5.6, 9.4, 0)))
func _tunnel() -> void:
	var z := 222.0; var i := 0
	while z > -222.0:
		var t := old(z); var s := side(z); var a := ahead(z); var up := s.cross(a); var b := Basis(s, up, -a); var r := smoothstep(ROLL.x, ROLL.y, z) * TAU; var big := 1.0 + 0.35 * sin(smoothstep(ROLL.x, ROLL.y, z) * PI)
		var heart := line(z) + up * 3.6; _gate(Transform3D((b * Basis(Vector3.BACK, r)).scaled(Vector3.ONE * big), heart) * Transform3D(Basis(), Vector3(0, -3.6 - (0.8 if big > 1.02 else 0.0), 0)), t, i)
		if i % 6 == 2 and (z > ROLL.x or z < ROLL.y): for k: float in [-1.0, 1.0]: _by("kyo:lantern" if t > 0.5 else "ber:gaslamp", z, k * 6.7, 0.0, 1.05)
		if i % (9 if t > 0.5 else 5) == 4: _light(line(z) + up * 5.0, 18.0, 0.7 if t > 0.5 else 1.0, "ffb060" if t > 0.5 else "ffc890")
		z -= (2.9 if z > 0.0 else 4.6) if absf(z) > 80.0 else (2.5 if z > 0.0 else 3.1); i += 1
	z = ROLL.x - 4.0                                             # the floor in the middle: planks, then slabs
	while z > ROLL.y + 4.0:
		var b := Basis(side(z), Vector3.UP, -ahead(z)); var t := old(z + 6.0 * sin(z * 3.0)); _cube(b * Basis(Vector3.UP, 0.05 * sin(z * 5.0)), by(z, 0.25 * sin(z * 7.0), -0.18), Vector3(6.4 if t > 0.5 else 7.0, 0.3 if t > 0.5 else 0.7, 1.42), _c(["b07858", "a06c50", "bc8460"][absi(int(z)) % 3] if t > 0.5 else ["8c8494", "7c7488"][absi(int(z)) % 2], Color(0.60, 0.50, 0.70))); z -= 1.5

## Other tunnels, which have crept out of the ground and wind through the air.
func _snakes() -> void:
	for w in [[[-60, 4, 190], [-74, 46, 140], [-48, 78, 84], [-70, 56, 30], [-104, 74, -30], [-84, 40, -90], [-70, -4, -130]], [[70, 6, 120], [56, 50, 90], [72, 92, 40], [40, 110, -14], [58, 74, -70], [96, 48, -120], [84, -4, -170]], [[-150, 10, 60], [-160, 100, 20], [-60, 150, -60], [60, 140, -110], [150, 70, -140], [160, 0, -190]]]:
		var pts := []; for p in w: pts.append(Vector3(p[0], p[1], p[2]))
		var gone := 0; var big := 1.3 if pts.size() == 7 else 2.4
		for k in pts.size() - 1:
			var n := roundi((pts[k] as Vector3).distance_to(pts[k + 1]) / (4.6 * big))
			for j in n:
				var f := func(t: float) -> Vector3: return (pts[k] as Vector3).cubic_interpolate(pts[k + 1], pts[maxi(k - 1, 0)], pts[mini(k + 2, pts.size() - 1)], t)
				var p: Vector3 = f.call(float(j) / n); var a: Vector3 = ((f.call((j + 0.5) / n) as Vector3) - p).normalized(); var s := a.cross(Vector3.UP).normalized(); var u := s.cross(a); _gate(Transform3D((Basis(s, u, -a) * Basis(Vector3.BACK, gone * 0.10)).scaled(Vector3.ONE * big), p), smoothstep(-50.0, 60.0, p.z), gone); gone += 1

func _forest() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	for i in 260:
		var z := rng.randf_range(20, 256); var x := line(z).x + rng.randf_range(9.0, 130.0) * (1.0 if i % 2 else -1.0); if z < ROLL.x and absf(x) < 62.0: continue
		if i % 9 == 0: put("kyo:rock" + "abc"[i % 3], Vector3(x, high(x, z) - 0.3, z), i, 1.3)
		else: put("kyo:pine", Vector3(x, high(x, z) - 0.2, z), i, rng.randf_range(1.0, 2.1), {"_leaf": _c(["d8583c", "e88c3c", "5c8c54", "c84048", "6c9850"][i % 5], Color(0.60, 0.46, 0.66))})
	for h in [["a", 206, -13, 1.5], ["c", 196, 14, -1.5], ["b", 176, -14, 1.5], ["d", 160, 13, -1.5], ["store", 142, -13, 1.5]]: var x: float = by(h[1], h[2]).x; put("kyo:" + (h[0] if h[0] == "store" else "machi_" + h[0]), Vector3(x, high(x, h[1]) - 0.2, h[1]), turn(h[1]) + h[3])
	put("kyo:sanmon", Vector3(line(236).x, line(236).y, 240), PI, 1.0); put("kyo:pagoda", Vector3(-60, 0, 420), 0.0, 1.0)
	for i in 30: put("kyo:machi_" + "abcd"[i % 4], Vector3(-90.0 + 180.0 * fmod(i * 0.618, 1.0), 2, 268.0 + 60.0 * fmod(i * 0.382, 1.0)), roundf(i) * PI / 2)
func _streets() -> void:
	for i in 34:
		var s := 1.0 if i % 2 else -1.0; var z := -92.0 - (i / 2) * 12.2; var o := by(maxf(z, -229.0), 0.0); put("ber:" + ["row_a", "row_b", "nook_a", "row_c", "row_d", "nook_b"][i * 5 % 6], Vector3(o.x + s * (15.5 if i > 5 else 19.0 - i), 4.0 + (3.0 if z > -110.0 else 0.0), z), -s * PI / 2, 1.0)
		if i % 2: put("ber:row_" + "abcd"[i / 2 % 4], Vector3(o.x + s * 33.0, 3, z), -s * PI / 2, 1.25); put("ber:row_" + "badc"[i / 2 % 4], Vector3(o.x - s * 34.0, 3, z), s * PI / 2, 1.2)
	for i in 26:                                                 # houses that hang between the turning gates and the pit
		var z := 30.0 - i * 5.4; var s := 1.0 if i % 2 else -1.0; var y := -30.0 + 34.0 * fmod(i * 0.618, 1.0); if z < 6.0: _toss("ber:row_" + "abcd"[i % 4], Vector3(s * (30.0 + 26.0 * fmod(i * 0.382, 1.0)), y, z), Vector3(0.5 * sin(i * 1.7), i, 0.6 * cos(i * 2.3)), {}, 0.9)
	put("ber:judge", Vector3(0, 0, -440), 0.0, 1.0); put("ber:dom", Vector3(-70, 2, -330), 0.0, 1.2)
	_by("ber:tram", -204.0, 9.0, 0.0, 1.0)
