// A sky torn like the city below it: on the side of the past an old dusty evening, on the side of what will be a cold one that breaks up into squares. Between them there is nothing.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = normalize(EYEDIR); float y = d.y; vec2 p = d.xz / (max(y, 0.0) + 0.22);
	vec3 old = mix(vec3(1.0, 0.80, 0.50), vec3(0.93, 0.56, 0.36), smoothstep(0.0, 0.20, y)); old = mix(old, vec3(0.60, 0.32, 0.34), smoothstep(0.16, 0.50, y)); old = mix(old, vec3(0.34, 0.20, 0.32), smoothstep(0.45, 0.95, y));
	float n = n2(vec2(p.x * 1.1 + p.y * 0.5, p.y * 3.2) + TIME * 0.004) * 0.6 + n2(vec2(p.x * 3.0, p.y * 8.0)) * 0.4; old = mix(old, old * 1.10 + vec3(0.13, 0.10, 0.05), smoothstep(0.52, 0.55, n) * smoothstep(0.02, 0.12, y)); old = mix(old, old * 0.86, smoothstep(0.64, 0.66, n));
	vec3 cold = mix(vec3(0.78, 0.88, 0.92), vec3(0.42, 0.62, 0.76), smoothstep(0.0, 0.18, y)); cold = mix(cold, vec3(0.16, 0.32, 0.52), smoothstep(0.14, 0.46, y)); cold = mix(cold, vec3(0.05, 0.10, 0.24), smoothstep(0.42, 0.90, y));
	vec2 g = floor(p * 7.0) / 7.0, g2 = floor(p * 21.0) / 21.0; float m = n2(g * 1.6 + 3.0) * 0.65 + n2(g2 * 4.0) * 0.35; cold = mix(cold, cold * 1.12 + vec3(0.07, 0.10, 0.12), step(0.54, m) * smoothstep(0.02, 0.12, y)); cold = mix(cold, cold * 0.80, step(0.66, m)); cold = mix(cold, vec3(0.03, 0.05, 0.12), step(0.985, h(g2 + 2.0)) * smoothstep(0.1, 0.4, y));
	float side = d.x / (length(d.xz) + 0.35) + 0.16 * (n2(vec2(y * 7.0, 1.0)) - 0.5) + 0.07 * (n2(vec2(y * 26.0, 4.0)) - 0.5) + 0.02 * (n2(vec2(y * 90.0, 6.0)) - 0.5), wide = 0.012 + 0.10 * smoothstep(0.05, 0.75, y);
	vec3 c = side < 0.0 ? old : cold; float void_ = 1.0 - smoothstep(wide - 0.003, wide, abs(side)); vec3 none = mix(vec3(0.10, 0.07, 0.17), vec3(0.05, 0.03, 0.10), step(0.5, n2(p * 5.0))) + vec3(0.6) * step(0.93, h(floor(p * 40.0))) * step(length(fract(p * 40.0) - 0.5), 0.12);
	c = mix(c, side < 0.0 ? vec3(1.0, 0.90, 0.70) : vec3(0.92, 0.97, 1.0), (1.0 - smoothstep(wide + 0.004, wide + 0.012, abs(side))) * 0.6); c = mix(c, none, void_);
	COLOR = mix(c, mix(vec3(0.70, 0.56, 0.48), vec3(0.56, 0.64, 0.70), smoothstep(-0.2, 0.2, d.x)), smoothstep(0.02, -0.05, y));
}
