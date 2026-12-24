// The rivers of joy that run through the sky: bands of rose, violet and mint with sparks. UV: around it, metres along it.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float a = UV.x * TAU; vec2 r = vec2(cos(a), sin(a)); float t = n2(vec2(r.x * 2.2 + r.y * 1.3 + 5.0, UV.y * 0.045 - TIME * 0.5)) * 0.65 + n2(vec2(r.x * 5.0 - r.y * 3.0, UV.y * 0.11 - TIME * 0.9)) * 0.35;
	vec3 c = mix(vec3(0.95, 0.50, 0.80), vec3(0.72, 0.60, 1.0), step(0.38, t)); c = mix(c, vec3(0.52, 0.80, 1.0), step(0.49, t)); c = mix(c, vec3(0.62, 0.97, 0.90), step(0.58, t)); c = mix(c, vec3(1.0, 1.0, 1.0), step(0.68, t));
	vec2 s = vec2(UV.x * 18.0, UV.y * 0.5 - TIME * 3.0), k = floor(s), f = fract(s) - 0.5; c = mix(c, vec3(1.0, 0.98, 0.86), step(length(f), 0.30 * step(0.93, h(k))));
	ALBEDO = c;
}
