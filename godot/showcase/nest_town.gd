extends "res://showcase/waykit.gd"
## The nest of lost clouds, a design: where everything goes that the wind has ever carried off. Nimbo, who no longer knows whom he lost, picks it all up and keeps it.
## You walk along -Z over three heaps of cloud, joined by umbrellas that lie open one after the other, up to the nest itself: a round floor of cloud with a wall of storm around it. On the last heap before it are two hollows, side by side, where two dragons once slept.

const HEAPS := [[98.0, 0.0, 22.0, 0.0], [44.0, 3.0, 19.0, 4.0], [-16.0, -4.0, 24.0, 9.0]]      # z, x, how far it reaches, how high it is
const NEST := Vector3(0, 14, -102)
const WIDE := 46.0
const RED := "a02850"
const CREAM := "fbeee0"
const SLATE := "7683ae"
const LILAC := Color(0.66, 0.58, 0.84)

func line(z: float) -> Vector3: return Vector3(_levels(z, [[86, 0], [54, 3], [30, 3], [0, -4], [-30, -4], [-60, 0]]), _levels(z, [[84, 0], [56, 4], [32, 4], [2, 9], [-34, 9], [-60, 14]]), z)
func set_hour(_h: float) -> void: super.set_hour(0.0)
func hour_at(_z: float) -> float: return 0.0

func _ready() -> void:
	_heaven("nest_sky.gdshader", [[0.0, Vector3(-40, 34, 0), "ffe6c4", 1.0, "fcdccb", 130, 620], [1.0, Vector3(-40, 34, 0), "ffe6c4", 1.0, "fcdccb", 130, 620]])
	_cloud_sea(-26.0, ["c9b2dc", "f0cfda", "fff0e2", "ffdfcc"], ["c9b2dc", "f0cfda", "fff0e2", "ffdfcc"])
	_tint_clouds(0.0)
	_borrow("kyo", "kyoto_town", ["kyoto", "castle", "salvador", "railtown", "props", "things"])
	_borrow("hk", "hongkong_town", ["hongkong", "castle", "salvador", "railtown", "props", "things"])
	_load(["wayside", "academy"])
	var pale := Looks.shader("nest_cloud.gdshader")
	var storm := Looks.shader("nest_cloud.gdshader", {"low": Color("46508a"), "mid": Color("6472a4"), "lit": Color("8f9ac4"), "top": Color("ccc6e0")})
	for k in "abc":
		look["con_cloud_" + k] = pale
		parts["storm_" + k] = parts["con_cloud_" + k]
		look["storm_" + k] = storm
	parts["beam"] = BoxMesh.new(); parts["string"] = BoxMesh.new(); parts["pole"] = _pole()
	_kite()
	_heaps()
	_umbrellas()
	_beds()
	_nest()
	_kept()
	_sky_full()
	for z: float in [90.0, 20.0, -60.0, -120.0]: _specks(line(maxf(z, -60.0)) + Vector3(0, 8, minf(z + 60.0, 0.0)), 260, 0.16, -0.3)
	_done()

func _floor(b1: String, b2: String, b3: String, rock: String) -> ShaderMaterial: return _soil({"z0": 900.0, "z1": 800.0, "b1": b1, "b2": b2, "b3": b3, "broad": b3, "brock": rock, "gloom": Vector3(0.68, 0.60, 0.86)})
## Flat to walk on, round at its edge.
func _heap(mid: Vector2, reach: float, top: float, swell := 0.35) -> Callable:
	return func(x: float, z: float) -> float:
		var d := Vector2(x, z).distance_to(mid) / reach; return top + swell * sin(x * 0.31 + mid.y) * sin(z * 0.27) * smoothstep(0.9, 0.5, d) - 10.0 * pow(smoothstep(0.80, 1.12, d), 1.6)
func _puffs(at: Vector3, reach: float, what: String, count: int, size: float, drop := 0.0, seed_ := 0.0) -> void:
	for i in count:
		var a := i * TAU / count + seed_; _toss(what + "_" + "abc"[i % 3], at + Vector3(reach * sin(a), -drop - 1.2 * (i % 3), reach * cos(a)), Vector3(0, a * 3.0 + i, 0), {}, size * (0.85 + 0.3 * absf(sin(i * 2.3 + seed_))))

func _heaps() -> void:
	var white := _floor("fdeee6", "f6dfe2", "fff8ee", "d8c0de")
	for q in HEAPS:
		var mid := Vector2(q[1], q[0]); _isle(mid, q[2], _heap(mid, q[2], q[3]), white)
		_puffs(Vector3(q[1], q[3] - 7.0, q[0]), q[2] * 0.96, "con_cloud", 13, 0.62, 0.0, q[0])
		for i in 18:                                             # its edge swells up, but not where you come and go
			var a := i * TAU / 18.0; if absf(sin(a)) < 0.42: continue
			_toss("con_cloud_" + "abc"[i % 3], Vector3(q[1] + q[2] * 1.02 * sin(a), q[3] - 1.3 + 0.5 * sin(i * 2.7), q[0] + q[2] * 1.02 * cos(a)), Vector3(0, i * 1.9, 0), {}, 0.30 + 0.12 * absf(sin(i * 1.7)))
		_puffs(Vector3(q[1], q[3] - 13.0, q[0]), q[2] * 0.55, "con_cloud", 7, 1.0, 2.0, q[0] + 1.0)

static func _pole() -> Mesh:
	var m := CylinderMesh.new(); m.top_radius = 0.05; m.bottom_radius = 0.07; m.height = 3.5; m.radial_segments = 6; m.rings = 1
	return m

## Umbrellas, open, each a step.
func _umbrellas() -> void:
	var i := 0
	for q in [[81.0, 60.0], [28.0, 3.0], [-36.0, -61.0]]:
		var z: float = q[0]
		while z > q[1]:
			var p := line(z); var s := 1.62 + 0.10 * sin(i * 2.0); _umbrella(p + Vector3(0.25 * sin(i * 1.7), 0.08 - 3.5 * s, 0), Vector3.ZERO, s, i, 0.7 * i); i += 1; z -= 3.7
func _umbrella(at: Vector3, lean: Vector3, s: float, i: int, spin := 0.0) -> void:
	var red: String = [RED, CREAM, RED, SLATE, "c8486a"][i % 5]; var b := Basis.from_euler(lean) * Basis(Vector3.UP, spin) * Basis.from_scale(Vector3.ONE * s)
	var here := Transform3D(b, at)
	_hold("kyo:umbrella_red", _c(red, LILAC), here)
	if parts.has("kyo:umbrella_cloth"): _hold("kyo:umbrella_cloth", _c("fff6e6" if red != CREAM else RED, LILAC), here)
	_hold("pole", _c("6a4048", WOOD), here * Transform3D(Basis(), Vector3(0, 1.75, 0)))

## Where they slept: two hollows, coiled like those who lay in them. One is wine-red with old scales, the other has been empty for long; what glows in it is the last of his brother's lightning.
func _beds() -> void:
	var c := Vector3(-4, 9.1, -16)
	for s: float in [-1.0, 1.0]:
		var pts := []; for k in 30: var a := k * 0.44; var r := 7.6 - k * 0.20; pts.append(c + Vector3(s * 10.4 + r * sin(a) * s, 0.15 + 0.02 * k, r * cos(a) * 1.15))
		_tube(pts, func(t: float) -> float: return 0.95 * sin(PI * clampf(t * 0.94 + 0.05, 0.0, 1.0)) + 0.12, look["con_cloud_a"] if s < 0 else look["storm_a"], 10, 3)
		for i in 26:
			var a := i * 2.399; var r := 1.2 + 7.0 * sqrt(i / 26.0); var p := c + Vector3(s * 10.4 + r * sin(a), 0.35, r * cos(a))
			if s < 0: _cube(Basis.from_euler(Vector3(0.3 * sin(i), a, 0.4 * cos(i * 2.0))), p, Vector3(0.62, 0.10, 0.80), _c(RED if i % 3 else "7c1c44", LILAC, {"gloss": 0.4}))
			elif i % 4 == 0: _bolt(p, p + Vector3(sin(a * 2.0) * 1.6, 2.4 + sin(i), cos(a * 2.0) * 1.6), i)
	_light(c + Vector3(10.4, 3, 0), 18.0, 1.1, "9fdcff")
func _bolt(a: Vector3, b: Vector3, i: int) -> void:
	var p := a
	for k in 4: var q := a.lerp(b, (k + 1) / 4.0) + Vector3(0.35 * sin(k * 9.0 + i), 0, 0.35 * cos(k * 7.0 + i)); var y := (q - p); var u := y.normalized(); var x := u.cross(Vector3.FORWARD).normalized(); _cube(Basis(x, u, x.cross(u)), (p + q) / 2.0, Vector3(0.11, y.length() + 0.05, 0.11), _glow("bfeaff", 1.4)); p = q

func _nest() -> void:
	var mid := Vector2(NEST.x, NEST.z); _isle(mid, WIDE + 6.0, _heap(mid, WIDE + 6.0, NEST.y, 0.18), _floor("d9d2ea", "cbc6e4", "e8def0", "8c90c0"))
	_puffs(NEST + Vector3(0, -9, 0), WIDE * 0.98, "con_cloud", 22, 0.9, 0.0, 0.4)
	_puffs(NEST + Vector3(0, -18, 0), WIDE * 0.6, "con_cloud", 12, 1.6, 2.0, 1.4)
	for ring in 3:                                               # the storm around it, open where you come in
		var n := 22 + ring * 4
		for i in n:
			var a := (i + 0.5 * ring) * TAU / n; if absf(wrapf(a, -PI, PI)) < 0.30 - 0.03 * ring: continue
			_toss("storm_" + "abc"[(i + ring) % 3], NEST + Vector3((WIDE + 4.0 + ring * 7.0) * sin(a), -1.5 + ring * 6.5 + 2.0 * sin(i * 1.9), (WIDE + 4.0 + ring * 7.0) * cos(a)), Vector3(0, i * 2.2, 0), {}, 0.62 + 0.2 * ring + 0.12 * sin(i * 3.1))

## What the wind took and he kept, heaped against the storm.
func _kept() -> void:
	for i in 64:
		var a := lerpf(0.42, TAU - 0.42, i / 63.0); var r := WIDE - 3.2 - 2.4 * absf(sin(i * 2.7)); var p := NEST + Vector3(r * sin(a), 0, r * cos(a)); var k := i % 8
		if k in [0, 3, 5]: _umbrella(p + Vector3(0, 0.6 + 0.5 * sin(i * 1.3), 0), Vector3(0.9 * sin(i * 2.0), 0, 0.9 * cos(i * 1.6)), 0.8 + 0.3 * absf(sin(i)), i, i)
		elif k == 1: _toss("hk:sampan", p + Vector3(0, 0.5, 0), Vector3(0.35 * sin(i), a + 1.2, 0.5 * cos(i)), {}, 1.15)
		elif k in [2, 6]: _toss("kyo:lantern", p, Vector3(0.3 * sin(i), a, 0.3 * cos(i * 3.0)), {}, 1.1)
		elif k == 4: _toss("hk:redlamps", p + Vector3(0, 3.2, 0), Vector3(0, i, 0.2), {}, 1.0)
		else: _toss("kyo:torii", p + Vector3(0, -0.6, 0), Vector3(0.12 * sin(i), a, 0.25 * cos(i)), {}, 0.62)
	_toss("hk:junk", NEST + Vector3(27, 1.0, -36), Vector3(0.12, 0.7, 0.30), {}, 1.15)
	_toss("hk:junk", Vector3(13.5, 1.2, 102), Vector3(-0.06, -0.5, -0.24), {}, 0.62)                # the one that brought somebody here before you
	for q in [[-9, 104, 0], [-13, 92, 1], [10, 90, 2], [-9, 50, 3], [14, 42, 4], [-8, 36, 5], [16, -4, 6], [-17, 4, 7], [-21, -28, 8]]:
		var y := 0.0 if q[1] > 70 else 4.0 if q[1] > 20 else 9.0
		if q[2] % 3 == 0: _toss("kyo:lantern", Vector3(q[0], y, q[1]), Vector3(0.12, q[2], 0.1), {}, 1.0)
		else: _umbrella(Vector3(q[0], y + 0.1, q[1]), Vector3(1.25 * sin(q[2] * 1.7), 0, 1.25 * cos(q[2] * 1.7)), 0.8, q[2])
	for i in 9: var z := 100.0 - i * 21.0; put("hk:redlamps", by(maxf(z, -60.0), 8.5 * (1.0 if i % 2 else -1.0), 8.5) + Vector3(0, 0, minf(z + 60.0, 0.0)), i, 1.0)

## A kite: two halves of cloth, and a tail with bows.
func _kite() -> void:
	for k in 2:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := 1.0 if k else -1.0
		for f: float in [0.04, -0.04]: for v in ([Vector3(0, 1.2, f), Vector3(s, 0.35, 0), Vector3(0, -1.6, f)] if (s > 0) == (f > 0) else [Vector3(0, 1.2, f), Vector3(0, -1.6, f), Vector3(s, 0.35, 0)]): st.add_vertex(v)
		st.generate_normals(); st.index(); parts["kite" + ("_two" if k else "")] = st.commit()
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var a := Vector3(0.35 * sin(i * 0.9), -1.6 - i * 0.6, 0.2 * cos(i * 1.1)); var b := Vector3(0.35 * sin((i + 1) * 0.9), -2.2 - i * 0.6, 0.2 * cos((i + 1) * 1.1)); var w := Vector3(0.05, 0, 0)
		for v in [a - w, b - w, b + w, a - w, b + w, a + w, a + w, b + w, b - w, a + w, b - w, a - w]: t.add_vertex(v)
		if i % 2: for v in [a, a + Vector3(-0.3, 0.16, 0), a + Vector3(-0.3, -0.16, 0), a, a + Vector3(-0.3, -0.16, 0), a + Vector3(-0.3, 0.16, 0), a, a + Vector3(0.3, -0.16, 0), a + Vector3(0.3, 0.16, 0), a, a + Vector3(0.3, 0.16, 0), a + Vector3(0.3, -0.16, 0)]: t.add_vertex(v)
	t.generate_normals(); t.index(); parts["kite_tail"] = t.commit()
	for n in ["kite", "kite_two", "kite_tail"]: look[n] = _c(CREAM, LILAC)
func _fly(at: Vector3, from: Vector3, s: float, i: int, string := true) -> void:
	var one: String = [RED, "f2b84c", "4f9fb8", RED, "c8486a", SLATE][i % 6]; var turned := Basis.from_euler(Vector3(-0.5 + 0.2 * sin(i * 1.3), 0.6 * sin(i * 2.1), 0.35 * sin(i * 1.9))) * Basis.from_scale(Vector3.ONE * s)
	_all("kite", Transform3D(turned, at), {"": _c(one, LILAC), "_two": _c(CREAM, LILAC), "_tail": _c(one, LILAC)})
	if not string: return
	var y := at - from; var x := Vector3.UP.cross(y).normalized(); _hold("string", _c("fff4e4", LILAC), Transform3D(Basis(x * 0.03, y, x.cross(y.normalized()) * 0.03), (at + from) / 2.0))

## The air is full of the rest: kites whose strings are tied down, umbrellas and boats that never came down.
func _sky_full() -> void:
	for i in range(2, 40):
		var a := i * 2.399; var z := 104.0 - i * 5.6; var s := 1.0 if i % 2 else -1.0; var foot := by(maxf(z, -58.0), s * (5.5 + 3.0 * (i % 4))) + Vector3(0, -0.3, minf(z + 58.0, 0.0))
		if z < -58.0: foot = NEST + Vector3((WIDE + 1.0) * sin(a), 4.0, (WIDE + 1.0) * cos(a))
		_fly(foot + Vector3(s * (3.0 + 2.5 * (i % 3)), 10.0 + 4.0 * (i % 5), -2.0 + 3.0 * sin(i)), foot, 1.3 + 0.5 * (i % 3), i)
	for i in 46:
		var a := i * 2.399; var r := 60.0 + 95.0 * fmod(i * 0.618, 1.0); var p := Vector3(r * sin(a), -4.0 + 44.0 * fmod(i * 0.382, 1.0), -10.0 + 1.25 * r * cos(a)); if p.distance_to(Vector3(0, 0, 98)) < 48.0: continue
		if i % 6 == 1: _toss("hk:sampan", p, Vector3(0.2 * sin(i), i, 0.2), {}, 1.6)
		elif i % 11 == 5: _toss("hk:junk", p, Vector3(0.1, i, 0.12), {}, 1.3)
		elif i % 3: _umbrella(p, Vector3(0.5 * sin(i * 1.4), 0, 0.5 * cos(i * 1.8)), 1.3 + 0.5 * (i % 3), i)
		else: _fly(p, p, 2.2, i, false)
	for i in 26: var a := i * 2.399; var r := 150.0 + 260.0 * fmod(i * 0.618, 1.0); var p := Vector3(r * sin(a), -18.0 + 30.0 * fmod(i * 0.382, 1.0), r * cos(a) - 30.0); if p.distance_to(Vector3(0, 0, 98)) > 90.0: _toss("con_cloud_" + "abc"[i % 3], p, Vector3(0, i, 0), {}, 2.2 + 2.0 * (i % 3))
