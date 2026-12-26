// Made by tools/blend_sky.py from ist_sky and sal_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = normalize(eye); float y = d.y; vec2 p = d.xz / (max(y, 0.0) + 0.22);
	vec3 old = mix(vec3(1.0, 0.80, 0.50), vec3(0.93, 0.56, 0.36), smoothstep(0.0, 0.20, y)); old = mix(old, vec3(0.60, 0.32, 0.34), smoothstep(0.16, 0.50, y)); old = mix(old, vec3(0.34, 0.20, 0.32), smoothstep(0.45, 0.95, y));
	float n = a_n2(vec2(p.x * 1.1 + p.y * 0.5, p.y * 3.2) + now * 0.004) * 0.6 + a_n2(vec2(p.x * 3.0, p.y * 8.0)) * 0.4; old = mix(old, old * 1.10 + vec3(0.13, 0.10, 0.05), smoothstep(0.52, 0.55, n) * smoothstep(0.02, 0.12, y)); old = mix(old, old * 0.86, smoothstep(0.64, 0.66, n));
	vec3 cold = mix(vec3(0.86, 0.24, 0.52), vec3(0.42, 0.14, 0.50), smoothstep(0.0, 0.14, y)); cold = mix(cold, vec3(0.13, 0.09, 0.32), smoothstep(0.10, 0.34, y)); cold = mix(cold, vec3(0.03, 0.04, 0.14), smoothstep(0.30, 0.80, y));
	float m = a_n2(vec2(p.x * 1.3 - p.y * 0.4 + now * 0.006, p.y * 2.6)) * 0.6 + a_n2(p * vec2(3.0, 7.0)) * 0.4; cold = mix(cold, cold * 0.62, smoothstep(0.50, 0.54, m) * smoothstep(0.02, 0.10, y)); cold = mix(cold, cold + vec3(0.10, 0.02, 0.09), smoothstep(0.62, 0.65, m) * smoothstep(0.7, 0.2, y));
	float side = d.x / (length(d.xz) + 0.35) + 0.16 * (a_n2(vec2(y * 7.0, 1.0)) - 0.5) + 0.07 * (a_n2(vec2(y * 26.0, 4.0)) - 0.5) + 0.02 * (a_n2(vec2(y * 90.0, 6.0)) - 0.5), wide = 0.008 + 0.07 * smoothstep(0.15, 0.85, y);
	vec3 c = side < 0.0 ? old : cold; float void_ = 1.0 - smoothstep(wide - 0.003, wide, abs(side)); vec3 none = mix(vec3(0.10, 0.07, 0.17), vec3(0.05, 0.03, 0.10), step(0.5, a_n2(p * 5.0))) + vec3(0.6) * step(0.93, a_h(floor(p * 40.0))) * step(length(fract(p * 40.0) - 0.5), 0.12);
	c = mix(c, side < 0.0 ? vec3(1.0, 0.90, 0.70) : vec3(1.0, 0.50, 0.80), (1.0 - smoothstep(wide + 0.004, wide + 0.012, abs(side))) * 0.6); c = mix(c, none, void_);
	seen = mix(c, mix(vec3(0.70, 0.56, 0.48), vec3(0.24, 0.14, 0.34), smoothstep(-0.2, 0.2, d.x)), smoothstep(0.02, -0.05, y));
	return seen;
}

uniform vec3 b_bow_at = vec3(-0.62, -0.42, -0.66);
uniform float b_bow = 0.0;             // how strong the rainbow is
uniform vec3 b_low = vec3(1.0,0.90,0.74);
uniform vec3 b_mid = vec3(0.56,0.82,0.92);
uniform vec3 b_high = vec3(0.18,0.48,0.84);
uniform vec3 b_cloud_lit = vec3(1.0,0.97,0.88);
uniform vec3 b_cloud_dark = vec3(0.86,0.80,0.90);
float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
float b_fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * b_n2(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
float b_puffs(float a, float y, float foot, float tall) {      // a bank of clouds, below 0 inside it: round heaps that stand on a flat foot. It closes round the whole sky
	float d = 9.0;
	for (int k = 0; k < 3; k++) {
		float count = floor(6.28318 / (tall * (0.62 - 0.17 * float(k)))), size = 6.28318 / count, i0 = floor(a / size);
		for (int i = -1; i <= 1; i++) {
			float at_ = i0 + float(i), id = mod(at_, count), turn = id * size, many = smoothstep(0.34, 0.62, b_n2(vec2(cos(turn), sin(turn)) * 1.9 + 5.0 + foot * 9.0)), r = size * (0.45 + 0.35 * b_h(vec2(id, float(k)))) * many;
			if (r < 0.055) { continue; }
			vec2 at = vec2((at_ + 0.5 + 0.5 * (b_h(vec2(id, 7.0 + float(k))) - 0.5)) * size, foot + tall * (0.10 + 0.62 * b_h(vec2(id, 3.0 + float(k))) * many * (0.4 + 0.3 * float(k))));
			d = min(d, length(vec2(a, y) - at) - r);
		}
	}
	return max(d + 0.030 * (b_fbm(vec2(cos(a), sin(a)) * 9.0 + y * vec2(13.0, -11.0)) - 0.5), foot - y - 0.02 * b_n2(vec2(cos(a), sin(a)) * 9.0));
}
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	float y = eye.y, a = atan(eye.x, -eye.z);
	vec3 c = mix(b_low, b_mid, smoothstep(0.0, 0.24, y)); c = mix(c, b_high, smoothstep(0.18, 0.85, y));
	float r = acos(clamp(dot(normalize(eye), normalize(b_bow_at)), -1.0, 1.0)), k = (r - 0.70) / 0.055;
	if (k > 0.0 && k < 1.0) { vec3 hue = clamp(abs(fract(vec3(0.78) - k * 0.78 + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); c = mix(c, mix(c, hue, 0.55) + 0.06, sin(k * 3.14159) * b_bow * smoothstep(0.02, 0.2, y)); }
	for (int i = 0; i < 2; i++) {
		float j = float(i), u = a + now * 0.0015 * (1.0 + j) + j * 1.3 + 4.0;
		float foot = 0.17 - 0.13 * j, tall = 0.40 - 0.12 * j, d = b_puffs(u, y, foot, tall), lit = b_puffs(u - 0.030, y + 0.040, foot, tall);
		vec3 puff = mix(b_cloud_dark, b_cloud_lit, smoothstep(-0.034, -0.026, lit)); puff = mix(puff, vec3(1.0, 0.92, 0.86), 0.45 * smoothstep(0.22, 0.02, y));
		c = mix(c, puff, smoothstep(0.004, -0.004, d));
	}
	seen = mix(c, b_low * vec3(0.90, 0.957, 0.946), smoothstep(0.05, -0.03, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
