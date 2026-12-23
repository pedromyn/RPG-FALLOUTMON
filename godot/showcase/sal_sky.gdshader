// The sky after a warm rain: deep blue, clouds piled up to the sun, and a rainbow.
shader_type sky;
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
	COLOR = mix(c, low * vec3(0.90, 0.957, 0.946), smoothstep(0.05, -0.03, y));
}
