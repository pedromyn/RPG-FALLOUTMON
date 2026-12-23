// The night over the desert: the glow of the city on the haze, stars, and long thin clouds lit from below.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	float y = EYEDIR.y; vec3 c = mix(vec3(0.62, 0.16, 0.46), vec3(0.24, 0.08, 0.40), smoothstep(0.0, 0.22, y)); c = mix(c, vec3(0.035, 0.03, 0.15), smoothstep(0.16, 0.65, y));
	vec2 s = EYEDIR.xz / (abs(y) + 0.35) * 30.0, i = floor(s), at = fract(s) - 0.5; c += vec3(1.0, 0.92, 1.0) * step(0.90, h(i)) * smoothstep(0.02 + 0.09 * h(i + 9.0), 0.0, length(at)) * smoothstep(0.08, 0.35, y) * 1.2;
	vec2 p = EYEDIR.xz / max(y + 0.10, 0.05); float n = n2(p * vec2(0.5, 1.6) + TIME * 0.01) * 0.6 + n2(p * vec2(1.4, 4.0)) * 0.4; c = mix(c, mix(vec3(0.80, 0.20, 0.55), vec3(0.24, 0.12, 0.48), smoothstep(0.05, 0.45, y)), step(0.60, n) * 0.55 * smoothstep(0.02, 0.1, y));
	COLOR = mix(c, vec3(0.30, 0.10, 0.32), smoothstep(0.02, -0.06, y));
}
