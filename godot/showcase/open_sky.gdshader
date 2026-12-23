// What is behind the dome: the real sky, just before sunrise. Its stars and clouds move.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float puffs(vec2 p) { return n(p) * 0.5 + n(p * 2.1 + 3.0) * 0.3 + n(p * 4.3 + 7.0) * 0.2; }
float stars(vec3 e, float many, float size) {
	vec3 a = abs(e); vec2 q = a.y > max(a.x, a.z) ? e.xz / a.y : (a.x > a.z ? e.yz / a.x + 7.0 : e.xy / a.z + 13.0);
	vec2 c = floor(q * many); vec2 at = vec2(h(c), h(c + 19.0)) * 0.7 + 0.15; float r = h(c + 41.0);
	return step(0.62, r) * (1.0 - smoothstep(size * r * 0.6, size * r, length(fract(q * many) - at)));
}
void sky() {
	vec3 e = EYEDIR; float y = max(e.y, 0.0);
	vec3 c = mix(vec3(1.0, 0.74, 0.46), vec3(0.90, 0.46, 0.52), smoothstep(0.0, 0.10, y)); c = mix(c, vec3(0.30, 0.28, 0.58), smoothstep(0.08, 0.27, y)); c = mix(c, vec3(0.07, 0.11, 0.32), smoothstep(0.24, 0.62, y)); c = mix(c, vec3(0.03, 0.05, 0.20), smoothstep(0.55, 1.0, y));
	vec3 across = normalize(vec3(0.55, 0.62, 0.40)); float off = dot(e, across); float haze = puffs(e.xz * 5.0 + e.y * 3.0);
	float river = exp(-off * off * 26.0) * smoothstep(0.32, 0.75, haze) * smoothstep(0.14, 0.40, y);
	c += (floor(river * 5.0) / 5.0) * vec3(0.20, 0.30, 0.52);
	float up = smoothstep(0.12, 0.34, y); c += up * (stars(e, 34.0, 0.10) * vec3(1.0, 0.95, 0.82) + stars(e, 78.0, 0.13) * vec3(0.62, 0.78, 1.0) * (0.6 + river * 1.4));
	float band = puffs(vec2(atan(e.x, -e.z) * 5.0 + TIME * 0.01, y * 22.0)); c = mix(c, vec3(1.0, 0.62, 0.50), step(0.60, band) * smoothstep(0.02, 0.05, y) * (1.0 - smoothstep(0.12, 0.24, y)) * 0.75);
	COLOR = c;
}
