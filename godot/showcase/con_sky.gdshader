// First light above the clouds: gold on the horizon, violet higher up, and the last stars. The sun stands low in front.
shader_type sky;
uniform vec3 sun = vec3(0.5, 0.3, 0.6);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float f3(vec2 p) { return n2(p) * 0.55 + n2(p * 2.1 + 5.0) * 0.29 + n2(p * 4.3 + 9.0) * 0.16; }
void sky() {
	vec3 d = EYEDIR, s = normalize(sun); float y = max(d.y, 0.0), near = 0.5 + 0.5 * dot(normalize(d.xz + 0.0001), normalize(s.xz)); vec2 o = normalize(d.xz + 0.00001);
	vec3 low = mix(vec3(0.95, 0.70, 0.76), vec3(1.0, 0.85, 0.62), near), c = mix(low, vec3(0.74, 0.62, 0.90), smoothstep(0.02, 0.26, y)); c = mix(c, vec3(0.42, 0.42, 0.82), smoothstep(0.20, 0.55, y)); c = mix(c, vec3(0.20, 0.20, 0.52), smoothstep(0.50, 0.98, y));
	vec2 g = d.xz / (d.y + 0.35) * 26.0, i = floor(g), f = fract(g) - 0.5 - 0.6 * (vec2(h(i), h(i + 7.0)) - 0.5); float r = 0.05 + 0.11 * pow(h(i + 3.0), 6.0); vec2 q = abs(f); float star = step(sqrt(q.x) + sqrt(q.y), sqrt(r) * 1.25) * step(0.55, h(i + 11.0)); c = mix(c, vec3(1.0, 0.97, 0.86), star * smoothstep(0.24, 0.55, y));
	float a = f3(vec2(atan(o.x, -o.y) * 5.0, y * 26.0) + vec2(TIME * 0.003, 0.0)); c = mix(c, mix(vec3(1.0, 0.90, 0.88), vec3(0.98, 0.80, 0.86), step(0.12, y)), step(0.60, a) * smoothstep(0.34, 0.10, y) * 0.75);
	float m = dot(d, s); c = mix(c, vec3(1.0, 0.93, 0.76), 0.55 * step(0.975, m)); c = mix(c, vec3(1.0, 0.98, 0.90), step(0.990, m));
	if (d.y < 0.0) { c = mix(low, vec3(0.86, 0.74, 0.88), smoothstep(0.0, -0.25, d.y)); }
	COLOR = c;
}
