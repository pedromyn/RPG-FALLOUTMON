// Finds where you can stand in a place: turns all its triangles into columns of solid stuff, and keeps the floors that somebody can walk to from a start.
//   ground <in> <out>          Both are written and read by godot/action/check/ground.gd, which says how to run it.
// In:  float cell, x0, z0; int32 w, d; float sx, sy, sz (the start); int32 meshes; for each: int32 triangles, 9 floats each; int32 groups; for each: int32 mesh, int32 kind (0 solid, 1 water: you can not stand on it), int32 copies, 12 floats each (three columns of the basis, origin).
// Out: int32 w * d + 1 first floor of each cell; float height of each floor; uint8 w * d how high the wall in a cell is, in half metres from `low` (0: none); float low
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <thread>
#include <vector>
struct Span { float lo, hi; uint8_t wet; };
struct V { float x, y, z; };
static const float ROOM = 1.7f, STEP = 0.5f, GLUE = 0.06f;
template <class T> T get(FILE *f) { T v; if (fread(&v, sizeof v, 1, f) != 1) exit(2); return v; }
static int cut(const V *in, int n, V *out, int axis, float at, float sign) {      // the part of a polygon on one side of a plane
	int m = 0;
	for (int i = 0; i < n; i++) {
		const V &a = in[i], &b = in[(i + 1) % n]; float da = sign * ((axis ? a.z : a.x) - at), db = sign * ((axis ? b.z : b.x) - at);
		if (da >= 0) out[m++] = a;
		if ((da >= 0) != (db >= 0)) { float t = da / (da - db); out[m++] = {a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t}; }
	}
	return m;
}
int main(int argc, char **argv) {
	FILE *f = fopen(argv[1], "rb"); if (argc < 3 || !f) return 1;
	float cell = get<float>(f), x0 = get<float>(f), z0 = get<float>(f); int w = get<int32_t>(f), d = get<int32_t>(f); V start = get<V>(f);
	std::vector<std::vector<V>> meshes(get<int32_t>(f));
	for (auto &m : meshes) { m.resize(3 * (size_t)get<int32_t>(f)); if (m.size() && fread(m.data(), sizeof(V), m.size(), f) != m.size()) return 2; }
	struct Copy { int mesh; uint8_t wet; float t[12]; }; std::vector<Copy> copies; int groups = get<int32_t>(f);
	for (int g = 0; g < groups; g++) { int mesh = get<int32_t>(f), kind = get<int32_t>(f), n = get<int32_t>(f); while (n--) { Copy c; c.mesh = mesh; c.wet = kind; if (fread(c.t, 4, 12, f) != 12) return 2; copies.push_back(c); } }
	fclose(f);
	std::vector<std::vector<Span>> cols((size_t)w * d); int many = std::max(1u, std::min(8u, std::thread::hardware_concurrency()));
	auto work = [&](int part) {                                                    // each thread fills its own rows
		int r0 = (long)d * part / many, r1 = (long)d * (part + 1) / many;
		for (auto &c : copies) {
			const float *t = c.t;
			for (size_t k = 0; k + 2 < meshes[c.mesh].size(); k += 3) {
				V p[3]; for (int i = 0; i < 3; i++) { V v = meshes[c.mesh][k + i]; p[i] = {(t[0] * v.x + t[3] * v.y + t[6] * v.z + t[9] - x0) / cell, t[1] * v.x + t[4] * v.y + t[7] * v.z + t[10], (t[2] * v.x + t[5] * v.y + t[8] * v.z + t[11] - z0) / cell}; }
				float a = std::min({p[0].z, p[1].z, p[2].z}), b = std::max({p[0].z, p[1].z, p[2].z}), l = std::min({p[0].x, p[1].x, p[2].x}), r = std::max({p[0].x, p[1].x, p[2].x});
				if (!(b >= r0 && a < r1 && r >= 0 && l < w)) continue;
				int za = std::max(r0, (int)floorf(a)), zb = std::min(r1 - 1, (int)floorf(b));
				for (int z = za; z <= zb; z++) {
					V q[8], s[8]; int n = cut(p, 3, q, 1, z, 1); if (n < 1) continue; n = cut(q, n, s, 1, z + 1, -1); if (n < 1) continue;
					float sl = 1e9, sr = -1e9; for (int i = 0; i < n; i++) sl = std::min(sl, s[i].x), sr = std::max(sr, s[i].x);
					int xa = std::max(0, (int)floorf(sl)), xb = std::min(w - 1, (int)floorf(sr));
					for (int x = xa; x <= xb; x++) {
						V u[10], v[12]; int m = cut(s, n, u, 0, x, 1); if (m < 1) continue; m = cut(u, m, v, 0, x + 1, -1); if (m < 1) continue;
						Span sp{1e9, -1e9, c.wet}; for (int i = 0; i < m; i++) sp.lo = std::min(sp.lo, v[i].y), sp.hi = std::max(sp.hi, v[i].y);
						auto &col = cols[(size_t)z * w + x]; bool done = false;
						for (auto &o : col) if (o.wet == sp.wet && sp.lo >= o.lo && sp.hi <= o.hi) { done = true; break; }
						if (done) continue;
						for (size_t i = 0; i < col.size();) if (col[i].wet == sp.wet && col[i].lo <= sp.hi + GLUE && col[i].hi >= sp.lo - GLUE) { sp.lo = std::min(sp.lo, col[i].lo); sp.hi = std::max(sp.hi, col[i].hi); col[i] = col.back(); col.pop_back(); } else i++;
						col.push_back(sp);
					}
				}
			}
		}
	};
	std::vector<std::thread> crew; for (int i = 0; i < many; i++) crew.emplace_back(work, i); for (auto &t : crew) t.join();
	std::vector<int32_t> first((size_t)w * d + 1); std::vector<float> high; std::vector<uint8_t> ok;
	for (size_t i = 0; i < cols.size(); i++) {
		auto &c = cols[i]; std::sort(c.begin(), c.end(), [](const Span &a, const Span &b) { return a.hi < b.hi; }); first[i] = high.size();
		for (size_t k = 0; k < c.size(); k++) { if (c[k].wet) continue; float roof = 1e9; for (size_t j = 0; j < c.size(); j++) if (j != k && c[j].hi > c[k].hi) roof = std::min(roof, c[j].wet ? std::max(c[j].lo, c[k].hi) : c[j].lo); if (roof - c[k].hi >= ROOM) high.push_back(c[k].hi); }
	}
	first.back() = high.size(); ok.assign(high.size(), 1);
	auto beside = [&](int x, int z, float y) -> int { if (x < 0 || z < 0 || x >= w || z >= d) return -1; size_t i = (size_t)z * w + x; int best = -1; for (int k = first[i]; k < first[i + 1]; k++) if (fabsf(high[k] - y) <= STEP && (best < 0 || fabsf(high[k] - y) < fabsf(high[best] - y))) best = k; return best; };
	for (int z = 0; z < d; z++) for (int x = 0; x < w; x++) for (int k = first[(size_t)z * w + x]; k < first[(size_t)z * w + x + 1]; k++)      // a body is wider than a cell
		for (int a = -1; a <= 1 && ok[k]; a++) for (int b = -1; b <= 1; b++) if (beside(x + a, z + b, high[k] ) < 0) { bool far = a && b && beside(x + a, z, high[k]) >= 0 && beside(x, z + b, high[k]) >= 0; if (!far) { ok[k] = 0; break; } }
	std::vector<uint8_t> seen(high.size(), 0); struct At { int x, z, k; }; std::vector<At> todo; int cx = (start.x - x0) / cell, cz = (start.z - z0) / cell; float near = 1e9; At from{-1, 0, 0};
	for (int z = std::max(0, cz - 10); z <= std::min(d - 1, cz + 10); z++) for (int x = std::max(0, cx - 10); x <= std::min(w - 1, cx + 10); x++) for (int k = first[(size_t)z * w + x]; k < first[(size_t)z * w + x + 1]; k++) if (ok[k]) { float g = hypotf(x - cx, z - cz) * cell + 2 * fabsf(high[k] - start.y); if (g < near) near = g, from = {x, z, k}; }
	if (from.x < 0) { fprintf(stderr, "nowhere to stand at the start\n"); return 3; }
	todo.push_back(from); seen[from.k] = 1; long count = 0;
	while (!todo.empty()) { At p = todo.back(); todo.pop_back(); count++; for (int s = 0; s < 4; s++) { int x = p.x + (s == 0) - (s == 1), z = p.z + (s == 2) - (s == 3), k = beside(x, z, high[p.k]); if (k >= 0 && ok[k] && !seen[k]) { seen[k] = 1; todo.push_back({x, z, k}); } } }
	std::vector<int32_t> out((size_t)w * d + 1); std::vector<float> floors; std::vector<uint8_t> wall((size_t)w * d, 0); float low = 1e9; for (size_t k = 0; k < high.size(); k++) if (seen[k]) low = std::min(low, high[k]);
	low -= 1.0f;
	for (size_t i = 0; i < cols.size(); i++) {
		out[i] = floors.size(); for (int k = first[i]; k < first[i + 1]; k++) if (seen[k]) floors.push_back(high[k]);
		if (out[i] != (int)floors.size()) continue;
		float top = -1e9; for (auto &s : cols[i]) if (!s.wet && (top < -1e8 || s.lo < top + 1.2f)) top = std::max(top, s.hi);
		if (top > low) wall[i] = (uint8_t)std::min(255.0f, ceilf((top - low) * 2));
	}
	out.back() = floors.size(); f = fopen(argv[2], "wb"); fwrite(out.data(), 4, out.size(), f); fwrite(floors.data(), 4, floors.size(), f); fwrite(wall.data(), 1, wall.size(), f); fwrite(&low, 4, 1, f); fclose(f);
	printf("%zu copies, %ld places to stand, %.0f square metres\n", copies.size(), count, count * cell * cell); return 0;
}
