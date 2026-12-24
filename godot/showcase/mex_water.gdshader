// The lake: flat tones of turquoise, orange petals drifting away from the pyramid, and rings where the jets come down.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec2 jets[6];
uniform vec2 spring;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float cells(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 17.3)); o = 0.5 + 0.38 * sin(TIME * 0.7 + 6.28 * o); float d = length(g + o - f); if (d < a) { b = a; a = d; } else if (d < b) { b = d; } }
	return b - a;
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(VERTEX), n = n2(w.xz * 0.09 + TIME * 0.02) * 0.6 + n2(w.xz * 0.35 - TIME * 0.05) * 0.4; vec3 c = mix(vec3(0.05, 0.50, 0.62), vec3(0.10, 0.62, 0.70), step(0.44, n)); c = mix(c, vec3(0.22, 0.76, 0.78), step(0.60, n));
	c = mix(c, vec3(0.62, 0.95, 0.92), (1.0 - step(0.05, cells(w.xz * 0.45 + n))) * smoothstep(60.0, 25.0, far) * 0.55); c = mix(c, vec3(0.80, 0.97, 0.95), step(0.80, n2(vec2(w.x * 0.30, w.z * 1.7 + TIME * 0.5))) * smoothstep(20.0, 60.0, far) * 0.6);
	float best = 99.0; for (int i = 0; i < 6; i++) best = min(best, length(w.xz - jets[i])); float ring = step(0.62, fract(best * 0.20 - TIME * 0.35 + 0.25 * n)) * smoothstep(44.0, 14.0, best); c = mix(c, vec3(0.90, 1.0, 0.99), max(ring * 0.8, step(best + 5.0 * n, 15.0)));
	vec2 v = w.xz - spring; float r = length(v), a = atan(v.x, v.y); float mat_ = n2(vec2(a * 13.0 + 0.6 * sin(r * 0.045), r * 0.020 - TIME * 0.02)) * 0.72 + n2(w.xz * 0.16) * 0.28; float bits = n2(w.xz * 2.4); float petals = step(0.585, mat_ + 0.10 * (bits - 0.5)) * step(0.34, bits) * step(20.0, best); vec3 orange = mix(vec3(0.98, 0.46, 0.06), vec3(1.0, 0.68, 0.14), step(0.55, h(floor(w.xz * 3.0)))); orange = mix(orange, vec3(0.92, 0.24, 0.46), step(0.86, h(floor(w.xz * 1.6)))); c = mix(c, orange, petals);
	ALBEDO = mix(c, vec3(0.72, 0.88, 0.88), smoothstep(160.0, 700.0, far) * 0.7);
}
