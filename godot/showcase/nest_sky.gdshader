// The sky over the nest of lost clouds: a late afternoon in cream and rose, and over the nest the eye of an old storm that turns very slowly.
shader_type sky;
uniform vec3 eye = vec3(0.0, 0.62, -1.0);      // where the storm's eye is
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y;
	vec3 c = mix(vec3(1.0, 0.86, 0.74), vec3(0.97, 0.72, 0.68), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.62, 0.62, 0.80), smoothstep(0.14, 0.42, y)); c = mix(c, vec3(0.36, 0.46, 0.70), smoothstep(0.40, 0.95, y));
	float a0 = atan(d.x, -d.z);
	for (int i = 0; i < 3; i++) { float k = float(i); float top = 0.05 + 0.07 * k + 0.045 * n2(vec2(a0 * (3.0 + k) + 9.0 * k + TIME * 0.004, k)) + 0.018 * n2(vec2(a0 * 16.0 + 5.0 * k, k)); float in_ = smoothstep(0.0, 0.004, top - y) * smoothstep(top - 0.075, top - 0.01, y); c = mix(c, mix(vec3(1.0, 0.95, 0.88), vec3(0.98, 0.80, 0.78), k * 0.4), in_ * 0.75); }
	vec3 z = normalize(eye), x = normalize(cross(vec3(0.0, 1.0, 0.0), z)), u = cross(z, x); float f = dot(d, z);
	vec2 p = vec2(dot(d, x), dot(d, u)) / max(f + 0.55, 0.12); float r = length(p), a = atan(p.y, p.x) + 2.1 * log(r + 0.10) + TIME * 0.012;
	float band = sin(a * 3.0) * 0.24 + n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.24;
	vec3 s = mix(vec3(0.24, 0.27, 0.46), vec3(0.34, 0.39, 0.60), step(0.34, band)); s = mix(s, vec3(0.48, 0.53, 0.74), step(0.52, band)); s = mix(s, vec3(0.74, 0.72, 0.86), step(0.70, band));
	s = mix(s, vec3(1.0, 0.90, 0.72), smoothstep(0.075, 0.055, r + 0.03 * band));
	float edge = r + 0.16 * n2(vec2(cos(a) * 2.4, sin(a) * 2.4)) + 0.05 * n2(vec2(cos(a) * 9.0, sin(a) * 9.0));
	c = mix(c, s, smoothstep(0.52, 0.50, edge) * step(0.0, f)); c = mix(c, vec3(1.0, 0.90, 0.84), smoothstep(0.016, 0.0, abs(edge - 0.515)) * step(0.0, f) * 0.8);
	COLOR = mix(c, vec3(1.0, 0.88, 0.80), smoothstep(0.03, -0.05, y));
}
