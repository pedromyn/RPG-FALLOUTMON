// A night that never ends: a rim of sun that will not rise, stars, and curtains of northern lights.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec3 c = mix(vec3(0.98, 0.56, 0.50), vec3(0.42, 0.30, 0.62), smoothstep(0.0, 0.15, y)); c = mix(c, vec3(0.10, 0.14, 0.38), smoothstep(0.10, 0.34, y)); c = mix(c, vec3(0.025, 0.05, 0.19), smoothstep(0.30, 0.85, y));
	vec2 s = d.xz / (abs(y) + 0.35) * 30.0, i = floor(s), at = fract(s) - 0.5; c += vec3(0.90, 0.96, 1.0) * step(0.88, h(i)) * smoothstep(0.02 + 0.09 * h(i + 9.0), 0.0, length(at)) * smoothstep(0.12, 0.4, y) * 1.3;
	vec2 p = d.xz / max(y + 0.22, 0.08);
	for (int k = 0; k < 3; k++) {
		float f = float(k), line = p.y * 0.8 + p.x * (0.25 - 0.2 * f) + 0.9 * sin(p.x * (0.9 + 0.3 * f) + f * 2.1 + TIME * 0.05) + 0.35 * sin(p.x * 2.7 + f - TIME * 0.08) + 1.1 - f * 1.25, rays = 0.55 + 0.45 * n2(vec2(p.x * 9.0 + f * 20.0, TIME * 0.2));
		float veil = smoothstep(0.0, 0.05, line) * exp(-max(line, 0.0) * 2.3) * rays * smoothstep(0.05, 0.22, y); vec3 hue = mix(vec3(0.20, 1.0, 0.62), vec3(0.62, 0.30, 0.98), smoothstep(0.08, 0.95, line)); c += hue * veil * (0.75 - 0.15 * f);
	}
	COLOR = mix(c, vec3(0.44, 0.38, 0.62), smoothstep(0.02, -0.06, y));
}
