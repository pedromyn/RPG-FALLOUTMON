// A deep blue night with stars, and slow veils of green light in it.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; vec2 p = d.xz / (abs(d.y) + 0.25);
	vec3 c = mix(vec3(0.055, 0.15, 0.29), vec3(0.030, 0.070, 0.185), smoothstep(0.02, 0.65, d.y)); c = mix(c, vec3(0.10, 0.27, 0.40), smoothstep(0.16, 0.0, d.y));
	float a = atan(d.x, -d.z); float v = 0.30 + 0.10 * sin(a * 2.0 + TIME * 0.03) + 0.06 * sin(a * 5.0 - TIME * 0.05); float y = d.y - v; float veil = smoothstep(0.0, 0.02, y) * smoothstep(0.34, 0.0, y) * (0.35 + 0.65 * n2(vec2(a * 34.0 + 0.6 * d.y, 1.0 + TIME * 0.05))); c += vec3(0.03, 0.17, 0.17) * veil;
	vec2 s = vec2(a * 40.0, d.y * 60.0); vec2 k = floor(s); float r = h(k); vec2 q = fract(s) - 0.5 - 0.3 * (vec2(h(k + 3.0), h(k + 7.0)) - 0.5); c += vec3(0.8, 0.95, 1.0) * step(0.90, r) * step(length(q * vec2(cos(asin(clamp(d.y, -1.0, 1.0))) + 0.1, 1.0)), 0.05 + 0.07 * fract(r * 91.0)) * step(0.05, d.y);
	COLOR = c;
}
