// Made by tools/blend_sky.py from cai_sky and fun_sky.
shader_type sky;
uniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you

float a_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float a_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(a_h(i), a_h(i + vec2(1, 0)), f.x), mix(a_h(i + vec2(0, 1)), a_h(i + vec2(1, 1)), f.x), f.y); }
vec3 a_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; float y = d.y; vec2 q = normalize(d.xz + 1e-5);
	vec3 c = mix(vec3(1.0, 0.72, 0.42), vec3(0.86, 0.44, 0.48), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.36, 0.26, 0.54), smoothstep(0.14, 0.36, y)); c = mix(c, vec3(0.09, 0.12, 0.34), smoothstep(0.32, 0.72, y));
	float w = a_n2(vec2(q.x * 2.2 + 3.0, y * 16.0)) * 0.6 + a_n2(vec2(q.y * 5.0 + q.x * 3.0, y * 34.0)) * 0.4; c = mix(c, mix(vec3(1.0, 0.82, 0.56), vec3(0.70, 0.36, 0.52), smoothstep(0.05, 0.22, y)), 0.8 * step(0.58, w) * smoothstep(0.34, 0.12, y));
	vec3 a = abs(d); vec2 s = a.x > a.y && a.x > a.z ? d.yz / a.x : (a.y > a.z ? d.xz / a.y : d.xy / a.z); float road = smoothstep(0.32, 0.0, abs(dot(d, normalize(vec3(0.75, 0.34, 0.45))) + 0.05));
	c += vec3(0.16, 0.13, 0.24) * step(0.50, road * (0.55 + 0.7 * a_n2(s * 6.0))) * smoothstep(0.25, 0.5, y);
	vec2 g = s * 42.0, k = floor(g); float star = step(0.84 - 0.16 * road, a_h(k)) * step(length(fract(g) - 0.3 - 0.4 * vec2(a_h(k + 5.0), a_h(k + 9.0))), 0.05 + 0.07 * a_h(k + 2.0)); c = mix(c, vec3(1.0, 0.95, 0.82), star * smoothstep(0.22, 0.42, y));
	seen = mix(c, vec3(0.88, 0.60, 0.46), smoothstep(0.01, -0.02, y));
	return seen;
}

float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
vec3 b_sky(vec3 eye, float now) {
	vec3 seen = vec3(0.0);
	vec3 d = eye; vec2 p = d.xz / (abs(d.y) + 0.22); float n = b_n2(p * vec2(1.1, 2.6)) * 0.6 + b_n2(p * vec2(3.0, 7.0) + 4.0) * 0.3 + b_n2(p * 14.0) * 0.1;
	vec3 c = mix(vec3(0.44, 0.45, 0.48), vec3(0.52, 0.53, 0.555), step(0.40, n)); c = mix(c, vec3(0.61, 0.615, 0.635), step(0.54, n)); c = mix(c, vec3(0.70, 0.705, 0.72), step(0.68, n)); seen = mix(c, vec3(0.66, 0.665, 0.68), smoothstep(0.26, 0.0, d.y));
	return seen;
}
void sky() {
	float k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you
	COLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));
}
