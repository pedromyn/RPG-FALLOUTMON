// The sea of cloud under everything, in flat tones, brighter towards the middle.
shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return n2(p) * 0.55 + n2(p * 2.3 + 4.0) * 0.28 + n2(p * 5.1) * 0.17; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = w.xz * 0.011 + vec2(TIME * 0.004, 0.0); float n = fbm(p), l = n - fbm(p + vec2(0.10, -0.12)); vec3 c = mix(vec3(0.50, 0.32, 0.62), vec3(0.68, 0.42, 0.68), step(0.42, n)); c = mix(c, vec3(0.86, 0.56, 0.70), step(0.52, n)); c = mix(c, vec3(1.0, 0.74, 0.68), step(0.05, l) * step(0.42, n)); c = mix(c, vec3(0.40, 0.25, 0.56), step(l, -0.10));
	ALBEDO = pow(mix(c, vec3(0.98, 0.64, 0.54), smoothstep(250.0, 1100.0, length(w.xz))), vec3(1.5));
}
