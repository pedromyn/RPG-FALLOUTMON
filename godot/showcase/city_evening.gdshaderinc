// The evening painted over the soldiers' city: always the same, its clouds as even as wallpaper. The sky and the dome both show it.
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float cloud(vec2 q, float r) { float d = length(q * vec2(0.62, 1.0)) - 0.30 * r; d = min(d, length((q - vec2(0.36, -0.08) * r) * vec2(0.62, 1.0)) - 0.22 * r); d = min(d, length((q + vec2(0.40, 0.09) * r) * vec2(0.62, 1.0)) - 0.20 * r); return max(d, -q.y - 0.17 * r); }
vec3 evening(vec3 eye) {
	float y = max(eye.y, 0.0);
	vec3 c = mix(vec3(1.0, 0.80, 0.56), vec3(0.98, 0.66, 0.58), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.66, 0.58, 0.78), smoothstep(0.12, 0.42, y)); c = mix(c, vec3(0.32, 0.42, 0.72), smoothstep(0.36, 0.95, y));
	float a = atan(eye.x, -eye.z);
	for (int i = 0; i < 3; i++) {
		float row = float(i), n = 13.0 + row * 2.0; vec2 q = vec2(fract(a / 6.28318 * n + 0.5 * row) - 0.5, (eye.y - 0.24 - 0.15 * row) * n / 5.2);
		float d = cloud(q, 0.62), e = cloud(q - vec2(-0.03, 0.05), 0.62);
		c = mix(c, mix(vec3(0.86, 0.62, 0.72), vec3(1.0, 0.88, 0.76), step(e, 0.0)), step(d, 0.0) * 0.92);
	}
	return c;
}
