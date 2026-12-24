// The river of ink: nearly black, with slow blue tones, and gold signs that drift along. UV: metres across it, metres down it.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform float speed = 1.4;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }
void fragment() {
	vec2 p = vec2(UV.x, UV.y - TIME * speed); float n = n2(p * vec2(0.55, 0.16)) * 0.6 + n2(p * vec2(1.7, 0.4)) * 0.4; vec3 c = mix(vec3(0.05, 0.05, 0.15), vec3(0.09, 0.10, 0.27), step(0.46, n)); c = mix(c, vec3(0.20, 0.24, 0.50), step(0.62, n)); c = mix(c, vec3(0.95, 0.66, 0.46), step(0.74, n) * step(speed, 4.0));
	vec2 q = p / 1.7, k = floor(q), f = fract(q) - 0.5; float t = h(k + 4.0), d = t < 0.35 ? min(abs(length(f) - 0.25), length(f) - 0.03) : (t < 0.7 ? abs(abs(f.x) + abs(f.y) - 0.30) : min(seg(f, vec2(0.0, -0.32), vec2(0.0, 0.05)), min(seg(f, vec2(0.0, 0.05), vec2(-0.22, 0.32)), seg(f, vec2(0.0, 0.05), vec2(0.22, 0.32))))); c = mix(c, vec3(1.0, 0.76, 0.30) * 1.25, step(d, 0.06) * step(0.82, h(k)));
	ALBEDO = c;
}
