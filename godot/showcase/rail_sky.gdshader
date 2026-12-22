// A misty autumn morning: pale gold low down, soft blue above, and ridge behind ridge fading into the haze.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n2(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
float ring(vec2 p, float a) { return mix(fbm(p), fbm(p - vec2(6.28318 * 3.36, 0.0)), smoothstep(2.5, 3.14159, a)); }      // no seam where the angle starts again
void sky() {
	float y = max(EYEDIR.y, 0.0), a = atan(EYEDIR.x, -EYEDIR.z);
	vec3 c = mix(vec3(0.98, 0.86, 0.72), vec3(0.80, 0.84, 0.86), smoothstep(0.02, 0.26, y)); c = mix(c, vec3(0.34, 0.58, 0.74), smoothstep(0.2, 0.85, y));
	vec2 q = vec2(a * 2.4 + TIME * 0.003, EYEDIR.y * 6.5);
	float d = ring(q * 1.4 + 5.0, a) - 0.45 - abs(EYEDIR.y - 0.42) * 0.55, d2 = ring(q * 1.4 + 5.0 + vec2(-0.10, 0.16), a) - 0.45 - abs(EYEDIR.y - 0.42) * 0.55;
	c = mix(c, mix(vec3(0.86, 0.80, 0.84), vec3(1.0, 0.96, 0.89), smoothstep(-0.015, 0.03, d - d2)), smoothstep(0.0, 0.03, d));
	for (int i = 0; i < 4; i++) {                       // the furthest ridge first
		float k = float(i), top = 0.27 - 0.062 * k + 0.17 * (fbm(vec2(cos(a), sin(a)) * (2.6 + k) + k * 9.0) - 0.5) + 0.035 * abs(sin(a * (7.0 + 3.0 * k) + k)) ;
		vec3 far = mix(vec3(0.80, 0.80, 0.84), vec3(0.56, 0.58, 0.68), k / 3.0); far = mix(vec3(0.96, 0.87, 0.77), far, smoothstep(top - 0.20, top, EYEDIR.y));
		c = mix(c, far, step(EYEDIR.y, top));
	}
	COLOR = mix(c, vec3(0.95, 0.87, 0.78), smoothstep(0.02, -0.06, EYEDIR.y));
}
