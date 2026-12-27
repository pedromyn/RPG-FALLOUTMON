extends "res://action/pocket.gd"
## Sachi as she really is, the last spectre of this world, which she wrote herself. Thirteen books go round her, and all of you are in them. She strikes with them, reads aloud from them and turns the page.
## Three of her books lie open on the floor. Tear two and she comes down; later the black sun that is her head sinks out of her. She does not get up again.

const OPEN := {"tale_l": Vector3(-17, 0, 1), "tale_m": Vector3(0, 0, -15), "tale_r": Vector3(17, 0, 1)}
const FALLING := [0, 2, 12, 1]                # the books she strikes with
var draw := 0.0
var strip := 1.0
var dark: MeshInstance3D     # what the ring of her sun is round

func who() -> Dictionary: return {"who": "sachi", "body": "sachi", "scale": 9.0, "home": Vector3(0, 0, -78), "life": 3900.0, "look": "cloth", "tint": Color("ffb0a0"), "mood": "unwritten",
	"name": "Sachi", "full": "Sachi, who made all of you up", "by": "who made all of you up", "aspect": "The black sun", "open": "Sachi, at the last page", "of": "she was alone out there",
	"seals": {"tale_l": 2.6, "tale_m": 2.6, "tale_r": 2.6}, "seal": "Open book", "type": "Bloom", "hp": 215.0, "need": 2, "word": "The pages tear!", "fist": 5.6, "short": 6.0,
	"head": ["sun", Vector3.ZERO], "core": ["sun", Vector3.ZERO], "pull": true, "lean": 1.25, "tall": 100.0, "start": Vector3(0, 0, 16), "wide": 5.0, "falls": -17.0, "views": scenes(110.0, -78.0),
	"hint": "Three of her books lie open on the floor. Tear two of them.", "end": "Sachi closes the book"}

func moves() -> Dictionary: return {
	"books": {"wind": 1.5, "act": 2.7, "tip": "Her books slam down where you are. Get out from under each one.", "often": 2},
	"pages": {"wind": 1.0, "act": 2.6, "tip": "Loose pages cut down where you are going. Change direction.", "often": 2},
	"lines": {"wind": 1.4, "act": 2.8, "tip": "She reads aloud, and the lines come at you one after the other. Roll through one, and you are behind them."},
	"wings": {"wind": 1.7, "act": 2.0, "tip": "Her wings tear the floor open left and right, and then the middle. Change over in between!"},
	"fires": {"wind": 1.6, "act": 2.7, "tip": "The five fires burn once more, one after the other. Go to where one has just gone out."},
	"sun": {"wind": 2.9, "act": 1.2, "tip": "The black sun draws you in! Run away from her, and do not stop.", "late": true},
	"page": {"wind": 3.0, "act": 1.1, "tip": "She turns the page! Only what is marked stays in the story.", "late": true}}

func _ready() -> void:
	super._ready()
	dark = MeshInstance3D.new()
	dark.mesh = SphereMesh.new()
	dark.mesh.radius = 5.4
	dark.mesh.height = 10.8
	dark.material_override = Looks.toon({"tint": Color("0a0610"), "shade": Color(0.8, 0.7, 0.9), "rim": 0.9}, false)
	dark.top_level = true
	add_child(dark)
	dark.visible = false

func _lie(dt: float) -> void:
	super._lie(dt)
	if dark == null: return
	dark.visible = second and low > 0.05
	dark.global_position = body.place("sun")

func seal_at(s: String) -> Vector3: return Field.AT + OPEN[s]

func prop(s: String) -> Node3D:
	var n := Node3D.new()
	var cover := paint("e2566e", Color(0.74, 0.44, 0.68))
	var leaf := paint("fff6e2", Color(0.84, 0.70, 0.76))
	var ink := paint("b8506a")
	n.add_child(_box(Vector3(1.4, 1.6, 1.4), Vector3(0, 0.8, 0), paint("ffc65a", Color(0.84, 0.58, 0.58)), Vector3(0, PI / 4, 0)))
	for x in [-1.0, 1.0]:
		var half_ := Node3D.new()
		half_.position = Vector3(0, 2.1, 0)
		half_.rotation = Vector3(0.75, 0, x * 0.28)
		n.add_child(half_)
		half_.add_child(_box(Vector3(2.5, 0.16, 3.6), Vector3(x * 1.25, 0, 0), cover))
		half_.add_child(_box(Vector3(2.25, 0.34, 3.3), Vector3(x * 1.15, 0.22, 0), leaf))
		for k in 6: half_.add_child(_box(Vector3(1.7 - 0.5 * (k % 3) * 0.6, 0.03, 0.12), Vector3(x * 1.15, 0.41, -1.2 + k * 0.46), ink))
	n.rotation.y = OPEN[s].x * -0.03
	return n

func begin(m: String) -> void:
	match m:
		"books": for k in (3 if not second else 4): then(m, k * 0.6 + 0.02, func():
			var p := ahead(0.4)
			blow(p, 7.0, 1.48, 24.0, str(FALLING[k]))
			if second or k == 2: ripple(p, 7.0, 40.0, 15.0, 1.75))
		"pages": for k in (7 if not second else 11): then(m, k * 0.27, func():
			var p := ahead(0.55) if k % 3 != 2 else ground(game.hero.position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
			throw(body.place("book%d" % (k % 13)), p, 1.15, _box(Vector3(2.4, 0.08, 3.2), Vector3.ZERO, paint("fff6e2", Color(0.84, 0.70, 0.76))), 8.0)
			circle(p, 3.3, 1.15, 14.0))
		"lines": for k in 13: across(Field.AT + Vector3(0, 0, -36.0 + k * 6.0), Vector3.RIGHT, 2.9, 1.4 + k * 0.19, 21.0, {"look": "ink"})
		"wings":
			for x in [-1.0, 1.0]: lane(Field.AT + Vector3(x * 25.0, 0, -40), Vector3(0, 0, 80), 15.5, 1.7, 26.0, {"push": 11.0, "look": "shade"})
			lane(Field.AT + Vector3(0, 0, -40), Vector3(0, 0, 80), 9.0, 2.9, 26.0, {"look": "shade"})
		"fires":
			var a := atan2(here().x, here().z)
			var way := 1.0 if randf() < 0.5 else -1.0
			for k in 5: circle(round_at(a + way * k * TAU / 5.0 * 2.0, 20.0), 14.0, 1.6 + k * 0.5, 23.0, {"look": "light"})
		"sun": circle(Field.AT + Vector3(0, 0, -34), 42.0, 2.9, 36.0, {"look": "shade"})
		"page": flood(havens(), 3.0, 38.0)

func pose(t: float, dt: float) -> void:
	var on: bool = state in ["wind", "act"]
	var bow := 0.1
	var beat := 0.0
	var reach_ := 0.0
	var shut := 0.0
	draw = 0.0
	for k in FALLING: if body.aims.has(str(k)): body.aims[str(k)].much = 0.0
	if on: match move:
		"books":
			reach_ = 0.6
			for b in blows: if clock - b[1] < b[3] + 1.2: strike(b[2], ["book" + b[2]], Vector3.ZERO, b, 50.0, 3.0)
		"pages": beat = 0.3 * sin(t * 6.0)
		"lines": reach_ = hump(t, 0.2, 1.2, 3.4, 4.2)
		"wings":
			beat = swing(t, 1.7, 0.8) if t < 2.4 else 0.0
			shut = 0.8 * hump(t, 2.3, 2.9, 3.1, 3.7)
			bow = 0.5 * hump(t, 1.3, 1.7, 3.0, 3.7)
		"fires": reach_ = 0.5 + 0.3 * sin(t * 3.0)
		"sun":
			draw = hump(t, 0.5, 1.2, 2.8, 2.9)
			bow = 0.6 * hump(t, 0.3, 1.2, 3.0, 3.8)
			reach_ = draw
		"page":
			beat = -0.6 * hump(t, 0.4, 2.4, 2.8, 3.0)
			reach_ = hump(t, 0.4, 2.0, 3.0, 4.0)
	if draw > 0.0:
		for q in [game.hero, game.partner]: q.position = game.world.settle(q.position + (Field.AT + Vector3(0, 0, -44) - q.position).normalized() * Vector3(1, 0, 1) * draw * 3.2 * dt, 0.32)[0]
		if randf() < dt * 24.0:
			var p := ground(Field.AT + Vector3(randf_range(-34, 34), 0, randf_range(-10, 34))) + Vector3(0, randf_range(0.5, 5.0), 0)
			game.fx.beam(p, p + (body.place("sun") - p).normalized() * randf_range(6.0, 14.0), Color("fff0da"), 0.16)
	body.bow = near_to(body.bow, bow, 4.0, dt)
	body.beat = near_to(body.beat, beat, 9.0, dt)
	body.reach = near_to(body.reach, reach_, 5.0, dt)
	body.shut = near_to(body.shut, shut, 6.0, dt)
	body.scatter = near_to(body.scatter, maxf(low, 0.8 if on and move == "books" else 0.0), 4.0, dt)
	body.sway = near_to(body.sway, clampf(here().x * 0.03, -1.0, 1.0), 1.5, dt)
	body.small = near_to(body.small, low if second else 0.0, 6.0, dt)
	pull()
