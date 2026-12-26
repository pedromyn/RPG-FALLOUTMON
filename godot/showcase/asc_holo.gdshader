// Signs made of light, in letters that nobody outside the game can read: crimson, amber or white.
shader_type spatial;
render_mode unshaded, shadows_disabled;
varying flat float who;
varying vec3 o;
varying vec3 size;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; who = floor(MODEL_MATRIX[3].x * 3.0) + floor(MODEL_MATRIX[3].z) * 5.0 + floor(MODEL_MATRIX[3].y); }
void fragment() {
	float tall = step(0.5, h(vec2(who, 1.0))); vec3 c = h(vec2(who, 2.0)) < 0.58 ? vec3(1.0, 0.16, 0.24) : (h(vec2(who, 4.0)) < 0.55 ? vec3(1.0, 0.68, 0.26) : vec3(0.86, 0.93, 1.0));
	vec2 g = o.xy / 1.10 + vec2(20.5, 0.0), id = floor(g), f = (fract(g) - 0.5) * 2.0; vec2 k = floor((f * vec2(sign(f.x), 1.0) + 1.0) * 2.5); k.x = floor(abs(f.x) * 3.0);      // each letter is a pattern the same on both sides
	float on = step(0.46, h(k + id * 7.0 + who)) * step(max(abs(f.x), abs(f.y)), 0.80); if (h(vec2(who, 9.0)) < 0.34) { vec2 u = mod(o.xy, vec2(6.4, 3.0)); on = 0.0; vec2 m = o.xy - vec2(0.0, 1.1); if (abs(m.y) < 1.0) for (int i = -1; i <= 1; i++) on += step(abs(m.x - float(i) * 0.62 - m.y * 0.42), 0.17 * (1.0 - m.y * m.y)); }
	float scan = 0.86 + 0.14 * step(0.5, fract(o.y * 5.0 - TIME * 0.7)); ALBEDO = mix(c * 0.16, c * 1.25 * scan, min(on, 1.0));
}
