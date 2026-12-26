// Made by tools/blend_sky.py from fro_sky and kyo_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 c = mix(vec3(0.98, 0.56, 0.50), vec3(0.42, 0.30, 0.62), smoothstep(0.0, 0.15, y)); c = mix(c, vec3(0.10, 0.14, 0.38), smoothstep(0.10, 0.34, y)); c = mix(c, vec3(0.025, 0.05, 0.19), smoothstep(0.30, 0.85, y));
	vec2 s = d.xz / (abs(y) + 0.35) * 30.0, i = floor(s), at = fract(s) - 0.5; c += vec3(0.90, 0.96, 1.0) * step(0.88, a_h(i)) * smoothstep(0.02 + 0.09 * a_h(i + 9.0), 0.0, length(at)) * smoothstep(0.12, 0.4, y) * 1.3;
	vec2 p = d.xz / max(y + 0.22, 0.08);
	for (int k = 0; k < 3; k++) {
		float f = float(k), line = p.y * 0.8 + p.x * (0.25 - 0.2 * f) + 0.9 * sin(p.x * (0.9 + 0.3 * f) + f * 2.1 + now * 0.05) + 0.35 * sin(p.x * 2.7 + f - now * 0.08) + 1.1 - f * 1.25, rays = 0.55 + 0.45 * a_n2(vec2(p.x * 9.0 + f * 20.0, now * 0.2));
		float veil = smoothstep(0.0, 0.05, line) * exp(-max(line, 0.0) * 2.3) * rays * smoothstep(0.05, 0.22, y); vec3 hue = mix(vec3(0.20, 1.0, 0.62), vec3(0.62, 0.30, 0.98), smoothstep(0.08, 0.95, line)); c += hue * veil * (0.75 - 0.15 * f);
	}
	seen = mix(c, vec3(0.44, 0.38, 0.62), smoothstep(0.02, -0.06, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec3 c = mix(vec3(1.0, 0.80, 0.56), vec3(0.98, 0.70, 0.52), smoothstep(0.0, 0.18, y)); c = mix(c, vec3(0.70, 0.74, 0.68), smoothstep(0.16, 0.48, y)); c = mix(c, vec3(0.28, 0.58, 0.66), smoothstep(0.42, 0.95, y));
	float a = acos(clamp(dot(d, normalize(vec3(0.0, 0.50, -1.0))), -1.0, 1.0)), r = 0.44; float k = floor((a - r) / 0.085), f = fract((a - r) / 0.085);
	c = mix(c, c * 1.09 + vec3(0.03, 0.02, 0.0), step(r, a) * step(0.5, fract(k * 0.5)) * smoothstep(1.7, 0.7, a)); c = mix(c, c * 0.86, step(r, a) * smoothstep(0.10, 0.05, f) * smoothstep(1.7, 0.7, a));
	vec3 sun = mix(vec3(0.96, 0.30, 0.20), vec3(0.90, 0.20, 0.22), smoothstep(0.75, 0.0, y)); c = mix(sun, c, smoothstep(r - 0.002, r + 0.002, a)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(0.010, 0.006, abs(a - r - 0.012)));
	vec2 p = vec2(atan(d.x, -d.z) * 2.2, y * 11.0); float cloud = b_n2(p * vec2(1.0, 1.0) + 4.0) * 0.65 + b_n2(p * vec2(2.4, 1.6)) * 0.35; float band = smoothstep(0.60, 0.61, cloud) * smoothstep(0.02, 0.06, y) * smoothstep(0.55, 0.30, y); c = mix(c, vec3(1.0, 0.90, 0.72), band); c = mix(c, vec3(0.94, 0.70, 0.40), smoothstep(0.60, 0.602, cloud) * smoothstep(0.618, 0.612, cloud) * band);
	seen = mix(c, vec3(0.94, 0.76, 0.60), smoothstep(0.02, -0.05, y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
