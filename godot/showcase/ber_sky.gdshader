// A storm that turns around the judge's head, with a red evening burning under it.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec3 low = mix(vec3(1.0, 0.66, 0.34), vec3(0.94, 0.34, 0.26), smoothstep(0.0, 0.14, y));
	vec3 z = normalize(vec3(0.0, 0.92, -1.0)), x = vec3(1.0, 0.0, 0.0), u = cross(z, x); vec2 p = vec2(dot(d, x), dot(d, u)) / max(dot(d, z) + 0.55, 0.12); float r = length(p), a = atan(p.y, p.x) + 1.9 * log(r + 0.10) - TIME * 0.015;
	float band = sin(a * 3.0) * 0.22 + n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.24;
	vec3 cloud = mix(vec3(0.10, 0.09, 0.21), vec3(0.15, 0.14, 0.28), step(0.32, band)); cloud = mix(cloud, vec3(0.21, 0.19, 0.36), step(0.50, band)); cloud = mix(cloud, vec3(0.34, 0.27, 0.44), step(0.66, band)); cloud = mix(cloud, vec3(0.98, 0.56, 0.36), smoothstep(0.17, 0.08, r + 0.05 * band)); cloud = mix(cloud, vec3(1.0, 0.86, 0.58), smoothstep(0.085, 0.07, r));
	float edge = y + 0.07 * (n2(vec2(atan(d.x, -d.z) * 5.0, 1.0)) - 0.5) + 0.05 * (n2(vec2(atan(d.x, -d.z) * 17.0, 3.0)) - 0.5); vec3 c = mix(low, cloud, smoothstep(0.155, 0.165, edge)); c = mix(c, vec3(1.0, 0.80, 0.52), smoothstep(0.012, 0.0, abs(edge - 0.158)));
	COLOR = mix(c, vec3(0.46, 0.36, 0.44), smoothstep(0.03, -0.04, y));
}
