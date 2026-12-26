extends SceneTree
## Works out the way through every place of the journey, from its start to its goal, and writes it to action/ways.gd: a point every few metres, in the place's own measure.
## Monsters roam along it and the map can draw it. Run it again after check/ground.gd changed a place, from the repository root:
##   godot --headless --path godot --script action/check/ways.gd

const Places := preload("res://action/places.gd")
const EVERY := 5.0

func _init() -> void:
	var out := "extends RefCounted\n## The way through each place of the journey, made by check/ways.gd. Do not change it by hand.\n\nconst ALL := {\n"
	for key: String in Places.ALL.keys() + Places.APART.keys():
		var about: Dictionary = Places.of(key)
		var f = load("res://action/ground/%s.res" % key)
		var at: Vector3 = about.start
		var w := []
		for l in about.get("links", []):
			w += _way(f, at, l[0])
			at = l[1]
		w += _way(f, at, about.goal)
		var few := []
		for p in w: if few.is_empty() or p.distance_to(few[-1]) >= EVERY: few.append(p)
		if w and few[-1] != w[-1]: few.append(w[-1])
		print("%s: %d points" % [key, few.size()])
		out += "\t\"%s\": [%s],\n" % [key, ", ".join(few.map(func(p): return "Vector3(%.1f, %.1f, %.1f)" % [p.x, p.y, p.z]))]
	var file := FileAccess.open("res://action/ways.gd", FileAccess.WRITE)
	file.store_string(out + "}\n")
	file.close()
	quit()

## The shortest way over the cells of the ground. Empty when there is none.
static func _way(f, from: Vector3, to: Vector3) -> Array:
	var a: Vector3 = f.stand(from)
	a.x = f.corner.x + (floorf((a.x - f.corner.x) / f.cell) + 0.5) * f.cell
	a.z = f.corner.y + (floorf((a.z - f.corner.y) / f.cell) + 0.5) * f.cell
	var b: Vector3 = f.stand(to)
	var key := func(p: Vector3) -> Vector3i: return Vector3i(floori((p.x - f.corner.x) / f.cell), roundi(p.y * 2.0), floori((p.z - f.corner.y) / f.cell))
	var came := {key.call(a): true}
	var from_ := {}
	var edge := [a]
	var i := 0
	while i < edge.size():
		var p: Vector3 = edge[i]
		i += 1
		if Vector2(p.x - b.x, p.z - b.z).length() < 1.0 and absf(p.y - b.y) < 1.5:
			var out := [p]
			while from_.has(key.call(p)):
				p = from_[key.call(p)]
				out.push_front(p)
			return out
		for s in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var q: Vector3 = p + s * f.cell
			var y: float = f.level(f._at(q), p.y)
			if is_nan(y): continue
			q.y = y
			var c: Vector3i = key.call(q)
			if came.has(c): continue
			came[c] = true
			from_[c] = p
			edge.append(q)
	return []
