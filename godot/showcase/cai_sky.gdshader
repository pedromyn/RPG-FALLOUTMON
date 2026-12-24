// The last light over the desert: a band of apricot under a deep blue sky full of stars.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec2 q = normalize(d.xz + 1e-5);
	vec3 c = mix(vec3(1.0, 0.72, 0.42), vec3(0.86, 0.44, 0.48), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.36, 0.26, 0.54), smoothstep(0.14, 0.36, y)); c = mix(c, vec3(0.09, 0.12, 0.34), smoothstep(0.32, 0.72, y));
	float w = n2(vec2(q.x * 2.2 + 3.0, y * 16.0)) * 0.6 + n2(vec2(q.y * 5.0 + q.x * 3.0, y * 34.0)) * 0.4; c = mix(c, mix(vec3(1.0, 0.82, 0.56), vec3(0.70, 0.36, 0.52), smoothstep(0.05, 0.22, y)), 0.8 * step(0.58, w) * smoothstep(0.34, 0.12, y));
	vec3 a = abs(d); vec2 s = a.x > a.y && a.x > a.z ? d.yz / a.x : (a.y > a.z ? d.xz / a.y : d.xy / a.z); float road = smoothstep(0.32, 0.0, abs(dot(d, normalize(vec3(0.75, 0.34, 0.45))) + 0.05));
	c += vec3(0.16, 0.13, 0.24) * step(0.50, road * (0.55 + 0.7 * n2(s * 6.0))) * smoothstep(0.25, 0.5, y);
	vec2 g = s * 42.0, k = floor(g); float star = step(0.84 - 0.16 * road, h(k)) * step(length(fract(g) - 0.3 - 0.4 * vec2(h(k + 5.0), h(k + 9.0))), 0.05 + 0.07 * h(k + 2.0)); c = mix(c, vec3(1.0, 0.95, 0.82), star * smoothstep(0.22, 0.42, y));
	COLOR = mix(c, vec3(0.88, 0.60, 0.46), smoothstep(0.01, -0.02, y));
}
