extends "res://showcase/waykit.gd"
## The way from Svalbard to Kyoto, a design: the northern lights are a cloth, and here they come down to the sea. You walk on them, high over the water, from ribbons of cold light to painted silk;
## in the middle a golden needle 170 m high is sewing the sky to the sea, and you go through its eye. Night when you leave, the warm evening of Kyoto when you arrive.
## You walk along -Z, from START to END, on a band WIDE metres to each side. Sea at y = 0.

const START := 230.0
const END := -230.0
const WIDE := 4.6
const LEVELS := [[196, 1.6], [60, 48], [-30, 48], [-172, 2.4]]
const NEEDLE := 0.0

func line(z: float) -> Vector3: return Vector3(26.0 * sin(z * 0.0175) * smoothstep(215.0, 150.0, z) * smoothstep(-200.0, -130.0, z), _levels(z, LEVELS), z)
func hour_at(z: float) -> float: return clampf((150.0 - z) / 300.0, 0.0, 1.0)
var sea: ShaderMaterial
func set_hour(h: float) -> void:
	super.set_hour(h); if sea == null: return
	for i in 4: sea.set_shader_parameter(["clear", "mid", "deep", "haze"][i], Color(["7c9ce0", "3c5cac", "283c84", "4a5a98"][i]).lerp(Color(["f8c8a0", "c88c9c", "7c6494", "f0c8a0"][i]), smoothstep(0.2, 0.85, h)))

func _ready() -> void:
	_heaven("silk_sky.gdshader", [[0.0, Vector3(-42, 28, 0), "c4d8ff", 0.95, "4a5a98", 110, 620], [0.45, Vector3(-34, 30, 0), "e0c0f0", 0.9, "8c78ac", 130, 680], [1.0, Vector3(-38, 34, 0), "ffe2b8", 1.0, "f0c8a0", 160, 720]])
	sea = Looks.shader("sea.gdshader"); var m := MeshInstance3D.new(); m.mesh = PlaneMesh.new(); m.mesh.size = Vector2(4000, 4000); m.material_override = sea; add_child(m)
	_load(["wayside", "railtown"]); look["beam"] = _c("6c4a40", WOOD); look["needle"] = _c("f4b43c", Color(0.90, 0.66, 0.60), {"gloss": 0.9}); look["needle_band"] = _c("ffe08c", Color(0.90, 0.72, 0.66), {"gloss": 0.9})
	_borrow("fro", "frost_town", ["frost", "salvador", "railtown", "props", "things"]); _borrow("kyo", "kyoto_town", ["kyoto", "castle", "salvador", "railtown", "props", "things"])
	var floe := CylinderMesh.new(); floe.top_radius = 11.0; floe.bottom_radius = 12.5; floe.height = 1.6; floe.radial_segments = 9; floe.rings = 1; parts["floe"] = floe; look["floe"] = _c("eef5ff", Color(0.56, 0.62, 0.94))
	_cloth()
	_north()
	_south()
	for z: float in [180.0, 90.0]: _specks(line(z) + Vector3(0, 14, 0), 600, 0.16, 1.0)
	for z: float in [-60.0, -170.0]: _specks(line(z) + Vector3(0, 14, 0), 500, 0.22, 0.7)
	_done()
	set_hour(0.0)

func _silk(p: Dictionary) -> ShaderMaterial:
	var q := {}
	for k in p: q[k] = Color(p[k]) if p[k] is String else p[k]
	return Looks.shader("way_silk.gdshader", q)
func _cloth() -> void:
	var pts := []; var ups := []
	for i in 47: var z := 212.0 - i * 9.0; pts.append(line(z)); ups.append((Vector3.UP + side(z) * 0.10 * sin(i * 0.7)).normalized())
	_band(pts, ups, WIDE, _silk({"wide": WIDE * 2.0, "t0": 150.0, "t1": 280.0}), 6, 0.35)
	put("needle", Vector3(line(NEEDLE).x, 48.0 - 104.0, NEEDLE), turn(NEEDLE))            # its eye is where the way goes through
	# the same thread, in great stitches: up out of the sea and down again
	for q in [[-46, 7.0, "3ce0a0", "6c4cf0", "c83848", 0.0], [58, 8.0, "50c8f0", "b04cf0", "2f6c8c", 1.0], [-104, 11.0, "6cf0b0", "4c6cf0", "e8a040", 2.0], [120, 12.0, "a060ff", "40e0b0", "8c3c7c", 3.0]]:
		pts = []; ups = []
		for i in 25:
			var z := 250.0 - i * 21.0; var a: float = i * PI / 4.0 + q[5]; pts.append(Vector3(q[0] + 14.0 * sin(i * 0.9 + q[5]), 26.0 + absf(q[0]) * 0.25 + (44.0 + absf(q[0]) * 0.3) * sin(a), z)); ups.append(Vector3(-signf(q[0]) * 0.8, 0.8 + 0.4 * sin(a), 0.5 * cos(a)).normalized())
		_band(pts, ups, q[1], _silk({"wide": float(q[1]) * 2.0, "one": q[2], "two": q[3], "silk": q[4], "t0": 330.0, "t1": 520.0}), 8, 1.0)
	for i in 3:                                                  # loose ends wind round the needle
		pts = []; ups = []
		for k in 16: var a := k * 0.8 + i * 2.1; var r := 10.0 + 1.8 * k; pts.append(Vector3(line(NEEDLE).x + r * sin(a), 104.0 - k * 5.0 + i * 5.0, NEEDLE + r * cos(a))); ups.append(Vector3(sin(a), 0.5, cos(a)).normalized())
		if i < 2: pts.resize(8); ups.resize(8)
		_band(pts, ups, 2.2, _silk({"wide": 4.4, "one": "7cffd0", "two": "8c5cff", "silk": ["c83848", "2f6c8c", "e8a040"][i], "t0": 10.0, "t1": 50.0}), 8)
	for i in 34:                                                 # lamps that float beside the way
		var z := 190.0 - i * 11.0; var s := 1.0 if i % 2 else -1.0; var p := by(z, s * (6.4 + 1.2 * (i % 3)), 0.8 + 1.0 * (i % 4))
		if z > 30.0: _hold("fro:shard", _glow("a8ffe0" if i % 3 else "d9b4ff", 1.3), Transform3D(Basis.from_euler(Vector3(i, i * 2.0, 0)).scaled(Vector3.ONE * 0.8), p))
		else: put("kyo:lantern", p - Vector3(0, 1.0, 0), i, 0.95)
	for z: float in [120.0, 60.0]: _light(by(z, 0, 4), 24.0, 0.7, "80ffd0")
	for z: float in [-60.0, -110.0, -160.0]: _light(by(z, 0, 4), 24.0, 0.7, "ffb060")

func _isle_high(mid: Vector2, reach: float, top: float) -> Callable:
	return func(x: float, z: float) -> float:
		var d := Vector2(x, z).distance_to(mid) / reach; return top * smoothstep(1.0, 0.5, d) - 8.0 * smoothstep(0.82, 1.03, d) + 0.8 * sin(x * 0.2) * sin(z * 0.17) * smoothstep(1.0, 0.7, d)
func _north() -> void:
	var snow := {"z0": 900.0, "z1": 800.0, "b1": "eef5ff", "b2": "e0eafc", "b3": "f8fbff", "broad": "a8b4d8", "brock": "8c90c4", "gloom": Vector3(0.50, 0.54, 0.84)}
	_land(188.0, 330.0, 170.0, func(x: float, z: float) -> float: return 1.4 + 26.0 * smoothstep(14.0, 120.0, absf(x - line(z).x)) * smoothstep(214.0, 280.0, z) * (0.7 + 0.3 * sin(x * 0.06)) - 9.0 * smoothstep(210.0, 194.0, z + 5.0 * sin(x * 0.09)), _soil(snow), 3.4)
	for h in [["a", 222, -12, 1.5, "b8443c"], ["c", 236, -13, 1.5, "e8dcc8"], ["b", 224, 13, -1.5, "3c6c8c"], ["d", 238, 12, -1.5, "d89a3c"]]: _by("fro:cabin_" + h[0], h[1], h[2], h[3], 1.0, {"": _c(h[4], Color(0.50, 0.52, 0.88))}, -0.3)
	for z: float in [244, 232, 219]: for s: float in [-1.0, 1.0]: _by("fro:lamp3", z, s * 4.4, s, 1.05, {}, -0.2)
	put("fro:beacon", Vector3(34, 1, 206), -0.6, 1.2); put("fro:ship", Vector3(-34, 0.0, 182), 0.7, 0.8)
	for i in 60: var x := 24.0 + 130.0 * fmod(i * 0.618, 1.0); var z := 226.0 + 90.0 * fmod(i * 0.382, 1.0); x *= 1.0 if i % 2 else -1.0; put("fro:fir", Vector3(x, 1.0 + 26.0 * smoothstep(14.0, 120.0, absf(x)) * smoothstep(214.0, 280.0, z) * (0.7 + 0.3 * sin(x * 0.06)), z), i, 1.0 + 0.25 * (i % 4))
	for i in 9: var x := -110.0 + i * 27.0; _toss("fro:blade" + "abc"[i % 3], Vector3(x, -6, 340.0 + 16.0 * sin(i * 2.0)), Vector3(0, i, 0.3 * sin(i * 1.7)), {}, 1.3 + 0.3 * (i % 3))
	for i in 24:                                                 # floes, with what stood on them
		var a := i * 2.399; var z := 176.0 - 190.0 * fmod(i * 0.618, 1.0); var x := (18.0 + 90.0 * fmod(i * 0.382, 1.0)) * (1.0 if i % 2 else -1.0); var s := 0.35 + 0.22 * (i % 4); put("floe", Vector3(x, 0.35, z), a, s); if i % 4 == 0: put("fro:cabin_" + "abd"[i % 3], Vector3(x, 0.8, z), a, 0.9, {"": _c(["b8443c", "d89a3c", "3c6c8c"][i % 3], Color(0.50, 0.52, 0.88))})
		elif i % 4 == 1: for k in 3: put("fro:fir", Vector3(x + 3.0 * sin(k * 2.0), 0.7, z + 3.0 * cos(k * 2.0)), k, 0.9)
		else: _toss("fro:bloom" + "abc"[i % 3], Vector3(x, 0.4, z), Vector3(0, a, 0), {}, 0.6)

func _south() -> void:
	var o := Vector2(line(-215).x, -262); var top := 2.2; var high := _isle_high(o, 86.0, top)
	_isle(o, 86.0, high, _soil({"z0": 900.0, "z1": 800.0, "b1": "8c9c58", "b2": "a0ac60", "b3": "b4a868", "brock": "8c7480", "gloom": Vector3(0.56, 0.50, 0.68)}))
	for i in 11: var z := -40.0 - i * 13.0; put("kyo:torii", Vector3(line(z).x, line(z).y - 0.4, z), turn(z), 1.05)
	for i in 9: var z := 40.0 - i * 26.0; for s: float in [-1.0, 1.0]: put("kyo:torii", Vector3(s * (56.0 + 12.0 * (i % 3)), -1.5, z - 20.0), 0.2 * s * i, 1.4 + 0.5 * (i % 3))      # in the sea
	put("kyo:sanmon", Vector3(o.x, high.call(o.x, -238.0), -238), 0.0, 1.0)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	for i in 46:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 74.0; var x := o.x + r * cos(a); var z := o.y + r * sin(a); if absf(x - o.x) < 9.0: continue
		if i % 2 or z > -236.0: put("kyo:pine", Vector3(x, high.call(x, z), z), a, rng.randf_range(1.0, 1.9), {"_leaf": _c(["d8583c", "e88c3c", "5c8c54", "c84048"][i % 4], Color(0.60, 0.46, 0.66))})
		else: put("kyo:machi_" + "abcd"[i / 2 % 4], Vector3(x, high.call(x, z) - 0.1, z), roundf(a) * PI / 2, 1.0)
	put("kyo:pagoda", Vector3(6, 4, -470), 0.0, 1.0)
	for i in 5: var mid := Vector2([-86, 92, -130, 140, 74][i], [-96, -60, -190, -170, -210][i]); var t := 5.0 + 2.0 * (i % 3); var g := _isle_high(mid, 24.0 + 4.0 * (i % 2), t); _isle(mid, 24.0 + 4.0 * (i % 2), g, _soil({"z0": 900.0, "z1": 800.0, "b1": "8c9c58", "b2": "a0ac60", "b3": "b4a868", "brock": "8c7480", "gloom": Vector3(0.56, 0.50, 0.68)})); put("kyo:rock" + "abc"[i % 3], Vector3(mid.x + 8, t - 0.6, mid.y), i, 2.0); for k in 4: put("kyo:pine", Vector3(mid.x + 7.0 * sin(k * 1.9), t - 0.4, mid.y + 7.0 * cos(k * 1.9)), k, 1.8, {"_leaf": _c(["d8583c", "e88c3c", "5c8c54"][(i + k) % 3], Color(0.60, 0.46, 0.66))})
