// Made by tools/blend_sky.py from wil_sky and hk_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; vec2 p = d.xz / (abs(d.y) + 0.25);
	vec3 c = mix(vec3(0.055, 0.15, 0.29), vec3(0.030, 0.070, 0.185), smoothstep(0.02, 0.65, d.y)); c = mix(c, vec3(0.10, 0.27, 0.40), smoothstep(0.16, 0.0, d.y));
	float a = atan(d.x, -d.z); float v = 0.30 + 0.10 * sin(a * 2.0 + now * 0.03) + 0.06 * sin(a * 5.0 - now * 0.05); float y = d.y - v; float veil = smoothstep(0.0, 0.02, y) * smoothstep(0.34, 0.0, y) * (0.35 + 0.65 * a_n2(vec2(a * 34.0 + 0.6 * d.y, 1.0 + now * 0.05))); c += vec3(0.03, 0.17, 0.17) * veil;
	vec2 s = vec2(a * 40.0, d.y * 60.0); vec2 k = floor(s); float r = a_h(k); vec2 q = fract(s) - 0.5 - 0.3 * (vec2(a_h(k + 3.0), a_h(k + 7.0)) - 0.5); c += vec3(0.8, 0.95, 1.0) * step(0.90, r) * step(length(q * vec2(cos(asin(clamp(d.y, -1.0, 1.0))) + 0.1, 1.0)), 0.05 + 0.07 * fract(r * 91.0)) * step(0.05, d.y);
	seen = c;
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
float b_peaks(vec2 q, float k) { return b_n2(q * 3.0 + k) * 0.55 + pow(b_n2(q * 8.0 + k * 3.0), 1.6) * 0.45; }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec2 q = normalize(d.xz + 1e-5) * 2.0;
	vec3 c = mix(vec3(0.99, 0.91, 0.70), vec3(0.72, 0.88, 0.74), smoothstep(0.02, 0.26, y)); c = mix(c, vec3(0.30, 0.62, 0.62), smoothstep(0.26, 0.85, y));
	vec3 s = normalize(vec3(-0.62, 0.50, -1.0)); float r = distance(d, s); c = mix(c, vec3(1.0, 0.95, 0.78), 0.5 * step(r, 0.24)); c = mix(c, vec3(1.0, 0.98, 0.88), smoothstep(0.125, 0.12, r));
	float w = b_n2(vec2(q.x * 1.6 + q.y * 0.7 + now * 0.004, y * 11.0)) * 0.6 + b_n2(vec2(q.y * 3.4 - q.x, y * 24.0)) * 0.4; c = mix(c, vec3(0.95, 0.96, 0.84), 0.75 * step(0.60, w) * smoothstep(0.75, 0.2, y));
	for (int i = 0; i < 3; i++) { float k = float(i), top = (0.24 - 0.075 * k) * b_peaks(q, k * 7.0 + 2.0); vec3 m = mix(vec3(0.70, 0.84, 0.74), vec3(0.32, 0.56, 0.55), k / 2.0); m = mix(vec3(0.93, 0.92, 0.76), m, smoothstep(0.0, 0.10, y)); c = mix(c, m, step(y, top)); }
	seen = mix(c, vec3(0.86, 0.90, 0.76), smoothstep(0.012, -0.01, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
