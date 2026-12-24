// The courtyards of the castle, in the castle's own metres: slabs on the ways, lawn between them, and a star of dark and light stone before the great hall.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform bool inside = false;      // the polished floor of the hall
varying vec3 o;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = o.xz, mid = vec2(0.0, o.y < 9.0 ? -5.0 : -10.0); float r = length(p - mid), way = 9.0;
	if (o.y < 9.0) { way = max(5.0 - abs(p.x), 43.8 - r); if (length(p) > 53.0) { way = -9.0; if (abs(p.x) < 4.6) { way = 9.0; } } } else if (o.y < 27.0) { way = max(max(31.0 - r, 3.5 - abs(p.x)), r - 35.6); }
	vec2 g = p / 0.95; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 id = floor(g), f = fract(g); float gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), wide = fwidth(g.y);
	vec3 slab = mix(vec3(0.42, 0.38, 0.52), vec3(0.54, 0.48, 0.60), h(id)); vec3 seam = vec3(0.27, 0.23, 0.38);
	if (o.y > 27.0 && !inside) { vec2 q = p - vec2(0.0, 12.0); float a = atan(q.x, q.y), l = length(q), star = 1.6 + 2.6 * abs(fract(a / 6.28318 * 8.0) - 0.5) * 2.0; if (l < star) { slab = vec3(0.82, 0.62, 0.30); } }
	if (inside) { g = vec2(p.x + p.y, p.x - p.y) / 1.5; id = floor(g); f = fract(g); gap = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)); wide = fwidth(g.y); slab = mix(vec3(0.20, 0.16, 0.32), vec3(0.36, 0.30, 0.50), mod(id.x + id.y, 2.0)); seam = vec3(0.72, 0.52, 0.26); }
	vec3 stone = mix(mix(seam, slab, smoothstep(0.025, 0.035 + wide, gap)), slab, smoothstep(0.1, 0.35, wide));
	float n = n2(w.xz * 0.45) * 0.65 + n2(w.xz * 1.9) * 0.35; vec3 lawn = mix(vec3(0.20, 0.36, 0.26), vec3(0.28, 0.46, 0.28), step(0.48, n));
	vec3 c = mix(lawn, stone, inside ? 1.0 : step(0.0, way)); if (!inside && abs(way) < 0.16) { c = vec3(0.62, 0.55, 0.68); }
	ALBEDO = c; EMISSION = c * vec3(0.62, 0.58, 0.84) * (inside ? 1.15 : 1.0);
	if (inside) { float shine = step(0.60, n2(vec2(w.x * 0.35, w.z * 0.06))) * step(0.5, n2(w.xz * vec2(1.3, 0.15))); EMISSION += vec3(0.95, 0.62, 0.30) * shine * 0.10; }
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { if (!inside) { DIFFUSE_LIGHT += vec3(0.62, 0.56, 0.42) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(w) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; } }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
