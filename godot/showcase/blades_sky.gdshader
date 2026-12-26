// Made by tools/blend_sky.py from sev_sky and wil_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; vec2 p = d.xz / (abs(d.y) + 0.35); float r = length(p), a = atan(p.y, p.x) + 1.5 * log(r + 0.15) - now * 0.02; float n = sin(a * 3.0) * 0.20 + a_n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + a_n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.26;
	vec3 c = mix(vec3(0.07, 0.075, 0.10), vec3(0.11, 0.115, 0.145), step(0.30, n)); c = mix(c, vec3(0.17, 0.175, 0.205), step(0.48, n)); c = mix(c, vec3(0.26, 0.26, 0.29), step(0.66, n));
	for (int i = 0; i < 3; i++) { float k = float(i); vec2 q = vec2(d.x / max(0.2, -d.z) * 0.92 + 0.34, d.y - 0.66 - 0.05 * k); q = mat2(vec2(0.90, 0.42), vec2(-0.42, 0.90)) * q; float w = 0.034 * sqrt(max(0.0, 1.0 - pow((q.x - 0.03 * k) / 0.44, 2.0))) + 0.006 * (a_n2(q * 40.0) - 0.5); float e = abs(q.y - 0.10 * (k - 1.0) + 0.12 * q.x * q.x) - w; if (d.z < -0.2 && w > 0.004) { c = mix(c, vec3(0.55, 0.16, 0.07), smoothstep(0.018, 0.010, e)); c = mix(c, vec3(1.0, 0.46, 0.14), smoothstep(0.004, 0.0, e)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(-0.012, -0.016, e)); } }
	c = mix(c, vec3(0.38, 0.30, 0.28), smoothstep(0.20, 0.0, d.y) * 0.8); seen = c;
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; vec2 p = d.xz / (abs(d.y) + 0.25);
	vec3 c = mix(vec3(0.055, 0.15, 0.29), vec3(0.030, 0.070, 0.185), smoothstep(0.02, 0.65, d.y)); c = mix(c, vec3(0.10, 0.27, 0.40), smoothstep(0.16, 0.0, d.y));
	float a = atan(d.x, -d.z); float v = 0.30 + 0.10 * sin(a * 2.0 + now * 0.03) + 0.06 * sin(a * 5.0 - now * 0.05); float y = d.y - v; float veil = smoothstep(0.0, 0.02, y) * smoothstep(0.34, 0.0, y) * (0.35 + 0.65 * b_n2(vec2(a * 34.0 + 0.6 * d.y, 1.0 + now * 0.05))); c += vec3(0.03, 0.17, 0.17) * veil;
	vec2 s = vec2(a * 40.0, d.y * 60.0); vec2 k = floor(s); float r = b_h(k); vec2 q = fract(s) - 0.5 - 0.3 * (vec2(b_h(k + 3.0), b_h(k + 7.0)) - 0.5); c += vec3(0.8, 0.95, 1.0) * step(0.90, r) * step(length(q * vec2(cos(asin(clamp(d.y, -1.0, 1.0))) + 0.1, 1.0)), 0.05 + 0.07 * fract(r * 91.0)) * step(0.05, d.y);
	seen = c;
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
