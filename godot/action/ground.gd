extends Resource
## Where you can stand in a place: a net of cells, each with the heights of its floors. Made by check/ground.gd from what the place looks like, so what you see is what you walk on.

const STEP := 0.62           # what you can step up or down
@export var cell := 0.4
@export var corner := Vector2.ZERO           # x and z of the first cell
@export var wide := 0
@export var deep := 0
@export var first := PackedInt32Array()      # which floors belong to a cell: from here to where the next cell's begin
@export var floors := PackedFloat32Array()
@export var walls := PackedByteArray()       # how high what stands in a cell is, in half metres above `low`. 0: nothing, or you can stand there
@export var low := 0.0
@export var bridges := PackedVector3Array()   # two by two: from here to there a bridge was laid, where the way had a hole
static var rings := []                       # the cells around one, the nearest first

func _at(p: Vector3) -> int:
	var x := floori((p.x - corner.x) / cell)
	var z := floori((p.z - corner.y) / cell)
	return -1 if x < 0 or z < 0 or x >= wide or z >= deep else z * wide + x

## The floor of a cell that is nearest to a height, or NAN when none is within `far`.
func level(i: int, y: float, far := STEP) -> float:
	var best := NAN
	if i < 0: return best
	for k in range(first[i], first[i + 1]):
		var gap := absf(floors[k] - y)
		if gap <= far:
			far = gap
			best = floors[k]
	return best

## The floor under a place, smooth from cell to cell.
func height(p: Vector3, far := STEP) -> float:
	var here := level(_at(p), p.y, far)
	if is_nan(here): return here
	var u := (p.x - corner.x) / cell - 0.5
	var v := (p.z - corner.y) / cell - 0.5
	var x := floori(u)
	var z := floori(v)
	u -= x
	v -= z
	var sum := 0.0
	for k in 4:
		var a := x + (k & 1)
		var b := z + (k >> 1)
		var y := level(b * wide + a, here) if a >= 0 and b >= 0 and a < wide and b < deep else NAN
		sum += (here if is_nan(y) else y) * (u if k & 1 else 1.0 - u) * (v if k >> 1 else 1.0 - v)
	return sum

## The nearest place to stand, at about the height you are at.
func stand(p: Vector3) -> Vector3:
	var y := height(p)
	if not is_nan(y): return Vector3(p.x, y, p.z)
	if rings.is_empty():
		for a in range(-5, 6): for b in range(-5, 6): if a or b: rings.append(Vector2i(a, b))
		rings.sort_custom(func(m, n): return m.length_squared() < n.length_squared())
	var x := floori((p.x - corner.x) / cell)
	var z := floori((p.z - corner.y) / cell)
	var best := p
	var gap := INF
	for r: Vector2i in rings:
		if (r.length() - 1.5) * cell > gap: break
		var a := x + r.x
		var b := z + r.y
		if a < 0 or b < 0 or a >= wide or b >= deep: continue
		var h := level(b * wide + a, p.y)
		if is_nan(h): continue
		var q := Vector2(clampf(p.x, corner.x + a * cell + 0.01, corner.x + (a + 1) * cell - 0.01), clampf(p.z, corner.y + b * cell + 0.01, corner.y + (b + 1) * cell - 0.01))
		var d := q.distance_to(Vector2(p.x, p.z))
		if d < gap:
			gap = d
			best = Vector3(q.x, h, q.y)
	if gap == INF: return search(p)
	best.y = height(best)
	return best

## The same from far away: any floor, in ever wider squares. Slow; for putting things down.
func search(p: Vector3) -> Vector3:
	var x := clampi(floori((p.x - corner.x) / cell), 0, wide - 1)
	var z := clampi(floori((p.z - corner.y) / cell), 0, deep - 1)
	var best := p
	var gap := INF
	for r in maxi(wide, deep):
		if r * cell > gap: break
		for b in range(maxi(z - r, 0), mini(z + r, deep - 1) + 1):
			for a in range(maxi(x - r, 0), mini(x + r, wide - 1) + 1) if absi(b - z) == r else [x - r, x + r]:
				if a < 0 or a >= wide: continue
				var h := level(b * wide + a, p.y, 400.0)
				if is_nan(h): continue
				var d := Vector2(a - x, b - z).length() * cell + absf(h - p.y)
				if d < gap:
					gap = d
					best = Vector3(corner.x + (a + 0.5) * cell, h, corner.y + (b + 0.5) * cell)
	return best

func solid(p: Vector3, margin := 0.0) -> bool:
	var i := _at(p)
	return i >= 0 and walls[i] > 0 and p.y < low + walls[i] * 0.5 + margin
