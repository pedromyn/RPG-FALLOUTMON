extends RefCounted
## The map of the place you are in: a picture of its ground, and what is worth finding on it. desk.gd shows it.
## The places before the journey were drawn once by check/maps.gd. Those of the journey are drawn from their walkable ground (ground.gd) when you open the map, so a new place there has a map by itself.

const Places := preload("res://action/places.gd")
const Place := preload("res://action/place.gd")
const Journey := preload("res://action/journey.gd")
enum {VOID, WALL, GROUND, PATH, WATER, GRASS, WILD}
const STEEP := 2.5           # how a height is kept in the picture: y * STEEP + LOW
const LOW := 20.0
const AREAS := {
	"outside": {"room": Rect2(-66, -478, 330, 504), "cell": 0.7},
	"railway": {"room": Rect2(-68, 618, 120, 106), "cell": 0.4},
	"capital": {"room": Rect2(556, -88, 88, 166), "cell": 0.4},
	"mercy": {"room": Rect2(-2620, -230, 440, 400), "cell": 1.0}}
const MOST := 110000          # so many points of a place of the journey are drawn at most
## What the parts of the land outside are called, and where the name stands.
const NAMES := {"outside": [["The ruins", Vector2(0, -8)], ["The village", Vector2(0, -84)], ["The road to the sea", Vector2(4, -226)], ["The drowned town", Vector2(-20, -372)], ["The mountain path", Vector2(170, -392)]]}
## Every place in the order in which you come to it.
const WAY := ["home", "greens", "ruins", "village", "road", "sea", "hill", "railway", "capital"]
const CALLED := {"ruins": "The ruins", "village": "The village", "road": "The road to the sea", "sea": "The drowned town", "hill": "The mountain path", "railway": "The railway town", "capital": "The soldiers' city", "mercy": "The city of Mercy"}

var game
var key := ""                # what the picture shows, and from which height
var tex: ImageTexture
var room := Rect2()          # which part of the world it shows

## Which map belongs to where you are, or "".
func area() -> String:
	if game.giant:
		if game.giant.species == "journey": return Journey.key
		if game.giant.species == "opening": return game.giant.key
		return "mercy" if game.giant.species == "mercy" else ""
	var p := Vector2(game.hero.position.x, game.hero.position.z)
	return "railway" if game.world.railway.here(p) else "capital" if game.world.capital.here(p) else "outside"

func open() -> void:
	var a := area()
	var floor_y := snappedf(game.hero.position.y, 4.0) if Places.has(a) else 0.0
	var k := "%s %d" % [a, floor_y]
	if k == key: return
	key = k
	tex = null
	if a == "": return
	if Places.has(a): _from_ground(game.world.place, floor_y)
	else:
		room = AREAS[a].room
		var path := "res://action/ground/map_%s.res" % a
		if ResourceLoader.exists(path): _paint(load(path))

func _from_ground(place, y: float) -> void:
	var g = place.floor_
	var step := maxi(1, ceili(sqrt(float(g.wide * g.deep) / MOST)))
	var wide: int = g.wide / step
	var deep: int = g.deep / step
	var data := PackedByteArray()
	data.resize(wide * deep * 3)
	var a := Vector2i(wide, deep)            # the part of it that is not empty
	var b := Vector2i.ZERO
	var k := 0
	for j in deep:
		for i in wide:
			var c: int = (j * step + step / 2) * g.wide + i * step + step / 2
			var from: int = g.first[c]
			var to: int = g.first[c + 1]
			var kind := VOID
			var h := 0.0
			var far := 0.0
			if to > from:
				kind = GROUND
				h = g.floors[from]
				for f in range(from + 1, to): if absf(g.floors[f] - y) < absf(h - y): h = g.floors[f]
				far = absf(h - y)
			elif g.walls[c] > 0: kind = WALL
			if kind != VOID:
				a = Vector2i(mini(a.x, i), mini(a.y, j))
				b = Vector2i(maxi(b.x, i), maxi(b.y, j))
			data[k] = kind
			data[k + 1] = clampi(int(h * STEEP + LOW), 0, 255)
			data[k + 2] = clampi(int(far * 4.0), 0, 255)
			k += 3
	var image := Image.create_from_data(wide, deep, false, Image.FORMAT_RGB8, data)
	if b.x > a.x and b.y > a.y:
		a = (a - Vector2i(3, 3)).max(Vector2i.ZERO)
		b = (b + Vector2i(4, 4)).min(Vector2i(wide, deep))
		image = image.get_region(Rect2i(a, b - a))
	var size: float = g.cell * step
	room = Rect2(g.corner + Vector2(a) * size + Vector2(Place.AT.x, Place.AT.z), Vector2(image.get_size()) * size)
	_paint(image)

## The picture itself is coloured on the graphics card, by map.gdshader.
func _paint(image: Image) -> void: tex = ImageTexture.create_from_image(image)

func at(p: Vector3) -> Vector2: return Vector2(p.x, p.z)

## What is marked: [kind, place, name]. Chests stay a secret.
func marks() -> Array:
	var l := []
	var a := area()
	var w = game.world
	var near := func(p: Vector3) -> bool: return room.has_point(at(p))
	if game.giant:
		if Places.FIRST.has(a): l.append_array(game.giant.marks())
		elif Places.ALL.has(a):
			var town = w.place
			if Journey._next(1) != "": l.append(["on", town.goal(), Journey._name(1)])
			if Journey._next(-1) != "": l.append(["on", town.start(), Journey._name(-1)])
			elif game.abroad: l.append(["on", town.start(), "The soldiers' city"])
			l.append(["camp", game.giant.fire, "Camp"])
			for k in Places.ALL[a].get("links", []): for i in 2: l.append(["lift", town.floor_.stand(k[i]) + Place.AT, "Lift"])
		elif Places.APART.has(a):
			l.append(["on", w.place.start(), Places.of(Places.APART[a].from).name])
			l.append(["camp", game.giant.fire, "Camp"])
		elif a == "mercy":
			l.append(["on", game.giant._shore(), Places.ALL.backs_road.name])
			l.append(["on", game.giant.start_south(), Places.ALL.blades_road.name])
			l.append(["den", game.giant.SIGN, "Den"])
	else:
		for c in w.CAMPS: if near.call(c): l.append(["camp", c, "Camp"])
		if a == "outside":
			for who in w.village.people: l.append(["person", w.village.people[who].position, who.capitalize()])
			l.append(["on", game.quest._tunnel(), "The railway town"])
		elif a == "railway":
			l.append(["on", w.railway.MOUTH, "The mountain path"])
			l.append(["on", w.railway.TRAM, "The soldiers' city"])
			for p in w.railway.LIFTS: l.append(["lift", p, "Cable car"])
		else:
			l.append(["on", w.Capital.STOP, "The railway town"])
			if game.won: l.append(["on", w.Capital.WAY, Places.ALL.salvador.name])
		if near.call(game.rival.position): l.append(["person", game.rival.position, "Rook"])
	for t in game.trainers: if near.call(t.position): l.append(["beaten" if t.beaten else "trainer", t.position, t.about.name])
	return l

## Where the quest leads, if it is on this map.
func goal() -> Vector3:
	if game.giant and game.giant.get("lost"):
		var p: Vector3 = game.giant.lost.goal()
		return p if p != Vector3.INF else game.vows.goal()
	if game.giant: return game.giant.goal()[1] if Places.FIRST.has(area()) else Vector3.INF
	var g: Vector3 = game.quest.goal()[1]
	return g if g != game.hero.position and room.has_point(at(g)) else Vector3.INF

func chests() -> Array:
	if game.giant: return [game.giant.chests.filter(func(c): return c[3]).size(), game.giant.chests.size()] if area() != "" else [0, 0]
	var here: Array = range(game.world.CHESTS.size()).filter(func(i): return room.has_point(at(game.world.CHESTS[i][0])))
	return [here.filter(func(i): return game.opened.has(i)).size(), here.size()]

# ---- the whole way ----
static func way() -> Array:
	var all: Array = WAY + Places.ALL.keys()
	all.insert(all.find("backs_road"), "mercy")
	return all
static func called(k: String) -> String: return CALLED[k] if CALLED.has(k) else Places.of(k).name

## Which of them you have reached. What you did before the journey is in the saved game, also while you are on the journey.
func reached() -> Array:
	var d: Dictionary = game.saved
	var chapter: String = game.Opening.chapter if game.started else d.get("opening", {}).get("chapter", "done")
	if chapter != "done": return ["home"] + (["greens"] if chapter in ["greens", "night", "judged"] else [])
	var l := ["home", "greens", "ruins"]
	var q = game.quest
	var live: bool = game.started and (game.giant == null or game.abroad)
	var has := func(k: String, now) -> bool: return now if live else d.get(k, false) not in [false, "none", ""]
	if has.call("passed", q.passed): l.append("village")
	if has.call("by_sea", q.by_sea): l.append("road")
	if has.call("sea", q.sea != "none"): l.append("sea")
	if has.call("rail", q.rail != "none"): l.append_array(["hill", "railway"])
	if has.call("city", q.city != "none"): l.append("capital")
	var far: Array = Journey.far
	if not game.started: far = d.get("journey", {}).get("far", [])
	for k in far: if Places.ALL.has(k): l.append(k)
	if "backs_road" in far or "mercy" in far: l.append("mercy")
	var here := now_at()
	if here != "" and not here in l: l.append(here)
	return l

## The place of the way you are in.
func now_at() -> String:
	var a := area()
	if a == "home_night": return "home"
	if a != "outside": return a
	var p := at(game.hero.position)
	if not game.started: return ""
	return "hill" if game.world.hill.here(p) else "sea" if p.y < game.world.Seaside.EDGE else "road" if p.y < -128.0 else "village" if p.y < -62.0 else "ruins"
