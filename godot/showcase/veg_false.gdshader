// The ground of the false city in the sky: streets of light, torn at the edge and flickering like a picture that is badly held.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = VERTEX; }
void fragment() {
	float r = length(w.xz), n = n2(w.xz * 0.04) * 0.6 + n2(w.xz * 0.13) * 0.4, rim = 158.0 - 60.0 * n - r; if (rim < 0.0) { discard; }
	vec2 g = abs(fract(w.xz / vec2(26.0, 30.0)) - 0.5) * vec2(26.0, 30.0); vec3 c = mix(vec3(0.10, 0.05, 0.22), vec3(0.17, 0.08, 0.32), step(0.5, n2(w.xz * 0.3))); float way = step(min(g.x, g.y), 1.6); c = mix(c, mix(vec3(1.0, 0.30, 0.62), vec3(0.25, 0.80, 1.0), step(g.x, g.y)), way * step(0.35, fract((g.x > g.y ? w.x : w.z) * 0.25 + TIME * 0.4))); c = mix(c, vec3(0.95, 0.72, 0.30) * 0.9, step(abs(w.x), 13.0) * step(0.93, fract(abs(w.x) / 6.4)));
	c = mix(c, vec3(1.0, 0.45, 0.85) * 1.3, step(rim, 1.8)); ALBEDO = c * (0.92 + 0.08 * step(0.5, fract(w.z * 0.2 + TIME)));
}
