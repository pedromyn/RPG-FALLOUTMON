extends "res://showcase/willow_town.gd"
## The city of Mercy as a place in the game: where you can stand, what is solid, and a town that is light to draw.
## It lies far from everything else and is only built when you go there. The ground has several levels, and above it runs the stair round the willow: how high you are says which one you are on.

const Afar := preload("res://action/afar.gd")
const Veil := preload("res://action/veil.gd")
const AT := Vector3(-2400, 0, 0)
const START := AT + Vector3(0, 3, 112)
const SOUTH := 124.0             # the bridge is closed beyond this
const PIECE := 48.0              # the town is drawn in squares of this size
const SQUARES := 10.0
const STEP := 1.0                # what you can step up or down
const NEAR := 46.0               # how far the houses keep all their parts
## Parts too small to be missed from afar.
const FINE := ["door", "wares"]

var world
var ring := 0.0               # how far from middle you can walk, during the giant's fight
var middle := Vector3.ZERO
var blocks := {}                 # square -> what is solid there
var built := false
var pieces: Array = []           # the town as it looks from afar
var thin := false
var night: Environment
var veil := Veil.new()

func here(p: Vector2) -> bool: return p.x < -1600.0

func _ready() -> void: pass      # built by build()
func _process(_dt: float) -> void: pass      # the game calls live()

func build(in_world) -> void:
	if built: return
	built = true
	world = in_world
	base = AT
	position = AT
	world.add_child(self)
	night = air()
	night.fog_density = 1.0
	night.fog_depth_curve = 2.2          # clear close by, and closed where the view ends
	night.fog_light_color = Color("2b627e")
	for n in world.get_children(): if n is Node3D and n != world.sun and n != self: n.visible = false      # you leave by going back to the title, which builds everything anew
	_build()
	for b in placed: block({"p": Vector2(b[0] + AT.x, b[1] + AT.z), "h": Vector2(b[3], b[4]), "a": -b[2], "low": b[5] - 0.6, "tall": b[5] + 15.0, "big": Vector2(b[3], b[4]).length() + 1.5})
	for l in lumps: block({"p": Vector2(l[0] + AT.x, l[1] + AT.z), "r": l[2], "low": l[3], "tall": l[4], "big": l[2] + 1.5})
	block({"p": Vector2(AT.x + TREE.x, AT.z + TREE.z), "r": 33.0, "low": 20.0, "tall": 33.0, "big": 35.0})
	for s: float in [-1.0, 1.0]: for i in 5: var a: float = s * (0.62 + i * 0.40); block({"p": Vector2(AT.x + SQUARE.x + 29.0 * sin(a), AT.z + SQUARE.z + 29.0 * cos(a)), "h": Vector2(2.9, 2.0), "a": -(a + PI), "low": 2.0, "tall": 6.5, "big": 5.5})
	veil.over(self)

## Something solid. The game keeps all of them in one list; here they also lie in squares, so that few have to be looked at.
func block(s: Dictionary) -> void:
	if not s.has("big"): s.big = 2.0
	world.solids.append(s)
	for c in _squares(s):
		if not blocks.has(c): blocks[c] = []
		blocks[c].append(s)
func unblock(s: Dictionary) -> void:
	world.solids.erase(s)
	for c in _squares(s): blocks[c].erase(s)
func _squares(s: Dictionary) -> Array:
	var all := []
	for x in range(floori((s.p.x - s.big) / SQUARES), floori((s.p.x + s.big) / SQUARES) + 1): for z in range(floori((s.p.y - s.big) / SQUARES), floori((s.p.y + s.big) / SQUARES) + 1): all.append(Vector2i(x, z))
	return all

func live(dt: float, at: Vector3) -> void:
	animate(dt)
	if thin != world.trim.light:                  # in the light mode the houses behind the willow are left out
		thin = world.trim.light
		for m in pieces: m.visibility_range_end = 235.0 if thin else 0.0
	veil.look(true, at + Vector3(0, 1.0, 0))

func _light(_at: Vector3, _reach: float, _power := 0.6, _tint := "ffc870") -> void: pass      # lamps that light a whole street are too much for a laptop

# ---- drawing ----
func _hold(key: String, mat: Material, at: Transform3D) -> void:
	var k := [key, mat, floori(at.origin.x / PIECE), floori(at.origin.z / PIECE)]
	if not herd.has(k): herd[k] = []
	herd[k].append(at)

func _draw_herd() -> void:
	var fine := {}
	for n: String in parts: if n.get_slice("_", n.get_slice_count("_") - 1) in FINE: fine[parts[n]] = true
	for k in herd:
		var middle := Vector3((k[2] + 0.5) * PIECE, 0, (k[3] + 0.5) * PIECE)
		var g := MultiMeshInstance3D.new()
		g.multimesh = MultiMesh.new()
		g.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		g.multimesh.mesh = parts[k[0]]
		g.multimesh.instance_count = herd[k].size()
		for i in herd[k].size(): g.multimesh.set_instance_transform(i, Transform3D(herd[k][i].basis, herd[k][i].origin - middle))
		g.position = middle
		g.material_override = k[1]
		g.set_meta("what", k[0])
		if k[0] in ["strand", "mote"]: g.extra_cull_margin = 40.0
		if fine.has(parts[k[0]]): g.visibility_range_end = NEAR
		add_child(g)
	herd.clear()
	Afar.bake(self, NEAR + PIECE * 0.5, PIECE, fine)
	for m in get_children(): if m is MeshInstance3D and m.visibility_range_begin > 0.0: pieces.append(m)

# ---- where you can stand ----
## The ground under a place, without what runs above it.
func height(p: Vector2) -> float: return ground(p.x - AT.x, p.y - AT.z)

## Moves a round body to where it can stand. The second result says whether something was in the way.
func settle(p: Vector3, r: float) -> Array:
	if ring > 0.0:
		var out := Vector2(p.x - middle.x, p.z - middle.z).limit_length(ring - r)
		p = Vector3(middle.x + out.x, p.y, middle.z + out.y)
	var on := _stand(p - AT)
	var hit := Vector2(on.x + AT.x - p.x, on.z + AT.z - p.z).length() > 0.001
	for turn in 2:
		var pushed := false
		var q := Vector2(on.x + AT.x, on.z + AT.z)
		for s in blocks.get(Vector2i(floori(q.x / SQUARES), floori(q.y / SQUARES)), []):
			if s.has("low") and (on.y > s.tall - 0.3 or on.y + 1.5 < s.low): continue
			if s.has("r"):
				var d: Vector2 = q - s.p
				if d.length() >= r + s.r: continue
				q = s.p + (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * (r + s.r)
			else:
				var l: Vector2 = (q - s.p).rotated(-s.a)
				var c := Vector2(clampf(l.x, -s.h.x, s.h.x), clampf(l.y, -s.h.y, s.h.y))
				var d := l - c
				if d.length() >= r: continue
				if d.length() > 0.001: l = c + d.normalized() * r
				else: l.y = (s.h.y + r) * (1.0 if l.y >= 0.0 else -1.0)
				q = l.rotated(s.a) + s.p
			pushed = true
		if not pushed: break
		hit = true
		on = _stand(Vector3(q.x - AT.x, on.y, q.y - AT.z))
	return [on + AT, hit]

## The nearest place to stand, at about the height you are at. In the town's own measure.
func _stand(p: Vector3) -> Vector3:
	var best := p
	var gap := INF
	var any := p
	var least := INF
	# a way above the ground, or a stair, goes before the flat ground it starts from
	for flat in 2:
		var spots := _flat(p) if flat else _raised(p)
		for q: Vector3 in spots:
			var d := Vector2(q.x - p.x, q.z - p.z).length()
			if d + absf(q.y - p.y) < least:
				least = d + absf(q.y - p.y)
				any = q
			if absf(q.y - p.y) <= STEP and d < gap - 0.001:
				gap = d
				best = q
		if gap <= 0.001: return best
	return best if gap < INF else any

func _raised(p: Vector3) -> Array:
	var spots := []
	for w: Array in walks:
		var a := Vector2(w[0].x, w[0].z)
		var ab := Vector2(w[1].x, w[1].z) - a
		var at := Vector2(p.x, p.z)
		if at.distance_to(a) > ab.length() + w[2] + 6.0: continue
		var t := clampf((at - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if absf(p.y - lerpf(w[0].y, w[1].y, t)) > 3.0: continue
		var c := a + ab * t
		var q := c + (at - c).limit_length(w[2])
		spots.append(Vector3(q.x, lerpf(w[0].y, w[1].y, t), q.y))
	for way: float in WAYS:
		var l := on_way(way, p.x, p.z)
		var w := half(way) - 0.45
		if absf(l.x) > w + 6.0: continue
		for t: Array in STAIRS:
			if l.y < t[0] - 6.0 or l.y > t[1] + 6.0: continue
			var q := Vector2(clampf(l.x, -w, w), clampf(l.y, t[0] - 0.5, t[1] + 0.5))
			var y := lerpf(t[2], t[3], clampf((q.y - t[0]) / (t[1] - t[0]), 0.0, 1.0))
			q = q.rotated(-way)
			spots.append(Vector3(TREE.x + q.x, y, TREE.z + q.y))
	return spots

func _flat(p: Vector3) -> Array:
	var at := Vector2(p.x, p.z)
	var spots := []
	var mid := Vector2(TREE.x, TREE.z)
	var d := at - mid
	var way := d.normalized() if d.length() > 0.001 else Vector2.DOWN
	for l: Array in LAND:
		var q := mid + way * clampf(d.length(), l[1] + (0.4 if l[1] > 0.0 else 0.0), l[0] - 0.5)
		# beside and under a stair that is higher than a step you stop at its side
		for a: float in WAYS:
			var s := on_way(a, q.x, q.y)
			if absf(s.x) >= half(a) + 0.35: continue
			for t: Array in STAIRS:
				if s.y <= t[0] or s.y >= t[1] or lerpf(t[2], t[3], (s.y - t[0]) / (t[1] - t[0])) < l[2] + STEP: continue
				q = mid + Vector2((half(a) + 0.36) * (1.0 if s.x >= 0.0 else -1.0), s.y).rotated(-a)
		spots.append(Vector3(q.x, l[2], q.y))
	var s := Vector2(SQUARE.x, SQUARE.z)
	var q := s + (at - s).limit_length(WIDE - 0.6)
	spots.append(Vector3(q.x, SQUARE.y, q.y))
	for r: Rect2 in [Rect2(-5.5, -1.0, 11.0, 24.0), Rect2(-5.5, SQUARE.z + WIDE - 3.0, 11.0, SOUTH - SQUARE.z - WIDE + 3.0)]:
		q = at.clamp(r.position, r.end)
		spots.append(Vector3(q.x, SQUARE.y, q.y))
	return spots
