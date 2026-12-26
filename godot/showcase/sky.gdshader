shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n2(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
void sky() {
	float y = max(EYEDIR.y, 0.0);
	vec3 c = mix(vec3(0.98, 0.84, 0.66), vec3(0.42, 0.72, 0.86), smoothstep(0.0, 0.28, y)); c = mix(c, vec3(0.13, 0.36, 0.66), smoothstep(0.2, 0.8, y));
	vec2 q = vec2(atan(EYEDIR.x, -EYEDIR.z) * 2.6 + TIME * 0.004, EYEDIR.y * 5.2);
	float d = fbm(q * 1.5 + 3.0) - 0.42 - abs(EYEDIR.y - 0.17) * 0.75, d2 = fbm(q * 1.5 + 3.0 + vec2(-0.10, 0.16)) - 0.42 - abs(EYEDIR.y - 0.17) * 0.75;
	vec3 cl = mix(vec3(0.72, 0.70, 0.84), vec3(1.0, 0.96, 0.88), smoothstep(-0.015, 0.03, d - d2));
	c = mix(c, cl, smoothstep(0.0, 0.025, d) * smoothstep(0.0, 0.05, EYEDIR.y));
	float hill = 0.022 + 0.045 * fbm(vec2(q.x * 1.1, 2.0)) - 0.01;
	COLOR = mix(c, mix(vec3(0.62, 0.72, 0.70), vec3(0.86, 0.82, 0.72), smoothstep(hill, 0.0, EYEDIR.y)), step(EYEDIR.y, hill));
}
