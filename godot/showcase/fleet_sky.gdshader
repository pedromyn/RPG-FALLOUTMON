// Made by tools/blend_sky.py from hk_sky and cai_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
float a_peaks(vec2 q, float k) { return a_n2(q * 3.0 + k) * 0.55 + pow(a_n2(q * 8.0 + k * 3.0), 1.6) * 0.45; }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec2 q = normalize(d.xz + 1e-5) * 2.0;
	vec3 c = mix(vec3(0.99, 0.91, 0.70), vec3(0.72, 0.88, 0.74), smoothstep(0.02, 0.26, y)); c = mix(c, vec3(0.30, 0.62, 0.62), smoothstep(0.26, 0.85, y));
	vec3 s = normalize(vec3(-0.62, 0.50, -1.0)); float r = distance(d, s); c = mix(c, vec3(1.0, 0.95, 0.78), 0.5 * step(r, 0.24)); c = mix(c, vec3(1.0, 0.98, 0.88), smoothstep(0.125, 0.12, r));
	float w = a_n2(vec2(q.x * 1.6 + q.y * 0.7 + now * 0.004, y * 11.0)) * 0.6 + a_n2(vec2(q.y * 3.4 - q.x, y * 24.0)) * 0.4; c = mix(c, vec3(0.95, 0.96, 0.84), 0.75 * step(0.60, w) * smoothstep(0.75, 0.2, y));
	for (int i = 0; i < 3; i++) { float k = float(i), top = (0.24 - 0.075 * k) * a_peaks(q, k * 7.0 + 2.0); vec3 m = mix(vec3(0.70, 0.84, 0.74), vec3(0.32, 0.56, 0.55), k / 2.0); m = mix(vec3(0.93, 0.92, 0.76), m, smoothstep(0.0, 0.10, y)); c = mix(c, m, step(y, top)); }
	seen = mix(c, vec3(0.86, 0.90, 0.76), smoothstep(0.012, -0.01, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec2 q = normalize(d.xz + 1e-5);
	vec3 c = mix(vec3(1.0, 0.72, 0.42), vec3(0.86, 0.44, 0.48), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.36, 0.26, 0.54), smoothstep(0.14, 0.36, y)); c = mix(c, vec3(0.09, 0.12, 0.34), smoothstep(0.32, 0.72, y));
	float w = b_n2(vec2(q.x * 2.2 + 3.0, y * 16.0)) * 0.6 + b_n2(vec2(q.y * 5.0 + q.x * 3.0, y * 34.0)) * 0.4; c = mix(c, mix(vec3(1.0, 0.82, 0.56), vec3(0.70, 0.36, 0.52), smoothstep(0.05, 0.22, y)), 0.8 * step(0.58, w) * smoothstep(0.34, 0.12, y));
	vec3 a = abs(d); vec2 s = a.x > a.y && a.x > a.z ? d.yz / a.x : (a.y > a.z ? d.xz / a.y : d.xy / a.z); float road = smoothstep(0.32, 0.0, abs(dot(d, normalize(vec3(0.75, 0.34, 0.45))) + 0.05));
	c += vec3(0.16, 0.13, 0.24) * step(0.50, road * (0.55 + 0.7 * b_n2(s * 6.0))) * smoothstep(0.25, 0.5, y);
	vec2 g = s * 42.0, k = floor(g); float star = step(0.84 - 0.16 * road, b_h(k)) * step(length(fract(g) - 0.3 - 0.4 * vec2(b_h(k + 5.0), b_h(k + 9.0))), 0.05 + 0.07 * b_h(k + 2.0)); c = mix(c, vec3(1.0, 0.95, 0.82), star * smoothstep(0.22, 0.42, y));
	seen = mix(c, vec3(0.88, 0.60, 0.46), smoothstep(0.01, -0.02, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
