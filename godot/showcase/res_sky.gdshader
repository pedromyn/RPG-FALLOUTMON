// Fine weather that the city takes with it: a round piece of clean blue with white clouds above it, and the brown haze of the real world all around.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float f3(vec2 p) { return n2(p) * 0.55 + n2(p * 2.1 + 5.0) * 0.29 + n2(p * 4.3 + 9.0) * 0.16; }
void sky() {
	vec3 d = EYEDIR, haze = vec3(0.79, 0.66, 0.61); float y = max(d.y, 0.0), x = atan(d.x, -d.z); vec2 o = normalize(d.xz + 0.00001);
	vec3 bad = mix(haze, vec3(0.50, 0.40, 0.50), smoothstep(0.0, 0.42, y)); float m = f3(o * 2.6 + vec2(TIME * 0.004, y * 9.0)); bad = mix(bad, bad * 1.10 + 0.02, step(0.50, m)); bad = mix(bad, bad * 0.86, step(m, 0.36));
	vec3 good = mix(vec3(0.60, 0.83, 0.97), vec3(0.22, 0.52, 0.90), smoothstep(0.16, 0.85, y));
	if (d.y > 0.02) { vec2 p = d.xz / (d.y + 0.12); float k = f3(p * 1.7 + TIME * 0.004), l = f3(p * 1.7 + vec2(0.10, 0.08) + TIME * 0.004); good = mix(good, vec3(0.80, 0.86, 0.97), step(0.565, k)); good = mix(good, vec3(1.0), step(0.60, k) * step(l, k + 0.03)); }
	float edge = 0.20 + 0.07 * (f3(o * 3.0 + 2.0) - 0.5) + 0.03 * sin(x * 9.0); vec3 c = mix(bad, good, step(edge, d.y)); c = mix(c, vec3(1.0, 0.97, 0.93), step(abs(d.y - edge), 0.006)); c = mix(c, mix(bad, vec3(0.93, 0.86, 0.84), 0.6), step(edge - 0.022, d.y) * step(d.y, edge - 0.006));
	COLOR = c;
}
