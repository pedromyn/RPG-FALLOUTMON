// Made by tools/blend_sky.py from kyo_sky and ber_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 c = mix(vec3(1.0, 0.80, 0.56), vec3(0.98, 0.70, 0.52), smoothstep(0.0, 0.18, y)); c = mix(c, vec3(0.70, 0.74, 0.68), smoothstep(0.16, 0.48, y)); c = mix(c, vec3(0.28, 0.58, 0.66), smoothstep(0.42, 0.95, y));
	float a = acos(clamp(dot(d, normalize(vec3(0.0, 0.50, -1.0))), -1.0, 1.0)), r = 0.44; float k = floor((a - r) / 0.085), f = fract((a - r) / 0.085);
	c = mix(c, c * 1.09 + vec3(0.03, 0.02, 0.0), step(r, a) * step(0.5, fract(k * 0.5)) * smoothstep(1.7, 0.7, a)); c = mix(c, c * 0.86, step(r, a) * smoothstep(0.10, 0.05, f) * smoothstep(1.7, 0.7, a));
	vec3 sun = mix(vec3(0.96, 0.30, 0.20), vec3(0.90, 0.20, 0.22), smoothstep(0.75, 0.0, y)); c = mix(sun, c, smoothstep(r - 0.002, r + 0.002, a)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(0.010, 0.006, abs(a - r - 0.012)));
	vec2 p = vec2(atan(d.x, -d.z) * 2.2, y * 11.0); float cloud = a_n2(p * vec2(1.0, 1.0) + 4.0) * 0.65 + a_n2(p * vec2(2.4, 1.6)) * 0.35; float band = smoothstep(0.60, 0.61, cloud) * smoothstep(0.02, 0.06, y) * smoothstep(0.55, 0.30, y); c = mix(c, vec3(1.0, 0.90, 0.72), band); c = mix(c, vec3(0.94, 0.70, 0.40), smoothstep(0.60, 0.602, cloud) * smoothstep(0.618, 0.612, cloud) * band);
	seen = mix(c, vec3(0.94, 0.76, 0.60), smoothstep(0.02, -0.05, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 low = mix(vec3(1.0, 0.66, 0.34), vec3(0.94, 0.34, 0.26), smoothstep(0.0, 0.14, y));
	vec3 z = normalize(vec3(0.0, 0.92, -1.0)), x = vec3(1.0, 0.0, 0.0), u = cross(z, x); vec2 p = vec2(dot(d, x), dot(d, u)) / max(dot(d, z) + 0.55, 0.12); float r = length(p), a = atan(p.y, p.x) + 1.9 * log(r + 0.10) - now * 0.015;
	float band = sin(a * 3.0) * 0.22 + b_n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + b_n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.24;
	vec3 cloud = mix(vec3(0.10, 0.09, 0.21), vec3(0.15, 0.14, 0.28), step(0.32, band)); cloud = mix(cloud, vec3(0.21, 0.19, 0.36), step(0.50, band)); cloud = mix(cloud, vec3(0.34, 0.27, 0.44), step(0.66, band)); cloud = mix(cloud, vec3(0.98, 0.56, 0.36), smoothstep(0.17, 0.08, r + 0.05 * band)); cloud = mix(cloud, vec3(1.0, 0.86, 0.58), smoothstep(0.085, 0.07, r));
	float edge = y + 0.07 * (b_n2(vec2(atan(d.x, -d.z) * 5.0, 1.0)) - 0.5) + 0.05 * (b_n2(vec2(atan(d.x, -d.z) * 17.0, 3.0)) - 0.5); vec3 c = mix(low, cloud, smoothstep(0.155, 0.165, edge)); c = mix(c, vec3(1.0, 0.80, 0.52), smoothstep(0.012, 0.0, abs(edge - 0.158)));
	seen = mix(c, vec3(0.46, 0.36, 0.44), smoothstep(0.03, -0.04, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
