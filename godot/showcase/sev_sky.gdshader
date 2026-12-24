// A grey storm that turns over the pit, torn open here and there by three cuts, as of a claw, with fire behind them.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; vec2 p = d.xz / (abs(d.y) + 0.35); float r = length(p), a = atan(p.y, p.x) + 1.5 * log(r + 0.15) - TIME * 0.02; float n = sin(a * 3.0) * 0.20 + n2(vec2(cos(a) * 2.2 + 5.0, sin(a) * 2.2 + r * 5.0)) * 0.62 + n2(vec2(cos(a) * 6.0, sin(a) * 6.0 + r * 9.0)) * 0.26;
	vec3 c = mix(vec3(0.07, 0.075, 0.10), vec3(0.11, 0.115, 0.145), step(0.30, n)); c = mix(c, vec3(0.17, 0.175, 0.205), step(0.48, n)); c = mix(c, vec3(0.26, 0.26, 0.29), step(0.66, n));
	for (int i = 0; i < 3; i++) { float k = float(i); vec2 q = vec2(d.x / max(0.2, -d.z) * 0.92 + 0.34, d.y - 0.66 - 0.05 * k); q = mat2(vec2(0.90, 0.42), vec2(-0.42, 0.90)) * q; float w = 0.034 * sqrt(max(0.0, 1.0 - pow((q.x - 0.03 * k) / 0.44, 2.0))) + 0.006 * (n2(q * 40.0) - 0.5); float e = abs(q.y - 0.10 * (k - 1.0) + 0.12 * q.x * q.x) - w; if (d.z < -0.2 && w > 0.004) { c = mix(c, vec3(0.55, 0.16, 0.07), smoothstep(0.018, 0.010, e)); c = mix(c, vec3(1.0, 0.46, 0.14), smoothstep(0.004, 0.0, e)); c = mix(c, vec3(1.0, 0.84, 0.50), smoothstep(-0.012, -0.016, e)); } }
	c = mix(c, vec3(0.38, 0.30, 0.28), smoothstep(0.20, 0.0, d.y) * 0.8); COLOR = c;
}
