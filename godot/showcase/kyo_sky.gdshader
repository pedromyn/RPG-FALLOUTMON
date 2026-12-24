// A calm evening that is too beautiful: a red sun as wide as a hill behind the pagoda, and the sky raked in rings around it like the sand.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec3 c = mix(vec3(1.0, 0.80, 0.56), vec3(0.98, 0.70, 0.52), smoothstep(0.0, 0.18, y)); c = mix(c, vec3(0.70, 0.74, 0.68), smoothstep(0.16, 0.48, y)); c = mix(c, vec3(0.28, 0.58, 0.66), smoothstep(0.42, 0.95, y));
	float a = acos(clamp(dot(d, normalize(vec3(0.0, 0.50, -1.0))), -1.0, 1.0)), r = 0.44; float k = floor((a - r) / 0.085), f = fract((a - r) / 0.085);
	c = mix(c, c * 1.09 + vec3(0.03, 0.02, 0.0), step(r, a) * step(0.5, fract(k * 0.5)) * smoothstep(1.7, 0.7, a)); c = mix(c, c * 0.86, step(r, a) * smoothstep(0.10, 0.05, f) * smoothstep(1.7, 0.7, a));
	vec3 sun = mix(vec3(0.96, 0.30, 0.20), vec3(0.90, 0.20, 0.22), smoothstep(0.75, 0.0, y)); c = mix(sun, c, smoothstep(r - 0.002, r + 0.002, a)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(0.010, 0.006, abs(a - r - 0.012)));
	vec2 p = vec2(atan(d.x, -d.z) * 2.2, y * 11.0); float cloud = n2(p * vec2(1.0, 1.0) + 4.0) * 0.65 + n2(p * vec2(2.4, 1.6)) * 0.35; float band = smoothstep(0.60, 0.61, cloud) * smoothstep(0.02, 0.06, y) * smoothstep(0.55, 0.30, y); c = mix(c, vec3(1.0, 0.90, 0.72), band); c = mix(c, vec3(0.94, 0.70, 0.40), smoothstep(0.60, 0.602, cloud) * smoothstep(0.618, 0.612, cloud) * band);
	COLOR = mix(c, vec3(0.94, 0.76, 0.60), smoothstep(0.02, -0.05, y));
}
