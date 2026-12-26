// The evening sky over the open country: a huge red sun over the way ahead (north, -z). The sky draws it, and still water mirrors it.
const vec3 SUN_AT = vec3(0.10, 0.205, -0.974);
float dusk_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float dusk_n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(dusk_h(i), dusk_h(i + vec2(1, 0)), f.x), mix(dusk_h(i + vec2(0, 1)), dusk_h(i + vec2(1, 1)), f.x), f.y); }
float dusk_fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { s += a * dusk_n(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
vec3 dusk_sky(vec3 dir, float time) {
	float y = max(dir.y, 0.0);
	float near = clamp(dot(normalize(dir.xz + 1e-5), normalize(SUN_AT.xz)) * 0.5 + 0.5, 0.0, 1.0);      // 1 towards the sun
	vec3 low = mix(vec3(0.86, 0.50, 0.48), vec3(1.0, 0.62, 0.34), near);
	vec3 c = mix(low, mix(vec3(0.52, 0.34, 0.56), vec3(0.86, 0.36, 0.42), near), smoothstep(0.02, 0.30, y));
	c = mix(c, vec3(0.22, 0.15, 0.40), smoothstep(0.22, 0.85, y));
	float r = acos(clamp(dot(dir, normalize(SUN_AT)), -1.0, 1.0));
	c += vec3(0.42, 0.16, 0.05) * exp(-max(r - 0.19, 0.0) * 5.5);                                         // the air glows around it
	vec3 disc = mix(vec3(1.65, 0.95, 0.38), vec3(1.05, 0.13, 0.07), smoothstep(0.0, 0.13, r));
	c = mix(c, disc, 1.0 - smoothstep(0.188, 0.191, r));
	vec2 q = vec2(atan(dir.x, -dir.z) * 2.0 + time * 0.004, dir.y * 10.0);                                // long flat clouds
	float d = dusk_fbm(q * vec2(1.3, 1.7) + 3.0) - 0.50 - abs(dir.y - 0.20) * 0.45, d2 = dusk_fbm(q * vec2(1.3, 1.7) + 3.0 + vec2(0.0, -0.22)) - 0.50 - abs(dir.y - 0.20) * 0.45;
	vec3 cloud = mix(mix(vec3(0.42, 0.24, 0.48), vec3(0.62, 0.22, 0.40), near), mix(vec3(0.86, 0.52, 0.56), vec3(1.0, 0.62, 0.40), near), smoothstep(0.0, 0.05, d - d2));
	return mix(c, cloud, smoothstep(0.0, 0.02, d) * smoothstep(0.0, 0.05, dir.y));
}
