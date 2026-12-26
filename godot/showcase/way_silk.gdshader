// The northern lights, which are cloth: light at the beginning, painted silk at the end. UV.x goes across, UV.y along in metres.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float wide = 10.0;
uniform float t0 = 0.0;            // where it begins to turn into silk, and where it is only silk, in metres along it
uniform float t1 = 1.0;
uniform vec3 one : source_color = vec3(0.20, 0.90, 0.62);
uniform vec3 two : source_color = vec3(0.56, 0.30, 0.95);
uniform vec3 silk : source_color = vec3(0.80, 0.18, 0.24);
uniform vec3 gold : source_color = vec3(1.0, 0.80, 0.42);
uniform float dim = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seig(vec2 p) {                                              // waves of overlapping rings
	float best = 0.0; for (int k = 1; k >= -1; k--) { float row = floor(p.y * 2.0) + float(k); vec2 q = vec2(p.x + 0.5 * mod(row, 2.0), p.y - row * 0.5); q.x = fract(q.x) - 0.5; float r = length(q); if (r < 0.52 && q.y > -0.02) { best = step(0.40, r) + step(0.22, r) * step(r, 0.30) + step(r, 0.12); } } return clamp(best, 0.0, 1.0);
}
void fragment() {
	vec2 m = vec2((UV.x - 0.5) * wide, UV.y); float side = 1.0 - abs(UV.x - 0.5) * 2.0;
	float ray = n2(vec2(m.x * 1.1 + 0.4 * sin(m.y * 0.10 + TIME * 0.4), m.y * 0.035 + TIME * 0.10)); vec3 a = mix(two, one, smoothstep(0.30, 0.62, ray + 0.25 * sin(m.y * 0.05))); a = mix(a, vec3(0.86, 1.0, 0.92), 0.8 * step(0.70, ray)); a = mix(a, vec3(0.95, 1.0, 0.98), step(side * wide * 0.5, 0.35)); a *= mix(0.62, 1.0, smoothstep(0.0, 0.2, ray));
	vec3 deep = silk * 0.72; vec3 b = mix(silk, silk * 0.86, step(0.5, n2(m * vec2(0.5, 0.03)))); float cloud = step(0.60, n2(m * vec2(0.16, 0.07) + 9.0)); b = mix(b, mix(b, deep, seig(m * 0.55)), 1.0 - cloud); b = mix(b, mix(gold, vec3(1.0, 0.93, 0.78), 0.4), cloud * (0.25 + 0.75 * seig(m * 0.42)));
	vec2 f = fract(m * vec2(0.22, 0.10)) - 0.5; vec2 id = floor(m * vec2(0.22, 0.10)); f *= vec2(1.0, 2.2); float an = atan(f.y, f.x), petal = 0.20 + 0.07 * abs(cos(an * 2.5)); if (h(id) > 0.62) { b = mix(b, vec3(1.0, 0.90, 0.86), step(length(f), petal)); b = mix(b, gold, step(length(f), 0.06)); }
	b = mix(b, gold, step(side * wide * 0.5, 0.55) - step(side * wide * 0.5, 0.20)); b *= 0.84 + 0.16 * n2(m * vec2(1.4, 0.02));
	float k = step(0.5, clamp((UV.y - t0) / (t1 - t0), -0.4, 1.4) + (n2(m * vec2(0.5, 0.12)) - 0.5) * 0.6);
	ALBEDO = mix(a * 1.05, b, k) * dim;
}
