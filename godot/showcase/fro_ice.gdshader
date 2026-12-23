// The frozen wave: streaks that follow the water as it rose, dark at its foot and pale at its crest, snow where it is flat, cracks that glow, and something huge and dark asleep inside.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform float hall = 0.0;        // 1 inside the wave
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float whale(vec2 p, out float eye) {      // metres to the sleeper's outline, below 0 inside; its head is on the right
	p -= vec2(4.0, 58.0); float a = 0.28; p = vec2(p.x * cos(a) + p.y * sin(a), p.y * cos(a) - p.x * sin(a)); p.y += 0.0035 * p.x * p.x;
	float along = clamp((p.x + 46.0) / 92.0, 0.0, 1.0), half_ = 15.5 * pow(along, 0.62) * pow(1.0 - along, 0.24) * 1.30, d = abs(p.y) - half_; d = max(d, abs(p.x) - 46.0);
	vec2 t = p - vec2(-47.0, 1.0); t.y = abs(t.y); float fluke = length((t - vec2(-6.0, 9.0)) * mat2(vec2(0.83, 0.55), vec2(-0.55, 0.83)) / vec2(5.0, 11.0)) - 1.0; d = min(d, fluke * 5.0);
	vec2 f = p - vec2(14.0, -19.0); float fin = length(f * mat2(vec2(0.80, -0.60), vec2(0.60, 0.80)) / vec2(4.4, 13.0)) - 1.0; d = min(d, fin * 4.4);
	vec2 e = p - vec2(31.0, -3.0); eye = length(e / vec2(2.4, 1.2)); return d;
}
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	vec3 n = normalize(wn); float a = atan(w.x, 12.0 - w.z) * 100.0, up = clamp(w.y / 150.0, 0.0, 1.0);
	if (hall > 0.5) { a = atan(w.x, w.z + 152.0) * 30.0; up = clamp(w.y / 60.0, 0.0, 1.0); }
	float s = n2(vec2(a * 0.42, w.y * 0.030)) * 0.6 + n2(vec2(a * 1.5, w.y * 0.07 + 4.0)) * 0.4;
	vec3 c = mix(vec3(0.05, 0.30, 0.46), vec3(0.16, 0.58, 0.72), smoothstep(0.0, 0.55, up)); c = mix(c, vec3(0.50, 0.86, 0.93), smoothstep(0.45, 0.95, up)); c = mix(c * 0.80, c * 1.16 + 0.03, step(0.48, s)); c = mix(c, vec3(0.86, 0.97, 1.0), step(0.66 - 0.10 * up, s) * 0.55);
	float front = smoothstep(-0.05, 0.25, n.z) * step(w.z, 0.0) * (1.0 - hall), eye; float d = whale(vec2(w.x, w.y), eye) + (s - 0.5) * 3.0;
	c = mix(c, c * 0.25 * vec3(0.4, 0.7, 1.0) + vec3(0.03, 0.09, 0.24), smoothstep(1.5, -1.5, d) * 0.92 * front); c = mix(c, vec3(0.62, 1.0, 0.95), smoothstep(1.1, 0.9, eye) * smoothstep(0.55, 0.75, eye) * step(w.y, 59.0) * front);
	vec2 k = vec2(a * 0.060 + 0.6 * n2(vec2(w.y * 0.05, 2.0)), w.y * 0.036); float crack = abs(n2(k * 2.0) - 0.5) + 0.03 * n2(vec2(a, w.y) * 0.5); float glow = smoothstep(0.022, 0.006, crack);
	float snow = smoothstep(0.42, 0.50, n.y + (s - 0.5) * 0.3) * (1.0 - hall); c = mix(c, vec3(0.80, 0.90, 1.0), snow); glow *= 1.0 - snow;
	ALBEDO = c; EMISSION = c * mix(vec3(0.42, 0.50, 0.66), vec3(0.60, 0.66, 0.76), up) * (1.0 + 0.35 * hall) + vec3(0.30, 0.95, 0.90) * glow * 0.45;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += (1.0 - hall) * vec3(0.55) * mix(0.35, 1.0, step(0.05, dot(NORMAL, LIGHT))) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; SPECULAR_LIGHT += (1.0 - hall) * vec3(0.5) * smoothstep(0.965, 0.975, dot(normalize(LIGHT + VIEW), NORMAL)); }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8 * (0.5 + 0.5 * step(0.2, dot(NORMAL, LIGHT))); }
}
