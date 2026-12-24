extends "res://showcase/waykit.gd"
## The way from Berlin to Severity, a design: one chain holds the two cities together over the clouds. Its links are as long as a street, and hooded giants of stone carry it on their shoulders.
## You walk on it link by link; under it hang cages with houses in them. The nearer Severity, the lower the storm.
## You walk along -Z, from START to END. `line(z)` is the middle of the way.

const START := 230.0
const END := -230.0
const STEP := 20.6                                                   # from link to link
const HOLD := [150.0, 0.0, -150.0]                                   # where giants carry it

func line(z: float) -> Vector3:
	var y := 0.0
	if absf(z) < 150.0: y = -15.0 * sin(absf(z) / 150.0 * PI)                                                                     # it hangs between them
	return Vector3(10.0 * sin(z * 0.0209) * smoothstep(225.0, 150.0, absf(z)), y, z)
func hour_at(z: float) -> float: return clampf((160.0 - z) / 320.0, 0.0, 1.0)
func set_hour(h: float) -> void: super.set_hour(h); _tint_clouds(h)

func _ready() -> void:
	_heaven("links_sky.gdshader", [[0.0, Vector3(-36, -38, 0), "ffd4a4", 1.0, "8c7488", 160, 800], [1.0, Vector3(-44, -34, 0), "e8e4e8", 0.95, "5c5860", 130, 700]])
	_cloud_sea(-92.0, ["6c5884", "a07c94", "f0b898", "b08c98"], ["3c3a44", "58545e", "8c8690", "625e68"])
	_load(["wayside", "railtown"]); look["beam"] = _c("5c4a50", WOOD); parts["cube"] = BoxMesh.new()
	look["link"] = _c("8c7c80", Color(0.56, 0.46, 0.62), {"gloss": 0.7})
	_borrow("ber", "berlin_town", ["berlin", "castle", "salvador", "railtown", "props", "things"]); _borrow("sev", "severity_town", ["severity", "berlin", "props", "things", "railtown"])
	_chain()
	_giants()
	_ends()
	for z: float in [100.0, -60.0, -180.0]: _specks(line(z) + Vector3(0, 10, 0), 500, 0.14, 0.6)
	_done()
	set_hour(0.0)

func _along(z: float) -> Basis: var a := ahead(z); var s := a.cross(Vector3.UP).normalized(); return Basis(s, s.cross(a), -a)
func _chain() -> void:
	var z := START + 6.0; var i := 0
	while z > END - 14.0:
		var b := _along(z); _all("link", Transform3D(b * Basis(Vector3.BACK, PI / 4 * (1 - 2 * (i % 2))), line(z) - b.y * 5.3)); i += 1; z -= STEP
	z = START
	var iron := _c("5c5460", Color(0.56, 0.46, 0.62)); var plate := _c("7c7078", Color(0.56, 0.46, 0.62)); var rust := _c("9c6450", Color(0.56, 0.42, 0.58)); i = 0
	while z > END:                                               # iron plates someone has bolted onto it, a rail at one side
		var b := _along(z); _cube(b * Basis(Vector3.UP, 0.03 * sin(i * 2.7)), by(z, 0.2 * sin(i * 1.9), -0.22), Vector3(5.6 + 0.7 * sin(i * 1.3), 0.4, 2.7), [plate, iron, plate, rust, plate][i % 5])
		if i % 2 == 0: for s: float in [-1.0, 1.0]: _cube(b, by(z, s * 2.9, 0.6), Vector3(0.16, 1.5, 0.16), iron)
		for s: float in [-1.0, 1.0]: _cube(b, by(z, s * 2.9, 1.25), Vector3(0.10, 0.12, 3.1), rust if i % 7 == 3 else iron)
		if i % 8 == 4: for s: float in [-1.0, 1.0]: _by("ber:gaslamp" if z > 10.0 else "sev:brazier", z, s * 2.95, 0.0, 1.0 if z > 10.0 else 0.7)
		if i % 16 == 4: _light(by(z, 0, 4), 18.0, 0.8, "ffb878" if z > 10.0 else "ff7a40")
		z -= 3.1; i += 1
	for k in 14:                                                 # cages under it
		var u := 196.0 - k * 29.0; var s := 1.0 if k % 2 else -1.0; var deep := 26.0 + 9.0 * (k % 3); var at := by(u, s * (7.0 + 5.0 * (k % 3)), -deep); var big := 1.2 + 0.3 * (k % 2)
		put("sev:cage", at, k, big); put("ber:" + ["row_a", "nook_a", "row_c", "row_d"][k % 4], at + Vector3(0, 0.4, 0), k, 0.44 * big) if u > 20.0 else put("sev:nest_" + "abcd"[k % 4], at + Vector3(0, 0.3, 0), k, 0.52 * big)
		_chained("ber:bigchain", at + Vector3(0, 12.0 * big, 0), by(u, s * 5.0, -9.0), 0.0, 0.5, 5.8); _light(at + Vector3(0, 6, 0), 14.0, 0.8, "ffb060")

func _giants() -> void:
	for i in HOLD.size():                                        # a pair at each place where it is held, and it runs between them
		var z: float = HOLD[i]
		for s: float in [-1.0, 1.0]: _all("sev:guard_" + "abc"[(i * 2 + (1 if s > 0.0 else 0)) % 3], Transform3D(Basis(Vector3.UP, -s * PI / 2 + (0.0 if i else 0.0)).scaled(Vector3.ONE * 1.15), by(z, s * 46.0, -96.0 - line(z).y)))
		for s: float in [-1.0, 1.0]: for d: float in [-13.0, 13.0]: _chained("ber:bigchain", by(z + d, s * 5.0, -7.0), by(z + d * 0.5, s * 34.0, 22.0), 3.0, 1.2, 5.8)
	for i in 14: var s := 1.0 if i % 2 else -1.0; var z := 200.0 - i * 36.0; var x := s * (120.0 + 46.0 * (i % 4)); _all("sev:farone_" + "abc"[i % 3], Transform3D(Basis(Vector3.UP, -s * 1.2 + 0.4 * sin(i)).scaled(Vector3.ONE * (1.1 + 0.25 * (i % 3))), Vector3(x, -110, z)))
	for w in [[-150, 10, 160, -130, 18, -170], [150, 24, 190, 140, 6, -120], [-210, 40, 60, 190, 52, -90]]: _far(Vector3(w[0], w[1], w[2]), Vector3(w[3], w[4], w[5]))
func _far(a: Vector3, b: Vector3) -> void:                         # other chains, which go elsewhere
	var n := roundi(a.distance_to(b) / STEP); var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, 80.0 * t * (1.0 - t), 0)
	for i in n: var p: Vector3 = at.call(float(i) / n); var q: Vector3 = at.call((i + 1.0) / n); var d := (q - p).normalized(); var s := d.cross(Vector3.UP).normalized(); _all("link", Transform3D(Basis(s, s.cross(d), -d) * Basis(Vector3.BACK, PI / 2 * (i % 2)), (p + q) / 2.0))

func _ends() -> void:
	var slab := _c("6c6478", Color(0.56, 0.48, 0.70)); _box(Vector3(-130, -70, START), Vector3(130, -0.45, START + 170), slab)
	for i in 40: var s := 1.0 if i % 2 else -1.0; var r := i / 2 % 5; put("ber:" + ["row_a", "row_b", "nook_a", "row_c", "row_d", "nook_b"][i * 5 % 6], Vector3(s * (14.0 + r * 13.0), -0.5, START + 14.0 + (i / 10) * 24.0), PI if i / 10 == 0 else -s * PI / 2, 1.0 + 0.1 * (i % 3))
	for i in 34: var x := -124.0 + i * 7.6; _toss("ber:row_" + "abcd"[i % 4], Vector3(x, -34.0 - 20.0 * (i % 2), START + 1.0), Vector3(0.2 * sin(i), PI, 0.4 * sin(i * 2.0)), {}, 0.8)      # the edge is broken: cellars and pipes look out
	put("ber:colgate", Vector3(0, -0.4, START + 3.0), PI, 0.62); put("ber:judge", Vector3(0, -10, 420), PI, 1.0)
	var rock := _c("4c4850", Color(0.62, 0.58, 0.66)); _box(Vector3(-130, -70, END - 150), Vector3(130, -0.45, END - 6.0), rock)
	for q in [[-62, -262, 0, 1.2], [62, -262, 1, 1.2], [-40, -330, 2, 1.6], [46, -336, 0, 1.6], [-120, -300, 1, 1.4], [122, -300, 2, 1.4]]: _all(("sev:keeper_" if q[2] < 2 else "sev:guard_") + "abc"[q[2]], Transform3D(Basis(Vector3.UP, 0.25 * signf(-q[0])).scaled(Vector3.ONE * q[3]), Vector3(q[0], -1, q[1])))
	for i in 18: var s := 1.0 if i % 2 else -1.0; put("sev:nest_" + "abcd"[i % 4], Vector3(s * (12.0 + 13.0 * (i / 2 % 3)), -0.5, END - 14.0 - (i / 6) * 17.0), -s * 1.2, 1.0)
	for i in 7: for s: float in [-1.0, 1.0]: put("sev:spike", Vector3(s * (6.0 + i * 5.0), -0.5, END - 5.0), PI, 1.4)
	for s: float in [-1.0, 1.0]: put("sev:brazier", Vector3(s * 5.4, -0.4, END - 8.0), 0.0, 1.4); put("sev:warflag", Vector3(s * 8.4, 27.0, END - 9.0), 0.0, 1.0)
