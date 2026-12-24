// The higher place: rose and violet, and behind the crown ten rings of gold that turn against each other. No sun, no ground.
shader_type sky;
uniform vec3 heart = vec3(0.0, 0.32, -1.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR, m = normalize(heart), x = normalize(cross(vec3(0.0, 1.0, 0.0), m)), y = cross(m, x); vec2 p = vec2(dot(d, x), dot(d, y)); float a = atan(p.y, p.x), r = acos(clamp(dot(d, m), -1.0, 1.0));
	vec3 c = mix(vec3(1.0, 0.66, 0.50), vec3(0.86, 0.36, 0.56), smoothstep(0.02, 0.22, d.y)); c = mix(c, vec3(0.40, 0.22, 0.58), smoothstep(0.16, 0.46, d.y)); c = mix(c, vec3(0.13, 0.11, 0.36), smoothstep(0.42, 0.92, d.y));
	for (int i = 0; i < 10; i++) {
		float k = float(i), R = 0.34 + 0.115 * k, t = a * (k + 2.0) / 6.2832 * 3.0 + TIME * 0.02 * (mod(k, 2.0) * 2.0 - 1.0) * (1.0 + 0.2 * k), w = 0.006 + 0.010 * step(0.5, fract(t)); vec3 g = mix(vec3(0.98, 0.72, 0.36), vec3(0.94, 0.52, 0.62), fract(k * 0.37));
		c = mix(c, g, 0.85 * smoothstep(w + 0.0025, w, abs(r - R))); c = mix(c, vec3(1.0, 0.86, 0.52), smoothstep(0.026, 0.023, length(vec2(r - R, (fract(t) - 0.5) / (k + 2.0) / 3.0 * 6.2832 * sin(R))))); c = mix(c, c * 1.10 + 0.03, step(r, R) * 0.35);
	}
	vec2 s = vec2(atan(d.x, -d.z) * 40.0, d.y * 60.0), q = floor(s); c = mix(c, vec3(1.0, 0.96, 0.90), step(0.94, h(q)) * step(length(fract(s) - 0.5), 0.12) * smoothstep(0.35, 0.6, d.y));
	c = mix(c, vec3(0.98, 0.64, 0.54), smoothstep(0.02, -0.06, d.y)); COLOR = pow(c, vec3(1.55));
}
