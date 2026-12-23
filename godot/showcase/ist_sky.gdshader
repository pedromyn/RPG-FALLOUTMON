// The sky over the torn city: the last light at the horizon, violet above, stars, long thin clouds that turn round one point, and a large pale moon.
shader_type sky;
uniform vec3 moon_at = vec3(-0.62, 0.42, -0.66);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	float y = EYEDIR.y; vec3 c = mix(vec3(1.0, 0.62, 0.36), vec3(0.95, 0.40, 0.46), smoothstep(0.0, 0.12, y)); c = mix(c, vec3(0.50, 0.26, 0.58), smoothstep(0.08, 0.32, y)); c = mix(c, vec3(0.13, 0.12, 0.38), smoothstep(0.26, 0.75, y));
	vec2 s = EYEDIR.xz / (abs(y) + 0.35) * 26.0, i = floor(s); float star = h(i); vec2 at = fract(s) - 0.5 - 0.3 * (vec2(h(i + 3.0), h(i + 5.0)) - 0.5); c += vec3(1.0, 0.94, 0.80) * step(0.90, star) * smoothstep(0.10 * h(i + 9.0) + 0.02, 0.0, length(at)) * smoothstep(0.22, 0.5, y) * 1.4;
	float m = acos(clamp(dot(normalize(EYEDIR), normalize(moon_at)), -1.0, 1.0)); c += vec3(0.40, 0.26, 0.20) * exp(-m * 5.0); vec3 face = mix(vec3(1.0, 0.95, 0.82), vec3(0.92, 0.80, 0.76), step(0.52, n2(EYEDIR.xy * 26.0 + 4.0))); c = mix(c, face, smoothstep(0.150, 0.147, m));
	// clouds on rings round a point above the gap
	vec3 d = normalize(EYEDIR); vec2 p = d.xz / max(d.y + 0.12, 0.05) - vec2(0.0, -1.6); float r = length(p), a = atan(p.y, p.x) + 0.9 * log(r + 0.3) + TIME * 0.004;
	float n = n2(vec2(cos(a), sin(a)) * 3.2 + r * 1.1) * 0.6 + n2(vec2(cos(a), sin(a)) * 9.0 + r * 3.7) * 0.4, band = smoothstep(0.54, 0.56, n) * smoothstep(0.02, 0.10, y) * smoothstep(7.0, 4.0, r); vec3 puff = mix(vec3(0.72, 0.36, 0.56), vec3(1.0, 0.66, 0.50), smoothstep(0.60, 0.64, n)); puff = mix(puff, vec3(0.38, 0.26, 0.56), smoothstep(0.3, 0.7, y) * 0.7); c = mix(c, puff, band * 0.85);
	COLOR = mix(c, vec3(0.56, 0.30, 0.50), smoothstep(0.03, -0.06, y));
}
