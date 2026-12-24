// Made by tools/blend_sky.py from ber_sky and sev_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 low = mix(vec3(1.0, 0.66, 0.34), vec3(0.94, 0.34, 0.26), smoothstep(0.0, 0.14, y));
	vec3 z = normalize(vec3(0.0, 0.92, -1.0)), x = vec3(1.0, 0.0, 0.0), u = cross(z, x); vec2 p = vec2(dot(d, x), dot(d, u)) / max(dot(d, z) + 0.55, 0.12); float r = length(p), a = atan(p.y, p.x) + 1.9 * log(r + 0.10) - now * 0.015;
	float band = sin(a * 3.0) * 0.22 + a_n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + a_n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.24;
	vec3 cloud = mix(vec3(0.10, 0.09, 0.21), vec3(0.15, 0.14, 0.28), step(0.32, band)); cloud = mix(cloud, vec3(0.21, 0.19, 0.36), step(0.50, band)); cloud = mix(cloud, vec3(0.34, 0.27, 0.44), step(0.66, band)); cloud = mix(cloud, vec3(0.98, 0.56, 0.36), smoothstep(0.17, 0.08, r + 0.05 * band)); cloud = mix(cloud, vec3(1.0, 0.86, 0.58), smoothstep(0.085, 0.07, r));
	float edge = y + 0.07 * (a_n2(vec2(atan(d.x, -d.z) * 5.0, 1.0)) - 0.5) + 0.05 * (a_n2(vec2(atan(d.x, -d.z) * 17.0, 3.0)) - 0.5); vec3 c = mix(low, cloud, smoothstep(0.155, 0.165, edge)); c = mix(c, vec3(1.0, 0.80, 0.52), smoothstep(0.012, 0.0, abs(edge - 0.158)));
	seen = mix(c, vec3(0.46, 0.36, 0.44), smoothstep(0.03, -0.04, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; vec2 p = d.xz / (abs(d.y) + 0.35); float r = length(p), a = atan(p.y, p.x) + 1.5 * log(r + 0.15) - now * 0.02; float n = sin(a * 3.0) * 0.20 + b_n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + b_n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.26;
	vec3 c = mix(vec3(0.07, 0.075, 0.10), vec3(0.11, 0.115, 0.145), step(0.30, n)); c = mix(c, vec3(0.17, 0.175, 0.205), step(0.48, n)); c = mix(c, vec3(0.26, 0.26, 0.29), step(0.66, n));
	for (int i = 0; i < 3; i++) { float k = float(i); vec2 q = vec2(d.x / max(0.2, -d.z) * 0.92 + 0.34, d.y - 0.66 - 0.05 * k); q = mat2(vec2(0.90, 0.42), vec2(-0.42, 0.90)) * q; float w = 0.034 * sqrt(max(0.0, 1.0 - pow((q.x - 0.03 * k) / 0.44, 2.0))) + 0.006 * (b_n2(q * 40.0) - 0.5); float e = abs(q.y - 0.10 * (k - 1.0) + 0.12 * q.x * q.x) - w; if (d.z < -0.2 && w > 0.004) { c = mix(c, vec3(0.55, 0.16, 0.07), smoothstep(0.018, 0.010, e)); c = mix(c, vec3(1.0, 0.46, 0.14), smoothstep(0.004, 0.0, e)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(-0.012, -0.016, e)); } }
	c = mix(c, vec3(0.38, 0.30, 0.28), smoothstep(0.20, 0.0, d.y) * 0.8); seen = c;
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
