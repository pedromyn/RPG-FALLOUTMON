// Made by tools/blend_sky.py from sal_sky and fro_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

uniform vec3 a_bow_at = vec3(-0.62, -0.42, -0.66);
uniform float a_bow = 0.0;             // how strong the rainbow is
uniform vec3 a_low = vec3(1.0,0.90,0.74);
uniform vec3 a_mid = vec3(0.56,0.82,0.92);
uniform vec3 a_high = vec3(0.18,0.48,0.84);
uniform vec3 a_cloud_lit = vec3(1.0,0.97,0.88);
uniform vec3 a_cloud_dark = vec3(0.86,0.80,0.90);
float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
float a_fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * a_n2(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
float a_puffs(float a, float y, float foot, float tall) {      // a bank of clouds, below 0 inside it: round heaps that stand on a flat foot. It closes round the whole sky
	float d = 9.0;
	for (int k = 0; k < 3; k++) {
		float count = floor(6.28318 / (tall * (0.62 - 0.17 * float(k)))), size = 6.28318 / count, i0 = floor(a / size);
		for (int i = -1; i <= 1; i++) {
			float at_ = i0 + float(i), id = mod(at_, count), turn = id * size, many = smoothstep(0.34, 0.62, a_n2(vec2(cos(turn), sin(turn)) * 1.9 + 5.0 + foot * 9.0)), r = size * (0.45 + 0.35 * a_h(vec2(id, float(k)))) * many;
			if (r < 0.055) { continue; }
			vec2 at = vec2((at_ + 0.5 + 0.5 * (a_h(vec2(id, 7.0 + float(k))) - 0.5)) * size, foot + tall * (0.10 + 0.62 * a_h(vec2(id, 3.0 + float(k))) * many * (0.4 + 0.3 * float(k))));
			d = min(d, length(vec2(a, y) - at) - r);
		}
	}
	return max(d + 0.030 * (a_fbm(vec2(cos(a), sin(a)) * 9.0 + y * vec2(13.0, -11.0)) - 0.5), foot - y - 0.02 * a_n2(vec2(cos(a), sin(a)) * 9.0));
}
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	float y = eye.y, a = atan(eye.x, -eye.z);
	vec3 c = mix(a_low, a_mid, smoothstep(0.0, 0.24, y)); c = mix(c, a_high, smoothstep(0.18, 0.85, y));
	float r = acos(clamp(dot(normalize(eye), normalize(a_bow_at)), -1.0, 1.0)), k = (r - 0.70) / 0.055;
	if (k > 0.0 && k < 1.0) { vec3 hue = clamp(abs(fract(vec3(0.78) - k * 0.78 + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); c = mix(c, mix(c, hue, 0.55) + 0.06, sin(k * 3.14159) * a_bow * smoothstep(0.02, 0.2, y)); }
	for (int i = 0; i < 2; i++) {
		float j = float(i), u = a + now * 0.0015 * (1.0 + j) + j * 1.3 + 4.0;
		float foot = 0.17 - 0.13 * j, tall = 0.40 - 0.12 * j, d = a_puffs(u, y, foot, tall), lit = a_puffs(u - 0.030, y + 0.040, foot, tall);
		vec3 puff = mix(a_cloud_dark, a_cloud_lit, smoothstep(-0.034, -0.026, lit)); puff = mix(puff, vec3(1.0, 0.92, 0.86), 0.45 * smoothstep(0.22, 0.02, y));
		c = mix(c, puff, smoothstep(0.004, -0.004, d));
	}
	seen = mix(c, a_low * vec3(0.90, 0.957, 0.946), smoothstep(0.05, -0.03, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 c = mix(vec3(0.98, 0.56, 0.50), vec3(0.42, 0.30, 0.62), smoothstep(0.0, 0.15, y)); c = mix(c, vec3(0.10, 0.14, 0.38), smoothstep(0.10, 0.34, y)); c = mix(c, vec3(0.025, 0.05, 0.19), smoothstep(0.30, 0.85, y));
	vec2 s = d.xz / (abs(y) + 0.35) * 30.0, i = floor(s), at = fract(s) - 0.5; c += vec3(0.90, 0.96, 1.0) * step(0.88, b_h(i)) * smoothstep(0.02 + 0.09 * b_h(i + 9.0), 0.0, length(at)) * smoothstep(0.12, 0.4, y) * 1.3;
	vec2 p = d.xz / max(y + 0.22, 0.08);
	for (int k = 0; k < 3; k++) {
		float f = float(k), line = p.y * 0.8 + p.x * (0.25 - 0.2 * f) + 0.9 * sin(p.x * (0.9 + 0.3 * f) + f * 2.1 + now * 0.05) + 0.35 * sin(p.x * 2.7 + f - now * 0.08) + 1.1 - f * 1.25, rays = 0.55 + 0.45 * b_n2(vec2(p.x * 9.0 + f * 20.0, now * 0.2));
		float veil = smoothstep(0.0, 0.05, line) * exp(-max(line, 0.0) * 2.3) * rays * smoothstep(0.05, 0.22, y); vec3 hue = mix(vec3(0.20, 1.0, 0.62), vec3(0.62, 0.30, 0.98), smoothstep(0.08, 0.95, line)); c += hue * veil * (0.75 - 0.15 * f);
	}
	seen = mix(c, vec3(0.44, 0.38, 0.62), smoothstep(0.02, -0.06, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
