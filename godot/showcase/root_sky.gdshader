// The sky over a road on which every step is an hour: a clear noon behind you, a golden evening before you. hour: 0 at the start, 1 at the end. Where the road leads, the sky is torn.
shader_type sky;
uniform float hour = 0.0;
uniform vec3 bow_at = vec3(-0.62, -0.42, -0.66);
uniform float bow = 0.75;             // how strong the rainbow is
uniform vec3 low = vec3(0.80, 0.94, 0.93);
uniform vec3 mid = vec3(0.40, 0.76, 0.92);
uniform vec3 high = vec3(0.14, 0.46, 0.82);
uniform vec3 cloud_lit = vec3(1.0, 0.99, 0.95);
uniform vec3 cloud_dark = vec3(0.76, 0.84, 0.96);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n2(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
float puffs(float a, float y, float foot, float tall) {      // a bank of clouds, below 0 inside it: round heaps that stand on a flat foot. It closes round the whole sky
	float d = 9.0;
	for (int k = 0; k < 3; k++) {
		float count = floor(6.28318 / (tall * (0.62 - 0.17 * float(k)))), size = 6.28318 / count, i0 = floor(a / size);
		for (int i = -1; i <= 1; i++) {
			float at_ = i0 + float(i), id = mod(at_, count), turn = id * size, many = smoothstep(0.34, 0.62, n2(vec2(cos(turn), sin(turn)) * 1.9 + 5.0 + foot * 9.0)), r = size * (0.45 + 0.35 * h(vec2(id, float(k)))) * many;
			if (r < 0.055) { continue; }
			vec2 at = vec2((at_ + 0.5 + 0.5 * (h(vec2(id, 7.0 + float(k))) - 0.5)) * size, foot + tall * (0.10 + 0.62 * h(vec2(id, 3.0 + float(k))) * many * (0.4 + 0.3 * float(k))));
			d = min(d, length(vec2(a, y) - at) - r);
		}
	}
	return max(d + 0.030 * (fbm(vec2(cos(a), sin(a)) * 9.0 + y * vec2(13.0, -11.0)) - 0.5), foot - y - 0.02 * n2(vec2(cos(a), sin(a)) * 9.0));
}
void sky() {
	float y = EYEDIR.y, a = atan(EYEDIR.x, -EYEDIR.z);
	vec3 c = mix(low, mid, smoothstep(0.0, 0.24, y)); c = mix(c, high, smoothstep(0.18, 0.85, y));
	float r = acos(clamp(dot(normalize(EYEDIR), normalize(bow_at)), -1.0, 1.0)), k = (r - 0.70) / 0.055;
	if (k > 0.0 && k < 1.0) { vec3 hue = clamp(abs(fract(vec3(0.78) - k * 0.78 + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); c = mix(c, mix(c, hue, 0.55) + 0.06, sin(k * 3.14159) * bow * smoothstep(0.02, 0.2, y)); }
	for (int i = 0; i < 2; i++) {
		float j = float(i), u = a + TIME * 0.0015 * (1.0 + j) + j * 1.3 + 4.0;
		float foot = 0.17 - 0.13 * j, tall = 0.40 - 0.12 * j, d = puffs(u, y, foot, tall), lit = puffs(u - 0.030, y + 0.040, foot, tall);
		vec3 puff = mix(cloud_dark, cloud_lit, smoothstep(-0.034, -0.026, lit)); puff = mix(puff, vec3(1.0, 0.92, 0.86), 0.45 * smoothstep(0.22, 0.02, y));
		c = mix(c, puff, smoothstep(0.004, -0.004, d));
	}
	vec3 day = mix(c, low * vec3(0.90, 0.957, 0.946), smoothstep(0.05, -0.03, y));

	vec3 d = normalize(EYEDIR); vec2 p = d.xz / (max(y, 0.0) + 0.22);
	vec3 old = mix(vec3(1.0, 0.80, 0.50), vec3(0.93, 0.56, 0.36), smoothstep(0.0, 0.20, y)); old = mix(old, vec3(0.60, 0.32, 0.34), smoothstep(0.16, 0.50, y)); old = mix(old, vec3(0.34, 0.20, 0.32), smoothstep(0.45, 0.95, y));
	float m = n2(vec2(p.x * 1.1 + p.y * 0.5, p.y * 3.2) + TIME * 0.004) * 0.6 + n2(vec2(p.x * 3.0, p.y * 8.0)) * 0.4; old = mix(old, old * 1.10 + vec3(0.13, 0.10, 0.05), smoothstep(0.52, 0.55, m) * smoothstep(0.02, 0.12, y)); old = mix(old, old * 0.86, smoothstep(0.64, 0.66, m));
	
	old = mix(old, vec3(0.93, 0.70, 0.52), smoothstep(0.03, -0.03, y));
	float side = EYEDIR.x / (length(EYEDIR.xz) + 0.35) + 0.16 * (n2(vec2(y * 7.0, 1.0)) - 0.5) + 0.07 * (n2(vec2(y * 26.0, 4.0)) - 0.5) + 0.02 * (n2(vec2(y * 90.0, 6.0)) - 0.5);
	float wide = (0.006 + 0.060 * smoothstep(0.10, 0.75, y)) * smoothstep(0.1, 0.9, hour) * step(EYEDIR.z, 0.0);
	vec3 none = mix(vec3(0.10, 0.07, 0.17), vec3(0.24, 0.12, 0.34), step(0.5, n2(p * 5.0)));
	float along = clamp(0.5 - EYEDIR.z * 0.5, 0.0, 1.0);                                // before you it is always a little later than behind you
	c = mix(day, old, smoothstep(0.0, 1.0, clamp(hour * 1.25 - 0.25 + 0.45 * (along - 0.5) * step(0.02, hour), 0.0, 1.0)));
	c = mix(c, vec3(1.0, 0.72, 0.80), (1.0 - smoothstep(wide + 0.004, wide + 0.014, abs(side))) * 0.7 * step(0.004, wide)); c = mix(c, none, 1.0 - smoothstep(wide - 0.003, wide, abs(side)));
	COLOR = c;
}
