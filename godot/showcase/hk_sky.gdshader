// A jade morning: flat bands of haze, a pale sun beside the cube, and islands like teeth along the sea.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float peaks(vec2 q, float k) { return n2(q * 3.0 + k) * 0.55 + pow(n2(q * 8.0 + k * 3.0), 1.6) * 0.45; }
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec2 q = normalize(d.xz + 1e-5) * 2.0;
	vec3 c = mix(vec3(0.99, 0.91, 0.70), vec3(0.72, 0.88, 0.74), smoothstep(0.02, 0.26, y)); c = mix(c, vec3(0.30, 0.62, 0.62), smoothstep(0.26, 0.85, y));
	vec3 s = normalize(vec3(-0.62, 0.50, -1.0)); float r = distance(d, s); c = mix(c, vec3(1.0, 0.95, 0.78), 0.5 * step(r, 0.24)); c = mix(c, vec3(1.0, 0.98, 0.88), smoothstep(0.125, 0.12, r));
	float w = n2(vec2(q.x * 1.6 + q.y * 0.7 + TIME * 0.004, y * 11.0)) * 0.6 + n2(vec2(q.y * 3.4 - q.x, y * 24.0)) * 0.4; c = mix(c, vec3(0.95, 0.96, 0.84), 0.75 * step(0.60, w) * smoothstep(0.75, 0.2, y));
	for (int i = 0; i < 3; i++) { float k = float(i), top = (0.24 - 0.075 * k) * peaks(q, k * 7.0 + 2.0); vec3 m = mix(vec3(0.70, 0.84, 0.74), vec3(0.32, 0.56, 0.55), k / 2.0); m = mix(vec3(0.93, 0.92, 0.76), m, smoothstep(0.0, 0.10, y)); c = mix(c, m, step(y, top)); }
	COLOR = mix(c, vec3(0.86, 0.90, 0.76), smoothstep(0.012, -0.01, y));
}
