extends Node3D
## The soldiers' city, a design for the end of the game: spotless and frozen in time. Swept streets, every window lit, trams that go round and round, and
## every clock at ten past six. Nobody lives here: the people at the tables, on the balconies and at the tram stop are shop dummies, and the soldiers play their part.
## Coordinates are the city's own. The gate stands at z = 44 and looks out along +Z, over the white line (z = 50) where the sweeping ends; the avenue runs to the
## square and the clock hall at z = -84. Not used by the game yet. It needs its own light: see air() and SUN.

const Looks := preload("res://showcase/looks.gd")
const Person := preload("res://showcase/person.gd")
const Village := preload("res://action/village.gd")
const Gate := preload("res://showcase/gate.gd")
const DIR := "res://showcase/"
const G := 4.4                # the ground floor, and the others
const H := 3.4
const PAVE := 0.14
const FOUNT := Vector3(0, 0, -54)
const SUN := Vector3(-33, 27, 0)
const TRAM := 0.92
## Pavements: low corner x, z, high corner x, z.
const PAVED := [[7, 10, 14, 42], [-14, 10, -7, 42], [7, -30, 14, -2], [-14, -30, -7, -2], [14, 10, 44, 12.4], [-44, 10, -14, 12.4], [14, -4.4, 44, -2], [-44, -4.4, -14, -2], [12, -34, 34, -30], [-34, -34, -12, -30], [30, -78, 34, -34], [-34, -78, -30, -34]]
## The colours of a house: wall, woodwork, awning, mouldings of the shop, roof.
const PAINT := {"a": ["f7e3c4", "2f7f78", "e8604a", "f6e8d0", "5f6f9c"], "b": ["e9a48c", "2f4f78", "f2b83c", "fff0dc", "6a5a80"], "c": ["c9d9df", "b8403c", "c8443c", "fff6e6", "4f7f86"], "d": ["f6cf86", "3a5a48", "4f8f6c", "fff4dc", "7a5a6c"], "e": ["fff4e4", "8a3f64", "d85a7c", "fffaf0", "56689a"], "f": ["b9cfa8", "7a4a30", "e89a3c", "fbf3dc", "5a6a8c"]}
const SHOPS := {"BAKERY": "cakes", "RADIO": "sets", "HATS": "hats", "FLOWERS": "buckets", "CLOCKS": "timers", "TAILOR": "", "TEA ROOM": "cakes", "MUSIC": "sets", "GIFTS": "timers", "GOWNS": ""}

const QUIET := ["pane", "glow", "drape", "frame", "room", "board", "brass", "bloom", "hand", "face", "band", "rod"]      # too small or too deep inside to be worth a shadow

const SMALL := ["cakes", "sets", "hats", "buckets", "timers", "ctable", "cseat"]

var parts := {}
var look := {}
var lots := {}
var clock := 0.0
var alive: Array = []
var trams: Array = []
var track := Curve3D.new()
var signs := {}
var gate: Gate              # its clocks and doors

func _ready() -> void:
	parts = Village.load_parts()
	for file in ["props", "seatown", "city"]:
		var scene: Node = load(DIR + file + ".glb").instantiate()
		for m: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false): parts[String(m.name)] = m.mesh
		scene.free()
	_looks()
	_ground()
	_track()
	_avenue()
	_square()
	_street()
	_gate()
	_people()
	_blocks()
	_wild()
	_flush()
	_soldiers()

func _process(dt: float) -> void: animate(dt)
func animate(dt: float) -> void:
	clock += dt
	for a in alive: a.animate(dt)
	var long := track.get_baked_length()
	for i in trams.size():
		var s := fposmod(clock * 3.2 + i * long / trams.size(), long)
		var p := track.sample_baked(s, true)
		var way := track.sample_baked(fposmod(s + 2.4, long), true) - track.sample_baked(fposmod(s - 2.4, long), true)
		trams[i].transform = Transform3D(Basis(Vector3.UP, atan2(-way.z, way.x)).scaled(Vector3.ONE * TRAM), p + Vector3(0, 0.03, 0))

## The evening that never ends.
static func air() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = Looks.shader("city_sky.gdshader")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.glow_enabled = true
	e.glow_intensity = 0.45
	e.glow_bloom = 0.05
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("f6bfa6")
	e.fog_depth_begin = 45.0
	e.fog_depth_end = 260.0
	e.fog_density = 0.72
	e.fog_sky_affect = 0.0
	return e

# ---- putting things down ----
func lay(what: String, t: Transform3D, skin := "") -> void:
	if not lots.has(what): lots[what] = {}
	if not lots[what].has(skin): lots[what][skin] = []
	lots[what][skin].append(t)
func at(p: Vector3, turn := 0.0, size := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), p)
func all_of(what: String, t: Transform3D, skin := "") -> void:
	for n: String in parts: if n == what or n.begins_with(what + "_"): lay(n, t, skin)
func put(what: String, x: float, z: float, turn := 0.0, skin := "", y := PAVE, size := 1.0) -> void: all_of(what, at(Vector3(x, y, z), turn, size), skin)
func _flush() -> void:                              # one group for every 20 m of the city, so that what is far off or out of sight costs little
	for n in lots:
		var near: bool = QUIET.has(n.get_slice("_", 1)) or SMALL.has(n.get_slice("_", 0))
		for skin in lots[n]:
			var cells := {}
			for t: Transform3D in lots[n][skin]:
				var c := Vector2i(floori(t.origin.x / 20.0), floori(t.origin.z / 20.0))
				if not cells.has(c): cells[c] = []
				cells[c].append(t)
			for c in cells:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = parts[n]
				mm.instance_count = cells[c].size()
				var middle := Vector3((c.x + 0.5) * 20.0, 0, (c.y + 0.5) * 20.0)
				for i in cells[c].size(): mm.set_instance_transform(i, Transform3D(cells[c][i].basis, cells[c][i].origin - middle))
				var g := MultiMeshInstance3D.new()
				g.multimesh = mm
				g.position = middle
				g.lod_bias = 2.0
				g.material_override = look.get(n + "|" + skin, look.get(n)) if skin else look.get(n)
				if near: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if SMALL.has(n.get_slice("_", 0)): g.visibility_range_end = 60.0
				add_child(g)
func block(low: Vector3, high: Vector3, t: Transform3D, m: Material) -> void:
	var b := MeshInstance3D.new()
	b.mesh = BoxMesh.new()
	b.mesh.size = high - low
	b.transform = t * Transform3D(Basis(), (low + high) / 2.0)
	b.material_override = m
	add_child(b)
func words(text: String, t: Transform3D, size: float, m: Material) -> void:
	var b := MeshInstance3D.new()
	if not signs.has(text):
		signs[text] = TextMesh.new()
		signs[text].text = text; signs[text].font_size = 64; signs[text].pixel_size = 1.0 / 64.0; signs[text].depth = 0.08
	b.mesh = signs[text]
	b.transform = t * Transform3D(Basis.from_scale(Vector3(size, size, 1)), Vector3.ZERO)
	b.material_override = m
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(b)

# ---- houses ----
## A house whose front runs from p to the right as you face it from the street (turn 0 looks along +Z). ground: a shop's name, "door" or "wall" for each bay. up: a piece for each bay, floor by floor.
func house(p: Vector3, turn: float, floors: int, skin: String, ground: Array, up: Array, roof := "mans", deep := 8.0) -> void:
	var home_ := Transform3D(Basis(Vector3.UP, turn), p)
	var n := ground.size()
	var top := G + H * floors
	for i in n:
		var bay := home_ * Transform3D(Basis(), Vector3(4 * i + 2, 0, 0))
		var g: String = ground[i]
		if g == "door": all_of("entry", bay, skin)
		elif g == "wall": all_of("plain", bay * Transform3D(Basis.from_scale(Vector3(1, G / H, 1)), Vector3.ZERO), skin)
		else:
			all_of("shop", bay, skin); all_of("awn", bay, skin)
			words(g, bay * Transform3D(Basis(), Vector3(0, 3.77, 0.32)), 0.36, look["gold_ink"])
			if SHOPS[g]: all_of(SHOPS[g], bay * Transform3D(Basis(), Vector3(0, 0.80, -0.75)))
			else:
				all_of("dummylady" if g == "GOWNS" else "dummyman", bay * Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.85, 0.80, -0.65)), "1")
				all_of("dummylady", bay * Transform3D(Basis(Vector3.UP, -0.3), Vector3(0.85, 0.80, -0.65)), "2")
		for f in floors:
			var kind: String = up[f % up.size()][i % up[f % up.size()].size()]
			var t := bay * Transform3D(Basis(), Vector3(0, G + H * f, 0))
			all_of(kind, t, skin)
			if kind == "balcony" and (i * 5 + f * 3 + int(p.z)) % 4 == 0: all_of(["dummywave", "dummylady"][(i + f) % 2], t * Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.35, 0.11, 0.85)), str((i + f) % 3))
		all_of("cornice", bay * Transform3D(Basis(), Vector3(0, top, 0)), skin)
		if roof == "mans": all_of("mans", bay * Transform3D(Basis(), Vector3(0, top + 0.6, -0.15)), skin)
	var wide := 4.0 * n
	block(Vector3(0.02, 0, -deep), Vector3(wide - 0.02, G - 0.05, -1.62), home_, look["wall|" + skin])
	block(Vector3(0.02, G - 0.05, -deep), Vector3(wide - 0.02, top + 0.7, -0.47), home_, look["wall|" + skin])
	for s in [0.0, wide - 0.25]: block(Vector3(s, 0, -deep), Vector3(s + 0.25, top + 0.7, -0.05), home_, look["wall|" + skin])
	if roof == "mans":
		block(Vector3(0.05, top + 0.6, -deep), Vector3(wide - 0.05, top + 3.6, -1.35), home_, look["roof|" + skin])
		for s in [0.9, wide - 0.9]: all_of("stack", home_ * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(s, top + 3.2, -3.4)), skin)

const FRONTS := [[["twin", "bow", "twin"], ["twin", "bow", "twin"], ["balcony"]], [["balcony", "twin"], ["twin", "balcony"]], [["twin"], ["balcony", "twin", "balcony"], ["twin"]], [["bow", "twin"], ["bow", "twin"], ["twin"]]]
func round_corner(p: Vector3, floors: int, skin: String) -> void:
	all_of("cornerg", at(p), skin)
	for f in floors: all_of("corner", at(p + Vector3(0, G + H * f, 0), 0.0), skin)
	all_of("cornercap", at(p + Vector3(0, G + H * floors, 0)), skin)
	all_of("dome", at(p + Vector3(0, G + H * floors, 0)), skin)

func _avenue() -> void:
	# seen from the gate, right side (x = 12) and left side (x = -12); each row runs 28 m
	const E := PI / 2
	house(Vector3(-12, 0, 38), E, 3, "a", ["BAKERY", "door", "TEA ROOM"], FRONTS[0])
	house(Vector3(-12, 0, 26), E, 4, "b", ["HATS", "door"], FRONTS[1])
	house(Vector3(-12, 0, 18), E, 3, "d", ["RADIO"], FRONTS[3])
	house(Vector3(12, 0, 18), -E, 4, "c", ["CLOCKS", "door", "GOWNS"], FRONTS[2])
	house(Vector3(12, 0, 14), -E, 3, "e", ["FLOWERS"], FRONTS[3])
	house(Vector3(12, 0, 30), -E, 3, "f", ["TAILOR", "MUSIC"], FRONTS[1])
	house(Vector3(-12, 0, -4), E, 4, "e", ["GOWNS", "door", "CLOCKS"], FRONTS[2])
	house(Vector3(-12, 0, -16), E, 3, "c", ["FLOWERS", "door"], FRONTS[1])
	house(Vector3(-12, 0, -24), E, 4, "a", ["GIFTS"], FRONTS[3])
	house(Vector3(12, 0, -16), -E, 3, "d", ["TEA ROOM", "door", "BAKERY"], FRONTS[0])
	house(Vector3(12, 0, -24), -E, 4, "b", ["RADIO", "HATS"], FRONTS[1])
	house(Vector3(12, 0, -28), -E, 3, "f", ["GIFTS"], FRONTS[3])
	for s in [-1.0, 1.0]:
		round_corner(Vector3(12.7 * s, 0, 12.4), 3 if s < 0 else 3, "d" if s < 0 else "e")
		round_corner(Vector3(12.7 * s, 0, -4.0 + 1.6), 4 if s < 0 else 3, "e" if s < 0 else "d")
		round_corner(Vector3(12.7 * s, 0, -29.2), 4 if s < 0 else 3, "a" if s < 0 else "f")
	# the street across
	for s in [-1.0, 1.0]:
		var skins := ["b", "f", "c"] if s < 0 else ["a", "c", "b"]
		for k in 2:
			var x := (14.0 + 12 * k) if s > 0 else (-26.0 - 12 * k)
			house(Vector3(x, 0, -4.4), 0.0, 3 + k, skins[k], [["TAILOR", "door", "MUSIC"], ["wall", "door", "wall"]][k], FRONTS[(k + 1) % 4])
			house(Vector3(x + 12, 0, 12.4), PI, 4 - k, skins[k + 1], [["GIFTS", "door", "HATS"], ["wall", "door", "wall"]][k], FRONTS[k + 2])

func _square() -> void:
	for s in [-1.0, 1.0]:
		house(Vector3(34.0 if s > 0 else -14.0, 0, -30), PI, 3, "c" if s > 0 else "d", ["MUSIC", "door", "TEA ROOM", "GOWNS", "door"], FRONTS[0])
		var turn := -PI / 2 if s > 0 else PI / 2
		var row := [["b", 4, ["HATS", "door", "BAKERY"]], ["e", 3, ["CLOCKS", "door", "RADIO", "FLOWERS"]], ["f" if s > 0 else "a", 4, ["TAILOR", "door", "GIFTS", "door"]]]
		var z := -34.0
		for k in 3:
			var n: int = row[k][2].size()
			house(Vector3(34 * s, 0, z - 4 * n if s > 0 else z), turn, row[k][1], row[k][0], row[k][2], FRONTS[(k + 2) % 4])
			z -= 4 * n
	all_of("temple", at(Vector3(0, 0, -86)))
	all_of("spire", at(Vector3(0, 0, -94)))
	all_of("fount", at(FOUNT))
	for i in 12:
		var a := TAU * (i + 0.5) / 12
		put("planter", FOUNT.x + 8.0 * sin(a), FOUNT.z + 8.0 * cos(a), 0.0, str(i % 3), 0.0)
	for i in 8:
		var a := TAU * (i + 0.5) / 8
		put("lampost", FOUNT.x + 20.0 * sin(a), FOUNT.z + 20.0 * cos(a), a + PI / 2, "", 0.0)
	for s in [-1.0, 1.0]:
		for i in 5: put("clip", 26.5 * s, -38.0 - 8 * i, 0.0, "", 0.0, 1.25)
		for i in 3: put("clip", (15.0 + 3.6 * i) * s, -79.6, 0.0, "", 0.0, 1.35)
		put("pclock", 23.0 * s, -36.0, -0.6 * s, "", 0.0, 1.2)

func _street() -> void:
	for s in [-1.0, 1.0]:
		for z in [36.0, 27.0, 18.0, -9.0, -18.0, -27.0]: put("lampost", 7.7 * s, z, PI / 2)
		for z in [31.5, 22.5, -13.5, -22.5]: put("clip", 7.9 * s, z)
		for z in [24.0, 15.0, -8.0, -25.0]: put("mast", 7.4 * s, z + 1.3, -PI / 2 * s, "", PAVE, 1.0)
		for z in [11.6, -3.4]: put("bobby", 7.5 * s, z)
	put("kiosk", -8.6, 28.0)
	put("booth", 8.8, 30.0, PI / 2 + PI)
	put("booth", 8.8, 31.4, PI / 2 + PI)
	put("letterbox", 8.4, 16.4, -PI / 2)
	put("letterbox", -8.4, -10.6, PI / 2)
	put("halt", 8.4, -18.0, -PI / 2)
	put("halt", -8.4, 21.0 + 0.6, PI / 2)
	put("bike", 11.0, 23.6, 0.25); put("bike", 11.0, 22.9, 0.25)
	put("bike", -11.1, -13.6, -0.2)
	put("pclock", 8.3, 12.6, PI / 4, "", PAVE)
	for i in 6: put("planter", 3.0 * sin(TAU * i / 6), 34.0 + 3.0 * cos(TAU * i / 6), 0.0, str(i % 3), 0.0)
	put("pclock", 0, 34.0, 0.0, "", 0.0, 1.35)
	for c in [[-5.7, 17.0, 0.0, "0"], [5.7, -12.0, PI, "1"], [22.0, 1.0, -PI / 2, "2"], [-24.0, 7.0, PI / 2, "0"]]: put("car", c[0], c[1], c[2], c[3], 0.0)

func _gate() -> void:
	all_of("gateway", at(Vector3(0, 0, 44.4)))
	for n in ["gateway_hand", "gateway_face"]: lots.erase(n)      # the gate has clocks of its own, whose hands can go
	gate = Gate.new()
	gate.position = Vector3(0, 0, 44.4)
	gate.opened = 1.0
	add_child(gate)
	words("WELCOME HOME", at(Vector3(0, 13.05, 46.0)), 1.9, look["gold_ink"])
	words("COME AGAIN SOON", at(Vector3(0, 13.05, 42.8), PI), 1.6, look["gold_ink"])
	for s in [-1.0, 1.0]:          # the outer wall: houses with their windows painted shut
		for k in 6:
			for f in 3: all_of("plain", at(Vector3((14.7 + 4 * k) * s, f * H, 45.0)), "a")
			all_of("cornice", at(Vector3((14.7 + 4 * k) * s, 3 * H, 45.0)), "a")
		block(Vector3(12.7 if s > 0 else -36.7, 0, 41.8), Vector3(36.7 if s > 0 else -12.7, 3 * H + 0.6, 44.85), Transform3D(), look["wall|a"])

# ---- the people: dummies ----
func _people() -> void:
	for z in [36.0, 34.0, 28.2]:                          # tables of the tea room on the left, and across the cross street
		_table(-10.0, z - 2.0, z * 1.7)
	for z in [-5.2, -8.0, -13.6]: _table(9.9, z, z)
	put("dummylady", 8.0, -16.9, -PI / 2 - 0.4, "0"); put("dummyman", 8.3, -19.4, -PI / 2 + 0.3, "1"); put("dummysit", 8.72, -17.6, -PI / 2, "2", PAVE + 0.0)
	put("dummyman", -8.2, 23.0, PI / 2, "0"); put("dummylady", -8.1, 20.6, PI / 2 + 0.5, "2")
	put("dummyman", -5.0, 12.4, PI / 2, "2", 0.0); put("pup", -4.72, 13.3, PI / 2, "", 0.0)
	put("dummylady", 0.0, 12.3, -PI / 2 + 0.2, "1", 0.0)      # between the two tracks
	put("dummylady", 10.6, 28.4, PI / 2 + 0.3, "0"); put("dummyman", 10.4, 27.4, PI / 2 - 0.2, "2")
	put("dummywave", -9.6, 13.4, 0.9, "1")
	for g in [[-4.7, -46.5, 2.5, "man", "1"], [-3.8, -46.1, 2.8, "lady", "0"], [4.4, -46.4, -2.6, "wave", "2"], [-20.0, -44.0, 1.2, "lady", "2"], [-19.0, -43.6, 1.5, "man", "0"], [16.0, -62.0, -0.8, "lady", "1"], [14.0, -40.0, 0.4, "man", "2"], [24.0, -52.0, -1.4, "lady", "0"], [-24.4, -60.0, 1.5, "man", "1"], [9.0, -68.0, 0.2, "lady", "2"]]: put("dummy" + g[3], g[0], g[1], g[2], g[4], 0.0)
	put("pup", 13.72, -39.4, 0.4, "", 0.0)
func _table(x: float, z: float, turn: float) -> void:
	put("ctable", x, z, turn)
	put("shade", x, z, turn, str(int(absf(z)) % 2))
	for k in 2:
		var t := turn + PI * k
		put("cseat", x + 0.74 * sin(t), z + 0.74 * cos(t), t + PI)
		if int(absf(z * 2.0)) % 3 != 1 or k == 0:
			if (int(absf(z)) + k) % 2 == 0: put("dummysit", x + 0.72 * sin(t), z + 0.72 * cos(t), t + PI, str((int(absf(z)) + k) % 3), PAVE - 0.05)

func _soldiers() -> void:
	for s in [["guard", 0.0, 6.6, 0.4, 0.0, "Idle"], ["conductor", 7.7, -15.0, -PI / 2 - 0.3, PAVE, "Idle_Talking"], ["postman", 7.9, 17.6, PI * 0.9, PAVE, "Idle"], ["guard", -4.6, 47.6, 0.0, 0.0, "Idle"], ["guard", 4.6, 47.6, 0.0, 0.0, "Idle"], ["conductor", -7.6, -28.4, -0.8, PAVE, "Idle"], ["guard", 6.0, -78.8, 0.0, 0.0, "Idle"], ["guard", -6.0, -78.8, 0.0, 0.0, "Idle"], ["postman", -8.8, -8.8, 2.4, PAVE, "Walk"]]:
		var p := Person.new()
		p.who = s[0]
		p.position = Vector3(s[1], s[4], s[2])
		p.rotation.y = s[3]
		add_child(p)
		p.play(s[5])
		p.animate(0.3 * alive.size())
		alive.append(p)

# ---- the tram's round ----
func _track() -> void:
	var pts: Array[Vector3] = []
	for i in 40: pts.append(Vector3(2.4, 0, 28.0 - 70.0 * i / 39.0))
	for i in 41:
		var a := lerpf(0.22, TAU - 0.22, i / 40.0)
		pts.append(FOUNT + Vector3(sin(a), 0, cos(a)) * 11.2)
	for i in 40: pts.append(Vector3(-2.4, 0, -42.0 + 70.0 * i / 39.0))
	for i in 21:
		var a := lerpf(-PI + 0.44, PI - 0.44, i / 20.0)
		pts.append(Vector3(0, 0, 34) + Vector3(sin(a), 0, cos(a)) * 5.4)
	for k in 14:                                      # rounds off the places where a line meets a circle
		var soft: Array[Vector3] = []
		for i in pts.size(): soft.append((pts[i - 1] + pts[i] * 2.0 + pts[(i + 1) % pts.size()]) / 4.0)
		pts = soft
	track.bake_interval = 0.4
	for p in pts: track.add_point(p)
	track.add_point(pts[0])
	for side in [-0.66, 0.66]:
		var rail := ImmediateMesh.new()
		rail.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var long := track.get_baked_length()
		var n := int(long / 0.5)
		for i in n + 1:
			var s := fposmod(i * long / n, long)
			var way := (track.sample_baked(fposmod(s + 0.4, long)) - track.sample_baked(fposmod(s - 0.4, long))).normalized()
			var across := Vector3(-way.z, 0, way.x)
			for e in [-0.055, 0.055]:
				rail.surface_set_normal(Vector3.UP)
				rail.surface_add_vertex(track.sample_baked(s) + across * (side + e) + Vector3(0, 0.022, 0))
		rail.surface_end()
		var m := MeshInstance3D.new()
		m.mesh = rail
		m.material_override = look["steel"]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	for i in 3:
		var t := Node3D.new()
		for n: String in parts:
			if n == "tram" or n.begins_with("tram_"):
				var m := MeshInstance3D.new()
				m.mesh = parts[n]
				m.material_override = look.get(n)
				t.add_child(m)
		add_child(t)
		trams.append(t)

# ---- far off, and outside ----
func _blocks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var tints := ["e8c0a8", "d9c4cc", "f0d4ac", "b8bcd4", "d4a49c", "c4ccc8"]
	var spots := []
	for s in [-1.0, 1.0]:
		for z in [30.0, -16.0]: spots.append([30.0 * s, z, 34.0, 12.0]); spots.append([44.0 * s, z - 6, 52.0, 12.0])
		for i in 9: spots.append([(56.0 + 16 * (i % 2)) * s, 40.0 - 18 * i, 46.0 + 12.0 * ((i * 5) % 4), 15.0])
		for i in 3: spots.append([(38.0 + 20 * i) * s, -122.0 - 6 * i, 66.0 - 6 * i, 17.0])
		spots.append([14.0 * s, -124.0, 62.0, 15.0]); spots.append([84.0 * s, 4.0, 90.0, 20.0]); spots.append([84.0 * s, -70.0, 74.0, 20.0])
	for s in spots:
		var tall: float = s[2] * rng.randf_range(0.85, 1.15)
		var wide: float = s[3]
		var m := Looks.shader("city_block.gdshader", {"tint": Color(tints[rng.randi() % tints.size()]), "seed": rng.randf() * 90.0, "bay": 1.5 if wide < 14 else 2.0})
		var y := 0.0
		for k in 3:                                     # each block steps back twice
			var high: float = tall * [0.62, 0.25, 0.13][k]
			var w: float = wide * [1.0, 0.74, 0.46][k]
			block(Vector3(-w / 2, y, -w / 2), Vector3(w / 2, y + high, w / 2), at(Vector3(s[0], 0, s[1])), m)
			y += high
		block(Vector3(-0.12, y, -0.12), Vector3(0.12, y + tall * 0.12, 0.12), at(Vector3(s[0], 0, s[1])), look["steel"])

func _ground() -> void:
	var m := Looks.shader("city_ground.gdshader")
	look["ground"] = m
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(260, 260)
	floor_.position = Vector3(0, 0, -20)
	floor_.material_override = m
	floor_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_)
	for r in PAVED:
		block(Vector3(r[0], -0.1, r[1]), Vector3(r[2], PAVE, r[3]), Transform3D(), m)
		var kerb: Material = look["kerb"]
		if r[2] - r[0] < r[3] - r[1]:
			var x: float = r[0] if r[0] > 0 else r[2]
			block(Vector3(x - 0.16, -0.1, r[1] - 0.02), Vector3(x + 0.16, PAVE + 0.012, r[3] + 0.02), Transform3D(), kerb)
		else:
			var z: float = {10.0: 10.0, -4.4: -2.0, -34.0: -34.0}[float(r[1])]
			block(Vector3(r[0] - 0.02, -0.1, z - 0.16), Vector3(r[2] + 0.02, PAVE + 0.012, z + 0.16), Transform3D(), kerb)
func _enter_tree() -> void:
	set_notify_transform(true)
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and look.has("ground"): look["ground"].set_shader_parameter("home", Vector2(global_position.x, global_position.z))

static func _blade(tall: float, wide: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.055
		var side := Vector3(-sin(a * 1.7), 0, cos(a * 1.7)) * wide
		var tip := o * 2.6 + Vector3(0, tall * (0.6 + 0.1 * k), 0)
		var mid := o * 1.5 + Vector3(0, tip.y * 0.55, 0)
		for v in [[o - side, 0.0], [o + side, 0.0], [mid + side * 0.8, 0.55], [o - side, 0.0], [mid + side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid - side * 0.8, 0.55], [mid + side * 0.8, 0.55], [tip, 1.0]]:
			st.set_uv(Vector2(0, v[1]))
			st.add_vertex(v[0])
	return st.commit()
## The other side of the white line, as the rest of the world is.
func _wild() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var grass := Looks.shader("grass.gdshader")
	for tall in [0.36, 0.9]:
		var list: Array[Transform3D] = []
		for i in 16000 if tall < 0.5 else 4500:
			var p := Vector3(rng.randf_range(-34, 34), 0, 50.05 + 34.0 * pow(rng.randf(), 1.3))
			if absf(p.x) < 5.0 - (p.z - 50) * 0.05 + 2.0 * sin(p.z * 0.6) and rng.randf() > 0.07: continue
			if tall > 0.5 and sin(p.x * 0.5) * sin(p.z * 0.45) < 0.2: continue
			list.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(0.6, 1.3), 1)), p))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _blade(tall, 0.022)
		mm.instance_count = list.size()
		for i in list.size(): mm.set_instance_transform(i, list[i]); mm.set_instance_custom_data(i, Color(fposmod(i * 0.6180339, 1.0), 0, 0))
		var g := MultiMeshInstance3D.new()
		g.multimesh = mm
		g.material_override = grass
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
	for t in [[-10.4, 55.0, 1.3], [11.6, 57.5, 1.5], [-17.0, 60.0, 1.6], [21.0, 54.0, 1.4], [-26.0, 55.0, 1.5], [15.0, 68.0, 1.7], [-13.0, 71.0, 1.6], [30.0, 62.0, 1.7]]:
		for n in ["trunk", "crown"]: lay(n, at(Vector3(t[0], 0, t[1]), t[0], t[2]))
	for t in [[-7.4, 51.6, 1.0], [8.0, 52.2, 1.1], [-13.0, 52.0, 1.2], [15.6, 51.8, 1.0], [24.0, 52.0, 1.3], [-21.0, 51.9, 1.2], [6.6, 60.0, 0.9]]: lay("bush", at(Vector3(t[0], 0, t[1]), t[0], t[2]))
	put("car", -4.4, 57.0, 0.6, "old", 0.0); put("car", 5.0, 65.0, 2.4, "old", 0.0)

# ---- colours ----
const WALL := Color(0.66, 0.55, 0.70)
const WARM := Color(0.62, 0.48, 0.60)
const IRON := Color(0.52, 0.47, 0.68)
const LIT := Color(0.86, 0.74, 0.62)          # things that stand in a lit window
const LEAF := Color(0.46, 0.55, 0.60)
func _c(tint: String, shade: Color, more := {}, ink := 1.4) -> ShaderMaterial:
	var p := {"tint": Color(tint), "shade": shade, "rim": 0.0}
	p.merge(more, true)
	return Looks.toon(p, ink > 0.0, ink)
func _g(tint: String, power: float) -> ShaderMaterial: return Looks.shader("glow.gdshader", {"tint": Color(tint), "power": power})
func _looks() -> void:
	look = Village.looks()
	var iron := _c("3a4058", IRON, {"gloss": 0.3}, 1.0)
	var gold := _c("f0b848", WARM, {"gloss": 0.8}, 1.1)
	var white := _c("fffaf0", WALL, {}, 1.1)
	var pane := _g("ffd792", 1.0)
	var soft := _g("ffe2ac", 1.0)
	var leaf := _c("78b04c", LEAF, {}, 1.2)
	var red := _c("d8483c", Color(0.62, 0.40, 0.54), {"gloss": 0.4})
	for s in PAINT:
		var c: Array = PAINT[s]
		var wall := _c(c[0], WALL, {}, 1.3)
		for n in ["wall", "twin", "balcony", "bow", "plain", "shop", "entry", "corner", "cornerg", "stack"]: look[n + "|" + s] = wall
		look["cornice|" + s] = _c(c[3], WALL, {}, 1.3); look["cornercap|" + s] = look["cornice|" + s]
		var wood := _c(c[1], IRON, {"gloss": 0.35}, 1.3)
		for n in ["shop_wood", "shop_board", "entry_door", "bow_wood"]: look[n + "|" + s] = wood
		for n in ["roof", "mans", "dome"]: look[n + "|" + s] = _c(c[4], IRON, {"gloss": 0.2}, 1.3)
		look["awn_a|" + s] = _c(c[2], WARM, {}, 1.0)
	for s in [["0", "3f5f8c", "e8604a", "f2c14e"], ["1", "8a5a3c", "4f8fb0", "fff3dc"], ["2", "4f6f5c", "f2b83c", "d85a7c"]]:
		for n in ["man", "wave", "sit"]: look["dummy%s_coat|%s" % [n, s[0]]] = _c(s[1], WALL, {}, 1.0); look["dummy%s_hat|%s" % [n, s[0]]] = _c(s[1], IRON, {}, 1.0)
		look["dummylady_dress|" + s[0]] = _c(s[2], WALL, {}, 1.0); look["dummylady_hat|" + s[0]] = _c(s[3], WALL, {}, 1.0)
		look["planter_bloom|" + s[0]] = _c(s[2], WARM, {}, 0.6)
		look["car|" + s[0]] = _c({"0": "e8604a", "1": "4f9fb0", "2": "f2c14e"}[s[0]], WARM, {"gloss": 0.7})
	look["car|old"] = _c("7fb8ab", Color(0.48, 0.50, 0.68), {"moss": 0.9, "gloss": 0.2}); look["car_glass|old"] = _c("44586a", WARM, {"moss": 0.4})
	look["shade_a|1"] = _c("4f8f9c", WARM, {}, 1.0)
	for n in ["dummyman", "dummywave", "dummylady", "dummysit"]: look[n] = _c("f2cfae", Color(0.70, 0.56, 0.66), {"gloss": 0.7}, 1.0)
	for n in ["man", "wave", "sit"]: look["dummy%s_legs" % n] = _c("4a4a60", IRON, {}, 1.0); look["dummy%s_shirt" % n] = white
	look.merge({"twin_frame": white, "balcony_frame": white, "corner_frame": white, "cornerg_frame": white, "mans_wood": white, "twin_pane": pane, "balcony_pane": pane, "bow_pane": soft, "corner_pane": pane, "cornerg_pane": soft, "mans_pane": pane, "entry_pane": soft, "shop_pane": soft,
		"twin_drape": _c("fff0d4", LIT, {}, 0.8), "balcony_drape": _c("f2a08c", LIT, {}, 0.8), "bow_drape": _c("fffaf0", LIT, {}, 0.6), "twin_box": white, "twin_bloom": _c("ee5a5a", WARM, {}, 0.6), "balcony_iron": iron, "shop_room": _c("ffeccc", LIT, {}, 0.0),
		"entry_brass": gold, "entry_lamp": _g("ffe9b8", 1.5), "entry_arm": iron, "awn_b": _c("fff8ea", WALL, {}, 1.0), "awn_rod": iron, "flat": white, "stack_pots": _c("d8784c", WARM),
		"cakes": _c("fff4e4", LIT, {}, 0.8), "cakes_dish": _c("a8dce0", LIT, {}, 0.8), "cakes_red": _c("f0485a", LIT, {}, 0.6), "sets": _c("b8643c", LIT, {}, 1.0), "sets_glow": _g("bfeaf4", 1.15), "sets_trim": _c("f6d890", LIT, {}, 0.6), "hats": _c("5a7fa8", LIT, {}, 1.0), "hats_band": _c("f2b83c", LIT, {}, 0.0), "hats_rod": _c("8a5a3c", LIT, {}, 0.8),
		"buckets": _c("8fc0c8", LIT, {}, 0.9), "buckets_leaf": _c("5f9a44", LIT, {}, 0.8), "buckets_a": _c("ff7a8c", LIT, {}, 0.6), "buckets_b": _c("ffd24a", LIT, {}, 0.6), "timers": _c("9a5a3c", LIT, {}, 1.0), "timers_face": _c("fffaf0", LIT, {}, 0.0), "timers_hand": _c("3a3048", IRON, {}, 0.0),
		"pup": _c("f2c890", WALL, {}, 1.0), "pup_ear": _c("7a4a34", WARM, {}, 0.8), "pup_wheel": red, "dummylady_belt": white,
		"lampost": _c("2f5a58", IRON, {"gloss": 0.3}, 1.1), "lampost_glow": _g("ffe6b0", 1.7), "clip": _c("8a5f42", WARM), "clip_ball": leaf, "clip_tub": white, "clip_knob": gold, "kiosk": _c("2f7f78", IRON, {"gloss": 0.3}), "kiosk_roof": _c("4fa08c", IRON, {"gloss": 0.3}), "kiosk_pane": soft, "kiosk_news": white,
		"booth": red, "booth_pane": _g("fff0c8", 0.95), "booth_sign": _g("fff4d8", 1.1), "halt": _c("2f5a58", IRON, {}, 1.0), "halt_roof": _c("fff3dc", WALL), "halt_glow": _g("fff0c8", 1.5), "halt_pole": red, "halt_disc": white, "bobby": _c("2f5a58", IRON, {"gloss": 0.3}, 1.1), "bobby_red": _g("ff5a48", 1.5), "bobby_off": _c("5a4a5c", IRON, {}, 0.0), "bobby_hood": iron,
		"pclock": _c("2f5a58", IRON, {"gloss": 0.3}, 1.1), "pclock_face": _g("fff4d8", 1.05), "pclock_hand": iron, "ctable": white, "ctable_set": _c("fffaf0", WALL, {"gloss": 0.5}, 0.8), "cseat": _c("2f7f78", IRON, {}, 0.9), "shade_a": red, "shade_b": white, "shade_pole": white, "bike": iron, "bike_frame": _c("4f9fb0", WARM, {"gloss": 0.5}, 0.9),
		"fount": _c("fbeeda", WALL, {}, 1.6), "fount_fall": _c("eafbff", Color(0.82, 0.82, 0.94), {}, 0.0), "fount_pool": _c("7fc4d0", Color(0.62, 0.62, 0.84), {"gloss": 0.8}, 0.0), "planter": white, "planter_leaf": leaf, "letterbox": red, "letterbox_slot": _c("2a2030", IRON, {}, 0.0), "mast": iron, "broom": gold, "broom_hair": gold,
		"gateway": _c("fbe6cc", WALL, {}, 1.7), "gateway_gold": gold, "gateway_face": _g("fff2d0", 1.05), "gateway_hand": iron, "gateway_glow": pane, "gateway_door": _c("2f4f78", IRON), "temple": _c("fdebd4", WALL, {}, 1.7), "temple_pane": pane, "temple_frame": _c("8a6a4c", WARM, {}, 0.9), "temple_gold": gold,
		"spire": _c("fbe2c8", WALL, {}, 1.7), "spire_gold": gold, "spire_face": _g("fff2d0", 1.1), "spire_glow": pane, "spire_hand": _c("3a3048", IRON, {}, 0.0), "kerb": _c("fff4e6", WALL, {}, 1.0), "steel": _c("5a5a74", IRON, {"gloss": 0.6}, 0.0), "gold_ink": _c("ffcf5a", Color(0.86, 0.66, 0.44), {}, 0.0),
		"tram": _c("d8483c", Color(0.62, 0.40, 0.54), {"gloss": 0.5}), "tram_top": _c("fff3d8", WALL), "tram_glass": soft, "tram_roof": _c("d9dfe2", IRON), "tram_trim": iron, "tram_band": gold, "tram_lamp": _g("fff0c0", 1.7),
		"trunk": _c("8a5f42", WARM), "crown": _c("8cb944", LEAF), "bush": _c("71a43c", LEAF), "car_glass": _c("5f7f98", IRON, {"gloss": 1.0}), "car_trim": _c("d9dfe2", IRON, {"gloss": 0.6})}, true)
