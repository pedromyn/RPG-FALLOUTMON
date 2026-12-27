// The air at the brink, where the three last fights are. mood: 0 half morning and half night, 1 grey that runs down like ink, 2 a last evening whose sky is breaking.
uniform int mood = 0;
float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
float b_f(vec2 p) { return b_n(p) * 0.55 + b_n(p * 2.1 + 3.0) * 0.28 + b_n(p * 4.3 + 7.0) * 0.17; }
float b_stars(vec2 q, float many, float size) {
	vec2 c = floor(q * many); vec2 at = vec2(b_h(c), b_h(c + 19.0)) * 0.7 + 0.15; float r = b_h(c + 41.0);
	return step(0.62, r) * (1.0 - smoothstep(size * r * 0.5, size * r, length(fract(q * many) - at)));
}
// How far a direction lies on the side of the night; the border between the halves is ragged.
float b_night(vec3 d, float time) { return smoothstep(-0.05, 0.05, d.x + (b_f(d.xz / (max(d.y, 0.0) + 0.35) * 2.0 + time * 0.01) - 0.5) * 0.34 * smoothstep(0.0, 0.10, d.y)); }
vec3 b_sky(vec3 d, float time) {
	float y = max(d.y, 0.0);
	vec2 q = d.xz / (y + 0.30);
	float a = atan(abs(d.x) < 0.0001 ? 0.0001 : d.x, -d.z);      // straight up it would have no answer, and OpenGL spreads that over the whole picture
	if (mood == 0) {
		float cloud = b_f(q * vec2(1.3, 2.6) + time * 0.006);
		vec3 dawn = mix(vec3(1.0, 0.78, 0.56), vec3(0.98, 0.66, 0.62), smoothstep(0.0, 0.16, y)); dawn = mix(dawn, vec3(0.72, 0.60, 0.80), smoothstep(0.14, 0.60, y));
		dawn = mix(dawn, vec3(1.0, 0.88, 0.76), step(0.56, cloud) * 0.55 * smoothstep(0.02, 0.12, y)); dawn = mix(dawn, vec3(1.0, 0.95, 0.86), step(0.64, cloud) * 0.6);
		vec3 night = mix(vec3(0.36, 0.27, 0.60), vec3(0.17, 0.13, 0.38), smoothstep(0.0, 0.22, y)); night = mix(night, vec3(0.07, 0.055, 0.17), smoothstep(0.18, 0.75, y));
		night = mix(night, vec3(0.27, 0.19, 0.50), step(0.57, cloud) * 0.45); night += (b_stars(q, 14.0, 0.10) + 0.6 * b_stars(q + 4.0, 31.0, 0.12)) * step(cloud, 0.57) * vec3(1.0, 0.95, 0.85);
		float n = b_night(d, time);
		return mix(dawn, night, n) + vec3(1.0, 0.72, 0.34) * smoothstep(0.5, 0.0, abs(n - 0.5)) * 0.5;
	}
	if (mood == 1) {
		float cloud = b_f(q * vec2(0.8, 1.7) + time * 0.008);
		vec3 c = mix(vec3(0.56, 0.52, 0.52), vec3(0.34, 0.32, 0.36), smoothstep(0.0, 0.26, y)); c = mix(c, vec3(0.16, 0.15, 0.19), smoothstep(0.20, 0.80, y));
		c = mix(c, c * 0.72, step(0.50, cloud)); c = mix(c, c * 0.74, step(0.60, cloud));
		float line = floor(a * 46.0); float own = b_h(vec2(line, 3.0));                 // what runs down from it
		float x = abs(fract(a * 46.0 + (b_n(vec2(a * 8.0, y * 9.0)) - 0.5) * 0.5) - 0.5);
		c = mix(c, vec3(0.09, 0.08, 0.11), step(0.80, own) * step(x, 0.05 + 0.13 * b_h(vec2(line, 8.0))) * step(0.10 + 0.5 * b_h(vec2(line, 5.0)), y) * 0.75);
		c = mix(c, vec3(0.95, 0.70, 0.32), smoothstep(0.022, 0.0, abs(y - 0.012 - 0.02 * b_n(vec2(a * 5.0, 1.0)))) * step(0.42, b_n(vec2(a * 3.0, 9.0))) * 0.8);
		return c;
	}
	float cloud = b_f(q * vec2(0.9, 2.2) + time * 0.012);
	vec3 c = mix(vec3(0.94, 0.33, 0.20), vec3(0.97, 0.62, 0.46), smoothstep(0.0, 0.07, y)); c = mix(c, vec3(0.90, 0.80, 0.77), smoothstep(0.05, 0.26, y)); c = mix(c, vec3(0.70, 0.62, 0.68), smoothstep(0.30, 0.95, y));
	c = mix(c, vec3(0.99, 0.88, 0.80), step(0.58, cloud) * 0.6);
	vec2 g = q * 2.6; vec2 i = floor(g); float n1 = 9.0; float n2 = 9.0; vec2 cell = vec2(0.0);          // pieces have fallen out of it, and behind them it is night
	for (int u = -1; u <= 1; u++) { for (int v = -1; v <= 1; v++) { vec2 k = i + vec2(float(u), float(v)); float l = length(g - k - vec2(b_h(k), b_h(k + 17.0))); if (l < n1) { n2 = n1; n1 = l; cell = k; } else if (l < n2) { n2 = l; } } }
	float lost = step(0.80 - 0.35 * smoothstep(0.35, 0.95, y), b_h(cell + 5.0)) * smoothstep(0.16, 0.22, y) * step(0.05, n2 - n1);
	vec3 deep = mix(vec3(0.030, 0.024, 0.075), vec3(0.16, 0.05, 0.13), step(0.55, b_f(q * 2.0 + 31.0))) + b_stars(q, 16.0, 0.11) * vec3(1.0, 0.94, 0.85);
	c = mix(c, vec3(0.62, 0.50, 0.55), (1.0 - smoothstep(0.02, 0.05, n2 - n1)) * smoothstep(0.16, 0.30, y) * 0.8);
	return mix(c, deep, lost);
}
