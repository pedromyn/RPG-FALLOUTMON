// Finds where you can stand in a place: turns all its triangles into columns of solid stuff, and keeps the floors that somebody can walk to from a start.
//   ground <in> <out>          Both are written and read by godot/action/check/ground.gd, which says how to run it.
// In:  float cell, x0, z0; int32 w, d; int32 how many starts, 3 floats for each; int32 points of the way and 3 floats for each (where it has holes or steps, a bridge is laid); int32 meshes; for each: int32 triangles, 9 floats each; int32 groups; for each: int32 mesh, int32 kind (0 solid, 1 water: you can not stand on it), int32 copies, 12 floats each (three columns of the basis, origin).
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
	float cell = get<float>(f), x0 = get<float>(f), z0 = get<float>(f); int w = get<int32_t>(f), d = get<int32_t>(f); std::vector<V> starts(get<int32_t>(f)); for (auto &v : starts) v = get<V>(f); std::vector<V> way(get<int32_t>(f)); for (auto &v : way) v = get<V>(f);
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
	// the way: where nobody could walk along it, a bridge
	struct Bridge { V a, b; }; std::vector<Bridge> bridges; const float HALF = 1.1f;
	auto cell_of = [&](float x, float z) -> long { int a = floorf((x - x0) / cell), b = floorf((z - z0) / cell); return a < 0 || b < 0 || a >= w || b >= d ? -1 : (long)b * w + a; };
	auto foot = [&](const V &p, bool firm) -> float { long i = cell_of(p.x, p.z); float best = NAN; if (i >= 0) for (int k = first[i]; k < first[i + 1]; k++) if ((ok[k] || !firm) && fabsf(high[k] - p.y) < 1.8f && (std::isnan(best) || fabsf(high[k] - p.y) < fabsf(best - p.y))) best = high[k]; return best; };
	std::vector<std::pair<long, float>> laid; float last = NAN;      // the floor you came along on, before any other that is nearer to the line
	auto along = [&](size_t i) -> float { if (!std::isnan(last)) { V p = way[i]; p.y = last; float y = foot(p, true); if (!std::isnan(y) && fabsf(y - last) <= STEP) return y; } return foot(way[i], true); };
	std::vector<float> tall(way.size(), NAN); std::vector<uint8_t> lay(way.size(), 0);      // how high the way is at each point, and where it is laid anew
	for (size_t i = 1; i < way.size(); i++) {
		float from = along(i - 1); last = from; if (std::isnan(from)) continue; tall[i - 1] = from;
		float next = along(i); if (!std::isnan(next) && fabsf(next - from) <= STEP) continue;
		size_t j = way.size(); float rise = 0;      // the nearest floor that a gentle slope leads to, or else a steeper one
		for (float steep : {0.6f, 0.8f, 1.0f, 1.2f}) {
			for (size_t k = i; k < way.size() && k < i + (steep < 1.1f ? 20 : 200) && j == way.size(); k++) { float y = foot(way[k], true), run = hypotf(way[k].x - way[i - 1].x, way[k].z - way[i - 1].z); if (!std::isnan(y) && fabsf(y - from) < steep * run + 0.1f && (k + 2 >= way.size() || !std::isnan(foot(way[k + 2], true)))) { rise = y - from; j = k; } }
			if (j < way.size()) break;
		}
		if (j == way.size()) { printf("the way breaks off at (%.1f, %.1f, %.1f)\n", way[i].x, way[i].y, way[i].z); break; }
		size_t e = std::min(j + 1, way.size() - 1), s0 = i >= 2 ? i - 2 : 0; bool hole = false; float run = 0, gone = 0;
		for (size_t k = i; k <= j; k++) run += hypotf(way[k].x - way[k - 1].x, way[k].z - way[k - 1].z);
		for (size_t k = i; k <= j; k++) { gone += hypotf(way[k].x - way[k - 1].x, way[k].z - way[k - 1].z); tall[k] = from + rise * gone / std::max(run, 0.01f); if (k < j) { V p = way[k]; p.y = tall[k]; float y = foot(p, false); if (std::isnan(y) || fabsf(y - tall[k]) > 0.5f) hole = true; } }
		if (std::isnan(tall[s0])) tall[s0] = from; if (std::isnan(tall[e])) { V p = way[e]; p.y = tall[j]; float y = foot(p, true); tall[e] = std::isnan(y) || fabsf(y - tall[j]) > STEP ? tall[j] : y; }
		for (size_t k = s0; k < e; k++) lay[k] = 1;
		if (hole) bridges.push_back({{way[s0].x, from, way[s0].z}, {way[e].x, from + rise, way[e].z}});
		i = j; last = from + rise;
	}
	for (size_t i = 0; i + 1 < way.size(); i++) if (lay[i] && !std::isnan(tall[i]) && !std::isnan(tall[i + 1])) {
		float dx = way[i + 1].x - way[i].x, dz = way[i + 1].z - way[i].z, run = hypotf(dx, dz); if (run < 0.01f || run > 2.0f) continue;
		for (float a = 0; a <= run; a += cell * 0.4f) for (float b = -HALF; b <= HALF; b += cell * 0.4f) { long c = cell_of(way[i].x + (dx * a - dz * b) / run, way[i].z + (dz * a + dx * b) / run); if (c >= 0) laid.push_back({c, tall[i] + (tall[i + 1] - tall[i]) * a / run}); }
	}
	if (laid.size()) {      // the bridges become floors of their cells; what was there at about that height is gone
		std::sort(laid.begin(), laid.end()); std::vector<int32_t> f2(first.size()); std::vector<float> h2; std::vector<uint8_t> o2; size_t n = 0;
		for (size_t i = 0; i + 1 < first.size(); i++) {
			f2[i] = h2.size(); std::vector<std::pair<float, uint8_t>> all; size_t k = first[i], end = first[i + 1];
			std::vector<float> mine; while (n < laid.size() && laid[n].first == (long)i) {      // where two bridges meet, the middle; one may also pass over another
				float sum = 0, top = laid[n].second; int many = 0; for (; n < laid.size() && laid[n].first == (long)i && laid[n].second - top < ROOM; n++, many++) sum += laid[n].second;
				mine.push_back(sum / many);
			}
			for (; k < end; k++) { bool gone = false; for (float y : mine) if (fabsf(high[k] - y) < ROOM) gone = true; if (!gone) all.push_back({high[k], ok[k]}); }
			for (float y : mine) all.push_back({y, 1});
			std::sort(all.begin(), all.end()); for (auto &a : all) { h2.push_back(a.first); o2.push_back(a.second); }
		}
		f2.back() = h2.size(); first = f2; high = h2; ok = o2;
	}
	std::vector<uint8_t> seen(high.size(), 0); struct At { int x, z, k; }; std::vector<At> todo; long count = 0;
	for (auto &start : starts) {
		int cx = (start.x - x0) / cell, cz = (start.z - z0) / cell; float near = 1e9; At from{-1, 0, 0};
		for (int z = std::max(0, cz - 10); z <= std::min(d - 1, cz + 10); z++) for (int x = std::max(0, cx - 10); x <= std::min(w - 1, cx + 10); x++) for (int k = first[(size_t)z * w + x]; k < first[(size_t)z * w + x + 1]; k++) if (ok[k]) { float g = hypotf(x - cx, z - cz) * cell + 2 * fabsf(high[k] - start.y); if (g < near) near = g, from = {x, z, k}; }
		if (from.x < 0) { fprintf(stderr, "nowhere to stand at the start (%.1f, %.1f, %.1f)\n", start.x, start.y, start.z); return 3; }
		if (!seen[from.k]) { todo.push_back(from); seen[from.k] = 1; }
	}
	while (!todo.empty()) {
		At p = todo.back(); todo.pop_back(); count++;
		for (int s = 0; s < 9; s++) {
			int a = s % 3 - 1, b = s / 3 - 1, k = beside(p.x + a, p.z + b, high[p.k]); if (k < 0 || !ok[k] || seen[k]) continue;
			if (a && b) {      // over a corner only with something beside it, or nobody gets through
				int m = beside(p.x + a, p.z, high[p.k]), n = beside(p.x, p.z + b, high[p.k]); auto level = [&](int f) { return f >= 0 && fabsf(high[f] - high[p.k]) < 0.3f && fabsf(high[f] - high[k]) < 0.3f; };
				if (!(m >= 0 && ok[m]) && !(n >= 0 && ok[n])) { if (level(m)) { ok[m] = seen[m] = 1; todo.push_back({p.x + a, p.z, m}); } else if (level(n)) { ok[n] = seen[n] = 1; todo.push_back({p.x, p.z + b, n}); } else continue; }
			}
			seen[k] = 1; todo.push_back({p.x + a, p.z + b, k});
		}
	}
	// more arguments, three at a time (x y z): says what lies in the column there, to see why a way ends. + you get there, o you could stand, - too narrow
	for (int a = 3; a + 2 < argc; a += 3) { float x = atof(argv[a]), y = atof(argv[a + 1]), z = atof(argv[a + 2]); size_t i = (size_t)((z - z0) / cell) * w + (size_t)((x - x0) / cell); printf("%.1f %.1f %.1f:", x, y, z); for (int k = first[i]; k < first[i + 1]; k++) if (fabsf(high[k] - y) < 8) printf(" %.2f%c", high[k], seen[k] ? '+' : ok[k] ? 'o' : '-'); printf(" |"); for (auto &c : cols[i]) if (fabsf(c.hi - y) < 8) printf(" %.1f..%.1f%s", c.lo, c.hi, c.wet ? "~" : ""); printf("\n"); }
	std::vector<int32_t> out((size_t)w * d + 1); std::vector<float> floors; std::vector<uint8_t> wall((size_t)w * d, 0); float low = 1e9; for (size_t k = 0; k < high.size(); k++) if (seen[k]) low = std::min(low, high[k]);
	low -= 1.0f;
	for (size_t i = 0; i < cols.size(); i++) {
		out[i] = floors.size(); for (int k = first[i]; k < first[i + 1]; k++) if (seen[k]) floors.push_back(high[k]);
		if (out[i] != (int)floors.size()) continue;
		float top = -1e9; for (auto &s : cols[i]) if (!s.wet && (top < -1e8 || s.lo < top + 1.2f)) top = std::max(top, s.hi);
		if (top > low) wall[i] = (uint8_t)std::min(255.0f, ceilf((top - low) * 2));
	}
	out.back() = floors.size(); f = fopen(argv[2], "wb"); fwrite(out.data(), 4, out.size(), f); fwrite(floors.data(), 4, floors.size(), f); fwrite(wall.data(), 1, wall.size(), f); fwrite(&low, 4, 1, f); for (auto &b : bridges) fwrite(&b, sizeof b, 1, f); int32_t nb = bridges.size(); fwrite(&nb, 4, 1, f); fclose(f);
	for (auto &b : bridges) printf("bridge (%.1f, %.1f, %.1f) to (%.1f, %.1f, %.1f)\n", b.a.x, b.a.y, b.a.z, b.b.x, b.b.y, b.b.z);
	printf("%zu copies, %ld places to stand, %.0f square metres\n", copies.size(), count, count * cell * cell); return 0;
}
