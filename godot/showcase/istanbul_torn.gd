extends "res://showcase/istanbul.gd"
## The city as the second aspect leaves it: its hands in both banks, houses thrown about, cracks that glow.
const HANDS := [Vector2(43, 27), Vector2(-43, 27)]
func near(x: float, z: float) -> float:
	return minf(Vector2(x, z).distance_to(HANDS[0]), Vector2(x, z).distance_to(HANDS[1]))
func ground(x: float, z: float) -> float:
	var y := super.ground(x, z)
	if y < 2.5: return y
	var d := near(x, z)
	y = lerpf(y, 3.0, smoothstep(33.0, 22.0, d))
	return y + 1.8 * smoothstep(6.0, 0.0, absf(d - 25.0)) * (0.5 + 0.5 * sin(x * 0.9) * sin(z * 0.8)) if z < SHORE - 2.0 and absf(x) > 27.0 else y
func gone(p: Vector3) -> bool: return p.y < 75.0 and (near(p.x, p.z) < 24.0 and p.y < 30.0 or absf(p.x) < 30.0 and p.z > -14.0 and p.z < 40.0)
func _hold(key: String, mat: Material, at: Transform3D) -> void:
	if key != "cube" and gone(at.origin): return
	super._hold(key, mat, at)
func _house(kind: String, at: Vector3, lean: Vector3, n: int, tip := 0.0) -> void:
	var d := near(at.x, at.z)
	if d < 23.0:
		if n % 3 == 0:                                   # thrown up by the blow
			var s := signf(at.x); var q := Vector3(at.x + s * 26.0, 22.0 + 9.0 * fmod(n * 0.37, 3.0), at.z - 16.0 + 7.0 * sin(n * 2.0))
			if near(q.x, q.z) >= 24.0 or q.y > 30.0: super._house(kind, q, Vector3(sin(n * 3.1), n, sin(n * 1.7)) * 0.7, n, 0.5 * sin(n * 5.0))
		return
	if d < 38.0: tip += 0.32 * smoothstep(38.0, 24.0, d) * -signf(at.x) * (1.0 + 0.4 * sin(n * 2.0))
	super._house(kind, at + Vector3(0, -1.2 if d < 38.0 else 0.0, 0), lean, n, tip)
func _bridges() -> void:
	super._bridges()
	if not parts.has("cube"): parts["cube"] = BoxMesh.new()
	var dark := Looks.toon({"tint": Color("2a1c44"), "shade": Color(0.6, 0.5, 0.8)})
	var lit := Looks.shader("glow.gdshader", {"tint": Color("8cff4a"), "power": 1.5})
	var rock := _c("7a5474", Color(0.50, 0.42, 0.72)); var night := _c("3c3a5c", Color(0.46, 0.44, 0.78))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for h: Vector2 in HANDS:
		for i in 13:
			var a := i * TAU / 13.0 + rng.randf_range(-0.15, 0.15)
			var r := 9.0; var pts: Array = []
			var far := rng.randf_range(38.0, 66.0)
			while r < far:
				a += rng.randf_range(-0.16, 0.16)
				pts.append(h + Vector2(cos(a), sin(a)) * r)
				r += 2.6
			for k in 2:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for j in pts.size() - 1:
					if minf(absf(pts[j].x), absf(pts[j + 1].x)) < 27.5 or pts[j].y > 41.0 or pts[j + 1].y > 41.0: continue
					var q: Array = []
					for u in 2:
						var p: Vector2 = pts[j + u]
						var way: Vector2 = (pts[mini(j + u + 1, pts.size() - 1)] - pts[maxi(j + u - 1, 0)]).normalized().orthogonal()
						var w := (1.5 if k == 0 else 0.65) * (1.0 - float(j + u) / pts.size())
						for m in [-1.0, 1.0]: var c: Vector2 = p + way * w * m; q.append(Vector3(c.x, ground(c.x, c.y) + 0.55 + 0.12 * k, c.y))
					for v in [0, 1, 2, 1, 3, 2]: st.set_normal(Vector3.UP); st.add_vertex(q[v])
				var mi := MeshInstance3D.new()
				mi.mesh = st.commit()
				var mat: ShaderMaterial = dark if k == 0 else lit
				mi.material_override = mat
				mi.layers = 2 if h.x > 0.0 else 1          # each bank has its own light
				add_child(mi)
		for i in 90:
			var a := rng.randf() * TAU; var r := rng.randf_range(12.0, 32.0); var p := h + Vector2(cos(a), sin(a)) * r
			if absf(p.x) < 27.5 or p.y > 42.0 or p.distance_to(Vector2(-61, 38)) < 11.0: continue
			var s := rng.randf_range(0.5, 2.6); var up := rng.randf_range(0.0, 1.0)
			_hold("cube", night if h.x > 0.0 else rock, Transform3D(Basis.from_euler(Vector3(rng.randf() * 6, rng.randf() * 6, rng.randf() * 6)) * Basis.from_scale(Vector3(s, s * 0.7, s * 1.2)), Vector3(p.x, ground(p.x, p.y) + s * 0.3 + (up * 26.0 if up > 0.55 else 0.0), p.y)))
